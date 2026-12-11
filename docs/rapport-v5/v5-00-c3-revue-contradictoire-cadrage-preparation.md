# V5-00-C3 — Revue contradictoire du cadrage et de la préparation

**Date :** 7 décembre 2026  
**Nature :** revue critique documentaire — **aucune modification applicative, aucune expérimentation, aucun arbitrage à la place du propriétaire**  
**Références antérieures :** Blueprint V5 · V5-00 · V5-00-C1 · V5-00-C2  
**Verdict :** **PRÊT POUR LES EXPÉRIMENTATIONS SOUS RÉSERVES IDENTIFIÉES**

---

## 1. Résumé exécutif

La préparation V5 est **suffisamment cadrée pour ouvrir des expérimentations technologiques ciblées**, à condition de ne pas confondre ce stade avec une autorisation de développement, une sélection produit des chaînes C2, ni une validation des recommandations d’agents.

Le Blueprint V5 porte une vision fonctionnelle **explicitement stratifiée** (validé / orientation / à concevoir / à arbitrer / hors périmètre). Les rapports V5-00 à C2 ont utilement cartographié le socle, les licences et des pins techniques. En revanche, plusieurs formulations agent (« direction recommandée », « définitivement qualifiée », ordre documentaire → Analyse → vision, MVP assisté) risquent d’être lues comme des exigences alors qu’elles **n’ont pas le statut de décisions propriétaire** dans le dépôt.

Les angles morts les plus susceptibles d’influencer la suite ne sont pas l’absence de bibliothèques, mais : (1) l’**utilité réelle** vs le simple fonctionnement ML ; (2) la **croissance cumulative** photos/documents/sauvegardes ; (3) le **conflit structurel** document partagé multi-biens ; (4) la **concurrence avec la consolidation V4** encore en expérimentation utilisateur ; (5) l’absence d’un référentiel dédié « pérennité technologique / durabilité informationnelle » dans le dépôt.

Aucun blocage démontré n’impose un nouvel audit général. Les expérimentations doivent être **réorientées** pour mesurer pertinence, effort, empreinte et autonomie locale — pas seulement l’exécution d’un modèle.

---

## 2. Références réellement examinées

| Référence | Statut dans cette revue |
|---|---|
| `docs/Inventory-V5-Blueprint.md` | Examiné (autorité des statuts §11, critères §12–13) |
| `docs/rapport-v5/v5-00-audit-faisabilite-cadrage-technique.md` | Examiné |
| `docs/rapport-v5/v5-00-c1-qualification-juridique-commerciale-technologies.md` | Examiné |
| `docs/rapport-v5/v5-00-c2-qualification-definitive-chaines-technologiques.md` | Examiné |
| `docs/inventory-documents-directeurs/Inventory-Philosophy.md` | Examiné |
| `docs/inventory-documents-directeurs/Inventory-UX-Principles.md` | Parcouru (référentiel UX) |
| `.cursor/rules/inventory-engineering.mdc` | Appliqué (enrichissement, réutilisation, non-extrapolation) |
| `docs/invetory-v4.md` (en-tête, frontière, pointeur V5) | Examiné — V4 encore référencé ; V5 « non implémentée » |
| `docs/testing.md` | Connu via préparation antérieure (contrats non-régression) |
| `docs/rapport-v3/v3-arch-01-audit-perennite-coherence-fonctionnelle.md` | Examiné — **pérennité architecturale V3**, pas le document « pérennité technologique / durabilité informationnelle » recherché |
| Document dédié **pérennité technologique et durabilité informationnelle** | **Absent du dépôt et des Agent Stores consultés** — signalé §6 |

Aucune validation propriétaire distincte du Blueprint (compte rendu d’approbation daté, mandat signé hors Blueprint) n’a été trouvée dans le dépôt pour les recommandations V5-00/C1/C2. Le Blueprint lui-même porte la mention « vision fonctionnelle validée » ; cette revue **traite cette mention comme décision documentaire du propriétaire** pour les lignes marquées « Validé », sans étendre cette validation aux rapports agents.

---

## 3. Analyse du statut des décisions et des orientations

### 3.1 Décisions / orientations Blueprint (autorité produit)

