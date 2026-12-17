# V4-RAP-04-C2 — Prise de connaissance, cloche et report ponctuel

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c2` (mandat reçu : `V4-RAP-04-C2`)  
**Nature :** première tranche d’intégration des rappels contextuels **dans Inventory**  
**Base :** `v4-rap-04` ; `v4-rap-04-c1` (contrats A–G) ; `docs/v4-contrats-actions-rappels.md` ; référentiel opérationnel  
**Livré :** `2.0.0+6181` · Motorola arm64 **`versionCode=12181`**  
**APK :** `dist/android/inventory-v4-rap-04-c2-prise-connaissance-cloche-report-2.0.0+6181-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Réalisations effectives

| Domaine | Réalisation |
|---|---|
| **Prise de connaissance** | Colonne SQLite `acknowledged_occurrence_at` (Drift `schemaVersion` **25**) ; prédicat pur `ReminderPolicy.needsAttention` ; API `acknowledgeReminderAttention` / `acknowledgeReminderAttentionForAction` |
| **Consulter** | Ouverture effective de la fiche Action (`ActionCreationScreen`) acquitte l’attention courante, quel que soit le parcours (cloche, arbre, notification → fiche) |
| **Vu** | Contrôle explicite « Vu » dans la sous-ligne déployée de la cloche ; retire l’entrée sans ouvrir la fiche ; récurrence inchangée |
| **Cloche / pastille** | Membership = dus **non acquittés**, **sans** plafond J0–J2 ; une entrée par rappel ; âge informatif (Aujourd’hui / Hier / Avant-hier / Échu) ; géométrie bulle / gestes préservés |
| **Report ponctuel** | Minutes, journée civile courante ; presets **5 / 10 / 15 / 30 / 60** ; refus si franchissement de minuit ; `nextDue` = `snoozeUntil` absolu tant que futur ; grille de récurrence non sautée |
| **Legacy reports** | `snooze_until` historiques (matinée + N jours) **conservés** jusqu’à échéance — aucune réécriture silencieuse |
| **Planification native** | `ReminderPolicyClock` / `advanceAfterDelivery` alignés : reprise au snooze absolu, grille sans skip snooze |
| **Sauvegarde** | `backupDataSchemaVersion` **10** + champ optionnel `acknowledged_occurrence_at` ; imports 1–10 |

---

## 2. Mécanismes existants préservés ou enrichis

| Mécanisme | Statut |
|---|---|
| Bulle cloche (ancrage AppBar, caret, demi-écran, pas de voile) | **Préservé** |
| Sous-lignes consultation / édition d’intervalle | **Préservé** |
| Pastille = effectif des entrées cloche | **Enrichi** (critère needsAttention) |
| `isBellRelevant` sticky (libellés fiche / Actions) | **Préservé** (distinct de la membership tiroir) |
| `ReminderConfigPanel` (geste Reporter) | **Enrichi** (presets minutes) |
| `ReminderDurationControl` (fréquence jours/semaines) | **Préservé** |
| AlarmManager / canal HIGH / reconcile | **Préservé** ; horloge snooze alignée |
| Indicateur fiche non consultée (ACT-07) | **Préservé** (orthogonal à l’acquittement rappel) |

---

## 3. Migrations et compatibilité des sauvegardes

| Élément | Détail |
|---|---|
| Drift | `24 → 25` : `ADD COLUMN acknowledged_occurrence_at TEXT NULL` |
| Backup | Export courant = schéma données **10** ; champs rappel absents des archives 6–9 acceptés à l’import |
| Données utilisateur | Aucune destruction ; reports legacy non convertis ; acquittement null = jamais vu |
| Alarmes OS | Non sérialisées ; réconciliation au démarrage / restore inchangée dans son principe |

---

## 4. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `test/core/domain/reminder_policy_test.dart` | OK (minutes, needsAttention, grille) |
| `test/core/domain/reminders_engine_test.dart` | OK (cloche sans plafond, Vu, refuse lendemain, legacy snooze) |
| `test/core/backup/backup_v4_roundtrip_test.dart` | OK (schéma 10) |
| `test/core/domain/permanent_root_invariants_test.dart` | OK (`schemaVersion` 25) |
| `test/core/domain/act05_…` (assertion backup 10) | Aligné |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| `flutter build apk --debug --target-platform android-arm64 --build-number=12181` | **Compilé** |
| `python tool/adb_inventory.py install …app-debug.apk` | **Success** |
| `version` post-install | `versionCode=12181` · `versionName=2.0.0` · `firstInstallTime` inchangé (2026-11-25) · `lastUpdateTime=2026-12-16 18:33:59` |
| Identité package | `io.github.cometom3.inventory` |

### Observation appareil

- Installation cumulative **sans** désinstallation (données préservées).  
- Remise au premier plan : un sélecteur DocumentsUI était au focus après install ; `ensure` a échoué conformément au garde-fou (pas d’injection ni de force-stop d’app étrangère). `restart` Inventory utilisé pour cold start volontaire de qualification.  
- **Aucune** réception ergonomique utilisateur dans ce mandat (à qualifier physiquement : Consulter / Vu / report minutes / persistance cloche).

---

## 5. Limites restantes (hors tranche)

- Surfaces flottantes / FSI / overlay, commandes notification Android, regroupement natif, alarme exacte — **non engagés** (tranches ultérieures de `v4-rap-04`).  
- Clear manuel shade ≠ Vu : inchangé côté OS ; pas de re-post sensoriel (contrat F).  
- OEM heads-up / DND / lockscreen : non garantis.  
- Dualité SQLite ↔ prefs AlarmManager : pont inchangé hors alignement `nextDue` / snooze.

---

## 6. Documents touchés (contradictions du périmètre)

- `docs/v4-contrats-actions-rappels.md` : référence C2 (schéma 25 / backup 10), champ `acknowledged_occurrence_at`, forme `reminders`.  
- Rapports historiques RAP-02/03 restant descriptifs de l’ancien report jours / J0–J2 : **non réécrits** ; la référence courante est C1 + C2.

---

## 7. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Inventory intègre la prise de connaissance persistante, la cloche des non acquittés sans plafond d’âge, Consulter/Vu, et le report ponctuel en minutes dans la journée civile. Build et installation Motorola `12181` réalisés. Qualification visuelle / ergonomique utilisateur restante.

**Arrêt** — mandat suivant non engagé.
