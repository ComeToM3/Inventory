# V3-ARCH-03 — Consolidation architecturale de l'arborescence

**Date :** 4 décembre 2026  
**Base :** `2.0.0+4097` / Motorola **6097** (réception ARCH-04-C3)  
**Livré :** `2.0.0+4098` → Motorola **6098**  
**Option :** C (V3-ARCH-02) — réorganisation du sous-système d'interaction  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

---

## 1. Résumé exécutif

La consolidation Option C est **implémentée, compilée, testée (contrats ciblés), installée et partiellement observée** sur appareil.

Le sous-système d'interaction de l'arborescence n'est plus entièrement encapsulé dans `InventoryTreeScreenState`. Les responsabilités sont séparées :

| Couche | Module | Rôle |
|---|---|---|
| Politique gestuelle | `TreeGesturePolicy` | Seuils, durées, matrice de balayage, touchSlop drag |
| Session immuable | `TreeInteractionSession` | Instantané des états transitoires |
| Coordination | `TreeInteractionCoordinator` | Transitions, priorités, protection de brouillon |
| Géométrie (règles) | `TreeGeometryPolicy` | Quand l'ancrage au repos doit être gelé |
| Présentation / exécution | `InventoryTreeScreen` | Contrôleurs Flutter, scroll, rendu, appels contrôleur |
| Métier | `InventoryTreeController` / `InventoryEngine` | Inchangés |

