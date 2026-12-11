# V5-01 — Expérimentations technologiques et évaluation de leur pertinence

**Date :** 7 décembre 2026  
**Nature :** expérimentations technologiques hors produit — **aucune sélection définitive**, **aucune fusion**, **aucun développement fonctionnel V5**  
**Références :** Blueprint V5 · `Inventory-Technical-Sustainability.md` · V5-00 · V5-00-C1 · V5-00-C2 · V5-00-C3 · code expérimental `experiments/v5_01_lab/`  
**Verdict d’étape :** connaissances et preuves suffisantes pour **arbitrer V5-02** ; les recommandations ci-dessous **ne constituent pas** une décision de sélection.

---

## 1. Environnement expérimental et organisation Git

| Élément | Valeur |
|---|---|
| Dépôt | worktree `C:/Users/ComeToM3/Dev/Inventory-v5-01` |
| Branche | `experiment/v5-01` (base `7158dbd`, parallèle à `main`) |
| Worktree principal | `C:/Users/ComeToM3/Dev/Inventory` conservé (WIP V4 non perturbé) |
| Application lab | `experiments/v5_01_lab/` — package `io.github.cometom3.v5_01_lab` |
| Appareil | Motorola **moto g24 power** (Android réel, 720×1612) |
| Fusion / push | **non effectués** (interdits sans autorisation) |

Le lab est une application Flutter **distincte** d’Inventory. Il ne modifie pas le socle produit, le Blueprint, ni le modèle de données.

---

## 2. Technologies et versions effectivement utilisées

Pins **strictement** ceux de V5-00-C2 :

| Chaîne | Composant | Version / pin | Vérification V5-01 |
|---|---|---|---|
| Vision | `com.google.ai.edge.litert:litert` | **1.4.2** | Résolu Gradle · `Interpreter` opérationnel |
| Vision | `efficientnet_lite0_int8.tflite` | 5 434 517 o · SHA-256 `bc2ffe19…4b16` | **Identique C2** |
| Vision | labels ImageNet EN (1000) | fichier + métadonnées modèle | Alignés (`tench`… ordre synset) |
| OCR | `cz.adaptech.tesseract4android:tesseract4android` | **4.9.0** | API `com.googlecode.tesseract.android.TessBaseAPI` |
| OCR | `eng.traineddata` / `fra.traineddata` | tessdata_best **4.1.0** | 15 400 601 / 3 972 885 o |
| PDF texte | `com.tom-roush:pdfbox-android` | **2.0.27.0** | Extraction OK |
| PDF raster | `android.graphics.pdf.PdfRenderer` | SDK plateforme | Rendu page → PNG puis OCR |

**Exclusions respectées :** ML Kit, MediaPipe Tasks AAR, LiteRT 2.x + ai-delivery, Syncfusion, MuPDF, Paddle.

Aucune dépendance cloud obligatoire n’a été introduite.

---

## 3. Vérifications opérationnelles réalisées

| ID | Vérification | Résultat |
|---|---|---|
| C-V1 | SHA-256 modèle | **PASS** `bc2ffe19c1118de0c0c2a9088992da5589722656e0fba81421385300a4a34b16` |
| Build | `flutter build apk --debug` / `--release` | **PASS** (release : minify désactivé — classe optionnelle JPX PdfBox) |
| Install | moto g24 power | **PASS** |
| Prepare local | copie assets APK → fichiers locaux + init Interpreter | **PASS** (~62–64 ms) |
| Offline | mode avion + corpus complet | **PASS** (8 vision + 3 OCR + 3 PDF, 0 erreur) |
| OSV.dev | litert 1.4.2 · pdfbox-android 2.0.27.0 | **0 CVE** signalée (requête 2026-12-07) |
| OSV Tesseract4Android | non indexé Maven classique | **non couvert** par OSV ecosystem Maven |

Preuve brute : `experiments/v5_01_lab/results/v5_01_lab_log_final.txt` (+ `v5_01_lab_log_offline.txt`).

---

## 4. Corpus et conditions

Corpus documenté dans `experiments/v5_01_lab/assets/corpus/CORPUS.md` :

**Vision (8)** — photos Wikimedia / objet domestique + 1 cas synthétique ambigu : ordinateur portable, tasse, vélo, sac à dos, guitare, grille-pain, chaise, blob non-objet.

**Documents (6)** — PDF texte FR, PDF texte EN, PDF « scanné » FR, photo de reçu FR, capture d’écran EN, image faible contraste FR.

