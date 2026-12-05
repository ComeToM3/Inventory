# V3-ARCH-02 — Architecture cible, potentiel ergonomique et assainissement technique

**Date :** 4 décembre 2026  
**Nature :** audit analytique. Aucune modification applicative.  
**Base :** V3-ARCH-01, code `2.0.0+4091`, rapports V3-STAB-01 / C1–C3.  
**Verdict :** **OPTION C — RÉORGANISATION DES INTERACTIONS**, avec extractions ciblées (B) et conservation du moteur, de la persistance et des widgets de présentation.

L’objectif n’est pas de figer l’ergonomie actuelle, ni de reconstruire Inventory. Il est de séparer la coordination des états d’interaction du rendu des lignes et des règles métier, afin de pouvoir faire mûrir l’expérience sans recréer les régressions historiques.

### Précision contraignante — données historiques (codes-barres, acquisitions, justificatifs)

Les informations relatives aux codes-barres, aux acquisitions, aux factures, aux preuves d’achat et aux garanties **ne sont pas fonctionnellement abandonnées**.

Leur ancienne implémentation (UI retirée, champs plats, absence de typologie documentaire) peut être obsolète **sans** que l’information elle-même le soit.

Lors de tout assainissement technique : **préserver** cette valeur informationnelle ; **signaler** les conséquences d’une suppression éventuelle.

**Hors périmètre explicite de ce mandat :** toute réflexion approfondie sur l’architecture des fiches, la gestion documentaire et la réutilisation de ces informations. Aucun développement, aucune nouvelle structure documentaire et aucune évolution fonctionnelle dans ce domaine ne sont proposés ici.

---

## 1. Résumé exécutif

V3-ARCH-01 a montré que le moteur, les identifiants et les sauvegardes sont pertinents pour la V4, tandis que la fragilité se concentre dans `InventoryTreeScreenState` : reconnaissance, états, géométrie, contenu et appels métier y cohabitent.

Ce second audit confirme ce diagnostic et le précise.

**Architecture.** Les responsabilités de l’arborescence se décrivent mieux comme plusieurs dimensions d’état (mode d’interaction, qualité du brouillon, géométrie viewport / clavier, expansion métier) que comme une seule machine exclusive. Une consolidation « Option A » qui se limite à clarifier des commentaires et des seuils ne libère pas l’évolution ergonomique. Une reconstruction totale « Option D » du sous-système de lignes, de ramifications et de balayages est disproportionnée : ces pièces sont stables. L’équilibre est **Option C** : extraire un coordinateur d’interaction (gestes → transitions → effets autorisés), laisser le rendu consommer un état explicite, laisser le moteur décider de la persistance.

**Ergonomie.** L’arborescence est l’interface centrale de la mémoire matérielle externalisée. Les gestes actuels (triple clic, appui moyen, balayages, ancrage) sont une référence fonctionnelle utile, pas un aboutissement. L’architecture cible doit permettre de changer indépendamment le contenu d’une sous-ligne, les conditions d’apparition d’une information et les actions contextuelles, sans réécrire la reconnaissance tactile. Les pistes cognitives listées ici sont des **hypothèses à expérimenter**, non des bénéfices scientifiquement démontrés.

**Assainissement.** `show_advanced` et la préférence associée n’ont plus de lecteur d’interface. Les catégories n’ont plus d’écran. Les données `barcode_ref`, champs d’achat et documents associés aux fiches restent **informationnellement pertinentes** : l’ancienne UI peut être obsolète, pas la donnée. Toute suppression de ces informations entraînerait une perte définitive de faits utilisateur éventuellement déjà saisis ; elle est hors assainissement autorisé. L’architecture des fiches et la gestion documentaire ne sont **pas** traitées dans ce mandat.

**Tests.** Avant toute transformation du sous-système d’interaction : verrouiller les invariants métier et de sauvegarde déjà décidés. Après consolidation : protéger les transitions observables via des événements publics, sans figer les timings ou les détails de présentation comme s’ils étaient permanents.

**Décisions ouvertes** (utilisateur) : retrait de la préférence morte ; éventuelle reconstruction contrôlée du schéma limitée aux mécanismes sans valeur informationnelle (`show_advanced`, éventuellement catégories / `description` après vérification) ; priorité relative Option C avant ou en parallèle du démarrage de spécification V4.

---

## 2. Référentiel consulté

| Source | Rôle |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Sobriété, réutilisation, pas de reconstruction par défaut, arrêt après mandat |
| Documents directeurs (Philosophie, Fondements, UX, Onboarding) | Finalité, charge cognitive, gestes à préserver jusqu’à évolution approuvée, guidage non mandaté |
| `docs/Inventory-v3.md`, `docs/Inventory-v2.md` | Exigences métier, section avancée d’origine |
| `docs/invetory-v4.md` | Actions, temps Stock, rappels, notifications. Non modifié |
| `docs/rapport-v3/v3-arch-01-audit-perennite-coherence-fonctionnelle.md` | Point de départ |
| V3-06-AUD-02, V3-06-I, V3-06-J, V3-STAB-01, C1, C2, C3 | Contrats d’interaction et causes de régression |
| M4.1-A/B, UX-CORR-03/04, M4.2-A/B, M5.1, M5.2, INTER-03 | Fiches, documents, icônes, résidus |

Code : `inventory_tree_screen.dart`, `_TreeItemState`, `main_navigation_screen.dart`, `inventory_tree_controller.dart`, `inventory_creation_screen.dart`, `inventory_inline_sheet.dart`, `inventory_engine.dart`, `inventory_database.dart` (Nodes, NodeDocuments, AppPreferences, Categories), `goods_document_store.dart`, `backup_contract.dart`, inventaire `test/` et `integration_test/`.

