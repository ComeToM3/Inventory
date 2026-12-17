# V4-ACT-05 — Création transactionnelle Bien–Action et persistance de l'indicateur transversal

**Date :** 14 décembre 2026  
**Identifiant :** `v4-act-05`  
**Mandat :** V4-ACT-05  
**Base :** V4-ACT-01 · V4-ACT-02 (§3.3, §3.6–3.8) · V4-ACT-03 · V4-ACT-04  
**Version code :** `2.0.0+6174` (inchangée — domaine / persistance, pas de build appareil)  
**Nature :** mécanismes métier + schéma + backup — sans fiche Action, FAB, swipe, triple clic sœur, ni point vert  

---

## 1. Mécanismes réutilisés

| Mécanisme | Rôle |
|---|---|
| `InventoryEngine._run` / transaction Drift | Atomicité de toute mutation publique |
| `_requireUniqueGoodsName` / `InventoryName.uniquenessKey` | Unicité globale Biens (V4-ACT-03) ; doublons historiques préservés |
| `SystemLocations` / `resolveAutomaticGoodsParentId` / `_ensureUnfiledGoodsLocation` | Destination « À classer » |
| `_createGoodsContextNode` / `createAction` / `_insertAction` | Prolongés (flag §3.8, unicité) |
| `_ensureObjectiveAction` | Pose indicateur sur action d’origine objectif |
| `acquireNeed` (création destination) | Pose indicateur sur nouveau bien / produit Stock |
| Backup codec / payload / writer / snapshot reader | Schéma données 8 → 9 |
| Drift `schemaVersion` 23 → 24 | Colonnes `awaiting_sheet_consultation` |

---

## 2. Développements effectués

### 2.1 Création transactionnelle Bien–Action

- **`createAction`** : association à un bien existant admissible (inchangée) ; paramètre optionnel `awaitingSheetConsultation` (défaut `false` = fiche présentée).
- **`createActionWithNewSimpleGoods`** : bien simple (nom seul, `NodeType.item`, quantité défaut) + action manuelle dans **une** transaction `_run`.
  - `parentId` null → `ensureUnfiledGoodsLocation` (« À classer »).
  - Unicité V4-ACT-03 avant insert ; échec → rollback (aucun bien ni action).
  - Bien : `awaitingSheetConsultation = true` ; action : `false` par défaut (fiche Action présentée — matrice §3.8).
- **`createActionWithNewGoodsContext`** : conservé ; paramètres de pose alignés (bien `true`, action `false` par défaut).

### 2.2 Conflits de noms

- **`listGoodsNameMatches(name)`** → `List<GoodsNameMatch>` : identité du nœud, `parentName`, `pathLabels` (racine → nœud).
- **`findGoodsNameConflict`** réutilise la même recherche (premier match).
- Aucune association automatique ; aucune mutation des doublons historiques.
- Création d’un nouveau bien avec clé homonyme → `duplicateGoodsName` (refus explicite).

### 2.3 État « fiche non consultée » (§3.8)

- Colonnes Drift `nodes.awaiting_sheet_consultation` et `actions.awaiting_sheet_consultation` (bool, défaut `false`).
- Modèles `InventoryNode` / `InventoryAction` + mapping moteur.
- APIs de levée : `markNodeSheetConsulted` / `markActionSheetConsulted` (idempotentes, définitives).
- Poseurs domaine branchés (matrice) :
  | Parcours | Pose |
  |---|---|
  | Triple clic rapide (`inventory_tree_screen` → `createNodeAt`) | nœud `true` |
  | Fiche Créer | défaut `false` |
  | Objectif → action | action `true` |
  | Acquisition → nouveau bien / Stock | destination `true` |
  | `createActionWithNewSimpleGoods` | bien `true`, action `false` |
  | « À classer » / racines | `false` |
- Pas de peinture gutter ni branchement transversal complet (V4-ACT-07).

### 2.4 Migration, sauvegarde, restauration

- Migration Drift `from < 24` : `addColumn` avec défaut `false` (historique = déjà consulté).
- Backup données **9** : champ `awaiting_sheet_consultation` exporté sur nodes et actions.
- Imports 1–8 : `putIfAbsent(…, false)` ; champ optionnel au codec.
- Identité « À classer » et associations `target_node_id` inchangées.

---

## 3. Garanties transactionnelles

