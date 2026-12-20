# V4-REF-10 — Sécurisation et pérennisation du patrimoine documentaire et technique

**Date :** 17 décembre 2026 · **Mandat :** V4-REF-10 · **Cycle :** Inventory 4.1  
**Point de départ :** `main` = `origin/main` = `5379791` · **Version produit :** `2.0.0+6196` (inchangée) · schéma 25, sauvegarde 2 / données 10 (inchangés)  
**Nature :** intervention documentaire, de tests et d’outillage. Aucune modification applicative, aucune compilation ni installation, aucune intervention sur l’appareil.

## Synthèse

Le patrimoine produit par V4-REF-05 à V4-REF-09-C1 (référentiel fonctionnel, index, règles projet, rapports, preuves, générateurs) n’était pas versionné. Il l’est désormais et il est publié sur `origin/main`. Les tests et outils qui réécrivaient des preuves historiques (D09-33) écrivent désormais sous `build/qualification/`. La promotion vers `docs/` exige une opération explicite. Les tests périmés (D09-32) sont actualisés : la suite passe sans échec. La procédure `versionCode` (D09-31) décrit le mécanisme réel. Les trois principes demandés sont intégrés aux documents directeurs. Restent hors Git, volontairement ou faute de statut : `lab/`, `proto/`, les aides UX ponctuelles exclues par V4-REF-04, les copies de données utilisateur et la suppression non documentée de `.github/copilot-instructions.md`.

---

## 1. État initial

- **Git :** `main` alignée sur `origin/main` (0/0) au commit `5379791`. Le worktree `experiment/v5-01` n’a pas été touché.
- **Non versionnés :** référentiel fonctionnel permanent, `docs/INDEX.md`, `docs/INDEX-ARCHIVES.md`, `.cursor/rules/inventory-project.mdc`, rapports V4-REF-05 à 09-C1, annexes `_v4-ref-06-c1/` et `_v4-ref-09/` (avec les preuves physiques C1), sources `tool/_ref06*`.
- **Modifiés non commités :** référentiel universel (V4-REF-08), documents directeurs, `Inventory-v3.md`, `invetory-v4.md`, contrat Actions et rappels, `dev-adb.md`, `testing.md` (V4-REF-07/08).
- **Suppression non commitée :** `.github/copilot-instructions.md`, dont le statut n’est documenté par aucun rapport.
- **Ignorés mais cités comme sources de reproductibilité :** `tool/_gen_ref06_referentiel.py`, `tool/_gen_ref06c1_merge.py` (rapports V4-REF-06 et C1).
- **Qualification (REF-09) :** 248 réussis, 4 ignorés, 3 échecs (D09-32). `flutter test` réécrivait `_v4-09-c2/sondage-interpretation.tsv` (D09-33). `dev-adb.md` décrivait une série `8xxx` démentie par l’appareil (14199) (D09-31).
- **Empreintes de référence :** 1968 fichiers de `docs/` (suivis et non suivis) et 205 fichiers applicatifs (`lib/`, `android/`, `pubspec.yaml`, `pubspec.lock`), relevés en SHA-256 avant toute intervention (`build/ref10/*-sha-before.txt`, local).

## 2. Références applicables

- Mandat V4-REF-10 (§3.1 à 3.8).
- `.cursor/rules/inventory-engineering.mdc` §3, §4, §10, §13, §14 et §16 ; `inventory-project.mdc` §1, §5, §7, §8 et §9.
- V4-REF-04 : organisation des commits et exclusions volontaires.
- Registre et matrice V4-REF-09, rapport C1 : D09-31, D09-32, D09-33, état initial.
- Référentiel fonctionnel : DON-01, SAU-01 et SAU-02 (schéma et formats), IDN-04 (parcours complémentaires), MSG-01.
- `docs/testing.md`, `docs/dev-adb.md`.

## 3. Documents consolidés

