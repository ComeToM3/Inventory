# V5-01-C12-R — Complément de qualification générative et matérielle

**Date :** 9 décembre 2026  
**Nature :** complément expérimental ciblé de C12 — **pas** un nouveau cycle d’amélioration algorithmique  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`  
**Appareil :** Motorola moto g24 power 8 Go via **ADB USB**  
**Garde-fous :** ATI exclu ; pas de fine-tune ; pas de nouveau générateur ; pas d’OCR/vision ; pas d’intégration Inventory ; aucun engagement financier ; pas de commit

---

## Verdict révisé

### **B — Viabilité conditionnelle** (renforcée, non artificielle)

C12-R **démontre une progression informationnelle significative** et l’embarquabilité de modèles >1.5B sur le G24 Power.  
Les seuils validés **≥ 90 % / ≤ 1 % silencieux** ne sont **pas atteints** sur l’échantillon complet n=24 pour la meilleure option **commercialement admissible** (Phi-3.5 MIT).

| Technologie | Contexte | Totaux natifs | Silencieux | Licence commerciale |
|---|---|---:|---:|---|
| Qwen2.5-1.5B (C12) | PC n=24 | 62,5 % | 25 % | Apache |
| **Qwen2.5-3B** | PC n=12 | **100 %** | **0 %** | **Recherche seule** (pas Apache) |
| Qwen2.5-3B Q4 | Android n=8* | 87,5 %† | 12,5 % | Recherche seule |
| **Phi-3.5-mini Q4** | Android **n=24** | **83,3 %** | **12,5 %** | **MIT** |
| Qwen3-4B-Instruct-2507 Q4 | Android n=8* | 87,5 % | 12,5 % | Apache |

\* n=8 = premiers IDs du protocole commun (comparaison directe C12).  
† après coercition numérique des chaînes.

**Pas A :** fiabilité satisfaisante aux seuils **non** démontrée sur n=24 commercialement admissible ; pas de docs réels ; réserve prétrain.  
**Pas C :** progression nette 0.5→1.5→3B / Phi ; exécution 3B–4B on-device prouvée ; famille MIT + Apache récente (Qwen3) disponibles.

---

## 1. Mission

Compléter les expérimentations manquantes de C12 pour déterminer si des génératifs locaux plus compétents offrent une trajectoire réaliste.

---

## 2. Correction licence Qwen2.5-3B

| Source | Affirmation |
|---|---|
| C11 | Research / clearance Alibaba — conditionnel payant |
| C12 (erreur) | Apache-2.0 / admissible commercial |
| **Officiel HF** | **Qwen RESEARCH LICENSE** (19 sept. 2024) — **non commercial** ; commercial ⇒ licence Alibaba |

Réf. : `https://huggingface.co/Qwen/Qwen2.5-3B-Instruct/blob/main/LICENSE`  
**C12-R :** admissible à la **recherche/évaluation** ; **non** commercialement qualifié sans licence Alibaba.  
Le GGUF dérivé reste soumis à la même restriction.

---

## 3. Obstacles d’exécution et contournements

| Obstacle C12 | Traitement C12-R |
|---|---|
| WDAC 4551 bloque llama.cpp Windows | **Non contourné** (pas de désactivation sécurité). Inférence GGUF via **Android** |
| Llama HF gated 401 | Documenté inaccessible transformers ; GGUF local non priorisé (Phi/Qwen3 suffisent) |
| ADB Wi‑Fi / verrouillage | **USB ADB** |
| Phi PC trop lent | Éval Phi **uniquement Android Q4** |

Distinction : échec d’exécution ≠ insuffisance informationnelle (ex. WDAC).

---

## 4. Protocole

- Mêmes IDs que C11/C12 (`C12R_EVAL_IDS.json`).  
- Corpus C10 synthétique ; ATI exclu.  
- Prompt figé C11 ; vérifieur C11 + variante total-only (diagnostic faux rejets conservé).  
- Approfondissement Phi : n=8 initial puis **n=16 held-out** (IDs [8:24]) → **n=24 complet**.

