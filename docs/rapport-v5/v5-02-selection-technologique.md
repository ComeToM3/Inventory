# V5-02 — Sélection technologique

**Date :** 7 décembre 2026  
**Nature :** mandat **décisionnel et documentaire** — aucun développement applicatif, aucune intégration produit, aucun commit/push  
**Références :** Blueprint V5 · documents directeurs (pérennité, environnement distribué) · V5-00…C3 · V5-01 · V5-01-C1 · lab `experiment/v5-01`  
**Statut du présent document :** **sélection proposée — soumise à validation du propriétaire**  
**Avertissement :** consolidation de preuves et qualifications antérieures ; **ce n’est pas un avis juridique**.

---

## Verdict

Sous réserve de validation du propriétaire, la sélection technologique de V5 est **suffisamment établie pour engager la conception informationnelle (V5-03)**, dans le périmètre recentré suivant :

- **Extraction PDF texte :** PdfBox-Android **2.0.27.0** — **retenue**  
- **Interprétation :** moteur documentaire **propre à Inventory** (orientation) — **retenue** ; implémentation expérimentale C1 **non figée**  
- **Vision biens / OCR / extraction depuis images :** **reportées** (connaissances préservées, hors périmètre actif V5)

Cette sélection **n’équivaut pas** à une validation fonctionnelle du moteur, ni à une autorisation d’intégration produit.

---

## 1. Synthèse des connaissances acquises

| Source | Apport utile à la sélection |
|---|---|
| V5-00 | Faisabilité structurelle ; écart document multi-biens / refcount |
| V5-00-C1 | Matrice commerciale Apache-first ; exclusions ML Kit / Syncfusion / MuPDF AGPL |
| V5-00-C2 | Pins définitifs : LiteRT 1.4.2 · Tesseract4Android 4.9.0 · **PdfBox 2.0.27.0** · BouncyCastle 1.72 |
| V5-00-C3 | Réserves utilité réelle, empreinte, multi-biens, concurrence V4 |
| V5-01 | Vision partielle utile ; OCR fonctionnel mais empreinte lourde ; PDF texte gain net |
| V5-01-C1 | PdfBox + spans spatiaux démontrés ; moteur Dart propre prometteur ; APK lab PDF-seul ~56 Mo ; corpus synthétique limité |

Aucun élément nouveau n’impose de **réouvrir** les qualifications C1/C2 pour PdfBox. Les chaînes vision/OCR restent **qualifiées** mais **non actives**.

---

## 2. Décisions du propriétaire prises en compte

1. V5 est **recentrée** sur l’acquisition, l’interprétation et l’exploitation d’informations issues de **documents numériques à texte directement exploitable**.  
2. Sont **reportés** (non abandonnés) : reconnaissance visuelle des biens ; extraction depuis images ; OCR.  
3. Les connaissances et réalisations expérimentales correspondantes doivent être **préservées** hors périmètre technologique actif.  
4. Le développement ultérieur de solutions propres de vision/extraction image demeure une **possibilité**, non un engagement.  
5. Les résultats V5-01 ne suffisaient pas à justifier une intégration ; C1 a approfondi le documentaire numérique.

Ces décisions **prévalent** sur les recommandations agents antérieures qui plaçaient vision/OCR dans le chemin critique de V5.

---

## 3. Sélection technologique motivée

### 3.1 Extraction documentaire — PdfBox-Android

| Critère | Évaluation |
|---|---|
| Qualité extraction texte | Démontrée (V5-01, C1) sur PDF texte |
| Structure / spatial | Spans page/x/y démontrés (C1) — utiles à l’interprétation |
| Local / offline | Oui ; aucune dépendance cloud |
| Compatibilité Inventory | minSdk 24 ; intégration Android/Flutter via pont natif expérimentée |
| Droits | Apache-2.0 + notices PdfBox ; commercial OK (C1/C2) |
| Empreinte | AAR ~3,1 Mo ; impact lab dominant = Flutter ; **empreinte marginale Inventory = estimation** |
| Sécurité / maintenance | 0 CVE OSV au 2026-12-07 ; pin stable ; packaging JPX/R8 à traiter à l’intégration |
| Limites | PDF image/scanné hors chaîne active ; crypto BouncyCastle transitive pour PDF protégés |

