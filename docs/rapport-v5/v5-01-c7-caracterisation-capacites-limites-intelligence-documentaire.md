# V5-01-C7 — Caractérisation des capacités et des limites de l'intelligence documentaire textuelle

**Date :** 8 décembre 2026  
**Nature :** diagnostic expérimental du pipeline — **moteur C4 figé**, **pas de consolidation marginale**, **pas de nouveau corpus indépendant**, **pas de V5-02/V5-03**, **pas d’Android**, **pas de commit/push**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict

### **L’extraction textuelle fonctionne ; l’interprétation des rôles plafonne sous les objectifs.**

Sur le corpus C5 (n=391 totaux) :

| Étape | Taux | Lecture |
|---|---:|---|
| Montant gold présent dans le texte extrait | **94,1 %** | Extraction largement suffisante pour ce corpus PDF texte |
| Gold parmi les candidats générés (heuristique diagnostique) | **67,8 %** | **Perte dominante** — génération / sémantique de rôle |
| Gold en 1ʳᵉ position parmi ces candidats | **66,0 %** | Le classement local est déjà bon *quand* le candidat existe |
| Exactitude C4 (référence) | **59,1 %** | Sélection + confiance ajoutent encore des pertes |
| Erreurs silencieuses C4 | **37,1 %** | Surtout parce que le bon montant n’entre pas (ou mal) dans l’espace d’hypothèses |

**Plafonds oracles (sélection parfaite, sans changer la génération) :**

| Plafond | Exactitude max | ≥ 90 % ? |
|---|---:|:---:|
| Si le gold est dans le texte et sélectionné à coup sûr | **94,1 %** | Oui (théorique) |
| Si le gold est dans les candidats diagnostiques et sélectionné à coup sûr | **67,8 %** | **Non** |
| Si le gold est dans les hypothèses déjà produites par C4 | **22,8 %** | Non |

Conclusion courte : **améliorer uniquement la sélection/confiance de C4 ne peut pas atteindre 90 %** tant que la génération de candidats / l’attribution de rôle reste au niveau actuel. L’écart aux objectifs V5-01 s’explique d’abord par une **incompréhension des rôles des montants**, pas par l’absence de texte.

Ce constat **ne invalide pas** la vision V5 (documents texte, interprétation structurée, confirmation humaine, local). Il **invalide l’adéquation** des mécanismes heuristiques actuellement expérimentés aux seuils d’exactitude/silence fixés pour les totaux.

---

## 1. Mission et périmètre

C7 poursuit V5-01 pour localiser **où, comment et pourquoi** l’information documentaire est perdue, mal interprétée ou mal restituée — pas pour optimiser un score.

Références : Blueprint V5 ; acquis C1–C6 ; moteur `frozen_c4` ; corpus et prédictions C5.

Périmètre actif respecté : PDF texte, extraction textuelle/spatiale, interprétation structurée, local. OCR / vision **non réintroduits**. Totaux = **indicateur** de compréhension, non finalité produit.

---

## 2. Processus d’interprétation actuellement expérimenté

Représentation du pipeline réellement mesuré (laboratoire), pas d’architecture produit imposée :

```
Document PDF (texte natif)
        │
        ▼
[1] Extraction PdfBox  →  texte + spans spatiaux
        │
        ▼
[2] Normalisation monétaire  →  montants candidats bruts
        │
        ▼
[3] Génération d’hypothèses de total
    (libellés forts/faibles, composition mathématique, indices spatiaux)
        │
        ▼
[4] Classement / consolidation des hypothèses
        │
        ▼
[5] Sélection + statut (found / lowConfidence / abstention)
        │
        ▼
    Proposition « total » (indicateur expérimental)
```

**Instrument C7 :** `tooling/c7_pipeline_diagnosis.py`  
**Artefacts :** `assets/corpus/real_public/results_c7/C7_PIPELINE_SUMMARY.json`, `C7_PIPELINE_DETAIL.json`  
**Données :** mêmes 391 unités `expect_total` que C5 ; prédictions C4 figées ; candidats diagnostiques alignés sur le pool heuristique C6 (pour mesurer un plafond de génération plus large que les seules hypothèses C4).

---

## 3. Entonnoir mesuré (n=391)

| # | Étape | Effectif | Taux | Perte vs étape préc. |
|---|---|---:|---:|---:|
| 0 | Documents avec total gold | 391 | 100 % | — |
| 1 | Gold trouvé dans le texte extrait | 368 | **94,1 %** | 5,9 % |
| 2 | Gold parmi candidats diagnostiques | 265 | **67,8 %** | **26,3 pts** |
| 3 | Gold = candidat n°1 | 258 | **66,0 %** | 1,8 pts |
| 3b | Gold parmi hypothèses C4 (moteur) | 89 | **22,8 %** | — |
| 4 | C4 correct strict | 231 | **59,1 %** | ≈7 pts vs rank1 |

