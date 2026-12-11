# V5-00-C1 — Qualification juridique et commerciale des technologies externes

**Date :** 7 décembre 2026  
**Nature :** qualification documentaire exclusive — **aucun code, aucune dépendance, aucune expérimentation**  
**Précédent :** `docs/rapport-v5/v5-00-audit-faisabilite-cadrage-technique.md`  
**Référence produit :** `docs/Inventory-V5-Blueprint.md` · orientation locale, redistribution commerciale sans redevance obligatoire  
**Avertissement :** le présent rapport synthétise des textes publics vérifiés à la date indiquée. **Ce n’est pas un avis juridique.** Une validation par un juriste spécialisé en PI / licences logicielles demeure recommandée avant distribution commerciale.

**Verdict :** chaînes **admissibles** identifiées pour vision (LiteRT + EfficientNet), OCR (Tesseract + tessdata + Leptonica), PDF texte (PdfBox-Android) et interprétation (code Inventory sans composant externe). Les SDK Google sous ToS + télémétrie (ML Kit, MediaPipe Tasks précompilés) sont **non qualifiés**. Syncfusion et MuPDF/AGPL sont **incompatibles** avec les objectifs retenus.

---

## 1. Technologies et versions examinées

| ID | Besoin | Projet / origine | Version / artefact étudié | Statut |
|---|---|---|---|---|
| V-A | Vision | Google AI Edge — LiteRT | Dépôt `google-ai-edge/LiteRT` · `LICENSE` Apache-2.0 (branche `main`, consultée 2026-12-07) | **Admissible** |
| V-B | Vision — modèle | EfficientNet-Lite0 Image Classifier | Fichiers `efficientnet_lite0_int8.tflite` / `float32` · SHA-256 documentés · carte HF `litert-community/MediaPipe-ImageClassifier-EfficientNet-Lite0` · provenance GCS MediaPipe `/1/` (Last-Modified 2023-04-26) | **Admissible** |
| V-C | Vision — SDK Tasks | `com.google.mediapipe:tasks-vision` | Ligne 0.10.x / 1.2.x (Maven Google) · dépôt `google-ai-edge/mediapipe` Apache-2.0 **+** ToS Google AI Edge + Privacy Notice | **Non qualifiée** |
| V-D | Vision | ML Kit Image Labeling | `com.google.mlkit:image-labeling:17.0.9` (doc officielle) · ToS ML Kit + Google APIs ToS | **Non qualifiée** |
| O-A | OCR | Tesseract OCR | Dépôt `tesseract-ocr/tesseract` · `LICENSE` Apache-2.0 (`main`, 2026-12-07) | **Admissible** |
| O-B | OCR — données | tessdata / tessdata_best | `tesseract-ocr/tessdata` et `tessdata_best` · `LICENSE` Apache-2.0 ; README tessdata_best : « All data … Apache-2.0 » | **Admissible** |
| O-C | OCR — dépendance | Leptonica | `DanBloomberg/leptonica` · BSD-2-Clause (`leptonica-license.txt` ; site leptonica.org) | **Admissible** |
| O-D | OCR | ML Kit Text Recognition v2 | Bundled `com.google.mlkit:text-recognition` · ToS ML Kit + Google APIs ToS | **Non qualifiée** |
| O-E | OCR | PaddleOCR + PP-OCRv5 mobile | Code `PaddlePaddle/PaddleOCR` Apache-2.0 ; modèles HF `PP-OCRv5_mobile_det` / `_rec` `license: apache-2.0` ; runtime `Paddle-Lite` Apache-2.0 | **Admissible** (composants nommés) / **Non qualifiée** (chaîne Flutter/plugin non épinglée) |
| P-A | PDF texte | PdfBox-Android | `com.tom-roush:pdfbox-android:2.0.27.0` (Maven Central) · `LICENSE.txt` / `NOTICE.txt` du dépôt TomRoush | **Admissible** |
| P-B | PDF raster | Android `PdfRenderer` | API plateforme Android (SDK 21+) | **Admissible** (API système) |
| P-C | PDF | Syncfusion Flutter PDF | `syncfusion_flutter_pdf` · licence Syncfusion Community / commerciale | **Incompatible** |
| P-D | PDF (alt.) | MuPDF | AGPLv3 ou licence commerciale Artifex | **Incompatible** (AGPL) / payant (commercial) |
| I-A | Interprétation | Heuristiques Inventory | Aucun composant externe requis | **Admissible** (absence de dépendance) |

