# V3-02 — Fondations techniques

**Date :** 25 novembre 2026  
**Référence V2 :** 2.0.0, tag `v2.0.0`, commit `069693da02959a6af08f96ea6e6365aca09ed5ee`  
**Preuves :** `docs/rapport-v3/_v302/`

## 1. Résumé exécutif

Le texte saisi reste dans `nodes.name`. L’affichage met une capitale initiale sur chaque mot entièrement en minuscules et laisse intacts les mots qui ont déjà une majuscule. Les nouvelles photos principales visent WebP, côté long 320, qualité 80. Le schéma SQLite reste 15. Le format `.invbackup` reste 2. L’export passe au schéma de données 4, avec le même JSON que le schéma 3, afin qu’un lecteur V2 refuse l’archive avant toute restauration.

L’aller-retour isolé avec médias, la lecture d’archives historiques et le rejet préalable sont démontrés. L’application installée et l’encodage natif Android n’ont pas été exercés.

## 2. Périmètre réalisé

Réalisé : contrat du titre, normalisation typographique partagée, palier photographique pour les prochains fichiers, schéma de données 4, diagnostic de `parentRequired`, aller-retour représentatif sur copie isolée.

Non commencé : Donner, miniatures, création rapide, actions par balayage, correction orthographique, portage Windows, recompression des photos existantes.

## 3. Contrat du titre avant et après

Avant : `normalizeForStorage` renvoyait `display(trimmed)`. Seule la première lettre d’un texte entièrement en minuscules était capitalisée, puis cette forme était enregistrée.

Après : `normalizeForStorage` renvoie le texte trimé. Il refuse le vide, refuse un texte nouveau de plus de 80 caractères, et accepte de réenregistrer un texte historique plus long s’il est inchangé. `display` n’est plus appelé à l’écriture.

Les créations, modifications, déplacements, produits Stock, besoins À acheter et acquisitions passent par ce même point : `createNode`, `updateDetails`, `updateItemDetails`, `updateAndOptionallyMove`, `updateStockProduct`, `updateToBuyNeed`. La sonde isolée a exercé ces parcours. Une quantité, une valorisation ou un emplacement modifié en renvoyant le nom enregistré laisse ce nom intact, y compris `Sac de camping` déjà capitalisé comme une donnée V2.

La fiche charge `node.name` dans le champ (`inventory_creation_screen.dart`) et enregistre le texte du champ. Ce parcours d’écran n’a pas été ouvert dans l’application.

Les titres déjà en base ne sont pas mis à jour.

## 4. Composants modifiés

- `lib/core/domain/inventory_name.dart`
- `lib/core/media/goods_photo_store.dart` — `maxLongSide` 1280 → 320
- `lib/core/backup/backup_contract.dart` — `backupDataSchemaVersion` 3 → 4
- `test/core/domain/inventory_name_test.dart` — attentes alignées sur le nouveau contrat
- `docs/Inventory-v3.md` — arbitrages approuvés, sans réécriture du plan

`inventoryDisplayName` n’a pas été dupliqué. Biens, Stock et À acheter continuent de l’utiliser. `GoodsDocumentStore` n’est pas modifié. Aucune dépendance ajoutée. Version d’application inchangée : `2.0.0+4051`.

## 5. Résultats de la normalisation typographique

Vérifiés par `inventory_name_test.dart` (6 tests réussis) et par la sonde :

| Enregistré | Affiché |
|---|---|
| sac de camping | Sac De Camping |
| sac de randonee north face | Sac De Randonee North Face |
| sac de camping MSR | Sac De Camping MSR |
| cable USB | Cable USB |
| boite de vis M4 | Boite De Vis M4 |
| boîte de vis M4 | Boîte De Vis M4 |
| iPhone 12 mini | iPhone 12 Mini |
| AMD RX 6600 XT | AMD RX 6600 XT |
| SSD Samsung 990 PRO | SSD Samsung 990 PRO |
| boite de fishing gear | Boite De Fishing Gear |
| cuchilo de cosina | Cuchilo De Cosina |

La recherche de `Sac De Camping` retrouve `sac de camping MSR` et `Sac de camping`. La recherche de `Boîte De Vis M4` retrouve `boîte de vis M4`. `resolveKey` renvoie `camping` pour le texte enregistré et pour le texte affiché. Pas d’index supplémentaire.

