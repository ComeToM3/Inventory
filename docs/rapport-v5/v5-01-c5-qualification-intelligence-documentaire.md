# V5-01-C5 — Qualification expérimentale de l'intelligence documentaire

**Date :** 8 décembre 2026  
**Nature :** qualification expérimentale — **moteur C4 figé**, **aucune amélioration**, **pas de V5-02/V5-03**, **pas d’Android**, **pas de commit/push**  
**Laboratoire :** `experiments/v5_01_lab/` · worktree `Inventory-v5-01`

---

## Verdict

### **Objectifs non atteints — développement supplémentaire nécessaire.**

Sur un corpus indépendant de **391 totaux attendus** (objectif ≥300 atteint) :

| Indicateur | Résultat | Seuil V5-01 | IC Wilson 95 % |
|---|---:|---|---|
| Exactitude stricte | **59,1 %** | ≥ 90 % | [54,1 % ; 63,8 %] |
| Erreurs silencieuses | **37,1 %** | ≤ 1 % | [32,4 % ; 42,0 %] |
| Abstentions | 3,8 % | — | — |

Les bornes d’intervalle **excluent** les seuils cibles. Les résultats C4 sur 28 totaux (96 % / 0 %) **ne se généralisent pas**.

---

## 1. Version C4 évaluée (gel)

| Fichier | SHA-256 |
|---|---|
| `engine.dart` | `65fbfdebb06aaccacaeb3af475dd364b203606b5d8ca5384a5137f2994e0831f` |
| `money.dart` | `8f95fb7184c05531093b5b25a959b6cafb9f7e4fed50723c82c4b28adcb71624` |
| `spatial.dart` | `e51d9be19f6277421bd3acd5b0106f69ba361253990c55ad588cbe97422d532a` |
| `total_resolver.dart` | `0b6d170fc1c525017bdfb77a9144c819ba0ed540250e7694e5732f7d3b27d828` |
| `models.dart` | `4734bd82240669a58c655306775c6c1a5767e06bdb405e30957077c588a7b15f` |

- Lab version : **0.4.0+4**  
- Copies figées : `lib/document_intelligence/frozen_c4/`  
- Pin : `assets/corpus/real_public/C5_ENGINE_PIN.json`  
- Contrôle d’intégrité : identité bit-à-bit sources ↔ `frozen_c4` avant dump d’évaluation  
- **Aucune modification** du moteur pendant C5

L’EVAL C4 (28 totaux) est **exclu** comme preuve de généralisation (contamination / réglages).

---

## 2. Qualification des oracles DEV

Source : `results_c5/C5_DEV_ORACLE_QUALIFICATION.json` (n=111 unités DEV C4).

### Classification (référence reconstruite depuis le texte PdfBox, puis comparaison)

| Classe | n |
|---|---:|
| `agreement_correct` | 44 |
| `no_reliable_total_in_document` | 35 |
| **`engine_error_silent`** | **18** |
| `oracle_error_and_engine_error` | 9 |
| `engine_abstention` | 3 |
| **`oracle_error_engine_correct`** | **1** |
| faux positif / autre | 1 |

### Hypothèse « le gap DEV vient surtout des oracles »

**Non soutenue.**  
`engine_error_silent` (18) ≫ `oracle_error_engine_correct` (1).

### Performances DEV avant / après correction justifiée des références

| Références | n | Exactitude stricte | Silencieux |
|---|---:|---:|---:|
| Anciens oracles C4 | 75 | 69,3 % | 26,7 % |
| Oracles corrigés (texte source) | 75 | **60,0 %** | **36,0 %** |

La correction **dégrade** les scores apparents : une partie des « succès » contre d’anciens oracles étaient des accords sur des références incorrectes ou fragiles. Cela **renforce** le diagnostic d’erreurs moteur réelles, sans nier un bruit d’oracle résiduel.

---

## 3. Nouveau corpus indépendant

### Constitution

- **498** nouvelles unités `u200+` découpées depuis paquets ATI (re-découpage à caps relevés + téléchargements discovery restants).  
- **391** avec total attendu `found` (cible ≥300 **atteinte**).  
- Jamais présentes dans les splits C3/C4 / `u001–u159`.  
- Extraction spatiale PdfBox 2.0.27 : 498/498.  
- Manifeste : `C5_EXPANSION_MANIFEST.json`, splits : `C5_SPLITS.json`, oracles : `gold_c5_independent/`.

### Composition (391 totaux)

| Catégorie | n | Part |
|---|---:|---:|
| amazon_invoice | 209 | 53,5 % |
| invoice_other | 121 | 30,9 % |
| restaurant_receipt | 53 | 13,6 % |
| other_commercialish | 8 | 2,0 % |

### Provenance

Publications ATI gouvernementales du Québec (documents commerciaux authentiques publics). Usage local d’évaluation uniquement.

### Représentativité — limites

