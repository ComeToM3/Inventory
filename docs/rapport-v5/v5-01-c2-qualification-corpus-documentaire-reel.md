# V5-01-C2 — Qualification expérimentale sur corpus documentaire réel et diversifié

**Date :** 7 décembre 2026  
**Nature :** qualification expérimentale hors produit — **aucune validation de V5-02**, **aucun engagement de V5-03**, **aucune fusion / commit / push**  
**Environnement :** worktree `Inventory-v5-01` · branche `experiment/v5-01` · lab `experiments/v5_01_lab/`  
**Références :** Blueprint V5 · V5-00…C3 · V5-01 · V5-01-C1 · V5-02 (proposé, validation suspendue) · `Inventory-Technical-Sustainability.md`

---

## Verdict (soumis au propriétaire)

| Question | Verdict | Nature |
|---|---|---|
| Technologie d’extraction PDF texte (PdfBox) | **Pertinente** sur documents numériques à calque texte authentiques | Démontré |
| Approche d’interprétation propre Inventory | **Partiellement pertinente**, structure utile, généralisation insuffisante | Démontré |
| Capacité de généralisation vs V5-01-C1 | **Non démontrée au niveau du corpus synthétique** | Démontré |
| Valeur réelle d’assistance utilisateur | **Limitée** sur moteur figé ; risque d’erreurs silencieuses | Mesuré + estimé |
| Preuves suffisantes pour reprendre la validation V5-02 | **Non** — preuves insuffisantes / non concluantes pour valider la sélection proposée | Jugement sur preuves |

Un verdict défavorable ou non concluant est un **résultat expérimental acceptable**. Il n’autorise pas automatiquement un mandat correctif, une nouvelle sélection, ni V5-03.

---

## 1. Composition, provenance et représentativité du corpus

### Collecte

- Source : publications ATI (accès à l’information) d’organismes publics québécois (pages `quebec.ca` / ministères), documents commerciaux déjà publics.
- Paquets téléchargés : **52** archives PDF (~397 Mo) → manifeste `PACKAGE_MANIFEST.json`.
- Unités documentaires découpées : **159** PDF (`units/u001.pdf` …).
- Échantillon d’évaluation stratifié : **72** unités (`EVAL_SET.json`).

### Diversité observée (échantillon 72)

| Catégorie | n | Commentaire |
|---|---:|---|
| amazon_invoice | 22 | Factures Amazon authentiques (souvent multi-colonnes fiscales) |
| invoice_other | 22 | Services, funérailles, voyages, fournisseurs divers |
| restaurant_receipt | 14 | Reçus / factures restauration & hospitalité |
| other_commercialish | 6 | Documents commerciaux hétérogènes |
| ati_cover_letter | 5 | Lettres ATI (atypiques, non factures) |
| card_statement_like | 3 | Relevés / agrégats transactionnels |

Corpus élargi hors échantillon : 159 unités / 34 paquets text-likely (Amazon, restaurants, listes d’achats, missions, etc.).

### Provenance et conditions

Voir `experiments/v5_01_lab/assets/corpus/real_public/CORPUS.md`.

- Authentiques, légalement publiés, texte souvent directement extractible.
- Usage local d’évaluation uniquement ; pas d’envoi à des services externes.
- **Aucun corpus synthétique** n’a remplacé ce corpus réel.

### Limites de représentativité (obstacle explicite)

Un corpus B2C « panier commerçants grand public » librement redistribuable (50–100 factures privées anonymisées) **n’était pas accessible** sans violer la confidentialité ou substituer des modèles pédagogiques.

L’ATI public est le meilleur corpus **authentique** obtenu. Biais : dépenses / représentation gouvernementales, sur-représentation Amazon institutionnel, peu de tickets de caisse grand public hors ce contexte.  
**La représentativité Inventory utilisateur final n’est donc que partielle** — signalé au propriétaire plutôt que contourné.

---

## 2. Conditions et méthodologie d’évaluation

1. **Chaîne figée** : aucune modification du moteur `InventoryDocumentIntelligence` ni de l’extracteur pour s’adapter au corpus.
2. **Oracles indépendants** : construits depuis le texte documentaire par motifs d’étiquettes distincts du moteur (`gold/*.oracle.json`, méthode `independent_label_patterns_v1`) — **jamais** depuis les sorties du moteur évalué.
3. **Extraction** : PdfBox **2.0.27** (JAR `pdfbox-app`, même famille que `pdfbox-android` 2.0.27.0) sur chaque unité de l’échantillon ; comparaison à pypdf hôte.
4. **Interprétation** : moteur Dart figé via `flutter test test/c2_real_corpus_eval_test.dart` sur textes PdfBox.
5. **Échecs conservés** : aucune correction des prédictions avant enregistrement.
6. **Effort utilisateur** : classes d’effort **estimées** (non chronométrées sur utilisateurs).

