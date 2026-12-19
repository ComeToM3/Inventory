# V5-REF-02 — Conservation du patrimoine expérimental V5

| | |
|---|---|
| **Mandat** | V5-REF-02, « Conservation du patrimoine expérimental » |
| **Date** | 18 décembre 2026 |
| **Périmètre** | Travaux V5-01 à C21, y compris C12-R : rapports, laboratoire, corpus, annotations, résultats, modèles, moteurs, dépendances |
| **Nature** | Conservation et préparation au versionnement. Aucune expérimentation, aucun mesurage, aucune modification fonctionnelle, aucune intervention Android, aucun commit, push ni transfert |
| **Précédent** | [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md), audit rétrospectif |
| **Point d'entrée créé** | [`README.md`](README.md) de ce dossier |

---

## 0. Synthèse

- **Ce qui est conservé.** Les preuves primaires des 21 cycles sont **intactes** sur le poste : 13 504 fichiers, 15,3 Go. Le dispositif ajouté n'a modifié aucun fichier préexistant ; la revérification complète l'atteste (§9).
  - Les épinglages historiques sont conformes pour les moteurs C1 et C4 et pour la référence C16.
  - Le moteur C3 est **perdu** (écrasé par C4) ; ses résultats sont conservés.
  - Le corpus ATI brut est conforme à son manifeste (52 paquets sur 52).
  - Les 7 modèles GGUF sont conformes à leur empreinte de téléchargement.
- **Ce qui n'est pas protégé.** Le laboratoire n'est **ni versionné ni copié ailleurs**. Ses preuves irremplaçables (résultats, annotations, journaux, invites, poids dérivés, documents réels) n'existent que dans le worktree local `Inventory-v5-01`. **Le patrimoine n'est donc pas sécurisé.**
- **Ce qui est préparé.** Un classement fichier par fichier en cinq niveaux (T1 à T5), avec empreintes et motifs, et une liste blanche de 3 023 fichiers versionnables (26,1 Mo) vérifiée par simulation `git add -n`. S'y ajoutent les règles d'exclusion proposées (inactives), le manifeste des ressources externes et le registre des écarts.
- **Ce qui exige une décision.**
  - Une sauvegarde indépendante privée d'environ **1,28 Go** irremplaçables (T1, T2, T4, manifestes), à compléter idéalement par les modèles et moteurs (environ 10,2 Go).
  - La destination Git, sachant que le dépôt GitHub `ComeToM3/Inventory` est **public**.
  - Le traitement d'un nom de personne cité dans un rapport historique déjà publié (C21).

---

## 1. État initial des dépôts, branches et worktrees

Constaté au début du mandat, le 18 décembre 2026, avant toute écriture.

| Élément | État |
|---|---|
| Dépôt principal `C:\Users\ComeToM3\Dev\Inventory` | Branche `main` @ `406a64e`, identique à `origin/main` |
| Remote | `origin` = `https://github.com/ComeToM3/Inventory.git`, **visibilité publique** (`gh repo view`). Seule la branche `main` existe à distance |
| Travaux 4.1 non commités dans `main` | 73 entrées `git status` (50 modifiées, 23 non suivies). Empreinte du `git diff` relevée pour la preuve de préservation |
| Rapports V5 dans `main` | Les 28 rapports V5 et `verification-consolidation-composantes-v4.md` sont suivis et publiés (commit `b6934d3` du 11 décembre). V5-REF-01 n'est pas suivi |
| Worktree `C:\Users\ComeToM3\Dev\Inventory-v5-01` | Branche locale `experiment/v5-01` @ `7158dbd` (6 décembre) : 0 commit propre, 26 commits de retard sur `main`, aucune copie distante |
| Contenu non suivi du worktree | `experiments/` en entier (0 fichier suivi). `docs/rapport-v5/` contient 18 copies identiques octet pour octet aux rapports de `main`. `docs/Inventory-V5-Blueprint.md` est modifié par rapport à `7158dbd`, avec un contenu identique à celui de `main` |
| Autres | Aucun stash ; deux worktrees seulement |

**Chantier parallèle constaté pendant le mandat.** Un travail Inventory 4.1 (V4-REF-19) s'est poursuivi dans `main` pendant le mandat :

