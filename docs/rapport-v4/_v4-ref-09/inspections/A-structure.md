# Qualification par inspection de code — Lot A (Structure, Modèle, Grammaire arborescente, Invariants)

**Périmètre :** `IDN-01..04`, `DON-01..06`, `ARB-01..19`, `INV-01..05`  
**Espaces examinés :** Biens, Stock, À acheter, Actions  
**Méthode :** Inspection de code en lecture seule (aucune exécution de build, test ou appareil)  
**Référence normative :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` (post V4-REF-06-C2)

---

## 1. Identité, philosophie et principes fondamentaux (`IDN-01..04`)

### IDN-01 — Finalité — mémoire matérielle externe

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| IDN-01 | Représenter possessions, localisation, stock, besoins et intentions sans imposer d'agenda ni de gestionnaire de projets. | Les 4 espaces modélisent Biens, Stock, À acheter et Actions (intentions sans échéance ni statut accompli/abandonné). | Transversal | `lib/app/main_navigation_screen.dart:32-39` (`_spaces`, `_actionsTabIndex`), `lib/core/database/inventory_database.dart:387-415` (`InventoryActions`) | Acquis conforme (code) | Principe produit ; conformité d'usage hors portée d'une seule lecture de code. |

### IDN-02 — Critère d’utilité des fonctionnalités

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| IDN-02 | Ne pas intégrer de fonctionnalités spéculatives hors mandat (autonomie locale, simplicité, intégrité). | Pas de mécanisme cloud/sync/onboarding spéculatif dans les contrôleurs ou écrans examinés. | Transversal | `lib/app/main_navigation_screen.dart:133-163` (`initState`) | Non qualifié | Critère de gouvernance produit ; non vérifiable exhaustivement par lecture de code seule. |

### IDN-03 — Socle arborescent commun

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| IDN-03a (géométrie, guides, session, ancrage, centrage) | Mutualiser gestes, session, géométrie, ancrage Y et centrage dans `lib/app/tree/` pour les 4 espaces. | `TreeHierarchy`, `TreeGeometryPolicy`, `TreeRestingAlign`, `TreeRowYAnchor`, `TreeInteractionCoordinator`, `TreeZoneSurfaceBody` sont effectivement partagés entre `InventoryTreeScreen` et `ActionsTreeScreen`. | Les 4 | `lib/app/tree/tree_hierarchy.dart:18-402`, `lib/app/inventory_tree_screen.dart:164,221,1843-1845`, `lib/app/actions/actions_tree_screen.dart:56,111,853-855` | Acquis conforme (code) | — |
| IDN-03b (compactage de chemins) | Ne plus réserver le compactage de chemins à Actions (RET-19). | Le compactage (`_condenseActionsSlots`, `_canJoinPath`, `_mustStandAlone`, `_PathSlot`) est privé à `actions_tree_screen.dart` et absent d'`inventory_tree_screen.dart`. | Biens, Stock, À acheter | `lib/app/actions/actions_tree_screen.dart:905-983` (appelé l.582) ; absent de `lib/app/inventory_tree_screen.dart` | Évolution approuvée à réaliser | Aligné avec la norme C2 (`ARB-05`). |
| IDN-03c (fin de l'exception icon-only) | Supprimer l'exception icon-only dans À acheter (RET-18). | `toBuyIconOnly` est encore actif dans `inventory_tree_screen.dart` et masque titre et compteur au déploiement. | À acheter | `lib/app/inventory_tree_screen.dart:2208-2209,2335-2344` | Défaut de convergence | Ancienne disposition `RET-18` encore présente dans le code. |

### IDN-04 — Parcours complémentaires

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| IDN-04a (unicité des règles métier) | Les raccourcis et parcours complets passent par les mêmes méthodes contrôleur/Engine et mêmes données. | Les contrôleurs `InventoryTreeController` et `ActionsTreeController` exposent une API unique vers `InventoryEngine` pour créations, renommages, valorisations et actions. | Les 4 | `lib/app/inventory_tree_controller.dart:448-810`, `lib/app/actions/actions_tree_controller.dart:560-644` | Acquis conforme (code) | — |
| IDN-04b (rappel dans la fiche Action) | La fiche Action permet de configurer le rappel sans geste préalable dans l'arbre (`FIC-04`). | Hors périmètre détaillé du lot A (`action_creation_screen.dart` relève du lot Fiches/Rappels). | Actions | Renvoi `FIC-04` | Non qualifié | Vérification détaillée dans le lot Fiches/Rappels. |

---

## 2. Modèle de données, entités, hiérarchies et relations (`DON-01..06`)

### DON-01 — Nœuds d’inventaire (`nodes`)

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| DON-01 | Nœuds persistés en Drift schéma 25 (`goods\|stock\|to_buy`), écriture via `InventoryEngine` uniquement. | `schemaVersion => 25` ; table `Nodes` avec `id`, `parentId`, `space`, `type`, `status` ; écritures nœuds routées via `InventoryEngine`. | Biens, Stock, À acheter | `lib/core/database/inventory_database.dart:585`, `lib/core/domain/inventory_engine.dart:482` (appelé depuis `InventoryTreeController`) | Acquis conforme (code) | Format backup 10 non inspecté en détail dans ce lot. |

### DON-02 — Racines permanentes

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| DON-02a (création / bootstrap) | Trois racines permanentes (`goods`, `stock`, `to_buy`) garanties par `ensurePermanentRoot`. | `InventoryTreeController._loadRoots` et `ActionsTreeController.reload` appellent `engine.ensurePermanentRoot(space: ...)`. | Biens, Stock, À acheter (et projection Actions) | `lib/app/inventory_tree_controller.dart:144`, `lib/app/actions/actions_tree_controller.dart:317`, `lib/core/domain/inventory_engine.dart:92-94,3332` | Acquis conforme (code) | — |
| DON-02b (protections et opérations interdites) | Racines non supprimables, non déplaçables, non balayables ; pas de bien simple directement sous racine Biens. | `deleteNodePermanently` rejette `PermanentRoots.isPermanentId(nodeId)` (`permanentRootProtected`) ; `canAcceptDrop` et `listContainmentCandidates` interdisent un `item` simple sous racine Biens. | Biens, Stock, À acheter | `lib/core/domain/inventory_engine.dart:2031-2033`, `lib/app/inventory_tree_controller.dart:283-287,557-559` | Acquis conforme (code) | Protections swipe/drag/renommage fiche sur la racine vérifiées partiellement (lot Gestes/Fiches). |

### DON-03 — Actions

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| DON-03 | Entité `InventoryActions` distincte de `Nodes`, liée à `target_node_id` (Biens actif), sans état Accompli/Abandonné ni échéance. | Table `InventoryActions` définie dans `inventory_database.dart`, manipulée via `InventoryEngine` et projetée par `ActionsTreeController` (`_actionsByTarget`, `_hostedByParent`). | Actions (cible Biens) | `lib/core/database/inventory_database.dart:387-415`, `lib/core/domain/inventory_engine.dart:2055-2066`, `lib/app/actions/actions_tree_controller.dart:451-514` | Acquis conforme (code) | — |

### DON-04 — Rappels

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| DON-04 | Un rappel périodique par action ; pas de création auto ; lignes `node_id` legacy non configurables. | `ActionsTreeController._refreshActionsAndProjection` indexe uniquement les rappels portant `actionId != null` (`_remindersByActionId`). | Actions (+ cloche 4 espaces) | `lib/app/actions/actions_tree_controller.dart:457-461`, `lib/app/main_navigation_screen.dart:199-209` (`_refreshBellIndicator`) | Acquis conforme (code) | Politique complète des rappels et legacy vérifiée dans le lot Rappels. |

### DON-05 — Emplacement système « À classer »

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| DON-05 | Enfant direct d'Inventaire Biens, en tête, id `SystemLocations.unfiledGoodsId`, protégé contre suppression/rename/move/convert. | `InventoryEngine` force `unfiledGoodsId` en tête d'ordre (l.1405-1408), crée/gère l'emplacement système (l.1914-1979) et bloque `deleteNodePermanently` avec `systemLocationProtected` (l.2034-2038). | Biens (+ projection Actions) | `lib/core/domain/inventory_engine.dart:1405-1408,1914-1979,2034-2038` | Acquis conforme (code) | — |

### DON-06 — Indicateur fiche non consultée

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| DON-06 | Point vert fixe à gauche avant traits (`slotWidth = 8.0` constant), persisté (`awaitingSheetConsultation`), levé définitivement à l'ouverture de fiche complète. | `TreeUnconsultedIndicator` réserve un slot constant de `8.0` dans les deux écrans (lignes principales et sous-lignes) ; colonnes `awaitingSheetConsultation` sur `Nodes` et `InventoryActions` ; levée via `markNodeSheetConsulted` / `markActionSheetConsulted`. | Les 4 | `lib/app/tree/tree_hierarchy.dart:365-398`, `lib/app/inventory_tree_screen.dart:2319-2321,2819,3061`, `lib/app/actions/actions_tree_screen.dart:1065,1224,1359,1545,1609,1692`, `lib/core/domain/inventory_engine.dart:152-174` | Acquis conforme (code) | Exhaustivité de tous les poseurs (matrice §3.8) hors périmètre détaillé du lot A. |

---

## 3. Grammaire arborescente commune (`ARB-01..19`)

### ARB-01 — Racines et niveaux hiérarchiques

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-01 | Indentation bornée avec `indentPerLevel = 3 + 11 + 2 = 16` et `maxVisualIndent = indentPerLevel * 5` (profondeurs 0..5). | Constantes exactes dans `TreeHierarchy` (`branchFromIconLeft = 3.0`, `minElbowRun = 11.0`, `branchToIconGap = 2.0`, `maxVisualIndent = indentPerLevel * 5`), utilisées par `TreeHierarchyGutter` dans les deux écrans. | Les 4 | `lib/app/tree/tree_hierarchy.dart:21-35,70-71,331`, `lib/app/inventory_tree_screen.dart:2322`, `lib/app/actions/actions_tree_screen.dart:1068` | Acquis conforme (code) | — |

### ARB-02 — Indentation et alignement

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-02 | Axe de guide à gauche de l'icône (`guideAxisX = indent + 3`) et coude horizontal minimal de 11 dp (`branchConnectorEndX`). | Implémenté dans `TreeHierarchy` et peint par `TreeHierarchyGuidePainter` sans traverser le disque d'icône. | Les 4 | `lib/app/tree/tree_hierarchy.dart:87-102,244-275` | Acquis conforme (code) | — |

### ARB-03 — Ramifications et traits de liaison

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-03 | Traits `strokeWidth = 1.2`, couleur `InventoryColors.treeGuide`, rails coupés si branche close (`continuesBelow` uniquement entre frères adjacents de même profondeur). | `TreeHierarchy.guideForDepth` et `continuesBelowFor` n'activent la continuation que si `nextDepth == level + 1` ; `strokeWidth = 1.2` ; `passThrough` géré pour sous-lignes. | Les 4 | `lib/app/tree/tree_hierarchy.dart:38-41,114-158,218-286` (appelé `actions_tree_screen.dart:652`, `inventory_tree_screen.dart:1868`) | Acquis conforme (code) | Rendu visuel final nécessite observation appareil. |

### ARB-04 — Ouverture et repli progressifs

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-04a (Biens, Stock, À acheter) | Tap court toggle `_expanded` par contrôleur indépendant d'espace. | `InventoryTreeController.toggle` bascule `_expanded` pour `node.type.canContain` ; chaque espace a son propre contrôleur dans `MainNavigationScreen._controllers`. | Biens, Stock, À acheter | `lib/app/inventory_tree_controller.dart:211-236`, `lib/app/main_navigation_screen.dart:137-140` | Acquis conforme (code) | — |
| ARB-04b (Actions) | Révélation des feuilles d'intention distincte du déploiement matériel (`_expanded` vs `_actionsRevealed`). | `ActionsTreeController.toggleExpanded` distingue `_expanded` et `_actionsRevealed` : si déjà ouvert sans actions révélées, le premier tap révèle les feuilles ; le second replie. | Actions | `lib/app/actions/actions_tree_controller.dart:76-81,388-410` | Acquis conforme (code) | — |

### ARB-05 — Compactage des chemins hiérarchiques

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-05a (Actions) | Ancêtres éligibles consécutifs ≥ 2 compactés en `A › B › C` avec révélation temporaire, compteurs, `nestBoost = length - 1`, sans `+`/swipe/drag. | `_condenseActionsSlots` forme `_PathSlot` si `chain.length >= 2`, passe `nestBoost: nodes.length - 1` à `TreeZoneLayout.computeEntries`, affiche compteurs via `childCountFor: controller.directChildCount`, gère `_pathRevealId`. | Actions | `lib/app/actions/actions_tree_screen.dart:582,601-605,666,910-983` | Acquis conforme (code) | Comportement interactif de révélation/recondensation non observé sur appareil. |
| ARB-05b (Biens) | Même mécanisme de compactage des chemins éligibles ≥ 2 dans Biens (généralisation C2, RET-19). | Aucun mécanisme de compactage de chemins dans `InventoryTreeScreen` ni `InventoryTreeController`. | Biens | Absent de `lib/app/inventory_tree_screen.dart` | Évolution approuvée à réaliser | Divergence connue (C2). |
| ARB-05c (Stock) | Même mécanisme de compactage des chemins éligibles ≥ 2 dans Stock (généralisation C2, RET-19). | Aucun mécanisme de compactage de chemins dans `InventoryTreeScreen` ni `InventoryTreeController`. | Stock | Absent de `lib/app/inventory_tree_screen.dart` | Évolution approuvée à réaliser | Divergence connue (C2). |
| ARB-05d (À acheter) | Même mécanisme de compactage des chemins éligibles ≥ 2 dans À acheter (généralisation C2, RET-19). | Aucun mécanisme de compactage de chemins dans `InventoryTreeScreen` ni `InventoryTreeController`. | À acheter | Absent de `lib/app/inventory_tree_screen.dart` | Évolution approuvée à réaliser | Divergence connue (C2). |

### ARB-06 — Conservation de l’information structurelle au déploiement

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-06a (Biens, Stock, Actions) | Ouvrir une branche conserve son titre, son icône et son compteur `(N)`. | `toBuyIconOnly` est faux hors À acheter ; titre, icône et `(N)` restent affichés au déploiement dans Biens, Stock et Actions. | Biens, Stock, Actions | `lib/app/inventory_tree_screen.dart:2208-2209,2335-2370`, `lib/app/actions/actions_tree_screen.dart:691,1030-1125` | Acquis conforme (code) | — |
| ARB-06b (À acheter) | Un emplacement/contenant À acheter ouvert conserve titre, icône et `(N)` (l'icon-only `RET-18` est remplacé). | `toBuyIconOnly = space == InventorySpace.toBuy && structural && expanded` remplace la colonne titre+compteur par `SizedBox.shrink()` (seul le label `Semantics` conserve nom et compteur). | À acheter | `lib/app/inventory_tree_screen.dart:2208-2209,2240-2242,2335-2344` | Défaut de convergence | Ancienne disposition `RET-18` encore implémentée. |

### ARB-07 — Compteurs de contenu (vue d'ensemble)

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-07 | API unifiée `directChildCount` pour afficher `(N)` sur les contenants. | Les deux contrôleurs exposent `int? directChildCount(String nodeId) => _children[nodeId]?.length;` et `ensureDirectChildCounts`. Détail opérationnel qualifié sous `ARB-18`. | Les 4 | `lib/app/inventory_tree_controller.dart:77,86`, `lib/app/actions/actions_tree_controller.dart:112,118` | Acquis conforme (code) | Voir `ARB-18` pour l'écart À acheter (`toBuyIconOnly`). |

### ARB-08 — Sous-lignes contextuelles

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-08 | Une seule sous-ligne ouverte (`infoOpenId`), indépendante du contenu, fermetures auto (tap ailleurs, scroll, swipe, drag, changement d'espace), pass-through guides. | `TreeInteractionCoordinator` gère l'exclusivité (`infoOpenId`), ferme sur scroll (`UserScrollNotification`), swipe (`beginSwipe`), drag (`onDragStarted`), changement d'espace (`closeAllForSpaceChange`) ; `InventoryInlineSheet` rendu dans les deux écrans. | Les 4 | `lib/app/tree/tree_interaction_coordinator.dart:118-179,183-190,358-373`, `lib/app/inventory_tree_screen.dart:1811,2843`, `lib/app/actions/actions_tree_screen.dart:831,1562` | Acquis conforme (code) | Absence de Tooltip et photo 18 dp en sous-ligne non vérifiées ligne par ligne dans `inventory_inline_sheet.dart`. |

### ARB-09 — Zones A / B / C

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-09 | Zone B `priceColumnWidth = 56`, Zone C `actionColumnWidth = 40`, rappel `44` ; Zone C réservée même vide sur branches Actions. | Constantes dans `TreeHierarchy` ; `ActionsTreeScreen` réserve `SizedBox(width: TreeHierarchy.actionColumnWidth, height: TreeHierarchy.minRowHeight)` sur branches, chemins et feuilles. | Les 4 | `lib/app/tree/tree_hierarchy.dart:44-50`, `lib/app/actions/actions_tree_screen.dart:1123-1124,1258-1259,1425-1474` | Acquis conforme (code) | — |

### ARB-10 — Géométrie et densité des lignes

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-10 | Police titre `15`, compacité par padding uniquement (`locationVerticalPadding`: 2 replié / 0 déplié ; `contentVerticalPadding`: 6), plancher `minRowHeight = 40` dans `TreeHierarchy`. | Valeurs exactes définies dans `TreeHierarchy` et consommées par les deux écrans (`inventory_tree_screen.dart` et `actions_tree_screen.dart`). | Les 4 | `lib/app/tree/tree_hierarchy.dart:54-65`, `lib/app/inventory_tree_screen.dart:2210-2213,2538`, `lib/app/actions/actions_tree_screen.dart:1032-1035,1124,1379` | Acquis conforme (code) | — |

### ARB-11 — Centrage des arborescences courtes

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-11 | `TreeRestingAlign` centre l'arbre court au premier layout si `!holdTreeAnchor`, sans recentrer sur croissance du contenu ni pendant interaction/IME. | `TreeRestingAlign` utilisé dans les deux écrans avec `allowRecenter: !_holdTreeAnchor` (`TreeGeometryPolicy.holdTreeAnchor` couvre quick, info, valuation, reminder, drag, viewport shrunk). | Les 4 | `lib/app/tree/tree_resting_align.dart:13-93`, `lib/app/tree/tree_geometry_policy.dart:7-20`, `lib/app/inventory_tree_screen.dart:221,1843-1844`, `lib/app/actions/actions_tree_screen.dart:111,853-854` | Acquis conforme (code) | Comportement visuel (absence de saut) à confirmer sur appareil. |

### ARB-12 — Ancrage visuel (Y)

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-12 | `TreeRowYAnchor.runKeeping` préserve la position Y avec clés id nu (`path-…` résolu par `keyFor`). | `TreeRowYAnchor` instancié dans les deux écrans ; `ActionsTreeScreen` commente et utilise l'id nu (l.674) ; `keyFor` résout aussi les clés `path-…`. | Les 4 | `lib/app/tree/tree_row_y_anchor.dart:9-69`, `lib/app/inventory_tree_screen.dart:164`, `lib/app/actions/actions_tree_screen.dart:56,674` | Acquis conforme (code) | Efficacité visuelle sur appareil non observée. |

### ARB-13 — Défilement

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-13 | `ClampingScrollPhysics`, lock si swipe (et drag Biens), padding bas 88, fermeture info/swipe au scroll utilisateur. | Les deux écrans utilisent `ClampingScrollPhysics` (bascule `NeverScrollableScrollPhysics` sur `lockScroll`), `padding = EdgeInsets.fromLTRB(8, 8, 8, 88)` et ferment info/swipe dans `NotificationListener<ScrollNotification>`. Dans Actions, `lockScroll = _ix.rowSwipeActive` (sans `pressArmed`). | Les 4 | `lib/app/inventory_tree_screen.dart:1808-1829`, `lib/app/actions/actions_tree_screen.dart:621,817,828-845` | Acquis conforme (code) | — |

### ARB-14 — États vides, erreur, chargement

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-14 | Spinner sémantique, `TreeEmptyMessage`, bouton retry sur erreur, `actionsNeedGoods` sans add root pour Actions. | Les deux écrans affichent `CircularProgressIndicator(semanticsLabel: ...)` au chargement, `TreeEmptyMessage` + retry en erreur, et `ActionsTreeScreen` affiche `AppStrings.actionsNeedGoods` sans bouton d'ajout racine. | Les 4 | `lib/app/tree/tree_empty_message.dart:4-49`, `lib/app/inventory_tree_screen.dart:1428,1463,1472`, `lib/app/actions/actions_tree_screen.dart:560-580` | Acquis conforme (code) | — |

### ARB-15 — Composition graphique hiérarchique

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-15 | Master fill + territoires `saveLayer` à 60 % + lumière 51→79 % + fusion 11 % + `nestLevel == 0` non peint ; `nestBoost` pour chemins. | `AppearanceDefaults` définit `matterDensity = 0.60`, `lightTransitionStart = 0.51`, `lightTransitionFull = 0.79`, `topFusionHeight = 0.11`. `_RenderChromaticWorkSurface.paint` respecte l'ordre exact et saute `nestLevel == 0`. `TreeZoneLayout.computeEntries` applique `nestBoost`. | Les 4 | `lib/app/appearance/chromatic_harmony.dart:649-664`, `lib/app/appearance/tree_zone_surface.dart:99-133,287-345` | Acquis conforme (code) | Rendu visuel final nécessite observation appareil. |

### ARB-16 — Formation, séparation et reconstruction des chaînes

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-16a (Actions) | Éligibilité structurale (hors hôte direct d'actions et hors révélation), ligne propre si enfant matériel non-emplacement ou fratrie d'emplacements, chaînes ≥ 2, indépendance des feuilles d'intention. | `_isPathEligible`, `_mustStandAlone`, `_canJoinPath` et `_condenseActionsSlots` implémentent exactement ces prédicats ; les feuilles d'intention sous descendants n'excluent pas un ancêtre. | Actions | `lib/app/actions/actions_tree_screen.dart:905-983` | Acquis conforme (code) | — |
| ARB-16b (Biens, Stock, À acheter) | Appliquer les mêmes règles de formation/séparation/reconstruction dans les 3 autres espaces (C2). | Non implémenté dans `InventoryTreeScreen`. | Biens, Stock, À acheter | Absent de `lib/app/inventory_tree_screen.dart` | Évolution approuvée à réaliser | Lié à `ARB-05b/c/d`. |

### ARB-17 — Déploiement progressif (Actions)

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-17 | Refresh/reload ne déplie pas automatiquement les ancêtres d'hôtes d'actions ; `toggleExpanded` ouvre un nœud à la fois ; `ensureExpanded` réservé aux parcours intentionnels. | `_refreshActionsAndProjection` charge les chemins et recalcule `_projectedIds` sans modifier `_expanded` ni `_actionsRevealed`. `reload` préserve `savedExpanded`/`savedRevealed` après premier chargement (`_defaultsApplied`). `ensureExpanded` n'est appelé que par `_revealHostForTarget` (création). | Actions | `lib/app/actions/actions_tree_controller.dart:311-362,388-421,450-482,601-609` | Acquis conforme (code) | — |

### ARB-18 — Compteurs — règles opérationnelles

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-18a (Biens, Stock, Actions) | `N` = enfants matériels directs (exclut Actions), `Nom (N)` sans modifier le nom stocké, visible replié/déplié, `(0)` si vide, préchargement `ensureDirectChildCounts`, segments de path Actions inclus. | `directChildCount` lit `_children[id]?.length` (enfants matériels uniquement) ; `ensureDirectChildCounts` appelé au build des deux écrans (y compris pour chaque segment de `_PathSlot` dans Actions) ; affiché via `AppStrings.contentCount`. | Biens, Stock, Actions | `lib/app/inventory_tree_controller.dart:77-94`, `lib/app/inventory_tree_screen.dart:1490,2185,2360-2369`, `lib/app/actions/actions_tree_controller.dart:112-131`, `lib/app/actions/actions_tree_screen.dart:583-591,666,691` | Acquis conforme (code) | Cohérence du sélecteur hiérarchique (`FIC-02`) non vérifiée dans ce lot. |
| ARB-18b (À acheter déplié) | `(N)` reste visible avec le titre au déploiement dans À acheter (`ARB-06`, `RET-18`). | Masqué visuellement par `toBuyIconOnly` lorsque le contenant est déplié (présent uniquement en `Semantics`). | À acheter | `lib/app/inventory_tree_screen.dart:2208-2209,2335-2344` | Défaut de convergence | Même cause que `ARB-06b`. |

### ARB-19 — Sous-ligne — contenu par espace (post V4-12)

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| ARB-19 | Contenu adapté par espace (Biens: objectif/médias sans chemin ni compteur ; Stock/Achats: total sous-arbre ; Actions feuilles: origine/notes/rappel ; Actions branches: `InventoryInlineSheet` autorisé). | `InventoryTreeScreen` et `ActionsTreeScreen` (branches) utilisent `InventoryInlineSheet` ; sur branches Actions `showEditButton: false` est passé. | Les 4 | `lib/app/inventory_tree_screen.dart:2843`, `lib/app/actions/actions_tree_screen.dart:1562-1565` | Non qualifié | Le corps interne de `lib/app/inventory_inline_sheet.dart` n'a pas été lu en détail dans ce lot. |

---

## 4. Règles transversales et invariants (`INV-01..05`)

### INV-01 — Pas de dates métier V4

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| INV-01 | Aucune échéance métier d'action exposée (récurrence interne de rappel autorisée). | `InventoryActions` et `ActionsTreeController` ne portent aucune date d'échéance métier. | Actions | `lib/core/database/inventory_database.dart:387-415`, `lib/app/actions/actions_tree_controller.dart` | Acquis conforme (code) | — |

### INV-02 — Écriture métier via Engine

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| INV-02 | Toute écriture métier passe par `InventoryEngine` (pas d'écriture Drift directe depuis `lib/app/`). | Recherche `.into(`, `.update(`, `.delete(` dans `lib/app/` : seule écriture Drift directe trouvée est `appearance_preferences.dart:72` sur `_database.appPreferences` (préférence UI, non entité métier). Aucune écriture métier directe depuis l'UI. | Transversal | `lib/app/appearance/appearance_preferences.dart:72` (préférence UI uniquement) | Acquis conforme (code) | — |

### INV-03 — Garde-fou retrait sous actions

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| INV-03 | Refuser `withdrawItem` et `deleteNodePermanently` si des actions existent dans le sous-arbre. | `InventoryEngine.withdrawItem` (l.2007) et `deleteNodePermanently` (l.2042) appellent tous deux `await _requireNoActionsInSubtree(nodeId)`. | Biens | `lib/core/domain/inventory_engine.dart:2000-2007,2029-2042` (appelés depuis `InventoryTreeController.withdrawItem` / `deleteNodePermanently`) | Acquis conforme (code) | — |

### INV-04 — Local / offline

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| INV-04 | Fonctionnement entièrement local sans compte cloud requis. | Persistance locale Drift SQLite ; aucun client réseau ni authentification dans la navigation ou les contrôleurs. | Transversal | `lib/core/database/inventory_database.dart`, `lib/app/main_navigation_screen.dart` | Acquis conforme (code) | — |

### INV-05 — Données UI retirées non abandonnées

| ID (disposition) | Attendu (résumé 1 phrase) | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| INV-05 | Colonnes `barcode_ref`, `purchase_*` et documents conservés en DB et préservés lors des mises à jour. | Colonnes `barcodeRef`, `purchaseDate`, `purchasePriceCents`, `purchasePlace` présentes en schéma 25 et reconduites lors des `updateAndOptionallyMove` (`updateItemObjective`, `updateItemValuation`, `saveEditedNode`). | Biens | `lib/core/database/inventory_database.dart:76-86`, `lib/app/inventory_tree_controller.dart:626-655,744-748,786-790` | Acquis conforme (code) | Roundtrip backup/restore non inspecté dans ce lot. |

---

## 5. Points transverses vérifiés explicitement

- **États de navigation indépendants par espace :** Confirmé dans `MainNavigationScreen` (`_controllers`, `_treeKeys`, `_navKeys` par espace matériel + `_actionsController`, `_actionsTreeKey`, `_actionsNavKey` pour Actions, montés dans un `IndexedStack(index: _spaceIndex)` avec un `Navigator` dédié par espace — `lib/app/main_navigation_screen.dart:69-77,789-790,855-856,982-983`).
- **Actualisation après mutation :** Confirmé dans `InventoryTreeController` (`_invalidateSubtreeTotals()`, `_applyConfirmedNode()`, `_refreshParent()` après chaque mutation) et `ActionsTreeController` (`reloadActionsOnly()` / `reload()` après création, renommage, mise à jour, suppression).

---

## 6. Divergences identifiées

### DIV-A1 — Masquage du titre et du compteur au déploiement dans À acheter (`toBuyIconOnly`)
- **Exigence :** `ARB-06` (`ARB-06b`), `ARB-18` (`ARB-18b`), `IDN-03` (`IDN-03c`) ; ancienne règle `RET-18` remplacée en C2.
- **Attendu :** Un emplacement ou contenant À acheter déplié conserve visuellement son titre, son icône et son compteur `(N)`.
- **Constaté :** Lorsque `space == InventorySpace.toBuy && structural && expanded`, `toBuyIconOnly` est `true` et remplace la colonne titre + `(N)` par `SizedBox.shrink()` (seul le label `Semantics` conserve le texte).
- **Conditions :** Espace À acheter, tout nœud `canContain` en état déplié (`expanded == true`).
- **Preuve :** `lib/app/inventory_tree_screen.dart:2208-2209` et `2335-2344`.
- **Cause :** Démontrée — l'ancienne règle `RET-18` (V4-08-C2) n'a pas encore été retirée du code suite à la décision C2.
- **Interdépendances :** `ACH-02`, `ARB-10` (padding réduit au déploiement), `ARB-05` (compactage de chemins).
- **Gravité :** Majeure.

### DIV-A2 — Absence du compactage de chemins (`A › B › C`) hors Actions
- **Exigence :** `ARB-05` (`ARB-05b`, `ARB-05c`, `ARB-05d`), `ARB-16` (`ARB-16b`), `IDN-03` (`IDN-03b`) ; ancienne exclusivité Actions `RET-19` remplacée en C2.
- **Attendu :** Les chaînes consécutives d'ancêtres structuraux éligibles de longueur ≥ 2 se compactent en `A › B › C` avec révélation temporaire, compteurs par segment et `nestBoost` dans les quatre espaces.
- **Constaté :** Le mécanisme (`_isPathEligible`, `_mustStandAlone`, `_canJoinPath`, `_condenseActionsSlots`, `_PathSlot`) est implémenté uniquement en privé dans `actions_tree_screen.dart` ; Biens, Stock et À acheter n'ont aucun compactage de chemins.
- **Conditions :** Toute chaîne d'ancêtres éligibles ≥ 2 dans Biens, Stock ou À acheter.
- **Preuve :** `lib/app/actions/actions_tree_screen.dart:905-983` ; absence totale dans `lib/app/inventory_tree_screen.dart` et `lib/app/tree/`.
- **Cause :** Démontrée — évolution approuvée en C2 non encore mutualisée dans `lib/app/tree/` ni intégrée à `InventoryTreeScreen`.
- **Interdépendances :** `TreeZoneLayout.computeEntries` (`nestBoost` déjà mutualisé dans `tree_zone_surface.dart:69,115`), `TreeRowYAnchor.keyFor` (déjà prêt pour les clés `path-…` dans `tree_row_y_anchor.dart:26`), `ARB-06`, `ARB-18`.
- **Gravité :** Majeure (évolution approuvée à réaliser).

---

## 7. Mécanismes partagés vs indépendants (synthèse)

| Mécanisme | Statut | Détail |
|---|---|---|
| Géométrie, indentation, guides (`TreeHierarchy`, `TreeHierarchyGutter`, `TreeHierarchyGuidePainter`) | **Partagé** | `lib/app/tree/tree_hierarchy.dart` utilisé par les 4 espaces. |
| Indicateur non consulté (`TreeUnconsultedIndicator`) | **Partagé** | Slot fixe 8 dp partagé entre `InventoryTreeScreen` et `ActionsTreeScreen`. |
| Session d'interaction (`TreeInteractionCoordinator`, `TreeInteractionSession`) | **Partagé** | Même coordinateur utilisé par les deux écrans d'arbre. |
| Centrage court & ancrage Y (`TreeRestingAlign`, `TreeGeometryPolicy`, `TreeRowYAnchor`) | **Partagé** | Identique dans les 4 espaces ; `TreeRowYAnchor` supporte déjà les clés `path-…`. |
| Composition chromatique (`ChromaticMasterFill`, `TreeZoneSurfaceBody`, `TreeZoneLayout`) | **Partagé** | `computeEntries` et `nestBoost` déjà mutualisés dans `tree_zone_surface.dart`. |
| État vide / erreur (`TreeEmptyMessage`) | **Partagé** | Utilisé par les 4 espaces. |
| API compteurs directs (`directChildCount`, `ensureDirectChildCounts`) | **Contrat partagé, implémentations distinctes** | Même signature sur `InventoryTreeController` et `ActionsTreeController` (justifié par la projection Actions). |
| Contrôleurs d'arborescence (`InventoryTreeController` vs `ActionsTreeController`) | **Indépendants (justifié)** | 3 instances d'`InventoryTreeController` (Biens/Stock/À acheter) ; `ActionsTreeController` distinct pour la projection d'intentions et `_actionsRevealed`. |
| Compactage de chemins (`_condenseActionsSlots`, `_canJoinPath`, `_mustStandAlone`, `_PathSlot`) | **Indépendant (non mutualisé)** | Privé à `actions_tree_screen.dart` ; à extraire/mutualiser dans `lib/app/tree/` pour satisfaire `ARB-05` / `ARB-16` / `IDN-03`. |
