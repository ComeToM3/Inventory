# V5-CONS-10 — Gestion assistée des sauvegardes

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | Gestion assistée des sauvegardes |
| **Identifiant de registre** | **V5-CONS-10** |
| **Date** | 20 décembre 2026 |
| **Base** | V5-CONS-09-C1 installé en `versionCode` 14236 |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug compilé, **non installé** |
| **Verdict** | **Implémenté, tests ciblés réussis, compilé — non installé, réception utilisateur en attente** |

## 1. Besoin

Faire évoluer la sauvegarde manuelle vers une protection lisible : état par profil, invitation utile, sauvegarde de tous les profils existants, dossier dédié, noms reconnaissables, page réorganisée. Format, validation, intégrité et restauration transactionnelle conservés.

## 2. État antérieur

SAU-02 / PAR-01 : export SAF du seul profil actif, sélecteur à chaque fois, nom `inventory-<profil>-<horodatage>`, aucun résumé. Restauration du profil actif, journal et recovery inchangés.

## 3. Décisions

- Protection = fichier encore lisible + empreinte du patrimoine (snapshot et médias). L’historique seul ne protège pas.
- Un fichier par profil existant ; aucun profil créé pour être sauvegardé. Restauration : profil actif seulement.
- Dossier persistant SAF, privilégié `Documents/Inventory/Sauvegardes`. Repli : sélecteur de fichier pour un seul profil.
- Noms `Inventory-Domestique-AAAA-MM-JJ.invbackup`, suffixe `-2` sans écrasement.
- Invitation MSG-01 une fois par empreinte, seulement si contenu utilisateur ou sauvegarde devenue périmée/inaccessible. Pas de rappel temporel, pas d’Action.
- Historique, URI et dossier : préférences locales, hors fichier `.invbackup`.
- Schéma, format et `pubspec` inchangés.

## 4. Réalisations

Nommage, empreinte, états : `backup_file_name.dart`, `backup_fingerprint.dart`, `backup_protection.dart`. Dossier Android : `BackupFolderBridge.kt`. Services : `backup_protection_store.dart`, `backup_folder_service.dart`, `backup_assist_service.dart`. Page en trois blocs ; résumé et invitation dans Paramètres. Médias lus à la racine du profil sauvegardé, sans changer le profil ouvert.

## 5. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| `backup_assist_test` | 3 réussis | Testé |
| `test/core/backup/` + `profiles_test` | 45 réussis | Testé |
| Paramètres et aide | réussis | Testé |
| APK debug | compilé | Compilé |
| Installation / appareil | non faite | — |

Suite complète non relancée.

## 6. Limites

Dossier SAF, ouverture du dossier et distinction appareil/externe non observés sur le Motorola. Les anciennes sauvegardes sans URI persistée apparaissent inaccessibles jusqu’à une nouvelle sauvegarde. Réception en attente.