- un nouveau rapport `docs/rapport-v4/v4-ref-19-…` est apparu ;
- des fichiers suivis ont été modifiés, dont `docs/INDEX.md` à 20 h 17 ;
- l'empreinte du `git diff` de `main` a donc changé indépendamment de ce mandat.

V5-REF-02 n'a touché aucun fichier de ce chantier, hormis une ligne distincte de `docs/INDEX.md` (§11).

## 2. Inventaire et classification

L'inventaire complet relève, pour chaque fichier, chemin, taille, date et SHA-256. Les caches de compilation sont relevés sans empreinte. Chaque fichier est classé selon une catégorie et un niveau de conservation, avec un motif. Méthode : `experiments/_conservation/README.md`.

| Niveau | Définition | Fichiers | Volume |
|---|---|---:|---:|
| **T1** versionnable | Sources du laboratoire, scripts et sources `.c`/`.java`, binaires propres, générateurs, corpus synthétiques (C1, C9, C10, démonstrations), protocoles, découpages, épinglages, références et résultats synthétiques, synthèses chiffrées sans contenu documentaire réel, journaux, demandes au propriétaire, registres juridiques | 3 023 | 26,1 Mo |
| **T2** restreint privé | Documents ATI, FCC, reçus Hugging Face, 4 images Wikimedia ; leurs textes, unités, extractions, annotations, prédictions, invites et sorties par document ; manifestes citant les noms de fichiers sources | 3 992 | 882,7 Mo |
| **T3** externe téléchargeable | 7 GGUF (10,09 Go), archives et extractions llama.cpp `b13083`, tessdata, EfficientNet, LiteRT, classes Tesseract | 121 | 10,63 Go |
| **T4** dérivé volumineux | Poids MiniLM entraînés en C10 (`results_c10/minilm_finetuned/`) | 20 | 368,5 Mo |
| **T5** régénérable | `build/` (dont les APK), `.dart_tool/`, caches Gradle, `__pycache__`, `.iml`, `local.properties`, fichiers régénérés par Flutter | 6 329 | 3,38 Go |
| **T0** | Copies locales identiques de 19 documents de `main` | 19 | 0,3 Mo |

Catégories utilisées :

- source-laboratoire ;
- script-outil ;
- générateur-corpus ;
- binaire-compilé-propre ;
- corpus ;
- référence-évaluation ;
- résultat-prédiction ;
- prompt-historique ;
- journal-exécution ;
- protocole-configuration ;
- modèle-moteur-externe ;
- modèle-dérivé-laboratoire ;
- licence-tierce ;
- artefact-compilation-cache ;
- rapport-historique.

**Contrôles de confidentialité sur T1.** Aucune donnée personnelle, aucun identifiant secret et aucun contenu restreint n'ont été détectés dans les fichiers T1.

- Aucun nom de fichier source ATI ni URL ATI.
- Aucun recoupement significatif avec les textes réels (séquences de 6 et de 4 mots).
- Aucun courriel, numéro de téléphone, clé ou jeton (deux faux positifs numériques).
- Les synthèses T1 des cycles sur documents réels ne contiennent que des identifiants d'unités et des métriques.

Ces contrôles sont des règles explicites, pas une certification. En cas de doute, le fichier a été classé T2.

## 3. Stratégie de conservation

1. **Conservation sur place, sans déplacement.** Aucun fichier historique n'est déplacé, renommé, corrigé ni supprimé. Le dispositif est **additif** : il se limite à `experiments/_conservation/`, hors du projet Flutter, que ni la compilation ni les scripts ne lisent.
2. **Empreintes complètes.** Le manifeste SHA-256 permet de revérifier à tout moment, avec `verify_integrity.py`, en lecture seule.
3. **Séparation publication et privé.** Le manifeste public exclut T2. Le manifeste restreint et les valeurs par unité issues des documents réels sont isolés dans `restricted/`, explicitement non publiables.
4. **Versionnement par liste blanche.** `pathspec-versionnement-t1.txt` est utilisé avec `git add --pathspec-from-file`. Les règles d'exclusion `gitignore.proposed` restent **inactives** jusqu'à décision ; elles servent de garde-fou, pas de garantie de conservation.
5. **Provenance et réacquisition plutôt que copie dans Git** pour les ressources tierces (T3) : révisions, ETag, empreintes, coordonnées Maven.
6. **Sauvegarde indépendante privée** pour tout ce qui est irremplaçable (T1, T2, T4), qu'il soit versionné ou non. Elle reste à décider (§12, §14).

