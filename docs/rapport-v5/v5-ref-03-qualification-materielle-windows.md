# V5-REF-03 — Qualification matérielle Windows

| | |
|---|---|
| **Mandat** | V5-REF-03 |
| **Date** | 19 décembre 2026 |
| **Précédents** | [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md) (audit, §4 performances), [V5-REF-02](v5-ref-02-conservation-patrimoine-experimental.md), [V5-REF-02-C1](v5-ref-02-c1-securisation-versionnement-patrimoine-experimental.md), rapports C11 à C21 |
| **Nature** | Recherche expérimentale Windows : mesures CPU, GPU, résidence, modèles et quantifications existants, préservation de l'exactitude |
| **Hors périmètre respecté** | Aucune modification d'Inventory, des mécanismes d'interprétation, des corpus ni des références d'évaluation. Aucun entraînement, service distant, transfert externe, intervention Android, modification de pilote ou de paramètre système. Sauvegarde USB intacte. Aucun commit, push ni fusion |

---

## 0. Synthèse

- **Le GPU fonctionne et accélère fortement.** La RX 6600 XT est exploitée par llama.cpp b13083 en **Vulkan**, avec le même commit que le moteur CPU historique. L'utilisation est démontrée par les mesures : 37 couches sur 37 en VRAM, environ 3,1 Go de VRAM occupés, moteur « compute 0 » à environ 95 % pendant la génération.
- **Gains par document court** (Qwen3-4B Q4, prompts gelés C16) :

  | Configuration | Durée par document | Gain |
  |---|---|---|
  | Historique, CPU 6 threads (C16) | 42,1 s | référence |
  | GPU, un processus par document | 8,3 s | ×5,0 |
  | GPU, modèle résident | 5,8 s | ×7,2 |

  En débit, la génération passe de 11,9 à 77 tok/s (×6,5) et le traitement du prompt de 63 à 786 tok/s (×12).
- **L'exactitude est préservée au niveau du résultat final.** Sur les 96 documents C16, le total après résolution est juste pour 95 documents avec 1 erreur silencieuse, identique à la référence (même document résiduel, t0398). La sortie brute du modèle diverge sur 1 document (t0413 : chiffre des milliers perdu), divergence rattrapée par le résolveur.
- **Ligne de base CPU reproduite à l'identique dans ses sorties.** Les 24 documents, les 12 répétitions et les 8 requêtes résidentes donnent des prédictions identiques aux sorties historiques. Les **performances CPU** sont en revanche environ 15 à 20 % inférieures à l'historique, dans des conditions de charge différentes.
- **Le modèle résident n'altère pas les sorties.** Une fois le prompt aligné, ses sorties sont identiques à l'exécution par processus. Il supprime le chargement, mais le **cache de prompts en RAM**, actif par défaut, fait monter la mémoire privée à **11,4 Go** ; avec `--cache-ram 0`, elle reste stable à **3,05 Go**, sans perte de temps.
- **Limites :**
  - Les **contextes longs sur GPU** se dégradent fortement : 40 tok/s de traitement du prompt à 15 000 tokens.
  - **Smart App Control** bloque `llama-cli`, `llama-bench` et la build **HIP/ROCm**. HIP reste donc non qualifié.
  - Température et énergie sont inaccessibles.
- **Portée.** Il s'agit d'une qualification matérielle, **pas d'une qualification fonctionnelle de V5**. La fiabilité sur documents réels représentatifs reste non démontrée (V5-REF-01).

## 1. Configuration constatée

### 1.1 Matériel

| Élément | Constaté | Source |
|---|---|---|
| Processeur | AMD Ryzen 5 3600X, 6 cœurs, 12 threads, 3,8 GHz nominal (Zen 2, AVX2, sans AVX-512) | WMI, `system_info` llama.cpp |
| Carte mère | Gigabyte B550M GAMING X WIFI6 | WMI |
| RAM | 16 Go (2 × 8 Go DDR4-3200 Kingston, KHX3200C16D4/8GX). Pendant la campagne, **5,5 à 7,5 Go disponibles** et 2,2 Go dans MemCompression | WMI, psutil |
| GPU | AMD Radeon RX 6600 XT (RDNA2, gfx1032), **8 176 Mio de VRAM** (7 378 Mio libres au repos, bureau compris) | registre `qwMemorySize`, llama.cpp. WMI `AdapterRAM` plafonne à 4 Go et ne doit pas servir |
| Stockage | Samsung SSD 990 PRO 1 To NVMe (C:, 362 Go libres) | `Get-PhysicalDisk` |
| Alimentation | Plan « AMD Ryzen High Performance » | `powercfg` |

### 1.2 Logiciel et interfaces de calcul

| Élément | Constaté |
|---|---|
| Système | Windows 11 Professionnel 10.0.26300 |
| Pilote graphique | AMD 32.0.21045.35002 (Adrenalin 26.12.1), plus récent que lors de V5-REF-01 (32.0.21045.29003) |
| Vulkan | Instance 1.4.309, périphérique 1.4.315, pilote propriétaire AMD. Couches implicites présentes : OBS, Steam, AMD switchable graphics |
| HIP | `amdhip64_6.dll` fournie par le pilote ; pas de SDK ROCm installé |
| OpenCL, DirectML | DLL système présentes ; **non utilisables** par llama.cpp sur ce matériel |
| Python | 3.12.10, psutil 7.1.3 ; llama-cpp-python 0.3.38 présent mais non utilisé |

### 1.3 Moteurs d'inférence

| Moteur | Provenance | État d'exécution le 19/12/2026 |
|---|---|---|
| `win_bin/` (historique) : llama.cpp b13083, CPU x64, commit 866dc60a3 | Conservé. SHA-256 de l'archive `0401bb6f…304c`, conforme au digest GitHub | `llama-server`, `llama-completion`, `llama-tokenize` : **OK**. `llama-cli`, `llama-bench`, `llama` : **refusés** |
| `win_bin_ref03_vulkan/` : même build b13083, version Vulkan x64 | **Acquis** (release GitHub officielle). SHA-256 `2481f9c9…8755`, conforme. Licence MIT. Fichier `PROVENANCE.txt` | Mêmes exécutables autorisés ou refusés. `Vulkan0: AMD Radeon RX 6600 XT (8176 MiB)` détecté |
| `win_bin_ref03_rocm/` : même build b13083, ROCm 10.0 x64 | **Acquis**. SHA-256 `219f2717…764e`, conforme. Embarque son runtime HIP 7. Fichier `PROVENANCE.txt` | `ggml-hip.dll` **refusée** : aucun périphérique visible |