Aucun test exécuté. Aucun build. Aucune restauration réelle.

---

## 3. Cartographie détaillée des responsabilités

Propriétaire actuel dominant : `InventoryTreeScreenState` (`lib/app/inventory_tree_screen.dart`), sauf mention contraire.

| Responsabilité | Propriétaire | Entrées | Sorties / effets | États modifiés | Terminaison | Couplages |
|---|---|---|---|---|---|---|
| Mesure du maintien | `_TreeItemState` `Listener` | Pointer down/move/up | Durée `held` | Locaux `_press*` | Relâchement ou cancel ; abandon si déplacement > `_dragTouchSlop` (56) | Drag `LongPressDraggable` (si ≥ 850 ms, le up ne déclenche pas l’info) |
| Interprétation clic / moyen | `_onRowPress` | `held`, nœud | Appel info ou séquence courte | `_infoOpenIds`, taps | Immédiat | Brouillon (`_quickDraft` bloque l’info) |
| Séquence triple | `_onShortTap`, timers | Taps < 350 ms | Navigation différée ou `_onTripleTap` | `_tapCount`, `_pendingNavTimer` | Timer ou 3e tap | Expansion enfants (`InventoryTreeController`) |
| Sous-ligne | `_toggleInfo`, `_closeInfo` | Id nœud | Un seul id dans `_infoOpenIds` | `_infoOpenIds`, ferme valorisation | Toggle ou clear | `_runKeepingRowY` ; contenu délégué à `InventoryInlineSheet` |
| Création / renommage rapide | `_openQuickAdd`, `_openQuickRename`, `_submit*` | Parent, type, ancre | Champ + focus ; écriture moteur | `_quick*`, focus | Validate / croix / clear si vide | Contrôleur `createNodeAt` / `renameNode` ; ancrage |
| Protection brouillon | `_quickDraft`, `clearTransientUi`, `_onRowPress` | Texte du champ | Refuse d’effacer un texte non vide | Selon chemin | — | Historiquement STAB-01 B |
| Balayage ligne | `_onSwipe*`, `_TreeSwipeRow` | Delta horizontal | Offset, actions | `_swipe*` | Snap ou fermeture | Bloque balayage d’espace (`blocksSpaceSwipe`) |
| Déplacement | `_onDragStarted`, drop | Long press | `move` / reorder | `_dragging`, hover | Drop ou cancel | Efface quick / info / swipe ; `InventoryTreeController` |
| Valorisation inline | `_openValuation`, confirm | Tap colonne prix Biens | `updateItemValuation` | `_valuation*` | Confirm / fermeture | Exclusif avec info dans `_toggleInfo` |
| Ancrage / viewport | `_RestingTreeAlign`, `_holdTreeAnchor`, `_ensureQuickFieldVisible` | IME, hauteur | Position visuelle | `_restingTreeViewport`, scroll | Hors interaction | Clavier Android ; création ; info |
| Expansion enfants | Contrôleur | Tap navigation | Cache enfants | Expansions du contrôleur | Async load | Distinct de `_infoOpenIds` (UX-ARB-02) |
| Totaux Biens | Contrôleur | Mutations | `notifyListeners` différé | Cache totaux | Frame suivante | A motivé le `Listener` (J) |
| Contenu info | `InventoryInlineSheet` | Nœud, `loadHasDocuments` | Indicateurs | État docs local | — | Ne décide pas l’ouverture |
| Crayon / `+` | Colonne action hors `Listener` ligne | Tap | Fiche / création enfant | — | — | C3 : hors contrat d’appui moyen |
| Balayage d’espace | `MainNavigationScreen` | Horizontal | Changement d’index | `_spaceIndex` | Seuil vitesse | Interdit si `blocksSpaceSwipe` |
| Règles métier | `InventoryEngine` | Appels contrôleur | SQLite | Base | Transaction `_run` | Indépendant des gestes |
| Fiche complète | `InventoryCreationScreen` | Route | Création / édition | Formulaire | Save / cancel | Médias, icône, acquisition |

**Fait.** Une évolution du contenu de `InventoryInlineSheet` ne devrait pas toucher `_onRowPress`. Dans le code actuel, c’est déjà presque le cas (C3). Une évolution des **conditions d’apparition** (qui peut ouvrir, quand fermer) traverse encore le même `State` que la géométrie et le brouillon.

---

## 4. Cartographie des dépendances

```
MainNavigationScreen
  ├─ blocksSpaceSwipe ← InventoryTreeScreenState
  ├─ clearTransientUi() sur scroll / overlay
  └─ 3 × (InventoryTreeController + InventoryTreeScreen + Navigator)

InventoryTreeScreenState
  ├─ lit / écrit InventoryTreeController (cache, expand, create, rename, move, valuation, stock)
  ├─ monte _TreeItem / _TreeSwipeRow / _QuickAddRow / InventoryInlineSheet
  └─ navigue vers InventoryCreationScreen / PurchaseAcquireScreen

InventoryTreeController
  └─ InventoryEngine → InventoryDatabase + médias

InventoryInlineSheet
  └─ loadHasDocuments → listNodeDocuments (async, présentation seulement)
```

Dépendances implicites :

- Les rebuilds de totaux Biens invalident des sous-arbres de widgets ; le `Listener` résiste mieux qu’un `GestureDetector` (J).
- `_holdTreeAnchor` agrège plusieurs modes ; toute nouvelle interaction « qui change la hauteur » doit y être ajoutée manuellement, sinon recentrage ou saut.
- La colonne action n’est pas dans le graphe de reconnaissance de ligne : dépendance structurelle pour C3.

Le moteur ne dépend pas de l’écran. L’écran dépend fortement du contrôleur. Le coordinateur cible devrait dépendre du contrôleur pour les commandes, pas l’inverse.

