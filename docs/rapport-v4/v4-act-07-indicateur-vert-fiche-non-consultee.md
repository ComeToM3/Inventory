# V4-ACT-07 — Indicateur vert transversal de fiche non consultée

**Date :** 15 décembre 2026  
**Identifiant :** `v4-act-07`  
**Mandat :** V4-ACT-07  
**Base :** V4-ACT-01…06 · contrats §3.8 · UX Principles  
**Version :** `2.0.0` — *installé* `versionCode=12174` (Motorola `ZT322P23HJ`, arm64)  
**Nature :** peinture commune + leveurs fiche complète — finalisation §3.8  

---

## 1. Composants communs réutilisés

| Élément | Rôle |
|---|---|
| `TreeHierarchyGutter` / guides | Géométrie arborescente inchangée |
| **`TreeUnconsultedIndicator`** (nouveau) | Slot fixe 8 dp + point `mintDeep` ; mutualisé Biens / Stock / À acheter / Actions |
| `awaitingSheetConsultation` (ACT-05) | Persistance SQLite 24 + backup 9 |
| Poseurs ACT-05/06 | Rapide, objectif, acquisition, bien indirect, sœur |
| `InventoryCreationScreen` / `ActionCreationScreen` | Levée à l’ouverture en édition |
| Contrôleurs arbre / Actions | `markSheetConsulted` + rafraîchissement cache |

---

## 2. Adaptations effectuées

### 2.1 Représentation

- Colonne réservée **constante** à gauche du gutter (avant les traits).
- Présente ou absente : **même largeur** → pas de décalage d’indentation / Zone C.
- Appliquée aux lignes nœud (Biens/Stock/À acheter) et branches / feuilles Actions.
- Chemins condensés, sous-lignes, création rapide / sœur : slot vide (alignement).

### 2.2 Pose (§3.8) — couverture

| Parcours | Pose | État |
|---|---|---|
| Triple clic rapide (3 espaces) | nœud `true` | ACT-05/06 |
| Fiche Créer / + / FAB Action | `false` | préservé |
| Objectif → action | action `true` | ACT-05 |
| Acquisition → nouveau Bien/Stock | destination `true` | ACT-05 |
| Acquisition → existant | — | préservé |
| Création indirecte bien (fiche Action) | bien `true`, action `false` | ACT-05/06 |
| Triple clic sœur | action `true` | ACT-06 |
| « À classer » / racines | `false` | ACT-03/05 |

Aucun nouveau poseur métier ajouté ; branchement UI sur le flag existant.

### 2.3 Levée

- Ouverture fiche Bien/Stock/À acheter (`existing`) → `markSheetConsulted` dès `initState` (y compris annulation ultérieure).
- Ouverture fiche Action en édition → idem.
- Sous-ligne, rename rapide, cloche, expansion : **ne lèvent pas**.
- Cache arbre / projection Actions rafraîchi immédiatement.

---

## 3. Persistance et cohérence

- Redémarrage / move / rename : flag inchangé (colonne métier).
- Backup / restore schéma 9 : champ conservé (ACT-05).
- Migration historique : défaut `false`.
- Affichage après création / consultation : via `_applyConfirmedNode` / `reloadActionsOnly` — sans redémarrage.

---

## 4. Qualification

| Critère | Niveau | Résultat |
|---|---|---|
| Géométrie slot / guides | *testé* | OK — `tree_unconsulted_indicator_test` |
| Leveurs contrôleurs nœud / action | *testé* | OK — `act07_…_test` |
| Objectif pose action ; fiche ne pose pas | *testé* | OK |
| Non-régression ACT-05/06 / projection / gestes | *testé* | OK (suites ciblées) |
| `flutter build apk … --build-number=12174` | *compilé* | OK (APK préexistant réutilisé) |
| Identité APK | *vérifié* | `io.github.cometom3.inventory` · `versionCode=12174` · `versionName=2.0.0` |
| Installation `adb install -r` (via `adb_inventory.py`) | *installé* | OK — appareil `ZT322P23HJ` |
| `versionCode` installé | *observé* | `12174` |
| Conservation `firstInstallTime` | *observé* | `2026-11-25 23:22:32` (inchangé) ; `lastUpdateTime=2026-12-15 16:27:07` |
| Lancement Inventory (`ensure` + focus) | *observé* | Premier plan OK — **pas** une réception ergonomique |
| Réception visuelle 4 espaces | *réceptionné* | **En attente** (hors mandat livraison) |

---

## 5. Fichiers principaux

- `lib/app/tree/tree_hierarchy.dart` — `TreeUnconsultedIndicator`
- `lib/app/inventory_tree_screen.dart` / `actions_tree_screen.dart`
- `lib/app/inventory_tree_controller.dart` / `actions_tree_controller.dart`
- `lib/app/inventory_creation_screen.dart` / `actions/action_creation_screen.dart`
- `test/app/tree/tree_unconsulted_indicator_test.dart`
- `test/core/domain/act07_sheet_consultation_indicator_test.dart`

---

## 6. Limites et verdict

**Livré :** indicateur vert commun, couverture poseurs §3.8, leveurs fiche complète, tests, **installation cumulative ACT-03…07** sur Motorola (`versionCode=12174`, données préservées).

**Limites :** réception ergonomique visuelle des quatre espaces non demandée ni attribuée dans ce mandat de livraison.

**Verdict :** finalisation de livraison V4-ACT-07 **satisfaite** (installé + rapport actualisé). Arrêt.
