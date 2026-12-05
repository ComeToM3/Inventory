# V3-05-A — Intégrité, sauvegarde et restauration

**Date :** 26 novembre 2026  
**Verdict :** INTÉGRITÉ ET RESTAURATION VALIDÉES SUR ÉMULATEUR — RÉCEPTION PHYSIQUE ATTENDUE

## 1. Résumé exécutif

Sur l’AVD `Inventory_Moto_G24_API34`, Inventory **2.0.0+4056** a exporté un `.invbackup` format **2** / données **4** via le parcours Paramètres → SAF, puis l’a restauré avec remplacement après mutation et après désinstallation/réinstallation vierge. Les trois espaces, relations, titres originaux (fautes conservées dans `nodes.name`), historique prévu et médias (SHA-256 identiques) sont rétablis. Les sauvegardes invalides sont refusées sans altérer l’inventaire actif. Des archives historiques format 1 et format 2 / données 3 se restaurent dans l’application actuelle. Aucune correction applicative n’a été nécessaire. La réception sur Motorola physique reste requise avant données personnelles irremplaçables.

## 2. Version et environnement

| Élément | Valeur |
|---|---|
| Application | Inventory `2.0.0` / `versionCode` **4056** |
| APK | `dist/android/Inventory-v3-03c-debug-x64.apk` |
| AVD | `Inventory_Moto_G24_API34` (`emulator-5554`) |
| Schéma SQLite | 15 |
| Format `.invbackup` | 2 |
| Schéma données sauvegarde | 4 |
| Clé | debug (pas de clé de production) |
| Windows | hors périmètre |

## 3. Composition de l’inventaire de référence

**Préparation :** seed SQL technique (`tool/v305a_seed_inventory.py`) + médias de démonstration, distincte d’une saisie UI complète. Vérification d’affichage dans l’application (Biens / Stock / À acheter, orthographe d’affichage, miniatures).

### Biens

- Emplacements : Maison, Garage, Van, Bureau ; sous-emplacements imbriqués.
- Biens simples, contenant (`Caisse a outils`), contenu dans contenant.
- Quantités variées ; valorisations financières et sentimentales ; biens à 0 $.
- Objectifs présents au seed : `none`, `repair`, `donate`, `sell` — **après démarrage**, `repairAccidentalSellObjectivesOnce` (UX-ARB-02) a réécrit les `sell` en `none` avant l’export. L’état de référence sauvegardé contient donc `none` / `donate` / `repair` (pas `sell`).
- Icônes auto / `icon_key` ; photos principales WebP V3 + legacy ; 2 documents sur un même bien.
- Un retrait (`Ancien chargeur HS`, motif `breakage`).

### Stock

- Emplacements Cuisine / Salle de bain ; niveaux `stock_unit='niveau'` (0/1/2/4) ; produit épuisé / partiel ; acquisition depuis À acheter.

### À acheter

- Besoins actifs ; destinations ; prix renseignés ou non ; acquisitions vers Biens et Stock (`event_type` `acquire`).

### Titres

Stockés tels quels dans `nodes.name` : `sac de campig MSR`, `cuchilo de cocina`, `recepteur bluetooth`, `iPhone 12 mini`, accents, références techniques, caractères spéciaux (`Boîte M4 — 50 pcs`).

### Médias

| Fichier | Rôle |
|---|---|
| `photos/photo-tente.webp` | Photo V3 (sac) |
| `photos/photo-cable.webp` | Photo V3 (câble) |
| `photos/photo-legacy.webp` | Photo historique compatible (lampe) |
| `documents/facture-demo.pdf` | PDF |
| `documents/garantie-demo.png` | Document image |

## 4. État logique avant sauvegarde

Référence : `dist/android/v3-05a/live-reference.json` et `reference-state.json`.

| Espace | Actifs | Autres |
|---|---|---|
| Biens | 18 | 1 retiré |
| Stock | 8 | — |
| À acheter | 3 | 2 acquis |

Objectifs Biens actifs : `none` 16, `donate` 1, `repair` 1.  
Titres fautifs conservés : les trois typos ci-dessus.  
Intégrité SQLite `ok`, FK vides.  
Empreintes médias : `media-sha256-before-export.json`.

## 5. Persistance locale

