# V4-04-C1 — Livraison applicative et consolidation de la planification des rappels

**Date :** 5 décembre 2026  
**Base :** V4-04 `2.0.0+4105` (non installé) · appareil `2.0.0+4104` / Motorola **6104** · SQLite **20** · sauvegarde format **2** / données **6**  
**Livré / installé :** `2.0.0+4107` · Motorola arm64 **6107**  
**APK :** `dist/android/inventory-v4-04-c1-livraison-planification-2.0.0+4107-arm64-debug.apk`  
**Plugin :** `flutter_local_notifications` **18.0.1**

---

## 1. Cause démontrée de l’incompatibilité de signature

| Artefact | Certificat | SHA-1 |
|---|---|---|
| Application installée (6104→6106/6107) | Android Debug (`CN=Android Debug`) | `f8e66929…` (PackageSignatures `[c7f5e02f]`) |
| APK V4-04 `app-arm64-v8a-release.apk` (+4105) | Release `CN=Inventory V1, O=ComeToM3` | `39e630af…` |
| APK C1 debug arm64 (+4106/+4107) | Android Debug (identique à l’installée) | `f8e66929…` |

**Cause :** V4-04 a produit un APK **release** (keystore applicatif) alors que les livraisons Motorola récentes (V4-03-C*) sont des APK **debug** signés avec le keystore de débogage. `adb install -r` refuse le remplacement (`INSTALL_FAILED_UPDATE_INCOMPATIBLE`). Aucune clé n’a été modifiée.

---

## 2. Solution d’installation

- Processus repris : `flutter build apk --debug --split-per-abi` (convention V4-03).
- Installation : `adb install -r` uniquement (pas de `flutter install`, pas de désinstallation, pas d’effacement de données).
- `firstInstallTime` conservé (`2026-11-25`) ; `lastUpdateTime` mis à jour à l’install C1 ; `DEBUGGABLE` inchangé.

---

## 3. Version effectivement installée

| Champ | Valeur |
|---|---|
| `versionName` | `2.0.0` |
| `versionCode` (arm64, offset ABI +2000) | **6107** |
| pubspec | `2.0.0+4107` |
| Paquet | `io.github.cometom3.inventory` |
| SQLite / sauvegarde | **20** / format **2** · données **6** (inchangés) |

(+4106 = première livraison C1 debug ; +4107 = même planification + action « Annuler » sur la sonde debug pour preuve d’annulation OS.)

---

## 4. Analyse de la stratégie temporelle

`ReminderPolicy` (domaine pur) reste la seule source : premier due après intervalle complet, grille matin 08:00 locale, report sans mutation d’ancrage, pas de rafale, schedulabilité Stock.

API plugin 18.x pertinentes :

- `zonedSchedule` + `AndroidScheduleMode.inexactAllowWhileIdle`
- `matchDateTimeComponents` → `ScheduledNotificationReceiver` reprogramme en natif (Daily / Weekly)
- `periodicallyShowWithDuration` → horloge `calledAt + k×interval` avec `calledAt` fixé à **now** dans l’API publique (hors grille matin / `nextDue`)

---

## 5. Divergences identifiées

| Point | Attendu (`ReminderPolicy`) | `periodicallyShowWithDuration` | Décision C1 |
|---|---|---|---|
| Premier tir | matin après `anchor + N` | première échéance dérivée de `now` | Ne pas utiliser cette API |
| Grille matin 08:00 | oui | non garantie | one-shots / matchDateTime sur `nextDue` |
| N ∉ {1,7} | même politique | seconde horloge | horizon de 4 `zonedSchedule` sur la grille |
| Précision Android | inexacte acceptée | inexacte | inchangé (pas une divergence de récurrence) |

---

## 6. Corrections réalisées

`ReminderScheduler` :

- **1 j** : `zonedSchedule` + `DateTimeComponents.time`
- **7 j** : `zonedSchedule` + `DateTimeComponents.dayOfWeekAndTime`
- **autres N** : fenêtre glissante de **4** one-shots `zonedSchedule` calés via `ReminderPolicy.nextDueOnGrid` (ids dérivés stables ; cancel de tous les slots)
- Réconciliation boot / mutation / cold start inchangée (rebuild depuis SQLite)
- Sonde debug explicite (libellé « démonstration ») + annulation dédiée — hors durées métier

