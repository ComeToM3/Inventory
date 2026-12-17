# V4-RAP-04-C3 — Perceptibilité et continuité des notifications Android

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c3` (mandat reçu : `V4-RAP-04-C3`)  
**Nature :** consolidation de la présentation native des rappels dans Inventory (tranche 2 du plan `v4-rap-04`)  
**Base :** `v4-rap-04` ; `v4-rap-04-c1` ; `v4-rap-04-c2` ; `docs/v4-contrats-actions-rappels.md` §4.9–§4.11 ; référentiel opérationnel  
**Livré :** `2.0.0+6183` · Motorola arm64 **`versionCode=12183`**  
**APK :** `dist/android/inventory-v4-rap-04-c3-perceptibilite-continuite-notif-2.0.0+6183-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Réalisations effectives (*implémenté*)

| Objectif | Réalisation |
|---|---|
| **Perceptibilité** | Nouveau canal `inventory_reminders_v3` : `IMPORTANCE_HIGH`, son système par défaut, vibration activée (motif), badge ; canaux v1/v2 retirés à la création |
| **Bannière / heads-up** | Priorité HIGH conservée sur le builder ; canal HIGH (importance 4) |
| **Continuité** | Notifications `setOngoing(true)` / `setAutoCancel(false)` jusqu’à Consulter / Vu / Reporter / désactivation / suppression |
| **Retrait métier** | Inchangé via `cancelReminder` sur reconcile après acquittement / report / disable / delete (C2) |
| **Clear ≠ Vu** | Aucun listener de dismiss → acquittement ; restitution **silencieuse** admissible |
| **Sensoriel à l’échéance** | `onAlarmFired` : cancel + notify avec `DEFAULT_SOUND \| DEFAULT_VIBRATE` (nouvelle échéance ou reprise de report) |
| **Pas d’alerte involontaire** | Reconcile / resume : `presentSilently` / `onlyAlertOnce` — pas de bip sur refresh ou restauration shade |
| **Cohérence C2** | `presentSilently` si `reminderNeedsAttention` ; cloche reste filet métier |

### Fichiers principaux

- `android/.../ReminderAlarmController.kt` — canal v3, ongoing, alert vs silent  
- `android/.../ReminderMethodChannel.kt` — `presentSilently` / `presentSilently` sur upsert  
- `android/.../ReminderScheduleEntry.kt` — normalisation v1/v2 → v3  
- `lib/core/reminders/reminder_scheduler.dart` — canal v3, restore silencieuse  
- `lib/core/domain/inventory_engine.dart` — `reminderNeedsAttention`  
- `lib/app/main_navigation_screen.dart` — restore silencieuse au resume  

---

## 2. Mécanismes préservés

| Mécanisme | Statut |
|---|---|
| Vérité SQLite + `ReminderPolicy` (C2) | **Préservé** |
| AlarmManager inexact `setAndAllowWhileIdle` | **Préservé** |
| Une alarme / un rappel, fire → reschedule natif | **Préservé** |
| Cloche / pastille / Consulter / Vu / report minutes | **Préservé** (C2) |
| Pas d’actions notif, pas de groupe, pas de FSI/overlay, pas d’exacte | **Respecté** (hors mandat) |
| Pas d’auto-grant permission / pas de contournement DND | **Respecté** |

---

## 3. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `reminder_policy_test.dart` | OK |
| `reminders_engine_test.dart` (dont `reminderNeedsAttention` C3) | OK |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| `flutter build apk --debug --target-platform android-arm64 --build-number=12183` | **Compilé** |
| `adb_inventory.py install` | **Success** |
| Post-install | `versionCode=12183` · `versionName=2.0.0` · `firstInstallTime` 2026-11-25 · `lastUpdateTime=2026-12-16 18:48:32` |

### Canal Android (*observé* sur appareil après cold start Inventory)

Dump `dumpsys notification` (annexe `_v4-rap-04-c3/notification-channels-dump.txt`) :

| Canal | Observation |
|---|---|
| `inventory_reminders_v2` | **`mDeleted=true`** (retiré) |
| `inventory_reminders_v3` | **`mImportance=4` (HIGH)** · **`mVibrationEnabled=true`** · motif `[0,220,120,220]` · **`mSound=…/notification_sound`** · `USAGE_NOTIFICATION_EVENT` |

`mLockscreenVisibility=-1000` (NO_OVERRIDE sur ce dump OEM) : le builder pose aussi `VISIBILITY_PUBLIC` ; l’affichage lockscreen réel dépend des réglages sécurisés utilisateur.

### Non observé dans ce mandat (*non réceptionné*)

- Tir d’échéance réel avec heads-up / son / vibration **entendus/ressentis** (qualification utilisateur).  
- Persistance ongoing face à un « effacer tout » OEM.  
- Reprise sensorielle après report minutes en conditions réelles.

---

## 4. Limitations Android restantes

- OEM / DND / volume / permission `POST_NOTIFICATIONS` / réglages canal utilisateur peuvent toujours silencier.  
- Alarme **inexacte** : fenêtre de livraison inchangée.  
- Clear manuel reste possible selon OEM malgré `ongoing` ; filet = cloche + restore silencieuse au resume / reconcile.  
- Hors périmètre : actions notif, groupe multi-rappels, flottant, exacte, config guidée D5.

---

## 5. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Capacités de perceptibilité et de continuité **implémentées** ; canal v3 **observé** sur Motorola (HIGH + vibration + son). Comportements sensoriels à l’échéance et ergonomie ongoing : à qualifier en usage normal.

**Arrêt** — mandat suivant non engagé.
