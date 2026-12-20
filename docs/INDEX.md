# Inventory — Point d’entrée et gouvernance documentaire

**Date :** 17 décembre 2026 · établi par **V4-REF-07** · règles d’ingénierie et cycle 4.1 : **V4-REF-08** · identification des travaux 4.1, cycle et version (§6.6) : **V4-REF-21** (18 décembre 2026) · dossier `rapport-v4.1/` et identifiants `V4.1-REF-nn` : **V4.1-REF-22** (18 décembre 2026) · clôture officielle de V4 et référence technique V5 (§6.7) : 19 décembre 2026  
**Rôle :** point d’entrée unique du patrimoine documentaire d’Inventory. Permet d’identifier, sans reconstruire l’historique, les documents à consulter, leur autorité, leur statut et le cycle de vie des connaissances.

---

## 1. Quel document consulter ?

| Nature de l’intervention | Consulter en premier | Compléments selon le sujet |
|---|---|---|
| Comprendre le fonctionnement attendu (exigences, gestes, espaces, rappels, harmonies) | [`Inventory-Referentiel-Fonctionnel-Permanent.md`](inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md) | [`v4-contrats-actions-rappels.md`](v4-contrats-actions-rappels.md) pour le détail technique/métier des rappels |
| Vérifier la finalité, les principes UX ou la sobriété de conception | [`docs/inventory-documents-directeurs/`](inventory-documents-directeurs/) (Philosophie, UX, Fondements, Pérennité) | — |
| Intervenir en ingénierie, tests ou qualification Android | [`.cursor/rules/inventory-project.mdc`](../.cursor/rules/inventory-project.mdc) (règles Inventory) · [`.cursor/rules/inventory-engineering.mdc`](../.cursor/rules/inventory-engineering.mdc) (référentiel universel) | [`testing.md`](testing.md) · [`dev-adb.md`](dev-adb.md) |
| Connaître l’état du cycle et le point de départ de V5 | §6.7 ci-dessous (V4 et 4.1 clos, référence `v5-base`) ; §6.8 (registre des mandats V5) | [`rapport-v5/v5-suivi-consolidation.md`](rapport-v5/v5-suivi-consolidation.md) (réserves transférées) · Annexe A du référentiel permanent |
| Comprendre une décision ancienne, une preuve ou une disposition remplacée | [`INDEX-ARCHIVES.md`](INDEX-ARCHIVES.md) | Section 21 (`RET`/`REP`/`OUV`) du référentiel permanent |
| Évaluer une orientation future (V5, guidage, distribution, pilote) | [`Inventory-V5-Blueprint.md`](Inventory-V5-Blueprint.md) · directeurs prospectifs | **Jamais** interpréter comme mandat actif sans décision explicite |

---

## 2. Responsabilités et autorité documentaire

| Catégorie | Responsabilité | Autorité | Conditions de consultation | Limites |
|---|---|---|---|---|
| **Principes directeurs** | Finalité, philosophie, fondements scientifiques, orientations UX, pérennité, vision distribuée | Cadre durable de conception | Avant tout arbitrage de conception | N’autorisent pas implicitement une fonctionnalité ni une implémentation |
| **Références normatives courantes** | Fonctionnement attendu, règles métier, interactions, paramètres validés, contrats spécialisés | **Autorité normative courante** (point d’entrée = référentiel permanent) | Systématique avant développement ou qualification | Ne prouvent pas la conformité du code ; les évolutions marquées « à réaliser » ne sont pas présumées implémentées |
| **Ingénierie** | Référentiel universel, règles propres à Inventory, procédures spécialisées (tests, Android/ADB) | Règles opérationnelles d’intervention | Avant modification, test ou installation | Ne définissent pas les exigences produit |
| **Développement courant** | Mandat actif, arbitrages ouverts (`OUV-*`, `Q5`, `Q6`, `X2` ; `X3` levé en code par V4-REF-13-C1), périmètres en cours | Autorise l’intervention ciblée du mandat | Pendant le mandat | Ne remplace pas silencieusement les acquis hors périmètre |
| **Archives historiques** | Rapports V1–V5, anciens blueprints, recherches, preuves, captures | **Traçabilité uniquement** (aucune autorité normative autonome face au référentiel courant) | Reconstruction d’une justification, d’une preuve ou d’une contradiction | Ne jamais réécrire pour les aligner sur le présent |

**Code applicatif :** représente l’implémentation effective, jamais une norme automatique. Une divergence code/norme ne se résout pas en abaissant silencieusement la norme.

---

## 3. Grille de statuts documentaires

| Statut | Définition |
|---|---|
| **Permanent** | Document directeur durable (finalité, principes, hypothèses) |
| **Actif et applicable** | Référence normative ou procédure d’ingénierie actuellement en vigueur |
| **Partiellement obsolète** | Contient encore des connaissances ou clauses utiles, mais certaines dispositions sont remplacées (successeur nommé) |
| **Historique pertinent** | Rapport, preuve ou référence de cycle clos conservé pour traçabilité |
| **Entièrement remplacé** | Aucune disposition normative active ; conservé uniquement comme mémoire |
| **Transitoire** | Artefact de travail ou note temporaire dont le retrait est conditionné |
| **Expérimental ou prospectif** | Vision, laboratoire ou recherche non mandaté pour la livraison courante |
| **À examiner ou à arbitrer** | Comporte une contradiction ou une question ouverte non tranchée |

La vétusté s’évalue par l’applicabilité des dispositions, non par l’ancienneté.

---

## 4. Cartographie du patrimoine de premier niveau

### 4.1 Principes directeurs (`docs/inventory-documents-directeurs/`)

| Document | Statut | Responsabilité / portée |
|---|---|---|
| [`Inventory-Philosophy.md`](inventory-documents-directeurs/Inventory-Philosophy.md) | **Permanent** | Raison d’être, 5 principes, critère d’utilité |
| [`Inventory-UX-Principles.md`](inventory-documents-directeurs/Inventory-UX-Principles.md) | **Permanent** | Manipulation directe, socle arborescent commun, parcours complémentaires (§2 ter), stabilité géométrique |
| [`Inventory-Scientific-Foundations.md`](inventory-documents-directeurs/Inventory-Scientific-Foundations.md) | **Permanent** | Hypothèses scientifiques (affordances, délestage, mémoire prospective, cognition distribuée) — non normatif |
| [`Inventory-Technical-Sustainability.md`](inventory-documents-directeurs/Inventory-Technical-Sustainability.md) | **Permanent** (prospectif) | Sobriété, durabilité informationnelle, indépendance technologique — n’autorise pas d’implémentation |
| [`Inventory-Distributed-Environment.md`](inventory-documents-directeurs/Inventory-Distributed-Environment.md) | **Expérimental ou prospectif** | Vision d’environnement personnel distribué et mutualisation — non mandaté |
| [`Inventory-Onboarding.md`](inventory-documents-directeurs/Inventory-Onboarding.md) | **Expérimental ou prospectif** | Orientation de guidage progressif (`REP-03`) — non mandaté |

### 4.2 Références normatives courantes

| Document | Statut | Responsabilité / relation |
|---|---|---|
| [`Inventory-Referentiel-Fonctionnel-Permanent.md`](inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md) | **Actif et applicable** | **Point d’entrée normatif** (IDN, DON, ARB, TAC, BIE, STO, ACH, ACT, REL, FIC, OBJ, RAP, REC, ICO, LIN, CHR, NAV, SAU, PAR, DEM, INV, RET/REP/OUV) |
| [`v4-contrats-actions-rappels.md`](v4-contrats-actions-rappels.md) | **Actif et applicable** | Contrat spécialisé Actions & rappels (grille, acquittement, sauvegarde) ; aligné V4-REF-07 sur V4-13, V4-RAP-01 et V4-REF-06-C2 |

### 4.3 Ingénierie

| Document | Statut | Responsabilité |
|---|---|---|
| [`.cursor/rules/inventory-engineering.mdc`](../.cursor/rules/inventory-engineering.mdc) | **Permanent** | Niveau 1 — référentiel universel de jugement et d’ingénierie, indépendant du produit (toujours appliqué) |
| [`.cursor/rules/inventory-project.mdc`](../.cursor/rules/inventory-project.mdc) | **Actif et applicable** | Niveau 2 — règles propres à Inventory : références, préservation cumulative, socle arborescent, réutilisation, données, discipline Android, niveaux de preuve, rapports, actualisation, cycle courant (toujours appliqué ; V4-REF-08) |
| [`testing.md`](testing.md) | **Actif et applicable** | Niveau 3 — procédure : organisation et règles du filet de tests automatisés |
| [`dev-adb.md`](dev-adb.md) | **Actif et applicable** | Niveau 3 — procédure : connexion ADB, installation, convention `versionCode`, garde-fou package et qualification Android |

