# V5-CONS-01 — Sécurisation des données et première livraison cumulative Android

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-CONS-01 |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-DEV-05 non commités |
| **Version technique** | `pubspec` `2.0.0+6196` inchangé ; schéma **26** ; sauvegarde format 2, données **11** ; `versionCode` installé **14222** |
| **Verdict** | **Première livraison cumulative réalisée sous réserves identifiées — prête pour réception utilisateur** |

Aucune donnée personnelle n’est reproduite ici. Les copies, empreintes de contenu et dumps restent hors dépôt, dans le dossier privé de qualification.

## 1. Besoin

Livrer sur le Motorola de référence la première version cumulative intégrant V5-DEV-01 à V5-DEV-05, après avoir sécurisé le patrimoine réel et qualifié, sur copies, la migration 25 → 26, la reprise des acquisitions et la restauration. E6 n’est pas engagée.

## 2. État initial

| Élément | Constat |
|---|---|
| Copie de travail | Modifications cumulatives V5-DEV-01 à V5-DEV-05 conservées ; aucun commit |
| Appareil | Motorola `moto g24 power`, identifiant résolu dynamiquement ; package `io.github.cometom3.inventory` |
| Version installée avant livraison | `versionCode` 14220, `versionName` 2.0.0, `firstInstallTime` 2026-11-25 23:22:32, `lastUpdateTime` 2026-12-19 20:26:07 |
| Profils | Domestique seul ; registre `profiles.json` version 1 ; pas de base Entreprise |
| Base | schéma 25, journal `delete`, `integrity_check` ok, clés étrangères sans violation, journal de restauration vide |
| Contenu | 31 nœuds : Biens 8 emplacements, Stock 4 contenants et 7 emplacements, À acheter 4 contenants et 8 emplacements ; aucun bien, aucun achat, aucun ancien champ d’acquisition, aucune action, aucun rappel, aucun mouvement |
| Médias | `photos/` et `documents/` présents et vides |
| Disque | environ 153 Gio disponibles sur le volume de données |

La base de l’appareil n’a pas été modifiée pendant la qualification initiale. Empreinte SHA-256 de `files/inventory.sqlite` avant installation : `7413db7d30e02c60e0c7a939599593d2af1a8790fa10619ae8877cb004e81921`.

## 3. Sauvegardes

Constituées hors dépôt, après arrêt d’Inventory seulement.

| Copie | Rôle | Preuve |
|---|---|---|
| Archive brute `files` + `shared_prefs` | Copie de sécurité indépendante | SHA-256 `9ae8a3c361450d44d53b6e0048138d363a32324e29593e56961b08b443ba9ee8`, 173056 octets ; base extraite identique à celle de l’appareil |
| Base extraite | Rejeu hors appareil | même empreinte que l’appareil ; intégrité ok |
| `.invbackup` données 10 | Mécanisme `v5-base`, schéma 25 | 28862 octets ; SHA-256 `ff51df1fa435a253b4497afa256de381ba202a6701e891d34b65a0b7250b8258` ; décodée, restaurée en schéma 25, 31 nœuds |
| `.invbackup` données 11 | Export après migration et reprise de la copie | 29994 octets ; SHA-256 `c8dbb855fac448701976e6896b0c836681217f592dee531cf731c8d8b578d460` |
| Copie de sûreté `inventory.pre-v26.sqlite` | Produite par la migration | schéma 25, intégrité ok ; nœuds identiques à la base d’origine |

`profiles.json` : SHA-256 `14886a7e3e5b36bb9690c92a80dac05044cc4f7a8cfd2ea2ec0b5fdcf062df7c`, inchangé après installation. Les trois fichiers `shared_prefs` de l’archive correspondent à ceux de l’appareil avant installation.

Neuf fichiers `.invbackup` étaient déjà présents dans `Download`. Ils n’ont pas été ouverts : leur correspondance avec l’état courant n’est pas établie. La sauvegarde de référence de ce mandat est celle produite depuis la copie.

## 4. Migration sur copie réelle

Un seul profil, donc une seule base.

Préconditions observées sur la copie : journal de restauration vide, intégrité ok, espace disque suffisant. S-43 : ces contrôles ne sont toujours pas explicites dans l’application. Ils étaient satisfaits ; l’écart n’a pas empêché cette livraison.

