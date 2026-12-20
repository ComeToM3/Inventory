# Inventory V4 — Contrats actions et rappels

**Statut :** spécification V4-02 — arbitrages objectifs §3.4 et rappels §4 **approuvés** ; Actions V4-03+C1–C5 ; rappels V4-04 + C1 + récurrence autonome C2 ; graduation Stock (fichier C2) ; **parcours / projection / unicité / indicateur — V4-ACT-02 (approuvé conceptuellement, développement ultérieur)**  
**Autorité fonctionnelle :** `docs/invetory-v4.md` (V4-00-C1)  
**Formalisation récente :** `docs/rapport-v4/v4-act-02-formalisation-contrats-parcours-creation-projection.md` (base audit `v4-act-01`)  
**Contraintes OS :** `docs/rapport-v4/v4-01-faisabilite-notifications-android.md`, adaptées ci-dessous §5  
**Rapport Actions :** `docs/rapport-v4/v4-03-realisation-espace-actions.md`  
**Correctifs :** `v4-03-c1` … `v4-03-c5-selection-hierarchique-actions.md`  
**Rapport rappels :** `docs/rapport-v4/v4-04-realisation-rappels-transversaux.md`  
**Correctif C1 :** `docs/rapport-v4/v4-04-c1-livraison-planification-rappels.md`  
**Récurrence autonome C2 :** `docs/rapport-v4/v4-04-c2-recurrence-autonome-rappels.md`  
**Graduation Stock (fichier C2) :** `docs/rapport-v4/v4-04-c2-graduation-stock-cinq-niveaux.md`  
**Rapport contrats (historique) :** `docs/rapport-v4/v4-02-contrats-modele-actions-rappels.md`  
**Référence après récurrence C2 :** schéma SQLite **21** · sauvegarde format 2 / données 6 · `2.0.0+4109`  
**Référence après V4-07 :** schéma SQLite **22** · sauvegarde format 2 / données **7** · `2.0.0+6126`  
**Référence après V4-RAP-01 / C1–C6 :** schéma SQLite **23** (`reminder_hour` / `reminder_minute`, défaut 08:00) · sauvegarde format 2 / données **8** (imports 1–8) · roulette 1–90 j · contrôles ✓/roulette/× · bulle cloche J0–J2 · pastille = effectif · sous-ligne bulle = âge d’occurrence (Aujourd’hui / Hier / Avant-hier) + prochain · `2.0.0+6162`  
**Consolidation contrats rappels contextuels :** `docs/rapport-v4/v4-rap-04-c1-consolidation-contrats-rappels-contextuels.md` (décisions A–G **approuvées** ; formalisées §4.6, §4.9–§4.11, §5.2, §10.1)  
**Référence après V4-RAP-04-C2 (tranche 1 intégration) :** schéma SQLite **25** (`acknowledged_occurrence_at`) · sauvegarde format 2 / données **10** (imports 1–10) · cloche = dus non acquittés sans plafond d’âge · report minutes intra-journée · `2.0.0+6181` / arm64 `versionCode=12181` — rapport `docs/rapport-v4/v4-rap-04-c2-prise-connaissance-cloche-report-ponctuel.md`  
**Référence après V4-RAP-04-C3 (perceptibilité notif) :** canal `inventory_reminders_v3` (HIGH, vibration, son défaut, lockscreen public) · ongoing jusqu’à intervention · alerte sensorielle à l’échéance / reprise de report seulement · `2.0.0+6183` / arm64 `versionCode=12183` — rapport `docs/rapport-v4/v4-rap-04-c3-perceptibilite-continuite-notifications-android.md`  
**Référence après V4-RAP-04-C4 (actions notif) :** Consulter / Reporter / Vu sur notification · file durable + pont SQLite · `2.0.0+6185` / arm64 `versionCode=12185` — rapport `docs/rapport-v4/v4-rap-04-c4-intervention-utilisateur-notifications-android.md`  
**Référence après V4-RAP-04-C5 (regroupement) :** groupe natif `inventory_attention` + summary · actions par enfant · `2.0.0+6187` / arm64 `versionCode=14187` — rapport `docs/rapport-v4/v4-rap-04-c5-regroupement-rappels-coherence-interventions.md`  
**Référence après V4-RAP-04-C6 (présentation contextuelle) :** orchestrateur adaptatif · bannière overlay conditionnelle · FSI hint à l’échéance · `2.0.0+6188` / arm64 `versionCode=14188` — rapport `docs/rapport-v4/v4-rap-04-c6-presentation-contextuelle-adaptative-rappels.md`  
**Référence après V4-RAP-04-C7 (diagnostic / config guidée) :** Paramètres Rappels · capacités détectées · essai non métier · `2.0.0+6189` / arm64 `versionCode=14189` — rapport `docs/rapport-v4/v4-rap-04-c7-configuration-guidee-diagnostic-rappels.md`  
**Référence après V4-RAP-04-C8 (précision / continuité) :** alarme exacte + repli · restore silencieux process · UsageStats grossier optionnel · FSI non retenue · essai différé · `2.0.0+6192` / arm64 `versionCode=14191` — rapport `docs/rapport-v4/v4-rap-04-c8-precision-continuite-restitution-contextuelle.md`  
**Actualisation 4.1 (Paramètres hiérarchiques) :** le diagnostic C7 devient la page « Rappels et notifications » de Paramètres, capacités groupées Essentiel / Présentation / Contexte, résumé sur l'accueil ; carte « Alerte plein écran système » retirée (`PAR-01`, `RET-46`, `RET-47`) — rapport `docs/rapport-v4.1/v4.1-ux-aud-01-c1-reorganisation-parametres.md`  
**Actualisation V5-CONS-12 :** la page présente un aperçu représentatif (titre d’action et bien associé), les conséquences de chaque capacité et l’intervention utile ; diagnostic, réglages Android et essais conservés ; contrats temporels inchangés (`PAR-01`, `RET-61`)