Limitation : **pas** de généralisation commerciale réelle (synthétique uniquement).

---

## 5. Résultats informationnels

### 5.1 Progression sur les 8 premiers IDs (comparaison directe)

| Modèle | Exact totaux | Silencieux | Commerçant |
|---|---:|---:|---:|
| Qwen2.5-0.5B PC (C12) | 3/8 (37,5 %) | 3/8 | 5/8 |
| Qwen2.5-1.5B PC (C12) | 5/8 (62,5 %) | 2/8 | 7/8 |
| Qwen2.5-3B Q4 Android | 7/8 (87,5 %)† | 1/8 | 8/8 |
| Phi-3.5 Q4 Android | **8/8 (100 %)** | **0** | 8/8 |
| Qwen3-4B Q4 Android | 7/8 (87,5 %) | 1/8 | 8/8 |

### 5.2 Qwen2.5-3B PC fp32 (n=12) — plafond recherche

| Indicateur | Valeur |
|---|---|
| Totaux natifs exacts | **12/12 (100 %)** |
| Silencieux | **0/12 (0 %)** |
| Commerçant | 10/12 (83,3 %) |
| Date / référence / JSON | 12/12 |
| IC Wilson acc. | [75,8 % ; 100 %] |
| Temps moyen | ~390 s / doc (CPU) |
| Statut commercial | **Non qualifié** (licence recherche) |

Approche les seuils sur cet échantillon, mais **n faible** (borne inf. Wilson < 90 %) et **interdit commercialement** sans licence Alibaba.

### 5.3 Phi-3.5-mini Q4 Android — meilleure option commercialement admissible embarquée

| Segment | n | Exact totaux | Silencieux | Commerçant |
|---|---:|---:|---:|---:|
| Initial (mêmes 8) | 8 | 100 % | 0 % | 100 % |
| Held-out deepen | 16 | 75 % | 18,8 % | 93,8 % |
| **Complet** | **24** | **83,3 %** (20/24) | **12,5 %** (3/24) | **95,8 %** |

| Autres (n=24) | Taux |
|---|---:|
| Date | 95,8 % |
| Référence | 79,2 % |
| JSON | 95,8 % |
| IC Wilson acc. totaux | [64,2 % ; 93,3 %] |
| Latence moyenne deepen | ~288 s / doc |
| Batterie (deepen) | ~24 % → 18 % |

**Sous** 90 % / 1 % sur n=24. L’échantillon initial n=8 **surestimait** la généralisation.

### 5.4 Qwen3-4B-Instruct-2507 Q4 Android (n=8)

Apache-2.0 ; 7/8 totaux, 1 silencieux, 8/8 méta (commerçant/date/réf.) ; ~232 s/doc.  
Potentiel comparable à Qwen2.5-3B Q4 sur n=8 ; **non** étendu à n=24 dans C12-R (priorité Phi deepen).

### 5.5 Natives vs vérification

Le vérifieur C11 continue de rejeter des totaux natifs corrects lorsque d’autres champs sont non supportés (ex. PC 3B : 12/12 natifs → 6/12 après règle C11 ; total-only 11/12).  
Les taux ci-dessus rapportent surtout les **performances natives** (et coercition de types numériques).

---

## 6. Matériel Android

| Config | Stockage | Exécution G24 | Mur moyen | Notes |
|---|---:|---|---:|---|
| Qwen2.5-3B Q4 | ~2,0 Go | **Oui** | 121 s | Recherche only |
| Phi-3.5 Q4 | ~2,3 Go | **Oui** n=24 | ~250–290 s | MIT ; stable |
| Qwen3-4B Q4 | ~2,5 Go | **Oui** n=8 | 232 s | Apache |

Inférence **intégralement on-device** (llama.cpp b13083). PC = déploiement/collecte uniquement.  
Modèles >1.5B : **faisables** sur 8 Go sans présumer d’incompatibilité.  
Pas de seuil matériel pour fiabilité ≥90 %/≤1 % (seuils non atteints).