- Biais Amazon / dépenses publiques.  
- Peu de B2C grand public hors ATI.  
- Oracles semi-automatiques (`c5_audit_total_from_text_v1`) — **non validés visuellement par le propriétaire**.  
- Qualité oracle : 319 `audited`, 71 `weak` — le bruit de référence **existe**, mais n’explique pas à lui seul l’échec global (voir §2 et échantillon §7).

### Indépendance expérimentale

| Étape | Séparation |
|---|---|
| Gel C4 | Avant expansion / oracles / eval |
| Expansion corpus | IDs nouveaux uniquement |
| Oracles C5 | Construits depuis texte, sans boucle d’ajustement moteur |
| Évaluation | Moteur figé, une passe, pas de retouche |

---

## 4. Résultats globaux et par catégorie

Artefacts : `results_c5/C5_INDEPENDENT_SUMMARY.json`, `predictions_c5/`.

### Global (n=391)

- Exactitude stricte : **59,08 %** — IC95 **[54,14 ; 63,84]**  
- Silencieux : **37,08 %** — IC95 **[32,44 ; 41,98]**  
- Abstention : **3,84 %**  
- `correct_lowconf` : **0 %**

Objectifs : `accuracy_ge_90` **false** · `silent_le_01` **false** · bornes IC non compatibles avec les seuils.

### Par catégorie

| Catégorie | n | Exactitude | Silencieux | IC exact. 95 % |
|---|---:|---:|---:|---|
| amazon_invoice | 209 | 66,0 % | 31,1 % | [59,4 ; 72,1] |
| invoice_other | 121 | 69,4 % | 26,4 % | [60,7 ; 76,9] |
| restaurant_receipt | 53 | **5,7 %** | **90,6 %** | [1,9 ; 15,4] |
| other | 8 | 75 % | 0 % | large |

Les **reçus restaurant** sont un échec structurel sous C4 figé.

### Portée statistique

Le point estimate C4 (28 totaux) était compatible avec ≥90 % / ≤1 % **par chance / sur-ajustement**.  
Avec n=391, les IC Wilson **rejettent** clairement ces performances.

---

## 5. Erreurs résiduelles

Counts : 231 correct · **145 silencieux** · 15 abstentions.

Échantillon adjudiqué (40 silencieux, lecture texte) : `C5_SILENT_SAMPLE_ADJUDICATION.json` —  
`likely_engine_error` 24 · `likely_engine_or_ambiguous` 16 · `likely_oracle_error` 0 —  
utile pour prioriser, **sans** recalibrer le score officiel.

Familles d’erreurs observées :

1. Confusion taxe / total / montant ligne (Amazon multi-colonnes).  
2. Reçus restaurant (totaux agrégés, pourboires, OCR/texte dégradé).  
3. Parse monétaire (milliers collés, signes, `352,000`).  
4. Bruit d’oracle semi-auto (possible sous-ensemble des « silencieux »).

---

## 6. Régressions / autres champs

Spot-check : taux `merchant=found` ≈ 100 % sur échantillon de 100 (non oracle-comparé) — **pas une preuve de qualité marchand**, seulement d’émission.  
Pas de campagne de non-régression ligne/taxe/date dans C5 au-delà du gel ; les totaux sont le critère de sortie validé.

---

## 7. Obstacles et limites de la démonstration

1. **Corpus ATI** : authenticité oui ; représentativité Inventory utilisateur partielle.  
2. **Oracles** : pas de validation humaine propriétaire à l’échelle 391.  
3. **Diversité** : restaurants présents mais moteur y échoue ; peu de devises hors CAD.  
4. Obstacle « 300 totaux » : **levé** via re-découpage ATI (pas de corpus synthétique).  
5. Les 96 % C4 ne sont **pas** reproductibles hors du petit hold-out contaminé.

---

## 8. Axes de recherche prioritaires (non implémentés)

1. **Totaux restaurant** — structures de caisse, abstention plutôt que silence.  
2. **Désambiguïsation taxe vs total** sur factures multi-colonnes (Amazon).  
3. **Pipeline d’oracles** vérifiés (échantillon humain) avant toute nouvelle revendication ≥90 %.  
4. **Régime d’abstention** plus agressif lorsque la marge multi-hypothèses est faible (réduire les silencieux même au prix de l’exactitude stricte).  
5. Nouveau cycle R&D éventuel **après** arbitrage propriétaire — hors mandat C5.

---

## 9. Comparaison avec C4 annoncé

| Preuve | Exactitude | Silencieux | Statut |
|---|---:|---:|---|
| C4 EVAL (28, contaminé) | 96,4 % | 0 % | **non probante** |
| C5 indépendant (391) | 59,1 % | 37,1 % | **probante pour le rejet des objectifs** |
| DEV oracles corrigés (75) | 60 % | 36 % | cohérent avec C5 |

---

## Verdict final

**Objectifs non atteints — développement supplémentaire nécessaire.**

Justifié par n=391, IC incompatibles avec ≥90 % / ≤1 %, échec restaurant, et réfutation de l’hypothèse « oracles seuls ».  
Soumis au propriétaire. **Aucun** engagement automatique de cycle suivant, V5-02 ou validation Android.

Mandat C5 **terminé**.
