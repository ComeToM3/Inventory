# V4-REF-18 — Arborescence Stock assistée (rapport consolidé)

**Mandat :** « Inventory V4.1 — Recherche et développement de l'arborescence Stock assistée » (identifiant de traçabilité attribué : V4-REF-18). Cycle Inventory 4.1.
**Rapport intermédiaire :** [conception](v4-ref-18-recherche-conception-stock-assiste.md) (approches, décisions D18-1 à D18-6).
**Date :** 18 décembre 2026. **Version installée :** `versionCode 14211`. **Aucun commit ni push.**

## 1. Besoin et état antérieur

V4-REF-17 offrait les lieux du catalogue (ENV-02) seulement comme destinations dans les fiches et l'acquisition. L'arborescence Stock restait vide tant que l'utilisateur n'y créait rien, et un lieu suggéré disparaissait dès qu'un emplacement **de n'importe quelle profondeur** portait son nom. « Maison › Cuisine » masquait donc la Cuisine suggérée sous la racine et était réutilisée à sa place. Le mandat demande de :

- présenter les lieux directement dans Stock ;
- consolider la matérialisation ;
- résoudre les lieux par identité et contexte plutôt que par nom seul ;
- laisser les emplacements réels prédominer sans perdre l'accès aux suggestions.

## 2. Approches et décisions

Le rapport intermédiaire compare trois approches :

