# V4-REF-06-C1 — Extraction détaillée des rapports V4 (décisions, seuils, parcours) pour intégration au référentiel permanent

**Mandat :** Inventory V4-REF-06-C1 · **Date de lecture :** 17 décembre 2026 · **Nature :** extraction documentaire uniquement — **aucun fichier du dépôt modifié**.
**Destinataire :** rédaction/enrichissement de `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`.

---

## 0. Périmètre lu et conventions

### 0.1 Documents lus INTÉGRALEMENT (contenu complet)

`v4-ux-04-harmonisation-espaces-arborescents` · `v4-08-c1-densite-arborescences` · `v4-08-c2-trois-presentation-arborescences` · `v4-08-hierarchie-visuelle-emplacements` · `v4-11-aud-01-qualification-saisie-modification-valeurs` · `v4-11-c1-compactage-local-deploiement-progressif-actions` · `v4-11-c2-conservation-ancrage-visuel-arborescence` · `v4-11-consolidation-harmonisation-espace-actions` · `v4-12-aud-01-qualification-fonctionnelle-ergonomique-rappels` · `v4-12-compteurs-arborescents-harmonisation-sous-lignes` · `v4-12-consolidation-informationnelle-visuelle-fonctionnelle-rappels` · `v4-13-consolidation-objectifs-actions-fiches-biens` · `v4-15-c1-…-precisions-selecteurs-rappel-fiches-actions` · `v4-15-c2-centralisation-retrait-suppression-arborescence` · `v4-16-ajustements-coeur-sentimental-intervalle-rappel` · `v4-16-preparation-validation-physique-conditions-reelles` · `v4-17-consolidation-selecteurs-hierarchiques` · `v4-act-02` … `v4-act-07` · `v4-05-c1` · `v4-05-c5` · `v4-05-c6` · `v4-04-c2-graduation-stock-cinq-niveaux` · `v4-ref-05-verification-cumulative-non-regression` · `docs/v4-contrats-actions-rappels.md` (intégral) · `docs/Inventory-v3.md` (intégral).
**Lus en complément (pertinents au focus, hors liste initiale)** : `v4-05-c3-arbitrages-fonctionnels-ergonomiques` · `v4-05-c4-enrichissement-informationnel-arborescences` · `v4-05-c7-retablissement-acquis-arborescences` · `v4-14-c10-simplification-selecteur-position-pas-a-pas` · `v4-07-c1-valorisation-directe-biens`.
**Non exploités** : images annexes `_v4-*/`, `uidump.xml`. Le « ~138 items » annoncé par REF-05 n'est **pas énuméré** dans le rapport REF-05 lui-même (seule la synthèse par domaine, les retraits et A1–A3 y figurent).

### 0.2 État du référentiel au moment de la lecture

Le référentiel contient déjà (snapshot lu) : IDN-01…03 · DON-01…06 · ARB-01…19 · TAC-01…11 · BIE-01…06 · STO-01…03 · ACH-01…04 · ACT-01…07 · REL-01…05 · FIC-01…05 · OBJ-01…03 · RAP-01…12 · REC-01…02 · ICO-01 · LIN-01…02 · MED-01 · CHR-01…05 · NAV-01…03 · SAU-01…03 · PAR-01 · DEM-01…02 · INV-01…04 · RET-01…11 · REP-01…05 · OUV-01…02.
**Les « NOUVEL ID » ci-dessous utilisent donc le numéro libre suivant du préfixe** (ex. `ACT-08`, `TAC-12`) ; **re-vérifier l'absence de collision** avant écriture (le fichier évolue en parallèle).
**Note de préfixe :** dans le référentiel, `REC` = **Recherche/Historique** ; les décisions de **rappels** relèvent de `RAP`/`DON-04`/`FIC`. Aucun contenu `REC` n'a été trouvé dans les rapports lus.

### 0.3 Légende des statuts de chaque décision

| Marque | Sens |
|---|---|
| **[DÉC]** | Décision approuvée (utilisateur/contrat) |
| **[IMPL]** | Implémenté/livré par un rapport de mandat (pas forcément réceptionné) |
| **[CONST]** | Constat de qualification/audit (ne vaut pas norme) |
| **[ORIENT]** | Orientation/option non décidée — **ne pas intégrer comme norme** |
| **[SUPERSEDÉ]** | Valeur/comportement remplacé par une source ultérieure (à ne pas copier tel quel) |

Chaque fiche : **Source** | **Comportement détaillé** | **ID** | **Remplace / enrichit**.

---

## 1. SYNTHÈSE — écarts, contradictions et ambiguïtés à traiter avant/pendant l'intégration

Classés par importance. « Réf. actuel » = état du référentiel lu ; « Code » non vérifié (lecture documentaire seule).

| # | Écart / ambiguïté | Sources en tension | Recommandation |
|---|---|---|---|
| **E1** | **ARB-16 §2 (stand-alone)** liste « *une feuille d'action* » parmi les conditions de sortie de chaîne, et §6 dit l'inverse (indépendance). V4-11-C1 : *« Aucune dépendance aux `ActionsLeafRow` »* ; stand-alone = enfant matériel non-emplacement **ou** plusieurs enfants. | ARB-16 ↔ V4-11-C1 §2.1 | Retirer « une feuille d'action » de la condition stand-alone. Seule exclusion liée aux actions = **hébergement direct** de feuilles (ACT-04 : `_isPathEligible` refuse les hôtes). Voir D-ARB-03. |
| **E2** | **TAC-06 « 4 objectifs » (RTL Biens)** : V4-ACT-02/06 remplacent le cran **Aucun** par **Créer une action** ; « Aucun » n'existe plus **que sur la fiche Bien**. RTL Biens = Vendre · Donner · Réparer · **Créer une action**. | V4-ACT-02 §1/§3.3 ; ACT-06 §3 ; contrats §3.3 | Corriger TAC-06/REL-01. |
| **E3** | **Contrats §3.4** (dépôt) décrit encore « retirer puis créer » lors d'un **changement** d'objectif ; **V4-13** impose l'**actualisation in-place** (même `id`, notes conservées, donc rappel lié conservé). Déjà noté « résolu » dans le référentiel (C-BIE-REL) mais **le contrat reste à corriger** ; **question ouverte** : le titre in-place est « mis à jour » — un titre édité par l'utilisateur est-il écrasé ? (non spécifié). | V4-13 §2.2/§6 ; contrats §3.4 | Aligner contrats §3.4 ; arbitrer le cas « titre édité ». |
| **E3b** | **V4-13 : conséquence du `reminder`** : changement d'objectif conserve le rappel (même id) ; **Objectif → Aucun** supprime l'action **et** le rappel (cascade). Non explicité dans BIE-03. | V4-13 §2.2 | Enrichir BIE-03. |
| **E4** | **V4-17 §4 « Cible Action : pas de `+` » et « sync titre miroir »** vs **ACT-02/06** : le `+` du sélecteur de fiche Action **bascule en mode nom** (création de bien) ; le titre d'action n'est **plus** prérempli du nom du bien. V4-17 précède ACT-06 → **[SUPERSEDÉ] pour ces deux points**. `+` = *créer emplacement* (position) **vs** *basculer mode nom* (cible Action) — **différence JUSTIFIÉE à documenter** dans FIC-02. | V4-17 §4 ; ACT-02 §3.2 ; ACT-06 §2 | Corriger FIC-02 ; vérifier le code « sync titre miroir ». |
| **E5** | **V4-17 « roulette inline création rapide Actions conservée »** vs **ACT-06 §4** (triple clic emplacement → roulette de biens **retiré**). | V4-17 §1/§4 ; ACT-06 | Retenir ACT-06 (RET-04 déjà présent). |
| **E6** | **TAC-08 « Tap valorisation »** : pour **$** l'ouverture de l'édition inline se fait par **appui moyen sur Zone B** (V4-07-C1) ; pour **♥** : **tap = cycle immédiat 1→…→5→1 persistant**, et appui moyen = édition brouillon ✓/× (V4-07-C1). V4-05-C4 (« roulette 1–5 + ✓/✕ » pour ♥) est **[SUPERSEDÉ]**. | V4-07-C1 §1 ; AUD-01 §1.2/§4.3 ; V4-05-C4 §2.3 | Réécrire TAC-08 ; ajouter l'entrée D-BIE-04. |
| **E7** | **STO-01** écrit « 1 / ¾ / ½ / ¼ / 0 » ; la **représentation réelle** est **1 · 3/4 · 2/4 · 1/4 · 0** (« représentés de façon homogène par quarts ») ; `½`/`¼` n'ont qu'un rôle de **parse legacy**. | V4-04-C2 §1/§2 ; V3 §B | Corriger libellés STO-01/STO-03. |
| **E8** | **Contrats §4.7 (suspension Stock)** décrit encore reprise de grille au niveau >0 ; **V4-05-C6** : niveau Stock → **cancel OS uniquement**, plus de reprise (rappels nœud non planifiables). Dette doc (A1) — le contrat lui-même est concerné, pas seulement le blueprint. | V4-05-C6 §2 ; contrats §4.7 | Marquer §4.7 historique. |
| **E9** | **Pastille cloche** : V4-12 = `Badge` 8 px **sans compteur** ; contrats §10.1 (post RAP-04-C1) écrit « pastille = **nombre d'entrées** du tiroir ». Ambiguïté : *présence si ≥1* vs *libellé numérique*. | V4-12-conso §3 ; contrats §10.1 ; contrats en-tête RAP-01 « pastille = effectif » | Arbitrer ; en l'absence de décision : **présence** (V4-12 réceptionné) et signaler. |
| **E10** | **V4-12 « Consultation ne retire pas la pastille » / « consultation sans mutation »** [SUPERSEDÉ] par RAP-04-C1 (Consulter/Vu **acquittent**). | V4-12-conso §3 ; AUD-12 §4.3 | Ne pas reprendre ; RET-08 déjà présent. |
| **E11** | **Hôte-feuilles vs narration Guitare** : V4-11 / V4-11-C1 décrivent « Guitare visible seulement après ouverture de Support » ; depuis **ACT-04** le bien n'est plus un niveau (feuilles sous le **parent** du bien). Le critère d'ARB-17 « *Guitare absente tant que Support non ouvert* » est donc à reformuler (« les feuilles/hôtes ne sont pas auto-ouverts »). | V4-11-C1 §2.2 ; ACT-04 §2.1 | Reformuler le critère ARB-17. |
| **E12** | **Valeurs V4-08-C1 [SUPERSEDÉES] par V4-08-C2** : titre 13,5/12,5 sp, padding 3/1 → **police rétablie à 15** ; `locationVerticalPadding` **2 → 0** (déplié). Ne pas copier C1. | V4-08-C1 §1 ; C2 §1 | ARB-10 : conserver 2→0, police 15. |
| **E13** | **V4-08-C1 : « tap/+ sur le chemin = nœud le plus profond (repli/création) »** : la partie « création/+ » est **retirée** (ACT-06) ; V4-08-C2 : « chaque segment cliquable → représentation arborescente normale ». La sémantique exacte du tap segment (révélation vs repli du plus profond) n'est pas tranchée en un seul texte. | V4-08-C1 ; C2 ; V4-11-C2 | Retenir C2 + V4-11-C2 (`path-…` reveal/clear). Documenter l'ambiguïté. |
| **E14** | **Acquisition vers Biens avec homonyme** : `purchase` → **refus** `duplicateGoodsName` tant qu'un bien homonyme existe ; *« parcours d'association explicite ultérieur »* non livré (ACT-03 §11). Comportement **conforme §3.6 mais incomplet côté UX** (acquérir 2× « Piles » vers Biens est refusé). | ACT-03 §6/§11 | Ajouter comme **OUV** (voir D-LIN-01). |
| **E15** | **Rappel — déclencheur d'édition d'intervalle en arbre Actions** : V4-05-C5 = tap `N🔔` = **cycle direct** ; V4-16 corrige `ReminderIntervalEditTrailing` (✓ + roulette + ×) — **comment** l'éditeur ✓/roulette/× s'ouvre (balayage « Rappel » → éditeur ? ) **n'est pas explicité** dans les rapports lus. | V4-05-C5 ; V4-16-ajust §2 ; TAC-07 | Vérifier code/UX avant d'écrire TAC-07. |
| **E16** | **V3 §B/D** : « *Stock et À acheter n'ont pas de création rapide* » (V3-03-A-C2) [SUPERSEDÉ] par V3-05-A-C2 (convergence création rapide) ; contrats §3.8 matrice : « Triple clic Biens / Stock / À acheter ». | Inventory-v3 §5 F01 ; §14 ; contrats §3.8 | Ne pas reprendre l'affirmation V3-03-A-C2. |
| **E17** | **V3 §8 « expansion par le chevron, distincte du tap »** vs **TAC-01/V3 D « clic simple = expansion »** : tension de formulation (chevron seul ? tap ligne ?) non tranchée dans les sources lues. | Inventory-v3 §8 / §D | À vérifier code ; ne pas durcir. |
| **E18** | **Mécanisme transitoire à retirer** : hook debug `debug_fire_notification_id` (extra `MainActivity`, APK `FLAG_DEBUGGABLE`) introduit par V4-12-rappels — **condition de retrait non énoncée** (règle 7.2). | V4-12-conso §5 | Consigner comme transitoire (voir D-DEM-01). |
| **E19** | **Divergence résiduelle non justifiée** (UX-04 §6.3) : Biens garde une détection pointer locale (Listener) ; Actions utilise `TreeRowPressDetector`. « Mutualisation possible hors mandat » — **pas une particularité métier** → dette, pas norme. | V4-UX-04 §6.3 | Mentionner comme dette (matrice : ne pas ériger en **S**). |
| **E20** | **versionCode** : la relation `versionCode = build + 2000` (C1/C5/C7) ne tient plus (6165→**10165**, 6170→**12170**, 6187→**14187**, 6196→**14199**). Le code installé se **lit sur l'appareil**. | V4-05-C1 §7 ; V4-15-C1 §7 ; V4-UX-04 | Ne pas inscrire de formule ; voir D-DEM-02. |
| **E21** | **ARB-14 `actionsNeedGoods`** (message vide Actions) vs ACT-06 « FAB : fiche libre **y compris espace vide** » : cohérent seulement si le message vide n'empêche pas le FAB. | ACT-06 §3 | Vérifier. |
| **E22** | V4-12-AUD (P1–P7 roulettes ; A–H rappels) = **qualification, pas décision** ; seul ce que V4-12-conso a **retenu** (A, B, C, D) est acquis. **Écartés par l'audit** : F (suivi lu/non lu — puis dépassé par RAP-04-C1), G (notes dans la notif), H (alarme exacte/exemption batterie — puis repris comme *optionnel avec repli* par RAP-04-C1 §5.2·8). | V4-11-AUD ; V4-12-AUD | Marquer [ORIENT]. |

