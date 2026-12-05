# V3-06-AUD-02 — Audit de convergence fonctionnelle et ergonomique des trois espaces

**Date :** 30 novembre 2026  
**Nature :** audit analytique. Aucune modification applicative.  
**Verdict :** NON VALIDÉ pour le parcours d’acquisition. Le reste de la grammaire d’arbre est largement partagé. Les extensions de geste restent des arbitrages.

## 1. Résumé exécutif

Les trois espaces s’appuient sur les mêmes écrans (`InventoryTreeScreen`, `InventoryCreationScreen`, `InventoryParentField`). Les améliorations d’arbre de V3-06 (ramifications, couleurs de type, centrage, création rapide, informations secondaires, fermeture automatique) sont dans ce composant unique. Elles sont donc présentes dans Stock et À acheter, avec les écarts métier déjà décidés (niveaux, prix cible, objectifs, médias).

Deux écarts ne sont pas justifiés par le métier :

1. **Acquisition bloquée.** La fiche affiche une position (roulette), mais cette position n’est pas enregistrée tant que l’utilisateur ne fait pas défiler la roulette. « Acheté » répond « Choisissez une position. » alors que « Maison » ou « Inventaire » est déjà affiché. Avec une seule destination admissible, le défilement est impossible : l’achat légitime ne peut pas aboutir.
2. **Prix cible trop petit.** Le contour mesuré fait environ 24 dp, contre 48 dp pour le nom, la position et les boutons carrés. La même hauteur réduite touche la quantité de référence Stock et le prix payé de l’acquisition. La cause est `isDense` sur un `TextField` sans icône : le décorateur ne reprend plus le minimum de 48 dp.

Le balayage n’existe que pour les biens et biens-contenants de Biens. Un emplacement, vide ou non, ne révèle aucune action. Le renommage rapide n’existe pas dans l’arbre. Les deux sont des manques réels, pas des régressions d’un geste déjà livré. Les supprimer ou les renommer reste possible par la fiche, après un appui moyen puis le crayon.

## 2. Version et environnement examinés

| Élément | Valeur observée |
|---|---|
| Code | `pubspec.yaml` → `2.0.0+4073` |
| AVD | `Inventory_Moto_G24_API34` |
| ADB | `emulator-5554` |
| Image | `android-34` / `google_apis_playstore` / `x86_64` |
| Avant installation | `versionCode` 4057 (`2.0.0`), trop ancien |
| Après installation | `versionName` 2.0.0, `versionCode` **8073** |
| APK | `build/app/outputs/flutter-apk/app-x86_64-debug.apk` |
| Commande | `adb -s emulator-5554 install -r` (pas `flutter install`) |

Le décalage 4073 → 8073 est l’offset ABI x86_64 de Flutter (+4000). Aucun fichier applicatif n’a été modifié pour produire cet APK.

Le Motorola physique était visible en ADB. Il n’a pas été utilisé.

Les gestes ont été injectés par ADB. Ce n’est pas une réception tactile physique.

Les données de l’émulateur ont servi aux scénarios. Aucune acquisition n’a été enregistrée : les validations se sont arrêtées sur l’erreur de position.

## 3. Matrice comparative

Légende : **CE** convergence existante · **DJ** divergence justifiée · **DH** divergence historique · **RF** régression · **FM** manque pertinent · **ENA** extension non approuvée.

