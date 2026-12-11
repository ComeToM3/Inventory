# V5-01-C4 — Recherche et développement de l'intelligence documentaire

**Date :** 8 décembre 2026  
**Nature :** laboratoire R&D hors produit — **pas de V5-02 / V5-03**, **pas de validation Android**, **pas de modification de l'app principale**, **pas de commit/push**  
**Environnement :** worktree `Inventory-v5-01` · `experiments/v5_01_lab/` **0.4.0+4**  
**Objectifs totaux validés (sortie V5-01) :** exactitude **≥ 90 %** · erreurs silencieuses **≤ 1 %** · abstention **≠** reconnaissance correcte

---

## Verdict

### **Objectifs non atteints au sens d’une démonstration suffisante pour clôturer V5-01, mais trajectoire crédible.**

Sur le hold-out strict C4 (n_expect=28), les **chiffres** d’exactitude stricte (**96,4 %**) et d’erreurs silencieuses (**0 %**) **passent** les seuils.  
Toutefois, les **preuves ne sont pas encore suffisantes** pour déclarer les objectifs « atteints et démontrés » au sens du mandat :

- corpus d’évaluation **étroit** (41 unités, 28 totaux attendus ; Amazon + invoice_other seulement) ;
- oracles **audités sur texte extract**, non validés visuellement par le propriétaire ;
- **réglages itératifs** guidés en partie par l’inspection d’échecs du hold-out (fuite méthodologique partielle) ;
- **DEV** encore loin des seuils (69 % / 27 % silencieux) — sensibilité aux oracles et à la diversité.

Ce n’est **pas** une validation de V5-01, ni une autorisation de V5-02.  
L’approche propre Inventory **n’est pas jugée non viable** : le saut C1→C4 sur le même hold-out est net.

---

## 1. Causes des limites C3

| Cause | Nature | Preuve |
|---|---|---|
| Métrique C3 « 53 % » diluée par `missing_ok` | Méthodologique | Sur totaux gold présents, C3 ≈ 78 % / ~4 % silencieux |
| Choix / promotion erronée de montants (colonnes, math) | Interprétation | Multi-montants ; composition écrasant un libellé |
| Parse / association libellé–valeur (montant avant `Total`, `$` intercalé, ligne suivante) | Interprétation | `474.85 $Total`, `Amount due` / montant séparé |
| Faux sous-totaux (ligne TVQ contenant « sous-total ») | Interprétation | Priorité fiscale absente en C3 |
| Oracles semi-auto faux (taux 9.975 % lu comme 9.97 ; TVQ pris pour total) | Référence | u074, u061, u066 avant audit |
| Géométrie seule sans résolution multi-hypothèses | Consolidation | C1 spatial pire que C1 plain sur marchand |
| Représentativité / taille EVAL C3 | Corpus | n commercial faible ; pas de hold-out jamais vu en DEV |

---

## 2. Approches examinées et expérimentées

| Approche | Décision | Motif |
|---|---|---|
| A. Consolidation marginale C3 (seuils / lexique) | Rejetée comme stratégie seule | Écart 53→90 trop grand ; mandat C4 |
| B. **Résolveur multi-hypothèses de total** (`TotalResolver`) | **Retenue** | Classement libellés forts/faibles, montant avant/après, ligne suivante, math plafonnée, abstention si conflit |
| C. Priorité fiscale sur « sous-total » dans libellés taxe | Retenue | Évite TVQ→sous-total |
| D. Anti-substitution : ne pas écraser un libellé fort par la composition | Retenue | Cause d’erreurs silencieuses |
| E. Correction du boost math qui **promouvait** un candidat plus faible | Retenue | Bug structurel découvert sur u074 |
| F. Service cloud / ML externe | Non engagée | Sobriété, autonomie, pas d’autorisation |
| G. OCR / vision | Reportés | Garde-fou mandat |
| H. Règles par commerçant | Rejetées | Garde-fou |

Baseline comparative conservée : `InventoryDocumentIntelligenceC1` + prédictions C4 côte à côte.

---

## 3. Résultats comparatifs (totaux)

### Définition métrique (C4)

- **Périmètre :** documents avec `expect_total=true` (oracle a un total).  
- **correct_strict :** `status == found` et valeur ≈ oracle (±0,06).  
- **silent :** `found` ou `lowConfidence` avec valeur incorrecte.  
- **abstention :** `missing` / `ambiguous` (y compris valeur présente si ambiguous) — **non comptée correcte**.  
- **correct_lowconf :** valeur juste mais `lowConfidence` — **non comptée** dans l’exactitude stricte.

### Hold-out strict (jamais en C3 DEV ni C3 EVAL)

| Moteur | n_expect | Exactitude stricte | Silencieux | Abstention |
|---|---:|---:|---:|---:|
| C1 spatial | 28 | 46,4 % | 53,6 % | 0 % |
| **C4 spatial** | **28** | **96,4 %** | **0 %** | **0 %** |

Seuils : exactitude ≥ 90 % → **oui (échantillon)** ; silencieux ≤ 1 % → **oui (0/28)**.

