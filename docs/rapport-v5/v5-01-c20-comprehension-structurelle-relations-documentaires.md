# V5-01-C20 — Compréhension structurelle et reconstruction des relations documentaires

**Mandat :** recherche laboratoire V5-01 uniquement.  
**Orientation propriétaire :** B — poursuite de la recherche, sans intégration produit.  
**Date :** 2026-12-09 / 2026-12-10  
**Worktree :** `Inventory-v5-01` (`experiment/v5-01`)

---

## 1. Références préservées

| Référence | Emplacement lab |
|-----------|-----------------|
| C18 (totaux / resolve / Android) | `results_c20/refs/` + `results_c18/` |
| C19 intégrale ATI n=8 | `results_c20/refs/C19_INTEGRAL_INDEPENDENT.json` |
| Spatial PdfBox C3 | `spatial_extract/`, `PdfBoxSpatialExtract.java` |

Aucun commit / push / fusion. Aucune modification Blueprint ni Inventory.

---

## 2. Diagnostic des insuffisances C19 (causes démontrées)

Ressource : `results_c20/C20_ERROR_ORIGIN_DIAGNOSIS.json`, `C20_LOSS_RELATION_MAP.json`.

Sur les 8 documents indépendants C19, les origines dominantes ne sont **pas** l’absence de texte dans le PDF ni un échec génératif isolé :

| Origine | Effectif (kinds) | Observation |
|---------|------------------|-------------|
| Confusion de rôle commerçant (Sold by vs Amazon) | 3 | Texte présent ; mauvais rôle choisi |
| Date : normalisation / rôle / évaluation | 6 | Gold « 01 March 2023 » vs pred ISO ; plusieurs dates |
| Labels gold faibles (« facture », résidus qty/$ ) | 4 | Lien libellé–montant C19 à 0 % largement artéfact d’oracle |
| Lignes spatialement récupérables | 5 | Spans C3 déjà disponibles, non exploités en C19 |
| Abstention commerçant | 2 | |
| Total ambigu (sémantique) | 1 | u037 |

**Rescorage C19 avec le même appariement date/commerçant que C20 :** exactitude date **66,7 %** (pas 0 %). Le 0 % C19 reflète surtout le matching naïf, pas l’absence d’extraction.

**Cartographie des pertes**

- **Pertes d’information :** rares pour commerçant / dates / montants de ligne sur factures Amazon textuelles — présents dans l’extrait PdfBox.
- **Pertes de relations :** dominantes — rôle plateforme vs vendeur ; date commande vs facturation ; association désignation–colonnes monétaires ; coexistence multi-organisations sans graphe de rôles.

---

## 3. Capacités structurelles réutilisées

Inventaire : `C20_SPATIAL_CAPABILITY_INVENTORY.json`.

Réutilisé sans reconstruction :

- `PdfBoxSpatialExtract` + corpus `spatial_extract/` (spans x,y)
- Resolve transactionnel C18 pour les totaux
- Référence colonnes C6 (non réimplémentée)

Nouveau (lab) : `c20_structure.py` — clustering de lignes par y, classification de blocs, candidats commerçant/date, lignes spatiales, `structured_text`.

---

## 4. Enrichissements expérimentés

| Chemin | Description |
|--------|-------------|
| `structure_only` | Rôles + lignes depuis spatial ; totaux via C18 det/resolve |
| `overlay` | Pred C19/C18 totaux **conservés** + overlay structurel commerçant/date/lignes |
| `gen_structured` | Prompt enrichi + overrides de rôles spatiaux (n=4) |

Évaluations : `C20_DESIGN.json`, `C20_INDEPENDENT.json`, `C20_VS_C19_N8.json`, `C20_GEN_COMPLEMENTARITY.json`.

---

## 5. Résultats comparatifs (même n=8 que C19)

Appariement date normalisé + alias Amazon. Source : `C20_VS_C19_N8.json`.

