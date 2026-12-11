# V5-01-C8 — Expérimentation de l'attribution des rôles informationnels

**Date :** 8 décembre 2026  
**Nature :** recherche expérimentale — **C4 figé**, **pas de consolidation marginale C4**, **pas de nouveau corpus de qualification indépendante**, **pas d’Android**, **pas de V5-02/V5-03**, **pas de commit/push**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict

### **La conservation des montants relève le plafond ; l’attribution de rôles expérimentée ne le convertit pas encore en exactitude fiable.**

| Résultat clé | Mesure | Portée |
|---|---|---|
| Montants conservés contenant le gold | **94,1 %** (n=391) | = plafond extract C7 |
| Sélection **oracle** du gold parmi tous les montants (HOLD) | **93,2 %** exactitude · **0 %** silencieux · 6,8 % abstention | **Dépasse** le plafond candidats C7 (67,8 %) et **entre** dans la zone ≥90 % *sous oracle* |
| Baseline C4 (HOLD) | **57,3 %** / silencieux **38,5 %** | Référence |
| Meilleure approche de rôles exécutée (HOLD) | logistic BOW **20,5 %** ; MiniLM **16,2 %** ; déterministe **15,4 %** | **Inférieures** à C4 |
| Hybride det+MiniLM (HOLD) | exactitude 15,4 % · silencieux **5,1 %** · abstention **77,8 %** | Réduit les silencieux par abstention excessive — schéma déjà vu en C6 |

**Conclusion :** le goulot C7 « génération de candidats » est **structurellement contournable** par conservation exhaustive des montants. En revanche, **aucune** des technologies d’attribution de rôles réellement exécutées ici n’atteint simultanément les objectifs 90 % / 1 %, ni même le niveau de C4 en exactitude. MiniLM local (Apache-2.0) **n’apporte pas** de gain démontré sur les mécanismes déterministes / C4 dans ce protocole.

Ce n’est **pas** une sélection technologique produit. C’est une cartographie expérimentale.

---

## 1. Mission et références

Poursuivre V5-01 en expérimentant l’**attribution de rôles** (total, taxe, sous-total, etc.) plutôt que la seule recherche d’un « montant total ».

Références : Blueprint V5 ; V5-00-C1/C2 ; V5-02 (sélection proposée) ; acquis C1–C7.  
Périmètre actif : PDF texte, extraction textuelle/spatiale, local. OCR/vision **exclus**. Totaux = indicateur.

---

## 2. Clarification ciblée des écarts C7

Artefact : `results_c8/C8_C7_GAP_CLARIFICATION.json`.

### 2.1 Écart 89 hypothèses C4 vs 231 correctes

| Fait | Valeur |
|---|---:|
| Correct strict C5/C7 | 231 |
| Gold trouvé dans la chaîne parsée `total_hypotheses:` | 89 |
| Corrects **sans** cette chaîne | **171** |
| Parmi eux, `stats.totalHypotheses ≥ 1` | **171** |

**Cause :** instrumentation C7 — parse uniquement le texte `relations` contenant `total_hypotheses:`, souvent **non sérialisé** alors que le moteur a bien un total (et un compteur `stats`).  
**Ce n’est pas** un plafond réel du moteur à 23 %. Le plafond candidats diagnostiques (~68 %) et le plafond extract (~94 %) restent les bornes utiles.

### 2.2 Écart 229 succès (étapes) vs 231 correctes

Deux documents (**u234**, **u688**, même montant 2092,55) sont `correct_strict` mais étiquetés stade **B** car absents du **pool candidats diagnostiques** C7, alors que C4 les a trouvés par un autre chemin.

**Cause :** écart de **définition** diagnostic vs chemin moteur — pas une anomalie métier nouvelle.

---

## 3. Qualification commerciale préalable

Artefact : `results_c8/C8_COMMERCIAL_QUALIFICATION.json`.  
Avertissement : synthèse de textes publics — **pas un avis juridique**.

### Retenues pour expérimentation (droits déclarés compatibles)

| Techno | Licence déclarée | Exécutée C8 |
|---|---|---|
| `sentence-transformers/all-MiniLM-L6-v2` | **Apache-2.0** (carte HF) | **Oui** |
| Logistic BOW (code Inventory) | Propriété Inventory | **Oui** |
| Heuristiques de rôles (code Inventory) | Propriété Inventory | **Oui** |
| `onnxruntime` 1.23.2 | **MIT** | Infra lab (non requis au runtime C8) |
| `microsoft/layoutlm-base-uncased` | **MIT** (carte HF) | Non (fine-tuning requis) |
| `SCUT-DLVCLab/lilt-roberta-en-base` | **MIT** (carte HF) | Non (fine-tuning requis) |

