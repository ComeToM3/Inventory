# Inventory V4 — Blueprint

**Statut :** Référence fonctionnelle et plan de réalisation **V4-00-C1** — en attente de réception utilisateur.  
**Autorité :** ce document remplace les orientations incompatibles du plan V4-00. Le rapport `docs/rapport-v4/v4-00-plan-directeur-realisation.md` reste un historique ; il n’est plus la référence courante.  
**Correctif :** `docs/rapport-v4/v4-00-c1-recentrage-fonctionnel-plan-directeur.md`  
**Contrats / modèle :** `docs/v4-contrats-actions-rappels.md` (V4-02 — arbitrages objectifs approuvés ; non implémentée)  
**Prérequis :** `docs/Inventory-v3.md` (V3-FINAL-02).  
**Référence applicative de départ :** `2.0.0+4098` · Motorola **6098** · schéma SQLite **18** · sauvegarde format **2** / données **4**.  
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

Une **cloche** dans la barre supérieure, depuis les quatre espaces, donne accès aux rappels qui demandent l’attention. Ce n’est pas un cinquième espace.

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

L’arborescence reste le centre d’organisation et d’interaction. Actions prolonge la grammaire V3 lorsque le sens métier le permet :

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

Exemple :

```text
Biens : Appartement / Chambre / Armoire / Guitare
Actions : Appartement / Chambre / Armoire / Guitare / Apprendre une chanson
                                                     / Changer les cordes
Actions : Appartement / Chambre / Faire le ménage
```

La terminologie et le modèle technique se fixent au mandat de conception. Cette représentation n’impose pas à elle seule une nouvelle catégorie de données.

### 5.2 Chemin matériel

À la création d’une action, Inventory reproduit le chemin de l’élément de référence dans Actions.

Les branches déjà présentes sont réutilisées. Les branches manquantes sont représentées automatiquement. L’utilisateur ne reconstruit pas la hiérarchie à la main.

Actions n’est pas une copie intégrale de Biens : seulement les éléments utiles aux intentions, liés à l’**identité permanente** des originaux. Pas de copies indépendantes.

Renommage et déplacement : les associations doivent rester cohérentes. Le contrat précis se formalise avec le modèle.

Branches devenues inutiles après retrait de la dernière action : **décision ouverte**. Pas de nettoyage automatique non justifié.

### 5.3 Création

**Depuis Actions.** Création rapide dans l’arbre (triple clic, roulettes lorsque pertinent). Si le contexte matériel est déjà connu, ne pas le redemander. Sinon, sélectionner un emplacement, un bien ou un bien contenant de Biens.

**Depuis Biens.** Créer une action déjà liée à l’élément courant ; représenter le chemin dans Actions.

**Contexte manquant.** Création rapide de l’élément dans Biens, puis association à son identité réelle. Pas d’action orpheline.

Les parcours détaillés lorsque le contexte manque restent à préciser (décision ouverte de conception ergonomique, dans le cadre de ces règles).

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

Un rappel peut viser directement un élément de Biens, un produit Stock ou un besoin À acheter, sans créer d’action.

Le rappel est **transversal** : Biens, Stock, À acheter, Actions.

Une responsabilité commune gère récurrence, activation, désactivation, report et notification. Pas quatre mécanismes indépendants. Le découpage technique se fixe dans les mandats de réalisation, sans tout concentrer par défaut dans `InventoryEngine`.

## 7. Rappels

Association rapide depuis l’arborescence, notamment par balayage contextuel lorsque c’est pertinent. Pas de formulaire lourd ni de navigation disproportionnée. La fréquence est modifiable. L’activation est facultative : ni la création d’un élément ni celle d’une action n’imposent un rappel. Pas de calendrier ni d’échéance.

Fréquence par défaut, unités et détails ergonomiques : **ouverts**.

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

Ce n’est pas une gestion d’échéances. Report ponctuel et recalcul interne : à formaliser dans les contrats (principe déjà fixé, modalités ouvertes).

## 8. Stock

Le Stock V3 est conservé : identité du produit, niveaux, acquisition, historique existant.

V4 y ajoute le rappel transversal. **Un seul rappel par produit** dans ce périmètre.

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

La cloche est accessible depuis les quatre espaces. Sélection d’un rappel : navigation contextuelle vers l’arbre — espace approprié, branches dépliées, élément localisé, sous-ligne consultable — plutôt que l’ouverture systématique de la fiche.