## 6. Contrat photographique final

Nouvelles photos principales : WebP, qualité 80, `keepExif: false`, un fichier, chemin relatif `photos/<uuid>.webp`. `maxLongSide` = 320 est la borne commune du sélecteur (`maxWidth` / `maxHeight`) et de `FlutterImageCompress` (`minWidth` / `minHeight`). Une image déjà plus petite n’est pas agrandie par ce réglage. Les documents restent une copie fidèle dans `documents/`.

Les fichiers déjà présents ne sont pas relus.

## 7. Résultats des vérifications photographiques

Le palier est dans le code. L’encodeur Android n’a pas été exécuté : pas d’installation sur le Motorola, et `flutter_image_compress` n’encode pas sur cette machine Windows. Les dimensions réelles d’un WebP produit par le téléphone ne sont donc pas mesurées dans ce mandat.

La sonde a restauré un fichier photo et un PDF synthétiques. Leurs empreintes SHA-256 sont identiques avant et après :

- photo `20a7ec84684f7fe124cb3727d049734ab0b7da2f52fcafbcef989ecfd91e870b`
- document `31f6e801877001d228e10e5602e5d9178db4563b3b2931b37b6b6de294b2f4ba`

## 8. Décision relative à la version des données de sauvegarde

Le format physique reste 2. Le schéma SQLite reste 15. L’export déclare le schéma de données 4. Le JSON est celui du schéma 3. Il n’y a pas de versionnement selon la présence d’une valeur. `donate` n’est pas ajouté. V3-03 peut l’introduire dans ce contrat.

V3 accepte les schémas 1 à 4. Un schéma 5 est refusé.

## 9. Comportement du codec V2 face aux données incompatibles

Le contrôle est dans `backup_codec.dart` : si `data_schema_version` dépasse `backupDataSchemaVersion`, `decodeAndVerify` lève `unsupportedVersion`. `prepare` appelle ce décodage avant l’écriture des médias en attente et avant `apply`. Le binaire V2 n’a pas été modifié. Au tag `v2.0.0`, le plafond est 3 et le codec est le même, hors les commentaires ajoutés ici.

Sonde exécutée pendant que le plafond du dépôt était encore 3 : une archive au schéma 4 est refusée par `prepare` et par `prepareFromPath`. Les nœuds et l’empreinte du fichier photo actif sont inchangés. `prepareFromPath` vide le répertoire temporaire d’attente avant le décodage ; il n’écrit pas les médias de l’archive refusée et ne remplace pas SQLite.

Après le passage à 4, le schéma 5 est refusé de la même manière. Le schéma 3 produit avec le plafond 3 est relu.

## 10. Diagnostic du défaut `parentRequired`

`backup_media_roundtrip_test.dart` appelle `createNode(name: 'Maison', type: location)` sans parent. `InventoryEngine.createNode` refuse un parent nul : seule la racine permanente peut l’être. L’exception est levée avant tout encodage.

C’est un scénario de préparation antérieur à la racine permanente, pas une régression du codec. Le même appel sans parent existe dans d’autres tests anciens (`backup_export_test.dart`, `backup_restore_test.dart`, une partie de `inventory_engine_test.dart`, `dev32_conversion_test.dart`). La règle métier n’a pas été assouplie. Ces tests n’ont pas été réécrits. La sonde de ce mandat appelle `ensurePermanentRoot` puis crée les enfants dessous.

## 11. Résultats de conservation et de restauration

Copie isolée, données synthétiques, exporteur et restaureur réels.

Conservés après restauration : hiérarchie, quantités, valorisation financière 1500, valorisation sentimentale 4, objectif `sell`, produit Stock au niveau moitié, besoin À acheter restant, bien acquis, retrait pour perte, 2 mouvements de stock, 1 événement d’achat, photo, document. Le leurre `A effacer` présent dans la base cible disparaît, remplacé par l’archive. Schéma SQLite 15 des deux côtés.

Archive format 2 / données 3 produite par le codec encore plafonné à 3 : 11455 octets, SHA-256 `e59dfac72d7339ca87033ea49bdf6b333704dfcc7102e7741471fb165c5b1fb7`. Elle est restaurée après le passage du plafond à 4.

