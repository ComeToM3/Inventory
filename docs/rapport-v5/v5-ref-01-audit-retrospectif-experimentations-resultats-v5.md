# V5-REF-01 — Audit rétrospectif des expérimentations et des résultats V5

**Mandat :** V5-REF-01  
**Date :** 18 décembre 2026  
**Nature :** audit rétrospectif en lecture seule. Aucune modification du produit, du laboratoire, des données ou des résultats ; aucune expérimentation, aucun benchmark, aucun traitement de corpus, aucune intervention Android, aucun changement de branche, aucun commit.  
**Seule écriture :** le présent rapport.  
**Statut documentaire :** archive de recherche (`docs/INDEX.md` §2 et §4.4). Ce rapport n'a aucune autorité normative et n'autorise aucun mandat V5.

---

## 0. Synthèse

- **Ce qui a été expérimenté.** Le programme V5 a tenu en **quatre jours (7 au 10 décembre 2026)**. Il comprend **4 mandats de cadrage documentaire** (V5-00 à V5-00-C3), **1 sélection technologique documentaire non validée** (V5-02) et **23 cycles expérimentaux** (V5-01, V5-01-C1 à C21, plus C12-R). Tous portent sur un seul sujet : interpréter localement des documents d'achat numériques (factures et reçus en PDF texte) pour en extraire le commerçant, la date, la référence, le total et les lignes de biens.
- **Dernière expérimentation achevée :** V5-01-C21, livrée le 9 ou 10 décembre 2026, en attente d'une décision du propriétaire. Aucune activité V5 n'est enregistrée depuis.
- **Résultats.** L'extraction du texte PDF est fiable sur les documents à calque texte. L'interprétation est le facteur limitant. Les meilleurs scores, 99 % à 100 % d'exactitude sur les totaux, ont été obtenus sur un **corpus synthétique** produit par le générateur du laboratoire. Sur documents **réels**, les jeux évalués comptent entre 8 et 17 documents et l'erreur silencieuse sur le total reste comprise entre 5,9 % et 12,5 %, loin du seuil de 1 %. Aucun document réel de commerce de détail (« retail ») du propriétaire n'a été évalué.
- **Performances.** Le modèle génératif retenu (Qwen3-4B, quantifié Q4) a été exécuté sur les deux plateformes :
  - Android (Motorola moto g24 power) : environ **230 s par document**, à froid, sur alimentation USB ;
  - Windows (processeur seul) : environ **41 s par document** ;
  - les étapes légères (extraction PDF, résolution déterministe, analyse structurelle) prennent de quelques millisecondes à quelques centaines de millisecondes.
  - Ne sont pas mesurés : l'énergie sur batterie, la mémoire résidente (RSS) et l'accélération GPU.
- **Maturité.** Aucune capacité n'est qualifiée pour le produit. Les rapports maintiennent V5 au stade laboratoire pour quatre raisons :
  - seuils de fiabilité non atteints sur documents réels ;
  - absence de corpus réel autorisé et représentatif ;
  - insuffisance statistique ;
  - réserves juridiques (données de pré-entraînement de Qwen3, restrictions du corpus ATI).
- **Multiplateforme.** Le même moteur génératif et les mêmes poids ont tourné sur Windows et sur Android. Certains composants ont été réimplémentés pour Android : le résolveur en C natif (NDK) et un extracteur PDF partiel. D'autres restent exclusivement en Python sur PC. Aucune mesure ne porte sur un échange réel entre les deux appareils.

---

## 1. État du patrimoine expérimental

### 1.1 Emplacements et état de versionnement (constaté le 18 décembre 2026)

| Emplacement | Contenu | Versionnement |
|---|---|---|
| `Inventory/docs/rapport-v5/` (branche `main`) | **29 rapports** : V5-00 à V5-02, V5-01-C1 à C21, C12-R, plus `verification-consolidation-composantes-v4.md` | Suivis par git (commit `b6934d3` du 11 décembre 2026) |
| `Inventory/docs/Inventory-V5-Blueprint.md` | Blueprint V5, révision V5-02 du 7 décembre | Suivi par git |
| Worktree `Inventory-v5-01`, branche `experiment/v5-01` (HEAD `7158dbd`, 6 décembre 2026) | Laboratoire | La branche ne contient **aucun commit V5** : `git log main..experiment/v5-01` est vide |
| `Inventory-v5-01/docs/rapport-v5/` | **18 rapports** : sous-ensemble identique au dépôt principal (C7 à C12-R et C17 à C19 absents) | **Non suivis** (`??`) |
| `Inventory-v5-01/docs/Inventory-V5-Blueprint.md` | Contenu identique octet pour octet à la copie principale | Modifié localement par rapport au commit de branche |
| `Inventory-v5-01/experiments/v5_01_lab/` (~15 Go) | Application Flutter de laboratoire, outillage, corpus, résultats, modèles, binaires | **Entièrement non suivi** : 0 fichier versionné, ni dans `main` ni dans `experiment/v5-01` |

Ventilation du laboratoire `experiments/v5_01_lab/` :

| Sous-ensemble | Taille | Contenu |
|---|---|---|
| `lib/`, `test/` | — | Application Flutter `io.github.cometom3.v5_01_lab` (version 0.4.0+4 dans `pubspec.yaml`), moteur Dart `lib/document_intelligence/`, pont natif |
| `tooling/` | — | ~95 scripts (Python, Dart, Java, C), dont `PdfBoxSpatialExtract.java`, `c17_resolve_android.c`, `c18_resolve_android.c`, `c19_pdf_extract_android.c` et leurs binaires ARM64 |
| `assets/corpus/` | 1,2 Go | Corpus synthétiques C1, C9 et C10, corpus réel public ATI (`real_public/`), corpus hors C10 (C17), corpus ATI C19, et **tous les résultats `results_c3` à `results_c21`** (JSON) |
| `assets/models_c12/` | 9,9 Go | 7 modèles GGUF, llama.cpp b13083 pour Android arm64 et Windows CPU x64 |
| `assets/models/`, `assets/tessdata/` | 24 Mo | EfficientNet-Lite0 int8, tessdata eng et fra (V5-01) |
| `build/` | 2,9 Go | Artefacts de compilation |

**Fait établi, risque de conservation.** Les preuves primaires des 21 cycles (JSON de résultats, prédictions, corpus, scripts) ne sont pas versionnées. Elles n'existent que dans le répertoire de travail du worktree. Seuls les rapports Markdown sont versionnés dans `main`. Ce constat ne vaut pas recommandation d'action (voir §10).

