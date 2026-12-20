# V4-REF-09 — Synthèse de préparation de V4-REF-10

**Statut :** proposition d’ingénierie soumise au propriétaire. **Ce document n’autorise aucun développement.** L’ordre, le périmètre et les arbitrages de V4-REF-10 relèvent d’un mandat explicite.  
**Sources :** [registre des divergences](registre-divergences.md) et [matrice](matrice-qualification.md).

## 0. Actualisation V4-REF-09-C1 — Ordre de consolidation approuvé

**Statut :** le propriétaire a approuvé l’ordre de consolidation (mandat V4-REF-09-C1, §3.7). **Il remplace l’ordre proposé au §2** pour les cinq premières interventions. Le §2 est conservé pour la traçabilité et pour les interventions qui suivent la cinquième. Cette actualisation n’autorise aucune réalisation.

| # | Intervention | Constats confirmés (état C1) | Dépendances | Prérequis | Arbitrages et autorisations |
|---|---|---|---|---|---|
| 1 | **Complément de qualification REF-09** (V4-REF-09-C1) | Correspondance sources / appareil établie (14199, empreinte identique). Confirmés : D09-16, D09-18, D09-19 (comportement). Partiellement qualifiés : D09-15, D09-08. Nouveau constat : D09-34 | — | — | **Ouvert.** Restent non qualifiés : D09-04 à 07, D09-10, D09-12, D09-13, D09-17 et R-01 à R-06 (voir le rapport C1, §11) |
| 2 | **Sécurisation du patrimoine documentaire et technique** | Références V4-REF-05 à 09-C1 **non versionnées**, dont le référentiel fonctionnel, `INDEX.md` et `inventory-project.mdc`. Fichiers de travail `tool/_ref06*` non suivis. Tests qui écrivent dans des preuves historiques (D09-33). Convention `versionCode` réelle non documentée (D09-31). Empreinte de l’APK de référence relevée (C1) | Aucune, indépendante du code applicatif | Mandat autorisant commit et push (V4-REF-04 : commits séparés par domaine) | Statut des fichiers `tool/_ref06*` (conserver, archiver ou ignorer) ; convention `versionCode` (D09-31) ; autorisation de modifier les tests si D09-33 en fait partie |
| 3 | **Intégrité des rappels** | Cause commune du groupe B démontrée par lecture (D09-04 à 06), non observée. D09-34 observé (absence de planification) ; cause non établie | 2 (patrimoine sécurisé avant toute modification du code) | **Qualification physique de D09-04 et D09-34** : objectif temporaire, journal et lecture du magasin natif. Elle exige une autorisation d’écriture sur un bien temporaire | Autorisation d’un jeu de qualification temporaire (le §3.5 du mandat C1 interdit l’écriture sans autorisation) ; OUV-08 si le titre personnalisé entre dans le périmètre ; Q5 (désactivation) |
| 4 | **Parcours des notifications** | D09-07 démontré par lecture, non observé. D09-08 : prémisses complétées (« Reporter » est le plus exposé) | 3 (une notification orpheline doit être traitée avant de router vers une fiche) | **Notification réelle** sur l’appareil, avec logcat, pour D09-07 et D09-08. Condition E-01 : restriction d’arrière-plan et alarme exacte refusée, à lever par le propriétaire si la délivrance doit être qualifiée | Q5 (report dans l’application) ; décision sur E-01 (réglage de l’appareil) |
| 5 | **Convergence interactionnelle** | Confirmés : D09-16 (mineure), D09-18, D09-19 (comportement). D09-15 : position confirmée. D09-10 à 13 et D09-17 : non observés | 2 ; coordination avec les évolutions approuvées D09-01 et D09-02 (mêmes écrans) | Observation sans écriture d’Actions (D09-10, 13), de D09-17 et de R-05 ; autorisation pour D09-15 (réécriture à l’identique) et D09-12 | **D09-19** : protection du brouillon ou fermeture (TAC-09 §4 contre la matrice) ; X2 et OUV-05 pour D09-17 |

**Interventions préservées pour la suite du cycle 4.1** (ordre indicatif du §2, à confirmer) :
- évolutions approuvées (D09-02, puis D09-01, puis D09-03) ;
- corrections métier mineures (D09-09, 14, 20 à 22, 24) ;
- arbitrage D09-23 (OUV-09) ;
- actualisation normative (D09-26 à 31) ;
- dette (D09-25, D09-32).