| Document | Intervention REF-10 |
|---|---|
| `Inventory-Philosophy.md` | Principes A et B (§4) |
| `Inventory-UX-Principles.md` §2 ter | Principe C (§4) |
| `docs/testing.md` | Versions courantes ; §7 sorties de qualification et promotion ; §8 test d’intégration obsolète |
| `docs/dev-adb.md` | Procédure `versionCode`, variantes, contrôles d’installation (§10) |
| `docs/INDEX.md` §6.5 | Ligne « Livré (V4-REF-10) » |
| `_v4-ref-09/registre-divergences.md` | Section ajoutée « Suivi V4-REF-10 » ; entrées REF-09 et C1 inchangées |
| `_v4-ref-09/synthese-preparation-v4-ref-10.md` | §0 bis ajouté ; tableau approuvé à C1 inchangé |

Cohérence (§3.3) : les points d’entrée (`INDEX.md`, référentiel fonctionnel, règles projet) sont désormais versionnés et reliés. Les liens relatifs de `INDEX.md`, `INDEX-ARCHIVES.md`, du registre et de la synthèse ont été contrôlés : aucune cible manquante après ce commit. Les statuts documentaires posés par V4-REF-07 sont conservés. Aucun arbitrage n’a été tranché et les archives n’ont pas été réorganisées.

## 4. Principes et localisation

Les principes sont intégrés aux documents qui portent déjà la responsabilité correspondante. Ils ne créent ni document concurrent ni répétition, et n’autorisent aucune fonctionnalité nouvelle.

| Principe | Localisation | Forme |
|---|---|---|
| **A.** Constitution progressive et contextuelle du patrimoine informationnel | Philosophy, principe 2 « Progressivité plutôt qu’obligation » | Prolongement : utilité dès la première saisie, sans inventaire exhaustif ; l’inventorisation est la conséquence naturelle de l’usage |
| **B.** Autonomie et imbrication des quatre espaces | Philosophy, « Cohérence fonctionnelle » | Paragraphe : chaque espace est un point d’entrée avec une utilité propre ; les rythmes d’évolution diffèrent ; l’imbrication ne conditionne pas l’usage ; la constitution des emplacements construit l’environnement |
| **C.** Complémentarité des parcours | UX-Principles §2 ter (existant) | Enrichissement : rapide pour la spontanéité et les habitudes, explicite pour la découvrabilité et la maîtrise ; « l’unicité des données et des mécanismes n’impose pas l’unicité du parcours ». L’interdiction de dupliquer et de multiplier les accès figurait déjà au §2 ter et n’a pas été répétée |

## 5. Fichiers de travail (§3.1)

| Catégorie | Éléments | Traitement |
|---|---|---|
| Directeurs et normes | Documents directeurs, référentiel fonctionnel, contrat Actions et rappels, index | Versionnés (commit 1) |
| Instructions et procédures | `.cursor/rules/*.mdc`, `dev-adb.md`, `testing.md` | Versionnés (commit 3) |
| Rapports et preuves | Rapports V4-REF-05 à 09-C1, `_v4-ref-06-c1/`, `_v4-ref-09/` (avec 6 captures C1 et le journal) | Versionnés sans modification (commit 4) |
| Scripts reproductibles | `tool/_gen_ref06_referentiel.py`, `_gen_ref06c1_merge.py`, `_ref06c1_reading_registry.py`, `_ref06_entries.md`, `_ref06c1_enrichments.md` | Versionnés (commit 2) ; exceptions `.gitignore` pour les deux générateurs |
| Aides UX ponctuelles | `tool/_qualify_ux03_c3.py`, `_qualify_ux03_c4.py`, `_qualify_ux04.py`, `_assemble_ux03_c3.py`, `_gen_ux03_c3_palettes.py` | **Restent ignorées** (décision V4-REF-04 §5). Citées par les rapports UX-03-C3 et UX-04 : récupérables seulement en local |
| Laboratoires | `lab/` (904 fichiers), `proto/` (771 fichiers) | **Restent ignorés** (décision V4-REF-04 §5) |
| Données utilisateur | `*.sqlite`, `*.invbackup` sous `docs/rapport-v1`, `rapport-v3/_v3-06-i`, `rapport-v4/_v4-16/` (sauvegarde et copies de l’appareil) | **Exclues** à juste titre (données personnelles) |
| Artefacts locaux | `build/` (APK, `build/qualification/`, `build/ref10/`), `__pycache__` | Ignorés, régénérables |
| Statut incertain | Suppression de `.github/copilot-instructions.md` | **Non commitée** et laissée telle quelle dans le répertoire de travail ; décision du propriétaire requise |

