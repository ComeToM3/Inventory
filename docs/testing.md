# Socle permanent de tests — Inventory

**Référence :** V3-ARCH-05 · aligné V3-FINAL-02  
**Version applicative de réception V3 :** `2.0.0+4098` / Motorola **6098** / schéma SQLite **18**  
**Enrichissement V4-03 :** `2.0.0+4099` / Motorola **6099** / schéma SQLite **19** / sauvegarde données **5** (`actions`)  
**Après V4-07 :** `2.0.0+6126` / Motorola arm64 **8126** / schéma SQLite **22** / sauvegarde format **2** / données **7** (`actions`+`notes`, `reminders`) — imports **1–7**  
**Référence produit :** `docs/Inventory-v3.md` (sections A–I) ; Actions/rappels : `docs/v4-contrats-actions-rappels.md`  
**Actualisation V4-REF-10 :** `2.0.0+6196` / appareil **14199** / schéma SQLite **25** / sauvegarde format **2** / données **10** ; sorties de qualification isolées (§7)  
**Actualisation V4-REF-21 :** cadence de qualification (§9) — vérifications ciblées pendant le développement, qualification cumulative à la clôture d’un ensemble cohérent  
**Actualisation V5-DEV-01 :** schéma SQLite **26** / sauvegarde format **2** / données **11** (imports **1–11**). Migration 25 → 26 : `test/core/database/schema26_migration_test.dart`, sur la base de référence `test/fixtures/v25/inventory_v25.sqlite` (produite par le moteur `v5-base` ; à ne pas régénérer avec le code courant). Interruptions injectées par `InventoryDatabase.probed` (`MigrationStage`). Sauvegarde 11 et imports 1, 3, 9, 10 : `test/core/backup/backup_data11_test.dart`. Empreinte du schéma : `drift_schemas/drift_schema_v26.json`