**Conditions :** traitement 100 % local ; threads Interpreter = 2 ; OCR `eng+fra` ; heuristiques d’interprétation Dart **expérimentales** (propositions, jamais validations).

Limite : corpus partiellement synthétique / studio ; ne remplace pas un échantillon utilisateur réel (factures personnelles, photos de biens en situation).

---

## 5. Résultats observés par capacité

Légende : **implémenté** / **mesuré** / **démontré** / **à vérifier**.

### 5.1 Reconnaissance visuelle (nom générique)

| Aspect | Statut | Observation |
|---|---|---|
| Inférence on-device | Démontré | ~37–39 ms / image (hors décodage) |
| Propositions utiles | Démontré sous conditions | 5/7 objets « favorables » : top-1 ou top-3 pertinent (guitare, toaster, laptop/notebook, mug/cup/espresso, vélo/tricycle) |
| Échecs | Démontré | Sac à dos (scène) → non pertinent ; chaise → scores faibles / hors sujet |
| Cas insuffisant | Démontré | Blob ambigu → scores bas (~0,22), libellés non actionnables |
| Libellés FR | Implémenté partiel | Table de mapping générique ; repli EN si absent |
| Marques / modèles | Hors objectif | Non recherché |

**Pertinence :** un **nom générique candidat** est souvent obtenu pour des objets ImageNet-couverts et bien cadrés ; l’effort de correction reste nécessaire ; échecs fréquents hors distribution / scènes complexes.

**Recommandation motivée :** **approfondir** (meilleure cartographie FR, seuil de confiance UI, corpus utilisateur) — **ne pas retenir tel quel** comme création de bien sans confirmation.

### 5.2 Extraction documentaire

| Parcours | Statut | Observation |
|---|---|---|
| PDF texte (PdfBox) | Démontré | FR 81 ms · EN 75 ms · texte intégral exploitable |
| PDF scanné | Démontré | Texte vide → PdfRenderer → OCR (~458 ms rendu + OCR) |
| Photo / screenshot OCR | Démontré | 1,0–1,5 s ; conf. moyenne 85–95 sur corpus lisible |
| Faible contraste | Démontré | OCR lit encore « Total 42,00 » ; marchand absent |

Distinction claire **texte natif vs OCR** opérationnelle dans le lab.

**Recommandation :** **retenir pour approfondissement produit** la chaîne PdfBox + PdfRenderer + Tesseract **comme candidate**, sous réserve d’empreinte (§6) et d’arbitrage tessdata.

### 5.3 Interprétation informationnelle

Heuristiques locales (marchand, date, devise, total, lignes) :

| Document | Marchand | Total | Lignes | Qualité |
|---|---|---|---|---|
| facture_fr_texte.pdf | Boutique du Quartier | **81,06** | 3/3 | Correct (après exclusion sous-total) |
| receipt_en_texte.pdf | North Tools Supply | **185,86** | 3/3 | Correct |
| facture_fr_scannee.pdf | Marché Central | 15,65 | 2/3 | Partiel (OCR « 4,25 » → 4258 sur photo) |
| screenshot_order_en.png | « Order confirmation » (ambigu) | 39,00 | 1 (+ shipping exclu) | Partiel |
| faible contraste | absent | 42,00 | 0 | Fragile |

**Démontré :** extraction structurée **utile comme proposition** sur PDF texte propres.  
**À vérifier :** factures multi-pages, tickets thermiques réels, multi-devises, documents partagés multi-biens (écart structurel V5-00 / C3).

**Recommandation :** **différer** tout niveau d’ambition « lignes d’achat fiables » ; **retenir** le principe « proposition ≠ validation ».

### 5.4 Utilité vs effort manuel

| Parcours | Effort assisté (ordre de grandeur mesuré/estimé) | Équivalent manuel | Verdict expérimental |
|---|---|---|---|
| Nom de bien | Photo + ~0,15 s + lecture top-3 + correction éventuelle | Saisie 5–15 s | **Utile si** top fiable ; **nuisible** si correction systématique (sac, chaise) |
| PDF texte → champs | Import + <0,1 s + revue | Recopie manuelle | **Gain net** sur documents propres |
| Photo/OCR → champs | 1–2 s + revue/correction OCR | Recopie | **Gain conditionnel** ; erreurs OCR coûtent cher |
| Vision + document liés | Non couplés (conforme mandat) | — | Évalués indépendamment |

