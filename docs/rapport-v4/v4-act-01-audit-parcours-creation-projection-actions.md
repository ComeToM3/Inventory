# V4-ACT-01 — Audit préparatoire aux nouveaux parcours de création et à la projection Actions

**Date :** 14 décembre 2026  
**Identifiant de rapport :** `v4-act-01`  
**Mandat reçu :** V4-18  
**Nature :** analytique et conceptuel — **aucun développement**, prototype, compilation ni installation  
**Base d’examen :** dépôt courant (working tree incluant V4-17) · contrats `docs/v4-contrats-actions-rappels.md` · blueprint `docs/invetory-v4.md` · UX `Inventory-UX-Principles.md` · rapports V4-03-C2, V4-13, V4-17  
**Décision attendue :** validation propriétaire avant tout mandat de développement

---

## 1. État actuel des mécanismes concernés

### 1.1 Balayages Biens et lien avec les actions

| Direction | Contenu actuel (biens / biens-contenants) |
|---|---|
| Leading (balayage droite) | Renommer · Retirer · Supprimer |
| Trailing (balayage gauche) | **Vendre · Donner · Réparer · Aucun** |

- Il n’existe **pas** de commande libellée « Aucune action ». Le quatrième cran trailing est `objectiveNone` = **Aucun** (`app_strings.dart`).
- Ce cran **efface l’objectif** du nœud et retire l’action d’`origin` objectif associée (`_syncObjectiveActions`). Il ne crée pas d’action manuelle.
- Les objectifs (fiche ou balayage) restent le **seul** parcours Biens → action aujourd’hui (V4-13 a retiré « Ajouter une action » / `onCreateAction`).
- `ActionCreationScreen` n’est ouvert **que** depuis l’espace Actions (`main_navigation_screen.dart` `_startActionCreation` / `_startActionEdit`).
- Méthode orpheline : `ActionsTreeScreen.openQuickCreateForTarget` (commentaire « From a Biens fiche ») — **aucun appelant** dans `lib/`.

### 1.2 Création dans l’espace Actions

| Parcours | Comportement |
|---|---|
| Triple clic sur emplacement / racine Inventaire | Roulette inline (`InventoryCompactRoulette`) des biens/contenants descendants → confirmation ⇒ `createActionForGoods` (titre = nom du bien) |
| `+` Zone C sur branche / chemin condensé | Ouvre `ActionCreationScreen` (contexte = nœud ; pour un bien simple : cible fixe) |
| `+` sur bien déjà projeté | Cible fixe, sans sélecteur |
| Menu ⋯ « Ajouter » | **Absent** sur Actions (`!_isActions`) |
| FAB coin inférieur droit | **Absent** (thème FAB résiduel non branché ; FAB historique retiré) |
| Arbre Actions vide | Message centré, pas de bouton de création |

La fiche Action (`ActionCreationScreen`) :

- exige `existing`, `contextNode` ou `fixedTarget` ;
- associe par **`targetNodeId`** (jamais par homonymie) ;
- n’a **pas** de champ d’emplacement propre à l’action (le libellé « Emplacement » n’est qu’un contexte de lecture lorsque `contextNode` est fourni) ;
- utilise déjà `InventoryHierarchyStepSelector` (V4-17) pour choisir la cible sous un lieu/contenant, **sans** `showQuickAdd` ;
- refuse l’enregistrement sans cible (`actionsNeedGoods`) ;
- en édition : ne permet **pas** de changer la cible.

API domaine dormant : `createActionWithNewGoodsContext` (transaction nœud Biens + action manuelle) — **tests uniquement**, UI retirée en V4-03-C1.

### 1.3 Projection Actions

Contrôleur : `ActionsTreeController` — projection dérivée (pas de 4ᵉ space SQLite).

Règles actuelles (V4-03-C2 / contrats §3.2) :

1. Tous les **emplacements** (+ racine permanente) sont projetables.
2. Biens / contenants projetés s’ils sont **cibles** d’au moins une action **ou** ancêtres d’une cible.
3. Feuilles d’actions accrochées **sous le nœud cible**.

Exemple actuel :

```
Support de guitare
  └─ Guitare
       └─ Apprendre une chanson
```

Sous-lignes Actions :

- feuille action : origine · précisions · rappel (`ActionConsultationBody`) — **pas** le nom du bien (déjà porté par le parent) ;
- branche Biens dans Actions : `InventoryInlineSheet` (objectif / photo / pièce jointe), sans crayon.