Avant export : création/seed, redémarrage et `force-stop` + redémarrage exercés ; l’inventaire restait utilisable dans l’UI.  
Après restauration vierge : `force-stop` + redémarrage → égalité stricte avec la référence (`after-virgin-restart.json`).

Vérifié : trois espaces, hiérarchie, ordre, objectifs, quantités, titres originaux, affichage orthographique calculé, associations photo/document.  
Non exigé : états UI temporaires, caches.

## 6. Export réel

Parcours : overflow → Paramètres → **Sauvegarder l’inventaire** → dialogue non chiffré → **Choisir une destination** → DocumentsUI Downloads → **SAVE**.

| Champ | Valeur |
|---|---|
| Fichier appareil | `/sdcard/Download/inventory-20261126-234317.invbackup` |
| Copie hôte | `dist/android/v3-05a/reference-inventory.invbackup` |
| Taille | **30041** octets |
| SHA-256 fichier | `ffa6180e09013629f8831ba7fd5e05f40b31a6428d1502554661cadaaa6e238c` |
| `format_version` | 2 |
| `data_schema_version` | 4 |
| `payload_sha256` | `43701f102526f7a039b40f638e7eb43a197e791a786b61e6602301eb37db8072` |
| `created_at_utc` | `2026-11-26T23:43:29.313320Z` |

Accessible hors stockage privé après fermeture de l’app. Métadonnées : `export-meta.json`.

## 7. Restauration avec remplacement

Mutations volontaires (SQL + média) après export :

- Ajout `Bien parasite post-sauvegarde`
- Retrait USB-C (`sale`)
- Riz `quantity=0`
- iPhone → `donate`
- Câble déplacé sous Garage
- Photo du sac redirigée ; contenu de `photo-tente.webp` écrasé

Restauration SAF du fichier de référence → message « Restauration effectuée… ».  
Parasite absent ; comptes / noms / objectifs / typos / photos / docs = référence.  
Médias SHA-256 tous **identiques** à l’avant-export (`media-sha256-after-restore-replace.json`).  
Remplacement, pas fusion.

## 8. Restauration après installation vierge

1. Désinstallation d’Inventory seule (sauvegarde Downloads conservée).  
2. Réinstallation debug 4056.  
3. Inventaire vierge (racines permanentes seules).  
4. Restauration SAF du même `.invbackup`.  
5. Égalité logique + médias avec la référence.  
6. `force-stop` + redémarrage : persistance confirmée.

Pas de copie directe de SQLite comme substitut.

## 9. Comparaison des données avant / après

| Critère | Remplacement | Vierge + restart |
|---|---|---|
| Comptes par espace/statut | = | = |
| Noms actifs par espace | = | = |
| Objectifs | = | = |
| Typos `nodes.name` | = | = |
| Associations photo/doc | = | = |
| Parasite / mutations | absents | absents |

Comparaison logique métier, pas d’égalité binaire du fichier SQLite.

## 10. Comparaison des empreintes médias

| Relatif | SHA-256 (avant = après remplacement = après vierge) |
|---|---|
| `photos/photo-tente.webp` | `1b9f331e53c2a904a965dee6f8b265eac8cb78a094a526118c28c9473f33f9f6` |
| `photos/photo-cable.webp` | `b9e12dc2fcb9101fbe4e4445cccb842831a7e39d368caa2f6d4ce8f189c68273` |
| `photos/photo-legacy.webp` | `93dd8e3ad0d0830e04db6c514cf0225620e0ac201a0d7306be0094e44a658430` |
| `documents/facture-demo.pdf` | `f618e312cd8c4619ec93a1faf48f3703f84d880b0ef002ca7398e61f06ec6103` |
| `documents/garantie-demo.png` | `675896907f69ce72fbdf5b4ffceeeefb589df773cecfd0ca8625dbff81c20dcb` |

Pas de recompression à la restauration. Ouverture/association vérifiées via présence fichiers + chemins DB ; contrôle UI des miniatures sur inventaire restauré.

## 11. Compatibilité historique

| Archive | Format / données | Démonstration |
|---|---|---|
| `dist/android/backups-dev28/inventory-20261115-201405.invbackup` | 1 / 1 | **Restaurée dans l’app 4056** (ex. `MaisonDEV15`) puis ré-remplacée par la référence |
| `build/m5-3a-seed/export.invbackup` | 2 / 3 | **Restaurée dans l’app 4056** (ex. `DocTestM42B`, `Lampem`) puis ré-remplacée |
| Codec / V3-02 | 1 et 2/3 | Garantie antérieure sur copie isolée (complément) |

