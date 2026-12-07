# V4-04-C2 — Consolidation de la récurrence autonome des rappels

**Date :** 5 décembre 2026  
**Base :** V4-04-C1 `2.0.0+4107` · (arbre courant : SQLite **21**, graduation Stock déjà présente)  
**Livré :** `2.0.0+4109` · Motorola arm64 **6109**  
**APK :** `dist/android/inventory-v4-04-c2-recurrence-autonome-2.0.0+4109-arm64-debug.apk`  
**Sauvegarde :** format **2** / données **6** (inchangée)  
**Note d’identifiant :** un autre livrable du même jour utilise aussi le préfixe fichier `v4-04-c2-` (graduation Stock). Les objets restent distincts.

---

## 1. Limitations initiales (C1)

| Limitation | Impact |
|---|---|
| Horizon de 4 one-shots pour N∉{1,7} | Continuité dépendante d’une réconciliation Flutter |
| Récurrences natives distinctes pour 1 et 7 j (`matchDateTimeComponents`) | Traitement inégal ; snooze pouvait déplacer le jour de semaine natif |
| `periodicallyShowWithDuration` écarté (horloge `calledAt=now`) | Pas d’API plugin unique alignée sur `ReminderPolicy` |
| Redémarrage / récurrence multi-occurrences | Non démontrés en C1 |

L’horizon de quatre occurrences était une solution technique provisoire, **pas** une règle métier.

---

## 2. Options examinées

| Option | Idée | Verdict |
|---|---|---|
| A — Plugin seul | `matchDateTime` / `periodicallyShowWithDuration` | Insuffisant pour tous les N sans seconde horloge |
| B — Adaptation Android ciblée | Une alarme / rappel + receveur qui reprogramme | **Retenue** |
| C — Remplacement large | Réécrire toute la notif hors plugin | Disproportionné ; FLN gardé pour nettoyage legacy |

---

## 3. Solution retenue

**Une alarme inexacte par rappel actif.** Au déclenchement, `ReminderAlarmReceiver` :

1. vérifie la projection technique ;
2. affiche la notification ;
3. calcule la prochaine échéance via `ReminderPolicyClock` (miroir de `ReminderPolicy`) ;
4. réarme la même alarme.

Plus d’horizon fini. Tous les `interval_days` empruntent le même chemin.

---

## 4. Responsabilités

| Couche | Rôle |
|---|---|
| SQLite / `InventoryEngine` | Vérité métier |
| `ReminderPolicy` (Dart) | Contrat temporel + ids de notification |
| `ReminderScheduler` (Dart) | Réconciliation → MethodChannel `upsert` / `cancel` |
| `ReminderScheduleStore` | Projection technique SharedPreferences |
| `ReminderAlarmController` | AlarmManager + NotificationManager |
| `ReminderAlarmReceiver` | Tir → show → next |
| `ReminderLifecycleReceiver` | Boot / time / timezone / package replaced |
| `flutter_local_notifications` | Nettoyage des schedules pré-C2 uniquement |

---

## 5. Projection technique

Fichier prefs `inventory_reminder_schedules` : liste JSON (`reminderId`, `notificationId`, `firstDueEpochMillis`, `intervalDays`, matin, `snoozeUntil`, `nextFireEpochMillis`, titre/corps/payload, `periodMillis` debug).

- Origine : écrite uniquement par réconciliation Dart (ou démo debug).
- Invalidation : cancel / cancelAll / upsert remplace.
- Reconstruction : `reconcileAll` depuis SQLite ; boot réarme depuis la projection.
- Incohérence : absence d’entrée ⇒ pas d’affichage ni de replanification.

---

## 6. Reports, grille, fuseaux

- Report : Dart pose `snooze_until` ; upsert envoie snooze à la projection ; la grille permanente (`firstDue`) est préservée.
- Avance calendaire (`day + N` / `LocalDate.plusDays`), pas `24h×N` (DST).
- `TIME_SET` / `TIMEZONE_CHANGED` : réarmement depuis la projection.
- Retard Android inexact ≠ modification d’ancrage métier.

---

## 7. Invalidation

Cancel retire d’abord l’entrée store, puis l’alarme et la notification affichée — une occurrence en vol ne peut pas réarmer un rappel désactivé/supprimé/suspendu.

---

## 8. Composants