- Toute création Bien–Action passe par `_run` → une transaction SQLite.
- Échec unicité, titre vide, parent invalide, etc. : **aucune** ligne partielle (prouvé par tests refus doublon / titre invalide).
- Associations par `target_node_id` ; containment et défauts métier inchangés.

---

## 4. Traitement des conflits de noms

1. Saisie d’un nom → `listGoodsNameMatches` pour UI future (ACT-06).
2. Choix explicite d’un match → `createAction(targetNodeId: …)`.
3. Création d’un nouveau bien malgré un match → refus `duplicateGoodsName`.
4. Doublons déjà en base : listés sans fusion ni correction silencieuse (ACT-03).

---

## 5. Cycle de vie de l’état fiche non consultée

| Étape | Comportement |
|---|---|
| Création (poseurs §3.8) | `true` |
| Création via fiche complète | `false` |
| Move / rename / update | inchangé (flag conservé) |
| Première ouverture fiche complète | `mark*SheetConsulted` → `false` définitif |
| Sous-ligne / cloche / rename rapide | ne lèvent pas (API non appelée) |
| Migration / backup ancien | `false` |
| Redémarrage / restore | flag restauré tel quel |

---

## 6. Mécanismes disponibles pour ACT-06 et ACT-07

| Consommateur | API / donnée |
|---|---|
| **ACT-06** (fiche Action, FAB, swipe, sœur) | `createAction`, `createActionWithNewSimpleGoods`, `listGoodsNameMatches`, `resolveAutomaticGoodsParentId`, `duplicateGoodsName` |
| **ACT-07** (point vert + poseurs/leveurs) | champ `awaitingSheetConsultation` ; `markNodeSheetConsulted` / `markActionSheetConsulted` ; poseurs déjà partiels (rapide, objectif, acquisition, bien indirect) |

---

## 7. Qualification et non-régression

### 7.1 Preuves (niveau)

| Critère | Niveau | Résultat |
|---|---|---|
| Action sur bien existant | *testé* | OK |
| Création transactionnelle + « À classer » | *testé* | OK |
| Parent explicite | *testé* | OK |
| Refus doublon + pas de partiel | *testé* | OK |
| Titre action invalide → rollback | *testé* | OK |
| `listGoodsNameMatches` | *testé* | OK |
| Objectif pose flag action | *testé* | OK |
| Cycle mark consulted | *testé* | OK |
| Défaut historique `false` | *testé* | OK |
| Backup/restore flag + association | *testé* | OK |
| « À classer » sans pose | *testé* | OK |
| Non-régression ACT-03 / ACT-04 / actions / backup | *testé* | OK (suites ciblées) |
| Installation / observation appareil | — | **Non réalisée** (hors périmètre UI ; pas de bump versionCode) |

Fichier : `test/core/domain/act05_transactional_action_and_sheet_flag_test.dart`.

Suites exécutées avec succès : ACT-05, `actions_engine_test`, `goods_name_uniqueness_and_unfiled_test`, `actions_tree_controller_test`, `test/core/backup/` (complet).

### 7.2 Hors périmètre (volontaire)

- Nouvelle fiche Action, FAB, swipe Biens, triple clic sœur.
- Peinture point vert et branchement transversal définitif des leveurs sur toutes les fiches.
- V4-ACT-06 / V4-ACT-07.

---

## 8. Fichiers principaux

- `lib/core/database/inventory_database.dart` (+ `.g.dart`)
- `lib/core/domain/inventory_engine.dart`, `inventory_models.dart`, `action_models.dart`
- `lib/core/backup/backup_contract.dart`, `backup_codec.dart`, `backup_payload.dart`, `backup_snapshot_reader.dart`, `backup_data_writer.dart`
- `lib/app/inventory_tree_controller.dart`, `inventory_tree_screen.dart` (pose rapide)
- `test/core/domain/act05_transactional_action_and_sheet_flag_test.dart`
- `test/core/backup/backup_v4_roundtrip_test.dart` (attente schéma 9)

---

## 9. État de livraison et verdict

**Livré :** mécanismes métier et de persistance demandés pour ACT-06/07 — création transactionnelle Bien–Action, API conflits, flag §3.8 (schéma 24 + backup 9), poseurs domaine partiels, tests déterministes.

**Limites :** pas d’UI indicateur ; leveurs non branchés sur les écrans de fiche ; pas d’install appareil ; `versionCode` non incrémenté.

**Verdict :** objectif V4-ACT-05 **satisfait** dans le périmètre domaine / persistance / qualification automatisée. Arrêt conformément au mandat.