**Aucune alternative recherchée :** aucun obstacle significatif ne remet en cause PdfBox pour le périmètre texte.

**PdfRenderer (plateforme) :** utile surtout au basculement OCR de pages raster — **hors périmètre actif** tant que l’OCR est reporté. Conservé comme option de maturation, non comme dépendance active V5.

### 3.2 Interprétation informationnelle — moteur propre Inventory

| Critère | Évaluation |
|---|---|
| Distinction extraction / interprétation | Respectée expérimentalement |
| Indépendance techno | Dart pur consommant une représentation `ExtractedDocument` |
| Généralisation | Prometteuse sur corpus synthétique eval ; **non prouvée sur documents commerciaux réels** |
| Évolutivité | Peut accueillir d’autres extracteurs / formats ultérieurs |
| Maintenabilité | Code Inventory ; pas de runtime ML documentaire tiers |
| Implémentation C1 | **Prototype d’apprentissage**, non contrat produit |

**Orientation retenue :** poursuivre un moteur d’interprétation **propre**, local, sans figer algorithmes ni architecture interne.

**Écarté pour V5 actif :** introduction d’une stack NLP/ML documentaire tierce (non nécessaire au stade actuel ; sobriété).

### 3.3 Exploitation informationnelle

L’ambition d’exploiter articles, quantités, montants, taxes et relations **demeure**. Elle n’est **pas réduite** aux métadonnées générales.

Le **périmètre fonctionnel définitif** (champs exposés, parcours confirmation, Analyse) relève des mandats de conception — **pas** de la présente sélection.

---

## 4. Composants et versions retenus (périmètre actif V5)

| Responsabilité | Composant | Version / pin | Statut |
|---|---|---|---|
| Extraction PDF texte | `com.tom-roush:pdfbox-android` | **2.0.27.0** | **Retenue** |
| Transitif crypto PDF | `org.bouncycastle:bcprov/bcpkix/bcutil-jdk15to18` | **1.72** (POM PdfBox) | **Retenue** (transitive) |
| Interprétation | Code Inventory (Dart/Kotlin selon conception) | — | **Retenue (orientation)** |
| Pont Flutter ↔ Android | MethodChannel / FFI — à concevoir en intégration | — | **À concevoir** |
| Runtime Flutter / Drift / etc. | Socle Inventory existant | versions produit | **Hors sélection V5** (inchangé) |

Notices / AFM / CMaps PdfBox : obligations d’attribution à satisfaire **avant distribution** (condition d’intégration, non obstacle à la sélection).

---

## 5. Conditions juridiques et techniques applicables

### 5.1 Nécessaires à la **sélection** (satisfaites au regard des dossiers C1/C2 + C1 expérimental)

- Licence permissive compatible redistribution app propriétaire  
- Pas de redevance / plafond utilisateurs documenté  
- Pas de copyleft forçant l’ouverture d’Inventory  
- Pas de service distant obligatoire pour PdfBox  
- Pin de version identifiable et reproductible  
- Démonstration expérimentale d’extraction locale utile  

### 5.2 À satisfaire avant **intégration / distribution / commercialisation** (ouvertes)

| Condition | Nature |
|---|---|
| Inclusion NOTICE / licences open source dans le produit | Obligation Apache / notices PdfBox |
| Arbre Gradle résolu + SBOM d’intégration Inventory | Confirmation « C » (C2) |
| Politique R8/ProGuard (classe JPX optionnelle) | Packaging |
| Mesure empreinte **dans** l’APK Inventory (pas le lab) | Sobriété |
| Évaluation sur documents numériques **commerciaux réels** | Maturation fonctionnelle |
| Contrat proposition ≠ validation (UX + modèle) | Conception |
| Modèle document partagé multi-biens (refcount) | Conception informationnelle (écart V5-00) |
| Revue CVE périodique des pins | Sécurité continue |

