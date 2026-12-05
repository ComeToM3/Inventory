# V3-06-AUD-01 — Audit ciblé de l'arborescence compacte

**Date :** 29 novembre 2026  
**Version analysée :** Inventory `2.0.0+4058`  
**Appareil de référence :** Motorola Moto G24 Power `ZT322P23HJ`  
**Verdict de faisabilité :** FAISABILITÉ ÉLEVÉE — CORRECTIONS LOCALES CIBLÉES, SANS REFONTE

## 1. Résumé exécutif

Les trois observations proviennent du même noyau partagé : `InventoryTreeScreen` + `InventoryTreeController`.

- **Observation A** est expliquée par un centrage vertical différé, calculé en `postFrameCallback` après l’expand initial asynchrone des emplacements. Le saut visible est une conséquence directe du verrouillage tardif de `_initialTopInset`.
- **Observation B** est confirmée : le **parent enregistré est correct**, mais l’insertion visuelle du champ de création rapide se fait **après le dernier descendant visible du parent**, donc en bas de la branche entière et non dans la sous-liste locale pertinente.
- **Observation C** est techniquement faisable sans reconstruire l’arbre : les données de profondeur, l’ordre visible et les états d’ouverture suffisent déjà pour dessiner des ramifications discrètes, idéalement via un `CustomPainter` non interactif local aux lignes.

Le futur mandat peut rester local à l’arbre. Aucune migration, aucun nouveau geste, aucune dépendance externe ne sont nécessaires.

## 2. Cause du décalage vertical initial

### Cause confirmée par le code

Le centrage initial repose sur :

- `_initialTopInset`
- `_initialTopInsetLocked`
- `_scheduleInitialTopInset()`
- `WidgetsBinding.instance.addPostFrameCallback`

Mécanisme actuel :

1. `build()` rend l’arbre avec `SizedBox(height: _initialTopInset)` initialement à `0`.
2. Le contenu visible est donc d’abord **ancré en haut**.
3. `_scheduleInitialTopInset(viewport)` est appelé pendant le build.
4. Le callback post-frame attend deux conditions :
   - `widget.controller.isInitialLocationsExpandDone == true`
   - `contentHeight >= 8`
5. Une fois ces conditions remplies, il calcule :
   - `inset = (viewportHeight - contentHeight) / 2` si contenu court
6. Il appelle `setState()` et le contenu saute à sa position centrée.

### Interaction avec le chargement asynchrone

`InventoryTreeController.loadRoots()` déclenche ensuite `_expandLocationsInitial()`, qui :

- ajoute des nœuds à `_expanded`
- démarre `_startChildren()`
- attend les chargements de descendants
- notifie plusieurs fois (`notifyListeners()`) pendant la progression

Le centrage initial est donc volontairement **retardé jusqu’après** cette phase, pour éviter les recadrages successifs pendant l’ouverture des racines. Cela corrige UX-ARB-02, mais introduit un premier rendu en haut suivi d’un recentrage visible.

### Distinction des contextes

- **Premier affichage** : concerné, car `_initialTopInset` part de 0 et se verrouille plus tard.
- **Changement d’espace** : potentiellement concerné si le contrôleur du nouvel espace n’a pas encore fini son expand initial.
- **Retour depuis une fiche** : en pratique moins exposé, car l’inset est déjà verrouillé et le scroll de l’espace est conservé.

## 3. Cause du mauvais positionnement de la création rapide

### Parent réellement enregistré

Le parent logique est correct.

- Triple appui sur **emplacement** : `_onTripleTap()` appelle `_openQuickAdd(parentId: node.id, type: NodeType.location)`.
- Triple appui sur **bien simple** : `_onTripleTap()` prend `parentId = node.parentId` puis `_openQuickAdd(parentId: parentId, type: NodeType.item)`.
- `_submitQuickAdd()` appelle `createNodeAt(parentId: _quickParentId, ...)`.

Conclusion : **le problème n’est pas la relation parent-enfant enregistrée**, mais l’endroit où la rangée `_QuickAddRow` est insérée dans la liste aplatie visible.

### Cause visuelle confirmée

Dans `build()`, la position du champ rapide est calculée ainsi :