### 1.4 Restriction système : Smart App Control

- **État.** Smart App Control est **actif**, en mode application (`VerifiedAndReputablePolicyState = 1`, `CodeIntegrityPolicyEnforcementStatus = 2`).
- **Effet.** Le journal Code Integrity (événements 3033, 3077 et 3118) montre le refus de DLL non signées à faible réputation : `llama-cli-impl.dll`, `llama-bench-impl.dll`, `ggml-hip.dll`. Ce refus touche aussi le **binaire historique**, qui fonctionnait de C13 à C19 : la décision de réputation a changé depuis. Le code de sortie est 127, sans message.
- **Contournement retenu.** `llama-completion`, du même build, remplace `llama-cli`. L'équivalence est démontrée au §3.1.
- **Non fait.** Je n'ai modifié aucune politique système, conformément au mandat. Désactiver Smart App Control relève d'une décision du propriétaire. Historiquement, sa réactivation exigeait une réinstallation de Windows ; ce point est à vérifier avant toute décision.

### 1.5 Capacités théoriques et capacités accessibles

| Capacité | Théorique | Accessible aux moteurs, constaté |
|---|---|---|
| GPU Vulkan | Oui | **Oui** (build Vulkan b13083) |
| GPU HIP/ROCm | Pilote HIP 6 présent | **Non** (Smart App Control) ; gfx1032 non vérifié |
| GPU OpenCL, DirectML | DLL présentes | Pas de backend llama.cpp adapté (OpenCL limité à Adreno) |
| CPU 12 threads | Oui | Oui, mais limité par la bande passante mémoire (§3.2) |
| `llama-bench` (bancs normalisés) | — | **Non** ; mesures faites avec `llama-completion` et `llama-server` |
| Température, énergie | — | **Non** : `MSAcpi_ThermalZoneTemperature` est refusé sans droits administrateur, et aucun outil constructeur n'est utilisable |

## 2. Protocole expérimental

### 2.1 Charges

| Charge | Définition | Référence |
|---|---|---|
| **W1 — document court, interprétation complète** (JSON multi-champs) | Les 96 prompts **gelés** C16 (`results_c16/_prompts/c16_<id>.prompt.txt`, vérifiés identiques à `chatml(text[:3500])`). Paramètres `-n 500 -c 2048 --temp 0 -st --no-jinja --no-display-prompt`. Sous-ensembles S24, S8 et S4 = premiers identifiants de `C16_INDEP_IDS.json` | Sorties et scores historiques C16 (`C16_INDEP_BASELINE/RESOLVED.json`) |
| **W2 — contextes de longueurs croissantes** | Concaténation déterministe de textes synthétiques C10 (ordre C16), insérée dans le même modèle de prompt (SYSTEM + USER_TMPL), tronquée à 512, 1 024, 2 048, 4 096, 8 192 et 15 000 tokens. 128 tokens générés (`ignore_eos`) | **Mesure de performance seule.** Aucune exactitude : aucun corpus synthétique long n'existe, et les documents longs ATI et FCC, restreints, n'ont pas été utilisés |
| **W3 — traitements successifs** | W1 enchaîné sur un serveur résident (96 documents), avec et sans cache de prompt, et répétition d'un même document | Sorties de l'exécution par processus et sorties historiques |
| **W4 — modèles et quantifications existants** | W1 sur S24 (GPU) et S8 (CPU) avec les 6 autres GGUF de `models_c12/` | Gold C10 (fonctions de notation historiques) |

Le « document court » couvre l'interprétation documentaire courte et complète du mandat : les documents synthétiques V5 font 110 à 569 caractères, soit environ 220 à 400 tokens de prompt. Aucun corpus synthétique ne fournit de document long. L'interprétation intégrale sur documents réels (C19, ATI) n'a pas été rejouée, par préférence pour les corpus synthétiques et par confidentialité.

### 2.2 Variables contrôlées

- **Fixées :** mêmes poids GGUF ; même commit llama.cpp ; mêmes prompts gelés ; décodage glouton (`--temp 0`) ; `-n 500` ; `-c 2048` (W1) ; même gabarit de chat (mode conversation, `--no-jinja`) ; notation historique inchangée.
- **Variées :** build (CPU ou Vulkan) ; `-ngl` (0, 9, 18, 27, 99) ; threads (2 à 12) ; Flash Attention (auto, on, off) ; mode (processus ou résident) ; cache de prompt ; modèle et quantification.

### 2.3 Chaîne de notation (inchangée)

`c11.extract_json` → `coerce_num` (C14) → `score_pred` et `category_metrics` (C15) → `apply_resolve_c16`. Les divergences avec la sortie historique sont classées en quatre catégories :

| Classe | Signification |
|---|---|
| `identical` | Prédiction identique |
| `formulation_only` | Seuls `uncertainties`, `notes` ou `abstain_total` diffèrent |
| `secondary_fields_differ` | Les champs notés (marchand, date, référence, total) sont identiques ; les lignes ou d'autres champs diffèrent |
| `scored_divergence` | Un champ noté diffère |

Les sorties mal formées que la notation historique ne traite pas sont marquées `unscorable`. Cela ne concerne que les petits modèles (W4).

### 2.4 Mesures

| Mesure | Méthode | Nature |
|---|---|---|
| Chargement, temps et débits prompt et génération, tokens | `common_perf_print` (processus) ; `timings` de `llama-server` | Directe (moteur) |
| Temps jusqu'au premier token | Serveur : premier fragment SSE reçu (**direct**). Processus : chargement + traitement du prompt (**dérivé du moteur**) | Directe ou dérivée |
| Durée totale | Horloge murale autour du processus ou de la requête | Directe |
| RAM | psutil : pic de *working set* et pic de mémoire privée (`peak_pagefile`), échantillonnés toutes les 0,1 s | Directe |
| VRAM | Compteur Windows `\GPU Process Memory(pid)\Dedicated Usage` à environ 1 Hz (pic). Répartition par le journal verbeux du moteur | Directe, échantillonnée |
| Utilisation GPU | `\GPU Engine(pid_*)\Utilization Percentage` par type de moteur. Plusieurs instances « compute 0 » s'additionnent et peuvent dépasser 100 % | Indicative |
| Utilisation CPU | Temps CPU du processus divisé par la durée (cœurs moyens) | Directe |
| Température, énergie | — | **Indisponibles** |

