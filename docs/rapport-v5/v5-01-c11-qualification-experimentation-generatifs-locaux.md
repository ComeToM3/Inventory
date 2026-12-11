# V5-01-C11 — Qualification et expérimentation des technologies génératives locales

**Date :** 8 décembre 2026 · **Révision ciblée :** même jour (référence matérielle Moto G24 Power + potentiel multimodal documenté)  
**Nature :** point de décision stratégique — **expérimentations locales PC exécutées**, **pas de fine-tune**, **pas de nouvelle campagne générateur**, **ATI exclu**, **aucun engagement financier**, **pas d’intégration / validation physique Android**, **pas de V5-02 / V5-03 / commit**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict stratégique

### **B — Orientation conditionnelle**

Une approche générative locale **présente un potentiel informationnel mesurable** (extraction multi-champs structurée) supérieur en *portée* aux classifieurs C9–C10 centrés sur les totaux.  
Sur l’échantillon synthétique maîtrisé :

| Modèle | n | Exactitude total | Silencieux | Commerçant |
|---|---:|---:|---:|---:|
| Qwen2.5-0.5B-Instruct | 24 | **25,0 %** | **50,0 %** | 41,7 % |
| Qwen2.5-1.5B-Instruct | 12 | **66,7 %** | **16,7 %** | **83,3 %** |

Loin des seuils **≥ 90 %** / **≤ 1 %**.

**Ce n’est pas A** : trajectoire crédible et **démontrée** vers les seuils + embarqué Android (réf. Moto G24 Power) + documents réels qualifiés **manquante**.  
**Ce n’est pas C** : capacité générative **exécutée** ; rupture de portée multi-champs vs C1–C10 ; famille Qwen Apache avec continuité multimodale documentée (non expérimentée).

Conditions de poursuite (ou report hors périmètre actif V5) : §10.

---

## 1. Mission

Déterminer si une **technologie générative existante** peut répondre aux besoins fonctionnels, techniques et commerciaux d’Inventory — non poursuivre la construction progressive d’un classifieur propriétaire.

Assouplissement C11 : gratuité / absence de redevances **non éliminatoires**.  
Exigences conservées : commercialité, app propriétaire, **local/offline**, confidentialité, conditions suffisamment établies, potentiel Android réaliste.

Cible finale : exécution **embarquée dans Inventory sur Android**, sans PC, serveur ni Internet pour l’interprétation.  
Expérimentations C11 : **PC de développement uniquement**.

Références : Blueprint V5 ; C1–C10.

---

## 2. Sélection technologique et qualification commerciale

Registre : `results_c11/C11_TECH_COMMERCIAL_REGISTRY.json`  
Android / multimodal : `results_c11/C11_ANDROID_MULTIMODAL_ASSESSMENT.json`

| Technologie | Licence poids | Commercial | Exécuté | Multimodal (famille) |
|---|---|---|---|---|
| **Qwen2.5-0.5B-Instruct** | Apache-2.0 | Oui (notices) | **Oui** | Famille VL Apache documentée |
| **Qwen2.5-1.5B-Instruct** | Apache-2.0 | Oui | **Oui** | Idem |
| Phi-3.5-mini | MIT | Oui | Non (CPU) | Vision MIT + ONNX mobile doc. |
| Llama 3.2 1B/3B | Community License | Conditionnel | Non | Vision avec contraintes licence |
| Gemma 2 | ToU Google | Conditionnel | Non | Variantes multimodales ToU |
| Qwen2.5-3B | Research / clearance Alibaba | Conditionnel payant | Non | — |
| SDK on-device commerciaux | Devis | Identifiés | Non | Selon fournisseur |
| LLM cloud | — | — | Non | **Exclu** (non local) |

**Réserve :** licence des poids ≠ SBOM des **données de préentraînement**. Les droits d’apprentissage d’origine restent **insuffisamment établis** pour une déclaration « commercialement qualifiée sans réserve ». Statut : **admissible à l’expérimentation** / **conditionnel** selon le modèle — pas une certification juridique.

Aucun devis inventé ; aucun engagement contractuel.

---

## 3. Environnement expérimental vs cible Android

### 3.1 Mesuré sur PC (lab)

| Modèle | Temps moyen / doc | Empreinte params fp32 lab |
|---|---:|---:|
| Qwen2.5-0.5B | **49,4 s** | ~1,98 Go |
| Qwen2.5-1.5B | **104,7 s** | ~6,17 Go |

Host : Windows CPU, torch 2.9.1, transformers 4.46.3.

### 3.2 Référence matérielle — Motorola Moto G24 Power

Sources constructeur / fiches publiques : Helio G85 (12 nm), 4 ou **8 Go** RAM, stockage eMMC 128/256 Go + microSD, Android 14, GPU Mali-G52 — **pas** de NPU haut de gamme type flagship.

### 3.3 Distinctions d’évidence (obligatoires)

