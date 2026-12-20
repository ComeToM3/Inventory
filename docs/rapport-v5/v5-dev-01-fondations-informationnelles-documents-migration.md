# V5-DEV-01 — Fondations informationnelles, patrimoine documentaire et migration

**Cycle :** Inventory V5  
**Mandat :** V5-DEV-01 (étape E1 de [V5-REF-07](v5-ref-07-conception-technique-analyse.md) §14)  
**Date :** 19 décembre 2026  
**Point de départ :** étiquette `v5-base` (`9fdb2ee`) ; branche `main` = `origin/main` = `57209d2`  
**État Git :** modifications **non commitées** (commit et push interdits par le mandat)  
**Références :** V5-REF-06-C1 ; V5-REF-07 (§3 à §9, §14, invariants §4) ; [Blueprint V5](../Inventory-V5-Blueprint.md) §11 ; [référentiel fonctionnel](../inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md) (SAU-01, SAU-02, BIE-06) ; [registre V5](v5-suivi-consolidation.md)

---

## 0. Synthèse

E1 est réalisée dans le code. Elle comprend :
- le schéma 26 : tables d'acquisition, documents partagés, espace SQL `analysis`, rattachement, retrait `ended` ;
- la migration transactionnelle 25 → 26, avec une copie de sûreté ;
- la sauvegarde en données 11, qui reste compatible avec les imports 1 à 10 ;
- l'adaptation de la fiche Bien aux nouvelles tables, à comportement identique.

Aucune interface d'Analyse n'est exposée.

**Preuves obtenues :**
- tests ciblés : 17 tests de migration, 8 tests de sauvegarde 11 ;
- suite de référence `flutter test --concurrency=1` sur le code final : 523 réussis, 4 ignorés, 0 échec ;
- analyse statique ;
- compilation Android (APK debug, `versionCode` 14221).

**Ce qui n'est pas fait, et pourquoi :**
- installation sur l'appareil et qualification sur une copie de la base réelle : interdites par le mandat ;
- commit : interdit par le mandat.

**Verdict (§13) :** **E1 réalisée sous réserves techniques identifiées.** Les fondations sont prêtes pour E2. L'installation sur l'appareil reste conditionnée au §12.

---

## 1. Besoin et état antérieur

Au schéma 25 (`v5-base`) :
- un document appartient à un seul bien (`node_documents`, CASCADE). Un fichier partagé entre deux biens se traduit par deux lignes portant le même `rel_path` ;
- il n'existe aucune table d'acquisition ;
- les espaces sont Biens, Stock, À acheter et Actions ;
- la sauvegarde est au format 2, données 10.

E1 doit poser les fondations d'Analyse sans aucun changement visible : modèle informationnel, patrimoine documentaire partagé, migration et sauvegarde. Il ne doit y avoir aucune régression sur les quatre espaces, les profils, les rappels, les documents et les sauvegardes.

---

## 2. Réalisations

### 2.1 Modèle informationnel (schéma 26)

Fichier : `lib/core/database/inventory_database.dart`. Code généré : `inventory_database.g.dart`. Empreinte : `drift_schemas/drift_schema_v26.json`.

