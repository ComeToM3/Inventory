# V5-00 — Audit de faisabilité et cadrage technique

**Date :** 7 décembre 2026  
**Nature :** analytique, conceptuelle et documentaire — **aucune modification applicative**  
**Référence de départ :** `2.0.0+6131` · schéma SQLite **22** · sauvegarde format **2** · données **7** · Android `minSdk` 24 / `targetSdk` 36  
**Blueprint :** `docs/Inventory-V5-Blueprint.md` (vision fonctionnelle validée — conception détaillée à venir)  
**Socle V4 de référence :** `docs/invetory-v4.md` · `docs/testing.md` · rapports `docs/rapport-v4/`  
**Verdict :** **V5 PRÉPARABLE SOUS RÉSERVES — EXPÉRIMENTATIONS ET ARBITRAGES REQUIS AVANT IMPLÉMENTATION**

---

## 1. Résumé exécutif

Inventory V5 est un **enrichissement** du produit existant : reconnaissance visuelle pour faciliter la création des biens, acquisition documentaire avec extraction/confirmation, et espace **Analyse** comme projection informationnelle. Ce n’est pas une refonte.

Le socle actuel offre déjà des fondations réutilisables : documents multiples par bien (« Reçus »), photo principale, champs d’acquisition legacy masqués, projection Actions, agrégation financière de sous-arbre, sauvegarde médias, architecture locale hors ligne Android. **OCR, classification d’images, modèle transactionnel multi-biens, espace Analyse et interprétation structurée sont absents.**

La faisabilité technique globale est **plausible** sur Android local. Les risques majeurs ne sont pas l’existence de bibliothèques, mais :

1. la **qualité réelle** des noms génériques proposés (vocabulaire ImageNet / ML Kit vs biens Inventory, langues FR) ;
2. l’**interprétation** des factures (OCR ≠ compréhension ; multi-lignes, taxes, multi-biens) ;
3. l’**intégrité documentaire** (document partagé entre biens incompatible avec le modèle 1 fichier ↔ 1 ligne actuel) ;
4. les **licences et obligations** (surtout ML Kit : ToS Google + métriques ; Syncfusion : licence commerciale).

**Recommandation stratégique :** établir d’abord le modèle documentaire et transactionnel (fondation indépendante des moteurs ML), expérimenter vision et OCR sur appareil représentatif **avant** de figer Analyse et les dépendances, puis introduire Analyse comme projection analogue à Actions.

Ce mandat n’autorise aucune implémentation ni modification du Blueprint.

---

## 2. Analyse du socle existant et de sa réutilisabilité

### 2.1 Référentiel consulté

| Source | Usage |
|---|---|
| `docs/Inventory-V5-Blueprint.md` | Orientations validées / ouvertes |
| Philosophie, UX, Onboarding, Fondements scientifiques | Identité produit, sobriété, mémoire active |
| `.cursor/rules/inventory-engineering.mdc` | Enrichissement, réutilisation, arbre §4.1 |
| `pubspec.yaml`, `lib/core/**`, `lib/app/**`, Android | État réel |
| `docs/testing.md`, `docs/invetory-v4.md` | Contrats et continuité V4 |
| Documentation officielle ML Kit, MediaPipe/LiteRT, Tesseract, PaddleOCR, PdfBox-Android, Syncfusion | Capacités et licences |

### 2.2 Réutilisable directement

| Capacité | Localisation | Utilité V5 |
|---|---|---|
| Stockage documents (fichiers + `node_documents`) | `goods_document_store.dart`, Drift | Conservation de justificatifs |
| Plusieurs documents par bien | `sort_index`, `syncNodeDocuments` | Orientation « documents multiples » |
| Ouverture fichier (`OpenFilex`) | `goods_documents_field.dart` | Consultation du justificatif |
| Caméra / galerie | `image_picker` | Entrée photo création assistée |
| Photo principale WebP | `goods_photo_store.dart`, `nodes.photo_rel_path` | Miniature / patrimoine photographique (après redimensionnement adapté) |
| Fiche création Biens | `inventory_creation_screen.dart` | Préremplissage nom + photo + emplacement |
| Menu d’ajout Emplacement / Bien | `_TypePickerScreen` | Point d’extension « Prendre / Ajouter une photo » |
| Projection Actions | `actions_tree_controller.dart` | Modèle pour Analyse (prédicat + hiérarchie d’origine) |
| Politiques arbre partagées | `lib/app/tree/*` | Gestes, session, géométrie |
| Agrégation financière sous-arbre | `getSubtreeFinancialTotals` | Pattern pour mesures analytiques |
| Colonnes `purchase_*` | `nodes` | Transport historique ; **insuffisantes** comme modèle V5 |
| Sauvegarde médias | `backup_*`, `.invbackup` | Continuité documents/photos |
| Architecture locale | SQLite Drift, pas de client réseau prod | Cohérent avec traitement on-device |

