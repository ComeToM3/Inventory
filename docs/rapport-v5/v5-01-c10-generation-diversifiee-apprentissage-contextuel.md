# V5-01-C10 — Génération documentaire diversifiée et apprentissage contextuel spécialisé

**Date :** 8 décembre 2026  
**Nature :** R&D lab — **données synthétiques maîtrisées uniquement pour l’apprentissage**, **ATI exclu (entraînement et nouvel eval)**, **pas d’Android / V5-02 / V5-03 / commit**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict

### **La diversité documentaire apporte le gain principal ; un encodeur contextuel spécialisé l’amplifie. Ni l’un ni l’autre n’atteint encore 90 % / 1 % sur structures inconnues.**

Sur l’évaluation primaire **structures C10 inconnues** (n=80) :

| Config | Données | Modèle | Exactitude | Silencieux | Abstention |
|---|---|---|---:|---:|---:|
| **REF** | C9 | BOW C9 | **8,8 %** | 36,3 % | 13,8 % |
| **A** | C10 (n=120) | BOW | **40,0 %** | **2,5 %** | 1,2 % |
| **B** | C9 | MiniLM-head | **18,8 %** | 61,3 % | 8,8 % |
| **C** | C10 (n=120) | MiniLM-head | **53,8 %** | **8,8 %** | 22,5 % |

- **Effet données (A−REF) :** **+31,3 pts** d’exactitude, silencieux fortement réduits.  
- **Effet modèle sur C9 (B−REF) :** **+10 pts**, mais silencieux **aggravés**.  
- **Effet combiné (C−REF) :** **+45 pts** ; interaction ≈ **+3,8 pts** (légère synergie).  
- **Volume** (120 → 240, même générateur) : **0 pt** d’exactitude supplémentaire sur cette eval — la diversité prime sur la quantité ici.

Le fine-tune partiel de MiniLM (couches partielles) a **échoué** (100 % abstention) ; remplacé par une spécialisation effective : **encodeur MiniLM figé (Apache-2.0) + tête entraînée** sur contextes Inventory. BiLSTM caractère propriétaire : **non compétitif**.

---

## 1. Mission et point de départ

Exploiter les actifs C9 pour tester **conjointement** diversité générative et apprentissage contextuel, en **isolant** leurs contributions.

Rappel C9 : 95,6 % DEV connu / 58,3 % eval synthétique inconnu / 12 % transfert ATI historique.

---

## 2. Qualification juridique

Registre : `results_c10/C10_DATA_RIGHTS_REGISTRY.json` (complète C9).

| Élément | Statut |
|---|---|
| Corpus C10 synthétique | Compatible entraînement commercial (œuvre originale) |
| MiniLM-L6-v2 | Apache-2.0 — encodeur + tête spécialisée |
| BiLSTM Inventory | Propriétaire |
| ATI | **Exclu** entraînement ; **pas** de nouvel eval C10 ; pas d’ajustement générateur/modèle via ATI |
| reportlab | BSD |

---

## 3. Objectif A — Générateur diversifié

| Élément | Contenu |
|---|---|
| Script | `tooling/c10_document_generator.py` |
| Corpus | `assets/corpus/c10_synthetic/` (**460** docs) |
| Train / dev | 240 / 60 — 5 structures |
| Eval struct | 80 — **4 structures disjointes** |
| Eval wording | 40 — structures connues, **libellés nouveaux** |
| Eval probe | 40 — variantes spatiales / sens |
| Ambiguës | 165 |
| Lexiques total | 15 libellés uniques observés |
| Spatial | amount_left/right, shuffled_summary, summary_first |
| Langues | FR / EN |

**Volume ≠ diversité** : contrôle volume à n=120 (match C9) vs train plein 240.

---

## 4. Objectif B — Apprentissage contextuel

Technologies expérimentées :

1. **MiniLM-L6-v2 (Apache-2.0)** — embeddings contextuels préentraînés + **tête de classification entraînée** sur montants annotés Inventory (**spécialisation effective**).  
2. **Char-BiLSTM** — moteur propre Inventory (baseline contextuelle locale).  
3. **Fine-tune partiel MiniLM** — tenté puis **écarté** (non-convergence ; preuve négative conservée).

BOW C9 conservé comme référence déterministe apprise.

Justification du choix MiniLM-head : pertinence textuelle, licence commerciale claire, local, empreinte modérée, spécialisation sur données maîtrisées, potentiel embarqué via ONNX (**non mesuré Android**).

---

## 5. Objectif C — Protocole 2×2

Évals communes : C9 eval familles inconnues · C10 struct · wording · probe.

Artefact : `results_c10/C10_COMPARATIVE_SUMMARY.json`.

### Contributions (eval primaire = C10 structures inconnues)

| Gain | Exactitude |
|---|---:|
| Diversité seule (A−REF) | **+31,3 pts** |
| Modèle MiniLM-head seul (B−REF) | **+10,0 pts** |
| Combiné (C−REF) | **+45,0 pts** |
| Interaction | **+3,8 pts** |
| Volume BOW / MiniLM-head | **0,0 pt** |

Sur **C9 eval** (autre générateur) : A atteint **66,7 %** (vs REF 58,3 %) avec plus d’abstention ; C MiniLM-head **53,3 %** — pas de domination uniforme hors domaine C10.

---

