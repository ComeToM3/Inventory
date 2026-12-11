# V5-01-C3 — Consolidation du moteur d'intelligence documentaire Inventory

**Date :** 8 décembre 2026  
**Nature :** consolidation expérimentale hors produit — **aucune validation de V5-02**, **aucun V5-03**, **aucun commit / push / fusion**  
**Environnement :** worktree `Inventory-v5-01` · branche `experiment/v5-01` · lab `experiments/v5_01_lab/` **0.3.0+3**  
**Références :** Blueprint V5 · V5-01-C1 · V5-01-C2 · V5-02 (validation suspendue) · documents directeurs

---

## Verdict (soumis au propriétaire)

| Question | Verdict | Nature |
|---|---|---|
| PdfBox (extraction) | **Pertinente** (confirmée avec spans spatiaux) | Démontré |
| Contribution structure spatiale | **Utile mais insuffisante seule** ; C1+spatial peut même dégrader le marchand | Démontré |
| Mécanismes fondamentaux C3 | **Améliorés** (parse monétaire, totaux multi-montants, abstention) | Démontré |
| Fiabilité des propositions | **Améliorée sur totaux/erreurs silencieuses**, encore insuffisante globalement | Démontré |
| Généralisation (EVAL indépendant) | **Partielle** — mieux que C1, loin d’une assistance fiable | Démontré |
| Valeur utilisateur | **En hausse mesurable du risque cognitif**, gain d’effort encore faible | Mesuré + estimé |
| Viabilité approche propre Inventory | **Viable comme socle à poursuivre avec discernement**, pas mature pour sélection confiante | Jugement |
| Preuves pour reprendre validation V5-02 | **Toujours insuffisantes** | Jugement |

---

## 1. Analyse des fondements du moteur initial (C1)

Le moteur C1 combinait : reconstruction de lignes (texte ou bandes Y), lexique FR/EN de rôles, parse monétaire simple, lignes d’achat, contrôles mathématiques.

**Faiblesses structurelles mises en évidence par C2 :**
- choix systématique du **dernier** montant d’une ligne (fatal sur tableaux Amazon multi-colonnes) ;
- parse monétaire **aveugle aux milliers** (`10,693.02` → `693.02`) ;
- marchand = première ligne non filtrée (paiements, en-têtes) ;
- dates/références trop permissives → faux positifs « found » ;
- évaluation C2 surtout en **texte plat** → sous-exploitation des spans déjà produits par PdfBox ;
- géométrie existante mais **non déterminante** dans la décision de rôle.

Baseline C1 figée et reproductible : `lib/document_intelligence/baseline_c1/` + `engine_c1.dart` / `money_c1.dart` (`InventoryDocumentIntelligenceC1`).

---

## 2. Limites méthodologiques corrigées

| Limite C2 | Correction C3 |
|---|---|
| Éval C2 ≈ texte plat | Baseline **c1_plain** vs **c1_spatial** vs **c3_plain** vs **c3_spatial** |
| Corpus unique pour tout | **DEV** = échantillon C2 (n=72) · **EVAL indépendant** hold-out dédupliqué (n=39) |
| Oracles auto ≈ vérité | Statut explicite : semi-auto ; **aucune validation humaine exhaustive** (`GOLD_VERIFICATION_STATUS.json`) |
| Amélioration confondue avec méthodo | Attribution séparée spatial vs consolidation |

**Indépendance EVAL :** unités hors `EVAL_SET` C2 ; ≤3 / paquet ; filtre de proximité de pages. Chevauchement de *paquets* sources avec DEV possible (14) — signalé dans `C3_SPLITS.json`.  
**Représentativité :** encore ATI Québec ; restaurant hold-out limité ; n EVAL commercial = 36 — **insuffisance signalée**.

---

## 3. Mécanismes consolidés et justification

1. **`spatial.dart`** — lignes par bandes Y, centres de colonnes monétaires, association spans numériques.  
2. **`money.dart` C3** — milliers US/EU/espaces ; positions start/end ; choix du montant *après* libellé ; parenthèses comptables.  
3. **Rôles multi-montants** — pour total/sous-total : préférer le **plus grand / premier pertinent**, plus le dernier (taxes).  
4. **Marchand** — filtre élargi + indice domaine Amazon généralisable (pas de règle marchand ad hoc multi-enseignes).  
5. **Date** — prioriser libellés ; sans libellé → `lowConfidence` / `ambiguous` / `missing` (abstention).  
6. **Références** — motifs plus stricts ; évitement MRIF ATI hors contexte facture.  
7. **Portillons mathématiques** — rétrogradation `ambiguous` / `lowConfidence` si composition incohérente.  
8. **Lignes spatiales** — abstention si libellé non textuel / en-tête / sans motif décimal fiable.

