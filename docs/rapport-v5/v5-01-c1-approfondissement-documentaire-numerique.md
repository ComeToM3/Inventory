# V5-01-C1 — Approfondissement de l'extraction et de l'interprétation des documents numériques

**Date :** 7 décembre 2026  
**Nature :** expérimentation documentaire hors produit — **aucune sélection définitive**, **aucune fusion**, **aucun développement fonctionnel V5**  
**Décisions propriétaire prises en compte :** report vision · report OCR/images · focus PDF texte · approfondir interprétation propre  
**Références :** Blueprint V5 · `Inventory-Technical-Sustainability.md` · V5-00…C3 · V5-01 · lab `experiments/v5_01_lab/`  
**Environnement :** worktree `Inventory-v5-01` · branche `experiment/v5-01` · appareil **moto g24 power**

---

## Verdict

Les capacités documentaires expérimentées atteignent une **maturité intermédiaire pertinente pour poursuivre V5-02 sur le périmètre PDF texte**, sous réserve d’arbitrages (empreinte Flutter/PdfBox, devises ambiguës, frais inclus dans sous-totaux, corpus réel utilisateur).

Ce n’est **pas** encore un niveau justifiant à lui seul l’intégration produit : la vérification humaine reste nécessaire, mais elle n’a plus à compenser systématiquement l’absence de structure — le moteur fournit des propositions typées, des relations et des alertes d’ambiguïté/cohérence.

Vision et OCR restent **reportés**, non abandonnés.

---

## 1. Travaux expérimentaux réalisés

1. Recentrage du lab V5-01 : parcours **PDF texte uniquement** (vision/OCR retirés du binaire, acquis documentés / archivés).
2. Extraction PdfBox enrichie : texte + **spans spatiaux** (page, x, y, largeur, hauteur) + pages séparées.
3. Moteur Dart `InventoryDocumentIntelligence` : rôles informationnels, lignes, montants, cohérence mathématique, statuts (`found` / `missing` / `ambiguous` / `contradicted`).
4. Corpus **dev (6)** / **eval (6)** avec oracles JSON ; tests unitaires d’interprétation (12/12) ; exécution sur appareil (12/12 PDF, 0 erreur native).
5. UI lab lisible : extraction, interprétation, relations, alertes, comparaison oracle.
6. Mesures d’empreinte chaîne documentaire sans tessdata/LiteRT.
7. APK release **0.2.0** installé sur le moto g24 power.

---

## 2. Technologies et mécanismes utilisés

| Couche | Technologie | Rôle |
|---|---|---|
| Extraction | `pdfbox-android` **2.0.27.0** (C2) | Texte + positions (`PDFTextStripper` / `TextPosition`) |
| Interprétation | Dart pur (`lib/document_intelligence/`) | Moteur propre Inventory, sans dépendance ML |
| UI lab | Flutter | Observation propriétaire |
| Non liés (reportés) | LiteRT, Tesseract, tessdata, EfficientNet | Conservés en référence C2 / archive, **absents du binaire C1** |

**Aucune nouvelle dépendance** au-delà du pin PdfBox déjà qualifié.

Mécanismes d’interprétation (généralisables, non marchands) :

- Reconstruction de lignes (texte brut ou regroupement spatial par bande Y).
- Détection monétaire localisée (`,` / `.`, CAD/USD/EUR, `$` ambigu).
- Étiquetage de rôles par lexique FR/EN (total, sous-total, taxes, remise, port, frais).
- Lignes d’achat : motif `qté × PU = montant`, colonnes spatiales, ou libellé + montant.
- Indice CAD lorsque **TPS/TVQ** présents (heuristique juridictionnelle, pas un commerçant).
- Contrôles : `sum(lignes)≈sous-total`, composition vers total, `qté×PU≈montant`.
- **Interdiction d’inventer** : champs absents → `missing` ; totaux concurrents → `ambiguous`.

---

## 3. Capacités d’extraction et d’interprétation obtenues

### Extraction (démontré sur appareil)

| Capacité | Statut | Observation |
|---|---|---|
| Texte PDF natif | Démontré | Toujours obtenu sur le corpus texte |
| Multi-pages | Démontré | `eval_multipage_fr` : 2 pages, 16 spans, lignes réparties |
| Spans spatiaux | Démontré | 4–26 spans / doc ; sert aux colonnes |
| Indépendance visuelle | Démontré | Représentation texte+géométrie, pas de rendu bitmap |
| PDF scanné / image | Hors périmètre C1 | Report OCR |

### Interprétation (démontré)

| Information | DEV (n=6) | EVAL (n=6) | Commentaire |
|---|---|---|---|
| Marchand / provenance | 6/6 ok | 6/6 ok | |
| Date | 6/6 ok | 5/6 ok | 1 format `03.09.2025` mal apparié à l’oracle |
| Référence | 4/6 ok | 6/6 ok | faux positifs / mismatch sur confirmations |
| Devise | 3/6 ok | 4/6 ok | `$` nu → non inventé (correct) ; TPS/TVQ → CAD |
| Total | 6/6 ok | 6/6 ok | y compris ambiguïté signalée (2 totaux) |
| Sous-total / taxes | selon présence | idem | agrégation TPS+TVQ ok |
| Lignes d’achat (count) | 6/6 ok | 6/6 ok | y compris 0 ligne (stationnement) |
| Remise / port / frais | partiel | partiel | détectés ; composition parfois divergente si frais déjà dans sous-total |
| Relations + math | oui | oui | alertes utiles (pas de silence sur incohérence) |

