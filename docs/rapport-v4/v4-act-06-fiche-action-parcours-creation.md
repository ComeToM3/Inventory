# V4-ACT-06 — Fiche Action et consolidation des parcours de création

**Date :** 14 décembre 2026  
**Identifiant :** `v4-act-06`  
**Mandat :** V4-ACT-06  
**Base :** V4-ACT-01…05 · V4-17 · contrats §3.2–3.3 · §3.6–3.8  
**Version :** `2.0.0` — APK installé `versionCode=12173` (arm64)  
**Nature :** parcours de création Actions + fiche — sans point vert / ACT-07  

---

## 1. Composants et mécanismes réutilisés

| Élément | Rôle |
|---|---|
| `ActionCreationScreen` | Prolongé (modes libre / préassocié / édition) |
| `InventoryHierarchyStepSelector` (V4-17) | Sélection biens + `+` → mode nom |
| `ActionsTreeController` | `loadAllAdmissibleGoodsTargets`, `createActionForGoods`, `createActionWithNewSimpleGoods` |
| APIs ACT-05 | Unicité, « À classer », transaction, `listGoodsNameMatches`, flag §3.8 |
| Projection ACT-04 | Accueil des nouvelles feuilles sous le host |
| `TreeInteractionCoordinator` / inline rename | Création sœur (champ titre vide) |
| Navigator Actions (`_actionsNavKey`) | Ouverture fiche depuis FAB / Biens / édition |

---

## 2. Adaptations de la fiche Action

- Ouverture **sans** bien préassocié (FAB) ou **avec** `fixedTarget` (swipe Biens).
- Titre manuel **initialement vide** (plus de préremplissage avec le nom du bien).
- Association obligatoire à la **validation** seulement.
- Sélecteur hiérarchique plein Inventaire (`loadAllAdmissibleGoodsTargets`) : emplacements pour le contexte, biens / contenants admissibles pour l’association.
- `+` : bascule vers champ « Nouveau bien » ; retour sélection sans perdre intention / précisions.
- Homonymes : `listGoodsNameMatches` → présentation nom · emplacement + association explicite ; création d’un autre bien exige un nom distinct (ACT-03).
- Enregistrement : `createAction` ou `createActionWithNewSimpleGoods` (transaction ACT-05) — **rien** avant validation.
- Édition : bien associé toujours en lecture seule ; rappels / précisions inchangés.

---

## 3. Parcours de création obtenus

| Entrée | Comportement |
|---|---|
| **Swipe Biens** « Créer une action » | Remplace le cran « Aucun » ; ouvre la fiche avec bien préassocié ; **ne modifie pas** l’objectif |
| **FAB Actions** (bas droite) | Fiche libre, y compris espace vide |
| **Triple clic** sur une action | Création sœur inline (titre vide → validation) ; même `target_node_id` ; `awaitingSheetConsultation = true` |

Objectifs sell / donate / repair et retrait d’objectif depuis la fiche Bien : préservés.

---

## 4. Commandes redondantes retirées

- Boutons `+` de ligne / chemin condensé dans Actions.
- Triple clic emplacement → roulette de biens.
- Callback `onOpenFullCreate` / `openQuickCreateForTarget` (orphelins).

Pas de création d’emplacement depuis Actions.

---

## 5. Indicateur §3.8 (poseurs ACT-06 uniquement)

| Parcours | Pose |
|---|---|
| FAB / swipe → fiche Action | action `false` (fiche présentée) ; bien nouveau `true` |
| Sœur triple clic | action `true` |
| Peinture gutter / leveurs fiches | **non** (ACT-07) |

---

## 6. Qualification

### 6.1 Automatisée (*testé*)

| Critère | Résultat |
|---|---|
| Cibles hiérarchiques via emplacements | OK — `act06_…_test` |
| Action sur bien existant, titre explicite | OK |
| Transaction bien + action + projection | OK |
| Refus doublon / pas de partiel | OK |
| Flag sœur | OK |
| `listGoodsNameMatches` | OK |
| Non-régression ACT-03 / ACT-04 / ACT-05 / actions engine | OK |

Fichier : `test/core/domain/act06_action_creation_paths_test.dart`.

### 6.2 Compilation / installation

| Étape | Niveau | Résultat |
|---|---|---|
| `flutter build apk --debug --target-platform android-arm64 --build-number=12173` | *compilé* | OK |
| `adb_inventory.py install` | *installé* | OK (`versionCode=12173`) |
| `ensure` premier plan | *observé* (lancement) | OK |
| Réception utilisateur des trois entrées / conflits / FAB vide | *réceptionné* | **En attente** |

### 6.3 Migration cumulative

Schéma Drift **24** et backup données **9** (ACT-05) inclus dans le binaire installé. Données existantes : défaut `awaiting_sheet_consultation = false` à la migration.

---

## 7. Fichiers principaux

- `lib/app/actions/action_creation_screen.dart`
- `lib/app/actions/actions_tree_screen.dart`
- `lib/app/actions/actions_tree_controller.dart`
- `lib/app/main_navigation_screen.dart`
- `lib/app/inventory_tree_screen.dart`
- `lib/app/inventory_hierarchy_step_selector.dart`
- `lib/app/app_strings.dart`
- `test/core/domain/act06_action_creation_paths_test.dart`

---

## 8. Limites et verdict

**Livré :** trois entrées de création, fiche Action étendue, sélecteur / création de bien, sœur inline, retraits redondants, install cumulative ACT-03…06.

**Limites :** point vert et branchement transversal des leveurs (ACT-07) non développés ; réception ergonomique physique des parcours UI non formalisée par l’utilisateur dans ce mandat.

**Verdict :** objectif V4-ACT-06 **satisfait** pour l’implémentation et la qualification automatisée + installation. Arrêt conformément au mandat.