### 2.3 À enrichir (pas à reconstruire)

| Élément | État | Enrichissement requis |
|---|---|---|
| Bouton « Reçus » | Un fichier par appui ; formats pdf/jpg/png/webp ; 15 Mo | Multi-sélection éventuelle ; formats ; libellé « Documents » ; pipeline post-import |
| Photo 320 px | Miniature seulement ; original non conservé | Conserver une source exploitable pour ML **avant** réduction, ou pipeline temporaire |
| Contrôleur Actions | Contrôleur et écran séparés du tree Biens | Pattern de projection à réutiliser ; éviter un 3ᵉ monolithe parallèle |
| Navigation 4 onglets | `main_navigation_screen.dart` | 5ᵉ destination Analyse si retenue |
| Backup données 7 | Codec strict | Montée schéma données 8+ pour tables V5 |
| Schéma Drift 22 | Migrations incrémentales récentes ; recreate <20 | Tables documents/associations/acquisitions |

### 2.4 Absences réelles

- OCR, classification d’images, TFLite/ML Kit/MediaPipe dans `pubspec.yaml`
- Tables factures, lignes d’achat, commerçants, taxes, extractions, confirmations
- Document partagé multi-biens (comptage de références)
- Espace Analyse / 5ᵉ onglet
- Entrées « Prendre une photo » / « Ajouter une photo » dans le menu d’ajout
- Intent Android `ACTION_SEND` / partage vers Inventory
- Extraction PDF native texte
- Export CSV/Excel analytique
- Interprétation structurée de reçus

### 2.5 Contradictions Blueprint ↔ produit

| Hypothèse Blueprint | Fait établi | Impact |
|---|---|---|
| Bouton Documents | UI « Reçus » ; multi-docs par ajouts successifs | Renommage/UX ; multi-sélection ouverte |
| Facture partagée entre biens (§8.2) | 1 `rel_path` par ligne ; suppression fichier sans refcount | **Conflit structurel** — nouveau modèle documentaire nécessaire |
| Photos déjà gérées | Oui, mais 320 px, 1 photo | Insuffisant pour OCR/vision sur fichier stocké |
| Projection type Actions | Existe pour Actions | Pattern valide ; socle contrôleur non unifié |
| `purchase_*` comme acquisition | Colonnes présentes, UI masquée (UX-CORR-03), non écrites à la création | Ne pas réactiver silencieusement comme modèle V5 |
| Formats « document bureautique » | Non supportés | Hors formats actuels ; à décider |
| Reconnaissance locale Android | Orientation ; faisabilité non démontrée | Expérimentation obligatoire |

### 2.6 Contraintes structurantes

- **Android uniquement** (pas de `ios/` ni desktop).
- **Hors ligne / local-first** : cohérent avec ML on-device ; incompatible avec dépendance obligatoire à une API cloud.
- **Intégrité** : CASCADE sur `node_documents` ; biens retirés conservent docs mais UI retrait limitée.
- **Sobriété** : Analyse ne doit pas alourdir Biens ; confirmation humaine obligatoire.
- **Arbre §4.1** : mutualiser mécanismes communs ; divergences métier seulement.

---

## 3. Faisabilité des capacités V5

### 3.1 Acquisition visuelle des biens

**Finalité Blueprint :** nom générique + photo + emplacement dans la fiche existante.

| Critère | Évaluation |
|---|---|
| Intégration parcours | **Faisable** — étendre le sélecteur d’ajout ; réutiliser `InventoryCreationScreen` |
| Traitement local | **Plausible** — MediaPipe/LiteRT ou ML Kit Image Labeling (bundled) |
| Qualité noms | **Incertaine** — vocabulaires ImageNet (~1000) ou ML Kit (~400+) en anglais ; mapping FR requis ; classes utiles présentes (guitar, coffeemaker, chair, laptop, hammer, power drill) mais lacunes et synonymes trop fins (`acoustic guitar` vs « Guitare ») |
| Photo stockée actuelle | **Inadaptée** — analyser l’image source avant compression 320 px |
| Gain d’effort | **À démontrer** — corrections + faux positifs peuvent annuler le bénéfice |
| Hors périmètre | Marque/modèle/prix automatique — correctement exclu |

