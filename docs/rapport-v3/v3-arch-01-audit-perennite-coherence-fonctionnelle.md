# V3-ARCH-01 — Audit de pérennité architecturale et de cohérence fonctionnelle

**Date :** 4 décembre 2026  
**Nature :** audit analytique. Aucune modification applicative.  
**Base examinée :** V3-STAB-01-C3, `2.0.0+4091` (`pubspec.yaml`).  
**Retour C3 :** favorable sur le rétablissement de la sous-ligne d’information. Ce retour ne valide pas l’ensemble des parcours V3.  
**Verdict :** **CONSOLIDATION CIBLÉE RECOMMANDÉE AVANT LA V4**

La consolidation retenue n’est pas une reconstruction. Elle se limite à verrouiller par des tests les contrats déjà stabilisés, et à trancher la préférence « informations avancées », dont l’effet visuel a disparu. Les fondations de données, d’identité et de sauvegarde permettent les extensions V4 déjà décrites.

---

## 1. Résumé exécutif

L’application est un client Flutter/Dart local. L’état d’interface est porté par des `ChangeNotifier`, pas par Riverpod. La persistance est Drift/SQLite, schéma **15**. La sauvegarde est un `.invbackup` format **2**, données **4**. Les trois espaces partagent `InventoryTreeScreen`, `InventoryTreeController` et `InventoryEngine`.

Les règles d’intégrité (hiérarchie, identité, espaces, valorisation, Stock, acquisition) sont centralisées dans `InventoryEngine`. Elles ont déjà des tests de domaine. Ce socle peut recevoir un espace Actions par référence d’identifiant, des dates de Stock et une évolution versionnée de la sauvegarde, sans dupliquer les nœuds ni reconstruire la base.

Le point fragile démontré est ailleurs : la reconnaissance des gestes, l’état d’interaction, le layout et une partie du contenu vivent dans `InventoryTreeScreen` (3 488 lignes). Les régressions V3-06-H, V3-06-J, V3-STAB-01, C1, C2 et C3 ont toutes été des incohérences entre cet état et le rendu, pas des corruptions de données. Les causes alors identifiées ne sont pas présumées encore présentes. Le contrat est aujourd’hui localisé (seuils, `_infoOpenIds` indépendant du contenu). Il n’est pas protégé par un test de widget.

Le choix manuel d’icône est implémenté et accessible depuis le préfixe du nom, sur la fiche complète des trois espaces. La création rapide laisse la résolution automatique.

L’interrupteur « Afficher les informations avancées par défaut » est encore dans les Paramètres et encore écrit en base. Aucun widget de fiche ne lit `_showAdvanced` pour afficher ou masquer un champ. L’option n’a plus d’effet visible. Les champs photo, documents, objectif, quantité et valorisation sont le formulaire normal depuis UX-CORR-04. Les champs code-barres et achat ont été retirés de l’interface par UX-CORR-03, avec conservation des valeurs déjà enregistrées.

Aucun défaut d’intégrité des données n’a été démontré par cette lecture. Aucune évolution V4 approuvée n’est bloquée par le modèle actuel. La consolidation utile avant d’étendre l’arbre ou le format de sauvegarde est un filet de non-régression sur les invariants déjà décidés, plus une décision explicite sur la préférence morte.

---

## 2. Référentiel consulté

| Document | Usage dans cet audit |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Périmètre, réutilisation, absence de reconstruction |
| `docs/inventory-documents-directeurs/Inventory-Philosophy.md` | Quatre espaces et notifications comme prolongement, pas comme reconstruction |
| `docs/inventory-documents-directeurs/Inventory-Scientific-Foundations.md` | Rappel de sept jours = choix produit, non démontré |
| `docs/inventory-documents-directeurs/Inventory-UX-Principles.md` | Gestes à préserver ; stabilisation avant V4 ; réception réelle |
| `docs/inventory-documents-directeurs/Inventory-Onboarding.md` | Guidage non mandaté ; ne pas figer des gestes encore instables par des tests d’ergonomie ouverte |
| `docs/Inventory-v3.md` | V3-F01 à V3-F10, règles métier, pont Android |
| `docs/Inventory-v2.md` §6 | Contrat d’origine de la section avancée et de la préférence |
| `docs/invetory-v4.md` | Actions, temps Stock, rappels, notifications, intégrité. Non modifié |
| `docs/rapport-v2/m4-1a-informations-avancees.md` | Préférence et `show_advanced` |
| `docs/rapport-v2/m4-1b-champs-avances-biens.md` | Champs avancés d’origine |
| `docs/rapport-v2/ux-corr-03-simplification-biens.md` | Retrait UI code-barres / achat, préservation legacy |
| `docs/rapport-v2/ux-corr-04-fiche-biens-unifiee.md` | Retrait de la section repliable |
| `docs/rapport-v2/m5-1-icones-automatiques.md` | Catalogue, dictionnaire, `icon_key`, sélecteur |
| `docs/rapport-v2/m5-2-sauvegarde-restauration-v2.md` | `icon_key` exporté, dictionnaire hors sauvegarde |
| `docs/rapport-v3/v3-01-faisabilite-decisions-architecturales.md` | Pas de Riverpod imposé ; Windows reporté ; SAF isolé |
| `docs/rapport-v3/v3-06-aud-02-convergence-fonctionnelle-ergonomique.md` | Grammaire commune ; écarts ensuite repris par V3-06-I |
| `docs/rapport-v3/v3-06-i-consolidation-fonctionnelle.md` | Balayages, renommage, acquisition (cité par le plan V3) |
| `docs/rapport-v3/v3-06-j-stabilite-interactions-viewport.md` | Viewport, ancrage, Listener |
| `docs/rapport-v3/v3-stab-01-consolidation-systeme-interaction.md` | Carte des états d’interaction |
| `docs/rapport-v3/v3-stab-01-c1-retablissement-interactions-tactiles.md` | Seuils tactiles |
| `docs/rapport-v3/v3-stab-01-c2-regression-etat-intermediaire.md` | Création rapide / ancrage |
| `docs/rapport-v3/v3-stab-01-c3-contrat-sous-ligne-information.md` | Ouverture de sous-ligne indépendante du contenu |