**Blocages pour la clôture de l’état initial :**
- (a) autorisations d’écriture pour les qualifications des rappels et de la valorisation ;
- (b) disponibilité de l’appareil pour les observations sans écriture restantes ;
- (c) notification réelle, et décision sur E-01.

### 0 bis. Suivi V4-REF-10 (17 décembre 2026)

L’intervention 2 a été **réalisée par V4-REF-10** ([rapport](../v4-ref-10-securisation-perennisation-patrimoine.md)) : références V4-REF-05 à 09-C1 versionnées et publiées, D09-31, D09-32 (`test/`) et D09-33 levées, et suite de tests fiable (0 échec). La préparation de l’intervention 3 (intégrité des rappels) figure au §16 de ce rapport. Ses prérequis du tableau ci-dessus sont **inchangés** : qualification physique de D09-04 et D09-34 avec une autorisation d’écriture, et condition E-01. Le tableau ci-dessus reste l’état approuvé à C1.

### 0 ter. Suivi V4-REF-11 (17 décembre 2026)

L’intervention 3 a été **réalisée par V4-REF-11** pour la planification ([rapport](../v4-ref-11-integrite-continuite-planification-rappels.md)) :
- D09-04, D09-05 et D09-06 sont corrigées dans le moteur, testées et qualifiées sur l’appareil au niveau du magasin natif et des alarmes ; code non commité à la livraison ;
- D09-34 reste ouverte (cause non établie, hypothèse d’arrêt forcé infirmée) ;
- E-01 a changé hors mandat : restriction d’arrière-plan levée, alarme exacte toujours refusée.

**Reste à accomplir :**
- l’observation de la délivrance du 18 décembre (08:00-09:00) ;
- la délivrance d’une notification modifiée.

**Prérequis de l’intervention 4 :**
- délivrance réelle ;
- décision sur l’alarme exacte ;
- D09-35, nouveau constat d’affichage dans Actions, à rattacher.

## 1. Décisions préalables du propriétaire

Ces décisions conditionnent certaines interventions. Sans elles, l’intervention correspondante reste bloquée ou doit être limitée.

| Sujet | Question | Bloque |
|---|---|---|
| D09-19 | La valorisation doit-elle protéger le brouillon ouvert (TAC-09 §4) ou le fermer (matrice) ? | Étape 3 |
| D09-23 / OUV-09 | Comment traiter les acquisitions partielles successives vers Biens : suffixe, fusion ou refus expliqué ? | Correction ACH-03 |
| Q5 | Désactivation sans retrait et report dans l’application : décider, ou supprimer le code inatteignable | D09-25 ; périmètre de D09-03 et D09-08 |
| D09-26 à D09-29 | Quel texte fait foi : ICO-05, ACT-03, BIE-02 sur le 0 $, TAC-08/09 sur le $ | Étape 6 (actualisation normative) |
| X2, OUV-05 | Exclusivités de l’appui moyen pendant un renommage | D09-17 |
| D09-31 | Convention `versionCode` réelle | Installation de V4-REF-10 |

## 2. Ordre d’intervention proposé (V4-REF-09 ; remplacé pour les cinq premières interventions par le §0)

### Étape 0 — Qualification physique préalable
- **Contenu :** connecter l’appareil de référence ; relever le `versionCode` installé ; vérifier la correspondance avec `2.0.0+6196`, ou faire une installation cumulative `install -r`.
- **Observations à faire :**
  - D09-08 (logcat de la trampoline) ;
  - D09-15 (✓ de valorisation) ;
  - D09-16 (repli d’un ancêtre) ;
  - D09-04 (notification orpheline après passage à « Aucun ») ;
  - réserves P de la matrice.
- **Justification :** trois divergences reposent sur une cause démontrée par lecture, mais non observée. D09-08 et D09-16 sont des hypothèses. Corriger sans observer exposerait à traiter un symptôme supposé.
- **Contraintes :** aucune donnée modifiée ; Inventory seul ; aucune vidéo.

### Étape 1 — Intégrité de la planification des rappels (groupe B : D09-04, D09-05, D09-06)
- **Justification :** c’est le seul défaut qui touche l’intégrité de l’état externe (alarmes Android). Un point de correction unique couvre les trois cas : faire émettre une `ReminderScheduleRequest` par `_syncObjectiveActions` et `updateAndOptionallyMove`, sur le modèle de `deleteAction`.
- **Préalable à :** D09-03, qui ajoutera un autre écrivain de rappel.
- **Risque :** faible. La logique est confinée au moteur et testable par le canal simulé existant.