Un fichier non versionné n’a pas été traité comme temporaire : chaque exclusion repose sur une décision existante (V4-REF-04) ou sur la nature des données.

## 6. Mécanismes d’altération identifiés (§3.4)

| Producteur | Cible historique réécrite |
|---|---|
| `title_linguistics_sondage_test` | `_v4-09-c2/sondage-interpretation.tsv` |
| `icon_semantic_sondage_test`, `icon_c8_lexical_sondage_test`, `icon_c9_qualification_sondage_test`, `icon_c10_consolidation_sondage_test` | `_v4-09-c7/`, `c8/`, `c9/`, `c10/` (TSV) |
| `tool/eval_title_linguistics.dart` | `_v4-09-c2/sondage-interpretation.tsv` |
| `tool/prepare_blank_inventory_test.dart` | `_v4-16/inventory-blank-roots.sqlite` (supprimé puis recréé) |
| `gen_icon_planche_c1.py`, `gen_c6_deliverables.py`, `gen_c7_planche.py`, `qualify_c7.py`, `enrich_c8_lexicon.py`, `qualify_c9_lexicon.py` | `_v4-09-c1/` à `c9/` |
| `render_harmony_proofs.py` | `_v4-ux-01/` |
| `_gen_ref06_referentiel.py`, `_gen_ref06c1_merge.py` | **Référentiel fonctionnel permanent** (norme courante, maintenue à la main depuis C2) |
| `_ref06c1_reading_registry.py` | Hors dépôt, dans un dossier de stockage d’agent (chemin personnel absolu) |

`icon_board_render_test` lit seulement la planche C5 ; il n’a pas été modifié.

## 7. Corrections d’isolation

- **Convention :** toute sortie de qualification vise un chemin `docs/…`, et le helper la redirige vers `build/qualification/<reste>`. Avec `INVENTORY_PROMOTE_QUALIFICATION=1`, elle est écrite au chemin documentaire (l’outil Python affiche `[qualification] PROMOTION into …`) et la modification apparaît dans `git status`. Un chemin hors `docs/` est refusé.
- **Helpers :** `test/helpers/qualification_output.dart` (`qualificationOutputFile`) et `tool/qualification_paths.py` (`qualification_path`).
- **Adaptations :** dans chaque producteur, seule la construction du chemin de sortie change. La logique de sondage, les assertions et les contenus produits sont inchangés. Six imports `dart:io` devenus inutiles ont été retirés. `_gen_ref06c1_merge.py` lit toujours le référentiel dans `docs/` et écrit sa fusion dans `build/qualification/`.
- **Limite :** `qualify_c7.py`, `enrich_c8_lexicon.py` et `qualify_c9_lexicon.py` réécrivent aussi `lib/core/icons/` et `tool/gen_icon_dictionary.py`. Ce sont des transformations historiques des lots V4-09 : elles ne sont pas isolées ici, car cela modifierait l’outillage au-delà du mandat. `testing.md` §7 interdit de les relancer hors mandat.
- **Documentation :** `docs/testing.md` §7 ; `_gen_ref06*` ne doivent jamais être promus.

## 8. Preuves de préservation

- **Avant :** SHA-256 de 1968 fichiers de `docs/` et de 205 fichiers applicatifs.
- **Après** analyse statique et suite complète : recalcul sur la même liste.
  - `docs/` : 1964 fichiers identiques. Seuls diffèrent les 4 documents volontairement modifiés avant l’exécution (`dev-adb.md`, `testing.md`, Philosophy, UX-Principles). Les 36 annexes `_v4-09-c*` sont identiques.
  - Code applicatif : 205 fichiers sur 205 identiques.