Condensation de chemin (`A › B`) et dualité `_expanded` / `_actionsRevealed` sont des mécanismes de vue indépendants de la structure métier.

### 1.4 Association / création de bien depuis la fiche Action

**Inexistant en UI.** La sélection de cible existante est en place (sélecteur V4-17). La création indirecte d’un bien depuis la fiche Action n’est pas exposée. Le domaine dispose déjà de `createActionWithNewGoodsContext`, mais :

- type nœud = location | item | item_container ;
- parent obligatoire ;
- **interdit** un bien simple directement sous Inventaire (`_rejectGoodsSimpleUnderPermanentRoot` / `permanentRootRejectsSimpleItem`).

Aucune association « par nom » ambiguë n’est pratiquée : le lien est toujours un id.

### 1.5 Indicateur de nouveauté / création indirecte

**Absent** dans tout Inventory :

- pas de colonne `seen` / `opened` / `indirect` / `novelty` sur `nodes` ni `actions` ;
- `created_at` n’est jamais utilisé comme marqueur de ligne ;
- seul signal de provenance : `actions.origin` (manuel vs objectif) → icône drapeau pleine / outline ;
- pastille cloche = rappels dus, pas « nouveau » ;
- géométrie commune : `TreeHierarchyGuidePainter` — le point d’ancrage naturel d’un point à gauche du branchement est l’axe d’équerre (`guideAxisX` / début du coude), sans perturber `indentPerLevel` ni la Zone C.

### 1.6 Inventaire des parcours de création (tous espaces)

| Espace | Parcours existants |
|---|---|
| Biens / Stock / À acheter | Menu Ajouter · bouton arbre vide · `+` ligne (contenants) · fiche · fiche « + » continue · triple clic sibling · `+` sélecteur de position (emplacement imbriqué) |
| À acheter | Acquisition → nouveau nœud Biens ou Stock · abandon |
| Biens | Objectif → action d’origine objectif (indirect) |
| Actions | Triple clic roulette · `+` arborescent · fiche |

Parcours **non demandés** par ce mandat et à ne pas inventer : nouveaux gestes Biens hors balayage décrit, création Stock/À acheter depuis Actions, etc.

### 1.7 Écarts documentaires constatés

| Référence | Affirme | Code actuel |
|---|---|---|
| Contrats §3.3 / blueprint §5.3 « Depuis Biens (fiche) » | Création immédiate + bascule Actions | Retiré en V4-13 |
| Contrats §3.3 « Contexte absent » | Créer d’abord dans Biens | Toujours vrai en UI ; API combinée dormante |
| Contrats §3.4 (texte ancien) | Delete+recreate au changement d’objectif | In-place depuis V4-13 |

Ces écarts doivent être réalignés lors des mandats de développement concernés, sans restaurer silencieusement l’ancien parcours fiche.

---

## 2. Possibilités de réutilisation et de mutualisation

### 2.1 Création d’action depuis Biens (évolution 1)

| Besoin | Réutiliser |
|---|---|
| Emplacement UI trailing | `TreeSwipeRow` / matrice `TreeGesturePolicy` — remplacer ou compléter le cran **Aucun** |
| Ouverture fiche préassociée | `_startActionCreation` avec `fixedTarget` = nœud balayé (même câblage que `+` sur bien dans Actions) |
| Création immédiate alternative | `openQuickCreateForTarget` (déjà écrit, orphelin) — **non recommandé** si l’intention est d’ouvrir la fiche |
| Strings | Étendre `app_strings` (`Créer une action`) ; ne pas confondre avec `objectiveNone` |

**Point critique :** « Aucun » et « Créer une action » ne sont pas interchangeables. Remplacer Aucun sans autre accès au retrait d’objectif casse le balayage objectifs (fiche Biens conserve encore Aucun).

### 2.2 Création depuis Actions via bouton indépendant (évolution 2)

| Besoin | Réutiliser / adapter |
|---|---|
| Fiche sans contexte | Assouplir le constructeur de `ActionCreationScreen` (cible initialement nulle) + sélecteur plein Inventaire |
| Sélecteur global de biens | `InventoryHierarchyStepSelector` + source DFS Biens (étendre `loadHierarchicalTargets` hors d’un seul `contextNode`, ou construire une liste racine → tous items/containers) |
| FAB | Introduire un FAB **Actions uniquement** (thème déjà présent) — hors grammaire Zone C ; aligné avec « indépendant de l’arborescence » |
| Association obligatoire | Garde déjà présente (`actionsNeedGoods`) — à conserver / renforcer |
| Pas d’emplacement d’action | Déjà vrai — ne pas réintroduire de champ |