| Niveau | Contenu C11 |
|---|---|
| **Mesuré PC** | Latences et exactitudes ci-dessus |
| **Déploiement Android documenté** | Chemins MediaPipe / ONNX GenAI / MNN / llama.cpp pour familles voisines — **pas** mesurés ici |
| **Estimation Moto G24 Power** | 0.5B–1.5B texte quantisé : charge **plausible** surtout en **8 Go**, risquée en **4 Go** ; latence multi-secondes à dizaines de secondes **estimée** ; VL 3B+ : pression mémoire/énergie **défavorable** |
| **Validation physique requise** | tok/s, RSS, thermique, batterie, taille APK/poids — **non faite** |

**Réussite PC ≠ preuve Android.**

---

## 4. Protocole expérimental

| Élément | Contenu |
|---|---|
| Données | Échantillon stratifié **C10 synthétique** — `C11_EVAL_IDS.json` |
| n | 24 (12 struct + 6 wording + 6 probe) ; 1.5B = 12 premiers IDs |
| ATI | **Aucun** nouvel usage |
| Apprentissage | **Aucun** |
| Générateur | **Pas** enrichi |
| Prompt | Figé — document entier → JSON Blueprint |
| Vérifieur | Présence des valeurs dans le texte ; totaux absents → abstention |
| Vision / OCR | **Non expérimentés** (reportés) |

Limitation explicite : **pas** de documents commerciaux réels sous droits pour l’eval C11 → **pas** de preuve de généralisation commerciale.

---

## 5. Résultats informationnels mesurés

Artefacts : `C11_GENERATIVE_SUMMARY.json`, `C11_DETAIL_*.json`.

### 5.1 Qwen2.5-0.5B-Instruct (n=24)

| Indicateur | Taux | Effectifs |
|---|---:|---|
| JSON parseable | 95,8 % | 23/24 |
| Commerçant exact | 41,7 % | 10/24 |
| Date exacte | 95,8 % | 23/24 |
| Référence exacte | 62,5 % | 15/24 |
| Total natif exact | **25,0 %** | 6/24 |
| Total natif silencieux | **50,0 %** | 12/24 |
| Total natif abstention | 25,0 % | 6/24 |
| Total vérifié exact | 12,5 % | 3/24 |
| Total vérifié silencieux | 25,0 % | 6/24 |
| Total vérifié abstention | 62,5 % | 15/24 |
| Total halluciné (absent du texte) | 8,3 % | 2/24 |

### 5.2 Qwen2.5-1.5B-Instruct (n=12)

| Indicateur | Taux | Effectifs |
|---|---:|---|
| JSON parseable | 83,3 % | 10/12 |
| Commerçant / date / référence | **83,3 %** | 10/12 |
| Total natif exact | **66,7 %** | 8/12 |
| Total natif silencieux | **16,7 %** | 2/12 |
| Total natif abstention | 16,7 % | 2/12 |
| Total vérifié exact | 25,0 % | 3/12 |
| Total vérifié silencieux | 8,3 % | 1/12 |
| Total vérifié abstention | 66,7 % | 8/12 |

IC Wilson exactitude native 1.5B : [39,1 % ; 86,2 %] — n faible ; **≠** preuve ≥90 %.

### 5.3 Vérification

Le vérifieur baisse les silencieux en poussant vers l’abstention, au détriment de l’exactitude affichée.  
**JSON valide ≠ compréhension fiable.**

### 5.4 Exemples

- Réussite 1.5B **t0307** : commerçant + total 222,60 corrects.  
- Silencieux 1.5B **t0308** : total 934,54 vs gold 991,84 ; montant non supporté → abstention après vérifieur.

---

## 6. Comparaison C1–C10

| Approche | Portée | Totaux (ordres de grandeur) |
|---|---|---|
| C4 heuristique (ATI hist.) | Totaux | ~57 % / ~38 % silencieux |
| C9–C10 rôles | Totaux / rôles | jusqu’à ~54 % structures inconnues synth. |
| C11 0.5B | Multi-champs | 25 % / 50 % |
| C11 1.5B | Multi-champs | 67 % / 17 % (n=12) |

**Rupture de portée :** oui. **Rupture vers les seuils V5-01 :** non.

---

## 7. Potentiel d’évolution multimodale (documenté, non expérimenté)

Critère stratégique de sélection — **OCR / vision / biens toujours reportés**.

| Famille | Texte | Vision (documenté) | Intérêt Inventory |
|---|---|---|---|
| **Qwen2.5** | Exécuté 0.5B/1.5B Apache | Qwen2.5-VL 3B/7B Apache ; guides Android MNN 4-bit | Continuité licence + représentation commune possible |
| **Phi-3.5** | MIT non exécuté | Vision MIT + ONNX `cpu_and_mobile` INT4 | Continuité MIT ; RAM mobile tendue |
| Llama 3.2 | Community | Vision avec contraintes licence/geo | Optionnalité conditionnelle |
| Stack complémentaire | LLM texte + OCR Tesseract (hist.) + classifieur LiteRT (hist.) | Deux/trois composants | Moins élégant, déjà partiellement qualifié |

