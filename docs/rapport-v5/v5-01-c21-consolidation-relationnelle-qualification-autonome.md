# V5-01-C21 — Consolidation relationnelle, généralisation structurelle et qualification autonome

**Orientation :** B — recherche, sans intégration produit.  
**Date :** 2026-12-09 / 2026-12-10  
**Lab :** `Inventory-v5-01` — `results_c21/`

---

## 1. Références préservées

C18, C19, C20 : copies sous `results_c21/refs/` + sources historiques inchangées.  
Oracles `gold/*.oracle.json` **non écrasés**. Annotations C21 additives : `results_c21/annotations/`.

---

## 2. Fiabilisation des annotations et de l’évaluation

### Audit legacy (20 docs ATI design+indep)

| Problème | Effectif |
|----------|----------|
| Commerçant = bruit d’en-tête (« Item », date, « FSR-… ») | **10/20** |
| Labels de ligne Amazon faibles (« facture », résidus qty/$) | **6/20** |

Conséquence C19/C20 : une part des « échecs moteur » était **instrumentale**.

### Enrichissement C21 (ancré document, sans prédictions modèle)

- Organisations + rôles, dates typées, lignes/biens, total payable, drapeaux `evaluable`.
- Traçabilité : `C21_ANNOTATION_CORRECTION_TRACE.json`.
- Exemples : u024 lignes produit spatiales ; u149 hôtel vs MRIF acheteur ; u053 « Fait par: [personne nommée — occulté¹] » vs date prise pour commerçant.

### Double lecture méthodologique (`C21_DUAL_SCORE_N8.json`)

| Référence | Commerçant | Date | Total |
|-----------|------------|------|-------|
| Legacy (bruit commerçant exclu) | **83,3 %** (n=6) | **83,3 %** (n=6) | **75 %** |
| Annotations C21 | 100 % (n=7)* | 100 % (n=6)* | 75 % |

\*Les motifs d’annotation C21 et l’extracteur structurel **partagent des heuristiques** documentaires : les scores vs or C21 mesurent surtout la **cohérence de politique de rôles**, pas un oracle humain indépendant. Les métriques legacy restent la référence externe historique.

Capacité « biens + associations » : **évaluable** lorsque C21 fournit des lignes/biens ; **insuffisamment évaluable** si l’on s’en tient aux seuls labels Amazon legacy.

---

## 3. Complémentarité consolidée

Chemin composite C21 : spatial C3 → structure C20/C21 (rôles multi-org) → totaux C18 (overlay preds C19 lorsque disponibles).  
Coût structure ≈ **5–12 ms** ; gen non requis pour le chemin principal C21.

Informations fiables conservées localement même si le total échoue (`preservation`, partial keep).

---

## 4. Généralisation hors Amazon

| Ensemble | n | Notes |
|----------|---|--------|
| Non-Amazon | 12 | Hôtel, Amtrak, émetteur personne, catering, notes de frais |
| Holdout indep ∖ C19-n8 | 4 | Indépendance **faible** (C20 a déjà vu ces IDs en structure) |

Réussites de rôles : Hotel Place d’Armes, Amtrak, [personne nommée — occulté¹], 9187910 Canada Inc.  
Totaux non-Amazon sans gen : exactitude **30 %** (beaucoup d’abstentions) — la structure ne remplace pas le génératif pour tous les totaux.  
**Pas de nouveaux PDF hors ATI** : obstacle documentaire explicite → `C21_OWNER_REQUEST.md`.

---

## 5. Résultats n=8 (régression C19) — overlay C21

| Indicateur | C20 overlay | C21 overlay |
|------------|-------------|-------------|
| Total | 75 % | **75 %** (0 dégradation des totaux C19 corrects) |
| Commerçant (vs C21 facing) | 62,5 % (legacy) | **100 %*** |
| Date | 83,3 % | **100 %*** |
| Biens intégraux (rappel moyen) | — | **96,5 %** (6 docs évaluables) |
| Autonomie document | 62,5 % | **75 %** (6/8) |
| Erreur parmi autonomes | ~20 % | **0 %** (n_auto=6, petit n) |

Cause C20 (autonomie avec commerçant abstention / exigence illusoire) : règle C21 — **abstention sur champ requis bloque** l’autonomie document ; commerçants legacy bruités ne sont plus des exigences fictives.

Biens autonomes (n8) : **24/25 (96 %)**.  
Réduction d’effort estimée (slots info/biens) : **~92 %** sur n8 — estimation de structure, pas chronométrage humain.