## 4. Correspondance entre expérimentations et preuves

Le tableau complet, par cycle, figure dans `experiments/_conservation/CYCLE_EVIDENCE.tsv` : rapport, scripts, fichiers de résultats, premier et dernier horodatage, scripts modifiés après leurs résultats, références trouvées et manquantes.

| Constat | Portée |
|---|---|
| Chaque cycle C2 à C21 a ses scripts `tooling/cN_*` et ses résultats `results_cN/` (C2 : `results/`, `predictions/`, `gold/`) | Correspondance établie |
| Aucun script n'a été modifié après le dernier résultat de son cycle, sauf `c3_owner_pack.py` (16 s après) | Les scripts actuels sont **probablement** les versions historiques ; seuls C14 à C16 sont épinglés (`results_c17/c16_frozen_ref/SHA256SUMS.txt`) |
| Les invites historiques sont conservées : `results_c13/_pc_prompts`, `_pc_evidence_prompts` ; `results_c15/_prompts` ; `results_c16/_prompts` ; `results_c17/_android_prompts`, `_pc_prompts` ; `results_c18/_long_prompts`, `_strat_prompts`, `_profile`, `_android_c18` ; `results_c19/_pc_prompts`, `_android_pdf` ; `results_c20/_pc_prompts` | Elles permettent de rejouer l'exact contexte d'inférence |
| Seule référence réellement rompue : le rapport C1 cite `v5_01_c1_log_latest.txt`, absent. Existent : `results/v5_01_c1_log_full.txt`, `v5_01_c1_log_eval.txt`, `v5_01_lab_log_{final,latest,offline}.txt` | Écart 9 du registre |
| Les autres références « manquantes » sont des auto-références, un document de `main`, ou des noms abrégés par « … » dans les rapports, qui correspondent à des fichiers existants | Sans conséquence |

## 5. Registre des écarts historiques

Les rapports historiques ne sont **pas corrigés**. Ce registre fait foi, à côté d'eux, pour les écarts entre les affirmations des rapports et les preuves primaires.