Code lu : `lib/main.dart`, `lib/app/inventory_app.dart`, `lib/app/main_navigation_screen.dart`, `lib/app/inventory_tree_screen.dart`, `lib/app/inventory_tree_controller.dart`, `lib/app/inventory_creation_screen.dart`, `lib/app/inventory_icon_picker_sheet.dart`, `lib/app/settings_screen.dart`, `lib/app/android_document_store.dart`, `lib/core/domain/inventory_engine.dart`, `lib/core/domain/inventory_models.dart`, `lib/core/database/inventory_database.dart`, `lib/core/icons/inventory_icon_resolver.dart`, `lib/core/backup/backup_contract.dart`, et l’inventaire des tests sous `test/` et `integration_test/`.

Aucun test n’a été exécuté. Aucun build. Aucune installation.

---

## 3. Cartographie architecturale actuelle

```
main.dart
  InventoryApp                         boot, orthographe, recovery sauvegarde
    MainNavigationScreen               3 espaces, Navigator par espace, balayage d’espace
      InventoryTreeController          cache d’arbre, expansions, délégation moteur
      InventoryTreeScreen              gestes, layout, création rapide, sous-ligne
      InventoryCreationScreen          fiche complète
      SettingsScreen                   aide, à propos, préférence, export / restauration
    InventoryEngine                    règles métier et écritures
      InventoryDatabase (Drift)        schéma 15
      GoodsPhotoStore / GoodsDocumentStore
    BackupExporter / BackupRestorer    format 2 / données 4
    AndroidDocumentStore               canal SAF uniquement
    InventoryIconResolver              affichage ; icon_key = exception manuelle
```

| Couche | Emplacement | Responsabilité réelle |
|---|---|---|
| Démarrage | `lib/main.dart`, `inventory_app.dart` | Une base, un moteur, recovery avant usage |
| Présentation | `lib/app/` | Écrans, chaînes, thème, gestes |
| Orchestration UI | `ChangeNotifier` (`InventoryTreeController`, backup, recherche, historique) | Cache et appels moteur. Pas de Riverpod, pas de `go_router` |
| Métier | `lib/core/domain/inventory_engine.dart` (2 187 lignes) | Création, déplacement, retrait, Stock, achat, agrégats, icône et `show_advanced` à l’écriture |
| Modèle | `inventory_models.dart` | Espaces, types, statuts, objectifs, nœud |
| Persistance | `inventory_database.dart`, schéma 15 | Tables nœuds, mouvements, achats, préférences, documents, journal de restauration |
| Médias | `lib/core/media/` | Fichiers hors BLOB |
| Icônes | `lib/core/icons/` | Catalogue Material, dictionnaire statique, résolution déterministe |
| Sauvegarde | `lib/core/backup/` | Indépendante du schéma Drift |

Fait : la spécification préliminaire V2 et l’audit V1 avaient déjà constaté l’écart « documents Riverpod / code ChangeNotifier ». V3-01 a retenu le code comme référence. Cet écart n’est pas un défaut actuel.

Les trois espaces sont trois `InventoryTreeController` sur le même `InventoryEngine`, distingués par `InventorySpace`. `IndexedStack` et un `Navigator` par espace (`main_navigation_screen.dart`) conservent l’arbre et les fiches stationnées.

---

## 4. Analyse des responsabilités et dépendances

### Séparation qui tient

- L’identité est un identifiant généré à la création (`InventoryEngine.createNode`). `renameNode` n’écrit que `name`. `moveNode` change le parent, pas l’identifiant.
- Les espaces ne se mélangent pas par déplacement (`organize_engine_test.dart` : refus inter-espaces). L’acquisition est un parcours explicite (`PurchaseAcquireScreen`), pas un déplacement de nœud.
- Les totaux financiers sont calculés par le moteur (`inventory_engine_test.dart`), puis mis en cache par le contrôleur. L’écran ne recalcule pas la règle.
- La sauvegarde ne dépend pas des widgets. Le pont Android est `AndroidDocumentStore` (`MethodChannel` `io.github.cometom3.inventory/documents`). Le codec et le moteur n’importent pas ce canal.
- Aucun `Platform.isAndroid` dans `lib/`. Les dépendances de plateforme visibles sont `dart:io`, `path_provider`, `image_picker`, `file_picker`, `open_filex`, `flutter_image_compress`, et le canal SAF. V3-01 les avait déjà isolées comme points de portage, pas comme cœur métier.

### Couplage concret

`InventoryTreeScreenState` possède à la fois :

1. la reconnaissance (`Listener`, durées 350 / 850 / 350 ms, slop 56) ;
2. l’état (`_infoOpenIds`, `_quick*`, `_swipe*`, `_dragging`, `_valuationNodeId`, `_tapCount`) ;
3. la présentation (lignes, ramifications, ancrage `_RestingTreeAlign`) ;
4. des décisions de contenu (quelle action de balayage selon l’espace) ;
5. les appels de persistance (création rapide, renommage, déplacement).

