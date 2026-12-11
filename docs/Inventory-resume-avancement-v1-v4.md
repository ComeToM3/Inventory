# Inventory — Reverse-engineering d’avancement (V1 → V4)

**Genre :** reconstruction technique à partir du code actuel  
**Public :** lecteur technique / administratif averti  
**Artefact inspecté :** dépôt `lib/` + `android/` · `pubspec.yaml` `2.0.0+6131`  
**Hors périmètre :** V5 et travaux postérieurs  
**Méthode :** observation du code vivant (pas une réécriture de l’historique git commit par commit). Les couches V1–V4 se lisent comme des **sédiments** encore présents dans le même binaire.

---

## 0. Verdict d’architecture

Inventory n’est pas une suite de réécritures. C’est **une seule application Android locale** dont le cœur n’a cessé de s’étendre :

```text
main.dart
  └─ InventoryApp(database)
       ├─ InventoryDatabase (Drift/SQLite, schemaVersion 22)
       ├─ InventoryEngine          ← seule porte d’écriture métier (~3100 lignes)
       ├─ ReminderScheduler        ← pont OS (MethodChannel + AlarmManager)
       └─ MainNavigationScreen
            ├─ InventoryTreeScreen × 3 espaces (Biens / Stock / À acheter)
            ├─ ActionsTreeScreen   (4ᵉ destination)
            └─ cloche → BellRemindersSheet
```

**Invariant permanent :** pas de backend, pas de compte, base dans le stockage privé Android (`getApplicationSupportDirectory`), package `io.github.cometom3.inventory`, `allowBackup="false"`.

**Lecture chronologique forcée par le code :**

| Couche | Signature encore visible |
|---|---|
| **V1** | `Node` unique, types `location` / `item` / `item_container`, valorisation exclusive, anti-cycles, retrait, `.invbackup` |
| **V2** | colonne `space`, racines permanentes, Stock / À acheter, médias, documents, icônes |
| **V3** | `lib/app/tree/*` (Option C), objectifs, orthographe d’affichage, assainissement schéma |
| **V4** | tables `actions` + `reminders`, 4ᵉ onglet, cloche, pont natif AlarmManager |

---

## 1. Cartographie du dépôt applicatif

Environ **83** fichiers Dart sous `lib/` (hors généré). Masses critiques :

| Fichier / dossier | Lignes (ordre) | Rôle reverse-engineering |
|---|---:|---|
| `inventory_tree_screen.dart` | ~3140 | UI arbre Biens/Stock/À acheter — plus gros écran |
| `inventory_engine.dart` | ~3110 | Règles métier + transactions Drift |
| `actions_tree_screen.dart` | ~1470 | UI Actions (projection sur chemins Biens) |
| `main_navigation_screen.dart` | ~900 | Shell 4 onglets + cloche + recherche |
| `inventory_database.dart` | ~660 | Schéma SQLite + CHECK métier |
| `lib/app/tree/` | ~1550 total | Socle gestuel / géométrie / session |
| `lib/core/backup/` | multiple | Codec `.invbackup` versionné |
| `android/.../reminders/` | Kotlin | Chaîne AlarmManager hors process Flutter |

Séparation observée (et respectée dans le câblage) :

| Couche | Emplacement | Responsabilité |
|---|---|---|
| Bootstrap | `main.dart`, `inventory_app.dart` | DB → engine → scheduler → UI |
| Présentation | `lib/app/` | écrans, navigation, formulaires |
| Interaction arbre | `lib/app/tree/` | gestes, session, géométrie (sans I/O métier) |
| Domaine | `lib/core/domain/` | modèles + `InventoryEngine` |
| Persistance | `lib/core/database/` | Drift tables + migrations |
| Sauvegarde | `lib/core/backup/` | export / restore / journal |
| Médias / icônes | `lib/core/media/`, `lib/core/icons/` | fichiers locaux + résolution |
| Rappels OS | `lib/core/reminders/` + Kotlin | planification, pas vérité métier |

---

## 2. Modèle de données reconstruit

### 2.1 Entité centrale : `nodes`

Table Drift `Nodes` — un enregistrement = un élément d’arbre. La diversité métier V2+ repose sur **`space` + `node_type` + CHECKs SQL**, pas sur des tables séparées par espace.

Champs structurants (extrait) :