| Table | Contenu et contraintes principales |
|---|---|
| `documents` | Un original par fichier. Colonnes : `rel_path` (unique) ; `display_name`, `mime_type`, `byte_size` > 0 ; `content_sha256` nul ou 64 caractères hexadécimaux minuscules ; `qualification` (`purchase_proof`, `other`, `unqualified`) ; `origin` (`fiche`, `import`, `share`, `migration`, `restore`) ; `source_ref` (unique avec `origin` lorsqu'il est renseigné) |
| `document_links` | Association d'un document à **exactement une** cible : un nœud ou une acquisition. Clés étrangères composites RESTRICT. Paire document-cible unique. Ordre `sort_index` |
| `acquisitions` | Achat : date `yyyy-MM-dd` contrôlée, fournisseur, référence, `currency` (code ISO à 3 lettres), `amount_scale` 0..6, montants entiers signés `subtotal_amount`, `tax_amount`, `fees_amount`, `total_amount`, `origin`, `review_state`. `duplicate_of_id` en SET NULL |
| `acquisition_lines` | Ligne d'achat. Lien à l'achat en CASCADE ; sujet `subject_node_id` en RESTRICT, nul si la ligne n'est pas attribuée. Quantité `quantity_value` / `quantity_scale` 0..6 / `quantity_unit`. Montants unitaire, de ligne et de taxe à l'échelle de l'achat |
| `acquisition_field_states` | État et provenance d'un champ : `uncertain`, `user_corrected`, `proposed`. `detail` en JSON valide. Triplet achat-ligne-champ unique. CASCADE depuis l'achat et la ligne |
| `nodes` (reconstruite) | `space` accepte `analysis`. Forme : un élément `analysis` est `location` ou `item`, sans quantité ni valeur. Retrait : élément `analysis` avec le motif `ended`, sans parent ni hôte. `host_node_id` : clé étrangère RESTRICT, réservée à un élément `analysis` de type `item`, différente de lui-même, dont le parent est la racine d'Analyse (`…0013`) |

**Domaine :**
- `InventorySpace.analysis` ;
- `InventorySpace.environmentSpaces` (Biens, Stock, À acheter) remplace `InventorySpace.values` dans les boucles qui ne concernent que les espaces d'environnement (moteur, liens d'identité, session de profil). Analyse n'entre donc dans aucun mécanisme existant ;
- racine permanente `PermanentRoots.analysisId` ;
- `createNode` refuse l'espace `analysis` (`spaceMismatch`). Aucune création n'est possible avant E2/E5 ;
- libellés : « Analyse ».

**Exigences du mandat §3.2 :**
- identité unique du bien : une acquisition désigne le bien par `subject_node_id` ; aucune donnée du bien n'est dupliquée ;
- valeur actuelle (`financial_value_cents`) indépendante des acquisitions : aucune écriture ne relie les deux ;
- quantités fractionnaires conservées fidèlement : valeur entière plus échelle décimale ;
- monnaie conservée dans sa devise d'origine, avec une précision adaptée : échelle 0..6 par achat.

### 2.2 Patrimoine documentaire partagé

**Moteur (`inventory_engine.dart`) :**
- `listNodeDocuments` et `nodeHasDocuments` lisent `document_links` et `documents` ;
- la fiche Bien (`_writeNodeDocuments`) crée un document (`origin = fiche`, empreinte SHA-256 calculée pendant la copie temporaire par `GoodsDocumentStore`) et un lien ;
- retirer un document depuis la fiche retire le lien. Le document et son fichier ne sont supprimés que **si aucune autre association ne subsiste** ;
- `deleteNodePermanently` applique la même règle.

Garanties du mandat §3.3 :

| Garantie | Mécanisme |
|---|---|
| Originaux conservés | Copie fidèle inchangée. La migration ne touche aucun fichier |
| Identifiants et liens préservés | Migration et conversion de sauvegarde (§2.3, §2.4) |
| Liens multiples | `document_links` |
| Documents sans lien représentables | Ligne `documents` sans lien, incluse dans le manifeste des médias de la sauvegarde |
| Documents qualifiables | `documents.qualification`. Documents existants : `unqualified` |
| Références et fichiers intacts | Contraintes d'intégrité ; contrôle `mediaMissing` à l'export |
| Profils isolés | Une base par profil (4.1). Une migration par base, indépendante |
| Pas de fusion automatique | Seules des lignes désignant **le même fichier** (`rel_path` identique) deviennent un document. Deux fichiers distincts restent deux documents |
| Document encore référencé jamais compromis | Clé étrangère RESTRICT de `document_links` vers `documents` ; suppression seulement à la disparition du dernier lien |

### 2.3 Migration 25 → 26

Fonctions `_copyBeforeSchema26` et `_migrateToSchema26` :