1. On cherche l’index du parent `_quickParentId` dans `entries`.
2. On avance jusqu’au **dernier descendant visible** de ce parent.
3. `quickAfterId` reçoit l’ID du dernier nœud de toute la sous-arborescence.
4. `_QuickAddRow` est rendu **après** ce nœud.

Effet :

- Pour un **bien frère** : le champ s’affiche en bas de toute la branche du parent, pas juste après la ligne ciblée ni à la fin immédiate de la fratrie visible.
- Pour un **emplacement enfant** : le champ s’affiche en bas de toute la branche de l’emplacement, ce qui brouille la lecture parent → enfant.

### Gestion clavier / reveal

`_openQuickAdd()` appelle `_revealQuickAdd()`, qui utilise `Scrollable.ensureVisible(... alignment: 0.9)`. Même si l’insertion était correcte, cette logique pousse ensuite le champ vers le bas de l’écran, renforçant l’impression de saut ou de perte de contexte.

## 4. Vérification du parent réellement enregistré

### Confirmé par le code

- Bien simple : nouveau frère, même `parentId` que l’élément ciblé.
- Emplacement : nouvel enfant, `parentId` égal à l’emplacement ciblé.

### Observation reproduite / non destructive

Le problème décrit en V3-05-A-C2 est cohérent avec l’algorithme d’insertion. L’ADB Motorola n’était plus disponible au moment de cet audit, donc la reproduction physique n’a pas été rejouée ce matin. Le diagnostic de parent et de position visuelle est néanmoins **confirmé par lecture du code**.

## 5. Description du mécanisme actuel de rendu hiérarchique

### Structure générale

L’arbre est une **liste aplatie** (`visibleEntries`) construite à partir :

- des racines `_roots`
- de l’état `_expanded`
- du cache `_children`

Chaque ligne reçoit :

- `entry.node`
- `entry.depth`
- état d’ouverture des infos secondaires
- état de drag / hover / swipe

### Représentation visuelle actuelle

- indentation pure : `depth * 8 dp`, plafonnée à `48 dp`
- colonne chevron fixe : `36 dp`
- icône / miniature : `22 dp`
- gap icône → texte : `10 dp`
- colonne valeur/niveau : `56 dp`
- colonne action (`+`, crayon) : `40 dp`
- padding de ligne : `4 dp` horizontal, `6 dp` vertical

### Conséquence

La hiérarchie est lisible, mais dépend principalement du décalage horizontal. Les relations verticales parent/enfant ou dernier frère ne sont pas matérialisées.

## 6. Composants existants réutilisables

Réutilisables tels quels dans un futur mandat :

- `InventoryTreeScreen`
- `InventoryTreeController.visibleEntries`
- `_TreeItem`
- `_QuickAddRow`
- `InventoryNodeLeading`
- `_InsertIndicator`
- `_GoodsSwipeRow`
- `_rowKeys` + `_rowYInList()` + `_runKeepingRowY()`
- `_pathLabelFor()`

Métadonnées déjà disponibles pour dessiner des ramifications :

- `entry.depth`
- ordre des lignes visibles
- type du nœud (`location`, `item`, `item_container`)
- ouverture / fermeture des branches via `_expanded`
- voisinage avant / après dans `entries`

Aucune donnée métier supplémentaire n’est nécessaire.

## 7. Représentation schématique actuelle

Inventaire fictif commun :

```text
Inventaire
  Maison
    Bureau
      cable HDMI
      Boîte vis
    Garage
      Caisse à outils
        Marteau
        Tournevis
      [branche fermée] Bac camping
    Lampe de poche
      [info] photo + docs + 5 $
  Van
    Sac de campig MSR

  [création rapide actuelle d'un frère de "Lampe de poche"]
  Nom du bien: [................]
```

Lecture actuelle :

- la profondeur dépend presque uniquement du retrait
- la création rapide est rendue à la fin de la branche du parent
- aucune liaison parent/enfant n’est tracée

## 8. Propositions visuelles comparatives

### A. Ramifications + indentation réduite par niveau