Limiter la cloche aux rappels actuellement pertinents, sans historique ni calendrier des rappels futurs : **proposition à confirmer**. Pas de classement complexe.

Idéalement, une notification locale Android informe l’utilisateur sans ouvrir l’application, sur le modèle d’un message entrant. La notification système et la cloche s’appuient sur les mêmes informations métier. La mémoire des intentions ne dépend pas de la livraison effective d’une notification Android.

Contraintes : permissions, arrière-plan, limites de l’OS. Pas de serveur, de compte ni de service distant. Pas de promesse d’heure exacte. Faisabilité : mandat ultérieur.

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

- contenu exact de la cloche ;
- branches Actions devenues inutiles ;
- modalités précises de création rapide si le contexte matériel manque ;
- fréquence par défaut et configuration ergonomique des durées ;
- multiplicité des rappels hors Stock (le Stock reste à un rappel par produit) ;
- modalités détaillées du report ponctuel ;
- faisabilité et stratégie de suggestion contextuelle ;
- contraintes techniques des notifications Android (hors stratégie déjà tranchée en V4-01 / V4-02).

Fermées (ne pas rouvrir) : pas de dates métier V4, pas de lots, pas de Stock spécialisé, pas d’action orpheline, pas d’états Accompli/Abandonné obligatoires, réactivation manuelle des rappels d’action, suspension/reprise Stock selon le niveau, protection contre le retrait tant que des actions existent, retrait de l’action d’origine lorsque l’objectif change ou revient à Aucun, conservation de l’objectif sans recréation auto après retrait manuel d’une action d’origine objectif.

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
- **État :** conception produite ; arbitrages objectifs §5.4 / contrats §3.4 approuvés (GOV-GIT-01). Pas d’implémentation.

## V4-03 — Espace Actions utilisable

- **Objectif :** enregistrer et retrouver des intentions dans l’arbre.
- **Périmètre :** quatrième espace ; chemin automatique ; plusieurs actions par élément ; action sur emplacement ; création depuis Actions et depuis Biens ; création du contexte manquant ; objectifs Vendre/Donner/Réparer sans rappel ; retrait d’action ; interdiction de retirer l’élément tant que des actions existent. Rappels OS non requis pour clore ce mandat.
- **Dépendances :** V4-02.
- **Réutilisation :** arbre Option C, création rapide, triple clic, roulettes, fiches, objectifs V3.
- **Décisions préalables :** modalités fines de création si contexte absent, et sort des branches vides, peuvent avancer avec une option par défaut documentée ou rester bornées.
- **Livrable :** espace Actions utilisable sur appareil.
- **Acceptation :** parcours de la section validation correspondants ; pas d’action orpheline ; pas de copie indépendante du bien.
- **Vérification :** règles métier + réception Motorola des parcours de création.

## V4-04 — Rappels transversaux

- **Objectif :** mémoire périodique commune aux quatre espaces.
- **Périmètre :** création rapide d’un rappel ; fréquence modifiable ; activation facultative ; report ponctuel ; remplacement de la notification précédente ; désactivation et réactivation manuelle côté action ; suspension et reprise Stock au passage par zéro ; planification locale selon V4-01. Pas de calendrier.
- **Dépendances :** V4-02 ; V4-01 ; V4-03 pour les rappels d’actions (les rappels Biens, Stock et À acheter peuvent démarrer dès V4-02 si le modèle le permet).
- **Réutilisation :** balayages, sous-ligne, niveaux Stock, acquisition existante.
- **Décisions préalables :** fréquence par défaut et unités si l’UI les expose ; modalités de report.
- **Livrable :** rappels utilisables, y compris notification Android dans la limite démontrée.
- **Acceptation :** premier rappel après un intervalle complet ; reprise Stock sur nouvel intervalle ; désactivation volontaire non annulée par un réapprovisionnement ; mémoire intacte si la notification OS ne part pas.
- **Vérification :** tests de règles de récurrence et de niveau ; observation Android réelle pour la livraison.

## V4-05 — Cloche et navigation

- **Objectif :** retrouver le rappel et son contexte sans fiche systématique.
- **Périmètre :** cloche dans les quatre espaces ; ouverture de l’espace, dépliage, localisation, sous-ligne.
- **Dépendances :** V4-04.
- **Réutilisation :** navigation et consultation V3.
- **Décisions préalables :** contenu exact de la cloche (proposition : rappels actuellement pertinents seulement).
- **Livrable :** accès transversal.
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