### 5.8 Autonomie locale

**Démontré** hors réseau (mode avion) : prepare, vision, OCR, PDF. Aucun appel distant observé pour ces traitements.

---

## 6. Mesures de performance et de consommation

| Métrique | Valeur | Nature |
|---|---|---|
| Assets modèles+OCR embarqués | ~5,45 Mo + ~19,4 Mo | Mesuré fichiers |
| APK debug | ~242 Mo | Mesuré |
| APK release | **~112 Mo** (111,7 MiB Flutter) | Mesuré |
| Données app après extract (debug) | ~100 Mo (`du` data) | Mesuré |
| Prepare | ~62–64 ms | Mesuré |
| Inférence vision | ~37–39 ms | Mesuré |
| OCR image | ~1,0–1,5 s | Mesuré |
| PDF texte | ~75–81 ms | Mesuré |
| JVM used après prepare | ~8 Mo (Runtime) | Indicatif (≠ RSS natif) |
| Énergie / échauffement | — | **Non instrumenté** (réserve) |
| Traitements répétés | Corpus ×1 offline OK | Stabilité courte durée démontrée |

**Sobriété :** tessdata_best eng+fra domine l’empreinte. Compatible avec `Inventory-Technical-Sustainability.md` §3–4 seulement si chargement à la demande / langues optionnelles / variante `tessdata_fast` éventuellement requalifiée plus tard.

Optimisations proportionnées identifiées (non implémentées produit) : lazy-load OCR, ne pas embarquer fra+eng si une langue suffit, downscale OCR, libération Interpreter hors usage.

---

## 7. Comparaisons avec les opérations manuelles

Synthèse §5.4 : la pertinence n’est **pas** « le modèle tourne », mais « l’utilisateur gagne du temps net après vérification ».

- **PDF texte :** favorable.  
- **OCR :** favorable seulement si taux d’erreur bas sur le type de document réel.  
- **Vision nom générique :** favorable sur objets « catalogue ImageNet » bien photographiés ; défavorable sinon.

---

## 8. Projections de croissance informationnelle

**Mesures expérimentales (lab) :**

| Artefact | Taille indicative |
|---|---|
| Photo bien (qualité lab ~92) | 0,05–0,5 Mo / cliché (hors corpus Wikimedia compressé) |
| Document PDF texte | ≪ 0,01 Mo |
| PDF/image scanné page | 0,05–0,2 Mo |
| Sortie structurée JSON | ≪ 1 Ko |

**Estimations** (hypothèses, **non validées produit**) :

| Scénario 3 ans | Hypothèse | Stockage médias seul |
|---|---|---|
| Léger | 200 biens × 1 photo 0,3 Mo + 50 docs 0,2 Mo | ~70 Mo |
| Moyen | 800 biens × 1,5 photo 0,4 Mo + 200 docs 0,3 Mo | ~540 Mo |
| Intensif | 2000 biens × 2 photos 0,5 Mo + 800 docs 0,4 Mo | ~2,3 Go |

Risques : duplication photo+document, caches OCR/PDF temporaires, sauvegardes recopiant les binaires. Le lab **n’introduit pas** de politique de conservation produit.

**À valider ultérieurement** sur Inventory réel (quotas, dédup, archivage) — cf. document directeur pérennité §5–8.

---

## 9. Sécurité et maintenabilité

| Sujet | Constat |
|---|---|
| CVE OSV (litert, pdfbox-android pins) | Aucune au 2026-12-07 |
| Sources | LiteRT / Tesseract / tessdata / PdfBox : Apache-2.0 (C1/C2) |
| Reproductibilité build | Oui via pins Gradle + SHA modèle |
| Mises à jour | Faisables par bump pin ; **LiteRT ≥2 + Play delivery exclu** (C2) |
| Correctifs ciblés | Droit théorique Apache ≠ capacité démontrée de patcher le native Tesseract dans ce mandat |
| Remplacement | Vision/OCR/PDF isolés derrière MethodChannel — **faisabilité de substitution** illustrée expérimentalement |
| Surface release | R8 a exigé d’ignorer JPX manquant (PdfBox) — dette de packaging à traiter si adoption |

Évaluation **proportionnée** ; pas d’audit sécurité exhaustif.

---

## 10. Échecs, limites, incertitudes