Un modèle **uniquement textuel** n’est pas écarté pour absence de vision.  
Sur **Moto G24 Power**, un VL 3B+ quantisé est **estimé** comme marginale/défavorable (mémoire, latence, énergie) — validation physique requise avant toute décision produit vision.

---

## 8. Viabilité technique et commerciale

| Dimension | Lecture |
|---|---|
| Embarqué Android (G24 Power) | Trajectoire **hypothétique** pour 0.5B–1.5B Q4 ; **non démontrée** |
| Quantification | Nécessaire ; non mesurée en C11 |
| Remplaçabilité | Favorable (Apache expérimenté) |
| Dépendance fournisseur | Poids HF + runtime ; pas de cloud |
| Payant | **Aucun avantage mesuré** (non expérimenté) |
| Multimodal futur | Meilleur avec famille Qwen/Phi qu’avec stack purement ad hoc |
| Pérennité | Conditionnée aux seuils + mobile + données réelles |

---

## 9. Obstacles

1. Seuils 90 % / 1 % non atteints.  
2. Calibration incertitude / vérifieur non résolue.  
3. Pas de docs réels sous droits.  
4. Android G24 Power non validé physiquement.  
5. Données de préentraînement opaques.  
6. Latence PC déjà incompatible produit ; mobile encore plus incertain.  
7. n=12 pour 1.5B.

---

## 10. Point de décision

### Pas A

Pas de trajectoire **démontrée** seuils + embarqué mid-range + juridique sans réserve + réel.

### Pas C (encore)

Potentiel génératif multi-champs **prouvé par exécution** ; scaling 0.5→1.5B améliore commerçant et totaux ; famille Apache avec option VL.

### B — conditions (non engagées)

1. Eval sur **documents réels juridiquement qualifiés**.  
2. **Validation physique** Moto G24 Power (ou équivalent) : latence, RAM, thermique, stockage.  
3. Régime d’abstention → **≤ 1 %** silencieux sans alibi.  
4. Acceptation propriétaire du risque **données de préentraînement** (ou modèle avec garanties contractuelles — devis).  
5. Arbitrage empreinte (0.5B vs 1.5B+) et éventuel coût commercial.

Si disproportionné pour V5 : **reporter** l’interprétation automatique hors périmètre actif (conservation + confirmation humaine), en préservant C1–C11.

**Aucun cycle suivant automatiquement recommandé.**

---

## 11. Livrables

| Ressource | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c11-qualification-experimentation-generatifs-locaux.md` |
| Registre techno/commercial | `results_c11/C11_TECH_COMMERCIAL_REGISTRY.json` |
| Android + multimodal | `results_c11/C11_ANDROID_MULTIMODAL_ASSESSMENT.json` |
| Synthèse / détails | `results_c11/C11_GENERATIVE_SUMMARY.json`, `C11_DETAIL_*.json` |
| Script | `tooling/c11_generative_eval.py` |

---

## 12. Questions de clôture

1. **Techno générative locale pour un document entier ?**  
   **Partiellement oui** (JSON multi-champs sur synthétique, surtout 1.5B). Pas fiable aux seuils.

2. **Informations restituées ?**  
   Commerçant, date, référence, lignes, taxes/montants, total — exactitudes variables (jusqu’à ~83 % méta ; total 67 % n=12).

3. **Fiabilité ?**  
   Totaux 25 % / 50 % silencieux (0.5B) et 67 % / 17 % (1.5B). **Sous** 90 % / 1 %.

4. **Rupture vs C1–C10 ?**  
   **Oui en portée** ; **non** vers les seuils.

5. **Trajectoire Moto G24 Power ?**  
   **Estimée possible** pour petit LLM texte quantisé (surtout 8 Go) ; **non démontrée**. VL lourd **défavorable** en estimation.

6. **Payant justifié ?**  
   **Non établi** — non expérimenté.

7. **Droits commerciaux / données d’apprentissage ?**  
   Poids Apache/MIT **exploitables sous notices** ; données de préentraînement **pas suffisamment établies** → réserve permanente / revue juridique.

8. **Potentiel multimodal ?**  
   **Oui documenté** (Qwen-VL Apache, Phi-vision MIT) comme critère de famille ; **non expérimenté** ; hors V5 actif.

9. **Obstacles ?**  
   Fiabilité, mobile, juridique prétrain, données réelles, latence, calibration.

10. **Poursuivre l’auto-interprétation V5 ou reporter ?**  
    **Décision propriétaire.** Preuve C11 = **B conditionnelle**. Sans levée des conditions §10, le **report** hors périmètre actif reste l’option prudente.

---

## Verdict final

**B — Orientation générative locale conditionnelle.**  
Capacité multi-champs démontrée sur PC / synthétique ; seuils V5-01, embarqué Moto G24 Power et généralisation réelle **non démontrés**. Potentiel multimodal de famille **documenté**, non activé. Aucun engagement de cycle, dépense ou intégration.

Mandat C11 **terminé**.