---

## 4. Réutilisé / adapté / remplacé

| Élément | Sort |
|---|---|
| PdfBox-Android 2.0.27.0 | Réutilisé |
| API `DocumentInterpretation` / statuts | Réutilisée / enrichie d’usage |
| Lexiques de rôles FR/EN | Adaptés |
| Rebuild lignes spatial C1 | Extrait vers `spatial.dart` + colonnes |
| `MoneyParser` C1 | Remplacé (C1 conservé à part) |
| Sélection dernier montant | Remplacée |
| Vision / OCR | Toujours reportés |
| Règles par commerçant | Non introduites (sauf indice domaine Amazon générique) |

---

## 5. Contribution des informations spatiales

Sur **EVAL indépendant** (démontré) :

| Mode | Total correct | Total erreur silencieuse | Marchand correct | Précision lignes |
|---|---:|---:|---:|---:|
| C1 plain | 44,4 % | 11,1 % | 47,2 % | 0,533 |
| C1 spatial | 44,4 % | 8,3 % | **27,8 %** ↓ | 0,387 ↓ |
| C3 plain | **52,8 %** | 5,6 % | **72,2 %** | 0,533 |
| C3 spatial | **52,8 %** | **2,8 %** | 61,1 % | 0,428 |

**Lecture :** la géométrie **seule** (C1 spatial) n’améliore pas les totaux et **dégrade** le marchand/lignes. La consolidation C3 porte l’essentiel du gain ; le spatial C3 réduit encore les erreurs silencieuses de total, au prix d’un peu de précision de lignes et d’un marchand un peu moins bon qu’en C3 plain.

Extraction spatiale hôte : PdfBox 2.0.27 + `PdfBoxSpatialExtract` — **111/111** unités DEV+EVAL OK.

---

## 6. Corpus DEV / EVAL

- **DEV (n=72)** : ancien EVAL C2 — orientation des corrections uniquement.  
- **EVAL indépendant (n=39)** : hold-out ; catégories : amazon 11, invoice_other 16, restaurant 5, other 4, ati_cover 3.  
- Artefacts : `C3_SPLITS.json`, `spatial_extract/`, `units/`.

---

## 7. Qualité et limites des références

- Génération : `independent_label_patterns_v1` (module distinct du moteur).  
- **Vérification humaine exhaustive : non réalisée.**  
- Fichier : `GOLD_VERIFICATION_STATUS.json`.  
- 44/72 DEV marqués `human_certain` par heuristique — **≠ validation humaine**.  
- Le propriétaire peut confronter `owner_pack_c3/` + PDF unitaires.

---

## 8. Résultats comparatifs (EVAL indépendant — référence de généralisation)

### Totaux (commercial n=36)

| | C1 plain | C3 spatial |
|---|---:|---:|
| Correct | 44,4 % | **52,8 %** |
| Erreur silencieuse | 11,1 % | **2,8 %** |
| Inventés (total absent oracle) | 0 | 1 |

### DEV (non preuve de généralisation)

| | C1 plain | C3 spatial |
|---|---:|---:|
| Total correct | 40,3 % | **62,7 %** |
| Total silencieux | 22,4 % | **1,5 %** |

L’écart DEV ≫ EVAL rappelle le risque de sur-ajustement : les gains EVAL sont **réels mais modestes**.

Détails : `results_c3/C3_COMPARATIVE_SUMMARY.json`, `*_detail.json`.

---

## 9. Erreurs silencieuses et abstentions

- **Réduction nette** des totaux silencieux (11,1 % → 2,8 % EVAL ; 22,4 % → 1,5 % DEV).  
- Dates : moins de faux positifs « found » (davantage `missing` / `lowConfidence`) — **abstention préférée**.  
- Marchand : silences ↓ (38,9 % → 27,8 % spatial ; **16,7 %** en C3 plain).  
- Soft/abstention total (status soft) : 7/36 commercial en C3.  
- **1 total inventé** en C3 spatial sur EVAL — régression mineure à surveiller.  
- L’abstention n’est **pas** systématique : couverture total correct augmente en parallèle.

---

## 10. Capacités de généralisation démontrées