Refus des versions non prises en charge : confirmé avec `format_version=99` (voir §12).  
Aucun contrat modifié pour faire lire V3 par V2.

## 12. Refus des sauvegardes invalides

Copies dérivées (référence intacte) dans Downloads + `dist/android/v3-05a/invalid/` :

| Cas | Message observé | Inventaire |
|---|---|---|
| Tronqué | Fichier incompatible ou non reconnu… non modifié | Intact |
| Contenu altéré | Fichier de sauvegarde corrompu ou incomplet… | Intact |
| Empreinte payload invalide | Fichier de sauvegarde corrompu ou incomplet… | Intact |
| Format 99 | Fichier incompatible ou non reconnu… | Intact |

Après refus : médias SHA-256 inchangés ; restauration valide de la référence encore possible (rejouée après historiques).

## 13. Récupération après interruption

Code actuel cohérent avec le contrat : journal `pending` / `db_ready` / `committed` (`backup_contract.dart`, `backup_restorer.dart`, `restoration_recovery.dart`).  
Hooks de test existent ; suites `backup_restore_media_interrupt_test.dart` et preuves V2/V3-02.

**Non rejoué ici** : interruption contrôlée pendant une restauration réelle sur l’AVD (pas d’injection de panne en production).  
Limite connue rappelée : si les fichiers de staging nécessaires sont perdus, l’ancien inventaire n’est pas toujours récupérable — distinct d’une restauration ordinaire réussie.

## 14. Défauts identifiés et corrections

Aucun défaut d’intégrité, de corruption, de restauration incomplète ou d’association média incorrecte.  
**Aucune correction applicative.** Build conservé : **4056**.

Écart de composition (non bloquant pour l’intégrité) : objectifs `sell` du seed absents de la sauvegarde de référence à cause de `repairAccidentalSellObjectivesOnce` au démarrage. Le mécanisme de restauration a correctement rétabli l’état réellement exporté.

## 15. Preuves observables

- Artefacts : `dist/android/v3-05a/` (`reference-inventory.invbackup`, `live-reference.json`, `export-meta.json`, `after-*-*.json`, `invalid-restore-results.json`, `historical-compat-results.json`, empreintes médias).
- UI : export SAF, dialogues de remplacement, messages de succès/refus, inventaire Biens restauré ouvert sur l’émulateur.
- Inspections SQLite binaires via `tool/v305a_adb_sqlite.py` (pull `exec-out`, pas redirection bash).

## 16. Scénarios non démontrés

- Réception physique Motorola.
- Interruption contrôlée de restauration sur appareil.
- Saisie 100 % UI de tout l’inventaire (seed technique assumé).
- Objectif `sell` dans la sauvegarde de référence (réécrit avant export).
- Transfert Windows / croisé.
- Validations ergonomiques manuelles encore reportées (hors mandat).

## 17. Emplacement de la sauvegarde de référence

| | |
|---|---|
| Appareil | `/sdcard/Download/inventory-20261126-234317.invbackup` |
| Hôte | `c:\Users\ComeToM3\Dev\Inventory\dist\android\v3-05a\reference-inventory.invbackup` |
| Taille | 30041 octets |
| SHA-256 | `ffa6180e09013629f8831ba7fd5e05f40b31a6428d1502554661cadaaa6e238c` |

## 18. Réserves

**Bloquantes pour données personnelles irremplaçables :** réception physique non faite.

**Non bloquantes :** interruption non rejouée sur AVD ; seed technique ; `sell` absent de la référence exportée ; validations UI ergonomiques reportées.

## 19. Conditions restantes avant inventaire personnel

1. Réception sur téléphone physique (export / restauration / médias).  
2. Décision utilisateur sur les validations ergonomiques V3-03 encore en attente.  
3. Ne pas commencer un inventaire patrimonial sur la seule base de l’émulateur.

## 20. Verdict

**INTÉGRITÉ ET RESTAURATION VALIDÉES SUR ÉMULATEUR — RÉCEPTION PHYSIQUE ATTENDUE**

État final : Inventory **2.0.0+4056** ouvert sur l’AVD avec l’inventaire de démonstration restauré ; sauvegarde de référence conservée aux chemins ci-dessus.
