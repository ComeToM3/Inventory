# V4-REF-12 — Consolidation des parcours de consultation et d'interaction des notifications

- **Mandat** : `V4-REF-12` (+ complément « Cohérence graphique et réutilisation fonctionnelle »)
- **Cycle** : Inventory 4.1 — Consolidation et maturation
- **Date** : 18 décembre 2026
- **Appareil de référence** : Motorola moto g24 power, Android 14 (SDK 34), `targetSdk 36`, série `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp`
- **Versions** : `14200` (état initial V4-REF-11) → `14201` (APK debug de qualification, `sha256: 389aca4c46c7835c0c72f7acfe6155b0e84fb4dcb64caf5081722758de1c6168`, `firstInstallTime=2026-11-25 23:22:32` préservé)
- **Dépôt** : modifications V4-REF-11 préservées ; **aucun commit ni push**

---

## 1. État initial et préservation V4-REF-11

- L'appareil portait la version `14200` (`V4-REF-11`, `lastUpdateTime=2026-12-17 23:23:36`, `firstInstallTime=2026-11-25 23:22:32`).
- Le magasin natif contenait une seule entrée personnelle (`ad6b783a`, « Apprendre So Easy » / « Guitare », intervalle 1 j, 08:00), intacte tout au long du mandat.
- Les corrections V4-REF-11 (`lib/core/domain/inventory_engine.dart`, `test/core/domain/reminders_engine_test.dart`, 7 tests) sont intégralement préservées.
- L'observation temporelle D09-34 du 18 décembre (fenêtre 08:00–09:00) a été constatée au relevé de 09:55 : le rappel personnel s'est déclenché (`attention=2026-12-18 08:00`, cloche à `1`), et l'occurrence suivante a été automatiquement ré-armée pour le `2026-12-19 08:00:00.000` (`window=0`).

## 2. Références et exigences applicables

