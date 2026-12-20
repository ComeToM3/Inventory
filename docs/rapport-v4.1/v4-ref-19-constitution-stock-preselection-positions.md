# V4-REF-19 — Constitution initiale de Stock et assistance prédictive des positions

**Mandat :** « Inventory V4.1 — Constitution initiale de Stock et assistance prédictive des positions » (identifiant attribué : V4-REF-19), complété par « Préparation architecturale d'une future gestion multi-environnements » (§13).
**Cycle :** Inventory 4.1. **Version :** `2.0.0+6196` inchangée dans `pubspec.yaml` ; compilations `--build-number=14212`, puis `14213` après le complément (§13). **Schéma :** 25 inchangé. **Format de sauvegarde :** inchangé. **Aucun commit ni push.**

## 1. Besoin et finalité

V4-REF-17 et V4-REF-18 proposaient des lieux **virtuels**. Ils apparaissaient comme destinations « suggéré » dans les fiches et comme groupe « Emplacements suggérés » dans l'arborescence Stock. Ils ne devenaient réels qu'à la première validation qui les utilisait. Le propriétaire décide de remplacer cette présentation par une **structure de base réelle** dans Stock, et l'assistance par une **présélection directe** de la position. Ces emplacements doivent être des emplacements ordinaires, sans structure définitive imposée, sans doublon, et sans encombrer Biens ni À acheter avant usage.

## 2. État antérieur concerné

- **ENV-02 (REF-17)** : catalogue de lieux virtuels par famille, présenté dans le sélecteur de position (`HierarchyStepOption.place`, `_buildSuggested`, `SuggestedLocationTag`).
- **ENV-03 (REF-17/18)** : matérialisation à la validation (`createNode(parentSuggestion)`, `acquireNeed(destinationSuggestion)`, refus `ambiguousSuggestedLocation`). Un lieu matérialisé en Stock était établi **aussitôt** dans Biens. Les liens d'identité étaient stockés dans `environment.links`.
- **ENV-04 (REF-17)** : propositions sous le sélecteur. Elles n'étaient que des propositions à la création ; à l'acquisition, la meilleure était présélectionnée.
- **ENV-05 (REF-18)** : groupe « Emplacements suggérés (N) » dans l'arbre Stock (`TreeSuggestedRows`), avec un repli automatique à partir de 3 enfants et la préférence `environment.stock_suggestions`.

## 3. Références applicables

Référentiel fonctionnel : `ENV-01` à `ENV-05`, `DON-06`, `FIC-02`, `ACH-03`, `SAU-02`, `PAR-01`, `RET-26`, `OUV-01`, `IDN-03`/`IDN-04`. Règles du projet : §2 (préservation cumulative), §4 (réutilisation), §5 (intégrité des données), §6 (discipline Android).

## 4. Décisions et justifications

Ces décisions sont d'ingénierie, prises dans le périmètre du mandat. Aucun arbitrage ouvert n'a été tranché.

1. **Moment de la constitution.**
   - La structure est créée à la **validation de l'invite de première utilisation**, avec au moins une famille, sur un inventaire vierge.
   - Pour un inventaire existant, ou plus tard, elle est créée par la commande explicite **« Préparer les emplacements de base »** de Paramètres.
   - Changer de famille dans Paramètres **ne crée rien**. Créer d'office à chaque changement aurait été une réorganisation implicite, que l'ENV-01 interdit.
2. **Contenu de la structure.**
   - Personnelle : Réfrigérateur, Garde-manger, Salle de bain, Buanderie, Bureau (liste du mandat).
   - Professionnelle : Bureau, Atelier, Véhicule, Réserve.
   - Organisation : Entrepôt, Réception, Production, Expédition, Maintenance.
   - Les lieux de vie sans fonction de stockage (Cuisine, Chambre, Salon, Garage, Espace de travail, Administration) restent dans le catalogue pour la **reconnaissance** des emplacements réels, mais ne sont jamais créés.
   - Le catalogue reste unique : `CataloguePlace`, qui remplace `SuggestedLocation`.