Les chargements sont mesurés **fichier en cache système** : le modèle est déjà lu. Le chargement à froid depuis le disque n'a pas été mesuré, faute de pouvoir vider le cache sans modification système.

### 2.5 Conditions et limites de comparabilité

- **Conditions de charge :**
  - poste en usage réel (Cursor, Chrome, logiciel Radeon) ;
  - CPU de fond environ 7 à 10 % ;
  - 5,5 à 7,5 Go de RAM disponibles ;
  - les conditions des mesures historiques ne sont pas consignées (V5-REF-01 §4.3).
- **Moteur :** `llama-completion` remplace `llama-cli`. Les bibliothèques sont identiques et les sorties aussi (§3.1).
- **Formatage du serveur :** il conserve le saut de ligne final du fichier de prompt, que `llama-completion -f` retire, soit 1 token de plus. Les séries serveur initiales portent cette différence ; les séries « alignées » la neutralisent (§5.3).
- **Comparaison Android :** valable seulement pour Qwen3-4B Q4, même build, documents courts, à froid. Paramètres Android : `-t 4`, `-n 500` ou 600.

## 3. Résultats CPU

### 3.1 Reproduction de la ligne de base (build historique, `-t 6 -ngl 0`, S24, processus par document)

| Mesure | Historique C16 (S24) | REF-03 | Écart |
|---|---|---|---|
| Durée moyenne par document | 43,5 s | **51,2 s** (médiane 52,9 ; écart-type 11,0) | +18 % |
| Traitement du prompt | 63,0 tok/s | 58,5 tok/s | −7 % |
| Génération | 11,7 tok/s | 9,8 tok/s | −17 % |
| Chargement (moteur) | non consigné | 1,98 s | — |
| Premier token (dérivé) | non consigné | 7,7 s | — |
| RAM, pic *working set* / privée | non consigné | 4 483 / 2 450 Mio | — |
| Cœurs moyens occupés | non consigné | 5,57 | — |
| **Sorties** | — | **24 sur 24 identiques** à l'historique | Exactitude 19/24 brute, 24/24 résolue, identique |

Les sorties sont strictement reproduites : mêmes prédictions et mêmes nombres de tokens générés. Le moteur substitué et les conditions actuelles n'introduisent donc aucune divergence d'interprétation.

L'écart de vitesse porte surtout sur la génération, qui est limitée par la bande passante mémoire. Explications plausibles, **non démontrées** :
- charge de fond et pression mémoire (2,2 Go en MemCompression) ;
- nouveau pilote et nouvelle révision de Windows ;
- température non mesurable.

### 3.2 Nombre de threads (build CPU, S4, processus)

| Threads | Durée moy. | Prompt (tok/s) | Génération (tok/s) | Premier token (dérivé) | Cœurs occupés |
|---|---|---|---|---|---|
| 2 | 72,5 s | 26,8 | 7,85 | 15,8 s | 1,9 |
| **4** | **54,3 s** | 44,6 | **10,0** | 10,1 s | 3,8 |
| 6 (historique) | 54,8 s | 57,0 | 9,6 | 8,3 s | 5,6 |
| 8 | 56,1 s | 65,4 | 9,2 | 7,5 s | 7,1 |
| 10 | 57,2 s | 70,5 | 9,0 | 7,1 s | 8,0 |
| 12 | 60,1 s | **71,8** | 8,4 | 7,1 s | 8,1 |

- La **génération culmine à 4 threads** puis décroît : elle est saturée par la mémoire, pas par le calcul. Le **prompt** progresse jusqu'à 10 à 12 threads.
- Sur des documents courts, la génération domine, ce qui place l'optimum entre 4 et 6 threads ; l'écart entre les deux est dans le bruit.
- Le gain CPU accessible sans changer de modèle est donc **marginal**, de l'ordre de 1 %.
- Séparer les threads de prompt et de génération (`-t 4 -tb 12`) n'a pas été mesuré : c'est une marge non qualifiée.
- Exactitude : identique à l'historique pour tous les nombres de threads. Les sorties varient en formulation à 2, 4, 8, 10 et 12 threads (chemins numériques différents), sans divergence notée.

### 3.3 Stabilité CPU

Trois répétitions de S4 (12 exécutions) :
- durée par document dispersée de 5 à 11 % (t0379 : 57,7 à 64,5 s) ;
- génération 9,59 ± 0,50 tok/s ;
- **sorties identiques entre répétitions et identiques à l'historique** (12 sur 12) ;
- aucun échec.

## 4. Résultats GPU et hybrides

### 4.1 Déchargement maximal (`-ngl 99`, Vulkan, processus par document, 96 documents)

| Mesure | Valeur |
|---|---|
| Durée moyenne par document | **8,35 s** (médiane 8,43 ; écart-type 1,14 ; contre 42,1 s historique) |
| Chargement (moteur) | 1,59 s |
| Traitement du prompt | 786 tok/s |
| Génération | **77,0 tok/s** (min 75,8, max 78,1) |
| Premier token (dérivé) | 2,0 s |
| RAM, pic *working set* / privée | 2 535 / 3 277 Mio |
| VRAM, pic (compteur Windows) | **3 076 Mio** |
| Répartition VRAM (journal verbeux) | Modèle 2 376 Mio, cache KV 288 Mio (ctx 2048), calcul 319 Mio. 304 Mio de poids (embeddings) restent en RAM. 37/37 couches |
| Cœurs CPU occupés | 0,67 |
| GPU | « compute 0 » : max 96 %, moyenne 60 % sur la durée du processus (chargement compris) ; environ 95 % pendant la génération (serveur) |

### 4.2 Déchargement partiel et hybride (S8, `-t 6`)

| `-ngl` | Couches | Durée moy. | Prompt (tok/s) | Génération (tok/s) | VRAM pic | RAM pic WS / privée | Cœurs CPU |
|---|---|---|---|---|---|---|---|
| CPU historique (`win_bin`) | 0 | 51,7 s* | 59 | 10,0* | — | 4 484 / 2 450 | 5,6 |
| 0 (build Vulkan) | 0/37 | 53,4 s | **466** | 8,2 | 670 Mio | 2 815 / 1 158 | 5,7 |
| 9 | 9/37 | 39,9 s | 521 | 11,1 | 1 217 Mio | 2 754 / 1 641 | 5,6 |
| 18 | 18/37 | 29,5 s | 587 | 15,5 | 1 808 Mio | 2 684 / 2 161 | 5,4 |
| 27 | 27/37 | 22,0 s | 662 | 22,0 | 2 399 Mio | 2 614 / 2 682 | 5,0 |
| **99** | 37/37 | **9,1 s** | 784 | **75,8** | 3 077 Mio | 2 535 / 3 277 | 0,7 |