La taille du fichier n’est pas le défaut. Le défaut démontré par l’historique est qu’un changement de contenu dans ce même objet peut rompre un contrat de geste. C3 : un `Tooltip` sur le `+`, hors `Listener` de ligne, a remplacé visuellement la sous-ligne. Le correctif a dissocié le libellé du contrat d’ouverture. La structure qui a permis l’écart est toujours le même widget.

`InventoryCreationScreen` (2 023 lignes) mélange formulaire, photo, documents, conversion de contenant, retrait et acquisition. Les écritures passent par le contrôleur. Le risque est la lisibilité, pas une seconde source de vérité.

`InventoryTreeController.updateShowAdvanced` n’a aucun appelant dans `lib/app` en dehors de sa propre définition. La méthode moteur existe ; l’interface ne s’en sert plus.

Les tables `categories` / `node_categories` et les codes `categoryNotFound` restent dans la base et la sauvegarde. Aucun écran sous `lib/app` ne les référence. Fait d’héritage, pas un trou fonctionnel V3 démontré. Les retirer exigerait une migration et un format de sauvegarde : hors de cet audit, et non nécessaire à la V4.

---

## 5. Analyse des interactions et transitions d’état

Carte reprise de V3-STAB-01 et confrontée au code C3. Propriétaire unique : `InventoryTreeScreenState`.

| État | Champs | Ouverture | Fermeture observée dans le code |
|---|---|---|---|
| Navigation / triple clic | `_tapNodeId`, `_tapCount`, `_pendingNavTimer` | Relâchement &lt; 350 ms | Timer 350 ms ou troisième tap |
| Sous-ligne | `_infoOpenIds` (un seul) | Relâchement ≥ 350 ms et &lt; 850 ms, tout type | Autre info, tap hors séquence triple, défilement via les fermetures transitoires |
| Création / renommage | `_quickParentId` ou `_quickRenameId`, `_quickName` | Triple clic frère ; balayage Renommer ; `+` selon le parcours | Validation, croix, champ vide seulement si la protection de brouillon s’applique |
| Brouillon | `_quickDraft` = ouvert et texte non vide | Saisie | N’est pas effacé par l’appui moyen (`_onRowPress` retourne si `_quickDraft`) |
| Balayage de ligne | `_swipeNodeId`, `_swipeOffset` | Déplacement horizontal | Fin de geste, autre geste, défilement |
| Déplacement | `_dragging`, `_pressArmed` | ≥ 850 ms | Fin du pointer |
| Valorisation inline | `_valuationNodeId` | Tap colonne prix Biens | Confirmation explicite (commentaire du champ) |
| Ancrage | `_holdTreeAnchor`, `_restingTreeViewport` | Création, info, valorisation, drag, clavier | Recentrage seulement hors interaction |
| Focus | `_quickFocus` | Ouverture du champ | Fermeture explicite |

Séparation demandée :

| Responsabilité | Où elle est | Constat |
|---|---|---|
| Reconnaissance | Constantes `_gesture*` et `Listener` de ligne | Un seul endroit pour les seuils. Le `+` et le crayon sont hors de ce `Listener` (C3) |
| État d’interaction | Champs privés de l’écran | Non extraits. Cohérents entre eux dans le code lu ; non verrouillés par test |
| Présentation | `_TreeItem`, `_TreeSwipeRow`, `_QuickAddRow`, `InventoryInlineSheet` | Le crayon est monté dès que `infoOpen` est vrai, même si les indicateurs sont vides (C3, commentaires lignes 1369–1373) |
| Contenu métier | `InventoryInlineSheet` selon photo / documents / objectif | Ne décide plus de l’ouverture |
| Persistance | Contrôleur → moteur | La fermeture visuelle n’écrit pas. L’écriture suit la validation du champ ou le drop |

Transition à risque, déjà produite une fois : un widget frère du corps de ligne (infobulle, overlay) peut montrer un autre retour pour le même maintien, parce qu’il n’est pas dans le `Listener`. Le contrat « tout maintien 350–850 ms sur la ligne ouvre la sous-ligne » ne couvre pas les colonnes d’action. C’est voulu pour le `+` (création) et le crayon (fiche). Ce n’est pas une incohérence logique tant que ces contrôles ne répètent pas le titre.

Incohérence logique / rendu encore possible, sans qu’elle soit observée sur 6091 : `_infoOpenIds` survit à un rebuild de totaux (le correctif J a sorti l’ouverture du rebuild). Si un futur contenu remontait un `setState` qui vide `_infoOpenIds` au nom du « rien à montrer », le contrat C3 serait de nouveau rompu. Le code actuel ne le fait pas : `if (infoOpen)` monte la sous-ligne indépendamment du corps.

Navigation d’espace : `MainNavigationScreen.blocksSpaceSwipe` est alimenté par `isDragging` et `blocksSpaceSwipe` de l’arbre. Le balayage d’espace est donc couplé à l’état de ligne. C’est le mécanisme validé, pas un second système.

La réception combinée au doigt reste celle déclarée en attente dans STAB-01 et C3. Cet audit ne la remplace pas.

---

## 6. Inventaire des fonctionnalités pertinentes

Légende : **HV** historiquement validée · **IM** implémentée · **AC** accessible · **PA** partielle · **IN** devenue inaccessible · **OB** potentiellement obsolète · **RE** reportée volontairement.