---

## 5. Modèle des états actuels

### 5.1. Dimensions (plutôt qu’un seul enum exclusif)

| Dimension | Valeurs observées | Nature |
|---|---|---|
| **Mode d’interaction** | Repos ; séquence de taps ; info ouverte ; quick (création \| renommage) ; swipe ; drag (+ arming) ; valorisation inline | Intention utilisateur + coordination |
| **Qualité brouillon** | Fermé ; ouvert vide ; ouvert non vide | Dérivé de `_quickOpen` + texte |
| **Géométrie** | Viewport repos ; viewport réduit (IME) ; ancre tenue ; correction `_runKeepingRowY` | Contrainte de présentation |
| **Expansion métier** | Enfants ouverts / fermés (contrôleur) | Indépendante de l’info |
| **Espace actif** | goods \| stock \| to_buy | Navigation supérieure |
| **Focus / IME** | `_quickFocus`, insets | Technique + intention de saisie |

### 5.2. Exclusivité et coexistence

| | Peut coexister avec | Exclus ou écrasé par |
|---|---|---|
| Info | Défilement (selon chemins) ; expansions enfants | Autre info ; drag start ; souvent swipe close ; valorisation (fermée à l’ouverture info) |
| Quick non vide | — | Info (bloquée) ; drag (efface tout) ; autre quick (refusé si déjà draft) |
| Quick vide | Fermable par `clearTransientUi` | — |
| Swipe | — | Autre geste ; clearTransientUi |
| Drag | Auto-scroll, hover expand | Tout le reste (reset agressif) |
| Valorisation | — | Info à l’ouverture |
| Séquence taps | — | Moyen press ; drag |

### 5.3. États dérivés

- `_quickDraft` ← quick ouvert ∧ texte non vide  
- `_holdTreeAnchor` ← quick ∨ info ∨ valuation ∨ drag ∨ viewport réduit  
- `blocksSpaceSwipe` ← drag ∨ arming ∨ swipe ∨ pointer sur ligne swipable  
- `isDragging` ← `_dragging` ∨ `_pressArmed`

### 5.4. Combinaisons invalides / dangereuses

| Combinaison | Statut |
|---|---|
| Info ouverte + contenu vide | **Valide** (C3) |
| Info + quick non vide | **Interdite** côté moyen press ; d’autres chemins doivent respecter la même règle |
| Deux infos | **Interdite** (`_infoOpenIds` mono-élément) |
| Drag + quick | Drag gagne et **efface** le texte (intention technique ; coût utilisateur si non anticipé) |
| Maintien sur `+` / crayon | **Hors** mode info (par conception) |
| Tap annulé entre 19 et 55 px (avant C1) | **Corrigé** ; seuil unifié 56 |

---

## 6. Matrice des transitions

Synthèse des transitions critiques. « Contrat » = comportement utilisateur actuellement attendu / documenté, pas une exigence permanente.

| Départ | Événement | Conditions | Résultat | Effets secondaires | Échec / terminaison | Contrat |
|---|---|---|---|---|---|---|
| Repos | Up, held &lt; 350 ms, contenant | Eligible | Timer nav 350 ms | Compteur taps | Timer → expand/collapse | Clic simple = navigation |
| Repos / 1–2 taps | 3e tap &lt; 350 ms | Non racine, parent existant | Quick création frère | Ferme swipe/info selon ouverture | Refuse si draft ailleurs | Triple = création rapide |
| Repos | Up, 350 ≤ held &lt; 850 | Pas draft | Toggle info | Ferme valuation ; ancre Y | — | Appui moyen = sous-ligne + crayon |
| Repos | Held ≥ 850 | Non racine | Drag | Reset UI agressif | Drop → move/reorder | Appui long = organisation |
| Info | Tap hors séquence | — | Ferme infos | — | — | Une info à la fois |
| Info | Contenu change (photo…) | — | Info **reste** | Rebuild sheet | — | Ouverture ≠ contenu (C3) |
| Quick vide | clearTransientUi / scroll | — | Ferme quick | Unfocus | — | Champ vide jetable |
| Quick non vide | Moyen press | — | **Ignore** (reste) | — | — | Ne pas perdre la saisie |
| Quick non vide | Drag start | — | Quick effacé | Perte saisie | — | Compromis technique ; à documenter / revoir |
| Swipe | Action | Confirmations si destructif | Opération métier | Ferme swipe | Dialog annulé → reste | Actions contextuelles |
| Valorisation | Confirm | Biens financier | Persist | Ferme | Erreur message | Explicit confirm |
| Espace | Balayage horizontal | !blocksSpaceSwipe | Autre espace | clearTransientUi | — | Espaces indépendants |
| Recherche | `openDetailFor` | — | Reveal + info | Ferme swipe | Nœud absent | Entrée recherche |

**Régressions historiques comme cas :**

| Cas | Transition fautive | Cause structurelle |
|---|---|---|
| C1 | Pointer up ignoré | Deux seuils (18 vs 56) dans la reconnaissance |
| J | Tap mid-sequence perdu | Recognizer annulé par rebuild totaux |
| H | Triple cassé | Fermeture info + `_runKeepingRowY` entre taps 2–3 |
| STAB-01 B | Draft perdu | Moyen press appelait `_closeQuickAdd` sans distinction vide/plein |
| C2 | Champ / ancre | Géométrie et création couplées sans règle d’ancre stable |
| C3 | Infobulle à la place de l’info | Contrôle hors Listener + libellé portant le titre |

---

## 7. Fragilités démontrées

