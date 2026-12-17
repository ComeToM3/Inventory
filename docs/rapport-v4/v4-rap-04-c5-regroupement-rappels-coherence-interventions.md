# V4-RAP-04-C5 — Regroupement des rappels et cohérence des interventions

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c5` (mandat reçu : `V4-RAP-04-C5`)  
**Nature :** groupe natif d’attention + consolidation des interventions C4  
**Base :** `v4-rap-04` ; C1–C4 ; `docs/v4-contrats-actions-rappels.md` §4.10–§4.11  
**Livré :** `2.0.0+6187` · Motorola arm64 **`versionCode=14187`**  
**APK :** `dist/android/inventory-v4-rap-04-c5-regroupement-attention-2.0.0+6187-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Réalisations (*implémenté*)

### 1.1 Regroupement (présentation seule)

| Élément | Comportement |
|---|---|
| Groupe | Clé stable `inventory_attention` sur chaque notification enfant |
| Enfant | Identité rappel + occurrence (`extras`) · titre / corps · Consulter / Reporter / Vu · ongoing C3 |
| Summary | Publié seulement si **≥ 2** enfants actifs · InboxStyle · ongoing · `GROUP_ALERT_CHILDREN` · silencieux |
| Retrait | Annulation d’un enfant → refresh summary · 0 enfant → summary retiré · `cancelAll` retire le summary |

Le regroupement ne modifie ni la grille, ni `acknowledged_occurrence_at`, ni la récurrence.

### 1.2 Actualisation de l’ensemble

| Événement | Effet présentation |
|---|---|
| Nouvelle échéance / reprise report | `cancel+notify` sensoriel sur l’enfant concerné · refresh summary silencieux |
| Restore silencieux / reconcile | Enfant `setSilent` · summary silencieux |
| Vu / Reporter / disable / delete | Retrait de l’enfant · refresh · summary disparaît si moins de 2 enfants |
| Clear shade manuel (F) | ≠ Vu · ensemble métier inchangé · restore silencieux admissible |

### 1.3 Cohérence des interventions C4 (consolidé)

| Garantie | Mécanisme |
|---|---|
| Survie hors Flutter | File `ReminderPendingInterventions` + pont `ReminderSqliteBridge` |
| Idempotence drain | Skip si `sqliteApplied` ; skip Vu si occurrence déjà ≤ `acknowledged_occurrence_at` |
| Commande périmée | Jeton `attentionOccurrenceEpochMillis` (stale → ignore, retire l’ombre périmée) |
| Une vérité métier | SQLite ; projection prefs = technique ; groupe = présentation |
| Après intervention | `dismissAttentionPresentation` unique (plus de double `cancel`) · récurrence réarmée sans re-présentation |

### 1.4 Préparation contextuelle (sans l’engager)

- API native `listActiveAttentionPresentations` / `refreshAttentionGroupSummary` (MethodChannel).
- Snapshot enfant : `reminderId`, titres, occurrence, `groupKey`.
- Surfaces flottantes / FSI / exacte / config guidée : **non engagées**.

---

## 2. Mécanismes réutilisés / enrichis

| Existant | Usage C5 |
|---|---|
| Lab R01 groupe + summary | Portage du schéma (clé / summary / `GROUP_ALERT_CHILDREN`) dans Inventory |
| `ReminderAlarmController` | `setGroup` enfants · refresh summary après show/cancel |
| Actions C4 | Conservées sur chaque enfant |
| Canal v3 + ongoing C3 | Inchangés |
| Drain C4 Dart | Garde-fou d’idempotence occurrence ajouté |

**Nouveau :** `ReminderAttentionGroup.kt` (présentation d’ensemble).

---

## 3. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `reminders_engine_test` | OK (18) |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| Build arm64 debug `--build-number=14187` | **Compilé** |
| `adb_inventory.py install` | **Success** |
| Post-install | `versionCode=14187` · `lastUpdateTime=2026-12-16 19:35:15` |

### Observé sur appareil (*observé*)

| Observation | Preuve |
|---|---|
| Enfant actif rattaché au groupe | `groupKey=…g:inventory_attention` (dumpsys notification) |
| Extras d’identité | `inventory_attention_reminder_id` + `inventory_attention_occurrence_epoch` |
| Summary absent pour N=1 | Aucun `inventory_attention_summary` — conforme (summary si N≥2) |

Annexes : `docs/rapport-v4/_v4-rap-04-c5/`.

### Non observé dans ce mandat (*non réceptionné*)

- Ensemble N≥2 avec summary visible et actions par enfant en shade.
- Intervention Vu/Reporter sur un enfant du groupe puis cohérence des restants.
- Kill process → intervention → drain après relance (déjà C4 ; non rejoué bout-en-bout ici).

Focus post-install : `NotificationShade` ouvert (utilisateur) — `ensure` n’a pas forcé le premier plan ; **install OK**, cold-start Inventory non re-qualifié visuellement.

---

## 4. Non-régressions visées

- Perceptibilité C3 (canal v3, ongoing, sensoriel à l’échéance seulement).
- Actions C4 et file durable.
- Clear shade ≠ Vu.
- Pas de relance sensorielle liée au seul refresh de groupe / summary.

---

## 5. Limites Android restantes

- OEM : agrégation visuelle du groupe / summary variable.
- Summary dérivé des notifications **actives** (pas une seconde vérité métier).
- Concurrent Drift + bridge SQLite : file + drain restent le filet.
- Hors périmètre : flottant, exacte, config guidée, regroupement cloche UI.

---

## 6. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Regroupement natif branché ; interventions C4 consolidées ; APK `14187` installé. Qualification multi-rappels (N≥2) et shade en usage normal restantes.

**Arrêt** — mandat suivant non engagé.
