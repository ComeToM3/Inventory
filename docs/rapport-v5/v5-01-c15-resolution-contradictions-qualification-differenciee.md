# V5-01-C15 — Résolution ciblée des contradictions et qualification informationnelle différenciée

**Cycle :** V5-01-C15  
**Date :** 2026-12-09  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Périmètre :** Laboratoire V5-01 uniquement

---

## 1. Mission et référence

Poursuivre le système composite en ciblant la **résolution active** des contradictions et la **qualification différenciée** des catégories Inventory.

Référence C14 conservée : **Qwen3-4B-Instruct-2507 Q4 + normalisation** (91,7 % / 8,3 % silencieux sur n=24 de référence).

---

## 2. Caractérisation des erreurs résiduelles

Sur la référence C14 (n=24), **2 silencieux** après normalisation :

| ID | Pred | Gold | Classe générale | Présence gold / libellé fort |
|---|---|---|---|---|
| t0305 | 190,87 (= sous-total) | 189,10 (Grand total) | sous-total / weak Total pris pour total document | oui / oui |
| t0382 | 1221,87 (= total commande + TOTAL TAXES) | 1081,07 | double comptage taxes | oui / oui |

**Étape défaillante :** interprétation de **rôle monétaire**, non absence de la valeur, non normalisation.

**Faux rejets C14 :** les gardes `route_*` / merge abstiennent des totaux Qwen déjà corrects (3–6 IDs) faute de résolution active — d’où perte de corrects.

Catégories générales (non règles ad hoc ID) : sous-total→total ; total+taxes ; dépôt/solde→total ; garde sans réparation.

Détail : `results_c15/C15_ERROR_CHARACTERIZATION.json`.

---

## 3. Mécanisme de résolution active (gelé avant eval indépendante)

`active_resolve_total` (déterministe, ~1 ms/doc) :

1. Catalogue des montants + rôles lexicaux EN/FR (fort total, sous-total, taxes, dépôt, solde, weak total).  
2. Si pred ≈ total fort + composante(s) taxe → **retenir le total fort** (corrige le double comptage).  
3. Si pred = sous-total et total fort distinct → **basculer vers le total fort**.  
4. Si pred = dépôt/solde et total fort distinct → basculer.  
5. Si pred hors texte → repli sur total fort unique / supporté, sinon abstention explicite.

Pas de second LLM. Configuration gelée : `C15_FROZEN_CONFIG.json`.

---

## 4. Résultats comparatifs

### 4.1 Jeu référence C14 (caractérisation / avant-après — pas preuve indépendante finale)

| | Exact. | Silencieux | Abstention |
|---|---|---|---|
| Qwen3+norme | 91,7 % (22/24) | 8,3 % | 0 % |
| **+ résolution active** | **100 % (24/24)** | **0 %** | 0 % |

Contribution : **22 corrects préservés**, **2 silencieux corrigés**, **0 rejet de correct**, **0 nouvelle erreur**.

### 4.2 Évaluation indépendante (C10 inédits, disjoints C11/C14, seed 20261209, n=24)

IDs : `C15_INDEP_IDS.json` (12 eval_struct + 6 wording + 6 probe).

| | Exact. | Silencieux | Abstention | Latence gen moy. |
|---|---|---|---|---|
| Qwen3+norme | 91,7 % (22/24) | 8,3 % | 0 % | ~40,5 s PC |
| **+ résolution** | **95,8 % (23/24)** | **4,2 % (1/24)** | 0 % | idem (+≪1 s) |

Contribution indep. : **22 préservés**, **1 corrigé** (t0344, même classe sous-total→fort), **1 silencieux restant** (t0332), **0 rejet de correct**.

**Silencieux restant t0332 :** gold = « Balance due » 263,37 ; pred = weak Total/sous-total 269,61. Le lexique gelé n’a pas traité ce cas comme total fort (lookahead `balance due` vs `$`). **Non retouché** sur ce jeu (indépendance). Classe générale : payable / balance-due vs weak Total.

IC Wilson silencieux 1/24 ≈ [0,7 % ; 20 %] — **n=24 ne démontre pas ≤1 %**.

---

## 5. Qualification différenciée (indépendant n=24, après résolution)

| Catégorie | Statut | Preuve |
|---|---|---|
| Émetteur | Prometteuse (100 % exact.) | synthétique indep. |
| Date | Prometteuse (100 %) | idem |
| Référence | Prometteuse (100 %) | idem |
| Lignes — libellés | Prometteuse (rappel/préc. ~1,0) | idem |
| Lignes — qté | Prometteuse (~0,92 / ~0,96) | idem |
| Lignes — PU / montant | Prometteuse (~0,98) | idem |
| Taxes (valeurs) | Prometteuse (rappel ~0,97) | gold rôle partiellement fiable |
| **Total document** | **Insuffisante vs ≤1 % silencieux** | 4,2 % silencieux ; n trop petit |
| Remises / dépôts | Partiel | métriques de présence |
| Relations complètes | Partiel | utilisées dans le résolveur seulement |
| Docs réels | Non évalué (génératif) | FCC C13 non réutilisé en gen |