- **A**, des nœuds factices dans le contrôleur (écartée : états concurrents, risque d'écriture, gestes à neutraliser un par un) ;
- **B**, une section séparée sous l'arbre (écartée : second arbre, rupture de la grammaire) ;
- **C**, des lignes de présentation ajoutées à la projection rendue de l'arbre Stock (**retenue**).

Décisions retenues :

- **D18-1 et D18-2 :** groupe hors nœud dans l'arbre Stock seulement, dans le territoire de la racine. Les lignes n'ont ni compteur, ni pastille, ni balayage, ni glisser-déposer, ni valorisation ; `+` et le toucher ouvrent la création existante.
- **D18-3 et D18-4 :** représentation par lien d'identité écrit dans la transaction de matérialisation, sinon par nom au niveau de la racine. Une règle unique sert le moteur, le sélecteur, l'arbre et l'assistance.
- **D18-5 :** visibilité automatique, puis explicite et mémorisée.
- **D18-6 :** `OUV-01` reste ouvert. La résolution ne dépend plus de l'unicité des noms d'emplacements ; `LIN-02` et les données existantes sont inchangés.

Décisions intermédiaires prises en cours de réalisation :

- **Masquage individuel d'un lieu : non réalisé.** Le repli du groupe suffit à limiter l'encombrement, et le lieu reste offert dans les fiches. Un masquage par lieu ajouterait un état et un geste sans besoin démontré.
- **Déduplication de l'assistance conservée.** Dans les trois propositions sous le sélecteur, un emplacement réel correspondant, même dans une autre branche, passe avant le lieu suggéré de même nature. C'est un classement, pas une représentation : le lieu suggéré reste offert dans le sélecteur et dans l'arbre.
- **Seuil de repli automatique : 3 enfants réels** sous la racine Stock, hors emplacements système.

## 3. Réalisations

| Domaine | Mécanisme | Nature |
|---|---|---|
| Identité | `EnvironmentLinks` (`lib/core/environment/environment_links.dart`) : JSON tolérant {espace : {lieu : nœud}} dans `app_preferences` (`environment.links`) | Créé |
| Moteur | `_materializeSuggestedLocation` réécrit : le représentant ou une création, puis le lien, puis la continuité Biens selon la même règle. Ajouts : `_representationOf`, `_rootLevelContainments` (une requête par lecture) et `representedPlaces(space)` public. Suppression de la correspondance à toute profondeur | Adapté |
| Contrôleur | `representedPlaces` mis en cache et rafraîchi à chaque rechargement des enfants de la racine Stock (création, renommage, déplacement, suppression, restauration). `loadRepresentedPlaces()` sert aux fiches | Étendu |
| Arbre | `TreeSuggestedRows.group/place` (`lib/app/tree/tree_suggested_rows.dart`) reprend la géométrie de `TreePathRow` : `TreeUnconsultedIndicator` réservé, `TreeHierarchyGutter`, colonne d'action, `TreeTrailingButton` et `TreeStrokePlusIcon`. Dans `InventoryTreeScreen`, `_stockSuggestions` ajoute les profondeurs à `slotDepths`, ce qui garde des guides continus, et les entrées `zoneNode: null` à `TreeZoneLayout`, même procédé que les feuilles Actions | Créé, sur le socle commun |
| Navigation | `onAddInSuggestedPlace` (Stock seulement) appelle `_startCreation(initialSuggestedParent)` : sélecteur de type existant, puis `InventoryCreationScreen(initialSuggestedParent)` de REF-17 | Étendu |
| Préférences | `SuggestionVisibility` (auto, shown, hidden) sous `environment.stock_suggestions`. `setContexts` repasse à `shown` quand une famille est ajoutée | Étendu |
| Sélecteur et assistance | `InventoryParentField` masque selon la représentation et non plus selon les noms des candidats. Un lieu choisi puis matérialisé suit son représentant. `EnvironmentAffinity.suggest(placeOfNode:)` : un nœud lié compte pour son lieu même renommé. Les puces homonymes sont libellées par leur chemin | Adapté |
| Libellés | `suggestedLocationsGroup`, `suggestedLocationsGroupSemantics`, `createInSuggestedLocation` | Créés |

Les composants REF-17 sont réutilisés sans duplication : catalogue, `SuggestedLocationTag`, fiche de création avec position suggérée, contrôleur `createNodeAt`, matérialisation transactionnelle. Aucun nouveau geste, écran, dialogue ni moteur arborescent n'a été ajouté.

## 4. Règles de comportement

- **Présentation :** le groupe apparaît sous la racine Stock dépliée, après ses descendants réels. L'en-tête « Emplacements suggérés (N) » replie ou déplie le groupe. Les lieux sont décrits à la profondeur 2. Le groupe est absent sans orientation, quand tout est représenté, ou dans un autre espace.
- **Création :** un toucher ou `+` ouvre le choix du type (emplacement ou produit), puis la fiche positionnée dans le lieu. La validation matérialise le lieu dans la même transaction que l'objet, le lie et établit la continuité Biens. L'abandon ne crée rien.
- **Après matérialisation :** la racine est rechargée, la représentation recalculée, et le lieu quitte le groupe. Il ne redevient jamais virtuel. Si son contenu est épuisé, il demeure.
- **Représentation :** l'emplacement lié, s'il est actif dans l'espace, compte en priorité ; à défaut, l'unique homonyme non lié directement sous la racine.
  - Un homonyme d'une autre branche est un emplacement distinct.
  - Plusieurs homonymes à la racine rendent le lieu représenté sans représentant : il n'est plus offert, et la matérialisation est refusée explicitement.
  - Un lieu lié supprimé redevient suggéré.
- **Encombrement :** en mode automatique, le groupe est déplié sous 3 enfants réels et replié au-delà. Le choix explicite est mémorisé. L'ajout d'une famille réaffiche le groupe. Aucun emplacement réel n'est jamais créé, déplacé, renommé ni supprimé automatiquement.

## 5. Acquis préservés et interdépendances

- **Biens, À acheter et Actions :** rendu inchangé. Le rappel `onAddInSuggestedPlace` n'est passé qu'à Stock et l'écran vérifie aussi l'espace.
- **Socle arborescent (ARB et TAC) :** compactage des chemins, ligne de création rapide, ancrage vertical, zones chromatiques, glisser-déposer et balayages sont intacts. Les lignes suggérées ne sont pas des cibles ; le champ rapide reste parmi les lignes réelles.
- **Compteurs :** le compteur direct de la racine ne compte que les nœuds.
- **REF-17 :**
  - fiches, acquisition et première utilisation sont inchangées ;
  - les tests REF-17 passent ;
  - le test d'homonyme REF-17 est remplacé par deux cas REF-18 (homonyme de branche ignoré, ambiguïté à la racine refusée). Ce changement est autorisé par le §4 du mandat et tracé en `RET-26`.
- **Sauvegarde :** pas de nouvelle table, de schéma (25) ni de format. Les deux clés transitent par l'export générique d'`app_preferences`.

## 6. Vérifications et niveau de preuve

| Vérification | Niveau |
|---|---|
| `flutter analyze` : aucun problème dans `lib/` ni `test/`. Restent un avertissement préexistant dans `backup_payload.dart` et des erreurs dans des artefacts non modifiés (`build/ref11`, `integration_test`, `tool`) | Qualification technique |
| `environment_representation_test` (9) : homonyme de branche, renommage, déplacement, épuisement, suppression, ambiguïté, continuité Biens (renommage, homonyme de branche), liens malformés, aller-retour sauvegarde et restauration des liens | Qualification technique |
| `environment_materialization_test` (14, dont les 2 cas REF-18) | Qualification technique |
| `stock_suggested_tree_test` (11) : groupe visible et sans nœud ni compteur ; absent sans orientation et en Biens et À acheter ; toucher et `+` sans création ; matérialisé sans doublon ; homonyme de branche ; repli automatique, dépliage et repli persistés ; changement d'orientation ; création depuis un lieu suggéré abandonnée puis validée, avec continuité Biens | Qualification technique |
| `environment_preferences_test` : visibilité conservée après sauvegarde et restauration. `harmony_foregrounds_test` : texte atténué ≥ 4,5:1 sur les surfaces d'arbre des 21 harmonies | Qualification technique |
| Suite complète : **417 réussis, 4 ignorés, 0 échec** (395 auparavant) | Qualification technique |
| Chaîne du `+` suggéré jusqu'à `_startCreation`, la fiche, `createNodeAt`, la transaction, puis le rafraîchissement : lue dans le code, et testée hors `MainNavigationScreen` (le maillon de navigation est un relais direct) | Fonctionnalité intégrée |
| `flutter build apk --debug --build-number=14211`, puis `adb -s <Motorola> install -r` : versionCode 14210 → 14211, `firstInstallTime` inchangé (2026-11-25), SHA-256 identique entre l'APK et `base.apk` | Installation réalisée |
| Sur l'appareil, Inventory amené au premier plan avec `ensure`, puis un toucher sur l'onglet Stock (premier plan vérifié avant et après) : Biens affiche ses données et aucun groupe ; Stock est vide et n'affiche aucun groupe | Comportement observé (cas « sans orientation » probable) |

**Non vérifié sur l'appareil :**

- le cas « avec orientation » ;
- la création depuis l'arbre ;
- le repli ;
- la sauvegarde et la restauration ;
- la lisibilité réelle selon les harmonies.

L'inventaire de l'appareil existait déjà, donc l'orientation n'a jamais été demandée. La définir dans Paramètres aurait modifié une préférence de l'utilisateur ; je ne l'ai pas fait.

## 7. Limites et réserves

- **Rechargement :** la représentation est recalculée au rechargement des enfants de la racine Stock. Un renommage profond, sans effet sur la racine, ne la change pas, et c'est voulu : seuls les liens et la racine comptent.
- **Ambiguïté en Biens :** si Biens compte plusieurs homonymes non liés à sa racine, la continuité Biens d'un lieu matérialisé en Stock n'est pas établie. C'est un choix de prudence ; rien n'est associé arbitrairement.
- **Lisibilité :** elle est vérifiée par seuil de contraste et non observée.
- **Emplacement du groupe :** le groupe est placé après tous les descendants réels. Dans un très grand Stock déplié, il est en fin de liste. Le repli automatique et les fiches couvrent ce cas.

## 8. Identifiants normatifs et actualisations documentaires

- Référentiel fonctionnel : nouvelle entrée **ENV-05** ; **ENV-02**, **ENV-03**, **ENV-04**, **FIC-02** et **SAU-02** actualisées ; **RET-26** (correspondance par nom à toute profondeur, remplacée) ; note **OUV-01** ; ligne de la matrice d'applicabilité ; deux lignes en annexe A.
- `docs/INDEX.md` §6 : « Livré (V4-REF-18) ».
- Aucune modification du référentiel d'ingénierie ni des rapports historiques.

## 9. Arbitrages ouverts

- **OUV-01** (unicité des noms d'emplacements) : non tranché, et plus nécessaire à l'assistance.
- **À décider par le propriétaire, si souhaité :** le seuil de repli (3) et l'absence de masquage individuel. Ce sont des choix d'ingénierie documentés, et non des décisions produit approuvées.

## 10. Verdict

- **Objectif du mandat :** satisfait au niveau de la qualification technique et de l'installation.
- **Chaînes examinées :** du geste à la persistance et à la restauration.
- **Installation :** version 14211 installée de façon cumulative, données conservées.
- **Qualification fonctionnelle sur appareil :** incomplète (cas avec orientation non observé).
- **Réception par l'utilisateur :** en attente.