```text
Inventaire
├─ Maison
│  ├─ Bureau
│  │  ├─ cable HDMI
│  │  └─ Boîte vis
│  ├─ Garage
│  │  ├─ Caisse à outils
│  │  │  ├─ Marteau
│  │  │  └─ Tournevis
│  │  └─ ▸ Bac camping
│  ├─ Lampe de poche
│  │    [info] photo + docs + 5 $
│  └─ [ + nouveau bien frère ici ]
└─ Van
   └─ Sac de campig MSR
```

Caractéristiques :

- mêmes lignes et mêmes colonnes
- gutter hiérarchique visuel à gauche du chevron / de l’icône
- retrait réduit, lecture des liens portée par les traits
- champ rapide inséré **dans la fratrie locale**

### B. Variante plus compacte pour certains emplacements

```text
Inventaire
├─ Maison ─┬─ Bureau ─┬─ cable HDMI
│          │          └─ Boîte vis
│          ├─ Garage ─┬─ Caisse à outils ─┬─ Marteau
│          │          │                   └─ Tournevis
│          │          └─ ▸ Bac camping
│          └─ Lampe de poche
│               [info] photo + docs + 5 $
└─ Van
   └─ Sac de campig MSR
```

Cette variante densifie davantage, mais augmente le risque d’ambiguïté et complexifie le painter (alignements horizontaux mutualisés, gestion des retours à la ligne, lisibilité avec les colonnes B/C).

### Recommandation

**Approche A recommandée.**

Meilleur compromis entre :

- densité
- lisibilité mobile
- simplicité technique
- compatibilité avec les interactions actuelles

## 9. Dimensions actuelles et proposées

### Actuelles (confirmées par le code)

| Élément | Valeur actuelle |
|---|---|
| Marge gauche scroll | `8 dp` |
| Décalage par niveau | `8 dp` |
| Décalage visuel max | `48 dp` |
| Zone chevron | `36 dp` |
| Zone icône / miniature | `22 dp` |
| Espace icône → texte | `10 dp` |
| Colonne valeur | `56 dp` |
| Colonne action | `40 dp` |
| Padding ligne | `4 dp` horiz. / `6 dp` vert. |

### Proposées — approche A

| Élément | Proposition |
|---|---|
| Marge gauche | `8 dp` (inchangée) |
| Zone ramifications | `14 dp` par niveau |
| Décalage net par niveau du contenu | `6 dp` à `7 dp` |
| Épaisseur des traits | `1.0 dp` |
| Rayon de raccord implicite | angle droit simple |
| Espace traits → icône | `6 dp` |
| Chevron | `36 dp` (inchangé) |
| Zone tactile des actions | inchangée |

### Proposées — approche B

| Élément | Proposition |
|---|---|
| Marge gauche | `8 dp` |
| Zone ramifications | `12 dp` |
| Décalage net par niveau | `4 dp` à `5 dp` |
| Épaisseur des traits | `1.0 dp` |
| Espace traits → icône | `4 dp` |

## 10. Conséquences sur les interactions existantes

Si la correction reste purement locale au rendu :

- **chevrons** inchangés
- **miniatures / icônes** inchangées
- **colonnes valeur / niveau / action** inchangées
- **swipe** inchangé
- **drag & drop** inchangé
- **triple-tap** inchangé
- **infos secondaires** inchangées
- **zones tactiles** inchangées

Précautions :

- les ramifications doivent être dessinées dans une couche non interactive
- le champ `_QuickAddRow` doit suivre la même logique de gutter visuel que les lignes standard
- le maintien du Y (`_runKeepingRowY`) doit être conservé sur expand/collapse et info open/close

## 11. Applicabilité aux trois espaces

Les trois observations concernent un mécanisme partagé :

- même `InventoryTreeScreen`
- même `visibleEntries`
- même calcul de `quickAfterId`
- même stratégie de centrage initial

Donc :

- **A** : applicable aux trois espaces
- **B** : applicable aux trois espaces depuis V3-05-A-C2 (la création rapide est désormais transversale)
- **C** : applicable aux trois espaces, avec simples différences métier de contenu de ligne

Aucune implémentation parallèle ne serait justifiée.

## 12. Corrections minimales recommandées

### Pour A — décalage vertical initial