| Fonction | Biens | Stock | À acheter | Classe |
|---|---|---|---|---|
| Écran et contrôleur d’arbre | `InventoryTreeScreen` / `InventoryTreeController` | identiques | identiques | CE |
| Rendu initial (attente de l’expansion des emplacements) | oui | oui | oui | CE |
| Centrage adaptatif | oui, vu racine seule | oui, arbre court centré | oui | CE |
| Ramifications, indentation 22, icône 22 | oui | oui | oui | CE |
| Couleurs de type | emplacement pétrole, contenant `#2B6CB0`, bien `#5C6564` | mêmes | mêmes | CE |
| Hauteur de ligne (titre 15, sous-titre 12,5) | oui | oui | oui | CE |
| Total financier sous un contenant | oui | vide (pas de valorisation) | vide (le prix cible n’entre pas dans ce total) | DJ |
| Colonne de droite | prix ou cœur | niveau 1 / ½ / ¼ / 0 | prix cible s’il existe | DJ |
| Quantité `× N` sur la ligne | si > 1 | non (le niveau occupe la colonne) | si > 1 | DJ |
| Infos secondaires (appui ≥ 350 ms) | oui | oui | oui | CE |
| Contenu de cette sous-ligne | photo, documents, objectif, crayon | crayon seul | crayon seul | DJ |
| Fermeture auto des infos | un seul ouvert ; fermeture hors de la sous-ligne | même code | même code | CE |
| Création rapide (triple appui, frère du même type) | oui, hors racine ; pas de bien simple frère sous Inventaire | oui, hors racine | oui, hors racine | CE |
| Roulette financière dans la création rapide | biens et contenants | non | non | DJ |
| `+` contextuel | enfant ; sous Inventaire : emplacement ou contenant seulement | emplacement ou produit | emplacement ou article | DJ sur les types |
| Appui prolongé / déplacement | oui, racine exclue | oui, racine exclue | oui, racine exclue | CE |
| Réordonnancement | oui | oui | oui | CE |
| Balayage gauche → droite | Retirer + Supprimer, biens et contenants | aucun | aucun | DH pour le renommage et les emplacements ; DJ pour les objectifs |
| Balayage droite → gauche | Vendre, Donner, Réparer, Aucun | aucun | aucun | DJ |
| Stabilité du titre pendant le balayage | la ligne ne se translate pas ; la bande recouvre le début ou la fin du titre | — | — | CE du mécanisme ; gêne visuelle observée |
| Notifications | SnackBar flottant ; pas de succès pour une création ou un déplacement ordinaires | même canal | même canal | CE |
| Orthographe d’affichage | `inventoryDisplayName` | idem | idem | CE |
| Saisie | nom brut conservé | idem | idem | CE |
| Racine permanente | visible, non supprimable, non déplaçable, renommable par la fiche | idem | idem | CE |
| Bien simple directement sous Inventaire | interdit pour les nouvelles écritures ; les fiches déjà là restent lisibles (`Obj-Aucun`, etc.) | non concerné | non concerné | DJ |

## 4. Actions réelles par type

Le balayage n’est branché que si `space == goods` et `node.type.isItem`. Un bien-contenant est un item. Un emplacement ne l’est pas.

| Type | Appui court | Appui moyen | Appui long | Gauche → droite | Droite → gauche | Fiche |
|---|---|---|---|---|---|---|
| Racine | ouvre / ferme | sous-ligne + crayon | interdit | rien | rien | nom modifiable ; pas de suppression ni de déplacement |
| Emplacement | ouvre / ferme | sous-ligne + crayon | déplace / réordonne | rien | rien | renommer, déplacer, supprimer si vide |
| Bien simple Biens | rien (pas d’enfants) | sous-ligne + crayon | déplace | Retirer, Supprimer | 4 objectifs | fiche complète |
| Bien-contenant | ouvre / ferme | sous-ligne + crayon | déplace | Retirer, Supprimer | 4 objectifs | fiche complète |
| Produit Stock | rien | crayon | déplace | rien | rien | nom, position, niveau, quantité de référence, supprimer |
| Besoin | rien | crayon | déplace | rien | rien | nom, position, quantité, prix cible, Acheté, Abandonner, Supprimer |

Le clic sur un bouton révélé est obligatoire. Le balayage seul ne retire pas, ne supprime pas et ne change pas l’objectif.

