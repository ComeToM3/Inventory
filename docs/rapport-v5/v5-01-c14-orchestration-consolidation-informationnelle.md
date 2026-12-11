# V5-01-C14 — Orchestration technologique et consolidation informationnelle

**Cycle :** V5-01-C14  
**Date :** 2026-12-09  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Périmètre :** Laboratoire V5-01 uniquement

---

## 1. Mission

Expérimenter une intelligence documentaire **composite** (complémentarité, consolidation, orchestration conditionnelle), sans chercher une technologie unique universelle. Seuils inchangés : exactitude stricte ≥ 90 %, erreurs silencieuses ≤ 1 %, abstention distincte.

---

## 2. Cartographie des capacités (C1–C13 → C14)

| Capacité | Statut | Tech retenues expérimentalement |
|---|---|---|
| Acquisition texte | Démontrée | PdfBox / texte C10 |
| Structure spatiale | Représentation OK, insuffisante seule | spans PdfBox |
| Identification d’informations | Démontrée (montants) ; identité prometteuse (gen) | C8 `extract_all_amounts`, Qwen3/Phi |
| Attribution de rôles | Insuffisante seule | C8 déterministe (shortlist / abstention) |
| Interprétation générative | Prometteuse, sous seuils silencieux | Phi Q4, Qwen3-4B Q4 |
| Normalisation | **Démontrée — gain C14** | `coerce_num` / MoneyParser |
| Vérification / preuves | Prometteuse, dépendante du modèle | amount-in-text, C13 indep verify |
| Cohérence arithmétique | Soft gate utile | C8 `consistency_boost` |
| Contradictions / incertitudes | Machinerie prometteuse | statuts + abstention sur conflit |

**Non retenus :** MiniLM/logistic rôles, vote multi-gén naïf comme primaire, Qwen2.5-3B commercial.

Fichier : `results_c14/C14_CAPABILITY_MAP.json`.

---

## 3. Représentation commune et mécanismes

- Schéma IR multi-contributions : `C14_COMMON_IR.schema.json` + exemple `C14_IR_EXAMPLE.json`.
- Consolidation par champ (un conflit de total n’efface pas identité/lignes).
- Orchestrations expérimentées (`tooling/c14_composite_eval.py`) :
  - `det_only`, `phi_only`, `qwen_only`
  - `merge_vote` (systématique)
  - `conditional` (det d’abord, gen sur gaps)
  - `route_qwen_phi_guard` / `route_qwen_det_gate` (spécialisation + garde anti-silencieux)

Prédictions Phi/Qwen3 **réutilisées** (C12-R/C13) — pas de nouvelle campagne de modèles. Split : design n=8 / eval n=16.

---

## 4. Résultats comparatifs (protocole aligné `verify_total_only`)

### Totaux — n=24 complet

| Configuration | Exact. | Silencieux | Abstention | Rappel montants lignes | Appels gen moy. |
|---|---|---|---|---|---|
| det_only | 37,5 % | **0 %** | 62,5 % | 0,58 | 0 |
| phi_only | 83,3 % | 12,5 % | 4,2 % | 0,59 | 1 |
| **qwen_only (+ norme)** | **91,7 %** | **8,3 %** | 0 % | **0,97** | 1 |
| merge_vote | 70,8 % | 12,5 % | 16,7 % | 0,97 | ~7,7 |
| conditional | 70,8 % | 4,2 % | 25 % | 0,97 | ~1,9 |
| route_qwen_phi_guard | 66,7 % | **0 %** | 33,3 % | 0,97 | ~1,8 |
| route_qwen_det_gate | 75,0 % | 4,2 % | 20,8 % | 0,97 | 1 |

**Note normalisation :** sans `coerce_num`, Qwen3 C13 = 83,3 % / 16,7 % silencieux (2 totaux string scorés silencieux). La normalisation récupère 2/24 — capacité complémentaire réelle, pas un nouveau modèle.

### Eval indépendant n=16 (docs[8:24])

| Configuration | Exact. | Silencieux | Abstention |
|---|---|---|---|
| qwen_only | 93,8 % | 6,3 % | 0 % |
| phi_only | 75,0 % | 18,8 % | 6,3 % |
| conditional | 62,5 % | 6,3 % | 31,3 % |
| merge_vote | 56,3 % | 18,8 % | 25 % |
| route_qwen_phi_guard | 56,3 % | **0 %** | 43,8 % |
| route_qwen_det_gate | 68,8 % | **0 %** | 31,3 % |

### Identité (n=24, qwen_only / routes Qwen)

Merchant / date / référence : **100 %** (Phi : 95,8 / 95,8 / 79,2 %).

---

## 5. Apports et dégradations

