# V5-01-C13 — Interprétation générative fondée sur les preuves et qualification de la fiabilité informationnelle

**Cycle :** V5-01-C13  
**Date :** 2026-12-09  
**Statut :** Mandat terminé — en attente de décision propriétaire  
**Périmètre :** Laboratoire V5-01 uniquement (aucun engagement produit, V5-02/03, commit ou intégration Inventory)

---

## 1. Mission et point de départ

Déterminer si une intelligence générative locale, associée à justification documentaire et vérification informationnelle, peut atteindre une fiabilité compatible avec Inventory V5.

Acquis C12-R repris : Phi-3.5-mini Q4 Android n=24 → **83,3 %** exactitude stricte / **12,5 %** erreurs silencieuses ; Qwen3-4B n=8 prometteur ; objectifs **≥90 %** / **≤1 %** silencieux inchangés.

---

## 2. Complétion Qwen3-4B (n=24) vs Phi

| Métrique (totaux) | Phi-3.5-mini Q4 | Qwen3-4B-Instruct-2507 Q4 |
|---|---|---|
| n | 24 (Android C12-R) | 8 Android + 16 PC llama-cli (mêmes poids GGUF) |
| Exactitude stricte | **83,3 %** (20/24) | **83,3 %** (20/24) |
| Erreurs silencieuses | **12,5 %** (3/24) | **16,7 %** (4/24) |
| Abstention | 4,2 % (1/24) | 0 % |
| Merchant / date / réf. | 95,8 % / 95,8 % / 79,2 % | **100 % / 100 % / 100 %** |
| Rappel montants lignes (moy.) | 0,57 | **0,97** |
| Latence | ~4 min/doc Android | ~232 s/doc Android (n=8) ; **~41 s/doc PC** deepen |

**Verdict comparatif :** pas de vainqueur unique. **Phi** reste préférable sur le critère silencieux (totaux) et licence MIT. **Qwen3** domine couverture lignes et champs d’identité, licence Apache-2.0, mais plus d’erreurs silencieuses sur les totaux. Les deux restent sous les seuils V5-01.

Ressources : `results_c13/C13_PC_QWEN3_LLAMACLI_deepen.json`, `C13_MULTIFIELD_COMPARE.json`, `C13_PHI_VS_QWEN3_N8.json`.

---

## 3. Interprétation fondée sur les preuves + vérification (A/B/C)

Protocole holdout docs[8:16] (n=8), indépendant des 8 premiers IDs de sélection C12.

### 3.1 Qwen2.5-1.5B (PC transformers) — rescoring post-correction evidence-list

| Condition | Exact. totale | Silencieux | Abstention | Latence moy. |
|---|---|---|---|---|
| A native | 50 % | 37,5 % | 12,5 % | ~114 s |
| B evidence | **25 %** | **75 %** | 0 % | ~245 s |
| C evidence+verify | 25 % | 62,5 % | 12,5 % | ~227 s |

Quotes retrouvables ~97 %. **Sur 1.5B, les preuves dégradent** exactitude et couverture lignes.

### 3.2 Phi-3.5-mini Q4 (PC llama-cli) — même holdout

| Condition | Exact. totale | Silencieux | Abstention | Latence moy. | Lignes (couv. montants) |
|---|---|---|---|---|---|
| A native | 37,5 % (3/8) | 37,5 % | 25 % | ~45 s | 0,41 |
| B evidence | **62,5 %** (5/8) | **12,5 %** | 25 % | ~89 s | 0,38 |
| C evidence+verify | **62,5 %** (5/8) | **0 %** | 37,5 % | ~89 s | 0,38 |

Vérificateur indépendant (existence de citation + indices de rôle légers, décision par champ) : **0 rejet de champ correct** ; **1 incorrect détecté** ; quotes OK 100 % sur champs scorés ; ~2× coût temporel vs native.

**Lecture :** sur Phi, preuves **améliorent** exactitude et réduisent les silencieux ; la vérification **élimine les silencieux restants** en les convertissant surtout en abstentions, sans massacrer les corrects conservés. Ce n’est **pas** encore un succès conjoint couverture+exactitude+fiabilité aux seuils (62,5 % << 90 % ; abstention élevée). Effet **dépendant du modèle** (opposé sur 1.5B).

Baseline native PC Phi sur ce holdout (37,5 %) est **plus faible** que le deepen Android C12-R sur les mêmes IDs (~75 %) — écart d’hôte/template possible ; les deltas A→B→C restent valides **à protocole PC constant**.

---

## 4. Catégories informationnelles (Inventory)

Référence : annotations synthétiques C10 / protocole C12. Mesures n=24 natives :

| Catégorie | Phi | Qwen3 | Fiabilité de la référence |
|---|---|---|---|
| Émetteur (merchant) | 95,8 % | 100 % | bonne |
| Dates | 95,8 % | 100 % | bonne |
| Références | 79,2 % | 100 % | bonne |
| Total document | 83,3 % | 83,3 % | bonne (rôle total vs autres montants = point faible) |
| Lignes — libellés | ~0,94 rappel | **1,0** | acceptable |
| Lignes — qté / PU / montant | 0,80 / 0,67 / 0,57 | 0,84 / 0,91 / **0,97** | acceptable |
| Taxes / remises | **non mesurable** (0 doc gold taxes dans l’échantillon scoré) | idem | **annotation insuffisante** |
| Relations de rôles (total vs sous-total vs acompte) | indirect via silencieux | idem | **non annoté de façon fiable** |
| Absences / ambiguïtés | partiel (abstentions modèle) | partiel | **partiel** |

Le total n’est plus l’unique indicateur ; il reste le goulot d’étranglement de fiabilité (silencieux).

---

## 5. Corpus réel maîtrisé (démarrage)

