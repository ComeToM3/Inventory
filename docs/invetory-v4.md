# Inventory V4 — Blueprint

> **Statut documentaire (V4-REF-07) : Partiellement obsolète — référence historique de cycle V4.**  
> **Point d’entrée normatif courant :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` (consolidé V4-REF-06-C2) et `docs/INDEX.md`.  
> **Dispositions remplacées dans ce fichier (non réécrit) :** rappels configurables sur Stock/nœuds (`STO-02`, `RET-01`), cycle rapide de fréquence (`FIC-05`), report en jours (`RAP-02`, `RET-06`), cloche J0–J2 (`RAP-04`, `RET-07`), compactage réservé à Actions (`ARB-05`, `RET-19`), icon-only À acheter (`ARB-06`, `RET-18`).

**Statut :** Référence fonctionnelle et plan de réalisation **V4-00-C1** — en attente de réception utilisateur.  
**Autorité :** ce document remplace les orientations incompatibles du plan V4-00. Le rapport `docs/rapport-v4/v4-00-plan-directeur-realisation.md` reste un historique ; il n’est plus la référence courante.  
**Correctif :** `docs/rapport-v4/v4-00-c1-recentrage-fonctionnel-plan-directeur.md`  
**Contrats / modèle :** `docs/v4-contrats-actions-rappels.md` (V4-02 — arbitrages objectifs et rappels §4 approuvés ; Actions V4-03+C1–C5 ; rappels V4-04 ; **V4-ACT-02** parcours création / projection / unicité / indicateur)  
**Formalisation V4-ACT-02 :** `docs/rapport-v4/v4-act-02-formalisation-contrats-parcours-creation-projection.md` (audit préalable `v4-act-01`)  
**Prérequis :** `docs/Inventory-v3.md` (V3-FINAL-02).  
**Référence applicative de départ :** `2.0.0+4098` · Motorola **6098** · schéma SQLite **18** · sauvegarde format **2** / données **4**.  
**Référence après V4-03 :** `2.0.0+4099` · Motorola **6099** · schéma SQLite **19** · sauvegarde format **2** / données **5** — rapport `docs/rapport-v4/v4-03-realisation-espace-actions.md`.  
**Correctif V4-03-C1 :** `2.0.0+4100` · Motorola **6100** — `docs/rapport-v4/v4-03-c1-continuite-ergonomique-actions.md`.  
**Correctif V4-03-C2 :** `2.0.0+4101` · Motorola **6101** — `docs/rapport-v4/v4-03-c2-visibilite-projection-actions.md`.  
**Consolidation V4-03-C3 :** `2.0.0+4102` · Motorola **6102** — `docs/rapport-v4/v4-03-c3-consolidation-socle-arborescent.md`.  
**Correctif V4-03-C4 :** `2.0.0+4103` · Motorola **6103** — `docs/rapport-v4/v4-03-c4-continuite-fonctionnelle-arborescence.md`.  
**Correctif V4-03-C5 :** `2.0.0+4104` · Motorola **6104** — `docs/rapport-v4/v4-03-c5-selection-hierarchique-actions.md`.  
**V4-04 :** rappels transversaux — `2.0.0+4105` · SQLite **20** · sauvegarde format **2** / données **6** — rapport `docs/rapport-v4/v4-04-realisation-rappels-transversaux.md`.  
**Correctif V4-04-C1 :** `2.0.0+4107` · Motorola **6107** — livraison debug + consolidation planification — `docs/rapport-v4/v4-04-c1-livraison-planification-rappels.md`.  
**Ajustement Stock (fichier C2 graduation) :** cinq niveaux — `2.0.0+4108` · SQLite **21** — `docs/rapport-v4/v4-04-c2-graduation-stock-cinq-niveaux.md`.  
**Consolidation récurrence V4-04-C2 :** `2.0.0+4109` · Motorola **6109** — `docs/rapport-v4/v4-04-c2-recurrence-autonome-rappels.md`.  
**V4-05 cloche :** `2.0.0+6110` · Motorola arm64 **8110** — `docs/rapport-v4/v4-05-cloche-navigation-experimentation.md`.  
**Correctif V4-05-C1 :** `2.0.0+6111` · Motorola arm64 **8111** — `docs/rapport-v4/v4-05-c1-integration-arborescente-rappels.md`.  
**Correctif V4-05-C2 :** `2.0.0+6112` · Motorola arm64 **8112** — préservation acquis + inventaire démo + recentrage rappels Biens — `docs/rapport-v4/v4-05-c2-preservation-acquis-experimentation.md`.  
**Arbitrages V4-05-C3 :** `docs/rapport-v4/v4-05-c3-arbitrages-fonctionnels-ergonomiques.md`.  
**Réalisation V4-05-C4 :** `2.0.0+6113` · Motorola arm64 **8113** · SQLite **22** · sauvegarde données **7** — `docs/rapport-v4/v4-05-c4-enrichissement-informationnel-arborescences.md`.  
**Correctif V4-05-C5 :** `2.0.0+6115` · Motorola arm64 **8115** — interaction directe fréquence rappels (cycle 1→3→7→14→30) — `docs/rapport-v4/v4-05-c5-harmonisation-interaction-directe-rappels.md`.  
**Correctif V4-05-C6 :** `2.0.0+6117` · Motorola arm64 **8117** — rappels recentrés sur Actions uniquement — `docs/rapport-v4/v4-05-c6-recentrage-rappels-actions.md`.  
**Correctif V4-05-C7 :** `2.0.0+6125` · Motorola arm64 **8125** — palette approuvée + géométrie d’embranchement (indent/tracé conjoints) — `docs/rapport-v4/v4-05-c7-retablissement-acquis-arborescences.md`.  
**Préparation V4-05-C8 :** seed expérimentation 7 j (données only, app C7 inchangée) — `docs/rapport-v4/v4-05-c8-consolidation-seed-experimentation.md` ; cohérence comportementale — `docs/rapport-v4/v4-05-c8-coherence-comportementale-seed.md`.  
**V4-07 sauvegarde :** `2.0.0+6126` · Motorola arm64 **8126** · format 2 / données **7** — `docs/rapport-v4/v4-07-sauvegarde-consolidation.md`.  
**V4-07-C1 valorisation directe :** `2.0.0+6128` · Motorola arm64 **8128** — `docs/rapport-v4/v4-07-c1-valorisation-directe-biens.md`.  
**V4-08 hiérarchie visuelle emplacements :** `2.0.0+6129` · Motorola arm64 **8129** — `docs/rapport-v4/v4-08-hierarchie-visuelle-emplacements.md`.  
**V4-08-C1 densité par espace :** `2.0.0+6130` · Motorola arm64 **8130** — `docs/rapport-v4/v4-08-c1-densite-arborescences.md`.  
**V4-08-C2 trois présentations :** `2.0.0+6131` · Motorola arm64 **8131** — `docs/rapport-v4/v4-08-c2-trois-presentation-arborescences.md`.  
**V4-10 traits de liaison :** `2.0.0+6132` · Motorola arm64 **8132** — `docs/rapport-v4/v4-10-raffinement-traits-liaison-arborescence.md`.  
**Correctif V4-10-C1 :** `2.0.0+6133` · Motorola arm64 **8133** — `docs/rapport-v4/v4-10-c1-harmonisation-raffinement-traits-liaison.md`.  
**V4-11 Actions arborescence :** `2.0.0+6135` · Motorola arm64 **8135** — `docs/rapport-v4/v4-11-consolidation-harmonisation-espace-actions.md`.  
**Correctif V4-11-C1 :** `2.0.0+6136` · Motorola arm64 **8136** — `docs/rapport-v4/v4-11-c1-compactage-local-deploiement-progressif-actions.md`.  
**Correctif V4-11-C2 :** `2.0.0+6137` · Motorola arm64 **8137** — `docs/rapport-v4/v4-11-c2-conservation-ancrage-visuel-arborescence.md`.  
**Correctif V4-12 :** `2.0.0+6138` · Motorola arm64 **8138** — `docs/rapport-v4/v4-12-compteurs-arborescents-harmonisation-sous-lignes.md`.  
**Correctif V4-13 :** `2.0.0+6139` · Motorola arm64 **8139** — `docs/rapport-v4/v4-13-consolidation-objectifs-actions-fiches-biens.md`.  
**V4-12 rappels (info / visibilité / pastille) :** `2.0.0+6141` · Motorola arm64 **8141** — `docs/rapport-v4/v4-12-consolidation-informationnelle-visuelle-fonctionnelle-rappels.md`.  
**V4-RAP-01 rappels (décompte / roulette 1–90 j / heure) :** `2.0.0+6143` · arm64 **8143** (SQLite 23 / backup 8) — `docs/rapport-v4/v4-rap-01-consolidation-temporelle-ergonomique-rappels.md`.  
**V4-RAP-01-C1 rappels (✓/× + liste cloche = Actions) :** `2.0.0+6145` · arm64 **8145** — `docs/rapport-v4/v4-rap-01-c1-harmonisation-ergonomique-restitution-actions-rappels.md`.  
**V4-RAP-01-C2 rappels (ouverture haut + sous-lignes déployées) :** `2.0.0+6147` · arm64 **8147** — `docs/rapport-v4/v4-rap-01-c2-ouverture-superieure-consultation-immediate-rappels.md`.  
**V4-RAP-01-C3 rappels (tiroir AppBar + filtre J0–J2 + pastille compte) :** `2.0.0+6150` · arm64 **8150** — `docs/rapport-v4/v4-rap-01-c3-tiroir-superieur-gestion-temporelle-occurrences-rappel.md`.  
**V4-RAP-01-C4 rappels (bulle ancrée cloche + hauteur adaptative) :** `2.0.0+6154` · arm64 **8154** — `docs/rapport-v4/v4-rap-01-c4-bulle-ancrage-cloche-dimensionnement-adaptatif.md`.  
**V4-RAP-01-C5 rappels (qualification cycle J0–J2 / matrice intervalles) :** qualification — aucune correction produit — `docs/rapport-v4/v4-rap-01-c5-qualification-cycle-visibilite-rappels-recurrents.md`.  
**V4-RAP-01-C6 rappels (libellé âge occurrence dans la bulle) :** `2.0.0+6162` · arm64 **8162** — `docs/rapport-v4/v4-rap-01-c6-clarification-restitution-temporelle-occurrences-rappel.md`.  
**V4-15-C1 Actions (précisions structurées + sélecteurs rappel fiche) :** `2.0.0+6165` · Motorola **10165** — `docs/rapport-v4/v4-15-c1-consolidation-saisie-precisions-selecteurs-rappel-fiches-actions.md`.  
**V4-16 préparation validation physique (sauvegarde + inventaire vierge) :** `2.0.0+6166` · Motorola **12166** — `docs/rapport-v4/v4-16-preparation-validation-physique-conditions-reelles.md`.  
**Correctif V4-14 :** `2.0.0+6142` · Motorola arm64 **8142** — `docs/rapport-v4/v4-14-harmonisation-roulettes-position-arborescentes.md`.  
**Correctif V4-14-C1 :** `2.0.0+6144` · Motorola arm64 **8144** — `docs/rapport-v4/v4-14-c1-contexte-parental-defilement-roulettes-position.md` (réception tactile **non conforme**).  
**Correctif V4-14-C2 :** `2.0.0+6146` · Motorola arm64 **8146** — `docs/rapport-v4/v4-14-c2-retablissement-tactile-roulettes-position.md` (réception tactile **non conforme**).  
**Correctif V4-14-C3 :** `2.0.0+6148` · ému / Motorola **8148** — `docs/rapport-v4/v4-14-c3-diagnostic-differentiel-tactile-roulettes-position.md` (réception **non conforme** — parcours).  
**Correctif V4-14-C4 :** `2.0.0+6149` · Motorola arm64 **8149** — `docs/rapport-v4/v4-14-c4-qualification-contenu-parcours-hierarchique-roulettes-position.md` (réception **non conforme** — fluidité).  
**Correctif V4-14-C5 :** `2.0.0+6153` · Motorola arm64 **8153** — `docs/rapport-v4/v4-14-c5-consolidation-fluidite-continuite-defilement-roulettes-position.md` (réception **non conforme** — lag / double affichage).  
**Correctif V4-14-C6 :** `2.0.0+6156` · Motorola arm64 **8156** — `docs/rapport-v4/v4-14-c6-simplification-restitution-fluidite-roulettes-position.md` (réception **non conforme**).  
**V4-14-C7 (reconception défilement hiérarchique — analytique) :** `docs/rapport-v4/v4-14-c7-reconception-mecanisme-defilement-hierarchique.md` — en attente de validation.  
**V4-REF-03 / C1 (discipline ADB / garde-fou) :** `docs/rapport-v4/v4-ref-03-consolidation-discipline-operationnelle-android-qualification.md` · `docs/rapport-v4/v4-ref-03-c1-garanties-garde-fou-operationnel-android.md` · référentiel §7.3 · `docs/dev-adb.md` · `tool/adb_inventory.py`.  
**Vision V5 (non implémentée) :** `docs/Inventory-V5-Blueprint.md`.  
**Frontière :** Partie I = décisions fonctionnelles. Partie II = stratégie de réalisation. Aucune implémentation n’est autorisée tant qu’un mandat de réalisation n’est pas ouvert.

---

# Partie I — Référence fonctionnelle

## 1. Finalité

Inventory est une mémoire externe active de la vie matérielle. L’application se souvient pour l’utilisateur et le laisse libre d’agir au moment opportun.

V4 permet essentiellement :

- d’enregistrer des intentions associées à l’environnement matériel ;
- de conserver ces intentions sans devoir s’en souvenir en permanence ;
- de recevoir des rappels périodiques sur les informations jugées pertinentes ;
- de retrouver le contexte matériel associé à ces rappels.

Inventory reste **généraliste**. Aucun secteur, contexte professionnel ou projet pilote ne détermine l’architecture fonctionnelle. Un projet pilote n’est qu’un contexte d’usage et d’évaluation.

V4 n’est pas :

- un gestionnaire spécialisé de stocks alimentaires ;
- un système de traçabilité commerciale ;
- un gestionnaire de lots ;
- un agenda ;
- un gestionnaire généraliste de tâches ;
- un outil de planification ou de mesure de la productivité.

Principes permanents : pertinence, progressivité, utilité, mémoire plutôt que planification, liberté plutôt que productivité. Autonomie locale, densité, manipulation directe, absence de redondance.

## 2. Organisation

Quatre espaces, barre inférieure :

| Espace | Responsabilité |
|---|---|
| Biens | Ce que je possède |
| Stock | Ce que je consomme (comportement V3 conservé) |
| À acheter | Ce dont j’ai besoin |
| Actions | Intentions liées à des éléments de Biens |

Une **cloche** dans la barre supérieure, depuis les quatre espaces, ouvre un **tiroir** des occurrences de rappel arrivées à échéance et encore visibles (trois jours calendaires J0–J2). Ce n’est pas un cinquième espace ; la configuration récurrente se gère dans Actions.

Les responsabilités et comportements V3 restent, sauf adaptation explicitement exigée ci-dessous.

## 3. Exclusion des dates métier

L’utilisateur ne gère pas de dates dans les nouvelles capacités V4.

Ne pas introduire de saisie, consultation ou gestion utilisateur de :

- date d’achat ;
- date de préparation ;
- date de création exposée comme champ métier nouveau ;
- date prévue d’une action ;
- date d’échéance ;
- date limite de conservation.

Le mécanisme fonctionnel repose sur des **durées** et des **fréquences de rappel**.

Des informations temporelles internes peuvent servir au calcul, à la persistance et à la planification technique. Elles ne sont pas de nouveaux champs métier exposés.

Cette décision ne supprime pas les informations historiques déjà pertinentes en V3 (par exemple une date d’achat déjà présente sur un bien). Elle n’en fait pas un axe V4.

## 4. Continuité de l’arborescence

L’arborescence est le **socle commun** (voir principes UX §2 bis et référentiel d’ingénierie §4.1) : Biens, Stock, À acheter et Actions en sont des spécialisations. Actions prolonge la grammaire V3 lorsque le sens métier le permet :

structure hiérarchique, emplacements, contenants, éléments terminaux, dépliage, ligne et sous-ligne, création rapide, triple clic, balayages, appuis de consultation, modification, roulettes, fiches, navigation contextuelle.

Ne pas recopier une opération qui n’a pas de sens dans Actions. Ne pas inventer une nouvelle grammaire si l’existante suffit. Réutiliser l’expérience ne fige pas chaque implémentation interne.

## 5. Espace Actions

Une action est une intention associée **obligatoirement** à un élément existant de Biens : emplacement, bien ou bien contenant.

Plusieurs actions indépendantes peuvent viser le même élément.

Exemples : guitare → apprendre une chanson, changer les cordes ; chambre → faire le ménage ; voiture → changer l’huile.

Une action sans élément matériel est interdite. Si le contexte n’existe pas encore, l’utilisateur crée d’abord l’élément dans Biens (parcours rapide prévu). Pas de tâches personnelles parallèles.

### 5.1 Représentation

Actions conserve la logique d’arbre.

- Les emplacements restent des emplacements.
- Un bien porteur d’intentions peut se présenter comme contenant d’actions.
- Les actions sont les éléments terminaux.
- Un emplacement peut porter directement des actions.

Exemple (projection V4-ACT-02) :

```text
Biens : Appartement / Chambre / Support de guitare / Guitare
Actions : Appartement / Chambre / Support de guitare / Apprendre une chanson
                                                   └─ sous-ligne : Guitare
                                                 / Changer les cordes
                                                   └─ sous-ligne : Guitare