Retirer passe par le motif puis la confirmation existants. Supprimer passe par `deleteNodePermanently`. Un contenant non vide et la racine sont refusés par le moteur.

## 5. Renommage rapide

**Fait.** Le champ de création rapide (`_QuickAddRow`) ne crée qu’un frère. Il est vide à l’ouverture. Il n’édite pas un nœud existant.

**Fait.** Le renommage actuel passe par la fiche : `updateAndOptionallyMove`, `updateStockProduct` ou `updateToBuyNeed`. L’identifiant est conservé. Ce n’est pas une suppression suivie d’une création.

**Fait.** L’affichage corrigé (`TitleOrthography` / `inventoryDisplayName`) n’est pas le texte stocké. Les champs de fiche sont préremplis avec `node.name`.

**Conclusion.** Réutiliser le champ rapide est possible sans nouveau système de saisie :

- le préremplir avec le nom brut, pas avec le nom affiché ;
- à la validation, appeler la mise à jour déjà utilisée par la fiche ;
- ne pas changer l’identifiant, le parent, l’ordre, les descendants, les propriétés ni l’historique ;
- laisser la correction orthographique sur les autres lignes ;
- exclure la racine de ce geste (elle n’a déjà pas de création rapide).

Le renommage manuel de la racine par la fiche est voulu (UX-ARB-01 : une racine existante n’est pas renommée automatiquement, le renommage manuel reste possible). Il ne faut pas l’interdire pour « protéger » la racine. Il ne faut pas non plus l’offrir dans un balayage de la racine.

**Classe :** FM pour les éléments autres que la racine. Pas une régression : ce geste n’a pas été livré.

## 6. Suppression des emplacements vides

**Fait utilisateur, confirmé.** Un balayage sur Garage ne révèle rien. Le même geste sur « Caisse A Outil » et sur « Corde 5mm » révèle Retirer et Supprimer.

**Fait moteur.** `deleteNodePermanently` refuse la racine et tout nœud qui a des enfants. Un emplacement vide peut déjà être supprimé depuis la fiche. Un emplacement non vide ne le peut pas. Un bien-contenant vide peut l’être depuis le balayage. Un bien-contenant non vide ne le peut pas. Retirer un bien exige un item sans enfant.

**Conséquence.** L’impossibilité de supprimer un emplacement vide par balayage vient du filtre `isItem`, pas d’une protection métier. Étendre Supprimer aux emplacements vides réutilise le dialogue et le moteur actuels. Il ne faut pas assouplir le refus des nœuds non vides ni celui de la racine.

L’émulateur n’avait pas d’emplacement à 0 enfant. Le geste a été vérifié sur Garage, qui suit le même code que tout emplacement.

**Classe :** FM.

## 7. Roulette de valorisation dans l’arbre

**Fait.** `InventoryCompactRoulette` sert déjà à la création rapide des biens (34 × 17 dp, pas de chrome, pas de 5 $ au-delà des constantes existantes) et aux fiches (48 dp). Elle n’édite pas un bien déjà créé.

**Proposition, sans implémentation.** Le seul emplacement qui ne vole pas les deux bandes de balayage est la colonne où le prix ou le cœur est déjà affiché. Un appui sur un montant financier ouvrirait la roulette compacte déjà utilisée à la création rapide, puis enregistrerait par la mise à jour existante.

Conflits :

- cette colonne est dans la ligne qui capte le balayage et l’appui long ;
- un cœur sentimental n’est pas une roulette financière : ne pas inventer une seconde roulette ;
- Stock utilise déjà cette colonne pour cycler le niveau ;
- À acheter y affiche un prix cible textuel. V3-05 a laissé ce choix (texte précis, pas une roulette). Ne pas le changer pour harmoniser.

**Classe :** ENA tant qu’un arbitrage n’a pas retenu cet appui. Ce n’est pas un défaut actuel.

## 8. Balayages proposés pour Stock

Intentions utiles déjà couvertes ailleurs :