- **ATI :** exclu des expériences génératives C13.
- **Ingest concret :** 2 factures publicitaires FCC (public inspection), PDF + texte + annotations draft (`experiments/v5_01_lab/assets/corpus/c13_real_mastered/`).
- **Droits :** accès public inspection OK pour conservation lab / évaluation recherche **avec réserve** ; **pas** de redistribution commerciale ni d’apprentissage ; contenu commercial (Comcast etc.) — registre détaillé dans `C13_REAL_CORPUS_LEGAL_REGISTRY.json`.
- **Non représentatif** du retail Inventory ; **aucune** eval générative C13 sur ces docs.
- Généralisation commerciale réelle : **non démontrée**.

---

## 6. Matériel

- Motorola : **non reconnecté** pendant le deepen C13 (ADB vide). Exécutabilité Qwen3/Phi Q4 déjà prouvée C12-R.
- PC : llama-cli Windows opérationnel (blocage WDAC antérieur levé pour ce binaire). Deepen Qwen3 ~41 s/doc ; preuves Phi ~89 s/doc.
- Evidence ≈ **2×** latence. Sur mobile historique (~4 min/doc native), une approche preuves serait difficilement acceptable sans optimisation majeure.
- Mesures thermiques Android non reprises (appareil absent).

---

## 7. Qualification commerciale

- Phi MIT / Qwen3 Apache : poids admissibles **sous réserve permanente des données de préentraînement**.
- Qwen2.5-3B : inchangé — research / hors commercial sans Alibaba.
- Runtime llama.cpp : OK lab PC+Android.
- Corpus FCC : eval recherche seulement.
- Aucune dépense ni engagement contractuel.

---

## 8. Réponses stratégiques

1. **Qwen3 vs Phi ?** Égalité sur totaux (83,3 %) ; Phi meilleur silencieux ; Qwen3 meilleur lignes/identité/Apache. Potentiel suite : **les deux**, selon priorité (fiabilité totaux vs couverture lignes).
2. **Preuves améliorent-elles ?** **Oui sur Phi holdout** ; **non sur Qwen2.5-1.5B**. Pas d’effet universel.
3. **Vérification réduit-elle les silencieux sans perte excessive ?** **Oui sur Phi** (silencieux 12,5 %→0 %, 0 rejet de correct, +abstention). Insuffisant seul pour les seuils.
4. **90 % / 1 % ?** **Non atteints.** Sur n=24, toujours ~83 % / 12–17 %. Holdout preuves Phi : 62,5 % / 0 % silencieux — exactitude non rapprochée des 90 %.
5. **Catégories maîtrisées ?** Identité/dates/réfs souvent solides (surtout Qwen3) ; totaux et rôles monétaires **non maîtrisés** au niveau exigé ; taxes **non évaluables** ici.
6. **Viable Motorola ?** Native oui (C12-R). Preuves+vérif : coût ~2× — **douteux** sans reprise mobile mesurée.
7. **Généralisation docs réels ?** **Non.** Corpus démarré (n=2 FCC) sans eval générative.
8. **Obstacles juridiques ?** Réserve prétrain ; FCC sans redistribution/train ; ATI exclu ; pack retail propriétaire non autorisé ; 3B Qwen research.
9. **Trajectoire pour garder l’auto-interprétation dans le périmètre actif V5 ?** Progression réelle mais **disproportionnée** face aux seuils, au silence ≤1 %, au corpus réel et au coût embarqué. Pas de prochaine étape proportionnée évidente sans relâcher les objectifs (interdit) ou sans moyens nouveaux (docs retail maîtrisés, autre approche).

---

## 9. Décision

### C — Report recommandé

Reporter l’interprétation documentaire automatique hors du **périmètre actif** d’Inventory V5, en **conservant** le laboratoire et les acquis C1–C13 (modèles, protocoles A/B/C, registre droits, corpus FCC démarré).

**Motifs (preuves, non hypothèses) :**

1. Seuils **90 % / 1 %** non atteints sur n=24 commercialement admissibles.  
2. Preuves+vérif aident Phi sur un holdout, mais **loin** des seuils et **non généralisées** (effet inverse sur 1.5B ; pas de docs réels).  
3. Généralisation réelle **absente**.  
4. Coût preuves incompatible a priori avec une UX mobile réaliste aux latences actuelles.

Un verdict B exigerait d’invoquer des améliorations non démontrées — exclu par le mandat.

**Aucun cycle suivant automatiquement.** Toute reprise = nouveau mandat propriétaire explicite.

---

## 10. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c13-interpretation-generative-preuves-fiabilite-informationnelle.md` |
| Qwen3 n=24 | `results_c13/C13_PC_QWEN3_LLAMACLI_deepen.json` |
| Multi-champs | `results_c13/C13_MULTIFIELD_COMPARE.json` |
| Preuves 1.5B | `C13_EVIDENCE_SUMMARY_RESCORD.json`, `C13_DETAIL_qwen25_1_5b_*` |
| Preuves Phi | `C13_EVIDENCE_SUMMARY_phi35_q4.json`, `C13_DETAIL_phi35_q4_*` |
| Paquet comparatif | `C13_COMPARATIVE_PACKET.json` |
| Corpus réel | `assets/corpus/c13_real_mastered/` |
| Registre droits | `C13_REAL_CORPUS_LEGAL_REGISTRY.json` |
| Registre techno | `C13_TECH_COMMERCIAL_REGISTRY.json` |
| Scripts | `tooling/c13_*.py` |

---

## Verdict final

**C — Report recommandé.**  
Fiabilité informationnelle insuffisante pour le périmètre actif V5 malgré faisabilité matérielle locale et gain directionnel preuves+vérif sur Phi. Mandat C13 **terminé**. Attendre la décision du propriétaire.