1. **Copie de sûreté.** `VACUUM INTO` écrit un fichier temporaire `.part`, puis le renomme en `inventory.pre-v26.sqlite`, à côté de la base du profil. La copie n'est prise qu'une fois. Un `.part` laissé par une interruption est remplacé, jamais pris pour une copie achevée. Ce mécanisme est **transitoire** (§9, S-46).
2. `PRAGMA foreign_keys = OFF`, **vérifié** avant la transaction. Ce pragma est sans effet à l'intérieur d'une transaction ; sans lui, la reconstruction de `nodes` propagerait des suppressions en cascade.
3. **Une transaction explicite**. Drift n'en ouvre pas pour `onUpgrade`. Elle contient :
   - la création des cinq tables ;
   - la reconstruction de `nodes` (`TableMigration`, imbriquée par point de sauvegarde) ;
   - les index ;
   - la reprise de `node_documents` ;
   - la comparaison des comptes : un lien par ancienne ligne, un document par fichier distinct ;
   - `DROP TABLE node_documents` ;
   - `foreign_key_check` vide et `integrity_check` = `ok`, sinon `SchemaMigrationException` ;
   - **`PRAGMA user_version = 26` écrit dans la transaction**. Drift écrit la version après `onUpgrade`, hors transaction : l'écrire ici la valide avec les données.
4. Reprise documentaire. Le document prend l'identifiant de la plus ancienne ligne du fichier, selon `(created_at, id)`. Chaque ancienne ligne devient un lien de même identifiant, même bien, même ordre et même date. Valeurs : `qualification = unqualified`, `origin = migration`, empreinte nulle.

**Échec.** La base reste en 25 et l'exception remonte à l'ouverture du profil (`ProfileController`). L'écran de récupération existant s'affiche, avec « Réessayer » et l'ouverture de l'autre profil ; aucune action destructive n'est proposée. Une nouvelle tentative rejoue l'étape entière.

### 2.4 Sauvegarde (données 11)

- **Encadrement :** format 2 inchangé.
- **Charge utile 11 :** `documents`, `document_links`, `acquisitions`, `acquisition_lines`, `acquisition_field_states`, `host_node_id` sur les nœuds. `node_documents` disparaît. Contrôle de forme par table (`_schema11Tables`).
- **Imports 1 à 10 :** `node_documents` est converti selon la règle de la migration. Différences : `origin = restore`, empreinte reprise du manifeste vérifié. Les identifiants sont conservés. `host_node_id` est nul.
- **Validation métier étendue :**
  - références (documents, liens, achats, `duplicate_of`, lignes, états) ;
  - unicité des paires document-cible ;
  - devises, dates et échelles ;
  - forme des nœuds `analysis` ;
  - rattachement : élément `analysis` actif sous la racine d'Analyse, hôte = bien actif de type `item` ou contenant ;
  - médias couvrant **tous** les documents, associés ou non.
- **Écriture (`BackupDataWriter`) :**
  - effacement dans l'ordre des dépendances ;
  - nœuds insérés parents et hôtes d'abord ;
  - achats insérés sans `duplicate_of`, rétabli ensuite par mise à jour ;
  - puis lignes, états et liens.
- **Restauration :**
  - journal `pending` → `db_ready` → `committed` inchangé ;
  - `referencedMediaRelPaths` lit `documents` ;
  - la vérification après écriture compare toutes les tables persistées (`hasPersistedCountsOf`).