IC Wilson 95 % (rappel C5) : exactitude [54,1 % ; 63,8 %] · silencieux [32,4 % ; 42,0 %] — hors cibles 90 % / 1 %.

### Causes d’échec primaires (une étiquette dominante par document)

| Code | Signification | n | % |
|---|---|---:|---:|
| Z | Succès C4 | 229 | 58,6 % |
| **B** | Gold dans le texte, **absent des candidats** | **103** | **26,3 %** |
| A | Gold absent de l’extrait (ou mismatch oracle/parse) | 23 | 5,9 % |
| D | Gold classé 1ʳᵉ (diag.) mais C4 sélectionne autre chose | 19 | 4,9 % |
| E | Abstention alors que gold était candidat / rank1 | 13 | 3,3 % |
| C | Gold candidat mais mauvais choix (hors rank1) | 4 | 1,0 % |

**Perte principale = B (génération / filtrage sémantique des candidats),** pas l’extraction.

### Décomposition des 145 erreurs silencieuses

| Condition | n | % des silencieux |
|---|---:|---:|
| Gold présent dans l’extrait | 122 | **84,1 %** |
| Gold parmi candidats diagnostiques | 23 | **15,9 %** |
| Gold parmi hypothèses C4 | 17 | **11,7 %** |
| Gold était rank1 diagnostique | 19 | 13,1 % |

Lecture : dans l’immense majorité des silencieux, **le bon montant est lisible dans le document**, mais le moteur **ne le traite pas comme hypothèse crédible de total** (ou une composition mathématique / un autre libellé le remplace) et **affirme** un mauvais montant.

### Confiance

| Phénomène | n |
|---|---:|
| Correct et confiant | 231 |
| **Faux et trop confiant** (`overconfident_wrong`) | **117** |
| Abstention alors que le rank1 diag. était le gold | 10 |

La calibration de confiance est **insuffisante** pour distinguer abstention et erreur silencieuse aux seuils V5-01.

---

## 4. Potentiel maximal (plafonds)

Indépendamment des mécanismes de sélection actuels :

1. **Plafond extraction** ≈ **94 %**  
   Si l’on savait toujours choisir le bon montant parmi ceux présents dans le texte, l’objectif 90 % serait **atteignable en principe** sur ce corpus.  
   → La matière première textuelle n’est pas le goulot principal.

2. **Plafond candidats diagnostiques** ≈ **68 %**  
   Même avec sélection oracle parmi les candidats heuristiques actuels : **sous 90 %**, avec ~32 % d’abstention forcée.  
   → Les règles de génération/libellés **ne couvrent pas** assez de cas (ou excluent le bon montant).

3. **Plafond hypothèses C4** ≈ **23 %**  
   L’espace d’hypothèses du moteur figé est **beaucoup trop étroit** (et/ou biaisé) par rapport au gold.  
   → Même une sélection parfaite *parmi les hypothèses C4* échoue massivement.

4. **Écart rank1 diagnostique → C4 (≈7 pts)**  
   Pertes de sélection/consolidation (souvent `math_composition` qui surclasse un libellé TOTAL correct).

---

## 5. Exemples concrets

### Réussite — libellé fort + cohérence

- **u204** (Amazon) : gold = C4 = **34,34** ; évidence `Montant total pour ces articles : $34.34` ; hypothèse C4 renforcée par composition.  
  Capacité démontrée : factures à libellés stables et montants peu ambigus.

### Silencieux — gold candidat, mauvaise sélection (math)

- **u201** (restaurant) : texte `TOTAL $69.12` (rank1 diag.) ; C4 choisit **67,70** via `math_composition` (score 0,77 > 0,60).  
  Cause : consolidation mathématique **surconfiante** face à un libellé total correct.

- **u244** (Amazon) : gold **12,97** rank1 ; C4 / lowConfidence pousse **23,78** (`math_composition`).

### Silencieux — gold dans le texte, hors candidats utiles

- **u216** (facture) : gold **216,46** dans le texte ; candidats/top C4 dérivent vers **2 494,96** / **9 004,96** (composition / totaux partiels).  
- Cas restaurants type **u429** : moteur retient `Total 296.32` alors que l’oracle attend **25,71** — **ambiguïté forte** (taxe vs total) ; une partie de ces écarts peut aussi relever du **bruit d’oracle** (voir §8).

