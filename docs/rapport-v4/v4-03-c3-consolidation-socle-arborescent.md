# V4-03-C3 — Consolidation architecturale du socle arborescent commun

**Date :** 5 décembre 2026  
**Nature :** consolidation architecturale (socle arborescent)  
**Base :** V4-03-C2 (`2.0.0+4101` / 6101)  
**Version livrée :** `2.0.0+4102` · Motorola arm64 **6102** · SQLite **19** · sauvegarde données **5**  
**Verdict :** **SOCLE ARBORESCENT CONSOLIDÉ — PRÊT POUR RÉCEPTION UTILISATEUR**

---

## 1. Observations initiales

Après C2, la projection et la création rapide Actions étaient conformes, mais l’arbre Actions rappelait une grammaire visuelle ancienne : indentation `12 + depth×16`, chevrons d’expansion, `IconButton` / `Dismissible`, absence de connexions hiérarchiques, densités et colonnes hors grille V3.

Les rapports C1/C2 mentionnaient surtout `TreeGesturePolicy` et la roulette — pas une mutualisation réelle des mécanismes consolidés en V3 (géométrie, gutter, trailing, session, balayage).

---

## 2. Causes démontrées

| Cause | Preuve |
|---|---|
| Géométrie hiérarchique privée dans `InventoryTreeScreen` | Indent, guides et colonnes non exportés ; Actions ne pouvait pas les consommer |
| Implémentation parallèle Actions | `actions_tree_screen.dart` : Listener sans slop, chevrons, indent 16 px, pas de `CustomPaint` de guides |
| Balayage parallèle | `Dismissible` Actions vs `_TreeSwipeRow` Biens (même intention, autre moteur) |
| Trailing parallèle | `IconButton` Material vs contrôles sans chrome V3 (`TreeTrailingButton`) |
| Réutilisation superficielle | Seuls délais / roulette partagés → apparence « ancienne » malgré C2 |

Ce n’était pas un composant obsolète encore référencé, mais une **reproduction indépendante** faute d’extraction du socle.

---

## 3. Cartographie avant correction

| Responsabilité | Biens / Stock / À acheter | Actions |
|---|---|---|
| Indent / guides / colonnes | Privé `inventory_tree_screen.dart` | Local `12+depth×16`, chevrons |
| Press / triple | Listener + `TreeInteractionCoordinator` | Listener local + compteurs locaux |
| Création rapide | `_QuickAddRow` + session `_ix` | Roulette locale hors session commune |
| Trailing `+` / ✓ / ✕ | `_TrailingCircleButton` (privé) | `IconButton` |
| Balayage | `_TreeSwipeRow` privé | `Dismissible` |
| Sous-ligne | Guides pass-through + feuille inline | Padding manuel + `IconButton` |

---

## 4. Duplications identifiées

- Géométrie d’indent et de guides (copie divergente).
- Détection de press (sans cancel au slop).
- Session d’interaction (états quick / info / taps locaux).
- Contrôles trailing.
- Infrastructure de balayage.

---

## 5. Composants obsolètes

Aucun fichier mort historique découvert hors périmètre. Les **classes privées** Biens devenant redondantes après extraction ont été retirées :

- `_HierarchyGuidePainter` / `_HierarchyGuideData` (remplacés par `TreeHierarchy*`)
- `_TrailingCircleButton` / `_TreeStrokePlusIcon` / painter associé
- `_SwipeAction` / `_TreeSwipeRow` / `_SwipeActionButton`

Aucun rapport historique supprimé.

---

## 6. Stratégie retenue

Ordre appliqué :

1. **Extraction (C)** de la géométrie, des trailing controls, du press detector et du swipe row.
2. **Réutilisation directe (A)** dans Actions (`TreeHierarchyGutter`, `TreeInteractionCoordinator`, `TreeSwipeRow`, `TreeTrailingButton`, `InventoryCompactRoulette`).
3. **Adaptation (B)** : création rapide = roulette (C2) dans la même session / géométrie de ligne.
4. **Remplacement (D)** de l’UI parallèle Actions (chevrons, indent 16, `Dismissible`, `IconButton`).

Pas de monolithe unique d’écran ; contrôleur métier Actions conservé.

---

## 7. Composants réutilisés / adaptés / extraits

**Nouveaux modules partagés**

| Module | Responsabilité |
|---|---|
| `lib/app/tree/tree_hierarchy.dart` | Indent 22, guides, gutter, colonnes B/C |
| `lib/app/tree/tree_trailing_controls.dart` | `TreeTrailingButton`, `TreeStrokePlusIcon` |
| `lib/app/tree/tree_row_press.dart` | Press avec slop / cancel |
| `lib/app/tree/tree_swipe_row.dart` | Panneaux de balayage |

**Déjà partagés, désormais réellement consommés par Actions**

- `TreeInteractionCoordinator` / `TreeInteractionSession`
- `TreeGesturePolicy` / `TreeGeometryPolicy` (via barrel `tree.dart`)
- `InventoryNodeLeading`, `InventoryCompactRoulette`

**Spécialisation Actions**

- Contenu de création rapide = roulette (pas de TextField / clavier).
- Feuille = action (icône drapeau) ; branche = nœud Biens.
- Opérations swipe = renommer + supprimer action (pas d’objectifs Biens).

---

## 8. Mécanismes et fichiers retirés / remplacés

- Implémentation visuelle parallèle Actions (chevrons, indent 16, `Dismissible`).
- États locaux de taps / info / quick remplacés par `_ix` (`TreeInteractionCoordinator`).
- Classes privées Biens listées §5, après branchement sur le socle.