Cas où une interprétation humaine certaine est impossible : marqués `human_certain=false` / `uncertain_fields` (ex. scans dégradés). **44/72** oracles jugés certains ; **28/72** avec incertitude documentée.

---

## 3. Version exacte de la chaîne documentaire évaluée

| Élément | Valeur |
|---|---|
| Lab | `v5_01_lab` **0.2.0+2** |
| Extraction évaluée C2 | Apache PdfBox **2.0.27** (`pdfbox-app`) — équivalent de génération à `pdfbox-android` **2.0.27.0** (C1/C2) |
| Interprétation | `InventoryDocumentIntelligence` (Dart pur) |
| Adaptation | **aucune** |
| Empreintes SHA-256 | `assets/corpus/real_public/ENGINE_SHA256.txt` |
| Pin d’exécution | `predictions/ENGINE_PIN.json` (2026-12-08T02:28:33Z UTC) |

```
c83468eca975dd83132276f4dfbb99af50f6e3b8ce0e630d67ee257053ccf20d  engine.dart
4734bd82240669a58c655306775c6c1a5767e06bdb405e30957077c588a7b15f  models.dart
27295972f24b8f7ed8e7bb8931b85ec5a74b08da4af321e1c96532617f8e0ec4  money.dart
```

---

## 4. Résultats détaillés (accès)

- Agrégats : `results/C2_EVAL_SUMMARY.json`
- Détail par document : `results/C2_EVAL_RESULTS.json`
- Fiches propriétaire (extraits) : `owner_pack/README.md`
- PDF unitaires : `units/` ; textes : `pdfbox_extract/`, `unit_texts/`

Le laboratoire Android existant reste utilisable : ouverture locale des PDF via sélecteur de fichiers (parcours déjà présent), sans dépendance réseau.

---

## 5. Qualité de l’extraction

| Mesure | Résultat | Nature |
|---|---|---|
| Succès PdfBox sur échantillon | **72/72** | Démontré |
| Temps moyen ExtractText | ~989 ms / unité (hôte Java ; indicative) | Mesuré hôte |
| Ratio caractères PdfBox / pypdf | ~0,99 en moyenne | Mesuré |
| Textes vides | 0 | Démontré |

### Observations

- Sur PDF à calque texte authentiques, PdfBox restitue un texte exploitable, globalement aligné avec pypdf.
- **Organisation / tableaux** : les factures Amazon multi-colonnes produisent des lignes aplaties du type `Total $21.98 $1.10 $2.20 $3.30` — l’information est présente mais la structure tabulaire n’est pas préservée comme grille. Cause : **structure PDF + stripper texte**, pas une panne d’outil.
- **Scans / calques dégradés** : 5 unités de l’échantillon marquées `degraded` (ex. `u005`) — caractères altérés (`SOUS·- TOTAL`, montants abîmés). Limite **documentaire / OCR préalable**, hors périmètre OCR Inventory (reporté).
- Continuité multi-pages : OK lorsque le découpage d’unité conserve les pages liées ; certaines unités issues de paquets restent fragmentaires (heuristique de découpage).

**Conclusion extraction :** la technologie PdfBox demeure une base **pertinente** pour le périmètre PDF texte. Les échecs d’interprétation observés ne s’expliquent en général **pas** par une extraction vide, mais par la perte de structure tabulaire et/ou la logique d’interprétation.

---

## 6. Qualité de l’interprétation

Périmètre commercial scorable : **n = 67** (hors lettres ATI).

### Taux par champ (documents commerciaux)

| Champ | Correct | Erreur silencieuse | Manqué | Faux positif | Partiel |
|---|---:|---:|---:|---:|---:|
| total | **40,3 %** | **22,4 %** | 0 % | 0 % | 9 % |
| merchant | 46,3 % | 41,8 % | 7,5 % | 3 % | 0 % |
| currency | **65,7 %** | 0 % | 1,5 % | 7,5 % | 0 % |
| date | 4,5 % | 25,4 % | 28,4 % | 25,4 % | 0 % |
| reference | 3,0 % | 46,3 % | 3,0 % | 37,3 % | 0 % |
| subtotal | 10,4 % | 1,5 % | 1,5 % | 0 % | 3 % |
| tax | 1,5 % | 19,4 % | 1,5 % | 9 % | 1,5 % |