3. **Aucune catégorie permanente.** Les emplacements créés sont des `nodes` ordinaires, marqués « fiche non consultée » (DON-06). Le seul souvenir de leur origine est le lien d'identité de `environment.links`, mécanisme réutilisé de REF-18. Il sert à ne jamais recréer un lieu et à reconnaître un lieu renommé.
4. **Pas de doublon, pas d'altération.** Pour chaque lieu de base, dans l'ordre :
   - s'il est déjà **lié** (même s'il a été renommé, déplacé ou supprimé depuis), rien n'est fait ;
   - sinon, s'il existe un **unique homonyme non lié directement sous la racine Stock** (nom, casse, accents, pluriel ou synonyme), il est **adopté** : lié, ni renommé ni déplacé ;
   - s'il en existe plusieurs, il est **signalé** et ni choisi ni créé ;
   - sinon, il est **créé**.
   - Un homonyme situé dans une autre branche est un lieu distinct, selon la règle REF-18 conservée.
5. **Continuité vers Biens à la première utilisation (§3 du mandat).** Elle est établie dans la même transaction quand un **contenu** est placé dans un emplacement de base ou dans un de ses descendants. Un contenu est un objet ou un contenant, ou un sous-arbre qui en contient. Trois chemins le déclenchent : `createNode` en Stock, `acquireNeed` vers un nouveau produit Stock, et `_writeMove`, chemin commun de tous les déplacements.
   - Ranger des emplacements vides n'est pas un usage. La qualification l'a révélé : un premier essai déclenchait la continuité à la création d'un sous-emplacement vide.
   - Côté Biens, la même règle s'applique : un lien existant (même vers un emplacement supprimé) bloque toute recréation ; un homonyme racine unique est adopté ; sinon le lieu est créé.
   - Plusieurs homonymes mettent la continuité **en attente**. L'opération n'est jamais refusée et aucun choix n'est fait ; l'attente est signalée dans Paramètres (« À relier dans Biens ») et la continuité est retentée au prochain usage.
6. **Présélection prédictive (§4 du mandat).**
   - Le mécanisme d'affinité existant (concepts de `InventoryIconResolver.resolveKey` vers les lieux) reçoit `EnvironmentAffinity.preselect`. Il ne renvoie un emplacement que si le **meilleur lieu correspond à exactement un** emplacement réel ; sinon il s'abstient.
   - `InventoryParentField` porte la logique, **partagée** par la création et l'acquisition (`preselectFromName`). Tant que l'utilisateur n'a pas choisi, la position suit le nom. Sans correspondance, la position par défaut revient. Tout choix explicite (sélecteur, proposition, `+`, changement extérieur) fige la position pour la fiche. Un nom vidé par « créer et continuer » conserve la position.
   - À la création, la présélection n'est active que **sans parent contextuel** (`assistPosition: initialParent == null`, c'est-à-dire via le bouton « Ajouter » du menu). Un ajout dans un emplacement précis n'est jamais déplacé.
   - L'espace Biens/Stock n'est jamais choisi : l'assistance travaille dans l'espace du contrôleur courant.
   - Pour ajouter les exemples du mandat, deux entrées du dictionnaire d'icônes ont été ajoutées :
     - « Papier imprimante » (et variantes) résolvait vers le concept générique `description`, partagé avec « Papier toilette ». Il reçoit le concept `print`, qui oriente vers le bureau puis la réserve.
     - « Papier toilette » et « papier hygiénique » reçoivent `tissue_box`, qui oriente vers la salle de bain.
7. **Retraits (§5 du mandat)**, après vérification des usages :
   - Groupe « Emplacements suggérés » : `lib/app/tree/tree_suggested_rows.dart` supprimé avec son export, ainsi que `_stockSuggestions`, `onAddInSuggestedPlace` et les lignes ajoutées dans `InventoryTreeScreen`.
   - Seuil et préférence : `SuggestionVisibility`, `keyStockSuggestions`, `autoFoldThreshold` et `setStockSuggestions` retirés.
   - Destinations virtuelles : `HierarchyStepOption.place`, `_buildSuggested`, `SuggestedLocationTag` ; `offerSuggestedPlaces`, `selectedPlace` et `onPlaceSelected` du champ ; `initialSuggestedParent` de la fiche ; `_destinationPlace` de l'acquisition ; `parentSuggestion` et `destinationSuggestion` du moteur et du contrôleur ; `representedPlaces` et son cache ; `InventoryErrorCode.ambiguousSuggestedLocation` et les chaînes associées.
   - Il ne subsiste aucun système concurrent : une recherche sur ces identifiants dans `lib` et `test` ne renvoie plus rien.