| Fonction | Classe | Accès actuel | Écart |
|---|---|---|---|
| Trois espaces, racines permanentes, ordre manuel | HV IM AC | Barre inférieure, arbre commun | Aucun |
| Fiche complète | HV IM AC | `+`, menu Ajouter, crayon de sous-ligne | Aucun |
| Création rapide (nom, contexte, défauts) | HV IM AC | Triple clic frère ; champ intégré | Stock et À acheter l’ont aussi (convergence V3-06, au-delà du texte initial « pas de création rapide » de V3-F01). Le plan V3 acte ensuite la convergence. Pas un écart non tranché dans le code actuel |
| Renommage rapide | HV IM AC | Balayage, `_QuickAddRow` | `renameNode` ne réécrit pas l’icône ni l’id |
| Sous-ligne d’information + crayon | HV IM AC | Appui 350–850 ms | Contenu souvent vide hors Biens ; crayon présent. Conforme à C3 |
| Balayages contextuels | HV IM AC | `_TreeSwipeRow` | Biens : objectifs + retrait. Besoins : acheter / abandonner. Emplacements : renommer + supprimer. Conforme à V3-06-I, plus large que l’audit AUD-02 |
| Déplacement / réordonnancement | HV IM AC | Appui ≥ 850 ms | Racine exclue |
| Valorisation exclusive, totaux | HV IM AC | Fiche et colonne ; tap financier Biens | Cœurs : fiche |
| Niveaux de Stock, historique | HV IM AC | Fiche produit, stepper | Aucun |
| Acquisition et abandon | HV IM AC | Fiche besoin et balayage | Destination explicite |
| Photo miniature, documents | HV IM AC | Ligne et fiche Biens | Aucun |
| Orthographe d’affichage, titre brut stocké | HV IM AC | `inventoryDisplayName` | Le résolveur d’icônes lit le texte stocké (V3-F08) |
| Icône auto + exception manuelle | HV IM AC | Voir §7 | Bibliothèque globale de Paramètres non livrée (M5.1 R3, volontaire) |
| Préférence « informations avancées » | HV IM | Interrupteur Paramètres | **OB** pour l’effet d’affichage. Détail §8 |
| Code-barres, date, prix payé, lieu | HV ; UI retirée (UX-CORR-03) | Aucun champ de saisie | **IN** pour la saisie seulement. Information **non abandonnée** ; préservée à l’édition (`_preserved*`). Création : `null`. Pas une autorisation de purge |
| Section repliable « Informations avancées » | HV puis retirée (UX-CORR-04) | Absente. Fichier supprimé en clôture V2 (M5.5) | Remplacée par la fiche unifiée. Le libellé `AppStrings.advancedInformation` n’a plus d’usage d’écran |
| Catégories | Présentes en schéma et sauvegarde | Aucun écran | **IN** / résidu. Pas d’exigence V3 de les réafficher |
| Description | Colonne, écrite `null` à la création | Pas d’éditeur de fiche active | Résidu. L’historique retiré affiche `condition` s’il existe |
| Windows | HV RE | Pas de dossier `windows/` | Report explicite V3 et V3-01 |
| Guidage | Document directeur, implémentation non mandatée | Absent | **RE** |
| Actions, rappels, notifications V4 | Blueprint seulement | Absents | **RE** jusqu’à un mandat V4 |
| Comptes, sync, IA, galerie multiple | Exclus V3 | Absents | Conforme |

---

## 7. Analyse détaillée du système d’icônes

### Décision historique

M5.1 (VALIDÉ SOUS RÉSERVES) : résolution locale déterministe, colonne `nodes.icon_key` (schéma 14, toujours au schéma 15), sélecteur compact, pas de bibliothèque dans les Paramètres. Priorité : clé manuelle connue, sinon expressions, sinon jetons, sinon glyphe générique du type. `Inventory-v3.md` §6 : « Icône manuelle prioritaire sur l’icône automatique. »

### Ce qui existe

| Pièce | Fichier | Rôle |
|---|---|---|
| Catalogue | `inventory_icon_catalog.dart` | Clés stables → `IconData` Material. `selectableKeys` alimente la grille |
| Dictionnaire | `inventory_icon_dictionary.dart` | Termes statiques. Hors sauvegarde (M5.2) |
| Résolveur | `inventory_icon_resolver.dart` | `resolve` / `iconForNode` |
| Sélecteur | `inventory_icon_picker_sheet.dart` | Bottom sheet. Ligne « Automatique » renvoie `''` |
| Persistance | `Nodes.iconKey`, écritures moteur | `null` ou vide normalisé = pas d’exception |
| Affichage arbre | `inventory_tree_screen.dart` vers la ligne 1712 | `manualIconKey: entry.node.iconKey` |
| Sauvegarde | `backup_snapshot_reader.dart`, `backup_data_writer.dart` | Champ `icon_key` |

### Parcours actuel

L’utilisateur peut remplacer l’icône automatique.

1. Ouvrir la fiche complète (création ou modification), dans Biens, Stock ou À acheter.
2. Le champ nom est `_buildGoodsNameField` dans les deux branches du formulaire (bien et autres types).
3. Le préfixe est un `IconButton`. Infobulle `Choisir l’icône` si `_manualIconKey == null`, sinon `Icône manuelle`.
4. `showInventoryIconPickerSheet` affiche la suggestion automatique et la grille du catalogue existant.
5. Choisir une clé met `_manualIconKey`. Choisir « Automatique » met `null` (`selected.isEmpty`).
6. Créer ou Enregistrer envoie `iconKey: _manualIconKey`.

La création rapide (`_submitQuickAdd`) n’envoie pas `iconKey`. La colonne reste vide. L’affichage résout le nom. Conforme à une saisie minimale.

### Comportements demandés