### Exclues **avant** expérimentation

| Techno | Motif |
|---|---|
| LayoutLMv2/v3 (poids) | **CC BY-NC-SA 4.0** — commercial interdit |
| Donut | MIT OK, mais **entrée image / vision** — hors périmètre actif V5 |
| LLM cloud / API | Cloud obligatoire — autonomie/confidentialité |
| ML Kit / MediaPipe Tasks / LiteRT 2.x Play | Exclusions C1/C2 déjà validées |

Disponibilité publique ≠ autorisation commerciale. LayoutLMv3 l’illustre.

---

## 4. Protocole

| Élément | Contenu |
|---|---|
| Corpus | C5 `expect_total` n=391 |
| Split | C6 gelé — DEV 274 / HOLD 117 (seed 20261208) |
| Lecture HOLD | Comparaison **interne** — **pas** qualification indépendante des objectifs V5-01 |
| Moteur C4 | Figé ; baseline = `predictions_c5/` |
| Script | `tooling/c8_role_experiments.py` |
| Sorties | `assets/corpus/real_public/results_c8/` |

Oracles multi-rôles humains : **absents**. L’exactitude du total reste l’indicateur principal ; le « rôle du montant gold » est un **proxy déterministe**, fragile (bruit d’oracle C5/C7 connu).

---

## 5. Approches réellement expérimentées

### A — Conservation initiale des montants

Extraire **tous** les montants exploitables + contexte de ligne / position relative, sans filtrer par rôle supposé.

### B/C — Rôles déterministes + contexte

Patterns linguistiques **génériques** FR/EN (total, sous-total, taxe, remise, livraison, acompte) + position verticale + cohérence arithmétique `sous-total + taxes ≈ total`.  
**Aucune** règle par commerçant.

### D — Modèle textuel local

MiniLM-L6-v2 : similarité cosinus entre le contexte de chaque montant et des **prototypes** de rôles (zero-shot, sans fine-tuning).

### D — Classifieur Inventory

Régression logistique bag-of-words entraînée sur DEV (label positif = montant ≈ gold total).

### D/E — Hybride + incertitude

Shortlist déterministe → re-rang MiniLM → abstention si désaccord / marge insuffisante.

### Plafond oracle

Si le gold est parmi les montants conservés, le sélectionner parfaitement (mesure de potentiel, pas un produit).

---

## 6. Résultats comparatifs

### 6.1 Conservation (n=391)

| Indicateur | Valeur |
|---|---:|
| Gold ∈ tous les montants | **94,1 %** |
| Moyenne montants / document | 20,2 |
| Plafond candidats C7 (rappel) | 67,8 % |
| Amazon — couverture | 100 % |
| Restaurants — couverture | 84,9 % |

**Réponse à la question de plafond :** oui — conserver tous les montants **dépasse** le plafond de génération C7 (67,8 %) et **retrouve** le plafond d’extraction (94,1 %).

### 6.2 HOLD (n=117) — comparaison principale

| Approche | Exactitude stricte | Silencieux | Abstention | s/doc (lab) |
|---|---:|---:|---:|---:|
| **conserve_oracle_total** | **93,2 %** | **0 %** | 6,8 % | 0,003 |
| baseline_c4 | 57,3 % | 38,5 % | 4,3 % | 0,004 |
| logistic_bow_dev | 20,5 % | 38,5 % | 0 % | 0,004 |
| minilm_prototypes | 16,2 % | 40,2 % | 7,7 % | 0,14 |
| deterministic_roles | 15,4 % | 17,1 % | 35,0 % | 0,006 |
| hybrid_det_minilm | 15,4 % | **5,1 %** | **77,8 %** | 0,062 |

DEV : mêmes ordres de grandeur (oracle 94,5 % ; C4 59,9 % ; autres ≪ C4).

### 6.3 Proxy d’attribution de rôles (déterministe, n=368 avec gold présent)

| Proxy | Taux |
|---|---:|
| Occurrence gold étiquetée `document_total` | 59,8 % |
| Meilleur score `document_total` = gold | **68,8 %** |
| Gold vu comme `tax` (proxy) | 73 cas |
| Gold vu comme `shipping` | 38 cas |

Le score déterministe « meilleur total » (~69 %) **recolle** au plafond candidats C7 : sans conservation+oracle, on reste dans la même famille de performance. Histogramme : une part non négligeable du gold est **mal typée** (taxe/livraison) — mélange erreurs d’attribution et **bruit d’oracle** (ex. totaux partiels Amazon).