**Devenir des créations arborescentes actuelles (à trancher) :**

| Mécanisme | Options conceptuelles |
|---|---|
| `+` Zone C sur emplacements / contenants / biens | A conserver comme raccourci contextualisé · B retirer au profit du seul FAB · C conserver seulement sur emplacements |
| Triple clic + roulette | A conserver (création rapide UX Principles) · B retirer · C restreindre |

Les Principes UX distinguent clairement : triple clic = création rapide ; `+` = fiche complète. Le FAB proposé est un **troisième déclencheur** (hors ligne) pour la fiche sans pré-sélection — compatible s’il ne duplique pas une mécanique de geste.

### 2.3 Association / création de bien depuis la fiche Action (évolution 3)

| Mode | Réutiliser |
|---|---|
| Sélection existante | `InventoryHierarchyStepSelector` déjà branché ; activer éventuellement `showQuickAdd` **détourné** : au lieu d’ouvrir une fiche emplacement, basculer en mode saisie nom (comportement nouveau sur le même `+`) |
| Création indirecte | Étendre / remplacer l’usage de `createActionWithNewGoodsContext` : création **au save** de la fiche Action (pas à la bascule de mode), type bien simple (ou contenant — décision), parent = emplacement choisi **ou** racine Inventaire |
| Retour mode sélection | État local de fiche (enum select/create) ; ne pas toucher titre / notes / rappel |
| Anti-ambiguïté | Continuer l’association **par id** après création ; interdire la résolution silencieuse par homonymie ; si l’utilisateur tape un nom déjà présent, décisions §5 |

**Contrainte structurelle :** un bien **simple** ne peut pas être enfant direct d’Inventaire. « Créer à la racine Inventaire » doit être interprété de façon compatible (voir décisions §5) — ex. bien-contenant, ou premier emplacement utilisateur, ou exception métier limitée au parcours indirect.

### 2.4 Simplification de la projection (évolution 4)

| Besoin | Réutiliser |
|---|---|
| Ancrage hiérarchique | Parent matériel du bien cible (`parentId`) comme branche d’accueil des feuilles d’action |
| Sous-ligne « nom du bien » | Étendre `ActionConsultationBody` / `_ActionsInfoStrip` (mécanisme sous-ligne existant) — **sans** second moteur |
| Identité métier | `target_node_id` inchangé |
| Visibilité | Recalculer `_projectedIds` : emplacements + **ancêtres du parent d’accueil** ; **ne plus** projeter le bien cible **uniquement** pour porter ses actions |

Conséquences structurelles :

| Cas | Avant | Après (concept) |
|---|---|---|
| Bien sous emplacement / contenant | Action sous le bien | Action sous le parent du bien ; sous-ligne = nom du bien |
| Bien à la « racine » relative Inventaire | Idem sous le bien | Action sous Inventaire (ou sous le parent admissible) |
| Plusieurs actions sur un bien | Plusieurs feuilles sous le bien | Plusieurs feuilles sous le même parent, même sous-ligne bien |
| Contenant cible d’actions + enfants avec actions | Contenant branche + feuilles ; enfants branches | Feuilles du contenant sous *son* parent ; enfants selon leur propre parent — le contenant n’apparaît plus « pour lui-même » s’il n’est plus requis comme ancêtre |
| Condensation `A › B` | Basée sur branches sans feuille directe | À recalibrer : un parent qui accueille des feuilles d’action doit rester **standalone** (`_mustStandAlone`) |

Effets collatéraux sur la création arborescente : le `+` sur un **bien simple** disparaît de facto de la projection (le bien n’y figure plus). Cela renforce FAB + parcours Biens.

### 2.5 Indicateur transversal de création indirecte (évolution 5)

| Couche | Proposition de réutilisation |
|---|---|
| Persistance | Nouveau booléen (ou timestamp `opened_at` nullable) sur **nœuds** et **actions** — ou table d’acquittement légère ; à inclure backup / schéma |
| Pose du flag | Uniquement dans les parcours de création **indirecte** (et ceux explicitement retenus §5) |
| Levée du flag | Première ouverture de la fiche correspondante (`InventoryCreationScreen` / `ActionCreationScreen` / équivalent consultation complète) — pas au seul déploiement de sous-ligne |
| Peinture | `TreeHierarchyGuidePainter` ou enfant du `TreeHierarchyGutter` — point jaune à gauche du coude, hors indentation utile ; profondeur 0 : ancrage spécifique sans décaler le titre |
| Portée spatiale | Même peintre pour Biens, Stock, À acheter, Actions |