1. **Absence de contrat de transition centralisé.** Les règles « draft bloque info », « drag efface tout », « une info », « holdTreeAnchor » sont dispersées. Ajouter un mode = risque d’oublier une règle.
2. **Reconnaissance et présentation liées par la structure des widgets.** Le `+` hors Listener est correct pour la création, fragile pour le feedback (C3).
3. **Géométrie comme filet de sécurité.** `_runKeepingRowY` et `_holdTreeAnchor` compensent des changements de hauteur ; utiles, mais symptôme d’un layout qui réagit trop fort aux modes.
4. **API publique minimale pour l’arbre.** `clearTransientUi`, `openDetailFor`, `settleAfterMutation`, `blocksSpaceSwipe` existent ; la plupart des transitions restent privées → testabilité limitée sans refactor.
5. **Pas de fragilité d’intégrité SQLite démontrée** dans ce périmètre (confirmé ARCH-01).

**Hypothèse.** Tant que l’expérimentation ergonomique continue dans le même `State`, le coût marginal d’une évolution de sous-ligne ou d’action contextuelle restera élevé. Ce n’est pas prouvé par une mesure ; c’est déduit de l’historique de régressions aux frontières.

---

## 8. Analyse ergonomique et cognitive de l’arborescence

Référence : Philosophie (pertinence, progressivité, utilité, mémoire, liberté) ; Fondements (délestage cognitif = hypothèse de conception) ; UX Principles (coût d’externalisation, manipulation directe, stabilité).

### 8.1. Points favorables observés dans le design actuel

| Aspect | Observation |
|---|---|
| Effort de création minimale | Triple clic + nom : aligné « coût &lt; gestion mentale » *comme intention* |
| Continuité spatiale | Ancrage, pas de recentrage permanent : préserve le contexte visuel |
| Densité | Ligne compacte ; détails à la demande (sous-ligne) |
| Cohérence inter-espaces | Même grammaire (AUD-02 / I) avec divergences métier justifiées |
| Progressive enrichment | Fiche complète toujours là ; quick n’oblige pas tous les champs |

### 8.2. Coûts ou ambiguïtés (problèmes démontrés ou fortement suggérés)

| Situation | Nature | Effort utilisateur |
|---|---|---|
| Mémoriser triple vs moyen vs long | Prévisibilité / apprentissage | Charge de mémorisation des gestes (Onboarding le signale ; non implémenté) |
| Sous-ligne souvent vide hors Biens | Information au moment pertinent | Geste « réussi » avec peu de retour informationnel (crayon seul) — **démontré** par le contrat, pas un bug |
| Drag qui efface un brouillon | Récupération d’erreur | Perte sans confirmation — **fait de code** |
| `+` vs corps de ligne | Prévisibilité | Même maintien, effets différents (C3) |
| Préférence avancées | Compréhension de l’état système | Libellé sans effet → confusion potentielle |

*(L’accès UI aux codes-barres / acquisitions / justificatifs n’est pas analysé ici : hors périmètre ; les données restent à préserver.)*

Classification : les trois premiers gestes sont une **référence validée provisoirement**, pas un optimum prouvé. La sous-ligne vide est un **compromis volontaire** (C3), améliorable. La perte de brouillon au drag est un **problème ergonomique démontré au niveau code** (comportement réel), à soumettre avant « correction ».

---

## 9. Potentiel d’exploitation et d’évolution des états

Pistes d’**investigation**, non approuvées.

| Piste | Problème utilisateur | Bénéfice attendu (hypothèse) | Limites | Implications archi | Effets indésirables | Validation physique | Classe |
|---|---|---|---|---|---|---|---|
| P1 — Contenu de sous-ligne selon type / données, sans changer le geste | Sous-ligne vide peu informative | Info au moment du geste | Ne pas remplir artificiellement | Contenu découplé de l’ouverture | Densité / bruit | Oui | Amélioration potentielle |
| P2 — Préservation de contexte (ancre, branche, espace) comme objet d’état de premier rang | Perte d’orientation après clavier / création | Continuité | Déjà partiellement fait | Dimension géométrie explicite | Sur-ancrage | Oui | Amélioration potentielle |
| P3 — Transitions consultation → modification sans perdre le lieu | Aller-retour fiche / arbre | Moins d’étapes | Parked forms existent déjà | Coordinateur + navigation | Complexité | Oui | Hypothèse |
| P4 — Adapter temporairement la présentation à l’intention (masquer le non pertinent pendant un mode) | Charge visuelle pendant saisie / drag | Focus attention | Contredit parfois la densité permanente | Mode → politique de présentation | Surprise si trop agressif | Oui | Hypothèse |
| P5 — Réduire opérations répétitives (séries de créations) | Inventaire pendant rangement | Fluidité | Partial (champ single-shot) | États de série explicites | Erreurs en chaîne | Oui | Hypothèse |
| P6 — Rendre l’état courant plus lisible (sans badges décoratifs inutiles) | « Où en suis-je ? » | Prévisibilité | Principes : pas d’ornement superflu | Signaux minimaux liés au mode | Clutter | Oui | Option facultative |
| P7 — Actions contextuelles enrichies sans nouveaux gestes de base | Accès objectifs / stock / docs | Moins de détours fiche | Ne pas multiplier les panneaux | Swipe / info = slots de contenu | Conflit espace swipe | Oui | Amélioration potentielle |

**Capacité d’expérimentation requise de l’architecture cible :**

- Changer P1 sans toucher au `Listener`.
- Changer P4 sans toucher à SQLite.
- Changer un timing expérimental sans réécrire le moteur.
- Ajouter un mode sans modifier dix `if` dispersés.

Cela oriente vers Option C, pas vers A.

---

## 10. Comparaison argumentée des options architecturales

Critères : robustesse, lisibilité, responsabilités, prévisibilité, maintenabilité, extensibilité, testabilité, complexité, réutilisation, coût, régression, compatibilité comportements validés, expérimentation ergonomique, évolution des états, V4+.

