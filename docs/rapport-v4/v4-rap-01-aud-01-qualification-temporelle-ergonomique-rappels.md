# V4-12-C1-AUD-01 — Qualification temporelle et ergonomique des rappels

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01-aud-01` (mandat reçu : `V4-12-C1-AUD-01`)  
**Nature :** audit analytique et documentaire — **aucune modification** du code, des données, des configurations ni des présentations  
**État du dépôt examiné :** `HEAD` `f9236ef` (`main`) · `pubspec.yaml` `2.0.0+6141` · SQLite **22** · sauvegarde format **2** / données **7**  
**Références :** V4-12 (`v4-12-consolidation-informationnelle-visuelle-fonctionnelle-rappels.md`) ; V4-12-AUD-01 ; V4-REF-01 ; `docs/v4-contrats-actions-rappels.md` ; V4-11-AUD-01 (roulettes de valeurs) ; V4-12 (compteurs & sous-lignes) ; V4-14 (roulettes de position) ; `.cursor/rules/inventory-engineering.mdc`

**Statut :** rapport de qualification. Ne constitue ni un mandat de réalisation ni une décision produit.

---

## Méthode et limites

| Zone | Contenu examiné |
|---|---|
| Domaine / politique | `ReminderPolicy`, `reminder_models.dart`, `InventoryEngine` (rappels, `nextDueForReminder`, `nextBellRelevanceTransitionAt`, `onReminderSurfaceChanged`) |
| Persistance / sauvegarde | `InventoryDatabase` (table `Reminders`, `schemaVersion = 22`), `backup_contract.dart`, `backup_codec.dart`, `backup_payload.dart`, `backup_snapshot_reader.dart`, `backup_data_writer.dart` |
| Planification Android | `ReminderScheduler`, `ReminderPolicyClock.kt`, `ReminderScheduleEntry.kt`, `ReminderAlarmController.kt` |
| UI Actions / rappels | `actions_tree_screen.dart` (`_ActionInfoInline`, `ReminderFrequencyTrailing`), `action_creation_screen.dart`, `reminder_config_panel.dart` (`ReminderConsultationLabel`), `reminder_duration_control.dart` |
| UI roulettes | `inventory_compact_roulette.dart`, `inventory_tree_screen.dart` (`valuationEditing` inline), V4-11-AUD-01, V4-14 |

**Limites :** aucune exécution sur appareil dans ce mandat (qualification statique / contractuelle uniquement).

---

## 1. Mécanismes temporels et ergonomiques existants

| Surface | Mécanisme actuel | Information / interaction |
|---|---|---|
| **Ligne principale Actions** | `ReminderFrequencyTrailing` (`TreeHierarchy.reminderColumnWidth`) | Affiche `N🔔` (intervalle configuré uniquement) ; tap = cycle fixe `1 → 3 → 7 → 14 → 30` (`cycleReminderInterval`) |
| **Sous-ligne info Actions** | `_ActionInfoInline` → `ReminderConsultationLabel` | Affiche origine + notes (max 2 lignes) + `reminderConsultationLabel` (**répète l’intervalle**, aucun décompte) |
| **Fiche Action** | `ActionCreationScreen` → `ReminderDurationControl` | Stepper valeur + roulette unité (jours / semaines), bouton Retirer ; **aucun choix d’heure** |
| **Cloche transversale** | `MainNavigationScreen` (`Badge` + `BellRemindersSheet`) | Pastille dérivée de `isBellRelevant` ; rafraîchie au boot, `resumed`, `onReminderSurfaceChanged` et timer `nextBellRelevanceTransitionAt` |
| **Horloge métier** | `ReminderPolicy` (Dart) / `ReminderPolicyClock` (Kotlin) | Calcule `firstDueAfterActivation`, `nextDueOnGrid`, `nextDue`, `isBellRelevant` — **accepte déjà `hour` et `minute` en paramètres** |
| **Projection OS** | `ReminderScheduleEntry` (SharedPreferences) | **Persiste déjà `morningHour` et `morningMinute`** (actuellement toujours `8` et `0`) |

---

## 2. Restitution du délai restant dans la sous-ligne informationnelle

### 2.1 Intégration dans l’existant (**démontré**)

- `ReminderConsultationLabel` est déjà monté dans `_ActionInfoInline` (révélé par appui moyen ou navigation cloche/notification), avec les guides hiérarchiques et l’alignement Zone C intacts.
- Aujourd’hui, il répète l’intervalle déjà visible sur la ligne principale (`N🔔`) — **duplication informationnelle**. Le remplacer par le **délai restant avant la prochaine échéance** supprime cette redondance et respecte la répartition cible sans toucher à la géométrie de la sous-ligne.
- La valeur est directement calculable via `InventoryEngine.nextDueForReminder(reminder.id)` (qui utilise `ReminderPolicy.nextDue`) et `ReminderPolicy.isBellRelevant`.

### 2.2 Comportements selon les états temporels

| État | Intervalle (`N🔔` ligne) | Délai sous-ligne (orientation) | Cloche (`isBellRelevant`) |
|---|---|---|---|
| **Configuration initiale** (ex. 7 j à 14 h) | `7🔔` | « Prochain dans 8 j » ou « dans 7 j 18 h » (selon granularité retenue ; 1er créneau = matin après `anchor + N` j) | Non pertinent |
| **Écoulement du temps** (< 24 h) | `N🔔` inchangé | Décompte horaire (« dans 5 h », « dans < 1 h ») ; > 24 h : jours entiers ou jours + heures | Non pertinent jusqu’à `firstDue` |
| **Arrivée à échéance / récurrence** | `N🔔` inchangé | **Point clé :** dès que `firstDue` est atteint, `nextDue` pointe déjà vers la **prochaine** occurrence de la grille (`+N` j). Mentionner explicitement « Pertinent · prochain dans X j » (ou analogue) évite de faire croire que le rappel n’est pas encore échu | **Pertinent** (sticky) |
| **Report ponctuel (`snoozeUntil`)** | `N🔔` inchangé | « Reporté · dans X j / X h » (calculé jusqu’à `nextDue`, qui reflète `snoozeUntil`) | Masqué tant que `now < snoozeUntil` |
| **Modification d’intervalle ou d’heure** | Nouveau `N🔔` | Recalcul immédiat depuis le nouvel ancrage / la nouvelle heure | Réinitialisé si nouvel ancrage |
| **Rappel désactivé** | Masqué (C7) | « Rappel désactivé » (pas de décompte) | Non pertinent |

### 2.3 Actualisation du décompte

- La sous-ligne n’est ouverte que ponctuellement (`infoOpen`). À l’ouverture, `ReminderConsultationLabel` charge `reminder` + `nextDue` à la volée : le décompte est immédiatement frais.
- Pendant que la sous-ligne reste ouverte : réutiliser `onReminderSurfaceChanged` (V4-12) pour rafraîchir après mutation + un rafraîchissement léger (ex. à la minute uniquement quand `< 24 h` et sous-ligne montée, annulé au `dispose`). Aucun polling global.

---

## 3. Roulette d’intervalle (1 à 90 jours)

### 3.1 Mutualisation avec l’existant (**démontré**)

- `InventoryCompactRoulette` est **déjà** le composant unique (V4-11-AUD-01) utilisé en édition inline dans l’arborescence Biens (`valuationEditing` dans Zone B : `showChrome: false`, hauteur `34`, `itemExtent: 17`, `kTouchSlop` local restauré, validation ✓ / annulation en Zone C).
- Une liste de **90 crans** (`1`…`90` j) est très courte comparée aux 20 001 crans de la roulette financière : le fling natif `FixedExtentScrollPhysics` parcourt 1 → 90 en 1 à 2 gestes sans friction particulière.
- **Intégration Actions :** tap sur `N🔔` passe la ligne en mode édition d’intervalle inline (session exclusive via `TreeInteractionCoordinator`, comme `valuationEditing` dans Biens) :
  - `ReminderFrequencyTrailing` est remplacé en place par `InventoryCompactRoulette` (`1`…`90`), avec ✓ en Zone C (ou commit au relâchement / fermeture selon décision ergonomique alignée Biens).
  - La colonne conserve `TreeHierarchy.reminderColumnWidth` (largeur compacte, hauteur 34) — aucune dérive de densité ni de géométrie.
  - Le cycle `1→3→7→14→30` (`cycleReminderInterval` / `ReminderDefaults.quickCycleDays`) est remplacé par la roulette sur la ligne principale.

### 3.2 Incidences techniques (1 à 90 jours)

| Couche | Incidence |
|---|---|
| **SQLite (`Reminders`)** | **Aucune** : `interval_days INTEGER CHECK >= 1` accepte déjà `1..90` |
| **Sauvegarde (données 7)** | **Aucune** : `interval_days` est déjà sérialisé comme entier ≥ 1 |
| **Planification Android** | **Aucune** : `ReminderPolicy` et `ReminderPolicyClock` gèrent tout entier `≥ 1` sur la même chaîne autonome (V4-04-C2) |
| **Validation domaine** | Ajouter une borne haute produit (`1..90`) si retenue comme invariant, ou la limiter à la roulette UI en conservant la compatibilité lecture pour d’éventuels rappels existants `> 90` j (même principe que `_offStepCents` en valorisation) |
| **Fiche Action (`ReminderDurationControl`)** | Décision à trancher : harmoniser la fiche sur `1..90` j (ou roulette identique) vs conserver jours/semaines libres |

---

## 4. Personnalisation de l’heure depuis la fiche Action

### 4.1 Capacités déjà en place (**démontré**)

- `ReminderPolicy` (Dart) et `ReminderPolicyClock` (Kotlin) **prennent déjà `hour` et `minute` en paramètres** sur toutes leurs fonctions (`nextMorningAfter`, `firstDueAfterActivation`, `nextDueOnGrid`, `nextDue`, `snoozeUntilFromDuration`, `isBellRelevant`).
- `ReminderScheduleEntry` (Kotlin / SharedPreferences) **stocke et relit déjà `morningHour` et `morningMinute`**.
- L’effort structurel se concentre donc uniquement sur la **persistance métier** (SQLite + backup) et le **câblage** `InventoryEngine` → `ReminderScheduler` → `ActionCreationScreen`.

### 4.2 Incidences détaillées

| Dimension | Incidence qualifiée |
|---|---|
| **Modèle de données (`InventoryReminder` / SQLite)** | Ajouter `reminder_hour INTEGER NOT NULL DEFAULT 8 CHECK (0..23)` et `reminder_minute INTEGER NOT NULL DEFAULT 0 CHECK (0..59)` (ou `reminder_hour` seul si granularité à l’heure pleine — voir §6). **Migration SQLite 22 → 23** non destructive (`ALTER TABLE reminders ADD COLUMN ... DEFAULT 8 / 0`) : tous les rappels existants conservent automatiquement **08:00**. |
| **Sauvegarde / restauration** | Passer `backupDataSchemaVersion` de **7 → 8** (champs optionnels à l’import des archives 6–7, défaut `8` / `0` ; exportés en schéma 8). Compatibilité ascendante intégrale préservée. |
| **Contrats temporels** | Remplacer la constante `ReminderDefaults.morningHour/Minute` lors des appels à `ReminderPolicy` par l’heure/minute du rappel (`08:00` par défaut). |
| **Report (`snoozeReminder`)** | `snoozeUntilFromDuration` utilise déjà `(hour, minute)` : le report s’aligne naturellement sur l’heure choisie du rappel. |
| **Modification de l’heure d’un rappel existant** | **Point d’attention :** changer l’heure sans changer `interval_days` doit-il recalculer la grille sur l’ancrage existant (préserve le jour d’échéance) ou réancrer `anchor_at = now` ? Recalculer sur l’ancrage existant + `reconcileIds` préserve l’échéance métier et est plus prévisible. |
| **Fuseau horaire / heure saisonnière (DST)** | Préservé : `ReminderPolicy` et `ReminderPolicyClock` travaillent en **heure murale locale** (`LocalDateTime` / `DateTime` local), pas en `24h × N`. `ReminderLifecycleReceiver` réarme déjà sur `TIME_SET` / `TIMEZONE_CHANGED`. |
| **Livraison Android effective** | Les alarmes restent **inexactes** (`setAndAllowWhileIdle`, V4-01) : l’heure choisie est une **heure souhaitée** (livraison au plus tôt à cette heure, généralement dans l’heure qui suit, sous réserve de Doze/OEM). Le libellé en fiche doit refléter « heure souhaitée » (sans promesse à la minute). |

---

## 5. Dépendances avec les chantiers parallèles

| Chantier | Relation |
|---|---|
| **Consolidation des roulettes de valorisation (V4-11-AUD-01 / en cours)** | Partage `InventoryCompactRoulette` et le pattern d’édition inline Zone B + validation Zone C (`valuationEditing`). Tout raffinement d’ergonomie de `InventoryCompactRoulette` bénéficie directement à la roulette d’intervalle 1–90 j sans duplication. |
| **Sous-lignes informationnelles (V4-12 compteurs/sous-lignes)** | `_ActionInfoInline` est stabilisé ; l’évolution est strictement confinée à `ReminderConsultationLabel`. |
| **V4-14 (roulettes de position arborescentes)** | Indépendant (`itemBuilder` optionnel ajouté à `InventoryCompactRoulette`, mode texte intact). |
| **V4-12 (consolidation rappels)** | Acquis intégralement préservés : contenu OS (action + bien), canal `inventory_reminders_v2` HIGH, pastille cloche et `onReminderSurfaceChanged`. |

---

## 6. Décisions fonctionnelles complémentaires à arbitrer avant réalisation

| # | Question | Options |
|---|---|---|
| **D1** | Granularité de l’heure en fiche Action | **Heures pleines** (00 h…23 h, roulette 24 crans — sobre, cohérent avec livraison inexacte) vs **heures + minutes** (ex. pas de 15 min) |
| **D2** | Validation de la roulette inline `1..90` j dans l’arbre Actions | **✓ explicite en Zone C** (identique à la roulette financière Biens) vs **enregistrement au relâchement / fermeture** |
| **D3** | Borne `90` jours en fiche Action (`ReminderDurationControl`) | Aligner la fiche sur `1..90` j vs conserver la saisie libre jours/semaines en fiche (la roulette inline affichant 1..90 + valeur hors plage conservée) |
| **D4** | Modification de l’heure sur un rappel actif | **Conserver `anchor_at`** (décale l’heure sans réinitialiser le cycle) vs réancrer un nouvel intervalle complet |

---

## 7. Orientations de consolidation et recommandation

### Classification des travaux

- **Adaptations de présentation (sans changement de schéma) :**
  1. Remplacer la répétition d’intervalle dans `ReminderConsultationLabel` par le décompte avant `nextDue` (avec distinction explicite *pertinent*, *reporté*, *désactivé*).
  2. Remplacer le tap de cycle `1→3→7→14→30` sur `ReminderFrequencyTrailing` par l’édition inline `InventoryCompactRoulette` (`1..90` j) sur le modèle `valuationEditing` de Biens.
- **Évolution structurelle légère (schéma + contrat) :**
  3. Ajouter `reminder_hour` (et `reminder_minute` si D1 le retient) en SQLite **23** (`DEFAULT 8 / 0`) et backup **8** (import 1–8), câbler `ReminderPolicy` / `ReminderScheduler`, et exposer le sélecteur d’heure dans `ActionCreationScreen` (« Heure souhaitée »).

### Recommandation argumentée

Engager un **mandat de consolidation unique mais séquencé** (ou deux livraisons courtes : **1. décompte + roulette 1–90 j** sans migration, puis **2. heure personnalisable** avec migration SQLite 23 / backup 8) après arbitrage de **D1–D4** :

- **Recommandation sur D1–D4 :** D1 = **heures pleines (00 h–23 h)** via `InventoryCompactRoulette` (cohérent avec l’alarme inexacte Android et minimal en friction) ; D2 = **✓ en Zone C** (cohérence stricte avec la roulette financière Biens) ; D3 = **compatibilité lecture `> 90` j** ; D4 = **conserver `anchor_at`** lors d’un changement d’heure.
- Réutilisation maximale : `InventoryCompactRoulette`, `TreeInteractionCoordinator`, `ReminderPolicy` / `ReminderPolicyClock` (déjà paramétrés en heure/minute), `ReminderScheduleEntry` (déjà prêt), et `onReminderSurfaceChanged` (V4-12).

---

## 8. Vérifications et verdict

| Vérification | Niveau de preuve |
|---|---|
| `ReminderPolicy` / `ReminderPolicyClock` / `ReminderScheduleEntry` supportent déjà `hour`/`minute` | **Démontré** (lecture code Dart & Kotlin) |
| `ReminderConsultationLabel` répète l’intervalle sans décompte | **Démontré** (lecture `reminder_config_panel.dart`) |
| `InventoryCompactRoulette` déjà mutualisée en édition inline Zone B | **Démontré** (lecture `inventory_tree_screen.dart` + V4-11-AUD-01) |
| SQLite `interval_days >= 1` sans borne haute ; pas de colonne heure | **Démontré** (lecture `inventory_database.dart`, `backup_codec.dart`) |
| Comportement tactile roulette 1–90 j et rendu sous-ligne sur Motorola | **Non vérifié** (hors périmètre audit documentaire) |

### Verdict

### **QUALIFICATION ÉTABLIE — PRÊT POUR ARBITRAGE (D1–D4) PUIS CONSOLIDATION CIBLÉE**

Les trois orientations s’appuient directement sur l’infrastructure existante sans refonte : le décompte et la roulette `1..90` j sont des adaptations de présentation pures ; la personnalisation de l’heure est déjà préparée dans le moteur temporel Dart/Kotlin et ne demande qu’une migration non destructive SQLite 22→23 / backup 7→8 et un sélecteur en fiche Action.

**Arrêt.** Aucune modification engagée. Aucun mandat de réalisation ouvert.