---

## 2. ARB — Grammaire arborescente (détails manquants)

### D-ARB-01 — Densité et hauteur des lignes : valeurs finales et historique
- **Source :** V4-08-C1 §1 ; V4-08-C2 §1 ; UX-04 §3.1/3.3 ; V4-11-AUD §4.1.
- **Comportement :** police **15** (rétablie, pas de réduction typographique) ; compacité **par padding/hauteur uniquement** (`locationVerticalPadding` **2 → 0** quand l'emplacement est déplié — « les parents cèdent la place aux enfants ») ; plancher **`TreeHierarchy.minRowHeight = 40 dp`** appliqué à **tous** les espaces (colonnes trailing Actions : branches, paths, feuilles, sœur, sous-lignes) ; hit-target ≥ 40 dp à préserver (contrainte Option A de V4-08). Paramètres de densité **dans `TreeHierarchy`**, pas de second moteur. Hauteur d'emplacement isolé (chaîne < 2) : compacte, pas de path.
- **ID :** ARB-10 (enrichit). **[IMPL]** réceptionné (police 15 « taille réceptionnée »).
- **Remplace :** valeurs 13,5/12,5 sp et padding 3/1 (V4-08-C1) **[SUPERSEDÉ]**.

### D-ARB-02 — `(n)` et total $ des emplacements : trajectoire complète
- **Source :** V4-08 §1.1 ; V4-08-C1 ; V4-08-C2 ; V4-12-compteurs §2 ; UX-04 D7.
- **Comportement (état final) :** pour **emplacements et contenants** : `Nom (N)` **au titre** (V4-12) ; **plus** de total $ ni de `(n)` sur la ligne principale ni dans la sous-ligne ; **total sous-arbre en sous-ligne** (exactitude : `loadedChildCount` + `subtreeFinancialTotal` inchangés) conservé pour les contenants ; **items** : pas de compteur. Étapes historiques : V4-08 (retrait de la ligne principale → sous-ligne info avec chemin·(n)·total) → V4-12 (compteur remonte **au titre**, chemin et compteur quittent la sous-ligne).
- **ID :** ARB-07/ARB-18/ARB-19 (déjà couverts) — **ajouter** la note « contenants-items » : V4-08 disait que les *contenants-items* gardaient `(n)`/total en ligne principale (hors mandat « emplacements ») — **[SUPERSEDÉ]** par V4-12 qui applique `Nom (N)` à emplacements **et** contenants.
- **Effet collatéral documenté :** lignes d'emplacement redeviennent mono-ligne (pas de second texte permanent).

### D-ARB-03 — Formation / séparation / reconstruction des chaînes (algorithme complet)
- **Source :** V4-08-C1 §1 ; V4-08-C2 §2 ; V4-11 §2.3 ; V4-11-C1 §2.1–2.3 ; ACT-04 §2.3 ; UX-04 D4.
- **Comportement :**
  1. **Pré-condition de seuil :** une chaîne n'existe que si **≥ 2** ancêtres structurels **dépliés** consécutifs (V4-08-C1). Un emplacement isolé garde une **ligne compacte normale**.
  2. **Éligibilité (`_isPathEligible`) :** structurel (emplacement/contenant) ; **n'héberge pas de feuilles d'action directes** (ACT-04 : remplace la vérification `actionsFor(target)` ancienne) ; hors **révélation de segment** active (`_pathRevealId`).
  3. **Stand-alone (`_mustStandAlone`) :** un emplacement/contenant **déplié** qui affiche **déjà** un enfant matériel **non-emplacement** (item/contenant) **ou plusieurs** enfants → **ligne propre** ; les ancêtres encore admissibles restent condensés (ex. `Inventaire › Appartement` **puis** `Chambre` seule avec ses enfants). Parent avec **plusieurs pièces ouvertes** = lignes séparées (conforme, limite de réception V4-11-C1).
  4. **Reconstruction :** emplacement **replié** (plus d'enfants matériels affichés) → rééligible, chaîne reconstituée.
  5. **Indépendance :** ni la **visibilité** ni l'état de **révélation** des feuilles d'Actions (`_actionsRevealed`) n'influent sur la condensation (V4-11-C1 ; **annule** la règle V4-11 §2.3 « `_canCondense` faux si sous-arbre visible contient des `ActionsLeafRow` »).
  6. **Interactions du segment :** tap segment → représentation arborescente normale (révélation) ; interaction ailleurs → **recondensation** ; clés Y `path-…` pour l'ancrage au décompactage (V4-11-C2) ; sémantique `expanded:` sur branches.
  7. **Graphique :** `TreeZoneLayout.computeEntries` + **`nestBoost`** pour les paths (restaure `nestLevel > 0` car `nestLevel == 0` = coque externe **non peinte**) ; réserve Zone C et plancher 40 dp sur les paths ; compteurs `(N)` appliqués aux **segments** de path.
- **ID :** ARB-16 (existant — **corriger E1**), ARB-05. **Remplace :** V4-11 §2.3 (couplage aux feuilles).
- **Justification inter-espaces :** path = **spécifique Actions** (V4-08-C2) ; Biens/Stock = padding ; À acheter = icon-only.

### D-ARB-04 — Trois présentations par espace (justifiées)
- **Source :** V4-08-C2 §2 ; UX-04 §2/§6.
- **Comportement :** Biens/Stock : lignes compactes (titres+icônes+embranchements), hauteur réduite surtout si déplié. À acheter : **ancêtres dépliés = icônes seules**, titre en **sémantique** (nœud **reste** dans la liste ; besoins d'achat en lignes normales ; priorité visuelle aux besoins). Actions : chemin dynamique `A › B › C`. **Pas** de condensation chemin/icônes-only pour Stock/Biens/À acheter-chemin (« réservée à Actions »).
- **ID :** ARB-05/06 déjà présents — enrichissement : *Option B/C de V4-08 documentées comme alternatives écartées/retenues* : **A** (hauteur) retenue partout ; **B** (icônes seules) retenue **uniquement À acheter** ; **C** (chemin) retenue **uniquement Actions**.

### D-ARB-05 — Déploiement progressif, états conservés, révélation Actions
- **Source :** V4-11 §2.1–2.2 ; V4-11-C1 §2.2–2.3.
- **Comportement :** les controllers des 4 espaces (IndexedStack) **ne sont pas réinitialisés** à la navigation. Actions : entrée d'onglet → `reloadActionsOnly()` (données) **sans** reset `_expanded` ; `reload()` post-premier chargement **préserve** l'expansion utilisateur ; `_defaultsApplied` distingue défaut/consultation. **Défaut** : emplacements ouverts pour le parcours matériel, **intentions masquées** via `_actionsRevealed` (**distinct** de `_expanded`). **Premier tap** sur nœud déjà ouvert portant des Actions → **révélation** ; tap suivant → **repli**. Ouverture utilisateur = **un nœud à la fois** (`toggleExpanded`), pas de cascade ; `ensureExpanded` réservé aux parcours intentionnels (**création d'action** révèle le chemin/host). Refresh/reload ne rouvre **pas** les ancêtres des hôtes d'action.
- **ID :** ARB-17 + ACT-06 (enrichit) ; NAV-02 (conservation état).
- **Remplace :** « tous les hôtes d'action ajoutés à `_expanded` » (comportement initial V4-11).

### D-ARB-06 — Centrage vs ancrage (politique finale)
- **Source :** V4-11 §2.4 ; V4-11-C2 §1–2.
- **Comportement :** `TreeRestingAlign` : centrer **uniquement** si `_childTop == null` **ou** `(slotChanged && allowRecenter)` (politique V3-06-J **restaurée**). Les variations de hauteur de contenu **conservent** le top précédent (déploiement autour du point de consultation). IME / quick-add / info : `allowRecenter` faux → top **tenu**. Centrage **initial** conservé. `TreeRowYAnchor` (`lib/app/tree/tree_row_y_anchor.dart`) : mesure Y list-locale, correction `jumpTo` du delta **après 1–2 frames**, résolution des clés `path-…`. Branché : Biens/Stock/À acheter (expand, info, quick-add) **et** Actions (expand/révélation, info sous-ligne, reveal/clear path). Limite : si clamp (contenu remplit le viewport), déplacement minimal ; pas d'indicateur décoratif d'ancrage.
- **ID :** ARB-11, ARB-12 (enrichissent).
- **Remplace :** V4-11 §2.4 « recentrage à chaque layout tant que contenu < viewport » **[SUPERSEDÉ]** (cause des sauts, surtout Actions/arbres courts).

### D-ARB-07 — Harmonisation UX-04 : matrice de divergences et classification
- **Source :** UX-04 §1 (D1–D11), §3, §4, §6.
- **Comportement :** corrigé : clés de ligne Actions **nues** (`node.id`/`action.id`, paths `path-…`) — sinon ancrage **inopérant** ; `minRowHeight` 40 ; Zone C (`actionColumnWidth`) réservée sur branches et paths Actions (contenu métier **seulement** sur feuilles) ; `TreeZoneLayout.computeEntries` unique (supprime `_zoneSpansForActionsSlots`) ; **rappel Actions via `_ix.openReminderEditor(..., isAction: true)`** (sinon hold ancre non alimenté) ; **plus de `pressArmed` sans drag** côté Actions (scroll bloqué) ; compteurs `directChildCount`/`ensureDirectChildCounts` (ex-`directMaterialChildCount`) ; états vide/erreur/chargement via **`TreeEmptyMessage`** partagé (spinner sémantique) ; `Semantics expanded:` sur branches Actions. **Aucune palette modifiée** ; composition **60 % / 11 % / 51–79 %** inchangée.
- **Préservé (C — justifié) :** D9 À acheter titres masqués ; D10 projection/FAB/sœur/rappels/path/**no-drag** ; D11 valuation/objectifs/niveaux Stock. Drag « organise » **refusé volontairement** côté Actions.
- **ID :** ARB-09/10/12/13/14/15, ACT-05/07 (déjà largement couverts) ; ajout : **dette** E19 (press detector Biens local).
- **Correctif build annexe C4 :** `LaunchTheme` parentait `LaunchTheme.mineral` → `ResourceCycle` lint bloquant ; défaut Minéral **inliné** dans les **4** `styles.xml` → **DEM-01** (enrichit).

### D-ARB-08 — Géométrie des guides (acquis C7 à ne pas perdre)
- **Source :** V4-05-C7 §2.
- **Comportement :** icône **18** ; axe de guide au **bord gauche du slot** (`branchFromIconLeft` **3**) ; coude minimal **`minElbowRun` 11** ; **`indentPerLevel` 16** (= 3+11+2) ; **`maxVisualIndent` 80** (5 pas ; au-delà les axes fusionnent) ; dernier enfant `continuesBelow` faux → coude en L, pas de traversée du disque icône. Cause du « rail » antérieur : coude ≈ 12−2−9 ≈ 1 px. Mesure Motorola : horizontaux ≈ 18–23 px (~11 dp) ; axes distincts (26/54/82…). **Filiation :** verticales d'ancêtres = **gris neutre** ; coude/descente = accent adouci de la nature de l'élément (`guideAccentFor`, **lerp 0,28**).
- **ID :** ARB-01/02/03 (valeurs déjà présentes 3+11+2) — **ajouter** `maxVisualIndent 80`, lerp 0,28, règle « verticales neutres / coude accentué ». **[IMPL]** (réception C7 : « palette approuvée utilisateur »).

### D-ARB-09 — Palette titres/icônes (C7)
- **Source :** V4-05-C7 §2.
- **Comportement :** `titleLocation #287C83` · `titleContainer #4279BD` · `titleItem #92702C` · `titleStockProduct #38875B` · `titleToBuyNeed #8660B5` · `titleAction #C16B48`. Emplacement/contenant = même identité dans les 4 espaces ; **feuille `item` : couleur selon l'espace** (`inventoryTitleColor(type, space:)`). AppBar/chrome = `petroleum #0B3D3A` (marque), distinct du bleu pétrole arborescent. Drapeau Actions : **plein si origine objectif, contour si manuel** (feuilles seulement, V4-05-C4 §2.1).
- **ID :** CHR-04 (enrichit — vérifier valeurs). **Attention :** depuis V4-UX-01…03 les couleurs dépendent de l'**harmonie** (21) ; ces hex = **Minéral/historique C7** — marquer « valeurs par harmonie : voir CHR-01/04 ».

---

## 3. TAC — Gestes et interactions (détails manquants)

### D-TAC-01 — Centralisation retrait/suppression (matrice LTR)
- **Source :** V4-15-C2 §1–2 ; V4-16-ajust §3.
- **Comportement :** **retirés des fiches** : Biens bien/bien-contenant : *Retirer de l'inventaire* + *Supprimer* (aucune barre secondaire) ; Biens emplacement : *Supprimer* (**reste** : *Transformer en contenant*) ; Stock produit : *Supprimer* (**reste** : *Mouvements de stock*) ; À acheter besoin : *Supprimer* (**reste** : *Acheter*, *Abandonner*). **LTR (→)** : Biens emplacement non racine : **Renommer · Supprimer** ; Biens bien/bien-contenant : **Renommer · Retirer · Supprimer** ; Stock produit : **Renommer · Supprimer** ; À acheter besoin : **Renommer · Supprimer** ; **racines : pas de swipe**. **RTL (←) inchangé** : objectifs (Biens), Acheter/Abandonner (besoins). Actions : retrait via swipe dédié (feuilles). Aide « Gestion » → pointe vers le balayage droite. Règles métier, protections (enfants, actions liées, racines), motifs de retrait, historique : **inchangés** ; mécanismes d'exécution/dialogues **retirés de `InventoryCreationScreen`**. Réutilise `TreeGesturePolicy`, `TreeSwipeRow`, confirmations arbre ; **aucune action inapplicable ajoutée**.
- **ID :** TAC-05 (enrichit) ; FIC-01 (retraits) ; **NOUVEL ID suggéré : TAC-12 « Retrait/suppression exclusivement au balayage »** (décision de centralisation).
- **Remplace :** V3-06-I (Renommer + Retirer + Supprimer en LTR : confirmé) ; V3-03-B (RTL « Vendre/Donner/Réparer/Aucun » : voir E2).

### D-TAC-02 — Valorisation inline : ouverture, validation, géométrie
- **Source :** V4-07-C1 §1 ; V4-11-AUD §1.2–1.4/4 ; V4-05-C4 §2.3 ; V4-16-ajust §1.
- **Comportement :**
  - **♥ (Biens arbre)** : **tap simple = cycle 1→2→3→4→5→1, persistance immédiate** (même principe que niveau Stock). **Appui moyen Zone B** (`TreeRowPressDetector` isolé) = ouvre l'**édition brouillon** : cœur cliquable (cycle brouillon) + **✓ / ×** (plus de roulette 1–5).
  - **$ (Biens arbre)** : **roulette conservée** ; **appui moyen sur Zone B = ouvre l'édition** ; appui moyen sur le **corps de ligne** = info (inchangé) ; édition inline `✓ Valeur ×` : **valeur fixe** en Zone B ; **✓ en overlay à gauche** ; **× en Zone C** (remplace le `+`) — pas de saut de taille/emplacement ; persistance **brouillon de session puis ✓** (financier).
  - Fiche : ♥ = 5 cœurs cliquables (1…5) ; financier = roulette.
- **ID :** TAC-08 (réécrire, voir E6) ; BIE-02. **[IMPL]** ; réception tactile du medium Zone B **en attente** (V4-07-C1 §3).

### D-TAC-03 — Cycle rapide de fréquence (détails comportementaux)
- **Source :** V4-05-C5 §1–3 ; contrats §4.4/§4.5.
- **Comportement :** `ReminderDefaults.quickCycleDays` / `nextQuickCycleDays` : **1 → 3 → 7 → 14 → 30 → 1** ; tap trailing `N🔔` sur **rappel actif Actions seulement** ; **sans sous-ligne**. **Valeur hors grille** (ex. `2`) : conservée jusqu'au tap ; le tap suivant **avance au preset strictement supérieur** (observé : `2` → `3`). Comportement pour valeur **> 30** non précisé (**présumé** retour à 1 — **non vérifié**). Chaîne : `InventoryEngine.cycleReminderInterval` → `setReminderInterval` → **nouvel `anchor_at` = maintenant** et recalcul d'activation (contrats §4.5·3) — **chaque tap réinitialise le cycle** et re-planifie. **Bug corrigé C5 :** le trailing était **dans** `TreeRowPressDetector` (press de ligne absorbait le tap) → sorti du détecteur, comme en Stock. `reminder_quick_cycle_test` protège presets + custom.
- **ID :** TAC-07 (enrichit) ; RAP-01 ; FIC-05.

### D-TAC-04 — Édition d'intervalle en arbre : zone tactile (bug V4-16)
- **Source :** V4-16-ajust §2.
- **Comportement :** `ReminderIntervalEditTrailing` : ✓ + roulette + × **entièrement** dans la zone tactile ; **cause** : ✓ positionné `left: -actionW` **hors** des bornes hit-test du `SizedBox` → le tap atteignait le corps de ligne → **annulation** sans `setReminderInterval`. Commit inchangé : `setReminderInterval` + `reloadActionsOnly`. **Règle générale (déjà TAC-10 « géométrie ✓ hors Zone B »)** : tout contrôle en overlay doit être **dans** le hit-test de son hôte. **Voir E15** (déclencheur d'ouverture non spécifié).
- **ID :** TAC-10 (enrichit).

### D-TAC-05 — Roulettes : constantes tactiles et conflits de gestes
- **Source :** V4-11-AUD §1.3, §4.1–4.3, §2.1.
- **Comportement :** hit opaque sur **tout le viewport** du composant (`ColoredBox` transparent, y compris bandes masquées — V3-06-H-C2) ; `NotificationListener` absorbe les notifications de scroll du wheel ; arbre (`showChrome: false`) : **`touchSlop` plateforme local** (`kTouchSlop`) pour ne pas hériter du **slop drag 56 dp** ; édition ouverte → la roulette **gagne le vertical** ; hors édition → medium press **ouvre** ; zone **Zone C voisine** (✓/×/+) : ne pas élargir le hit vers la droite ; **frontière sûre** d'un éventuel élargissement : **intérieur de Zone B (56 × hauteur de ligne)** sans empiéter Zone A/C. Quick-add : hauteur **fixe 34** (le stretch plein-cellule V3-06-H-C2 a été **ramené** pour éviter le blocage `IntrinsicHeight` + `ListWheel`, V3-STAB-01-C2).
- **ID :** FIC-03 / **NOUVEL ID suggéré : FIC-06 « `InventoryCompactRoulette` — contrat tactile et dimensions »** (voir D-FIC-02).

---

## 4. BIE — Biens (détails manquants)

### D-BIE-01 — Objectifs ↔ actions : cycle de vie complet (V4-13)
- **Source :** V4-13 §1–2/§6 ; contrats §3.4 ; V4-ACT-02 §1/§3.
- **Comportement :**

| Transition | Comportement |
|---|---|
| Aucun → Vendre/Donner/Réparer | Création de l'action `objective_*` correspondante, **sans rappel**, titre « Vendre »/« Donner »/« Réparer » |
| Objectif inchangé | **No-op** (pas de duplication ; **pas de recréation** après retrait manuel) |
| Changement d'objectif | **Actualisation in-place** : **même `id`**, notes **conservées**, **titre/`origin` mis à jour** ; rappel lié conservé (même id) |
| Objectif → Aucun | Retrait de l'action d'`origin` objectif précédente (**cascade rappel** SQLite) |
| Actions manuelles | **Jamais** modifiées ; une action manuelle « Réparer » n'empêche pas l'action d'origine (anti-doublon sur `(target, origin)`) |

  **Validation unique** : l'enregistrement de la fiche Biens (ou le balayage objectif arbre → `updateItemObjective`). **Bouton « Ajouter une action » retiré** de la fiche (hook `onCreateAction` / `_createActionFromGoodsFiche` supprimés ; libellé retiré). **Annuler la fiche = aucune persistance.** Restitution : `reloadActionsOnly` après création/édition Biens + refresh à l'onglet. **Retrait manuel d'une action d'origine objectif** : objectif **conservé**, **pas de recréation**. **« Aucun » (retrait d'objectif) = fiche Bien uniquement** (V4-ACT-02).
- **ID :** BIE-03 / REL-02 / RET-05. **Remplace :** contrats §3.4 « retirer puis créer » (**E3**). **Limite :** le retrait → Aucun reste une suppression SQL (pas de « détachement »).

### D-BIE-02 — Création d'action depuis un bien : balayage
- **Source :** V4-ACT-02 §1 ; V4-ACT-06 §3 ; V4-13 §2.1.
- **Comportement :** balayage gauche Biens (item/item_container) : cran **« Créer une action »** **remplace « Aucun »** → fiche Action avec le bien **préassocié** (`fixedTarget`), **n'altère pas l'objectif** ; autres crans : Vendre/Donner/Réparer.
- **ID :** ACT-03 / REL-01 / TAC-06 (**E2**).

### D-BIE-03 — Unicité des noms Biens : règle exacte, portée, doublons historiques
- **Source :** V4-ACT-02 §3.6 (contrats) ; V4-ACT-03 §3–6/§11.
- **Comportement :**
  - **Clé** : `uniquenessKey(name) = TitleLinguistics.normalize(name)` (minuscules, repli accents, compression espaces, assouplissement ponctuation **déjà** présent dans `normalize`) — **sans** `interpret`, synonymes, abréviations productives, orthographe approximative/fuzzy. Titre **stocké** inchangé (`normalizeForStorage` : trim + plafond **80** + non-vide).
  - **Portée** : `item` + `item_container` dans `space = goods` uniquement, **indépendamment de l'emplacement**. **Hors portée** : emplacements (**ouvert** OUV-01), Stock, À acheter (besoins), titres d'actions.
  - **Parcours couverts** : `createNode`, `renameNode`, `_writeItemDetails`, `_createGoodsContextNode`, acquisition → Biens, conversion location→contenant / changement de kind (l'**entrée dans le domaine** d'unicité vérifie toujours la collision), fiche Biens créer/enregistrer, création rapide arbre, renommage rapide, `createActionWithNewGoodsContext`, création indirecte (fiche Action).
  - **Erreur** : `duplicateGoodsName` avec `conflictNode` + `conflictLocationLabel` (présentation future) ; `listGoodsNameMatches(name)` → identité, `parentName`, `pathLabels` (racine→nœud).
  - **Doublons historiques** : **aucune** fusion/suppression/renommage automatique ; un nœud **déjà** `item`/`item_container` peut **réenregistrer le même** `uniquenessKey` (coexistence tolérée) ; toute **création** ou **renommage vers** une clé déjà prise par **un autre id actif** est **refusé**.
  - **Homonyme à la saisie (fiche Action, mode création)** : présenter **nom + emplacement**, permettre l'**association explicite** ; pour créer un **autre** bien : **qualifier** le nom.
  - **Conséquence/limite (E14)** : acquisitions Biens successives du même libellé de besoin **refusées** tant qu'un homonyme existe ; l'UI d'association explicite hors fiche Action **n'existe pas** → candidat **OUV**.
- **ID :** LIN-02 (enrichit) ; BIE-01 ; **NOUVEL ID suggéré : OUV-03** pour E14.

### D-BIE-04 — Cœur sentimental gradué
- **Source :** V4-16-ajust §1 ; V4-07-C1.
- **Comportement :** composant **`SentimentalHeartIndicator`** (`inventory_ui.dart`) ; **couleur unique** `InventoryColors.sentimentalHeart` (contour, remplissage, graduations) ; remplissage **bas → haut**, fraction `rating / 5` ; **4 traits de graduation** sur la **paroi gauche** (niveaux 2–5), **absents** au niveau 1, **masqués dans la zone remplie** (pas de trait blanc) ; **niveau 5 = cœur entièrement rouge uniforme**. **Mutualisé** : arbre Biens (affichage + édition inline) ; fiche création/modification (`InventoryValuationField` — mode + sélecteur 1–5).
- **ID :** BIE-02 (enrichit) ; **NOUVEL ID suggéré : BIE-07 « Indicateur sentimental gradué »**.

### D-BIE-05 — Valorisation : règles V3 (à vérifier dans BIE-02)
- **Source :** Inventory-v3 §6/§5 F04.
- **Comportement :** valorisation **exclusive** : montant financier **ou** cœurs (1–5), jamais les deux ; le montant = **estimation manuelle de revente actuelle** (ni prix d'achat, ni coût de remplacement, ni valeur comptable ni prix de marché) ; `purchasePriceCents` = champ **distinct facultatif** ; **pas** de date d'estimation, d'historique, de dépréciation, de recherche de prix. **Roulette financière** : cran **5 $ = 500 cents** (`financialStepCents`), index max **20 000** (`financialMaxStepIndex`), plafond **100 000 $**, pas de clavier (UX-CORR-05), valeur **hors cran legacy conservée jusqu'au premier geste** (`_offStepCents`, **fiche seulement** ; arbre/quick-add : indexation stricte aux crans 5 $). Objectifs : `none|sell|donate|repair` (colonne `nodes.objective` texte, **sans CHECK SQL**) ; objectif **≠** retrait (un seul objectif à la fois ; « don » objectif ≠ retrait motif don).
- **ID :** BIE-02/BIE-03. **Retrait** : `withdrawItem` + `WithdrawalReason` (perte, don, bris, vente).

### D-BIE-06 — Emplacement → bien-contenant, renommage rapide
- **Source :** Inventory-v3 §5 F03 (V3-06-I).
- **Comportement :** `convertLocationToItemContainer` depuis la fiche (**même id, descendants conservés**) ; renommage rapide via `_QuickAddRow` (**nom brut**, pas de recreate) ; acquisition : destination affichée **commitée sans défilement préalable** (`InventoryParentField` sync). Réserve V3 : « rename modifié non protégé comme brouillon create » (non bloquant).
- **ID :** BIE-01 / TAC-11 (enrichit).

---

## 5. STO — Stock

### D-STO-01 — Graduation cinq niveaux : correspondance et migration
- **Source :** V4-04-C2 §1–2 ; contrats §6 ; V3 §6.
- **Comportement :**

| Affichage | Proportion | Stockage `nodes.quantity` |
|---|---|---|
| 1 | 1 | 4 |
| 3/4 | 0,75 | 3 |
| 2/4 | 0,50 | 2 |
| 1/4 | 0,25 | 1 |
| 0 | 0 | 0 |

  `StockLevel` : ajout `threeQuarters` ; CHECK Stock `quantity IN (0,1,2,3,4)` (schéma 21 à l'époque) ; migration 20→21 `alterTable(nodes)` **données préservées** (schémas < 20 : reconstruction vide — politique inchangée) ; signification des soldes `0/1/2/4` **inchangée**, `3` devient admissible ; `parseLabel` accepte encore `½` et `¼` (compat) ; `InventoryStockLevelStepper` + pastille arbre **réutilisés**, ergonomie/dimensions/gestes **inchangés** ; seed : un produit par niveau ; Biens/À acheter : quantités non touchées. **Cycle tap niveau Stock** : un tap = un cran (grammaire « un tap = un cran », V4-11-AUD §1.1). Rappels : seul niveau **0** suspendait (**legacy — E8**).
- **ID :** STO-01/STO-03 (corriger E7). **[IMPL]** ; test `stock_quantity_test`/`stock_engine_test`.

### D-STO-02 — Stock sans rappel (conséquences données)
- **Source :** V4-05-C6 §1–3, §7.
- **Comportement :** `TreeGesturePolicy.reminderEligible` **toujours `false`** ; `configureNodeReminder` **refuse** toute cible nœud ; mutations intervalle/enable/snooze **refusées si `action_id` null** ; `isReminderEffectivelySchedulable` = faux pour nœud ; `reconcileAll` ne replanifie que les Actions ; niveau Stock → **cancel OS** seulement. UI : **pas** de trailing `N🔔`, panneau, fréquence en fiche pour Stock/À acheter ; plus de **chip consultation rappel nœud** en sous-ligne. **Données legacy** : lignes `node_id` **conservées** (SQLite), pas de conversion en Actions, pas de suppression silencieuse, **pas d'UI de purge** ; **acquisition/abandon** À acheter peut encore retirer un rappel legacy du besoin ; `deleteReminder` disponible ; restauration d'une sauvegarde ancienne **réimporte** les rappels nœud (non planifiés) ; prefs appareil : **uniquement** `target_kind=action`. **Aliments périssables : reportés, non anticipés.**
- **ID :** STO-02/DON-04 (enrichit). **Remplace :** arbitrages C2–C5 d'admissibilité Stock/À acheter.

---

## 6. ACH — À acheter

### D-ACH-01 — Icon-only : règle exacte
- **Source :** V4-08-C2 §2 ; UX-04 D9 ; REF-05 §3.2 (`toBuyIconOnly` préservé).
- **Comportement :** ancêtre **structurel ET déplié** → icône seule ; titre en **sémantique** ; **nœud reste dans la liste** ; besoins d'achat (feuilles) en lignes **normales** ; guides inchangés. (Déjà ARB-06/ACH-02 — **aucun détail manquant** hors citer la classification **C (justifié)** en UX-04.)

### D-ACH-02 — Acquisition et rappels legacy ; contexte seed
- **Source :** contrats §4.8 ; V4-05-C6 §3 ; V4-08 §1.2.
- **Comportement :** acquisition **ou** abandon : **supprimer** le rappel du besoin et annuler Android, **aucun transfert** vers le bien/produit acquis (**APPROUVÉ**). Acquisition → **nouveau bien/produit** : indicateur non consulté **posé** sur destination ; acquisition → **liaison existant** : **pas** de pose. Seed À acheter : besoins rattachés à un **contexte matériel** (organisation existante, « sans nouvelle relation métier ») — fixture de test uniquement.
- **ID :** ACH-03/04, DON-06.

---

## 7. ACT — Actions (détails manquants)

### D-ACT-01 — Projection : règles par cas
- **Source :** V4-ACT-04 §2–3 ; contrats §3.2.
- **Comportement :** index `_hostedByParent` : chaque action **hébergée sous le `parentId` du bien cible** (ou le nœud lui-même si racine) ; `_projectedIds` = emplacements + **hosts** + ancêtres (le bien n'y figure **plus** pour porter ses actions) ; `visibleRows`/`toggleExpanded`/`hasExpandableContent`/`createActionForGoods` basés sur les actions **hébergées**.

| Cas | Résultat |
|---|---|
| Bien sous contenant/emplacement | Feuille sous le **parent** ; bien absent s'il n'est ni host ni ancêtre |
| Plusieurs actions / même bien | Plusieurs feuilles sous le **même** host ; sous-ligne = même nom de bien |
| Plusieurs biens / même parent | Feuilles sous ce parent, ordre ≈ `sibling order` des cibles |
| Contenant avec actions + descendants | Contenant = host de ses descendants ; **ses propres actions** sous **son** parent |
| Action sur emplacement | Hébergée sous le **parent** de l'emplacement |
| « À classer » | Host possible ; **masqué si vide** |
| Retrait de la dernière action | Recalcul ; le bien n'est plus requis ; l'emplacement d'accueil reste selon les règles d'emplacements |

  Rename/move du bien suivis via `target` (`reloadActionsOnly`/`getPath`). Pas de seconde table.
- **ID :** ACT-01 (enrichit). **Remplace :** « bien comme niveau Actions » (RET-02, déjà présent).

### D-ACT-02 — Sous-ligne de feuille et de branche
- **Source :** V4-ACT-04 §2.2 ; V4-12-compteurs §2.2/§2.3 ; V4-05-C4 §2.4–2.5.
- **Comportement :** feuille : `ActionConsultationBody.associatedGoodsName` = **nom du bien en tête**, puis origine / précisions / rappel ; **affiché uniquement dans l'arbre Actions** (la bulle cloche reste inchangée) ; titre d'action **non modifié** ; pas de sous-ligne supplémentaire ni ouverture forcée. Origine : libellé sobre `Manuel` / `Objectif · …` + drapeau plein (objectif)/contour (manuel). Précisions : visibles en sous-ligne si non vides. **Branches Actions** : sous-ligne matériau via `InventoryInlineSheet` au **même geste** (appui moyen / `onMediumHold` + `TreeRowYAnchor`) — **lève** le refus V4-05-C4/C3 §3.1 ; **sans total $** (pas de cache totaux Actions) ; `showEditButton: false`. « Pertinent · … » conservé en arbre Actions (V4-15-C1 §5).
- **ID :** ARB-19 (couvre une partie) ; **NOUVEL ID suggéré : ACT-08 « Sous-ligne de feuille d'action (nom du bien en tête) »**.

### D-ACT-03 — Création transactionnelle Bien–Action
- **Source :** V4-ACT-05 §2–5 ; V4-ACT-06 §2 ; contrats §3.3.
- **Comportement :** `createAction` (bien existant admissible) avec paramètre `awaitingSheetConsultation` (défaut `false` = fiche présentée) ; **`createActionWithNewSimpleGoods`** : bien simple (`NodeType.item`, nom seul, quantité défaut) + action manuelle dans **une** transaction `_run` ; `parentId` null → `ensureUnfiledGoodsLocation` (« À classer ») ; unicité avant insert ; **échec → rollback total** (aucun bien ni action — prouvé par tests refus doublon / titre invalide) ; bien `awaitingSheetConsultation = true`, action `false` (fiche présentée) ; `createActionWithNewGoodsContext` conservé. Création d'un nouveau bien malgré un match → **refus** `duplicateGoodsName`. Matches **listés sans association automatique**. Moment : **à la validation** de la fiche Action (**rien avant**).
- **ID :** **NOUVEL ID suggéré : ACT-09 « Création transactionnelle Bien+Action »** ; DON-03 (enrichit).

### D-ACT-04 — Fiche Action : modes, sélecteur, titre, édition
- **Source :** V4-ACT-06 §2–4 ; contrats §3.3.
- **Comportement :** ouverture **sans préassociation** (FAB) ou avec `fixedTarget` (swipe Biens) ; **titre manuel initialement vide** (ne **jamais** préremplir avec le nom du bien — FAB, balayage, sœur, fiche) ; association **obligatoire à la validation** seulement ; sélecteur hiérarchique **plein Inventaire** (`loadAllAdmissibleGoodsTargets`) : **emplacements pour le contexte**, **biens/contenants admissibles** pour l'association ; **mode sélection** : contexte parental + bien, commandes `+ · ↓ · ↑` ; **mode création** : `+` remplace le sélecteur par champ « Nouveau bien » (**nom seul suffit**), **retour au mode sélection sans perdre intention/précisions** ; **édition : bien associé toujours en lecture seule** (pas de changement de bien) ; rappels/précisions inchangés ; enregistrement `createAction` ou `createActionWithNewSimpleGoods`. **Retirés** : `+` de ligne/chemin Actions ; triple clic emplacement → roulette de biens ; callbacks orphelins `onOpenFullCreate`/`openQuickCreateForTarget` ; **création d'emplacement depuis Actions : interdite**. **FAB** (bas droite) : fiche libre, y compris espace vide.
- **ID :** ACT-02 (enrichit) ; FIC-01/FIC-02 ; **NOUVEL ID suggéré : ACT-10 « Fiche Action — modes et validation »**.

### D-ACT-05 — Sœur par triple clic
- **Source :** V4-ACT-02 §3.3/R3 ; V4-ACT-06 §3.
- **Comportement :** triple clic **sur une action** → création **sœur** inline : champ titre **vide** → validation ; même `target_node_id` ; **pas de roulette**, **pas de préremplissage** ; `awaitingSheetConsultation = true` (pose indicateur). **Contradiction interne contrats** : §3.2 liste « Écarté : saisie d'intitulé pendant la création rapide sœur » alors que §3.3/§3.7 (R3, tranché ACT-03) et ACT-06 retiennent la **saisie inline du titre puis validation** → **R3/ACT-06 priment** (plus récents) ; §3.2 à corriger (dette doc). Triple clic sur **emplacement** Actions : reset sans création (TAC-04 déjà).
- **ID :** ACT-04 (enrichit : titre vide, validation, pose).

### D-ACT-06 — Emplacement « À classer » (détails)
- **Source :** V4-ACT-03 §3.2/§7/§8 ; contrats §3.7.
- **Comportement :** `lib/core/domain/system_locations.dart`, id stable `…000020` (`SystemLocations.unfiledGoodsId`) ; enfant direct d'**Inventaire**, `siblingOrder = 0`, **épinglé en tête** lors de `reorderSiblings` ; **filtré** dans `getChildren` et la recherche **s'il est vide** ; réapparaît dès qu'il a du contenu ; protections rename/move/delete/convert → `systemLocationProtected` ; UI : swipe, drag, triple-clic sibling **désactivés**, fiche nom/position **verrouillés** ; **sélecteur de position, comptage, recherche** héritent de `getChildren` (masqué vide) ; sauvegarde : nœud normal à id stable, pas de migration schéma ; `ensure` réaffirme les invariants ; **pas d'indicateur non consulté** ; contenu : comportements **ordinaires** (déplaçable hors de l'emplacement, consultable) ; **n'autorise pas** de créer un bien simple **directement** sous Inventaire hors de ce dispositif.
- **ID :** DON-05 (enrichit) ; ARB-19/REC-01 (recherche : masquage si vide).

### D-ACT-07 — Indicateur « fiche non consultée » (détails)
- **Source :** V4-ACT-02 §3.8 ; V4-ACT-05 §2.3–2.4/§5 ; V4-ACT-07 §2–3.
- **Comportement :**
  - **Représentation** : `TreeUnconsultedIndicator` (`tree_hierarchy.dart`) = **slot fixe 8 dp** à gauche du gutter (avant les traits), point couleur **`mintDeep`** ; présent ou absent, **même largeur** → aucun décalage d'indentation/Zone C ; appliqué aux lignes nœud (Biens/Stock/À acheter) et branches/feuilles Actions ; **chemins condensés, sous-lignes, création rapide/sœur : slot vide** (alignement).
  - **Poseurs** (matrice complète §3.8) : triple clic rapide (3 espaces) → nœud **vrai** ; objectif→action → action **vrai** ; acquisition → **nouveau** bien/produit → destination **vrai** ; acquisition → existant → **non** ; création indirecte bien (fiche Action) → bien **vrai**, action **faux** ; triple clic sœur → action **vrai** ; FAB/balayage → fiche Action → action **faux** ; fiches Créer/« + » continue/`+` ligne/sélecteur `+` → **faux** ; « À classer » / racines → **faux**.
  - **Levée** : `markNodeSheetConsulted`/`markActionSheetConsulted` (**idempotentes, définitives**) à `initState` de la **fiche complète en édition** (`existing`) — **y compris si l'utilisateur annule ensuite** ; sous-ligne seule, cloche, renommage rapide, simple expansion **ne lèvent pas** ; move/rename/update **conservent** le flag ; cache arbre/projection Actions rafraîchi **immédiatement** (`_applyConfirmedNode`/`reloadActionsOnly`).
  - **Persistance** : colonnes `nodes.awaiting_sheet_consultation` et `actions.awaiting_sheet_consultation` (bool, défaut `false`) ; migration Drift `from < 24` → **historique = déjà consulté** ; backup données **9** (champ exporté ; imports 1–8 `putIfAbsent(…, false)`) ; restore/redémarrage : valeur restaurée telle quelle.
- **ID :** DON-06 (enrichit) ; TAC-11 ; ARB-09.

---

## 8. FIC — Fiches et sélecteurs

### D-FIC-01 — Usages du sélecteur hiérarchique (matrice V4-17)
- **Source :** V4-17 §1–4 ; V4-14-C10 §1 ; V4-ACT-06 §2.
- **Comportement :** `InventoryHierarchyStepSelector` = UI partagée : parent · sélection · **`+` · ↑ · ↓** · surface **80 dp** · **pas de scroll interne** ; `HierarchyStepOption` (id, label, depth, childCount?, node?) ordre **DFS** ; `InventoryParentField` charge les candidats de containment puis **délègue**. Boutons dans le champ, centrés verticalement à droite, ordre **`+ | ↑ | ↓`** ; **limites : flèches désactivées** (couleur atténuée, `onPressed` null) ; ↑ = position admissible **précédente**, ↓ = **suivante** (DFS) ; `+` = création rapide (`TreeTrailingButton`). Mécanismes **retirés** : `ListView`, geste eager, clip de bande, `ScrollController`, verrou fiche `InventoryThumbScrollLock` ; `InventoryThumbBody` simplifié (scroll fiche normal). **Dropdown / `compactRoulette` retiré.**

| Contexte | Mécanisme | Particularité JUSTIFIÉE |
|---|---|---|
| Position — fiches Biens/Stock/À acheter | `InventoryParentField` → step | `+` = **créer un emplacement** ; compteurs ; **Inventaire centré** (hors parent) ; `allowRoot` / `forChildType` |
| Acquisition (À acheter → destination) | idem | idem |
| Cible bien — fiche Action | `InventoryHierarchyStepSelector` | `+` = **bascule mode nom** (E4) ; labels = noms de biens ; **profondeurs relatives** au contexte |
| Création rapide Actions (projection) | **supprimée** (ACT-06) | — (E5) |
| Roulettes financières / rappels / stock / durée | `InventoryCompactRoulette` | **Intactes** : besoins distincts |

  Réutilisation prévue ultérieurement : association d'un bien depuis une fiche Action (réalisée par ACT-06).
- **ID :** FIC-02 (enrichit, corriger E4/E5).

### D-FIC-02 — Roulette : contrat et dimensions
- **Source :** V4-11-AUD §1–2/4 ; V4-05-C1 §2/§4.
- **Comportement :** moteur unique `InventoryCompactRoulette` (`ListWheelScrollView` + `FixedExtentScrollPhysics(parent: BouncingScrollPhysics(decelerationRate: normal))`) pour montants, parents (legacy), cibles d'action (legacy), unités de durée. Sélection **centrée**, bande supérieure masquée (`ShaderMask`), aperçu de la valeur suivante.

| Contexte | Dimension (hauteur × largeur) | `itemExtent` | Chrome |
|---|---|---|---|
| Fiche (financier) | **48** × `Expanded` | **24** | Oui (bordure/fond, coins 12) |
| Arbre Biens $ / quick-add | **34** × **56** (colonne prix) | **17** | Non |
| Rappels sous-ligne (unité) | 34 / 17 | 17 | Non |
| Fiche Action (cible, legacy) | hôte 72 (viewport 48) | — | Oui |

  **Aucune accélération métier ni cran variable** : sensibilité = framework (pixels → indices via `itemExtent`) ; fling natif puis snap. **Steppers** `InventoryQuantityStepper` / `InventoryStockLevelStepper` (−/valeur/+, boutons 48×48) pour quantité (entier ≥ 1 / quarts) et niveau. Cellule Zone B = **56** de large (+ Zone C **40**).
  **Efforts (dérivés du code, non mesurés)** : 0→100 $ ≈ 20 crans ; 1 000 $ = 200 crans ; 5 000 $ = 1 000 crans ; 10 000 $ = 2 000 ; 100 000 $ = 20 000 crans (course drag arbre 340 000 dp). Lecture **[CONST]** : OK ≤ ~100–250 $ ; notable 500–2 500 $ ; **disproportionné ≥ ~5 000 $**. **[ORIENT] P1–P7** (hit plein-cellule Zone B ; hit-slop invisible ; fling plus long ; multiplicateur de cran selon vélocité ; mapping non linéaire ; retour clavier ; stepper monétaire) : **aucune décision** ; recommandation d'audit P1 → P3/P4 ; **P5/P6/P7 écartés en première intention** ; **clavier = dénaturation d'UX-CORR-05**.
  Points à conserver si un mandat les traite : plafond 100 000 $ et cran **5 $ en mode fin** (Décisions à trancher par mandat : cibles d'effort, P3 seul vs P3+P4, portée arbre/commun).
- **ID :** FIC-03 (enrichit) ; **NOUVEL ID suggéré : FIC-06**.

### D-FIC-03 — Fiche Action : fréquence/heure/précisions (V4-15-C1)
- **Source :** V4-15-C1 §1–3, §5, §7.
- **Comportement :** **Intention inchangée** (titre). **Précisions** : liste à puces éditables — ajout (`TreeStrokePlusIcon`), retrait (`Icons.close` via `TreeTrailingButton`), édition individuelle, **ordre conservé**, Action enregistrable **sans** précision ; persistance **colonne `notes`** (texte, points sérialisés en lignes `ActionNotes`, plafond **2000** via `_normalizeActionNotes`) — **pas** de nouveau champ ; restitution `ActionNotesList`/`ActionConsultationBody` : fiche (édition), sous-ligne Actions, bulle rappels. **Legacy** : **9** actions utilisateur à notes mono-bloc → **1 puce** chacune au chargement ; aucune migration destructive. **Pas** de sous-tâches, cases à cocher, échéances par point. **Fréquence fiche** : `ReminderIntervalDaysSelector` → `InventoryCompactRoulette` **1..90 j** (+ valeur legacy **> 90** conservée) ; **heure souhaitée** : `ReminderDesiredTimeSelector` = **deux** roulettes (h / min) ; valeurs observées : `30 j`, `08 h` / `00 min` (défaut produit 08:00). **`ReminderDurationControl` conservé** pour le panneau balayage (jours/semaines) — **distinct** de la fiche.
- **ID :** FIC-04/FIC-05/OBJ-01/OBJ-03 (déjà largement couverts) ; détail manquant : plafond 2000, 9 actions legacy, bornes 1..90 + legacy >90.

### D-FIC-04 — Fiches : retraits et conservations
- **Source :** V4-15-C2 §1 ; V4-13 §2.1.
- **Comportement :** fiches Biens/Stock/À acheter **sans** Retirer/Supprimer (voir D-TAC-01) ; fiche Biens **sans** « Ajouter une action » ; **conservées** : Transformer en contenant (emplacement), Mouvements de stock (Stock), Acheter/Abandonner (besoin). Fiche **ouverte** = **levée** de l'indicateur §3.8 (D-ACT-07).
- **ID :** FIC-01 (enrichit).

---

## 9. RAP / DON-04 — Rappels (détails manquants ; REC non concerné)

### D-RAP-01 — Contenu OS de la notification
- **Source :** V4-12-conso §1 ; AUD-12 §2.
- **Comportement :** titre OS = **titre de l'action** ; corps = **nom du bien** (même source `_bellEntryFor`/`BellReminderEntry` → `reminderNotificationPresentation` ; `ReminderNotificationPresentation` dans `reminder_models.dart`) ; **notes non utilisées** dans la notification (décision AUD-12 §2.3) ; `updateAction(title:)` et `renameNode` → `reconcileIds` du rappel actif (réécrit la projection **sans** toucher `anchor_at`/`interval_days`) ; payload `reminder_id=…;target_kind=…;target_id=…` (navigation seulement) ; titre/corps **figés à l'upsert** dans la projection SharedPreferences, d'où la nécessité du reconcile sur rename.
- **ID :** **NOUVEL ID suggéré : RAP-13 « Contenu de la notification OS »** ; RAP-05 (enrichit). **Remplace :** « Inventory » / « Un rappel demande votre attention. ».

### D-RAP-02 — Canal Android : historique et transition
- **Source :** V4-12-conso §2 ; contrats en-tête RAP-04-C3.
- **Comportement :** `inventory_reminders` (`IMPORTANCE_DEFAULT` 3, **supprimé** à `ensureChannel`) → **`inventory_reminders_v2`** (`IMPORTANCE_HIGH` 4, `PRIORITY_HIGH`, `CATEGORY_REMINDER`, libellé « Rappels ») → **`inventory_reminders_v3`** (HIGH, vibration, son défaut, lockscreen public ; RAP-04-C3). Cause établie du « vibration sans bannière » : DEFAULT = **pas de heads-up** ; `ensureChannel` early-return (importance **non remontable** sur canal existant → **nouvel id obligatoire**). Préférences utilisateur **souveraines** (l'utilisateur peut abaisser). Observé : `mImportance=4`, legacy `mDeleted=true`, `mVibrateNotificationKey` présent ; **bannière heads-up non photographiée** (réserve OEM/contexte/DND).
- **ID :** RAP-05 (enrichit) ; **E18** pour le hook debug.

### D-RAP-03 — Pastille de la cloche : règles et rafraîchissement
- **Source :** V4-12-conso §3 ; AUD-12 §4 ; contrats §10.1.
- **Comportement :** apparition = `listBellReminders().isNotEmpty` ; `Badge` **8 px**, couleur `titleAction`, `isLabelVisible` **sans libellé numérique** (E9) ; disparition = plus aucun rappel pertinent ; **actualisation** : démarrage ; `AppLifecycleState.resumed` ; `onReminderSurfaceChanged` après mutations schedule ; **timer jusqu'à `nextBellRelevanceTransitionAt`** (snooze/firstDue). Forme : **pastille plutôt que compteur** (V4-00 §12.4 / C3 : pas de double alarme ligne + cloche). État lu/non lu : **hors périmètre** (puis remplacé par acquittement RAP-04-C1). Limite : rappel devenant pertinent en session longue sans mutation ni resume = dépend du timer.
- **ID :** **NOUVEL ID suggéré : RAP-14 « Pastille de cloche — dérivation et actualisation »** ; RAP-04 (enrichit). **Remplace :** « Badge / compteur sur la cloche : non introduit (volontaire) » (V4-05).

### D-RAP-04 — Intégration arborescente des rappels (acquis C1 utile hors Biens)
- **Source :** V4-05-C1 §1–5.
- **Comportement :** configuration = **sous-ligne d'édition** (`reminderEditing`) déclenchée par balayage ; consultation = sous-ligne d'info (`infoOpen`) avec `ReminderConsultationLabel` ; **exclusivité** : `openReminderEditor` **efface** info ; `openDetailInfo` **efface** reminder ; **aucun** `showDialog`/bottom sheet de configuration (la cloche reste le seul bottom sheet transversal) ; composants : `ReminderConfigPanel` (densité sous-ligne, trailing `TreeTrailingButton`), `ReminderDurationControl` (± via `TreeTrailingButton` + roulette 34/17 — plus de stepper fiche), Actions via `_ActionsReminderStrip` (guides communs). **Retirés** : forçage `infoOpen` à l'ouverture éditeur ; `InventoryQuantityStepper` dans la sous-ligne ; réservation colonnes prix/crayon pendant `reminderEditing`. Cause de rupture initiale : contrôles de fiche 48 px (overflow), états concurrents, colonnes réservées. Réserve non résolue : accord « 1 semaines »/« 1 jours ».
- **ID :** TAC-09/RAP-06 (enrichit). **Note :** les chips de consultation **nœud** sont retirés (C6) ; le panneau **reste pour Actions**.

### D-RAP-05 — Règles de report, attention, cloche : points de contrat à reporter
- **Source :** contrats §4.5–4.6, §4.9–4.11, §10.1.
- **Comportement (détails manquants fréquents)** :
  - Première échéance = premier `morning` **strictement après** `anchor_at + interval_days` (intervalle complet avant le premier avis) ; grille `échéance₀ + k × interval_days` ; **modification d'`interval_days`** = nouvel `anchor_at = maintenant` ; désactivation = `enabled=false`, clear `snooze_until`, clear attention, annuler OS ; réactivation = nouvelle activation ; **pas de rattrapage en rafale** (prochaine case ≥ maintenant ou ≥ fin de report).
  - **Report** : minutes uniquement, **jamais** après minuit local ; presets **5/10/15/30/60** ; durée perso en minutes **si** elle ne franchit pas minuit — sinon **refus** (pas de troncature silencieuse) ; `snooze_until = now + durée` ; reports **legacy** (matinée + N jours) conservés jusqu'à échéance ; à l'échéance du report : clear + **nouvelle présentation avec sensoriel autorisé** (intervention explicite) ; **n'acquitte pas**.
  - **Effacement manuel de la notif** = **pas d'acquittement** ; interdit : re-poster en boucle, nouvelle alerte sensorielle du seul fait de l'effacement ; transitions écran/verrouillage/app = **silencieuses**.
  - **Cloche (membership)** : `enabled` + admissible + hors report + attention courante non acquittée (`latestDueOccurrenceAt ≤ now`) ; **sans plafond d'âge** ; **une entrée/rappel** ; **ne pas** peupler via `nextDue` ; `isBellRelevant` sticky = libellé de consultation seulement ; fermeture de bulle sans validation involontaire d'une édition d'intervalle ; bulle : hauteur adaptée (max **demi-écran**), Actions complètes à l'ouverture, pas de × ni voile.
  - **Calendrier d'exactitude** : exacte = capacité **optionnelle avec repli** vers inexacte ; pas de service permanent ni d'exemption batterie prérequise.
  - Cardinalité : **au plus un rappel par action** (`UNIQUE action_id`) ; valeur initiale **7 j** ; aucune création automatique de rappel.
- **ID :** RAP-01/02/04/07/09/12 (déjà présents — **vérifier la présence** de : refus plutôt que troncature, reports legacy, transition silencieuse, effacement ≠ ack, demi-écran).

### D-RAP-06 — Chaîne technique de planification (qualification)
- **Source :** V4-12-AUD §1 ; contrats §5.2.
- **Comportement :** vérité = SQLite `reminders` ; `ReminderPolicy` (Dart) / `ReminderPolicyClock` (Kotlin) ; `ReminderScheduler._scheduleFromPolicy` → MethodChannel upsert → `ReminderScheduleStore` (SharedPreferences `inventory_reminder_schedules`) → `AlarmManager.setAndAllowWhileIdle` (inexact) → `ReminderAlarmReceiver` (affiche, avance la grille, réarme **sans Dart**) ; `ReminderLifecycleReceiver` (boot/fuseau/package) ; `reconcileAll` au démarrage + après restore ; **une alarme par rappel actif** ; **aucun horizon fini** ; `flutter_local_notifications` **n'est plus** source de récurrence (ne pas utiliser `periodicallyShowWithDuration` ni `matchDateTimeComponents`). Schedulabilité : action + bien Biens actif ; nœuds legacy = jamais.
- **ID :** RAP-12 (enrichit).

---

## 10. NAV, SAU, DEM, CHR, ICO

### D-NAV-01 — Conservation d'état et entrée d'onglet
- **Source :** V4-11 §2.1 ; V4-13 §2.3 ; V4-ACT-06 §1.
- **Comportement :** états de consultation **conservés** par espace (controllers séparés, IndexedStack) ; Actions : **`reloadActionsOnly()`** à l'entrée d'onglet **et** après save Biens ; navigation Actions via `_actionsNavKey` (FAB/Biens/édition) ; navigation 4 espaces sans rupture AppBar/nav (UX-04 §5). **Balayage horizontal d'espace** réservé au changement d'espace (V3 §8 ; `blocksSpaceSwipe`).
- **ID :** NAV-02 (enrichit).

### D-SAU-01 — Versions de schéma / sauvegarde (jalons à citer)
- **Source :** contrats en-tête ; V4-04-C2 ; V4-05-C4 ; V4-ACT-03/05 ; REF-05.
- **Comportement (chronologie)** : SQLite 20 → **21** (Stock 5 niveaux) → **22** (`actions.notes`, données **7**) → **23** (`reminder_hour/minute` ; données **8**) → **24** (`awaiting_sheet_consultation` ; données **9**) → **25** (`acknowledged_occurrence_at` ; données **10**) ; format physique **2** ; imports 1–10 ; **aucune** sérialisation des alarmes OS ; restore : purge planification + `cancelAll` puis rebuild ; `snooze_until`/`anchor_at` restaurés. V3 (référence) : schéma 18 / données 4. Mention : « reconstruction propre de développement » (< 20) **≠** politique de mise à jour distribuée (V3 §G « MàJ distribuées vs rebuild dev : à décider »).
- **ID :** SAU-01/02 (enrichit : jalons).

### D-SAU-02 — Neutralisation des seeds et opérations destructives en développement
- **Source :** V4-16-prépa §1–4.
- **Comportement :** aucune auto-injection de seed/`.invbackup` au démarrage ni à l'update ; seeds sous `tool/seed_*.dart` = génération **manuelle** ; restauration d'un ancien `.invbackup` = **volontaire** seulement ; `install -r` conserve les données (pas d'uninstall, pas de clear implicite) ; `pm clear` n'a été exécuté qu'après **sauvegarde vérifiée** (`BackupExporter.buildFileBytes()` + `BackupCodec.decodeAndVerify`), avec autorisation du mandat — **ne vaut pas** politique générale (règle d'ingénierie §9) ; état « racines seules » : 3 racines `Inventaire`, 0 action, 0 rappel ; racines créées via `ensurePermanentRoot` au premier affichage.
- **ID :** **NOUVEL ID suggéré : SAU-04 « Seeds de développement non injectés »** ; INV-04.

### D-DEM-01 — Démarrage : LaunchTheme et transitoire debug
- **Source :** UX-04 §3.4 ; V4-12-conso §5.
- **Comportement :** `LaunchTheme` **ne doit pas** parenter `LaunchTheme.mineral` (cycle lint `ResourceCycle` bloquant le release) : défaut Minéral **inliné** dans les **4** `styles.xml` ; splash inchangé. **Transitoire** : extra `debug_fire_notification_id` sur `MainActivity` (**APK debuggable seulement**, n'écrit pas SQLite métier) — **condition de retrait à consigner** (E18).
- **ID :** DEM-01/CHR-05 (enrichit) ; **NOUVEL ID suggéré : DEM-03 « Hooks de qualification debug (transitoires) »**.

### D-DEM-02 — Procédure d'installation (invariants de preuve)
- **Source :** V4-ACT-07 §4 ; V4-UX-04 ; V4-16 ; règles 7.3.
- **Comportement :** `adb install -r` (via `tool/adb_inventory.py`) ; **conservation de `firstInstallTime`** (`2026-11-25 23:22:32`) ; `versionCode` **lu sur l'appareil** (E20) ; APK **debug arm64** pour qualification (signature release ≠ appareil) ; focus Inventory seul ; **Install ≠ réception**.
- **ID :** DEM-02 (enrichit) — **niveaux de preuve** à reporter dans la section « Qualification ».

### D-CHR-01 — Paramètres chromatiques verrouillés (UX-04)
- **Source :** UX-04 §3.2 ; REF-05 §3.2.
- **Comportement :** composition : densité **60 %**, fusion **11 %**, convergence **51–79 %** ; **AppBar = NavigationBar = dominante** ; miroir launch (Dart + Kotlin `HarmonyLaunchCache`) ; **21 harmonies** (`ChromaticHarmonyId` + `ChromaticHarmony.all`) ; `ChromaticMasterFill` + `TreeZoneSurfaceBody` communs ; preuves : Minéral + Nocturne × 4 espaces ; **21 × 4 non exhaustif** (limite).
- **ID :** CHR-01…05 (déjà couverts).

### D-ICO-01 — Miniature photo et icônes (V3, rappel)
- **Source :** Inventory-v3 §5 F05/F06/F07/F08 ; V4-12-compteurs §2.3.
- **Comportement :** photo principale en **miniature à la place de l'icône** dans le créneau **22×22** (`InventoryNodeLeading`, `Image.file` + `cacheWidth/cacheHeight` selon DPR) ; sans photo/fichier invalide → icône habituelle ; **ne pas augmenter la hauteur de ligne** ; photos : **WebP**, côté long **320**, qualité **80**, EXIF retiré, un fichier `photos/<uuid>.webp`, photos existantes **intactes** ; documents = copie fidèle (hors traitement) ; icône **manuelle** > automatique ; orthographe d'affichage `TitleOrthography` : correction **uniquement** si une seule graphie plausible (stems Hunspell fr/en/es), sinon **mot conservé** ; `nodes.name` = texte saisi (plafond **80**, trim) ; recherche interroge `n.name` **et** la forme affichée ; **sous-ligne Biens** : icône image / icône document (V4-12). 
- **ID :** ICO-01/LIN-01/BIE-05/06 ; **NOUVEL ID suggéré : ICO-02 « Miniature photo dans la ligne »** si absent.

---

## 11. Acquis V3 à vérifier dans le référentiel (Inventory-v3.md)

| # | Acquis (source) | Détail | ID cible |
|---|---|---|---|
| V3-a | Grammaire gestes §D | Clic simple = expansion/sélection ; **appui moyen ~350 ms** = sous-ligne (crayon même sans info) ; triple clic = création rapide ; **appui long ~850 ms** = déplacement (touchSlop isolé du balayage) ; balayage L→R / R→L ; tap valorisation = édition inline financière (cœurs → fiche, **puis V4-07-C1**) | TAC-01…09 |
| V3-b | Règles métier §6 | 3 espaces, hiérarchies indépendantes, **pas de déplacement direct entre espaces** ; racine permanente ; ordre manuel des frères ; **interdiction des cycles** ; quantité entière Biens (défaut 1) ; une photo principale ; documents non recompressés ; hors ligne sans compte | DON-01/02, BIE-01, INV-04 |
| V3-c | Contraintes §8 | Expansion par chevron distincte du tap (**E17**) ; détails indépendants de l'expansion ; **colonne de montant alignée** quelle que soit la profondeur ; appui long réservé au déplacement ; confirmation avant retrait ; stabilité (pas de saut de ligne) | ARB-09/12, TAC-09 |
| V3-d | F01/F02 | **Création rapide ≠ création complète = même entité** (aucune marque « rapide ») ; `+` et menu Ajouter = formulaire complet ; touche **Suivant** crée **un** élément et laisse le champ prêt ; **bien contenant n'a pas de destination rapide** (non arbitré) ; défauts moteur : quantité 1, objectif Aucun, valorisation non renseignée | TAC-04/TAC-11, BIE-04, FIC-01 |
| V3-e | F03 balayage | Une seule ligne ouverte à la fois ; balayage d'espace **bloqué** pendant l'action de ligne ; retrait → dialogues existants (motif puis confirmation) ; **équivalent souris/clavier Windows** (reporté) | TAC-05/09 |
| V3-f | V3-06-J | Triple clic Biens via `Listener` ; viewport IME sans recentrage injustifié ; création/renommage sans oscillations | ARB-11, TAC-04 |
| V3-g | Sauvegarde F10 | Format 2 ; **version supérieure refusée en en-tête avant toute modification** de SQLite/médias ; chemins relatifs, SHA-256, journal `pending/db_ready/committed` ; restauration **≠** synchronisation (pas de fusion) | SAU-02 |
| V3-h | Exclusions §7 | Pas de comptes/sync/serveur/cloud/abonnement/pub ; pas de dépréciation auto, pas d'IA de reconnaissance, pas de Marketplace, pas de moteur de tâches (**ventes/réparations/garanties**), pas de galerie multi-photo | IDN-02, INV-01 |

---

## 12. Particularités inter-espaces — registre JUSTIFIÉ / NON JUSTIFIÉ (à reporter dans la matrice d'applicabilité)

| Particularité | Espace | Statut | Justification / source |
|---|---|---|---|
| Path `A › B › C` | Actions | **JUSTIFIÉE (S)** | Réduit les lignes en projection d'ancêtres purement contextuels ; V4-08-C1/C2 (option C retenue) |
| Icon-only des ancêtres dépliés | À acheter | **JUSTIFIÉE (S)** | Priorité visuelle aux besoins ; V4-08-C2 ; a11y par sémantique |
| Pas de drag « organise » | Actions | **JUSTIFIÉE** | Organisation via Biens ; conflit avec consultation/scroll ; UX-04 D6/D10 |
| FAB + sœur triple clic | Actions | **JUSTIFIÉE** | Création sans bien intermédiaire ; ACT-02/06 |
| Zone C réservée vide sur branches | Actions | **JUSTIFIÉE** | Alignement titres/lumière ; UX-04 D3 |
| Pas de Zone B (valeurs) | Actions | **JUSTIFIÉE** | Pas de valorisation sur intentions |
| Pas de `+` de ligne, pas de swipe sur branches | Actions | **JUSTIFIÉE** | ACT-06 §4 ; RET-03 |
| Compteurs = enfants **matériels** | Actions | **JUSTIFIÉE** | Les Actions n'existent pas dans `getChildren` ; V4-12 §2.1 |
| Sous-ligne branches sans total $ | Actions | **JUSTIFIÉE** | Pas de cache totaux Actions ; V4-12 §6 |
| ♥ cycle au tap / $ roulette | Biens | **JUSTIFIÉE** | Valorisation ; V4-07-C1 |
| Niveaux Stock (cycle) | Stock | **JUSTIFIÉE** | Grammaire « un tap = un cran » |
| RTL objectifs / Acheter-Abandonner | Biens / À acheter | **JUSTIFIÉE** | Métier |
| Rappels configurables | Actions **seulement** | **JUSTIFIÉE** | V4-05-C6 |
| `+` du sélecteur : créer emplacement vs basculer mode nom | Position vs cible Action | **JUSTIFIÉE** | Contenu différent, même composant (E4) |
| Press detector local Biens vs `TreeRowPressDetector` | Biens vs Actions | **NON justifiée** (dette) | UX-04 §6.3 ; mutualisation possible |
| Densité par padding vs path vs icon-only | Biens/Stock vs Actions vs À acheter | **JUSTIFIÉE (3 présentations)** | V4-08-C2 ; moteur unique |

---

## 13. Table consolidée des seuils et constantes à vérifier dans le référentiel

| Constante | Valeur | Source | Statut |
|---|---|---|---|
| `minRowHeight` | **40 dp** | UX-04 | confirmé |
| Zone B (`priceColumnWidth`) / Zone C (`actionColumnWidth`) | **56 / 40 dp** (rappel 44) | AUD-01 §4.1 ; référentiel | confirmé |
| `indentPerLevel` | **16** (3+11+2) ; `maxVisualIndent` **80** ; icône **18** ; `strokeWidth` 1,2 ; accent lerp 0,28 | C7 ; référentiel | `maxVisualIndent`/lerp à **ajouter** |
| Police titre | **15** ; padding emplacement **2 → 0** (déplié) | C2 | corriger si C1 (13,5/12,5) présent |
| Roulette fiche / arbre | 48×`Expanded`/24 ; 34×56/17 | AUD-01 | à **ajouter** (FIC-06) |
| Slop drag arbre | **56 dp** ; roulette `!showChrome` = `kTouchSlop` plateforme | AUD-01 | à ajouter |
| Cran financier | **5 $ = 500 c** ; index max **20 000** ; plafond **100 000 $** | AUD-01 | confirmé |
| Appui moyen / long / triple | **350 / 850 / 350 ms** | V3 ; référentiel TAC | confirmé |
| Sélecteur hiérarchique | **80 dp**, `+ ↑ ↓` | V4-17 | confirmé |
| Cycle rapide fréquence | **1→3→7→14→30→1** | C5 | confirmé |
| Roulette fiche fréquence | **1..90 j** (+ legacy >90) | V4-15-C1 | confirmé |
| Valeur initiale rappel | **7 j** | contrats §4.4 | confirmé |
| Heure par défaut | **08:00** | contrats §4.5 | confirmé |
| Report | **5/10/15/30/60 min**, jamais passé minuit | §4.6 | confirmé |
| Notes d'action | plafond **2000** | V4-15-C1 | à ajouter (OBJ-03 a déjà) |
| Nom Biens | plafond **80** ; clé = `TitleLinguistics.normalize` | ACT-03 ; V3 | à ajouter |
| Slot indicateur non consulté | **8 dp** ; `mintDeep` | ACT-07 | à ajouter (DON-06) |
| Pastille cloche | `Badge` **8 px**, `titleAction` | V4-12 | à ajouter |
| Photos | WebP **320**, q **80**, miniature **22×22** | V3 F05/F06 | à vérifier |
| Composition chromatique | **60 / 11 / 51–79 %** | UX-04 | confirmé |
| Schéma SQLite / backup | **25 / données 10** (REF-05) | REF-05 | confirmé |
| Tests (preuve REF-05) | 123/123 + 31/31 = **154/154** | REF-05 | niveau *testé* |

---

## 14. Niveaux de preuve à reporter (ne pas surévaluer)

| Décision / livraison | Niveau maximal établi par la source |
|---|---|
| UX-04 (clés, densité, Zone C, compteurs, états) | *observé* (captures Minéral/Nocturne) ; **ancrage Y Actions : *implémenté* seulement** ; réception **non déclarée** |
| V4-08/C1/C2 | *installé* ; réception tactile « à recevoir » |
| V4-11 / C1 / C2 | *installé* ; réception tactile **requise** (révélation, compactage, ancrage) |
| V4-12 compteurs | *observé* sur appareil (Biens/Actions) ; réception doigt **à recevoir** |
| V4-12 rappels | *observé* (shade, `dumpsys`, pastille, feuille) ; **heads-up non photographié** ; qualification **multi-jours ouverte** |
| V4-13 | *testé* + *installé* ; réception utilisateur **en attente** |
| V4-15-C1 | *observé visuellement* ; réception **en attente** |
| V4-15-C2 / V4-17 / V4-16 ajust. | *testé* (partiel) / *installé* (15-C2, 17) ; V4-16 ajust. **non installé** au moment du rapport ; réception **en attente** |
| V4-ACT-03/04/05 | *testé* + *compilé* ; **non installé** à l'époque |
| V4-ACT-06/07 | *testé* + *installé* ; **réception visuelle non attribuée** |
| V4-REF-05 | *statique + automatisé* (154/154) ; **aucun** appareil ; non-régression « favorable sous réserves » |
| V4-04-C2 graduation | *implémenté/testé* ; **reçu utilisateur en attente** |

---

## 15. Points à arbitrer / décisions ouvertes remontées par ces sources

1. **E3** — titre édité sur changement d'objectif in-place : conservé ou réécrit ?
2. **E9** — pastille cloche : présence seule ou compteur numérique ?
3. **E14** — acquisition Biens vers homonyme : prévoir un parcours d'association explicite ? (OUV candidat)
4. **E15** — déclencheur exact de l'éditeur d'intervalle (✓/roulette/×) vs tap = cycle.
5. **OUV-01** (existant) — unicité des noms d'**emplacements** (non soumis tant qu'aucune décision).
6. **A1–A3 (REF-05)** — dettes documentaires du blueprint `invetory-v4.md` (hors norme produit).
7. **Option V4-ACT-02** — regroupement éventuel ACT-03+05 / ACT-06 (historique, clos).
8. **P1–P7 roulettes grands montants** — aucun mandat ; critère de réception tactile à définir.
9. **V3 §G/§16** — politique de mise à jour distribuée vs reconstruction dev ; bien contenant : destination de création rapide non arbitrée ; enchaînement de créations rapides.
10. **Aliments périssables** (V4-05-C6) — explicitement reportés, ne pas anticiper.

---

*Fin de l'extraction — aucune modification du dépôt. Les IDs « NOUVEL ID suggéré » sont des propositions à re-valider contre le fichier courant du référentiel avant intégration.*