Les procédures de niveau 3 détaillent l’exécution ; leurs interdits essentiels sont rappelés au niveau 2 pour rester applicables sans consultation préalable. Les correspondances avec les anciens numéros de sections cités par l’historique figurent au §7.

**Autorité commune et interopérabilité (V4-REF-10-C1).** Les niveaux 1 à 3 forment le seul référentiel d’ingénierie, quel que soit l’assistant utilisé. [`.github/copilot-instructions.md`](../.github/copilot-instructions.md) est un **point d’entrée** pour GitHub Copilot. Il ne porte aucune règle propre et renvoie vers ces références et vers le présent index. Ses versions antérieures (règles V1/V2 autonomes, dans l’historique Git) sont **historiques** et ne doivent pas être réintroduites.

**Outils de qualification historiques conservés (V4-REF-10-C1).** Ils relèvent d’une dérogation ciblée à l’exclusion `tool/_qualify_*`, `_assemble_*` et `_gen_*` de V4-REF-04. Ils sont conservés **pour la traçabilité et la reproductibilité**, sans modification, et leur fonctionnement actuel n’est pas qualifié. Les autres aides ponctuelles, `lab/` et `proto/` restent exclus.

| Outil | Contribution et preuves | Effets à l’exécution | Conditions |
|---|---|---|---|
| `tool/_gen_ux03_c3_palettes.py` | V4-UX-03-C3 : génère les fragments Dart des 21 harmonies (rapport UX-03-C3, réserve 5) | Écrit `tool/_gen_ux03_c3_out/` (absent, ignoré) | Aucun appareil. Sans effet sur le produit tant que l’assemblage n’est pas lancé |
| `tool/_assemble_ux03_c3.py` | V4-UX-03-C3 : assemble `chromatic_harmony.dart` et `harmony_chrome.dart` (commit `54f494d`) | **Réécrit du code applicatif** (`lib/app/appearance/`) depuis `_gen_ux03_c3_out/` | **Ne pas exécuter** hors mandat autorisant une modification du code. Les fragments d’entrée ne sont pas conservés : relancer d’abord le générateur |
| `tool/_qualify_ux03_c3.py` | V4-UX-03-C3 : captures et mesures chromatiques sur le Motorola (annexe `_v4-ux-03-c3/`) | Gestes et captures sur l’appareil, via `adb_inventory.py` (focus contrôlé) ; **écrit dans l’annexe historique** ; change l’harmonie active (préférence utilisateur) | Mandat autorisant une intervention Android. Identifiant d’appareil codé en dur ; Pillow requis ; sorties non isolées |
| `tool/_qualify_ux03_c4.py` | V4-UX-03-C4 : continuité chromatique au démarrage à froid (annexe `_v4-ux-03-c4/`) | `am force-stop` d’Inventory, démarrages, captures ; **envoie `KEYCODE_HOME`** (l. 256) ; écrit dans l’annexe historique ; change l’harmonie active | **Exécution proscrite en l’état** (`KEYCODE_HOME` interdit, `inventory-project.mdc` §6). Toute réutilisation exige une adaptation dans un mandat dédié |
| `tool/_qualify_ux04.py` | V4-UX-04 : captures comparatives des quatre espaces (annexe `_v4-ux-04/`) | Gestes via `adb_inventory.py` (focus contrôlé), mais **captures par `adb` sans `-s`** ; écrit dans l’annexe historique | Mandat autorisant une intervention Android, avec un seul appareil connecté ; sorties non isolées |

### 4.4 Développement courant et perspectives

| Document | Statut | Responsabilité / successeur |
|---|---|---|
| [`invetory-v4.md`](invetory-v4.md) | **Partiellement obsolète** | Blueprint de cycle V4. Successeur normatif : référentiel permanent (bandeau posé en V4-REF-07) |
| [`rapport-v4.1/`](rapport-v4.1/) | **Historique pertinent** (cycle 4.1 clos le 19/12/2026, §6.7) | Rapports des mandats Inventory 4.1 : V4-REF-08 à V4-REF-21-C1 (identifiants et noms conservés) puis `V4.1-REF-nn` ; registre et équivalences au §6.6 |
| [`Inventory-V5-Blueprint.md`](Inventory-V5-Blueprint.md) | **Expérimental ou prospectif** | Vision V5 (acquisition documentaire numérique, Analyse) ; principes computationnels et informationnels au §12 bis (V5-REF-04 ; mesure stricte V5-REF-04-C1) ; Analyse, espace à arborescence propre, et réception documentaire externe validées (V5-REF-05-C1) ; identité et position communes des biens, conception fonctionnelle close sans arbitrage résiduel (V5-REF-06-C1) ; conception technique établie sous réserves (V5-REF-07), référence de préparation de l’implémentation ; RT1 levée et E0 satisfaite par la clôture de V4 (§6.7). Implémentation par étapes E1 à E8, chacune sur mandat |
| [`projet-pilote/Inventory-Pilot-Collective-Kitchen.md`](projet-pilote/Inventory-Pilot-Collective-Kitchen.md) | **Expérimental ou prospectif** | Cas d’usage prospectif en cuisine collective. Aucune exigence logicielle |

### 4.5 Archives historiques (racine `docs/` et sous-dossiers)

Voir [`INDEX-ARCHIVES.md`](INDEX-ARCHIVES.md) pour les notices détaillées, les dispositions remplacées et les successeurs :

- [`Inventory-v3.md`](Inventory-v3.md) (**Partiellement obsolète** — clôture V3 ; successeur : référentiel permanent)
- [`Inventory-v2.md`](Inventory-v2.md) (**Historique pertinent** — clôture V2)
- [`Inventory-resume-avancement-v1-v4.md`](Inventory-resume-avancement-v1-v4.md) (**Historique pertinent** — instantané technique à `2.0.0+6131`)
- [`blueprint.md`](blueprint.md), [`road-sheet-v1.md`](road-sheet-v1.md), [`essential-doc.md`](essential-doc.md), `raodmap-v1/` (**Entièrement remplacés** — origine V1)
- `Maquette d’interface de Inventory.png` (**Historique pertinent** — artefact visuel initial)
- `rapport-v1/` (38 rapports), `rapport-v2/` (45), `rapport-v3/` (44), `rapport-v4/` (128 rapports du cycle V4 ; les 26 rapports et l’annexe `_v4-ref-09/` du cycle 4.1 qui y étaient rangés ont été regroupés dans `rapport-v4.1/` le 18/12/2026, voir §6.6), `rapport-v5/` (28 recherches/expérimentations V5-00 à V5-02 et V5-01-C1 à C21 dont C12-R, 12 rapports de référence V5-REF-01 audit rétrospectif, V5-REF-02 conservation, V5-REF-02-C1 sécurisation et sauvegarde chiffrée vérifiée, V5-REF-03 qualification matérielle Windows, V5-REF-04 vision computationnelle et informationnelle, V5-REF-04-C1 requalification métrique stricte, V5-REF-05 conception initiale du cinquième espace, V5-REF-05-C1 consolidation d'Analyse, V5-REF-05-C2 arbitrages finaux d'Analyse, V5-REF-06 versionnement et publication, V5-REF-06-C1 harmonisation structurelle et clôture fonctionnelle d'Analyse et V5-REF-07 conception technique d'Analyse, le registre [`v5-suivi-consolidation.md`](rapport-v5/v5-suivi-consolidation.md) des réserves transférées de V4, 1 rapport V4 rangé là `verification-consolidation-composantes-v4.md` ; point d’entrée du patrimoine expérimental : [`rapport-v5/README.md`](rapport-v5/README.md), statut recherche sans autorité normative) + leurs dossiers d’annexes `_*/`.

---

## 5. Cycle de vie documentaire

### 5.1 Création et actualisation

1. **Avant intervention :** consulter le référentiel permanent (et le contrat spécialisé si concerné) pour identifier les `ID` touchés et leurs interdépendances.
2. **Décision approuvée :** actualiser uniquement les `ID` du périmètre décidé dans le référentiel permanent. Ne pas créer une nouvelle référence concurrente.
3. **Évolution non encore implémentée :** marquer explicitement « évolution approuvée restant à réaliser » et consigner l’écart en Annexe A sans abaisser la norme.
4. **Disposition remplacée :** enregistrer l’ancienne règle en section 21 (`RET-*`), nommer son successeur et laisser intact le rapport historique d’origine.
5. **Rapport de mandat :** produire un rapport autonome dans `docs/rapport-v<N>/` en respectant le tableau « Exigences documentaires pour les futurs rapports » du référentiel permanent (besoin, état antérieur, décisions, justifications, comportements, acquis préservés/modifiés, interdépendances, divergences, état d’implémentation, niveau de preuve, `ID` actualisés, arbitrages ouverts).
6. **Changement de statut / archivage :** lors de la clôture d’un cycle ou du remplacement d’un document racine, mettre à jour son bandeau de statut, `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md`. Ne jamais supprimer définitivement un document historique ni le réécrire rétroactivement.

