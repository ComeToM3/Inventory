# V5-01-C6 — Exploration comparative des paradigmes d'intelligence documentaire

**Date :** 8 décembre 2026  
**Nature :** recherche expérimentale comparative — **C4 figé**, **pas d’adaptation au HOLD**, **pas de V5-02/V5-03**, **pas d’Android**, **pas de commit/push**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict

### **Approches expérimentées insuffisantes — recherche supplémentaire nécessaire.**

Aucun paradigme testé n’approche simultanément **≥ 90 %** d’exactitude stricte et **≤ 1 %** d’erreurs silencieuses.  
Les heuristiques locales (y compris abstention agressive et cohérence mathématique) **réduisent les silencieux au prix de l’exactitude**, sans atteindre les seuils.  
Les modèles documentaires embarqués et l’OCR restent des pistes **théoriquement pertinentes** pour une partie du problème, mais **non démontrées** ici.  
Ce n’est **pas** encore un arbitrage « objectifs incompatibles avec les contraintes » : l’espace de recherche n’est pas épuisé.

---

## 1. Limites structurelles des approches précédentes

Référence C5 (n=391, indépendant) : exactitude **59,1 %** · silencieux **37,1 %** · restaurants **5,7 % / 90,6 %**.

| Limite | Implication paradigmatique |
|---|---|
| Heuristiques multi-libellés + pick de montant | Confondent total / taxe / colonne / composition |
| Géométrie PdfBox seule | N’impose pas une sémantique de rôle fiable |
| Abstention absente ou faible | Produit des `found` faux (silences) |
| Corpus PDF texte | L’échec restaurant n’est **pas** principalement un manque d’OCR (libellés TOTAL présents) |
| Petit EVAL C4 (28) | Sur-ajustement ; invalidé par C5 |

**C4 figé (SHA-256 `frozen_c4/`)** — identité bit-à-bit avec les sources ; pin `C5_ENGINE_PIN.json` / `C6_SPLITS.json`. **Aucune modification** du moteur pendant C6.

---

## 2. Protocole expérimental C6

| Élément | Contenu |
|---|---|
| Source | Lignes C5 `expect_total` (n=391) |
| Split | `C6_SPLITS.json` — seed **20261208** · DEV **274** · HOLD **117** (30 % stratifié) |
| Règle | Split **gelé avant** prototypes ; HOLD évalué une fois |
| Portée | DEV/HOLD = **données C5** → orientation / comparaison **interne**, **pas** nouvelle preuve hors C5 |
| Baseline | Prédictions `predictions_c5/` (C4 figé) |

Les documents C5 ayant servi à C6 **ne constituent pas** une qualification indépendante nouvelle au sens C5.

---

## 3. Paradigmes étudiés

| Paradigme | Pertinence | Expérimenté ? |
|---|---|---|
| Heuristique lexicale / spatiale (C4) | Base actuelle ; plafond bas (C5) | Oui (baseline) |
| Abstention-first multi-candidats | Réduire les silences | Oui |
| Graphe de cohérence mathématique | Filtrer totaux incompatibles | Oui |
| Colonnes spatiales (layout) | Structure tabulaire | Oui |
| Hybride cohérence + abstention | Combiner B+C | Oui |
| Abstention extrême (seuil ≥0,92) | Tester plafond anti-silence heuristique | Oui |
| OCR / vision | Scans / photos ; peu levier si texte déjà là | Fumée partielle + analyse |
| Modèles DocVQA / Donut / LayoutLM locaux | Potentiel de compréhension | Analyse de faisabilité seule |
| LLM cloud | Exclu (confidentialité / autonomie) | Non |
| Règles par commerçant | Interdit comme stratégie | Non |

Détail faisabilité : `results_c6/C6_PARADIGM_FEASIBILITY.md`.

---

## 4. Approches expérimentées — résultats

Artefacts : `results_c6/C6_COMPARATIVE_SUMMARY.json`, `C6_EXTRA_EXPERIMENTS.json`.

### HOLD (n=117) — comparaison principale

| Paradigme | Exactitude stricte | Silencieux | Abstention |
|---|---:|---:|---:|
| **baseline_c4** | **57,3 %** | **38,5 %** | 4,3 % |
| abstain_first | 42,7 % | 17,1 % | 40,2 % |
| hybrid_consistency_abstain | 45,3 % | 19,7 % | 35,0 % |
| layout_columns | 12,8 % | 37,6 % | 49,6 % |
| consistency_graph | 2,6 % | 25,6 % | 24,8 % |
| extreme_abstain | 17,1 % | 6,8 % | 76,1 % |

DEV (n=274) : mêmes ordres de grandeur (C4 ≈ 59,9 % / 36,5 % ; abstain_first ≈ 40,5 % / 20,1 %).

### Lecture

1. **C4 reste le meilleur en exactitude** parmi les prototypes, mais **inacceptable** en silencieux.  
2. **Abstention** baisse les silencieux (≈17–20 %, voire ≈7 % en extrême) mais **détruit** l’exactitude (≪ 90 %).  
3. **Aucun** paradigme heuristique testé n’entre dans la zone (90 %, 1 %).  
4. IC Wilson HOLD C4 : exactitude loin de 90 % ; silencieux loin de 1 %.