**Tests host (interprétation seule, texte synthétique dérivé des oracles) :** 12/12 passés.

---

## 4. Corpus et conditions

Emplacement : `experiments/v5_01_lab/assets/corpus/pdf_text/` (+ `CORPUS.md`).

| Split | Rôle | Documents |
|---|---|---|
| **dev** | Guidage du moteur | table FR/CAD, EN/USD, EUR+remise, qté×PU inline, montants à droite, confirmation minimale |
| **eval** | Généralisation | TPS/TVQ, fees+amount due, multipage, deux totaux, reçu sans lignes, description longue |

Oracles `*.oracle.json` : vérité de référence **expérimentale** (documents synthétiques représentatifs, non factures personnelles).

Limites : corpus généré (ReportLab), pas encore de factures utilisateur réelles ; langues FR/EN seulement.

---

## 5. Résultats détaillés et généralisation

Preuve : `experiments/v5_01_lab/results/v5_01_c1_log_full.txt`.

### EVAL (généralisation) — synthèse

| Document | Extract ms | Total | Lignes | Points saillants |
|---|---|---|---|---|
| ambiguous_totals | ~105 | ok (**ambiguous**) | 2/2 | Deux totaux détectés et signalés |
| en_fees_amount_due | ~115 | ok | 2/2 | Frais/sous-total : math **alerte** (double comptage structurel) |
| long_description | ~112 | ok | 1/1 | Date oracle mismatch ; ligne reconnue |
| multi_tax_ca | ~110 | ok | 2/2 | TPS+TVQ agrégées ; math ok |
| multipage_fr | ~117 | ok | 3/3 | Pages fusionnées correctement |
| parking_no_lines | ~81 | ok | 0/0 | Pas d’invention de lignes |

Le moteur **généralise** au-delà des layouts dev pour totaux, marchands et comptes de lignes. Les écarts restants portent surtout sur devise ambiguë, dates atypiques, et sémantique « frais déjà inclus dans sous-total ».

### Qualité informationnelle (grille demandée)

| Catégorie | Constat |
|---|---|
| Correctement extraites | Texte et spans PDF sur 12/12 |
| Correctement interprétées | Totaux et lignes majoritairement ; marchands stables |
| Présentes non reconnues | Certaines références ; devise `$` ; parfois détail qté/PU hors colonnes claires |
| Incorrectes | Date ponctuelle ; référence fantôme sur confirmation |
| Ambiguës | Multi-totaux (signalés) ; `$` (non forcé) |
| Inventées | **Aucun total inventé** observé lorsque absent de l’oracle |
| Corrections nécessaires | Revue devise, frais vs lignes, libellés longs |

Extraction vs interprétation : les échecs C1 sont **presque tous interprétation/sémantique**, pas PdfBox (sauf premier cold start ~500 ms).

---

## 6. Erreurs, ambiguïtés, limites

1. **`$` sans CAD/USD** : refus d’assigner une devise (honnete) — l’utilisateur doit trancher.
2. **Frais inclus dans sous-total** : la composition mathématique alerte (souhaitable) mais l’UX future devra expliquer l’écart.
3. **Remise + TVA** (EUR) : ordre des rôles / signe peut produire alertes même si total label ok.
4. **Dates** `jj.mm.aaaa` : couverture inégale.
5. **Cold start PdfBox** : première extraction ~0,5 s, suivantes ~40–120 ms.
6. Corpus synthétique ≠ diversité fiscale réelle (Uber, Amazon, tickets PDF hétérogènes).
7. Pas de modèle de données produit / pas d’Analyse.

---

## 7. Gains vs opérations manuelles

| Tâche | Manuel | Assisté C1 (observé) | Appréciation |
|---|---|---|---|
| Recopier total + marchand + date d’un PDF texte | 30–90 s | <0,2 s + revue 10–20 s | **Gain net** si revue courte |
| Saisir 3 lignes + taxes | 1–3 min | proposition + validation | **Gain** sur tables régulières |
| Document ambigu (2 totaux) | lecture attentive | alerte explicite | **Aide** à ne pas valider le mauvais total |
| Devise `$` | contexte utilisateur | champ ambiguous/missing | N’accélère pas — **évite l’erreur silencieuse** |

L’effort total (acquisition → confirmation) reste dominé par la **vérification** ; le moteur réduit la saisie, pas le jugement.

---

## 8. Empreinte informatique (chaîne documentaire)