**Usages existants auxquels le mécanisme pourrait s’appliquer** (conception commune ; activation par parcours = décision) :

| Parcours existant | Candidat indicateur sur |
|---|---|
| Objectif Biens → action | Feuille action (Actions) |
| Acquisition À acheter → nouveau bien / stock | Nœud créé (Biens / Stock) |
| `+` sélecteur position → nouvel emplacement | Nœud emplacement |
| Création action depuis Biens (évolution 1) | Feuille action |
| Création bien depuis fiche Action (évolution 3) | Nœud Biens |
| Triple clic / `+` Actions → action | *Création directe* — hors « indirecte » sauf décision contraire |
| Fiche Biens « Créer » classique | Directe — hors périmètre par défaut |

Ne pas activer automatiquement tous les candidats : le socle doit être commun ; la liste des poseurs de flag reste bornée aux parcours validés.

---

## 3. Stratégie d’implémentation recommandée

### 3.1 Principes d’ordre

1. **Stabiliser les contrats** (décisions §5) avant le code de projection ou d’indicateur.
2. **Socle de données / domaine** avant les UI de surface (cible nullable, création différée bien+action, flag novelty, projection).
3. **Projection Actions** avant ou en même temps que le retrait éventuel des `+` de ligne devenus incohérents.
4. **Parcours UI** ensuite : FAB, balayage Biens, modes sélecteur fiche.
5. **Indicateur** en dernier ou en parallèle tardif : dépend des parcours qui posent le flag, mais la peinture gutter peut être préparée tôt sans activer les poseurs.

### 3.2 Ordre recommandé (dépendances)

```
[Décisions propriétaire]
        ↓
 A. Domaine + schéma : novelty flag · API save Action avec cible existante OU bien à créer
        ↓
 B. Projection Actions simplifiée + sous-ligne bien + tests contrôleur
        ↓
 C. Fiche Action : cible optionnelle · modes sélection / saisie · sélecteur Inventaire entier
        ↓
 D. FAB Actions (+ devenir des + / triple clic selon décision)
        ↓
 E. Balayage Biens « Créer une action » → fiche préassociée
        ↓
 F. Indicateur gutter + pose/levée sur parcours retenus + backup
        ↓
 G. Réalignement documentaire (contrats, blueprint §5.2–5.3)
```

Justification du séquencement :

- **B avant D/E** : la nouvelle forme de l’arbre conditionne quels raccourcis de ligne restent pertinents.
- **C avant D** : le FAB n’a de sens que si la fiche accepte l’absence de pré-sélection.
- **E** est relativement indépendant de B mais bénéficie de C (même fiche).
- **F** mutualise mieux une fois les parcours C/E connus.

### 3.3 Interventions à éviter

- Recréer un dialogue « contexte manquant » parallèle à la fiche (retrait volontaire V4-03-C1).
- Réintroduire « Ajouter une action » sur la fiche Biens (retrait V4-13) en plus du balayage.
- Associer une action par recherche floue de nom sans id.
- Second peintre d’arbre ou second moteur de sous-ligne pour le nom du bien ou le point jaune.
- Activer le flag novelty sur toutes les créations directes « pour homogénéité ».

---

## 4. Contrats et dépendances concernés

### 4.1 Contrats métier à faire évoluer (après validation)

| Contrat | Impact |
|---|---|
| §3.2 Projection | Feuilles sous le **contexte parental du bien**, plus sous le bien ; bien cible hors projection sauf autre motif |
| §3.3 Création | Nouveau parcours Biens (balayage) ; FAB Actions ; création bien différée depuis fiche Action ; devenir roulette / `+` ligne |
| §3.3 « Depuis Biens (fiche) » | Aligner sur V4-13 + nouveau balayage (ne pas ressusciter le bouton fiche) |
| §3.1 / invariant A | Inchangé : cible = nœud Biens admissible ; création bien + action atomique au save |
| Backup / schéma | Nouvelle(s) colonne(s) novelty si retenues ; round-trip tests |
| Blueprint §5.2–5.3 | Même alignement que les contrats |

