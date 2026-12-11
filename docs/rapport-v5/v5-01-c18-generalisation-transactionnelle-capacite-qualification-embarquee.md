# V5-01-C18 — Généralisation transactionnelle, capacité documentaire et qualification embarquée

**Cycle :** V5-01-C18  
**Date :** 2026-12-10  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Orientation :** B — poursuite recherche, **sans** intégration produit  
**Périmètre :** Laboratoire V5-01 (aucun commit / push / fusion)

---

## 1. Mission

Maturer le moteur documentaire composite selon trois axes : fiabilité informationnelle, généralisation réelle, viabilité matérielle locale — avec mobilisation **proportionnée** de l’intelligence générative.

Références préservées : C16 (n=96 → 99,0 % / 1,04 % silencieux) et C17 (hors C10 n=17 → 94,1 % / 5,9 %).

---

## 2. Corpus réel

| Source | Statut C18 |
|---|---|
| Nouveau pack retail propriétaire | **Non fourni** (`owner_pending` vide) |
| ATI (`owner_pack` / `owner_pack_c3`) | **Toujours exclu du génératif** sans réautorisation — demande `C18_OWNER_REQUEST.md` |
| FCC (recherche avec réserve) | Réévalué (contexte / segmentation) |
| HF Apache + lab démos | Réutilisés |

**Pas de démonstration de généralisation retail Inventory-type** dans ce cycle. Les autres expérimentations ont été poursuivies.

---

## 3. Enrichissement transactionnel C18

Module : `tooling/c18_transactional.py` (distinct de C16 figé).

| Catégorie | Mécanisme |
|---|---|
| Espèces / monnaie | rôles `cash_tendered`, `change` ; resolve tender→purchase total |
| Total partiel | `Total partiel` / `partial total` → subtotal |
| Weak vs unique strong | bascule ou abstention si multi-strong |
| Canal multi-rôles | cash, change, taxes, soldes |

### Résultats (mêmes prédicats génératifs, resolve seul)

| Ensemble | C16 | C18 | Dégradations |
|---|---|---|---|
| C16 indep n=96 | 99,0 % / 1,04 % sil. | **100 % / 0 %** | 0 (t0398 corrigé) |
| C17 transfert n=17 | 94,1 % / 5,9 % | **100 % / 0 %** | 0 (hf_synrec_010 corrigé) |

Corrects C16 **préservés**. Ambiguïtés t0398 et tender/SUMME mieux résolues **sans retuning lexical ad hoc seul** (rôles + relations).

---

## 4. Diagnostic des coûts

Mesures PC (`llama-cli`, CPU, 6 threads, ngl=0) — document court lab_demo :

| Condition | Wall |
|---|---:|
| `n_predict=1` (≈ charge + prefill) | **46 s** |
| `n_predict=200` | **199 s** |
| Décode additionnel | ≈ **153 s** (~1,2 tok/s en CLI concurrent) |
| Resolve / catalog | **≪ 0,1 s** |

**Goulots (ordre) :**

1. **Décodage autorégressif** (domine dès que la sortie JSON est longue).  
2. **Rechargement du modèle à chaque processus** `llama-cli` (pattern C16/C17).  
3. **Prefill** (croissant avec la longueur / le ctx).  
4. Resolve déterministe — négligeable.

**Serveur chaud** (`llama-server`, modèle résident) :

| Requête | Wall | Prefill | Décode |
|---|---:|---:|---:|
| 1ʳᵉ (cache vide) | 44,5 s | 10,4 s (324 tok, ~31 tok/s) | 34,0 s (~5,8 tok/s) |
| 2ᵉ (prompt caché) | 34,2 s | 0,2 s | 33,9 s |

Gain principal du warm : éliminer le reload + prefill répété ; le décode reste le plafond.

Android C17/C18 : ~205–270 s/doc à froid (processus par document), resolve NDK ~0,1 s. USB alimenté.

Détail : `C18_COST_PROFILE_PC.json`, `C18_WARM_SERVER.json`.

---

## 5. Stratégies d’orchestration

| Stratégie | n | Acc. total | Silencieux | Coût |
|---|---:|---:|---:|---|
| Déterministe seul | 18 | 44 % | **0 %** | ~0,005 s (10 abstentions) |
| C16 gen+resolve | 6 | 67 % | 33 % | ~253 s |
| Gen + **C18** resolve | 6 | **100 %** | **0 %** | ~253 s |
| Adaptative v2 (total) | 6 | **100 %** | **0 %** | **~59 s** ; **0,33** appels gen |

Sur 6 documents prioritaires, 4 totaux qualifiés **sans** génération (unique strong / tender). La génération reste nécessaire pour marchand/lignes/ambiguïtés — non mesurée ici comme second passage ciblé.

---

## 6. Documents longs

FCC :

| Mode | Résultat |
|---|---|
| ctx 2048 plein | Overflow (~2119+ tokens) ; resolve seul peut encore récupérer le total |
| Segment tête+queue @2048 | Gen OK ; totaux corrects |
| ctx 4096 | Doc1 OK ; doc2 encore overflow |
| ctx 8192 | **Les deux** OK en plein texte |