Correction structurelle issue d'ARCH-02 : un brouillon de création non vide **bloque** le démarrage d'un déplacement (au lieu d'être effacé par `_onDragStarted`).

Aucune fonctionnalité V4, aucune piste P1–P7, aucun changement SQLite / sauvegarde.

---

## 2. Référentiel consulté

| Source | Usage |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Sobriété, périmètre fermé, arrêt après mandat |
| Documents directeurs (Philosophie, Fondements, UX, Onboarding) | Finalité, charge cognitive, gestes à préserver |
| `docs/Inventory-v3.md`, `docs/invetory-v4.md` | Périmètre V3 ; V4 hors mandat |
| V3-ARCH-01, V3-ARCH-02 (option C) | Architecture cible et contrats de transition |
| V3-ARCH-04 / C1 / C2 / C3 | Assainissement et corrections bulles / balayages |
| V3-06-I, V3-06-J, V3-STAB-01 (+ C1–C3) | Grammaire gestuelle, matrice, ancrage, sous-ligne |

---

## 3. Architecture initiale

Avant ARCH-03, `InventoryTreeScreenState` (~3 400 lignes) concentrait :

- Constantes gestuelles locales (`_gestureMediumPress`, `_dragTouchSlop`, …).
- Matrice de balayage en fonctions top-level du même fichier.
- États mutables dispersés (`_infoOpenIds`, `_quick*`, `_swipe*`, `_valuation*`, taps, drag).
- Transitions répétées dans chaque handler (`setState` + listes de clears).
- Règles d'ancrage inline (`_holdTreeAnchor`).
- Risque ARCH-02 : `_onDragStarted` vidait systématiquement le champ rapide.

Les widgets de ligne (`_TreeItem`, `_TreeSwipeRow`), le contrôleur et le moteur restaient déjà séparés du métier.

---

## 4. Architecture effectivement réalisée

```mermaid
flowchart TB
  subgraph presentation [Présentation]
    Screen[InventoryTreeScreenState]
    TreeItem[_TreeItem / _TreeSwipeRow]
    Inline[InventoryInlineSheet]
    Resting[_RestingTreeAlign]
  end

  subgraph interaction [Sous-système tree/]
    Policy[TreeGesturePolicy]
    Session[TreeInteractionSession]
    Coord[TreeInteractionCoordinator]
    Geom[TreeGeometryPolicy]
  end

  subgraph domain [Métier — inchangé]
    Ctrl[InventoryTreeController]
    Eng[InventoryEngine]
  end

  TreeItem -->|held / swipe delta| Screen
  Screen -->|transitions| Coord
  Coord --> Session
  Coord --> Geom
  Policy -.->|seuils / matrice| Screen
  Policy -.->|seuils| Coord
  Screen -->|create / rename / move| Ctrl
  Ctrl --> Eng
  Screen --> Resting
  Screen --> Inline
```

Pas de Riverpod, go_router ni machine à états externe. `ChangeNotifier` local.

---

## 5. Répartition des responsabilités avant / après

| Responsabilité | Avant | Après |
|---|---|---|
| Seuils / matrice swipe | Constantes + helpers dans l'écran | `TreeGesturePolicy` (+ alias locaux pour widgets privés) |
| État transitoire | Champs mutables de l'écran | `TreeInteractionSession` via coordinateur |
| Transitions info / swipe / quick / draft / drag | Handlers `setState` dupliqués | Méthodes du coordinateur |
| Ancrage « hold » | Getter local | `TreeGeometryPolicy.holdTreeAnchor` |
| Scroll / ensureVisible / row Y | Écran | Écran (exécution géométrique conservée) |
| Rendu ligne / panneaux | Widgets privés | Inchangés (consomment l'état) |
| Commandes métier | Contrôleur / Engine | Inchangés |

---

## 6. Composants conservés, transformés, reconstruits, supprimés

| Élément | Sort |
|---|---|
| `InventoryEngine`, schéma 18, backups | Conservés |
| `InventoryTreeController` | Conservé |
| `_TreeItem`, `_TreeSwipeRow`, `_QuickAddRow`, `_RestingTreeAlign` | Conservés (paramètre `allowDrag` ajouté) |
| `InventoryInlineSheet`, crayon, `+` | Conservés |
| Feedback drag `SizedBox.shrink()` (C3) | Conservé |
| TouchSlop 56 uniquement autour de `LongPressDraggable` (C3) | Conservé |
| États / transitions interaction | Transformés → `lib/app/tree/` |
| `_infoOpenIds` (Set) | Remplacé par un id unique (`infoOpenId`) — comportement déjà exclusif |
| `_QuickAddPlacement` | Remplacé par `TreeQuickPlacement` |
| Frameworks externes | Aucun ajouté |
| Ancienne logique parallèle | Non conservée : l'écran délègue au coordinateur |

---

## 7. Modèle des états

Dimensions gérées par le coordinateur (coexistence autorisée selon contrat) :

| Dimension | Nature | Source de vérité |
|---|---|---|
| Sous-ligne info | Transitoire exclusif (1 id) | `infoOpenId` |
| Balayage ligne | Transitoire | `swipeNodeId` / offset / `rowSwipeActive` |
| Création / renommage rapide | Transitoire | `quick*` |
| Qualité brouillon | Dérivée du texte (sync host) | `draftNonEmpty` |
| Valorisation inline | Transitoire | `valuation*` |
| Déplacement | Transitoire | `draggingId` + nœud UI local |
| Séquence de clics | Transitoire | `tap*` / `pendingNav*` |
| Expansion contenants | Persistante UI contrôleur | Hors coordinateur |
| Clavier / viewport | Dérivée layout | `_treeViewportShrunk` écran + policy |
| Navigation espaces | Host navigation | `MainNavigationScreen` |

Pas d'état global exclusif artificiel.

---

## 8. Contrat des transitions

| Interaction | Entrée | Coexiste avec | Ferme / bloque | Sortie |
|---|---|---|---|---|
| Info (appui moyen) | held ≥ 350 ms ; pas de brouillon non vide | Expansion | Ferme swipe, valuation, quick vide ; bloquée par draft create | Toggle id |
| Triple clic | 3 taps ≤ 350 ms | — | Ferme info seulement hors séquence | Ouvre création sibling |
| Création rapide | Triple / `+` | Draft | Ferme info / swipe / valuation | Validate / croix / clear si vide |
| Renommage | Action LTR | — | Ferme info / swipe / valuation | Validate / croix |
| Balayage | Drag horizontal ; nœud éligible | Draft create non vide (conservé) | Ferme info / valuation ; ferme quick vide ou rename | Snap / fermeture |
| Déplacement | Long ≥ 850 ms ; `canStartDrag` | — | Bloqué si draft create non vide ; sinon ferme empty quick / info / swipe | Drop / cancel |
| Valorisation | Tap prix Biens | — | Ferme info / swipe / quick | Confirm / cancel |
| `clearTransientUi` | Tap vide / changement d'espace (existant) | — | Info + swipe ; quick seulement si vide ou rename | — |
| Scroll utilisateur | ScrollNotification | — | Ferme info + swipe | — |

---

## 9. Reconnaissance gestuelle et isolation des paramètres

`TreeGesturePolicy` centralise :

- medium 350 ms, long 850 ms, triple gap 350 ms, scroll arm 180 ms ;
- `dragTouchSlop` 56 — **documenté** comme applicable uniquement au drag ;
- slot swipe 44 dp + compteurs LTR/RTL (matrice V3-06-I).

Test unitaire : indépendance touchSlop drag / slot swipe ; matrice Stock (LTR seul) vs Biens item (LTR+RTL).

Aucune bulle descriptive. Feedback drag reste vide (C3).

---

## 10. Coordination des interactions

`TreeInteractionCoordinator` (`ChangeNotifier`) :

- possède la session ;
- expose les transitions listées §8 ;
- notifie l'écran (un seul `setState` d'écoute) ;
- **ne** contient **aucune** règle Engine.

L'écran conserve les `TextEditingController` / `FocusNode` / `ScrollController` et synchronise `draftNonEmpty` via listener texte.

---

## 11. Protection des brouillons

| Scénario | Règle réalisée |
|---|---|
| `clearTransientUi` | Préserve create non vide ; ferme rename / create vide |
| Appui moyen | Bloqué si draft non vide |
| Nouvelle création | Bloquée si draft déjà présent |
| Balayage | Conserve create non vide ; ferme rename / create vide |
| Déplacement | `canStartDrag == false` si create non vide ; `maxSimultaneousDrags = 0` ; `onDragStarted` n'efface plus le draft |
| Collapse parent de la création | Toujours bloqué si draft (comportement antérieur) |
| Annulation explicite (croix) | `_closeQuickAdd` — perte volontaire |

Pas de dialogues de confirmation ajoutés.

---

## 12. Architecture géométrique

| Mécanisme | Emplacement |
|---|---|
| Décision hold ancre | `TreeGeometryPolicy` / `coordinator.holdTreeAnchor` |
| `_RestingTreeAlign` | Conservé dans l'écran |
| `_runKeepingRowY` / `_ensureQuickFieldVisible` / `_revealAndFocusQuickField` | Conservés (exécution) |

Comportements visés préservés : centrage court au repos ; pas de recentrage pendant interaction / IME ; apparition champ rapide ; scroll minimal si masqué.

---

## 13. Mutualisation entre les trois espaces

Un seul `InventoryTreeScreen` + un seul sous-système `tree/`.  
Les différences Biens / Stock / À acheter restent dans la matrice gestuelle et les règles métier (éligibilité swipe, valorisation, stock level), pas dans trois arborescences.

---

## 14. Dépendances supprimées

- Décisions d'état dupliquées dans chaque handler (clears manuels répétés).
- Set `_infoOpenIds` multi-id (déjà mono-id en pratique).
- Effacement systématique du brouillon au drag.
- Couplage « paramètre drag ⇒ reconnaissance swipe » déjà cassé en C3 ; désormais documenté dans la policy isolée.

---

## 15. Complexité résiduelle et justification

`inventory_tree_screen.dart` reste volumineux : rendu hiérarchique, drag-and-drop visuel, panneaux swipe, champ rapide, ancrage scroll. Cette complexité est **présentationnelle** et stable.

Le coordinateur évite une classe monolithique qui reprendrait scroll + Engine : il ne connaît que la session d'interaction.

Timers de navigation triple et d'armement drag restent dans l'écran (dépendent de `Timer` / `mounted`).

---

## 16. Capacité d'évolution ergonomique

L'architecture permet d'étendre sans disperser des `if` :

- nouveau mode de consultation → transition dans le coordinateur + rendu ;
- nouvelles actions contextuelles → panel / matrice dans la policy ;
- enchaînements création → consultation → modification → règles de priorité centralisées.

Pistes P1–P7 : **non implémentées**, aucune abstraction spéculative ajoutée pour elles.

---

## 17. Tests existants et nouvelles vérifications ciblées

| Suite | Résultat |
|---|---|
| `test/app/tree/tree_interaction_coordinator_test.dart` (11) | **OK** — transitions, draft, drag block, matrice, géométrie |
| `test/core/backup/backup_arch04_c2_roundtrip_test.dart` | **OK** |
| `flutter analyze lib/app/tree lib/app/inventory_tree_screen.dart` | **No issues** |
| `test/core/domain/inventory_engine_test.dart` | Échecs préexistants `parentRequired` (hors périmètre ARCH-03 / non rouverts) |

Socle permanent de non-régression : **V3-ARCH-05** (non démarré).

---

## 18. Matrice des comportements observés

Légende : I = implémenté · C = compilé · T = test unitaire · Inst = installé · O = observé ADB/appareil · V = validé utilisateur

| Comportement | I | C | T | Inst | O | V |
|---|---|---|---|---|---|---|
| Lancement Biens, arbre visible | ✓ | ✓ | — | ✓ | ✓ | |
| Appui moyen → sous-ligne + crayon | ✓ | ✓ | ✓ contrat | ✓ | ✓ (`Modifier` Salon) | |
| Absence bulle descriptive | ✓ | ✓ | — | ✓ | ✓ (pas de carte titrée) | |
| Balayage LTR / RTL selon matrice | ✓ | ✓ | ✓ counts | ✓ | Partiel ADB | |
| Triple clic / création rapide | ✓ | ✓ | — | ✓ | Non démontré ADB | |
| Déplacement complet | ✓ | ✓ | ✓ block draft | ✓ | Non démontré ADB | |
| Navigation Stock / À acheter | ✓ | ✓ | — | ✓ | ✓ (tap Stock) | |
| Protection brouillon vs drag | ✓ | ✓ | ✓ | ✓ | Non exercé UI | |

---

## 19. Résultats des interactions successives

| Enchaînement | Statut |
|---|---|
| Contrats unitaires draft → info / swipe / drag | **Testé** |
| Medium Salon → crayon visible | **Observé** |
| Création répétée / rename → create / clavier | **Implémenté** — non rejoué exhaustivement sur appareil |
| Triple clic / drag long | **Non démontré** sous ADB (limites reconnues du mandat) |

---

## 20. Fichiers modifiés

| Fichier | Action |
|---|---|
| `lib/app/tree/tree.dart` | Ajouté (barrel) |
| `lib/app/tree/tree_gesture_policy.dart` | Ajouté |
| `lib/app/tree/tree_interaction_session.dart` | Ajouté |
| `lib/app/tree/tree_interaction_coordinator.dart` | Ajouté |
| `lib/app/tree/tree_geometry_policy.dart` | Ajouté |
| `lib/app/inventory_tree_screen.dart` | Raccordé au sous-système |
| `test/app/tree/tree_interaction_coordinator_test.dart` | Ajouté |
| `pubspec.yaml` | `2.0.0+4098` |
| `docs/rapport-v3/v3-arch-03-consolidation-architecturale-arborescence.md` | Ce rapport |

Artefacts : `dist/android/Inventory-v3-arch-03-debug-arm64.apk`, `arch03-launch.png`, `arch03-medium-salon.png`, …

---

## 21. Version compilée et installée

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4098` |
| `versionCode` APK arm64 | **6098** (offset ABI Flutter +2000) |
| `versionName` | 2.0.0 |
| Appareil | `moto g24 power` (`192.168.0.51:36111`) |
| Install | `adb install -r -d` (downgrade depuis 8098 erroné d'un build intermédiaire) |
| Dumpsys | `versionCode=6098` |
| Analyse | OK sur modules touchés |

---

## 22. Limites et réserves

- Triple clic et déplacement complet **non prouvés** sur appareil dans ce mandat (limites ADB).
- Balayage LTR/RTL : matrice testée unitairement ; preuve visuelle ADB partielle (C3 reste la référence tactile).
- `inventory_tree_screen.dart` conserve le rendu et l'exécution géométrique — volontaire.
- Tests Engine `parentRequired` préexistants non traités (assainissement SQLite non rouvert).
- Validation utilisateur de l'expérience complète **requise**.

---

## 23. Préparation pour V3-ARCH-05

Bases prêtes pour un socle de non-régression :

- API publique du coordinateur (transitions / requêtes) testable sans widgets ;
- policy gestuelle isolée ;
- contrats draft / priorité déjà couverts minimalement.

ARCH-05 pourra étendre les tests de comportement **sans** figer l'ancienne architecture dispersée.

**ARCH-05 non démarré.**

---

## 24. Verdict final

| Statut | Détail |
|---|---|
| Implémenté | Option C — sous-système `lib/app/tree/` |
| Compilé | APK arm64 debug |
| Testé | 11 tests coordinateur + roundtrip backup C2 |
| Installé | Motorola **6098** |
| Observé | Lancement, sous-ligne (crayon), navigation espaces |
| Validé utilisateur | **Non** |

**EN ATTENTE DE VALIDATION UTILISATEUR.**