**Explicitement validées (Blueprint §11) — exemples structurants :** une seule application ; espaces facultatifs ; extraction/correction/confirmation dans le principe ; association au bien ; projection Analyse à l’emplacement d’origine ; réutilisation du socle arborescent ; préservation fiches/arborescences ; intégration au bouton d’ajout ; nom générique ; conservation de la photo associée.

**Orientations validées, modalités ouvertes :** documents multiples / formats ; consultation, agrégation, filtrage, extraction ; création assistée par photo ; reconnaissance locale hors ligne (faisabilité à démontrer).

**À concevoir / à étudier / à arbitrer :** mesures et contrôles Analyse ; bibliothèques OCR ; modèle transactionnel multi-associations ; éligibilité Stock ; modèles de reconnaissance.

**Exclusions explicites :** comptabilité complète ; édition entreprise ; identification marque/modèle ; banque d’images / serveur non exigés ; Excel et banque non retenus comme exigences V5.

### 3.2 Faits établis (preuves code / licences — pas des décisions produit)

- Documents multi-fichiers existent (« Reçus ») ; partage multi-biens **non** supporté sans nouveau modèle.
- Photo principale 320 px WebP ; insuffisante comme seule source ML.
- Pas d’OCR/vision dans `pubspec` actuel.
- Projection Actions existe comme pattern, pas comme contrôleur mutualisé prêt à Analyse.
- Chaînes C2 (LiteRT 1.4.2, Tesseract4Android 4.9.0, PdfBox 2.0.27.0) : **qualification documentaire commerciale** avec pins et exclusions (LiteRT 2.x, ML Kit, MediaPipe Tasks, Syncfusion, MuPDF AGPL).

### 3.3 Recommandations d’agents (non décisions)

| Proposition récurrente | Origine | Statut réel |
|---|---|---|
| Ordre documentaire → Analyse → vision | V5-00 §8–10 | Recommandation |
| MVP interprétation « option 2 » (OCR + heuristiques) | V5-00 A1 | Recommandation |
| 5ᵉ onglet Analyse | V5-00 A5 | Recommandation UX |
| Pins LiteRT 1.4.2 / Tesseract4Android / PdfBox | C2 | Qualification juridique + suggestion d’usage expérimental — **pas** sélection produit propriétaire |
| « Passage aux expérimentations autorisé » (C2) | C2 | Autorisation **documentaire** dans le cadre du mandat C2 ; **ne remplace pas** un mandat d’expérimentation ouvert par le propriétaire |
| Noms de tables `documents` / `acquisition_lines` | V5-00 §9.2 | Hypothèse de conception |

### 3.4 Hypothèses restant à démontrer

- Gain d’effort réel de la création assistée (Blueprint §12, E7).
- Pertinence des libellés génériques FR (E1/E2).
- Qualité OCR + heuristiques sur documents représentatifs (E3–E5).
- Empreinte APK/RAM/énergie acceptable (E6).
- Besoin pilote artiste = signal utile, **non** validation commerciale (Blueprint §2, §10).

### 3.5 Arbitrages toujours ouverts (propriétaire)

A1 ambition interprétation ; A2 rétention justificatifs ; A3 Stock dans Analyse ; A5 navigation Analyse ; A6 priorisation des axes.  
A4 (ML Kit/privacy) est **largement obsolète** comme arbitrage de sélection : C1/C2 ont déjà exclu ML Kit et MediaPipe Tasks des chaînes expérimentales retenues. Il ne reste qu’une éventuelle question de doctrine privacy générale, non un choix de stack concurrente dans le périmètre C2.

---

## 4. Dérives d’interprétation et d’auto-validation