| Intention | Accès actuel | Balayage supplémentaire |
|---|---|---|
| Changer le niveau | un appui sur 1 / ½ / ¼ / 0 | non : déjà plus court qu’un balayage |
| Déplacer, réordonner | appui long | non |
| Infos / fiche | appui moyen puis crayon | le crayon reste le bon accès à la fiche |
| Renommer | fiche | oui, même champ que Biens, si le renommage rapide est retenu |
| Supprimer une erreur | fiche, si aucun enfant | oui, même dialogue, mêmes refus |
| Valorisation, Vendre, Donner, Réparer | absents | ne pas les ajouter |

Un balayage droite → gauche n’a pas d’action Stock qui soit à la fois fréquente et absente de la ligne. Le laisser vide évite une bande décorative.

**Classe :** FM seulement pour renommer et supprimer, et seulement si le même geste est retenu pour Biens. Le reste est DJ ou ENA.

## 9. Balayages proposés pour À acheter

| Intention | Geste proposé | Garde-fou |
|---|---|---|
| Renommer | gauche → droite, champ prérempli | mise à jour en place |
| Supprimer une erreur | gauche → droite, bouton puis dialogue actuel | distinct de l’abandon |
| Abandonner | droite → gauche, bouton qui ouvre la confirmation existante | le balayage seul n’abandonne pas |
| Acquérir | droite → gauche, bouton qui **ouvre** `PurchaseAcquireScreen` | le balayage seul n’achète pas |
| Quantité, prix cible | aucun | déjà sur la fiche ; un geste de plus serait plus risqué que plus court |
| Valorisation patrimoniale, objectifs Biens | aucun | hors responsabilité |

Abandonner retire le besoin du parcours d’achat en conservant la trace prévue. Supprimer efface une fiche créée par erreur, sans historique d’achat. Les deux libellés doivent rester visibles ensemble, jamais fusionnés.

**Classe :** FM conditionnel pour renommer, supprimer, et pour un bouton qui ouvre l’acquisition ou l’abandon. ENA pour quantité et prix dans la bande.

## 10. Diagnostic du parcours d’acquisition

### Ce qui a été reproduit

Fiche « Confirmer l’achat » de « Piles AA », sans toucher la roulette :

1. Destination Biens. La position affiche **Maison**, avec Bureau en aperçu. « Acheté » affiche **« Choisissez une position. »**
2. Après un défilement, la position devient **Garage** et le message disparaît. L’achat n’a pas été validé.
3. Destination Stock, mode « Créer un nouveau produit ». La position affiche **Inventaire**, avec Cuisine en aperçu. « Acheté » affiche encore **« Choisissez une position. »**

### Cause

Deux mécanismes se cumulent. Aucun des deux n’a été déduit d’un rapport antérieur seul.

1. `InventoryCompactRoulette` n’appelle `onSelectedIndexChanged` qu’au changement d’index. L’index initial ne notifie pas le parent.
2. `PurchaseAcquireScreen` laisse `_destinationParent` à `null`. `_ParentRoulette`, quand rien n’est sélectionné, **dessine** le premier candidat (`_indexOf` retourne 0) sans appeler `onChanged`.
3. `_validate` exige un parent pour Biens et pour un nouveau produit Stock. Le libellé affiché n’est donc pas la valeur retenue.

La fiche de création n’a pas ce symptôme : le `+` transmet `initialParent`, donc `_parent` est déjà un nœud. Sur « Nouveau bien » ouvert depuis Bureau, la roulette affiche Bureau parce que ce parent a été passé, pas parce que la roulette s’auto-valide.

### Lien avec V3-06-E

V3-06-E interdit un bien simple sous la racine Inventaire. `listContainmentCandidates(forChildType: item)` omet cette racine, et `acquireNeed` la refuse encore. Ce filtre est correct. Il n’enlève pas la roulette.