| Question | Fait dans le code |
|---|---|
| Persistance du choix manuel | `icon_key` non nul, relu dans `_loadExisting` |
| Renommage rapide | `renameNode` ne touche pas `icon_key`. Une exception manuelle reste. Sans exception, le nouveau nom est résolu à l’affichage |
| Renommage par la fiche | La clé chargée est renvoyée telle quelle, même si le nom change. Le mode manuel ne retombe pas en automatique tout seul |
| Distinction auto / manuel | `icon_key` vide = automatique. Non vide et connue du catalogue = manuelle. Clé inconnue ignorée par le résolveur, repli générique |
| Retour à l’automatique | Ligne « Automatique » du sélecteur, puis enregistrement |
| Sauvegardes | `icon_key` inclus. Le dictionnaire non. Une clé inconnue d’une future version de catalogue retombe sur le générique à l’affichage ; la clé reste en base |
| Portée | Même champ nom et même colonne pour les trois espaces. La miniature photo Biens remplace l’icône sur la ligne lorsqu’une photo existe (V3-F05), sans effacer `icon_key` |

Aucun sélecteur n’a été ajouté pendant cet audit. Aucune banque nouvelle n’est nécessaire : le catalogue M5.1 est celui du sélecteur.

Réserve M5.1 toujours vraie : le choix manuel « implémenté, non rejoué bout-en-bout » dans ce rapport-là. Le câblage actuel est complet dans le code. Cet audit ne l’a pas rejoué sur appareil.

---

## 8. Analyse détaillée de « Afficher les informations avancées »

### Historique

| Étape | Effet décidé |
|---|---|
| `Inventory-v2.md` §6, M4.1-A | Préférence globale = état initial des **nouvelles** fiches. Chaque fiche garde `nodes.show_advanced`. Masquer n’efface pas les données |
| M4.1-B | Les champs avancés vivaient dans la section repliable |
| UX-CORR-03 | Code-barres, date, prix payé et lieu retirés de l’UI. Photo, documents et objectif conservés. Legacy préservé à l’enregistrement |
| UX-CORR-04 | Section repliable retirée. Fiche Biens en lignes toujours visibles. Le rapport dit explicitement que la préférence n’est pas modifiée et est **sans effet UI** sur la fiche unifiée |
| INTER-03-C / M5.5 | Fichier `inventory_advanced_section.dart` supprimé |

La fiche complète est le comportement normal depuis UX-CORR-04. L’hypothèse de l’utilisateur est confirmée pour l’affichage.

### État actuel

| Élément | Constat |
|---|---|
| Libellé | `AppStrings.showAdvancedByDefault` : « Afficher les informations avancées par défaut » |
| Aide | « S’applique uniquement aux nouvelles fiches. Chaque fiche conserve ensuite son propre état. » |
| Défaut | Absence de ligne `app_preferences` → `readShowAdvancedByDefault` retourne `false` (`value == '1'`) |
| Écriture | `SettingsScreen._setAdvancedPreference` → `writeShowAdvancedByDefault` |
| Colonne | `nodes.show_advanced`, schéma 10, toujours présent |
| Création | `createNode` copie la préférence dans la colonne si le type « supporte » la section (`_supportsAdvancedSection`). La fiche passe aussi `_showAdvanced`, chargé depuis la même préférence |
| Rendu | `_showAdvanced` n’apparaît dans aucun `if` de `build`. Photo, objectif, quantité, valorisation, médias sont inconditionnels pour un bien. Stock et À acheter affichent leurs champs propres sans lire ce drapeau |
| Édition | `_showAdvanced` est lu depuis le nœud et n’est pas renvoyé à `saveEditedNode`. `updateShowAdvanced` n’a pas d’appelant d’interface |
| Différence d’espaces | Le drapeau peut être stocké pour un produit Stock ou un besoin (`type == item`). Il ne masque rien là non plus |
| Sauvegarde | `show_advanced` du nœud et les préférences font partie du cliché (M5.2, lecteur et writer actuels) |

### Conséquences d’une suppression ultérieure

Supprimer seulement l’interrupteur : aucun champ ne disparaît, aucune donnée métier n’est lue par l’UI. Les fiches déjà créées gardent une colonne inutilisée pour l’affichage. Une ancienne valeur `'1'` ou `'0'` resterait en base sans effet visuel, comme aujourd’hui lorsque l’interrupteur est ignoré par le formulaire.

Supprimer la colonne ou la préférence du format de sauvegarde : ce serait une migration et un nouveau schéma de données. Inutile pour corriger l’affichage. À ne pas faire dans le même geste que le retrait de l’interrupteur.

Les champs code-barres et achat ne dépendent pas de cet interrupteur. Les rendre à nouveau saisissables serait une autre décision produit (UX-CORR-03 les a retirés volontairement).

**Conclusion :** l’option est obsolète comme contrôle d’affichage. Elle conserve un effet de stockage sans lecteur d’interface. Le libellé promet un comportement que la fiche ne fait plus. Ce n’est pas une fonction encore pertinente.

---

## 9. Cohérence des autres paramètres

Paramètres réellement accessibles (`settings_screen.dart`) :

| Option | Raison historique | Effet actuel | Dépendants | Pertinence |
|---|---|---|---|---|
| Aide | Orientation | `HelpScreen` | Aucun état métier | Cohérente. Non ré-auditée ligne à ligne |
| À propos | Identification de version | `AboutScreen` | `package_info_plus` | Cohérente |
| Informations avancées par défaut | M4.1-A | Stocke un booléen sans effet de formulaire | Colonne `show_advanced` à la création | **Incohérence libellé / effet.** Seul problème démontré |
| Enregistrer l’inventaire | M5.2 / V3-F10 | Export `.invbackup` via SAF, après dialogue de confidentialité | `BackupExportController`, `AndroidDocumentStore` | Cohérente |
| Restaurer | Idem | Validation, confirmation destructive, journal | `BackupRestoreController`, recovery au démarrage | Cohérente |

Aucune nouvelle préférence n’est proposée. Les autres libellés lus correspondent à leur contrôleur.