Démontré sur hold-out : meilleure lecture des totaux multi-montants et milliers ; meilleure discipline d’incertitude ; marchand plus fiable (surtout C3 plain).

**Non démontré :** exactitude dominante des lignes d’achat, taxes/sous-totaux, références ; niveau d’assistance « vérifier peu ». Corpus EVAL petit et biaisé.

---

## 11. Améliorations et régressions

**Améliorations :** totaux, erreurs silencieuses, marchand (C3), risque cognitif estimé (24 → 11), parse monétaire, méthodo comparative.

**Régressions / coûts :** précision lignes en spatial encore inférieure au plain ; C1 spatial seul nuisible ; 1 invention spatiale ; complexité code ↑ (`spatial.dart`, portillons).

---

## 12. Sobriété et maintenabilité

- Aucune nouvelle dépendance produit / lab runtime.  
- PdfBox inchangé.  
- Moteur Dart local, sans cloud.  
- Complexité : modules séparés C1 figé / C3 — coût de maintenance accru mais traçable.  
- Perf hôte : dump comparatif 111 docs ~4 s (tests). Mesures appareil : **voir §15**.

---

## 13. Pertinence réelle de l’assistance

| Classe d’effort (estimée) EVAL | C1 plain | C3 spatial |
|---|---:|---:|
| `assistance_reduces_effort` | 2 | 3 |
| `assistance_partial_value` | 10 | 22 |
| `increased_cognitive_load_risk` | 24 | **11** |
| `no_value_expected` | 3 | 3 |

**Mesuré :** exactitudes / silences. **Estimé :** classes d’effort (non chronométrées utilisateur).

La charge de vérification reste nécessaire ; elle est **moins piégée** par des totaux faux « found », mais le gain net d’effort reste **limité**.

---

## 14. Limitations persistantes

- Tableaux fiscaux complexes / multi-pages fragmentés.  
- Lignes d’achat : rappel/précision insuffisants pour saisie fiable.  
- Taxes / sous-totaux peu scorés.  
- Oracles et corpus : limites de preuve.  
- Scans dégradés (OCR reporté).  
- Pas de seuil de succès imposé au propriétaire.

Obstacle fondamental ? **Non démontré** à ce stade : les gains généralisables (montants, abstention, multi-colonnes) indiquent une marge utile sans pivot technologique immédiat. En revanche, **rien ne justifie encore de valider V5-02**.

---

## 15. Capacités expérimentables par le propriétaire

- Lab **0.3.0+3** : statuts colorés, justifications (`evidence`), relations, alertes.  
- Sélecteur PDF local (unités `real_public/units/`, owner packs).  
- Fiches : `owner_pack_c3/README.md`.  
- Baseline C1 conservée pour comparaison conceptuelle.  
- APK release : `experiments/v5_01_lab/build/app/outputs/flutter-apk/app-release.apk`  
- **Appareil Android :** aucun appareil `adb` connecté au moment de la livraison ; APK release **0.3.0+3** produit et prêt à installer. Parcours natif PdfBox+spans **non redémontré** sur moto g24 dans ce mandat (hôte spatial PdfBox 2.0.27 démontré). Distinction hôte vs appareil maintenue.

---

## 16. Conséquences sur V5-02

- PdfBox + moteur propre : **orientation toujours cohérente**, maturité interprétation **insuffisante** pour validation confiante.  
- **Ne pas valider V5-02** sur ces seules preuves.  
- **Ne pas engager V5-03.**  
- Suite possible (hors mandat) : améliorer lignes/taxes avec géométrie sans sur-fit DEV ; enrichir corpus utilisateur volontaire ; vérification humaine d’oracles EVAL.

---

## Verdicts séparés

1. **PdfBox** — pertinente.  
2. **Structure spatiale** — contributive surtout *avec* consolidation ; dangereuse si branchée naïvement sur C1.  
3. **Mécanismes fondamentaux** — maturité intermédiaire améliorée, pas aboutie.  
4. **Fiabilité** — mieux sur totaux (moins de silences), encore trop d’erreurs ailleurs.  
5. **Généralisation** — partielle, démontrée sur petit hold-out.  
6. **Valeur assistance** — mieux qu’en C2 figé, insuffisante pour réduire fortement l’effort.  
7. **Viabilité approche propre** — oui comme socle expérimental à poursuivre avec discipline ; non comme preuve de sélection.  
8. **Reprise validation V5-02** — **non**.

Mandat C3 **arrêté** après livraison du rapport et du laboratoire actualisé.