## 5. Comportements attendus et réalisés

| Situation | Résultat |
|---|---|
| Inventaire vierge, invite validée avec « Vie personnelle » | 5 emplacements sous la racine Stock, visibles dans l'arbre déjà chargé ; Biens et À acheter vides |
| Invite fermée ou « sans orientation » | Rien n'est créé |
| Inventaire existant | Pas d'invite ; commande dans Paramètres |
| Commande répétée | « Les emplacements de base sont déjà en place. » ; aucun doublon |
| Lieu renommé, déplacé ou supprimé, puis nouvelle commande | Jamais recréé |
| « Frigo » existant sous la racine Stock | Adopté comme Réfrigérateur, non renommé |
| « Frigo » et « Réfrigérateur » sous la racine | Signalés, aucun choix |
| Café créé dans Garde-manger (ou un sous-emplacement) | Garde-manger établi une fois dans Biens, vide |
| Sous-emplacement vide créé dans un lieu de base | Biens inchangé |
| Nom « Café », « Lait », « Shampooing », « Détergent », « Papier imprimante » | Garde-manger, Réfrigérateur, Salle de bain, Buanderie, Bureau présélectionnés |
| Changement manuel puis nouveau nom | Le choix est conservé |
| Nom inconnu ou meilleur lieu ambigu | Aucune présélection ; sélecteur normal |
| Ajout contextuel dans « Salle de bain » d'un « Café » | Reste dans Salle de bain |

## 6. Mécanismes réutilisés, adaptés, créés, retirés

- **Réutilisés :**
  - le catalogue et les familles (REF-17) ;
  - `environment.links` et `EnvironmentLinks` (REF-18) ;
  - la règle de représentation `_representationOf` (lien, sinon homonyme racine unique) ;
  - `_insertMaterializedLocation` (DON-06) ;
  - `_writeMove`, chemin commun des déplacements ;
  - le résolveur de concepts et la table d'affinités ;
  - `InventoryParentField` et ses puces ;
  - le sélecteur `UsageContextSelector` et l'invite de première utilisation ;
  - `showInventoryMessage` ;
  - `refreshChildren` du contrôleur.
- **Adaptés :**
  - `showFirstUseOrientation`, qui renvoie désormais les familles choisies ;
  - `_OrientationSettingsSection`, devenue un widget à état pour porter la commande et l'attente ;
  - `SettingsScreen.onStockStructureChanged` ;
  - `EnvironmentAffinity.suggest`, qui renvoie maintenant des nœuds réels uniquement.
- **Créés :**
  - `EnvironmentConstitution.resolve` et `PlaceResolution`, règle pure de résolution (complément, §13.1) ;
  - `InventoryEngine.constituteStockStructure`, `_establishGoodsContinuity`, `_holdsContent`, `placeOfLinkedNodes` et `pendingGoodsContinuity` ;
  - `StockStructureOutcome` ;
  - `EnvironmentAffinity.preselect` ;
  - `InventoryCreationScreen.assistPosition`.
- **Retirés :** voir §4.7.

## 7. Interdépendances et parcours complémentaires

- **Socle arborescent :** l'arbre Stock ne contient plus de lignes de présentation. `rowCount`, `slotDepths` et les zones chromatiques reviennent à leur forme d'avant REF-18, sans toucher aux modifications parallèles de V4-REF-18-C1 (territoires chromatiques), présentes dans le même fichier. Les quatre espaces partagent à nouveau un arbre strictement réel.
- **Parcours rapides et complets (IDN-04) :** création inline dans l'arbre (inchangée, sans assistance), menu « Ajouter » (présélection), `+` d'un emplacement (parent contextuel conservé), acquisition par balayage ou par la fiche du besoin (présélection). Les emplacements de base acceptent toutes les opérations ordinaires : gestes, renommage, déplacement, suppression, fiche.
- **Biens :** aucune présélection depuis les lieux de base de Stock, qui ne sont pas proposés dans Biens tant qu'ils n'y sont pas établis. Les emplacements réels de Biens restent reconnus par leur nom, même sans orientation.
- **À acheter, Actions :** non concernés.

