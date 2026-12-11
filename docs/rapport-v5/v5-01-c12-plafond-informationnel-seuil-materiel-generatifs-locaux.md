# V5-01-C12 — Plafond informationnel et seuil matériel des génératifs locaux

**Date :** 8 décembre 2026  
**Nature :** prolongation C11 — plafond informationnel + ressources matérielles ; **expérimentations PC et Android physiques exécutées** ; pas de fine-tune ; pas de nouvelle génération documentaire ; ATI exclu ; aucun engagement financier ; pas d’intégration Inventory ; pas de V5-02/V5-03/commit  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`  
**Appareil :** Motorola moto g24 power (USB ADB après instabilité Wi‑Fi / verrouillage)

---

## Verdict stratégique

### **B — Viabilité conditionnelle**

| Dimension | Preuve C12 |
|---|---|
| Plafond informationnel observé (PC, synthétique) | **Qwen2.5-1.5B** n=24 : totaux natifs **62,5 %** / silencieux **25 %** ; commerçant **79,2 %** |
| Seuils V5-01 (≥90 % / ≤1 %) | **Non atteints** |
| Exécution embarquée Moto G24 Power | **Démontrée** — llama.cpp aarch64 + GGUF Q4_K_M (0.5B et 1.5B) |
| Seuil matériel *pour fiabilité satisfaisante* | **Non établi** (aucune config n’atteint les seuils) |
| Vérifieur C11 | Rejets de totaux corrects = **protocole** (champs annexes non supportés), pas erreur du total natif |

**Pas A** : pas de fiabilité informationnelle satisfaisante.  
**Pas C** : trajectoire matérielle mid-range **physiquement prouvée** ; plafond multi-champs mesuré ; familles élargies explorées.

---

## 1. Mission

Deux questions distinctes :

1. Quel niveau de compréhension documentaire avec les génératifs locaux existants ?
2. Quelles ressources matérielles minimales pour une interprétation *suffisamment fiable* ?

Références : Blueprint V5 ; C1–C11.

---

## 2. Sélection technologique et qualification

Registre : `results_c12/C12_TECH_COMMERCIAL_REGISTRY.json`

| Technologie | Licence | Statut commercial | Exécuté C12 |
|---|---|---|---|
| Qwen2.5-0.5B-Instruct | Apache-2.0 | Poids admissibles (réserve prétrain) | **PC fp32 n=24** + **Android Q4 n=6** |
| Qwen2.5-1.5B-Instruct | Apache-2.0 | Idem | **PC fp32 n=24** + **Android Q4 n=4** |
| Qwen2.5-3B GGUF Q4 | Apache-2.0 | Idem | Téléchargé ; **non inféré** (après abort Phi) |
| Phi-3.5-mini | MIT | Poids MIT | Chargé PC (~15 Go) puis **abort** (CPU disproportionné) |
| Llama-3.2-1B | Community | Conditionnel | **Bloqué** HF gated 401 ; GGUF local présent |
| SDK on-device payants | Devis | Identifiés | **Non** (pas d’autorisation de dépense) |
| LLM cloud | — | Exclu | Non (non local) |

**Réserve permanente :** licence des poids ≠ droits établis sur les données de préentraînement.

---

## 3. Protocole

| Élément | Contenu |
|---|---|
| Éval | Mêmes IDs que C11 (`C11_EVAL_IDS` / `C12_EVAL_IDS`) |
| Données | C10 synthétique uniquement |
| ATI | Exclu |
| Prompt | Figé (contrat C11) |
| PC runtime | transformers CPU (llama.cpp Windows **bloqué WDAC 4551**) |
| Android | llama.cpp b13083 aarch64, GGUF Q4_K_M, inférence **on-device** |
| Vision / OCR | Non expérimentés |

Limitation : **pas** de corpus commercial réel sous droits → pas de preuve de généralisation commerciale.

---

## 4. Diagnostic vérifieur C11

Artefact : `C12_VERIFIER_DIAGNOSIS.json`

Sur Qwen 1.5B C11 (n=12) : **8** totaux natifs corrects → **3** retenus après vérifieur (**5 rejets**).

| Cause | Effectif |
|---|---:|
| Total correct présent, mais autres montants prédits non supportés par le texte (règle soft C11) | **4/5** |
| Total marqué absent / « halluciné » (format / parsing) | **1/5** |

**Conclusion :** les rejets viennent principalement du **protocole de vérification**, pas d’un total natif faux.  
Variante **total-only** (présence du total seul) : sur C12 0.5B, **0** faux rejet parmi les totaux natifs corrects ; sur 1.5B n=24, faux rejets C11 = **10**, total-only = **4**.

Performances natives et post-vérification sont **présentées séparément** ci-dessous. JSON valide ≠ compréhension.

---

## 5. Plafond informationnel (PC)

### 5.1 Qwen2.5-0.5B-Instruct fp32 (n=24)

| Indicateur | Taux | Effectifs |
|---|---:|---|
| JSON parseable | 95,8 % | 23/24 |
| Commerçant | 41,7 % | 10/24 |
| Date | 95,8 % | 23/24 |
| Référence | 62,5 % | 15/24 |
| Total natif exact | **25,0 %** | 6/24 |
| Total natif silencieux | **50,0 %** | 12/24 |
| Total natif abstention | 25,0 % | 6/24 |
| Total vérifié C11 exact | 12,5 % | 3/24 |
| Total-only exact | 25,0 % | 6/24 |
| Temps moyen | 75,9 s | — |

### 5.2 Qwen2.5-1.5B-Instruct fp32 (n=24) — **meilleur plafond observé**

| Indicateur | Taux | Effectifs |
|---|---:|---|
| JSON parseable | 87,5 % | 21/24 |
| Commerçant | **79,2 %** | 19/24 |
| Date / référence | 87,5 % | 21/24 |
| Total natif exact | **62,5 %** | 15/24 |
| Total natif silencieux | **25,0 %** | 6/24 |
| Total natif abstention | 12,5 % | 3/24 |
| Total vérifié C11 exact | 20,8 % | 5/24 |
| Total-only exact | 45,8 % | 11/24 |
| IC Wilson acc. native | [42,7 % ; 78,8 %] | — |
| Temps moyen | 130,6 s | — |

**Plafond C12 :** ~**62–63 %** totaux natifs / ~**25 %** silencieux sur synthétique maîtrisé — **sous** 90 % / 1 %.

### 5.3 Autres familles

| Tentative | Résultat |
|---|---|
| Llama-3.2-1B transformers | Échec auth HF (gated) |
| Phi-3.5-mini fp32 | Chargement OK (~15 Go) ; abort lab (latence CPU disproportionnée) |
| Qwen-3B | Non exécuté après abort Phi |
| Payant | Non mesuré |

---

## 6. Quantification et Android physique

### 6.1 PC

Comparaison GGUF Q4/Q8 **non mesurée sur PC** : binaires llama.cpp Windows bloqués par **WDAC (WinError 4551)**.

### 6.2 Caractérisation appareil (mesurée)

| Propriété | Valeur |
|---|---|
| Modèle | moto g24 power |
| Android | 14 |
| SoC | mt6768 (Helio G85) |
| ABI | arm64-v8a |
| RAM | **7978796 kB (~8 Go)** |
| Connexion lab | Wi‑Fi puis **USB** (verrouillage / ADB Wi‑Fi instable) |

### 6.3 Qwen2.5-0.5B Q4_K_M on-device (n=6)

| Mesure | Valeur |
|---|---|
| Runtime | llama.cpp b13083, CPU, `-ngl 0` |
| Stockage modèle | ~469 Mo |
| Mur moyen / doc | **47,4 s** (inclut rechargement modèle) |
| Génération observée | ~**12,6–12,7 tok/s** ; prompt ~35–36 tok/s |
| Totaux (coercition numérique) | **2/6** exact, 2 silencieux, 2 abstentions |
| Commerçant | **6/6** |
| Batterie | 18 → 17 % ; temp. 26,0 → 27,0 °C |
| Hors ligne | Oui (fichiers locaux) |

### 6.4 Qwen2.5-1.5B Q4_K_M on-device USB (n=4)

| Mesure | Valeur |
|---|---|
| Stockage modèle | ~1,1 Go |
| Mur moyen / doc | **63,8 s** |
| Totaux (coercition) | **3/4** exact, 1 silencieux |
| Commerçant | 3/4 (1 échec) |
| Batterie | 20 → 19 % (USB powered) |

**n faible** → potentiel matériel démontré, **≠** qualification informationnelle définitive sur mobile.

### 6.5 Quantification : effet

Sur Android, Q4_K_M **permet l’exécution** 0.5B/1.5B sur G24 Power 8 Go.  
Sans baseline fp32 on-device ni GGUF PC, on **ne quantifie pas** la dégradation informationnelle due à la seule quantification. Les totaux Android 1.5B Q4 (3/4 coercés) restent **compatibles** avec le potentiel PC, sur échantillon réduit.

---

## 7. Potentiel multimodal (documenté, non expérimenté)

Inchangé stratégiquement vs C11 : famille Qwen2.5-VL / Phi-vision documentées ; OCR/vision **hors** C12.  
Sur G24 Power, un VL 3B+ reste **estimé** défavorable (mémoire/énergie) — non mesuré.

---

## 8. Seuil matériel

| Question | Réponse C12 |
|---|---|
| Meilleure capacité informationnelle | Qwen2.5-1.5B PC : **62,5 %** totaux / **25 %** silencieux (n=24) |
| Config minimale *fiable aux seuils* | **Aucune** observée |
| Meilleure config exécutée sur Motorola | **1.5B Q4** (n=4) et **0.5B Q4** (n=6) via llama.cpp |
| Compromis | 0.5B plus léger/rapide ; 1.5B meilleur plafond PC ; les deux tournent en Q4 sur 8 Go |
| Obstacles dominante | **Informationnels** (seuils) ; matériels **partiellement levés** pour petit LLM texte ; juridiques (prétrain) ; commerciaux (payant non testé) |

Ne pas généraliser au-delà : preuve = G24 Power 8 Go + modèles testés + synthétique.

---

## 9. Coûts et payant

Aucun devis inventé. Aucun essai payant autorisé.  
**Aucun avantage mesurable** d’une technologie payante en C12.

---

## 10. Décision stratégique

### B — conditions (non engagées)

1. Atteindre autrement les seuils 90 % / 1 % (hors simple scaling 0.5→1.5B observé).  
2. Corpus **réel** juridiquement qualifié.  
3. Décision propriétaire sur risque **données de préentraînement**.  
4. Si poursuite mobile : intégrer runtime GGUF (llama.cpp / équivalent) dans un harness lab, pas Inventory produit.  
5. Recalibrer le vérifieur (total-only vs champs annexes) sans masquer les erreurs natives.

Si ces conditions sont disproportionnées pour V5 : **reporter** l’interprétation automatique hors périmètre actif (conservation des acquis C1–C12).

**Aucun cycle suivant automatiquement recommandé.**

---

## 11. Questions de clôture

1. **Meilleur niveau obtenu ?**  
   Qwen2.5-1.5B : multi-champs ; totaux **62,5 %** / silencieux **25 %** ; commerçant **79 %** (n=24, synthétique).

2. **Objectifs informationnels atteints ?**  
   **Non.**

3. **Config matérielle minimale pour cette capacité ?**  
   Seuil *satisfaisant* **inexistant**. Exécution observée : **Q4 0.5B–1.5B sur Moto G24 Power 8 Go**.

4. **Quantification sans dégradation excessive ?**  
   Exécution Q4 **prouvée** sur Android ; dégradation vs fp32 **non isolée** (WDAC PC).

5. **Capacité sur Moto G24 Power ?**  
   Inférence locale **oui** (0.5B/1.5B Q4) ; exactitude mobile **indicative** (n=4–6).

6. **Limitations principales ?**  
   **Informationnelles** (plafond < seuils) ; juridiques prétrain ; payant non testé. Matériel mid-range **partiellement levé** pour texte petit LLM.

7. **Payant avantageux ?**  
   **Non mesuré.**

8. **Trajectoire multimodale ?**  
   **Documentée** (famille Qwen/Phi) ; non expérimentée ; VL lourd défavorable en estimation G24.

9. **Maintenir l’auto-interprétation dans V5 actif ?**  
   **Décision propriétaire.** Preuve = **B**. Sans levée des conditions §10, le **report** hors périmètre actif reste l’option prudente.

---

## 12. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c12-plafond-informationnel-seuil-materiel-generatifs-locaux.md` |
| Synthèse PC | `results_c12/C12_PC_SUMMARY.json` |
| Détails | `results_c12/C12_DETAIL_qwen25_*.json` |
| Vérifieur | `results_c12/C12_VERIFIER_DIAGNOSIS.json` |
| Registre | `results_c12/C12_TECH_COMMERCIAL_REGISTRY.json` |
| Android | `C12_ANDROID_RESULTS_0_5b.json`, `C12_ANDROID_RESULTS_1_5b.json`, `*_RESCORED.json`, `C12_ANDROID_DEVICE_CHAR.json` |
| Scripts | `tooling/c12_generative_ceiling.py`, `tooling/c12_android_runner.py` |

---

## Verdict final

**B — Viabilité conditionnelle.**  
Plafond informationnel native ~62 % totaux (1.5B, n=24) loin des seuils ; **exécution physique** Q4 sur Moto G24 Power **démontrée** ; pas de seuil matériel pour une fiabilité satisfaisante ; vérifieur C11 diagnostiqué comme source majeure de faux rejets. Aucun engagement de cycle, dépense ou intégration.

Mandat C12 **terminé**.