**Verdict partiel :** orientation **techniquement plausible** ; **non démontrée** sur appareil représentatif ni en FR. Expérimentation = chemin critique avant choix de dépendance.

### 3.2 Acquisition et traitement documentaire

Séparer strictement les étapes :

| Étape | Faisabilité | Notes |
|---|---|---|
| **Acquisition** | **Démontrée partiellement** | Pick fichier, caméra/galerie images ; PDF déjà accepté ; partage Android / multi-import = pistes |
| **Extraction texte PDF natif** | **Plausible** | PdfBox-Android (Apache-2.0) ; pas PdfRenderer (raster seulement) |
| **OCR image / PDF scanné** | **Plausible** | ML Kit Text Recognition (Latin) ou Tesseract ; PDF scanné = rasteriser pages puis OCR |
| **Interprétation** | **Difficile / incertaine** | Heuristiques reçus (montants, dates, taxes CA/QC) ; pas de bibliothèque « facture universelle » locale mature sans règles métier ; VLM cloud hors orientation |
| **Correction / confirmation** | **Faisable UX** | Pattern propositions ≠ faits ; à concevoir sans formulaire exhaustif |
| **Association** | **Faisable après modèle** | 1 bien : enrichissement ; N biens : parcours successif Blueprint §8.2 |

**Conservation sans interprétation** : déjà alignée avec le produit (fichier utile même sans parsing).

### 3.3 Exploitation informationnelle (Analyse)

| Aspect | Faisabilité |
|---|---|
| Projection hiérarchique | **Forte** — calque Actions (`_projectedIds`, ancêtres nécessaires) |
| Mesures (coût HT, taxes, total, valeur actuelle) | **Faisable** après modèle d’acquisition confirmé ; agrégations SQL à concevoir (éviter doubles comptes) |
| Filtres / export | **Orientation ouverte** — CSV local plausible ; Excel = dépendance ou CSV compatible |
| Graphiques | Non requis par Blueprint |
| Éligibilité Stock | **À arbitrer** — parcours Biens explicitement retenu |

**Risque ergonomique :** 5ᵉ onglet vs section ; charge cognitive. Blueprint valide Analyse comme espace complémentaire facultatif.

### 3.4 Intégrité et continuité

| Domaine | Conséquence V5 |
|---|---|
| Modèle données | Tables documents canoniques + associations + acquisitions/lignes confirmées ; ne pas écraser `financial_value_cents` avec le prix d’achat |
| Médias | Refcount / document partagé ; staging tmp existant réutilisable |
| Migrations | Drift 23+ ; recreate liste tables ; pas de recreate destructif pour utilisateurs ≥20 |
| Backup | `backupDataSchemaVersion` 8+ ; codec strict ; anciennes apps rejettent nouvelles sauvegardes (voulu) |
| Performances | Modèles ML + tessdata / PDFBox augmentent APK et RAM ; à mesurer |
| Biens retirés | Politique de rétention justificatifs **ouverte** (Blueprint) |

---

## 4. Comparaison des solutions techniques

### 4.1 Reconnaissance visuelle (classification)

| Solution | Local / offline | Taille indic. | Qualité attendue | Licence / commercial | Intégration Flutter | Commentaire |
|---|---|---|---|---|---|---|
| **MediaPipe Tasks Image Classifier + EfficientNet-Lite0** | Oui (modèle bundlé) | ~5–19 Mo modèle | ImageNet-1k ; objets courants | **Apache-2.0** (SDK + modèles EfficientNet documentés) | Via Android natif / bindings | **Candidat prioritaire expérimental** — licence claire, pas de métriques Google obligatoires type ML Kit |
| **ML Kit Image Labeling (bundled)** | Oui | ~5,7 Mo | 400+ labels | **ToS Google APIs + ML Kit Terms** ; gratuit ; métriques d’usage vers Google ; interdiction reverse/extract modèles | Plugin / canal natif | Compatible commercial sous conditions ToS + disclosure Data Safety |
| **ML Kit unbundled (Play Services)** | Après téléchargement | ~200 Ko APK | Idem | Idem + dépendance Play Services | Idem | Moins cohérent avec « prêt hors ligne dès install » |
| **LiteRT custom model** | Oui | Variable | Dépend du fine-tuning | Selon modèle | Natif | Surcoût entraînement ; hors besoin générique initial |
| Cloud / GenAI / banque produits | Non local | — | Élevé potentiel | Coûts / ToS | — | **Hors orientation Blueprint** |