| Vérification | Résultat |
|---|---|
| Interruption injectée à `MigrationStage.started` | base restée en 25, fichier octet pour octet identique à l’original, intégrité ok |
| Rejeu depuis la copie interrompue | schéma 26, 31 nœuds, contenu des nœuds identique |
| Migration nominale | schéma 26, intégrité ok, aucune violation de clé étrangère |
| Conservation | identités, parents, espaces, noms, ordres, quantités, valeurs, anciens champs, photos : empreinte identique avant et après |
| Documents | `node_documents` = 0 ; `documents` = 0 ; `document_links` = 0 ; table `node_documents` retirée |
| Préférences | 6 clés conservées |
| Actions, rappels, stocks, achats, journal de restauration | comptes inchangés, vides |
| Copie de sûreté | utilisable : sa migration redonne 31 nœuds identiques |

Les quatre étapes d’interruption restent prouvées par V5-DEV-01 sur fixture. Sur la copie réelle, seule l’étape `started` a été injectée, puis le rejeu a été exécuté.

## 5. Reprise

Exécutée sur la copie migrée. Aucune source : 0 achat d’À acheter, 0 ancien champ, 0 événement vers Stock, 0 acquisition créée. Second passage : aucun doublon. Journal `analysis.reprise.v1` écrit, liste des sources traitées vide.

Ce patrimoine ne permet pas d’observer fidélité des prix, ambiguïté de portée, paires redondantes, distinction Biens / Stock, ni résurrection. Ces cas restent couverts par les tests de V5-DEV-02 et V5-DEV-04, non rejoués ici. Aucune correction des données réelles.

Indépendance des profils : un seul profil existe. Non exercée sur une seconde base réelle.

## 6. Restauration

La sauvegarde données 11 de la copie migrée et reprise a été restaurée dans une base indépendante. Nœuds, documents, liens, acquisitions, lignes, états, préférences, achats, stocks, actions et rappels correspondent à l’origine. Journal de reprise rétabli à l’identique. Reprise après restauration : 0 création.

La sauvegarde données 10 d’avant migration a aussi été importée par le code courant : schéma 26, nœuds identiques à la base d’origine, reprise sans création, second passage sans doublon.

## 7. Installation

Conditions de sécurité satisfaites : copies vérifiées, migration, reprise et restauration sans perte sur les copies.

| Élément | Valeur |
|---|---|
| Commande | `flutter build apk --debug --build-number=14222` puis `tool/adb_inventory.py install` (`install -r`) |
| Artefact | `build/app/outputs/flutter-apk/app-debug.apk`, 172844543 octets |
| SHA-256 | `e02e3711fa74c32f463492829fd5aecb0328269f0272117a99957ca8c12c16ae`, identique au `base.apk` installé |
| Après installation | `versionCode` 14222, `versionName` 2.0.0, `firstInstallTime` inchangé, `lastUpdateTime` 2026-12-20 09:34:08 |

Premier démarrage : profil Domestique, arbre Biens affiché, cinq onglets. Base passée en schéma 26, intégrité ok, copie `inventory.pre-v26.sqlite` présente et identique, pour les nœuds, à la base d’avant migration. Les 31 nœuds sont conservés. Seuls les `updated_at` des trois racines permanentes ont changé : `_ensurePermanentRoot` les réécrit à l’ouverture. La reprise s’est exécutée sans créer d’acquisition.

Après observation, 32 nœuds : les 31 d’origine inchangés hors ces horodatages, plus la racine d’Analyse créée au premier affichage de l’espace. Aucun regroupement créé : le dialogue d’ajout a été annulé. Médias toujours vides.

## 8. Observation sur l’appareil

Inventory seul au premier plan. Aucune création, suppression, restauration ni ouverture du sélecteur de fichiers. Aucune capture ni vidéo.

| Parcours | Observation |
|---|---|
| Cinq espaces | Biens, Stock, À acheter, Actions et Analyse accessibles ; profil Domestique nommé sous le titre |
| Biens, Stock, À acheter | arbres affichés, commandes Ajouter présentes |
| Actions | racine affichée, commande d’ajout d’action présente |
| Analyse | racine affichée, sans `+` ; menu : Ajouter, Historique, Aide, Paramètres ; dialogue Ajouter propose Regroupement et Élément ; Annuler et Retour ferment sans écriture |
| Paramètres | Profil Domestique, Apparence, Rappels, Sauvegarde et restauration limitées au profil ouvert |
| Profils | Domestique ouvert ; Entreprise non créé ; création non engagée |
| Rappels | notifications et horaires précis disponibles ; arrière-plan limité ; cloche : aucun rappel à traiter |
| Sauvegarde | écran ouvert ; export non lancé, le sélecteur sortirait d’Inventory |