\* Valeurs de la série §3.1 restreinte à S8.

- Même avec `-ngl 0`, la build Vulkan **délègue le traitement du prompt au GPU** (déchargement des opérations, tampon de calcul de 621 Mio en VRAM) : le prompt va 8 fois plus vite, mais la génération reste sur CPU.
- Sans les poids réorganisés de la build CPU (1 683 Mio), la RAM résidente baisse de 1,7 Go.
- Le gain croît **de façon non linéaire** avec la part déchargée : la génération reste limitée par les couches restées sur CPU jusqu'au déchargement complet.
- L'hybride n'a d'intérêt que si la VRAM manque. Avec 8 Go et un modèle de 2,4 Go, ce n'est pas le cas.
- La mémoire privée **croît** avec le déchargement : allocations hôtes du pilote Vulkan, mémoire de transfert. C'est une observation, non expliquée en détail.

### 4.3 Flash Attention (`-ngl 99`, S8)

| Option | Durée moy. | Prompt (tok/s) | Génération (tok/s) |
|---|---|---|---|
| auto (défaut) | 9,14 s | 784 | 75,8 |
| on | 8,78 s | 803 | 76,3 |
| off | 9,13 s | **941** | 71,3 |

En document court, les différences sont faibles (±4 %). L'exactitude est identique et la répartition des classes de divergence est la même pour les trois options. L'identité des sorties entre options n'a pas été comparée directement. L'effet devient majeur en contexte long (§4.4).

### 4.4 Contextes de longueurs croissantes (W2, serveur, `cache_prompt=false`, 128 tokens générés)

Prompt en tok/s / génération en tok/s ; entre parenthèses, le temps jusqu'au premier token.

| Tokens de prompt | GPU, FA auto (3 rép.) | GPU, FA off (2 rép.) | CPU `-t 6` (1 rép., ctx 8192) |
|---|---|---|---|
| 572 | 820 / 74 (0,7 s) | 379–471 / 62 (1,2–1,5 s) | 52 / 7,9 (11 s) |
| 1 085 | 315–419 / 71 (2,6–3,5 s) | 359–415 / 57 (2,6–3,0 s) | 50 / 6,9 (22 s) |
| 2 109 | 243 / 67 (8,7 s) | 326 / 47 (6,5 s) | 47 / 6,0 (45 s) |
| 4 157 | 135 / 60 (30,8 s) | 227 / 33 (18,3 s) | 39 / 5,3 (107 s) |
| 8 252 | 72 / 49 (115 s) | 137 / 21 (60 s) | — |
| 7 560 | — | — | 35 / 3,2 (218 s) |
| 15 061 | **40** / 37 (374 s) | 65–73 / 13 (205–230 s) | non testé (RAM) |

- **Mémoire.** La VRAM passe de 4,88 à 4,99 Go avec un cache KV de 16 384 positions réservé (2,3 Go). La RAM du serveur GPU reste à 2,7 / 5,2 Go (*working set* / privée), celle du serveur CPU à 5,4 / 3,1 Go.
- **Effondrement sur GPU.** Le traitement du prompt chute d'un facteur 20 entre 572 et 15 061 tokens. Un calcul d'ordre de grandeur (poids et attention, environ 2,5·10¹⁴ opérations à 15 000 tokens) laisserait attendre quelques dizaines de secondes sur ce GPU, contre 374 s mesurées. L'attention est l'hypothèse la plus plausible : noyaux Vulkan sur RDNA2 sans unités matricielles coopératives. Cette hypothèse est **non démontrée**.
- **Sans Flash Attention**, le prompt va environ 1,7 à 1,9 fois plus vite au-delà de 4 000 tokens, mais la génération est 2 à 3 fois plus lente. Au total, c'est un gain à partir d'environ 2 000 tokens pour des réponses courtes, et une perte en document court.
- **Le GPU reste toujours plus rapide que le CPU** à longueur égale : 3,5 à 4 fois sur le prompt et 7 à 12 fois sur la génération.
- C18 relevait 300 à 450 s pour ses documents longs sur CPU, ce qui est cohérent avec la colonne CPU.

## 5. Résidence du modèle et traitements successifs

### 5.1 Coût initial et coûts récurrents (Qwen3-4B Q4)

| Mode | Coût initial | Durée par document (récurrente) | Premier token | Génération |
|---|---|---|---|---|
| GPU, processus par document (96) | inclus : ~1,6 s de chargement + démarrage | 8,35 s | 2,0 s (dérivé) | 77,0 tok/s |
| GPU, serveur résident, cache prompt (96) | 2,4 s (démarrage → `/health`) | **5,83 s** | **0,40 s** (direct) | 73,7 tok/s |
| GPU, serveur résident, sans cache prompt (S24) | même serveur | 6,06 s | 0,47 s | 72,9 tok/s |
| GPU, serveur, même document répété (S4) | — | 6,00 s | **0,06 s** | 72,9 tok/s |
| GPU, serveur, `--cache-ram 0`, prompt aligné (S24) | 2,4 s | 5,76 s | 0,35 s | 74,6 tok/s |
| CPU, processus par document (S8) | inclus : ~2,0 s | 51,7 s | 7,7 s (dérivé) | 10,0 tok/s |
| CPU, serveur résident, cache / sans cache (S8) | 3,2 s | 49,8 / 45,9 s | 5,2 / 6,0 s | 9,4 / 10,6 tok/s |
| CPU, serveur, même document répété (S4) | — | 45,1 s | 0,13 s | 9,8 tok/s |
| CPU, serveur, `--cache-ram 0`, prompt aligné (S8) | — | 47,5 s | 4,9 s | 10,0 tok/s |

### 5.2 Origine des gains