### Lignes d’achat

- Rappel moyen des montants de lignes (oracle) : **0,675**
- Précision moyenne : **0,621**
- Qualité **hétérogène** : certaines factures structurées correctes en partie ; nombreuses confusions libellés/taxes/totaux sur documents réels.

### Totaux par catégorie (correct)

| Catégorie | Total correct |
|---|---|
| amazon_invoice | 13/22 (59 %) |
| card_statement_like | 2/3 |
| restaurant_receipt | 6/14 (43 %) |
| invoice_other | 4/22 (18 %) |
| other_commercialish | 2/6 |

### Intégrité

- **Totals inventés** lorsque l’oracle n’a pas de total : **0** sur l’échantillon commercial — propriété « ne pas inventer » **préservée**.
- En revanche, des valeurs **incorrectes** sont souvent émises avec statut `found` (erreurs silencieuses).

---

## 7. Erreurs silencieuses, ambiguïtés et informations manquantes

### Erreurs silencieuses (démontrées)

1. **Totaux multi-colonnes Amazon** : le moteur lit la dernière colonne (souvent taxe) au lieu du total facture  
   - Ex. `u025` : oracle 21,98 → prédit 3,30 (`Total $21.98 $1.10 $2.20 $3.30`)  
   - Même schéma : `u027`, `u029`, `u042`, `u046`, `u047`, `u079`, `u081`, `u083`
2. **Séparateurs de milliers** : `Total $10,693.02` → 693,02 (`u131`) ; `Grand Total (7,587.89)` → 587,89 (`u038`) ; `Total Due($): 3,945.00` → 945,00 (`u152`)
3. **Marchand** : première ligne non marchande (paiement, en-tête ATI, n° commande) prise comme provenance — fréquent
4. **Référence / date** : nombreux faux positifs ou appariements incorrects présentés comme trouvés

### Ambiguïtés correctement signalées (acquis)

- Ex. `u005` (reçu dégradé) : total marqué `ambiguous` avec note de totaux concurrents — comportement conforme à la politique d’incertitude.

### Informations manquantes

- Sous-totaux / taxes rarement alignés avec l’oracle (oracles eux-mêmes partiels sur ces champs).
- Lignes d’achat absentes ou polluées lorsque le texte n’a pas de motif `libellé + montant` simple.

---

## 8. Résultats agrégés et signification

**Ne pas lire une « moyenne globale » comme réussite.**

- La **devise** et l’**absence d’invention de total** sont les points les plus solides.
- Le **total** à ~40 % de correct avec **22 % d’erreurs silencieuses** est **insuffisant** pour une assistance fiable sans vérification systématique.
- Les performances C1 sur corpus synthétique (totaux 6/6 eval, lignes count ok) **ne se généralisent pas** à ce corpus réel.
- Les lettres ATI (5) confirment qu’un document non commercial ne doit pas produire une facture inventée : totaux absents côté moteur — conforme.

---

## 9. Gains mesurés et efforts de correction

| Classe d’effort (estimée) | n / 72 | Signification |
|---|---:|---|
| `assistance_reduces_effort` | **4** | Proposition majoritairement correcte |
| `assistance_partial_value` | 12 | Aide partielle |
| `increased_cognitive_load_risk` | **51** | Au moins une erreur silencieuse sur champ clé |
| `no_value_expected` | 5 | Lettres ATI |

**Mesuré :** exactitude des champs / lignes.  
**Estimé (non chronométré) :** classes d’effort ci-dessus.

Lecture produit : sur ce moteur figé et ce corpus, l’assistance **réduit rarement** l’effort de façon nette ; elle impose souvent une **vérification complète**, et les erreurs silencieuses peuvent **augmenter** la charge cognitive par rapport à une saisie manuelle méfiante. La possibilité de corriger manuellement **ne justifie pas** une interprétation systématiquement médiocre.

---

## 10. Robustesse et sobriété

| Observation | Résultat |
|---|---|
| Stabilité extraction PdfBox | 72/72 OK |
| Interprétation Dart | 72/72 sans exception ; ~13 ms moyen / doc (hôte test) |
| Empreinte | inchangée vs C1 (pas de nouvelle dépendance, pas d’OCR/vision) |
| Traitements successifs | pipeline batch local stable |
| Sobriété | traitement local préservé ; pas de service cloud |

Pas de répétition inutile des mesures d’empreinte APK déjà établies en C1.