**Actualisation V5-DEV-02 :** règles pures d'Analyse (montants exacts, agrégation, projection, planification de la reprise, intégrité) : `test/core/domain/analysis/analysis_domain_test.dart`. Opérations du moteur (reprise idempotente et atomique par échec injecté via trigger SQLite, S-12, rattachements, suppression pour erreur, documents, profils, exclusion de la propagation d'environnement) : `test/core/domain/analysis/analysis_engine_test.dart`. Reprise après restauration de données 10 et 11 : `test/core/backup/backup_data11_test.dart`  
**Actualisation V5-DEV-03 :** espace Analyse. Patrimoine de référence partagé : `test/app/analysis/analysis_fixture.dart`. Projection, agrégats, états, actualisation, profils : `test/app/analysis/analysis_tree_controller_test.dart`. Cinq destinations, lecture seule, consultations, vide, actualisation visible : `test/app/analysis/analysis_space_test.dart`. Sa preuve visuelle (polices réelles du SDK, captures PNG) n'est exécutée que sur demande : `FLUTTER_ROOT=<sdk> INVENTORY_VISUAL_PROOF=<dossier> flutter test test/app/analysis/analysis_space_test.dart` ; elle est ignorée dans la suite courante  
**Actualisation V5-DEV-04 :** parcours d'acquisition et patrimoine documentaire. Moteur (conservation I7, `acquireNeed` et portée du prix, gel des anciens champs, qualification et appartenance, `saveAcquisition`, conséquences des suppressions, profils) : `test/core/domain/analysis/analysis_e4_engine_test.dart`. Écrans (commande « Analyse » des biens, fiche et consultation d'acquisition, suppressions, choix de portée du prix) : `test/app/analysis/analysis_e4_screens_test.dart`. Outils de preuve visuelle partagés : `test/app/analysis/visual_proof.dart` ; preuve E4 sur demande : `FLUTTER_ROOT=<sdk> INVENTORY_VISUAL_PROOF=<dossier> flutter test test/app/analysis/analysis_e4_screens_test.dart --plain-name "preuve visuelle E4"`
**Actualisation V5-DEV-05 :** organisation d'Analyse. Moteur (lecture sans écriture, « Services » au premier besoin, rattachement, déplacement depuis Analyse, indicateur, terminaison, suppression, acquisitions successives, profils) : `test/core/domain/analysis/analysis_e5_engine_test.dart`. Écrans (indicateur dans Biens, création, terminaison, suppression, renommage d'un bien relu dans Biens) : `test/app/analysis/analysis_e5_screens_test.dart`. Preuve E5 sur demande : `FLUTTER_ROOT=<sdk> INVENTORY_VISUAL_PROOF=<dossier> flutter test test/app/analysis/analysis_e5_screens_test.dart --plain-name "preuve visuelle E5"`  
**Actualisation V5-CONS-01 :** schéma 26 et données 11 inchangés. La suite complète de V5-DEV-05 (629 réussis, 0 échec, 7 ignorés) a été réutilisée, sans relance, le mandat l'autorisant en l'absence de modification. La migration, la reprise et la restauration ont été qualifiées sur une copie privée de la base réelle, hors dépôt. Appareil : `versionCode` 14222  
**Actualisation V5-CONS-03 :** préconditions de migration 26 dans `test/core/database/schema26_migration_test.dart` (journal `db_ready`, espace insuffisant, journal `pending`). Contenu de l’aide : `test/app/help_screen_test.dart`. Suite complète non relancée.  
**Actualisation V5-CONS-04 :** continuité chromatique du démarrage. Miroir launch (`dominantDeep`, accents) : `test/app/appearance/harmony_launch_cache_test.dart`. Ressources natives (21 splash, absence pétrole/menthe, contrastes logo) : `test/app/appearance/harmony_launch_resources_test.dart`. Logo Flutter : `test/app/appearance/inventory_launch_mark_test.dart`. Suite `test/app/appearance/` et `test/app/profiles_test.dart` exécutées. Suite complète non relancée.  
**Actualisation V5-CONS-05 :** identité ScoopInventoryBox. Géométrie, trajectoire et amortissement : `test/app/appearance/scoop_inventory_box_test.dart`. Chargement Flutter, réduction d’animations, interruption : `test/app/appearance/inventory_launch_mark_test.dart`. Rasters Android : `test/app/appearance/harmony_launch_resources_test.dart`. Suite `test/app/appearance/` (52) et `test/app/profiles_test.dart` (9) exécutées. Suite complète non relancée.  
**Actualisation V5-CONS-06 :** continuité visuelle du démarrage. Splash natif sans logo final : `test/app/appearance/harmony_launch_resources_test.dart`. Animation Flutter dès l’entrée de trajectoire : `test/app/appearance/inventory_launch_mark_test.dart`. Tests ciblés exécutés (14). Suite complète non relancée.  
**Actualisation V5-CONS-07 :** démarrage statique. Splash natif avec pose finale centrée : `test/app/appearance/harmony_launch_resources_test.dart`. Chargement Flutter statique, canevas 192 dp : `test/app/appearance/inventory_launch_mark_test.dart` et `test/app/appearance/scoop_inventory_box_test.dart`. Tests ciblés exécutés (12). Suite complète non relancée.  
**Actualisation V5-CONS-08 :** proportions de démarrage. Cercle utile 192 dp, marge 29,2 %, raster splash 288 px non qualifié : `test/app/appearance/scoop_inventory_box_test.dart` et `test/app/appearance/harmony_launch_resources_test.dart`. Chargement Flutter : `test/app/appearance/inventory_launch_mark_test.dart`. Tests ciblés exécutés. Suite complète non relancée.  
**Actualisation V5-CONS-09 :** grille des harmonies. Cases carrées, colonnes, sélection, persistance, résumé Paramètres : `test/app/appearance_settings_page_test.dart`. Non-régression Paramètres : `test/app/settings_screen_test.dart`. Catalogue : `test/app/appearance/chromatic_harmony_test.dart`. Tests ciblés exécutés (23). Suite complète non relancée.  
**Actualisation V5-CONS-09-C1 :** composition des cases (dominante, trois cercles, noms sans troncature, quatre colonnes de référence). `test/app/appearance_settings_page_test.dart`. Tests ciblés exécutés (7). Suite complète non relancée.  
**Actualisation V5-CONS-10 :** gestion assistée des sauvegardes. Nommage, états de protection, historique local : `test/core/backup/backup_assist_test.dart`. Non-régression export et restauration : `test/core/backup/`. Page Paramètres et aide : `test/app/settings_screen_test.dart`, `test/app/help_screen_test.dart`, `test/app/profiles_test.dart`. Tests ciblés exécutés. Suite complète non relancée.  
**Actualisation V5-CONS-11 :** structures initiales pédagogiques. Catalogue 3/5/5, natures, LIN-02 : `test/core/environment_catalog_test.dart`. Constitution, confirmation, propagation, structures antérieures, non-réécriture : `test/core/domain/environment_stock_structure_test.dart`. Règle de constitution : `test/core/environment_constitution_test.dart`. Profils vierges et assistance : `test/app/environment_assistance_test.dart`, `test/app/environment_preferences_test.dart`. Nettoyage Windows de `test/app/profiles_test.dart` : quelques essais si `photos/` ou `documents/` sont encore tenus. Suite complète : 654 réussis, 7 ignorés, 0 échec.  
**Actualisation V5-CONS-12 :** aperçu et conséquences des rappels : `test/app/reminders_settings_preview_test.dart`. Densité de rangée et colonnes : `test/app/tree/tree_hierarchy_density_test.dart`. Non-régression Paramètres : `test/app/settings_screen_test.dart`. Socle arborescent : `test/app/tree/`, `test/app/tree_path_convergence_test.dart`. Suite complète : 658 réussis, 7 ignorés, 0 échec.  
**Actualisation V5-CONS-13 :** qualification physique sur appareil, sans modification de code. Suite complète non relancée.
**Commande de référence :** `flutter test --concurrency=1`

