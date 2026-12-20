# V4-REF-19-C2 — Correction de la constitution hiérarchique et distinction des natures dans Stock

**Mandat :** « Correction de la constitution hiérarchique et distinction des natures dans Stock » (identifiant attribué : V4-REF-19-C2, correction de V4-REF-19-C1 après réception sur appareil réel).
**Version installée :** `14215` (pubspec `2.0.0+6196`, schéma 25 et format de sauvegarde inchangés). **Aucun commit ni push.**

## 1. Divergence observée

Sur l'appareil, dont l'inventaire contenait la structure plate constituée par V4-REF-19 (Réfrigérateur, Garde-manger, Salle de bain, Buanderie, Bureau, emplacements sous la racine Stock), valider le référentiel domestique en 14214 a laissé Réfrigérateur et Garde-manger à la racine. Cuisine a été créée vide, à côté d'eux.

## 2. Cause

Elle est établie par l'examen du code et reproduite en test.

- `constituteStockStructure` (V4-REF-19-C1) applique la règle « lieu déjà lié → conservé, jamais recréé ni défait » (`PlaceKept`). Les nœuds plats de V4-REF-19 étaient liés à `fridge` et `pantry` : ils étaient donc gardés à leur place et dans leur nature d'emplacement. Comme la place était représentée, rien n'était créé sous Cuisine.
- V4-REF-19-C1 ne distinguait pas une structure **automatique intacte** d'un choix de l'utilisateur. Son test « structure plate de REF-19 : liens conservés, rien réorganisé ni converti » validait précisément l'état défectueux.
- Effet collatéral : le « Bureau » plat (lien `office`) restait une pièce racine, et un second « Bureau » (bien contenant) était créé dans la Chambre.

## 3. Nature effective et représentation

Ces points ont été vérifiés dans le code, en tests unitaires et en tests widget.

- **Modèle.** Les nœuds constitués portent la nature du référentiel (`location` ou `itemContainer`). Un contenant Stock n'a pas de quantité ; un contenant Biens a une quantité de 1 et une valorisation vide.
- **Arborescence.** Le rôle chromatique dépend du type, pas de l'espace. Un bien contenant prend `ChromaticRole.containingGoods` (couleur de titre contenant). Une pièce prend `materialContext` dès qu'elle contient un bien ou un contenant, `intermediateLocation` sinon.
- **Fiche.** Le titre « Modifier Bien-contenant » ou « Modifier Emplacement » vient de `AppStrings.labelForNodeType`.

La distinction était donc déjà effective par les conventions existantes pour les nœuds bien typés. Le défaut portait uniquement sur des nœuds hérités restés de nature emplacement et à la racine. Aucun mécanisme visuel n'a été ajouté.

## 4. Règles de compatibilité retenues

1. **Une seule fois.** La préférence `environment.structure = hierarchical` est écrite à chaque constitution. Tant qu'elle est absente, ce qui est le cas des inventaires et sauvegardes de V4-REF-19 et V4-REF-19-C1, les structures plates sont réalignées. Ensuite, rien n'est plus réaligné : un nœud remis à la racine est un choix de l'utilisateur.
2. **Nœud plat non personnalisé.** Il s'agit d'un nœud lié qui est un emplacement directement sous la racine, porte le nom du lieu et n'a ni icône ni photo. Son contenu (produits, sous-emplacements) n'est pas une personnalisation : il suit le nœud. Ce nœud est rangé sous le nœud de son lieu parent et prend la nature du référentiel. Son id, son contenu et ses liens sont conservés, et la fiche reste « non consultée » si elle l'était.
3. **Bureau domestique.** La place `desk` reprend (`takesOver: 'office'`) le Bureau plat intact lorsque Travail autonome n'est pas validé.
   - Si un Chambre › Bureau a déjà été constitué (état laissé par 14214) et qu'il est **intact** (jamais consulté, vide, sans icône, photo, document ni action), il est retiré au profit de l'ancien, qui prend sa position.
   - S'il est personnalisé, ou si l'utilisateur a déjà un Bureau dans la Chambre, rien n'est repris : les deux restent tels quels.
   - Si Travail autonome est validé, le Bureau plat reste la pièce de travail.
4. **Biens.** Pour chaque nœud réaligné utilisé (produit rangé ou élément Biens existant), la continuité établit la branche manquante (Cuisine). L'élément Biens déjà établi et intact est rangé sous elle, avec la nature du nœud Stock. La conversion est refusée si le nom de bien est déjà pris (LIN-02).
5. **Personnalisés ou ambigus.** Un nœud renommé, déplacé ou orné n'est ni déplacé ni converti. Les homonymes restent signalés, jamais arbitrés. Aucune suppression hors du double intact (règle 3).

Les quatre référentiels ont été examinés :

| Lieu V4-REF-19 | Avant | Référentiel actuel | Traitement |
|---|---|---|---|
| Réfrigérateur, Garde-manger | emplacements racine | contenants de Cuisine | rangés et convertis |
| Bureau (personnel) | emplacement racine | contenant de Chambre (ou pièce de travail si Travail autonome) | repris par la Chambre / conservé |
| Véhicule | emplacement racine | contenant racine | converti sur place |
| Salle de bain, Buanderie, Atelier, Réserve, Entrepôt, Réception, Expédition, Maintenance | emplacements racine | emplacements racine | inchangés |
| Production | emplacement racine | lieu seulement reconnu | inchangé, conservé |