| # | Source | Affirmation historique | Preuve primaire | Qualification |
|---|---|---|---|---|
| 1 | C6, l. 143 | « fumée PDFToImage non concluante » | `results_c6/C6_OCR_SMOKE.json` : les 3 cas échouent en `FileNotFoundException`, 0 caractère OCR | Le test **n'a jamais été exécuté** ; il n'est pas non concluant |
| 2 | C8, l. 45 | « 89 » documents dont la référence figure parmi les hypothèses `total_hypotheses:` | `C8_COMPARATIVE_SUMMARY.json`, `gap_89_vs_231.gold_in_parsed_relations_hypotheses` = **60** ; 89 est la valeur C7 d'une autre chaîne (`3b_gold_in_c4_engine_hypotheses`) | Écart factuel établi ; un report du libellé C7 est **plausible**, non démontré |
| 3 | C10, l. 145 | MiniLM avec tête : « ~0,05–0,2 s/doc estimé » | `C10_COMPARATIVE_SUMMARY.json`, `sec_per_doc` de 0,26 à 0,41 | Valeur **mesurée**, plus élevée que l'estimation |
| 4 | C12, l. 46 | Qwen2.5-3B présenté sous licence Apache-2.0 | C12-R, l. 21, et `C12R_TECH_COMMERCIAL_REGISTRY.json` : Qwen Research License, non commerciale | Correction déjà tracée par C12-R |
| 5 | C12 | Android 1,5B : 3/4 après conversion | `C12_ANDROID_RESULTS_1_5b.json` contient les prédictions brutes par document ; `C12_ANDROID_MULTIMODAL_ASSESSMENT.json` les totaux convertis ; `RESCORED` ne couvre que 0,5B | Conversion **recalculable** à partir des prédictions conservées, mais non persistée. Cette ligne précise V5-REF-01 §10, qui la disait « non étayée par des données par document » |
| 6 | C12-R | Gabarit d'invite non mentionné | `C12R_PHI_FULL_SUMMARY.json` : « ChatML prompt (not native Phi template) » | Omission du rapport |
| 7 | C11 et C12 | Sorties identiques | `mean_infer_seconds` 49,402 et 104,729 (C11) contre 75,879 et 130,56 (C12, `restored_from_detail`: true) | Provenance des temps **inexpliquée** |
| 8 | C2 à C4 | Références de total ATI | 23 unités sur 111 communes changent entre `gold/` (C2) et `gold_c4_totals/` (C4 ; méthode `c4_total_label_patterns_v1`, `human_verified` false), sans trace par unité. Les deux états sont conservés. Liste des valeurs : `restricted/ORACLE_DRIFT_C2_C4.tsv` | Dérive des références **non tracée**. À l'inverse, les 10 changements de C5 sont tracés (`results_c5/dev_oracles_corrected/`, `old_total`, `oracle_changed`) |
| 9 | C1 | `v5_01_c1_log_latest.txt` | Fichier absent ; journaux voisins présents (§4) | Référence rompue |
| 10 | C3 | Moteur C3 épinglé par `ENGINE_C3_SHA256.txt` | `engine.dart` et `money.dart` **diffèrent** de l'épinglage ; `spatial.dart` conforme | Moteur C3 **perdu**, écrasé par C4 ; résultats conservés |
| 11 | C2, C3, C5 | Extraction avec `pdfbox-app-2.0.27.jar` dans `%TEMP%\pdfbox\` | Répertoire vide ; empreinte jamais consignée | Dépendance perdue, réacquérable sur Maven Central sans preuve d'identité ; sorties conservées |
| 12 | C2 | `DOWNLOAD_MANIFEST.json` (4 entrées) | `PACKAGE_MANIFEST.json` (52 entrées) ; les 4 fichiers supplémentaires sont présents dans `_raw/` | Deux phases d'acquisition ; aucune perte |
| 13 | C21 (rapport publié) | Exemples de rôles | Cite nommément une personne figurant dans un document ATI (l. 31 et 62) | **Restriction de publication** : contenu tiré d'un document restreint, déjà présent sur `origin/main`, dépôt public. Rapport non modifié ; décision §14 |

Écarts secondaires relevés en V5-REF-01, non bloquants :

- C7 : 229 contre 231, expliqué par l'instrumentation en C8 ;
- C3 : la ligne de base C1 recalculée diffère légèrement de C2 ;
- C6 : 55 réponses `correct_lowconf` masquées par la métrique stricte.

## 6. Statut de reproductibilité

Il s'agit d'une reproductibilité **documentaire** : ce qui est conservé permet-il de rejouer ? Aucune réexécution n'a eu lieu, le mandat l'interdit.

Les scripts génératifs décodent à température 0 (`--temp 0` ou `temperature=0.0` dans 7 occurrences sur 8 ; une seule occurrence à 1.0, non rattachée ici à un résultat).

| Cycles | Ce qui est conservé | Statut |
|---|---|---|
| V5-00 à V5-00-C3, V5-02 | Documentaire | Sans objet |
| V5-01, C1 | Application de laboratoire, moteur `baseline_c1/` conforme à l'épinglage, corpus synthétique C1 et générateur, journaux | Reproductible sous conditions : appareil Android, Flutter |
| C2 | Moteur C1, extractions PdfBox conservées, références, prédictions | Re-score reproductible ; ré-extraction après réacquisition du jar, identité non démontrable |
| C3 | Résultats et prédictions | **Non reproductible à l'identique** : moteur perdu |
| C4, C5 | `frozen_c4/` conforme aux épinglages, découpages, références | Reproductible. La dérive des références C2 à C4 reste non tracée |
| C6 à C8 | Scripts Python antérieurs aux résultats, non épinglés | Probablement reproductible ; environnement Python non figé. La fumée OCR de C6 n'a jamais été exécutée |
| C9, C10 | Générateurs, corpus synthétiques complets, résultats ; poids MiniLM dérivés | Corpus et scores reproductibles ; entraînement non déterministe ; dépend du cache Hugging Face (révisions consignées) |
| C11 à C13 | Scripts, invites, GGUF et révisions Hugging Face conformes, llama.cpp `b13083` | Sorties reproductibles en principe (température 0) ; **temps non reproductibles** (matériel, charge ; écart 7) ; volet Android dépendant de l'appareil |
| C14 à C16 | Scripts **épinglés**, configuration figée (graine 20261216), modèle épinglé, synthèse épinglée | **Meilleure reproductibilité documentaire** du patrimoine |
| C17 à C21 | Scripts non épinglés, binaires ARM64 conservés (chaîne NDK non consignée), invites, données réelles restreintes conservées localement | Reproductible sous conditions : appareil, données T2 locales ; pipeline PDF Android de C19 inachevé |

## 7. Inventaire des modèles, moteurs et dépendances

Le détail est dans `experiments/_conservation/EXTERNAL_RESOURCES.md` (révisions, octets, empreintes, provenance, licences) et `HF_CACHE_MANIFEST.tsv`.

- **Modèles GGUF (7).** Qwen2.5 0,5B (Q4 et Q8), 1,5B et 3B ; Phi-3.5-mini ; Qwen3-4B-Instruct-2507 ; Llama-3.2-1B. Révisions Hugging Face relevées dans les métadonnées de téléchargement ; SHA-256 local identique à l'ETag pour les 7. Le dépôt GGUF d'origine n'est consigné que pour Qwen3-4B (`unsloth/…-GGUF`).
- **Moteur llama.cpp `b13083`.** Archives Android arm64 et Windows CPU x64, avec leurs empreintes.
- **Cache Hugging Face**, hors dépôts, environ 17 Go. Qwen2.5 0,5B, 1,5B et 3B ; Phi-3.5-mini ; all-MiniLM-L6-v2 ; jeu `synthetic-receipts-ocr`. Révisions et identifiants de blobs consignés.
- **Bibliothèques Android.** PdfBox-Android 2.0.27.0 (Gradle), LiteRT 1.4.2 (AAR conservé), Tesseract4Android 4.9.0 (classes conservées), tessdata et EfficientNet (provenance non consignée).
- **Outils.** PdfBox app 2.0.27, **absent** ; OpenJDK 17.0.17 ; Flutter 3.44.2 ; Python 3.12.10, global, avec les paquets relevés le 2026-12-18, **non épinglés historiquement**.
- **Produits du laboratoire.** Poids MiniLM C10 (T4) ; binaires `c17`, `c18`, `c19` ARM64 et classes PdfBox (T1) ; APK de laboratoire du 7 et du 8 décembre (T5, empreintes consignées).

## 8. Restrictions de conservation et de redistribution

| Ressource | Restriction consignée | Traitement |
|---|---|---|
| Corpus ATI (56 fichiers, unités, textes, extractions, annotations, prédictions) | `real_public/CORPUS.md` : usage local d'évaluation, pas de redistribution hors de la publication d'origine, pas d'envoi à des services externes. Exclu de l'entraînement (registre C19). Noms de personnes dans des noms de fichiers et des contenus | T2 : conservation privée, jamais publié |
| Documents FCC (2) | « Recherche avec réserve » (registres C13 et C17) | T2 |
| Jeu Hugging Face `synthetic-receipts-ocr` | Licence déclarée Apache-2.0 par le déposant, attribution non consignée avec les extraits | T2 par prudence |
| Images Wikimedia (4 ; les 4 autres sont synthétiques) | Licence et attribution non consignées | T2 par prudence |
| Qwen2.5-3B | Qwen Research License : usage non commercial | T3 ; non redistribué |
| Llama-3.2-1B | Llama 3.2 Community License ; dépôt amont soumis à accès restreint | T3 ; non redistribué |
| Phi-3.5 (MIT), Qwen2.5 0,5B et 1,5B, Qwen3-4B (Apache-2.0) | Avis de licence à reproduire en cas de redistribution ; réserve sur les données de pré-entraînement | T3 ; non redistribué via Git |
| LiteRT | Apache-2.0 (`third_party/LICENSE-litert-1.4.2.txt`, T1) | T3 pour l'AAR |

Qu'une ressource soit publiquement accessible n'a pas été traité comme une autorisation de redistribuer.

## 9. Empreintes et preuves d'intégrité

| Contrôle | Résultat |
|---|---|
| Épinglage C1 (`ENGINE_SHA256.txt`) | Conforme (`baseline_c1/`) |
| Épinglage C3 (`ENGINE_C3_SHA256.txt`) | **Non conforme** pour `engine.dart` et `money.dart` (écart 10) |
| Épinglages C4 et C5 | Conformes (`frozen_c4/` et lib actuelle) |
| `c16_frozen_ref/SHA256SUMS.txt` | Conforme (3 scripts, modèle Qwen3-4B, synthèse C16) |
| `_raw/` contre `PACKAGE_MANIFEST.json` | 52 sur 52 conformes ; 4 fichiers supplémentaires relevant de `DOWNLOAD_MANIFEST.json` |
| GGUF contre ETag Hugging Face | 7 sur 7 conformes |
| Copies `docs/` du worktree | 19 sur 19 identiques à `main` |
| **Préservation par ce mandat** | Inventaire initial (13 504 fichiers, 15 284 981 129 octets) comparé à l'inventaire final : 0 fichier préexistant modifié, déplacé ou supprimé. Seuls ont été ajoutés les fichiers de `experiments/_conservation/`. `verify_integrity.py --restricted` : 0 écart, 0 absent |
| **Préservation de 4.1** | Aucun fichier du chantier 4.1 modifié par ce mandat. `git diff` de `main` limité, pour ce mandat, à une ligne de `docs/INDEX.md` et une de `docs/INDEX-ARCHIVES.md` (§11) |

Empreintes des manifestes (2026-12-18) :

| Fichier | SHA-256 |
|---|---|
| `MANIFEST_SHA256.tsv` | `0d228623dcd01ff19279865091bd7de2cfda5c56abfee002f40ed53d81042b93` |
| `restricted/MANIFEST_SHA256_RESTRICTED.tsv` | `bb68480455b4f98490124f90c797779379cf3e96370260d78f9c9303edc0fc5b` |
| `restricted/ORACLE_DRIFT_C2_C4.tsv` | `e17e1e7911973627de826decb53d702c80a66edaa41e3ee12005a46794a31634` |
| `CYCLE_EVIDENCE.tsv` | `a3abffa64da40d5de57667f6dd4cd4330ab6554d53dd1cde46f77afe0f0fa41e` |
| `HF_CACHE_MANIFEST.tsv` | `c879690b363c996c7219ba59e53a4718a24114c304d44dbd1f3858617e84d80a` |
| `pathspec-versionnement-t1.txt` | `219e8a7bb8608740a13cfccc572795782fd7e2d24dd9dcf21a882e2a5e1425e9` |
| `gitignore.proposed` | `b4372efaf1ec80b347b1904de648b9fc40aa5a768816ddc287230f3adaab4927` |
| `verify_integrity.py` | `f39969a3512e78eaeb17ca151e3dfc81fedff0b36226350a44526ed87fdb53fa` |

## 10. Séparation entre laboratoire et produit

| Critère | Constat |
|---|---|
| Emplacement | Laboratoire dans un worktree et une branche distincts (`Inventory-v5-01`, `experiment/v5-01`). Aucun dossier `experiments/` dans `main` |
| Identité | Package `io.github.cometom3.v5_01_lab`, distinct de `io.github.cometom3.inventory` |
| Dépendances | Aucune référence à `v5_01`, `document_intelligence` ou `experiments/` dans `lib/`, `test/`, `pubspec.yaml` ni la configuration Android du produit |
| Dispositif ajouté | `experiments/_conservation/` est extérieur au projet Flutter du laboratoire et n'est lu par aucun de ses mécanismes |
| Plan de versionnement | Commits du laboratoire limités à `experiment/v5-01`, sans fusion ; dans `main`, documentation seulement |

## 11. Références documentaires actualisées

| Document | Actualisation |
|---|---|
| [`README.md`](README.md) (nouveau) | Point d'entrée du patrimoine V5 : statut sans autorité normative, emplacements, apports par phase, configurations de référence, approches remplacées, limites, conditions de reprise |
| `docs/INDEX.md` §4.4 | Décompte et classement de `rapport-v5/` : 28 rapports de recherche et d'expérimentation, 2 rapports de référence (REF-01, REF-02), 1 rapport V4 mal rangé, point d'entrée. Ligne isolée, distincte des modifications 4.1 en cours dans ce fichier |
| `docs/INDEX-ARCHIVES.md` | Ligne `rapport-v5/` : même décompte, renvoi au point d'entrée |
| `experiments/_conservation/` (worktree) | README, manifestes, ressources externes, correspondances, liste blanche, règles proposées, vérification |

Non modifiés :

- le référentiel fonctionnel, le Blueprint V5 et les rapports historiques ;
- V5-REF-01, dont le point 5 du registre précise une affirmation (§10, C12) sans réécrire le rapport.

## 12. Proposition de versionnement et de sauvegarde (soumise à validation)

**Aucune de ces opérations n'a été exécutée.**

### 12.1 Ensembles

| Ensemble | Contenu | Volume | Destination proposée |
|---|---|---:|---|
| A. Versionnement du laboratoire | T1 (3 023 fichiers) et manifestes publics de `_conservation/` | environ 29 Mo | Commits sur `experiment/v5-01` (worktree) |
| B. Versionnement de la documentation | V5-REF-01, V5-REF-02, `README.md`, ligne de `INDEX.md`, ligne de `INDEX-ARCHIVES.md` | < 0,2 Mo | Commit sur `main`, séparé du chantier 4.1 |
| C. Sauvegarde irremplaçable | T1, **T2**, T4, `_conservation/` y compris `restricted/` | environ **1,28 Go** | **Support indépendant privé** (disque externe chiffré, stockage privé contrôlé par le propriétaire) |
| D. Sauvegarde recommandée | T3 : 7 GGUF et 2 archives llama.cpp (les extractions se régénèrent) | environ 10,2 Go | Même support que C, ou réacquisition documentée |
| E. Facultatif | Cache Hugging Face | environ 17 Go | Révisions consignées ; sauvegarde à l'appréciation du propriétaire |
| Exclu | T5 : `build/`, `.dart_tool/`, caches | 3,38 Go | Régénérable ; empreintes des APK consignées |

### 12.2 Découpage proposé des commits

Sur `experiment/v5-01`, depuis le worktree, par liste blanche uniquement :

1. `chore(v5-lab): conserve laboratory sources and tooling` : `lib/`, `test/`, sources Android, `pubspec.*`, `README.md`, `tooling/`, `third_party/`, avec `git add -f` pour les 2 classes `PdfBoxSpatialExtract*.class`, ignorées par `*.class`.
2. `chore(v5-lab): conserve synthetic corpora and admissible evidence` : fichiers T1 de `assets/corpus/` et `results/`, avec `git add -f` pour `results_c18/_profile/server.log`, ignoré par `*.log`.
3. `docs(v5-lab): add V5-REF-02 conservation manifests` : fichiers publics de `_conservation/`. `restricted/` est exclu.
4. Facultatif, sur décision : activation de `gitignore.proposed`.

Restent hors de ces commits :

- les copies `docs/` du worktree, identiques à `main` ;
- la modification locale du Blueprint dans le worktree, identique à `main`.

Sur `main`, un commit `docs(v5): add REF-01 audit, REF-02 conservation and heritage entry point`, en indexation partielle (`git add -p`) de `docs/INDEX.md` pour ne pas embarquer les modifications 4.1. Organisation V4-REF-04 : commits séparés par domaine.

### 12.3 Restrictions de publication

- `origin` est **public**. Pousser `experiment/v5-01` publierait l'ensemble A. Il est admissible selon ce classement, mais la décision de publier appartient au propriétaire. Alternatives : branche non poussée ; remote privé distinct ; `git bundle` versé à l'ensemble C.
- **Jamais** de T2, de `restricted/` ni de GGUF dans un dépôt public.
- Pousser `main` publierait V5-REF-01, V5-REF-02 et le point d'entrée. Leur contenu a été vérifié : aucun nom de personne, aucune valeur issue des documents réels.

## 13. Éléments manquants et risques résiduels

| Élément | Risque | Gravité |
|---|---|---|
| **Absence de toute copie indépendante** de T1, T2 et T4 | Perte définitive des preuves en cas de défaillance du disque ou de suppression du worktree | **Élevée** |
| Absence de copie distante de `experiment/v5-01` | Même risque pour la branche | Élevée, jusqu'à la sauvegarde |
| Moteur C3 perdu | C3 non reproductible | Assumée (historique) |
| `pdfbox-app-2.0.27.jar` absent, empreinte inconnue | Identité de ré-extraction non démontrable | Moyenne |
| Environnement Python non épinglé ; chaîne NDK non consignée | Reproductibilité approximative de C6 à C13 et de C17 à C21 | Moyenne |
| Dépôts GGUF non consignés (sauf Qwen3) ; tessdata et EfficientNet sans provenance | Réacquisition à reconstituer par révision et empreinte | Faible à moyenne |
| Cache Hugging Face partagé, purgeable | Perte de la copie locale ; récupérable par révision tant que les dépôts amont existent | Faible |
| Dérive non tracée des références C2 à C4 (23 unités) | Comparabilité de C2 et de C4 et suivants à interpréter avec réserve | Assumée, consignée |
| Nom de personne dans le rapport C21 publié | Exposition d'une donnée issue d'un document restreint | À arbitrer (§14) |
| Classement automatique de confidentialité | Faux négatif possible sur un extrait court | Faible ; règles conservatrices |

## 14. Décisions soumises au propriétaire

1. **Sauvegarde indépendante** de l'ensemble C (environ 1,28 Go, dont T2 restreint) : support, chiffrement, emplacement, fréquence. Faut-il y inclure l'ensemble D (environ 10,2 Go) et l'ensemble E (environ 17 Go) ?
2. **Commits du laboratoire** sur `experiment/v5-01` selon §12.2 (autorisation de commit).
3. **Destination de la branche** : non poussée, remote privé, `git bundle` ou `origin` public.
4. **Commit documentaire** sur `main` (ensemble B), puis **push** éventuel sur `origin` public.
5. **Activation de `gitignore.proposed`** dans la branche expérimentale.
6. **Rapport C21 publié** citant une personne : le laisser en l'état, ou décider d'une occultation tracée (qui toucherait un rapport historique et, pour l'historique Git déjà publié, une réécriture distincte).
7. **Poids MiniLM C10 (T4)** : les conserver dans la sauvegarde, ou les tenir pour régénérables et ne pas les conserver.
8. **Corpus ATI et FCC** : confirmer la conservation privée sans limite de durée, ou fixer une durée conforme aux conditions d'usage.

## 15. Verdicts

| Objet | Verdict | Fondement |
|---|---|---|
| **Intégrité** | **Satisfaite**, avec une perte historique connue | Épinglages C1, C4 et C16 conformes ; ATI 52 sur 52 ; GGUF 7 sur 7 ; 0 modification par le mandat. Moteur C3 et jar PdfBox perdus avant le mandat |
| **Conservation des preuves primaires** | **Satisfaite localement, non protégée** | Tout est présent et empreint, mais dans une seule copie locale |
| **Traçabilité** | **Satisfaite avec réserves** | Correspondance par cycle établie ; registre de 13 écarts ; dérive C2 à C4 non tracée à la source |
| **Reproductibilité documentaire** | **Partielle** | C14 à C16 épinglés ; C1, C4 et C5 reproductibles ; C3 non reproductible ; environnements non figés |
| **Provenance** | **Majoritairement établie** | ATI (URL et empreintes), modèles (révisions et ETag), llama.cpp (version) ; lacunes pour tessdata, EfficientNet, dépôts GGUF et jar PdfBox |
| **Admissibilité au versionnement** | **Préparée, non exécutée** | Liste blanche de 3 023 fichiers vérifiée par `git add -n` ; contrôles de confidentialité sans détection |
| **Protection des éléments irremplaçables** | **Non satisfaite** | Aucune sauvegarde indépendante ; une exclusion Git ne protège rien |
| **Séparation laboratoire et produit** | **Satisfaite** | Worktree, branche, package et dépendances distincts ; dispositif extérieur au projet de laboratoire |
| **Préservation d'Inventory 4.1** | **Satisfaite** | Aucun fichier 4.1 touché ; une ligne distincte dans `INDEX.md` ; chantier parallèle actif constaté et respecté |

**Verdict global.** Le patrimoine expérimental V5 est **intègre, inventorié, tracé et préparé au versionnement**, mais il **n'est pas sécurisé**. Ses éléments irremplaçables n'existent que dans une copie locale non protégée, jusqu'à l'exécution des décisions 1 à 3 du §14.

Niveau de preuve :

- implémentation présente : dispositif de conservation ;
- qualification technique : empreintes recalculées, simulation `git add -n`, contrôles de contenu ;
- aucune réception par l'utilisateur.

Le mandat s'arrête ici.