| Critère | A Conservation structurée | B Extraction ciblée | C Réorganisation interactions | D Reconstruction ciblée interaction |
|---|---|---|---|---|
| Robustesse | Moyenne (mêmes frontières) | + sur zones extraites | + si transitions centralisées | + si bien bornée ; risque fort en phase |
| Lisibilité | Faible gain | Gain local | Gain sur le cœur fragile | Gain si surface réduite |
| Expérimentation UX | Faible | Partielle | **Bonne** | Bonne |
| Testabilité transitions | Faible | Moyenne | **Bonne** | Bonne |
| Réutilisation | Maximale | Haute | Haute (rendu + moteur) | Moyenne (réécrit le coordinateur) |
| Coût | Bas | Moyen | Moyen–élevé | Élevé |
| Régression gestes | Basse immédiate, haute à long terme | Moyenne | Moyenne (mitigée par tests + réception) | Haute |
| V4 Actions | Neutre | Neutre | Favorable (évite de greffer sur le monolithe) | Favorable si bornée |
| Pertinence globale | Insuffisante vu l’orientation « maturation UX » | Utile mais incomplète seule | **Meilleur équilibre** | Recevable seulement si C échoue |

**Autres options examinées brièvement**

- **E — FSM exclusive globale unique.** Trop rigide : géométrie et expansion enfants ne sont pas le même genre d’état que « info ». Rejetée comme modèle unique ; utile comme *documentation* des modes.
- **F — Riverpod / go_router.** Aucun bénéfice démontré pour ce problème (V3-01). Rejetée.
- **G — Dupliquer l’arbre pour Actions.** Contredit le blueprint (références, pas copies) et multiplierait les contrats de geste. Rejetée.

**Recommandation :** **C**, réalisée par étapes de type B (extraction progressive du coordinateur, puis branchement du rendu existant). D n’est retenue que comme recours si, après une première extraction, les widgets de ligne restent impossibles à faire évoluer sans casse.

---

## 11. Architecture cible recommandée

### 11.1. Couches

```
[ Pointer / seuils ]          reconnaissance pure (durée, slop)
        ↓
[ InteractionCoordinator ]    transitions, exclusivité, brouillon, modes
        ↓ événements de présentation
[ Tree rows / guides / swipe chrome / QuickAdd / InlineSheet ]
        ↓ commandes
[ InventoryTreeController ]   cache, expansion
        ↓
[ InventoryEngine + DB ]      invariants
```

Géométrie (viewport, ancre, `ensureVisible`) : module ou responsabilité **à côté** du coordinateur, alimentée par « mode actif + IME », pas mélangée à la logique métier.

### 11.2. Contrats du coordinateur (cible)

Entrées : événements normalisés (`RowPress(held)`, `SwipeDelta`, `DragStarted`, `ScrollUser`, `SpaceChanging`, `ImeChanged`, …).  
Sorties : état immuable ou notifiable (`mode`, `infoId`, `quick`, `swipe`, `drag`, `valuation`, `draftNonEmpty`).  
Règles : table de transitions versionnée dans le code du coordinateur, pas dans dix méthodes de widget.

### 11.3. Ce qui ne change pas

- `InventoryEngine`, schéma d’identité, espaces, racines.
- Widgets de ligne, peintures de ramifications, `_TreeSwipeRow` chrome (réutilisés).
- Fiche `InventoryCreationScreen` (hors redessin documentaire dans ce mandat).
- `ChangeNotifier` / `Navigator` (pas de migration framework).
- Colonnes et fichiers liés aux codes-barres, achats et documents (préservation informationnelle).

### 11.4. Ce que cela permet

- Modifier le contenu info sans toucher aux seuils.
- Expérimenter un nouveau mode (ex. série de créations) en ajoutant une transition.
- Tester le coordinateur sans pompe SQLite complète.
- Brancher plus tard un écran Actions qui **ne** réutilise **pas** forcément ce coordinateur (liste / associations), tout en partageant le moteur.

---

## 12. Contrats fonctionnels à préserver

Invariants **permanents** (métier / intégrité) :

- Identifiants stables au renommage et au déplacement.
- Pas de cycle ; pas de déplacement inter-espaces.
- Racine permanente protégée.
- Valorisation exclusive.
- Objectif ≠ retrait.
- Niveaux Stock 1 / ½ / ¼ / 0.
- Atomicité acquisition / abandon.
- `icon_key` : exception manuelle prioritaire ; null = auto.
- Titre stocké brut ; affichage calculé.
- Sauvegarde versionnée ; refus de version inconnue avant écriture.
- Médias hors BLOB ; documents octets fidèles.
- Ouverture de sous-ligne **indépendante** du contenu (tant que ce contrat reste approuvé).
- Protection d’un brouillon non vide contre les fermetures « transitoires ».

Comportements **actuellement validés** (référence, modifiables après décision) :

- Seuils 350 / 850 / 350 et slop 56.
- Triple = frère même type.
- Balayages V3-06-I.
- Crayon sous info.
- Fiche unifiée Biens.

---

## 13. Comportements ergonomiques susceptibles d’évoluer

Sans les rendre exigibles :

- Contenu et densité des sous-lignes.
- Actions révélées par balayage.
- Politique exacte drag vs brouillon.
- Feedback du `+` / colonne action.
- Série de créations rapides.
- Signaux d’état courant.
- Guidage (Onboarding) après stabilisation.

*(Codes-barres, acquisitions, justificatifs : hors évolution proposée dans ce rapport ; données à préserver.)*

Les tests ne doivent pas transformer les timings ou la liste exacte des boutons de swipe en loi permanente, sauf décision explicite de gel.