- **Référentiel fonctionnel permanent** (`docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`) : `NAV-03`, `RAP-02`, `RAP-03`, `RAP-04`, `RAP-05`, `RAP-07`.
- **Contrat spécialisé** (`docs/v4-contrats-actions-rappels.md`) : §4.9–4.10 et §10.1 (distinction Consulter / Vu / Reporter / retrait Android ; ouverture effective de la fiche Action ; préservation des paramètres temporels).
- **Complément V4-REF-12** : cohérence graphique (respect de l'harmonie chromatique active, y compris les harmonies sombres), réutilisation des composants/tokens existants, distinction surfaces Inventory vs Android.
- **Divergences ciblées** : `D09-07`, `D09-08`, suivi `D09-34` et `E-01` (`D09-35` non engagée).

## 3. Chaînes d'exécution qualifiées

1. **Tap sur le corps de la notification** : `PendingIntent.getActivity(MainActivity)` (`reminder_id`, `payload`) → `MainActivity.captureReminderFromIntent` → canal `reminder_events` (`openedFromNotification`) ou `consumePending` au démarrage à froid → `MainNavigationScreen._openReminderFromNotification` → `_popAllSpacesToRoot()` → `_openActionFicheFromBell(entry)` → `ActionCreationScreen(existing:)`, dont `initState` acquitte l'attention (`acknowledgeReminderAttentionForAction`).
2. **Commande « Consulter »** : `PendingIntent.getActivity(MainActivity)` (`reminder_id`, `reminder_action=consult`, `occurrence_epoch`) → `MainActivity.captureReminderFromIntent` consomme l'extra une seule fois et appelle `ReminderInterventionHandler.onConsultOpened` (file `KIND_CONSULT` ou retrait si non métier), puis transmet `reminder_id` à Flutter → ouverture directe de la fiche Action.
3. **Commande « Vu »** : `PendingIntent.getBroadcast(ReminderActionReceiver, ACTION_VU)` → `ReminderInterventionHandler.handleVu` (sans lancement d'activité) : acquittement sans ouverture de fiche.
4. **Commande « Reporter »** : `PendingIntent.getActivity(ReminderSnoozeActivity)` (`reminder_id`, `occurrence_epoch`) → affichage du dialogue de durées (5 / 10 / 15 / 30 / 60 min, filtrées avant minuit par `ReminderPolicyClock.isSnoozeMinutesAllowed`) harmonisé sur la palette active → `ReminderInterventionHandler.handleSnooze`.
5. **Retrait de la notification par Android (dismiss)** : aucun acquittement ni modification d'état métier ; la cloche conserve le rappel à échéance.

## 4. Causes identifiées

- **D09-07 (démontrée)** : `_openReminderFromNotification` déléguait à `_navigateToBellEntry`, qui appelait `ActionsTreeScreen.openDetailForAction` : cela n'ouvrait qu'une sous-ligne dans l'arbre Actions, ou ne faisait rien si l'action était masquée/repliée, au lieu d'ouvrir la fiche Action.
- **D09-08 (nuancée par observation physique)** : avant correction, `Consulter` et `Reporter` utilisaient `PendingIntent.getBroadcast` → `ReminderActionReceiver` → `startActivity`. Sur la version `14200`, les journaux (`09:47:55` et `09:48:09`) montrent que les deux lancements ont abouti **uniquement parce qu'Android a accordé `BAL_ALLOW_VISIBLE_WINDOW`** (Inventory était déjà visible au premier plan). Aucun blocage trampoline n'a donc été reproduit en premier plan ; la correction par `PendingIntent.getActivity` direct reste toutefois justifiée par la conformité Android 12+ (`targetSdk 36`) lorsque l'application est en arrière-plan ou inactive (`BAL_ALLOW_VISIBLE_WINDOW` absent).
- **Cohérence graphique (démontrée)** : `ReminderSnoozeDialogTheme` héritait de `@android:style/Theme.DeviceDefault.Light.Dialog` (dialogue clair fixe) et `ReminderSnoozeActivity` / `ReminderOverlayBanner` utilisaient des styles/couleurs Android codés en dur, en rupture totale avec l'harmonie sombre `nocturne` active sur l'appareil.

## 5. Corrections réalisées

- **`lib/app/main_navigation_screen.dart` (D09-07)** :
  - Extraction de `_popAllSpacesToRoot()` (factorisation des boucles de fermeture de formulaires).
  - Dans `_openReminderFromNotification`, lorsque l'entrée cible une Action (`BellReminderEntry.spaceActions` avec `actionId != null`), fermeture d'un éventuel overlay racine, `_popAllSpacesToRoot()`, puis appel direct à `_openActionFicheFromBell(entry)` (mécanisme existant de la cloche).
  - Si le rappel ou l'action n'existe plus (`entry == null`), sortie sans ouverture de fiche ni recréation de données.
- **`android/.../reminders/ReminderAlarmController.kt`, `ReminderInterventionHandler.kt`, `ReminderActionReceiver.kt`, `MainActivity.kt` (D09-08)** :
  - `Consulter` et `Reporter` ciblent directement `MainActivity` et `ReminderSnoozeActivity` via `PendingIntent.getActivity`.
  - `MainActivity.captureReminderFromIntent` consomme `EXTRA_REMINDER_ACTION=consult` une seule fois et appelle `ReminderInterventionHandler.onConsultOpened`.
  - Les branches `ACTION_CONSULT` / `ACTION_SNOOZE_MENU` de `ReminderActionReceiver` sont conservées uniquement comme repli transitoire pour d'éventuelles notifications publiées par une version antérieure (condition de retrait documentée dans le KDoc).
- **`lib/app/appearance/harmony_launch_cache.dart`, `android/.../HarmonyLaunchCache.kt`, `styles.xml`, `ReminderSnoozeActivity.kt`, `ReminderOverlayBanner.kt` (Complément graphique)** :
  - Extension de `HarmonyLaunchCache` pour projeter dans `FlutterSharedPreferences` les tokens du chrome actif (`card`, `outline`, `bodyText`, `mutedText`, `onDominant`, `selectionAccent`, `chipFill`, `isDark`), sans dupliquer les 21 palettes en Kotlin.
  - `ReminderSnoozeDialogTheme` basculé sur `Theme.DeviceDefault.Dialog.NoActionBar` avec fond transparent.
  - `ReminderSnoozeActivity` et `ReminderOverlayBanner` stylés à partir de `HarmonyLaunchCache.chrome(context)` : carte `card` + bordure `outline` + coins `12dp`, boutons tactiles `>= 48dp` (`chipFill` / `bodyText` + ripple `selectionAccent`), bouton Annuler (`actionForeground`), cohérents en thèmes clairs et sombres.

## 6. Mécanismes réutilisés et surfaces distinguées

- **Réutilisés** : `_openActionFicheFromBell` / `_startActionEdit` / `ActionCreationScreen` (fiche Action + acquittement dans `initState`), `HarmonyLaunchCache` (miroir de l'harmonie active), `ReminderPolicyClock` (règles de report).
- **Surfaces contrôlées par Inventory** : `ActionCreationScreen` (Consulter / tap), `ReminderSnoozeActivity` (Reporter), `ReminderOverlayBanner` (bannière persistante), `LaunchTheme` (démarrage).
- **Surfaces imposées par Android** : mise en page, police et boutons d'action de la notification dans le volet système.

## 7. Acquis préservés

- Distinction Consulter / Vu / Reporter / retrait Android.
- Règles temporelles (intervalle, heure souhaitée, ancrage, récurrence, filtrage avant minuit des durées 5/10/15/30/60 min).
- Cloche des rappels, compteurs, et toutes les corrections V4-REF-11.
- Aucune nouvelle commande, durée, permission, ni modification de schéma ou de format de sauvegarde.

## 8. Tests ciblés

- **`test/app/notification_consultation_test.dart`** (2 tests) :
  1. Démarrage depuis une notification (`MainNavigationScreen(initialReminderId: ...)`) avec action masquée dans l'arbre → ouvre `ActionCreationScreen` (1 occurrence), acquitte `acknowledgedOccurrenceAt`, et préserve ancrage, intervalle, heure, minute et activation. **Pouvoir de détection démontré** : échoue sur le code d'origine (`0` `ActionCreationScreen`), réussit avec la correction.
  2. Rappel inexistant (`'rappel-disparu'`) → aucune fiche ouverte, aucune donnée recréée.

## 9. Filet de non-régression

- `flutter test` complet : **262 réussis, 4 ignorés, 0 échec** (incluant les 7 tests V4-REF-11 et les 2 nouveaux tests V4-REF-12).
- `flutter analyze` : 17 diagnostics préexistants, 0 nouveau diagnostic.

## 10. Compilation et installation cumulative

- Compilation : `flutter build apk --debug --build-number=14201` réussie (`23,6s`), `sha256: 389aca4c46c7835c0c72f7acfe6155b0e84fb4dcb64caf5081722758de1c6168`.
- Installation cumulative via `tool/adb_inventory.py install` : `versionCode=14201`, `lastUpdateTime=2026-12-18 09:55:38`, `firstInstallTime=2026-11-25 23:22:32` inchangé.

## 11. Observations physiques sur l'appareil réel

1. **14200 — Notification d'essai réelle (propriétaire)** : `Reporter` a ouvert le dialogue de durées ; `Consulter` a ramené Inventory au premier plan. Journaux : `BAL_ALLOW_VISIBLE_WINDOW` dans les deux cas (application déjà visible).
2. **14201 — Synchronisation `HarmonyLaunchCache`** : les 10 clés de l'harmonie sombre `nocturne` (`harmony_is_dark=true`, `card=4281349959`, `body_text=4291616491`, etc.) sont présentes dans `FlutterSharedPreferences.xml`.
3. **14201 — D09-07 sur données temporaires (`ZZ-REF12-ACT` / `ZZ-Action-REF12`, rappel `999aba56-…`)** : depuis l'espace **Biens** avec l'action masquée dans l'arbre Actions, l'intention `MainActivity` (`reminder_id`, `reminder_action=consult`) bascule sur Actions et ouvre directement la fiche `Modifier` de `ZZ-Action-REF12` (`Fréquence 7 j`, `Heure souhaitée 08 h 00 min`).
4. **14201 — Rappel inexistant (`rappel-inexistant-ref12`)** : Inventory reste stable sur Biens, aucune fiche ouverte, aucune donnée recréée.
5. **14201 — Protection `ReminderSnoozeActivity`** : `exported="false"` confirmé (`SecurityException` sur appel shell direct).
6. **D09-34 (18 décembre)** : le rappel personnel `ad6b783a` s'est déclenché ce matin (`attention=2026-12-18 08:00`, cloche à `1`) et a ré-armé `2026-12-19 08:00:00.000` (`window=0`).

## 12. Distinction simulations vs interactions réelles

- **Interactions physiques réelles** : appuis du propriétaire sur `Reporter` et `Consulter` dans le volet Android sur `14200` (notification d'essai) ; délivrance réelle du rappel `ad6b783a` le 18 décembre (D09-34).
- **Simulations d'intention Android (`am start`)** : ouverture de `MainActivity` sur `14201` avec `reminder_id` temporaire et `rappel-inexistant-ref12`.
- **Non encore observés physiquement sur `14201`** : appui physique du propriétaire sur `Reporter` (pour réception visuelle du dialogue `nocturne`) et `Consulter` en arrière-plan / processus inactif sur une notification réelle, ainsi que `Vu` / `Reporter` sur une échéance métier réelle.

## 13. Conséquences sur acquittement, report, compteurs et planification

- L'ouverture de la fiche Action acquitte l'attention via `ActionCreationScreen.initState` (`acknowledgeReminderAttentionForAction`), sans modifier les paramètres temporels (vérifié en test automatisé).
- Le retrait de la notification n'acquitte pas.
- La planification suivante (`nextFire`) et le compteur de cloche (`1` pour `ad6b783a`) sont préservés.

## 14. Données temporaires

- Créées puis intégralement supprimées : `ZZ-REF12`, `ZZ-REF12-ACT`, `ZZ-Action-REF12` (et son rappel `999aba56-…`).
- Vérification finale (`state.py`) : retour exact à 1 seule entrée (`ad6b783a`) et 1 seule alarme (`2026-12-19 08:00:00.000 window=0`).

## 15. Suivi D09-34 et E-01

- **D09-34** : délivrance réelle observée le 18 décembre (`attention=2026-12-18 08:00`) et ré-armement automatique pour le 19 décembre (`08:00`, `window=0`).
- **E-01** : les Paramètres d'Inventory affichaient « Fonctionnement en arrière-plan : Limité » ; au relevé du 18 décembre à 09:55, l'alarme est programmée avec `window=0` (horaires précis actifs).

## 16. Actualisations de la matrice, du registre et du suivi

- `docs/rapport-v4/_v4-ref-09/registre-divergences.md` : ajout « Suivi V4-REF-12 » (`D09-07`, `D09-08`, `D09-34`, `E-01`).
- `docs/rapport-v4/_v4-ref-09/matrice-qualification.md` : ajout « Suivi V4-REF-12 » (`NAV-03`, `RAP-02`, `RAP-03`, `RAP-05`, `RAP-07`).
- `docs/rapport-v4/_v4-ref-09/synthese-preparation-v4-ref-10.md` : ajout §0 quater.
- `docs/INDEX.md` : ajout ligne V4-REF-12 au §6.5.

## 17. Limites et réserves

- La réception visuelle du dialogue `ReminderSnoozeActivity` harmonisé (`nocturne`) et l'appui physique sur `Consulter` / `Reporter` en arrière-plan ou processus inactif sur `14201` restent à constater par le propriétaire (manipulation du volet système hors périmètre ADB).
- Les commandes `Vu` et `Reporter` sur une échéance métier réelle (non d'essai) ne peuvent être observées qu'à l'échéance d'un rappel réel (au plus tôt J+1 pour une donnée temporaire).
- `D09-35` (arbre Actions non rechargé après création d'un bien avec objectif) reste hors périmètre et non engagée.

## 18. Préparation de la suite (convergence interactionnelle)

- Les parcours de consultation depuis une notification réutilisent désormais le même point d'entrée que la cloche (`_openActionFicheFromBell`), et les surfaces natives de notification partagent les tokens de `HarmonyLaunchCache`. Aucun chantier suivant n'est engagé.

---

## Verdicts séparés (12)

| # | Domaine | Verdict | Niveau de preuve |
|---|---|---|---|
| 1 | **D09-07** (ouverture fiche Action) | **Corrigé et qualifié (test + simulation appareil)** | Test à pouvoir de détection + simulation `am start` sur `14201` |
| 2 | **D09-08** (commandes Android) | **Blocage non reproduit en premier plan ; correction préventive conservée** | Journaux `14200` (`BAL_ALLOW_VISIBLE_WINDOW`) + implémentation `14201` |
| 3 | **Consultation effective** | **Conforme sur test et simulation** | `ActionCreationScreen` ouverte directement, action masquée et autre espace |
| 4 | **Fiabilité commandes Android** | **En attente de réception physique en arrière-plan sur 14201** | `PendingIntent.getActivity` compilé et installé ; volet système à tester par le propriétaire |
| 5 | **Intégrité acquittement / report** | **Préservée** | Inspection chaîne + tests automatisés |
| 6 | **Paramètres temporels** | **Préservés** | Test automatisé (ancrage, intervalle, heure, minute, activation) |
| 7 | **Indicateurs (cloche, compteurs)** | **Préservés** | Observation appareil (`1` pour `ad6b783a`) |
| 8 | **Corrections V4-REF-11** | **Intégralement préservées** | 7 tests `reminders_engine_test.dart` + délivrance `ad6b783a` |
| 9 | **D09-34 / E-01** | **D09-34 observé (18 déc.) ; E-01 suivi (`window=0`)** | Relevé magasin natif et alarmes sur appareil |
| 10 | **Tests** | **Qualifiés (262 réussis, 4 ignorés)** | Exécution `flutter test` complète |
| 11 | **Qualification physique** | **Partielle (réception visuelle `nocturne` et arrière-plan 14201 en attente)** | Appareil Motorola `14200` + `14201` |
| 12 | **Données utilisateur** | **Intactes** | `firstInstallTime` préservé, `ad6b783a` intact, données temporaires retirées |