### 1.2 Statut des travaux

| Statut | Travaux |
|---|---|
| **Réalisés et achevés** | V5-00 à V5-00-C3 (documentaire), V5-01, C1 à C18, C20, C21 |
| **Réalisé, partiellement inachevé** | C19 : le complément Android (pipeline PDF de bout en bout, serveur résident) a été interrompu par la déconnexion de l'appareil. C20 et C21 notent ce complément comme « non repris » |
| **Remplacé** | Le plan d'expérimentation E1 à E7 de V5-00, déclaré « partiellement obsolète » par V5-00-C3. Le moteur à règles C1 à C4 a été remplacé comme référence par le composite génératif et déterministe (C14 à C18) |
| **Abandonnés en cours de cycle** | Fine-tuning partiel de MiniLM (C10, 100 % d'abstention). Phi-3.5 en fp32 sur PC (C12, ~15 Go chargés puis abandon). Llama-3.2-1B (C12, accès restreint, HTTP 401) |
| **Reportés par décision** | Vision (LiteRT + EfficientNet), OCR (Tesseract), extraction d'images, PdfRenderer. Décision consignée dans V5-02 : « reportés (non abandonnés) » |
| **Proposé, non validé** | V5-02, sélection technologique documentaire (PdfBox-Android 2.0.27.0 et moteur d'interprétation propre). Statut : « soumise à validation du propriétaire » ; validation **suspendue** depuis C2 |
| **Envisagés, non engagés** | V5-03 (conception), accélération GPU sur PC (build Vulkan ou HIP), serveur résident sur Android, corpus retail du propriétaire, mesure énergétique sur batterie |
| **Hors V5** | `verification-consolidation-composantes-v4.md` (9 décembre) audite des orientations V4. Il est rangé dans `rapport-v5/` mais ne concerne pas V5 |

---

## 2. Chronologie synthétique

Les dates sont celles des en-têtes de rapports. Les horodatages de fichiers sont en heure locale (UTC-5) ; certains en-têtes datés du 10 décembre correspondent à des fichiers écrits le 9 décembre au soir.

| Date | Cycle | Objectif | Contribution principale |
|---|---|---|---|
| 7 déc. | **V5-00** | Faisabilité et cadrage | « Préparable sous réserves » ; « OCR ≠ compréhension » ; aucune solution ne transforme un reçu arbitraire en lignes fiables sans confirmation humaine |
| 7 déc. | **V5-00-C1** | Qualification juridique et commerciale | Chaînes admissibles : LiteRT, EfficientNet-Lite0, Tesseract, PdfBox. ML Kit et MediaPipe non qualifiés (conditions d'utilisation Google et télémétrie). Syncfusion et MuPDF (AGPL) incompatibles |
| 7 déc. | **V5-00-C2** | Versions figées | LiteRT 1.4.2, Tesseract4Android 4.9.0, PdfBox-Android 2.0.27.0 + BouncyCastle 1.72. LiteRT 2.x rejeté. « Passage aux expérimentations autorisé » |
| 7 déc. | **V5-00-C3** | Revue contradictoire | « Prêt pour les expérimentations sous réserves » ; une répétition par l'agent ne vaut pas approbation |
| 7 déc. | **V5-01** | Pertinence sur appareil | Vision, OCR et PDF exécutés sur le Motorola, hors ligne ; APK release ~112 Mo |
| 7 déc. | **V5-01-C1** | Recentrage sur le PDF texte | Décision du propriétaire : vision et OCR reportés. Moteur Dart ; 12 PDF synthétiques ; APK ~56,4 Mo |
| 7 déc. | **V5-02** | Sélection technologique | Proposition documentaire soumise à validation ; aucune expérimentation |
| 7-8 déc. | **C2** | Corpus réel (ATI) | Moteur figé sur 72 documents réels : la généralisation n'est pas démontrée ; validation de V5-02 suspendue |
| 8 déc. | **C3** | Consolidation des règles | Hold-out de 39 documents : gains réels mais modestes |
| 8 déc. | **C4** | Résolveur de total | 96,4 % / 0 % sur 28 totaux ; indépendance partiellement compromise |
| 8 déc. | **C5** | Qualification du moteur figé | 391 totaux réels : 59,1 % / **37,1 % de silencieux** ; C4 ne se généralise pas |
| 8 déc. | **C6** | Autres paradigmes | Réduire les silencieux coûte de l'exactitude ; « insuffisantes » |
| 8 déc. | **C7** | Diagnostic du pipeline | Le montant juste est présent dans le texte extrait dans 94,1 % des cas : l'interprétation des rôles plafonne |
| 8 déc. | **C8** | Attribution de rôles (MiniLM, BOW) | Aucun gain démontré |
| 8 déc. | **C9** | Données maîtrisées | Générateur synthétique ; aucun transfert vers le réel |
| 8 déc. | **C10** | Diversité contre modèle | La diversité des données est le premier levier (+31 points) |
| 8 déc. | **C11** | LLM local (PC) | Qwen2.5 0,5B et 1,5B en fp32 : capacité multi-champs ; « B — orientation conditionnelle » |
| 8 déc. | **C12** | Plafond informationnel et seuil matériel | Première inférence LLM sur Android (Q4) ; llama.cpp Windows bloqué par WDAC |
| 9 déc. | **C12-R** | Modèles plus grands | Phi-3.5 (MIT) 83,3 % / 12,5 % ; Qwen2.5-3B 100 %, mais licence non commerciale |
| 9 déc. | **C13** | Preuves et vérification | « C — report recommandé » hors du périmètre actif |
| 9 déc. | **C14** | Orchestration composite | La normalisation aide ; le composite ne bat pas le meilleur modèle seul |
| 9 déc. | **C15** | Résolution déterministe des contradictions | 95,8 % / 4,2 % sur 24 documents indépendants (synthétiques) |
| 9 déc. | **C16** | Sémantique des rôles | **99,0 % / 1,04 %** sur 96 documents indépendants **synthétiques**. Première orientation explicite du propriétaire : « B — poursuite recherche, sans intégration produit » |
| 9-10 déc. | **C17** | Transfert hors générateur | 17 documents hors C10, dont 2 seulement sont réels : 94,1 % / 5,9 %. Composite exécuté sur Android |
| 10 déc. | **C18** | Généralisation transactionnelle et coûts | Résolveur C18 ; profil de coût ; serveur chaud sur PC ; contexte long ; parité NDK |
| 10 déc. | **C19** | Qualification intégrale (ATI) | 8 documents réels : total 75 % / 12,5 % ; autonomie document 25 % ; extraction PDF Android partielle |
| 9-10 déc. | **C20** | Structure et relations | Reconstruction spatiale : commerçant, date et lignes améliorés |
| 9-10 déc. | **C21** | Annotations et autonomie | Autonomie 75 % sur 8 documents ; 0 erreur parmi 6 documents autonomes, avec circularité reconnue. **Dernier cycle** |

---

## 3. Matrice comparative des résultats

Indicateur principal : le **total du document**.

- **Exactitude stricte** : le moteur donne une valeur et elle est juste.
- **Silencieux** : le moteur donne une valeur fausse sans s'abstenir.
- **Abstention** : le moteur ne propose pas de valeur.

Seuils fixés en C4 et inchangés depuis : **≥ 90 % d'exactitude, ≤ 1 % de silencieux** ; une abstention n'est jamais comptée comme correcte.

Colonne « Indép. » : **Oui** si le jeu est gelé et inédit ; **Partielle** si le jeu a déjà été vu par un cycle antérieur ou sert à concevoir ; **Non** si le résultat est obtenu sur le jeu de conception ou après correction motivée par ce jeu.

| Cycle | Approche | Corpus (nature, n) | Indép. | Exact. | Silenc. | Abst. | Plateforme |
|---|---|---|---|---:|---:|---:|---|
| C1 | Règles Dart | Synthétique, 6 (éval.) | Partielle | 6/6 | 0 | 0 | Android + hôte |
| C2 | Règles C1 figées | **Réel** ATI, 67 | Oui | 40,3 % | 22,4 % | — | Hôte |
| C3 | Règles C3, spatial | Réel, 36 | Oui (petit) | 52,8 % | 2,8 % | — | Hôte |
| C4 | Résolveur de total | Réel, 28 | **Partielle** (échecs inspectés) | 96,4 % | 0 % | 0 % | Hôte |
| C5 | C4 figé | **Réel, 391** | **Oui** | **59,1 %** | **37,1 %** | 3,8 % | Hôte |
| C6 | Abstention d'abord | Réel, 117 (hold-out issu de C5) | Partielle | 42,7 % | 17,1 % | 40,2 % | Hôte |
| C8 | MiniLM / hybride | Réel, 117 | Partielle | 15 à 16 % | 5 à 40 % | 8 à 78 % | Hôte |
| C9 | BOW appris | Synthétique, familles inconnues, 60 | Oui | 58,3 % | 40 % | 0 % | PC |
| C10 | MiniLM + tête | Synthétique, 80 | Oui | 53,8 % | 8,8 % | 22,5 % | PC |
| C11 | Qwen2.5-1.5B fp32 | Synthétique, 12 | Oui (petit) | 66,7 % | 16,7 % | 16,7 % | PC |
| C12 | Qwen2.5-1.5B fp32 | Synthétique, 24 | Oui | 62,5 % | 25 % | 12,5 % | PC |
| C12-R | Phi-3.5 Q4 | Synthétique, 24 | Oui | 83,3 % | 12,5 % | 4,2 % | **Android** |
| C12-R | Qwen2.5-3B fp32 | Synthétique, 12 | Oui | 100 % | 0 % | 0 % | PC (licence non commerciale) |
| C13 | Qwen3-4B Q4 | Synthétique, 24 | Oui | 83,3 % | 16,7 % | 0 % | Android (8) + PC (16) |
| C14 | Qwen3 + normalisation | Synthétique, 24 | Partielle | 91,7 % | 8,3 % | 0 % | PC (hors ligne) |
| C15 | + résolveur C15 | Synthétique, 24 | Oui | 95,8 % | 4,2 % | 0 % | PC |
| C16 | + résolveur C16 | **Synthétique, 96** | **Oui (gelé)** | **99,0 %** | **1,04 %** | 0 % | PC |
| C17 | C16 figé | Hors C10, 17 (2 réels, 12 artificiels, 3 démos) | Oui | 94,1 % | 5,9 % | 0 % | PC ; 6 documents sur Android |
| C18 | + résolveur C18 | C16 (96) et C17 (17) rejoués | **Non** (corrections motivées par t0398 et hf_synrec_010) | 100 % | 0 % | 0 % | PC ; 4 documents sur Android |
| C19 | Génération + C18 | **Réel** ATI, 8 | Oui | **75 %** | **12,5 %** | 12,5 % | PC |
| C20 | Superposition structurelle | Réel, 8 (mêmes que C19) | Non | 75 % | 12,5 % | — | PC |
| C21 | Superposition structurelle | Réel, 8 (mêmes) | Non | 75 % | — | — | PC |

Champs autres que le total, sur documents réels :

| Cycle | Commerçant | Date | Lignes (rappel des montants) | Lien libellé-montant | Autonomie document (simulée) |
|---|---|---|---|---|---|
| C2 (67) | 46,3 % (41,8 % silencieux) | 4,5 % | Rappel 0,675, précision 0,621 | — | — |
| C19 (8) | 25 % (50 % silencieux) | 0 %, 66,7 % après nouveau score | ~30 à 40 % | 0 % (artefact d'oracle) | 25 % |
| C20 (8) | 62,5 % | 83,3 % | 97,1 % | 85,7 % | 62,5 % (20 % d'erreur parmi les autonomes) |
| C21 (8) | 83,3 % (référence historique, n=6) ; 100 % (annotations C21, circulaires) | 83,3 % / 100 % | 96,5 % | — | 75 % (0 sur 6 erreurs) |

Sur synthétique (C16, 96 documents), le commerçant, la date et la référence atteignent 100 %, et les lignes environ 0,95 à 0,96.

---

## 4. Performances Windows et Android

### 4.1 Matériel

| Plateforme | Connu | Inconnu |
|---|---|---|
| **Android** | Motorola **moto g24 power**, série `ZT322P23HJ`. Android 14, arm64-v8a, plateforme `mt6768` mesurée. MemTotal 7 978 796 kB. Écran 720×1612. Données documentaires (C11, non mesurées) : Helio G85, 2×A75 à 2,0 GHz + 6×A55, GPU Mali-G52 MC2, pas de NPU | Thermique du SoC (champ `thermal_raw` vide), RSS des processus, consommation sur batterie |
| **Windows** | PC Windows. GPU **AMD Radeon RX 6600 XT** (pilote 32.0.21045.29003, runtime Vulkan présent). Inférence **CPU seulement** (`-ngl 0`, 6 threads pour llama-cli). torch 2.9.1+cpu, transformers 4.46.3. Politique WDAC active (WinError 4551 en C12, levée pour le binaire llama-cli à partir de C13) | **Modèle de processeur, nombre de cœurs, RAM** : jamais consignés dans les rapports ni dans les JSON |

### 4.2 Mesures sur Android

Toutes les mesures LLM sur Android :
- appellent `llama-cli` (llama.cpp b13083, arm64) par `adb shell`, depuis `/data/local/tmp`, hors de toute application ;
- utilisent `-c 2048 -t 4 -ngl 0 --temp 0 -n 500` ;
- **rechargent le modèle à chaque document** (exécution à froid) ;
- ont lieu **sur alimentation USB**, ce qui empêche toute mesure d'énergie autonome.

| Composant | Mesure | Portée | Source |
|---|---|---|---|
| Vision EfficientNet-Lite0 int8 (LiteRT 1.4.2) | 37 à 39 ms par image (hors décodage) ; préparation 62 à 64 ms | Étape | V5-01 |
| OCR Tesseract eng+fra (photo, capture) | 1,0 à 1,5 s | Étape | V5-01 |
| PDF scanné (rendu + OCR) | ~458 ms | Étape | V5-01 |
| Extraction PDF texte PdfBox-Android | 75 à 117 ms par document ; à froid ~500 ms, à chaud 40 à 120 ms | Étape | V5-01, C1 |
| Interprétation à règles (Dart) | < 0,2 s (déclaré, non isolé) | Étape | C1 |
| Extracteur PDF natif C (FlateDecode) | 0,17 à 0,19 s ; utilisable sur 1 document sur 2 | Étape | C19 |
| Résolveur NDK (C17, C18) | ~0,1 à 0,2 s (surcoût `adb shell` inclus) | Étape | C17, C18 |
| Qwen2.5-0.5B Q4 (469 Mo) | **47,4 s par document** ; génération 12,6 tok/s ; prompt 36 tok/s | Commande complète, n=6 | C12 |
| Qwen2.5-1.5B Q4 (1,12 Go) | 63,8 s par document | Commande complète, n=4 | C12 |
| Qwen2.5-3B Q4 (2,10 Go) | 121,4 s par document | Commande complète, n=8 | C12-R |
| Phi-3.5-mini Q4 (2,39 Go) | 247,6 s (n=8) ; 286,6 s (n=16) | Commande complète | C12-R |
| **Qwen3-4B Q4 (2,50 Go)** | 231,8 s (n=8, C12-R) ; **232,8 s** (n=6, C17) ; **226,3 s** (n=4, C18) ; prompt 7,3 à 8,2 tok/s ; **génération 1,9 à 2,1 tok/s** | Génération à froid | C12-R, C17, C18 |
| Chaîne C18 sur appareil | Dépôt du fichier 0,14 à 0,25 s + accès 0,2 s + génération 205 à 269 s + résolution 0,17 à 0,21 s | **Seule chaîne Android chronométrée par étape** (texte déjà extrait) | C18 |
| Chaîne PDF, génération et résolution | u024 : extraction 0,17 s + génération 29 s, **abstention** ; u026 : extraction inutilisable | Partielle, non qualifiée | C19 |
| Ressources | MemAvailable système entre 3,9 et 4,8 Go ; température batterie +3 à +6 °C par série (25 → 31 °C sur ~23 min en C17) ; stockage du laboratoire sur l'appareil ~8,3 Go | Instantanés | C12 à C18 |
| Empreinte de l'APK de laboratoire | Release ~112 Mo (vision + OCR + PDF) ; ~56,4 Mo (PDF seul) ; AAR PdfBox ~3,1 Mo | Laboratoire, pas Inventory | V5-01, C1 |

### 4.3 Mesures sur Windows

| Composant | Mesure | Portée | Source |
|---|---|---|---|
| PdfBox 2.0.27 (Java) | ~989 ms par unité (lancement de la JVM probablement inclus, « indicatif ») | Étape | C2 |
| Moteur à règles (Dart, hôte) | ~13 ms par document | Étape | C2 |
| Rôles C8 (Python) | C4 3,5 ms ; MiniLM 140 ms ; chargement MiniLM 2,5 s | Interprétation | C8 |
| MiniLM avec tête entraînée | 0,26 à 0,41 s par document (mesuré ; le rapport C10 dit « estimé 0,05 à 0,2 s ») | Interprétation | C10 |
| Qwen2.5-0.5B fp32 (transformers) | 49,4 s (C11) ou 75,9 s (C12) par document, pour les mêmes sorties | Génération seule | C11, C12 |
| Qwen2.5-1.5B fp32 | 104,7 s (C11) ou 130,6 s (C12) ; chargement 229 s | Génération seule | C11, C12 |
| Qwen2.5-3B fp32 | 389,7 s par document ; chargement 722 s ; 12,3 Go de paramètres | Génération seule | C12-R |
| **Qwen3-4B Q4 (llama-cli, 6 threads)** | **40,6 s** (C13), **40,7 s** (C15), **42,1 s** (C16) par document synthétique ; **128,3 s** par document réel ATI en interprétation intégrale (C19) | Génération par processus, rechargement compris | C13 à C19 |
| Phi-3.5 Q4 (llama-cli) | 45,1 s en natif ; 89 s avec preuves | Génération | C13 |
| Qwen3-4B Q4, profil de coût | `n_predict=1` : 46 s ; `n_predict=200` : 199 s ; génération 1,2 tok/s, « CLI concurrent » | Diagnostic (sous charge concurrente) | C18 |
| Qwen3-4B Q4, serveur chaud (`llama-server`) | 1ʳᵉ requête 44,5 s (prompt de 324 tokens en 10,4 s, ~31 tok/s ; 200 tokens générés en 34 s, ~5,8 tok/s) ; 2ᵉ requête 34,2 s (prompt en cache, 0,2 s) | Génération, document court | C18 |
| Contexte long (FCC) | ctx 4096 ~345 s ; ctx 8192 nécessaire pour les deux documents ; 300 à 450 s | Génération | C18 |
| Résolveur déterministe, structure spatiale | 1 à 4,4 ms ; structure 5 à 12 ms | Étape | C15, C16, C20, C21 |
| Orchestration adaptative (totaux seuls) | 59 s contre 253 s (6 documents ; 0,33 appel de génération par document) ; **ne s'applique pas** à l'interprétation intégrale (C19 : ~128 s) | Stratégie, sous-ensemble | C18, C19 |

### 4.4 Comparabilité

- **Comparables :** Qwen3-4B Q4 avec les mêmes poids, le même binaire llama.cpp b13083, sur documents courts et à froid. Android donne ~226 à 233 s, Windows ~40 à 42 s, soit un rapport d'**environ 5,5 à 6** (C17 indique « ~6× »). Débit de génération : 1,9 à 2,1 tok/s sur Android ; ~5,8 tok/s sur Windows avec serveur chaud.
- **Non comparables :**
  - transformers fp32 sur PC contre GGUF Q4 sur Android : runtimes, précisions et prompts différents (troncature à 6000 contre 3500 caractères, 900 contre 500 tokens) ;
  - le profil de coût C18 (sous charge concurrente) et les ~41 s par document mesurés en C13 à C16 ;
  - les documents synthétiques courts (~41 s) et les documents réels ATI (~128 s) ;
  - PdfBox Java sur PC (avec JVM) et PdfBox-Android dans l'application.
- **Incohérences non expliquées dans les sources :** pour des sorties identiques, les temps PC de C11 et C12 diffèrent de 50 % (49,4 contre 75,9 s ; 104,7 contre 130,6 s).
- **Traitement complet non mesuré.** Aucune mesure ne couvre la chaîne entière « PDF original → résultat interprété » sur l'une ou l'autre plateforme dans des conditions qualifiées. La chaîne Android la plus complète (C18) part d'un texte déjà extrait ; la tentative depuis le PDF (C19) a abouti à une abstention.

---

## 5. Bilan des optimisations expérimentées

| Optimisation | Effet mesuré | Statut |
|---|---|---|
| Recentrage sur le PDF texte (sans vision ni OCR) | APK de laboratoire de 112 à 56,4 Mo | Mesuré (C1) |
| Quantification Q4_K_M (GGUF) | Rend l'inférence possible sur Android (0,5B à 4B) ; **la dégradation de qualité par rapport à fp32 n'est pas isolée** | Partiel (C12) |
| Troncature du prompt Android (3500 caractères) | Une sortie coupée avant le total en C12 | Effet de bord observé |
| Serveur chaud (`llama-server`, PC) | Supprime le rechargement et le préremplissage répété (10,4 → 0,2 s) ; décodage inchangé (~34 s pour 200 tokens) | Mesuré (C18), PC seulement |
| Serveur chaud sur Android | Binaire déposé ; écoute non confirmée | **Non démontré** (C19) |
| Orchestration adaptative (génération évitée si un total fort est unique) | −67 % de temps sur 6 documents, totaux seulement ; pas de gain en interprétation intégrale | Mesuré, portée limitée |
| Composite par vote ou routage (C14) | Silencieux ramenés à 0 % au prix d'abstentions ; aucun gain sur le meilleur modèle seul | Mesuré (synthétique) |
| Normalisation numérique (`coerce_num`) | +2 totaux sur 24 | Mesuré (C14) |
| Résolveurs déterministes C15, C16, C18 | 86,5 → 99,0 % sur 96 documents (C16) ; coût de quelques millisecondes | Mesuré (synthétique) |
| Contexte 2048 → 4096 → 8192, segmentation tête et queue | Les débordements de contexte sur documents longs sont levés ; coût de 300 à 450 s sur PC | Mesuré (C18) |
| Reconstruction spatiale (PdfBox, C20 et C21) | Commerçant, date et lignes nettement améliorés ; coût de 5 à 12 ms | Mesuré (8 documents réels) |
| Accélération GPU sur PC (RX 6600 XT) | `llama-cli --list-devices` : aucun périphérique (binaire CPU seulement) | **Non démontrée** (C19) |
| GPU ou NPU sur Android | Non testé ; C18 note « Do not expect GPU on Moto G24 for this stack » (affirmation non mesurée) | Inconnu |
| Variation du nombre de threads | Non expérimentée (4 sur Android, 6 sur PC, fixes) | Inconnu |
| Fine-tuning partiel de MiniLM | Échec (100 % d'abstention) | Abandonné (C10) |

---

## 6. Bilan de fiabilité et de généralisation

**Extraction documentaire.** Elle est **démontrée** sur les PDF à calque texte. Sur 391 documents réels, le montant juste figure dans le texte extrait dans 94,1 % des cas (C7). PdfBox a réussi 72 extractions sur 72 (C2) et 498 sur 498 (C5). Les limites portent sur les PDF à image ou à encodage complexe (C19, u026). L'OCR et la vision n'ont été évalués que sur 6 documents et 8 images (V5-01), avant leur report.

**Interprétation.** C'est le **goulot établi**. Sans modèle génératif, les règles plafonnent à 59 % sur documents réels avec 37 % de silencieux (C5). Le composite génératif et déterministe atteint 99 % sur synthétique, mais 75 % avec 12,5 % de silencieux sur 8 documents réels (C19). Selon C20, les pertes résiduelles viennent des **relations et des rôles** (plateforme ou vendeur, date de commande ou de facture, libellé et colonne monétaire), pas d'un manque de texte.

**Identification des biens.** Elle est **prototypique**. Sur 8 documents réels, le rappel des montants de lignes atteint 96,5 à 97,1 % après reconstruction spatiale (C20, C21), et 24 biens sur 25 sont jugés autonomes en simulation (C21). Mais les annotations C21 partagent des heuristiques avec l'extracteur : le rapport reconnaît que ces scores mesurent « surtout la cohérence de politique de rôles, pas un oracle humain indépendant ». Les quantités n'étaient pas annotées dans les oracles ATI (C19). Aucun bien n'a été créé dans Inventory.

**Exactitude et erreurs silencieuses.** Le seuil de ≤ 1 % n'a jamais été démontré.
- Le meilleur résultat indépendant, C16 (1/96), a une borne supérieure unilatérale de **4,5 %**.
- Les rapports estiment à **299** documents indépendants sans erreur, ou 473 avec une erreur, le volume nécessaire pour établir ≤ 1 %.
- Hors synthétique, les taux observés vont de 5,9 % (17 documents) à 12,5 % (8 documents réels).

**Mécanismes d'abstention.** Ils sont **efficaces mais coûteux**.
- Ils convertissent des silencieux en abstentions : C6 abstention d'abord, gardes C14, vérificateur C13 avec Phi (0 % de silencieux et 37,5 % d'abstention).
- Le vérificateur C11 rejetait des totaux corrects (10 faux rejets sur 24 en C12).
- C21 introduit une abstention sur un champ requis qui bloque l'autonomie du document.

**Généralisation à des documents inconnus.** Les rapports documentent trois effondrements successifs :
- de C1 (6/6 synthétique) à C2 (40 % réel) ;
- de C4 (96 % sur 28) à C5 (59 % sur 391) ;
- de C16 (99 % synthétique) à C19 (75 % réel).

Les résultats de C18 (100 %) et de C21 (0 erreur) sont obtenus **après** des corrections motivées par les cas mêmes qu'ils évaluent, ou avec une circularité d'annotation. Ce ne sont pas des preuves de généralisation.

**Corpus réels et synthétiques.**

| Corpus | Nature | Taille utilisée | Restrictions |
|---|---|---|---|
| C1, C9, C10 | Synthétique (générateur ReportLab du laboratoire) | 12 ; 225 ; 460 | Régularités propres au générateur (C10) |
| ATI | Réel public (organismes québécois), surtout Amazon et B2B | 159 unités (C2), 498 (C5), 20 (C19) | Pas d'entraînement commercial (LAI art. 12) ; génération locale admise « avec réserve » (C19) ; oracles semi-automatiques jamais validés visuellement par le propriétaire ; oracles modifiés entre C2 et C4 pour plusieurs unités |
| FCC | Réel (facturation télécom) | 2 | Recherche avec réserve |
| HF `synrec` | Artificiel tiers (Apache-2.0) | 12 | Pas des transactions réelles |
| Retail du propriétaire | Réel, représentatif d'Inventory | **0** | Demandé en C17, C18, C19 et C21 ; jamais fourni |

**Réduction effective de l'effort utilisateur.** Elle n'est **jamais chronométrée**. On ne dispose que d'estimations :
- C1 : saisie manuelle 30 à 90 s, contre moins de 0,2 s de calcul plus 10 à 20 s de relecture ;
- C2 : 51 documents sur 72 « à risque de charge cognitive » ;
- C19 : « promesse non tenue sans fiabilité large » ;
- C21 : ~92 % des champs (« slots ») remplis, sur 8 documents, « estimation de structure, pas chronométrage humain ».

---

## 7. Capacités démontrées et limites

### 7.1 Faits établis (preuves directes dans les rapports et les JSON)

- Extraction du texte PDF fiable sur documents numériques à calque texte (PdfBox 2.0.27), sur PC et sur Android.
- Exécution hors ligne sur le Motorola de LiteRT, Tesseract et PdfBox (V5-01, mode avion), puis de llama.cpp avec des modèles GGUF de 0,5B à 4B (C12 à C18).
- Exécution sur Android d'un composite génération (Qwen3-4B Q4) et résolution NDK sur 4 à 6 documents courts, avec des verdicts de total identiques au PC sur ce sous-ensemble (C17, C18).
- Interprétation à règles seule insuffisante sur documents réels : 59 % / 37 % sur 391 documents (C5).
- Le texte contient l'information ; la difficulté porte sur les rôles et les relations (C7, C20).
- Le génératif local sur processeur coûte environ 40 s par document court sur PC et environ 230 s sur Android, à froid ; le décodage domine le coût.

### 7.2 Résultats expérimentaux (valables dans leurs conditions, non généralisables)

- 99,0 % / 1,04 % sur les totaux de 96 documents synthétiques (C16).
- 94,1 % / 5,9 % sur 17 documents hors générateur, dont 2 réels (C17).
- 75 % / 12,5 % sur les totaux de 8 documents réels ATI ; autonomie de 25 à 75 % selon le cycle et la référence d'annotation (C19 à C21).
- Gains de la reconstruction spatiale sur factures marketplace (C20, C21).
- Bénéfice du serveur chaud et de l'orchestration adaptative sur PC, pour les totaux (C18).

### 7.3 Hypothèses formulées dans les rapports (non démontrées)

- « Transfert prometteur » vers le retail réel (C17).
- Objectifs de performance indicatifs (C18) : reçu court sur PC chaud en 5 à 15 s ; Android chaud en 30 à 90 s.
- Accélération GPU possible sur PC avec un build Vulkan ou HIP (C19).
- Réduction d'effort élevée si l'autonomie est fiable (C19, C21).

### 7.4 Limites techniques et fonctionnelles

- Décodage autorégressif sur processeur : 1,9 à 2,1 tok/s sur Android.
- Rechargement du modèle à chaque document ; serveur résident non démontré sur Android.
- Contexte de 2048 tokens insuffisant pour les documents longs ; un contexte de 8192 est coûteux et sa viabilité sur Android n'est pas démontrée.
- Stockage : modèle de 2,4 Go (Qwen3), 4,7 Go pour Phi et Qwen3 ensemble ; ~8,3 Go de laboratoire sur l'appareil.
- Fonctionnel : catégories transactionnelles sous-évaluées (taxes différenciées, remises, acomptes, remboursements) ; aucun modèle de données « document multi-biens » dans Inventory (V5-00 : un `rel_path` par ligne) ; vision et OCR reportés.

---

## 8. État des connaissances multiplateformes

### 8.1 Orientations directrices applicables (sans valeur d'exigence)

`Inventory-Distributed-Environment.md` (7 décembre 2026) et `Inventory-Technical-Sustainability.md` posent les principes suivants :
- **autonomie** : un téléphone seul suffit aux fonctions essentielles (§3.1) ;
- **complémentarité** plutôt que réplication (§3.2) ;
- le téléphone comme point d'acquisition et l'ordinateur comme ressource de calcul possible (§5 à §7) ;
- une mutualisation dont la pertinence « dépend du bénéfice réel obtenu, en tenant compte des coûts de communication, de coordination et de disponibilité » (§7) ;
- la sobriété sur chaque appareil (§16) ;
- l'assistance comme enrichissement, jamais comme condition d'usage (Sustainability §14).

Le premier document précise qu'il ne détermine « ni une architecture distribuée définitive, ni un protocole de communication, ni une stratégie de synchronisation » (§17). `docs/INDEX.md` les classe comme prospectifs, sans autorité d'exigence.

### 8.2 Composants exécutés par plateforme

| Composant | Windows | Android | Nature de la portabilité |
|---|---|---|---|
| PdfBox 2.0.27 | Oui (Java, `PdfBoxSpatialExtract`) | Oui (`pdfbox-android` 2.0.27.0 dans l'application de laboratoire) | Même famille logicielle, artefacts distincts ; spans spatiaux produits sur les deux plateformes |
| Moteur à règles Dart (`InventoryDocumentIntelligence`) | Oui (`flutter test` sur l'hôte) | Oui (application, C1) | Portable de fait (Dart pur) ; moteur remplacé ensuite comme référence |
| llama.cpp b13083 + Qwen3-4B Q4 (mêmes poids) | Oui (CPU x64) | Oui (CPU arm64, `adb shell`) | **Même moteur et mêmes poids** ; verdicts de total identiques sur le sous-ensemble commun (C17) ; écart non expliqué pour Phi entre PC et Android sur les mêmes documents (37,5 % contre ~75 %, C13) |
| Résolveur déterministe | Python (C15, C16, C18) | C natif NDK (C17, C18) | **Réimplémentation** ; parité sur 4 documents (C18) ; un bogue d'analyse des montants européens corrigé côté NDK |
| Extraction PDF native (FlateDecode) | — | Oui, partielle (C19) | Propre à Android dans le laboratoire |
| LiteRT + EfficientNet, Tesseract | Non (le test OCR sur PC de C6 n'a pas tourné, fichiers introuvables) | Oui (V5-01) | Android seulement ; reportés |
| Structure spatiale C20 et C21, rôles C8 à C10, transformers | Oui (Python) | **Non exécutés** (« spatial_on_device: not_run ») | Portabilité **inconnue** |
| `llama-server` (modèle résident) | Oui (C18) | Non confirmé (C19) | Inconnue sur Android |
| Accélération matérielle | GPU présent, non exploité | GPU Mali non testé ; pas de NPU (documentaire) | Inconnue |

### 8.3 Connaissances disponibles pour une évaluation ultérieure

- **Rapport de vitesse mesuré** pour une même charge (Qwen3-4B Q4, documents courts, à froid) : Android environ 5,5 à 6 fois plus lent que le PC en processeur seul.
- **Décomposition des coûts :**
  - les étapes légères (extraction, structure, résolution : de quelques ms à 0,2 s) sont exécutables sur le téléphone à coût négligeable ;
  - la génération domine (~230 s sur le téléphone, ~40 s sur le PC à froid, ~34 à 44 s avec serveur chaud).
- **Empreinte :**
  - modèles de 0,47 à 2,5 Go ;
  - application de laboratoire de 56 à 112 Mo selon les composants embarqués ;
  - +3 Mo estimés pour PdfBox dans Inventory (estimation C1).
- **Observations thermiques et mémoire (indicatives) :** +6 °C de température batterie sur ~23 min de génération ; ~4 Go de MemAvailable conservés pendant l'inférence 4B sur un appareil à 8 Go.

### 8.4 Inconnues pour cette même évaluation

- coûts de transfert des documents ou des résultats entre appareils ;
- latence et disponibilité réseau ;
- énergie sur batterie ;
- RSS ;
- caractéristiques du processeur et de la RAM du PC ;
- performances GPU du PC ;
- serveur résident sur Android ;
- comportement sur d'autres téléphones ;
- chaîne complète « PDF → résultat » qualifiée sur l'une ou l'autre plateforme.

**Contrainte opérationnelle actuelle (fait).** Les expérimentations Android V5 ont utilisé une application distincte (`io.github.cometom3.v5_01_lab`) et des binaires déposés dans `/data/local/tmp`. Les règles en vigueur (`.cursor/rules/inventory-project.mdc` §6) font d'Inventory la seule application autorisée sur l'appareil de qualification. Toute reprise d'expérimentation sur cet appareil relèverait donc d'une décision du propriétaire. L'état actuel de l'appareil (application de laboratoire et fichiers résiduels) n'a pas été vérifié, faute d'autorisation d'intervention.

---

## 9. Raisons documentées de la suspension de V5-02

1. **Nature de V5-02.** V5-02 est une sélection documentaire proposée le 7 décembre 2026 : PdfBox-Android 2.0.27.0 et une orientation « moteur d'interprétation propre ». Son statut est « soumise à validation du propriétaire ». Elle « n'équivaut pas à une validation fonctionnelle du moteur, ni à une autorisation d'intégration produit ». Aucune expérimentation n'en fait partie.
2. **Suspension.** À partir de C2, les rapports citent « V5-02 (proposé, validation suspendue) ». Le rapport C2 recommande de « traiter V5-02 comme toujours suspendu jusqu'à arbitrage explicite ». **Aucun document n'enregistre l'acte de suspension lui-même** (auteur, date, motif). Elle n'apparaît que comme un état de référence dans les en-têtes.
3. **Motifs successifs consignés :**
   - **C2** : sur corpus réel, l'interprétation est « non concluante / insuffisante en l'état » ; reprise de la validation : « preuves insuffisantes ».
   - **C3** : « rien ne justifie encore de valider V5-02 ».
   - **C4** : ne rouvrir V5-02 « qu'après objectifs démontrés » (≥ 90 % / ≤ 1 %).
   - **C5** : objectifs non atteints ; C4 ne se généralise pas.
   - **C6 à C10** : insuffisance des règles et du ML léger ; la sélection V5-02 (moteur propre sans génératif) est de fait dépassée comme hypothèse technique.
   - **C13 à C15** : « C — report recommandé » de l'interprétation automatique hors du périmètre actif V5.
   - **C16** : orientation du propriétaire « B — poursuite recherche, sans intégration produit » ; « Intégration Inventory : non autorisée / non recommandée ».
   - **C17 à C21** : B maintenu.
4. **Obstacles déclarés ouverts au dernier cycle (C21) :**
   - corpus indépendant et retail réel absent ;
   - circularité entre annotations et heuristiques ;
   - totaux hors Amazon sans génératif ;
   - insuffisance statistique ;
   - réserves juridiques Qwen3 et ATI ;
   - appareil Motorola déconnecté.
5. **Cycle courant.** `docs/INDEX.md` §6 (Inventory 4.1) exclut V5 du périmètre ; les travaux de `rapport-v5/` conservent leur statut de recherche.
6. **Absence de décision postérieure.** Aucune décision n'est consignée après C21 : ni sur les demandes du propriétaire (C17, C18, C19 et C21 : `*_OWNER_REQUEST.md`), ni sur une clôture de V5-01.

---

## 10. Informations manquantes ou insuffisamment établies

- **Corpus :** aucun document retail réel du propriétaire ; aucun oracle validé visuellement par un humain ; oracles ATI modifiés entre cycles sans trace de correction pour plusieurs unités (u011, u037, u053, u056, u057, u131, u149, u150, u152).
- **Statistique :** aucun jeu réel indépendant de plus de 17 documents pour le composite génératif.
- **Performance :**
  - matériel du PC (processeur, RAM) non consigné ;
  - pas de RSS ;
  - pas d'énergie sur batterie (toutes les séries Android sont sur USB) ;
  - pas de thermique SoC ;
  - pas de chaîne complète « PDF → résultat » qualifiée ;
  - GPU PC et serveur résident Android non démontrés ;
  - dégradation due à la quantification non isolée ;
  - temps PC incohérents entre C11 et C12.
- **Effort utilisateur :** jamais chronométré.
- **Juridique :** réserve sur les données de pré-entraînement de Qwen3 ; ATI limité à l'évaluation locale ; aucun avis juridique formel.
- **Conservation des preuves :** résultats, corpus et scripts non versionnés (§1.1).
- **Écarts relevés lors du présent audit (rapport contre JSON) :**
  - C6 : le test OCR n'a pas tourné (`FileNotFoundException`) ; le rapport le dit « non concluant ».
  - C8 : le chiffre « 89 » ne correspond pas au JSON, qui donne 60. Il s'agit d'un libellé hérité de l'instrumentation C7.
  - C10 : latence MiniLM présentée comme « estimée » alors qu'elle est mesurée, et plus élevée.
  - C12 : la licence de Qwen2.5-3B y est classée Apache, par erreur ; C12-R l'a corrigée.
  - C12 : le résultat Android 1,5B converti (3/4) n'est pas étayé par des données par document.
  - C12-R : Phi interrogé avec un gabarit de prompt ChatML et non avec son gabarit natif, sans mention dans le rapport.
- **Documentaire :** `docs/INDEX.md` §4.4 indique « `rapport-v5/` (29 recherches/expérimentations) ». Ce décompte n'intègre pas le présent rapport et inclut un rapport V4 (`verification-consolidation-composantes-v4.md`). Cette actualisation sort du périmètre du mandat et n'a pas été faite.

---

## 11. Références

Les chemins sont relatifs au dépôt principal `Inventory/`, sauf ceux préfixés par `lab:`, qui désignent `Inventory-v5-01/experiments/v5_01_lab/`.

| Thème | Rapports | Preuves primaires |
|---|---|---|
| Cadrage et droits | `docs/rapport-v5/v5-00-*.md` (4) | — |
| Pertinence sur appareil | `v5-01-experimentations-technologiques-pertinence.md`, `v5-01-c1-*.md` | `lab:results/v5_01_*_log_*.txt` |
| Sélection | `v5-02-selection-technologique.md`, `docs/Inventory-V5-Blueprint.md` | — |
| Règles sur corpus réel | `v5-01-c2` à `c7` | `lab:assets/corpus/real_public/` : `results/C2_EVAL_SUMMARY.json`, `results_c3` à `results_c7`, `GOLD_SUMMARY.json` |
| ML léger et données | `v5-01-c8` à `c10` | `lab:…/results_c8` à `results_c10` |
| Génératif local | `v5-01-c11`, `c12`, `c12r` | `results_c12/C12_ANDROID_DEVICE_CHAR.json`, `C12_ANDROID_RESULTS*.json`, `results_c12r/*.json` |
| Composite et résolution | `v5-01-c13` à `c16` | `results_c16/C16_INDEP_SUMMARY.json`, `C16_FROZEN_CONFIG.json` |
| Transfert et Android | `v5-01-c17`, `c18` | `results_c17/C17_ANDROID_COMPOSITE.json`, `results_c18/C18_ANDROID_PIPELINE.json`, `C18_COST_PROFILE_PC.json`, `C18_WARM_SERVER.json`, `C18_PERF_OBJECTIVES.json` |
| Réel intégral et structure | `v5-01-c19` à `c21` | `results_c19/C19_INTEGRAL_SUMMARY.json`, `C19_ANDROID_PDF_PIPELINE.json`, `C19_GPU_ACCEL_STATUS.json`, `C19_HUMAN_EFFORT.json`, `results_c20/C20_VS_C19_N8.json`, `results_c21/C21_SUMMARY.json`, `C21_MATERIAL_STATUS.json` |
| Directeurs | `docs/inventory-documents-directeurs/Inventory-Distributed-Environment.md`, `Inventory-Technical-Sustainability.md` | — |

---

## 12. Verdict sur l'état actuel des connaissances

| Axe | Verdict | Niveau de preuve |
|---|---|---|
| Extraction PDF texte | **Établie** | Comportement observé sur PC et sur Android |
| Interprétation sur synthétique | **Élevée** (99 % / 1 %) | Résultat expérimental, jeu gelé |
| Interprétation sur réel | **Insuffisante** (75 % / 12,5 %, 8 documents) | Résultat expérimental, petit échantillon |
| Identification des biens et associations | **Prometteuse, non qualifiée** | Résultat expérimental avec circularité d'annotation |
| Généralisation | **Non démontrée** | Trois effondrements documentés |
| Erreur silencieuse ≤ 1 % | **Jamais démontrée** | Analyse statistique des rapports |
| Exécution locale sur Android | **Démontrée pour la faisabilité** ; latence d'environ 4 min par document à froid | Observé (USB, 4 à 8 documents) |
| Exécution locale sur Windows | **Démontrée en processeur seul** ; environ 40 s par document court | Observé |
| Énergie, RSS, GPU, serveur résident Android | **Inconnus** | — |
| Réduction de l'effort utilisateur | **Estimée, non mesurée** | Hypothèse |
| Viabilité commerciale | **Non établie** | Réserves juridiques ouvertes |
| Échanges entre appareils | **Aucune connaissance expérimentale** | — |

**Conclusion.** Les connaissances V5 suffisent à décrire ce qui fonctionne : l'extraction, l'exécution locale du génératif sur les deux plateformes, et l'apport des mécanismes déterministes et structurels. Elles permettent aussi de localiser précisément les verrous : la fiabilité sur documents réels, le corpus, la statistique, la latence générative sur téléphone et les droits.

Elles **ne permettent pas** de conclure à la viabilité d'une implémentation V5 : les performances mesurées ne compensent pas l'absence de fiabilité démontrée sur documents réels représentatifs. Elles ne permettent pas non plus d'évaluer quantitativement une complémentarité Windows et Android au-delà du rapport de vitesse de calcul.

Le laboratoire est **en attente de décision du propriétaire** depuis C21. Le présent audit n'en propose pas.

---

**Fin du mandat V5-REF-01.** Aucune autre opération n'a été réalisée.