| Colonne | Sens reverse-engineering |
|---|---|
| `space` | `'goods' \| 'stock' \| 'to_buy'` — introduite V2 (défaut `'goods'` = héritage V1) |
| `node_type` | `'location' \| 'item' \| 'item_container'` — socle V1 |
| `parent_id` | hiérarchie ; FK composite `(inventory_id, parent_id)` → `nodes` ; `ON DELETE RESTRICT` |
| `quantity` | Biens = pièces ; Stock = niveau 0..4 ; À acheter = acquis partiel |
| `value_mode` / cents / sentimental | valorisation exclusive Biens |
| `stock_unit` / `stock_reference` | Stock uniquement |
| `desired_quantity` / `target_price_cents` | À acheter uniquement |
| `objective` | V3 — `none\|sell|…` (CHECK texte) |
| `photo_rel_path` / `icon_key` | V2 médias / icônes |
| `status` | `active\|withdrawn\|acquired\|abandoned` |

Les **contraintes CHECK** dans `inventory_database.dart` sont la spécification exécutable : elles interdisent physiquement un bien Stock avec valorisation, un emplacement avec quantité, un retrait hors Biens, etc. Reverse-engineering utile : **lire les CHECK avant les écrans**.

### 2.2 Tables satellites (ordre d’apparition logique)

```text
inventories                 (singleton technique)
nodes                       (V1, enrichi V2/V3)
stock_movements             (V2 Stock)
purchase_events             (V2 À acheter)
node_documents              (V2 documents)
app_preferences             (préférences sauvegardables)
local_verification_entries  (fossile DEV-01 — toujours dans le schéma)
restoration_journal_entries (intégrité restore)
actions                     (V4)
reminders                   (V4)
```

### 2.3 Racines permanentes

`PermanentRoots` fixe trois UUID stables (`…010` Biens, `…011` Stock, `…012` À acheter), nom d’affichage « Inventaire ». Pas de 4ᵉ racine SQLite pour Actions : l’espace Actions est une **projection** sur les nœuds Biens + lignes `actions`.

### 2.4 Actions (V4)

```text
actions
  id, inventory_id, target_node_id, title, origin, notes?, timestamps
  FK (inventory_id, target_node_id) → nodes  ON DELETE RESTRICT
  origin ∈ manual | objective_sell | objective_donate | objective_repair
```

Invariant moteur : `_requireAdmissibleActionTarget` → espace **goods** uniquement.

### 2.5 Rappels (V4)

```text
reminders
  node_id XOR action_id   (CHECK SQL)
  interval_days ≥ 1
  enabled, anchor_at, snooze_until
  index unique partiel par nœud / par action
```

Politique produit actuelle dans le code : **création / mutation côté nœud refusée** (`reminderEligible => false`, `_requireAdmissibleReminderNode` throw). Les lignes `node_id` legacy peuvent rester en base mais ne sont plus planifiées.

### 2.6 Versions de schéma

```text
schemaVersion = 22

onUpgrade:
  from < 20  →  DROP + recreate (décision V3-ARCH-04-C2 : pas de migration incrémentale ancienne)
  from < 21  →  alter nodes (Stock admet quantity = 3 = 3/4)
  from < 22  →  ADD actions.notes
```

**Implication reverse-engineering :** l’histoire fine des schémas 1–19 n’est plus dans les migrations ; elle survit dans les **sauvegardes** (schémas données 1–7) et les rapports.

---

## 3. Couche domaine : `InventoryEngine`

Fichier monolithique volontaire : **une seule API d’écriture**. Les écrans ne parlent pas SQL.

Surface API regroupée par sédiment :

| Famille | Exemples de méthodes | Couche |
|---|---|---|
| Arbre / CRUD | `createNode`, `renameNode`, `moveNode`, `deleteNodePermanently` | V1 |
| Intégrité | `_requireValidParent`, détection `cycleDetected` | V1 |
| Valorisation | `setValuation`, totaux sous-arbre | V1 |
| Retrait | `withdrawItem`, `getWithdrawnItems` | V1 |
| Recherche | `searchNodes` | V1 |
| Espaces / racines | `ensurePermanentRoot`, filtrage `space` | V2 |
| Stock | `cycleStockLevel`, `setStockLevel`, mouvements | V2→V4 (5 niveaux) |
| À acheter | `acquireNeed`, `abandonNeed`, `purchase_events` | V2 |
| Objectifs | sync → actions d’origine objective | V3→V4 |
| Actions | `createAction`, `deleteAction`, `listActionsForTarget` | V4 |
| Rappels | `configureActionReminder`, `cycleReminderInterval`, `listBellReminders` | V4 |

Pattern d’exécution : `_run(() async { … })` (sérialisation / transaction autour des écritures). Callback `onReminderSchedule` découple le moteur du planificateur OS.

---

## 4. Couche interaction : reverse-engineering de l’arbre

### 4.1 Pourquoi `lib/app/tree/` existe

Avant V3, gestes et layout étaient embrouillés dans l’écran. Le code actuel isole :