---

## 11. Exemples représentatifs

Dossier : `experiments/v5_01_lab/assets/corpus/real_public/owner_pack/`

| Type | Unités |
|---|---|
| Réussites (total + marchand) | `u007`, `u022`, `u023` |
| Erreurs silencieuses de total | `u025`, `u027`, `u029` |
| Extraction dégradée | `u005`, `u016`, `u018` |
| Lignes fortes / faibles | `u011`… / `u016`, `u040` |
| Extra | `u040` (total OK, marchand faux), `u080`, `u001` (lettre ATI), `u038` (milliers) |

---

## 12. Limitations et causes identifiées

| Limitation | Cause probable | Corrigeable généralisable ? |
|---|---|---|
| Totaux multi-colonnes mal lus | Interprétation ligne aplatie / choix du dernier montant | Oui (heuristiques de colonnes / rôles), sans règle marchand |
| Milliers `10,693.02` | Parseur monétaire | Oui, généralisable |
| Marchand erroné | Heuristique « première ligne » | Oui, partiellement |
| Dates / références | Lexique / formats réels plus riches que C1 | Oui, partiellement |
| Tableaux fiscaux Amazon | Extraction texte sans grille | Amélioration interprétation ± géométrie spans PdfBox (non utilisée ici en plain text) |
| Scans dégradés | Document / OCR amont | OCR reporté — autre chantier |
| Biais corpus ATI | Disponibilité légale | Obstacle corpus, pas techno seule |
| Règles par commerçant | — | **Non recommandé** (mandat) |

Les spans spatiaux PdfBox existent en C1 sur appareil mais cette évaluation d’interprétation a utilisé le **texte plat** PdfBox (pas de spans) — limite méthodologique à noter : la géométrie aurait pu aider les colonnes, **non mesurée ici**.

---

## 13. Conséquences sur la sélection technologique V5-02

La sélection proposée (PdfBox + moteur propre ; vision/OCR reportés) **reste conceptuellement cohérente** pour le périmètre PDF texte, **mais** :

1. Les preuves C2 **ne confirment pas** un niveau de maturité d’interprétation suffisant pour valider V5-02 avec conviction.
2. L’extraction PdfBox est **renforcée** comme choix technique d’extraction texte.
3. L’interprétation propre est **un socle**, pas encore une capacité généralisable démontrée.
4. **Ne pas valider V5-02** sur la seule base actuelle.
5. **Ne pas engager V5-03**.

---

## 14. Recommandations motivées (non décisions)

Soumises au propriétaire, **distinctes** de toute décision validée :

1. **Traiter V5-02 comme toujours suspendu** jusqu’à arbitrage explicite.
2. Si poursuite de l’approche actuelle : mandat correctif **généralisable** ciblant (a) parse monétaire des milliers, (b) totaux multi-montants sur une ligne, (c) sélection de provenance — **sans** règles par marchand — puis **ré-évaluation** sur le même corpus figé.
3. Envisager une évaluation complémentaire **avec spans spatiaux** (appareil / PdfBox structuré), non faite ici.
4. Enrichir le corpus par des documents utilisateur **volontaires anonymisés** si le propriétaire peut les fournir localement (obstacle B2C actuel).
5. Ne pas réintroduire OCR/vision tant que le PDF texte réel n’atteint pas un plancher d’utilité acceptable.
6. Alternative technologique d’interprétation (ML, service cloud, etc.) : **non autorisée** ici ; seulement une option si les correctifs généralisables échouent après mandat dédié.

---

## Verdicts séparés (fin de mandat)

1. **Extraction documentaire (PdfBox)** — **Pertinente** pour PDF texte authentiques ; limites surtout structurelles/tableaux et documents dégradés.  
2. **Interprétation propre Inventory** — **Non concluante / insuffisante en l’état** pour une sélection confiante ; acquis d’intégrité (pas d’invention de total) mais trop d’erreurs silencieuses sur corpus réel.  
3. **Généralisation** — **Non démontrée** au niveau suggéré par V5-01-C1.  
4. **Valeur utilisateur** — **Faible à partielle** sur moteur figé ; vérification humaine indispensable ; risque de charge cognitive accrue.  
5. **Reprise validation V5-02** — **Preuves insuffisantes** ; validation **non recommandée** à ce stade.

Travaux C2 **arrêtés** après livraison de ce rapport et des artefacts expérimentaux. Aucune validation V5-02, aucun V5-03, aucun commit/push effectués dans ce mandat.