| Dérive observée | Pourquoi c’est une dérive | Correction de lecture |
|---|---|---|
| « Définitivement qualifiée » lu comme « techno choisie pour V5 » | C2 qualifie des **droits d’exploitation documentaires** et autorise des **expérimentations**, pas l’intégration produit | Dire : *chaîne autorisée à être éprouvée* |
| Cohérence V5-00 → C1 → C2 = validation | Même filière d’agents ; pas de preuve indépendante propriétaire | Exiger des preuves d’expérience et des arbitrages listés |
| Recommandation « Apache-first / LiteRT 1.4.2 » devenue exigence implicite | Compatible avec autonomie locale Blueprint, mais **pin version** = choix agent | Le propriétaire peut imposer C2 comme contrainte d’expérimentation par mandat ; ce n’est pas encore dans le Blueprint |
| E1/E3 de V5-00 encore cités ML Kit / MediaPipe | Contredit C1/C2 sans mise à jour formelle du plan d’expériences | Ajuster V5-01 (voir §9) |
| « Cinq espaces » Blueprint → 5ᵉ onglet obligatoire | Blueprint valide Analyse comme espace complémentaire ; **modalité de navigation à concevoir** | Ne pas figer l’onglet avant conception |
| Fondations modèle de données « établissables maintenant » | Utile, mais **conception détaillée** ≠ mandat expérimental tech | Hors V5-01 tech sauf si mandat distinct |
| V4 « prêt » pour V5 applicatif | `invetory-v4.md` pointe expérimentation C8 ; réception V4 non traitée comme close dans cette revue | Ne pas engager développement V5 tant que le propriétaire ne le tranche |

**Principe rétabli :** la répétition agent ≠ approbation. Seules les lignes Blueprint « Validé » / exclusions, et les mandats propriétaire explicites, font foi.

---

## 5. Contradictions et angles morts significatifs

### 5.1 Critiques (peuvent fausser ou invalider la prochaine étape si ignorés)

| ID | Constat | Origine / preuves | Conséquences | Résolution proportionnée |
|---|---|---|---|---|
| K1 | Risque de mesurer « ça marche » au lieu de « ça aide Inventory » | Blueprint §12–13 ; Philosophie (utilité > effort) ; E1–E7 V5-00 trop centrés capacité | Adoption d’une techno inutilisable ou irritante | Critères V5-01 : pertinence top-k, effort corrigé, abandon go/no-go explicite |
| K2 | Plan d’expériences V5-00 partiellement **obsolète** vs C2 | E1/E3 mentionnent ML Kit/MediaPipe exclus | Expérimentations hors chaînes qualifiées ou ambiguïté de mandat | Réécrire le périmètre V5-01 sur pins C2 uniquement |
| K3 | Conflit structurel facture multi-biens **non expérimentable** par OCR seul | V5-00 fait schéma ; Blueprint §8.2 | Expérimentations OCR sans modèle d’intégrité → fausse confiance pour Analyse | Pendant E5 : simuler associations manuellement ; **ne pas** conclure sur le stockage ; conception modèle = étape ultérieure |

### 5.2 Importants (doivent orienter expérimentations ou conception)

| ID | Constat | Importance | Traitement |
|---|---|---|---|
| I1 | Accumulation documentaire / photos haute résolution vs sobriété et sauvegarde | Important | Mesurer tailles fichiers, impact backup hypothétique, dualité miniature 320 px vs source ML temporaire |
| I2 | Empreinte APK (modèle ~5 Mo + tessdata eng+fra ~19 Mo + AAR) non mesurée | Important | E6 obligatoire avant toute intégration produit |
| I3 | LiteRT **1.4.2** = ligne Interpreter « Latest » mais écartée de la ligne CompiledModel 2.x (ToS) | Important | Noter risque de pérennité / maintenance ; expérimenter quand même ; critères de remplacement ultérieur |
| I4 | Tesseract via **JitPack** : reproductibilité et surface d’approvisionnement | Important | Vérifier commit/tag 4.9.0 ; documenter possibilité de build depuis sources (C2 C-O2) |
| I5 | Concurrentialité V4-05-C8 (usage réel) et préparation V5 | Important | Séparer mandats ; ne pas dégrader l’app d’expérimentation V4 |
| I6 | Analyse sans données confirmées = espace vide / friction | Important | Ne pas prototyper UI Analyse dans V5-01 tech |
| I7 | Mapping FR ImageNet : risque de noms trop fins ou absurdes | Important | E2 + seuil de confiance + repli saisie manuelle (déjà Blueprint) |
| I8 | Interprétation heuristique peut coûter plus cher que la saisie | Important | E5 + E7-documentaire (temps correction) ; option MVP sans OCR reste ouverte (A1) |

### 5.3 Facultatifs

- Intent `ACTION_SEND` / multi-import : pistes Blueprint, non bloquantes pour E1–E7.
- Export CSV/Excel : orientation ouverte, hors expérimentation techno ML.
- Unification profonde des contrôleurs arbre : dette connue ; hors V5-01.
- CVE scanners automatiques des pins : utile avant commercialisation, pas avant banc d’essai isolé.

