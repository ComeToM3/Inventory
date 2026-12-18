# V4-REF-06-C1 — Analyse de résolution normative des contradictions et extraction des comportements RAP

**Date :** 17 décembre 2026
**Mandat :** `V4-REF-06-C1` (sous-analyse : contradictions ARB-05/06/07, ACH-02, BIE-03/REL-02, TAC-07, FIC-04, OBJ-01, A1–A5 + comportements RAP détaillés)
**Nature :** analyse documentaire + lecture statique du code. **Aucun fichier du dépôt n'a été modifié** (le seul fichier écrit est celui-ci, dans le magasin de l'agent).
**Dépôt examiné :** `HEAD 5379791`. Des fichiers non suivis préexistent ou apparaissent en parallèle (`docs/rapport-v4/v4-ref-06-c1-*.md`, `docs/rapport-v4/_v4-ref-06-c1/`, `tool/_ref06c1_*`) : chantier REF-06-C1 parallèle, lu en lecture seule, **non touché**.

---

## 0. Méthode, légende, limites

### 0.1 Règle de succession appliquée
Rang d'autorité (référentiel REF-06 « Autorité et succession ») : 1 décision utilisateur explicite · 2 contrats courants (`docs/v4-contrats-actions-rappels.md`) · 3 blueprint (`docs/invetory-v4.md` Partie I) · 4 documents directeurs · 5 rapport de mandat le plus récent applicable · 6 code (implémentation, jamais norme automatique).
Une décision ultérieure ne remplace que son périmètre explicite. Absence dans le code ≠ retrait volontaire.
**Ordre chronologique** : date du rapport, puis `versionCode` (ex. V4-08-C1 `8130` < V4-08-C2 `8131`) lorsque deux rapports portent la même date.

### 0.2 Légende des statuts
| Statut | Sens |
|---|---|
| **EN VIGUEUR (déterminé)** | décision courante établie par preuves citées |
| **EN VIGUEUR + ratification de forme** | décision courante établie, mais aucune décision écrite ne retire explicitement l'ancienne ; confirmation de pure forme proposée |
| **ARBITRAGE OUVERT** | décision non déterminable sans arbitrage du propriétaire ; formulation à soumettre au §6 |
| **Dette éditoriale** | document/contrat en retard sur une décision déjà en vigueur : correction documentaire, pas arbitrage produit |

Niveaux de preuve utilisés : *lu (document)* · *lu (code statique)* · *image archivée consultée* (capture d'un rapport, pas d'observation nouvelle). **Rien dans ce document n'est testé, compilé, installé ni observé sur appareil par moi.**

### 0.3 Corpus effectivement lu
**Lus en entier :** `v4-ref-06-constitution-referentiel-fonctionnel.md` ; `Inventory-Referentiel-Fonctionnel-Permanent.md` ; `Inventory-UX-Principles.md` ; `v4-contrats-actions-rappels.md` ; `invetory-v4.md` (Partie I et II) ; `v4-ux-04` ; `v4-08-hierarchie-visuelle-emplacements` ; `v4-08-c1` ; `v4-08-c2` ; `v4-11` ; `v4-11-c1` ; `v4-11-c2` ; `v4-12-compteurs-arborescents-harmonisation-sous-lignes` ; `v4-12-consolidation-…-rappels` ; `v4-03-c3` ; `v4-05-c1` ; `v4-05-c3-arbitrages` ; `v4-05-c4` ; `v4-05-c5` ; `v4-05-c6` ; `v4-05-c7` ; `v4-13` ; `v4-15-c1` ; `v4-16-ajustements` ; `v4-act-02` ; `v4-act-04` ; `v4-act-06` ; `v4-act-07` ; `v4-rap-01-aud-01` ; `v4-rap-01` (consolidation) + `C1…C6` ; `v4-rap-02` ; `v4-rap-04` (consolidation) + `C1…C8`.
**Lus partiellement :** `v4-act-01` (§1 complet + lignes ciblées) ; `v4-act-03`, `v4-act-05` (extraits ciblés) ; V3-06-B / V3-06-D (lignes « compteur ») ; `v4-ref-05` (extraits) ; `v4-ref-06-c1-exhaustivite…` et `tool/_ref06c1_enrichments.md` (brouillon parallèle, extraits ciblés pour §4).
**Non lus (limite à connaître) :** `v4-rap-03*` (conception, C1, R01, R02), `v4-12-aud-01`, `v4-14-*`, `v4-17`, rapports V1/V2 et la majorité des rapports V3 (recherche ciblée « compteur », « (n) » seulement).
**Code lu (lecture seule) :** `lib/app/actions/actions_tree_screen.dart` (zones path/compteurs/rappel/swipe), `actions_tree_controller.dart`, `action_creation_screen.dart`, `action_notes_editor.dart`, `inventory_tree_screen.dart` (compteurs, icon-only, rappels nœud), `inventory_tree_controller.dart`, `inventory_inline_sheet.dart`, `reminders/bell_reminders_sheet.dart` (zones Vu/Consulter/sections), `reminders/reminder_config_panel.dart` (usages), `tree/tree_gesture_policy.dart`, `app_strings.dart`, `core/domain/{reminder_models,reminder_policy,action_notes}.dart`, `inventory_engine.dart` (objectifs, rappels, cloche).

---

## 1. Synthèse