| Action | Élément |
|---|---|
| Ajouté | Package Kotlin `…/reminders/*`, receveurs manifeste, MethodChannel |
| Adapté | `ReminderScheduler`, `ReminderPolicy` (jours calendaires), settings démo |
| Retiré | Horizon `customIntervalHorizon`, sondes C1 one-shot, planification métier via FLN |
| Réutilisé | Canal `inventory_reminders`, permission POST_NOTIFICATIONS, contrats Stock |

---

## 9. Vérifications déterministes

`reminder_policy_test` + `reminders_engine_test` : verts (1/2/3/5/7/14/30/365, avant/après 8 h, rafale, reports, Stock 0, golden vectors Kotlin).

---

## 10. Preuves Android (Motorola)

| Preuve | Résultat |
|---|---|
| Install `adb install -r` (`+4108` puis `+4109`) | Success ; `firstInstallTime` conservé |
| Démo récurrence accélérée (même chemin natif, `periodMillis=20s`) | **5 wakeups**, **6 `nextFire` distincts**, UI fermée (HOME) — **horizon 4 dépassé** |
| Notification visible `dev-recurrence-demo` | Oui pendant la série |
| Annulation (Arrêter) | Store vidé (`entries=[]`) ; **0** alarme inventory active |
| Persistance après reboot | Entrée démo **présente** dans SharedPreferences après redémarrage |
| Restauration sans UI (même receveur lifecycle) | Après `install -r` (`MY_PACKAGE_REPLACED`) : alarme `ACTION_FIRE` réarmée, livraison observée, `nextFire` avancé **sans** ouvrir l’UI au préalable |

La démo accélérée prouve le mécanisme fire→reschedule, **pas** une récurrence calendaire multi-jours réelle.  
Le chemin lifecycle post-reboot est le même code que `BOOT_COMPLETED` ; la livraison post-`BOOT_COMPLETED` pure (sans réinstall) n’a pas été isolée après reconnexion ADB.

---

## 11. Limites observées

- Livraison inexacte (fenêtres AlarmManager / Doze).
- Arrêt forcé / permission révoquée : hors engagement.
- Isolation stricte `BOOT_COMPLETED` (sans `MY_PACKAGE_REPLACED`) non rejouée après reconnexion ADB.
- Récurrence J7/J14 calendaire réelle non attendue dans la fenêtre du mandat.

---

## 12. Inventaire de démonstration de référence

État Motorola avant intervention : trois racines permanentes seulement (pas de données personnelles à préserver au-delà de la sauvegarde de précaution).

| Artefact | Emplacement |
|---|---|
| Sauvegarde avant | `dist/android/demo-v4-04-c2/inventory-motorola-before-v4-04-c2.invbackup` |
| Référence démo | `dist/android/demo-v4-04-c2/inventory-v4-04-c2-demo-reference.invbackup` |
| SQLite démo | `dist/android/demo-v4-04-c2/inventory-demo.sqlite` |
| Génération | `InventoryEngine` via `tool/seed_v4_04_c2_demo_inventory_test.dart` (pas d’INSERT SQL ad hoc) |

Contenu représentatif installé sur l’appareil : Biens (Appartement / Voiture…), Stock (Cuisine / Salle de bain, niveaux 1·½·¼·0), À acheter, 5 actions, 7 rappels (dont Farine enabled+suspendue, Savon désactivé, une action sans rappel).

Observation appareil : espaces peuplés ; Stock affiche Cuisine / Café `2/4`, Farine `0`, etc. ; réconciliation OS = **5** alarmes actives (Farine et Savon exclus, conforme).

---

## 13. Préservation

SQLite **21** et sauvegarde données **6** inchangés par la consolidation de planification. UI rappel inchangée (hors tuile debug). Pas de cloche / V4-05+.

---

## 14. Version

| Champ | Valeur |
|---|---|
| pubspec | `2.0.0+4109` |
| versionCode arm64 | **6109** |
| APK | `inventory-v4-04-c2-recurrence-autonome-2.0.0+4109-arm64-debug.apk` |

---

## 15. Verdict

### **RÉCURRENCE AUTONOME CONSOLIDÉE SOUS RÉSERVES D’OBSERVATION EXPLICITES**

Horizon fini éliminé ; chemin unique démontré au-delà de quatre occurrences sans rouvrir l’app ; annulation OS vérifiée ; projection survivante au reboot ; réarmement/livraison observés via le receveur lifecycle (`MY_PACKAGE_REPLACED`) ; inventaire de démonstration de référence en place.  
Réserve : isolation `BOOT_COMPLETED` pure et récurrence calendaire multi-jours réelle.

**Arrêt.** Pas de cloche. Pas de V4-05+. Pas de commit / push.