| Métrique | C19 rescoré | C20 structure | C20 overlay |
|----------|-------------|---------------|-------------|
| Total exactitude | 75 % | 50 % (abstentions sans gen) | **75 %** (préservé) |
| Total silent | 12,5 % | 0 % | 12,5 % |
| Commerçant exactitude | 25 % | **62,5 %** | **62,5 %** |
| Commerçant silent | 50 % | **0 %** | 12,5 % |
| Date exactitude | 66,7 % | **83,3 %** | **83,3 %** |
| Date silent | 33,3 % | **0 %** | 16,7 % |
| Rappel montants de ligne | 40 % | **97,1 %** | **97,1 %** |
| Lien label–montant (hors gold faible) | 0 % | **85,7 %** | **85,7 %** |
| Autonomie simulée (doc) | 25 % | 50 % | **62,5 %** |

Totaux C19 corrects préservés par overlay : **6/6**, dégradation **0** (`C20_TRANSACTIONAL_PRESERVATION.json`).

**Complémentarité générative** (n=4 design+indep Amazon) : totaux / commerçant / date **4/4 correct_strict** après structure+gen+C18 ; coût ~45–93 s/doc (CPU). Références parfois silent — non couvertes par l’override spatial.

Ensemble indépendant élargi n=12 (structure seule) : commerçant 41,7 % (0 % silent), date 71,4 %, rappel lignes ~70,6 % ; totaux 41,7 % faute de gen — confirme que la structure **complète** le génératif, ne le remplace pas pour tous les totaux.

---

## 6. Commerçant, dates, biens, associations

- **Commerçant :** progrès net sur factures marketplace (préférence plateforme Amazon vs Sold by). Hors Amazon, abstention fréquente sans gen.
- **Dates :** progrès via rôle « order date » + normalisation d’évaluation ; résidus multi-dates / docs sans date gold.
- **Biens / lignes :** reconstruction spatiale récupère désignations produit + qty/prix/montant ; ne crée pas d’identité produit inventée.
- **Associations :** qty×unit≈amount et rappel des montants gold fortement améliorés ; la cohérence arithmétique seule n’est pas traitée comme preuve d’identité de bien.
- **Oracles Amazon :** labels gold souvent inutilisables — métrique C19 « 0 % link » non interprétable comme échec modèle seul.

---

## 7. Exploitation autonome (simulation lab)

Overlay n=8 : **5/8** docs `document_autonomous_sim`.  
Parmi eux, critère strict (total+commerçant+date corrects si gold présents) : **1/5 erreur** (u044 : total OK, commerçant abstention) → **taux d’erreur parmi autonomes ≈ 20 %**, loin du ≤ 1 % validé.

Aucune création de biens dans Inventory.

---

## 8. Matériel

`C20_MATERIAL_STATUS.json` : **ADB absent / Motorola non connecté** — compléments Android C19 non repris. GPU RX 6600 XT : pas de nouveau build llama GPU dans le lab ; priorité informationnelle respectée. Coût structure ≈ **10 ms** vs dizaines de secondes pour le gen.

---

## 9. Juridique / commercial

`C20_LEGAL_COMMERCIAL_REGISTRY.json` : ATI toujours en évaluation locale avec réserve ; pas d’entraînement ; pas d’intégration produit ; réserve préentraînement Qwen3 maintenue. Aucun engagement financier.

---

## 10. Réponses aux questions de clôture