| # | Sujet | Verdict | Détail |
|---|---|---|---|
| 1 | ARB-05 exclusivité compactage chemins Actions | **EN VIGUEUR (déterminé)** | Path `A › B › C` = Actions uniquement ; entrée REF-06 **incomplète** (règles V4-11-C1/ACT-04 à intégrer) ; ordre V4-08-C1 → C2 établi par `versionCode` |
| 2 | ARB-06 / ACH-02 icon-only À acheter | **EN VIGUEUR (déterminé) + ARBITRAGE OUVERT recommandé (Q1)** | La particularité est décidée (V4-08-C2) mais V4-12 a retiré le seul accès textuel au titre masqué → effet non examiné par UX-04/REF-06 |
| 3 | ARB-07 compteurs | **EN VIGUEUR (déterminé)** | V4-12 remplace V4-08 (explicite). Règles complètes extraites (§2.3). Interaction avec icon-only à noter (Q1) |
| 4 | BIE-03 / REL-02 objectif | **Mixte** : objectif→Aucun et retrait manuel = EN VIGUEUR ; **changement d'objectif = in-place (V4-13) contre texte contrat §3.4 → ARBITRAGE OUVERT de ratification (Q2)** | code + tests = in-place ; contrat approuvé dit « retirer » ; `v4-act-01 §1.7` signale l'écart sans le résoudre |
| 5 | TAC-07 cycle vs roulette | **EN VIGUEUR + ratification de forme (Q3)** | Le tap sur `N🔔` ouvre la **roulette 1–90 j** (RAP-01) ; le cycle 1→3→7→14→30 est **abandonné de fait** (code mort) — REF-06 §TAC-07 et le brouillon REF-06-C1 sont **faux** sur ce point |
| 6 | FIC-04 accessibilité config temporelle | **EN VIGUEUR (condition d'affichage) + ARBITRAGES OUVERTS (Q4, Q5)** | Sections fiche visibles seulement si rappel existant (V4-05-C5, code). **Nouveau :** désactivation et report *in-app* sans surface atteignable ; source « C7 » mal citée |
| 7 | OBJ-01 précisions individuelles | **EN VIGUEUR (déterminé)** ; **réserves techniques (Q6)** | V4-15-C1 remplace « texte libre » (V4-05-C3 §2.5). Le code transforme/tronque silencieusement dans 3 cas |
| 8 | A1–A5 | A1–A4 = **dettes éditoriales** (A1/A2/A3 plus étendues que décrit) ; A5 = **ARBITRAGE OUVERT (Q4)** | cf. §3 |

**Constats transverses nouveaux** (§3.2) : 8 contradictions/dérives complémentaires, dont 2 à fort impact (Reporter/désactivation non atteignables en UI ; cycle rapide mort).

---

## 2. Analyses par sujet

### 2.1 ARB-05 — Exclusivité du compactage des chemins (Actions)

#### Décisions concurrentes (chronologie)
| Date / build | Source | Énoncé | Portée |
|---|---|---|---|
| 5 déc. | `v4-03-c3` §7, §9 | Actions : spécialisations restantes limitées à projection, roulette, no-drag ; **aucun chemin** | historique |
| 7 déc. | `v4-08-hierarchie…` §2 | Options A (hauteur), **B (ancêtres icône seule)**, C (chemin compact) **soumises à arbitrage**, reco technique : A d'abord | analytique, non décisionnel |
| 7 déc. `8130` | `v4-08-c1` §1 | Actions : « Ancêtres structurels dépliés (≥ 2) → **une ligne chemin** » ; « Choix retenu vs icônes-only » ; Stock/À acheter : « Pas de condensation chemin / **icônes-only (réservée à Actions)** » ; tap/`+` sur le chemin = nœud le plus profond | décision de mandat |
| 7 déc. `8131` | `v4-08-c2` §2 | Biens/Stock : lignes compactes ; **À acheter : ancêtres dépliés = icônes seules** ; Actions : chemin dynamique, **chaque segment cliquable → représentation normale ; interaction ailleurs → recondensation** | remplace C1 sur la répartition (C1 réservait l'icon-only à Actions) |
| 11 déc. | `v4-11` §2.3 | `_canCondense` faux si le sous-arbre contient des feuilles d'action | remplacé par C1 |
| 11 déc. `8136` | `v4-11-c1` §1–2 | Compactage **local, matériel uniquement** ; éligibilité = structurel, sans action directe, hors segment révélé ; « stand-alone » si emplacement déplié montre un enfant non-emplacement ou plusieurs enfants ; **aucune dépendance aux `ActionsLeafRow`** | remplace V4-11 §2.3 |
| 14 déc. | `v4-act-04` §2.3, §3 | `_isPathEligible` refuse les nœuds qui **hébergent** des feuilles ; projection sous le parent du bien | complète |
| 14 déc. | `v4-act-02`/`v4-act-06` §4 | `+` de ligne/chemin retiré ; plus de triple clic emplacement→roulette | remplace C1 « tap/`+` sur le chemin » |
| 16 déc. | `v4-ux-04` §1, §4, §6.1–6.2 | Compactage chemin : Biens **non**, Stock **non**, À acheter **icônes**, Actions `_PathSlot` ; divergences « justifiées » ; `nestBoost = nodes.length − 1` | confirme |

#### Décision en vigueur — **déterminée**
1. **Exclusivité** : le chemin condensé `A › B › C` n'existe **que dans l'espace Actions**. Preuves : `v4-08-c1` §1 (Stock/À acheter « pas de condensation chemin »), `v4-08-c2` §2, `v4-ux-04` §1 (matrice) + §6.1–6.2 + §4, `v4-ref-05` (particularités attendues). Matrice REF-06 « Path : N/N/N/S » conforme.
2. **Contradiction C1↔C2 résolue** : C1 écrit « icônes-only réservée à Actions » ; C2 (build suivant) répartit : chemin = Actions, icônes seules = À acheter. **C2 prévaut** (postérieur, explicite, repris par UX-04 D9/D10).
3. **Règles complètes** (non reprises dans REF-06 ARB-05, à intégrer — confirmées par lecture du code `actions_tree_screen.dart:910-1000`) :
   - R1. Un segment doit être *structurel* (emplacement, bien-contenant ou racine permanente).
   - R2. Un nœud qui **héberge** des feuilles d'action reste sur sa propre ligne (ACT-04 §2.3).
   - R3. Un segment révélé (`_pathRevealId`) sort de la chaîne.
   - R4. **Stand-alone** : un nœud *déplié* qui affiche déjà un enfant item/contenant, une feuille d'action ou plusieurs enfants emplacement quitte la chaîne ; ses ancêtres restent condensables.
   - R5. Une chaîne n'existe que si **≥ 2** segments consécutifs contigus en profondeur ; un emplacement isolé reste une ligne compacte.
   - R6. Chaque segment est un contrôle : tap = révélation temporaire (ancrage Y conservé) ; toute interaction ailleurs (`_clearPathRevealUnless`) recondense.
   - R7. Segments portent leur compteur `Nom (N)` (cf. ARB-07) ; **pas de `+`**, pas de balayage, pas de drag sur le chemin ; Zone C réservée vide (UX-04 D3).
   - R8. Compactage **indépendant** des feuilles d'action et de la révélation `_actionsRevealed` (V4-11-C1 §2.3).
   - R9. Peinture : `nestBoost = nodes.length − 1` pour que les territoires ne soient pas ignorés (`nestLevel == 0` non peint).
4. **Divergence assumée vs UX §2 bis** : le mécanisme est privé à `actions_tree_screen.dart` (extension `_condenseActionsSlots`/`_PathSlot`), non mutualisé dans `lib/app/tree/`. UX-04 §6 la qualifie de divergence métier justifiée (projection). **Réserve non bloquante** (ingénierie §4.1) ; pas d'arbitrage requis.

**Écart documentaire :** ARB-05 REF-06 (« éligibles fusionnés ; tap segment → révélation ») ne porte ni R2–R8, ni l'ordre de succession ; `v4-08-c1` « tap/`+` sur le chemin » est périmé.

**Statut : EN VIGUEUR (déterminé). Aucun arbitrage.**

---

### 2.2 ARB-06 / ACH-02 — Ancêtres icône seule (À acheter)

#### Décisions concurrentes
| Date / build | Source | Énoncé |
|---|---|---|
| 7 déc. | `v4-08-hierarchie…` §1.1 / §2-B | (n) et total passent en **sous-ligne info** (`chemin · (n) · total $`) ; option B « icône seule, **titre au medium-press/info** ; accessibilité (label sémantique obligatoire) » **à arbitrer** |
| 7 déc. `8130` | `v4-08-c1` | icônes-only **réservées à Actions**, pas pour À acheter |
| 7 déc. `8131` | `v4-08-c2` §2 | **À acheter : ancêtres dépliés = icônes seules (titre en sémantique)** ; besoins d'achat en lignes normales ; police 15 rétablie |
| 11 déc. | `v4-12` §2.3 | **retire** le chemin de la sous-ligne ; compteur passe au titre ; sous-ligne = objectif/image/doc (+ total sous-arbre) |
| 16 déc. | `v4-ux-04` D9, §6.1 | À acheter titres masqués si structure dépliée = **C, préservé** |
| 17 déc. | `v4-ref-06` §9 | anomalie signalée « disparition emplacements À acheter » → « Conforme V4-08-C2 : icon-only masque titres, pas les nœuds » |

#### Décision en vigueur — **déterminée (documentairement)**
- Règle : `space == to_buy && type.canContain && expanded` ⇒ titre non rendu (`SizedBox.shrink`), nœud présent, enfants visibles, label a11y conservé (`inventory_tree_screen.dart:2208-2209, 2335-2345`).
- La particularité est décidée par mandat (V4-08-C2) et confirmée (UX-04 D9, `v4-ref-05`). Nœud ≠ disparu : exact.

#### Contradiction **non détectée** par REF-06/UX-04 (à signaler)
- V4-08 (option B) et V4-08-C2 supposaient une **voie de lecture du titre** « à la consultation » ; V4-12 §2.3 a supprimé du `InventoryInlineSheet` le chemin et le compteur (doc du widget : « Emplacement is not repeated here — the tree already expresses it (V4-12). Child counts live on the main title »).
- Résultat (lecture statique) : pour un ancêtre À acheter **déplié**, ni le **nom**, ni le **`(N)`** ne sont plus visibles ; il ne subsiste que l'icône et le label sémantique. Le titre n'est lisible qu'en **repliant** le nœud (ou via la recherche).
- Preuve visuelle archivée : `_v4-08-c2/03-a-acheter.png` et `_v4-ux-04/mineral-acheter.png` montrent des lignes d'ancêtres sans texte (racine « Inventaire » = icône seule + `+`). *Image archivée consultée.*
- Le signalement utilisateur « disparition emplacements À acheter » (REF-06 §9) est donc **reproductible en lecture** comme défaut d'affordance, même si le nœud n'est pas supprimé.

**Statut : décision particularité = EN VIGUEUR ; sa recevabilité après V4-12 = ARBITRAGE OUVERT (Q1).**

---

### 2.3 ARB-07 — Compteurs de contenu `(n)`

Note de vocabulaire : « compteur » désigne trois choses dans le dépôt : (1) compteur d'enfants `(N)` — **seul objet d'ARB-07** ; (2) nombre de slots de balayage (`leadingSwipeCount`/`trailingSwipeCount`, V3-06-I) ; (3) compteur de taps (triple clic, V3-03-A). Les rapports V3-06 pertinents sont **V3-06-B** (« compteur `Inventaire (5)` ») et **V3-06-D** (« `Inventaire (0)` / `(2)` »).

#### Chronologie
| Date | Source | Règle |
|---|---|---|
| V3 (nov.) | `v3-06-b` l.87-89 ; `v3-06-d-restauration` l.46-48 | Titre `Inventaire (N)` (Biens 5, Stock 0, À acheter 2) ; N = enfants **chargés** (`loadedChildCount`) |
| 5 déc. | `v4-05-c3-grammaire` l.33-35 | `(N)` + total $ sur la **ligne principale** (racine, emplacement, bien-contenant) — analyse |
| 7 déc. | `v4-08-hierarchie…` §1.1 | `(n)` **retiré** de la ligne principale des **emplacements** → sous-ligne ; contenants-items **le gardent** |
| 7 déc. `8130` | `v4-08-c1` §1 | `(n)` + total hors ligne principale pour **contenants et emplacements** |
| 7 déc. `8131` | `v4-08-c2` §1 | `(n)` + total restent en sous-ligne |
| **11 déc. `8138`** | **`v4-12-compteurs` §2.1, §2.3** | **`Nom (N)` au titre pour emplacements/contenants (4 espaces)** ; N = enfants matériels **directs**, indépendamment de l'expansion ; `(0)` si vide ; exclut les Actions ; préchargement sans déplier ; compteur **retiré de la sous-ligne** |
| 16 déc. | `v4-ux-04` D7 | API unifiée `directChildCount` / `ensureDirectChildCounts` |
| — | code `inventory_hierarchy_step_selector.dart:128-130, 275` ; `inventory_tree_controller.dart:564-567` | le sélecteur pas-à-pas affiche aussi `(N)` |

#### Décision en vigueur — **déterminée** : V4-12 (11 déc.) remplace explicitement V4-05-C3/V4-08/V4-08-C1/C2 sur l'emplacement du compteur (« Compteur retiré de la sous-ligne (désormais au titre) »).

#### Règles complètes (à porter dans le référentiel — lues dans le code)
- **E1 Format :** `Nom (N)` via `AppStrings.contentCount` = `'($value)'` ; le nom stocké n'est pas modifié ; même style que le titre.
- **E2 Types :** uniquement `NodeType.canContain` (emplacement, bien-contenant ; racines permanentes = emplacements). Les items simples n'ont **pas** de compteur.
- **E3 Définition de N :** nombre d'enfants **matériels directs actifs** (`getChildren` : `status = active`) ; sont exclus : nœuds retirés, **Actions** (hors `getChildren`), et sous-arbres. Cas Biens racine : « À classer » vide est masqué donc non compté.
- **E4 Source :** `_children[nodeId].length` — N est **`null` (pas de compteur affiché) tant que les enfants ne sont pas chargés**, puis valeur dès le chargement, replié ou déplié.
- **E5 Chargement :** `ensureDirectChildCounts` est appelé pour les conteneurs **visibles** (Biens/Stock/À acheter : `visibleEntries` ; Actions : branches + segments de chemin) ; sans notification au démarrage, notification à l'arrivée des comptes.
- **E6 Rafraîchissement :** à chaque rechargement du parent après création/déplacement/retrait.
- **E7 Actions :** compteur = enfants **matériels de Biens** (indépendant de la projection) → peut **dépasser** le nombre de lignes visibles (biens non projetés) ; affiché aussi sur chaque **segment** d'un chemin condensé.
- **E8 À acheter icon-only :** titre **et** `(N)` non rendus visuellement ; le label sémantique garde `Nom (N)` (`inventory_tree_screen.dart:2242`).
- **E9 Sous-ligne :** ne répète ni chemin ni compteur ; contenu = objectif (si défini, jamais « Aucun»), icône image, icône document, total $ sous-arbre (contenants) ; vide autorisé.
- **E10 Sélecteur hiérarchique (FIC-02) :** réutilise le même libellé `Nom (N)` (`childCount`).
- **E11 Limite connue :** bref délai possible sur un contenant jamais chargé (`v4-12` §6).

**Écarts REF-06 ARB-07 :** entrée trop courte (E1–E3, E5–E10 absents) ; « null si non chargé » mentionné sans conséquence d'affichage ; l'interaction avec icon-only (E8) n'est pas mentionnée.

**Statut : EN VIGUEUR (déterminé). Aucun arbitrage propre ; E8 est rattaché à Q1.**

---

### 2.4 BIE-03 / REL-02 — Changement d'objectif et conservation de l'Action

#### Chronologie
| Date | Source | Énoncé |
|---|---|---|
| V4-02/03 | contrats §3.4 (**APPROUVÉ**) | Changement/retour à Aucun : **retirer** l'action de l'ancien objectif (cascade rappel), puis appliquer création du nouvel objectif. O1 (détacher/conserver) et O3 **écartés**. Retrait manuel : objectif conservé, pas de recréation |
| 11 déc. | `v4-13` §1–2.2, §6 | Constat : delete+create = **perte de notes / id / rappel**. Décision de mandat : **changement = actualisation in-place** (même `id`, notes conservées, titre/`origin` mis à jour) ; Objectif→Aucun = retrait ; retrait manuel non recréé. « **Écart documentaire :** contrats §3.4 décrivaient delete+recreate ; V4-13 impose l'actualisation in-place » |
| 14 déc. | `v4-act-01` §1.7 | Table d'écarts : « Contrats §3.4 (texte ancien) : Delete+recreate — Code : In-place depuis V4-13 » ; « à réaligner lors des mandats concernés » |
| 14 déc. | `v4-act-02` §1, §4 | « §3.4 inchangé sur le fond » ; « Hors découpage : réécriture de l'historique V4-03-C2 / V4-13 ». **Le texte §3.4 n'a pas été mis à jour.** |
| 17 déc. | code `_syncObjectiveActions` (`inventory_engine.dart:2318-2374`) ; `actions_engine_test.dart` l.82-195 | in-place implémenté (si une action d'ancien `origin` existe : mise à jour `origin`+titre, `id`/notes/rappel/flag conservés ; conflit sur le nouvel `origin` : suppression du doublon ; sinon création) |

#### Analyse
- **Objectif → Aucun** : retrait de l'action `objective_*` correspondante (suppression SQL, cascade rappel). Contrat §3.4 + V4-13 + code + test → **EN VIGUEUR (déterminé)**. (Note `v4-13` §6 : suppression *sans confirmation* même si l'action a été enrichie : conséquence assumée de la décision approuvée.)
- **Retrait manuel d'une action objectif** : objectif conservé, aucune recréation tant que l'objectif est inchangé → **EN VIGUEUR (déterminé)** (contrat §3.4 + V4-13 + test l.160-163).
- **Anti-doublon** : un `origin` objectif par bien ; une action manuelle « Réparer » ne bloque pas → inchangé.
- **Changement d'objectif (A→B)** : **conflit réel** entre le contrat approuvé (rang 2 : retirer puis créer) et V4-13 (mandat, rang 5, implémenté et testé). Différences observables : (a) `id` ; (b) notes ; (c) **rappel** : contrat « le rappel disparaît avec l'action » vs in-place = **le rappel survit** ; (d) indicateur fiche non consultée (`awaitingSheetConsultation`) conservé vs reposé ; (e) titre automatiquement renommé (« Vendre » → « Donner ») même si l'utilisateur l'avait personnalisé.
- Aucune pièce du dépôt ne prouve une **approbation explicite** de V4-13 sur la sémantique in-place, au-delà du mandat lui-même et de ACT-01/02 qui l'enregistrent sans trancher ; `v4-13` verdict = « réception utilisateur » (en attente). **Le brouillon REF-06-C1 écrit « V4-13 (réceptionné) » : non démontré.**
- Hiérarchie stricte → le texte du contrat l'emporte ; pratique + intention de V4-13 → in-place. Je ne tranche pas silencieusement.

**Statut : Aucun→/retrait manuel = EN VIGUEUR ; changement A→B = ARBITRAGE OUVERT de ratification (Q2).**
Écarts REF-06 : BIE-03 « changement retire l'ancienne » = suit le contrat périmé ; REL-02 « anti-doublon » exact ; la cascade rappel/notes n'est pas dite.

---

### 2.5 TAC-07 / RAP — Cycle de fréquence vs roulette

#### Chronologie
| Date | Source | Énoncé |
|---|---|---|
| 5 déc. | `v4-05-c3-arbitrages` §2.2 | `N🔔` = accès direct à la modification du rappel |
| 5 déc. | `v4-05-c4` §1 | tap → `openReminderEditor` → `ReminderConfigPanel` |
| 5 déc. | `v4-05-c5` §1 | tap `N🔔` = **cycle 1→3→7→14→30→1** (Stock, À acheter, Actions) ; panneau via balayage ; personnalisation en fiche (`ReminderDurationControl`) |
| 5 déc. | `v4-05-c6` | rappels **Actions uniquement** ; « UI Actions : cycle C5, balayage, fiche `ReminderDurationControl` préservés » |
| — | contrats §4.4 (« V4-05-C5/C6/C7 ») | cycle rapide arborescent ; balayage = activation 7 j sans panneau (source écrite unique, cf. §2.6) |
| 11 déc. | `v4-rap-01-aud-01` §3.1, §7 | **orientation** : « le cycle 1→3→7→14→30 est **remplacé** par la roulette sur la ligne principale » (non décision) ; D1–D4 à arbitrer |
| 11 déc. `8143` | `v4-rap-01` §1 | **réalisé** : tap `N🔔` ouvre `InventoryCompactRoulette` inline `1..90` j, ✓ en Zone C ; fiche = roulette 1–90 j + heure ; « (conformité D1–D4) » |
| 11 déc. `8145` | `v4-rap-01-c1` §1, §4 | ✓ à gauche de la colonne rappel, roulette dans la colonne, × à droite ; **arbre Actions et cloche** ; réception utilisateur = base de C1/C2/C3 |
| 12 déc. | `v4-15-c1` §1–2 | fiche : `ReminderIntervalDaysSelector` = roulette 1..90 (+legacy >90) ; `ReminderDurationControl` « conservé pour le panneau balayage » |
| 14 déc. | `v4-16` §2 | correction de la zone tactile du ✓ de `ReminderIntervalEditTrailing` dans l'arbre Actions |
| 15 déc. | `v4-rap-02` §1.2 | liste encore « cycle rapide intervalle, roulette 1–90 j » (diagnostic non normatif) |

Indice que l'arbitrage D1–D4 a bien eu lieu côté propriétaire : RAP-01 a livré **heures + minutes** (option différente de la recommandation d'AUD-01 « heures pleines »), puis C1–C3 ont itéré sur « observations de réception utilisateur ». Le texte de la décision D1–D4 elle-même n'est **pas** dans le dépôt (décision non consignée dans le dépôt) — d'où la « ratification de forme » ci-dessous.

#### Preuves en code (lecture statique)
- `actions_tree_screen.dart:401-410` : le tap trailing appelle `_startReminderIntervalEdit` → `openReminderEditor(..., isAction:true)` ; `:1450-1470` rend `ReminderIntervalEditTrailing` (✓/roulette/×) ou `ReminderFrequencyTrailing`.
- `cycleReminderInterval` (`inventory_engine.dart:2873`), `ReminderDefaults.quickCycleDays/nextQuickCycleDays` (`reminder_models.dart:131-141`) : **aucun appelant dans `lib/app`** ; seule `test/core/domain/reminder_quick_cycle_test.dart` les exerce.
- Résidu : `AppStrings.reminderCycleHint = 'Parcourir la fréquence'` (a11y du trailing) décrit un comportement **qui n'existe plus**.

#### Décision en vigueur
**Tap sur `N🔔` (Actions, rappel actif) = édition inline par roulette 1–90 j avec ✓/× explicites ; le cycle rapide est abandonné.** Preuves : `v4-rap-01` §1 + C1 §1, `v4-16` §2, code. Mais **aucun écrit ne retire explicitement le cycle** (AUD-01 = orientation ; RAP-01 ne le mentionne pas), et contrats §4.4, blueprint §7 (l. 246), `Inventory-resume-avancement` (l. 168, 288), REF-06 TAC-07 continuent de le décrire. Les « trois surfaces coexistent » du brouillon REF-06-C1 (FIC-05) ne reflètent **pas** le comportement.

**Statut : EN VIGUEUR + ratification de forme (Q3).** Conséquences si ratifié : retirer `cycleReminderInterval`/`quickCycleDays`/test/hint a11y ; réécrire contrats §4.4, blueprint §7, TAC-07, FIC-05.

---

### 2.6 FIC-04 — Accessibilité de la configuration temporelle

#### Sources réelles (corrections de citation)
- REF-06 FIC-04 cite « RAP-04-C7 ». **`v4-rap-04-c7` traite du diagnostic des capacités OS dans Paramètres** et ne dit rien de la config temporelle. Le « C7 » d'activation (« V4-05-C7 ») n'a **pas de rapport source** : `v4-05-c7` = palette + géométrie des traits. L'unique trace écrite est contrats §4.4 (« Activation arborescente (V4-05-C7) : balayage LTR → slot rappel active un rappel 7 jours (pas de dialogue ni panneau dédié) ») + commentaire de code `actions_tree_screen.dart:257`. **Lacune de traçabilité à consigner.**

#### Chronologie
| Date | Source | Énoncé |
|---|---|---|
| 5 déc. | `v4-05-c1` §3 | configuration = sous-ligne d'édition, déclenchée par balayage (`ReminderConfigPanel`), pas de dialogue |
| 5 déc. | `v4-05-c5` §1 | `ReminderDurationControl` sur fiches « **lorsqu'un rappel existe** » |
| 5 déc. | `v4-05-c6` | idem, Actions only |
| (C7, sans rapport) | contrats §4.4 ; code | balayage LTR = **activation directe 7 j, sans panneau** ; sans rappel actif aucune fréquence ni cloche sur la ligne |
| 11 déc. | `v4-rap-01` §1, `v4-15-c1` §1 | fiche : roulette 1–90 j + « Heure souhaitée » (h/min) |
| 14 déc. | `v4-act-06` §2 | édition : « rappels / précisions inchangés » ; création sans rappel |

#### Code (lecture statique)
- Fiche (`action_creation_screen.dart:622`) : sections Fréquence / Heure souhaitée / Retirer **uniquement si `_reminder != null`** (rappel chargé en édition).
- Création d'une action : aucun rappel possible dans la fiche ; unique chemin de **création** d'un rappel = swipe LTR « Activer le rappel » (`actions_tree_screen.dart:257-279`, 7 j).
- Enregistrement fiche : `configureActionReminder` avec seulement les champs modifiés ; **changer l'intervalle réinitialise l'ancre**, changer l'heure seule **non** (`inventory_engine.dart:3189-3238`).

#### Constats complémentaires (fort impact, nouveaux)
1. **Désactivation sans retrait** : prévue (blueprint §5.5 ; contrats §4.5·4–5) ; `setReminderEnabled` n'a **aucun appelant UI**. Le seul écran capable de désactiver (`ReminderConfigPanel`) n'est instancié que dans `inventory_tree_screen.dart:2837` pour un rappel **de nœud**, or `TreeGesturePolicy.reminderEligible ≡ false` (`tree_gesture_policy.dart:45`) → **code atteint par aucun parcours**. La fiche n'offre que « Retirer le rappel » (suppression **immédiate**, `action_creation_screen.dart:191-215`).
2. **Reporter in-app** : même cause (`ReminderConfigPanel` orphelin, `_applySnooze`) ; la bulle n'expose que **Vu** et **Consulter** (`bell_reminders_sheet.dart:730-780`). **Reporter n'existe qu'à partir de la notification** (RAP-04-C4). REF-06 REL-05/RAP-04 (« cloche : Consulter / Vu / Reporter ») est inexact ; le contrat §10.1 n'exige que Vu/Consulter dans la bulle.
3. `ReminderDurationControl` (jours/semaines) n'est instancié que par ce panneau orphelin ; contrats §4.4 (« personnalisation : fiche via `ReminderDurationControl` ») est périmé.

#### Décision en vigueur
- **Condition d'affichage** (champs temporels en fiche seulement si rappel existant) : **EN VIGUEUR (déterminé)** — V4-05-C5 §1 + contrats §4.4 + code ; ce n'est pas une disparition (REF-06 §9).
- **Affordance** (config avant activation) : décision d'UX **non prise** ; A5 est une attente utilisateur non confirmée, donc **ARBITRAGE OUVERT (Q4)**.
- **Capacités sans surface (désactiver, reporter in-app)** : contrats approuvés mais sans accès UI ; aucune décision écrite de retrait → **ARBITRAGE OUVERT (Q5)**.

---

### 2.7 OBJ-01 — Précisions individuelles

#### Chronologie
| Date | Source | Énoncé |
|---|---|---|
| 5 déc. | `v4-05-c3-arbitrages` §2.5 | précisions = « **texte libre, sans imposer de structure** » ; consultables en sous-ligne ; pas de statuts/priorités/étapes |
| 5 déc. | `v4-05-c4` §1, §3 | colonne `actions.notes` (schéma 22, sauvegarde 7) ; sous-ligne si non vide |
| 12 déc. `10165` | `v4-15-c1` §1–3 | **liste à puces éditables** : ajout (`TreeStrokePlusIcon`), retrait (`close`), édition individuelle, **ordre conservé**, Action enregistrable sans précision ; stockage inchangé (`notes`, lignes) ; restitution en puces (fiche, sous-ligne, bulle) ; mono-bloc legacy → 1 point ; pas de sous-tâches/cases/échéances |
| — | contrats §3.1 (en-tête de champ) | formalise déjà V4-15-C1 |

**Contradiction V4-05-C3 (texte libre) ↔ V4-15-C1 (puces)** : résolue par chronologie et par mise à jour du contrat §3.1 → **EN VIGUEUR (déterminé) : V4-15-C1**. « Sans structure » reste vrai au sens métier (aucun statut/priorité/étape).

#### Règles complètes (code `action_notes.dart`, `action_notes_editor.dart`)
- Parse : séparation par `\n` ; chaque ligne `trim` ; **retrait d'une puce de tête** (`•`, `-`, `*`, `·`) ; lignes vides ignorées. Sérialisation : points non vides joints par `\n` ; liste vide → `null`.
- Plafond 2000 caractères ; l'éditeur de point est **multiligne** (touche Entrée = nouvelle ligne).
- Pas de réordonnancement, pas d'état par point.

#### Réserves techniques (lecture statique ; non démontrées par test, à vérifier)
- **T1 – texte altéré :** un point commençant par `-`, `*`, `•`, `·` perd ce caractère à la relecture (ex. `-5 °C` → `5 °C`).
- **T2 – mono-bloc :** « legacy mono-bloc = 1 point » (V4-15-C1, contrats §3.1) n'est vrai que **sans retour à la ligne** ; un texte legacy multiligne devient plusieurs points (le commentaire du code annonce « sans perte »).
- **T3 – troncature silencieuse :** au-delà de 2000 caractères, `serialize` conserve les points entiers qui tiennent et **abandonne les suivants sans avertissement** (au lieu de refuser).
- **T4 :** un retour à la ligne saisi **dans** un point crée deux points à la relecture.
Conflit potentiel avec ingénierie §9 (« jamais de transformation silencieuse des données »). Nature : **défaut technique candidat**, pas arbitrage produit, sauf la politique de dépassement (Q6).

**Statut : EN VIGUEUR (déterminé) ; réserves T1–T4 consignées.** REF-06 OBJ-01 (« legacy monobloc = 1 point ») à nuancer.

---

## 3. Contradictions A1–A5 et compléments

### 3.1 A1–A5 (rapport `v4-ref-06` §6)

| ID | Énoncé REF-06 | Résolution | Preuves | Statut |
|---|---|---|---|---|
| **A1** | `invetory-v4.md` Partie II vs V4-05-C6 (rappel Stock) | **Plus étendu que décrit** : la **Partie I** (rang 3) contient aussi §8 « V4 y ajoute le rappel transversal sur le produit », §8.1 « Niveau nul » (suspension/reprise), §12 « Fermées » (« mentions historiques… dans le plan Partie II remplacées par C6 ») ; Partie II V4-02/V4-04 : « un rappel Stock », « suspension Stock » ; contrats §4.7, §6.2 (`node_id` Stock/À acheter), §4.8 gardent le legacy (volontaire). Norme = C6 (contrats §4.1, `v4-05-c6` §1) | `invetory-v4.md` §6, §8, §8.1, §12, Partie II ; `v4-05-c6` §1–3 | **Dette éditoriale** ; le blueprint ne reflète plus la norme sur Stock |
| **A2** | « consultation sans effet » vs RAP-04-C1 | **Plus étendu que « docs secondaires »** : blueprint §10 « Consultation… aucun effet métier », §12 « Fermées… consultation sans effet métier », Partie II V4-05. Nuance : « ouvrir/fermer la **bulle** » reste sans effet (`rap-01-c5` §1), c'est l'**ouverture effective de la fiche** et **Vu** qui acquittent. C1 §3 résout explicitement ; contrat §4.9–4.10/§10.1 en vigueur | `v4-rap-04-c1` §2–3 ; contrats §10.1 | **Dette éditoriale** (blueprint + RAP-01/02 historiques) ; norme = C1 |
| **A3** | report « 1 jour » vs minutes | Sources vivantes : blueprint §7.1 et §12 (« durée libre défaut 1 jour »), `v4-rap-02` §1.2 (« défaut 1 j »), `v4-05-c4` panneau jours/semaines. Norme = contrats §4.6 + C1 B + C2 (presets 5/10/15/30/60, refus du lendemain) ; reports legacy conservés jusqu'à échéance | `v4-rap-04-c2` §1 ; contrats §4.6 | **Dette éditoriale** (RET-06) |
| **A4** | note contrat §4.6 « panneau jours non conforme » | La note est périmée **et trompeuse** : le panneau en minutes existe en code mais est **inatteignable** (§2.6). Il ne suffit pas de la « marquer conforme » ; elle doit renvoyer à Q5 | contrats §4.6 ; `inventory_tree_screen.dart:2837` | **Dette éditoriale + dépend de Q5** |
| **A5** | config temporelle toujours visible en fiche ? | Norme actuelle = conditionnelle (V4-05-C5, code). Attente non documentée comme décision → préférence d'affordance | §2.6 | **ARBITRAGE OUVERT (Q4)** |

### 3.2 Contradictions / dérives complémentaires détectées

| ID | Constat | Sources | Résolution proposée | Statut |
|---|---|---|---|---|
| **X1** | Contrats §3.4 (retirer+créer) vs V4-13 in-place | §2.4 | — | Q2 |
| **X2** | Contrats §4.4 / blueprint §7 : cycle rapide ; code : roulette | §2.5 | roulette en vigueur | Q3 + dette éditoriale |
| **X3** | Contrats §4.4 « durée libre jours/semaines », §10 ; code/fiche/bulle : **1–90 j** ; semaines absentes de l'UI atteignable ; valeurs >90 j conservées | `v4-rap-01-aud-01` D3 ; `v4-15-c1` ; `reminder_models.dart:122-123` | plafond UI 90 j décidé en RAP-01 (D3 option conservation) ; contrat périmé | Dette éditoriale ; borne 90 j à ratifier avec Q3 |
| **X4** | Contrats §4.5 « aucun réglage utilisateur de l'heure à ce stade » ; blueprint « matin 08:00 » vs `reminder_hour/minute` (RAP-01, schéma 23) | `v4-rap-02` §7 note ; `v4-rap-01` §3 | norme = heure souhaitée personnalisable (défaut 08:00) | Dette éditoriale (déjà signalée par RAP-02) |
| **X5** | V4-05-C3 §3.2 / §4 « affichage explicite de la prochaine échéance **non retenu** / reporté » vs V4-RAP-01 (décompte avant `nextDue` en sous-ligne) | `v4-05-c3-arbitrages` §3.2, §4 ; `v4-rap-01` §1 | RAP-01 (mandat, AUD-01 demande, réception C1–C6) postérieur et explicite sur son périmètre | EN VIGUEUR RAP-01 ; ratification de forme possible avec Q3 |
| **X6** | « Pertinent · prochain… » (sticky `isBellRelevant`) encore affiché dans l'arbre Actions vs attention acquittée (C1) ; contrats §10.1 renvoie l'alignement « à la tranche d'intégration » | `v4-rap-01-c6` §2 ; contrats §10.1 | **non résolu** : libellé informatif subsistant sans harmonisation | Réserve non bloquante (à consigner, pas d'arbitrage immédiat) |
| **X7** | REF-06 REL-05 / RAP-04 : cloche « Consulter / Vu / **Reporter** » ; code : Vu + Consulter seulement | §2.6 | corriger l'entrée | Dette éditoriale |
| **X8** | REF-06 TAC-06 « Biens item : 4 objectifs » ; code/contrats : **3 objectifs + « Créer une action »** (le cran « Aucun » a été remplacé) | `v4-act-02` §1 ; `tree_gesture_policy.dart:56-61` ; `inventory_tree_screen.dart:2751-2779` | corriger | Dette éditoriale |