| Module | Contrat |
|---|---|
| `TreeGesturePolicy` | timings (350 ms / 850 ms), slots de balayage, éligibilités |
| `TreeInteractionSession` | état transitoire immuable (swipe, quick create, valuation, drag…) |
| `TreeInteractionCoordinator` | transitions d’état (un geste à la fois) |
| `TreeGeometryPolicy` | ancrages / hold, pas de pixels métier figés ailleurs |
| `TreeHierarchy` | indent, coudes, zones B/C (prix, rappel, action) |
| `TreeSwipeRow` / `TreeRowPressDetector` | reconnaissance tactile |

### 4.2 Grammaire reconstruite (Biens typique)

| Geste | Seuil / mécanisme | Effet typique |
|---|---|---|
| Clic | compteur + fenêtre `tripleGap` 350 ms | expand / contexte |
| Appui moyen | ≥ 350 ms et < 850 ms | sous-ligne info |
| Triple clic | 3 taps dans la fenêtre | création rapide |
| Appui long | ≥ 850 ms + `dragTouchSlop` 56 | drag & drop |
| Balayage L→R | slots 44 dp | renommer / retirer / supprimer |
| Balayage R→L | | objectifs (Biens) ou acheter/abandonner |
| Tap zone valeur | | édition inline financière / cœurs |

`reminderEligible(node) => false` montre un **recentrage produit visible dans la politique** : le code a gardé le crochet « rappel sur nœud » mais l’a neutralisé (V4-05-C6).

### 4.3 Trois espaces, un moteur UI

`InventoryTreeScreen` est paramétré par `InventorySpace`. Les différences (roulette Stock, acquisition À acheter, objectifs Biens) sont des **branches de politique**, pas des forks d’architecture.

`ActionsTreeScreen` réutilise la même famille (`TreeHierarchy`, press detector, swipe) mais projette :

- structure = chemins Biens des cibles ;
- feuilles = `InventoryAction` ;
- trailing rappel actif sur actions.

### 4.4 Présentations densifiées (fin V4)

`TreeHierarchy` encode la densité sans second moteur :

- titres à **15** sp (non réduits) ;
- compacité via `locationVerticalPadding` ;
- colonnes fixes : prix 56 · rappel 44 · action 40 ;
- indent calculé pour que les embranchements restent lisibles (`minElbowRun`).

Les variantes par espace (icônes seules, chemin `A › B › C` Actions) vivent dans les écrans, sur ce socle commun.

---

## 5. Shell applicatif et navigation

`MainNavigationScreen` :

- `IndexedStack` : 3 `InventoryTreeScreen` + `ActionsTreeScreen` ;
- `NavigationBar` 4 destinations ;
- cloche AppBar → `engine.listBellReminders()` → sheet → navigation contextuelle **sans mutation métier** ;
- recherche / historiques / paramètres en overlays ou routes secondaires.

Boot (`InventoryApp`) :

1. charge orthographe (`TitleOrthography`) ;
2. initialise `ReminderScheduler` + permission + `reconcileAll` ;
3. inspecte `RestorationRecovery` (journal de restore) ;
4. éventuellement ouvre un rappel depuis notification pending.

---

## 6. Sauvegarde : protocole reverse-engineeré

Fichier `.invbackup` — contrat dans `backup_contract.dart` / codec dans `backup_codec.dart`.

```text
Framing format_version = 2
Payload data_schema_version = 7 (export courant)
Imports acceptés : format 1..2 · données 1..7
```

Évolution logique du payload (commentaires code) :

| Données | Contenu |
|---:|---|
| 1 | V1 sans `space` |
| 2 | nœuds avec `space` |
| 3 | Stock / achats / prefs / documents + manifeste médias |
| 4 | même forme JSON que 3 (compat lecteur) |
| 5 | + `actions` |
| 6 | + `reminders` |
| 7 | + `notes` sur actions |

Mécanismes de confiance : magic `INVENTORY-BACKUP`, SHA-256 payload, journal `restoration_journal_entries` (pending → db_ready → committed), plafond souple 512 Mo.

---

## 7. Rappels OS : chaîne hors Flutter

Reverse-engineering du pont Android :

```text
InventoryEngine  →  ReminderScheduleRequest
       ↓
ReminderScheduler (Dart)
       ↓ MethodChannel io.github.cometom3.inventory/reminders
ReminderMethodChannel / ReminderAlarmController (Kotlin)
       ↓
AlarmManager (un alarm par rappel, récurrence sans horizon Flutter)
       ↓
ReminderAlarmReceiver → notification → event channel → UI
+ ReminderLifecycleReceiver (BOOT) → rescheduleAllFromStore
```

Règles pures (testables sans OS) : `ReminderPolicy` (matin 08:00, grille calendaire, snooze).  
Constantes UX : cycle `1 → 3 → 7 → 14 → 30` jours (`ReminderDefaults.quickCycleDays`).

---

## 8. Chronologie forcée par les sédiments code