- **Sorties produites dans `build/qualification/rapport-v4/` :** `_v4-09-c2`, `c7`, `c8`, `c9`, `c10`. Comparées aux annexes historiques, C7 à C10 sont identiques ; C2 diffère de 38 lignes, conformément à l’évolution du résolveur constatée par REF-09 (ICO-03). Cette différence est désormais observable sans écrasement.
- **Helper Python :** comportements par défaut, promotion et refus vérifiés sans écriture.
- **Aucune preuve supprimée, aucun test désactivé.**

## 9. Tests actualisés et résultats (§3.5)

| Test | Constat | Classement | Action |
|---|---|---|---|
| `test/core/database/inventory_database_test.dart` (2 assertions) | Attend `user_version` 21. La norme (DON-01, SAU-01) et le code portent le schéma 25 | **Test obsolète** | 21 → 25. L’intention (version courante après création et après recréation d’une base antérieure à 20) est conservée ; les autres assertions sont inchangées |
| `test/app/inventory_creation_test.dart` | La surcharge `_ControlledEngine.createNode` n’avait pas le paramètre `awaitingSheetConsultation` du moteur : le fichier ne compilait pas | **Test obsolète** | Paramètre ajouté et transmis tel quel à `super` |
| `integration_test/dev17_android_smoke_test.dart` | `AppStrings.addInside` supprimé ; info-bulles proscrites (MSG-01) ; parcours V1 (menu de types sur le FAB, prix par interrupteur) remplacés | **Obsolète par construction** ; non actualisable sans nouveau parcours de référence ni appareil | **Non modifié** ; documenté (`testing.md` §8) |

**Exécutions :**
- `flutter analyze lib test tool` : 0 erreur. 19 avertissements ou informations, tous antérieurs au mandat (imports inutilisés, `avoid_print` dans `tool/`) et hors périmètre.
- `flutter test --concurrency=1` : **253 réussis, 4 ignorés (exclusions ARCH-05), 0 échec**.
- `python -m py_compile` sur les 11 outils Python modifiés ou versionnés : réussi.

**Distinction :** aucun défaut applicatif n’a été révélé par les tests actualisés, et aucun n’a été corrigé. Limite de couverture inchangée : la suite ne couvre ni la délivrance Android des rappels ni les parcours sur l’appareil (D09-04 à 08, D09-34). Sa réussite ne vaut ni qualification physique ni réception.

## 10. Convention de versionnement constatée (§3.6)

- **Source :** `android/app/build.gradle.kts` reprend `versionCode = flutter.versionCode` et `versionName = flutter.versionName`. Il n’y a aucun décalage propre au projet. Le code produit est le `--build-number` passé à la compilation, ou à défaut `+6196` (`pubspec.yaml`).
- **Variantes** (lues par `aapt dump badging` sur les artefacts locaux) :
  - `app-debug.apk` universel : 14199 ;
  - découpage par ABI avec le numéro 12193 : `armeabi-v7a` 13193, `arm64-v8a` 14193, `x86_64` 16193 (Flutter ajoute 1000 × le code d’ABI) ;
  - `app-arm64-v8a-release` : 14199 ;
  - `app-release` universel : 12181.
- **Produit et installé :** `apk/debug/output-metadata.json` indique `versionCode` 14199 ; l’appareil porte 14199 (C1). Le `base.apk` installé et l’`app-debug.apk` local ont la même SHA-256 (`36081a47…650b`). L’APK installé est donc l’APK debug **universel**, et non un APK arm64 découpé.
- **Écart avec la procédure antérieure :** la règle « `+2000` / série 8xxx » ne valait que pour l’APK arm64 découpé par ABI. Ce n’était pas une convention générale. Aucune formule ne relie le `pubspec` au code installé (constat déjà porté par l’extrait E20 de V4-REF-06-C1).
- **Version et compilation :** inchangées.

## 11. Dispositions actualisées