### Absence extract / mismatch

- **u523**, **u532**, etc. : gold du type **150,72** vs texte `Grand total: 40 150,72`.  
  Sur **17/23** cas A, le gold apparaît comme **fragment** d’un montant plus grand parsé avec espaces milliers.  
  Mélange plausible : erreurs de normalisation **et** oracles fragiles — à ne pas attribuer uniquement à PdfBox.

---

## 6. Capacités par catégorie

| Catégorie | n | Extract | Candidats | Rank1 | Exact. C4 | Silencieux C4 | Stade dominant d’échec |
|---|---:|---:|---:|---:|---:|---:|---|
| amazon_invoice | 209 | 100 % | 73 % | 71 % | 66 % | 31 % | B puis D/E |
| invoice_other | 121 | 88 % | 76 % | 74 % | 69 % | 26 % | A + B |
| restaurant_receipt | 53 | 85 % | **23 %** | 21 % | **5,7 %** | **91 %** | **B** |
| other_commercialish | 8 | 100 % | 100 % | 100 % | 75 % | 0 % | E (petit n) |

Les restaurants confirment C6 : l’échec n’est **pas** un problème d’OCR (texte et libellés présents), mais d’**attribution de rôle** parmi totaux concurrents, taxes, sous-totaux et compositions.

---

## 7. Capacités acquises, insuffisantes, manquantes

### Déjà acquises (démontrées sur ce corpus)

- Extraction PDF texte + spans utilisables (gold monétaire récupérable ≈ 94 %).
- Détection de montants et de certains libellés totaux « forts ».
- Parcours complets de proposition sur factures relativement régulières (Amazon / une partie des factures) avec exactitude locale ~66–69 %.
- Distinction conceptuelle found / lowConfidence / abstention (mais mal calibrée).
- Fonctionnement local, sans cloud (contrainte Blueprint respectée en lab).

### Présentes mais insuffisamment exploitées

- Indices spatiaux (positions) : disponibles, peu discriminants pour le rôle « total final ».
- Multiplicité des candidats : souvent le bon montant est *dans le document* mais hors ou sous-pondéré dans l’espace d’hypothèses C4.
- Abstention : utile en C6 pour réduire les silencieux, mais **sans** remontée d’exactitude vers 90 %.
- Composition mathématique : aide parfois, **nuit** souvent (surclassement du libellé correct).

### Limites des mécanismes expérimentés

- Génération par libellés + scores heuristiques : plafond candidats **≪ 90 %**.
- Hypothèses C4 trop étroites / biaisées (gold dans hyps ≈ 23 %).
- Confiance non fiable (117 faux confiant).
- Fragilité aux structures concurrentes (plusieurs « TOTAL », taxes, colonnes, devises, espaces milliers).
- Dépendance implicite à des patterns documentaires ; faible généralisation (C4 EVAL 28 → invalidé par C5).

### Capacités technologiques encore manquantes (non démontrées)

- Attribution fiable de **rôles informationnels** (total final vs taxe vs sous-total vs acompte) avec incertitude calibrée.
- Reconstruction structurelle robuste (sections, tableaux, totaux de groupes vs total document).
- Génération de candidats à rappel élevé **sans** explosion de faux positifs.
- Mécanisme de vérification qui préfère l’abstention à l’erreur silencieuse **sans** s’effondrer en exactitude.
- Preuve qu’un modèle documentaire **local** (ou un vérifieur sur candidats) atteint les seuils sous contraintes Android — **non mesuré** ici.

### Obstacles pouvant exiger une approche différente

- Si l’on s’obstine à des règles lexicales empilées : plafond empirique déjà visible (C5–C7).  
- Si l’objectif reste ≥90 % / ≤1 % **en autonomie complète** sur documents hétérogènes : les heuristiques actuelles sont un **cul-de-sac** pour cet indicateur.  
- Cela **n’implique pas** automatiquement l’abandon de V5 : le produit prévoit la **confirmation humaine** ; le seuil expérimental sur totaux est un barème de maturité d’interprétation, pas la définition entière de la vision.

---

## 8. Limites des oracles et influence sur les mesures

- Oracles C5 semi-automatiques / reconstruits : bruit connu (C5 § qualification DEV).  
- Cas A : **17/23** compatibles avec un gold « fragment » d’un montant à espaces milliers → une partie de la « perte extraction » est probablement **oracle ou normalisation**, pas absence réelle d’information.  
- Certains restaurants (ex. 25,71 vs Total 296,32) : risque de confusion **taxe / total** dans la référence.  
- Tolérance ±0,06 $ : standard lab, peut masquer de micro-écarts.  
- Les plafonds « extract 94 % » et « candidats 68 % » sont donc des **bornes expérimentales**, légèrement biaisables par le bruit d’oracle — pas des constantes physiques.