- **Résidence du modèle** (rechargement supprimé) : environ −2,5 s par document sur GPU (8,35 → 5,8 s, −30 %) et −2 à −5 s sur CPU (−4 à −10 %, dans le bruit de la charge de fond). Le premier token passe de 2,0 à 0,4 s sur GPU.
- **Réutilisation du contexte entre documents différents** : seul le préfixe commun est réutilisé (68 tokens, en-tête du gabarit), pour un gain d'environ 0,2 s, négligeable.
- **Réutilisation complète du contexte** (même document) : le prompt disparaît (premier token en 0,06 s sur GPU, 0,13 s sur CPU), mais **la génération domine**. La durée totale ne baisse que de 1 % sur GPU et reste dans le bruit sur CPU.
- **Conclusion.** Sur documents courts, le gain de la résidence vient du **chargement évité**, pas de la réutilisation du contexte. Sur documents longs, la réutilisation du contexte deviendrait significative (premier token de 30 à 374 s sans elle, §4.4). Ce cas n'a pas été mesuré.

### 5.3 Effet sur les sorties

| Série résidente | Comparée à | Résultat |
|---|---|---|
| GPU, prompt aligné, `--cache-ram 0` (S24) | GPU par processus (mêmes documents) | **24 sur 24 identiques** |
| CPU, prompt aligné, `--cache-ram 0` (S8) | CPU par processus et historique C16 | **8 sur 8 identiques** |
| GPU, prompt brut, avec saut de ligne final (96) | Historique | Total brut 82/96, résolu 95/96 : mêmes valeurs que la série par processus ; formulations différentes |

La résidence elle-même **n'introduit aucune divergence**. Les différences des séries initiales viennent d'un token d'entrée supplémentaire. Toute intégration future devra reproduire exactement le formatage du prompt de référence.

### 5.4 Ressources mobilisées entre les traitements

- **Au repos**, le serveur GPU occupe environ 2,5 Go de *working set*, 3,0 Go de mémoire privée et 2,84 Go de VRAM. Le serveur CPU occupe 4,4 Go de *working set* et 2,2 Go de mémoire privée.
- **Cache de prompts en RAM** (`--cache-ram`, 8 192 Mio par défaut dans b13083) : il conserve l'état de chaque prompt traité. Sur la série de 96 documents GPU, la mémoire privée croît linéairement d'environ 100 Mio par document, de 3,0 à **11,4 Go** (plafond atteint vers le 80ᵉ document). Avec `--cache-ram 0`, elle reste **stable à 3,05 Go**, sans perte de temps pour des documents distincts.
- **En pratique**, un modèle résident sur ce poste de 16 Go impose de borner ce cache. Le maintien permanent mobilise environ 3 Go de RAM et environ 2,8 Go de VRAM. Ces constats ne présument aucune intégration future dans Inventory.

## 6. Modèles et quantifications existants

### 6.1 GPU (`-ngl 99`, S24, processus par document)

| Modèle (GGUF) | Disque | RAM pic WS / privée | VRAM pic | Chargement | Prompt | Génération | Durée/doc | Total brut (juste / silencieux / abstention) | Marchand juste | Rappel montants lignes | Non notables |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Qwen2.5-0.5B Q4_K_M | 469 Mio | 514 / 928 | 745 Mio | 0,47 s | 4 958 | 300 | 2,7 s | 6 / 5 / 13 | 10 | 0,66 | 7 |
| Qwen2.5-0.5B Q8_0 | 644 Mio | 640 / 1 055 | 789 Mio | 0,55 s | 5 293 | 287 | 2,4 s | 8 / 4 / 12 | 1 | 0,32 | 8 |
| Llama-3.2-1B Q4_K_M | 770 Mio | 934 / 1 331 | 1 062 Mio | 0,74 s | 3 078 | 209 | 3,5 s | 1 / 1 / 22 | 6 | 0,33 | 18 |
| Qwen2.5-1.5B Q4_K_M | 1 066 Mio | 1 085 / 1 558 | 1 264 Mio | 0,83 s | 1 999 | 177 | 3,8 s | 17 / 5 / 2 | 9 | 0,96 | 0 |
| Qwen2.5-3B Q4_K_M | 2 007 Mio | 1 990 / 2 509 | 2 306 Mio | 1,34 s | 1 117 | 99 | 5,9 s | 20 / 4 / 0 | 23 | 0,92 | 0 |
| Phi-3.5-mini Q4_K_M | 2 282 Mio | 2 334 / 3 281 | 3 173 Mio | 1,63 s | 944 | 81 | 8,9 s | 20 / 4 / 0 | 24 | 0,68 | 0 |
| **Qwen3-4B-2507 Q4_K_M** (référence) | 2 382 Mio | 2 535 / 3 277 | 3 076 Mio | 1,59 s | 798 | 77 | 8,4 s | **19 / 5 / 0** | **24** | **0,93** | 0 |

### 6.2 CPU (`-t 6`, S8, processus par document)

| Modèle | Durée/doc | Prompt | Génération | RAM pic WS / privée | Total brut (j/s/a) |
|---|---|---|---|---|---|
| Qwen2.5-0.5B Q4_K_M | 9,6 s | 261 | 54,8 | 534 / 486 | 3 / 2 / 3 |
| Qwen2.5-0.5B Q8_0 | 10,2 s | 298 | 45,1 | 630 / 455 | 3 / 0 / 5 |
| Llama-3.2-1B Q4_K_M | 13,8 s | 218 | 30,3 | 1 417 / 909 | 0 / 1 / 7 |
| Qwen2.5-1.5B Q4_K_M | 17,4 s | 159 | 25,8 | 1 716 / 1 105 | 4 / 3 / 1 |
| Qwen2.5-3B Q4_K_M | 32,5 s | 76 | 13,5 | 3 313 / 1 815 | 5 / 3 / 0 |
| Phi-3.5-mini Q4_K_M | 63,0 s | 56 | 9,5 | 4 324 / 2 165 | 5 / 3 / 0 |
| Qwen3-4B Q4_K_M | 51,7 s | 59 | 10,0 | 4 484 / 2 450 | 5 / 3 / 0 |

### 6.3 Lecture