### 6.4 Exemples

**Oracle / conservation réussie (potentiel) :** tout document où le gold apparaît parmi ~20 montants — sélection humaine ou oracle triviale.

**Déterministe incorrect (HOLD u255) :** gold oracle **33,00** ; système choisit `Total payable £197.99` (score document_total élevé). Le gold est typé `subtotal` par le proxy. Illustre soit une **facture multi-totaux**, soit un **oracle ambigu** — ne pas attribuer automatiquement l’échec au seul moteur.

**Hybride :** baisse nette des silencieux (5 %) au prix d’une abstention dominante (~78 %) — **pas** une solution aux seuils 90 %/1 %.

---

## 7. Gains et pertes vs références

| Référence | Gain C8 | Perte / limite |
|---|---|---|
| C7 plafond candidats 67,8 % | Conservation → **94 %** rappel montants ; oracle HOLD **93 %** | L’oracle n’est pas un produit |
| C4 57–59 % | Aucune approche rôles exécutée ne le dépasse | MiniLM/det/logistic **régressent** l’exactitude |
| C6 abstention | Hybride confirme : silencieux ↓ ⇒ exactitude ↓ | Toujours hors (90 %, 1 %) |
| Instrumentation C7 | Écarts 89/231 et 229/231 **expliqués** | — |

---

## 8. Implications pour les autres informations V5

| Information | Lecture C8 |
|---|---|
| Totaux / taxes / sous-totaux | Même cœur : conserver les valeurs puis attribuer des rôles — **non résolu** aux seuils |
| Lignes / prix unitaires | Conservation utile ; rôles `line_price` seulement ébauchés |
| Date / n° facture | Hors mesure C8 ; patterns plus contraints — **non évalué** |
| Commerçant | **Non évalué** |
| Confirmation humaine | Reste le filet de sécurité produit tant que l’attribution de rôles n’est pas fiable |

Ne pas extrapoler les pourcentages totaux aux autres champs.

---

## 9. Potentiel commercial et pérennité

| Approche | Juridique lab | Technique démontrée | Local | Sobriété | Android (estim.) | Pérennité / maîtrise | Verdict C8 |
|---|---|---|---|---|---|---|---|
| Conservation + rôles déterministes | OK (code propre) | Plafond oui ; rôles non | Oui | Élevée | Favorable | Haute maîtrise | **Acquis de représentation** à conserver |
| MiniLM prototypes | Apache-2.0 OK | Pas de gain vs C4 | Oui | Moyenne (~90 Mo + torch) | Possible via ONNX — **non mesuré** | Dépendance poids tiers | Piste ouverte, **non prouvée** |
| Logistic BOW Inventory | OK | Faible | Oui | Très élevée | Favorable | Haute | Base d’apprentissage propre, données insuffisantes |
| LayoutLM / LiLT MIT | OK déclaratif | Non exécuté | Oui | Lourde si fine-tune | Incertaine | Fine-tuning + jeux de rôles requis | Hypothèse, pas preuve |
| LayoutLMv3 NC / Donut vision / cloud | Exclus | — | — | — | — | — | Écartés |

Un moteur d’interprétation **propre** Inventory peut s’appuyer progressivement sur : représentation conservatrice des montants + attribution de rôles (déterministe puis apprise) + composants tiers **seulement** s’ils restent commercialement clairs. C8 **ne démontre pas** qu’un modèle tiers est aujourd’hui nécessaire ni suffisant.

---

## 10. Orientations justifiées

1. **Conserver** la représentation « tous montants + contexte » comme acquis expérimental durable.  
2. **Investir** sur l’attribution de rôles et la calibration d’incertitude — pas sur la consolidation marginale C4.  
3. **Assainir les oracles de rôles** (totaux vs taxes vs totaux de section) avant toute nouvelle revendication ≥90 %/1 %.  
4. MiniLM zero-shot prototypes : **insuffisant** ici ; un fine-tuning **ciblé** sur rôles (avec licence Apache/MIT) reste une hypothèse à mesurer, non une conclusion.  
5. LayoutLM/LiLT MIT : candidats commerciaux admissibles **sur le papier**, à n’exécuter qu’avec jeu de rôles et protocole HOLD/indépendant.  
6. Produit : confirmation humaine + abstention honnête restent cohérents avec le Blueprint tant que l’autonomie interprétative n’est pas démontrée.

---

## 11. Réponses aux questions de clôture

### 1. La conservation initiale permet-elle de dépasser le plafond de génération C7 ?

**Oui, démontré.** Rappel montants **94,1 %** vs candidats C7 **67,8 %** ; oracle HOLD **93,2 %** exactitude / 0 % silencieux. Le plafond de génération heuristique n’est pas une limite de l’information extraite.