**Hypothèse technique (non démontrée) :** un mapping ImageNet → libellés FR génériques (« Guitare », « Perceuse », « Cafetière ») + seuil de confiance + top-k corrigible suffit pour un MVP ; sinon le parcours dégrade en création manuelle avec photo.

### 4.2 OCR et PDF

| Solution | Rôle | Local | Licence | Coût | Limites |
|---|---|---|---|---|---|
| **ML Kit Text Recognition v2 bundled** | OCR image (Latin) | Oui | ToS Google + métriques | Gratuit | ~4 Mo/script ; pas d’interprétation |
| **Tesseract (+ tessdata)** | OCR | Oui | Apache-2.0 (+ attribution) | Gratuit | Intégration mobile plus lourde ; perf variable ; plugins Flutter hétérogènes |
| **PaddleOCR / PP-OCR** | OCR haute précision | Oui (déploiement edge plus complexe) | Apache-2.0 code + modèles HF vérifiés Apache-2.0 | Gratuit | Empreinte et outillage Android plus lourds que ML Kit |
| **PdfBox-Android** | Texte PDF natif | Oui | Apache-2.0 | Gratuit | PDF scanné sans texte → OCR après raster |
| **Android PdfRenderer** | Raster pages | Oui | Plateforme | — | Pas d’extraction texte |
| **Syncfusion Flutter PDF** | Texte / PDF riche | Oui | **Licence commerciale / Community** | Potentiel payant | **Incompatible** avec objectif « sans redevance » sauf qualification Community et acceptation ToS Syncfusion |

**Pipeline recommandé (conceptuel, non arrêté) :**

1. Si PDF → tenter extraction texte (PdfBox).
2. Si texte insuffisant / image → OCR (candidat A : ML Kit ; candidat B : Tesseract si autonomie licence stricte).
3. Interprétation = couche Inventory (règles + confirmation), pas le moteur OCR.

### 4.3 Interprétation documentaire

| Approche | Avantages | Limites |
|---|---|---|
| Heuristiques locales (regex, montants, dates, mots-clés taxes) | Offline, contrôlable, pas de licence ML | Fragile hors formats connus ; effort itératif |
| Modèles document layout / receipt open source | Meilleure structure | Poids, licences modèles à vérifier unitairement, intégration |
| LLM / VLM cloud | Qualité perçue | Réseau, coût, confidentialité, hors Blueprint |

**Fait :** aucune solution examinée ne transforme un reçu arbitraire en lignes d’achat fiables sans confirmation humaine. Le Blueprint l’anticipe correctement.

### 4.4 Matrice de compatibilité commerciale

Légende : **C** compatible · **CC** compatible sous conditions · **I** incertaine · **X** incompatible avec les objectifs envisagés (autonomie, distribution commerciale sans ouverture forcée du code Inventory, sans redevance récurrente obligatoire).

| Composant | Licence / ToS | Redistribution commerciale Inventory | Attribution / obligations | Métriques / réseau | Verdict |
|---|---|---|---|---|---|
| MediaPipe Tasks + EfficientNet-Lite0 (Apache-2.0 documenté) | Apache-2.0 | Oui | NOTICE / licence Apache | Non imposé par Apache | **C** |
| Tesseract + tessdata Apache | Apache-2.0 | Oui | Licence + NOTICE | Non | **C** |
| PdfBox-Android | Apache-2.0 | Oui | Licence + NOTICE | Non | **C** |
| PaddleOCR + modèles HF Apache-2.0 vérifiés | Apache-2.0 | Oui | Licence + NOTICE ; **vérifier chaque poids** | Non | **CC** (vérif modèle par modèle) |
| ML Kit Image Labeling / Text Recognition | Google APIs ToS + ML Kit Terms | Oui si respect ToS ; pas d’obligation copyleft Inventory | Disclosure privacy / Play Data Safety ; pas de reverse engineering modèles | **Oui** — métriques perf/usage vers Google (images utilisateur non envoyées selon doc) | **CC** |
| Syncfusion Flutter PDF | Proprietary / Community | Sous licence Syncfusion | Conditions Community (revenu / effectif) ou payant | — | **X** (ou CC strictement Community si critères et volonté d’accepter ToS) |
| API OCR cloud payantes | Propriétaire | Souvent | Abonnement / quota | Obligatoire | **X** vs orientation locale sans coût récurrent |
| Modèles Gemma / GenAI ML Kit | Termes additionnels | À lire séparément | — | — | **I / hors périmètre** |