- `dev-adb.md` : origine du `versionCode`, tableau des variantes, choix de `N` (code **produit** au moins égal au code installé + 1, en tenant compte du découpage), contrôle du code produit (`output-metadata.json` ou `aapt`), installation cumulative par `adb_inventory.py install` (`install -r`, package vérifié, aucune désinstallation pour contourner un refus), contrôle après installation (`versionCode`, `lastUpdateTime` modifié, **`firstInstallTime` inchangé**), empreinte `base.apk` (`pm path`, `sha256sum`, `MSYS_NO_PATHCONV=1` sous Git Bash). Les emplacements `<chemin_apk_arm64>` deviennent `<chemin_apk>`.
- `testing.md` : en-tête actualisé ; §7 et §8.
- Aucune nouvelle convention ; les règles permanentes (`inventory-project.mdc`) n’ont pas été modifiées par ce mandat.

## 12. Commits et identifiants (§3.7)

| Commit | Ensemble | Contenu |
|---|---|---|
| `42e9f19` | Documentaire et normatif | Index, référentiel fonctionnel, documents directeurs (avec les principes A, B et C), statuts V4-REF-07/08 (10 fichiers) |
| `a3e043e` | Tests et isolation | Helpers, 5 sondages, 2 tests actualisés, 9 outils redirigés, générateurs et sources REF-06, `.gitignore` (24 fichiers) |
| `d379275` | Instructions et procédures | Règles `.cursor/rules` (V4-REF-08, sans modification par ce mandat), `dev-adb.md`, `testing.md` (4 fichiers) |
| `c955b48` | Rapports et preuves | Rapports V4-REF-05 à 09-C1, `_v4-ref-06-c1/`, `_v4-ref-09/` (33 fichiers) |
| Commit de clôture | Rapport V4-REF-10 et suivi | Ce rapport, `INDEX.md`, suivi du registre et de la synthèse |

**Contrôles avant chaque commit :**
- contenu examiné ;
- recherche de secrets, jetons, chemins personnels et adresses : aucun résultat ;
- `.sqlite`, `.invbackup` et APK exclus ;
- captures C1 contrôlées : écran Inventory et barre d’état seulement, comme les preuves d’appareil déjà versionnées depuis V4-10 ;
- aucun fichier applicatif indexé ;
- indexation par chemins explicites ;
- suppression de `copilot-instructions.md` laissée hors index.

## 13. État distant comparé au local

- Avant la publication : `fetch`, puis `main` en avance de 4 et en retard de 0. Aucune divergence distante.
- `git push origin main` en avance rapide : `5379791..c955b48`. Aucun push forcé ni réécriture d’historique.
- Après `fetch` : `main` = `origin/main` = `c955b48` (0/0).
- Le commit de clôture est publié de la même manière ; sa vérification figure dans la restitution du mandat.

## 14. Preuve d’absence de modification applicative

- `git diff --stat 5379791 origin/main -- lib android pubspec.yaml pubspec.lock assets windows ios web linux macos` : **vide**.
- Empreintes des 205 fichiers applicatifs identiques avant et après (§8).
- Diff total publié : 71 fichiers (44 ajoutés, 27 modifiés), tous dans `docs/`, `test/`, `tool/`, `.cursor/rules/` et `.gitignore`. Aucun fichier des rapports historiques antérieurs à V4-REF-05 n’est modifié.
- Aucune compilation, installation ni commande ADB.

## 15. Limites et arbitrages

- **Patrimoine non intégralement sécurisé :**
  - `lab/`, `proto/` et les aides UX `_qualify_ux0*`, `_assemble_ux03_c3` et `_gen_ux03_c3_palettes` restent locaux (décision V4-REF-04). Les deux dernières familles sont citées par les rapports UX-03-C3 et UX-04 ;
  - la suppression de `.github/copilot-instructions.md` est en suspens ;
  - les données utilisateur sont exclues par nature.
- **Arbitrages soumis au propriétaire :**
  1. Statut de `.github/copilot-instructions.md` : confirmer la suppression (contenu repris par `.cursor/rules`) ou restaurer le fichier.
  2. Faut-il versionner les aides UX citées par des rapports, en dérogation à V4-REF-04 ?
- **Hors périmètre maintenu :**
  - `integration_test` DEV-17 obsolète ;
  - outils C7, C8 et C9 qui écrivent dans `lib/` ;
  - avertissements d’analyse antérieurs.