---

## 14. Inventaire de la dette technique

| Élément | Raison historique | Usage actuel | Dépendances | Valeur résiduelle | Futur | Données user | Conséquences suppression | Bénéfice nettoyage | Classe |
|---|---|---|---|---|---|---|---|---|---|
| Préférence `show_advanced_by_default` | M4.1-A | Interrupteur Paramètres ; écriture création | `SettingsScreen`, `createNode`, backup prefs | Aucune pour l’affichage | Non | Préférence booléenne | UI Paramètres simplifiée ; colonne peut rester | Élevé / faible risque | **À supprimer** (UI + écriture utile) |
| Colonne `nodes.show_advanced` | Snapshot expansion | Écrite, non lue pour rendu | Engine, backup | Nulle affichage | Non | Bool par nœud | Migration ou ignore | Moyen | **À simplifier** puis éventuellement supprimer |
| `updateShowAdvanced` | Toggle fiche | Aucun appelant UI | Engine, controller | Nulle | Non | — | Supprimer API morte | Faible | **À supprimer** |
| `AppStrings.advancedInformation` + libellés barcode/achat | Section avancée / M4.1-B | Chaînes peu ou non référencées par l’UI actuelle | `app_strings` | Liées à des infos encore pertinentes | Hors analyse ici | — | Purger les chaînes **sans** toucher aux colonnes / fichiers | Faible | **À conserver** tant que les données existent (évite une purge ambiguë) |
| `barcode_ref`, `purchase_*` | M4.1-B | Préservés à l’édition ; null à la création ; pas d’UI de saisie | Engine, backup, `_preserved*` | **Valeur informationnelle à préserver** (implémentation UI obsolète ≠ info abandonnée) | Hors périmètre | Oui si saisies avant UX-CORR-03 | **Perte définitive** des faits saisis ; rupture de continuité des sauvegardes | Aucun bénéfice d’assainissement justifié | **À conserver** |
| `node_documents` + fichiers `documents/` | M4.2-B | Ajout / ouverture / retrait sur fiche Biens | Store, engine, backup | Justificatifs utilisateur | Hors périmètre | Oui | **Perte des fichiers et métadonnées** | — | **À conserver** |
| `categories` / `node_categories` | V1 | Tables + backup ; pas d’UI | Drift, backup | Vide en pratique | Non exigé V3/V4 | Possibles lignes vides / anciennes | Migration format | Moyen | **Décision** (souvent **à supprimer** après vérif inventaires) |
| `description` | V1 | Toujours `null` à la création | Nodes | Nulle | Non | Rare legacy | Colonne morte | Faible | **À supprimer** (après vérif) |
| `condition` | V1 | Affiché historique retiré ; pas d’éditeur actif | Withdrawal details | Faible | Incertain | Possible | Préservation lecture | — | **À conserver** en lecture |
| `stock_unit`, `unit_cost_cents` | Stock legacy | Contraintes schéma ; UI M2.1-C inactive | CHECK SQL | Technique | Non | Legacy | Risqué sans migration soignée | Faible | **À conserver** jusqu’à schéma nettoyé planifié |
| `InventoryAdvancedSection` | M4.1 | Déjà supprimé M5.5 | — | — | — | — | — | — | Fait |
| Tests DEV-17 / DEV-34 alignment | Anciens | Fumée / alignement | integration_test | Partielle | — | — | Ne pas les prendre pour contrats V3 gestes | — | **À simplifier** (ne pas les traiter comme filet interaction) |

---

## 15. Proposition d’assainissement du code

Sans implémentation dans ce mandat.

### Consolidation nécessaire

1. Introduire le **coordinateur d’interaction** (Option C) par extraction progressive : d’abord transitions info / quick / draft / swipe exclusivity ; brancher l’écran existant.
2. Retirer l’interrupteur Paramètres et l’écriture utile de `show_advanced` (garder colonne jusqu’à migration données si besoin).
3. Supprimer ou cesser d’exposer `updateShowAdvanced` une fois sans appelant.

### Améliorations utiles

4. Isoler la géométrie d’ancrage derrière une API claire consommée par le coordinateur.
5. Documenter dans le code du coordinateur la règle drag vs brouillon (puis décision produit éventuelle).

### Facultatif

6. Scinder purement physique `inventory_tree_screen.dart` en fichiers de widgets sans changer les responsabilités — seulement si cela aide la lecture, pas comme substitut à C.

---

## 16. Données historiques codes-barres, acquisitions et justificatifs (constat borné)

**Périmètre.** Constat factuel et contrainte d’assainissement uniquement. Pas d’architecture de fiches, pas de modèle documentaire cible, pas d’évolution fonctionnelle.

### 16.1. Existant (faits)

| Élément | État observé |
|---|---|
| `barcode_ref`, `purchase_date`, `purchase_price_cents`, `purchase_place` | Colonnes présentes ; relues et renvoyées à l’édition (`_preserved*`) ; `null` en création ; **pas d’UI de saisie** depuis UX-CORR-03 |
| `node_documents` + `GoodsDocumentStore` | Fichiers privés + métadonnées ; UI d’ajout / ouverture / retrait sur fiche Biens |
| Sauvegarde | Ces champs et documents sont inclus dans le cliché (schéma données 4) |

### 16.2. Qualification pour l’assainissement

| Élément | Implémentation UI / mécanisme | Information |
|---|---|---|
| Champs plats d’achat / code-barres | Ancienne représentation ; UI retirée | **Non abandonnée** — à conserver |
| Documents / factures / justificatifs stockés | Mécanisme fichier actuel | **Non abandonnée** — à conserver |

### 16.3. Conséquences d’une suppression (signalement)