**Précisions importantes :**

- **Open source ≠ libre d’obligations** : Apache exige redistribution des notices, pas l’ouverture du code Inventory.
- **ML Kit « gratuit » ≠ sans conditions** : ToS, métriques, Data Safety, interdiction d’extraire les modèles.
- **Licences des poids** : toujours vérifier la carte du modèle exact versionné ; ne pas généraliser depuis le repo parent.
- **Validation juridique spécialisée** recommandée avant distribution commerciale si adoption ML Kit (ToS Google) ou Syncfusion.

*Cette matrice n’est pas un avis juridique. Elle synthétise les textes publics consultés à la date du rapport.*

---

## 5. Difficultés, risques et dépendances

### 5.1 Risques susceptibles de remettre en cause une orientation

| Risque | Effet | Mitigation |
|---|---|---|
| Noms génériques peu pertinents en usage réel | Création assistée inutile ou irritante | PoC Motorola + corpus photos ; abandon possible de la capacité sans bloquer documents/Analyse |
| Interprétation factures trop faible | Effort de correction > saisie manuelle | MVP : conservation + saisie assistée minimale ; heuristiques progressives |
| Partage document multi-biens mal modélisé | Doubles comptes, suppressions orphelines, backup incohérent | Concevoir document canonique + associations **avant** UI Analyse |
| Empreinte APK / RAM | Refus utilisateurs, crash low-end | Mesurer ; modèles int8 ; chargement différé |
| ML Kit metrics vs promesse privacy | Contradiction perception « 100 % local » | Préférer MediaPipe/Tesseract **ou** disclosure explicite |
| 3ᵉ arborescence non mutualisée | Dette structurelle | Extraire/réutiliser pattern projection avant clone |

### 5.2 Dépendances entre capacités

```text
Modèle documentaire + acquisitions confirmées
        │
        ├──► Confirmation / association multi-biens
        │         │
        │         └──► Analyse (projection + agrégats)
        │
        ├──► Pipeline OCR/PDF (expérimentation parallèle)
        │
Création assistée vision ──► (indépendant fonctionnellement)
        │
        └──► Partage photo création (pipeline image source)
```

Vision et documentaire sont **orthogonalement** utiles ; le modèle de données documentaire est la fondation d’Analyse.

### 5.3 Contraintes V4 encore actives

V5 présuppose la consolidation V4 (Actions, rappels, sauvegarde). L’expérimentation utilisateur V4-05-C8 est en cours ou prévue ; elle n’évalue pas V5. Ne pas engager V5 applicatif tant que les contrats V4 critiques ne sont pas stables pour le périmètre touché (backup, arbre, fiche Biens).

---

## 6. Questions résolues et réponses argumentées

| # | Question | Réponse | Nature | Incertitude |
|---|---|---|---|---|
| Q1 | V5 exige-t-elle une nouvelle architecture applicative ? | **Non.** Enrichissement : médias, moteur, projection, navigation. | Fait + reco | Faible |
| Q2 | Le bouton Documents existe-t-il ? | **Oui** sous le nom « Reçus » ; multi-docs possibles séquentiellement. | Fait | Nulle |
| Q3 | Peut-on partager une facture entre biens avec le schéma actuel ? | **Non** sans refonte documentaire (refcount). | Fait | Nulle |
| Q4 | Les `purchase_*` suffisent-ils pour V5 §8 ? | **Non** pour multi-lignes, taxes ventilées, multi-biens. Réutilisables éventuellement comme cache dénormalisé d’un résumé. | Fait + reco | Faible |
| Q5 | La photo 320 px sert-elle à la vision/OCR ? | **Non** comme source. Analyser avant compression ou conserver une résolution intermédiaire. | Fait | Nulle |
| Q6 | Analyse peut-elle réutiliser Actions ? | **Le pattern de projection oui** ; le contrôleur actuel non tel quel (duplication). | Fait + reco | Faible |
| Q7 | Le traitement doit-il être cloud ? | **Non exigé** ; orientation locale cohérente et préférable. | Blueprint + reco | Nulle |
| Q8 | OCR = compréhension ? | **Non.** Étapes distinctes ; confirmation humaine obligatoire. | Blueprint + fait technique | Nulle |
| Q9 | Syncfusion est-il adapté ? | **Non recommandé** (licence commerciale). Préférer PdfBox-Android. | Licence | Faible |
| Q10 | MediaPipe EfficientNet couvre-t-il des biens typiques ? | **Partiellement** (classes ImageNet utiles documentées). Couverture réelle et libellés FR à prouver. | Doc + hypo | **Élevée** |
| Q11 | Faut-il un nouvel écran de création pour la vision ? | **Non** — préremplir la fiche existante. | Blueprint | Nulle |
| Q12 | La valeur actuelle doit-elle être écrasée par le prix d’achat ? | **Non** — sémantiques distinctes (Blueprint §8.1). | Blueprint | Nulle |
| Q13 | Backup actuel absorbe-t-il V5 sans changement ? | **Non** — nouvelles tables ⇒ data schema 8+, codec, tests médias. | Fait | Nulle |
| Q14 | Plateformes hors Android ? | **Hors dépôt actuel** ; V5 se conçoit pour Android. | Fait | Nulle |
| Q15 | Excel import inventaire ? | **Non exigence V5** (Blueprint). | Blueprint | Nulle |

