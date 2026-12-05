# Vérifications V3-02

Environnement : Flutter, copie isolée, données synthétiques. Aucune donnée personnelle. Application 2.0.0 du Motorola non remplacée. Aucun runner Windows.

## Rejet par un lecteur plafonné à 3

Exécuté pendant que `backupDataSchemaVersion` valait encore 3, valeur du tag `v2.0.0`. Le codec, hors commentaires, était celui du tag.

`flutter test test/v2_reject_schema4_test.dart` : réussi.

Une archive dont l’en-tête déclare le schéma de données 4 est refusée par `prepare` et par `prepareFromPath` avec `BackupException(unsupportedVersion)`. Les noms SQLite et l’empreinte du fichier photo sont inchangés. `schemaVersion` = 15.

## Aller-retour au schéma 3, puis au schéma 4

`flutter test test/foundations_roundtrip_test.dart` : réussi avec la constante à 3, puis de nouveau réussi avec la constante à 4.

Au plafond 3, l’export est au format 2 / données 3. Le schéma 4 et le schéma 5 sont refusés avant modification des nœuds et des empreintes média. L’archive produite fait 11455 octets, SHA-256 `e59dfac72d7339ca87033ea49bdf6b333704dfcc7102e7741471fb165c5b1fb7`.

Au plafond 4, l’export est au format 2 / données 4. Le schéma 5 est refusé de la même façon. L’archive schéma 3 ci-dessus est restaurée. Les deux archives de développement format 1 / données 1 sous `dist/android/backups-dev28/` sont décodées. La plus petite est restaurée : `LampeDEV15`, `MaisonDEV15`.

Photo synthétique SHA-256 `20a7ec84684f7fe124cb3727d049734ab0b7da2f52fcafbcef989ecfd91e870b`. Document SHA-256 `31f6e801877001d228e10e5602e5d9178db4563b3b2931b37b6b6de294b2f4ba`. Identiques après restauration. 2 mouvements de stock, 1 événement d’achat.

## Titres

`flutter test test/core/domain/inventory_name_test.dart` : 6 tests réussis.