## 8. Données et compatibilité

- Aucun changement de schéma ni de format de sauvegarde. Les nouveaux emplacements sont des `nodes`, et les liens restent dans `app_preferences` (`environment.links`), exportés et restaurés comme les autres préférences.
- La clé retirée `environment.stock_suggestions` est ignorée si elle figure dans une base ou une sauvegarde antérieure. Un test sauvegarde, restaure et vérifie l'absence d'effet.
- Les lieux virtuels de REF-17/18 n'ayant jamais été persistés, il n'y a rien à migrer. Les emplacements déjà matérialisés par REF-17/18 restent liés : une constitution ultérieure les reconnaît et ne les recrée pas.

## 9. Vérifications et niveau de preuve

- **Qualification technique :**
  - `flutter analyze lib test` : aucune erreur. Il reste un avertissement préexistant hors périmètre (`backup_payload.dart:315`, cast inutile) et des informations préexistantes.
  - `flutter test` complet : **413 réussis, 4 ignorés, 0 échec**. Le décompte baisse par rapport à REF-18 (417) parce que les tests des mécanismes retirés ont été supprimés ou réécrits.
  - Les suites ciblées sont les suivantes.

  | Suite | Tests | Ce qu'elle couvre |
  |---|---|---|
  | `test/core/domain/environment_stock_structure_test.dart` (nouvelle) | 20 | Constitution par famille, familles cumulées, répétition, inventaire existant, homonymes, personnalisation, continuité (création, sous-emplacement, déplacement, acquisition, homonymes Biens, suppression), liens tolérants, sauvegarde |
  | `test/core/environment_catalog_test.dart` (réécrite) | 15 | Structure par famille, exemples du mandat, présélection et abstentions |
  | `test/app/environment_assistance_test.dart` (réécrite) | 12 | Présélection en création et en acquisition, choix explicite, parent contextuel, homonymes, Biens sans orientation, invite de première utilisation, Paramètres |
  | `test/app/environment_preferences_test.dart` (adaptée) | — | Ancienne clé ignorée après restauration |

- **Installation :** version 14212 installée par `adb -s … install -r` sur le moto g24 power, en Wi-Fi.
  - `versionCode` est passé de 14211 à 14212, puis à 14213 après le complément (§13.6).
  - `firstInstallTime` est inchangé (25/11/2026) : les données sont conservées.
  - Le SHA-256 de l'APK installé est identique à celui de l'APK compilé (`c6b5039c…78d1`).
- **Comportement observé sur l'appareil :** démarrage par `ensure` avec Inventory au premier plan, arbre Biens de l'utilisateur affiché, aucune erreur dans le journal. La constitution n'a **pas** été exercée sur l'appareil. L'inventaire de qualification est un inventaire utilisateur existant ; y lancer la commande y ajouterait des emplacements, ce qui serait une modification de données non autorisée. Aucune capture, aucune vidéo.
- **Réception utilisateur :** en attente.

## 10. Limites et réserves

- Le test du rafraîchissement de l'arbre Stock après la constitution initiale passe par l'onglet Stock affiché après l'invite ; il n'isole pas un cache déjà chargé dans tous les cas.
- La continuité « en attente » est signalée dans Paramètres seulement, sans indicateur dans l'arbre (choix sobre, révisable).
- Quand plusieurs emplacements sont posés en même temps par déplacement, la continuité suit le chemin du parent de destination ; un sous-arbre contenant lui-même un lieu de base lié déplacé ailleurs n'est pas réexaminé.
- La couverture sémantique des affinités se limite au dictionnaire d'icônes existant, plus les deux ajouts ci-dessus.

## 11. Identifiants normatifs et actualisations documentaires