| Suppression | Conséquence |
|---|---|
| DROP ou non-export de `barcode_ref` / `purchase_*` | Perte définitive des valeurs déjà enregistrées ; inventaires restaurés depuis une ancienne sauvegarde pourraient encore les porter, pas l’app nettoyée |
| Suppression de `node_documents` ou des fichiers | Perte des justificatifs utilisateur |
| Assainissement limité à `show_advanced` / préférence | **Sans effet** sur ces informations si les colonnes, fichiers et chemins d’écriture de préservation restent intacts |

**Règle pour ce mandat et les assainissements qui en découlent :** ne pas supprimer, migrer vers le vide, ni omettre de la sauvegarde ces informations. Toute réflexion sur leur réexposition ou leur réorganisation relève d’un **autre** mandat.

---

## 17. Proposition d’assainissement du modèle de données

| Approche | Contenu | Conservation | Risque | Verdict relatif |
|---|---|---|---|---|
| **G1 — Conservation schéma 15** | Retrait UI morts seulement | Maximale | Dette reste | Acceptable court terme |
| **G2 — Migration additive** | Tables V4 (Actions, dates Stock, etc.) ; sans toucher aux infos d’achat / docs | Identifiants, relations, médias, barcode/purchase/docs | Faible si bump `backupDataSchemaVersion` | **Recommandée pour V4** |
| **G3 — Migration soustractive ciblée** | DROP `show_advanced`, éventuellement `description` / catégories vides **uniquement** | OK si export avant ; **interdit** pour barcode/purchase/docs | Moyen ; anciennes apps | Après inventaire ; liste d’abandon bornée |
| **G4 — Reconstruction contrôlée depuis `.invbackup`** | Nouveau SQLite + import | Doit **recopier intégralement** barcode, purchase_*, documents, icons, ids | Élevé | **Recevable** seulement si le mapping conserve ces infos ; sinon refus |

**Recommandation mixte :** G1 pour le code mort d’affichage (`show_advanced`) → G2 pour V4 → G3/G4 seulement pour mécanismes sans valeur informationnelle, jamais pour codes-barres / acquisitions / justificatifs.

---

## 18. Stratégie de migration ou de restauration (si pertinente)

1. Toujours partir d’un `.invbackup` vérifié (format 2, données ≤ 4 lus).
2. Export avant toute soustraction.
3. Import vers schéma N+1 :  
   - conserver `nodes.id`, `parent_id`, `space`, ordres, valorisations, `icon_key`, médias, `node_documents`, ledgers ;  
   - conserver `barcode_ref` / `purchase_*` tels quels (aucune transformation documentaire dans ce périmètre) ;  
   - `show_advanced` → ignorer à l’usage produit ; DROP seulement si décidé séparément ;  
   - catégories → abandon seulement si décision + table vide vérifiée.
4. Réutiliser le journal `pending → db_ready → committed` et les tests d’interruption existants.
5. Une app ancienne refusera un bump de `backupDataSchemaVersion` (comportement voulu V3-F10).
6. **Aucun** wipe de l’inventaire personnel dans ce mandat. Aucune restauration réelle ici.

Retour arrière : conserver le fichier `.invbackup` pré-migration ; ne pas écraser sans copie.

---

## 19. Données : conserver, transformer, décision d’abandon

| Donnée | Action proposée |
|---|---|
| Identifiants, hiérarchie, espaces, statuts | **Conserver** |
| Valorisations, objectifs, quantités, niveaux, mouvements, achats/abandons ledger | **Conserver** |
| Photos, documents fichiers + métadonnées actuelles | **Conserver** |
| `icon_key` | **Conserver** |
| `barcode_ref`, `purchase_*`, documents / justificatifs | **Conserver** (information non abandonnée ; pas de transformation proposée ici) |
| Préférence et usage actif de `show_advanced` | **Abandon fonctionnel** ; colonne : décision technique de DROP |
| Catégories | **Décision** après inspection des sauvegardes réelles |
| `description` | **Décision** ; candidat abandon si toujours vide |
| `condition` | **Conserver** en lecture historique |
| Libellés strings barcode/achat | **Conserver** par prudence tant que les colonnes existent |

**Abandon d’informations d’achat / code-barres / documents / garanties : non autorisé** dans l’assainissement découlant de ce mandat.

---

## 20. Stratégie de tests adaptée à l’architecture cible

### 20.1. Réutilisable dès maintenant

- `inventory_engine_test`, `organize_engine_test`, `stock_*`, `purchase_engine_test`, `inventory_name_test`
- `backup_*` (dont média + `icon_key`)
- Tests app existants pour création / move / search / history comme filet moteur

### 20.2. Obsolètes ou non fiables comme filet d’interaction

- DEV-17 / DEV-34 : alignement / fumée ancienne, pas les transitions V3-STAB
- Aucun test actuel ne couvre C3 / draft / triple

### 20.3. Avant transformation architecturale (filet d’acquis)

| Priorité | Contrat | Niveau | Note |
|---|---|---|---|
| 1 | id stable rename/move ; icon_key intact au rename | Unitaire moteur | Déjà quasi là ; compléter icon |
| 2 | Round-trip backup icon + docs + purchase fields | Intégration backup | Empêche perte à l’assainissement |
| 3 | createNode args = création rapide | Unitaire | Lie le geste futur au moteur |

### 20.4. Après coordinateur

| Priorité | Contrat | Niveau | Approche |
|---|---|---|---|
| 4 | Transitions : moyen → info même sans contenu ; draft bloque fermeture transitoire ; triple n’ouvre pas info | Unitaire **coordinateur** (sans UI) | Entrées événements publics du coordinateur |
| 5 | Widget : pointer up synthétique sur ligne → callback coordinateur | Widget léger | Pas d’injection des champs privés de l’ancien State |
| 6 | Parcours successifs (création puis info) | Intégration / physique | Physique indispensable pour timing réel |