### 4.2 Composants / fichiers pivots (prévision)

| Zone | Fichiers |
|---|---|
| Domaine | `inventory_engine.dart`, `action_models.dart`, éventuellement modèles nœuds |
| Schéma / backup | `inventory_database.dart`, `backup_*`, tests round-trip |
| Projection | `actions_tree_controller.dart`, tests `actions_tree_controller_test.dart` |
| UI Actions | `actions_tree_screen.dart`, `action_creation_screen.dart`, `action_consultation_body.dart`, `main_navigation_screen.dart` |
| Sélecteur | `inventory_hierarchy_step_selector.dart`, éventuellement helper de liste DFS globale |
| Biens swipe | `inventory_tree_screen.dart`, `tree_gesture_policy.dart` (counts), strings |
| Indicateur | `tree_hierarchy.dart` (painter / gutter), call-sites inchangés en structure |
| Gestes FAB | `app_theme.dart` (déjà), écran Actions |

### 4.3 Dépendances entre évolutions

| Évolution | Dépend de | Bloque / conditionne |
|---|---|---|
| 1 Biens → action | Fiche cible fixe (existe) ; décision sur Aucun | Pose éventuelle du flag (5) |
| 2 FAB Actions | Fiche sans pré-sélection (3 partielle) ; décision devenir `+`/roulette | Cohérence UX globale |
| 3 Association / création bien | Sélecteur V4-17 ; décision racine Inventaire / homonymes | FAB utile ; flag sur bien créé |
| 4 Projection | Décision structurelle seule | Contenu sous-ligne ; pertinence `+` sur biens |
| 5 Indicateur | Décision liste des poseurs ; schéma | — |

### 4.4 Risques de régression

| Risque | Gravité | Mitigation |
|---|---|---|
| Perte du cran « Aucun » sans alternative balayage | Haute | Conserver Aucun **ou** confirmer que la fiche suffit |
| Projection : disparition visuelle des biens + confusion multi-actions | Haute | Sous-ligne obligatoire ; tests cas multi-actions / contenants |
| Condensation de chemin avalant un parent porteur d’actions | Moyenne | Recalibrer `_mustStandAlone` |
| Création bien simple sous Inventaire refusée | Haute | Arbitrer avant code (§5) |
| Homonymes → mauvaise association | Haute | Jamais d’auto-liaison par nom seul |
| Flag novelty non levé (ouverture sous-ligne seulement) | Moyenne | Lever uniquement à l’ouverture fiche |
| Backup / restore sans colonne novelty | Moyenne | Migration + round-trip |
| Double création (objectif + action manuelle) depuis Biens | Moyenne | Parcours distincts ; ne pas coupler au cran objectif |
| FAB masquant Zone C / insets | Faible | Padding liste déjà 88 ; caler FAB |

---

## 5. Décisions restant à valider

### D1 — Balayage Biens : « Aucun » vs « Créer une action »

Le mandat nomme « Aucune action », absent du produit ; le cran actuel est **Aucun** (objectif).

Options :

- **D1-a** Remplacer Aucun par Créer une action (retrait d’objectif = fiche Biens uniquement).
- **D1-b** Remplacer le libellé tout en déplaçant Aucun ailleurs (ex. cinquième cran — coût tactile).
- **D1-c** Ajouter Créer une action et conserver Aucun (5 crans ou réorganisation).

Recommandation d’audit : **D1-a ou D1-c** selon l’importance du retrait d’objectif au balayage ; ne pas livrer sans trancher.

### D2 — Devenir de la création arborescente Actions

- Conserver triple clic + roulette ?
- Conserver `+` contextualisé une fois le FAB présent ?
- Recommandation : **conserver le triple clic** (création rapide, Principes UX) ; **reconsidérer le `+` de ligne** après simplification de projection (surtout sur biens) ; FAB = entrée sans contexte.

### D3 — Bien créé indirectement « à la racine Inventaire »

Conflit avec l’interdit bien simple sous Inventaire.

Options :

- **D3-a** Créer un **bien-contenant** sous Inventaire.
- **D3-b** Créer un **bien simple** sous le premier emplacement non permanent (fragile).
- **D3-c** Lever l’interdit **uniquement** pour ce parcours (impact structurel Biens).
- **D3-d** Exiger un emplacement via le sélecteur même en mode création (contredit « nom seul suffit » + racine).