Carte : `C15_CAPABILITY_MAP.json`.

---

## 6. Matériel et orchestration

- Résolveur conditionnel possible (n’intervenir que si pred total ∈ {sous-total, hors texte, dépôt, …}) — coût négligeable.  
- Motorola : **non connecté** ; gen mesurée PC (~30–52 s/doc).  
- Pas de modèle supplémentaire → stockage inchangé vs Qwen3 seul (~2,4 Go Q4).

---

## 7. Juridique / corpus

- Registre : `C15_TECH_COMMERCIAL_REGISTRY.json`.  
- Indépendant = synthétique C10 maîtrisé ; **≠ généralisation commerciale réelle**.  
- FCC / ATI / docs personnels : inchangés (pas de gen C15 sur FCC).

---

## 8. Capacités exploitables indépendamment (lab → éventuel futur mandat)

| Capacité | Fiabilité démontrée | Conditions / limites |
|---|---|---|
| Identité (émetteur, date, réf.) | 100 % sur 2×n=24 synth. | Pas de docs réels ; Qwen3 local |
| Lignes transactionnelles | Rappels élevés synth. | Association structurelle à valider sur réel |
| Normalisation | Gain C14 démontré | — |
| Résolution active de rôle total | Corrige sans rejeter les corrects (ensembles testés) | Couverture lexicale incomplète ; silencieux résiduels |
| Total ≤1 % silencieux | **Non** | Preuve insuffisante |

Pas d’intégration Inventory implicite.

---

## 9. Réponses de clôture

1. **Causes résiduelles C14 :** confusion de rôle (sous-total / total+taxes), valeur correcte présente et souvent libellée.  
2. **Rejets C14 :** gardes d’abstention sans réparation.  
3. **Résolution vs détection :** **oui**, correction active démontrée (2/2 sur ref. ; 1/2 sur indep.) sans LLM additionnel.  
4. **Infos déjà acquises :** catalogue montants + libellés / relations taxe–total utilisés pour corriger.  
5. **Amélioration conjointe ?** Sur indep. : exactitude ↑, silencieux ↓, couverture totaux maintenue (0 abstention ajoutée) — **oui directionnellement** ; seuils non atteints.  
6. **Maintien sur indep. ?** Gain se maintient partiellement (95,8 % / 4,2 %) ; pas 100 % / 0 %.  
7. **Catégories aux exigences avec preuve suffisante :** **aucune** pour le couple 90 %+ / ≤1 % silencieux sur totaux avec n et corpus actuels ; identité/lignes **prometteuses** synth. seulement.  
8. **Exploitables séparément :** identité, lignes, norme, résolveur de rôle (sous conditions).  
9. **Coûts / commercial :** +≪1 s CPU ; Apache Qwen3 + code lab ; réserve prétrain.  
10. **Trajectoire :** poursuivre en labo la couverture des classes de rôle restantes + corpus réel maîtrisé ; **ne pas** engager l’auto-interprétation globale V5 ; capacités partielles = option de mandat futur explicite.

---

## 10. Décision

### Système documentaire complet

**C — Report recommandé** hors périmètre actif V5 pour l’interprétation automatique globale.

Motifs : silencieux totaux encore **>1 %** en indep. ; n insuffisant pour certifier 1 % ; pas de preuve sur documents réels.

### Capacités différenciées

**B — Viabilité conditionnelle (lab)** pour identité, lignes, normalisation et résolution déterministe de certaines contradictions de total — **sans** qualification commerciale ni intégration.

Le report du système complet **n’implique pas** le rejet de ces capacités partielles.

**Aucun cycle suivant automatiquement.**

---

## 11. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c15-resolution-contradictions-qualification-differenciee.md` |
| Script | `tooling/c15_resolve_eval.py` |
| Erreurs | `C15_ERROR_CHARACTERIZATION.json` |
| Ref C14 ± resolve | `C15_C14SET_*.json` |
| Indépendant | `C15_INDEP_*.json` |
| Config gelée | `C15_FROZEN_CONFIG.json` |
| Capacités | `C15_CAPABILITY_MAP.json` |
| Registre | `C15_TECH_COMMERCIAL_REGISTRY.json` |

---

## Verdict final

**C — Report du système complet** ; **B conditionnel** pour capacités partielles synthétiques. Mandat C15 **terminé**.