La limite 2048 était **configurationnelle**, non une borne intrinsèque du modèle. Segmentation utile ; ctx plus grand coûteux (~300–450 s).

---

## 7. Android — pipeline et parité

- Source texte **sur appareil** → accès local → gen `llama-cli` → resolve **NDK C18**.  
- n=4 : base 3 corrects + 1 silencieux (tender) ; **NDK C18 : 4/4** ; aligné scoring Python C18.  
- Bug parse montants EU (dernier chiffre) corrigé dans `c18_resolve_android.c`.  
- Température 28→31 °C ; batterie 56→55 % (USB).  
- Parité : C18 NDK ≈ C18 Python sur les cas exercés ; C16 NDK historique restait sous-ensemble.

---

## 8. Objectifs de performance proposés

Voir `C18_PERF_OBJECTIVES.json` — indicatifs, non SLA produit :

- Reçu court PC **chaud** : 5–15 s (skip-gen ou gen courte).  
- Android froid actuel ~200 s : non satisfaisant ; viser warm + skip-gen.  
- Long : ctx adaptatif ou segment plutôt que 8192 systématique.

---

## 9. Questions de clôture (synthèse)

1. **Réels acquis :** aucun nouveau retail ; FCC/HF/démos seulement.  
2. **Avant adaptation :** C17 inchangé ; C18 resolve améliore offline.  
3. **Transaction :** oui — tender, partiel, weak/strong.  
4. **Ambiguïtés totaux :** t0398 et BAR/SUMME résolus.  
5. **Préservation :** oui (0 dégradation sur n=96 et n=17).  
6–7. **Coûts / goulots :** décode + reload modèle.  
8. **Sans gen :** ~44 % totaux sur n=18 det ; jusqu’à 4/6 en adaptatif v2.  
9. **Gen nécessaire :** ambiguïtés multi-strong, absences de total labellisé, marchand/lignes.  
10–11. **Ciblée / adaptative :** bénéfice démontré sur totaux (latence ↓, qualité tenue).  
12. **Gains :** warm −reload ; adaptatif −67 % wall sur sous-ensemble ; C18 resolve 0 s ajoutés.  
13. **Capacité :** courts OK ; longs via ctx≥4k–8k ou segment.  
14. **Ctx/segment :** bénéfices démontrés.  
15. **Pipeline Android document→résultat :** oui (texte local).  
16. **Parité PC–Android :** bonne sur C18 resolve pour n=4.  
17. **Compromis :** C18 plus fiable sur totaux ; perf encore limitée par décode CPU.  
18. **Objectifs :** `C18_PERF_OBJECTIVES.json`.  
19. **Obstacles :** corpus retail ; warm Android ; Qwen3 prétrain ; énergie hors USB.  
20. **Trajectoire :** autoriser corpus réel → figer C18 → warm server Android → gen ciblée marchand/lignes → stats.

---

## 10. Conclusions séparées

| Axe | Verdict |
|---|---|
| Maturité informationnelle (totaux) | **En hausse** — C18 close les silencieux connus sans dégrader |
| Compréhension transactionnelle | **Progression démontrée** (règlement vs coût) |
| Généralisation réelle retail | **Non démontrée** (obstacle documentaire) |
| Orchestration | **Prometteuse** — adaptatif v2 mesuré |
| Capacité documentaire | **Élargie** (ctx/segment) |
| Perf PC | **Diagnostiquée** ; warm utile ; décode = plafond |
| Perf Android | **Fonctionnelle mais lente** à froid |
| Moteur embarqué | **Mature pour lab** (gen+resolve C18) |
| Viabilité matérielle | **Partielle** — OK technique, budgets temps à améliorer |
| Suffisance statistique | **Non** pour ≤1 % hors synthétique représentatif |
| Qualification commerciale | **Inchangée** — réserve Qwen3 |
| Poursuite recherche | **Justifiée** |

---

## 11. Livrables principaux

- `results_c18/refs/` (C16/C17)  
- `tooling/c18_transactional.py`, `c18_strategy_eval.py`, `c18_cost_profile.py`, `c18_context_long.py`, `c18_android_pipeline.py`, `c18_resolve_android.c`  
- `C18_ON_C16_INDEP_OFFLINE.json`, `C18_STRATEGY_SUMMARY.json`, `C18_COST_PROFILE_PC.json`, `C18_WARM_SERVER.json`, `C18_LONG_CONTEXT.json`, `C18_ANDROID_PIPELINE.json`, `C18_CAPABILITY_MAP.json`, `C18_PERF_OBJECTIVES.json`, `C18_LEGAL_COMMERCIAL_REGISTRY.json`, `C18_OWNER_REQUEST.md`  
- Ce rapport

---

**Fin du mandat C18.** Attendre la décision du propriétaire (corpus réel / ATI / énergie hors USB) avant tout nouveau cycle.