---

## 10. Fragilités architecturales démontrées

### F1 — Contrats d’interaction non séparés du rendu

**Fait.** Un seul `State` reconnaît le geste, mémorise l’état et construit la ligne.  
**Historique utilisé comme cas, pas comme bug ouvert.** H/J/STAB/C1/C2/C3 : reconnaissance perdue, brouillon effacé, ancrage instable, infobulle à la place de la sous-ligne.  
**État C3 lu.** Ouverture indépendante du contenu ; brouillon protégé dans `_onRowPress` ; seuils nommés.  
**Risque concret.** Le prochain ajout dans ce fichier (contenu, infobulle, colonne) peut à nouveau court-circuiter le `Listener` ou vider un état visuel.  
**Ce que ce n’est pas.** Une corruption de SQLite. Une obligation de découper le fichier avant tout travail V4 qui ne touche pas à cet écran.

### F2 — Préférence et colonne sans lecteur d’interface

**Fait.** §8. Le libellé est faux par rapport au formulaire.  
**Risque.** Un développement V4 qui « respecte la préférence » réintroduirait un masquage que l’utilisateur considère abandonné, ou copierait un interrupteur mort.

### F3 — Résidus persistés

**Fait.** Catégories sans UI. `description` toujours nulle à la création. `barcode_ref` et champs d’achat non saisissables, préservés à l’édition. `show_advanced` écrit et non lu.  
**Risque.** Faible pour l’intégrité : les écritures d’édition ne les écrasent pas avec des valeurs inventées (code-barres et achat). Le risque est la méprise, pas la perte.

### Non retenu comme fragilité

- Absence de Riverpod ou de Clean Architecture.
- Taille de `InventoryEngine` tant que les règles restent dans ce moteur et sont testées.
- Couplage Android du codec de sauvegarde : il n’existe pas. Seul le choix de fichier est Android.

---

## 11. Capacité d’évolution vers la V4

Le blueprint (`docs/invetory-v4.md`) demande : espace Actions lié à un bien existant, temps sur les fiches Stock, rappels persistants, notifications transversales, évolution des sauvegardes, conservation des trois espaces. Il n’impose pas que Actions soit le même widget d’arborescence. Il impose que les biens affichés soient des références.

| Besoin V4 | Le socle actuel le permet | Point d’attention |
|---|---|---|
| Actions ↔ bien | Oui. `nodes.id` stable au renommage et au déplacement | Nouvelle table (action, `node_id`, état, fréquence). Pas une copie du nœud. Le devenir à la suppression ou au retrait est un arbitrage encore ouvert dans le blueprint §8 : ne pas le trancher ici |
| Pas de seconde hiérarchie de biens | Oui, si l’écran Actions interroge les nœuds existants | Dupliquer `InventoryTreeScreen` créerait un second contrat de gestes. Le réutiliser tel quel y mélangerait les actions et les possessions. Une liste ou un arbre léger qui **appelle** le même moteur d’identité suffit. Ce n’est pas une reconstruction |
| Dates et durée Stock | Oui. Colonnes additives, comme `stock_reference` | Fiche Stock déjà distincte dans `InventoryCreationScreen`. Ne pas les mettre sous `show_advanced` |
| Rappels et cloche | Le métier local et le journal de restauration montrent qu’une table dédiée et un écran transverse sont dans les habitudes du projet | Aucun planificateur ni notification système aujourd’hui. L’intervalle de sept jours reste un choix produit (fondements scientifiques §3). Le mécanisme peut être commun Stock / Actions sans unifier les fiches |
| Sauvegardes | Le format refuse déjà une version supérieure avant d’écrire (V3-F10) | Toute table nouvelle exige un schéma de données > 4, spécifié à part, avec lecture des schémas 1 à 4. Le blueprint le prévoit |
| Trois espaces | Les responsabilités sont des `InventorySpace` et des méthodes dédiées (Stock, achat) | Ne pas ajouter Actions comme quatrième valeur qui réutilise les règles de contenance des biens |
| Windows plus tard | Le métier et le codec sont séparés du SAF | `AndroidDocumentStore` est le point à remplacer. Photos et `flutter_image_compress` restent les réserves V3-01. Hors mandat |

Aucun couplage disproportionné n’oblige à reconstruire le moteur pour ces extensions. Le couplage à ne pas augmenter est celui du widget d’arbre.

---

## 12. État des tests existants

Politique historique : validation physique d’abord. Des tests existent néanmoins. Ils n’ont pas été relancés ici.

| Fichier | Ce qu’il protège déjà | Niveau |
|---|---|---|
| `test/core/domain/inventory_engine_test.dart` | Hiérarchie, valorisation exclusive, recherche, retrait vs suppression, atomicité, réouverture, agrégats | Unitaire métier |
| `test/core/domain/organize_engine_test.dart` | Ordre, déplacement, cycles, espaces, niveau Stock et prix cible préservés | Unitaire métier |
| `test/core/domain/stock_engine_test.dart`, `stock_quantity_test.dart` | Niveaux et historique | Unitaire |
| `test/core/domain/purchase_engine_test.dart` | Acquisition, abandon, atomicité | Unitaire |
| `test/core/domain/inventory_name_test.dart` | Affichage vs stockage | Unitaire |
| `test/core/database/inventory_database_test.dart` | Contraintes, transaction, migrations ciblées | Persistance |
| `test/core/backup/*` | Export, restauration, médias, `icon_key`, interruption | Intégration locale |
| `test/app/node_move_test.dart`, `node_details_test.dart`, `inventory_creation_test.dart`, `inventory_history_test.dart`, `inventory_search_test.dart`, `main_navigation_creation_test.dart` | Parcours moteur via contrôleur ou navigation, pas les gestes | Mixte |
| `test/app/dev34_tree_alignment_test.dart`, `integration_test/dev34_alignment_smoke_test.dart`, `integration_test/dev17_android_smoke_test.dart` | Alignement et fumée ancienne | Widget / appareil |