- **Mesure retenue.** Pour les autres modèles, le total **après résolution** (23 ou 24 sur 24) ne mesure pas le modèle : le résolveur C16 reconstruit le total à partir du texte lorsque le modèle s'abstient. Seule la mesure **brute** est retenue.
- **Effet isolé de la quantification** (Qwen2.5-0.5B Q4 contre Q8), seule paire disponible :
  - Q8 occupe +37 % sur disque et environ +15 % en mémoire ;
  - sa génération est un peu plus lente (−4 % sur GPU, −18 % sur CPU) ;
  - sur le total brut, il ne fait pas mieux de façon significative (8 contre 6 justes sur 24) ;
  - sur le marchand et les lignes, il fait **pire** (1 contre 10 ; 0,32 contre 0,66).

  Aucun effet monotone de la quantification n'est observable à cette taille. Les deux variantes sont inaptes.
- **Seuil de taille.** En dessous de 1,5 milliard de paramètres, les sorties sont majoritairement des abstentions ou du JSON non notable. C'est cohérent avec C11 et C12.
- **Modèles 3 à 4 milliards** (Qwen2.5-3B, Phi-3.5, Qwen3-4B) :
  - totaux bruts voisins sur S24 (19 à 20 justes) ;
  - Qwen3-4B garde le meilleur profil d'ensemble (marchand, lignes) et reste la **seule configuration dotée d'une référence gelée** (C16) ;
  - n = 24 ne permet pas de les départager statistiquement ;
  - les prompts étant au format ChatML enveloppé dans le gabarit propre à chaque modèle, la comparaison favorise structurellement les modèles Qwen ;
  - Qwen2.5-3B est sous licence non commerciale (C12-R).
- **Comparaison historique limitée.** Les références de C11 et C12 pour ces modèles portent sur d'autres moteurs (transformers fp32, Android). La comparaison historique n'est donc qu'indicative.
- **Sur GPU**, tous les modèles tiennent largement dans 8 Go de VRAM. Le plus lourd, Phi-3.5, occupe 3,2 Go.

## 7. Synthèse des ressources (Qwen3-4B Q4, documents courts)

| Configuration | RAM pic *working set* | RAM privée | VRAM | Cœurs CPU | Utilisation GPU |
|---|---|---|---|---|---|
| CPU historique, processus | 4,48 Go | 2,45 Go | — | 5,6 | — |
| Vulkan `-ngl 0` | 2,82 Go | 1,16 Go | 0,67 Go | 5,7 | prompt seulement |
| Vulkan `-ngl 99`, processus | 2,54 Go | 3,28 Go | 3,08 Go | 0,7 | compute 0 environ 95 % en génération |
| Serveur GPU, `--cache-ram 0` | 2,54 Go | 3,05 Go (stable) | 2,84 Go | 0,6 | idem |
| Serveur GPU, cache RAM par défaut | jusqu'à 6,0 Go | jusqu'à **11,4 Go** | 2,84 Go | 0,6 | idem |
| Serveur GPU, ctx 16 384 | 2,68 Go | 5,22 Go | 4,99 Go | — | — |

La température, la puissance et l'énergie sont **indisponibles**, avec les droits et les outils autorisés (§1.5).

## 8. Exactitude et divergences

| Série | n | Total brut (juste / silencieux) | Total résolu (juste / silencieux) | Historique brut / résolu | Divergences (identique / formulation / secondaire / notée) |
|---|---|---|---|---|---|
| CPU `-t 6`, processus | 24 | 19 / 5 | 24 / 0 | 19 / 24 | **24** / 0 / 0 / 0 |
| CPU, répétitions | 12 | 12 / 0 | 12 / 0 | 12 / 12 | **12** / 0 / 0 / 0 |
| CPU, serveur aligné | 8 | 5 / 3 | 8 / 0 | 5 / 8 | **8** / 0 / 0 / 0 |
| **GPU `-ngl 99`, processus** | **96** | **82 / 14** | **95 / 1** | **83 / 95** | 15 / 64 / 16 / **1** |
| GPU, serveur (prompt brut) | 96 | 82 / 14 | 95 / 1 | 83 / 95 | 10 / 70 / 15 / 1 |
| GPU `-ngl` 0, 9, 18, 27 | 8 chacun | 5 / 3 | 8 / 0 | 5 / 8 | 2 à 4 identiques, 0 notée |
| GPU FA on / off | 8 chacun | 5 / 3 | 8 / 0 | 5 / 8 | 3 / 3 / 2 / 0 |