## 5. Réalisation

- **`InventoryEngine.constituteStockStructure`** : réalignement dans le parcours « parents d'abord » (cas `PlaceKept`), reprise `_takeOverFlatPlace`, continuité Biens des nœuds réalignés, marquage `_markHierarchicalStructure`. Les helpers ajoutés sont :
  - `_isHierarchicalStructure`
  - `_isUntouchedFlatNode`
  - `_alignFlatBaseNode` : déplacement et conversion de nature avec les valeurs par défaut, qui reprend la logique de `convertLocationToItemContainer` (quantité, objectif, unicité des noms) ;
  - `_isPristineBaseNode`.
- **`_establishGoodsContinuity(…, alignFlat:)`** : réaligne l'élément Biens intact.
- **`EnvironmentLinks.transferring`** et **`CataloguePlace.takesOver`**.
- **`StockStructureOutcome.reorganized`** : le message de validation indique « N éléments de base réorganisés ».
- **`InventoryTreeController.refreshLoadedChildren`**, appelé après validation pour Stock et Biens. Sans lui, une Cuisine déjà dépliée restait affichée vide.

## 6. Vérifications

| Critère | Preuve | Niveau |
|---|---|---|
| Hiérarchie attendue depuis une structure plate intacte, avec identités, contenu (Lait), état de fiche et liens conservés, sans doublon | `environment_stock_structure_test`, groupe « structure plate de REF-19 (compatibilité) » | Qualification technique |
| État laissé par 14214 : Bureau vierge en double retiré, l'ancien à sa place, aucun nœud créé | idem | Qualification technique |
| Bureau de l'utilisateur ou Bureau lié utilisé : conservés, ancien Bureau intact ; Travail autonome validé : Bureau reste la pièce | idem | Qualification technique |
| Personnalisés (renommé, orné, déplacé) : intacts ; Véhicule converti sur place ; une seule fois | idem | Qualification technique |
| Biens : Cuisine › Réfrigérateur, bien contenant, quantité 1, valorisable | idem | Qualification technique |
| Arborescence déjà chargée rechargée | « arborescence déjà chargée : niveaux rechargés après validation » | Qualification technique |
| Natures dans Stock : fiche « Modifier Emplacement » / « Modifier Bien-contenant », rôles chromatiques (Cuisine, Réfrigérateur, Commode, Salle de bain) | `environment_assistance_test`, groupe « nature dans Stock » | Qualification technique (widget) |
| Présélection et continuité (acquis V4-REF-19-C1) | suites `environment_*` inchangées, réussies | Qualification technique |
| Non-régression cumulative | `flutter analyze lib test` sans erreur (avertissement préexistant `backup_payload.dart`) ; suite complète **449 / 4 / 0** | Qualification technique |
| Installation | build `14215`, `install -r` ; `versionCode=14215`, `firstInstallTime` 2026-11-25 inchangé, SHA-256 APK = base.apk (`20b69f32…13d8`) ; `ensure`/`focus` au premier plan ; journal sans exception | Installation, démarrage observé |

**Non vérifié sur l'appareil :** la validation de l'orientation sur l'inventaire réel. C'est une opération sur vos données ; elle vous revient. Résultat attendu : « 3 éléments de base réorganisés ». Cuisine devrait alors contenir Réfrigérateur et Garde-manger, et la Chambre, Bureau et Commode, sans Bureau racine. Si le Bureau de la Chambre a été consulté ou utilisé depuis, les deux Bureau sont conservés (règle 3).

## 7. Ambiguïtés et limites restantes

- La personnalisation est reconnue au nom, à la position, à l'icône et à la photo. La seule consultation de la fiche n'est pas une personnalisation.
- Si le Bureau de la Chambre créé par 14214 a déjà été consulté, les deux Bureau restent. C'est à l'utilisateur de fusionner ou supprimer.
- Une restauration d'une sauvegarde antérieure (sans la préférence) rouvre une fois le réalignement, sur les mêmes critères stricts.
- La préférence `organization` antérieure est toujours lue comme « Organisation » (V4-REF-19-C1).

## 8. Documents

- Référentiel : ENV-02 (règle de compatibilité), ENV-03 (réalignement Biens), **RET-34** (ajout), annexe A (14215).
- `docs/INDEX.md` : entrée « Livré (V4-REF-19-C2) ».
- Rapport V4-REF-19-C1 non réécrit ; son §10 (« rien réorganisé ») est remplacé par RET-34.

## 9. Verdict

**Correction réalisée et qualifiée techniquement, installée en 14215.** La validation sur l'inventaire réel et la réception utilisateur restent à faire.

Fichiers touchés :
- `environment_catalog.dart`, `environment_links.dart`, `inventory_engine.dart`, `inventory_tree_controller.dart`, `main_navigation_screen.dart`, `settings_screen.dart`, `app_strings.dart` ;
- tests `environment_stock_structure_test`, `environment_assistance_test` ;
- les documents ci-dessus.

Travaux parallèles non touchés ; aucun commit.