Ce document définit l’organisation et les règles du filet de non-régression. Il ne remplace ni les documents directeurs ni la référence V3, ni les rapports de mandat. Les futurs mandats enrichissent ce socle lorsqu’un **contrat fonctionnel est approuvé**.

**Portée relative des validations :** un test vert, une analyse statique, une observation partielle ou une réception favorable ne prouvent que le périmètre effectivement exercé. Aucun de ces niveaux ne se substitue automatiquement aux autres (voir `.cursor/rules/inventory-engineering.mdc` §12 et `.cursor/rules/inventory-project.mdc` §7).

---

## 1. Organisation

| Zone | Rôle |
|---|---|
| `test/core/domain/` | Invariants métier (`InventoryEngine`, Stock, À acheter, organise, noms, racines) |
| `test/core/database/` | Schéma courant, contraintes SQLite, réouverture |
| `test/core/backup/` | Export, restauration, médias, interruptions, formats pris en charge |
| `test/core/icons/` | Contrat `InventoryIconResolver` (priorité manuelle / automatique) |
| `test/app/tree/` | `TreeGesturePolicy`, `TreeInteractionCoordinator`, `TreeGeometryPolicy` |
| `test/app/` | Contrôleur / navigation / historique / recherche (sans figer le layout) |
| `test/helpers/engine_fixtures.dart` | Racines permanentes + `createUnderRoot` |

Les tests ne doivent **pas** dépendre de l’inventaire personnel de l’appareil.

---

## 2. Niveaux de vérification

| Niveau | Quand l’utiliser | Limite |
|---|---|---|
| Unitaire | Règles déterministes, transitions, politiques | Ne prouve pas le doigt |
| Persistance | FK, atomicité, réouverture, schéma 22 | Bases isolées (mémoire / temp) |
| Widget | Raccordement présentation ↔ coordinateur / contrôleur | Fragile si lié à la structure exacte des widgets |
| Intégration | Parcours multi-couches (backup + médias) | Pas un substitut de réception |
| Réception physique | Gestes, clavier Android, défilement, SAF, caméra | Obligatoire pour la qualité tactile |

Ne pas reproduire chaque garantie à tous les niveaux.

---

## 3. Garanties protégées (permanentes)

- Identité stable (renommage, déplacement) et `icon_key` manuelle.
- Hiérarchie : racines permanentes, `parentRequired`, cycles, frontières d’espaces.
- Valorisation exclusive, agrégations, cycle de vie retrait / suppression.
- Stock (5 niveaux : 1 / 3/4 / 2/4 / 1/4 / 0) et À acheter (création, acquisition, abandon, atomicité).
- Schéma courant : pas de tables catégories / colonne `show_advanced`.
- Sauvegarde / restauration : ids, relations, médias, actions (+ notes), rappels (états temporels), refus corrompu, recovery ; post-restore `cancelAll`+`reconcileAll`.
- Coordinateur : exclusivité sous-ligne, priorité, protection brouillon **création**, sessions.
- Gestes : matrice d’éligibilité, isolation touchSlop drag / balayage.
- Géométrie : hold d’ancrage pendant interaction / viewport réduit (relations, pas pixels).