Absents : séquence triple clic, ouverture de sous-ligne sans contenu, crayon présent, protection de brouillon, libération de la création rapide, priorité `icon_key`, absence d’effet UI de `show_advanced`.

---

## 13. Proposition de socle minimal de non-régression

Aucun test n’est créé dans ce mandat. Chaque ligne ci-dessous est un invariant déjà écrit dans une décision ou dans le moteur, pas une préférence ergonomique ouverte (densité, timing au doigt, recentrage « agréable »).

| ID | Comportement protégé | Risque couvert | Niveau | Composants | Prérequis | Limite de la preuve |
|---|---|---|---|---|---|---|
| T1 | Pas de cycle, pas de déplacement d’espace, racine non supprimable, bien simple non créé sous la racine permanente | Hiérarchie cassée | Déjà largement couvert par `inventory_engine_test` / `organize_engine_test`. Compléter seulement un trou démontré | `InventoryEngine` | Aucun | Ne voit pas le doigt |
| T2 | `renameNode` et `moveNode` conservent l’id ; le renommage ne modifie pas `icon_key` | Association V4 future rompue ; icône manuelle perdue | Unitaire métier | `renameNode`, `moveNode` | Aucun | — |
| T3 | Création rapide équivalente à une création moteur : nom seul, quantité 1, objectif aucun, `icon_key` null, pas de second type copié du frère | Défauts divergents entre geste et fiche | Unitaire sur `createNode` avec les arguments de `_submitQuickAdd` | Moteur | Aucun | Ne prouve pas que le geste appelle ces arguments |
| T4 | `icon_key` connue gagne sur le nom ; vide = résolution ; `''` / inconnu = générique ou auto selon le normaliseur | Régression du contrat M5.1 | Unitaire | `InventoryIconResolver` | Aucun | Ne prouve pas le tap sur le préfixe |
| T5 | Nœud avec `show_advanced` false ou true expose les mêmes champs de fiche | Réintroduction d’un masquage | Widget | `InventoryCreationScreen` | Pomper le contrôleur comme les tests `test/app` existants | Ne prouve pas le libellé des Paramètres |
| T6 | `infoOpen == true` construit `InventoryInlineSheet` et le crayon pour un bien sans photo, sans document et sans objectif | Retour de la régression C3 | Widget | `InventoryTreeScreen` | État initial injectable, ou ouverture via la méthode déjà utilisée par les tests d’arbre s’il en existe une publique. Sinon le test devient trop lié au `State` privé : **ne pas ouvrir l’API seulement pour le test** | Ne prouve pas les 350 ms au doigt |
| T7 | Un champ rapide non vide n’est pas vidé par le chemin qui ferme les transitoires vides | Perte de saisie (STAB-01 B) | Widget, un seul scénario | `InventoryTreeScreen` | Même contrainte que T6 | Ne remplace pas la série physique |
| T8 | Round-trip sauvegarde : `icon_key`, `show_advanced`, photo, un document | Évolution V4 du format qui oublie les acquis | Déjà amorcé dans `backup_media_roundtrip_test.dart`. Le conserver comme test de contrat à chaque bump de schéma | Codec + writer | Aucun | Pas le dialogue SAF |
| T9 | Niveaux 1 / ½ / ¼ / 0 et acquisition atomique | Déjà couverts | Ne pas les réécrire | Moteur | Aucun | — |

À laisser sur appareil : enchaînement triple clic puis appui moyen puis glisser, clavier réel, ancrage visuel, SAF, caméra. Les fondements scientifiques et les principes UX interdisent de prendre un test widget pour une preuve d’usage.

Ne pas introduire de harnais d’abstraction pour T6/T7 si le widget ne peut pas être monté avec les tests déjà pratiqués dans `test/app`. Dans ce cas, T6/T7 restent une validation physique, et le socle automatisé s’arrête à T2–T5 et T8.

---

## 14. Constats classés par nécessité

### Critique

Aucun constat de cette lecture n’atteint le seuil : intégrité des données compromise, contrat essentiel actuellement faux, ou évolution V4 approuvée impossible sans reconstruire.

L’ouverture de sous-ligne a été un contrat essentiel **cassé puis rétabli** en C3. Le code lu correspond au contrat rétabli. Ce n’est pas un défaut ouvert.

### Amélioration utile

1. **Filet T2, T4, T5, T8** (et T6/T7 seulement s’ils se montent sans nouvelle architecture). Réduit le coût des prochaines modifications de l’arbre et du format.  
2. **Retirer ou reformuler l’interrupteur** « Afficher les informations avancées par défaut », sans supprimer la colonne ni les champs dans le même mandat. Aligne le libellé sur UX-CORR-04.  
3. **Règle de réalisation V4 :** toute nouvelle information de fiche est un champ explicite. Ne pas brancher de nouveau masquage sur `show_advanced`.

### Option facultative

- Extraire l’état de geste de `InventoryTreeScreen` lorsqu’un second écran devra le réutiliser. Le faire avant ce besoin serait une reconstruction spéculative.
- Nettoyer catégories ou `description` après vérification — **pas** les colonnes d’achat / code-barres ni les documents : information non abandonnée (UI retirée ≠ donnée abandonnée). Tout modèle documentaire futur est hors ARCH-01.
- Rejouer sur appareil le choix manuel d’icône (réserve M5.1 jamais levée par une réception dédiée).

