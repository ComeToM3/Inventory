# D — Rappels, temporalité, cloche, notifications : qualification par inspection de code

**Nature :** qualification **par lecture de code seule** (17 décembre 2026). Aucun build, aucun test exécuté, aucune commande adb, aucune modification du dépôt.
**Dépôt :** `c:\Users\ComeToM3\Dev\Inventory`, HEAD `5379791`. `lib/` et `android/` sans modification locale (`git status` : seuls des fichiers `docs/`, `.cursor/` et `tool/` sont modifiés ou non suivis).
**Référence normative :** `Inventory-Referentiel-Fonctionnel-Permanent.md` (en-tête, §21, entrées RAP/DON/REL/NAV/STO/TAC/FIC du périmètre) ; contrat `v4-contrats-actions-rappels.md` §4, §5.2, §8, §10.1 (rédaction V4-RAP-04-C1).
**Dispositions remplacées appliquées :** fenêtre J0–J2 → **RET-07** (décision G : pas de plafond d'âge, une entrée par rappel, pastille = nombre d'entrées) ; cycle 1→3→7→14→30 → roulette 1..90 (**Q3/OUV-07** résolus) ; report en jours → minutes (**RET-06**) ; consultation sans effet → Consulter/Vu acquittent (**RET-08**).
**Annexe A :** non reconduite ; chaque ligne utile a été revérifiée (voir « Confrontation Annexe A » en fin de document).