### 5.4 Cadrage fonctionnel vs philosophie

Les orientations Blueprint (facultativité, confirmation humaine, pas de comptabilité complète, enrichissement sans obligation) sont **alignées** avec la Philosophie. Le risque de dénaturation vient surtout d’une **montée en sophistication** (multi-lignes auto, ventilation taxes, 5ᵉ espace riche) poussée par les recommandations agents avant preuves d’utilité. La revue **ne propose pas** de nouvelles fonctionnalités ; elle recommande de **retenir le frein Blueprint** : sélection techno seulement après démonstration d’utilité.

---

## 6. Évaluation de la prise en compte de la pérennité

### 6.1 Document manquant

**Aucun document nommé dédié à la « pérennité technologique et à la durabilité informationnelle » n’a été trouvé** dans `docs/` ni dans les Agent Stores listés.  
`v3-arch-01` traite la pérennité **architecturale** V3 (arbre, tests), pas l’empreinte cumulative des médias ni la maintenance des runtimes ML.

Conséquence : les préoccupations du mandat §6 sont **partiellement** couvertes par Philosophie (sobriété), Blueprint (local), V5-00 (E6) et C2 (obligations licences / remplacement LiteRT 2.x exclu), mais **sans référentiel propriétaire unique**. Ne pas inventer ce référentiel ici.

### 6.2 Couverture actuelle vs angles morts

| Thème | Couvert ? | Écart |
|---|---|---|
| Sobriété ressources (APK, RAM, latence) | Partiel (E6 prévu) | Énergie / thermal quasi absents ; critères de budget non fixés par le propriétaire |
| Durabilité informationnelle (années de docs/photos) | Faible | Pas de scénario volume ; pas de politique rétention (A2 ouvert) ; dualité source ML / miniature |
| Fichiers temporaires | Partiel (stores tmp existants) | Pipeline ML temp à concevoir ; hors V5-01 sauf observation fuites |
| Backup de gros volumes | Identifié V5-00 | Non dans critères E1–E7 ; à traiter avant développement médias enrichis |
| Stockage insuffisant | Non traité | Important pour conception ultérieure |
| Vulnérabilités versions pinnées | Non | Avant commercialisation / intégration |
| Build depuis sources / correctifs | Évoqué C2 | À vérifier opérationnellement pour Tesseract4Android |
| Remplacement / neutralisation composant | Orienté C2 (exclure 2.x) | Prévoir feature flags conceptuels en conception, pas en V5-01 |
| Autonomie locale | Bien traitée (exclusions cloud/ToS) | À préserver dans V5-01 (offline strict) |

**Verdict pérennité :** prise en compte **insuffisante pour le développement**, **acceptable pour des expérimentations isolées** si E6 et critères offline/utilité sont renforcés, et si aucune écriture durable massive n’est introduite dans l’app de production V4.

---

## 7. Incertitudes et moment approprié de résolution

| Incertitude | Avant expé | Pendant expé | Avant développement | Pendant usage réel | Avant commercialisation |
|---|---|---|---|---|---|
| Pins C2 = seules stacks autorisées pour V5-01 | **Oui** (mandat) | — | — | — | — |
| Utilité vision (E7) / OCR (effort correction) | Critères | **Oui** | Décision go/no-go | — | — |
| Empreinte APK/RAM | Seuils indicatifs optionnels | **E6** | Budget produit | — | Affinage |
| Qualité libellés FR | Corpus | **E1/E2** | Mapping ou abandon | — | — |
| Modèle documentaire multi-biens | Non (ne pas figer) | Simulation logique seulement | **Oui** | — | — |
| A1–A3, A5–A6 | A1 léger utile | — | **Oui** | — | — |
| Rétention A2, disque plein, archivage | Non | Non | Conception | Observation | Politique |
| CVE / SBOM binaire final | Non | C-V* C2 | Oui avant merge | — | Oui |
| Cloud futur | Non exigé | Non | Non | Non | Réévaluation éventuelle |

---

## 8. Arbitrages nécessitant une validation humaine

Avant ou au moment d’ouvrir **V5-01**, le propriétaire devrait au minimum confirmer :