**Absence de CVE OSV ≠ garantie de sécurité.**

Aucune ambiguïté juridique **bloquant la sélection** de PdfBox n’a été identifiée dans C1/C2. Toute ambiguïté nouvelle devra être signalée avant distribution.

---

## 6. Orientations de développement propres à Inventory

1. **Extraire** via composant tiers maîtrisé (PdfBox pin).  
2. **Interpréter** via logique Inventory, remplaçable et testable, découplée de l’extracteur.  
3. **Confirmer** humainement toute proposition avant statut de connaissance.  
4. **Conserver** le justificatif indépendamment de la qualité d’interprétation.  
5. **Ne pas** coupler la réussite documentaire à la vision ou à l’OCR.  
6. Préserver la possibilité d’un **environnement informationnel distribué** ultérieur sans introduire synchronisation/cloud dans V5 actif (document directeur — orientation long terme, non mandat présent).

---

## 7. Technologies reportées ou écartées

| Technologie / chaîne | Statut | Motif |
|---|---|---|
| LiteRT 1.4.2 + EfficientNet-Lite0 | **Reportée** | Qualifiée C2 ; pertinence produit insuffisante (V5-01) ; hors recentrage |
| Tesseract4Android 4.9.0 + tessdata_best eng/fra | **Reportée** | Qualifiée ; utile mais empreinte/effort ; hors recentrage OCR |
| PdfRenderer (raster PDF) | **Reportée** (option) | Principalement pour OCR pages |
| Solutions vision/OCR **propres** Inventory | **À arbitrer plus tard** | Possibilité propriétaire, non engagement |
| LiteRT 2.x + ai-delivery / Play services | **Écartée** | ToS Play Core (C2) |
| ML Kit / MediaPipe Tasks | **Écartée** | C1 |
| Syncfusion / MuPDF AGPL | **Écartée** | C1 |
| PaddleOCR stack complète | **Écartée** (non qualifiée définitivement) | SBOM intégration non établie (C2) |
| Stack NLP/ML documentaire tierce pour V5 | **Écartée** (actif) | Non justifiée au stade actuel |

Les artefacts et rapports expérimentaux vision/OCR restent des **acquis de connaissance**, non des dépendances produit V5.

---

## 8. Limites et réserves — obstacles vs maturation

### 8.1 Ne compromettent **pas** la sélection technologique

| Limite | Traitement |
|---|---|
| Corpus synthétique | Maturation / validation usage |
| Qualité fine devises / frais / dates | Amélioration moteur (conception + itérations) |
| Effort réel de correction in situ | Observation utilisateur |
| Empreinte marginale Inventory non mesurée | Préalable d’intégration, pas de choix de stack |
| Packaging R8/JPX | Préalable d’intégration |
| Algorithmes C1 non optimaux | Non figés par la sélection |

### 8.2 Obstacles **informationnels** à traiter avant livraison fonctionnelle (pas avant sélection)

| Sujet | Pourquoi |
|---|---|
| Document multi-biens / non-duplication | Intégrité métier Blueprint §8.2 |
| Distinction extrait / confirmé / inventé | Fiabilité |
| Politique conservation justificatifs | Durabilité informationnelle |

**Pas de nouveau cycle général d’expérimentation technologique** requis pour figer PdfBox + orientation moteur propre.

Une **évaluation ciblée sur documents réels** reste recommandée en conception / validation, sans réouvrir C2.

---

## 9. Conditions préalables à l’intégration produit