Hors filet automatisé (réception) : triple clic au doigt, appui moyen 350 ms, clavier, ancrage « agréable », dialogues système.

---

## 4. Fixtures

Utiliser `EngineFixtures` (`goodsRoot` / `stockRoot` / `toBuyRoot` / `createUnderRoot`).

- Tout élément actif concerné a un parent (racine permanente ou descendant).
- Les générateurs d’id de backup démarrent à **≥ 100** pour éviter la collision avec les suffixes de racines (010 / 011 / 012).
- Ne jamais affaiblir un invariant métier pour faire passer une ancienne fixture.

---

## 5. Règles d’évolution de la suite

**Créer** un test seulement pour un contrat approuvé, un invariant durable ou une régression historique démontrée.

**Adapter** lorsque le modèle a évolué (ex. racines permanentes) mais que l’intention du test reste valide.

**Supprimer** lorsqu’il protège exclusivement une fonctionnalité abandonnée, une architecture morte, ou une assertion pixel / structure de widgets sans valeur contractuelle.

**Ignorer (`skip: true`)** uniquement avec justification explicite dans le nom ou un commentaire ARCH ; ne pas laisser d’échecs historiques inexpliqués.

Interdit : objectif de couverture de lignes ; tests sur méthodes privées ; mocks qui masquent le comportement réel ; temporisations arbitraires ; dépendance de production ajoutée seulement pour un test.

Réserve documentée (ARCH-03 / ARCH-05) : un **renommage modifié** n’est pas protégé comme un brouillon de création. Ne pas introduire de dialogue de confirmation sans validation utilisateur.

---

## 6. Commandes

```bash
# Suite permanente (recommandé sous Windows si sqlite3.dll verrouillé : --concurrency=1)
flutter test --concurrency=1

# Sous-ensembles
flutter test test/core/domain/
flutter test test/core/backup/
flutter test test/app/tree/
flutter analyze lib test

# Vérification ciblée (§9) : un fichier, un groupe ou un test
flutter test test/core/domain/environment_stock_structure_test.dart
flutter test test/app/environment_assistance_test.dart --plain-name "orientation et structure de base"
flutter analyze lib/app/environment test/app/environment_assistance_test.dart
```

Si `PathAccessException` sur `build/native_assets/windows/sqlite3.dll` : terminer `flutter_tester.exe` / `dart.exe`, supprimer le DLL verrouillé, relancer.

Pas d’incrément de build ni d’APK lorsque seules les suites / la documentation de tests changent.

Exclusions documentées (ARCH-05) : 4 tests `skip` (FAB Material, recherche expansion, 2 scénarios `node_move` multi-racines) — ne pas les rouvrir sans besoin fonctionnel.

---

## 7. Sorties de qualification et preuves historiques (V4-REF-10)

Les tests de sondage et les outils qui produisent des annexes de qualification ne doivent jamais réécrire les preuves historiques versionnées sous `docs/`.

| Mécanisme | Rôle |
|---|---|
| `test/helpers/qualification_output.dart` | `qualificationOutputFile('docs/…')` (tests et outils Dart) |
| `tool/qualification_paths.py` | `qualification_path('docs/…')` (outils Python) |