### 5.2 Obligations préparées pour V4-REF-08 (règles d’ingénierie)

**Statut : intégrées par V4-REF-08** dans [`.cursor/rules/inventory-project.mdc`](../.cursor/rules/inventory-project.mdc) (§1, §7, §8, §9). Liste conservée pour traçabilité :

- Consulter `docs/INDEX.md` et le référentiel permanent avant toute intervention significative.
- Actualiser les `ID` impactés après toute décision approuvée, sans dupliquer la norme dans un second fichier.
- Exiger dans chaque rapport de mandat la liste des `ID` touchés, la distinction décision / implémentation / qualification et les dispositions remplacées.
- Interdire la réécriture rétroactive des rapports historiques et la promotion implicite d’une orientation prospective en exigence.

---

## 6. Cycle Inventory 4.1 (clos)

**Ouvert par :** V4-REF-08 (17 décembre 2026), ouverture documentaire uniquement. **État :** **clos** le 19 décembre 2026 par décision du propriétaire, avec le cycle V4 (§6.7) ; livraisons non réceptionnées, réserves transférées à V5.

### 6.1 Finalité

Faire mûrir le patrimoine existant d’Inventory : consolider, faire converger, rendre cohérent, restaurer, qualifier et pérenniser ce qui a été décidé, sans élargir le produit.

### 6.2 Périmètre

- **Consolidation et convergence :** aligner l’implémentation sur le référentiel permanent, en priorité les divergences de l’Annexe A.
- **Cohérence :** mutualisation effective du socle arborescent et des parcours complémentaires entre espaces.
- **Restauration :** rétablir les acquis approuvés dont l’implémentation est absente, inaccessible ou régressée, sans annuler les acquis ultérieurs.
- **Intégration des évolutions déjà approuvées restant à réaliser :**
  - compactage `A › B › C` dans Biens, Stock et À acheter (`ARB-05`, `ARB-16`) — réalisé par V4-REF-14, réception attendue ;
  - conservation du titre, de l’icône et du compteur au déploiement dans À acheter (`ARB-06`, remplace `RET-18`) — réalisé par V4-REF-14, réception attendue ;
  - activation et configuration du rappel depuis la fiche Action (`FIC-04`) — réalisé en code par V4-REF-15, qualification sur appareil et réception attendues ;
  - retrait du rappel différé jusqu’à la validation de la fiche Action (`FIC-04` §8, remplace `RET-22`) et fermeture sans écriture d’une fiche sans modification effective (`FIC-01` §1) — décisions A1 et A2 de V4-REF-15-C1, réalisées en code, qualification sur appareil et réception attendues.
- **Qualification :** technique, puis sur l’appareil de référence, puis réception par l’utilisateur.
- **Pérennisation :** actualisation des références, rapports exploitables, retrait des dettes identifiées (par exemple le cycle d’intervalle sans appelant d’interface) lorsqu’un mandat le couvre.

### 6.3 Exclusions

- Aucune fonctionnalité nouvelle ; une évolution non approuvée exige une décision explicite du propriétaire, puis l’actualisation du référentiel.
- Les arbitrages ouverts (`OUV-*`, `Q5`, `Q6`, `X2`, `X3`) ne sont pas tranchés par le cycle lui-même.
- La V5 ([`Inventory-V5-Blueprint.md`](Inventory-V5-Blueprint.md)) et les orientations prospectives restent hors périmètre ; leurs travaux de recherche (`rapport-v5/`) conservent leur statut.
- L’ouverture du cycle ne modifie ni la version applicative (`2.0.0+6196` à l’ouverture), ni le schéma de données, ni les formats de sauvegarde ; tout changement relève d’un mandat qui l’autorise.

### 6.4 Ouverture, livraison et réception

| Étape | Signification |
|---|---|
| Ouverture | Cadre documentaire établi (V4-REF-08). Ne prouve aucune conformité |
| Livraisons de mandat | Chaque mandat livre et qualifie son périmètre au niveau de preuve exact |
| Clôture proposée | Évolutions de §6.2 réalisées et qualifiées sur appareil ; divergences de l’Annexe A levées ou explicitement reportées ; arbitrages ouverts tranchés ou reportés par le propriétaire ; références actualisées |
| Réception | Décision du propriétaire, seule à clore le cycle |

### 6.5 Préparation de V4-REF-09

Références à mobiliser par le mandat suivant, sans qu’il soit engagé ici :

- **Normes :** référentiel permanent (corps, section 21, Annexe A) ; contrat Actions et rappels ; principes UX §2 bis et §2 ter.
- **Obligations :** `.cursor/rules/inventory-project.mdc` (préservation cumulative §2, socle §3, réutilisation et stabilité ergonomique §4, données et versionnement §5, Android §6, preuve §7, rapports §8, actualisation §9).
- **Niveaux de preuve :** tableau de `inventory-project.mdc` §7.
- **Divergences connues :** `ARB-05` hors Actions, `ARB-06` (icon-only), `FIC-04` (activation dans la fiche), `Q5` (désactivation et report inatteignables), `OUV-09` (homonyme partiel), `X3` (brouillon sœur Actions).
- **Évolutions à réaliser :** celles de §6.2.
- **Arbitrages ouverts :** `OUV-01`, `OUV-02`, `OUV-04`, `OUV-05`, `OUV-06`, `OUV-08`, `OUV-09`, `Q5`, `Q6`, `X2`, `X3`.
- **Réserves :** Annexe A issue d’une lecture de code du 17 décembre 2026, sans test ni observation sur appareil postérieurs ; aucune assertion de rappel dans le test V4-13.

**Livré (V4-REF-09) :** [rapport](rapport-v4.1/v4-ref-09-qualification-cumulative-patrimoine.md), [matrice](rapport-v4.1/_v4-ref-09/matrice-qualification.md), [registre des divergences `D09-nn`](rapport-v4.1/_v4-ref-09/registre-divergences.md), [préparation V4-REF-10](rapport-v4.1/_v4-ref-09/synthese-preparation-v4-ref-10.md). Qualification par inspection de code ; aucune observation sur appareil.

**Livré (V4-REF-09-C1) :** [rapport](rapport-v4.1/v4-ref-09-c1-complement-qualification-physique-etat-initial.md), [preuves physiques](rapport-v4.1/_v4-ref-09/c1-preuves/journal-observations.md) ; compléments dans la matrice, le registre (D09-34, condition E-01) et la préparation (§0, ordre approuvé). Correspondance sources/appareil établie (14199) ; observation physique partielle (Biens) ; clôture de l’état initial non proposée.

**Livré (V4-REF-10) :** [rapport](rapport-v4.1/v4-ref-10-securisation-perennisation-patrimoine.md). Patrimoine V4-REF-05 à 09-C1 versionné et publié ; principes de constitution progressive, d’autonomie des espaces et de complémentarité des parcours intégrés dans [Philosophy](inventory-documents-directeurs/Inventory-Philosophy.md) et [UX-Principles §2 ter](inventory-documents-directeurs/Inventory-UX-Principles.md) ; sorties de qualification isolées ([`testing.md`](testing.md) §7) ; procédure `versionCode` actualisée ([`dev-adb.md`](dev-adb.md)) ; suivi D09-31, D09-32 et D09-33 dans le [registre](rapport-v4.1/_v4-ref-09/registre-divergences.md). Aucune modification applicative ; aucune intervention sur l’appareil.

**Livré (V4-REF-10-C1) :** [rapport](rapport-v4.1/v4-ref-10-c1-cloture-arbitrages-conservation-interoperabilite.md). Point d’entrée Copilot rétabli, autorité commune et cinq aides UX conservées par dérogation ciblée à V4-REF-04 (§4.3) ; les deux arbitrages de V4-REF-10 sont clos.