- **Marchand, date, référence :** 96 sur 96 justes sur GPU, comme historiquement.
- **Rappel des montants de lignes :** 0,955 sur GPU contre 0,959 historiquement (96 documents) ; 0,975 contre 0,871 sur S8.
- **Divergence notée (t0413).** Le document porte « Reste à payer 1 782,81 $ ». La sortie GPU donne `782.81` (chiffre des milliers perdu devant l'espace de séparation) ; la sortie CPU historique donne `1782.81`. C'est une **erreur silencieuse brute introduite par l'exécution GPU**. Le résolveur C16 la corrige, d'où un total résolu juste.
- **Résiduel après résolution :** t0398, identique à l'historique (cas connu, traité par le résolveur C18, V5-REF-01).
- **Déterminisme.**
  - Pour une configuration donnée, les sorties sont **identiques d'une répétition à l'autre** : 3 sur 3, sur CPU comme sur GPU.
  - Elles **changent avec la configuration** : sur S8, 1 à 5 sorties distinctes par document selon les 5 valeurs de `-ngl`, sans divergence notée.
  - Chaque configuration d'exécution constitue donc une référence de sortie distincte. Une référence gelée sur CPU ne vaut pas, à l'octet près, pour le GPU.
- **Erreurs silencieuses.** Après résolution, 1 sur 96 sur GPU comme historiquement (borne supérieure unilatérale à 95 % : 4,5 %). En brut, une erreur de plus et une de moins par rapport à l'historique : 14 contre 13 silencieuses, 82 contre 83 justes.
- **Références d'évaluation :** aucune n'a été modifiée.

## 9. Tableau comparatif de performance (Qwen3-4B Q4, document court, moyenne par document)

| Configuration | Durée | Prompt | Génération | Premier token | RAM WS | VRAM | Exactitude résolue |
|---|---|---|---|---|---|---|---|
| Android, CPU `-t 4` (C17, C18) | 226–233 s | 7,3–8,2 | 1,9–2,1 | — | — | — | sous-ensembles C17/C18 |
| Historique PC, CPU `-t 6` (C16, 96) | 42,1 s | 63,5 | 11,9 | — | — | — | 95/96 |
| REF-03, CPU `-t 6`, processus (24) | 51,2 s | 58,5 | 9,8 | 7,7 s | 4,48 Go | — | 24/24 (identique) |
| REF-03, CPU `-t 4`, processus (4) | 54,3 s | 44,6 | 10,0 | 10,1 s | 4,48 Go | — | identique |
| REF-03, CPU, serveur résident (8) | 45,9–49,8 s | 56–58 | 9,4–10,6 | 5,2–6,0 s | 4,4–5,2 Go | — | identique |
| REF-03, Vulkan `-ngl 27` (8) | 22,0 s | 662 | 22,0 | 2,2 s | 2,61 Go | 2,40 Go | 8/8 |
| **REF-03, Vulkan `-ngl 99`, processus (96)** | **8,35 s** | **786** | **77,0** | 2,0 s | 2,54 Go | 3,08 Go | **95/96** |
| **REF-03, serveur GPU, `--cache-ram 0` (24)** | **5,76 s** | 760–800 | 74,6 | **0,35 s** | 2,54 Go | 2,84 Go | 24/24 |

## 10. Gains par rapport aux références historiques

| Comparaison | Gain |
|---|---|
| GPU par processus contre CPU historique (même charge, 96 documents) | **×5,0** par document ; génération ×6,5 ; prompt ×12,4 |
| GPU résident contre CPU historique | **×7,2** par document |
| GPU contre CPU actuel (S24, conditions identiques) | ×6,1 par document ; génération ×7,9 |
| Résidence contre processus (GPU) | −30 % de durée ; premier token ÷5 |
| Meilleur réglage CPU (threads) contre réglage historique | ≈ 0 à 1 % (non significatif) |
| GPU résident contre Android (Qwen3-4B Q4, même build, documents courts, à froid) | environ ×40 (5,8 contre 226–233 s). Comparaison partielle : Android `-t 4`, `-n` 500 ou 600, documents C17/C18 différents de C16 |
| Serveur chaud C18 (CPU, 1 document, 200 tokens : 44,5 puis 34,2 s) | Non directement comparable (autre document, autre `n_predict`). Ordre de grandeur cohérent avec le serveur CPU REF-03 |

## 11. Configurations recommandées pour la poursuite des recherches

Ce sont des recommandations d'ingénierie expérimentale, **non des décisions produit**.

1. **Référence GPU de recherche :**
   - llama.cpp b13083 Vulkan, `-ngl 99`, `-c 2048`, `-t 6`, Flash Attention par défaut ;
   - Qwen3-4B Q4_K_M ;
   - prompts gelés C16 ;
   - pour les séries : `llama-server` résident avec `--cache-ram 0` (ou une valeur bornée) et un prompt formaté **exactement** comme la référence.
2. **Une référence de sortie par configuration.** Toute comparaison d'exactitude doit fixer le build, le backend et `-ngl`. Les sorties GPU forment une nouvelle référence, distincte de C16-CPU.
3. **Documents longs** (plus de 2 000 tokens de prompt) :
   - évaluer `-fa off` ou la segmentation (C18) ;
   - la réutilisation du contexte entre questions sur un même document devient alors pertinente (à mesurer).
4. **Repli CPU :** `-t 4` à `-t 6` pour la génération. Séparer les threads de prompt et de génération est à évaluer.
5. **Modèles :** conserver Qwen3-4B Q4 comme référence. Phi-3.5 et Qwen2.5-3B restent des comparateurs secondaires. Les modèles de moins de 1,5 milliard de paramètres sont écartés pour l'interprétation multi-champs.

## 12. Échecs, limites et réserves

- **Smart App Control :**
  - bloque `llama-cli`, `llama-bench`, `llama-batched-bench` et **toute la build HIP** ;
  - `llama-server` et `llama-completion` sont autorisés aujourd'hui, sur une décision de réputation qui peut changer, comme elle l'a fait pour `llama-cli` ;
  - c'est un **risque opérationnel** pour la reproductibilité future.
- **HIP/ROCm non qualifié :** blocage système, et cible gfx1032 non vérifiée.
- **Performance CPU** inférieure de 15 à 20 % à l'historique ; causes non établies.
- **Exactitude en contexte long non évaluée :** charge W2 synthétique, performance seule. Documents réels ATI et FCC non utilisés.
- **Effectifs limités :** 96 documents seulement sur la configuration GPU principale ; 24, 8 ou 4 ailleurs ; autres modèles sur 24 et 8 documents. Pas de conclusion statistique fine entre configurations proches.
- **Mesures indirectes ou absentes :**
  - le premier token des exécutions par processus est dérivé du moteur, non mesuré directement ;
  - les compteurs d'utilisation GPU sont additionnés par instance (valeurs indicatives, parfois supérieures à 100 %) ;
  - le pic de VRAM est échantillonné à environ 1 Hz.
- **Non mesuré :**
  - chargement à froid depuis le disque (cache système chaud) ;
  - température, puissance, énergie ;
  - plusieurs requêtes simultanées (slots parallèles) ;
  - décodage spéculatif ;
  - quantification du cache KV ;
  - séparation des threads de prompt et de génération ;
  - autres quantifications de Qwen3-4B (non disponibles dans le patrimoine, aucune acquisition engagée).
- **Charge de fond non maîtrisée :** poste en usage réel.
- **Aucun échec d'exécution :** 0 code de sortie non nul sur l'ensemble des exécutions mesurées, et aucune instabilité. La seule interruption est une exception de notation (§13).

## 13. Preuves primaires et reproductibilité

**Emplacement (worktree `Inventory-v5-01`) :** `experiments/v5_01_lab/assets/corpus/real_public/results_ref03/` (905 fichiers, 11 Mo).

| Élément | Contenu |
|---|---|
| `REF03_<PHASE>.json` | Une phase par fichier (`ENV`, `HIST`, `SMOKE`, `CPU_REF`, `CPU_THREADS`, `VK_FULL`, `VK_NGL`, `REPS`, `VK_FA`, `SERVER_GPU`, `SERVER_CPU`, `SERVER_GPU_CRAM0`, `SERVER_CPU_STRIP`, `FORMAT_CHECK`, `CTX_GPU`, `CTX_GPU_FAOFF`, `CTX_CPU`, `MODELS_GPU`, `MODELS_CPU`). Chaque ligne contient la commande exacte, les mesures, le score et la classe de divergence |
| `_runs/<série>/` | Sorties et journaux bruts du moteur par document ; journaux des serveurs ; `verbose_buffers/` (répartition RAM/VRAM) |
| `gpu_samples.jsonl` | 7 428 échantillons des compteurs GPU par processus |
| `REF03_LOG.txt`, `campaign_stdout*.txt` | Déroulé horodaté |

**Outillage :**
- `tooling/ref03_hw_bench.py` (banc, phases nommées) ;
- `tooling/ref03_gpu_sampler.ps1` (échantillonneur) ;
- moteurs `assets/models_c12/win_bin_ref03_vulkan/` et `win_bin_ref03_rocm/` avec `PROVENANCE.txt`.

**Reproduction :** `python tooling/ref03_hw_bench.py <phase> [...]`, depuis le laboratoire, avec les deux builds présentes et Smart App Control dans un état équivalent.

**Incident de campagne :** la notation historique (`category_metrics`) a levé une exception sur une sortie mal formée de Qwen2.5-0.5B. Le banc capture désormais cette exception (`unscorable`) sans modifier la fonction historique, et les deux phases « modèles » ont été relancées intégralement.

## 14. État final des environnements et fichiers

- **Laboratoire** (`experiment/v5-01` @ `45df5b3`, inchangé, **aucun commit**). Fichiers nouveaux, non suivis :
  - `tooling/ref03_hw_bench.py`, `tooling/ref03_gpu_sampler.ps1` ;
  - `results_ref03/` (synthétique, aucun contenu restreint ; versionnable de nature T1, mais non versionné faute d'autorisation) ;
  - `models_c12/win_bin_ref03_vulkan/` (143 Mo) et `win_bin_ref03_rocm/` (1,7 Go, inutilisable en l'état), exclus par la règle `models_c12/` existante.
- **Laboratoire, existant :** historique, corpus, références, prompts gelés et moteurs conservés **non modifiés** (lecture seule). La modification préexistante de `docs/Inventory-V5-Blueprint.md` du worktree n'est pas de mon fait et reste intacte.
- **Dépôt principal** (`main` @ `84b23b7`, aucun commit) :
  - ce rapport, créé ;
  - `docs/rapport-v5/README.md` : un lien vers V5-REF-03 ajouté ;
  - aucun fichier Inventory 4.1 touché, les travaux parallèles se poursuivant dans la copie de travail.
- **Système :** aucune modification de pilote, de politique (Smart App Control intact) ni de paramètre. Aucun processus llama ni échantillonneur résiduel.
- **Clé USB** `G:\Inventory-V5-sauvegarde-20261219\` : non modifiée (8 éléments).
- **Actualisations documentaires nécessaires, non faites** (pas de commit autorisé) :
  - `docs/INDEX.md` et `INDEX-ARCHIVES.md` (ligne `rapport-v5/`) ;
  - manifestes de conservation du laboratoire (`_conservation/`, `EXTERNAL_RESOURCES.md`), pour les nouveaux moteurs et `results_ref03/` ;
  - inclusion éventuelle dans une future sauvegarde.

## 15. Niveaux de preuve

| Affirmation | Niveau |
|---|---|
| Configuration matérielle et logicielle | Comportement observé (WMI, registre, vulkaninfo, journaux moteur) |
| Blocages Smart App Control | Comportement observé (journal Code Integrity, codes de sortie) |
| Accélération GPU effective | Comportement observé (couches déchargées, VRAM, utilisation du moteur compute, débits) |
| Performances (tous tableaux) | Qualification technique sur le poste Windows de référence, dans les conditions du §2.5 |
| Exactitude et divergences | Test exécuté, avec la chaîne de notation historique sur les références gelées |
| Équivalence `llama-completion` / `llama-cli` | Comportement observé : sorties identiques sur 24 documents, 12 répétitions et 8 requêtes résidentes |
| Causes de l'écart CPU et de l'effondrement en contexte long | **Hypothèses**, non démontrées |
| Pertinence pour Inventory | Non établie (aucune intégration ni qualification fonctionnelle) |
| Réception par le propriétaire | **Non effectuée** |

## 16. Verdicts

| Objet | Verdict |
|---|---|
| **Qualification matérielle Windows** | **Établie avec réserves.** Capacités réelles mesurées (CPU, RAM, GPU Vulkan, VRAM). HIP non qualifiable (Smart App Control). Température et énergie indisponibles |
| **Reproductibilité de la ligne de base CPU** | **Sorties : reproduites à l'identique** (44 exécutions sur 44). **Performances : partiellement reproduites** (−15 à −20 %, conditions différentes, cause non établie) |
| **Faisabilité de l'accélération GPU** | **Démontrée** en Vulkan (déchargement maximal, partiel et hybride), avec preuves mesurables d'utilisation. HIP/ROCm **bloqué** |
| **Gains de performance démontrés** | **Démontrés** sur documents courts : ×5,0 par processus, ×7,2 en résidence, génération ×6,5, premier token résident 0,35–0,40 s. **Limités** en contexte long (prompt dégradé, gain partiel avec `-fa off`). Gain CPU par réglage : négligeable |
| **Consommation des ressources** | **Maîtrisée en configuration GPU** : 2,5 Go de RAM, 2,8–3,1 Go de VRAM sur 8, 0,7 cœur CPU. La build CPU mobilise 4,5 Go de RAM. **Réserve :** le serveur résident doit borner `--cache-ram` (11,4 Go sinon) |
| **Stabilité des configurations** | **Stable.** Aucun échec ni dérive sur 96 documents successifs. Écart-type de génération 0,4 tok/s sur GPU et 0,5 sur CPU. Sorties déterministes par configuration |
| **Préservation de la qualité des résultats** | **Préservée au niveau du résultat résolu** (95/96, même résiduel). **Réserve :** 1 erreur silencieuse brute nouvelle sur GPU (t0413), rattrapée par le résolveur. Les sorties dépendent de la configuration d'exécution, ce qui impose une référence gelée par configuration |
| **Pertinence de Windows pour la poursuite des recherches V5** | **Pertinent comme environnement de recherche performant** : les expérimentations documentaires courtes deviennent environ 5 à 7 fois moins coûteuses en temps. **Cela ne qualifie pas V5 fonctionnellement** : la fiabilité sur documents réels représentatifs reste non démontrée (V5-REF-01), et le risque Smart App Control doit être arbitré par le propriétaire |

Je n'ai engagé ni la qualification documentaire indépendante, ni la conception multiplateforme, ni l'intégration au produit. **Arrêt après livraison.**