---

## 4. Alertes sur le brouillon parallèle REF-06-C1 (à corriger avant publication)

*(lu en lecture seule : `docs/rapport-v4/v4-ref-06-c1-exhaustivite-granularite-consolidation-normative.md` et `tool/_ref06c1_enrichments.md`)*

1. **C-TAC-07 / FIC-05 :** le brouillon affirme trois surfaces coexistantes : « tap trailing = cycle 1→3→7→14→30 », « panneau/éditeur balayage `ReminderDurationControl` ». **Contredit le code** (tap = roulette ; panneau inatteignable) — cf. §2.5, §2.6. À remplacer par la décision de Q3 (ou par « roulette en vigueur »).
2. **C-BIE-REL :** « V4-13 (**réceptionné**) » : le rapport V4-13 conclut « réception utilisateur » en attente → écrire « V4-13 livré/installé ; ratification : Q2 ».
3. **C-FIC-04 :** le brouillon rattache à « RAP-04-C7 » ; source erronée (§2.6).
4. **RAP-07…12 (brouillon) :** « actions Consulter / Vu / **Reporter** selon surface » à préciser ; RAP-10 « désactivation » doit mentionner l'absence de surface atteignable (Q5).
5. **OBJ-03 / OBJ-01 :** reprendre T1–T4 comme réserves de conformité.