## 6. Objectif D — Généralisation informationnelle

| Test | Meilleure config observée | Lecture |
|---|---|---|
| Structures inconnues C10 | C MiniLM-head **53,8 %** | Généralisation partielle |
| Formulations nouvelles | Cfull MiniLM-head **35 %** (beaucoup d’abstention) | Sensible au lexique |
| Probes spatiales | Cfull **50 %** | Dispersion spatiale difficile |
| Ambiguës (sous-ensemble C, struct) | silencieux encore présents | Calibration insuffisante |
| Documents ATI réels | non réévalués | Limite explicite ; C9 historique : 12 % |

**Conclusion D :** le moteur apprend surtout des **régularités du générateur diversifié** (fort effet A) ; MiniLM-head capture du **contexte lexical** utile, mais la mémorisation de familles artificielles n’est **pas** éliminée. Ce n’est **pas** une preuve de généralisation commerciale réelle.

---

## 7. Erreurs silencieuses vs abstention

| Config (struct C10) | Silencieux | Abstention |
|---|---:|---:|
| REF | 36,3 % | 13,8 % |
| A | **2,5 %** | 1,2 % |
| B | 61,3 % | 8,8 % |
| C | 8,8 % | 22,5 % |

A réduit fortement les silencieux **sans** abstention excessive.  
C améliore l’exactitude vs A mais **réintroduit** de l’abstention (22,5 %) ; silencieux 8,8 % ≫ 1 %.  
B aggrave les silencieux — **pas** une amélioration globale.

Beaucoup de `correct_lowconf` sous A/C : la calibration reste un levier (non comptés en exactitude stricte).

---

## 8. Coûts (lab CPU)

| Entraînement | Temps |
|---|---:|
| MiniLM-head (encode + tête) | ~0,3–0,5 s / corpus (+ encode une fois) |
| BiLSTM | ~6–11 s |
| Fine-tune partiel échoué | ~minutes–dizaines de minutes (preuve négative) |

Inférence MiniLM-head : dépend de l’encodeur (~0,05–0,2 s/doc estimé lab) — **pas** une mesure Android.

---

## 9. Acquis technologiques

| Actif | Réutilisable hors modèle final ? |
|---|---|
| Générateur C10 diversifié | **Oui** |
| Corpus C10 annoté + splits anti-fuite | **Oui** |
| Protocole 2×2 + evals struct/wording/probe | **Oui** |
| MiniLM-head spécialisé | Oui sous Apache-2.0 + données propres |
| BiLSTM | Oui (faible performance ici) |
| Registre droits C10 | **Oui** |

Non acquis : déploiement Android · clearance documents réels · seuils 90 %/1 %.

---

## 10. Questions de clôture

1. **Diversification améliore-t-elle la généralisation ?** **Oui** — +31 pts (A vs REF) sur structures C10 inconnues ; silencieux ↓.  
2. **Gains données vs modèle ?** Données **dominent** (+31) ; modèle MiniLM-head seul +10 ; volume ≈ 0.  
3. **Capacité contextuelle supplémentaire ?** **Oui** pour MiniLM-head combiné (C=53,8 % > A=40 %) ; BiLSTM **non** ; fine-tune partiel **échec**.  
4. **Combinaison > somme ?** Légèrement (**+3,8 pts** d’interaction).  
5. **Rôles généralisables ou régularités artificielles ?** Surtout **régularités du générateur** + contexte lexical ; pas de preuve réelle ATI nouvelle.  
6. **Silencieux ↓ sans abstention excessive ?** **A oui** ; **C partiellement** (silencieux 8,8 %, abstention 22,5 %) ; **B non**.  
7. **Obstacles aux objectifs V5-01 ?** Généralisation hors générateur, ambiguïtés, calibration, absence de documents réels commercialement qualifiés, plafond encore loin de 90 %/1 %.  
8. **Actifs maîtrisés ?** Générateur C10, corpus 460, protocole causal 2×2, MiniLM-head, registre, preuves négatives (FT partiel, BiLSTM).  
9. **Orientation ?** Poursuivre **diversité générative + spécialisation contextuelle légère** ; ajouter **documents réels sous droits** pour eval/train commercial ; traiter la **calibration** (lowConfidence → abstention honnête) ; ne pas dépendre d’un fine-tune lourd non convergé.

---

## 11. Livrables

| Ressource | Emplacement |
|---|---|
| Générateur | `tooling/c10_document_generator.py` |
| Corpus | `assets/corpus/c10_synthetic/` |
| Expériences | `tooling/c10_controlled_experiments.py`, `c10_retrain_contextual.py` |
| Résultats | `results_c10/C10_COMPARATIVE_SUMMARY.json` |
| Détails | `results_c10/details/` |
| Droits | `results_c10/C10_DATA_RIGHTS_REGISTRY.json` |
| Rapport | `docs/rapport-v5/v5-01-c10-generation-diversifiee-apprentissage-contextuel.md` |

---

## Verdict final

**Diversité documentaire = levier principal démontré. Contexte MiniLM spécialisé = gain additionnel mesurable en combinaison. Objectifs 90 %/1 % non atteints. Généralisation aux documents commerciaux réels non établie (ATI non réévalué).**

Soumis au propriétaire. **Aucun** engagement automatique d’un cycle suivant.

Mandat C10 **terminé**.