1. Validation propriétaire de la présente sélection.  
2. Conception informationnelle (modèle documentaire, associations, confirmation).  
3. Mesure d’empreinte dans le binaire Inventory.  
4. Conformité licences/NOTICE dans le build produit.  
5. Parcours UX de proposition/correction sur documents représentatifs **réels**.  
6. Non-régression du socle V4 / sauvegarde.  
7. Autorisation explicite d’intégration (mandat dédié) — **hors V5-02**.

---

## 10. Arbitrages nécessitant une validation du propriétaire

| ID | Question | Proposition du rapport |
|---|---|---|
| A1 | Valider PdfBox 2.0.27.0 comme extracteur PDF texte V5 ? | **Oui — retenue** |
| A2 | Valider l’orientation « moteur d’interprétation propre Inventory » sans figer C1 ? | **Oui — retenue (orientation)** |
| A3 | Confirmer le report vision + OCR hors V5 actif ? | **Oui — conforme décision déjà exprimée** |
| A4 | Autoriser l’ouverture de V5-03 (conception informationnelle) sur cette base ? | **Oui, sous réserve A1–A3** |
| A5 | Niveau d’ambition initial lignes/taxes vs en-tête seul ? | **Ouvert** — conception V5-03+ ; non tranché ici |
| A6 | Réintroduire OCR/vision dans une version ultérieure ? | **Ouvert** — hors engagement V5 |

---

## 11. Modifications documentaires réalisées

| Document | Action |
|---|---|
| `docs/rapport-v5/v5-02-selection-technologique.md` | **Créé** (présent rapport) |
| `docs/Inventory-V5-Blueprint.md` | **Mise à jour ciblée** : recentrage documentaire actif ; vision/OCR en **report** ; sélection PdfBox + orientation moteur propre ; statuts §11/§12 ajustés |
| Documents directeurs | **Non modifiés** (interdit par mandat) |
| Code Inventory / dépendances produit | **Non modifiés** |
| Lab expérimental | **Non modifié** dans ce mandat |

---

## 12. Conséquences pour la préparation de V5-03

V5-03 (si autorisé) devra :

1. Concevoir le **modèle informationnel** documentaire (extrait / proposé / confirmé / associations / multi-biens).  
2. Définir le **contrat de confirmation** et l’exposition Analyse **sans** figer l’UI définitive prématurément.  
3. Spécifier les interfaces entre extracteur PdfBox et moteur d’interprétation Inventory.  
4. Planifier la validation sur **documents réels** et les critères d’acceptation d’usage.  
5. **Ne pas** réintroduire vision/OCR sans nouvelle décision.  
6. **Ne pas** traiter la sélection techno comme déjà intégrée au produit.

V5-03 **n’est pas engagé** par la seule production de V5-02.

---

## 13. Tableau récapitulatif des statuts

| Élément | Statut |
|---|---|
| PdfBox-Android 2.0.27.0 | **Retenue** |
| BouncyCastle 1.72 (transitif PdfBox) | **Retenue** |
| Moteur d’interprétation Inventory | **Retenue (orientation)** |
| Implémentation expérimentale C1 | **Non retenue comme implémentation finale** (acquis) |
| PdfRenderer | **Reportée** (option OCR futur) |
| LiteRT + EfficientNet | **Reportée** |
| Tesseract + tessdata | **Reportée** |
| Vision/OCR « solutions propres » | **À arbitrer** (ultérieur) |
| LiteRT 2.x / ML Kit / MediaPipe / Syncfusion / MuPDF AGPL / Paddle non SBOM | **Écartée** |
| Ambition lignes/montants/taxes/relations | **Orientation conservée** — périmètre fonctionnel à concevoir |
| Niveau d’ambition MVP documentaire | **À arbitrer** (A5) |

---

## 14. Fin de mandat

Livrable : le présent rapport + consolidation Blueprint ciblée.

**Sélection soumise à validation du propriétaire.**  
**V5-03 non engagé** sans autorisation explicite.