- **Restent ouverts sans changement :**
  - qualifications physiques (D09-04 à 08, D09-10 à 19 ; R-01 à R-06) ;
  - D09-34 ;
  - condition E-01 ;
  - divergences applicatives des groupes A à G ;
  - arbitrages `OUV-*`, `Q5`, `Q6`, `X2`, `X3`, D09-19, D09-28 et D09-29.
- **Procédure non rejouée :** la procédure `versionCode` n’a pas été rejouée sur l’appareil (intervention interdite).

## 16. Préparation de l’intervention « intégrité des rappels »

**Acquis apportés par ce mandat :**
- les sources et les références sont versionnées, donc récupérables avant toute modification du code ;
- la suite de tests sert de filet fiable (0 échec), sans altérer les preuves ;
- la procédure d’installation cumulative est documentée avec ses contrôles.

**Périmètre attendu** (synthèse REF-09 §0, intervention 3) :
- groupe B : D09-04, D09-05 et D09-06, chemins d’annulation sans replanification démontrés par lecture ;
- D09-34 : absence de planification observée, cause non établie ;
- RAP-05, RAP-12 ; interdépendances avec D09-07 et D09-08 (intervention 4).

**Prérequis inchangés** (autorisations du propriétaire) :
1. Qualification physique préalable de D09-04 et D09-34 avec un jeu temporaire (bien, objectif, action, rappel). Elle exige une écriture autorisée sur l’appareil, puis un retrait du jeu.
2. Observation par journal applicatif, `dumpsys alarm` et lecture du magasin natif (`run-as`, sans écriture), avant et après chaque opération identifiée.
3. Condition E-01 (restriction d’arrière-plan, alarme exacte refusée) : à lever par le propriétaire ou à intégrer dans les conditions de qualification.
4. Mandat autorisant la modification du code, une compilation (`N` choisi selon `dev-adb.md`) et une installation cumulative.

**Filet de tests à prévoir dans ce mandat :** assertions de planification et d’annulation sur les chemins du groupe B (la suite actuelle ne les couvre pas ; réserve REF-08 « aucune assertion de rappel dans le test V4-13 »).

---

## Identifiants concernés

D09-31, D09-32, D09-33 (levées, avec limites) ; DON-01, SAU-01, SAU-02, IDN-04, MSG-01 ; V4-REF-04 ; E-01 et D09-34 (ouverts).

## Verdicts

| Domaine | Verdict |
|---|---|
| Patrimoine | **Partiellement satisfait.** Patrimoine V4-REF-05 à 09-C1 versionné et publié. Non intégralement sécurisé : `lab/`, `proto/`, aides UX ignorées par décision, statut de `copilot-instructions.md` en suspens |
| Cohérence | **Satisfait.** Points d’entrée versionnés et reliés, liens contrôlés, statuts conservés, aucun arbitrage tranché |
| Principes | **Satisfait.** A et B dans Philosophy, C dans UX-Principles §2 ter, sans document concurrent ni fonctionnalité nouvelle. Réception par le propriétaire en attente |
| Préservation des preuves | **Satisfait.** Empreintes identiques hors modifications volontaires ; aucune preuve supprimée ni réécrite |
| Isolation | **Satisfait pour les tests et sondages** ; limite connue pour C7, C8 et C9, qui écrivent dans `lib/` (documentée, non relancée) |
| Filet de tests | **Satisfait pour `test/`** : 253 réussis, 4 ignorés, 0 échec. `integration_test` DEV-17 obsolète et non actualisé. Ni qualification physique ni réception |
| Versionnement Android | **Satisfait (documentaire).** Mécanisme réel décrit et vérifié sur les artefacts. Procédure non rejouée sur l’appareil |
| Intégrité du code | **Satisfait.** Aucun diff applicatif ; 205 empreintes identiques |
| Git et publication | **Satisfait.** 4 commits publiés en avance rapide ; local = distant à `c955b48` avant le commit de clôture ; aucun push forcé |
| Préparation | **Satisfait.** §16 ; intervention 3 non engagée ; prérequis d’autorisation inchangés |