- **Reprise des acquisitions :** les sources (`purchase_events`, anciens champs d'achat des biens) restent intactes dans la sauvegarde 11. La reprise elle-même relève d'E2.

### 2.5 Gouvernance

- `.cursor/rules/inventory-project.mdc` §8 : familles `V5-REF-nn` (références, conception, gouvernance), `V5-DEV-nn` (implémentation), `V5-CONS-nn` (consolidation et corrections), suffixes `-C1`, `-C2`… Rapports dans `docs/rapport-v5/`, nommés `v5-<famille>-<nn>[-c<n>]-<objet>.md`. Nomenclature expérimentale conservée.
- `.cursor/rules/inventory-project.mdc` §11 : renvoi vers le §8.
- `.cursor/rules/inventory-engineering.mdc` : **non modifié** (§10).

### 2.6 Autres fichiers

- `.gitignore` : exception `!test/fixtures/**/*.sqlite`. La base de référence v25, dont dépend le test de migration, était exclue par la règle `*.sqlite` et n'aurait pas été versionnée.
- Fixture `test/fixtures/v25/inventory_v25.sqlite`. SHA-256 `fe254f223682fb0bce87d1809d367ca9a34973866ab7bae89ee47b0b53fcb370`. Produite par le moteur `v5-base` via son API publique : 11 nœuds, 4 `node_documents` dont un fichier partagé, un événement d'achat, des mouvements de Stock, une action et un rappel. À ne pas régénérer avec le code courant.
- `drift_schemas/drift_schema_v25.json` et `drift_schema_v26.json`.

---

## 3. Écarts à V5-REF-07, justifiés

| V5-REF-07 | Réalisé | Justification |
|---|---|---|
| Montants `*_cents` entiers, I8 « unités mineures » | `*_amount` entiers et `amount_scale` 0..6 par achat | Mandat §3.2 : « devise d'origine avec une précision adaptée ». Certaines devises ont 0 ou 3 décimales et certains prix unitaires plus de 2. I8 est conservé dans son principe : entiers, devise explicite, aucune somme entre devises |
| `quantity` entier ≥ 1 (limite §15.2) | `quantity_value`, `quantity_scale` 0..6, `quantity_unit` | Mandat §3.2 : « quantités fractionnaires conservées fidèlement » |
| §6 : « chaque ligne `node_documents` devient un document, même identifiant, même `rel_path` » | Lignes au même `rel_path` : **un** document (la plus ancienne garde son identifiant), un lien par ligne | `rel_path` est unique dans `documents` : deux lignes sur le même fichier désignent le même original. Les identifiants des anciennes lignes survivent comme identifiants de liens. Des fichiers distincts ne sont jamais fusionnés |
| I7 : « dissocier ne supprime aucun document » | Retirer le **dernier** lien depuis la fiche supprime le document, comme en V4 | Mandat §3.3 : adapter les opérations existantes sans introduire les parcours d'Analyse. Conserver le document exigerait « À traiter », qui relève d'E4. Un document encore associé est toujours conservé. I7 reste à réaliser en E4 (S-10) |
| §6 : empreinte des documents migrés « calculée en arrière-plan » | Empreinte nulle pour les documents migrés ; calculée pour les documents nouveaux et restaurés | Calcul différé non nécessaire à E1 (S-44) |
| §7.4 : préalables (journal vide, espace disque, ouverture en lecture seule) | Pas de contrôle explicite. Un échec laisse la base en 25 et conduit à l'écran de récupération | La garantie d'intégrité est tenue par la transaction ; le mode lecture seule demanderait un parcours nouveau (S-43) |
| I5 et §3.1 : hôte = bien | Le CHECK SQL contraint l'élément rattaché. La nature de l'hôte (bien actif) est contrôlée par la validation de sauvegarde ; le moteur la contrôlera en E5 | Un CHECK ne peut pas lire une autre ligne |
| — | `createNode` refuse `analysis` | Aucun nœud d'Analyse ne doit apparaître avant E2/E5 |

---

## 4. Contrat de sauvegarde (changements)

| Point | Données 10 | Données 11 |
|---|---|---|
| Encadrement | Format 2 | Format 2 (inchangé) |
| Documents | `node_documents` | `documents` + `document_links` (documents sans lien admis) |
| Acquisitions | — | `acquisitions`, `acquisition_lines`, `acquisition_field_states` |
| Nœuds | — | `host_node_id` ; `space = analysis` |
| Médias | Fichiers référencés par `node_documents` et les photos | Tous les `documents` et les photos |
| Imports | 1–10 | 1–11 ; 1–10 convertis (§2.4) |

Une version antérieure d'Inventory refuse une sauvegarde 11 dès l'en-tête, par le mécanisme existant.

---

## 5. Preuves de migration et de conservation documentaire

`test/core/database/schema26_migration_test.dart`. Toutes les bases sont ouvertes avec `PRAGMA foreign_keys = ON` dès la connexion. La migration ne profite donc d'aucun réglage par défaut.

| Preuve exigée (§3.7) | Test | Résultat |
|---|---|---|
| Migration depuis 25 | Fixture v25 : tables métier identiques ligne à ligne ; 4 documents et 4 liens repris, identifiants, dates et ordre conservés ; `node_documents` supprimée ; contrôles FK et intégrité vides ; copie de sûreté intacte, restée en 25 | Réussi |
| Copie de sûreté interrompue | Un `.part` préexistant est remplacé ; la copie finale est complète | Réussi |
| Liens multiples | Fichier partagé : un document, deux liens. Retirer un lien conserve le document ; retirer le dernier libère le chemin | Réussi |
| Base neuve | Schéma migré identique au schéma neuf (tables, colonnes, index, clés étrangères, comparés par pragmas). Contraintes : rattachement, `ended`, refus de `createNode`, quantité fractionnaire, USD à l'échelle 3, états, liens multiples, RESTRICT, cascades, `duplicate_of` SET NULL | Réussi |
| Documents sans lien | Base neuve et sauvegarde (§7) | Réussi |
| Échec réel | Ligne `node_documents` orpheline : `SchemaMigrationException`, base restée en 25, intacte | Réussi |
| Isolement des profils | Deux bases : l'échec de l'une laisse l'autre migrée | Réussi |

---

## 6. Preuves d'interruption

Le mandat exige : « ne pas considérer une transaction comme suffisante sans preuve de son comportement effectif en cas d'interruption ».

**Méthode.** Une sonde (`InventoryDatabase.probed`) intervient à quatre étapes de la transaction :
- `started` ;
- `nodesRebuilt` : après la reconstruction de `nodes`, la table d'origine est déjà supprimée dans la transaction ;
- `documentsCopied` ;
- `beforeCommit` : après `user_version = 26`.

À chaque étape, la sonde **copie le fichier de base et son journal tels qu'ils sont sur le disque**, comme une coupure d'alimentation les laisserait, puis lève une exception. L'essai est conduit en mode de journal **DELETE** (celui de l'appareil, par inspection : ni `drift_flutter` ni l'application ne fixent `journal_mode`) et en mode **WAL**.

| Constat (8 cas) | Résultat |
|---|---|
| Copie « après coupure » rouverte | En 25, `node_documents` et données intactes, aucune table nouvelle, aucune table temporaire `tmp_for_copy_nodes`, `integrity_check` ok |
| Fichier vivant après l'exception | Identique |
| En DELETE, après `started` | Journal copié non vide : la récupération passe réellement par le journal de rollback |
| En WAL | Les pages non validées restent en mémoire : la base sur disque est inchangée |
| Rejeu | La migration suivante réussit entièrement |

**Limite.** La coupure est simulée par copie de fichiers au milieu de la transaction. Ce n'est ni une coupure d'alimentation ni un arrêt brutal du processus Android. La garantie repose aussi sur la journalisation SQLite, établie pour ces deux modes, et sur le fait que tout le travail, y compris `user_version`, est dans la même transaction (inspection).

**Restauration.** `test/core/backup/backup_data11_test.dart` :
- interruption **avant** `db_ready` : inventaire courant conservé, aucun document ni achat écrit, journal « non appliquée » ;
- interruption **après** `db_ready` : la récupération achève la restauration. Les médias, y compris le document sans lien, sont réactivés octet pour octet ; 3 documents et 3 liens présents.

---

## 7. Preuves de sauvegarde

`test/core/backup/backup_data11_test.dart` (8 tests) :
- **Aller-retour en données 11.** La source contient Biens ; la racine d'Analyse, un regroupement, un élément rattaché et un élément libre ; deux achats, dont un signal de doublon ; des lignes (1 unité, 2,750 m) ; un état ; 3 documents dont un sans lien ; 3 liens. Après restauration, toutes les listes 11 sont identiques, de même que les fichiers.
- **Validation.** Refus d'un hôte qui n'est pas un bien, d'un nœud d'Analyse sous Stock, d'un lien vers un document absent, d'une paire document-cible en double, d'une quantité sans échelle, et d'un document sans lien privé de son fichier (`mediaMissing`).
- **Imports 3, 9 et 10.** Documents et liens convertis, identifiants conservés, fichier partagé regroupé, fichiers distincts jamais fusionnés.
- **Import 1 (V1).** Toujours importable.

Les tests existants de sauvegarde (aller-retour V4, médias, interruptions de médias, assainissement, export) ont été adaptés à la nouvelle forme de l'instantané et passent.

---

## 8. Tests, analyse, compilation et versions

| Vérification | Résultat |
|---|---|
| Tests ciblés : migration | 17 / 17 réussis |
| Tests ciblés : sauvegarde 11 | 8 / 8 réussis |
| Suite complète (`flutter test`, avant le dernier correctif de la copie de sûreté) | 522 réussis, 4 ignorés, 0 échec |
| Suite complète (`flutter test` en parallèle, code final) | 522 réussis, 4 ignorés, 1 échec : `profiles_test` « base disparue », nettoyage du dossier temporaire (errno 145). Il s'agit de S-32 : reproduit en isolement sur `v5-base` (1 sur 6) comme sur le code final (2 sur 6), donc antérieur |
| **Suite de référence (`flutter test --concurrency=1`, code final)** | **523 réussis, 4 ignorés, 0 échec** |
| `flutter analyze` (projet entier) | 29 constats. 9 erreurs, toutes antérieures et hors `lib/` et `test/` : `build/ref11/shellprobe_test.dart` (artefact non suivi) et `integration_test/dev17_android_smoke_test.dart` (S-42). Avertissements et informations antérieurs (S-31), plus une information du nouveau test, identique à celles des tests voisins. **Aucun constat nouveau dans `lib/`** |
| Compilation Android | `flutter build apk --debug --build-number=14221` réussie. APK universel `build/app/outputs/flutter-apk/app-debug.apk`, `versionCode` 14221, `versionName` 2.0.0, SHA-256 `d073e53a3e8afbaa8c96122c6ce0aee6afb364aeef7bd09dfbb888456bbe018f`. **Non installé** |
| Tests Android natifs | Non exécutés : aucun code natif modifié |

**Versions.**
- `pubspec.yaml` reste à `2.0.0+6196`. Aucun changement de `versionName` n'est nécessaire sans installation ; le mandat l'autorise sans l'exiger.
- `versionCode` 14221 pour la compilation de contrôle, supérieur au dernier code installé (14220). Une prochaine livraison installable devra relire le code installé (`docs/dev-adb.md`).
- Schéma 26. Sauvegarde format 2, données 11.

---

## 9. Acquis préservés et réserves

### 9.1 Acquis préservés

Biens, Stock, À acheter, Actions, profils, rappels, documents et sauvegardes sont préservés : suite complète et tests adaptés, sans affaiblissement d'assertion. Les adaptations portent sur la forme des données documentaires et la version 11.

Analyse n'entre dans aucun mécanisme existant :
- les boucles d'environnement utilisent `environmentSpaces` ;
- le catalogue renvoie `false` pour `analysis` ;
- aucune navigation n'est ajoutée ;
- `createNode` refuse cet espace.

Le comportement visible de la fiche Bien est inchangé : ajout, ouverture, retrait, refus au-delà de 15 Mo, transaction unique (D09-37).

### 9.2 Réserves

| Réserve | État après V5-DEV-01 |
|---|---|
| RT2 / S-14 (atomicité, rejeu sur copie réelle) | **Partiellement levée** : atomicité prouvée (§6) ; rejeu sur copie réelle non fait |
| S-10 (suppression d'un bien et documents) | Partiellement levée (document partagé conservé) ; I7 en E4 |
| S-35 (conventions V5) | **Levée** (§2.5) |
| S-31, S-32 | Maintenues (précisions au registre) |
| Nouvelles : S-40 à S-47 | Voir le [registre](v5-suivi-consolidation.md) §5 : rejeu sur copie réelle ; chemin depuis les schémas 20–24 ; `dev17` ; préalables de migration ; empreintes des documents migrés ; RESTRICT sans message dédié ; copie de sûreté transitoire ; modification non qualifiée du référentiel universel |

**Mécanisme transitoire.** `inventory.pre-v26.sqlite`, avec son commentaire dans `_copyBeforeSchema26`. Condition de retrait : mandat de clôture de la qualification V5 sur l'appareil, après réception.

**Sonde de migration.** `InventoryDatabase.probed` est un constructeur de qualification, sans effet en production (sonde nulle). Il est conservé comme instrument de non-régression de la migration.

---

## 10. Modification non qualifiée du référentiel universel

Le commit `9e4b504` (« docs(4.1): engineering rules, testing and ADB procedures », 19/12/2026 21:17) a ajouté à `.cursor/rules/inventory-engineering.mdc` 33 lignes et en a modifié une. **Aucune décision du propriétaire autorisant cette modification n'est consignée.** Le texte final du référentiel l'exige pourtant : « Ne pas modifier ce référentiel sans autorisation explicite ». V5-DEV-01 ne modifie pas le référentiel. Le contenu exact est reproduit ci-dessous pour décision (S-47).

**Préambule, après « La maturité désigne… » :**
> L'efficacité du processus d'ingénierie constitue une responsabilité fondamentale au même titre que la qualité intrinsèque du logiciel. Elle repose sur la proportionnalité des interventions, la réutilisation du travail accompli et la maîtrise des ressources nécessaires à l'obtention des résultats.

**§1 (fin de liste) :**
> - Considérer le temps, les ressources de calcul, le coût des interventions et l'attention du propriétaire comme des ressources à préserver.
> - Rechercher le meilleur rapport entre l'effort engagé, la valeur produite et le niveau de confiance nécessaire.
> - Ne pas appliquer systématiquement aux interventions mineures les exigences de formalisation et de qualification propres aux interventions structurantes.

**§6 (après « Adapter la profondeur de l'analyse… ») :**
> - Réutiliser les connaissances, analyses et conclusions déjà établies tant que leurs conditions de validité demeurent applicables.
> - Limiter les nouvelles recherches aux informations manquantes, aux éléments modifiés et aux incertitudes pertinentes.
> - Ne pas reconstruire une compréhension déjà acquise sans raison concrète de remettre en question sa validité.

**§12.3 (fin de liste) :**
> - Préserver et réutiliser cumulativement les preuves déjà obtenues dans les limites de leur périmètre et de leurs conditions de validité.
> - Ne renouveler une qualification que lorsqu'une modification, une nouvelle information ou un changement de contexte est susceptible d'en invalider les conclusions.
> - Distinguer les vérifications nécessaires au développement courant des opérations de qualification cumulative et de livraison.
> - Regrouper les opérations coûteuses de qualification, de compilation, d'installation et de vérification en environnement réel lorsque leur exécution séparée n'apporte pas de valeur supplémentaire.
> - Ne pas déclencher automatiquement une qualification complète à la suite de chaque modification mineure.

**§13.1 (fin de liste) :**
> - Privilégier les vérifications ciblées pendant le développement et réserver les suites complètes aux étapes où elles apportent une garantie supplémentaire pertinente.
> - Ne pas multiplier les tests couvrant des garanties déjà suffisamment protégées.
> - Évaluer la valeur marginale d'une vérification supplémentaire avant de l'engager.

**§15.5 (après « Privilégier la densité… ») :**
> - Ne pas imposer un rapport autonome pour chaque intervention lorsque sa consignation dans une référence existante ou un rapport cumulatif suffit.
> - Pour une correction mineure, limiter la documentation au changement réalisé, à sa justification utile, aux vérifications pertinentes et aux éventuelles réserves.
> - Ne pas reproduire dans chaque rapport les connaissances, contraintes et garanties déjà établies dans les références applicables.

**§18 (après « Ce cycle doit rester proportionné… ») :**
> - Considérer les étapes du cycle d'intervention comme des responsabilités à satisfaire selon leur pertinence, et non comme une procédure exhaustive à répéter mécaniquement.
> - Regrouper les interventions compatibles et leurs opérations communes lorsque cela réduit les coûts sans compromettre la maîtrise des conséquences.
> - Poursuivre de manière autonome les étapes couvertes par le mandat, sans introduire de validations intermédiaires dépourvues de nécessité réelle.
> - Ne pas transformer chaque correction, précision ou ajustement en un nouveau cycle complet de développement et de livraison.

**§19 (après « Arrêter les optimisations… ») :**
> - Considérer le coût des travaux supplémentaires au regard de leur bénéfice réel avant de prolonger une intervention.
> - Arrêter les recherches, analyses, vérifications et opérations de formalisation lorsque les informations supplémentaires attendues ne justifient plus l'effort engagé.

**Règle finale :** l'ancienne question 13 devient la question 14. Une nouvelle question 13 est insérée :
> 13. L'effort engagé et les travaux supplémentaires envisagés sont-ils proportionnés à la valeur produite, aux risques réels et au niveau de confiance nécessaire ?

**Maximes ajoutées :**
> **Capitaliser sur le travail accompli plutôt que le recommencer.**
> **Rechercher la qualité du résultat sans gaspiller les ressources nécessaires à son obtention.**

Reproduction : `git show 9e4b504 -- .cursor/rules/inventory-engineering.mdc`.

---

## 11. Actualisations documentaires

| Document | Actualisation |
|---|---|
| Référentiel fonctionnel | SAU-01 (schéma 26), SAU-02 (données 11, imports 1–11), BIE-06 (règle du dernier lien, persistance `documents` / `document_links`, I7 restant à réaliser). Annexe A : ligne « Fondations d'Analyse » avec son niveau (implémentation présente, aucun parcours, non installé, RT2 partielle). Aucune autre entrée n'est modifiée ; les entrées d'Analyse restent à actualiser en E8 (NAV-01, TAC-06, TAC-15, REP-04, RET) |
| `docs/INDEX.md` | §6.8 : registre des mandats V5 et grandeurs techniques ; renvoi dans le tableau d'orientation |
| `docs/rapport-v5/README.md` | Section « Implémentation V5 » |
| Blueprint V5 §11 | Ligne « Modèle transactionnel et associations multiples ; fondations d'Analyse » |
| `docs/testing.md` | En-tête V5-DEV-01 : schéma, données, tests de migration et de sauvegarde, fixture |
| `v5-suivi-consolidation.md` | S-10, S-14, S-31, S-32, S-35 actualisés ; S-40 à S-47 ouverts |
| `inventory-project.mdc` | §8 (conventions V5), §11 (renvoi) |

---

## 12. Conditions avant installation sur l'appareil de référence

Avant toute installation d'une version au schéma 26, il faut, dans l'ordre :

1. Un mandat qui autorise l'installation.
2. Une `.invbackup` exportée par le propriétaire depuis la version installée, et une archive des données privées selon `docs/dev-adb.md`.
3. **Le rejeu de la migration sur une copie de la base réelle de chaque profil existant**, hors appareil, avec :
   - comptes ;
   - identifiants et ordre des documents ;
   - fichiers présents et intacts (empreintes) ;
   - `foreign_key_check` et `integrity_check` ;
   - copie de sûreté vérifiée ;
   - puis export en données 11 depuis la copie migrée et restauration dans une base vierge.

   Cette étape conditionne la levée complète de RT2 (S-14, S-40).
4. L'examen de S-43 (préalables de migration).
5. Une installation cumulative `install -r` seulement, avec un `versionCode` supérieur au code installé.

---

## 13. Verdict

**E1 réalisée sous réserves techniques identifiées.**

**Prête pour E2.** Le modèle, les documents partagés, la migration et la sauvegarde 11 sont en place et qualifiés par tests ; les sources de la reprise sont conservées. Aucune réserve ouverte ne bloque le développement d'E2.

**L'installation sur l'appareil n'est pas autorisée par ce verdict.** RT2 n'est que partiellement levée : la qualification sur une copie de la base réelle (§12) reste obligatoire. Aucune donnée réelle n'a été migrée.

**Niveaux de preuve :**
- implémentation présente ;
- qualification technique : tests ciblés, suite complète, analyse statique, compilation ;
- comportement observé en exécution de test : interruptions de migration et de restauration.

Restent à faire : intégration dans un parcours (aucun en E1), qualification sur appareil et réception.

Arrêt après livraison. E2 n'est pas engagée. Aucun commit ni push.