1. **Le système composite ne dépasse pas** la meilleure technologie individuelle sur les totaux (`qwen_only`).  
2. **Merge / conditional naïfs dégradent** l’exactitude totale (sur-abstention ou mauvais arbitrage).  
3. **Gardes Phi/det** peuvent amener les silencieux à **0 %** sur l’eval, au prix d’abstentions élevées et d’une exactitude inférieure — **pas** un succès conjoint couverture+exactitude+fiabilité.  
4. **Complémentarité démontrée :**  
   - Normalisation ↔ récupération de corrects ;  
   - Qwen3 ↔ lignes + identité ;  
   - Det ↔ abstention sans silencieux (faible couverture) ;  
   - Garde multi-source ↔ conversion silencieux→abstention.  
5. Consolidation : **préserve** les champs non conflictuels ; **ne résout pas** durablement les conflits de rôle monétaire mieux qu’un seul modèle compétent.

---

## 6. Matériel

- Motorola : **absent** (ADB vide) — pas de re-mesure Android C14 ; coûts gen = proxies PC C13 (~41–45 s/doc).  
- Orchestration conditionnelle vs merge : **économie nette d’appels gen** (~1,9 vs ~7,7 sur eval) sans gagner en exactitude vs `qwen_only`.  
- Stockage si rétention Phi+Qwen3 Q4 ≈ **4,7 Go** ; un seul modèle Qwen3 ≈ **2,4 Go**. Pas d’obligation de co-résidence mémoire (chargement séquentiel possible).  
- Autonomie hors ligne : inchangée (local).

---

## 7. Juridique / commercial / corpus

- Registre : `C14_TECH_COMMERCIAL_REGISTRY.json` (combinaison MIT+Apache+PdfBox admissible sous **réserve prétrain**).  
- Qwen2.5-3B toujours hors commercial sans Alibaba.  
- Corpus réel FCC C13 : non réutilisé en génératif C14 ; ATI exclu.  
- Résultats synthétiques ≠ preuve de généralisation commerciale.

---

## 8. Réponses stratégiques

1. **Capacités exploitables indépendamment des insuffisances :** normalisation ; identité merchant/date/réf (Qwen3, synthétique) ; couverture lignes (Qwen3) ; détection d’incertitude/abstention (det, gardes).  
2. **Complémentarité démontrée :** norme + Qwen3 ; Qwen3 lignes/identité vs Phi totaux historiques ; gardes anti-silencieux. **Pas** de fusion magique multi-LLM.  
3. **Composite > individuels ?** **Non** sur totaux. Oui seulement sur des métriques partielles (silencieux→0 via abstention ; lignes via Qwen dans les routes).  
4. **Consolidation :** préserve le fiable par champ ; résout peu les contradictions de total autrement que par abstention.  
5. **Orchestration conditionnelle :** réduit les coûts vs merge ; **ne** maintient **pas** la fiabilité du meilleur individuel.  
6. **Catégories ≥ seuils (synthétique, n=24, qwen_only+norme) :** identité et lignes largement au-dessus ; totaux **exactitude ≥90 %** mais **silencieux 8,3 % > 1 %**.  
7. **Insuffisantes :** totaux (silencieux) ; taxes/relations (annotations insuffisantes) ; généralisation réelle.  
8. **Trajectoire matérielle/commerciale :** un Qwen3 Q4 local est crédible matériellement ; combinaison juridique des poids retenus OK sous réserve prétrain ; **pas** de trajectoire complète aux seuils silencieux.  
9. **Qualification indépendante future possible :** extraction d’identité/lignes assistée ; normalisation ; couche d’abstention — **sous mandat séparé**, hors auto-interprétation globale.  
10. **Orientation :** ne pas engager l’interprétation documentaire automatique **complète** dans le périmètre actif V5 ; conserver le labo et les capacités partielles démontrées.

---

## 9. Décision

### Système documentaire complet (interprétation automatique globale)

**C — Report recommandé** hors périmètre actif V5.

Motifs : silencieux des totaux non ramenés à ≤1 % sans collapse d’exactitude/couverture ; composite n’améliore pas le meilleur individuel ; pas de preuve sur documents réels maîtrisés.

### Capacités individuelles / partielles

**B — Viabilité conditionnelle** (lab / éventuelle exploitation future **non engagée**) pour : normalisation, identité et lignes sous Qwen3 sur synthétique, mécanismes d’abstention. Conditions : validation sur corpus réel qualifié, UX d’abstention, arbitrage stockage/latence, réserve prétrain.

Ne pas déclarer le système entier viable sur ces seules bases.

**Aucun cycle suivant automatiquement.**

---

## 10. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c14-orchestration-consolidation-informationnelle.md` |
| Script | `tooling/c14_composite_eval.py` |
| Cartographie | `results_c14/C14_CAPABILITY_MAP.json` |
| Résumés / détails | `C14_SUMMARY.json`, `C14_DETAIL_*.json` |
| IR | `C14_COMMON_IR.schema.json`, `C14_IR_EXAMPLE.json` |
| Registre | `C14_TECH_COMMERCIAL_REGISTRY.json` |

---

## Verdict final

**C — Report du système complet** d’interprétation automatique dans le périmètre actif V5, avec **préservation explicite** des capacités partielles conditionnelles (B). Mandat C14 **terminé**.