Critère de classement appliqué :

- **Admissible** — droits d’exploitation commerciale, intégration propriétaire et redistribution établis par licence(s) vérifiables ; obligations identifiées et compatibles avec une app propriétaire locale sans redevance ni copyleft.
- **Non qualifiée** — preuves insuffisantes, ToS propriétaires changeables, télémétrie contractuelle, modèles non auditables séparément, ou chaîne d’intégration non épinglée.
- **Incompatible** — obligations contraires (copyleft fort, licence commerciale obligatoire, redevance).

---

## 2. Preuves officielles relatives aux droits d’exploitation

### 2.1 LiteRT (V-A)

| Élément | Preuve |
|---|---|
| Origine | https://github.com/google-ai-edge/LiteRT |
| Licence moteur | Apache License 2.0 — fichier `LICENSE` brut : https://raw.githubusercontent.com/google-ai-edge/LiteRT/main/LICENSE |
| Droits pertinents | §2 reproduction / Derivative Works / distribution Source et Object ; §3 licence de brevet ; §4 redistribution avec notices — **pas d’obligation copyleft** |
| Usage commercial / app propriétaire | Autorisé sous Apache-2.0 sous réserve des obligations §4 |
| Abonnement / quota | Aucun dans la licence Apache du dépôt |

### 2.2 EfficientNet-Lite0 (V-B)

| Élément | Preuve |
|---|---|
| Carte modèle | https://huggingface.co/litert-community/MediaPipe-ImageClassifier-EfficientNet-Lite0/raw/main/README.md |
| Champ licence HF | YAML front-matter `license: apache-2.0` |
| Licence dans le binaire | README : Apache-2.0 déclaré dans le bloc `TFLITE_METADATA` des `.tflite` |
| Provenance | Byte-identique aux artefacts Google `storage.googleapis.com/mediapipe-models/.../efficientnet_lite0.tflite` (générations GCS et SHA-256 listés dans la carte) |
| Fichiers étudiés | `efficientnet_lite0_int8.tflite` SHA-256 `bc2ffe19…4b16` ; `efficientnet_lite0_float32.tflite` SHA-256 `6c7ab0a6…8bde0` |
| Labels | Incorporés (`labels_without_background.txt`) dans les métadonnées du modèle |

**Réserve documentée (ne fait pas basculer en Non qualifiée à elle seule) :** le jeu ImageNet-1K utilisé pour l’entraînement a historiquement des conditions d’accès distinctes. La **licence des poids redistribués** ici est Apache-2.0 selon la carte et les métadonnées. Une théorie de risque liée aux données d’entraînement peut être soumise à un juriste ; elle n’est pas une preuve d’interdiction dans les textes du modèle examiné.

### 2.3 MediaPipe Tasks Vision AAR (V-C) — non qualifiée