Correction minimale recommandée :

1. calculer l’inset cible **avant le premier affichage visible centré**, en distinguant explicitement l’état "racines/expand initial encore incomplet"
2. tant que cette mesure n’est pas fiable, afficher le contenu dans un état neutre **non visible ou non présenté comme final**
3. verrouiller ensuite l’inset une seule fois, comme aujourd’hui

La solution la plus proportionnée semble être :

- remplacer le rendu visible du `SingleChildScrollView` pendant la phase d’initialisation par un premier build qui n’expose pas encore l’arbre final au regard utilisateur, **sans** animation de compensation
- ou mieux, déplacer la décision de centrage à un moment où `roots + expand initial` sont déjà stables avant d’exposer la vue

À éviter :

- délai arbitraire
- animation cosmétique
- faux écran de chargement uniquement pour masquer le saut

### Pour B — création rapide

Correction minimale recommandée :

1. dissocier la **destination logique** (`parentId`, déjà correcte) de la **position d’insertion visuelle**
2. pour un triple-tap sur un **item**, mémoriser aussi l’ID de la ligne cible et insérer le champ :
   - soit juste **après** l’item ciblé
   - soit en fin de fratrie locale visible
3. pour un triple-tap sur un **emplacement**, insérer le champ comme **premier enfant visible** de la branche ou juste après l’en-tête parent, mais pas après tous les descendants
4. remplacer `ensureVisible(alignment: 0.9)` par une révélation plus locale, adaptée au voisinage de la ligne cible

Recommandation :

- **item → champ juste après la ligne ciblée**
- **emplacement → champ juste après la ligne parent, avant les autres enfants**

C’est la variante la plus compréhensible hiérarchiquement.

### Pour C — ramifications compactes

Correction minimale recommandée :

- ajouter un painter local par ligne, alimenté par `depth` + voisinage dans `entries`
- réduire légèrement l’indentation de contenu
- conserver intégralement les colonnes B et C

## 13. Fichiers probablement concernés

Principalement :

- `lib/app/inventory_tree_screen.dart`
- `lib/app/inventory_tree_controller.dart`
- éventuellement `lib/app/inventory_node_leading.dart` si le gutter visuel doit s’aligner précisément avec l’icône
- éventuellement un nouveau petit painter local si isolé proprement dans `lib/app/`

Aucun besoin probable côté moteur, base, sauvegarde ou formulaires.

## 14. Risques et arbitrages nécessaires

| Sujet | Risque / arbitrage |
|---|---|
| Centrage initial | Ne pas casser UX-ARB-02 ni réintroduire des sauts lors des expand/collapse |
| Création rapide | Choix exact de la position visuelle du champ parmi les frères |
| Ramifications | Lisibilité vs compacité ; ne pas encombrer la zone gauche |
| Items contenant / emplacements | Bien distinguer les types sans surcharger la ligne |
| Lignes d’info | Choisir si elles héritent visuellement du même tronc ou d’un retrait simplifié |

## 15. Critères d’acceptation observables sur le Motorola

1. Biens court apparaît directement centré, sans saut visible après affichage.
2. Stock et À acheter présentent le même comportement de centrage.
3. Triple-tap sur un bien simple : le champ rapide apparaît dans la fratrie locale, sans descendre en bas de toute la branche.
4. Triple-tap sur un emplacement : le champ rapide apparaît clairement comme enfant de cet emplacement.
5. L’élément créé est enregistré sous le parent attendu.
6. Le clavier n’entraîne pas de saut injustifié de contexte.
7. Expand/collapse, swipe, drag, infos secondaires et crayon restent utilisables.
8. Les ramifications améliorent la lecture sans réduire les zones tactiles.

## 16. Verdict de faisabilité

**FAISABILITÉ ÉLEVÉE — corrections locales ciblées, sans refonte ni dépendance externe.**

Les trois observations peuvent être traitées dans un mandat correctif unique centré sur `InventoryTreeScreen`, avec une propagation naturelle aux trois espaces. Les causes de A et B sont confirmées par le code. La proposition C est techniquement compatible avec l’architecture actuelle et ne nécessite pas de reconstruction du produit.