1. **Mandat d’expérimentation** distinct : banc isolé ou harness, **sans** modifier l’APK V4 d’usage C8 / sans merge produit.
2. **Périmètre stacks** : adoption des pins C2 comme **seules** chaînes autorisées pour V5-01 (ce n’est pas encore une décision Blueprint).
3. **Critère de succès** : utilité et effort (Blueprint §12) priment sur la précision brute.
4. **A1 (niveau d’ambition)** au moins en mode « ce que E5 doit éclairer » (MVP sobre vs assisté) — sans figer l’option 3.
5. **Priorité A6** si le temps d’expérimentation est limité (documentaire d’abord vs vision d’abord).

Non requis avant V5-01 : A2, A3, A5 (conception), choix définitif de dépendance produit, schéma Drift, 5ᵉ onglet.

---

## 9. Ajustements recommandés pour V5-01

### 9.1 Objectif de V5-01 (reformulé)

Déterminer si les chaînes **juridiquement qualifiées (C2)** sont **pertinentes pour Inventory** (utilité, effort, empreinte, offline), non seulement si elles s’exécutent.

### 9.2 Périmètre technique autorisé (si le propriétaire adopte C2)

- Vision : LiteRT **1.4.2** + EfficientNet-Lite0 int8 (pin C2).
- OCR : Tesseract4Android **4.9.0** + tessdata_best **4.1.0** eng/fra.
- PDF : PdfBox-Android **2.0.27.0** ; PdfRenderer pour scans.
- Interprétation : heuristiques locales uniquement.
- **Interdit en V5-01 :** ML Kit, MediaPipe Tasks, LiteRT 2.x+ai-delivery, Paddle non SBOM, Syncfusion, MuPDF, cloud.

### 9.3 Critères d’évaluation à ajouter / renforcer

| Critère | Mesure suggestive |
|---|---|
| Pertinence vision | Top-1/Top-3 acceptables après mapping FR ; taux de correction manuelle |
| Gain d’effort | Temps création manuelle vs assistée (corrections comprises) |
| OCR utile | Champs réellement proposables ; temps de correction vs saisie à blanc |
| Offline | Mode avion pendant inférence |
| Empreinte | Δ APK, pic RSS, latence p50/p95 sur Motorola représentatif |
| Intégrité | Aucune écriture silencieuse dans l’inventaire personnel V4 |
| Sortie | Go / no-go / différer par capacité (vision, OCR, PDF texte) |

### 9.4 Hors V5-01

UI Analyse, migration schéma, partage document multi-biens en base, export comptable, renommage « Reçus », 5ᵉ onglet, installation des deps dans le module app de production.

### 9.5 Suffisance

Avec ces ajustements, les expérimentations sont **suffisantes pour éclairer la sélection technologique** des moteurs vision/OCR/PDF. Elles sont **insuffisantes** pour figer le modèle de données, Analyse, ou le périmètre fonctionnel V5.0 — conformément au Blueprint.

---

## 10. Verdict motivé

### **PRÊT POUR LES EXPÉRIMENTATIONS SOUS RÉSERVES IDENTIFIÉES**

**Motifs du « prêt » :**

- Vision Blueprint claire et stratifiée ; exclusions nettes.
- Socle réel compris ; contradictions structurelles identifiées (pas ignorées).
- Chaînes locales commercialement documentées (C2) disponibles pour un banc d’essai.
- Pas de blocage juridique ou technique démontré qui rende toute expérimentation impossible.

**Réserves obligatoires :**

1. Ouvrir un **mandat V5-01** propriétaire qui impose pins C2, offline, critères d’utilité, et isolation vis-à-vis de l’app V4 d’expérimentation.
2. **Ne pas** traiter C2 comme choix produit ni V5-00 comme spécification.
3. Mettre à jour le plan d’expériences (retirer ML Kit/MediaPipe ; ajouter effort, empreinte, go/no-go).
4. Reporter modèle documentaire / Analyse / arbitrages A2–A5 à après les preuves ou à un mandat de conception.
5. Conserver à l’esprit l’absence du référentiel dédié pérennité/durabilité informationnelle — combler par des critères E6/I1 sans inventer une architecture d’archivage.

**Ce verdict n’autorise pas** le développement applicatif de V5, la modification du Blueprint, ni l’installation de dépendances dans Inventory.

---

**Fin du mandat V5-00-C3.** Aucun commit · aucun push · aucun code modifié · phase suivante non engagée.
