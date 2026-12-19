# Inventory — Point d’entrée et gouvernance documentaire

**Date :** 17 décembre 2026 · établi par **V4-REF-07** · règles d’ingénierie et cycle 4.1 : **V4-REF-08**  
**Rôle :** point d’entrée unique du patrimoine documentaire d’Inventory. Permet d’identifier, sans reconstruire l’historique, les documents à consulter, leur autorité, leur statut et le cycle de vie des connaissances.

---

## 1. Quel document consulter ?

| Nature de l’intervention | Consulter en premier | Compléments selon le sujet |
|---|---|---|
| Comprendre le fonctionnement attendu (exigences, gestes, espaces, rappels, harmonies) | [`Inventory-Referentiel-Fonctionnel-Permanent.md`](inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md) | [`v4-contrats-actions-rappels.md`](v4-contrats-actions-rappels.md) pour le détail technique/métier des rappels |
| Vérifier la finalité, les principes UX ou la sobriété de conception | [`docs/inventory-documents-directeurs/`](inventory-documents-directeurs/) (Philosophie, UX, Fondements, Pérennité) | — |
| Intervenir en ingénierie, tests ou qualification Android | [`.cursor/rules/inventory-project.mdc`](../.cursor/rules/inventory-project.mdc) (règles Inventory) · [`.cursor/rules/inventory-engineering.mdc`](../.cursor/rules/inventory-engineering.mdc) (référentiel universel) | [`testing.md`](testing.md) · [`dev-adb.md`](dev-adb.md) |
| Connaître le cycle en cours et ses limites | §6 ci-dessous (Inventory 4.1) | Annexe A du référentiel permanent (divergences) |
| Comprendre une décision ancienne, une preuve ou une disposition remplacée | [`INDEX-ARCHIVES.md`](INDEX-ARCHIVES.md) | Section 21 (`RET`/`REP`/`OUV`) du référentiel permanent |
| Évaluer une orientation future (V5, guidage, distribution, pilote) | [`Inventory-V5-Blueprint.md`](Inventory-V5-Blueprint.md) · directeurs prospectifs | **Jamais** interpréter comme mandat actif sans décision explicite |

---

## 2. Responsabilités et autorité documentaire

| Catégorie | Responsabilité | Autorité | Conditions de consultation | Limites |
|---|---|---|---|---|
| **Principes directeurs** | Finalité, philosophie, fondements scientifiques, orientations UX, pérennité, vision distribuée | Cadre durable de conception | Avant tout arbitrage de conception | N’autorisent pas implicitement une fonctionnalité ni une implémentation |
| **Références normatives courantes** | Fonctionnement attendu, règles métier, interactions, paramètres validés, contrats spécialisés | **Autorité normative courante** (point d’entrée = référentiel permanent) | Systématique avant développement ou qualification | Ne prouvent pas la conformité du code ; les évolutions marquées « à réaliser » ne sont pas présumées implémentées |
| **Ingénierie** | Référentiel universel, règles propres à Inventory, procédures spécialisées (tests, Android/ADB) | Règles opérationnelles d’intervention | Avant modification, test ou installation | Ne définissent pas les exigences produit |
| **Développement courant** | Mandat actif, arbitrages ouverts (`OUV-*`, `Q5`, `Q6`, `X2`, `X3`), périmètres en cours | Autorise l’intervention ciblée du mandat | Pendant le mandat | Ne remplace pas silencieusement les acquis hors périmètre |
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
| [`Inventory-V5-Blueprint.md`](Inventory-V5-Blueprint.md) | **Expérimental ou prospectif** | Vision V5 (acquisition documentaire numérique, Analyse) ; principes computationnels et informationnels au §12 bis (V5-REF-04 ; mesure stricte V5-REF-04-C1) ; Analyse, espace à arborescence propre, et réception documentaire externe validées (V5-REF-05-C1) ; identité et position communes des biens, conception fonctionnelle close sans arbitrage résiduel (V5-REF-06-C1). Hors périmètre courant tant que non mandaté |
| [`projet-pilote/Inventory-Pilot-Collective-Kitchen.md`](projet-pilote/Inventory-Pilot-Collective-Kitchen.md) | **Expérimental ou prospectif** | Cas d’usage prospectif en cuisine collective. Aucune exigence logicielle |

### 4.5 Archives historiques (racine `docs/` et sous-dossiers)