---

## 5. Extraction des comportements RAP détaillés

Notation : `[C]` contrats ; `[1/…]` rapports RAP-01 (`1`=consolidation, `1-C1`…) ; `[4/Cn]` RAP-04-Cn ; `[code]` lecture statique. **Chaque ligne précise ce que REF-06 (RAP-01…06) ne porte pas ou porte à tort.**

### 5.1 Fréquence
| # | Comportement | Source | Écart REF-06 |
|---|---|---|---|
| F1 | Unité interne : jours entiers ≥ 1 (domaine) ; valeur initiale d'activation **7 j** | [C] §4.4 ; `ReminderDefaults.initialIntervalDays=7`, `minIntervalDays=1` | ok |
| F2 | **Plafond UI 1–90 j** (`maxIntervalDays=90`) ; valeurs historiques >90 j **conservées** (lecture) sans réduction silencieuse ; **semaines absentes de l'UI atteignable** | [1] §1 ; [1/C1] ; [`v4-15-c1`] ; [code] | **absent** (REF-06 FIC-03 « durée rappel 1–90 j » ok ; contrat §4.4 « jours/semaines » périmé) |
| F3 | Trois surfaces : (a) **tap `N🔔`** → roulette inline ; (b) **liste cloche** même édition inline ; (c) **fiche** roulette + heure. Pas de cycle rapide (cf. §2.5) | [1/C1] §1, §4 ; [`v4-15-c1`] | TAC-07 **faux** |
| F4 | `N🔔` n'affiche que l'intervalle ; muet si non effectif ; absent sans rappel actif | [C] §4.4 ; V4-05-C3 §2.2 | ok partiel |
| F5 | Aucun rappel créé/activé automatiquement à la création d'un élément ou d'une action | [C] §4.4 | ok |