### 2. Quelles technologies permettent réellement d’attribuer des rôles ?

**Démontré (partiel) :** heuristiques contextuelles déterministes (proxy ~60–69 %).  
**Exécuté sans gain net :** MiniLM prototypes, logistic BOW, hybride.  
**Non exécuté mais commercialement admissibles (déclaratif) :** LayoutLM v1 MIT, LiLT MIT.  
**Exclus :** LayoutLMv3 NC, Donut (vision), cloud.

### 3. Les modèles textuels locaux apportent-ils une capacité supplémentaire démontrable ?

**Non dans ce protocole.** MiniLM zero-shot **n’améliore pas** C4 ni le déterministe en exactitude HOLD ; l’hybride n’améliore les silencieux que via abstention massive. Capacité **supplémentaire non démontrée** ici. Un modèle fine-tuné reste **non évalué**.

### 4. Quelles approches ont un potentiel technique **et** commercial ?

- **Conservation + moteur de rôles propre** : commercialement propre, plafond technique élevé, attribution encore faible.  
- **MiniLM / ONNX Apache-MIT** : commercialement plausible, bénéfice non montré.  
- **LayoutLM/LiLT MIT** : commercialement plausible si fine-tuning maîtrisé — **hypothèse**.  
- **C4 seul** : déjà commercialement propre, **insuffisant** aux seuils (C5).

### 5. Acquis durables et réutilisables pour V5 ?

- Représentation conservatrice montants+contexte.  
- Taxonomie de rôles transactionnels et protocole de mesure.  
- Matrice de qualification commerciale C8 (exclusions NC/vision/cloud).  
- Clarification instrumentation C7.  
- Confirmation empirique : abstention sans compréhension de rôles ≠ chemin vers 90 %/1 %.

### 6. Obstacles avant qualification indépendante ?

- Attribution de rôles **fiable** (pas seulement conservation).  
- Oracles multi-rôles / totaux désambiguïsés.  
- Calibration confiance (silencieux ≤ 1 % sans abstention alibi).  
- Approche gelée + **nouveau** corpus indépendant (ne pas recycler C5 comme preuve finale).  
- Si modèle : empreinte Android réelle, notices licence, SBOM.

### 7. Orientation à poursuivre — preuves ?

**Poursuivre l’interprétation par rôles sur montants conservés**, avec vérification d’incertitude et oracles assainis ; évaluer ensuite un encodeur local **fine-tuné** commercialement admissible **seulement** si le déterministe enrichi plafonne encore.

Preuves : oracle conservation HOLD 93 % ; échec des rôleurs C8 face à C4 ; C6/C7 sur le cul-de-sac heuristique « chercher le total » ; exclusions NC/vision documentées.

**Non imposé :** choix définitif modèle vs déterministe vs hybride produit.

---

## 12. Limites méthodologiques

- HOLD ⊂ C5 → pas une qualification indépendante.  
- Pas d’oracle humain multi-rôles.  
- MiniLM zero-shot ≠ fine-tuning documentaire.  
- LayoutLM/LiLT non exécutés (blocage de pertinence expérimentale, pas commercial pour MIT).  
- Temps/mémoire = hôte lab Windows/CPU — **pas** une preuve Android.  
- Bruit d’oracle (C7) influence encore les « échecs » apparents.

---

## 13. Livrables

| Artefact | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c8-experimentation-attribution-roles-informationnels.md` |
| Synthèse | `results_c8/C8_COMPARATIVE_SUMMARY.json` |
| Conservation | `results_c8/C8_CONSERVATION_SUMMARY.json` |
| Qualification commerciale | `results_c8/C8_COMMERCIAL_QUALIFICATION.json` |
| Écarts C7 | `results_c8/C8_C7_GAP_CLARIFICATION.json` |
| Détails HOLD/DEV | `results_c8/{dev,hold}_*_detail.json` |
| Script | `tooling/c8_role_experiments.py` |

Reproductibilité : `HF_HUB_DISABLE_XET=1 python tooling/c8_role_experiments.py` depuis `experiments/v5_01_lab/`.

---

## Verdict final

**Conservation des montants : acquis démontré (plafond ≥90 % sous oracle). Attribution de rôles : technologies expérimentées insuffisantes pour convertir ce plafond ; MiniLM local sans gain démontré. Vision V5 non réfutée ; maturité d’interprétation autonome non atteinte.**

Soumis au propriétaire. **Aucun** engagement automatique de C9, V5-02, Android ou intégration produit.

Mandat C8 **terminé**.
