# V4-REF-18 (étape 1) — Recherche et conception de l'arborescence Stock assistée

**Cycle :** Inventory 4.1 · **Mandat :** « Recherche et développement de l'arborescence Stock assistée » (identifiant attribué : V4-REF-18) · **Date :** 18 déc. 2026
**Antécédent :** [V4-REF-17 — construction assistée de l'environnement](v4-ref-17-construction-assistee-environnement.md) (`ENV-01` à `ENV-04`)

Ce rapport fixe l'approche **avant** son développement, comme le demande le mandat. Le rapport consolidé rendra compte de la réalisation.

## 1. État examiné

| Mécanisme | Constat |
|---|---|
| Arbre (`InventoryTreeScreen`) | Projection `controller.visibleEntries` (nœuds réels) → `_condenseEntries` (chemins compactés, ARB-05/16) → `TreeZoneLayout.computeEntries` (territoires chromatiques ; `zoneNode` peut être nul) → `TreeZoneSurfaceBody(rowCount, rowBuilder)`. Les guides de chaque ligne dépendent des profondeurs des lignes suivantes (`_followingDepthsForSlot`). La ligne de création rapide est déjà une ligne hors nœud insérée dans ce flux |
| Commande `+` d'une ligne | `onAddChild(node)` → `MainNavigationScreen._startCreation(space, initialParent)` → choix du type → `InventoryCreationScreen` |
| Matérialisation (REF-17) | `_activeContainmentsDesignating` : correspondance **par nom, à toute profondeur** de l'espace. Conséquences : une « Cuisine » d'un chalet masque la suggestion « Cuisine » à la racine et rend la matérialisation ambiguë. Un emplacement matérialisé puis renommé n'est plus reconnu, et la suggestion réapparaît à côté de lui |
| Sélecteur de position | Masque une suggestion dès qu'un candidat, à toute profondeur, porte son nom (même défaut) |
| Préférences | `app_preferences`, sauvegardées et restaurées génériquement ; seule `show_advanced_by_default` est exclue |
| Lisibilité | `InventoryColors.mutedText` est porté à 4,5 sur toutes les surfaces, arbre compris (CHR-06) |

## 2. Approches étudiées

### 2.1 Représentation dans l'arbre Stock

| Approche | Avantages | Limites et risques | Verdict |
|---|---|---|---|
| **A.** Faux nœuds (`InventoryNode` à identifiant préfixé) injectés dans `visibleEntries` | Toutes les commandes « fonctionnent » d'emblée | Chaque mécanisme (balayage, glisser-déposer, compteurs, totaux, compactage, renommage, rappel, indicateur vert) devrait les reconnaître et les exclure. Risque élevé de fuite vers la persistance, une « Cuisine » virtuelle pouvant être renommée ou devenir cible de dépôt. Identité confondue avec un nœud | Écartée |
| **B.** Section ou écran séparé (barre de puces au-dessus de l'arbre, onglet « Suggestions ») | Aucun risque pour l'arbre | Arborescence parallèle, hors des conventions visuelles et gestuelles ; ne présente pas « directement dans Stock » des emplacements situés dans la hiérarchie | Écartée |
| **C.** Lignes suggérées **hors nœud** ajoutées à la projection rendue, comme la ligne de création rapide : un groupe « Emplacements suggérés (N) » sous la racine, après ses enfants réels, qui se déplie et se replie | Même surface, géométrie, guides, territoires et commande `+`. Identité propre (`SuggestedLocation.id`). Les nœuds réels et leurs mécanismes ne sont pas touchés. Encombrement maîtrisé par le repli | Rendu dédié, de petite taille, à maintenir aligné sur la géométrie des lignes (réutilisation de `TreeHierarchyGutter`, `TreeTrailingButton`, `TreeHierarchy`) | **Retenue** |

Dans C, les suggestions sont présentées dans un **groupe** plutôt qu'intercalées parmi les enfants réels de la racine.

- **Prédominance des lieux réels.** Les lieux réels occupent seuls la hiérarchie, et les suggestions viennent après.
- **Transition visible.** Un lieu validé « quitte » le groupe pour prendre sa place parmi les emplacements réels.
- **Encombrement.** Le groupe replié tient sur une ligne.

### 2.2 Identité et correspondance (§4 du mandat)

| Approche | Limites | Verdict |
|---|---|---|
| Nom à toute profondeur (REF-17) | Homonymes de branches distinctes confondus ; renommage d'un lieu matérialisé perdu | Remplacée |
| Colonne d'origine sur `nodes` | Changement de schéma et de format de sauvegarde non autorisés ; mélange de données métier et de référentiel d'assistance | Écartée |
| **Lien d'identité** lieu → nœud, par espace, dans `app_preferences` (`environment.links`), écrit **dans la transaction** de matérialisation ; à défaut de lien, correspondance par nom **au seul niveau où la suggestion se matérialise** (enfants directs de la racine) | Un lien est rompu si le nœud est supprimé : la suggestion redevient alors pertinente, ce qui est voulu | **Retenue** |

Règle de représentation d'un lieu dans un espace :

1. Le nœud lié, s'il est actif dans l'espace, où qu'il soit (renommé ou déplacé).
2. Sinon, les emplacements ou contenants actifs, non protégés, **enfants directs de la racine** qui portent son nom ou un synonyme. Avec un seul résultat, le nœud est le représentant, et il est lié à la matérialisation. Avec plusieurs, le lieu est représenté sans représentant unique : la suggestion est masquée et l'utilisateur choisit explicitement ; le moteur refuse toujours d'associer arbitrairement.
3. Sinon, le lieu n'est pas représenté : la suggestion est offerte.

Une « Cuisine » dans « Chalet » ne masque donc plus la suggestion « Cuisine », et ne rend plus la matérialisation ambiguë. Les emplacements homonymes coexistent légitimement.

### 2.3 Continuité entre espaces

Modèle REF-17 conservé : Stock → Biens. La correspondance dans Biens suit la même règle de représentation. Un représentant unique est lié ; aucun représentant entraîne une création à la racine de Biens et un lien ; plusieurs homonymes à la racine entraînent l'absence de création et de lien. Biens → Stock n'est pas fait, car un lieu de Biens n'est pas nécessairement un lieu de provisions.

### 2.4 Encombrement et visibilité (§5)

- **Préférence `environment.stock_suggestions` :** absente (automatique), `shown` ou `hidden`.
- **Automatique :** le groupe est déplié tant que la racine Stock compte moins de **3** enfants réels, puis replié. L'environnement propre devient prédominant sans intervention.
- **Réversibilité :** toucher l'en-tête du groupe le replie ou le déplie, et ce choix explicite est mémorisé. Les suggestions restent accessibles.
- **Nouvelle famille :** ajouter une famille d'activité met le groupe en `shown`, puisque l'utilisateur demande de nouvelles suggestions.
- **Lieux réels :** jamais touchés par l'orientation ou la visibilité.
- **Masquage lieu par lieu :** non retenu. Il exigerait une nouvelle surface gestuelle sur des lignes hors nœud (balayage). Le repli du groupe, la représentation et le choix des familles couvrent le besoin d'encombrement sans introduire de geste nouveau.

### 2.5 Assistance (§6)

La table d'affinités et le résolveur de REF-17 sont réutilisés. Deux enrichissements :

- un nœud lié représente son lieu même renommé : il est proposé comme destination réelle ;
- des propositions homonymes sont libellées par leur chemin (« Chalet → Cuisine ») pour que le choix reste explicite.

Il n'y a pas de nouveau moteur sémantique. Fiche, acquisition et arbre partagent la même règle de représentation, fournie par le moteur.

### 2.6 Persistance (§7)

Trois clés `app_preferences` : `environment.contexts`, `environment.stock_suggestions` et `environment.links`. La couverture des sauvegardes est générique, sans changement de format. Une sauvegarde antérieure, sans ces clés, se restaure avec les valeurs par défaut : visibilité automatique, et correspondance par nom à la racine. Les liens sont restaurés avec les nœuds de la même sauvegarde, donc cohérents. Le changement d'appareil passe par la restauration.

## 3. Décisions retenues

| ID | Décision |
|---|---|
| D18-1 | Groupe de lignes suggérées hors nœud dans l'arbre **Stock** seulement (approche C) ; aucun nœud factice |
| D18-2 | Lignes suggérées : sans territoire propre, à l'intérieur de celui de la racine ; italique, couleur atténuée, pictogramme du futur lieu. Pas de compteur, d'indicateur vert, de balayage, de glisser-déposer ni de valorisation. `+` et le toucher engagent la création du parcours existant, sur un emplacement suggéré |
| D18-3 | Représentation par lien d'identité, sinon par nom au niveau de la racine ; elle est commune au moteur, au sélecteur, à l'arbre et à l'assistance |
| D18-4 | Liens écrits dans la transaction de matérialisation, aussi pour la réutilisation d'un réel et la continuité Biens |
| D18-5 | Visibilité automatique, puis explicite, mémorisée ; une nouvelle famille réaffiche le groupe |
| D18-6 | `OUV-01` reste ouvert. La résolution des lieux ne dépend plus de l'unicité des noms d'emplacements et ne l'impose pas ; les règles d'unicité des biens (`LIN-02`) et les données existantes sont inchangées |

## 4. Risques et vérifications prévues

- **Géométrie et guides.** Le trait de la racine doit se prolonger jusqu'au groupe. Les profondeurs du groupe sont ajoutées à la liste servant aux guides, et les zones lui attribuent `zoneNode: null`.
- **Compactage.** La projection réelle est inchangée, et les lignes suggérées ne participent pas au compactage.
- **Non-régression.** Suite complète ; Biens, À acheter et Actions sans suggestion ; compteur de la racine inchangé.
- **Qualification.** Celle demandée au §8 du mandat est couverte par des tests moteur, d'interface et de sauvegarde, puis par l'installation si l'appareil est disponible.