### Étape 2 — Parcours notification (groupe C : D09-07, D09-08)
- **Justification :** parcours essentiel des rappels (NAV-03, RAP-07). La correction partage la chaîne Kotlin → `MainNavigationScreen` → Actions. D09-08 doit être tranché par l’observation de l’étape 0 avant d’y toucher.
- **Réutilisation :** l’ouverture de fiche existe déjà (cloche → fiche → `markActionSheetConsulted`). Il faut router vers elle, sans créer de second chemin.
- **Point d’attention :** le cas où la feuille n’est pas visible doit ouvrir la fiche directement.

### Étape 3 — Session commune (groupes D et E)
**3a.** D09-15, ✓ de valorisation. Correction isolée de mise en page, sur le modèle de `ReminderIntervalEditTrailing`. Elle peut précéder le reste.

**3b.** D09-10 et D09-11, puis D09-12 et D09-13 : intégration de l’hôte Actions.
- Mutualiser la ligne de création et la synchronisation du brouillon.
- Le même mouvement résout X3 et NAV-02 pour Actions et supprime la duplication X13.

**3c.** D09-16 (si confirmé à l’étape 0), D09-17 (après X2/OUV-05) et D09-18.

- **Justification :** réduire la duplication avant l’étape 4 évite de mutualiser le compactage sur un hôte Actions encore divergent.
- **Vérifications :** les quatre espaces, à chaque modification du socle (`inventory-project.mdc` §3).

### Étape 4 — Évolutions approuvées (groupe A)
**4a.** D09-02 : retrait de `toBuyIconOnly`. Changement simple, préalable au compactage d’À acheter.

**4b.** D09-01 : extraction du compactage vers `lib/app/tree/` et application aux trois espaces de `InventoryTreeScreen`.
- **Risques :**
  - ancrage Y ;
  - compteurs ;
  - triple clic, sous-ligne et balayage sur une ligne composée ;
  - stabilité de la géométrie.
- Actions doit rester inchangé (non-régression ARB-17 et ACT-06).

**4c.** D09-03 : activation du rappel dans la fiche.
- **Prérequis :** l’étape 1 et D09-22 (atomicité de la fiche) ; la décision Q5 si la désactivation entre dans le périmètre.

### Étape 5 — Corrections métier mineures
- **Contenu :** D09-09 (après confirmation de l’intention), D09-14, D09-20, D09-21, D09-24 ; réserves R-01 à R-05 selon décision.
- **Justification :** contournements possibles ; aucune dépendance bloquante.

### Étape 6 — Actualisation normative
- **Contenu :** D09-26 à D09-31 selon les décisions de la section 1.
- **Modalités :** section 21 et annexe A du référentiel, contrat Actions, `dev-adb.md`.
- **Justification :** sans changement de code, sauf décision contraire.

### Étape 7 — Dette de qualification
- **Contenu :** D09-32 (tests périmés), D09-33 (tests qui écrivent dans `docs/`) et D09-25 (code mort, après Q5).
- **Justification :** une suite fiable conditionne la non-régression des étapes 1 à 4. On peut donc envisager de faire D09-32 et D09-33 **en tête** de V4-REF-10 si le mandat autorise la modification des tests.

## 3. Interdépendances à surveiller

| Interventions | Risque en cas de traitement indépendant |
|---|---|
| D09-01, D09-02, D09-10, D09-11 | Même écran (`inventory_tree_screen.dart`, `actions_tree_screen.dart`) et même socle : conflits de fusion et régression de géométrie |
| D09-03 et groupe B | Deux écrivains de rappel ; l’activation par la fiche hériterait du défaut de réconciliation |
| D09-07 et D09-04 | Une notification orpheline routée vers une fiche inexistante doit être gérée |
| D09-25 et Q5 | Supprimer le code avant l’arbitrage préjugerait de la décision |

## 4. Hors périmètre de cette préparation
Aucune fonctionnalité nouvelle, aucun changement de version, de schéma ou de format de sauvegarde n’est nécessaire pour les étapes 1 à 5. Si une décision de la section 1 en imposait un, le mandat de V4-REF-10 devrait l’autoriser explicitement.