### Aucun changement nécessaire

- `InventoryEngine` comme source des règles de hiérarchie, d’identité, de valorisation, de Stock et d’acquisition.
- `ChangeNotifier` et navigation par `Navigator`.
- Schéma 15 et format 2 / données 4, tant qu’aucune table V4 n’est ajoutée.
- Résolveur, catalogue, dictionnaire, sélecteur, colonne `icon_key`.
- Séparation `AndroidDocumentStore` / codec.
- Fiche unifiée (photo, documents, objectif, quantité, valorisation toujours visibles).
- Conservation silencieuse des code-barres et achats legacy (UX-CORR-03).
- Trois contrôleurs d’arbre sur un moteur.

---

## 15. Recommandations de consolidation ciblée

### Matrice

| Intervention | Problème démontré | Référence | Priorité | Bénéfice attendu | Risque de modification | Périmètre | Avant V4 |
|---|---|---|---|---|---|---|---|
| Tests T2, T4, T8 | Identité, icône manuelle et sauvegarde non verrouillées ensemble face aux prochains schémas | M5.1, M5.2, `renameNode`, `backup_media_roundtrip_test.dart` | Utile | Une évolution de format ou de renommage ne perd pas l’id ni `icon_key` | Faible si les tests n’ajoutent pas de production | `test/core` | **Recommandé** avant le premier bump de sauvegarde V4. Pas un correctif de code |
| Test widget T5 | La préférence peut être réinterprétée comme un masquage | UX-CORR-04, `inventory_creation_screen.dart` `build` | Utile | Empêche de recacher photo / objectif | Faible | Fiche | Recommandé avec le retrait de l’interrupteur |
| Tests T6, T7 | C3 et le brouillon ont déjà régressé par un changement local | C3, STAB-01 §5 B | Utile | Protège le contrat d’ouverture et la saisie | Moyen s’il faut exposer l’état privé | Arbre | Recommandé **seulement** sans nouveau seam. Sinon validation physique |
| Retrait de l’interrupteur, conservation de la colonne et du backup | Libellé faux, aucun `if (_showAdvanced)` de rendu | UX-CORR-04 §Préservation ; `settings_screen.dart` ; `createNode` | Utile | Paramètres alignés sur la fiche réelle | Faible sur l’UI. Élevé si l’on migre la colonne | Paramètres + arrêt d’écriture utile | **Non bloquant** pour concevoir Actions. À faire avant d’ajouter des préférences V4, pour ne pas copier le modèle |
| Ne pas scinder l’arbre maintenant | Aucun second consommateur | Principes UX §4 | — | Évite une régression de geste sans bénéfice | Élevé si fait « pour préparer » | `inventory_tree_screen.dart` | Non |
| Spécification séparée du schéma Actions / rappels / dates Stock | Le blueprint l’exige déjà | `invetory-v4.md` §7 | Utile au moment V4 | Pas de duplication de biens | Le bump de `backupDataSchemaVersion` est le risque contrôlé | Backup + tables nouvelles | Au mandat V4, pas avant |

Ordre suggéré, chacun comme mandat distinct : (1) filet T2/T4/T8 ; (2) interrupteur et test T5 ; (3) seulement ensuite un écran Actions qui référence `nodes.id`. Pas de mandat lancé par ce rapport.

---

## 16. Éléments ne nécessitant aucun changement

- Moteur, identifiants, espaces, racines, atomicité d’acquisition, niveaux de Stock, agrégats.
- Mécanisme d’icônes complet, y compris le retour au mode automatique.
- Fiche Biens unifiée et préservation des champs legacy non affichés.
- Ancrage `_RestingTreeAlign` et contrat C3 tels que lus (sous réserve de la réception physique encore ouverte dans les rapports C1–C3).
- Frontière SAF / reste du projet, pour un portage Windows ultérieur.
- Absence de Riverpod.

---

## 17. Limites de l’audit

- Lecture statique du dépôt au 4 décembre 2026. Aucun test lancé, aucun appareil, aucune sauvegarde réelle ouverte.
- Le retour favorable sur la sous-ligne 6091 n’a pas été rejoué ici, ni les parcours combinés laissés ouverts par STAB-01.
- Le sélecteur d’icônes n’a pas été parcouru au doigt dans cet audit.
- Les textes d’aide et d’à propos n’ont pas été comparés mot à mot à tous les gestes.
- Les catégories et la colonne `description` sont qualifiées de résidus parce qu’aucun écran ne les édite. Une décision orale non écrite a pu les conserver exprès ; aucun rapport V3 consulté ne demande de les réafficher.
- Le blueprint V4 laisse des arbitrages ouverts (récurrence, suppression d’un bien qui a des actions, intervalles). Ils ne sont pas des défauts de la V3.

---

## 18. Verdict final

**CONSOLIDATION CIBLÉE RECOMMANDÉE AVANT LA V4.**

Les fondations de données et de métier sont suffisantes pour des actions référencées, des dates de Stock et une sauvegarde versionnée. Elles ne sont pas « robustes » au sens d’un contrat d’interaction protégé : ce contrat a régressé plusieurs fois dans le même widget, et il n’a pas de test.

La consolidation recommandée est un petit filet sur les invariants déjà décidés, et le retrait ou la reformulation de la préférence sans effet. Elle n’est pas une refactorisation de l’arbre, ni un prérequis pour ouvrir le dossier de spécification V4.

Aucun code n’a été modifié. Aucun test n’a été ajouté. Le blueprint V4 n’a pas été modifié.

**Statut du rapport :** EN ATTENTE DE VALIDATION UTILISATEUR  
**Arrêt.** Pas de mandat suivant sans nouvelle autorisation.
