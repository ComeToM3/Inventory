# V5-00-C2 — Qualification définitive des chaînes technologiques

**Date :** 7 décembre 2026  
**Nature :** qualification documentaire — **aucun code, aucune dépendance installée, aucune expérimentation**  
**Précédents :** `v5-00-audit-faisabilite-cadrage-technique.md` · `v5-00-c1-qualification-juridique-commerciale-technologies.md`  
**Avertissement :** synthèse de textes publics vérifiés à la date du rapport. **Ce n’est pas un avis juridique.**

**Verdict global :** **PASSAGE AUX EXPÉRIMENTATIONS AUTORISÉ** pour les trois chaînes définitivement qualifiées ci-dessous (vision LiteRT 1.4.2 + EfficientNet-Lite0 ; OCR Tesseract4Android 4.9.0 + tessdata_best ; PDF PdfBox-Android 2.0.27.0 + PdfRenderer).  
LiteRT Maven **2.x** (dépendance `ai-delivery` / Play Core ToS) et la chaîne Paddle complète **ne sont pas** définitivement qualifiées.

---

## 1. Chaînes retenues et versions exactes

### 1.1 Chaîne VISION — définitivement qualifiée

| Rôle | Artefact | Version / identité | Provenance |
|---|---|---|---|
| Runtime Android | `com.google.ai.edge.litert:litert` | **1.4.2** | Maven Google · POM Apache-2.0 · [doc versions](https://developers.google.com/edge/litert/android) (ligne Interpreter ✅ Latest, minSdk 21, 2026-03-16) |
| API | `com.google.ai.edge.litert:litert-api` | **1.4.2** | Même dépôt Maven · POM Apache-2.0 · **aucune dépendance Maven déclarée** |
| Modèle | `efficientnet_lite0_int8.tflite` | Pin GCS `/1/` · taille **5 434 517** o · SHA-256 HF **`bc2ffe19c1118de0c0c2a9088992da5589722656e0fba81421385300a4a34b16`** | Upstream : `https://storage.googleapis.com/mediapipe-models/image_classifier/efficientnet_lite0/int8/1/efficientnet_lite0.tflite` (HTTP 200, Last-Modified 2023-04-26, Content-Length 5434517) · miroir HF commit **`a41ac2f251fb8f9e1f0d8cc12eea427d1c379cbc`** |
| Labels | embarqués dans `TFLITE_METADATA` du `.tflite` | — | Carte HF `litert-community/MediaPipe-ImageClassifier-EfficientNet-Lite0` |
| Pont Flutter | MethodChannel / code Kotlin Inventory | — | Code propriétaire Inventory (pas de plugin Flutter tiers) |

**Exclusions explicites de cette chaîne :**

- `com.google.ai.edge.litert:litert:2.x` / `litert-api:2.x` — tirent `com.google.android.play:ai-delivery` sous **Play Core SDK Terms of Service** (+ Google APIs ToS), incompatible avec le critère d’absence de ToS propriétaires / service Play imposé.
- `litert-gpu`, LiteRT in Play services, MediaPipe Tasks AAR, ML Kit (déjà exclus C1).

### 1.2 Chaîne OCR — définitivement qualifiée

| Rôle | Artefact | Version / identité | Provenance |
|---|---|---|---|
| Wrapper Android | `cz.adaptech.tesseract4android:tesseract4android` | **4.9.0** (tag Git `4.9.0`, commit release `15c5347`) | JitPack / dépôt `adaptech-cz/Tesseract4Android` · LICENSE Apache-2.0 |
| Moteur embarqué | Tesseract OCR | **5.5.1** (déclaré README 4.9.0) | Upstream `tesseract-ocr/tesseract` Apache-2.0 |
| Image | Leptonica | **1.85.0** | BSD-2-Clause |
| JPEG | libjpeg | **v9f** | Licence IJG |
| PNG | libpng | **1.6.48** | PNG Reference Library License v2 |
| Données langue | `eng.traineddata` | Tag **`tessdata_best/4.1.0`** · taille API GitHub **15 400 601** o · blob git `176dc3220de7db34d3b3aecbfa42043a6038348b` | https://github.com/tesseract-ocr/tessdata_best/blob/4.1.0/eng.traineddata · dépôt Apache-2.0 |
| Données langue | `fra.traineddata` | Tag **`tessdata_best/4.1.0`** · taille **3 972 885** o · blob git `f73e7dec0669dbac6443d8f83054b8b2a3146729` | Idem |
| Pont Flutter | MethodChannel Inventory | — | Pas de plugin Flutter OCR tiers |

Variante OpenMP (`tesseract4android-openmp:4.9.0`) : même licence ; non requise pour la qualification (préférer la variante standard pour SBOM minimal).

### 1.3 Chaîne PDF — définitivement qualifiée

| Rôle | Artefact | Version | Provenance |
|---|---|---|---|
| Texte PDF natif | `com.tom-roush:pdfbox-android` | **2.0.27.0** | Maven Central · POM Apache-2.0 |
| Crypto (transitif POM) | `org.bouncycastle:bcprov-jdk15to18` | **1.72** | Bouncy Castle Licence (équivalent MIT) |
| | `org.bouncycastle:bcpkix-jdk15to18` | **1.72** | Idem |
| | `org.bouncycastle:bcutil-jdk15to18` | **1.72** | Idem |
| Raster pages | `android.graphics.pdf.PdfRenderer` | API plateforme (minSdk Inventory 24) | SDK Android |
| Notices PdfBox | `NOTICE.txt` + EXTERNAL COMPONENTS du dépôt TomRoush | — | BSD-3 historiques pdfbox.org ; AFM / CMaps Adobe |

### 1.4 Interprétation — définitivement qualifiée (sans chaîne externe)

Heuristiques Inventory uniquement. Aucun artefact tiers.

### 1.5 Non retenues pour qualification définitive (rappel C1 + C2)

| Chaîne | Motif |
|---|---|
| LiteRT **2.4.1** (+ `ai-delivery`) | ToS Play Core / Google APIs sur dépendance transitive |
| MediaPipe Tasks / ML Kit | C1 — télémétrie + ToS |
| PaddleOCR + Paddle-Lite | Composants Apache isolés OK (C1) ; **SBOM d’intégration Android/Flutter non établie** → pas de qualification définitive |
| Syncfusion / MuPDF AGPL | C1 — incompatibles |

---

## 2. Nomenclature logicielle (SBOM prévisionnelle) et licences

### 2.1 Légende

- **V** = vérifié sur artefact/POM/licence officielle à la date du rapport.  
- **C** = à confirmer sur binaire construit (NOTICE dans AAR, SHA-256 des traineddata, arbre Gradle résolu).

### 2.2 SBOM — Vision

| Composant | Licence | Commercial / propriétaire / redistrib. | Redevance | Copyleft Inventory | Service / télémétrie imposée | Statut |
|---|---|---|---|---|---|---|
| litert 1.4.2 | Apache-2.0 (POM) | Oui | Non | Non | Non documentée pour cet artefact bundlé ; **ne pas** utiliser LiteRT Play services | **V** |
| litert-api 1.4.2 | Apache-2.0 (POM) | Oui | Non | Non | Non (POM sans dépendance) | **V** |
| efficientnet_lite0_int8.tflite | Apache-2.0 (carte HF + metadata) | Oui — voir §4 | Non | Non | Non | **V** |
| Pont Inventory | Propriétaire Inventory | — | — | — | Non | **V** |

### 2.3 SBOM — OCR

| Composant | Licence | Commercial OK | Redevance | Copyleft | Télémétrie | Statut |
|---|---|---|---|---|---|---|
| tesseract4android 4.9.0 | Apache-2.0 | Oui | Non | Non | Non | **V** |
| Tesseract 5.5.1 | Apache-2.0 | Oui | Non | Non | Non | **V** (version déclarée README) |
| Leptonica 1.85.0 | BSD-2-Clause | Oui | Non | Non | Non | **V** |
| libjpeg v9f | IJG | Oui (commercial encouragé) | Non | Non | Non | **V** |
| libpng 1.6.48 | libpng License v2 | Oui | Non | Non | Non | **V** |
| eng/fra tessdata_best 4.1.0 | Apache-2.0 (dépôt + LICENSE) | Oui | Non | Non | Non | **V** |
| Pont Inventory | Propriétaire | — | — | — | Non | **V** |

### 2.4 SBOM — PDF

| Composant | Licence | Commercial OK | Redevance | Copyleft | Télémétrie | Statut |
|---|---|---|---|---|---|---|
| pdfbox-android 2.0.27.0 | Apache-2.0 | Oui | Non | Non | Non | **V** |
| Notices PdfBox (AFM, CMaps, BSD-3) | Permissives + attribution | Oui | Non | Non | Non | **V** |
| BouncyCastle 1.72 (×3) | Bouncy Castle Licence ≈ MIT | Oui | Non | Non | Non | **V** |
| PdfRenderer | Plateforme Android | Oui | Non | N/A | N/A | **V** |

### 2.5 Confirmation des critères Inventory (chaque chaîne qualifiée)

| Critère | Vision 1.4.2 | OCR 4.9.0 | PDF 2.0.27.0 |
|---|---|---|---|
| Exploitation commerciale explicite | Oui (Apache / Apache modèle) | Oui | Oui |
| Redistribution app propriétaire gratuite/payante | Oui | Oui | Oui |
| Sans redevance obligatoire | Oui | Oui | Oui |
| Sans autorisation individuelle à obtenir | Oui | Oui | Oui |
| Sans plafond revenus / utilisateurs | Oui | Oui | Oui |
| Sans ouverture du code Inventory | Oui | Oui | Oui |
| Sans service externe / télémétrie imposée | Oui **si** runtime bundlé 1.4.2 (pas Play services, pas 2.x+ai-delivery) | Oui | Oui |

---

## 3. Preuves officielles des droits d’exploitation commerciale

### 3.1 LiteRT 1.4.2

- POM : `https://dl.google.com/dl/android/maven2/com/google/ai/edge/litert/litert/1.4.2/litert-1.4.2.pom` — licence Apache-2.0 ; dépendance unique `litert-api:[1.4.2]`.
- API POM : `.../litert-api/1.4.2/litert-api-1.4.2.pom` — Apache-2.0 ; **`<dependencies>` vide**.
- Code source projet : `https://raw.githubusercontent.com/google-ai-edge/LiteRT/main/LICENSE` — Apache-2.0.
- Doc plateforme : `https://developers.google.com/edge/litert/android` — 1.4.2 listé Interpreter ✅ Latest ; minSdk 21 (compatible Inventory minSdk 24).

**Contraste 2.4.1 (non retenu) :** `litert-api:2.4.1` dépend de `com.google.android.play:ai-delivery:0.1.1-alpha01`, licence POM = *Play Core Software Development Kit Terms of Service* (`https://developer.android.com/guide/playcore/license`), qui incorpore les Google APIs ToS et restreint la modification du code redistribuable.

**Contraste Play services :** la page *LiteRT in Google Play services* documente métriques vers Google — **hors** la chaîne bundlée 1.4.2 retenue.

### 3.2 EfficientNet-Lite0 int8

- Carte HF : `license: apache-2.0` ; SHA-256 et provenance GCS ; commit `a41ac2f…`.
- Upstream GCS `/1/` : taille alignée 5 434 517 o.
- Apache §2–§4 : usage commercial, redistribution Object, app propriétaire sans copyleft.

### 3.3 Tesseract4Android et ressources

- LICENSE wrapper : Apache-2.0 — `https://github.com/adaptech-cz/Tesseract4Android/blob/4.9.0/LICENSE`.
- README 4.9.0 : versions Tesseract 5.5.1, Leptonica 1.85.0, libjpeg v9f, libpng 1.6.48.
- Tesseract / tessdata_best LICENSE Apache-2.0 (dépôts officiels).
- Leptonica : BSD-2-Clause — `leptonica-license.txt` / leptonica.org.
- libjpeg IJG : usage commercial explicitement permis et encouragé ; notice binaire requise (« based in part on the work of the Independent JPEG Group ») — SPDX IJG / README IJG.
- libpng 1.6.48 : `https://raw.githubusercontent.com/pnggroup/libpng/v1.6.48/LICENSE` — usage commercial permis.

### 3.4 PdfBox-Android 2.0.27.0

- POM Maven Central : Apache-2.0 ; dépendances BouncyCastle 1.72 uniquement.
- `LICENSE.txt` / `NOTICE.txt` dépôt TomRoush.
- Bouncy Castle Licence : `http://www.bouncycastle.org/licence.html` (présentation comme MIT).

---

## 4. Conclusions EfficientNet-Lite0 et ImageNet

### 4.1 Distinctions

| Objet | Titulaire / texte | Portée |
|---|---|---|
| **Base ImageNet (Database)** | Princeton / Stanford — Terms of Access (FAQ archivée) | Accès et usage de **la base d’images** : « only for non-commercial research and educational purposes » |
| **Poids EfficientNet-Lite0** | Redistribution Google / litert-community | Fichiers `.tflite` sous **Apache-2.0** (carte HF + metadata) |
| **Runtime LiteRT** | Google AI Edge | Apache-2.0 (artefact 1.4.2) |

### 4.2 Analyse

1. Les Terms of Access ImageNet consultés (FAQ archivée image-net.org) encadrent l’usage de **« the Database »** par le chercheur ayant obtenu l’accès. Ils **ne contiennent pas** de clause énonçant que tout modèle entraîné sur ImageNet est interdit d’exploitation commerciale, ni que les poids redistribués par des tiers sous licence permissive sont soumis au régime NC de la base.
2. Les poids envisagés font l’objet d’une **autorisation explicite Apache-2.0** du redistributaire (carte officielle + métadonnées du binaire), distincte de l’accès à la base.
3. La doctrine selon laquelle « licence du jeu de données = licence des poids » n’est **pas** établie comme règle générale ; certains éditeurs l’imposent *contractuellement* sur *leurs* checkpoints (ex. notices NC explicites), ce qui **n’est pas** le cas des artefacts EfficientNet-Lite0 examinés. François Chollet (keras#13362) : en général les checkpoints ont leur propre licence (sans valeur d’avis juridique, mais cohérent avec la séparation des objets).
4. Il n’y a donc **pas de contradiction documentée** entre les ToA ImageNet (base) et l’Apache-2.0 des poids Google/litert-community qui empêcherait la qualification.
5. Un **risque juridique générique** (théories sur œuvres dérivées / contenus d’entraînement) existe pour tout modèle préentraîné sur des corpus web ; ce n’est pas une restriction concrète et textuelle propre à ces poids. Il peut être soumis à un juriste PI, **sans bloquer** la qualification documentaire C2.
6. **Aucun modèle alternatif n’est nécessaire** au titre de cette réserve.

### 4.3 Verdict ImageNet / EfficientNet

**Les droits commerciaux de redistribution et d’intégration dans une application propriétaire des poids `efficientnet_lite0_int8.tflite` (pin §1.1) sont établis par la licence Apache-2.0 applicable à ces artefacts.**  
Les ToA ImageNet régissent l’accès à la base, non une interdiction documentée d’exploiter ces poids.

---

## 5. Obligations à respecter lors de la distribution d’Inventory

1. **Apache-2.0** (LiteRT, modèle, Tesseract, tessdata, PdfBox, wrapper) : fournir le texte de licence aux destinataires ; conserver notices ; marquer les fichiers modifiés ; inclure contenu NOTICE le cas échéant (écran « licences open source » ou fichier NOTICE).
2. **BSD-2-Clause** (Leptonica) : reproduire copyright + conditions + disclaimer.
3. **IJG (libjpeg)** : dans la documentation produit / écran licences, mentionner : *« This software is based in part on the work of the Independent JPEG Group. »*
4. **libpng** : ne pas retirer les notices de copyright des sources redistribuées ; acknowledgment apprécié, non obligatoire.
5. **Bouncy Castle** : inclure le copyright et la permission notice.
6. **PdfBox EXTERNAL COMPONENTS** : conserver notices Adobe AFM/CMaps et BSD-3 pdfbox.org selon `LICENSE.txt` / `NOTICE.txt`.
7. **Ne pas** présenter Inventory comme produit Google / MediaPipe / Tesseract endorsé (marques, §6 Apache).
8. **Ne pas** basculer sur LiteRT Play services, LiteRT 2.x+`ai-delivery`, MediaPipe Tasks ou ML Kit sans **nouvelle** qualification.
9. Embarquer uniquement `eng`/`fra` (et éventuellement `osd` si ajouté plus tard) depuis **tessdata_best tag 4.1.0** (ou autre tag Apache officiel requalifié).

---

## 6. Vérifications restant nécessaires sur les artefacts finaux

Ces points sont **opérationnels** ; ils ne suspendent pas la qualification juridique des chaînes retenues, mais doivent précéder toute livraison utilisateur.

| ID | Vérification | Moment |
|---|---|---|
| C-V1 | Recalculer SHA-256 du `.tflite` téléchargé ; comparer à `bc2ffe19…4b16` | Avant expérimentation vision |
| C-V2 | Extraire `META-INF`/NOTICE des AAR `litert`/`litert-api` 1.4.2 et les joindre au dossier licences | Avant distribution |
| C-V3 | `./gradlew …dependencies` (module android) après ajout des deps ; confirmer **absence** de `ai-delivery` / Play Core | Dès intégration expérimentale |
| C-O1 | SHA-256 de `eng.traineddata` / `fra.traineddata` tag 4.1.0 (blob git seuls connus ici) | Avant embarquement |
| C-O2 | Confirmer dans l’AAR 4.9.0 les versions natives réellement liées (Tesseract/Leptonica/jpeg/png) | Après résolution JitPack |
| C-P1 | Inclure NOTICE PdfBox + licence BC dans l’écran licences | Avant distribution |
| C-P2 | Arbre Gradle pdfbox-android 2.0.27.0 = BC 1.72 uniquement (hors deps AndroidX déjà présentes) | Intégration |

---

## 7. Ambiguïtés non résolues et démarches

| Ambiguïté | Bloquante pour expérimentation ? | Démarche |
|---|---|---|
| Théories générales « dataset → poids » hors texte ImageNet/Apache | **Non** | Optionnel : consultation juriste PI avant store commercial large |
| Contenu exact NOTICE interne AAR LiteRT 1.4.2 | Non (Apache POM établi) | C-V2 |
| SHA-256 traineddata non publiés ici | Non (licence dépôt établie) | C-O1 |
| Chaîne LiteRT **2.x** | N/A — **non qualifiée** | Soit rester en 1.4.2 ; soit requalifier après exclusion prouvée de Play Core / acceptation ToS (hors objectifs actuels) |
| Paddle OCR intégré | N/A — **non qualifiée définitivement** | SBOM complet d’une intégration épinglée, sinon abandon |
| Plugins Flutter OCR/vision tiers | Non utilisés | Toute introduction ⇒ nouvelle C1/C2 |

Aucune ambiguïté **substantielle et textuelle** ne demeure sur les trois chaînes retenues au sens du §5 du mandat.

---

## 8. Verdict individuel de qualification

| Chaîne | Verdict | Condition d’usage |
|---|---|---|
| **Vision** = LiteRT **1.4.2** + EfficientNet-Lite0 int8 (pin §1.1) + pont Inventory | **Définitivement qualifiée** | Pas de 2.x / Play services / Tasks / ML Kit |
| **OCR** = Tesseract4Android **4.9.0** + tessdata_best **4.1.0** eng/fra + pont Inventory | **Définitivement qualifiée** | Notices IJG/BSD/Apache |
| **PDF texte** = PdfBox-Android **2.0.27.0** (+ BC 1.72) | **Définitivement qualifiée** | Notices PdfBox/BC |
| **PDF raster** = PdfRenderer | **Définitivement qualifiée** | API système |
| **Interprétation** = code Inventory | **Définitivement qualifiée** | — |
| LiteRT 2.x + ai-delivery | **Non qualifiée** | — |
| Paddle OCR stack complète | **Non qualifiée définitivement** | — |

---

## 9. Verdict global

### **AUTORISATION DES EXPÉRIMENTATIONS TECHNOLOGIQUES — OUI**

Sous réserve stricte d’utiliser uniquement les chaînes **définitivement qualifiées** (§8), avec les pins de version du §1 et les obligations du §5.

Les expérimentations visées par V5-00 (E1/E2/E6/E7 vision ; E3/E4/E5 documentaire) peuvent s’appuyer sur cette base **sans** installation dans le produit Inventory tant qu’un mandat d’expérimentation distinct ne l’autorise pas. Le présent mandat **n’autorise pas** l’intégration produit, la modification du Blueprint, ni le mandat suivant.

---

**Fin du mandat V5-00-C2.** Aucun commit · aucun push · aucun code modifié.