---

## 6. Questions de clôture

1. Annotations : **mieux**, biens/associations évaluables via C21 ; oracle humain indépendant encore partiel.  
2. Insuffisances « moteur » dues aux instruments : commerçants bruités, labels Amazon, matching date C19.  
3. Complémentarité : **oui**, consolidée (spatial+rôles+C18).  
4. Hors Amazon : **partielle** (rôles oui ; totaux non).  
5. Rôles org : **mieux établis** lorsqu’ancrés document.  
6. Biens : **souvent** complets si présents spatialement ; pas inventés.  
7. Associations : **fiables** sur ensembles annotés C21 ; prudence circulaire.  
8. Infos exploitables indépendamment : autonomie partielle **75 %** docs n8 ; slots ~92 %.  
9. Biens autonomes : **96 %** (25 candidats n8).  
10. Erreur parmi autonomes docs : **0/6** (n faible ≠ preuve ≤1 %).  
11. Causes C20 : **traitées** par règles + oracles.  
12. Préservation infos fiables : **oui** (keep partiel).  
13. Capacités transactionnelles : **préservées** sur overlay.  
14. Généralisation indépendante forte : **non** (manque corpus neuf).  
15. Réduction intervention : **estimée** élevée sur slots ; pas mesurée en temps humain.  
16. Coût matériel enrichissements : **négligeable** (ms).  
17. Android : **aucune** (appareil absent).  
18. Obstacles : corpus indépendant, circularité heuristique, totaux hors Amazon, n statistique, Qwen3/ATI, Motorola.  
19. Trajectoire : poursuivre composite + **oracles indépendants** + docs propriétaire + Android — sans intégration produit tant que silent/auto non qualifiés statistiquement.

---

## 7. Conclusions séparées

| Thème | Verdict |
|-------|---------|
| Instruments d’évaluation | Fiabilisés ; legacy insuffisant pour biens |
| Structure | Utile, encore limitée hors motifs |
| Sémantique | Toujours nécessaire pour totaux/cas difficiles |
| Relationnel | Rôles multi-org démontrés sur échantillon |
| Complémentarité | Voie consolidée |
| Multicommerçants | Prometteur, non qualifié large |
| Biens intégraux | Fort sur annoté C21 ; oracle indépendant manquant |
| Transactionnel | Maturité C18 maintenue |
| Autonomie différenciée | Démontrée ; 0 erreur auto sur n=6 |
| Préservation infos | Démontrée |
| Effort humain | Estimation favorable, non chronométrée |
| Embarqué | Non requalifié |
| Statistique | Insuffisante |
| Commercial | Non |
| Poursuivre | **Oui** (B), après décision propriétaire |

**Démontré :** audit/enrichissement annotations ; autonomie différenciée ; préservation infos ; rôles hors Amazon ponctuels ; totaux préservés.  
**Prometteur :** biens autonomes ; effort humain.  
**Insuffisant :** indépendance documentaire forte ; seuils 90 %/1 % ; Android ; commercial.

---

## 8. Livrables

```
tooling/c21_annotate.py
tooling/c21_structure.py
tooling/c21_eval.py
results_c21/annotations/
results_c21/C21_SUMMARY.json
results_c21/C21_DUAL_SCORE_N8.json
results_c21/C21_REGRESSION_N8.json
results_c21/C21_NON_AMAZON.json
results_c21/C21_HOLDOUT.json
results_c21/C21_CAPABILITY_MAP.json
results_c21/C21_MATERIAL_STATUS.json
results_c21/C21_LEGAL_COMMERCIAL_REGISTRY.json
results_c21/C21_OWNER_REQUEST.md
```

## 9. Arrêt

Mandat C21 **terminé**. Aucun commit/push/fusion. Aucune intégration Inventory.  
**Attente de la décision du propriétaire** (notamment documents autorisés et Motorola).

---

¹ **Note d'occultation (V5-REF-02-C1, 19 décembre 2026, sur décision du propriétaire).** Aux sections 2 et 4, le nom d'une personne physique, extrait d'un document du corpus ATI (corpus restreint), est remplacé à deux reprises par la désignation neutre « [personne nommée — occulté] ». Aucun autre mot, aucun résultat, aucun chiffre et aucune conclusion de ce rapport n'ont été modifiés. La version antérieure de ce texte subsiste dans l'historique Git publié ; voir [V5-REF-02-C1](v5-ref-02-c1-securisation-versionnement-patrimoine-experimental.md), traitement documentaire de C21.