Il change ce que la roulette montre : le premier emplacement admissible (Maison) à la place d’Inventaire. Comme cette valeur n’est pas commitée, l’utilisateur voit une destination légitime et ne peut pas terminer. Avant V3-06-E, Inventaire aurait été affiché de la même façon non commitée, alors qu’il était encore une destination acceptée par le moteur. Le défaut de commit est antérieur. V3-06-E le rend bloquant pour toute destination qui n’est pas défilée, y compris la seule destination restante.

`showQuickAdd` est `false` sur cette fiche. S’il n’existe aucun emplacement ni bien-contenant admissible, la roulette est vide et désactivée (`enabled && options.isNotEmpty`), et le même message s’affiche. Ce cas n’était pas dans les données de l’émulateur. Il est établi par le code. Il ne faut pas le résoudre en réautorisant Inventaire pour un bien simple.

### Parcours

| Parcours | Constat |
|---|---|
| 1. Vers Biens, emplacement existant | Contrôle visible. Valeur non retenue sans défilement. **Bloquant.** |
| 2. Vers un bien-contenant | Même roulette (Caisse A Outil apparaît après défilement). Même défaut de commit. **Bloquant** tant que l’index n’a pas bougé. |
| 3. Aucune destination admissible | Roulette inactive, pas de création d’emplacement. **Bloquant**, non reproduit sur ce jeu de données. |
| 4. Vers Stock, nouveau produit | Inventaire est affiché et licite, mais non retenu. **Bloquant.** |
| 5. Changement Biens / Stock | Le parent est remis à `null`. Le symptôme recommence. |
| 6. Lier un produit Stock existant | Autre contrôle (liste de produits). Non bloqué par la roulette. Non exécuté jusqu’au bout. |
| 7. Validation | Atteinte. Refusée avec un message vrai par rapport à la valeur, faux par rapport à l’affichage. |
| 8 à 10. Nom, quantité, besoin d’origine, historique | Non atteints, parce que la validation s’arrête avant `acquireNeed`. Le moteur, lui, copie le nom du besoin et la quantité demandée. Ce n’est pas une preuve d’exécution. |

**Classe :** RF. Priorité bloquante.

Correction minimale : après chargement, si un candidat est affiché et qu’aucun parent n’est retenu, retenir ce candidat. Ne pas réintroduire Inventaire comme parent d’un bien simple. S’il n’y a aucun candidat, le dire explicitement (emplacement ou contenant requis), sans bouton mort.

## 11. Comparaison dimensionnelle des fiches

Référence UX-CONV-02 : hauteur de contrôle 48 dp, titres externes, écart titre-contrôle 6 dp, rayon 12, boutons carrés de 48.

Mesures sur capture 720 px de large (81 px ≈ 48 dp) :

| Contrôle | Hauteur du contour |
|---|---|
| Nom (Biens, Stock, À acheter) | ~81 px |
| Roulette de position | ~82 px |
| Boutons carrés de quantité | ~84 px (sémantique) |
| Prix cible, création et modification | **40 px** |
| Quantité de référence Stock | **40 px** |
| Prix payé, acquisition | **40 px** |

Le prix cible est en pleine largeur. Ce n’est pas une contrainte de largeur. Le champ monétaire n’a pas une règle de saisie différente de ce qui a été validé : clavier décimal, `parseCadCents` à l’enregistrement.

**Cause.** `InputDecorator` de Flutter, si `isDense` est vrai, ne prend plus `kMinInteractiveDimension` (48 dp) comme minimum. Il se cale sur la hauteur du texte. Le `SizedBox` de 48 dp fixe le maximum, pas le contour. Le nom atteint 48 dp parce que son bouton d’icône impose `minHeight: 48`. La roulette et les boutons carrés fixent 48 dp eux-mêmes.

Les trois champs courts partagent la même décoration (`isDense: true`, padding horizontal seul) dans `InventoryCreationScreen` et `PurchaseAcquireScreen`.