**Niveau de preuve de tout le document :** « Implémentation présente » et « Fonctionnalité intégrée (chaîne examinée) ». Aucun « Comportement observé », aucune qualification technique exécutée, aucune qualification sur appareil, aucune réception. Les comportements Android réels (livraison, son, trampolines d'activité, OEM) sont **Non qualifiés**.

Abréviations de chemins : `policy` = `lib/core/domain/reminder_policy.dart` ; `models` = `lib/core/domain/reminder_models.dart` ; `engine` = `lib/core/domain/inventory_engine.dart` ; `sched` = `lib/core/reminders/reminder_scheduler.dart` ; `nav` = `lib/app/main_navigation_screen.dart` ; `tree` = `lib/app/actions/actions_tree_screen.dart` ; `fiche` = `lib/app/actions/action_creation_screen.dart` ; `bell` = `lib/app/reminders/bell_reminders_sheet.dart` ; `panel` = `lib/app/reminders/reminder_config_panel.dart` ; `app` = `lib/app/inventory_app.dart` ; `kt/` = `android/app/src/main/kotlin/io/github/cometom3/inventory/reminders/`.

---

## 1. Tableaux par entrée

### DON-04 — Rappels (modèle)

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| DON-04 (champs) | Un rappel porte `interval_days`, `enabled`, `anchor_at`, `snooze_until`, `acknowledged_occurrence_at`, heure et minute locales. | Tous présents ; CHECK heure 0..23, minute 0..59 ; défauts 8/0 ; schéma 25. | `lib/core/database/inventory_database.dart:428-472`, `:585` ; `models:17-64` | Acquis conforme (code) | Migration et sauvegarde non examinées (hors périmètre). |
| DON-04 (un par action) | Au plus un rappel par action. | Index unique partiel `action_id` + contrôle domaine `reminderAlreadyExists`. | `inventory_database.dart:658-666` ; `engine:3157-3164` | Acquis conforme (code) | — |
| DON-04 (pas de création auto) | Créer une action ne crée pas de rappel. | Les chemins de création de la fiche (`createActionForGoods`, `createActionWithNewSimpleGoods`) n'appellent aucune API de rappel. | `fiche:421-444` | Acquis conforme (code) | Création par objectif non relue en détail pour ce point. |
| DON-04 (legacy `node_id`) | Lignes nœud non planifiables, non configurables, sans conversion. | `configureNodeReminder` lève toujours ; `_isReminderEffectivelySchedulable` renvoie `false` pour un nœud ; mutations refusées (`_requireConfigurableReminder`). | `engine:3242-3247`, `:3280-3289`, `:3250-3254` | Acquis conforme (code) | — |
| DON-04 (cascade) | Retrait d'action ⇒ retrait du rappel. | FK `ON DELETE CASCADE` ; `deleteAction` capture l'id et émet `cancelIds`. **Le retrait par l'objectif (→ Aucun) supprime aussi par cascade mais n'émet aucune annulation OS** (voir divergence D3). | `inventory_database.dart:468` ; `engine:2241-2255` ; `engine:2333-2341` | Acquis conforme (retrait manuel) ; Défaut de convergence (retrait par objectif) | Effet OS du second cas non observé. |

### DON-06 — Indicateur fiche non consultée (interaction avec les rappels)

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| DON-06 (non levé par cloche) | La cloche, la sous-ligne seule et la notification ne lèvent pas l'indicateur. | « Vu » (bulle) appelle seulement `acknowledgeReminderAttention`. La notification mène à la sous-ligne de l'arbre (`openDetailForAction`), sans `markSheetConsulted`. | `bell:201-219` ; `nav:395-420` ; `tree:322-350` | Acquis conforme (code) | — |
| DON-06 (levé à l'ouverture de fiche) | L'ouverture de la fiche complète lève l'indicateur. | « Consulter » de la bulle ouvre la fiche, dont `initState` lève l'indicateur et acquitte. | `nav:298-308` → `nav:738-762` → `fiche:103-106` | Acquis conforme (code) | — |

### TAC-07 — Trailing `N🔔` (roulette)

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| TAC-07 (présence) | `N🔔` seulement si le rappel est actif. | `activeReminder = reminder != null && reminder.enabled`. | `tree:729-733`, `:1461-1470` | Acquis conforme (code) | — |
| TAC-07 (tap → roulette) | Tap ouvre ✓ · roulette 1..90 · ×. | `onReminderTrailingTap` → `_startReminderIntervalEdit` → `ReminderIntervalEditTrailing` (✓ gauche, roulette 1..90 + legacy, × droite). | `tree:788-793`, `:402-410`, `:1450-1459` ; `lib/app/reminders/reminder_interval_edit_trailing.dart:44-108` | Acquis conforme (code) | Hit-test (V4-16) non observé. |
| TAC-07 (brouillon / ✓ / ×) | ✓ persiste ; × ou abandon ne mutent rien ; pas de validation involontaire. | ✓ → `setReminderInterval` seulement si la valeur change ; × ferme ; un appui sur la ligne pendant l'édition annule ; la ligne n'est pas enveloppée de balayage pendant l'édition. | `tree:417-436`, `:412-415`, `:759-768`, `:1481` | Acquis conforme (code) | — |
| TAC-07 (même éditeur dans la cloche) | Même roulette depuis la bulle. | Même widget, même API moteur. | `bell:694-702`, `:221-250` | Acquis conforme (code) | — |
| TAC-07 (cycle non réintroduit) | Le cycle prédéfini n'a pas d'appelant d'interface. | `cycleReminderInterval` et `quickCycleDays` sans appelant dans `lib/` (code mort). | `engine:2873-2883` ; `models:130-142` | Disposition remplacée/non applicable (code mort résiduel) | Tests unitaires éventuels non examinés. |
| TAC-07 (résidus) | Libellé a11y « Parcourir la fréquence » = résidu. | Toujours dans la sémantique du trailing ; le commentaire de classe dit encore « Tap cycles presets ». | `lib/app/app_strings.dart:47-55` ; `lib/app/tree/tree_trailing_controls.dart:74-77` | Insuffisance d'implémentation (résidu documentaire et a11y, mineur) | — |

### STO-02 — Pas de rappel Stock configurable

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| STO-02 | `reminderEligible=false`, aucune UI de rappel sur un nœud. | `TreeGesturePolicy.reminderEligible` renvoie `false` ; le balayage rappel, le trailing et `ReminderConfigPanel` sont conditionnés par ce prédicat ; `onReminderTrailingTap: null`. | `lib/app/tree/tree_gesture_policy.dart:45` ; `lib/app/inventory_tree_screen.dart:59-60`, `:1707-1730`, `:2837` | Acquis conforme (code) | — |
| STO-02 (code orphelin) | — | `ReminderConfigPanel`, `ReminderDurationControl` (jours/semaines), `ReminderEnabledToggle`, `configureNodeReminder`, `getReminderForNode` : atteignables seulement par ce chemin désactivé. | `panel:20-278` ; `lib/app/reminders/reminder_duration_control.dart` | Disposition remplacée/non applicable (code mort, cf. FIC-05.4, Q5) | — |

### REL-05 — Cloche transversale

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| REL-05 (quatre espaces) | Cloche dans la barre des quatre espaces. | Une seule AppBar dans `MainNavigationScreen`, commune aux quatre onglets. Masquée quand un formulaire est au premier plan (`_spaceHasOverlay`). | `nav:911-930`, `:123-124` | Acquis conforme (code) | Le masquage pendant un formulaire est un choix antérieur, non contredit explicitement par la norme ; signalé. |
| REL-05 (pastille) | Pastille = nombre d'entrées, absente à zéro. | `Badge(isLabelVisible: _bellVisibleCount > 0, label: '$_bellVisibleCount')` ; `_bellVisibleCount = listBellReminders().length`. | `nav:920-928`, `:199-209`, `:273-278` | Acquis conforme (code) | — |
| REL-05 (fraîcheur) | La pastille suit l'ensemble d'attention. | Rafraîchie par `onReminderSurfaceChanged` (toute mutation moteur), par un minuteur sur la prochaine transition (plafond 12 h) et à la reprise. Après un « Vu » natif déjà écrit en SQLite (`sqliteApplied=true`), le drainage ne passe pas par le moteur et ne rafraîchit pas la pastille. | `engine:3328-3329` ; `nav:211-226`, `:184-193` ; `sched:110-129`, `:156-158` | Acquis conforme (code) ; réserve | Hypothèse : pastille momentanément obsolète si « Vu » est tapé dans le volet sans que l'activité passe en pause. Non observé. |

### FIC-04 — Fiche Action : activation et configuration

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| FIC-04.1 (activation dans la fiche) | Activer un rappel depuis la fiche, à la création et à la modification, sans balayage. | **Absent.** Les commandes temporelles s'affichent seulement si `_reminder != null`. En création, `_loadReminder` n'est jamais appelé. Aucun contrôle « activer ». | `fiche:622-660`, `:95-119`, `:173-189` | Évolution approuvée à réaliser | — |
| FIC-04.2 (fréquence 1..90 + legacy) | Roulette 1..90 ; valeur > 90 lisible, non réduite. | `ReminderIntervalDaysSelector` 1..90, ajoute la valeur initiale si > 90. | `lib/app/reminders/reminder_desired_time_selector.dart:64-104` ; `fiche:629-635` | Acquis conforme (code), pour un rappel existant | Le moteur n'impose pas ≤ 90 (borne UI seulement) ; sans effet sur les parcours examinés. |
| FIC-04.3 (heure et minute) | Roulettes 00..23 et 00..59, défaut 08:00. | `ReminderDesiredTimeSelector` (24 et 60 éléments) ; défauts `ReminderDefaults` 8/0. | `reminder_desired_time_selector.dart:11-56` ; `models:123-124` | Acquis conforme (code), pour un rappel existant | — |
| FIC-04.4 (validation / annulation) | Valider inscrit et aligne ; annuler ne modifie rien. | Enregistrer → `configureActionReminder` seulement si jours ou heure ont changé ; fermer → dialogue d'abandon si modifié ; rien n'est écrit avant Enregistrer (sauf « Retirer »). | `fiche:366-391`, `:219-242`, `:345-354` | Acquis conforme (code) | — |
| FIC-04.5 (prochaine occurrence) | Premier matin strictement après ancre + intervalle ; nouvel intervalle ⇒ nouvelle ancre. | Conforme (voir RAP-09). Changer seulement l'heure conserve l'ancre (D4) et **conserve l'acquittement** ; si l'heure est déplacée plus tard le jour même après un acquittement, la case du jour recalculée devient postérieure à l'acquittement et l'attention réapparaît. | `engine:3211-3231` ; `policy:217-241` | Acquis conforme (code) ; Insuffisance d'implémentation (cas limite, voir D4) | Cas limite déduit du calcul, non reproduit. |
| FIC-04.6 (conservation) | Titre, précisions, bien ne réinitialisent pas le rappel. | `updateAction` n'écrit pas le rappel ; reconcile de contenu seulement. Le changement d'objectif garde l'action (et donc le rappel) en place. | `engine:2225-2234`, `:2344-2369` | Acquis conforme (code) | Le titre réécrit par changement d'objectif n'est pas propagé à la notification déjà armée (D3). |
| FIC-04.7 (restitution) | Même configuration sur ligne, fiche, consultation, cloche, notification. | Toutes les surfaces lisent la même ligne `reminders` via le moteur ; la notification reçoit les mêmes libellés (`reminderNotificationPresentation`). | `tree:729-733` ; `fiche:173-189` ; `engine:2565-2657` ; `sched:431-472` | Acquis conforme (code) | Notification réelle non observée. |
| FIC-04.8 (retrait) | « Retirer le rappel » supprime rappel et planification, même avant enregistrement. | `deleteReminder` immédiat → `cancelIds` → annulation native et retrait du volet. | `fiche:191-217`, `:650-659` ; `engine:3049-3058` ; `sched:293-303` ; `kt/ReminderAlarmController.kt:107-119` | Acquis conforme (code) | — |
| FIC-04 (Q5) | Désactiver / réactiver / reporter dans la fiche : non tranché. | Aucune commande dans la fiche. | `fiche:622-660` | Arbitrage ouvert | Non tranché ici. |

### FIC-05 — Sélecteurs de fréquence

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| FIC-05.1 (trailing arbre et cloche) | Roulette inline 1..90. | Présente et atteignable (voir TAC-07). | `tree:1450-1459` ; `bell:694-702` | Acquis conforme (code) | — |
| FIC-05.2 (fiche, y compris à l'activation) | Roulette 1..90 + heure, aussi avant qu'un rappel existe. | Présente seulement si un rappel existe. | `fiche:622` | Évolution approuvée à réaliser (même écart que FIC-04.1) | — |
| FIC-05.3 (cycle) | Remplacé, non réintroduit. | Sans appelant d'interface. | `engine:2873-2883` | Disposition remplacée/non applicable | — |
| FIC-05.4 (panneau jours/semaines) | Inatteignable. | Inatteignable (`reminderEligible ≡ false`). | `panel:220-224` ; `tree_gesture_policy.dart:45` | Disposition remplacée/non applicable (code mort) | — |

### RAP-01 — Récurrence en jours

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-01 (entier ≥ 1, défaut 7) | Intervalle entier ≥ 1, défaut 7 à l'activation. | `initialIntervalDays = 7` ; refus < 1 au moteur. | `models:120-122` ; `engine:3139-3145`, `:3199-3205` | Acquis conforme (code) | — |
| RAP-01 (premier avis après intervalle complet) | Premier avis après un intervalle complet, au matin. | `firstDueAfterActivation` = `nextMorningAfter(ancre + N jours)`. | `policy:36-55`, `:9-33` | Acquis conforme (code) | — |
| RAP-01 (nouvel intervalle ⇒ nouvelle ancre) | Changer l'intervalle pose une ancre et recalcule. | `resetAnchor = intervalChanged || reactivating` ; efface aussi report et acquittement ; reconcile. | `engine:3207-3231`, `:2861-2867` | Acquis conforme (code) | Conséquence : changer la fréquence depuis la bulle retire l'entrée (nouvelle ancre, plus de case due). Cohérent avec la norme, non décrit explicitement. |
| RAP-01 (pas de rattrapage) | Une seule attention, pas de file. | `latestDueOccurrenceAt` renvoie une seule case ; `nextDueOnGrid` saute les cases passées. | `policy:181-214`, `:62-78` | Acquis conforme (code) | — |
| RAP-01 (activation fiche) | L'activation peut venir de la fiche. | Absente (voir FIC-04.1). | `fiche:622` | Évolution approuvée à réaliser | — |
| RAP-01 (legacy > 90) | Conservée jusqu'à nouvelle validation. | Roulettes ligne et fiche gardent la valeur initiale > 90 ; aucune réduction automatique. | `reminder_interval_edit_trailing.dart:45-54` ; `reminder_desired_time_selector.dart:83-94` | Acquis conforme (code) | — |

### RAP-02 — Report en minutes

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-02 (presets, journée civile) | 5/10/15/30/60 ; refus si la reprise passe minuit. | Presets identiques en Dart et Kotlin ; presets franchissant minuit non proposés ; refus côté moteur et natif. | `models:127` ; `policy:113-138` ; `kt/ReminderPolicyClock.kt:118-126` ; `kt/ReminderSnoozeActivity.kt:39-69` ; `kt/ReminderInterventionHandler.kt:128-131` | Acquis conforme (code) | — |
| RAP-02 (orthogonalité) | Ne change ni intervalle ni ancre ; n'acquitte pas. | Seul `snooze_until` est écrit (Dart et pont SQLite). | `engine:2910-2941`, `:3010-3047` ; `kt/ReminderSqliteBridge.kt:87-101` | Acquis conforme (code) | Le pont natif ne vérifie ni `enabled` ni la cible action (le Dart le fait au drainage seulement si l'écriture native a échoué). |
| RAP-02 (masquage puis reprise) | Hors attention pendant le report ; reprise avec alerte sensorielle. | `latestDueOccurrenceAt` = null pendant le report ; alarme armée à `snooze_until` ; à l'échéance, notification avec alerte. | `policy:192-194`, `:93-96` ; `kt/ReminderAlarmController.kt:321-371`, `:406-418` | Acquis conforme (code) | Alerte réelle non observée. |
| RAP-02 (surface notification) | Action « Reporter » de la notification. | Bouton → `ReminderActionReceiver` (broadcast) → `startActivity(ReminderSnoozeActivity)`. Avec `targetSdk = 36`, lancer une activité depuis un receiver déclenché par une action de notification relève des restrictions de « trampoline » d'Android 12+. | `kt/ReminderAlarmController.kt:508-519` ; `kt/ReminderActionReceiver.kt:28-37` ; `android/app/build.gradle.kts:30` | Non qualifié (nécessite appareil ; risque de blocage, voir D2) | Hypothèse non démontrée ; « tap réel » jamais qualifié (V4-RAP-04-C4 §71, V4-REF-05 l.152). |
| RAP-02 (pas de Reporter dans la bulle) | Absent de la bulle. | Absent. | `bell:703-786` | Acquis conforme (code) | — |
| RAP-02 (in-app) | Q5. | `snoozeReminder` n'a d'appelant d'interface que `ReminderConfigPanel`, inatteignable. | `panel:123-149` | Arbitrage ouvert (Q5) | — |
| RAP-02 (legacy jours) | Reports en jours conservés jusqu'à échéance. | Aucune réécriture de `snooze_until` existant hors nouvelle action. | `engine:2905-2909` | Acquis conforme (code) | — |

### RAP-03 — Axes orthogonaux

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-03 | Effacement ≠ acquittement ; Consulter/Vu acquittent ; Reporter diffère. | Vu (bulle, notification) et ouverture de fiche acquittent ; Reporter n'écrit que `snooze_until` ; l'effacement du volet n'a aucun effet SQLite et la notification est restaurée en silence à la reprise. **Consulter depuis la notification n'acquitte pas** (D1). | `engine:2947-2995` ; `fiche:106` ; `kt/ReminderInterventionHandler.kt:19-111`, `:176-215` ; `sched:399-412` | Acquis conforme (code) sauf Défaut d'intégration (Consulter notification, D1) | — |

### RAP-04 — Cloche

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-04.1 (visibilité) | Activé, cible admissible, hors report, dû et non acquitté ; pas de plafond d'âge ; une ligne par rappel. | `listBellReminders` filtre par `needsAttention` (activé, admissible, hors report, `latestDue > ack`) ; aucune référence à J0–J2 ; une entrée par ligne `reminders`. | `engine:2565-2621` ; `policy:217-241` ; `engine:3266-3290` | Acquis conforme (code) | Tests C2 cités par la norme non exécutés ici. |
| RAP-04 (J0–J2 non filtrant) | J0–J2 n'exclut plus. | `isDrawerOccurrenceVisible` conservé mais sans appelant dans `lib/`. Un commentaire obsolète mentionne encore « J0–J2 window ». | `policy:259-270` ; `nav:359-360` | Disposition remplacée/non applicable (résidu) | — |
| RAP-04.2 (acquittement) | Consulter/Vu retirent ; ouvrir/fermer la bulle n'acquitte pas. | Ouverture/fermeture : `listBellReminders` seulement. Vu → acquittement → reconcile → retrait. Consulter (bulle) → fiche → acquittement. | `nav:268-295` ; `bell:201-219` ; `nav:298-308` | Acquis conforme (code) | — |
| RAP-04.3 (report) | Masque sans acquitter. | Conforme (voir RAP-02). | `policy:192-194` | Acquis conforme (code) | Surface in-app = Q5. |
| RAP-04.4 (récurrence indépendante) | Affichage sans effet sur intervalle/ancre. | Aucune écriture de récurrence dans les chemins d'affichage. | `engine:2565-2718` | Acquis conforme (code) | — |
| RAP-04.5 (notification séparée) | Effacer la notification n'acquitte pas et ne retire pas l'entrée. | Conforme. | `sched:399-412` | Acquis conforme (code) | — |
| RAP-04.6 (libellés d'âge) | Aujourd'hui / Hier / Avant-hier / libellé sobre ; informatifs. | « Aujourd'hui », « Hier », « Avant-hier », « Échu » + « prochain dans… ». | `lib/app/app_strings.dart:119-138` ; `panel:474-485` | Acquis conforme (code) | — |
| RAP-04.7 (pastille) | Nombre d'entrées visibles. | Voir REL-05. | `nav:199-209` | Acquis conforme (code) | — |
| RAP-04.8 (bulle) | Vu et Consulter ; pas de Reporter ; configuration conservée. | Conforme ; « Consulter » est le bouton crayon (sémantique « Consulter »). | `bell:753-786` | Acquis conforme (code) | — |
| RAP-04 (règle « dernière due ») | L'échéance affichée est la dernière due, non la prochaine. | `occurrenceDue = latestDueOccurrenceAt`. | `engine:2590-2602` | Acquis conforme (code) | — |
| RAP-04 (exceptions) | Cible inactive ou rappel nœud : non listé. | `_isReminderEffectivelySchedulable` exige une cible active ; nœud ⇒ `false`. | `engine:3266-3290` | Acquis conforme (code) | — |

### RAP-05 — Notifications Android

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-05 (canal) | `inventory_reminders_v3`, HIGH. | Créé HIGH, vibration, son par défaut, écran verrouillé public ; canaux v1/v2 supprimés. | `kt/ReminderAlarmController.kt:35-67`, `:583-592` ; `sched:41` | Acquis conforme (code) | Réglages réels de l'appareil non observés. |
| RAP-05 (ongoing, groupe) | Persistante, groupée. | `setOngoing(true)`, `setAutoCancel(false)`, groupe et résumé (`ReminderAttentionGroup`). | `kt/ReminderAlarmController.kt:491-494`, `:533-537` ; `kt/ReminderAttentionGroup.kt:118-145` | Acquis conforme (code) | Android 14+ rend les notifications ongoing effaçables par l'utilisateur ; couvert par la restauration silencieuse. |
| RAP-05 (actions) | Consulter / Reporter / Vu. | Trois actions présentes. Vu : traitement direct dans le receiver (pas d'activité). Consulter et Reporter : activité lancée depuis un receiver. | `kt/ReminderAlarmController.kt:495-531` ; `kt/ReminderActionReceiver.kt:21-40` | Acquis (Vu) ; Non qualifié (Consulter, Reporter : D2) | — |
| RAP-05 (alarme exacte + repli) | Exacte si autorisée, sinon inexacte. | `canScheduleExactAlarms` → `setExactAndAllowWhileIdle`, sinon `setAndAllowWhileIdle` ; `SCHEDULE_EXACT_ALARM` déclarée ; aucune demande forcée (réglage ouvrable). | `kt/ReminderExactAlarmScheduler.kt:21-66` ; `AndroidManifest.xml:13` | Acquis conforme (code) | Livraison réelle non qualifiée. |
| RAP-05 (permissions) | Autorisations OS demandées. | `POST_NOTIFICATIONS` demandée au démarrage (Android 13+). | `app:70` ; `kt/ReminderMethodChannel.kt:37-63` ; `AndroidManifest.xml:5` | Acquis conforme (code) | — |
| RAP-05 (overlay / FSI) | Overlay conditionnel ; FSI non retenue. | Overlay via `SYSTEM_ALERT_WINDOW` volontaire ; aucun FSI posté (`useFullScreenIntent=false` sur les chemins réels ; permission déclarée « diagnostic »). | `AndroidManifest.xml:8-11` ; `kt/ReminderAlarmController.kt:546` | Acquis conforme (code) | — |
| RAP-05 (payload, tap) | Payload `reminder_id` ; tap → fiche. | Payload `reminder_id=…;target_kind=…;target_id=…` ; le tap sur le corps lance `MainActivity` avec `reminder_id` → Dart → **sous-ligne de l'arbre, non la fiche** (D1). | `sched:453-455` ; `kt/ReminderAlarmController.kt:466-479` ; `MainActivity.kt:332-383` ; `nav:315-334` | Défaut d'intégration (D1) | — |

### RAP-06 — Activation arborescente

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-06 (balayage → 7 j, 08:00) | Balayage gauche→droite sur une feuille : rappel 7 j à 08:00, puis `N🔔`. | Troisième case du balayage « Activer le rappel » → `configureActionReminder(7, enabled: true)` → insertion à 08:00 → reconcile → recharge → `N🔔`. | `tree:1494-1510`, `:786-787`, `:257-279` ; `engine:2805-2848`, `:3131-3187` | Acquis conforme (code) | Geste non observé. |
| RAP-06 (fiche cohérente) | La fiche montre ensuite la même configuration. | La fiche charge le rappel existant (7 j, 08:00). | `fiche:173-189` | Acquis conforme (code) | — |
| RAP-06 (rappel déjà actif) | — | Balayage sans effet et sans message. | `tree:260-261` | Acquis conforme (code) ; remarque ergonomique | — |
| RAP-06 (pas seule porte) | Le balayage ne doit pas être la seule porte d'activation. | C'est la seule porte effective (fiche absente). | `fiche:622` | Évolution approuvée à réaliser (FIC-04) | — |

### RAP-07 — Acquittement

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-07 (Consulter = fiche) | Ouverture effective de la fiche ⇒ acquittement. | Bulle : oui. Arbre (« modifier » depuis la sous-ligne) : oui, même fiche. **Notification (bouton Consulter ou tap corps) : pas de fiche, pas d'acquittement, notification conservée** (D1). | `nav:298-308` ; `fiche:106` ; `nav:315-334`, `:395-420` ; `tree:322-350` ; `sched:147-149` ; `kt/ReminderInterventionHandler.kt:176-215` | Acquis conforme (bulle, arbre) ; Défaut d'intégration (notification) | — |
| RAP-07 (Vu) | Acquittement explicite sans fiche. | Bulle : `acknowledgeReminderAttention`. Notification : pont SQLite + file durable + retrait + réarmement. | `bell:201-219` ; `kt/ReminderInterventionHandler.kt:19-111` ; `sched:110-129` | Acquis conforme (code) | Tap réel non observé. |
| RAP-07 (n'éteint pas le rappel) | Pas de désactivation ; nouvelle case = nouvelle attention. | Seul `acknowledged_occurrence_at` est écrit ; `needsAttention` compare la case courante à l'acquittement. | `engine:2978-2986` ; `policy:238-240` | Acquis conforme (code) | — |
| RAP-07 (retrait des surfaces) | Consulter/Vu retirent cloche et notification. | Après acquittement Dart : reconcile → `cancel` natif (retire le volet) → réarmement sans présentation. | `engine:2990` ; `sched:313-331`, `:414-429` ; `kt/ReminderAlarmController.kt:107-119` | Acquis conforme (code) | — |
| RAP-07 (démarrage ≠ acquittement) | Ouverture à froid sans fiche n'acquitte pas. | Le démarrage draine et reconcile sans acquitter (sauf « Vu » en file). | `app:69-75` | Acquis conforme (code) | — |

### RAP-08 — Bulle

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-08 (géométrie) | Ancrée (caret), sans voile, ≤ ½ écran − caret. | Caret peint, zone de capture transparente, budget `0.5 × hauteur − caret`, unités entières. | `bell:51-55`, `:320-367`, `:477-487` ; `nav:989-997` | Acquis conforme (code) | Rendu non observé. |
| RAP-08 (sous-lignes déployées) | Déployées à l'ouverture. | Ensemble replié initialement vide. Démarrer une édition replie la sous-ligne et elle reste repliée après ✓/× (Vu et Consulter alors masqués jusqu'à un appui moyen). | `bell:60`, `:132-137`, `:170-183` | Acquis conforme (code) ; remarque ergonomique | — |
| RAP-08 (composition) | Ligne = drapeau + titre + (bien) + `N🔔` ; sous-ligne = origine · précisions · décompte. | Conforme via `ActionConsultationBody` partagé avec l'arbre. | `bell:646-716`, `:731-747` ; `lib/app/actions/action_consultation_body.dart:41-79` | Acquis conforme (code) | — |
| RAP-08 (commandes) | Vu / Consulter / crayon ; édition inline ; fermer = `cancelPendingEdit`. | Vu (texte) et Consulter (icône crayon) ; édition via `N🔔` ; fermeture annule le brouillon. | `bell:753-786`, `:75-86` ; `nav:283-295` | Acquis conforme (code) | « Consulter » et « crayon » sont un seul contrôle ; la norme peut être lue comme trois. Non bloquant. |
| RAP-08 (pas de Reporter ; sections) | Pas de Reporter ; sections Aujourd'hui / Rappels précédents. | Conforme ; tri aujourd'hui puis plus récents. | `bell:257-301` ; `engine:2604-2619` | Acquis conforme (code) | — |

### RAP-09 — Heure souhaitée et ancrage

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-09 (08:00, roulettes) | Défaut 08:00 ; roulettes h/min en fiche. | Conforme pour un rappel existant. | `models:123-124` ; `fiche:637-648` | Acquis conforme (code) | — |
| RAP-09 (ancre, première échéance) | Activation ⇒ `anchor_at` ; premier matin strictement après ancre + intervalle. | `anchorAt = clock()` à l'insertion et à la réactivation ; `nextMorningAfter` renvoie le lendemain si l'instant égale le matin. | `engine:3166-3178` ; `policy:22-33`, `:36-55` | Acquis conforme (code) | — |
| RAP-09 (parité Dart/Kotlin) | Même grille des deux côtés. | `ReminderPolicyClock` reproduit `nextMorningAfter`, `firstDueAfterActivation`, `nextDueOnGrid`, `latestDueOccurrenceAt`, `notificationIdFor`. | `kt/ReminderPolicyClock.kt:16-150` | Acquis conforme (code) | Parité non testée ici. |
| RAP-09 (changer l'heure) | Changer l'heure aligne la prochaine occurrence. | L'ancre est conservée, la grille recalculée ; cas limite de réapparition (D4). | `engine:3211-3231` | Insuffisance d'implémentation (cas limite) | — |

### RAP-10 — Désactivation et retrait

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-10 (retrait fiche) | Suppression immédiate + annulation OS. | Conforme (FIC-04.8). | `fiche:191-217` ; `engine:3049-3058` | Acquis conforme (code) | — |
| RAP-10 (désactivation) | `enabled=false` sans suppression : Q5. | `setReminderEnabled` sans appelant d'interface ; `ReminderEnabledToggle` seulement dans le panneau inatteignable. | `engine:2885-2903` ; `panel:198-202` | Arbitrage ouvert (Q5) | — |
| RAP-10 (réactivation par balayage) | 7 j + nouvelle ancre. | Rappel désactivé + balayage → `configureActionReminder(7, true)` → `reactivating` ⇒ nouvelle ancre. | `tree:260-266` ; `engine:3209-3212` | Acquis conforme (code) | État « désactivé » inatteignable par l'interface. |
| RAP-10 (cascade) | Retrait d'action ⇒ retrait du rappel et de la planification. | Manuel : conforme. Par objectif → Aucun : rappel supprimé en base, planification OS non annulée (D3). | `engine:2241-2255` ; `engine:2333-2341` | Acquis conforme (manuel) ; Défaut de convergence (objectif) | — |

### RAP-11 — Occurrences et décomptes

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-11 | Libellés de décompte sans calendrier ; une attention à la fois. | Bulle : âge + « prochain dans… » ; arbre : « Pertinent · prochain… » / « Prochain… » / « Reporté… ». Aucune date absolue. | `app_strings.dart:98-158` ; `panel:363-505` | Acquis conforme (code) | Après un acquittement, l'arbre affiche encore « Pertinent » (`isBellRelevant`, persistant). Le contrat §10.1 laisse cet alignement à l'intégration ; réserve, pas un écart. |

### RAP-12 — Replanification et réconciliation

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| RAP-12 (mutation ⇒ recalcul) | Toute mutation de rappel recalcule la prochaine case. | `configure*`, `setReminderInterval`, `setReminderEnabled`, `snooze*`, `acknowledge*`, `deleteReminder`, `updateAction` (titre), `renameNode` émettent reconcile/cancel. **Exceptions** : `_syncObjectiveActions` (suppression ou réécriture de titre) et `updateAndOptionallyMove` (renommage par la fiche Biens) n'émettent rien. | `engine:3312-3330`, `:1568-1588`, `:2225-2234` ; `engine:1505`, `:2324-2374` | Acquis conforme (code) ; Défaut de convergence (D3) | — |
| RAP-12 (après restauration) | `cancelAll` + reconcile. | `_onInventoryRestored` : `cancelAll` puis `reconcileAll`. | `app:120-126` ; `nav:228-239` | Acquis conforme (code) | — |
| RAP-12 (démarrage à froid) | Recalcul sans écrire de fréquence. | Drainage des interventions puis `reconcileAll` (lecture seule de la récurrence). | `app:69-75` ; `sched:333-348` | Acquis conforme (code) | — |
| RAP-12 (reprise à chaud) | — | Drainage + restauration silencieuse des attentions ; pas de `reconcileAll`. | `nav:184-193` | Acquis conforme (code) | Une alarme orpheline (D3) survit jusqu'au prochain démarrage à froid. |
| RAP-12 (boot, heure, fuseau) | Réarmement sans Flutter. | `ReminderLifecycleReceiver` → `rescheduleAllFromStore` (BOOT, MY_PACKAGE_REPLACED, TIME_SET, TIMEZONE_CHANGED, permission exacte). | `kt/ReminderLifecycleReceiver.kt:15-33` ; `AndroidManifest.xml:83-94` | Acquis conforme (code) | — |
| RAP-12 (récurrence autonome) | Prochaine case armée à chaque tir, sans horizon. | `onAlarmFired` présente puis `advanceAfterDelivery` + `scheduleAlarm`. Le tir ne relit pas SQLite (projection technique seulement). | `kt/ReminderAlarmController.kt:321-371`, `:373-425` | Acquis conforme (code) | Conforme au contrat §5.2 ; rend D3 visible. |

### NAV-03 — Navigation rappel → fiche

| ID (disposition) | Attendu | Constaté | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|
| NAV-03 (depuis la cloche) | Ouvre la fiche ; acquitte. | `_openActionFicheFromBell` → `_startActionEdit` → `ActionCreationScreen(existing)` → acquittement. | `nav:1007-1012`, `:298-313`, `:738-762` ; `fiche:106` | Acquis conforme (code) | — |
| NAV-03 (depuis la notification) | Ouvre la fiche ; acquitte si Consulter. | `openedFromNotification` / `consumePending` → `_openReminderFromNotification` → `_navigateToBellEntry` → `openDetailForAction` : bascule sur Actions, ouvre la **sous-ligne** de l'action et la fait défiler. Commentaire du code : « no métier side effect ». | `sched:75-91`, `:162-168` ; `app:74-79` ; `nav:153-162`, `:315-334`, `:395-420` ; `tree:322-350` | Défaut d'intégration (D1) | — |

---

## 2. Divergences

### D1 — « Consulter » depuis la notification n'ouvre pas la fiche et n'acquitte pas

- **Exigences :** RAP-07, NAV-03, RAP-03 ; contrat §4.9, §4.10 et §10.1 (« ouverture effective de la fiche … depuis la cloche, une notification (Consulter) … acquitte »).
- **Attendu :** le bouton Consulter, ou le tap sur le corps, ouvre la fiche Action, ce qui acquitte l'attention et retire la notification et l'entrée de la cloche.
- **Constaté :** le natif met en file une intervention `consult` (`sqliteApplied=false`), ne retire pas la notification et lance `MainActivity` avec `reminder_id`. Côté Dart, le drainage ignore `consult` (`break`, en supposant que l'ouverture de la fiche acquittera). La navigation (`_navigateToBellEntry` → `openDetailForAction`) ouvre la sous-ligne de l'arbre, pas la fiche. Résultat : pas d'acquittement, la notification ongoing reste, l'entrée reste dans la cloche. La fiche, et donc l'acquittement, n'arrivent que si l'utilisateur tape ensuite « modifier » dans la sous-ligne.
- **Conditions :** toute notification réelle d'un rappel d'action, démarrage à chaud ou à froid.
- **Preuve :** lecture de code. `kt/ReminderInterventionHandler.kt:176-215` (pas de `dismissAttentionPresentation`) ; `sched:147-149` ; `nav:315-334`, `:395-420` ; `tree:322-350`. Les rapports V4-RAP-04-C2 (l.18) et C4 (l.17) décrivent un parcours « notification → fiche → acquittement » que le code ne réalise pas.
- **Cause :** **démontrée** par lecture. La notification réutilise le parcours de localisation dans l'arbre (V4-05), pas celui de la bulle (`_openActionFicheFromBell`).
- **Régression ?** Non établie. `git log -S` montre que la notification passe par `_navigateToBellEntry` depuis `069d6f1`. Aucun état antérieur où elle ouvrait la fiche n'a été trouvé. C'est un écart entre rapports et code, et entre norme et code.
- **Interdépendances :** DON-06 (la sous-ligne ne lève pas l'indicateur, ce qui est cohérent) ; RAP-04 (la pastille reste) ; RAP-05 (notification ongoing persistante) ; D2.
- **Gravité :** élevée pour le parcours notification. Prise de connaissance non aboutie et notification persistante tant que l'utilisateur ne fait pas « Vu » ou n'ouvre pas la fiche.

### D2 — Consulter et Reporter (notification) lancent une activité depuis un BroadcastReceiver (risque de trampoline)

- **Exigences :** RAP-02 (« Report depuis la notification » = seule surface atteignable), RAP-05, RAP-07.
- **Attendu :** taper Reporter ouvre le choix des minutes ; taper Consulter ouvre Inventory.
- **Constaté :** les deux actions sont des `PendingIntent.getBroadcast` vers `ReminderActionReceiver`, qui appelle `startActivity` (`ReminderSnoozeActivity`, ou `MainActivity` via `handleConsult`). `targetSdk = 36`.
- **Conditions :** Android 12+ (le Motorola de référence est probablement concerné ; version non vérifiée ici).
- **Preuve :** `kt/ReminderAlarmController.kt:495-531`, `:562-579` ; `kt/ReminderActionReceiver.kt:25-37` ; `kt/ReminderInterventionHandler.kt:206-213` ; `android/app/build.gradle.kts:30`.
- **Cause :** **hypothèse.** Les restrictions de « notification trampoline » d'Android 12+ bloquent le lancement d'une activité depuis un receiver déclenché par une notification, pour une application qui cible API 31+. Effet probable : Reporter sans effet visible, Consulter sans ouverture (l'intervention `consult` reste en file et sera ignorée). Les exemptions possibles (par exemple une fenêtre visible ou l'overlay) ne sont pas établies. Le chemin overlay (`ReminderOverlayBanner`) n'est pas concerné de la même façon.
- **Interdépendances :** si l'hypothèse se vérifie, RAP-02 n'a **aucune** surface atteignable (la surface in-app relève de Q5), sans que cela tranche Q5.
- **Gravité :** potentiellement élevée ; **Non qualifié**. À vérifier sur appareil réel (logcat « trampoline » / « Indirect notification activity start »). « Tap réel » jamais qualifié (V4-RAP-04-C4 l.71 ; V4-REF-05 l.152).

### D3 — Mutations hors API de rappel qui n'émettent pas de réconciliation (objectif, renommage par fiche Biens)

- **Exigences :** RAP-12 (« toute mutation rappel → recalcul »), RAP-10 (cascade + annulation OS), FIC-04.6 et FIC-04.7 (même libellé sur toutes les surfaces).
- **Attendu :** quand une action à rappel est supprimée parce que l'objectif repasse à Aucun (ou à cause d'un conflit d'objectif), la planification et la notification sont annulées et la pastille est rafraîchie. Quand le titre de l'action ou le nom du bien change par ces chemins, le contenu de la notification est réaligné.
- **Constaté :** `updateAndOptionallyMove` → `_syncObjectiveActions` supprime l'action (le rappel part par cascade) ou réécrit son titre, sans `ReminderScheduleRequest` ni `onReminderSurfaceChanged`. `updateAndOptionallyMove` ne reconcile pas non plus un renommage du bien (contrairement à `renameNode`). Le tir natif ne relit pas SQLite : l'alarme orpheline reste armée dans la projection et peut présenter, à la prochaine case, une notification pour un rappel supprimé, avec l'ancien titre. Le nettoyage n'a lieu qu'au prochain démarrage à froid (`reconcileAll`) ou à la restauration.
- **Conditions :** fiche Biens d'un bien dont l'action d'objectif porte un rappel actif ; passage à Aucun, changement d'objectif, ou renommage du bien.
- **Preuve :** `engine:1459-1527` (appel `:1505`), `:2324-2374` ; comparaison avec `engine:2241-2255` (`deleteAction`) et `:1568-1588` (`renameNode`) ; `kt/ReminderAlarmController.kt:321-371`.
- **Cause :** absence d'émission **démontrée** par lecture ; effet OS (notification fantôme, ancien titre) = **hypothèse** forte, non observée.
- **Interdépendances :** BIE-03 (changement d'objectif en place) ; RAP-04 (pastille obsolète jusqu'au prochain rafraîchissement ; la membership elle-même reste juste, car calculée depuis SQLite) ; RAP-05.
- **Gravité :** moyenne. Notification possible pour une intention supprimée ; contenu obsolète.

### D4 — Changer seulement l'heure conserve l'acquittement, ce qui peut refaire apparaître l'attention du jour

- **Exigences :** RAP-07 (une attention acquittée ne revient qu'avec une nouvelle case) ; FIC-04.4 et FIC-04.5.
- **Attendu :** un réglage d'heure n'invente pas une nouvelle attention pour une case déjà acquittée.
- **Constaté :** `_mutateReminderRow` conserve ancre, report et acquittement quand seule l'heure change (D4 interne). `needsAttention` compare la case recalculée à l'acquittement. Exemple : case du jour à 08:00 acquittée, heure passée à 09:00 à 10:00 ; la case du jour devient 09:00 > 08:00 ⇒ l'attention réapparaît (cloche et restauration silencieuse dans le volet).
- **Conditions :** acquittement puis déplacement de l'heure plus tard dans la même journée, après la nouvelle heure.
- **Preuve :** `engine:3211-3231` ; `policy:217-241`.
- **Cause :** **démontrée** par calcul sur le code ; non reproduite.
- **Gravité :** faible (cas limite).

### Réserves non bloquantes (sans écart normatif établi)

- **Pastille après « Vu » natif** (`sqliteApplied=true`) : pas de rafraîchissement immédiat si l'activité ne passe pas en pause (`sched:110-158`). Hypothèse.
- **Libellé « Pertinent » persistant** dans l'arbre après acquittement (`policy:153-175`). Alignement laissé à l'intégration par le contrat §10.1.
- **Bulle :** la sous-ligne reste repliée après une édition, ce qui masque Vu et Consulter jusqu'à un appui moyen (`bell:170-183`).
- **Balayage sur un rappel déjà actif :** sans effet ni message (`tree:260-261`).
- **Cloche masquée** pendant un formulaire au premier plan (`nav:911`).
- **Code mort et résidus :** `cycleReminderInterval`, `quickCycleDays`, `setReminderEnabled` (sans appelant d'interface), `ReminderConfigPanel`, `ReminderDurationControl`, `ReminderEnabledToggle`, `configureNodeReminder`, `isDrawerOccurrenceVisible`, `AppStrings.reminderConsultationLabel` ; libellé a11y « Parcourir la fréquence » ; commentaires obsolètes (`tree_trailing_controls.dart:74-77` « Tap cycles presets », `nav:359-360` « J0–J2 window »). Le retrait éventuel n'est pas engagé ici (Q5 pour le panneau).

---

## 3. Chaîne programmation → présentation → acquittement (synthèse)

1. **Activation.** La seule porte effective est le balayage gauche→droite d'une feuille Action (`tree:1505-1509` → `:257-279`), qui écrit `configureActionReminder(7, enabled)` (`engine:2805-2848`). Insertion : `anchor_at = now`, 08:00 (`engine:3131-3187`). La fiche ne permet pas d'activer (FIC-04.1 restant à réaliser). Ajustements possibles : roulette `N🔔` (ligne et bulle → `setReminderInterval`), fiche (jours, heure, minute → `configureActionReminder`). Un nouvel intervalle pose une nouvelle ancre et efface report et acquittement ; l'heure seule conserve l'ancre.
2. **Persistance → planification.** Chaque mutation passe par `_emitReminderSchedule` (`engine:3312-3330`) → `ReminderScheduler.handle` (`app:55-58`, `sched:275-291`) → `reconcileReminder` : `cancel` natif puis `upsert` avec `nextDue` (policy) et `presentSilently = needsAttention` (`sched:313-331`, `:414-429`) → `ReminderAlarmController.upsertAndSchedule` → alarme exacte si autorisée, sinon inexacte (`kt/ReminderExactAlarmScheduler.kt:34-66`). Projection `SharedPreferences` ; réarmement au boot, au changement d'heure ou de fuseau (`kt/ReminderLifecycleReceiver.kt`). Réconciliation globale au démarrage à froid et après restauration (`app:72-73`, `:120-123`). Exceptions : D3.
3. **Échéance.** `ReminderAlarmReceiver` → `onAlarmFired` : notification HIGH, ongoing, groupée, avec Consulter / Reporter / Vu et alerte sensorielle selon le plan adaptatif, puis armement de la case suivante (`kt/ReminderAlarmController.kt:321-371`). Récurrence autonome sans Flutter.
4. **Présentation in-app.** `listBellReminders` (activé, admissible, hors report, dernière case due > acquittement, sans plafond d'âge, une entrée par rappel ; `engine:2565-2621`) alimente la pastille chiffrée (`nav:199-209`, `:920-928`) et la bulle (sections, libellés d'âge, Vu / Consulter, roulette, pas de Reporter ; `bell`). Rafraîchissement par les mutations, par un minuteur de transition et à la reprise ; restauration silencieuse du volet à la reprise (`nav:184-193`).
5. **Acquittement.**
   - Bulle « Vu » → `acknowledgeReminderAttention` → reconcile (retire le volet) → rechargement.
   - Bulle « Consulter » → fiche → acquittement dans `initState` (`fiche:106`).
   - Notification « Vu » → pont SQLite + file durable + retrait + réarmement, puis drainage Dart.
   - Notification « Reporter » → activité de choix des minutes → `snooze_until` (pont + file) → masquage, puis reprise avec alerte. Atteignabilité réelle non qualifiée (D2).
   - Notification « Consulter » ou tap sur le corps → Inventory → **sous-ligne de l'arbre, sans acquittement ni retrait** (D1).
   - L'effacement du volet n'a aucun effet métier.
   - Récurrence (`interval_days`, `anchor_at`) inchangée par tous ces chemins.
6. **Fin de vie.** « Retirer le rappel » (fiche) et la suppression manuelle d'action annulent correctement. La suppression par objectif n'annule pas l'OS (D3). Désactiver, réactiver ou reporter dans l'application : Q5 (aucune surface).

---

## 4. Confrontation Annexe A (revérifiée, non reconduite)

| Ligne Annexe A | Vérification D | Écart |
|---|---|---|
| `reminder via _ix` / `openReminderEditor isAction` | Présent (`tree:405`) | — |
| N🔔 si rappel actif | Confirmé (`tree:731-733`) | — |
| Temporalité fiche si un rappel existe ; pas d'activation | Confirmé (`fiche:622`) | — |
| Report minutes UI : presets « Intégré » | Presets présents dans `ReminderSnoozeActivity` (notification) et dans le panneau orphelin. Atteignabilité réelle : Non qualifiée (D2) | Nuance |
| reminderEligible nœuds `false` | Confirmé | — |
| Cycle sans appelant d'interface | Confirmé | — |
| Pastille `Badge` = `_bellVisibleCount` | Confirmé | — |
| Bulle sans Reporter | Confirmé | — |
| Désactiver / snooze in-app inatteignable (Q5) | Confirmé | — |
| — (absent de l'annexe) | Consulter depuis la notification → sous-ligne, sans acquittement | **D1, nouveau** |
| — (absent) | Trampoline d'activité pour Consulter / Reporter | **D2, nouveau (hypothèse)** |
| — (absent) | Pas d'annulation OS par le chemin objectif / fiche Biens | **D3, nouveau** |

## 5. Arbitrages ouverts concernés (non tranchés)

**Q5** (désactivation, réactivation, report in-app ; voir aussi la conséquence de D2 sur RAP-02). Q6, OUV-* : hors périmètre.

## 6. Actualisations documentaires suggérées (non réalisées)

- Annexe A : ajouter D1, D2 (à qualifier) et D3.
- Les rapports historiques V4-RAP-04-C2 (l.18) et C4 (l.17) ne sont pas à réécrire. L'écart avec le code est consigné ici.

## 7. Verdict

- **Socle temporel** (policy Dart/Kotlin, ancre, grille, pas de rafale), **cloche** (visibilité G, pastille, bulle Vu/Consulter sans Reporter), **roulette `N🔔`**, **fiche d'un rappel existant**, **retrait** et **réconciliation** au démarrage et à la restauration : **acquis conformes au niveau du code**.
- **Écart normatif connu :** FIC-04.1 et FIC-05.2 (activation dans la fiche), **évolution approuvée restant à réaliser**.
- **Défauts démontrés par lecture :** D1 (notification → pas de fiche ni d'acquittement), D3 (réconciliation manquante sur les chemins objectif et fiche Biens), D4 (cas limite d'heure).
- **Non qualifié, risque élevé :** D2 (trampolines Consulter / Reporter sous Android 12+).
- **Aucune** qualification technique exécutée, **aucune** observation sur appareil, **aucune** réception.