```

La terminologie et le modèle technique se fixent au mandat de conception. Cette représentation n’impose pas à elle seule une nouvelle catégorie de données. Détail contractuel : `docs/v4-contrats-actions-rappels.md` §3.2–3.8 · formalisation `docs/rapport-v4/v4-act-02-formalisation-contrats-parcours-creation-projection.md`.

### 5.2 Chemin matériel

À la création d’une action, Inventory projette l’intention sous le **parent du bien associé**, pas sous le bien comme niveau intermédiaire redondant. Le nom du bien figure dans la sous-ligne. Les associations métier (`target_node_id`) restent la vérité.

Les branches déjà présentes sont réutilisées. Les branches manquantes nécessaires au chemin d’accueil sont représentées automatiquement. L’utilisateur ne reconstruit pas la hiérarchie à la main.

Actions n’est pas une copie intégrale de Biens. Projection (V4-03-C2 révisée V4-ACT-02) :

- emplacements visibles même sans action (sauf **À classer** vide — contrats §3.7 / V4-ACT-03) ;
- biens-contenants projetés lorsqu’ils sont requis pour des descendants ;
- le bien associé n’est plus projeté **uniquement** pour porter ses actions ;
- sous-ligne d’action : nom du bien associé + informations déjà prévues.

### 5.3 Création

**Depuis Actions.** Bouton `+` flottant → fiche complète **sans** préassociation ; association à un bien obligatoire à l’enregistrement ; création éventuelle d’un bien simple par le `+` du sélecteur (nom seul ; destination §3.7 si aucun emplacement). Triple clic sur une **action** existante → action sœur (même bien), sans préremplir le titre avec le nom du bien. Pas de `+` de ligne ni de roulette sur emplacement ; pas de création d’emplacement depuis Actions.

**Enrichissement.** Après création : appui moyen, sous-ligne, crayon, fiche.

**Depuis Biens.** Balayage gauche → **Créer une action** (remplace Aucun) → fiche Action avec bien préassocié, sans modifier l’objectif. Retrait d’objectif (**Aucun**) depuis la fiche Bien uniquement. Les objectifs Vendre / Donner / Réparer restent sur le balayage et la fiche (§5.4).

**Titre.** Ne pas préremplir le titre d’une action manuelle avec le nom du bien.

**Unicité des noms de biens** et **indicateur de fiche non consultée** : contrats §3.6 et §3.8.

### 5.4 Objectifs

Attribuer un objectif dans Biens crée immédiatement une action correspondante, sur le modèle d’une création rapide :

- Vendre → action « Vendre » ;
- Donner → action « Donner » ;
- Réparer → action « Réparer ».

Le chemin exact est reproduit. Aucun rappel, aucune fréquence, aucune date, aucune saisie supplémentaire au moment de l’objectif. L’utilisateur précise plus tard s’il le souhaite.

Prévenir les doublons accidentels.

Devenir de l’action si l’objectif est retiré ou changé : **approuvé** — retirer l’action issue de l’ancien objectif, si elle existe. Si une action d’origine objectif est retirée manuellement : conserver l’objectif et ne pas recréer automatiquement l’action. Détail : `docs/v4-contrats-actions-rappels.md` §3.4.

### 5.5 Cycle de vie

Simple et volontaire.

| Opération | Effet |
|---|---|
| Retirer | Supprime l’action et son éventuel rappel. L’élément matériel reste. |
| Désactiver le rappel | L’action reste ; plus de nouvelles notifications. |
| Réactiver le rappel | Reprise **manuelle** de la récurrence. |

Une action peut rester sans rappel aussi longtemps que voulu.

Hors V4 : état obligatoire Accompli ou Abandonné, historique spécialisé des actions terminées, statistiques d’accomplissement, réactivation automatique des actions dormantes, tâches récurrentes après un accomplissement.

La récurrence concerne le **rappel**, pas l’accomplissement périodique de l’action.

### 5.6 Protection des associations

Un élément matériel qui a des actions associées ne peut pas être retiré tant que ces actions existent. L’utilisateur retire d’abord les actions.

Ne pas accomplir, abandonner ou supprimer les actions automatiquement lors d’un retrait de bien.

La même protection s’applique à la suppression définitive et aux contenants qui portent encore des actions (directement ou dans leur sous-arbre représenté) : pas d’action orpheline, pas de destruction automatique pour « résoudre » le conflit.

## 6. Action et rappel

| Concept | Rôle |
|---|---|
| Action | Intention liée à un élément de Biens |
| Rappel | Mémoire périodique |

Une action peut exister sans rappel.

Un rappel vise exclusivement une **action** (V4-05-C6). Les intentions liées aux possessions, au Stock ou à À acheter s’expriment via des actions lorsqu’un rappel est souhaité — **pas de rappel direct sur un nœud** Biens, Stock ou À acheter.

Consultation via la **cloche** depuis les quatre espaces. Les lignes historiques `node_id` (Stock / À acheter / Biens), si présentes, restent en SQLite : non configurables, non planifiées, sans conversion automatique en Actions ni suppression silencieuse.

Une responsabilité commune gère récurrence, activation, désactivation, report et notification. Pas quatre mécanismes indépendants. Le découpage technique se fixe dans les mandats de réalisation, sans tout concentrer par défaut dans `InventoryEngine`.

## 7. Rappels

Association rapide depuis l’arborescence, notamment par balayage contextuel lorsque c’est pertinent. Pas de formulaire lourd ni de navigation disproportionnée. La fréquence est modifiable. L’activation est facultative : ni la création d’un élément ni celle d’une action n’imposent un rappel. Pas de calendrier ni d’échéance.

**Interaction fréquence (V4-05-C5 / C6) :** tap sur le trailing `N`🔔 **dans Actions** = cycle rapide **1 → 3 → 7 → 14 → 30 → 1**. Personnalisation précise : fiche de l’action. Balayage rappel (Actions) : panneau de configuration (Actif, report, retrait).

### 7.1 Récurrence

- Le premier rappel intervient **après** le premier intervalle. « Tous les sept jours » signifie d’abord dans sept jours, puis périodiquement.
- Les rappels continuent tant qu’ils sont actifs.
- Le moment privilégié est le **début de journée**.
- La fréquence est modifiable.
- Un report ponctuel ne change pas la fréquence habituelle.
- Désactivation temporaire possible.
- Réactivation d’un rappel d’action : manuelle.
- Consulter ou fermer une notification ne retire pas l’action et ne termine pas le rappel.
- Une nouvelle notification du même rappel remplace la précédente.
- Retirer l’élément concerné ou le rappel empêche les notifications devenues sans objet.

Ce n’est pas une gestion d’échéances. Report ponctuel et recalcul interne : formalisés dans `docs/v4-contrats-actions-rappels.md` §4.6 (durée libre, défaut 1 jour ; sans modifier la fréquence ni l’ancrage).

## 8. Stock

Le Stock V3 est conservé : identité du produit, acquisition, historique existant. Graduation courante (V4-04-C2) : **1 / 3/4 / 2/4 / 1/4 / 0** (valeurs 1 / 0,75 / 0,50 / 0,25 / 0 ; stockage quarts 4 / 3 / 2 / 1 / 0).

V4 y ajoute le rappel transversal sur le produit. **Un seul rappel par produit** dans ce périmètre.

Hors V4 : lots, sous-stocks par acquisition, dates d’achat ou de préparation, quantités par lot, dates limites à renseigner, traçabilité alimentaire, classification obligatoire nouvelle.

### 8.1 Niveau nul

Lorsque le niveau atteint zéro :

- le rappel devient temporairement inactif ;
- sa configuration est conservée ;
- les notifications sans objet cessent.

Lorsque le niveau redevient supérieur à zéro :

- un rappel qui était actif avant la suspension **reprend automatiquement** ;
- un **nouvel intervalle complet** commence.

Cette suspension liée à l’absence de stock est distincte d’une désactivation volontaire. Un réapprovisionnement ne réactive pas un rappel que l’utilisateur a désactivé.

Pas de gestion des acquisitions successives pour obtenir ce comportement.

## 9. Assistance contextuelle aux durées

Assistance **facultative** au rappel généraliste : suggérer une durée à partir d’informations déjà disponibles (nom du produit, nom d’emplacement, contexte hiérarchique, références fiables), sans demander de dates.

Exemple de piste : reconnaître qu’un produit est dans un réfrigérateur ou un congélateur et proposer une durée de rappel. La suggestion s’ignore ou se modifie.

Ce n’est pas une structure métier spécialisée, ni un catalogue exhaustif produit par produit à construire dans le plan, ni une garantie de sécurité alimentaire. Ne pas inventer de durées. Ne pas déduire avec certitude l’état réel d’un produit.

Le principe se rapproche de la reconnaissance contextuelle des icônes ; l’implémentation actuelle des icônes n’est pas supposée réutilisable telle quelle. Faisabilité, sources, limites et stratégie : **étude ultérieure**.

## 10. Cloche et notifications

La cloche est accessible depuis les quatre espaces. Elle constitue un **point d’accès transversal aux intentions et informations actuellement pertinentes**, non une liste de tâches à acquitter. Pas d’historique, de compteur d’occurrences manquées, de classement complexe ni de mécanisme de productivité.

### Contenu

Uniquement les rappels actuellement pertinents :

- volontairement actifs ;
- effectivement admissibles selon leur état métier ;
- dont la **première échéance** est atteinte ;
- non temporairement masqués par un report ponctuel.

Exclure : rappels futurs non encore échus, suspendus, désactivés, ou dont la cible n’existe plus. Un même rappel n’apparaît qu’**une seule fois**, indépendamment du nombre d’occurrences écoulées.

**Distinction temporelle (approuvée V4-05) :** la pertinence cloche s’appuie sur la première échéance (`firstDue`), pas sur `nextDue`. `nextDue` représente la prochaine occurrence à planifier côté OS et peut déjà être une maturité future après replanification native ; cette replanification ne doit **pas** faire disparaître un rappel actuellement pertinent de la cloche. Réutiliser le contrat temporel commun (`ReminderPolicy`) sans seconde politique de récurrence.

Le rappel reste pertinent jusqu’à modification effective de son admissibilité, report, réinitialisation d’intervalle, désactivation ou suppression.

### Consultation

Consultation depuis la cloche ou une notification Android : **aucun effet métier** — pas d’acquittement implicite, pas d’état lu/non lu, pas de report automatique, pas de désactivation, pas de modification d’ancrage ni de fréquence. La récurrence Android continue indépendamment de la consultation.

Sélection d’un rappel : navigation contextuelle vers l’arbre — espace approprié, branches dépliées, élément localisé, sous-ligne consultable — plutôt que l’ouverture systématique de la fiche.

La notification système et la cloche s’appuient sur les mêmes critères de pertinence métier. La mémoire des intentions ne dépend pas de la livraison effective d’une notification Android.

Contraintes : permissions, arrière-plan, limites de l’OS. Pas de serveur, de compte ni de service distant. Pas de promesse d’heure exacte.

## 11. Persistance (conséquences)

À prévoir dans les sauvegardes présentées comme complètes :

- identité des actions et associations aux éléments matériels ;
- représentation hiérarchique nécessaire à ces associations (ou règles de reconstruction fidèles à partir des identités) ;
- configurations de rappel ;
- activation volontaire et suspension liée au stock ;
- informations internes de récurrence utiles à la reprise.

États techniques de planification OS : reconstructibles. Ne pas exclure silencieusement une information métier d’une sauvegarde complète.

Pendant le développement, reconstruction propre autorisée. Pas de chantier de migrations intermédiaires. Schéma et format : inchangés par le présent document ; évolution lors des mandats de réalisation.

## 12. Décisions ouvertes

Non arbitrées :

- branches Actions devenues inutiles ;
- modalités précises de création rapide si le contexte matériel manque ;
- faisabilité et stratégie de suggestion contextuelle ;
- observation appareil des limites OEM (Doze, arrêt forcé) au-delà de la stratégie V4-01 / V4-02.

Fermées (ne pas rouvrir) : pas de dates métier V4, pas de lots, pas de Stock spécialisé, pas d’action orpheline, pas d’états Accompli/Abandonné obligatoires, réactivation manuelle des rappels d’action, protection contre le retrait tant que des actions existent, retrait de l’action d’origine lorsque l’objectif change ou revient à Aucun, conservation de l’objectif sans recréation auto après retrait manuel d’une action d’origine objectif, **un rappel par action** (**pas de rappel direct nœud** Biens/Stock/À acheter, V4-05-C6 — les mentions historiques de « suspension Stock » dans le plan Partie II ci-dessous sont remplacées par C6), fréquence initiale **7 jours** et durée libre jours/semaines, matin **08:00** locale, report ponctuel durée libre défaut **1 jour**, suppression du rappel à l’acquisition/abandon À acheter, configuration via mécanismes arborescents existants sans page/dialogue/grammaire nouveaux, **contenu cloche = rappels actuellement pertinents** (première échéance atteinte ; pas `nextDue` OS), consultation sans effet métier, pas d’historique ni de productivité dans la cloche.

Les choix techniques ordinaires (fichiers, API Dart, détails Drift dans le cadre de ces contrats) se tranchent dans les mandats, sans arbitrage utilisateur.

## 13. Hors périmètre V4

Windows autonome, synchronisation, onboarding (orientation permanente distincte), fonctionnalités de secteur ou de projet pilote.

---

# Partie II — Plan de réalisation

Le découpage V4-00 centré sur un Stock temporel spécialisé est **retiré**. Identifiants conservés lorsqu’ils désignent encore une étape utile ; le contenu est recentré.

| ID | Rôle actuel |
|---|---|
| V4-00 | Plan initial — historique, orientations incompatibles remplacées par C1 |
| V4-00-C1 | Référence courante (ce document) |
| V4-01 | Faisabilité des notifications locales Android |
| V4-02 | Contrats fonctionnels et modèle (actions, rappels, intégrité, sauvegarde) |
| V4-03 | Espace Actions utilisable |
| V4-04 | Rappels transversaux, y compris Stock |
| V4-05 | Cloche et navigation contextuelle |
| V4-06 | Assistance facultative aux durées |
| V4-07 | Sauvegarde effective et réception |

Ancien V4-03 (dates, lots, conservation) : **abandonné**. Anciens V4-04 à V4-08 : contenus repris, regroupés ou retirés selon le tableau ci-dessus ; ne pas les exécuter tels que décrits dans le rapport V4-00.

## V4-01 — Notifications locales Android

- **Objectif :** savoir ce que l’OS permet réellement (arrière-plan, permissions, précision, redémarrage).
- **Périmètre :** étude ; PoC seulement si un mandat ultérieur l’autorise. Pas de fonctionnalité produit ici.
- **Dépendances :** réception de C1.
- **Réutilisation :** cycle de vie applicatif, manifeste actuel (`targetSdk` 36). Aucune dépendance installée par C1.
- **Décisions préalables :** aucune fonctionnelle nouvelle.
- **Livrable :** rapport de faisabilité et stratégie de repli (pas d’heure exacte promise).
- **Acceptation :** contraintes écrites ; effet d’un refus de permission ; conséquence sur la cloche si l’OS ne livre pas.
- **Vérification :** documentaire ; observation appareil seulement si un PoC est ensuite autorisé.
- **État :** rapport V4-01 reçu favorablement sous réserves ; continuité hors process tranchée en V4-02 (récurrence native du plugin).

## V4-02 — Contrats et modèle

- **Objectif :** une source de vérité avant les interfaces complètes.
- **Périmètre :** identité des actions, lien vers Biens, reproduction du chemin, protection retrait/suppression/contenants, rappel commun (activation, suspension Stock, récurrence interne), ce qui est sauvegardé vs reconstruit. Pas de schéma publié comme définitif tant que les décisions ouvertes nécessaires ne sont pas tranchées ou explicitement reportées.
- **Dépendances :** V4-01 pour les contraintes de planification ; arbitrages encore bloquants s’ils apparaissent.
- **Réutilisation :** `InventoryEngine` pour les règles qui lui appartiennent déjà ; Drift ; identité des nœuds ; sauvegarde. Ne pas y verser toute la planification OS.
- **Décisions préalables :** les règles fermées de la Partie I. Les questions ouvertes peuvent rester ouvertes si le contrat le dit.
- **Livrable :** `docs/v4-contrats-actions-rappels.md` + rapport `docs/rapport-v4/v4-02-contrats-modele-actions-rappels.md`.
- **Acceptation :** action toujours liée ; rappel distinct ; un rappel Stock ; suspension ≠ désactivation volontaire ; pas de dates métier exposées.
- **Vérification :** relecture ; tests seulement lorsqu’un mandat d’implémentation les autorise.
- **État :** conception produite ; arbitrages objectifs §5.4 / contrats §3.4 approuvés (GOV-GIT-01). Implémentation Actions : V4-03.

## V4-03 — Espace Actions utilisable

- **Objectif :** enregistrer et retrouver des intentions dans l’arbre.
- **Périmètre :** quatrième espace ; chemin automatique ; plusieurs actions par élément ; action sur emplacement ; création depuis Actions et depuis Biens ; création du contexte manquant ; objectifs Vendre/Donner/Réparer sans rappel ; retrait d’action ; interdiction de retirer l’élément tant que des actions existent. Rappels OS non requis pour clore ce mandat.
- **Dépendances :** V4-02.
- **Réutilisation :** arbre Option C, création rapide, triple clic, roulettes, fiches, objectifs V3.
- **Décisions préalables :** modalités fines de création si contexte absent, et sort des branches vides, peuvent avancer avec une option par défaut documentée ou rester bornées.
- **Livrable :** espace Actions utilisable sur appareil.
- **Acceptation :** parcours de la section validation correspondants ; pas d’action orpheline ; pas de copie indépendante du bien.
- **Vérification :** règles métier + réception Motorola des parcours de création.
- **État :** réalisé — `docs/rapport-v4/v4-03-realisation-espace-actions.md`.

## V4-04 — Rappels transversaux

- **Objectif :** mémoire périodique commune aux quatre espaces.
- **Périmètre :** création rapide d’un rappel ; fréquence modifiable ; activation facultative ; report ponctuel ; remplacement de la notification précédente ; désactivation et réactivation manuelle côté action ; suspension et reprise Stock au passage par zéro ; planification locale selon V4-01. Pas de calendrier.
- **Dépendances :** V4-02 ; V4-01 ; V4-03 pour les rappels d’actions (les rappels Biens, Stock et À acheter peuvent démarrer dès V4-02 si le modèle le permet).
- **Réutilisation :** balayages, sous-ligne, niveaux Stock, acquisition existante.
- **Décisions préalables :** tranchées (contrats §4 / §10) — fréquence, report, matin, cardinalité, acquisition/abandon, UI arborescente.
- **Livrable :** rappels utilisables, y compris notification Android dans la limite démontrée.
- **Acceptation :** premier rappel après un intervalle complet ; reprise Stock sur nouvel intervalle ; désactivation volontaire non annulée par un réapprovisionnement ; mémoire intacte si la notification OS ne part pas.
- **Vérification :** tests de règles de récurrence et de niveau ; observation Android réelle pour la livraison.
- **État :** réalisé sous réserves — `docs/rapport-v4/v4-04-realisation-rappels-transversaux.md` ; C1 livraison — `v4-04-c1-livraison-planification-rappels.md` ; C2 récurrence autonome — `v4-04-c2-recurrence-autonome-rappels.md`.

## V4-05 — Cloche et navigation

- **Objectif :** retrouver le rappel et son contexte sans fiche systématique.
- **Périmètre :** cloche dans les quatre espaces ; ouverture de l’espace, dépliage, localisation, sous-ligne.
- **Dépendances :** V4-04.
- **Réutilisation :** navigation et consultation V3.
- **Décisions préalables :** **approuvées** — contenu = rappels actuellement pertinents (première échéance, pas `nextDue`) ; consultation sans effet métier ; pas d’historique ni productivité.
- **Livrable :** accès transversal ; navigation cloche et notification Android.
- **Acceptation :** le rappel sélectionné mène à l’élément dans l’arbre ; pas de cinquième onglet.
- **Vérification :** parcours utilisateur sur appareil.

## V4-06 — Assistance facultative aux durées

- **Objectif :** suggérer une durée sans dates saisies et sans métier spécialisé.
- **Périmètre :** étude des sources et limites, puis suggestion ignorable et modifiable si la faisabilité est favorable. Pas de catalogue exhaustif imposé par ce plan.
- **Dépendances :** V4-04. Non bloquant pour V4-05 ni V4-07.
- **Réutilisation :** noms et hiérarchie déjà stockés ; pas de réemploi supposé du résolveur d’icônes.
- **Décisions préalables :** go / no-go après l’étude.
- **Livrable :** étude, puis assistance seulement si elle reste généraliste et honnête.
- **Acceptation :** aucune durée inventée présentée comme un fait ; avertissement qu’une suggestion n’est pas une garantie.
- **Vérification :** cas représentatifs documentés ; pas de preuve de sécurité alimentaire.

## V4-07 — Sauvegarde et réception

- **Objectif :** les nouvelles informations métier survivent au redémarrage et à la restauration, et les parcours essentiels sont reçus.
- **Périmètre :** export/restauration des actions, associations et rappels ; replanification technique ; corrections issues de l’usage dans le périmètre livré.
- **Dépendances :** V4-03 à V4-05. V4-06 si l’assistance a été livrée.
- **Réutilisation :** moteur de sauvegarde V3, socle `docs/testing.md`.
- **Livrable :** parcours reçus, références documentaires des contrats livrés actualisées.
- **Acceptation :** liste de validation de la Partie II observée sur le périmètre réellement livré.
- **Vérification :** tests de persistance et backup lorsque les contrats sont stables ; réception Motorola. Portée relative.
- **État :** consolidation technique livrée — `docs/rapport-v4/v4-07-sauvegarde-consolidation.md` (`2.0.0+6126`). Réception utilisateur en attente.

### Chemin critique

```text
V4-00-C1 → V4-01 → V4-02 → V4-03 → V4-04 → V4-05 → V4-07
                              └──────────────→ V4-06 (facultatif, non bloquant)
```

Les rappels sur Biens, Stock et À acheter peuvent chevaucher la fin de V4-03 une fois V4-02 établi. V4-06 ne retarde pas la réception du cœur.

## Validation visée

Socle V3 conservé. Nouveaux tests seulement après contrats approuvés. Parcours à pouvoir observer plus tard :

création rapide d’une action ; chemin automatique ; plusieurs actions sur un même élément ; action sur un emplacement ; action depuis un objectif ; action sans rappel ; activation, désactivation, réactivation ; suspension Stock à zéro et reprise après réapprovisionnement ; refus de retrait d’un élément qui a des actions ; notification Android ; navigation vers l’élément ; conservation après redémarrage et restauration.

## Qualité

Chaque mandat de réalisation inclut la cohérence des responsabilités, le code lisible, l’usage idiomatique des technologies, le retrait de ce qui devient inutile et la mise à jour des références qu’il affecte. Pas de campagne générale d’assainissement.