| Métrique | V5-01 (vision+OCR+PDF) | V5-01-C1 (PDF seul) | Nature |
|---|---|---|---|
| APK release | ~112 Mo | **~56,4 Mo** | Mesuré |
| AAR PdfBox 2.0.27.0 | — | **~3,1 Mo** | Mesuré cache Gradle |
| Assets tessdata+modèle | ~25 Mo | **0** (non embarqués) | |
| Extract PDF | 50–500 ms | 34–509 ms (cold) / ~40–120 ms | Mesuré device |
| JVM used pendant corpus | — | ~17–20 Mo indicatif | Runtime only |
| Répété 12 docs | — | stable, 0 crash | Démontré |
| Offline | oui | oui | Démontré (local PdfBox) |

Le reste de l’APK (~53 Mo) est surtout **runtime Flutter** du lab, non PdfBox. Pour Inventory produit, l’ajout marginal attendu est de l’ordre de **PdfBox + code Dart**, pas d’un second Flutter engine — **estimation**, à mesurer lors d’une intégration réelle.

Packaging V5-01 (R8/JPX) : **contourné** en C1 par absence de minify problématique sur cette chaîne ; minify toujours off en lab.

Conformité sobriété (`Inventory-Technical-Sustainability`) : meilleure que V5-01 complet ; **pas encore** une preuve d’impact négligeable sur l’app produit.

---

## 9. Sécurité et maintenabilité

| Point | Constat |
|---|---|
| OSV.pdfbox-android 2.0.27.0 | 0 vulnérabilité signalée (2026-12-07) |
| Licence | Apache-2.0 (C1/C2) |
| Sources / pins | Reproductibles |
| Remplacement extracteur | Possible : moteur Dart consomme `ExtractedDocument` abstrait |
| Vision/OCR | Reportés sans destruction des connaissances V5-01 |
| Autonomie locale | Aucun service distant |

---

## 10. Capacités expérimentables par le propriétaire

- App **`io.github.cometom3.v5_01_lab` v0.2.0** (release) sur moto g24 power.
- Boutons : PDF libre · corpus DEV · corpus EVAL.
- Écran : texte extrait (aperçu), champs interprétés avec **statut**, lignes, relations, contrôles math, alertes.
- Worktree : `C:/Users/ComeToM3/Dev/Inventory-v5-01` · `cd experiments/v5_01_lab && flutter run --release`
- Journal device (debug) : `v5_01_c1_log_latest.txt` sous stockage app.

Ce lab **ne préfigure pas** l’UI Inventory.

---

## 11. Évolutions possibles du moteur propre

Par ordre de proportionnalité (hypothèses / pistes, non engagées) :

1. Normalisation de dates et références plus robuste.
2. Modèle de « total candidat » avec ranking explicite (paid vs before discount).
3. Classification frais/remise vs ligne via position + lexique élargi.
4. Profiles locaux (CA/EU) sans hardcoder de commerçants.
5. Apprentissage à partir des **corrections utilisateur** (données Inventory) — ultérieur, hors mandat.
6. Réintroduction OCR **uniquement** si le PDF texte est insuffisant (pipeline déjà séparé).

---

## 12. Recommandations pour la sélection technologique V5-02

> **Recommandations ≠ décision.**

| Sujet | Recommandation | Motif |
|---|---|---|
| PdfBox-Android 2.0.27.0 | **Retenir comme candidate extraction PDF texte** | Qualité, local, pin déjà qualifié, structure utile |
| Moteur d’interprétation Inventory (Dart) | **Approfondir / retenir comme direction** | Indépendant de l’extracteur ; propositions + ambiguïtés ; tests |
| Vision biens | **Maintenir le report** | Pertinence V5-01 insuffisante |
| OCR / images | **Maintenir le report** | Hors besoin immédiat si PDF texte prioritaire |
| Nouvelle stack NLP/ML documentaire | **Ne pas introduire maintenant** | Non nécessaire pour le niveau atteint ; sobriété |
| Intégration produit | **Conditionner à V5-02 + corpus réel + modèle document multi-biens** | Écart structurel V5-00/C3 non levé |

### Arbitrages V5-02 suggérés

1. Valider sur **factures/reçus numériques réels** du propriétaire.  
2. Trancher le niveau d’ambition (en-tête vs lignes+taxes).  
3. Définir le contrat UX : proposition / confiance / jamais auto-validation.  
4. Mesurer l’empreinte **dans** l’APK Inventory (pas seulement le lab).  
5. Avancer le modèle documentaire partagé (refcount) avant Analyse.

---

## 13. Distinctions de preuve

| Affirmation | Statut |
|---|---|
| PdfBox extrait texte+spans offline sur corpus | **Démontré** |
| Interprétation total/lignes/marchand sur eval | **Démontré** (synthétique) |
| Alertes multi-totaux et math | **Démontré** |
| Pertinence sur documents utilisateur réels | **À vérifier** |
| Gain de temps net en usage quotidien Inventory | **Hypothèse** plausible, non mesurée in situ |
| Empreinte +3 Mo PdfBox dans Inventory | **Estimation** |
| Maturité suffisante pour coder V5 produit | **Non** sans arbitrage propriétaire |

---

## 14. Fin de mandat V5-01-C1

Livrables : ce rapport + lab actualisé (v0.2.0) sur `experiment/v5-01`.

**V5-02 et le développement fonctionnel définitif ne sont pas engagés.**