Références actualisées : contrats §5.2, blueprint V4, rapport V4-04 (renvoi C1).

---

## 7. API et mécanismes Android effectivement utilisés

- `FlutterLocalNotificationsPlugin.zonedSchedule`
- `AndroidScheduleMode.inexactAllowWhileIdle` (AlarmManager inexact / while-idle)
- `matchDateTimeComponents` pour 1 et 7 jours
- Canal `inventory_reminders` (« Rappels »)
- Permissions : `POST_NOTIFICATIONS` (**granted**), `RECEIVE_BOOT_COMPLETED`, `VIBRATE`
- Receveur : `com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver`
- Pas d’alarme exacte, pas de service permanent, pas de requête d’exemption batterie

---

## 8. Comportement des intervalles personnalisés

Les N autres que 1 et 7 n’utilisent plus `periodicallyShowWithDuration`.  
Jusqu’à 4 prochaines matinées de la grille sont armées ; au-delà, extension par réconciliation (ouverture, boot, mutation).  
Une seule politique métier (`ReminderPolicy`) pour toutes les durées.

---

## 9. Preuves de livraison et d’annulation

| Observation | Résultat |
|---|---|
| Permission notification | `POST_NOTIFICATIONS: granted=true` |
| Canal | `inventory_reminders` présent |
| Sonde planifiée (`zonedSchedule` ~15 s) | alarme `*walarm*:…ScheduledNotificationReceiver` |
| Livraison réelle | `NotificationRecord` id/tag `dev-probe-…`, texte « Sonde de livraison — n’est pas un rappel métier planifié. » |
| Annulation avant tir | SnackBar « Annuler » → `cancelDevDeliveryProbe` → après 20 s **aucun** `NotificationRecord` sonde |
| Premier plan | non requis pour la sonde (app en arrière-plan possible après planification) |

La sonde est une **notification planifiée de démonstration**, distincte d’un rappel métier multi-jours.

---

## 10. Limites de la récurrence observée

- Récurrence calendaire multi-jours (J7 / J14 / N libre) **non** prouvée par attente réelle — non exigible dans la fenêtre du mandat.
- Redémarrage Android : non rejoué dans cette session (mécanisme boot + `reconcileAll` conservé ; preuve runtime ouverte).
- Intervalles N∉{1,7} : continuité **sans** ouverture limitée à l’horizon armé (4) ; au-delà, dépendance à une réconciliation.
- Livraison Android **inexacte** (retard observé sur la sonde vs 15 s nominaux) — conforme aux contrats (pas d’heure exacte).

---

## 11. Préservation des données

- `adb install -r` Success ; pas de désinstallation.
- `firstInstallTime` antérieur conservé.
- Schéma SQLite 20 et sauvegarde données 6 non migrés davantage.
- Quatre espaces, socle arborescent, panneau commun, cardinalité, durées libres, règles Stock, cycle actions/besoins : non rouverts.

---

## 12. Réserves restantes

1. Preuve de récurrence multi-jours réelle et après reboot : à la réception utilisateur / usage prolongé.
2. Horizon 4 pour N∉{1,7} sans réconciliation prolongée — **levé en V4-04-C2** (`v4-04-c2-recurrence-autonome-rappels.md`).
3. Plugin 18.x (contrainte AGP/SDK) — pas de montée de Flutter/Gradle.
4. Réserves ergonomiques V4-03 non traitées (hors mandat).
5. Cloche / V4-05+ non démarrés.

---

## 13. Verdict

### **RAPPELS INSTALLÉS SOUS RÉSERVES TECHNIQUES EXPLICITES**

Signature debug rétablie ; planification alignée sur `ReminderPolicy` ; livraison et annulation OS observées sur Motorola **6107**.  
Récurrence multi-jours calendaire et reboot restent des réserves d’observation, non des blocages d’arbitrage.

**Arrêt.** Pas de cloche. Pas de V4-05 / V4-06 / V4-07. Pas de commit ni push.