1. **Causes C19 démontrées :** confusion de rôles ; matching date/oracle ; labels gold faibles ; sous-emploi du spatial — pas absence PDF ni « le LLM seul ».
2. **Informations perdues :** peu de contenu textuel ; surtout **relations/rôles** et artéfacts d’évaluation.
3. **Relations insuffisantes :** plateforme↔vendeur ; date↔rôle ; libellé↔colonnes monétaires ; ligne↔transaction.
4. **Mécanismes textuels/spatiaux existants :** oui — contribution majeure au rappel de lignes et aux rôles Amazon.
5. **Reconstruction structurelle :** oui, améliore commerçant/date/lignes ; insuffisante seule pour tous les totaux.
6. **Complémentarité efficace :** spatial pour rôles/associations + C18 pour totaux + gen pour complétude hors motifs spatiaux.
7. **Commerçant/dates :** oui (25 %→62,5 % ; date rescorée 66,7 %→83,3 %).
8. **Biens/services :** oui via lignes spatiales (rappel montants ~97 % n=8).
9. **Associations :** plus fiables spatialement ; lien gold faible contourné / rescoré.
10. **Capacités transactionnelles :** préservées sur overlay (0 dégradation des totaux C19 corrects).
11. **Généralisation :** progrès sur ATI indépendant Amazon ; hors Amazon et n=12 structure-only encore partiel ; pas une preuve large.
12. **Proportion autonome :** 62,5 % (overlay n=8, critère C19-like).
13. **Erreur parmi autonomes :** ≈ 20 % au critère strict (1/5).
14. **Coût matériel enrichissements :** négligeable (ms) ; gen structuré ~45–93 s/doc CPU.
15. **Compléments matériels C19 :** non (appareil absent).
16. **Obstacles :** oracles faibles ; multi-rôles hors motifs ; totaux sans gen ; Android offline ; droits Qwen3/ATI ; n faible.
17. **Trajectoire justifiée :** poursuivre la recherche composite **structure + rôles + gen + resolve**, corriger/enrichir les oracles, élargir documents réels admissibles, reprendre Android quand l’appareil est disponible — **sans** intégration produit tant que silent/autonomie n’atteignent pas les seuils.

---

## 11. Conclusions séparées

| Thème | Verdict |
|-------|---------|
| Conservation informationnelle | Texte PDF largement conservé ; perte = relations |
| Compréhension structurelle | Démontrée utile (Amazon / tableaux spatiaux) |
| Reconstruction des relations | Prometteuse ; pas universelle |
| Compréhension sémantique | Toujours nécessaire hors motifs ; gen complémentaire |
| Complémentarité technologique | Voie la plus efficace observée |
| Identification des biens | Améliorée spatialement ; oracles à revoir |
| Maturité transactionnelle | C18 préservée sur overlay |
| Généralisation réelle | Partielle (ATI, n faible) |
| Exploitation autonome | Taux ↑ mais erreurs parmi « fiables » inacceptables |
| Moteur embarqué | Non requalifié matériellement en C20 |
| Suffisance statistique | Insuffisante pour clôture produit |
| Qualification commerciale | Non établie |
| Poursuivre la recherche | **Oui** (orientation B), attendre décision propriétaire |

**Démontré :** diagnostic C19 ; réutilisation spatiale C3 ; gains rôles/lignes ; préservation totaux overlay.  
**Prometteur :** gen+structure ; autonomie simulée.  
**Insuffisamment qualifié :** généralisation large ; silent ≤ 1 % en autonomie ; Android/GPU ; commercial.

---

## 12. Livrables lab

```
experiments/v5_01_lab/tooling/c20_structure.py
experiments/v5_01_lab/tooling/c20_diagnose_c19.py
experiments/v5_01_lab/tooling/c20_eval.py
experiments/v5_01_lab/assets/corpus/real_public/results_c20/
  C20_ERROR_ORIGIN_DIAGNOSIS.json
  C20_LOSS_RELATION_MAP.json
  C20_SPATIAL_CAPABILITY_INVENTORY.json
  C20_DESIGN.json
  C20_INDEPENDENT.json
  C20_SUMMARY.json
  C20_VS_C19_N8.json
  C20_GEN_COMPLEMENTARITY.json
  C20_TRANSACTIONAL_PRESERVATION.json
  C20_CAPABILITY_MAP.json
  C20_MATERIAL_STATUS.json
  C20_LEGAL_COMMERCIAL_REGISTRY.json
  refs/
```

---

## 13. Arrêt du mandat

C20 est **livré**. Aucun engagement V5-02/V5-03 ni intégration Inventory.  
**Attente de la décision du propriétaire** avant tout nouveau cycle.