Deux archives de développement format 1 / données 1 (`dist/android/backups-dev28/`) sont décodées. La plus petite est restaurée : `LampeDEV15`, `MaisonDEV15`. Ce ne sont pas des archives format 2 avec médias. Aucune donnée personnelle n’a été utilisée.

## 12. Vérifications effectivement réalisées

- Tests unitaires du contrat de nom : réussis.
- Sonde de rejet schéma 4 avec plafond 3 : réussie.
- Sonde d’aller-retour avec plafond 3, puis avec plafond 4 : réussies.
- Comparaison d’empreintes des médias synthétiques.
- Lecture et restauration d’une archive historique format 1.
- `git diff v2.0.0` sur `lib/core/backup` : seul `backup_contract.dart` change, pour le plafond et ses commentaires.

Détail : `docs/rapport-v3/_v302/verifications.md`.

## 13. Comportements non démontrés

- Encodage WebP natif à 320 pixels sur Android.
- Ouverture du formulaire dans l’application installée.
- Installation ou remplacement d’Inventory 2.0.0 sur le Motorola.
- Transfert réel entre Android et Windows.
- Restauration d’une archive format 2 avec médias produite par le binaire V2 installé. L’archive format 2 utilisée a été produite par le codec du tag, dans une copie isolée, avant de relever le plafond.

## 14. Fichiers créés, modifiés ou supprimés

Modifiés : `inventory_name.dart`, `goods_photo_store.dart`, `backup_contract.dart`, `inventory_name_test.dart`, `docs/Inventory-v3.md`.

Créés : `docs/rapport-v3/v3-02-fondations-techniques.md`, `docs/rapport-v3/_v302/probe-result.json`, `docs/rapport-v3/_v302/verifications.md`.

Aucun fichier de production supprimé. Aucun commit, tag, branche ni push. La sonde exécutable reste hors du dépôt, dans le répertoire temporaire.

## 15. Confirmation de l’absence de migration SQLite

`InventoryDatabase.schemaVersion` reste 15. Aucun fichier de `lib/core/database/` n’est modifié. Aucune migration n’est ajoutée. Aucun `UPDATE` général des titres ou des photos n’est exécuté.

## 16. Risques réellement bloquants

Aucun pour la suite des fondations. Le risque identifié en V3-01, une archive V3 acceptée par V2 puis illisible à la relecture d’un nœud, est traité par le schéma de données 4 : V2 refuse l’archive avant de modifier les données actives.

Conséquence assumée : toute sauvegarde exportée par ce code, même sans l’objectif Donner, est refusée par le binaire 2.0.0.

## 17. Réserves non bloquantes

- L’encodeur natif à 320 / qualité 80 n’a pas produit de fichier pendant ce mandat.
- Le formulaire réel n’a pas été parcouru.
- Les tests automatiques anciens qui créent un emplacement sans parent échouent encore. Ce n’est pas le moteur de sauvegarde.
- La validation sur l’application installée n’a pas eu lieu, et n’est pas déclarée.

## 18. État de préparation pour V3-03

Les contrats de titre, de photo et de sauvegarde sont en place pour la création rapide, les actions, les miniatures et l’objectif Donner. Donner n’a pas de valeur d’énumération. Les miniatures ne sont pas commencées. Le portage Windows reste V3-04.

## 19. Verdict

**FONDATIONS V3 STABILISÉES SOUS RÉSERVES NON BLOQUANTES**

| Sujet | Implémenté | Vérifié techniquement | Démontré dans l’application | Non démontré |
|---|---|---|---|---|
| Texte original enregistré | Oui | Oui, sonde et tests | Non | Parcours d’écran réel |
| Normalisation typographique | Oui | Oui | Non | Rendu dans l’arbre installé |
| Photo 320 / qualité 80 | Constante et branchement | Non sur un fichier encodé | Non | Encodage Android |
| Anciennes photos et documents | Aucune réécriture | Empreintes synthétiques | Non | Fichiers réels |
| Schéma SQLite 15 | Inchangé | Oui | Non | — |
| Schéma de données 4 et rejet V2 | Oui | Oui, copie isolée | Non | Binaire 2.0.0 lancé |
| Aller-retour avec médias | Oui | Oui, copie isolée | Non | Inventaire personnel |

**Arrêt.** V3-03 n’est pas commencé.