Même en retirant généreusement le bruit A, la perte **B (~26 %)** et le plafond candidats **~68 %** restent le signal dominant : l’ordre de grandeur des conclusions tient.

---

## 9. Extension aux autres informations V5

Le Blueprint vise commerçant, date, références, lignes, taxes, totaux, etc.

| Famille d’info | Transfert plausible des difficultés observées |
|---|---|
| Totaux / taxes / sous-totaux | **Élevé** — même problème de rôle entre montants |
| Lignes article / quantités / prix | **Élevé à très élevé** — structure tabulaire + association |
| Date / n° de facture | **Modéré** — formats plus contraints ; moins de concurrents sémantiques |
| Commerçant / en-tête | **Modéré** — souvent en tête ; ambiguïtés logo/adresse possibles |
| Conservation du fichier sans interprétation | **Non affecté** — déjà aligné Blueprint |

**Ne pas extrapoler** le taux 59 % des totaux à « toute l’intelligence documentaire ».  
**Extrapolable** : sans mécanisme robuste d’attribution de rôle et d’incertitude, **toute** information à choix multiple dans un document dense restera sujette aux erreurs silencieuses.

---

## 10. Pérennité et faisabilité de la vision V5

| Dimension | Lecture C7 |
|---|---|
| Fiabilité des infos interprétées | Insuffisante aux seuils totaux avec l’approche actuelle ; confirmation humaine reste indispensable |
| Généralisation documents inconnus | Faible (C5) ; heuristiques sur-ajustables (C4) |
| Maintenabilité | Règles + boosts : coût croissant, gains marginaux (C6) |
| Dépendance structures particulières | Forte dès que les libellés divergent (restaurants) |
| Autonomie technologique | Conservée (local) ; n’équivaut pas à autonomie interprétative fiable |
| Compatibilité Android locale | Extraction PdfBox dans le périmètre ; modèles DocAI locaux **non prouvés** ici |
| Évolution vers autres besoins Blueprint | Possible si l’on résout le cœur « rôle + incertitude » ; bloquée si l’on fige les heuristiques totaux |

**Obstacle à la technologie actuelle :** oui — plafond génération/interprétation.  
**Obstacle à la vision V5 elle-même :** **non démontré.** La vision (texte exploitable, proposition, confirmation, Analyse, local) reste cohérente avec le fait que l’extraction réussit et que l’échec est interprétatif. Un produit peut livrer de la valeur avec abstention + confirmation même avant 90 %/1 % autonome — sous réserve de décisions produit **hors mandat C7**.

Technologies textuelles existantes / combinaison / moteur propre : **toutes restent des options ouvertes**. C7 **ne présume** ni nécessité ni viabilité d’une solution propriétaire exclusive. Les preuves disent seulement : *les mécanismes heuristiques testés sont insuffisants ; une capacité d’interprétation de rôles plus riche est nécessaire pour les seuils visés.*

---

## 11. Orientations technologiques justifiées par les résultats

Par ordre de pertinence **au vu des mesures** (recherche, non engagement d’implémentation) :

1. **Traiter le goulot B en priorité** — augmenter le rappel des bons candidats *et* la discrimination de rôle (total final), plutôt que peaufiner C4.  
2. **Sélection oracle-aware / vérifieur** — viser un régime où l’on n’émet `found` que si un vérifieur (règles structurelles renforcées **ou** modèle local sur candidats) confirme ; sinon abstention. C6 a montré l’abstention seule : il faut remonter ensuite l’exactitude.  
3. **Recaler ou restreindre `math_composition`** — source fréquente de D (gold rank1 écrasé).  
4. **Assainir le pipeline d’oracles** avant toute nouvelle campagne « 90 % » — sinon les mesures mentent.  
5. **Explorer un DocAI / ranker local** comme *hypothèse de recherche* pour le classement sémantique — **non démontré** ; compatible en principe avec local + Android si l’empreinte le permet.  
6. **Ne pas** relancer une consolidation marginale du moteur C4 ni un nouveau corpus de qualification tant qu’une approche de génération/rôle n’est pas reformulée.

---

## 12. Questions encore ouvertes

Les expérimentations C1–C7 **ne permettent pas encore** de répondre à :