**Point d’entrée normatif (V4-REF-06-C2 / V4-REF-07) :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`. Le présent fichier est une **référence spécialisée active** qui complète les exigences dans son périmètre applicable (grille, acquittement, sauvegarde). En cas de divergence, le référentiel permanent prévaut.

Ce document est la référence des contrats et du modèle pour V4-03, V4-04, V4-05, V4-07, V4-RAP-04-C1/C2 et les évolutions Actions formalisées en V4-ACT-02. Les décisions encore ouvertes sont marquées **OUVERT** ; les recommandations ne sont pas des exigences tant qu’elles ne sont pas reçues.

---

## 1. Principes

- Généraliste, local, sans dates métier exposées, sans lots, sans agenda, sans tâches orphelines.
- Identité permanente des nœuds Biens = seule vérité matérielle.
- Action ≠ rappel. Récurrence = mémoire, pas accomplissement.
- Planification Android ≠ source de vérité.
- **Trois axes orthogonaux (V4-RAP-04-C1) :** **programmation** (grille / report / `enabled`) ⊥ **présentation** (surfaces OS / cloche) ⊥ **prise de connaissance** (acquittement de l’attention courante). Aucun axe ne se déduit silencieusement d’un autre.
- Inventory ne supervise ni l’accomplissement de l’action ni l’usage du temps de l’utilisateur.
- Reconstruction propre de développement conservée ; le présent document formalise des contrats — il n’applique pas à lui seul une migration de schéma.

---

## 2. Fondations réutilisées

| Fondation | Attitude |
|---|---|
| `nodes` + `InventorySpace` + `PermanentRoots` | Réutiliser ; Actions n’ajoute pas un 4ᵉ `space` en base |
| Identité `id`, `getPath`, rename / move | Réutiliser pour cibles et projection d’arbre |
| `InventoryEngine` | Étendre : objectifs → action, garde-fous retrait / suppression ; pas y loger la planification OS |
| `InventoryTreeController.revealNode` | Réutiliser pour navigation |
| Création rapide, triple clic, balayages, sous-ligne, sélecteur V4-17, gutter | Réutiliser ; spécialiser le contenu Actions (FAB, sœur, projection) selon V4-ACT-02 |
| `ItemObjective` | Déclencheur de création ; n’est pas l’action |
| Drift / backup | Étendre aux nouvelles tables métier ; exclure l’état AlarmManager |

---

## 3. Actions — contrat

### 3.1 Définition

Une **action** est une intention avec identité propre, liée obligatoirement à un nœud **Biens** actif de type emplacement, bien ou bien contenant (`location` | `item` | `item_container`, `space = goods`, `status = active`).

Plusieurs actions peuvent viser le même nœud. Une action peut exister sans rappel.

Champs métier stricts :

| Champ | Rôle |
|---|---|
| `id` | Identité stable |
| `target_node_id` | Nœud Biens cible |
| `title` | Intitulé libre |
| `origin` | Provenance (manuel / objectif) — anti-doublon ; affichage sobre (V4-05-C4) |
| `notes` | Précisions facultatives — points newline-séparés (`ActionNotes`, V4-15-C1) ; saisie liste à puces ; restitution puces (fiche / sous-ligne / bulle) ; legacy mono-bloc = un point (V4-05-C4) |
| `created_at` / `updated_at` | Techniques |

Pas d’état Accompli / Abandonné, pas d’échéance, pas d’historique spécialisé, pas de gestion de tâches.

**Retirer** l’action : suppression de l’intention et de son rappel éventuel ; le nœud Biens reste.

### 3.2 Arbre Actions — représentation dérivée (retenue)

**Projection (V4-03-C2, révisée V4-ACT-02) :** projection dérivée — **pas** une copie intégrale de Biens.

| Notion | Règle |
|---|---|
| Accueil d’une feuille d’action | Parent matériel du bien associé (`parentId` du `target_node_id`) — **pas** le bien lui-même comme niveau intermédiaire uniquement pour porter ses actions |
| Visibilité projection | Emplacements (même sans action), sous réserve de §3.7 pour l’emplacement technique ; **biens-contenants** nécessaires à la représentation de descendants projetés ; ancêtres de chemin ; feuilles d’actions |
| Hors projection | Biens / biens-contenants qui n’apparaissent plus que pour porter leurs propres actions ; biens sans rôle de chemin ni de contenant requis |
| Sous-ligne d’une feuille | Nom du bien associé **en tête** des informations existantes (origine, précisions, rappel) — mécanismes de sous-ligne préservés |
| Association métier | `target_node_id` inchangé ; renommage / déplacement Biens suivis via l’identité |
| Plusieurs actions / même bien | Plusieurs feuilles sous le **même** parent d’accueil ; sous-ligne = même nom de bien |
| Retrait dernière action | Recalcul de projection ; le bien n’est plus requis pour le chemin ; l’emplacement d’accueil reste selon les règles d’emplacements |

Pas de seconde table d’emplacements / biens.

Écarté : copie intégrale Biens ; bien associé comme parent intermédiaire redondant ; saisie d’intitulé pendant la création rapide sœur.

### 3.3 Création

#### Parcours retenus (V4-ACT-02)

| Parcours | Contrat |
|---|---|
| FAB `+` (Actions) | Ouvre une fiche Action **sans** préassociation ; association à un bien **obligatoire** pour enregistrer ; pas d’emplacement propre à l’action ; pas de création d’emplacement depuis Actions |
| Balayage gauche Biens (item / item_container) | Cran **Créer une action** (remplace **Aucun**) → ouvre la fiche Action avec le bien **préassocié** ; **ne modifie pas** l’objectif du bien |
| Triple clic sur une **action** existante | Création rapide d’une action **sœur** (même `target_node_id`) ; pas de roulette ; pas de préremplissage du titre avec le nom du bien |
| Objectifs Biens | Inchangé quant au déclenchement (§3.4) ; retrait d’objectif (**Aucun**) **uniquement** depuis la fiche Bien |
| Enrichissement | Appui moyen / sous-ligne / crayon / fiche — après création |

#### Association et création indirecte de bien (fiche Action)

| Règle | Contrat |
|---|---|
| Sélecteur | `InventoryHierarchyStepSelector` (V4-17) — biens / biens-contenants admissibles |
| Mode sélection | Contexte parental + bien ; commandes `+` · ↓ · ↑ |
| Mode création | Le `+` remplace le sélecteur par un champ de saisie du **nom** ; retour au mode sélection sans perdre le reste de la fiche |
| Suffisance | Le nom seul suffit à créer un **bien simple** |
| Destination sans emplacement | Emplacement technique dédié (§3.7) |
| Moment | Création du bien + association **à la validation** de la fiche Action (transaction) |
| Lien | Toujours `target_node_id` (jamais par homonymie silencieuse) |
| Édition | **Pas** de changement du bien associé |

#### Titre d’intention

- **Ne pas** préremplir le titre de l’action avec le nom du bien (parcours manuels : FAB, balayage Biens, création sœur, fiche).
- Les titres issus d’objectifs (« Vendre » / « Donner » / « Réparer ») restent régis par §3.4.

#### Retraits (redondances)

- `+` de création arborescente sur les branches / chemins Actions.
- Triple clic sur emplacement → roulette de biens.
- Bouton « Ajouter une action » sur fiche Biens (déjà retiré V4-13).
- Création d’emplacement depuis Actions.

#### Doublon de nom à la saisie (fiche Action, mode création)

Appliquer §3.6 : si un bien correspondant existe, présenter nom + emplacement et permettre l’**association explicite** ; pour créer un autre bien, l’utilisateur doit qualifier le nom.

### 3.4 Objectifs → actions

À l’attribution de `sell` / `donate` / `repair` :

1. Si une action d’`origin` correspondant (`objective_sell` | `objective_donate` | `objective_repair`) existe déjà pour ce nœud ⇒ **ne pas** en créer une seconde.
2. Sinon créer titre « Vendre » / « Donner » / « Réparer », `origin` associé, **sans rappel**.

L’identité de l’action n’est pas le titre. Une action manuelle « Réparer » n’empêche pas l’action d’origine objectif (et inversement) ; seul `origin` objectif sert à l’anti-doublon automatique.

#### Devenir si l’objectif change ou repasse à Aucun — **APPROUVÉ (amendé V4-13 / consolidé V4-REF-06-C2)**

- **Changement d’objectif (`sell` / `donate` / `repair` entre eux) :** actualisation **en place** de l’action d’origine existante (même `id`, même bien associé, `origin` et titre mis à jour au libellé du nouvel objectif, **précisions et rappel conservés** — voir `BIE-03`). L’ancienne clause « retirer puis recréer » est **remplacée**. La conservation d’un titre personnalisé reste **OUVERT** (`OUV-08`).
- **Passage à Aucun :** **retirer** l’action issue de l’ancien objectif (`origin` `objective_*`), si elle existe. Le rappel lié disparaît en cascade. Le nœud Biens et les actions manuelles restent.

Écarté : O1 (détacher / conserver l’ancienne intention) et O3 (ne rien faire).

#### Retrait manuel d’une action issue d’un objectif — **APPROUVÉ**

Lorsqu’une action d’`origin` objectif est **retirée manuellement**, **conserver** l’objectif sur le nœud Biens et **ne pas** recréer automatiquement l’action. Une nouvelle action d’origine objectif ne pourra apparaître que si l’utilisateur réattribue un objectif déclenchant (nouvelle attribution ou changement vers un autre objectif admissible), selon les règles de création ci-dessus.

### 3.5 Intégrité

**Invariant A.** Aucune action dont la cible n’est pas un nœud Biens actif admissible.

**Invariant B.** Interdit de retirer (`withdrawItem`) ou de supprimer définitivement un nœud (ou un ancêtre dont le sous-arbre contient une cible) tant qu’une action pointe vers une cible de ce sous-arbre. L’utilisateur retire d’abord les actions.

**Invariant C.** Pas de suppression / accomplissement automatique d’actions pour « débloquer » un retrait.

Appliquer la garde dans le domaine ; renforcer en SQLite par `ON DELETE RESTRICT` sur `target_node_id`. Les rappels liés à l’action : `ON DELETE CASCADE` depuis l’action.

Restauration : réimporter actions après nœuds ; refuser ou réparer si cible manquante (archive invalide).

### 3.6 Unicité du nom des biens (espace Biens) — V4-ACT-02

**Portée :** nœuds actifs de type **bien** et **bien-contenant** (`item` | `item_container`) dans `space = goods`. Indépendamment de l’emplacement. Les emplacements (`location`) ne sont **pas** soumis à cette règle tant qu’une décision contraire n’est pas prise (**OUVERT** — voir rapport V4-ACT-02).

| Règle | Contrat |
|---|---|
| Création / renommage | Refuser tout nom produisant un doublon (comparaison via les mécanismes linguistiques / normalisation existants — `InventoryName` et recherche associés) |
| Homonyme existant | Présenter le nom et l’emplacement du bien correspondant ; permettre une **association explicite** dans les parcours qui associent (fiche Action) ; ne jamais associer silencieusement |
| Nouveau bien malgré proximité | L’utilisateur doit **qualifier** le nom (distinction volontaire) |
| Parcours concernés | Fiche Biens, création rapide Biens, acquisition créant un bien, création indirecte depuis fiche Action, tout renommage Biens/contenants — et tout autre parcours créant ou renommant un bien/contenant Biens |
| Doublons historiques | **Aucune** modification automatique des données existantes ; coexistence tolérée jusqu’à intervention utilisateur ; un enregistrement qui **ne change pas** le nom d’un doublon historique reste permis ; tout renommage ou création qui entretiendrait ou aggraverait un conflit est refusé |

Hors portée : Stock, À acheter (besoins), titres d’actions.

### 3.7 Emplacement technique des créations automatiques — V4-ACT-02

Lorsqu’un **bien simple** est créé sans emplacement renseigné (création indirecte depuis fiche Action, et tout parcours ultérieur retenant la même destination), il est placé dans un **emplacement technique dédié** :

| Propriété | Contrat |
|---|---|
| Position | Enfant direct de la racine permanente **Inventaire** |
| Ordre | En **tête** des enfants d’Inventaire |
| Visibilité | Visible **uniquement** lorsqu’il contient au moins un élément ; masqué s’il est vide |
| Réapparition | Recréé / remontré automatiquement lors d’une nouvelle création qui en a besoin |
| Contenu | Déplacement normal des biens qu’il contient ; règles de containment Biens **préservées** (bien simple sous emplacement = admissible) |
| Indicateur §3.8 | **Non** applicable à cet emplacement (emplacement technique généré automatiquement) |
| Libellé | **À classer** (V4-ACT-03 / R1) |
| Identité | Id système stable et unique (`SystemLocations.unfiledGoodsId`) |
| Protections | Renommage, suppression, déplacement et conversion de type **interdits** (V4-ACT-03 / R2) |

Cet emplacement n’autorise pas de créer un bien simple **directement** sous Inventaire hors de ce dispositif.

**Comparaison d’unicité (§3.6 / R5) :** clé = `InventoryName.uniquenessKey` (repli casse / accents / espaces via `TitleLinguistics.normalize`) — **sans** similarité sémantique, synonymes ni correction orthographique approximative. Forme enregistrée du titre préservée (`normalizeForStorage`).

**Triple clic sœur (R3) :** formalisé — saisie inline du titre puis validation, héritage du bien associé ; **développement = V4-ACT-06**.

### 3.8 Indicateur transversal de fiche non consultée — V4-ACT-02

Mécanisme **commun** à Biens, Stock, À acheter et Actions.

| Propriété | Contrat |
|---|---|
| Apparence | Petit point **vert**, complètement à gauche, **avant** les traits de branchement |
| Géométrie | Position horizontale **constante** (indépendante de la profondeur) ; aucune perturbation de l’indentation, des branchements ou de la Zone C |
| Pose | Nouveaux éléments créés **sans** présentation de leur fiche complète — y compris créations indirectes et créations rapides par triple clic |
| Non-pose | Associations ou modifications d’éléments existants ; emplacements techniques générés automatiquement (§3.7) ; parcours où la fiche complète de l’élément a été présentée avant/pendant la création (ex. fiche Créer validée) |
| Levée | Première ouverture de la **fiche complète** correspondante — même sans modification ; disparition **définitive** |
| Non-levée | Sous-ligne seule, bulle cloche, renommage rapide, simple expansion |
| Persistance | Conservé aux redémarrages, déplacements, exports et restaurations (schéma + backup) |

#### Matrice des poseurs (parcours existants + retenus)

| Parcours | Pose sur | Pose ? |
|---|---|---|
| Triple clic Biens / Stock / À acheter (création rapide sibling) | Nœud créé | **Oui** |
| Fiche Créer / Enregistrer (Biens, Stock, À acheter, Action) | Élément créé via cette fiche | **Non** (fiche présentée) |
| Fiche « + » continue (même formulaire) | Nœuds créés successivement | **Non** (même surface de fiche complète) |
| `+` ligne → fiche création | Nœud | **Non** |
| Sélecteur position `+` → fiche emplacement | Emplacement | **Non** |
| Objectif → action | Action | **Oui** |
| Acquisition → nouveau bien / produit Stock | Nœud destination créé | **Oui** |
| Acquisition → liaison produit existant | — | **Non** |
| FAB / balayage « Créer une action » → fiche Action | Action | **Non** (fiche présentée) |
| Triple clic sœur sur action | Action sœur | **Oui** |
| Création indirecte de bien à la validation fiche Action | Bien créé | **Oui** ; action : **Non** si fiche Action présentée |
| Emplacement technique §3.7 | Emplacement | **Non** |
| Bootstrap racines Inventaire | Racines | **Non** |

---

## 4. Rappels — contrat

### 4.1 Définition

Un **rappel** est une configuration de mémoire périodique, identité propre, cible :

- une **action** (`action_id`) — **seul** ciblage configurable et planifiable (V4-05-C6).

**V4-05-C6 :** pas de rappel direct sur un nœud Biens, Stock ou À acheter. Les intentions s’expriment dans Actions. Les lignes historiques `node_id` (tout espace), si présentes, restent en SQLite : non planifiables, non configurables, sans conversion auto en Actions ni suppression silencieuse. La cloche reste consultable depuis les quatre espaces.

### 4.2 Champs persistants

| Champ | Rôle |
|---|---|
| `id` | Identité |
| `target_kind` + `target_id` | Cible |
| `interval_days` | Fréquence en jours entiers ≥ 1 |
| `enabled` | Activation volontaire |
| `anchor_at` | Instant / date-heure locale interne du **début de cycle** courant (non exposé) |
| `snooze_until` | Report ponctuel : instant local absolu de reprise de présentation, nullable — **dans la journée civile du report** (V4-RAP-04-C1 §4.6) ; reports legacy (matinée + N jours) **conservés** jusqu’à échéance (V4-RAP-04-C2) |
| `acknowledged_occurrence_at` | Instant de l’occurrence due acquittée (nullable) — V4-RAP-04-C2 ; pas une table d’historique d’occurrences |
| `created_at` / `updated_at` | Techniques |

**Non persisté comme vérité :** « suspendu Stock » (dérivé du niveau), identifiants AlarmManager, id de notification OS (dérivable de `id` de façon stable, ex. hash → int 32 bits), choix technique FSI/overlay.

`next_due` affiché ou planifié se **calcule** : à partir de `anchor_at`, `interval_days`, `snooze_until`, règle du matin, et état dérivé. On peut matérialiser un cache `next_due_at` recalculé à chaque mutation ; s’il existe, il doit être réécrit à chaque changement de règle (pas une seconde politique).

### 4.3 Cardinalité — **APPROUVÉ**

Au plus **un** rappel par **action** (`UNIQUE` sur `action_id`). Les `UNIQUE` historiques sur `node_id` restent en schéma pour les lignes legacy.

La multiplicité d’intentions sur un même bien est portée par la multiplicité des actions ; chaque action peut avoir son propre rappel.

### 4.4 Fréquence et surfaces de configuration — **APPROUVÉ (révisé V4-RAP-01 / V4-REF-06-C2 / V4-REF-15-C1)**

- Unité interne : jours entiers ≥ 1. Plage de saisie : roulette **1 à 90 jours** (`FIC-05`, `TAC-07`). Les valeurs historiques `> 90` sont conservées en lecture sans réduction silencieuse jusqu’à validation d’une nouvelle valeur.
- Valeur initiale à l’activation : **7 jours**, heure **08:00** locale par défaut.
- **Parcours rapide (arborescence Actions) :** balayage LTR → slot rappel active un rappel à **7 jours** (`RAP-06`). Tap sur le trailing `N🔔` (rappel actif) ouvre la roulette inline **1..90 j** avec validation ✓ / annulation × (`TAC-07`). L’ancien cycle prédéfini `1 → 3 → 7 → 14 → 30` est **remplacé** et ne doit pas être réintroduit (`Q3` résolu).
- **Parcours complet (fiche Action) :** la fiche permet d’activer et de configurer entièrement le rappel (fréquence 1..90, heure, minute) à la création comme à la modification, sans balayage préalable (`FIC-04` — réalisé en code par V4-REF-15). Le rappel est écrit avec l’action dans la même validation ; l’annulation de la fiche n’a aucun effet.
- **Retrait depuis la fiche (V4-REF-15-C1, décision A2 ; remplace le retrait immédiat, `RET-22`) :** retirer un rappel enregistré reste une modification locale jusqu’à la validation de la fiche ; la validation supprime le rappel dans la même transaction que les autres modifications, puis annule sa programmation Android ; l’annulation ou l’échec de la fiche conservent le rappel et sa programmation. Une fiche validée sans modification effective n’écrit rien (`FIC-01` §1) : rappel, identité, ancre, report et acquittement conservés. La désactivation sans suppression reste non tranchée (`Q5`).
- Pas de calendrier. Aucun rappel n’est créé ni activé automatiquement à la création d’un élément ou d’une action.

### 4.5 Récurrence métier

Soit `morning` = heure souhaitée locale du rappel (**08:00** par défaut, réglable en fiche Action via `reminder_hour` / `reminder_minute` — V4-RAP-01, `RAP-09` ; livraison Android inexacte ou exacte optionnelle §5.2).

1. À l’activation (création avec rappel actif, ou réactivation manuelle) : `anchor_at = maintenant` (ou date civile du jour) ; **première** échéance = premier `morning` strictement après `anchor_at + interval_days` (intervalle complet avant le premier avis).
2. Tant que `enabled` et non suspendu dérivé : les échéances suivent la grille `échéance₀ + k × interval_days` au `morning`, sauf report.
3. Modification de `interval_days` : nouvel `anchor_at = maintenant` ; recalcul comme une activation ; annuler l’ancienne planification.
4. Désactivation volontaire : `enabled = false` ; clear `snooze_until` ; clear l’attention courante des surfaces ; annuler OS.
5. Réactivation manuelle (actions et autres) : comme une nouvelle activation (nouvel intervalle complet).
6. Effacement manuel / ignore de la notification Android : **aucun** acquittement (§4.10, §4.11 F) ; la programmation de la prochaine case de grille reste celle déjà armée (§5 / §8) ; **pas** de réapparition immédiate en boucle ni de nouvelle alerte sensorielle du seul fait de cet effacement.
7. Pas de rattrapage en rafale : une seule présentation d’attention courante par rappel ; si plusieurs cases de grille sont « passées » sans livraison OS, la prochaine planifiée est la **prochaine** case ≥ maintenant (ou ≥ fin de report), pas une file d’occurrences.

Les retards Android ne modifient pas `interval_days` ni la grille métier. À la réconciliation (ouverture app), recalculer la prochaine case sans écrire une fréquence nouvelle.

### 4.6 Report ponctuel — **APPROUVÉ (V4-RAP-04-C1)**

Remplace le contrat antérieur « durée en jours / semaines, défaut 1 j, `snooze_until` = prochain matin ».

- **Exclusivement ponctuel** ; **exprimé en minutes** ; **limité à la journée civile en cours** (fuseau local).
- Ne change **pas** `interval_days` ni `anchor_at` (récurrence permanente inchangée).
- Durées rapides retenues : **5, 10, 15, 30, 60** minutes. Durée personnalisable en minutes **si** pertinente, pourvu qu’elle ne fasse **pas** passer `snooze_until` au **lendemain** civil.
- **Interdit :** toute durée ou calcul qui place la reprise après minuit local du jour du report (pas de report « demain matin », pas de report multi-jours).
- Pose `snooze_until` = `now + durée` (instant local), **borné** à la fin de la journée civile courante si besoin d’un plafond technique ; si la durée demandée franchirait minuit, **ne pas** l’offrir / **refuser** (pas de report tronqué silencieux vers le lendemain).
- Tant que `now < snooze_until` : hors ensemble d’attention (pas de présentation OS d’attention, hors cloche d’attention).
- À l’échéance du report : clear `snooze_until` ; **nouvelle présentation** de l’attention courante **autorisée**, y compris **alerte sensorielle**, car le report est une **intervention explicite** de l’utilisateur (distinct d’une relance automatique pour non-consultation — D2).
- La grille permanente reprend indépendamment : le report ne saute pas les cases futures de récurrence autrement qu’en différant la **présentation** jusqu’à `snooze_until`.
- Distinct de la désactivation (`enabled = false`), d’un changement de fréquence, de Consulter et de Vu.

**Surfaces (V4-REF-06-C2) :** le report en minutes est accessible depuis la notification Android (`RAP-02`). Les surfaces in-app de report, de désactivation sans suppression et de réactivation restent **OUVERT** (`Q5`). Les anciens reports `snooze_until` en jours sont conservés jusqu’à échéance sans réécriture silencieuse.

### 4.7 Suspension Stock (dérivée) — **HISTORIQUE (rappel nœud retiré V4-05-C6 / `RET-01` / `STO-02`)**

Les rappels directs sur nœuds Stock ne sont plus configurables ni planifiables. La formule ci-dessous est conservée pour traçabilité des données historiques :

`effectively_schedulable = enabled && stockLevel > 0 && cible active`

Quand le niveau passe à 0 : annuler OS ; **ne pas** toucher `enabled`. Quand le niveau redevient > 0 : si `enabled`, **nouvelle activation** (nouvel `anchor_at`, nouvel intervalle complet). Si `!enabled`, aucun reprise.

Pas de colonne `suspended` concurrente du niveau.

### 4.8 Disparition de la cible

| Événement | Rappel |
|---|---|
| Retrait d’action | Cascade suppression rappel d’action |
| Retrait / suppression nœud (après levée des actions) | Cascade suppression rappels `node` |
| Acquisition ou abandon À acheter | **APPROUVÉ** : supprimer le rappel du besoin et annuler sa planification Android ; aucun transfert vers le bien/produit acquis |
| Suppression produit Stock | Cascade |

Pas de transfert automatique vers un autre espace.

### 4.9 Axes d’état — **APPROUVÉ (V4-RAP-04-C1)**

| Axe | Signification | Ne signifie pas |
|---|---|---|
| **Programmation** | Grille de récurrence, `enabled`, `snooze_until`, heure souhaitée | Que l’utilisateur a pris connaissance ; qu’une surface OS est visible |
| **Présentation** | Surfaces Android et cloche montrant l’attention courante | Acquittement ; réalisation de l’action |
| **Prise de connaissance** | Acquittement de l’**attention courante** du rappel | Action accomplie ; report ; désactivation ; validation de productivité |

| Événement | Programmation | Présentation | Prise de connaissance |
|---|---|---|---|
| Échéance de grille atteinte | Avance / réarme selon §4.5–§5 | Émet / adapte selon §4.11 | **Non** (entre en attention si non acquitté) |
| Échéance de **report** atteinte | Clear `snooze_until` ; grille inchangée | Nouvelle présentation **avec** sensoriel autorisé | **Non** (sauf si déjà acquitté) |
| Effacement manuel shade | Inchangée | Surface OS peut disparaître | **Non** (§4.11 F) |
| **Consulter** (ouverture effective de la fiche) | Inchangée | Retrait des présentations associées | **Oui** — acquitte l’attention courante |
| **Vu** | Inchangée | Retrait des présentations associées | **Oui** — acquitte l’attention courante |
| **Reporter** | Pose `snooze_until` (§4.6) | Retrait jusqu’à reprise | Diffère la présentation ; **n’acquitte pas** |
| Nouvelle case de grille ultérieure | Nouvelle alerte possible (D2) | Nouvelle présentation possible | Repasse **non acquitté** pour la nouvelle attention |

**Retenu :** ne jamais déduire l’acquittement d’un dismiss, d’un timeout heads-up, d’une occasion contextuelle inférée, ni de la seule ouverture froide d’Inventory **sans** ouverture effective de la fiche concernée.

### 4.10 Prise de connaissance et ensemble d’attention — **APPROUVÉ (V4-RAP-04-C1)**

**Attention courante :** pour un rappel `enabled`, admissible, hors report actif, lorsqu’une occurrence de grille est due (`latestDueOccurrenceAt` ≤ now) et **non acquittée**.

- **Une seule entrée d’attention par rappel** : pas d’accumulation d’occurrences successives non traitées (G).
- **Consulter** et **Vu** acquittent l’attention courante et retirent les présentations associées (A).
- **Consulter** = ouverture **effective** de la fiche de l’action concernée (navigation aboutie vers cette fiche). Aucune confirmation supplémentaire. Inventory ne vérifie pas que l’utilisateur « fait » l’action.
- **Vu** = acquittement explicite depuis une surface de présentation (notification, cloche, ou contrôle dédié) sans exiger l’ouverture de fiche.
- **Reporter** : §4.6 — diffère uniquement la présentation.
- Désactivation, suppression du rappel / de l’action : fin d’attention et retrait des surfaces.
- Une **nouvelle** occurrence de grille due après acquittement crée une **nouvelle** attention (non acquittée), pouvant à nouveau alerter (D2).

### 4.11 Présentation contextuelle — **APPROUVÉ (V4-RAP-04-C1)** (comportements, pas technologies)

Formalise les comportements attendus **indépendamment** des mécanismes Android retenus à l’intégration. **Aucune** priorité contractuelle entre FSI, overlay, heads-up, groupe natif ou autre mécanisme **autorisé**. **Aucun** choix de « mode » technique exposé à l’utilisateur.

| Comportement | Exigence |
|---|---|
| Perceptibilité à l’échéance | À une échéance de grille **ou** de report (§4.6), tenter alerte sensorielle + présentation adaptées si les autorisations / réglages OS le permettent (D1) |
| Flottant persistant | Lorsque les capacités Android le permettent, maintenir une présentation flottante de l’ensemble d’attention jusqu’à intervention (Consulter / Vu / Reporter / disable / delete) |
| Adaptation aux états du téléphone | Adapter la forme de restitution (écran éteint, verrouillé, interactif) sans changer l’intention métier |
| Continuité entre applications | Maintenir ou retrouver la présentation hors Inventory dans les limites OS ; filet = notifications + cloche |
| Regroupement | Plusieurs rappels en attention → **ensemble** cohérent (pas d’empilement excessif d’identités distinctes sans agrégation) |
| Transitions silencieuses | Écran on/off, verrouillage / déverrouillage, changement d’app : **pas** de nouvelle alerte sensorielle du seul fait de la transition (D2) |
| Retrait après intervention | Consulter / Vu / Reporter / disable / delete retirent les présentations associées selon §4.9–§4.10 |
| Effacement manuel Android (F) | ≠ acquittement ; intention reste en cloche et **admissible** à une restitution contextuelle **silencieuse** ultérieure ; **interdit** : re-poster immédiatement en boucle ; **interdit** : nouvelle alerte sensorielle du seul fait de l’effacement |
| Dégradé | Permission refusée, canal abaissé, DND, lockscreen off, flottant indisponible → ne pas affirmer une perceptibilité non contrôlée ; cloche + configuration guidée (D5) restent le filet |
| Sobriété | Sans rappel en attention, pas d’activité supplémentaire de perception contextuelle |

La **sélection technique** (notifications ongoing/groupe, FSI, overlay, etc.) relève des mandats d’intégration Inventory, sous réserve des autorisations utilisateur et des restrictions Android.

---

## 5. Continuité sans ouverture d’Inventory (adaptation V4-01)

### 5.1 Fait documenté (plugin)

Le receveur natif `ScheduledNotificationReceiver` (flutter_local_notifications) après affichage appelle `scheduleNextNotification` **dans le process natif**, sans exécuter Dart :

- `matchDateTimeComponents` / fréquence Daily|Weekly → prochaine occurrence calendaire ;
- `repeatInterval` / `periodicallyShowWithDuration` → prochaine occurrence selon `calledAt + k × interval`.

Source : code plugin `ScheduledNotificationReceiver.onReceive` → `scheduleNextNotification` (consulté pour V4-02).

Donc l’hypothèse « une alarme ponctuelle morte après le premier tir » est **insuffisante** pour J7…J28 sans ouverture. Il faut une planification **récurrente côté plugin**, toujours en mode **inexact**.

### 5.2 Stratégie retenue (actualisée V4-04-C2 récurrence)

1. Vérité métier = SQLite rappel (`enabled`, `interval_days`, `anchor_at`, `snooze_until`, état de prise de connaissance §4.10).
2. Contrat temporel unique = `ReminderPolicy` (Dart) / `ReminderPolicyClock` (Kotlin) — matinées calendaires pour la **grille** ; `snooze_until` = instant absolu intra-journée (§4.6), pas `24h×N`.
3. Planification OS = **une alarme par rappel actif**, armée et annulée depuis Dart via le canal natif `io.github.cometom3.inventory/reminders`.
4. Récurrence autonome = `ReminderAlarmReceiver` présente l’attention puis calcule et arme la **prochaine** occurrence de grille (même chemin pour tous les `interval_days`). **Aucun horizon fini** d’occurrences préplanifiées.
5. Projection technique = `SharedPreferences` `inventory_reminder_schedules` (liste JSON). Reconstructible ; invalidée à chaque réconciliation / cancel ; **pas** une seconde vérité métier.
6. Mutations métier ⇒ réconciliation ciblée (cancel + upsert ou cancel seul). Boot / `TIME_SET` / `TIMEZONE_CHANGED` / `MY_PACKAGE_REPLACED` ⇒ `ReminderLifecycleReceiver` réarme depuis la projection (sans Flutter). Ouverture / restore ⇒ `reconcileAll` depuis SQLite.
7. `flutter_local_notifications` n’est plus la source de récurrence métier (conservé pour nettoyage des schedules pré-C2). **Ne pas** utiliser `periodicallyShowWithDuration` ni des récurrences `matchDateTimeComponents` distinctes selon N.
8. **Précision temporelle (E — V4-RAP-04-C1) :** la programmation **exacte** est une **capacité optionnelle** lorsque disponible et autorisée par l’utilisateur / l’OS, avec **repli automatique** vers la programmation **inexacte** si refus, révocation ou indisponibilité. Son adoption produit reste **hors chemin critique initial** d’intégration (socle = inexact + repli). Pas de service permanent ; pas de demande d’exemption batterie comme prérequis.

Limites plateforme inchangées (Doze, permission, arrêt forcé, livraison approximative si inexact). La mémoire métier survit ; la cloche aussi.

---

## 6. Modèle relationnel proposé

Schéma retenu pour Drift (V4-04 : `schemaVersion` 20 ; V4-04-C2 : **21** — CHECK Stock `quantity IN (0,1,2,3,4)`).

### 6.1 `actions`

- `id` TEXT PK  
- `inventory_id` TEXT NOT NULL → inventories  
- `target_node_id` TEXT NOT NULL  
- `title` TEXT NOT NULL CHECK length > 0  
- `origin` TEXT NOT NULL CHECK IN (`manual`, `objective_sell`, `objective_donate`, `objective_repair`)  
- `created_at` / `updated_at` TEXT NOT NULL  
- FK `(inventory_id, target_node_id)` → `nodes(inventory_id, id)` **ON DELETE RESTRICT**  
- Index `(inventory_id, target_node_id)`  
- Unique partiel recommandé : une seule ligne par `(target_node_id, origin)` lorsque `origin ≠ manual` (anti-doublon objectif)

Contrôle domaine : cible `space = goods`, `status = active`, type admissible.

### 6.2 `reminders`

- `id` TEXT PK  
- `inventory_id` TEXT NOT NULL  
- `target_kind` TEXT NOT NULL CHECK IN (`node`, `action`)  
- `target_id` TEXT NOT NULL  
- `interval_days` INTEGER NOT NULL CHECK ≥ 1  
- `enabled` INTEGER NOT NULL  
- `anchor_at` TEXT NOT NULL  
- `snooze_until` TEXT NULL  
- `created_at` / `updated_at` TEXT NOT NULL  
- **UNIQUE** `(inventory_id, target_kind, target_id)` (selon recommandation §4.3)  
- Index `(inventory_id, enabled)`

Intégrité cible :

- Si `action` : FK vers `actions(id)` **ON DELETE CASCADE** (colonne dédiée nullable `action_id` **ou** contrainte validée en transaction domaine + trigger / check applicatif).  
  **Retenu :** colonnes `action_id` NULL et `node_id` NULL avec CHECK exactement une non null, plutôt qu’un polymorphe nu :
  - `action_id` → actions ON DELETE CASCADE  
  - `node_id` → nodes ON DELETE CASCADE  
  - CHECK ( (action_id IS NOT NULL) ≠ (node_id IS NOT NULL) ) — un seul côté  
  - `target_kind` redondant évitable : dérivable ; **ou** le garder pour clarté de requête. **Retenu :** `node_id` XOR `action_id` sans `target_kind` séparé.

Forme finale retenue :

```text
reminders (
  id, inventory_id,
  node_id NULL,      -- Stock | À acheter (plus Biens en configuration courante)
  action_id NULL,    -- action
  interval_days, enabled, anchor_at, snooze_until,
  acknowledged_occurrence_at NULL,  -- V4-RAP-04-C2
  reminder_hour, reminder_minute,   -- V4-RAP-01
  created_at, updated_at,
  CHECK ( (node_id IS NULL) != (action_id IS NULL) ),
  UNIQUE (inventory_id, node_id) WHERE node_id IS NOT NULL,  -- si SQLite partial index
  UNIQUE (inventory_id, action_id) WHERE action_id IS NOT NULL
)
```

Si les index partiels Drift sont pénibles : unicité assurée par le domaine + index non unique, en attendant. L’unicité Stock reste obligatoire métier.

### 6.3 Dérivé / technique

| Élément | Nature |
|---|---|
| Branches arbre Actions | Dérivées |
| Suspension Stock | Dérivée du niveau |
| Notification / alarm id | Technique reconstructible |
| Cache plugin | Technique ; purge à la restore |

---

## 7. Responsabilités

| Responsabilité | Lieu proposé |
|---|---|
| CRUD actions, origines objectif, garde-fous retrait | Domaine (extension `InventoryEngine` ou collaborateur `ActionRepository` appelé par le moteur sur les points d’intégrité) |
| Projection arbre Actions | Couche app / requête domaine dédiée — pas une copie SQL de Biens |
| Règles récurrence, report, attention / acquittement, schedulable | Module domaine `ReminderPolicy` (+ règles d’attention §4.10 ; pur, testable) |
| Persistance rappels | DAO Drift |
| Planification Android + réconciliation | `ReminderScheduler` (infra) — **hors** moteur métier |
| Présentation OS / cloche | Présentation ; lit le domaine ; retire les surfaces après Consulter / Vu / Reporter (§4.9–§4.11) |
| Navigation payload → espace + `revealNode` + sous-ligne | App (V4-05) |

Un seul `ReminderScheduler` pour les quatre espaces.

---

## 8. Réconciliation

| Situation | Mode |
|---|---|
| Create / update / snooze / enable / disable d’un rappel | Ciblé : cancel id + schedule si `effectively_schedulable` |
| Niveau Stock 0 ↔ >0 | Ciblé sur ce produit |
| Retrait cible | Cancel |
| Boot, restore, changement fuseau détecté, cold start | Global idempotent : pour chaque rappel schedulable, cancel+schedule ; cancel les orphelins techniques |
| Échec OS après succès SQLite | Domaine reste vrai ; retry à la prochaine réconciliation ; pas de transaction distribuée |

**Profils (4.1, `v4.1-ref-aud-01-c1`, RAP-05, `RET-50`).** Chaque base de profil a son moteur et ses rappels ; la planification native est identifiée par la clé `<profil>:<rappel>` (identifiant de notification, étiquette, pont SQLite natif). Une clé sans profil est antérieure aux profils et appartient à Domestique ; elle est retirée à la reconstruction de Domestique. Réconciliation et annulation globales portent **par profil** : aucune opération d'un profil n'annule la planification de l'autre ; les entrées d'essai (identifiant non UUID) ne sont pas touchées. Les interventions natives (Vu, Reporter) sont rejouées dans le moteur du profil de leur clé. La cloche (§10.1) réunit les profils ouverts, chaque entrée identifiée par son profil.

---

## 9. Sauvegarde

Dès V4-03 / V4-04, toute sauvegarde « complète » inclut `actions` et `reminders`. Schéma de données backup : **5** = actions ; **6** = + reminders ; **7** = + `notes` optionnelles sur actions (V4-05-C4). Imports acceptés : **1–7**.

Après restore : purge planification locale du **profil restauré** ; réconciliation de ce profil (annulation de ses clés puis rebuild ; `cancelAll` global remplacé, `RET-50`). `snooze_until` et `anchor_at` restaurés ; si `next` déjà passé, la réconciliation avance sur la grille sans rafale. Les alarmes OS ne sont pas sérialisées.

V4-07 : consolidation livrée (`docs/rapport-v4/v4-07-sauvegarde-consolidation.md`) ; réception utilisateur distincte.

---

## 10. Décisions (synthèse)

| Sujet | Statut |
|---|---|
| Objectif retiré / changé | **Approuvé (V4-13 / C2)** : changement = actualisation en place (id, notes, rappel conservés ; `OUV-08` titre personnalisé) ; Aucun = retirer l’action d’origine ; retrait manuel ⇒ garder l’objectif, pas de recréation auto |
| Branches vides | Disparition naturelle (`OUV-02` ouvert) |
| Multiplicité rappels | **Approuvé** : un par action (rappels nœuds retirés V4-05-C6 / `RET-01`) |
| Fréquence | **Approuvé (V4-RAP-01 / C2)** : défaut 7 j ; roulette 1..90 j (fiche et ligne) ; valeurs > 90 conservées en lecture ; cycle rapide remplacé |
| Report ponctuel | **Approuvé V4-RAP-04-C1** : minutes, journée civile courante seulement ; presets 5/10/15/30/60 ; sans changer fréquence ni ancre ; sensoriel autorisé à la reprise (`Q5` surfaces in-app) |
| Prise de connaissance / Consulter / Vu | **Approuvé V4-RAP-04-C1** — §4.9–§4.10 |
| Présentation contextuelle | **Approuvé V4-RAP-04-C1** — §4.11 (comportements ; pas de modes techniques utilisateur) |
| Exacte optionnelle | **Approuvé V4-RAP-04-C1** — §5.2·8 ; hors chemin critique initial |
| Besoin acquis/abandonné | **Approuvé** : supprimer rappel legacy + annuler OS |
| Heure souhaitée | **Approuvé (V4-RAP-01 / C2)** : 08:00 locale par défaut, réglable en fiche Action (`RAP-09`, `FIC-04`) |
| Intégration UI | **Approuvé** : mécanismes arborescents existants ; pas de page/dialogue/grammaire nouveaux pour la config permanente |
| Contenu cloche / navigation | **Approuvé V4-05 / révisé V4-RAP-04-C1** — voir §10.1 |

### 10.1 Cloche (V4-05 / V4-RAP-01-C3 / **révisée V4-RAP-04-C1**)

Finalité : point d’accès transversal aux rappels dont l’**attention courante** est due et **non acquittée** (§4.10), pas une liste de tâches à accomplir ni un historique général d’occurrences. Pas de compteur d’occurrences manquées OS, classement complexe ni mécanisme de productivité. La gestion permanente des rappels récurrents reste dans l’espace Actions.

**Présentation (C3 / C4 / C6 — inchangée dans ses mécanismes) :** bulle ancrée à la cloche AppBar (allongement / rétraction) ; toggle cloche / clic extérieur / retour ; AppBar toujours accessible ; pas de × ni de voile/assombrissement ; hauteur adaptée au contenu (max demi-écran), Actions complètes à l’ouverture ; sous-lignes déployées. Sous-ligne temporelle : **informations temporelles utiles** (âge d’occurrence, prochain, etc.) — **sans** que l’ancienneté soit un critère d’**exclusion** (G). Fermeture sans validation involontaire d’une édition d’intervalle.

**Visibilité tiroir / pastille (un seul exemplaire par rappel) — V4-RAP-04-C1 :**

- `enabled` et effectivement admissible (action dont la cible Biens est active) ;
- hors report ponctuel actif (`now < snooze_until` ⇒ masqué) ;
- attention courante **non acquittée** (§4.10) — occurrence due calculée sur la grille (`latestDueOccurrenceAt` ≤ now) ;
- **sans limite d’ancienneté** : J0–J2 **n’est plus** un critère d’exclusion (remplace `isDrawerOccurrenceVisible` comme filtre de membership) ;
- **une seule entrée par rappel** : une nouvelle échéance **actualise** la ligne, sans empiler les occurrences ;
- pastille AppBar = **nombre d’entrées** du tiroir (ensemble d’attention) ;
- acquittement (Consulter / Vu), Reporter, désactivation ou suppression → retrait de l’entrée.

Cette membership est **métier** (grille + prise de connaissance) — **pas** une preuve de livraison OS d’une notification.

**Libellés / regroupement :** l’âge d’occurrence peut rester affiché (Aujourd’hui / Hier / …) à titre informatif ; les sections « J3+ exclus » du contrat V4-RAP-01-C3 sont **abrogées** pour la membership.

**Pertinence sticky consultation Actions (`isBellRelevant`) :** distincte du tiroir. Conservée pour le libellé de consultation fiche / sous-ligne Actions tant qu’elle n’entre pas en contradiction avec §4.10 ; elle **ne peuple pas** le tiroir. L’alignement fin sticky ↔ attention acquittée relève de la tranche d’intégration (préservation du libellé utile sans double vérité).

**Ne pas** peupler le tiroir via `nextDue` / `ReminderPolicy.nextDue` seuls (souvent déjà futurs après replanification OS).

**Consultation / navigation (A — V4-RAP-04-C1) :**

- L’ouverture **effective** de la fiche Action concernée depuis la cloche, une notification (**Consulter**) ou une navigation équivalente **acquitte** l’attention courante et retire les présentations associées.
- **Vu** (contrôle explicite) acquitte de même sans exiger la fiche.
- Ni Consulter ni Vu ni Reporter ne modifient la récurrence permanente (`interval_days`, `anchor_at`).
- L’effacement Android seul n’acquitte pas (F).

**Navigation :** payload = `reminder_id` (+ cible dérivée) → espace approprié ; depuis le tiroir, accès direct fiche Action.

API domaine (cible d’intégration) : `listBellReminders()` peuplé par le critère §10.1 révisé ; règles pures d’attention / acquittement ; `latestDueOccurrenceAt` conservé ; `isDrawerOccurrenceVisible` (J0–J2) **n’est plus** le filtre de membership (peut rester utilitaire d’affichage d’âge).

---

## 11. Mandats suivants

| Mandat | S’appuie sur |
|---|---|
| V4-03 | §§3, 6.1, projection, objectifs, intégrité |
| V4-04 | §§4–5, 6.2, scheduler, Stock dérivé |
| V4-05 | §10.1 ; payload `reminder_id` ; navigation contextuelle |
| V4-07 | §9 |
| V4-06 | Hors contrats ; suggestions de `interval_days` seulement |
| V4-RAP-04 tranche 1+ | §4.6, §4.9–§4.11, §5.2·8, §10.1 révisé — réalisation progressive dans Inventory |

Plan directeur : inchangé dans sa structure.

---

## 12. Critères d’acceptation (futurs)

**Métier (tests déterministes).** Action toujours liée ; projection sous le parent du bien (V4-ACT-02) suit rename/move ; pas de second nœud Biens pour l’action ; objectif crée sans rappel et sans doublon d’origine ; changement / retrait d’objectif (fiche) retire l’action d’origine si elle existe ; retrait manuel d’une action d’origine objectif conserve l’objectif sans recréation auto ; withdraw/delete refusés si actions dans le sous-arbre ; action sans rappel possible ; disable ≠ delete ; rappels nœud (legacy) non configurables ni planifiables (V4-05-C6) ; unicité rappel par action ; unicité des noms biens/contenants Biens (§3.6) ; indicateur fiche non consultée (§3.8) posé/levé selon matrice.

**Technique planification.** Après fire simulé / doc plugin : une récurrence 7 j reprogramme sans Dart ; cancel après disable ; restore purge+rebuild.

**Appareil (V4-04 / 07 / RAP-04).** Permission ; livraison approximative matin (ou exacte si option autorisée) ; J7 puis J14 sans ouverture (dans limites OS) ; navigation vers fiche → acquittement (A) ; report minutes intra-journée ; survie après reboot ; dismiss shade ≠ Vu.

**Rappels contextuels (V4-RAP-04-C1 — critères d’intégration).** Ensemble d’attention = dus non acquittés sans plafond J2 ; une entrée par rappel ; Consulter/Vu retirent surfaces ; Reporter 5–60 min sans lendemain ; transitions silencieuses ; pas de boucle après clear shade.