Voir [`INDEX-ARCHIVES.md`](INDEX-ARCHIVES.md) pour les notices détaillées, les dispositions remplacées et les successeurs :

- [`Inventory-v3.md`](Inventory-v3.md) (**Partiellement obsolète** — clôture V3 ; successeur : référentiel permanent)
- [`Inventory-v2.md`](Inventory-v2.md) (**Historique pertinent** — clôture V2)
- [`Inventory-resume-avancement-v1-v4.md`](Inventory-resume-avancement-v1-v4.md) (**Historique pertinent** — instantané technique à `2.0.0+6131`)
- [`blueprint.md`](blueprint.md), [`road-sheet-v1.md`](road-sheet-v1.md), [`essential-doc.md`](essential-doc.md), `raodmap-v1/` (**Entièrement remplacés** — origine V1)
- `Maquette d’interface de Inventory.png` (**Historique pertinent** — artefact visuel initial)
- `rapport-v1/` (38 rapports), `rapport-v2/` (45), `rapport-v3/` (44), `rapport-v4/` (127), `rapport-v5/` (28 recherches/expérimentations V5-00 à V5-02 et V5-01-C1 à C21 dont C12-R, 11 rapports de référence V5-REF-01 audit rétrospectif, V5-REF-02 conservation, V5-REF-02-C1 sécurisation et sauvegarde chiffrée vérifiée, V5-REF-03 qualification matérielle Windows, V5-REF-04 vision computationnelle et informationnelle, V5-REF-04-C1 requalification métrique stricte, V5-REF-05 conception initiale du cinquième espace, V5-REF-05-C1 consolidation d'Analyse, V5-REF-05-C2 arbitrages finaux d'Analyse, V5-REF-06 versionnement et publication et V5-REF-06-C1 harmonisation structurelle et clôture fonctionnelle d'Analyse, 1 rapport V4 rangé là `verification-consolidation-composantes-v4.md` ; point d’entrée du patrimoine expérimental : [`rapport-v5/README.md`](rapport-v5/README.md), statut recherche sans autorité normative) + leurs dossiers d’annexes `_*/`.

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

## 6. Cycle courant — Inventory 4.1

**Ouvert par :** V4-REF-08 (17 décembre 2026), ouverture documentaire uniquement. **État :** ouvert, non réceptionné.

### 6.1 Finalité

Faire mûrir le patrimoine existant d’Inventory : consolider, faire converger, rendre cohérent, restaurer, qualifier et pérenniser ce qui a été décidé, sans élargir le produit.

### 6.2 Périmètre

- **Consolidation et convergence :** aligner l’implémentation sur le référentiel permanent, en priorité les divergences de l’Annexe A.
- **Cohérence :** mutualisation effective du socle arborescent et des parcours complémentaires entre espaces.
- **Restauration :** rétablir les acquis approuvés dont l’implémentation est absente, inaccessible ou régressée, sans annuler les acquis ultérieurs.
- **Intégration des évolutions déjà approuvées restant à réaliser :**
  - compactage `A › B › C` dans Biens, Stock et À acheter (`ARB-05`, `ARB-16`) — réalisé par V4-REF-14, réception attendue ;
  - conservation du titre, de l’icône et du compteur au déploiement dans À acheter (`ARB-06`, remplace `RET-18`) — réalisé par V4-REF-14, réception attendue ;
  - activation et configuration du rappel depuis la fiche Action (`FIC-04`).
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

**Livré (V4-REF-09) :** [rapport](rapport-v4/v4-ref-09-qualification-cumulative-patrimoine.md), [matrice](rapport-v4/_v4-ref-09/matrice-qualification.md), [registre des divergences `D09-nn`](rapport-v4/_v4-ref-09/registre-divergences.md), [préparation V4-REF-10](rapport-v4/_v4-ref-09/synthese-preparation-v4-ref-10.md). Qualification par inspection de code ; aucune observation sur appareil.

**Livré (V4-REF-09-C1) :** [rapport](rapport-v4/v4-ref-09-c1-complement-qualification-physique-etat-initial.md), [preuves physiques](rapport-v4/_v4-ref-09/c1-preuves/journal-observations.md) ; compléments dans la matrice, le registre (D09-34, condition E-01) et la préparation (§0, ordre approuvé). Correspondance sources/appareil établie (14199) ; observation physique partielle (Biens) ; clôture de l’état initial non proposée.

**Livré (V4-REF-10) :** [rapport](rapport-v4/v4-ref-10-securisation-perennisation-patrimoine.md). Patrimoine V4-REF-05 à 09-C1 versionné et publié ; principes de constitution progressive, d’autonomie des espaces et de complémentarité des parcours intégrés dans [Philosophy](inventory-documents-directeurs/Inventory-Philosophy.md) et [UX-Principles §2 ter](inventory-documents-directeurs/Inventory-UX-Principles.md) ; sorties de qualification isolées ([`testing.md`](testing.md) §7) ; procédure `versionCode` actualisée ([`dev-adb.md`](dev-adb.md)) ; suivi D09-31, D09-32 et D09-33 dans le [registre](rapport-v4/_v4-ref-09/registre-divergences.md). Aucune modification applicative ; aucune intervention sur l’appareil.

**Livré (V4-REF-10-C1) :** [rapport](rapport-v4/v4-ref-10-c1-cloture-arbitrages-conservation-interoperabilite.md). Point d’entrée Copilot rétabli, autorité commune et cinq aides UX conservées par dérogation ciblée à V4-REF-04 (§4.3) ; les deux arbitrages de V4-REF-10 sont clos.

**Livré (V4-REF-11) :** [rapport](rapport-v4/v4-ref-11-integrite-continuite-planification-rappels.md). D09-04, D09-05 et D09-06 corrigées dans le moteur (tests ciblés, suite 260 / 4 / 0), version 14200 installée cumulativement et planification qualifiée sur appareil. D09-34 et E-01 restent ouverts, et la délivrance réelle n’est pas encore observée. Nouveau constat D09-35. Suivis dans le registre, la matrice et la synthèse. Code non commité (autorisation attendue).

**Livré (V4-REF-12) :** [rapport](rapport-v4/v4-ref-12-consultation-interaction-notifications.md). D09-07 corrigée (`_openActionFicheFromBell`, tests ciblés + simulation `14201`) ; D09-08 nuancée par journaux `14200` (`BAL_ALLOW_VISIBLE_WINDOW`), correction `PendingIntent.getActivity` conservée ; cohérence graphique des surfaces natives (`ReminderSnoozeActivity`, `ReminderOverlayBanner`) alignée sur `HarmonyLaunchCache.chrome` (harmonie sombre `nocturne`). Délivrance D09-34 du 18 déc. observée (`window=0`). Suite complète : 262 / 4 / 0. Version `14201` installée cumulativement. Consolidé sur `origin/main` (`bd9a80c`, `8df12b9`).

**Livré (V4-REF-13) :** [rapport](rapport-v4/v4-ref-13-consolidation-sessions-interaction-brouillons.md). Consolidation Git préalable de REF-11 (`f9b8f69`) et REF-12 (`bd9a80c`, `8df12b9`) publiée sur `origin/main`. Corrections D09-10, D09-12, D09-13, D09-15, D09-19, D09-35 et réserve REF-12 appliquées ; arbitrage documentaire contenu adaptatif consigné. Suite complète : 262 / 4 / 0. Version `14202` compilée et installée cumulativement. Code REF-13 non commité (autorisation attendue).

**Livré (V4-REF-13-C1) :** [rapport](rapport-v4/v4-ref-13-c1-achevement-qualification-convergence-interactionnelle.md). Convergence des lignes de saisie (`TreeQuickEntryRow`), protection des brouillons modifiés (révélation et focus), tap dans le vide (`TreeEmptySpaceTap`), `reload` non destructif. Suite complète `278 / 4 / 0`. Version `14203` installée cumulativement. Qualification physique partielle : D09-18 observée dans Biens et géométrie du ✓ (D09-15) ; brouillons et notifications non qualifiés physiquement (triple tap hors de portée de l'outil ; notification réservée au propriétaire). Aucun commit.

**Livré (V4-REF-14) :** [rapport](rapport-v4/v4-ref-14-convergence-structurelle-arborescences-compactage.md). D09-01 (compactage mutualisé dans le socle, quatre espaces) et D09-02 (`toBuyIconOnly` retiré) réalisés ; réserves C1 traitées (brouillon masqué révélé, renommage effacé protégé) ; libellés de balayage harmonisés (Renommer, Supprimer). Suite complète `288 / 4 / 0`. Version `14204` installée cumulativement ; compactage observé sur appareil dans Biens, Stock et À acheter. Nouvel arbitrage `OUV-10`. Aucun commit.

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
