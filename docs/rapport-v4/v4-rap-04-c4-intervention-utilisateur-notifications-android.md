# V4-RAP-04-C4 — Intervention utilisateur depuis les notifications Android

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c4` (mandat reçu : `V4-RAP-04-C4`)  
**Nature :** actions Consulter / Reporter / Vu sur les notifications natives Inventory  
**Base :** `v4-rap-04` ; C1–C3 ; `docs/v4-contrats-actions-rappels.md` §4.6, §4.9–§4.10  
**Livré :** `2.0.0+6185` · Motorola arm64 **`versionCode=12185`**  
**APK :** `dist/android/inventory-v4-rap-04-c4-actions-notifications-2.0.0+6185-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Interactions réalisées (*implémenté*)

| Action | Comportement |
|---|---|
| **Consulter** | Action notif + tap corps → `MainActivity` avec `reminder_id` → ouverture fiche (parcours C2) → acquittement à l’ouverture effective |
| **Reporter** | Action « Reporter » → `ReminderSnoozeActivity` (dialogue) · presets **5 / 10 / 15 / 30 / 60** min · refuse le lendemain · écrit `snooze_until` · retire la notif · réarme l’alarme à l’instant reporté |
| **Vu** | Acquittement immédiat sans ouvrir la fiche · `acknowledged_occurrence_at` · retire la notif · réarme la **prochaine case de grille** (récurrence inchangée) |

Jeton d’occurrence (`attentionOccurrenceEpochMillis`) pour ignorer une action périmée après une nouvelle échéance.

---

## 2. Continuité hors processus Flutter

| Mécanisme | Rôle |
|---|---|
| `ReminderPendingInterventions` (SharedPreferences) | File durable des interventions |
| `ReminderSqliteBridge` | UPDATE court sur `files/inventory.sqlite` (Drift) quand Flutter est mort |
| `applyPendingNativeInterventions()` (Dart) | Drain au boot / signal live / resume — complète SQLite si besoin, puis reconcile |
| Broadcast `INTERVENTION_APPLIED` → `reminder_events` | Rafraîchissement live si Inventory est ouvert |

Ordre boot : `initialize` → **drain interventions** → `reconcileAll`.

---

## 3. Mécanismes réutilisés / enrichis

| Existant | Usage |
|---|---|
| `acknowledgeReminderAttention` / fiche C2 | Consulter |
| `snoozeReminder` / `applyReminderSnoozeUntil` | Reporter (file Flutter) |
| Canal v3 + ongoing C3 | Préservation perceptibilité / continuité |
| `ReminderPolicyClock` | `latestDueOccurrenceAt`, contrôle minutes même jour |
| Navigation `openedFromNotification` | Consulter |

**Non engagés :** groupe multi-rappels, flottant, exacte, supervision d’accomplissement.

---

## 4. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `reminders_engine_test` (dont `applyReminderSnoozeUntil` C4) | OK |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| Build arm64 debug `--build-number=12185` | **Compilé** |
| `adb_inventory.py install` | **Success** |
| Post-install | `versionCode=12185` · `firstInstallTime` 2026-11-25 · `lastUpdateTime=2026-12-16 18:57:53` |
| Cold start Inventory | Focus `io.github.cometom3.inventory` (*observé*) |

### Non observé dans ce mandat (*non réceptionné*)

- Tap réel Consulter / Vu / Reporter depuis le shade.  
- Report minutes avec alerte à la reprise.  
- Kill process puis Vu puis relance Inventory (preuve bout-en-bout file + SQLite).

---

## 5. Limites Android restantes

- Concurrent Drift + bridge SQLite natif : file prefs + drain Flutter en filet.  
- OEM peuvent restreindre les actions de notification / dialogues.  
- Clear shade ≠ Vu (inchangé, C3/F).  
- Hors périmètre : regroupement, flottant, exacte, config guidée.

---

## 6. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Consulter, Reporter et Vu sont branchés sur les notifications avec file durable et pont SQLite. Qualification shade en usage normal restante.

**Arrêt** — mandat suivant non engagé.