1. ImageNet ≠ ontologie Inventory (mobilier, outils spécifiques, objets culturels).  
2. Scores / prétraitement : un softmax superflu a d’abord masqué les scores (corrigé) — fragilité d’intégration.  
3. Mapping FR incomplet.  
4. OCR ticket réel / thermique non testé.  
5. Mémoire native (RSS), thermals, batterie non mesurés.  
6. Empreinte ~112 Mo release **avant** intégration Inventory — impact utilisateurs sans vision/OCR non évalué en split APK/feature.  
7. Interprétation lignes dépendante de heuristiques naïves.  
8. Document multi-biens / refcount : **hors expérimentation** (écart structurel connu).  
9. Concurrence consolidation V4 : non tranchée (C3).

---

## 11. Modalités pour le propriétaire

1. Worktree / branche : `Inventory-v5-01` · `experiment/v5-01`.  
2. Lab installé sur le **moto g24 power** : `io.github.cometom3.v5_01_lab` (**APK release** ~112 Mo).  
3. Lancer l’app → préparation automatique → boutons **Photo / Galerie / PDF / corpus**.  
4. Rebuild local :
   ```bash
   cd experiments/v5_01_lab
   flutter run --release
   # ou corpus automatique (debug) :
   flutter run --debug --dart-define=AUTO_CORPUS=true
   ```
5. Journal exportable (bouton) ; copies agent : `experiments/v5_01_lab/results/`.  
6. Régénérer corpus : `python tooling/generate_corpus.py`.

---

## 12. Recommandations technologiques motivées

> **Ces recommandations ne sont pas une sélection.**

| Chaîne | Recommandation | Motif |
|---|---|---|
| LiteRT 1.4.2 + EfficientNet-Lite0 int8 | **Approfondir** | Fonctionne offline, rapide, utile sur sous-ensemble d’objets ; couverture Inventory insuffisante pour adoption sans UX de confirmation et seuils |
| Tesseract4Android 4.9.0 + tessdata_best eng/fra | **Approfondir** / arbitrer **empreinte** | Qualité OCR acceptable sur corpus ; ~19 Mo langues — tension sobriété |
| PdfBox-Android 2.0.27.0 + PdfRenderer | **Retenir comme candidate** à V5-02 | Gain net PDF texte ; bascule OCR claire ; léger hors tessdata |
| Interprétation structurée heuristique | **Différer** ambition élevée | Utile en proposition sur PDF propres ; fragile ailleurs |
| Couplage vision↔document | **Écarter** pour l’instant | Mandat : indépendance des évaluations respectée ; pas de bénéfice mesuré à coupler |
| Remplacement cloud | **Écarter** | Autonomie locale démontrée ; hors doctrine |

---

## 13. Arbitrages nécessaires pour V5-02

1. **Empreinte OCR :** tessdata_best vs fast / langues à la demande / module optionnel.  
2. **Rôle exact de la vision :** suggestion de nom seulement vs non-livraison si confiance basse.  
3. **Seuil d’utilité propriétaire** après essai manuel du lab (objets et factures **réels**).  
4. **Périmètre interprétation V5 :** en-tête document vs lignes d’achat.  
5. **Modèle documentaire multi-biens** (refcount) avant toute implémentation Analyse/acquisition.  
6. **Packaging Android** (feature modules, minify PdfBox JPX).  
7. **Priorité vs clôture V4** (réserve C3).  
8. Autorisation explicite avant toute fusion `experiment/v5-01` → branche produit.

---

## 14. Synthèse des statuts

| Capacité | Implémenté (lab) | Mesuré | Démontré utile | Reste à vérifier |
|---|---|---|---|---|
| Vision générique | Oui | Latence, scores | Partiel | Corpus utilisateur, thermals, FR complet |
| PDF texte | Oui | Latence, qualité | Oui (corpus) | Variété fiscale réelle |
| OCR | Oui | Latence, conf. | Conditionnel | Tickets réels, multilangues |
| Interprétation | Heuristique | Cas corpus | PDF texte | Robustesse / multi-biens |
| Offline | Oui | Avion | Oui | — |
| Sobriété | Partiel | APK, assets | Tension tessdata | Split delivery, RSS |
| Sécurité pins | OSV partiel | 0 CVE listées | — | Suivi continu, Tesseract |

---

## 15. Fin de mandat V5-01

Livrables : le présent rapport + environnement `experiments/v5_01_lab` sur branche `experiment/v5-01`.

**V5-02 et le développement applicatif V5 ne sont pas engagés.**