**Livré (V4-REF-11) :** [rapport](rapport-v4.1/v4-ref-11-integrite-continuite-planification-rappels.md). D09-04, D09-05 et D09-06 corrigées dans le moteur (tests ciblés, suite 260 / 4 / 0), version 14200 installée cumulativement et planification qualifiée sur appareil. D09-34 et E-01 restent ouverts, et la délivrance réelle n’est pas encore observée. Nouveau constat D09-35. Suivis dans le registre, la matrice et la synthèse. Code non commité (autorisation attendue).

**Livré (V4-REF-12) :** [rapport](rapport-v4.1/v4-ref-12-consultation-interaction-notifications.md). D09-07 corrigée (`_openActionFicheFromBell`, tests ciblés + simulation `14201`) ; D09-08 nuancée par journaux `14200` (`BAL_ALLOW_VISIBLE_WINDOW`), correction `PendingIntent.getActivity` conservée ; cohérence graphique des surfaces natives (`ReminderSnoozeActivity`, `ReminderOverlayBanner`) alignée sur `HarmonyLaunchCache.chrome` (harmonie sombre `nocturne`). Délivrance D09-34 du 18 déc. observée (`window=0`). Suite complète : 262 / 4 / 0. Version `14201` installée cumulativement. Consolidé sur `origin/main` (`bd9a80c`, `8df12b9`).

**Livré (V4-REF-13) :** [rapport](rapport-v4.1/v4-ref-13-consolidation-sessions-interaction-brouillons.md). Consolidation Git préalable de REF-11 (`f9b8f69`) et REF-12 (`bd9a80c`, `8df12b9`) publiée sur `origin/main`. Corrections D09-10, D09-12, D09-13, D09-15, D09-19, D09-35 et réserve REF-12 appliquées ; arbitrage documentaire contenu adaptatif consigné. Suite complète : 262 / 4 / 0. Version `14202` compilée et installée cumulativement. Code REF-13 non commité (autorisation attendue).