- **Référentiel :**
  - `ENV-01` actualisée ; `ENV-02` (structure de base), `ENV-03` (identité et continuité) et `ENV-04` (présélection) réécrites ; `ENV-05` **retirée** ;
  - `DON-06`, `FIC-02`, `SAU-02`, `PAR-01` et `ACH-03` actualisées ;
  - section 21 : **`RET-28`** (lieux virtuels, groupe Stock, préférence et matérialisation), **`RET-29`** (continuité immédiate remplacée par la continuité à l'usage) et **`RET-30`** (propositions seulement à la création) ; note `OUV-01` ;
  - matrice des espaces et annexe A actualisées.
- **`docs/INDEX.md` §6** : entrée « Livré (V4-REF-19) ».
- Les rapports V4-REF-17 et V4-REF-18 ne sont pas réécrits.

## 12. Arbitrages ouverts

Aucun nouveau. `OUV-01` (unicité des noms d'emplacements) reste ouvert ; il n'est pas nécessaire ici.

## 13. Préparation architecturale d'une future gestion multi-environnements

Complément de mandat (« Préparation architecturale d'une future gestion multi-environnements »). Inventory conserve **un seul environnement de gestion**. Aucun gestionnaire de profils, sélecteur d'environnement, séparation des données, migration de schéma ni abstraction sans usage actuel n'est introduit. Ce qui suit est un état des lieux et une orientation ; ce n'est ni une exigence ni une autorisation de développement.

### 13.1 Organisation retenue dans le présent mandat

Les mécanismes de V4-REF-19 sont répartis en trois couches. Seule la dernière dépend des données constituées.

| Couche | Module | Dépend des données de l'utilisateur ? |
|---|---|---|
| **Définition des référentiels** | `core/environment/environment_catalog.dart` : `UsageContext` (familles Maison/Appartement, Travail autonome, Entreprise et Organisation), `CataloguePlace` (identifiant stable, nom, synonymes, familles dont il fait partie de la structure de base), `EnvironmentCatalog.stockBaseFor` et `designatedBy` | Non : du code constant, sans état |
| **Règles de décision** | `environment_constitution.dart` (créé dans ce complément) : `EnvironmentConstitution.resolve`, qui produit `PlaceKept`, `PlaceAdopted`, `PlaceAmbiguous` ou `PlaceToCreate` à partir des liens et des emplacements racine **fournis en paramètre**. `environment_affinity.dart` : concepts → lieux, `suggest` et `preselect` à partir des emplacements réels et des liens **fournis en paramètre**. `environment_links.dart` : valeur immuable et sérialisation tolérante | Non : fonctions pures, testées sans base (`environment_constitution_test`, `environment_catalog_test`) |
| **Application transactionnelle** | `InventoryEngine.constituteStockStructure`, `_establishGoodsContinuity`, `pendingGoodsContinuity` et `placeOfLinkedNodes` : lecture des emplacements racine et des liens, application de la décision dans la transaction de l'opération | Oui : la seule couche liée à la base courante |

**Ce que change le complément.** La règle « lien enregistré → conservé ; sinon homonyme racine unique → adopté ; plusieurs → signalé ; aucun → à créer » était écrite deux fois dans le moteur : dans la constitution, puis dans `_representationOf`, utilisé par la continuité et l'attente. `_representationOf` contenait de plus une branche devenue inatteignable (lien actif), puisque ses appelants n'interviennent qu'en l'absence de lien. Les trois usages appliquent désormais la même règle pure, et `_representationOf` est supprimé. Le comportement est inchangé : les 20 tests moteur de la structure et de la continuité passent sans modification, et 5 tests unitaires de la règle s'y ajoutent.

**Points d'entrée de l'interface.** L'invite de première utilisation, la commande de Paramètres et `InventoryParentField` (présélection) passent par ces couches sans connaître leur stockage. Un futur environnement les réutiliserait tels quels, à condition de leur fournir le moteur de cet environnement.

### 13.2 Fondations réutilisables

1. **Les référentiels sont des modèles, distincts des données.** Le catalogue ne référence aucun nœud. Constituer, c'est appliquer un modèle à un environnement, et ce modèle peut s'appliquer à autant d'environnements que nécessaire.
2. **Identité des lieux par lien et non par nom.** Les liens `{espace : {lieu : nœud}}` forment l'état propre à un environnement ; leur valeur et leur sérialisation sont indépendantes du lieu où elles sont rangées.
3. **Règles pures.** `EnvironmentConstitution`, `EnvironmentAffinity` et `TitleLinguistics` ne lisent rien d'eux-mêmes ; elles reçoivent l'état de l'environnement concerné.
4. **Identifiant d'inventaire sur les données métier.** `nodes`, `purchase_events`, `stock_movements`, `inventory_actions`, `reminders` et `node_documents` portent déjà `inventory_id`, et leurs index commencent par cette colonne. Le moteur filtre ses lectures par cet identifiant (`_requireInventoryId`).
5. **Quatre espaces dans un même environnement.** Biens, Stock, À acheter et Actions restent des projections d'un inventaire, avec un socle arborescent commun. La continuité Stock → Biens reste interne à un environnement.

### 13.3 Dépendances au fonctionnement mono-environnement actuel

| Dépendance | Où | Effet sur une évolution future |
|---|---|---|
| Inventaire **unique** imposé par le schéma | `Inventories.singletonKey` unique (toujours 1) ; `_requireInventoryId` lit l'unique ligne (`getSingleOrNull`) | Un second inventaire est impossible sans changement de schéma |
| Racines permanentes à **identifiants constants** | `PermanentRoots.goodsId`, `stockId` et `toBuyId` (UUID fixes), `SystemLocations.unfiledGoodsId` ; utilisés par le moteur, les contrôleurs, l'interface (`refreshChildren(PermanentRoots.stockId)`), les gestes, la sauvegarde et les tests | Ces identifiants sont des clés primaires de `nodes` : deux environnements ne peuvent pas les partager. C'est la dépendance la plus diffuse |
| Préférences **globales** | `app_preferences` (clé primaire `key` seule) : `environment.contexts`, `environment.links`, apparence, rappels | L'orientation et les liens sont, par nature, propres à un environnement ; l'apparence relève plutôt de l'appareil |
| Sauvegarde **de la base entière** | `backup_*` : instantané complet, restauration par remplacement du fichier SQLite, médias `photos/` et `documents/` en bloc | La sauvegarde ou la restauration d'un seul environnement n'existe pas ; la restauration remplace tout |
| Médias dans des dossiers **communs** | `getApplicationSupportDirectory()/photos` et `/documents` | Aucun cloisonnement par environnement |
| Rappels Android | `ReminderPolicy.notificationIdFor(reminderId)` ; `cancelAll` et `reconcile` après restauration | `cancelAll` couvrirait tous les environnements ; les identifiants de notification devraient rester uniques entre environnements |
| Contexte implicite | `InventoryEngine` se lie à une base et non à un environnement ; `InventoryTreeController`, `EnvironmentPreferences` (`EnvironmentScope`) et `MainNavigationScreen` sont construits une fois pour l'application | Changer d'environnement supposerait de reconstruire cette chaîne |
| Invite de première utilisation | `hasUserContent()` porte sur toute la base | Elle devrait porter sur l'environnement nouvellement créé |

### 13.4 Contraintes et risques d'une future séparation des données

- **Intégrité des données existantes.** L'inventaire actuel, ses liens, ses rappels et ses médias deviendraient le premier environnement, sans transformation silencieuse (`SAU-*`). Toute migration toucherait les racines à identifiants constants.
- **Compatibilité des sauvegardes.** Les sauvegardes existantes (format 2, base entière) devraient continuer à se restaurer, vraisemblablement comme un environnement complet, sans effacer les autres.
- **Fuites entre environnements.** Plusieurs requêtes ne filtrent que par identifiant de nœud ou par racine constante (`_findNode`, `_rootLevelContainments`, `_activeNodeIn`, `pendingGoodsContinuity`, les sélections par `PermanentRoots`), ce qui suffit aujourd'hui parce que l'inventaire est unique. Sans un filtre systématique par environnement, la continuité, la recherche, l'historique ou les rappels pourraient franchir la frontière.
- **Liens d'identité.** Partagés entre environnements, `environment.links` empêcherait la constitution dans le second environnement (lieu « déjà lié ») ou l'associerait à des nœuds étrangers. Ils doivent impérativement être portés par l'environnement.
- **Rappels et notifications.** Les annulations globales et la réconciliation devraient être bornées à un environnement, sans perdre les rappels des autres.
- **Ergonomie.** Changer d'environnement ne doit ni perdre les saisies en cours ni le contexte de navigation (`NAV-02`). Le choix entre plusieurs environnements et un environnement unique cloisonné par espaces reste une décision produit.
- **Arbitrages non tranchés.** La portée d'une préférence (appareil ou environnement), le partage éventuel d'un catalogue personnalisé, et la portée des sauvegardes relèvent du propriétaire.

### 13.5 Adaptations architecturales qui seraient nécessaires ultérieurement

Ces adaptations sont indicatives ; aucune n'est engagée.

1. **Schéma :** lever l'unicité de `Inventories` et y ajouter les attributs d'un environnement (nom, familles). Migration cumulative : l'inventaire existant devient le premier environnement, avec ses identifiants conservés.
2. **Racines :** passer des identifiants constants à des racines **résolues par environnement**, retrouvées par `(inventory_id, space, parent_id IS NULL)` ou déterministes par environnement, en conservant les identifiants actuels pour le premier. Remplacer les usages directs de `PermanentRoots.*Id` par une résolution passant par le moteur de l'environnement.
3. **Moteur :** lier `InventoryEngine` à un identifiant d'environnement (paramètre de construction) et filtrer systématiquement toutes les lectures par celui-ci, y compris les recherches par identifiant.
4. **État d'assistance :** déplacer `environment.contexts` et `environment.links` vers des préférences d'environnement, via un préfixe de clé ou une table dédiée. Les règles pures (`EnvironmentConstitution`, `EnvironmentAffinity`) et le catalogue restent inchangés ; seules la lecture et l'écriture des liens dans le moteur changeraient.
5. **Sauvegarde :** définir l'unité de sauvegarde et de restauration (l'appareil entier ou un environnement), avec la compatibilité des sauvegardes actuelles ; cloisonner les dossiers de médias.
6. **Rappels :** borner `cancelAll` et `reconcile` à l'environnement ; garantir l'unicité des identifiants de notification.
7. **Application :** une portée d'environnement au-dessus de `MainNavigationScreen` (moteur, contrôleurs, préférences), recréée au changement d'environnement ; invite de première utilisation déclenchée à la création d'un environnement.
8. **Référentiels :** les structures de base restent plates (sous la racine Stock). Des modèles hiérarchiques (un lieu et ses sous-lieux) prolongeraient `CataloguePlace` sans changer la règle de résolution, appliquée niveau par niveau.

### 13.6 Vérifications du complément

- **Qualification technique :**
  - `flutter analyze lib test` : sans erreur. L'avertissement préexistant `backup_payload.dart:315` n'est pas lié au mandat.
  - `flutter test` complet : **418 réussis, 4 ignorés, 0 échec**, dont les 5 nouveaux tests `environment_constitution_test`.
- **Installation :** version 14213 installée cumulativement par `install -r`.
  - `versionCode` est passé de 14212 à 14213 ;
  - `firstInstallTime` est inchangé (25/11/2026) ;
  - le SHA-256 de l'APK installé est identique à celui de l'APK compilé (`c996afcb…c481`).
- **Comportement observé sur l'appareil :** démarrage par `ensure`, Inventory au premier plan, aucune erreur dans le journal.
- **Inventaire existant :** l'examen des dépendances (§13.3) repose sur une inspection du code et du schéma ; il n'est pas exhaustif.

## 14. Verdict

**Objectif satisfait au niveau de la qualification technique**, avec installation cumulative vérifiée (14213). La préparation multi-environnements (§13) est documentée, et la règle de constitution, rendue indépendante des données, est réutilisable ; aucune évolution multi-environnements n'est engagée. Le comportement sur l'appareil se limite au démarrage. La constitution, la présélection et la continuité restent à observer physiquement et à recevoir par le propriétaire, sur un inventaire où il autorise la constitution.