---

## 9. Spécialisations restantes (justifiées)

| Espace | Spécifique |
|---|---|
| Biens / Stock / À acheter | `InventoryTreeController`, drag-and-drop, valorisation, niveaux Stock, swipe objectifs / achat |
| Actions | `ActionsTreeController` (projection C2), roulette, pas de drag, swipe limité rename/delete action |
| Commun | Géométrie, guides, press, session, trailing, swipe row, gestes |

Décisions C2 **préservées** dans le contrôleur (non touché fonctionnellement) et dans l’écran (roulette seule, confirmation immédiate).

---

## 10. Cartographie après correction

| Responsabilité | Implémentation avant | Implémentation après | Espaces utilisateurs | Preuve de mutualisation |
|---|---|---|---|---|
| Indent / connexions / colonnes | Privé Biens ; local Actions | `TreeHierarchy` + `TreeHierarchyGutter` | 4 espaces | Même module ; Actions importe `tree.dart` |
| Guides CustomPaint | Privé Biens | `TreeHierarchyGuidePainter` | 4 | Biens via alias ; Actions via gutter |
| Press ligne | Listener Biens ; Listener Actions | `TreeRowPressDetector` (Actions) ; Listener Biens inchangé fonctionnellement | Actions (+ API commune) | Module `tree_row_press.dart` |
| Session interaction | `_ix` Biens ; locaux Actions | `TreeInteractionCoordinator` | 4 | Actions instancie `_ix` |
| Trailing + / ✓ / ✕ | Privé Biens ; IconButton Actions | `TreeTrailingButton` / `TreeStrokePlusIcon` | 4 | Extraction + usage double |
| Balayage UI | `_TreeSwipeRow` ; `Dismissible` | `TreeSwipeRow` | 4 | Extraction ; Actions leading rename/delete |
| Création rapide | TextField Biens ; roulette Actions | Même ancrage session/géométrie ; contenu métier distinct | 4 | Session commune ; contenu spécialisé |
| Expansion | Tap Biens ; chevron Actions | Tap (plus de chevron Actions) | 4 | Même politique gestuelle |
| Projection / CRUD actions | `ActionsTreeController` | Inchangé (C2) | Actions | Tests projection OK |

---

## 11. Préservation des contrats

- Schéma SQLite **19** inchangé (vérifié sur appareil après install).
- Sauvegarde format 2 / données **5** : non touchée.
- Identités actions / associations / objectifs / intégrité : moteur et contrôleur non réécrits métier.
- Aucune réinitialisation de données (`adb install -r`).

---

## 12. Vérifications

| Vérification | Résultat |
|---|---|
| `flutter analyze` (tree + Actions + InventoryTreeScreen) | OK |
| `test/app/actions/actions_tree_controller_test.dart` | OK (C2) |
| `test/core/domain/actions_engine_test.dart` | OK |
| `test/app/tree/*` | OK |
| `test/app/main_navigation_creation_test.dart` | OK (1 skip ARCH-05) |
| Compilation APK arm64 | OK |
| Install Motorola `adb install -r` | Success |
| `versionCode` / `versionName` | **6102** / `2.0.0` |
| `PRAGMA user_version` | **19** |
| Observation tactile 4 espaces | **Non rejouée** — réception utilisateur requise |
| Lancement Activity | Observé (MainActivity resumed) |

---

## 13. Fichiers et version

**Code**

- `lib/app/tree/tree_hierarchy.dart` *(nouveau)*
- `lib/app/tree/tree_trailing_controls.dart` *(nouveau)*
- `lib/app/tree/tree_row_press.dart` *(nouveau)*
- `lib/app/tree/tree_swipe_row.dart` *(nouveau)*
- `lib/app/tree/tree.dart` (exports)
- `lib/app/inventory_tree_screen.dart` (branchement socle)
- `lib/app/actions/actions_tree_screen.dart` (réécriture UI)

**Docs**

- `docs/rapport-v4/v4-03-c3-consolidation-socle-arborescent.md` *(ce rapport)*
- `docs/inventory-documents-directeurs/Inventory-UX-Principles.md` §5 actualisé
- `docs/invetory-v4.md`, `docs/v4-contrats-actions-rappels.md` (références C3)
- Règle Cursor §4.1 déjà présente — non dupliquée

**Livrable**

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4102` |
| APK | `dist/android/inventory-v4-03-c3-socle-arborescent-2.0.0+4102-arm64-debug.apk` |
| Install | `adb install -r` → Success (device `192.168.0.51:36111`) |
| `versionCode` | **6102** |

---

## 14. Limites et réserves

- Parcours tactiles Actions / Biens / Stock / À acheter **non validés au doigt** dans cette session.
- `TreeRowPressDetector` est utilisé par Actions ; Biens conserve encore son `Listener` inline (comportement équivalent, extraction progressive possible hors mandat).
- Colonnes B (prix) absentes d’Actions : spécialisation métier, pas une divergence de grille A/C.
- V4-04 (rappels) **non commencé**.

---

## 15. Verdict

**SOCLE ARBORESCENT CONSOLIDÉ — PRÊT POUR RÉCEPTION UTILISATEUR.**

Implémenté · compilé · testé (projection / tree / analyze) · installé (6102, schéma 19) · non observé tactilement · réception utilisateur en attente.

Arrêt du mandat. Pas de commit. Pas de V4-04.