**Classe :** DH. Priorité utile, pas bloquante. Correction minimale : retirer `isDense` sur ces trois champs, sans changer le parseur ni la largeur. Ne pas élargir un stepper pour qu’il « fasse » la même largeur qu’un champ texte.

Observation annexe, hors du prix : sur la fiche de modification d’un besoin, « Abandonner » se coupe sur deux lignes dans la barre d’actions. DH visuelle secondaire.

## 12. Composants partagés et divergences historiques

Partagés et réellement appelés par les trois espaces :

- `InventoryTreeScreen`, `InventoryTreeController`, `InventoryCreationScreen`
- `InventoryParentField`, `InventoryCompactRoulette`
- `InventoryInlineSheet`, `InventoryNodeLeading`
- `InventoryQuantityStepper`, `InventoryActionBar`, `InventoryThumbBody`
- `inventoryDisplayName` / `TitleOrthography`
- thème et `valuationControlHeight`

Il n’y a pas une seconde arborescence. `_GoodsSwipeRow` est le seul balayage de ligne. Il n’est simplement pas instancié hors des items Biens. Ce n’est pas un `Dismissible` parallèle.

Les divergences qui restent viennent :

- de conditions `space == goods` (objectifs, médias, roulette financière, interdiction du bien simple sous Inventaire) ;
- de `isDense` hérité sur les champs texte sans icône ;
- du fait que la roulette ne notifie pas sa valeur initiale, visible surtout sur l’acquisition parce que cet écran part de `null`.

V3-05-A-C2 avait déjà convergé la création rapide, l’orthographe des chemins, le parseur de prix et l’enregistrement du niveau Stock. Ces points sont toujours vrais dans le code 4073. Le rapport 4058 ne suffit pas à les déclarer présents : ils ont été relus dans le code et, pour l’arbre, revus à l’écran.

## 13. Classification

| Id | Constat | Classe | Niveau |
|---|---|---|---|
| A1 | Arbre, gestes de base, couleurs, centrage, création rapide, orthographe | CE | — |
| A2 | Objectifs, médias, niveaux, prix cible, racine Biens sans bien simple | DJ | — |
| B1 | Pas de renommage dans l’arbre | FM | utile |
| B2 | Emplacement vide non supprimable par balayage | FM | utile |
| B3 | Roulette financière d’édition dans la colonne de prix | ENA | facultatif |
| C1 | Balayage Stock limité au renommage et à la suppression | FM conditionnel | utile si B1/B2 sont retenus |
| C2 | Niveau Stock déjà sur la ligne | DJ | ne pas dupliquer |
| D1 | Balayage À acheter : renommer, supprimer, ouvrir abandon, ouvrir acquisition | FM conditionnel | utile si le geste Biens est retenu |
| D2 | Quantité ou prix cible dans la bande | ENA | facultatif |
| E1 | Position d’acquisition affichée mais non retenue | RF | **bloquant** |
| E2 | Aucune destination admissible : contrôle inerte, message identique | RF | **bloquant** si ce cas se présente |
| F1 | Prix cible, quantité de référence et prix payé à ~24 dp | DH | utile |
| F2 | « Abandonner » coupé dans la barre | DH | facultatif |

## 14. Captures

Dossier : `docs/rapport-v3/_v3-06-aud-02/`.