- **Par défaut :** la sortie est écrite sous `build/qualification/<chemin sous docs/>`. Ce dossier est ignoré par Git, et il est régénérable et comparable à l’annexe historique.
- **Promotion explicite :** `INVENTORY_PROMOTE_QUALIFICATION=1` écrit au chemin documentaire. La modification apparaît alors dans `git status`. Elle n’est admise que dans un mandat qui l’autorise et doit être commitée avec son rapport.
- **Concernés :** les sondages `title_linguistics_sondage_test`, `icon_semantic_sondage_test`, `icon_c8_lexical_sondage_test`, `icon_c9_qualification_sondage_test` et `icon_c10_consolidation_sondage_test`, ainsi que les outils `eval_title_linguistics.dart`, `prepare_blank_inventory_test.dart`, `gen_icon_planche_c1.py`, `gen_c6_deliverables.py`, `gen_c7_planche.py`, `qualify_c7.py`, `enrich_c8_lexicon.py`, `qualify_c9_lexicon.py`, `render_harmony_proofs.py`, `_gen_ref06_referentiel.py` et `_gen_ref06c1_merge.py`.
- `_gen_ref06*` ont produit la version initiale du référentiel fonctionnel. Celui-ci est **maintenu à la main** depuis V4-REF-06-C2 : ne jamais promouvoir leur sortie, au risque d’écraser la norme courante.
- Les aides UX historiques conservées par V4-REF-10-C1 (`_qualify_ux03_c3`, `_qualify_ux03_c4`, `_qualify_ux04`, `_assemble_ux03_c3`, `_gen_ux03_c3_palettes`) **ne sont pas isolées** : elles écrivent dans leurs annexes ou dans `lib/`. Leurs conditions d’exécution sont dans `docs/INDEX.md` §4.3.
- `qualify_c7.py`, `enrich_c8_lexicon.py` et `qualify_c9_lexicon.py` réécrivent aussi `lib/core/icons/` et `tool/gen_icon_dictionary.py`. Ce sont des transformations historiques des lots V4-09, à ne relancer que dans un mandat qui l’autorise.

## 8. Tests hors suite par défaut

`integration_test/dev17_android_smoke_test.dart` (parcours V1 DEV-17 : menu de types sur le FAB, prix par interrupteur, fiche au tap, commandes par info-bulle) est **obsolète par construction**. Les dispositions qu’il exerce ont été remplacées (création inline, roulette de valorisation, TAC-01, MSG-01) et `AppStrings.addInside` n’existe plus. Il ne compile pas. Son actualisation suppose un nouveau parcours de référence et une exécution sur appareil, donc un mandat dédié. Il n’est pas inclus dans `flutter test`.

## 9. Cadence de qualification (V4-REF-21)

Les vérifications suivent le rythme des modifications. Une exécution exhaustive après chaque modification intermédiaire coûte sans apporter d’information nouvelle ; elle est réservée à la clôture.

**Pendant le développement** (modification intermédiaire, correction en cours, itération sur un test) :

- Exécuter les tests **ciblés** du contrat touché : fichier, groupe ou test (`--plain-name`).
- Y ajouter les tests des **mécanismes partagés** effectivement touchés. Le socle arborescent concerne `test/app/tree/` et les quatre espaces. Le moteur et ses transactions concernent `test/core/domain/`. La sauvegarde, le schéma et les préférences sauvegardées concernent `test/core/backup/` et `test/core/database/`.
- Lancer `flutter analyze` sur les fichiers et dossiers modifiés.
- Ne pas compiler l’APK, ne pas installer, ne pas rédiger de rapport de livraison.
- Un échec ciblé se traite avant de poursuivre. Il ne se contourne ni par une suite plus large, ni par l’affaiblissement d’une assertion (§5).

**À la clôture d’un ensemble cohérent de modifications** ou **sur demande explicite du propriétaire** :

- suite complète `flutter test --concurrency=1` ;
- analyse cumulative `flutter analyze lib test`, en distinguant les constats préexistants des constats introduits ;
- compilation et installation cumulative selon `docs/dev-adb.md`, si le mandat les autorise ;
- rapport de livraison, avec les résultats et leur niveau de preuve (`inventory-project.mdc` §7).

Ces quatre opérations sont regroupées une seule fois par ensemble. Ensuite, une correction mineure se requalifie par tests ciblés. La suite complète n’est relancée que si la correction touche un mécanisme partagé ou si une nouvelle livraison est produite.

**Ensemble cohérent :** le périmètre livrable d’un mandat, avec ses compléments `-Cn` lorsqu’ils sont livrés ensemble, ou un regroupement désigné par le propriétaire.

**Restitution :**

- Un rapport nomme le niveau exécuté : tests ciblés (fichiers cités) ou suite complète (résultat `réussis / ignorés / échecs`).
- Des tests ciblés verts ne s’annoncent jamais comme « suite complète » ni comme « absence de régression ».
- Une livraison sans suite complète le déclare, avec sa raison.

**Garanties inchangées :**

- Aucun test n’est retiré ni ignoré pour alléger la cadence.
- Les garanties permanentes (§3) et les règles d’évolution (§5) s’appliquent à chaque clôture.
- La suite complète reste la condition de toute livraison installée.