---

## 7. Questions nécessitant une expérimentation

Ces points ne peuvent pas être tranchés raisonnablement par documentation seule.

| ID | Expérimentation | Objectif observable | Critère d’arrêt |
|---|---|---|---|
| E1 | Classification MediaPipe EfficientNet-Lite0 (et éventuellement ML Kit Labeling) sur corpus de photos de biens réels (atelier, maison, cuisine) | Top-1/Top-3 pertinents ; latence ; RAM ; taille APK | Décision go/no-go vision ; choix techno |
| E2 | Mapping labels EN → noms génériques FR Inventory | Libellés acceptables sans correction systématique | Dictionnaire MVP ou abandon mapping auto |
| E3 | OCR ML Kit Text Recognition vs Tesseract sur reçus papier, captures d’écran, PDF scannés (CA/QC bilingues si possible) | Taux de caractères / champs récupérables | Choix OCR ; exclusion de formats |
| E4 | Extraction PdfBox sur factures PDF numériques marchandes | Texte utilisable sans OCR | Brancher pipeline PDF natif en premier |
| E5 | Heuristiques d’interprétation sur 20–50 documents représentatifs | Champs commerçant/date/total/taxes/lignes proposés avec effort de correction | Périmètre MVP interprétation |
| E6 | Mesure empreinte APK + cold start + pics mémoire sur Motorola représentatif | Budget ressources acceptable | Bundling vs différé ; exclusion Paddle si trop lourd |
| E7 | Parcours chronométré : création manuelle vs assistée photo (corrections comprises) | Gain d’effort réel | Garder / différer / abandonner vision |

**Ordre suggéré des preuves :** E4 → E3 → E5 pour documentaire ; E1 → E2 → E6 → E7 pour vision (parallélisables).

---

## 8. Arbitrages nécessitant une décision utilisateur

Seules les décisions fonctionnelles / stratégiques non déductibles du code ou du Blueprint.

### A1 — Ambition d’interprétation documentaire pour un premier livrable V5

- **Problème :** OCR seul ne livre pas Analyse utile ; interprétation complète est coûteuse et incertaine.
- **Options :**
  1. **MVP sobre** : multi-documents + conservation + saisie/confirmation manuelle légère de quelques champs (date, commerçant, coût, taxes) + Analyse sur données confirmées.
  2. **MVP assisté** : + OCR/PDF extraction + propositions heuristiques corrigibles.
  3. **Ambition élevée** : multi-lignes automatiques + ventilation taxes + rapprochement multi-biens dès V5.0.
- **Recommandation :** **Option 2** si E3–E5 favorables ; sinon **Option 1**. Éviter l’option 3 comme exigence initiale.
- **Incertitude :** moyenne — dépend des preuves E3–E5 et du pilote artiste.

### A2 — Politique de rétention des justificatifs après retrait/suppression d’un bien

- **Problème :** usage administratif vs intégrité cycle de vie.
- **Options :** conserver documents orphelins consultables ; supprimer avec le bien ; conserver tant qu’une association Analyse/export existe.
- **Recommandation :** **ne pas trancher dans le code avant conception** ; pour le modèle, prévoir documents indépendants du cycle de vie du nœud (association rompable).
- **Nécessite arbitrage utilisateur** avant spécification.

### A3 — Éligibilité Stock / autres espaces à Analyse et documents

- **Blueprint :** Biens retenu ; Stock à arbitrer.
- **Recommandation audit :** **Biens seulement** pour V5.0 ; Stock ultérieur si besoin réel.
- **Arbitrage utilisateur** si un usage cuisine/pro impose Stock dès V5.

### A4 — Tolérance privacy / métriques ML Kit