---

## 7. Multimodal

Critère stratégique inchangé : Phi-vision MIT et familles Qwen VL documentées ; **non expérimentés** (OCR/vision reportés).

---

## 8. Limites observées

1. **Informationnelles :** meilleur embarqué commercial (Phi) = 83 % / 12,5 % silencieux — sous seuils.  
2. **Juridiques :** meilleur plafond absolu mesuré (Qwen2.5-3B 12/12) **non commercial** sans Alibaba.  
3. **Statistiques :** n=8–12 peuvent tromper (Phi 8/8 → 20/24).  
4. **Données :** synthétique seulement.  
5. **Prétrain :** réserve permanente.  
6. **Latence mobile :** minutes/document — usage produit non validé.  
7. **Payant :** non testé (pas d’autorisation).

---

## 9. Questions de clôture

1. **Modèles plus compétents améliorent-ils ?**  
   **Oui.** Sur les 8 IDs communs : 37,5 % → 62,5 % → 87,5–100 %. Phi n=24 : 83 %.

2. **Atteint ou approche les objectifs ?**  
   **Approche** sur petits n / modèle recherche (3B PC 12/12).  
   **N’atteint pas** les seuils sur n=24 commercialement admissible (Phi 83 % / 12,5 % silencieux).

3. **Capacité embarquable sur Motorola ?**  
   Jusqu’à **Phi ~3.8B Q4** et **Qwen3-4B Q4** exécutés ; meilleure fiabilité mesurée n=24 : **Phi 83 %** totaux.

4. **Limitations restantes ?**  
   Principalement **informationnelles** (seuils) et **juridiques** (3B recherche ; prétrain). Matériel mid-range **largement levé** pour LLM texte Q4 ≤4B.

5. **Trajectoire crédible et proportionnée pour V5 ?**  
   **Conditionnelle.** Progression réelle et MIT/Apache embarquables. Sans corpus réel, sans résolution silencieux ≤1 %, et sans arbitrage licence 3B / poursuite Phi-Qwen3, le maintien dans le périmètre **actif** reste un **choix propriétaire** — pas une viabilité démontrée (A).

---

## 10. Décision

### B — obstacles précis

1. Porter Phi (ou Qwen3-4B) à **≤1 % silencieux** et **≥90 %** sur échantillon plus large **et** docs réels qualifiés.  
2. Ou obtenir **licence commerciale Alibaba** pour Qwen2.5-3B si on mise sur ce plafond.  
3. Accepter réserve **données de préentraînement**.  
4. Arbitrer latence mobile (minutes/doc) vs UX Inventory.  

Si disproportionné : **reporter** l’auto-interprétation hors périmètre actif V5, en conservant C1–C12-R.

**Aucun cycle suivant automatiquement recommandé.**

---

## 11. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c12r-complement-qualification-generative-materielle.md` |
| Registre | `results_c12r/C12R_TECH_COMMERCIAL_REGISTRY.json` |
| PC | `C12R_PC_SUMMARY.json`, `C12R_DETAIL_qwen25_3b_fp32.json` |
| Android | `C12R_ANDROID_qwen25_3b_q4.json`, `…_phi35_mini_q4.json`, `…_qwen3_4b_q4.json`, `…_phi35_mini_q4_deepen.json`, `C12R_PHI_FULL_SUMMARY.json` |
| Scripts | `tooling/c12r_eval.py` (+ runner C12 réutilisé) |

---

## Verdict final

**B — Viabilité conditionnelle renforcée.**  
Progression informationnelle démontrée ; 3B–4B embarqués sur G24 Power ; Phi MIT à **83 % / 12,5 %** sur n=24 synthétique ; Qwen2.5-3B à **100 %** totaux sur n=12 mais **hors commercial** sans Alibaba. Seuils V5-01 **non satisfaits**. Aucun engagement de cycle, dépense ou intégration.

Mandat C12-R **terminé**.
