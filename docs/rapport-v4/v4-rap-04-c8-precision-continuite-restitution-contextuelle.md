# V4-RAP-04-C8 — Précision temporelle et consolidation de la restitution contextuelle

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c8` (mandat reçu : `V4-RAP-04-C8`)  
**Nature :** exacte-when-allowed + continuité process + inférence sobre + essai différé  
**Base :** `v4-rap-04` tranche 7 ; C1–C7 ; lab R01/R02 (portage) ; contrats §5.2 E  
**Livré :** `2.0.0+6192` · Motorola arm64 **`versionCode=14191`**  
**APK :** `dist/android/inventory-v4-rap-04-c8-precision-continuite-contextuelle-2.0.0+6192-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Réalisations effectives (*implémenté*)

### 1.1 Précision temporelle

| Élément | Comportement |
|---|---|
| Exacte | `setExactAndAllowWhileIdle` si `canScheduleExactAlarms` |
| Repli | `setAndAllowWhileIdle` si refus / SecurityException / indisponibilité |
| Couverture | Grille récurrente + reprises de `snooze_until` (même `scheduleAlarm`) |
| Continuité | Reschedule boot / TIME_SET / TIMEZONE / package replace / changement permission exacte |
| Préservation | Ancrage, grille, heure souhaitée, reports minutes inchangés côté métier |

### 1.2 Continuité de restitution

| Situation | Comportement |
|---|---|
| Process interrompu / boot | Réarme alarmes · restore **silencieux** des attentions (`attentionOccurrenceEpochMillis`) · refresh overlay si SAW |
| Clear shade | ≠ Vu · pas de re-post immédiat · restore silencieux au changement de contexte |
| Inventory FG / BG | Overlay masqué dans Inventory · restauré hors FG si attention |

### 1.3 Adaptation contextuelle enrichie

| Source | Usage |
|---|---|
| Événements `SCREEN_*` / `USER_PRESENT` | Watch runtime seulement si attention |
| UsageStats grossier (optionnel) | Transitions écran/verrou uniquement · **aucune** identité d’app |
| Occasion inference | Améliore le moment d’un refresh silencieux · jamais un acquittement · ne change pas l’échéance |

### 1.4 Conformité surfaces

- **FSI retirée** des posts de rappels Inventory (notifications + overlay + cloche = surfaces retenues).
- Diagnostic : alerte plein écran = **Non utilisée**.

### 1.5 Configuration / essai

- Diagnostic : horaires précis · transitions d’écran (optionnel) · FSI non utilisée.
- Essai immédiat (C7) + **essai différé ~75 s** (alarme réelle, exacte si autorisée).
- Deep-links volontaires exacte / usage access.

---

## 2. Mécanismes réutilisés / enrichis

| Existant | Enrichissement C8 |
|---|---|
| `ReminderAlarmController.scheduleAlarm` | Exacte + repli (`ReminderExactAlarmScheduler`) |
| `ReminderLifecycleReceiver` | + `SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED` · restore attention |
| Orchestrateur C6 | Occasions + UsageStats grossier borné · restore process |
| Paramètres C7 | Capacités exacte / usage / FSI unused · essai différé |
| Lab R02 UsageProbe / ContextInference | Portage sans modes lab ni package names |

**Nouveaux :** `ReminderExactAlarmScheduler` · `ReminderCoarseUsageProbe` · `ReminderOccasionInference`.

---

## 3. Sobriété énergétique

- Watch écran uniquement si attention pending.
- UsageStats : consultation ponctuelle au sync contextuel, lookback 15 min, seulement si accès accordé et attention non vide.
- Pas de polling, pas de service permanent, pas de surveillance d’apps.
- Sensoriel uniquement à `DUE` (nouvelle échéance / reprise report).

---

## 4. Autorisations et dégradé

| Capacité | Permission / API | Dégradé |
|---|---|---|
| Exacte | `SCHEDULE_EXACT_ALARM` | Inexacte automatique |
| Overlay | SAW | Notif groupe + cloche |
| Usage transitions | `PACKAGE_USAGE_STATS` (optionnel) | Snapshot Power/Keyguard seul |
| FSI | déclarée, **non utilisée** | — |

---

## 5. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `reminders_engine_test` | OK (18) |
| `ReminderAdaptivePresenterTest` (+ FSI unused) | OK |
| `ReminderOccasionInferenceTest` | OK |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| Build arm64 `--build-number=14191` | **Compilé** |
| Install | **Success** · `versionCode=14191` · `lastUpdateTime=2026-12-16 20:08:45` |

### Observé / conditionnel

| Élément | Niveau |
|---|---|
| Permissions exacte / usage dans package | *observé* (annexe) |
| Exacte effectivement armée sur échéance réelle | *conditionnel* (dépend grant utilisateur) |
| Essai différé locked / hors FG | *non réceptionné* |
| Restore après kill process | *implémenté* · non rejoué bout-en-bout ici |

Annexes : `docs/rapport-v4/_v4-rap-04-c8/`.

---

## 6. Non-régressions

C2–C7 : cloche, canal v3, interventions + file, groupe, orchestrateur, diagnostic/essai, sobriété, clear ≠ Vu, pas de relance pour non-consultation.

---

## 7. Limitations restantes

- Exacte et UsageStats restent **conditionnels** au consentement.
- Doze / OEM peuvent encore retarder même en exacte.
- Process mort : filet = notifications + alarme ; overlay nécessite process vivant.
- Lockscreen global : vérification manuelle.
- Inférence UsageStats = PROBABLE, jamais un acquittement.

---

## 8. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Précision exacte-with-fallback, continuité silencieuse après interruption, inférence sobre optionnelle, FSI non retenue, essai différé et diagnostic enrichis. Qualification physique (exacte accordée, essai différé verrouillé) restante.

**Arrêt** — aucun chantier suivant engagé.