- **Problème :** ML Kit envoie des métriques d’API à Google (pas les images, selon documentation).
- **Options :** accepter + disclosure ; ou exclure ML Kit au profit MediaPipe/Tesseract/PdfBox.
- **Recommandation :** **préférer la voie Apache (MediaPipe + PdfBox + Tesseract si besoin)** pour alignement « autonomie locale » ; garder ML Kit comme alternative de perf OCR si E3 l’exige et si disclosure acceptée.
- **Arbitrage utilisateur** sur la position privacy produit.

### A5 — Place d’Analyse dans la navigation

- **Options :** 5ᵉ onglet ; entrée menu ; mode de Biens ; section.
- **Recommandation technique :** 5ᵉ destination cohérente avec le Blueprint « cinq espaces », mais **après** données confirmées existantes ; sinon Analyse vide = friction.
- **Arbitrage UX utilisateur** au moment de la conception détaillée.

### A6 — Priorité relative vision vs documentaire vs Analyse

- **Recommandation :** **documentaire (modèle + conservation + confirmation) → Analyse minimale → vision** en parallèle expérimental, intégration produit vision seulement si E7 positif.
- **Arbitrage** si le pilote artiste valorise surtout la photo de création ou surtout les factures.

---

## 9. Direction technique recommandée

### 9.1 Principes

1. Enrichir, ne pas reconstruire.
2. **Document canonique + associations** avant toute UI multi-biens.
3. Distinguer extraction, proposition, confirmation, agrégation.
4. Réutiliser projection Actions pour Analyse.
5. Choisir des dépendances **C / CC Apache-first** ; n’adopter ML Kit qu’avec arbitrage A4.
6. Ne figer ni UI Analyse ni dépendance ML avant preuves E1–E7 pertinentes.
7. Préserver `financial_value_cents` ≠ coût d’acquisition.

### 9.2 Fondations établissables sans lever toutes les incertitudes ML

- Spécification du modèle : `documents`, `document_links`, `acquisitions` / `acquisition_lines` (noms à définir en conception), états proposed/confirmed.
- Règles d’intégrité : pas de double comptage ; taxes ventilées explicites ou « non ventilé » ; null ≠ 0.
- Extension backup schéma données + tests contrat.
- Extension formats / multi-pick **si** A1 le requiert, sans OCR.
- Esquisse projection Analyse en lecture seule sur données confirmées manuelles.

### 9.3 Choix techniques provisoires (hypothèses de travail, non décisions produit)

| Domaine | Hypothèse de travail | Condition |
|---|---|---|
| Vision | MediaPipe EfficientNet-Lite0 + mapping FR | E1/E2/E7 positifs |
| PDF texte | PdfBox-Android | E4 positif |
| OCR | Tesseract **ou** ML Kit selon A4 + E3 | Preuve qualité |
| Interprétation | Heuristiques Inventory + confirmation | E5 |
| Analyse | Contrôleur de projection dédié réutilisant politiques `tree/` | Après données |
| Export | CSV UTF-8 d’abord | Si A1 livre des données |

### 9.4 Ce qui n’est pas recommandé

- Syncfusion comme dépendance PDF par défaut.
- Cloud OCR/LLM comme fondation.
- Réactiver l’UI `purchase_*` comme substitut au modèle transactionnel.
- Troisième arborescence clonée sans réutiliser le pattern Actions.
- Promesses fiscales / valeur probante (Blueprint §9).

---

## 10. Proposition d’ordre de développement

*Proposition de progression — **non autorisée** par ce rapport. Aucune séquence n’est engagée.*

| Phase | Contenu | Dépendances | Statut |
|---|---|---|---|
| **V5-00** | Le présent audit | — | **Livré** |
| **V5-01** | Conception modèle documentaire + acquisitions + backup ; arbitrages A1–A3 | Blueprint + audit | Conception |
| **V5-02** | Expérimentations E3–E5 (PDF/OCR/interprétation) hors produit ou banc isolé | A4 si ML Kit | Preuves |
| **V5-03** | Expérimentations E1–E2–E6–E7 (vision) | — | Preuves |
| **V5-04** | Implémentation conservation multi-docs enrichie + confirmation manuelle/minimale | V5-01 | Produit |
| **V5-05** | Pipeline extraction (PDF puis OCR) + propositions | V5-02, V5-04 | Produit |
| **V5-06** | Association multi-biens / parcours facture | V5-01, V5-05 | Produit |
| **V5-07** | Espace Analyse (projection, mesures, filtres MVP) | Données confirmées | Produit |
| **V5-08** | Création assistée par photo (si go E7) | V5-03 | Produit optionnel |
| **V5-09** | Export / durcissement intégrité / réception | V5-07 | Consolidation |