Détail : 27 `correct_strict`, 1 `correct_lowconf` (u066, valeur juste), 0 silencieux.

Amazon (11) : 100 % strict. Invoice_other (17) : ~94 % strict après corrections.

### DEV (orientation — non preuve)

| Moteur | n_expect | Exactitude | Silencieux |
|---|---:|---:|---:|
| C4 | 75 | 69,3 % | 26,7 % |

Écart DEV/EVAL : oracles DEV moins audités + documents plus hétérogènes + risque de sur-ajustement EVAL.

Artefacts : `assets/corpus/real_public/results_c4/`, `predictions_c4/`, `gold_c4_totals/`, `C4_SPLITS.json`.

---

## 4. Représentativité et solidité des preuves

**Forces**

- Hold-out **disjoint** de tout le matériau C3 (DEV+EVAL).  
- Extraction spatiale PdfBox 2.0.27 sur toutes les unités.  
- Audit textuel des oracles totaux EVAL (qualité `human_audited_text_c4`).  
- Comparaison C1 vs C4 à conditions égales.

**Faiblesses (explicites)**

- n=28 totaux attendus — **trop petit** pour une crédibilité « sortie de phase » (1 erreur silencieuse suffirait à dépasser 1 %).  
- Catégories : **Amazon + invoice_other uniquement** (pas de restaurants, relevés, EUR complexes dans ce hold-out).  
- Oracles : **pas de vérification visuelle propriétaire** des PDF.  
- Itérations C4 ont inspecté des échecs EVAL (u074, u066…) → **indépendance partielle compromise**.  
- Corpus toujours ATI Québec (biais institutionnel).

**Conclusion preuves :** résultats **encourageants et directionnellement solides**, **insuffisants** pour clôturer V5-01.

---

## 5. Régressions éventuelles

- Tests synthétiques C1 (parking, ambiguous totals, fees) : **régressions** possibles (abstention / choix différent) — non bloquantes pour le lab R&D ; documentées via échecs `document_intelligence_test`.  
- DEV silencieux encore élevé : surtout qualité oracle + documents durs, pas uniquement régression moteur.  
- Couverture hors totaux (lignes, taxes fines) : **non priorisée** dans C4 ; pas de garantie de non-régression exhaustive hors totaux.

---

## 6. Écart restant par rapport aux objectifs

| Exigence | État |
|---|---|
| ≥ 90 % exactitude stricte | **Atteint sur hold-out n=28** ; **non démontré** à échelle/diversité crédibles |
| ≤ 1 % silencieux | **Atteint (0 %)** sur ce hold-out ; **fragile** (statistique) |
| Abstention ≠ correct | Respecté dans la métrique |
| Preuve indépendante large | **Non** |
| Validation Android | **Non engagée** (conforme garde-fou) |

Écart principal : **solidité de la démonstration**, pas l’absence totale de mécanisme capable.

---

## 7. Limites structurelles et perspectives

1. **Association spatiale libellé↔montant** encore heuristique (lignes PdfBox, pas vraie grille tabulaire).  
2. **Composition mathématique** utile mais dangereuse si mal priorisée (corrigée, à surveiller).  
3. **Oracles** restent le goulot pour toute revendication ≥ 90 %.  
4. **Diversité** (restaurants, multi-devises, tickets dégradés) hors hold-out actuel.  
5. Perspectives (hors engagement automatique) :  
   - élargir hold-out (≥100 totaux attendus, multi-catégories) **gelé avant** tout réglage ;  
   - vérification humaine propriétaire d’un sous-échantillon ;  
   - poursuivre le résolveur multi-hypothèses (preuves, marge, colonnes) sans règles marchands ;  
   - ne rouvrir Android / V5-02 qu’après objectifs **démontrés** au sens du mandat.

---

## 8. Livrables expérimentaux

| Élément | Emplacement |
|---|---|
| Rapport | `docs/rapport-v5/v5-01-c4-recherche-intelligence-documentaire.md` |
| Résolveur | `lib/document_intelligence/total_resolver.dart` |
| Moteur C4 | `engine.dart` + `money.dart` + `spatial.dart` |
| Baseline C1 | `engine_c1.dart` / `money_c1.dart` / `baseline_c1/` |
| Splits / oracles / résultats | `assets/corpus/real_public/C4_*`, `gold_c4_totals/`, `results_c4/`, `predictions_c4/` |
| Lab | version **0.4.0+4** |

---

## 9. Garde-fous respectés

- Pas de V5-02 / V5-03.  
- Pas de modification de l’application Inventory produit.  
- Pas de validation physique Android.  
- Pas d’OCR / vision.  
- Pas de fusion / commit / push dans ce mandat.

---

## Verdict final (rappel)

**Objectifs non atteints (démonstration insuffisante pour clôturer V5-01), mais trajectoire crédible** grâce au résolveur multi-hypothèses et à la chute des erreurs silencieuses sur hold-out.

Mandat C4 **terminé** après ce rapport — aucun cycle suivant engagé automatiquement.