Recommandation d’audit : **D3-a** préserve les invariants Biens sans exception ; à confirmer produit.

### D4 — Homonymes en mode création par nom

Si un bien de même nom existe déjà :

- refuser / proposer la sélection ;
- créer un homonyme (autorisé aujourd’hui dans Biens) ;
- basculer automatiquement sur l’existant (risque d’association involontaire — **à écarter**).

### D5 — Type du nœud créé (item vs item_container) et parent optionnel

Le mandat : nom seul ; emplacement optionnel. Trancher type + parent par défaut (lié à D3).

### D6 — Contenu exact de la sous-ligne après projection

Ordre / coexistence : nom du bien · origine · précisions · rappel. Le nom du bien devient information **essentielle** (plus portée par le parent).

### D7 — Ouverture qui lève l’indicateur

Fiche complète seulement, ou aussi consultation sous-ligne / cloche ? Recommandation : **fiche complète** uniquement (stable, intention claire).

### D8 — Poseurs initiaux du flag

Liste minimale suggérée pour le premier chantier : (1) action créée depuis Biens, (2) bien créé depuis fiche Action. Extension ultérieure : acquisition, objectifs — sans les activer d’emblée.

### D9 — Édition : changement de bien associé

Aujourd’hui impossible. Hors mandat explicite — rester **non** sauf demande.

### D10 — Titre initial de l’action (FAB / Biens)

Aujourd’hui titre = nom du bien en création rapide. Avec bien préassocié : conserver ce défaut ? Avec bien encore à créer : titre vide jusqu’à saisie, ou recopier le nom saisi du bien ?

---

## 6. Découpage des futurs mandats de développement

Numérotation proposée (domaine `act` / `arb` selon focus) — à confirmer à l’ouverture de chaque mandat.

| Mandat | Objet | Prérequis | Livrable attendu |
|---|---|---|---|
| **V4-ACT-02** | Contrats + décisions D1–D10 formalisés dans `v4-contrats-actions-rappels.md` / blueprint (sans UI) | Validation du présent audit | Contrats alignés |
| **V4-ACT-03** | Domaine : save Action avec cible existante **ou** spécification de bien à créer ; atomicité ; garde Inventaire (D3) | ACT-02 | API + tests moteur |
| **V4-ACT-04** | Projection Actions simplifiée + sous-ligne bien + condensation / expansion | ACT-02 (règle projection) | Arbre conforme + tests contrôleur |
| **V4-ACT-05** | Fiche Action : cible optionnelle, modes sélection / saisie nom, sélecteur Inventaire, validation | ACT-03, sélecteur V4-17 | UI fiche + tests |
| **V4-ACT-06** | FAB Actions + arbitrage `+` ligne / triple clic | ACT-05, ACT-04 | Parcours création Actions |
| **V4-ACT-07** | Balayage Biens « Créer une action » → fiche préassociée | ACT-05, D1 | Swipe + navigation |
| **V4-ACT-08** | Indicateur transversal (schéma, painter, pose/levée, backup) | ACT-03 ; poseurs ACT-05/07 | Point jaune opérationnel |
| **V4-ACT-09** (optionnel) | Extension poseurs (acquisition, objectifs) + hygiène doc résiduelle | ACT-08, D8 | Périmètre élargi |

Regroupements possibles si le propriétaire souhaite des mandats plus larges : **03+05**, **04 seul**, **06+07**, **08 seul**.

---

## 7. Synthèse exécutive

L’existant offre déjà : association par id, fiche Action sans emplacement propre, sélecteur hiérarchique mutualisé (V4-17), API transactionnelle dormant pour bien+action, sous-lignes et gutter communs, création Actions contextualisée (roulette / `+`).

Les manques principaux : parcours Biens → fiche Action manuelle ; fiche Action sans pré-sélection (FAB) ; création différée de bien depuis la fiche ; projection encore centrée sur le bien comme parent intermédiaire ; aucun mécanisme de nouveauté.

La stratégie privilégie **contrats → domaine → projection → fiche → entrées UI → indicateur**, en réutilisant le socle arborescent plutôt qu’en ajoutant des moteurs parallèles.

---

## 8. Verdict et arrêt

**Objectif du mandat V4-18 / V4-ACT-01 satisfait** dans le périmètre analytique : état des lieux, réutilisation, stratégie, contrats/dépendances, décisions ouvertes, découpage.

**Aucune modification applicative.**  
**En attente de validation du propriétaire** — intervention arrêtée.