### 20.5. Permanents vs évolutifs

- **Figer en test :** invariants §12.
- **Paramétrer ou commenter comme gel provisoire :** seuils ms, liste exacte des actions swipe.
- **Ne pas figer :** couleurs, paddings, textes de tooltip, structure interne des widgets.

Validation physique : toujours requise pour la maturation ergonomique (UX Principles §5).

---

## 21. Compatibilité avec les évolutions V4 et ultérieures

| Évolution | Architecture cible | Avant V4 ? |
|---|---|---|
| Actions liées aux biens | Moteur + nouvelles tables ; UI distincte possible | Spécification oui ; coordinateur arbre **non requis** pour Actions |
| Dates Stock | Colonnes additives / fiche Stock | Non bloqué par C ; G2 |
| Rappels / notifications | Tables + cloche transverse | Indépendant de l’arbre |
| Format sauvegarde | Bump données ; tests backup | Filet backup **avant** bump |
| Portabilité Windows | SAF isolé | Inchangé |
| Contenu sous-lignes / UX | Coordinateur + slots présentation | **C avant** expérimentations lourdes sur l’arbre |

**Avant V4 (recommandé) :** filet backup/identité (y compris champs d’achat et documents) ; retrait préférence morte ; démarrer extraction coordinateur si l’on prévoit de toucher encore l’arbre.  
**Pendant V4 :** schéma Actions / Stock time en additif, sans supprimer les infos historiques d’achat / justificatifs.  
**Plus tard (autre mandat) :** toute question de fiche / documentaire / réutilisation ; purge éventuelle des seuls mécanismes sans valeur informationnelle ; guidage.

---

## 22. Plan de réalisation progressif

Ordre proposé (chaque étape = mandat séparé après validation) :

1. **Validation** de ce rapport (architecture C + décisions §24).
2. **Filet tests** §20.3 (sans changer l’archi d’interaction).
3. **Assainissement Paramètres** `show_advanced` (UI + écriture).
4. **Extraction coordinateur** phase 1 (info, quick, draft, swipe exclusivity) branchée sur l’écran actuel.
5. Réception physique des gestes de référence.
6. **Spécification V4** schéma Actions / Stock (G2), indépendante ou parallèle après 2–3.
7. Coordinateur phase 2 (géométrie branchée) si encore nécessaire.
8. Purge schéma mort bornée (G3/G4 : `show_advanced`, éventuellement catégories / `description` vérifiés) — **jamais** barcode / purchase / documents.

---

## 23. Risques et mesures de maîtrise

| Risque | Mesure |
|---|---|
| Régression gestes pendant extraction | Filet §20.3 ; réception Motorola après chaque phase ; pas de changement de seuils dans le même mandat que l’extraction |
| Sur-ingénierie du coordinateur | Limiter aux transitions déjà existantes ; pas de framework générique de gestes |
| Perte d’infos d’achat à l’assainissement | Interdiction explicite ; tests backup incluant ces champs |
| G4 mal exécuté | Journal restoration ; backup préalable ; pas sur inventaire personnel sans copie |
| Figer l’UX par les tests | §20.5 ; reviews de tests à chaque évolution ergonomique approuvée |
| Greffer Actions dans TreeScreen | Architecture cible : UI Actions séparée ; références d’id |

---

## 24. Décisions nécessitant une validation utilisateur

1. **Approuver Option C** (réorganisation des interactions par coordinateur) comme architecture cible, plutôt que A ou D.
2. **Retirer** l’interrupteur « Afficher les informations avancées par défaut » (et l’écriture associée), en conservant pour l’instant la colonne.
3. **Prendre acte** (précision utilisateur) : codes-barres, acquisitions, factures, preuves d’achat et garanties = information à préserver ; hors architecture documentaire dans ce mandat.
4. **Autoriser ou non** une inspection ultérieure des sauvegardes réelles pour trancher catégories / `description` uniquement.
5. **Priorité calendrier :** terminer phase 1 du coordinateur avant le premier code V4 qui touche l’arbre, ou seulement avant les expérimentations UX d’arbre (la spec Actions peut démarrer en parallèle sur le moteur).
6. **Comportement drag vs brouillon non vide :** conserver l’effacement, confirmer, ou évoluer — ouvert.
7. **Ne pas** transformer P1–P7 en backlog imposé sans validation individuelle.

---

## 25. Verdict final

**Architecture cible : Option C — réorganisation des interactions**, par extraction progressive d’un coordinateur d’états et de transitions, conservation du moteur et des composants de présentation, sans reconstruction globale d’Inventory.

**Assainissement :** supprimer les mécanismes d’affichage morts (`show_advanced` côté produit) ; **préserver** codes-barres, acquisitions et justificatifs (implémentation UI obsolète ≠ information abandonnée) ; ne proposer ici aucune structure documentaire nouvelle ; préférer les migrations additives pour la V4 ; n’envisager une reconstruction de base que pour purger ce qui n’a **aucune** valeur informationnelle, après décision et sauvegarde.

**Ergonomie :** l’architecture doit servir la maturation de l’expérience et la réduction de l’effort d’externalisation, sans figer les gestes actuels comme loi permanente et sans présenter les pistes cognitives comme des preuves scientifiques.

**Tests :** filet d’invariants avant transformation ; tests de transitions sur le coordinateur après ; validation physique pour le tactile.

Aucun code modifié. Aucune migration. Aucun test ajouté. Blueprint V4 et documents directeurs inchangés.

**Statut :** EN ATTENTE DE VALIDATION UTILISATEUR  
**Arrêt.** Aucun mandat suivant sans autorisation explicite.