### 5.2 Roulettes (édition d'intervalle et d'heure)
| # | Comportement | Source |
|---|---|---|
| RL1 | `InventoryCompactRoulette` (moteur unique Biens/positions/rappels) : `showChrome:false`, hauteur 34, `itemExtent` 17, `kTouchSlop` restauré | [1] §2 ; [`v4-rap-01-aud-01`] §3.1 |
| RL2 | Disposition arbre (Actions) et cloche : **✓ à gauche** de la colonne rappel (`actionColumnWidth` en overlay), **roulette dans la colonne rappel**, **× à droite (Zone C)** ; géométrie identique à la valorisation Biens | [1/C1] §1 ; `actions_tree_screen.dart:1450-1459` |
| RL3 | Brouillon uniquement ; validation **explicite** (✓) ; × ou abandon : aucune mutation SQLite ni OS | [1/C1] §1 |
| RL4 | Session exclusive (`TreeInteractionCoordinator.openReminderEditor` ferme quick/info ; garde l'ancre arbre) ; ouverture dans la liste cloche **replie** la sous-ligne de la ligne éditée | [UX-04] D5 ; [1/C2] §2.1 |
| RL5 | Zone tactile ✓/roulette/× entièrement dans la zone de hit-test (correctif v4-16) | [`v4-16`] §2 |
| RL6 | Fiche : `ReminderIntervalDaysSelector` (1..90 + legacy) ; `ReminderDesiredTimeSelector` = deux roulettes heures `00..23` / minutes `00..59`, défaut `08:00` | [1] §1 ; [`v4-15-c1`] §1 |
| RL7 | Fermer la bulle appelle `cancelPendingEdit()` : **aucune validation involontaire** d'une édition | [1/C3] §3.1 ; [C] §10.1 |
| RL8 | Résidu : libellé a11y du trailing « Parcourir la fréquence » (obsolète) | `app_strings.dart:47-54` |

### 5.3 Ancre et grille
| # | Comportement | Source |
|---|---|---|
| AN1 | `anchor_at` = début du cycle courant, non exposé ; **réinitialisé à `now`** à l'activation, à la **réactivation**, et à tout **changement d'intervalle** | [C] §4.5·1,3,5 ; [code] `_mutateReminderRow` (`inventory_engine.dart:3212`) |
| AN2 | **Changer seulement l'heure/minute conserve l'ancre**, le report et l'acquittement (D4) | [1] §1 ; [code] `inventory_engine.dart:3211-3212` |
| AN3 | Changement d'intervalle ou réactivation **efface** aussi `snooze_until` et `acknowledged_occurrence_at` (la ligne cloche en attente disparaît sans « Vu ») ; désactivation efface report et acquittement | [code] `inventory_engine.dart:3225-3231` ; contrats §4.5·4 (partiel) — **non écrit dans les contrats pour l'acquittement** |
| AN4 | Première échéance = premier instant « heure souhaitée » **strictement après** `anchor + intervalle` conservant l'heure de l'ancre ⇒ activation l'après-midi : **J+intervalle+1** ; matin avant l'heure : J+intervalle | [C] §4.5·1 ; [code] `firstDueAfterActivation` ; [`v4-rap-01-aud-01`] §2.2 |
| AN5 | Grille `échéance₀ + k × interval_days` à l'heure souhaitée (heure murale locale, DST non dérivant) ; **pas de rattrapage en rafale** : une seule attention, prochaine case ≥ maintenant | [C] §4.5·2,7 ; [code] |
| AN6 | Heure personnalisée : défaut 08:00 ; livraison = « heure souhaitée » (alarme exacte si autorisée, sinon inexacte) | [C] §4.2 ; [4/C8] §1.1 |
| AN7 | Point d'attention (hypothèse, lecture statique) : modifier l'heure **vers plus tard le jour même** déplace l'occurrence calculée au-delà de `acknowledged_occurrence_at` → l'attention pourrait **réapparaître** après un « Vu » | `reminder_policy.dart` `needsAttention` |

### 5.4 Décomptes et libellés
| # | Comportement | Source |
|---|---|---|
| DC1 | Format du délai restant : `imminent` (<1 min ou passé) · `dans N min` (<1 h) · `dans H h` / `dans HhMM` (<24 h) · `dans J j` / `dans J j H h` | `app_strings.dart:140-158` |
| DC2 | **Arbre Actions / fiche** : `Rappel désactivé` · `Rappel inactif` (aucune échéance) · `Reporté · {délai}` · `Pertinent · prochain {délai}` (première échéance atteinte) · `Prochain {délai}` | [1] §1 ; `app_strings.dart:98-111` |
| DC3 | **Bulle cloche** : `{Aujourd'hui | Hier | Avant-hier | Échu} · prochain {délai}` ; report : `{âge} · reporté · {délai}`. `Échu` = âge ≥ 3. L'âge est **informatif**, jamais un filtre | [1/C6] §2 ; [4/C2] §1 ; `app_strings.dart:119-137` |
| DC4 | Rafraîchissement : à l'ouverture et **à la minute** tant que délai < 24 h (annulé au `dispose`) | [1] §1 |
| DC5 | Fonction a11y du trailing : « Rappel · N jours · Actif/Désactivé · Parcourir la fréquence » | `app_strings.dart:49-55` |
| DC6 | Ancien libellé « Rappel · N semaines · Actif » (`reminderConsultationLabel`) subsiste dans les chaînes mais n'est plus la sous-ligne | [1] §1 |

### 5.5 Bulle (cloche) et pastille
| # | Comportement | Source |
|---|---|---|
| B1 | Cloche AppBar des **quatre espaces** ; bulle ancrée à la cloche (caret centré sur la cloche), **allongement/rétraction** animés depuis la cloche ; carte `InventoryColors.card` + `outline` + coins 14 | [1/C4] §2.1 |
| B2 | **Pas de voile/scrim/flou** ; AppBar accessible ; arbre non déplacé ; fermeture : toggle cloche, clic extérieur (hit-target transparent), retour système ; **pas de ×** | [1/C3] §3.1 ; [1/C4] §2.2 ; [C] §10.1 |
| B3 | Hauteur = chrome + **nombre maximal d'unités entières** (en-tête de section + Action + sous-ligne) ≤ **½ écran − caret** ; défilement interne au-delà ; une unité plus haute que le budget = hauteur max + défilement ; remesure sur changement de taille | [1/C4] §2.3 |
| B4 | **Sous-lignes toutes déployées à l'ouverture** ; appui moyen = repli/redéploiement individuel (`_collapsedActionIds`) | [1/C2] §2.1 |
| B5 | Ligne = **projection d'Action** : drapeau (plein si origine objectif, contour si manuel), couleur `titleAction`, **titre + (nom du bien)**, `N🔔` ; pas de hiérarchie de biens parents | [1/C1] §2 |
| B6 | Sous-ligne : origine · précisions en **puces** · libellé âge/prochain ; **crayon** → fiche Action ; **Vu** ; **Consulter** (icône, ouvre la fiche) | [1/C1] §3–4 ; [`v4-15-c1`] ; `bell_reminders_sheet.dart:730-780` |
| B7 | Sections `Aujourd'hui` (âge 0) / `Rappels précédents` (âge ≥ 1) ; tri : aujourd'hui d'abord, puis occurrence la plus récente | `bell_reminders_sheet.dart:287-295` ; `inventory_engine.dart:2604-2619` |
| B8 | **Membership (métier, pas livraison OS)** : rappel `enabled`, cible active/admissible, hors report actif, occurrence due non acquittée ; **une entrée par rappel** ; **aucun plafond d'âge** (J0–J2 abrogé) ; legacy `node_id` exclus (non schedulables) | [C] §10.1 ; [4/C2] §1 ; [code] `listBellReminders` |
| B9 | **Pastille numérique = nombre d'entrées** ; rafraîchie : démarrage, reprise app, mutation de surface, timer de transition ; le « point sans compteur » V4-12 est remplacé | [1/C3] §3.4 ; [C] header |
| B10 | Édition d'intervalle en bulle : ✓ → `setReminderInterval` + replanification + rafraîchissement liste/pastille/arbre | [1/C1] §4 |
| B11 | Pas de **Reporter** dans la bulle (limite à consigner, §2.6) | [code] |

### 5.6 Occurrences et attention
| # | Comportement | Source |
|---|---|---|
| O1 | **Attention courante** = occurrence de grille ≤ now, `enabled`, hors report, **non acquittée** (`acknowledged_occurrence_at` < occurrence) | [C] §4.10 ; `ReminderPolicy.needsAttention` |
| O2 | Une seule entrée par rappel ; une nouvelle échéance **actualise** la ligne, ne l'empile pas | [C] §10.1 |
| O3 | Nouvelle case de grille après acquittement = **nouvelle attention** (non acquittée), alerte sensorielle possible | [C] §4.9–4.10 |
| O4 | `latestDueOccurrenceAt` est une échéance **calculée**, pas une preuve de livraison OS | [1/C3] §2 ; [1/C5] §1 |
| O5 | `nextDue` n'alimente **pas** la bulle (souvent déjà futur après replanification) | [C] §10.1 |
| O6 | Sticky `isBellRelevant` distinct (libellé « Pertinent » en Actions) ; n'alimente pas la bulle | [C] §10.1 ; X6 |
| O7 | Occurrence avant la première échéance : aucune entrée (futurs exclus) | [1/C5] §2.3 |

### 5.7 Acquittement (prise de connaissance)
| # | Comportement | Source |
|---|---|---|
| AK1 | **Consulter** = ouverture **effective** de la fiche Action (`ActionCreationScreen` en édition, à `initState`, même si on annule ensuite), **quel que soit le parcours** (bulle, arbre, notification) → acquitte l'attention courante, retire les présentations | [C] §4.10 ; [4/C2] §1 ; `action_creation_screen.dart:105-107` |
| AK2 | **Vu** = acquittement explicite sans fiche (bulle, action de notification) ; n'altère ni intervalle ni ancre ; n'efface pas un report actif | [C] §4.10 ; `acknowledgeReminderAttention` |
| AK3 | Idempotence : sans occurrence due, ou occurrence ≤ acquittée → no-op | [code] |
| AK4 | Jeton d'occurrence côté natif (`attentionOccurrenceEpochMillis`) : une commande périmée est ignorée | [4/C4] §1 ; [4/C5] §1.3 |
| AK5 | **Ne sont pas** des acquittements : dismiss/effacement de la notification, timeout heads-up, transition d'écran, ouverture froide d'Inventory sans la fiche, inférence contextuelle | [C] §4.9 |
| AK6 | Désactivation, suppression du rappel/de l'action : fin d'attention et retrait des surfaces | [C] §4.10 |
| AK7 | Ouverture/fermeture de la **bulle** : aucun effet (pas d'état lu) | [1/C5] §1 |

### 5.8 Report
| # | Comportement | Source |
|---|---|---|
| S1 | Report **ponctuel, en minutes, dans la journée civile locale** ; presets **5/10/15/30/60** ; défaut proposé 15 ; **refusé** si la reprise franchit minuit (presets désactivés, message « dépasserait la fin de la journée ») | [C] §4.6 ; `reminder_models.dart:126-128` ; `reminder_config_panel.dart` |
| S2 | Durée **personnalisée** : autorisée par le contrat sous réserve de minuit ; **aucune surface ne l'offre** (presets seulement) | [C] §4.6 ; [code] |
| S3 | Pose `snooze_until = now + durée` ; **n'acquitte pas** ; **ne modifie** ni `interval_days` ni `anchor_at` ; exige `enabled` | `snoozeReminder` |
| S4 | Pendant le report : hors ensemble d'attention (bulle, notif) ; `nextDue` = instant de report | [C] §4.6 ; `ReminderPolicy.nextDue` |
| S5 | À l'échéance du report : `snooze_until` effacé, **nouvelle présentation avec alerte sensorielle autorisée** ; l'attention non acquittée **revient** | [C] §4.6, §4.9 ; [4/C3] |
| S6 | La grille permanente n'est pas sautée ; reports legacy (matin + N jours) **conservés** jusqu'à échéance | [4/C2] §1 |
| S7 | **Surfaces atteignables** : action « Reporter » de la **notification** (dialogue natif `ReminderSnoozeActivity`, presets) ; **aucune surface in-app atteignable** (panneau orphelin) → Q5 | [4/C4] §1 ; §2.6 |

### 5.9 Notifications et présentation (Android)
| # | Comportement | Source |
|---|---|---|
| N1 | Contenu : **titre = titre de l'action, corps = nom du bien** ; rename action/bien → `reconcileIds` sans toucher l'ancre | [`v4-12`-rappels] §1 |
| N2 | Canal `inventory_reminders_v3` : `IMPORTANCE_HIGH`, son système, vibration `[0,220,120,220]`, badge ; v1/v2 supprimés ; `VISIBILITY_PUBLIC` | [4/C3] §1, §3 |
| N3 | **Ongoing** (`setOngoing(true)`, pas d'auto-cancel) jusqu'à Consulter/Vu/Reporter/désactivation/suppression | [4/C3] §1 |
| N4 | **Alerte sensorielle uniquement à `DUE`** (nouvelle échéance ou reprise de report) via cancel+notify `DEFAULT_SOUND|DEFAULT_VIBRATE` ; **jamais** sur reconcile, restauration, refresh, transition d'écran ou effacement | [4/C3] ; [C] §4.11 |
| N5 | Actions de notification **Consulter / Reporter / Vu** par enfant ; tap corps = Consulter (`MainActivity` + `reminder_id`) | [4/C4] §1 |
| N6 | Survie hors Flutter : `ReminderPendingInterventions` (prefs) + `ReminderSqliteBridge` (UPDATE court) ; drain au démarrage (`initialize → drain → reconcileAll`), signal live, reprise ; idempotent (skip `sqliteApplied`, skip Vu si déjà acquittée) | [4/C4] §2 ; [4/C5] §1.3 |
| N7 | **Groupe** `inventory_attention` ; **summary** seulement si ≥ 2 enfants (InboxStyle, ongoing, `GROUP_ALERT_CHILDREN`, silencieux) ; retrait des enfants → refresh ; 0 enfant → summary retiré | [4/C5] §1.1 |
| N8 | Effacement manuel Android ≠ acquittement ; pas de re-post immédiat ; restitution **silencieuse** au changement de contexte si l'attention subsiste | [C] §4.5·6, §4.11 F ; [4/C3–C6] |
| N9 | Orchestrateur adaptatif : écran éteint → sensoriel seul ; verrouillé → notif lockscreen selon réglage OS ; interactif → notif + **bannière overlay** (SAW consentie, Inventory hors premier plan, une seule bannière listant l'ensemble) ; déverrouillage/`SCREEN_ON` : refresh silencieux ; Inventory au premier plan : overlay masqué (cloche) | [4/C6] §1, §3 |
| N10 | Sobriété : watch d'écran désinscrit si aucune attention ; pas de polling ni service permanent | [4/C6] §5 ; [4/C8] §3 |
| N11 | **FSI retirée** des posts (C8 remplace le « FSI hint » de C6) ; diagnostic : « alerte plein écran = non utilisée » | [4/C8] §1.4 |
| N12 | Alarme : **exacte si autorisée** (`canScheduleExactAlarms`), **repli inexact** (`setAndAllowWhileIdle`) ; couvre grille et reprises de report ; réarmement boot / `TIME_SET` / fuseau / package replace / changement de permission exacte | [4/C8] §1.1 ; [C] §5.2·8 |
| N13 | Inférence d'occasion : `UsageStats` grossier **optionnel** (transitions écran/verrou, **aucune identité d'app**) ; ne produit jamais d'acquittement ni de nouvelle échéance | [4/C8] §1.3 |
| N14 | Dégradé (permission refusée, DND, lockscreen off, overlay non consenti) : cloche + diagnostic ; aucune promesse de perceptibilité | [C] §4.11 ; [4/C7] |
| N15 | Paramètres → Rappels : capacités diagnostiquées (notifications, bannière, son, vibration, écran verrouillé « à vérifier », bannière persistante, arrière-plan, DND, FSI « non utilisée », horaires précis, transitions) ; deep-links volontaires ; **essai** non métier immédiat et **différé ~75 s** ; aucun auto-grant | [4/C7] §1–3 ; [4/C8] §1.5 |

### 5.10 Persistance, sauvegarde, intégrité
| # | Comportement | Source |
|---|---|---|
| P1 | Rappel = **un par action** (`UNIQUE action_id`) ; cascade à la suppression d'action ; legacy `node_id` conservés, non planifiables, non configurables, sans conversion | [C] §4.3, §4.1 ; `v4-05-c6` §3 |
| P2 | Champs : `interval_days`, `enabled`, `anchor_at`, `snooze_until`, `acknowledged_occurrence_at`, `reminder_hour/minute` ; schéma Drift **25**, sauvegarde données **10** (imports 1–10) ; alarmes OS **non sérialisées** ; post-restore `cancelAll` + reconcile | [4/C2] §3 ; [1] §3 |
| P3 | Acquisition/abandon d'un besoin À acheter : suppression du rappel legacy du besoin + annulation OS | [C] §4.8 |

### 5.11 Lacunes de comportement contractuel sans surface (rappel de §2.6)
- **Désactivation volontaire** d'un rappel d'action : sans UI atteignable. **Reporter in-app** : sans UI atteignable. Réactivation d'un rappel désactivé : possible par swipe (réactive à 7 j et réinitialise l'ancre).
- Retrait du rappel en fiche : **suppression immédiate** (avant « Enregistrer », sans confirmation) — à consigner vis-à-vis de UX §2 (« actions destructrices explicites et protégées »).

---

## 6. Arbitrages ouverts — formulations à soumettre

> Chaque question est autonome, binaire ou à options bornées, avec conséquences. *Recommandation technique* = indication d'ingénierie, **non décision produit**.

**Q1 — À acheter : accès au titre d'un ancêtre déplié (ARB-06 / ACH-02 / E8)**
*Constat :* en À acheter, un emplacement/contenant déplié n'affiche plus ni son nom ni son `(N)` (icône seule) ; V4-12 a retiré de la sous-ligne l'ancien accès textuel.
*Question :* que souhaitez-vous ?
 (a) Conserver l'icône seule **et** rendre le nom (+ `(N)`) lisible à la demande (appui moyen, sous-ligne propre à À acheter).
 (b) Supprimer la particularité : titre + `(N)` comme Biens/Stock (le gain de densité V4-08-C2 est abandonné).
 (c) Statu quo (nom accessible uniquement en repliant le nœud / via recherche / lecteur d'écran).
*Impact :* (a) exception supplémentaire dans `InventoryInlineSheet` ; (b) retire `toBuyIconOnly` ; (c) aucun, mais le signalement « disparition emplacements » persiste.
*Recommandation technique :* (a) ou (b) ; (c) laisse un titre sans voie visuelle.

**Q2 — Changement d'objectif A→B : in-place ou retirer+créer (BIE-03 / REL-02)**
*Constat :* contrats §3.4 (approuvé) = retirer l'ancienne action puis créer ; V4-13 (code + tests) = **mise à jour sur place** (id, notes, rappel, indicateur conservés ; titre et `origin` changés).
*Question :* ratifiez-vous l'in-place et l'amendement de contrats §3.4 ?
 (a) Oui, in-place (le rappel de l'action survit ; le titre devient celui du nouvel objectif).
 (b) Non, restaurer retirer+créer (perte notes/id/rappel ; modifier code + tests V4-13).
 (c) In-place mais **sans** renommage automatique si l'utilisateur a personnalisé le titre.
*Impact :* (a) texte seul ; (b) régression sur V4-13 ; (c) règle nouvelle (non existante aujourd'hui).
*Recommandation technique :* (a) (V4-13 motivé par la perte d'informations).
*Sous-point :* l'objectif→Aucun supprime l'action même enrichie, sans confirmation — maintenu (décision approuvée) sauf avis contraire.

**Q3 — Tap sur `N🔔` : confirmer l'abandon du cycle rapide (TAC-07)**
*Constat :* le tap ouvre la roulette 1–90 j (RAP-01) ; le cycle 1→3→7→14→30 n'a plus d'appelant ; plusieurs documents le décrivent encore.
*Question :* confirmez-vous (a) roulette seule, cycle abandonné (retrait du code/test/libellé a11y « Parcourir la fréquence » et réécriture contrats §4.4, blueprint §7, TAC-07, FIC-05), ou (b) réintroduire un cycle (préciser où et comment il coexiste avec la roulette) ?
*Inclure :* confirmation du plafond **90 j** et de l'abandon des **semaines** en UI atteignable (X3).

**Q4 — Fiche Action : configuration avant activation (A5 / FIC-04)**
*Constat :* fréquence/heure n'apparaissent en fiche que si un rappel existe ; l'unique création de rappel est le swipe LTR (7 j) dans l'arbre ; une action en cours de création ne peut recevoir de rappel dans la fiche.
*Question :*
 (a) Statu quo (norme C7 : activer par swipe, puis configurer).
 (b) Ajouter dans la fiche, **sans rappel**, une commande explicite d'activation (7 j) révélant ensuite les sélecteurs (aucune création automatique).
 (c) Autre ordre de configuration (à décrire).
*Contraintes :* contrats §4.4/§10 (« pas de page/dialogue/grammaire nouveaux », « aucun rappel créé automatiquement ») ; (b) ajoute une commande à une surface existante, à autoriser explicitement.

**Q5 — Désactiver et Reporter dans l'application (FIC-04 / RAP / A4)**
*Constat :* contrats §4.5·4–5 et §4.6 + blueprint §5.5 prévoient désactivation volontaire et report ; aucune surface atteignable en UI (le panneau existe en code mais n'est instancié par aucun parcours) ; le report n'existe que via la notification.
*Question :*
 5a. **Désactiver sans retirer** : (i) conserver le concept et choisir sa surface (fiche, swipe, autre) ; (ii) abandonner le concept (retirer = seule voie, réactiver = re-swipe) et amender blueprint §5.5 / contrats §4.5·4–5.
 5b. **Reporter in-app** : (i) uniquement via la notification (retirer le panneau orphelin, amender contrats §4.6) ; (ii) ajouter une commande Reporter (presets 5–60 min) à la bulle près de **Vu**.
*Impact :* (5b-ii) réutilise `ReminderPolicy.isSnoozeMinutesAllowed` ; (5a-i) nécessite une surface nouvelle → autorisation explicite.

**Q6 — Précisions : politique de dépassement et fidélité (OBJ-01)**
*Constat :* le parse/serialize modifie le texte dans 4 cas (T1–T4) dont une troncature silencieuse au-delà de 2000 caractères.
*Question produit :* en cas de dépassement, **refuser l'enregistrement avec message** (recommandé par ingénierie §9) ou conserver la troncature ? Les T1/T2/T4 relèvent d'un **correctif technique** à mandater (pas d'arbitrage produit).

**Q7 — Gouvernance documentaire (A1–A4, X2–X4, X7–X8)**
*Question :* autorisez-vous un mandat documentaire pour (i) mettre à jour `invetory-v4.md` (Partie I §2, §7, §7.1, §8, §8.1, §10, §12 ; Partie II V4-04/V4-05) et `v4-contrats-actions-rappels.md` (§3.4 selon Q2, §4.4, §4.5, §4.6, §10, §12) ; (ii) corriger REF-06 (TAC-06/07, REL-05, FIC-04, RAP-04, OBJ-01, ARB-05/07) ; (iii) archiver ou annoter plutôt que purger les rapports historiques ? **Sans effet sur la norme produit** (déjà tranchée).

---

## 7. Corrections et hygiène proposées (non appliquées)

| Cible | Correction | Dépend de |
|---|---|---|
| REF-06 ARB-05 | Ajouter R1–R9 et la chronologie C1→C2→V4-11-C1 | — |
| REF-06 ARB-06/ACH-02 | Mentionner l'absence de lecture visuelle du titre depuis V4-12 | Q1 |
| REF-06 ARB-07 | Remplacer par E1–E11 | — |
| REF-06 BIE-03/REL-02 | Décrire in-place / Aucun / retrait manuel ; cascade ; indicateur | Q2 |
| REF-06 TAC-06 | « 3 objectifs + Créer une action » | — |
| REF-06 TAC-07, FIC-05 (brouillon) | Roulette en vigueur ; supprimer le cycle | Q3 |
| REF-06 FIC-04, RAP-04, REL-05 | Source C7 → contrats §4.4 ; bulle = Vu/Consulter ; Reporter = notification | Q4, Q5 |
| REF-06 OBJ-01 | Nuancer « mono-bloc = 1 point » ; T1–T4 | Q6 |
| Contrats §3.4 | Aligner in-place ou confirmer retirer+créer | Q2 |
| Contrats §4.4–4.6, §10 | cycle, jours/semaines, `ReminderDurationControl`, note §4.6, heure | Q3, Q5, Q7 |
| Blueprint Partie I/II | A1, A2, A3 (liste ci-dessus) | Q7 |
| Code mort (après ratification) | `cycleReminderInterval`, `quickCycleDays`, `reminder_quick_cycle_test.dart`, `reminderCycleHint` ; panneau `ReminderConfigPanel` + `ReminderDurationControl` si Q5-(i) | Q3, Q5 |
| Traçabilité | Consigner que « V4-05-C7 activation » n'a pas de rapport source | — |

---

## 8. Niveaux de preuve, limites, réserves

- **Implémenté / compilé / testé / installé / observé / réceptionné :** *non applicable* — aucune exécution ni appareil dans cette analyse. Ce qui est dit du code relève de la **lecture statique** ; « inatteignable » signifie « aucun appelant trouvé dans `lib/` à la date de lecture » (recherche textuelle + lecture des sites d'appel ; une recherche négative ne prouve pas à elle seule l'absence de comportement — ingénierie §10).
- **Images archivées** : consultées en tant que preuves historiques des rapports V4-08-C2 et V4-UX-04, pas en tant qu'observation de ma part.
- **Couverture** : voir §0.3 ; les rapports `v4-rap-03*`, `v4-12-aud-01`, `v4-14-*`, `v4-17` et la majorité de V1–V3 n'ont **pas** été lus intégralement ; leurs apports éventuels (ex. D1–D6 RAP-03) ne sont connus qu'à travers RAP-04 et les contrats.
- **Hypothèses** : AN7 (réapparition après changement d'heure), T1–T4 (altération de précisions) : non reproduites.
- **Chantier parallèle** : fichiers REF-06-C1 non suivis en cours d'évolution ; les constats du §4 portent sur leur état au moment de la lecture.
- Aucun commit, aucune modification de dépôt. Arrêt après livraison de cette analyse ; aucun mandat suivant engagé.