**Livré (V4-REF-13-C1) :** [rapport](rapport-v4.1/v4-ref-13-c1-achevement-qualification-convergence-interactionnelle.md). Convergence des lignes de saisie (`TreeQuickEntryRow`), protection des brouillons modifiés (révélation et focus), tap dans le vide (`TreeEmptySpaceTap`), `reload` non destructif. Suite complète `278 / 4 / 0`. Version `14203` installée cumulativement. Qualification physique partielle : D09-18 observée dans Biens et géométrie du ✓ (D09-15) ; brouillons et notifications non qualifiés physiquement (triple tap hors de portée de l'outil ; notification réservée au propriétaire). Aucun commit.

**Livré (V4-REF-14) :** [rapport](rapport-v4.1/v4-ref-14-convergence-structurelle-arborescences-compactage.md). D09-01 (compactage mutualisé dans le socle, quatre espaces) et D09-02 (`toBuyIconOnly` retiré) réalisés ; réserves C1 traitées (brouillon masqué révélé, renommage effacé protégé) ; libellés de balayage harmonisés (Renommer, Supprimer). Suite complète `288 / 4 / 0`. Version `14204` installée cumulativement ; compactage observé sur appareil dans Biens, Stock et À acheter. Nouvel arbitrage `OUV-10`. Aucun commit.

**Livré (V4-REF-14-C1) :** [rapport](rapport-v4.1/v4-ref-14-c1-accessibilite-tactile-fonctionnelle-chemins.md). Consolidation REF-13 à REF-14 publiée sur `origin/main` (`736e1ea`, `b97680f`, `2186b33`, `406a64e`). `OUV-10` résolu : racine jamais condensée (`RET-21`), révélation préalable aux commandes individuelles, surfaces tactiles des segments étendues sans changement géométrique. Suite `292 / 4 / 0`. Version `14206` compilée mais **non installée** : appareil déconnecté ; qualification physique ouverte. Modifications C1 non commitées.

**Livré (V4-REF-15) :** [rapport](rapport-v4.1/v4-ref-15-convergence-fiches-complementarite-parcours.md). Matrice comparative des fiches des quatre espaces. D09-22 corrigée : la fiche Action valide l’action et son rappel dans une seule transaction ; planification Android après la validation locale. D09-03 / `FIC-04` réalisés en code : « Activer le rappel » en création et en modification, brouillon 7 j / 08:00 sans écriture avant la validation, annulation sans effet. Nouveau constat D09-36 (niveau de la fiche Stock écrit à part), corrigé ; D09-37 (documents des Biens écrits après le nœud) consigné. Suite `316 / 4 / 0`. Version `14207` compilée, **non installée** : appareil toujours déconnecté ; qualification physique de 14206 et 14207 ouverte. Aucun commit.

**Livré (V4-REF-15-C1) :** [rapport](rapport-v4.1/v4-ref-15-c1-integrite-validations-annulations-documents.md). Décisions A1, A2 et A3 intégrées au référentiel (`FIC-01` §1 et §3, `FIC-04` §8, `RET-22`) et au contrat §4.4. A1 : une fiche validée sans modification effective se ferme sans écriture (quatre espaces). A2 : le retrait d’un rappel depuis la fiche Action est appliqué à la validation, dans la même transaction. D09-37 corrigée (documents et photo des Biens : copie, transaction unique, suppressions après validation, balayage des temporaires). D09-36 qualifiée par échec provoqué. Suite `340 / 4 / 0`. Version `14208` compilée, **non installée** : appareil déconnecté ; qualification physique de 14206 à 14208 ouverte. Aucun commit.

**Livré (V4-REF-16) :** [rapport](rapport-v4.1/v4-ref-16-destination-acquisitions-lisibilite-harmonies.md). Balayage gauche d’un besoin À acheter : **Acquérir vers Biens** · **Acquérir vers Stock**, destination présélectionnée dans l’écran d’acquisition existant ; « Non acheté » retiré du balayage, abandon conservé dans la fiche (`TAC-06` §4, `ACH-01/03/04`, `RET-23`). Lisibilité chromatique : rôles de premier plan dérivés par harmonie (`HarmonyForegrounds`, nouvelle entrée `CHR-06`), seuils WCAG atteints sur toutes les surfaces des 21 harmonies ; `ColorScheme.primary` clair en expression sombre (`CHR-03`). Suite `350 / 4 / 0`. Version `14209` compilée, **non installée** : appareil déconnecté. Aucun commit.

**Livré (V4-REF-16-C1) :** [rapport](rapport-v4.1/v4-ref-16-c1-finalisation-contrastes-acquisitions.md). Contrastes résiduels : titres d’arbre résolus en luminosité, trait neutre et accents d’attache, pastille de la cloche, bouton plein (`CHR-04`, `CHR-06.6–9`, `RET-25`). Fiche du besoin : **Acquérir vers Biens** · **Acquérir vers Stock**, plus de destination présumée (`ACH-03`, `RET-24`).

**Livré (V4-REF-17) :** [rapport consolidé](rapport-v4.1/v4-ref-17-construction-assistee-environnement.md). Orientation facultative par contextes d’usage (première utilisation et Paramètres), catalogue d’emplacements suggérés, matérialisation à la validation sans doublon, assistance sémantique de destination (nouvelles entrées `ENV-01` à `ENV-04` ; `DON-06`, `FIC-02`, `ACH-03`, `SAU-02`, `PAR-01` complétées). Aucun changement de schéma ni de format de sauvegarde. Suite `395 / 4 / 0`. Version `14210` compilée et **installée** cumulativement (Wi-Fi, `versionCode` 14205 → 14210, données conservées, empreinte vérifiée) ; qualification fonctionnelle sur appareil non encore observée. Installation des livraisons 14206–14209 comprise. Aucun commit.

**Livré (V4-REF-18) :** [conception](rapport-v4.1/v4-ref-18-recherche-conception-stock-assiste.md) · [rapport consolidé](rapport-v4.1/v4-ref-18-arborescence-stock-assistee.md). Lieux suggérés présentés dans l’arborescence Stock, sous la racine, en lignes de présentation (ni nœud, ni compteur), utilisables pour créer, repliables ; représentation par identité et contexte hiérarchique plutôt que par nom seul, homonymes de branches distinctes coexistants (nouvelle entrée `ENV-05` ; `ENV-02`, `ENV-03`, `ENV-04`, `FIC-02`, `SAU-02` actualisées ; `RET-26` ; note `OUV-01`). Préférences `environment.links` et `environment.stock_suggestions` ; aucun changement de schéma ni de format. Suite `417 / 4 / 0`. Version `14211` **installée** cumulativement (14210 → 14211, données conservées, empreinte vérifiée). Aucun commit.

**Livré (V4-REF-18-C1)** (entrée ajoutée par V4-REF-21) : [rapport](rapport-v4.1/v4-ref-18-c1-alignement-territoires-chromatiques-branchements.md). Bord gauche des territoires chromatiques aligné sur l’axe du trait de branchement du groupe, dans les quatre espaces (`CHR-02`, `RET-27`). Livré dans la version `14214`, avec le chantier V4-REF-19-C1, sur décision du propriétaire. Aucun commit.

**Livré (V4-REF-19) :** [rapport consolidé](rapport-v4.1/v4-ref-19-constitution-stock-preselection-positions.md). Structure de base **réelle** de Stock constituée à la validation de l’orientation initiale ou par la commande « Préparer les emplacements de base » de Paramètres, sans doublon ni recréation de ce que l’utilisateur a renommé, déplacé ou supprimé ; continuité vers Biens à la première utilisation effective, ambiguïtés signalées sans arbitrage ; présélection directe de la position d’après le nom, partagée par la création et l’acquisition, jamais imposée après un choix. Groupe « Emplacements suggérés », son seuil, sa préférence et les destinations virtuelles retirés (`ENV-02` à `ENV-04` réécrites, `ENV-05` retirée ; `DON-06`, `FIC-02`, `ACH-03`, `SAU-02`, `PAR-01` actualisées ; `RET-28` à `RET-30`). Aucun changement de schéma ni de format. Complément « préparation multi-environnements » : règle de constitution rendue pure et réutilisable (`EnvironmentConstitution`), dépendances au mono-environnement, risques et adaptations futures documentés (rapport §13), sans gestionnaire de profils, séparation de données ni migration. Suite `418 / 4 / 0`. Version `14213` **installée** cumulativement (14211 → 14212 → 14213, données conservées, empreinte vérifiée). Aucun commit.

**Livré (V4-REF-19-C1) :** [rapport](rapport-v4.1/v4-ref-19-c1-constitution-hierarchique-environnement.md). Constitution **hiérarchique** de l’environnement : quatre environnements (Maison ou appartement, Travail autonome, Entreprise, Organisation) ; référentiels sobres distinguant emplacements et biens contenants (Cuisine › Réfrigérateur, Garde-manger ; Chambre › Bureau, Commode…) ; constitution automatique à toute validation de l’orientation (première utilisation ou Paramètres), commande « Préparer » retirée ; continuité hiérarchique vers Biens au rangement d’un produit, nature conservée, biens contenants valorisables ensuite, produits jamais transférés ; présélection par genres de lieux et contexte hiérarchique. Structures plates de V4-REF-19 conservées sans réorganisation ni conversion (`ENV-01` à `ENV-04`, `DON-06`, `PAR-01` actualisées ; `RET-31` à `RET-33`). Aucun changement de schéma ni de format. Suite `436 / 4 / 0`. Version `14214` **installée** cumulativement (données conservées, empreinte vérifiée). Aucun commit.

**Livré (V4-REF-19-C2) :** [rapport](rapport-v4.1/v4-ref-19-c2-correction-hierarchie-natures-stock.md). Correction après réception sur appareil : une structure plate de V4-REF-19 restait telle quelle (Réfrigérateur et Garde-manger racine, Cuisine vide). Réalignement **unique** des nœuds plats non personnalisés à la validation (parent et nature du référentiel, identité et contenu conservés ; Bureau domestique repris par la Chambre, double intact retiré), Biens réaligné ; personnalisés et ambigus intacts ; arborescences déjà chargées rechargées. `ENV-02`, `ENV-03` actualisées ; `RET-34`. Aucun changement de schéma ni de format (préférence `environment.structure`). Suite `449 / 4 / 0`. Version `14215` **installée** cumulativement. Aucun commit.

**Livré (V4-REF-20) :** [rapport consolidé](rapport-v4.1/v4-ref-20-constitution-complementaire-confirmation-propagation.md). Deux orientations proposées (Maison ou appartement, Entreprise) ; Travail autonome et Organisation retirés des propositions, valeurs et données conservées. Référentiels propres à Stock (hiérarchique, emplacements et contenants), Biens (pièces) et À acheter (union sans doublon), constitués une seule fois à la validation, jamais recréés. **Confirmation progressive** (`ENV-06`, distincte de `DON-06`) : un élément constitué reste « proposé » (titre en italique) jusqu'à une intervention effective, propagée aux ancêtres ; créations manuelles confirmées ; état sauvegardé et restauré. **Propagation structurelle** des emplacements et contenants confirmés ou créés entre les trois espaces, par identité, sans doublon ni association arbitraire, suppressions respectées, produits, besoins, valeurs et Actions jamais propagés. `ENV-01` à `ENV-03`, `ENV-06`, `DON-06`, `SAU-02`, `PAR-01` actualisées ; `RET-35` à `RET-39`. Aucun changement de schéma ni de format (préférences `environment.*`). Suite `465 / 4 / 0`. Version `14216` **installée** cumulativement. Aucun commit.

**Livré (V4-REF-21) :** [rapport consolidé](rapport-v4.1/v4-ref-21-stabilisation-environnement-initial-preparation-reception.md).

- **Orientation :** au moins une orientation est obligatoire à la première utilisation d’un inventaire vierge (`ENV-01`, `RET-40`). Le référentiel initial, les structures constituées et les structures de l’utilisateur sont distingués (`ENV-02`). La constitution unique couvre aussi le changement de nature.
- **Gouvernance :** identification des travaux 4.1 et distinction cycle / version (§6.6, `inventory-project.mdc` §8 et §11).
- **Cadence de qualification :** [`testing.md`](testing.md) §9, `inventory-project.mdc` §7, [`dev-adb.md`](dev-adb.md).
- **Sauvegarde et réinitialisation :** sauvegarde complète et vérifiée de l’inventaire du Motorola, sous deux formes, hors du dépôt. Les données d’Inventory ont été réinitialisées sur autorisation explicite du propriétaire (`pm clear`, limité au package). L’invite obligatoire a été observée sur l’appareil ; la réception sur base vierge est en cours.
- **Divergence :** la normalisation de 0 $ à la restauration est consignée ; un mandat de correction distinct sera ouvert plus tard (décision du propriétaire).
- **Qualification :** suite `466 / 4 / 0`. Version `14217` **installée** cumulativement. Aucun commit.

**Livré avec V4.1-REF-22 (V4-REF-21-C1) :** [rapport](rapport-v4.1/v4-ref-21-c1-hierarchie-referentiels-orientation.md). Chaque orientation constitue, directement sous Inventaire dans Biens, Stock et À acheter, un emplacement parent ordinaire (« Maison ou appartement », « Entreprise ») qui contient les lieux de son référentiel ; deux orientations donnent deux branches distinctes. Les structures déjà constituées sont rattachées **une seule fois** (démarrage, restauration), identités, contenu, liens et interventions de l’utilisateur conservés, sans doublon ni parent vide. `ENV-02` actualisée ; `RET-41`. Aucun changement de schéma ni de format (valeur `oriented` de `environment.structure`). Vérifications ciblées seulement ; suite complète, compilation et installation reportées à la prochaine livraison cumulative, réalisées par V4.1-REF-22 (`14218`). Aucun commit.

**Livré (V4.1-REF-22) :** [rapport consolidé](rapport-v4.1/v4.1-ref-22-consolidation-finale-preparation-reception-base-vierge.md). Premier mandat identifié `V4.1-REF-nn`.

- **Valorisations :** les quatre états (aucune, 0 $, montant, sentimentale) sont restitués à l'identique ; la lecture de 0 $ comme « aucune » est limitée aux sauvegardes V1 (`BIE-02`, `SAU-02`, `RET-43`).
- **Typographie :** titres affichés en casse de phrase, stockage inchangé (`LIN-01`, `RET-42`).
- **Documentation :** rapports 4.1 regroupés dans `rapport-v4.1/`, conventions et équivalences (§6.6), règles `inventory-project.mdc` §8.
- **Qualification :** suite `475 / 4 / 0`. Version `14218` **installée** cumulativement ; branches d'orientation et casse de phrase observées sur l'appareil.
- **Sauvegarde et réinitialisation :** inventaire sauvegardé sous trois formes vérifiées, hors du dépôt ; données d'Inventory réinitialisées (`pm clear`). Démarrage vierge vérifié dans la base ; l'invite d'orientation est recouverte par la demande d'autorisation des notifications d'Android, laissée au propriétaire. Aucun commit.

**Ajustements après V4.1-REF-22 (non numérotés, en attente de livraison cumulative) :** [rapport](rapport-v4.1/v4.1-ref-22-correction-typographie-messages-internes.md).

- **Typographie :** capitalisation sélective des titres FR / EN / ES, remplaçant la casse de phrase (`LIN-01`, `RET-44`).
- **Messages internes :** bulle d'information temporaire sous l'AppBar, au format de la bulle des rappels, retirée après 3 s, sans empilement ni fermeture manuelle ; seuls les échecs et avertissements de sauvegarde et de restauration restent dans Paramètres (`MSG-01`, `RET-45`).
- **Qualification :** tests ciblés et analyse des fichiers modifiés ; suite complète, compilation et installation reportées à la prochaine livraison cumulative. Aucun commit.

**Livré (`v4.1-ref-aud-01-c1`, hors série) :** [rapport](rapport-v4.1/v4.1-ref-aud-01-c1-implementation-profils-domestique-entreprise.md). Deux profils fixes, Domestique et Entreprise, indépendants (base, médias, préférences, apparence, rappels), un seul actif ; choix exclusif à la première utilisation, l'autre créé à sa première activation ; registre sans création silencieuse ; page Profil remplaçant Orientation ; marqueur dans l'AppBar ; sauvegarde et restauration du profil actif ; cloche et notifications transversales, clés natives `<profil>:<rappel>` (`ENV-01` réécrite ; `ENV-02`, `PAR-01`, `SAU-01` à `03`, `RAP-04`, `RAP-05`, `NAV-02`, `NAV-03` actualisées ; `RET-48` à `RET-50`). Schéma et format inchangés. Suite `492 / 4 / 0`, tests Android `13 / 0 / 0`. Version `14219` installée : défaut constaté sur appareil (`main.dart` fournissait encore une base fixe, profils inaccessibles) ; correction autorisée, version `14220` installée cumulativement, données réinitialisées après sauvegarde vérifiée ; réception du choix initial en attente (addendum du rapport). Aucun commit.

**Ajustement non numéroté (harmonisation des dialogues et messages internes) :** [rapport](rapport-v4.1/v4.1-ref-22-correction-harmonisation-dialogues-messages.md). Aucune bannière inférieure ne subsistait (MSG-01 déjà réalisé) ; les 12 dialogues passent à un format unique compact, commande principale à mi-hauteur de l'écran, voile de l'harmonie, rôle d'erreur pour toutes les opérations destructives (`MSG-02`, `RET-51`). Tests ciblés ; compilation et installation à la prochaine livraison cumulative. Aucun commit.

### 6.6 Identification des travaux du cycle 4.1 (V4-REF-21)

**Transition V4 → 4.1.**

- **Ouverture :** le cycle 4.1 a été ouvert le 17 décembre 2026 par V4-REF-08, comme prolongement de consolidation du patrimoine V4, sans renumérotation (rapport V4-REF-08 §10).
- **Avant l’ouverture :** relèvent du cycle V4 les travaux V4-00 à V4-17, V4-ACT-*, V4-RAP-*, V4-UX-* et V4-REF-01 à V4-REF-07, avec leurs compléments et audits (rapports jusqu’au 17/12/2026).
- **Depuis l’ouverture :** relèvent de 4.1 les mandats **V4-REF-08 et suivants**, avec leurs compléments `-Cn`.
- **Réception de V4 :** aucune réception distincte n’est consignée.
- **Conventions de 4.1 (V4.1-REF-22) :**
  - dossier `docs/rapport-v4.1/`, préfixe de fichier `v4.1-`, annexes `_v4.1-<domaine>-<nn>/` ;
  - identifiants `V4.1-REF-nn`, numérotation continue à partir de **V4.1-REF-22** (aucun numéro réutilisé) ;
  - en-tête « Cycle : Inventory 4.1 » ;
  - inscription au registre ci-dessous (`inventory-project.mdc` §8) ;
  - `docs/rapport-v4/` ne reçoit plus de rapport.
- **Historique :** les rapports existants ne sont ni renommés ni réécrits. Les rapports 4.1 antérieurs à V4.1-REF-22 ont seulement été **déplacés** de `docs/rapport-v4/` vers `docs/rapport-v4.1/`, avec leur nom de fichier ; les liens des documents ont été actualisés, les chemins cités en texte dans les rapports historiques ne l’ont pas été.

**Équivalence des identifiants et emplacements.**

| Identifiant historique (conservé) | Rattachement | Emplacement avant le 18/12/2026 | Emplacement courant |
|---|---|---|---|
| V4-00 à V4-17, V4-ACT-*, V4-RAP-*, V4-UX-*, V4-REF-01 à V4-REF-07 (et compléments) | Cycle V4 | `docs/rapport-v4/` | `docs/rapport-v4/` (inchangé) |
| V4-REF-08 à V4-REF-21-C1 (et compléments, audit hors série `v4-ref-13-audit-…`) | Cycle 4.1 | `docs/rapport-v4/v4-ref-nn-*.md` | `docs/rapport-v4.1/v4-ref-nn-*.md` (même nom) |
| Annexe `_v4-ref-09/` (matrice, registre `D09-nn`, preuves C1) | Cycle 4.1 | `docs/rapport-v4/_v4-ref-09/` | `docs/rapport-v4.1/_v4-ref-09/` |
| V4.1-REF-22 et suivants | Cycle 4.1 | — | `docs/rapport-v4.1/v4.1-ref-nn-*.md` |

Les identifiants `V4-REF-08` à `V4-REF-21-C1` restent valides dans le référentiel (`RET-*`, Annexe A), le code et les rapports : ils ne sont pas convertis.

**Cycle fonctionnel et version technique.** « Inventory 4.1 » nomme un périmètre de travaux et de décisions, pas une version. La version technique est faite de grandeurs indépendantes du nom du cycle :

| Grandeur | Valeur au 18/12/2026 | Règle |
|---|---|---|
| `versionName` / `pubspec.yaml` | `2.0.0` / `2.0.0+6196` (inchangés depuis l’ouverture du cycle) | Modifiés seulement par un mandat qui l’autorise |
| `versionCode` installé | Une valeur par livraison (tableau ci-dessous) | `--build-number` croissant, lu sur l’appareil (`dev-adb.md`) |
| Schéma SQLite (Drift) | 25 | Inchangé sans mandat (`inventory-project.mdc` §5) |
| Sauvegarde `.invbackup` | format 2, données 10 (imports 1–10) | Idem (`SAU-*`) |

**Registre des mandats 4.1.** Le détail de chaque livraison figure dans les entrées « Livré » du §6.

| Mandat | Objet | `versionCode` | Niveau atteint |
|---|---|---|---|
| V4-REF-08 | Gouvernance d’ingénierie, ouverture du cycle | — | Documentaire |
| V4-REF-09 · C1 | Qualification cumulative ; état initial physique | 14199 (observé) | Inspection ; observation partielle |
| V4-REF-10 · C1 | Sécurisation du patrimoine ; arbitrages, interopérabilité | — | Documentaire ; publié |
| V4-REF-11 | Planification des rappels | 14200 | Installé |
| V4-REF-12 | Consultation des notifications | 14201 | Installé ; publié |
| V4-REF-13 · C1 | Sessions, brouillons ; convergence interactionnelle | 14202 · 14203 | Installé |
| V4-REF-14 · C1 | Compactage des chemins ; accessibilité tactile | 14204–14205 · 14206 | Installé (14206 avec 14210) |
| V4-REF-15 · C1 | Convergence des fiches ; intégrité des validations | 14207 · 14208 | Installé avec 14210 |
| V4-REF-16 · C1 | Destination des acquisitions, contrastes | 14209 · non indiqué | Installé avec 14210 |
| V4-REF-17 | Construction assistée de l’environnement | 14210 | Installé |
| V4-REF-18 · C1 | Stock assisté ; territoires chromatiques | 14211 · 14214 | Installé |
| V4-REF-19 · C1 · C2 | Constitution de Stock, hiérarchie, réalignement | 14212–14213 · 14214 · 14215 | Installé |
| V4-REF-20 | Constitution complémentaire, confirmation, propagation | 14216 | Installé |
| V4-REF-21 | Orientation obligatoire, gouvernance, cadence, sauvegarde | 14217 | Installé |
| V4-REF-21-C1 | Branches d’orientation sous Inventaire | 14218 (avec V4.1-REF-22) | Installé ; observé |
| V4.1-REF-22 | Valorisations restaurées, casse de phrase, regroupement documentaire, base vierge | 14218 | Installé ; base réinitialisée |
| V4.1-REF-22 · correction | Capitalisation sélective des titres ; bulle d'information temporaire | — | Intégré ; tests ciblés ; non compilé |
| `v4.1-ux-aud-01` · C1 (hors série) | Audit et réorganisation des Paramètres | — | Intégré ; tests ciblés ; non compilé |
| V4.1-REF-22 · correction (dialogues) | Harmonisation des dialogues et messages internes | — | Intégré ; tests ciblés ; non compilé |
| `v4.1-ref-aud-01` (hors série) | Conception des profils Domestique et Entreprise | — | Documentaire ; décisions rendues (D0, D3, D6, D10) |
| `v4.1-ref-aud-01` · C1 (hors série) | Profils Domestique et Entreprise : réalisation | 14219 · 14220 | 14219 installé : profils inaccessibles (`main.dart`, base fixe) ; 14220 corrigé, installé sur base réinitialisée ; choix initial à confirmer en réception |
| Clôture V4 (hors série) | Clôture officielle de V4 et de 4.1, versionnement, référence V5 | — (APK debug compilé, non installé) | Suite complète, analyse, compilation, tests Android ; publié |

Aucune livraison n’est consignée comme **réceptionnée** par le propriétaire. Le cycle a été clos par sa décision sans cette réception ; les qualifications et réceptions manquantes sont transférées à V5 (§6.7).

**Document hors série.** [`v4-ref-13-audit-retrospectif-patrimoine-logiciel.md`](rapport-v4.1/v4-ref-13-audit-retrospectif-patrimoine-logiciel.md) est un audit indépendant du 18/12/2026. Il a pris le numéro 13 comme simple classement (son en-tête le précise) avant le mandat V4-REF-13. Ce n’est pas un mandat. **V4-REF-13 désigne exclusivement** la consolidation des sessions et des brouillons. Le fichier n’est pas renommé, pour préserver ses références.

**Document hors série.** [`v4.1-ux-aud-01-audit-fonctionnel-ergonomique-parametres.md`](rapport-v4.1/v4.1-ux-aud-01-audit-fonctionnel-ergonomique-parametres.md) : audit des Paramètres et proposition de réorganisation (19/12/2026), reçu sans identifiant de mandat ; arbitrages A1 à A7 rendus le même jour. Réalisation : [`v4.1-ux-aud-01-c1-reorganisation-parametres.md`](rapport-v4.1/v4.1-ux-aud-01-c1-reorganisation-parametres.md) — accueil à rubriques avec résumés d'état, pages Orientation, Apparence, Rappels et notifications, Sauvegarde et restauration ; carte plein écran retirée ; retour refusé pendant une sauvegarde (`PAR-01`, `ENV-01`, `ENV-03`, `RET-46`, `RET-47`). Intégré ; 25 tests ciblés ; non compilé ni installé (prochaine livraison cumulative) ; Aide à actualiser en fin de consolidation (A7).

**Document hors série.** [`v4.1-ref-aud-01-separation-profils-domestique-entreprise.md`](rapport-v4.1/v4.1-ref-aud-01-separation-profils-domestique-entreprise.md) : conception de profils indépendants Domestique et Entreprise (19/12/2026), reçu sans identifiant de mandat. Recommande une base et une racine de stockage par profil (schéma et format de sauvegarde inchangés), révisant la piste de V4-REF-19 §13.5. Fonctionnalité nouvelle hors périmètre de 4.1 sans décision (§6.3) ; décisions D0 à D11 en attente. Documentaire ; aucun code modifié.

### 6.7 Clôture officielle de V4 et référence technique V5 (19 décembre 2026)

**Décision :** le propriétaire a ordonné la clôture officielle du cycle V4, consolidation 4.1 comprise, et l’établissement d’une référence technique versionnée pour V5. Rapport : [`v4.1-ref-cloture-v4-reference-v5.md`](rapport-v4.1/v4.1-ref-cloture-v4-reference-v5.md).

- **Clôture :** V4 et 4.1 sont clos. La clôture n’équivaut ni à la réception des livraisons ni à la qualification sur appareil des comportements testés. Les conditions de « clôture proposée » du §6.4 ne sont pas toutes remplies ; elles deviennent des réserves suivies en V5.
- **Référence technique V5 :** étiquette Git annotée `v5-base`, publiée sur `origin`. Elle porte le code 4.1 complet (profils, persistance, sauvegarde, restauration, documents), les références normatives et rapports 4.1, et V5-REF-07. Schéma 25, sauvegarde format 2 / données 10, `pubspec` `2.0.0+6196` inchangés.
- **Acquis applicables :** référentiel permanent et contrat Actions et rappels, dans leur état à `v5-base` ; règles d’ingénierie §4.3.
- **Préparation de l’implémentation :** [V5-REF-07](rapport-v5/v5-ref-07-conception-technique-analyse.md). Sa réserve RT1 (versionner les travaux 4.1 avant E1) est **levée** ; l’étape E0 est **satisfaite** pour le versionnement. L’autorisation du schéma 26, des données de sauvegarde 11 et des `versionCode` sera portée par le mandat E1 (V5-REF-07 §15.3). RT2 et RT3 restent ouvertes.
- **Réserves transférées :** [`rapport-v5/v5-suivi-consolidation.md`](rapport-v5/v5-suivi-consolidation.md), avec provenance, état et conséquence. Aucune n’est résolue par la clôture ; aucune ne bloque E1.
- **Arbitrages ouverts :** `OUV-01`, `OUV-02`, `OUV-04`, `OUV-06`, `OUV-08`, `OUV-09`, `Q5`, `Q6`, `X2`, `X3` restent ouverts.

### 6.8 Registre des mandats V5

Conventions : `inventory-project.mdc` §8 (familles `V5-REF`, `V5-DEV`, `V5-CONS` ; rapports dans `docs/rapport-v5/`). Réserves : [`v5-suivi-consolidation.md`](rapport-v5/v5-suivi-consolidation.md).

| Grandeur | Valeur au 20/12/2026 |
|---|---|
| `versionName` / `pubspec.yaml` | `2.0.0` / `2.0.0+6196` (inchangés) |
| Schéma SQLite (Drift) | **26** depuis V5-DEV-01 (empreinte : `drift_schemas/drift_schema_v26.json`) ; base de l’appareil migrée par V5-CONS-01 |
| Sauvegarde `.invbackup` | format 2, données **11** (imports 1–11) |
| Appareil de référence | `versionCode` **14239** installé après V5-CONS-12 (`install -r`) ; données pédagogiques Domestique conservées ; qualification V5-CONS-13 sur profil temporaire ensuite retiré |

| Mandat | Objet | `versionCode` | Niveau atteint |
|---|---|---|---|
| V5-DEV-01 | Fondations informationnelles, patrimoine documentaire et migration (étape E1 de V5-REF-07) — [rapport](rapport-v5/v5-dev-01-fondations-informationnelles-documents-migration.md) | 14221 (APK debug compilé, **non installé**) | Suite complète, analyse, compilation ; interruptions de migration et de restauration testées ; qualification sur copie de la base réelle et installation **non faites** (interdites par le mandat) ; publié `4ef796d` / `fb69316` |
| V5-DEV-02 | Domaine métier d'Analyse, reprise des acquisitions et cohérence informationnelle (étape E2 de V5-REF-07) — [rapport](rapport-v5/v5-dev-02-domaine-analyse-reprise-acquisitions.md) | Aucun (pas de compilation Android, non installé) | Tests ciblés (45) et suite de référence (seul échec : S-32 intermittent) ; analyse ; schéma 26 et données 11 inchangés ; aucun parcours exposé ; publié `4ef796d` / `fb69316` |
| V5-DEV-03 | Intégration structurelle d'Analyse et représentation du patrimoine d'acquisition (étape E3 de V5-REF-07) — [rapport](rapport-v5/v5-dev-03-integration-structurelle-analyse.md) | Aucun (pas de compilation Android, non installé) | Analyse cinquième destination, en lecture, sur le socle arborescent commun ; tests ciblés (22), non-régression et suite complète (590 réussis, 0 échec) ; analyse ; rendu observé en environnement de test (4 captures) ; schéma 26 et données 11 inchangés ; publié `4ef796d` / `fb69316` |
| V5-DEV-04 | Parcours d'acquisition, continuité des biens et gestion du patrimoine documentaire (étape E4 de V5-REF-07) — [rapport](rapport-v5/v5-dev-04-parcours-acquisition-patrimoine-documentaire.md) | Aucun (pas de compilation Android, non installé) | Fiche d'acquisition, commande « Analyse » des biens, qualification et association des documents, conservation des originaux (S-10 levée), achat d'À acheter écrit dans Analyse (S-48 levée) ; tests ciblés (25), suite complète (615 réussis, 0 échec) ; analyse ; rendu observé en environnement de test (4 captures) ; schéma 26 et données 11 inchangés ; publié `4ef796d` / `fb69316` |
| V5-DEV-05 | Organisation structurelle d'Analyse et gestion du patrimoine immatériel (étape E5 de V5-REF-07) — [rapport](rapport-v5/v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md) | Aucun (pas de compilation Android, non installé) | Regroupements et éléments, « Services » au premier besoin, rattachement, continuité Biens–Analyse, indicateur d'acquisition dans Biens, terminaison et suppression avec conservation documentaire ; S-50, S-56 et S-57 levées ; tests ciblés (14), suite complète (629 réussis, 0 échec) ; rendu observé en environnement de test (3 captures) ; schéma 26 et données 11 inchangés ; publié `4ef796d` / `fb69316` |
| V5-CONS-01 | Sécurisation des données et première livraison cumulative Android — [rapport](rapport-v5/v5-cons-01-securisation-donnees-premiere-livraison-android.md) | **14222** installé (`install -r`) | Copies privées vérifiées ; migration, reprise et restauration qualifiées sur la copie réelle ; S-14 et S-40 levées pour ce rejeu ; cinq espaces observés ; patrimoine structurel conservé ; réception utilisateur en attente ; E6 non engagée ; publié `4ef796d` / `fb69316` |
| V5-CONS-02 | Réconciliation des réserves et préparation de la réception — [rapport](rapport-v5/v5-cons-02-reconciliation-reserves-preparation-reception.md) | Aucun (pas d’intervention sur l’appareil) | État consolidé des réserves ; aide et qualification d’Analyse chargé avant réception ; aucun arbitrage nouveau ; corrections non engagées ; publié `4ef796d` / `fb69316` |
| V5-CONS-03 | Consolidation technique et documentaire — [rapport](rapport-v5/v5-cons-03-consolidation-technique-documentaire.md) | Aucun (code non compilé ni installé ; appareil toujours en 14222) | Aide réécrite ; NAV-01 et Annexe A actualisés ; contrôles de migration ; S-31, S-32, S-42 traités ; R-11 et R-12 reclassées ; prêt pour V5-CONS-04 ; publié `4ef796d` / `fb69316` |
| V5-CONS-04 | Continuité chromatique au démarrage — [rapport](rapport-v5/v5-cons-04-continuite-chromatique-demarrage.md) | Aucun (pas de compilation ni d’installation ; appareil toujours en 14222) | Splash, logo et chargement alignés sur l’harmonie du dernier profil actif ; identité pétrole retirée du démarrage et du lanceur ; thème splash persisté pour le lancement suivant ; tests appearance ciblés ; publié `4ef796d` / `fb69316` |
| V5-CONS-05 | Identité graphique ScoopInventoryBox et animation de démarrage — [rapport](rapport-v5/v5-cons-05-identite-scoopinventorybox.md) | Aucun à la livraison du code ; installé ensuite en **14223** | Cube isométrique et viseur sur lanceur, splash et chargement ; animation 1 600 ms pendant le chargement réel seulement ; adaptation chromatique CONS-04 conservée ; tests appearance ciblés ; publié `4ef796d` / `fb69316` |
| V5-CONS-06 | Continuité visuelle du démarrage ScoopInventoryBox — [rapport](rapport-v5/v5-cons-06-continuite-visuelle-demarrage.md) | **14224** installé (`install -r`) | Splash natif sans logo final ; première apparition du logo = animation Flutter ; cold start observé sur Motorola ; publié `4ef796d` / `fb69316` |
| V5-CONS-07 | Simplification du démarrage ScoopInventoryBox — [rapport](rapport-v5/v5-cons-07-simplification-demarrage.md) | **14230** installé (`install -r`) | Pose finale dès le splash natif ; chargement Flutter aligné ; animation de démarrage retirée ; cold start observé sur Motorola ; publié `4ef796d` / `fb69316` |
| V5-CONS-08 | Harmonisation des proportions et du rendu natif ScoopInventoryBox — [rapport](rapport-v5/v5-cons-08-harmonisation-proportions-rendu-natif.md) | **14234** installé (`install -r`) | Marge 29,2 % ; raster splash 288 px ; fenêtre avec logo ; lanceur moins occupant ; cold start 14234 non observé (appareil en veille) ; publié `4ef796d` / `fb69316` |
| V5-CONS-09 | Présentation matricielle des harmonies chromatiques — [rapport](rapport-v5/v5-cons-09-presentation-matricielle-harmonies.md) | **14235** installé (`install -r`) | Grille compacte de cases carrées ; colonnes adaptées ; familles, noms et catalogue inchangés ; tests ciblés ; grille non observée sur appareil ; publié `4ef796d` / `fb69316` |
| V5-CONS-09-C1 | Correction graphique des cases d’harmonie — [rapport](rapport-v5/v5-cons-09-c1-correction-graphique-harmonies.md) | **14236** installé (`install -r`) | Fond dominant, trois cercles, noms sans troncature, quatre colonnes ; observé sur Motorola ; publié `4ef796d` / `fb69316` |
| V5-CONS-10 | Gestion assistée des sauvegardes — [rapport](rapport-v5/v5-cons-10-gestion-assistee-sauvegardes.md) | Aucun (APK debug compilé, **non installé** ; appareil toujours en 14236) | État de protection par profil, sauvegarde de tous les profils existants, dossier dédié, noms courts ; format 2 / données 11 inchangés ; tests ciblés ; publié `4ef796d` / `fb69316` |
| V5-CONS-11 | Structures initiales pédagogiques — [rapport](rapport-v5/v5-cons-11-structures-initiales-pedagogiques.md) | **14238** installé (`install -r`) après sauvegarde privée ; `pm clear` autorisé pour démarrage vierge | Arborescences distinctes Biens/Stock, 3 emplacements, 5 contenants, 5 éléments simples ; À acheter sans besoin fictif ; inventaires existants inchangés hors réinitialisation ; suite complète 654 / 7 / 0 ; arbre domestique observé sur Motorola ; publié `4ef796d` / `fb69316` |
| V5-CONS-12 | Configuration assistée des rappels et ergonomie tactile — [rapport](rapport-v5/v5-cons-12-rappels-ergonomie-tactile.md) | **14239** installé (`install -r`) ; données conservées | Aperçu représentatif, conséquences et interventions observés ; rangée principale 48 dp observée ; surfaces tactiles élargies ; sous-ligne inchangée ; valeurs financières, cœurs et `N🔔` absents des données, non exercés ; suite complète 658 / 7 / 0 ; publié `4ef796d` / `fb69316` |
| V5-CONS-13 | Qualification physique sur patrimoine isolé — [rapport](rapport-v5/v5-cons-13-qualification-physique-patrimoine-isole.md). Mandat reçu sous le titre V5-CONS-04, identifiant déjà pris par la continuité chromatique | **14239** déjà installé ; aucune réinstallation | Analyse chargé, documents, aide et isolation observés sur Entreprise temporaire ; Domestique conservé ; profil temporaire retiré ; réserves d’annonces, d’aide et de présentation ; réception non acquise ; publié `4ef796d` / `fb69316` |

---

## 7. Correspondance des anciennes sections d’ingénierie

Les rapports et blueprints antérieurs citent des numéros de sections de versions successives de `inventory-engineering.mdc` (par exemple « référentiel §7.3 », « référentiel d’ingénierie §4.1 », « §8 », « §§10–13 »). Ces numéros dépendent de la date du document ; la correspondance se fait par sujet. Les documents historiques ne sont pas réécrits.

| Sujet cité dans l’historique | Emplacement courant |
|---|---|
| Arborescence, socle commun (ancien §4.1) | `inventory-project.mdc` §3 ; universel §7 |
| Organisation documentaire, hygiène (ancien §7) | universel §14 et §16 ; `inventory-project.mdc` §9 |
| Nommage des rapports (ancien §7.1) | `inventory-project.mdc` §8 |
| Chantiers parallèles, transitoires, niveaux de preuve dans les rapports (ancien §7.2) | `inventory-project.mdc` §5 et §7 |
| Discipline Android et sobriété des preuves (ancien §7.3) | `inventory-project.mdc` §6 ; détail `dev-adb.md` |
| Portée relative des validations, preuves, tests (anciens §8, §11, §12 selon la version) | universel §12 et §13 ; `inventory-project.mdc` §7 |
| Diagnostic, non-régression, rapport, arrêt (anciens §10, §13) | universel §11, §13, §15, §19 |
| Application aux projets, références produit (ancien §14) | universel §20 ; `inventory-project.mdc` §1 |
| Continuité fonctionnelle et réutilisation effective | universel §4 et §7 ; `inventory-project.mdc` §4 |