1. Un modèle documentaire **local** peut-il franchir 90 % / 1 % sur un corpus indépendant propre ?  
2. Quel budget mémoire/CPU Android est compatible avec un tel modèle ?  
3. Les autres champs (commerçant, date, lignes) atteignent-ils plus vite une utilité produit que les totaux ?  
4. Quelle part du bruit d’oracle faut-il retirer pour recalibrer les plafonds ?  
5. Un produit V5 utile est-il acceptable avec exactitude autonome moindre **si** abstention + confirmation sont excellentes ? (arbitrage **propriétaire**, pas technique seul)  
6. La distribution réelle des documents utilisateurs ressemble-t-elle au corpus ATI / Amazon lab ?

---

## 13. Réponses aux questions de clôture

### 1. Que savons-nous désormais faire de manière fiable ?

Extraire le texte et les montants de PDF numériques de ce type ; retrouver le montant gold dans l’extrait dans ~94 % des cas ; proposer correctement le total sur une majorité de factures « régulières » (Amazon / une partie des factures, ~66–69 %) lorsque libellés et structure sont favorables. **Pas** : garantir 90 % / 1 % sur un corpus hétérogène, ni les restaurants.

### 2. Où se situent précisément les principales pertes de performance ?

1. **Génération / filtrage des candidats de total** (perte B ≈ 26 % ; plafond candidats ≈ 68 %).  
2. **Étroitesse des hypothèses C4** (gold ∈ hyps ≈ 23 %).  
3. **Sélection / composition mathématique** et **confiance** (silencieux malgré texte présent ; 117 faux confiants).  
4. Marginal : extraction pure / mismatches oracle (A ≈ 6 %, dont bruit probable).

### 3. Quelles capacités technologiques nous manquent encore ?

Une **interprétation de rôles** fiable (quel montant est le total final), une **génération de candidats à fort rappel**, une **incertitude calibrée** (abstention vs silence), et — si l’on vise les seuils sans explosion de règles — vraisemblablement une **capacité de compréhension documentaire** au-delà des heuristiques lexicales actuelles (forme exacte non démontrée).

### 4. Limites des approches actuelles, ou remise en cause de V5 ?

**Des approches actuelles** — démontré.  
**De la vision V5** — **non établi** par ces résultats. L’extraction textuelle locale fonctionne ; l’échec porte sur l’interprétation autonome aux seuils choisis. La vision (proposition + confirmation humaine + conservation) reste compatible. En revanche, **présenter** l’heuristique C4 comme technologie prête aux critères de sortie V5-01 serait **contredit** par C5–C7.

### 5. Orientation de recherche au meilleur potentiel long terme — preuves ?

**Prioriser la compréhension de rôle et le régime d’incertitude** (génération large + vérification/classement + abstention), plutôt que la consolidation marginale C4 ou l’OCR (non levier ici).

Preuves :  
- plafond candidats 68 % < 90 % (C7) ;  
- perte B dominante (C7) ;  
- C6 : aucun paradigme heuristique dans (90 %, 1 %) ;  
- extract 94 % et libellés restaurants présents → levier ≠ OCR ;  
- math_composition inverse des libellés corrects (exemples C7).

Un DocAI local ou un vérifieur appris sur candidats est une **piste cohérente**, non une conclusion de viabilité. Combinaison de technologies textuelles existantes et/ou moteur propre : **à trancher par de nouvelles mesures**, pas par présomption.

---

## 14. Livrables et reproductibilité

| Artefact | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c7-caracterisation-capacites-limites-intelligence-documentaire.md` |
| Script | `experiments/v5_01_lab/tooling/c7_pipeline_diagnosis.py` |
| Synthèse JSON | `assets/corpus/real_public/results_c7/C7_PIPELINE_SUMMARY.json` |
| Détail n=391 | `assets/corpus/real_public/results_c7/C7_PIPELINE_DETAIL.json` |
| Moteur | `lib/document_intelligence/frozen_c4/` (inchangé) |
| Prédictions | `predictions_c5/` (C5) |

Reproductibilité : depuis `experiments/v5_01_lab/`, exécuter `python tooling/c7_pipeline_diagnosis.py`.

---

## Verdict final

**Caractérisation acquise : extraction fiable sur PDF texte ; interprétation heuristique des totaux plafonnée (~68 % candidats, ~59 % C4) loin de 90 % / 1 % ; perte dominante = génération/rôle, non OCR.**  
La vision V5 n’est pas réfutée ; la technologie expérimentée actuelle **ne démontre pas** la maturité d’interprétation exigée par les critères de sortie sur les totaux.

Soumis au propriétaire. **Aucun** engagement automatique d’un cycle C8, V5-02, Android ou intégration produit.

Mandat C7 **terminé**.