### V1 — Fossile fondateur (encore le squelette)

Ce qui reste **structurellement V1** :

- hiérarchie universelle bien/contenant ;
- moteur anti-cycles + suppressions restrictives ;
- valorisation financière XOR sentimentale ;
- retrait + historique ;
- backup local nommé `.invbackup` ;
- identité Android et hors-ligne.

Fossile explicite : table `local_verification_entries` (écran technique DEV-01) toujours créée.

### V2 — Spécialisation par `space` sans casser le nœud

Ajouts toujours présents :

- `InventorySpace` + CHECK `space IN (...)` ;
- racines permanentes ;
- Stock (aujourd’hui 5 niveaux dans `StockLevel`) ;
- À acheter + `purchase_events` + acquisition atomique ;
- `GoodsPhotoStore` (WebP q80) / `GoodsDocumentStore` ;
- dictionnaire d’icônes local ;
- navigation multi-espaces (3, puis 4 en V4).

### V3 — Extraction du moteur gestuel + maturité

Traces code :

- dossier `lib/app/tree/` commenté Option C / ARCH-03 ;
- `ItemObjective` ;
- `title_orthography` + assets `assets/spelling/` ;
- politique de migration « recreate si from < 20 » ;
- socle `test/` + `docs/testing.md`.

### V4 — Intentions + mémoire périodique

Traces code :

- 4ᵉ destination + `ActionsTreeController` ;
- table `actions` + sync objectifs ;
- table `reminders` + cloche ;
- recentrage C6 : rappels **Actions only** (politique + refus moteur) ;
- Kotlin AlarmManager ;
- backup données 5→7 ;
- densification visuelle dans `TreeHierarchy` / présentations d’écran.

---

## 9. Matrice de preuves (affirmation → ancrage)

| Affirmation produit | Ancrage code |
|---|---|
| App 100 % locale | Pas de client HTTP dans `pubspec` ; DB support dir ; `allowBackup=false` |
| Quatre espaces UI | `NavigationBar` 4 `NavigationDestination` |
| Trois espaces de données | `enum InventorySpace` à 3 valeurs ; Actions hors enum |
| Action liée à un bien | `target_node_id` NOT NULL + FK RESTRICT + check goods |
| Pas d’agenda utilisateur | `interval_days` / `anchor_at` internes ; pas de champ « date d’échéance » métier |
| Rappels sur Actions | `configureActionReminder` OK ; node path throw / `reminderEligible=false` |
| Stock 5 niveaux | `StockLevel` 0..4 · CHECK `quantity IN (0,1,2,3,4)` |
| Sauvegarde évolutive | `backupDataSchemaVersion = 7` · min import 1 |
| Schéma courant | `schemaVersion => 22` |
| Version build | `2.0.0+6131` |
| Notifications | `POST_NOTIFICATIONS` + package Kotlin `reminders` |

---

## 10. Comment rejouer l’inspection

```text
1. Lire inventory_database.dart (CHECK + schemaVersion)     → contrat données
2. Parcourir la surface InventoryEngine                     → capacités métier
3. Lire TreeGesturePolicy + TreeInteractionSession          → grammaire UI
4. Lire MainNavigationScreen                                → shell produit
5. Lire backup_contract.dart                                → continuité
6. Lire ReminderScheduler + android/.../reminders           → mémoire active OS
7. Contrôler pubspec.yaml + AndroidManifest                 → frontières plateforme
```

Commandes utiles :

- `flutter test --concurrency=1` — socle non-régression  
- `flutter analyze lib test` — hygiène statique  

---

## 11. Limites de cette reverse-engineering

- Ce document décrit l’**état actuel** et les sédiments visibles ; il ne reconstitue pas chaque mandat jour par jour.
- Les migrations SQLite &lt; 20 sont volontairement détruites/recréées : l’archéologie fine passe par `docs/rapport-v*` et les fichiers `.invbackup` anciens.
- Une preuve code ≠ réception tactile utilisateur ; le tactile reste documenté dans les rapports d’appareil.

---

## 12. Synthèse

Inventory V1→V4, vu depuis le code, est une **accrétion disciplinée** autour d’un nœud hiérarchique et d’un moteur unique :

1. **V1** pose l’atome (nœud, intégrité, local) ;  
2. **V2** multiplexe l’atome en trois espaces + médias ;  
3. **V3** industrialise l’interaction et assainit le socle ;  
4. **V4** ajoute une couche d’intentions (`actions`) et une mémoire périodique (`reminders` + AlarmManager), sans casser la grammaire d’arbre.

Le produit final lisible dans `2.0.0+6131` est cohérent avec cette stratigraphie.

---

*Reverse-engineering documentaire — décembre 2026 — sources : code `lib/` / `android/`, contrats backup, schéma Drift 22.*