**Chemin critique :** V5-01 → preuves documentaires → conservation/confirmation → Analyse.  
**Vision :** parallèle en preuves ; intégration seulement si bénéfice démontré.

---

## 11. Sources consultées et limites de l’analyse

### 11.1 Sources produit

- `docs/Inventory-V5-Blueprint.md`
- `docs/invetory-v4.md`, `docs/testing.md`, `docs/v4-contrats-actions-rappels.md`
- Documents directeurs (Philosophy, UX-Principles, Onboarding, Scientific-Foundations)
- Code : `pubspec.yaml`, `lib/core/database/inventory_database.dart`, `lib/core/media/*`, `lib/core/backup/*`, `lib/app/goods_*`, `lib/app/inventory_creation_screen.dart`, `lib/app/actions/*`, `lib/app/tree/*`, `main_navigation_screen.dart`, manifests Android
- Rapports V4 pertinents (projection Actions, sauvegarde, seed C8)

### 11.2 Sources techniques externes (consultées 7 déc. 2026)

- [ML Kit guides / Image Labeling / Text Recognition v2 / Terms / Data disclosure](https://developers.google.com/ml-kit)
- [Google APIs Terms of Service](https://developers.google.com/terms)
- [MediaPipe Image Classifier](https://developers.google.com/edge/mediapipe/solutions/vision/image_classifier) ; modèles EfficientNet Lite Apache-2.0 (cartes HF litert-community)
- Tesseract `LICENSE` (Apache-2.0)
- PaddleOCR `LICENSE` + cartes modèles Hugging Face (Apache-2.0 déclarées pour échantillon vérifié)
- PdfBox-Android (Apache-2.0)
- Syncfusion Flutter PDF license (commercial / Community)
- Listes de classes ImageNet-1k (synsets utiles : guitar, coffeemaker, hammer, laptop, power drill, chairs, etc.)

### 11.3 Limites

- **Aucune exécution** de modèle ML, OCR ou benchmark appareil dans ce mandat.
- Licences **transitives** des plugins Flutter non auditées fichier par fichier.
- Qualité OCR/interprétation sur documents québécois/canadiens **non mesurée**.
- Besoin réel du pilote artiste **non observé** ici (Blueprint §10).
- Pas d’avis juridique formel.
- État V4 utilisateur (expérimentation C8) peut encore faire évoluer des détails d’arbre/fiche sans changer les conclusions structurelles V5.

### 11.4 Distinction épistémique

| Type | Exemples dans ce rapport |
|---|---|
| **Faits établis** | Schéma `node_documents`, photo 320 px, absence ML dans pubspec, projection Actions, codecs backup |
| **Hypothèses** | Pertinence ImageNet en usage réel ; suffisance des heuristiques de reçus |
| **Recommandations** | Apache-first ; modèle documentaire avant Analyse ; ordre de phases |
| **Décisions ouvertes** | Section 8 (A1–A6) |

---

## 12. Verdict de préparation de V5

### **V5 PRÉPARABLE SOUS RÉSERVES**

| Dimension | Verdict |
|---|---|
| Alignement Blueprint / philosophie | Cohérent (enrichissement, sobriété, local) |
| Réutilisabilité du socle | **Bonne** pour médias, fiche, projection, backup |
| Faisabilité documentaire (conservation) | **Haute** |
| Faisabilité OCR/PDF extraction | **Plausible** — à démontrer (E3–E4) |
| Faisabilité interprétation | **Incertaine** — chemin critique produit |
| Faisabilité Analyse | **Haute** une fois données confirmées |
| Faisabilité vision | **Plausible** — go/no-go après E1/E7 |
| Compatibilité commerciale des candidates Apache | **Favorable** sous attributions |
| ML Kit | **Compatible sous conditions** (ToS + métriques) |
| Syncfusion PDF | **Non retenu** par défaut |
| Prêt à implémenter V5 applicatif | **Non** — conception modèle + preuves + arbitrages A1–A4 d’abord |

**Prochaine étape légitime (hors engagement) :** conception détaillée du modèle documentaire/transactionnel et plan d’expérimentations E1–E7, **après** validation utilisateur des arbitrages de la section 8 jugés prioritaires.

---

**Fin du mandat V5-00.**  
Aucun code modifié · Blueprint non altéré · aucun commit/push · aucun mandat suivant engagé.