| Élément | Preuve |
|---|---|
| Code source MediaPipe | Apache-2.0 — https://raw.githubusercontent.com/google-ai-edge/mediapipe/master/LICENSE |
| Artefact Maven | `com.google.mediapipe:tasks-vision` — licence déclarée Apache-2.0 sur Maven ; notice privacy `https://goo.gle/mediapipe-privacy` |
| ToS Solutions | https://developers.google.com/edge/mediapipe/legal/tos — soumet l’usage aux **Google APIs Terms of Service** + termes privacy |
| Privacy Notice | https://developers.google.com/edge/mediapipe/solutions/privacy (modifiée 2026-06-05) : *« MediaPipe Tasks APIs send metrics … to Google »* ; consentement utilisateur requis le cas échéant |
| Télémétrie | Confirmation mainteneur (issue mediapipe#6291, 2026-07-06) : déploiement de télémétrie sur toutes les plateformes ; **pas d’API officielle pour la désactiver** ; suggestion de rebuild source ou blocage réseau |

**Motif de non-qualification :** superposition **Apache + ToS Google changeables + télémétrie sans opt-out officiel**. Les droits open source du dépôt ne suffisent pas à établir une chaîne d’exploitation **sans ambiguïté contractuelle** ni sans contact réseau potentiel, ce qui contredit l’exigence d’autonomie locale sans obligation récurrente auprès d’un tiers.

### 2.4 ML Kit Image Labeling / Text Recognition (V-D, O-D) — non qualifiée

| Élément | Preuve |
|---|---|
| Terms ML Kit | https://developers.google.com/ml-kit/terms (2025-05-14) — modèles = « related software » ; interdiction reverse / extract ; incorporation des Google APIs ToS |
| Privacy / métriques | Même page : traitement des images on-device ; **métriques d’API envoyées à Google** ; obligation d’informer les utilisateurs |
| Data disclosure | https://developers.google.com/ml-kit/android-data-disclosure — types de données collectées (device, app, identifiants d’installation, latence, etc.) |
| Google APIs ToS | https://developers.google.com/terms (2021-11-09) — §3 monitoring ; §4.a.6 anti reverse-engineering ; §4.a.1 interdiction de recréer une API substantiellement identique pour tiers |
| Licence des poids | **Non publiée en Apache séparément** ; non extractible selon les Terms |

**Motif :** absence de licence open source auditable des modèles ; cadre contractuel propriétaire ; télémétrie ; ToS modifiables. Usage commercial « gratuit » documenté n’équivaut pas à une qualification sans ambiguïté pour Inventory.

### 2.5 Tesseract + tessdata + Leptonica (O-A, O-B, O-C)

| Composant | Preuve | Droits |
|---|---|---|
| Tesseract | https://raw.githubusercontent.com/tesseract-ocr/tesseract/main/LICENSE → Apache-2.0 | Commercial, propriétaire, redistribution binaire OK sous §4 |
| tessdata | https://raw.githubusercontent.com/tesseract-ocr/tessdata/main/LICENSE → Apache-2.0 | Idem pour `.traineddata` du dépôt |
| tessdata_best | https://raw.githubusercontent.com/tesseract-ocr/tessdata_best/main/LICENSE → Apache-2.0 ; README : toutes les données du dépôt sous Apache-2.0 | Idem |
| Leptonica | https://github.com/DanBloomberg/leptonica/blob/master/leptonica-license.txt ; http://leptonica.org/about-the-license.html → BSD-2-Clause | Commercial OK ; notice dans distributions source/binaire |

**Langues envisagées pour Inventory :** `eng` / `fra` (et éventuellement `osd`) depuis tessdata ou tessdata_best — mêmes licences Apache du dépôt choisi. Épingler le commit/tag au moment de l’adoption.

### 2.6 PaddleOCR / PP-OCRv5 / Paddle-Lite (O-E)

| Composant | Preuve |
|---|---|
| PaddleOCR | https://raw.githubusercontent.com/PaddlePaddle/PaddleOCR/main/LICENSE — Apache-2.0 (copyright PaddlePaddle Authors) |
| PP-OCRv5_mobile_rec | HF README front-matter `license: apache-2.0` — https://huggingface.co/PaddlePaddle/PP-OCRv5_mobile_rec/raw/main/README.md |
| PP-OCRv5_mobile_det | HF README front-matter `license: apache-2.0` — https://huggingface.co/PaddlePaddle/PP-OCRv5_mobile_det/raw/main/README.md |
| Paddle-Lite | https://github.com/PaddlePaddle/Paddle-Lite/blob/develop/LICENSE — Apache-2.0 |

**Qualification :** les **composants ci-dessus** sont **admissibles**. La **chaîne complète d’intégration Flutter/Android** (plugin tiers, wrappers JNI, dépendances transitives non épinglées) reste **non qualifiée** jusqu’à audit d’une nomenclature de versions figée (SBOM).

### 2.7 PdfBox-Android (P-A)

| Élément | Preuve |
|---|---|
| Dépôt | https://github.com/TomRoush/PdfBox-Android |
| Version Maven étudiée | `com.tom-roush:pdfbox-android:2.0.27.0` |
| Licence principale | Apache-2.0 — `LICENSE.txt` |
| NOTICE | `NOTICE.txt` — Apache PDFBox, pdfbox.org, PaDaF, Adobe Glyph List, Unicode Scripts |
| Composants externes dans LICENSE.txt | Contributions PDFBox/FontBox historiques en **BSD-3-Clause** ; AFM Adobe (autorisation de redistribution avec notices) ; CMaps Adobe (BSD-like) ; PaDaF Apache-2.0 |

Droits : usage commercial et redistribution binaire OK sous Apache + conservation des notices BSD/Adobe applicables.

### 2.8 Android PdfRenderer (P-B)

API du SDK Android. Pas de redistribution du moteur : appel à la plateforme. **Admissible** pour rasteriser des pages (préalable OCR), sans extraction texte.

### 2.9 Syncfusion Flutter PDF (P-C) — incompatible

| Preuve | Contenu |
|---|---|
| pub.dev / LICENSE paquet | Obligation d’une Community License **ou** licence commerciale ; sinon usage interdit |
| Community | Critères de revenu / développeurs / employés ; EULA Syncfusion (case study/review possibles ; fin d’éligibilité ⇒ licence payante) |
| Objectif Inventory | Évite redevance et dépendance à une éligibilité Community précaire |

### 2.10 MuPDF (P-D) — incompatible sous AGPL

Documentation officielle : GNU AGPL ; alternative commerciale Artifex payante. L’AGPL est incompatible avec une application propriétaire Inventory sans ouverture du code.

### 2.11 Interprétation documentaire (I-A)

Aucun moteur externe n’est requis pour une interprétation heuristique locale (regex, montants, dates, taxes). **Admissible** par absence de dépendance. Tout futur modèle d’interprétation externe devra faire l’objet d’une nouvelle qualification C1.

---

## 3. Dépendances et ressources nécessaires

### 3.1 Chaîne vision admissible (recommandée pour expérimentations)

```text
LiteRT (Apache-2.0)
    + efficientnet_lite0_int8.tflite (Apache-2.0 — carte HF + metadata)
    + labels embarqués
    + pont Android/Kotlin minimal (code Inventory ou wrapper dont licence sera requalifiée)
```

**Exclure des expérimentations :** `tasks-vision` Maven précompilé ; ML Kit Labeling.

### 3.2 Chaîne OCR admissible

```text
Tesseract (Apache-2.0)
    + Leptonica (BSD-2-Clause)
    + eng.traineddata / fra.traineddata (tessdata ou tessdata_best, Apache-2.0)
    + (option) PdfRenderer pour PDF scanné → images → OCR
```

**Alternative admissible (composants) :** PP-OCRv5_mobile_det/rec + Paddle-Lite — sous réserve d’un SBOM d’intégration.

### 3.3 Chaîne PDF texte admissible

```text
PdfBox-Android 2.0.27.0 (Apache-2.0 + notices BSD/Adobe)
```

### 3.4 Interprétation

Code Inventory uniquement pour le MVP qualifié.

### 3.5 Plugins Flutter

Tout plugin `pub.dev` (ex. wrappers Tesseract, OCR, MediaPipe) porte **sa propre licence** et peut embarquer des binaires non audités ici. **Règle C1 :** un plugin n’est pas admissible par héritage ; il doit être requalifié version par version, ou l’intégration native directe est préférée.

---

## 4. Obligations associées à chaque solution admissible

| Solution | Attribution / notices | Copyleft Inventory | Télémétrie | Redevance | Autres |
|---|---|---|---|---|---|
| LiteRT | Inclure Apache-2.0 + notices | Non | Non établie dans le `LICENSE` LiteRT seul | Non | Marque « LiteRT/Google » non concédée (§6 Apache) |
| EfficientNet-Lite0 | Apache-2.0 ; conserver metadata/notices | Non | Non | Non | Ne pas présenter Google/MediaPipe comme endorsement |
| Tesseract | Apache-2.0 | Non | Non | Non | — |
| tessdata / best | Apache-2.0 | Non | Non | Non | Épingler fichiers langue |
| Leptonica | BSD-2-Clause notice | Non | Non | Non | — |
| PdfBox-Android | Apache + NOTICE + BSD Adobe/pdfbox.org | Non | Non | Non | Notices AFM/CMaps |
| PP-OCR + Paddle-Lite | Apache-2.0 + notices | Non | Non documentée dans LICENSE | Non | SBOM obligatoire à l’intégration |
| PdfRenderer | N/A (API système) | Non | N/A | Non | Comportement dépend de l’OS |
| Heuristiques Inventory | N/A | N/A | N/A | N/A | — |

**Obligations des solutions non qualifiées (informatives) :** ML Kit / MediaPipe Tasks — disclosure privacy / éventuel consentement ; métriques vers Google ; respect Google APIs ToS ; interdiction d’extraction des modèles.

---

## 5. Ambiguïtés juridiques restantes

| # | Ambiguïté | Impact | Traitement |
|---|---|---|---|
| A1 | ImageNet (données d’entraînement) vs licence Apache des poids EfficientNet | Risque théorique résiduel | Note pour validation juridique ; n’empêche pas l’admissibilité documentaire des poids |
| A2 | MediaPipe : rebuild source « sans télémétrie » évoqué sur GitHub, non formalisé comme garantie produit | Rebuild pourrait être admissible plus tard | **Reste Non qualifiée** jusqu’à preuve reproductible + revue |
| A3 | LiteRT utilisé via bindings tiers non audités | Licence du pont inconnue | Qualifier le pont avant merge produit |
| A4 | Chaîne Paddle OCR Android complète (JNI, libs natives, plugins) | Transitives non inventoriées | Admissible seulement composants nommés ; SBOM avant expérimentation intégrée |
| A5 | tessdata hors dépôts officiels / miroirs | Licence non garantie | N’utiliser que `tesseract-ocr/tessdata` ou `tessdata_best` |
| A6 | Évolution des ToS Google | Peut dégrader ML Kit / MediaPipe Tasks | Déjà exclus de la sélection |
| A7 | Brevets de tiers non listés | Apache §3 ne couvre que les brevets des contributeurs | Risque générique OSS ; conseil PI si besoin |

---

## 6. Matrice comparative de qualification commerciale

| Technologie | Commercial | App propriétaire | Redistrib. payante/gratuite | Local sans abo | Télémétrie / ToS tiers | Copyleft | Verdict |
|---|---|---|---|---|---|---|---|
| LiteRT | Oui | Oui | Oui | Oui | Non (LICENSE seul) | Non | **Admissible** |
| EfficientNet-Lite0 (HF/GCS) | Oui | Oui | Oui | Oui | Non | Non | **Admissible** |
| MediaPipe Tasks AAR | Oui sous ToS | Oui sous ToS | Oui sous ToS | Contenu on-device ; métriques réseau | **Oui** | Non OSS pur | **Non qualifiée** |
| ML Kit Labeling / OCR | Gratuit sous ToS | Oui sous ToS | Oui sous ToS | Idem | **Oui** ; modèles non OSS | Non OSS | **Non qualifiée** |
| Tesseract + tessdata(+best) + Leptonica | Oui | Oui | Oui | Oui | Non | Non | **Admissible** |
| PP-OCRv5 mobile + Paddle-Lite | Oui | Oui | Oui | Oui | Non dans LICENSE | Non | **Admissible*** |
| PdfBox-Android 2.0.27.0 | Oui | Oui | Oui | Oui | Non | Non | **Admissible** |
| PdfRenderer | Oui | Oui | N/A | Oui | N/A | N/A | **Admissible** |
| Syncfusion PDF | Sous licence | Sous licence | Sous licence | Oui | EULA | Propriétaire | **Incompatible** |
| MuPDF AGPL | Oui si AGPL respecté | **Non** sans ouvrir Inventory | Contraint | Oui | — | **AGPL** | **Incompatible** |
| Interprétation interne | Oui | Oui | Oui | Oui | Non | N/A | **Admissible** |

\*Composants nommés seulement ; intégration applicative complète non qualifiée sans SBOM.

---

## 7. Sélection restreinte de candidats admissibles

**Seules ces technologies peuvent être retenues pour les expérimentations ultérieures.**

### 7.1 Reconnaissance visuelle des biens

| Rang | Candidat admissible | Notes |
|---|---|---|
| 1 | **LiteRT + `efficientnet_lite0_int8.tflite`** (et/ou float32) | Chaîne Apache documentée ; offline ; sans MediaPipe Tasks AAR |
| — | MediaPipe Tasks / ML Kit | **Exclus** (non qualifiés) |

### 7.2 OCR

| Rang | Candidat admissible | Notes |
|---|---|---|
| 1 | **Tesseract + tessdata ou tessdata_best (`eng`, `fra`) + Leptonica** | Chaîne la plus claire pour Android propriétaire |
| 2 | **PP-OCRv5_mobile_det + PP-OCRv5_mobile_rec + Paddle-Lite** | Admissible au niveau composants ; expérimenter seulement après inventaire des binaires d’intégration |
| — | ML Kit Text Recognition | **Exclu** |

### 7.3 Extraction texte documents numériques

| Rang | Candidat admissible | Notes |
|---|---|---|
| 1 | **PdfBox-Android 2.0.27.0** (ou version ultérieure requalifiée) | PDF à texte natif |
| 2 | **Android PdfRenderer** | Raster uniquement → alimente OCR admissible |
| — | Syncfusion, MuPDF AGPL | **Exclus** |

### 7.4 Interprétation documentaire

| Rang | Candidat | Notes |
|---|---|---|
| 1 | **Heuristiques / règles Inventory** | Aucune dépendance externe à qualifier |
| — | LLM/VLM cloud, modèles non cartographiés | Hors sélection ; nouvelle qualification requise |

### 7.5 Pile cible pour expérimentations (synthèse)

```text
Vision  : LiteRT + EfficientNet-Lite0 (int8)
PDF     : PdfBox-Android (+ PdfRenderer si scan)
OCR     : Tesseract + fra/eng (tessdata_best de préférence qualité)
Parse   : code Inventory
```

---

## 8. Questions pour confirmation de droits ou validation juridique spécialisée

1. **Risque données d’entraînement ImageNet** pour la redistribution commerciale des poids EfficientNet-Lite0 déjà sous Apache-2.0 (Google / litert-community).
2. **Acceptabilité produit** d’une télémétrie Google si, plus tard, un rebuild MediaPipe « sans métriques » était envisagé (aujourd’hui hors sélection).
3. **Audit SBOM** d’une intégration Paddle-Lite Android concrète (toutes libs `.so`, wrappers, codecs) avant toute expérimentation Paddle dans le dépôt Inventory.
4. **Choix tessdata vs tessdata_best** : purement technique, mais confirmer que seuls les fichiers des dépôts officiels Apache seront embarqués.
5. **Écran « licences open source »** Inventory : contenu minimal Apache/BSD/NOTICE à prévoir avant toute distribution incluant ces binaires (obligation §4, non bloquante pour l’admissibilité).
6. Si distribution hors Google Play / autres stores : vérifier contraintes d’export et politiques store (hors licences OSS, mais pertinent commercialement).

Aucune de ces questions n’autorise à réintroduire ML Kit, MediaPipe Tasks précompilé, Syncfusion ou MuPDF AGPL dans la sélection expérimentale sans **nouvelle** qualification.

---

## 9. Limites de l’analyse

- Pas de décompilation des AAR ML Kit / MediaPipe pour inventaire interne (interdite / inutile pour ToS).
- Pas d’extraction manuelle du blob `TFLITE_METADATA` dans cette session ; la preuve repose sur la carte HF officielle affirmant Apache dans les métadonnées et l’identité SHA avec GCS.
- Pas d’audit exhaustif de **toutes** les dépendances transitives d’un APK Flutter qui embarquerait Tesseract ou Paddle via un plugin non choisi.
- Textes consultés aux URL ci-dessus le **7 décembre 2026** ; les ToS et versions Maven évoluent.
- Ne constitue pas une autorisation de développement V5 ni une modification du Blueprint.

---

## 10. Clôture

**Sélection expérimentale autorisée (juridiquement qualifiée) :** LiteRT + EfficientNet-Lite0 ; Tesseract + tessdata/tessdata_best + Leptonica ; PdfBox-Android ; PdfRenderer ; heuristiques Inventory ; (optionnel) PP-OCRv5 mobile + Paddle-Lite après SBOM.

**Exclus des expérimentations :** ML Kit ; MediaPipe Tasks AAR ; Syncfusion PDF ; MuPDF AGPL.

Fin du mandat **V5-00-C1**. Aucun commit, push, code ou Blueprint modifié.