| Fichier | Contenu |
|---|---|
| `01-lancement.png` | Arbre Biens |
| `02-biens-info-bien.png` | Sous-ligne et crayon sur un bien |
| `04-biens-swipe-objectifs.png` | Droite → gauche : Vendre, Donner, Réparer, Aucun |
| `05-biens-swipe-retrait.png` | Gauche → droite sur un contenant : Retirer, Supprimer |
| `06-biens-swipe-emplacement.png` | Balayage sur Garage : aucune bande |
| `07-biens-centrage-racine-seule.png` | Centrage, racine seule |
| `08-stock-arbre.png` | Arbre Stock et niveaux |
| `09-stock-info.png` | Crayon Stock, sans médias |
| `10-stock-swipe.png` | Balayage Stock : pas d’actions |
| `11-stock-types.png` | Emplacement / Produit |
| `12-stock-creation.png` | Fiche produit |
| `13-acheter-arbre.png` | Arbre À acheter, prix cible 12 $ |
| `14-acheter-creation.png` | Fiche besoin, prix cible court |
| `15-acheter-info.png` | Crayon sur un besoin |
| `16-acheter-modification.png` | Fiche de modification, prix cible court |
| `17-acquisition.png` | Destination Biens, Maison affichée |
| `18-acquisition-validation.png` | « Choisissez une position. » avec Maison affichée |
| `19-acquisition-roulette.png` | Après défilement : Garage |
| `20-acquisition-stock.png` | Destination Stock, Inventaire affiché |
| `21-acquisition-stock-validation.png` | Même erreur avec Inventaire affiché |
| `22-biens-creation.png` | Fiche bien, position réellement transmise (Bureau) |

`03-biens-info-emplacement.png` est un état intermédiaire (Maison repliée par un appui trop court). Il n’est pas une preuve d’information secondaire d’emplacement.

## 15. Corrections minimales

1. **Acquisition.** Au chargement des candidats, si l’écran affiche un premier parent et que la valeur est nulle, retenir ce parent. S’il n’y en a aucun, expliquer qu’un emplacement ou un bien-contenant est requis. Ne pas rendre Inventaire admissible pour un bien simple. Ne pas créer de second sélecteur.
2. **Hauteur des trois champs texte.** Retirer `isDense` sur le prix cible, la quantité de référence et le prix payé. Ne pas modifier `parseCadCents` ni les pas de roulette.
3. **Ensuite seulement, si arbitré.** Étendre `_GoodsSwipeRow` : Renommer + Supprimer pour un emplacement ; Renommer + Retirer + Supprimer pour un bien. Réutiliser le champ rapide en mode édition et `deleteNodePermanently`. Racine exclue. Contenus non vides toujours refusés.

## 16. Arbitrages

1. Le renommage rapide dans l’arbre est-il retenu, pour les trois espaces, hors racine ?
2. La suppression par balayage d’un emplacement vide est-elle retenue dans les trois espaces ?
3. Stock : bande gauche seulement (renommer, supprimer), ou aucune bande ?
4. À acheter : la bande droite ouvre-t-elle l’abandon (confirmation) et l’acquisition (fiche), sans les exécuter ?
5. L’édition financière par appui sur le montant dans l’arbre est-elle souhaitée ?
6. Le libellé « Abandonner » coupé mérite-t-il une correction dans un mandat de fiche, ou reste-t-il hors sujet ?

## 17. Périmètre de développement proposé

Un seul mandat de correction, dans cet ordre :

1. Commit de la position d’acquisition et message si aucune destination n’est admissible.
2. Hauteur 48 dp des trois champs texte denses.
3. Balayages Biens décrits en section 15.3, uniquement après les réponses 1 et 2 de la section 16.

Stock et À acheter ne reçoivent une bande que si les réponses 3 et 4 le disent. Pas de portage Windows, pas de schéma, pas de nouveau composant de saisie.

## 18. Verdict

**NON VALIDÉ** pour l’acquisition : une destination légitime affichée ne permet pas de terminer l’achat sans défilement, et une destination unique ne permet pas de le terminer du tout.

La grammaire d’arbre des trois espaces est, pour le reste, celle du composant commun. Les manques de renommage et de suppression d’emplacement sont réels et localisés. Ils ne justifient pas d’aligner les responsabilités métier.

L’émulateur `emulator-5554` reste démarré, Inventory ouvert sur Biens.

Aucun correctif n’a été commencé.

**STOP.**