### Restaurants (HOLD, n=16)

| Paradigme | Exactitude | Silencieux | Abstention |
|---|---:|---:|---:|
| C4 | **0 %** | **100 %** | 0 % |
| abstain_first | 6,3 % | 12,5 % | 81,3 % |

Qualité texte (53 restaurants C5) : `has_total_label` **100 %** · `likely_degraded` **≈ 4 %** → échec surtout **interprétation**, pas extraction/OCR.

Exemple structurel : documents avec `TOTAL $69.12` et totaux concurrents ; ou confusion taxe/total (`TVQ 25.71` vs `Total 296.32`) — mélange erreurs moteur et ambiguïtés/oracle selon les pièces.

---

## 5. Contraintes de faisabilité

| Contrainte Inventory | Impact |
|---|---|
| Local / confidentialité | Exclut cloud LLM sans autorisation |
| Android embarqué | Limite la taille des modèles DocAI |
| Sobriété / pérennité | Heuristiques légères attractives mais **insuffisantes** aux seuils |
| PdfBox texte | Suffisant pour lire beaucoup de totaux ; insuffisant pour les **comprendre** |

`onnxruntime` / `torch` / `pytesseract` disponibles sur l’hôte de lab → **capacité d’exploration future**, pas une solution validée.

---

## 6. Compromis fiabilité / autonomie / ressources

```
Fiabilité (90%/1%)
    ↑
    |          [DocAI local ? — non démontré]
    |     [abstention extrême]  ← silencieux↓ exactitude↓↓
    |  [abstain_first]
    | [C4]  ← exactitude moyenne, silencieux élevés
    +----------------────────→ Autonomie & faible empreinte
```

Les heuristiques maximisent l’autonomie et minimisent l’empreinte, mais **plafonnent sous les objectifs**.  
Un DocAI local pourrait relever la fiabilité au détriment de l’empreinte et de la complexité — **hypothèse**, pas mesure C6.

---

## 7. Approches écartées (dans C6)

| Approche | Motif |
|---|---|
| Poursuite d’ajustements C4 marginaux | C5 a montré l’échec de généralisation ; mandat C6 = paradigmes |
| Règles par commerçant | Garde-fou projet |
| LLM cloud | Confidentialité / autonomie |
| OCR comme solution restaurant ATI | Texte déjà présent ; fumée PDFToImage non concluante, signal textuel contraire |
| Layout columns seul | Performances HOLD très faibles |
| Consistency graph seul | Trop d’abstention / faible rappel de totaux cohérents |

---

## 8. Approche recommandée ?

**Aucune approche expérimentée n’est recommandable comme fondement de sortie V5-01.**

Orientation de recherche (non implémentée, non engagée) :

1. **Compréhension documentaire locale** (modèle spécialisé on-device ou vérifieur sur candidats heuristiques), avec budget d’empreinte et calibration d’incertitude.  
2. **Régime d’abstention** intégré dès la conception (silencieux d’abord), puis remontée d’exactitude.  
3. **Pipeline d’oracles** vérifiés humainement avant toute nouvelle revendication ≥90 % / ≤1 %.  
4. Nouveau corpus indépendant **après** gel d’approche (ne pas réutiliser C5 comme preuve finale).

---

## 9. Incertitudes et conditions d’une qualification indépendante

- HOLD C6 ⊂ C5 → comparaison relative **oui** ; démonstration absolue des objectifs **non**.  
- Oracles C5 semi-auto : bruit possible (ex. taxes prises pour totaux sur certaines pièces).  
- DocAI / OCR avancés : non mesurés.  
- Pour déclarer « objectifs atteints et démontrés » : approche gelée + corpus **nouveau** ≥300 totaux + oracles fiables + IC compatibles avec les seuils.

---

## 10. Livrables

| Artefact | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c6-exploration-paradigmes-intelligence-documentaire.md` |
| Split gelé | `assets/corpus/real_public/C6_SPLITS.json` |
| Scores | `results_c6/C6_COMPARATIVE_SUMMARY.json` |
| Extras | `results_c6/C6_EXTRA_EXPERIMENTS.json` |
| Faisabilité | `results_c6/C6_PARADIGM_FEASIBILITY.md` |
| Prototypes | `tooling/c6_prototypes.py`, `c6_extra_experiments.py`, `c6_freeze_protocol.py` |
| C4 figé | `lib/document_intelligence/frozen_c4/` |

---

## Verdict final

**Approches expérimentées insuffisantes — recherche supplémentaire nécessaire.**

Justifié par : HOLD/DEV sans aucun paradigme dans (90 %, 1 %) ; abstention utile mais non suffisante ; C4 toujours trop silencieux ; DocAI local non démontré.  
Soumis au propriétaire. **Aucun** engagement automatique de C7, V5-02, Android ou intégration produit.

Mandat C6 **terminé**.