Non observé sur ce patrimoine : coûts et devises d’Analyse, fiches d’acquisition, commande Analyse depuis un bien, indicateurs documentaire et d’acquisition, association documentaire, sélecteur de fichiers, rattachement, refus de déplacement, terminaison, suppression, bien hôte sans acquisition. Il n’y a aucun bien dans la base réelle. Ces comportements n’ont pas été fabriqués sur les données du propriétaire.

## 9. Réserves

| N° | État après ce mandat |
|---|---|
| S-14 | **Levée** pour le rejeu sur copie réelle et l’interruption à l’ouverture de la migration, avec rejeu. Les autres étapes d’interruption restent celles de V5-DEV-01 sur fixture |
| S-40 | **Levée** : migration, reprise, export et restauration de données 11 sur la copie réelle |
| S-43 | Examinée. Préconditions satisfaites. Contrôles explicites toujours absents. Maintenue, non bloquante pour cette livraison |
| S-02 | Partiellement observée : registre et écran Profil, Domestique seul. Changement de profil et second profil non exercés |
| S-03 | Dialogue Ajouter d’Analyse vu sur l’appareil. Les autres dialogues ne l’ont pas tous été |
| S-04 | Écran Paramètres réorganisé vu. Capitalisation et bulle non exercées |
| S-05 | Non observée : aucune fiche de bien dans ce patrimoine |
| S-06 | État des capacités de rappel lu. Aucune délivrance d’échéance observée |
| S-23 | Non observée : aucune restauration sur l’appareil |
| S-53 | Non jugeable : aucun montant dans Analyse |
| S-54 | Rendu des cinq espaces et d’Analyse vide observé. Consultations et fiches non observées |
| S-58 | Menu et dialogue d’ajout observés, puis annulés. Création, terminaison et suppression non exécutées sur les données réelles |
| S-46 | Copie de sûreté présente sur l’appareil. Retrait réservé au mandat qui clôt la qualification V5, après réception |
| S-01 | Réception utilisateur toujours requise |

S-55, E6, E7 et E8 non engagées.

## 10. Récupération

1. Arrêter Inventory seulement.
2. Copie exacte d’avant migration : restaurer l’archive brute privée selon `docs/dev-adb.md`, appareil identifié, sans désinstallation. Une version 14222 rouvrira cette base 25 et la migrera de nouveau ; la copie `inventory.pre-v26.sqlite` reste alors le témoin de l’état 25.
3. Copie déjà migrée sur l’appareil : `files/inventory.pre-v26.sqlite`, schéma 25, nœuds identiques à l’état d’avant livraison.
4. Sauvegarde Inventory : le `.invbackup` données 10 d’avant migration est importable par le code 14222 ; le `.invbackup` données 11 correspond à la copie migrée et reprise, pas à l’état de l’appareil après affichage d’Analyse.
5. Ne pas désinstaller, ne pas effacer les données, ne pas réinitialiser.

## 11. Vérifications et preuves

| Niveau | Ce qui a été fait |
|---|---|
| Inspection | code de migration, reprise, sauvegarde ; état initial de la copie |
| Tests antérieurs réutilisés | suite V5-DEV-05 : 629 réussis, 0 échec, 7 ignorés. Non relancée : mandat §3.1, aucun changement de code depuis cette suite |
| Migration sur copie réelle | harnais privé, puis comparaison indépendante des nœuds et préférences |
| Restauration | données 10 et données 11, hors appareil |
| Installation | `install -r`, empreinte de l’APK, `firstInstallTime` inchangé |
| Observation | dumps d’interface, sans injection hors Inventory |

Durées murales : harnais migration-reprise-restauration 8 s ; rejeu 7 s ; export et restauration schéma 25 18 s ; import données 10 7 s ; compilation 59 s ; installation 10 s.

Corrections de code : aucune.

## 12. Limites et réception

Le patrimoine réel est structurel et sans bien, achat, document ni rappel. La conservation est établie pour cet état. Elle ne démontre pas, sur données réelles, la reprise d’acquisitions ni les parcours d’Analyse qui exigent un bien.

La qualification technique n’est pas la réception. Le propriétaire peut ouvrir les cinq espaces. À examiner notamment : lisibilité d’Analyse lorsqu’un bien et un montant existeront, indicateur d’acquisition, commandes d’un hôte sans acquisition, terminaison et confirmations, S-53. Ne pas restaurer une sauvegarde ni créer le profil Entreprise sans intention explicite. La copie de sûreté `inventory.pre-v26.sqlite` occupe de l’espace à côté de la base ; elle ne doit pas être supprimée avant la clôture de qualification V5.

E6 n’est pas engagée. Aucun commit, aucun push.

## 13. Verdict

**Première livraison cumulative réalisée sous réserves identifiées — prête pour réception utilisateur.**
