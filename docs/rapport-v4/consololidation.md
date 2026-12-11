Inventory — Consolidation et enrichissement du produit

Date : décembre 2026
État de référence : Inventory V4 — "2.0.0+6131"
Nature : document d'orientation pour le développement
Statut : orientations validées, modalités d'implémentation à déterminer
Ordonnancement : aucune priorité ni séquence d'exécution imposée

---

1. Contexte

Inventory a progressivement évolué d'un inventaire physique local vers une application de mémoire matérielle personnelle, organisée autour de quatre espaces complémentaires :

- Biens : mémoire des possessions.
- Stock : mémoire de la consommation.
- À acheter : mémoire des besoins.
- Actions : mémoire des intentions.

Les versions successives ont permis de construire, d'étendre et de stabiliser les capacités fondamentales du produit.

Durant cette évolution, certains détails, imperfections et possibilités d'enrichissement ont volontairement été laissés de côté afin de ne pas ralentir le développement des fonctionnalités structurantes.

La présente démarche vise à revenir sur ces éléments et à consacrer une période de développement au raffinement du produit existant.

L'objectif n'est plus principalement d'étendre le périmètre fonctionnel, mais d'améliorer la qualité, la richesse, la cohérence et la maturité des capacités déjà présentes.

2. Principes de consolidation

La consolidation comprend trois natures d'intervention :

Nature| Finalité
Corrective| Résoudre les anomalies et comportements insatisfaisants.
Qualitative| Raffiner l'expérience utilisateur et la qualité perçue.
Enrichissante| Approfondir les capacités existantes sans dénaturer le produit.

La consolidation ne signifie pas un gel fonctionnel. Un enrichissement demeure pertinent lorsqu'il améliore une capacité existante ou répond à une limite révélée par l'utilisation réelle.

Les acquis fonctionnels, ergonomiques et techniques doivent être préservés cumulativement.

Inventory conserve son identité : application Android locale, autonome, sans compte ni cloud obligatoire, acceptant un inventaire partiel et n'imposant pas de méthode de planification à l'utilisateur.

3. Découvrabilité des interactions

Réflexion

Inventory possède une grammaire tactile riche, construite progressivement autour de son arborescence : clics, appuis de différentes durées, triple clic, balayages directionnels et zones interactives.

Cette richesse permet une manipulation directe et rapide, mais son accessibilité à un utilisateur n'ayant pas participé au développement doit être examinée.

Orientation validée

Améliorer la découvrabilité des interactions existantes tout en préservant leur efficacité et la densité de l'interface.

Résultats recherchés

- Interactions compréhensibles et prévisibles.
- Cohérence des gestes entre les espaces lorsque leur signification est équivalente.
- Identification naturelle des possibilités d'interaction.
- Réduction des déclenchements involontaires et des ambiguïtés.
- Préservation de la rapidité d'utilisation pour les utilisateurs expérimentés.

Aucun mécanisme d'assistance, tutoriel ou changement de geste particulier n'est imposé à ce stade.

4. Cohérence et finition de l'expérience utilisateur

Réflexion

Les versions successives ont introduit des fonctionnalités et des comportements dans des contextes de développement différents.

Des imperfections mineures peuvent subsister sans compromettre directement le fonctionnement de l'application. Leur accumulation influence néanmoins la qualité perçue du produit.

Orientation validée

Examiner et raffiner les détails ergonomiques, visuels et comportementaux de l'application.

Périmètre d'observation

- Marges, espacements et alignements.
- Densité et lisibilité des arborescences.
- Cohérence des icônes et des éléments interactifs.
- Vocabulaire et libellés.
- Animations et transitions.
- Gestion du clavier et du focus.
- Conservation des positions de défilement.
- Comportement des formulaires et confirmations.
- États vides, erreurs et annulations.
- Cohérence des comportements entre les quatre espaces.

Ces éléments constituent des dimensions à examiner et non une liste d'anomalies déjà démontrées.

Les interventions doivent être proportionnées aux problèmes réellement observés.

5. Fluidité des parcours d'utilisation

Réflexion

Une fonctionnalité peut être correcte lorsqu'elle est utilisée isolément, mais devenir contraignante lorsqu'elle s'inscrit dans une succession d'opérations quotidiennes.

La qualité d'Inventory dépend notamment de sa capacité à accompagner l'utilisateur sans interrompre inutilement son activité.

Orientation validée

Évaluer et améliorer les parcours complets à partir de situations d'utilisation authentiques.

Résultats recherchés

- Création et modification rapides des éléments.
- Navigation naturelle entre les informations.
- Réduction des manipulations répétitives inutiles.
- Continuité du contexte pendant les opérations.
- Accès efficace aux informations pertinentes.
- Réduction de l'effort nécessaire pour maintenir son inventaire.

L'amélioration de la fluidité ne doit pas conduire à supprimer arbitrairement des informations ou des protections métier existantes.

6. Enrichissement de la bibliothèque d'icônes

Réflexion

La bibliothèque locale d'icônes introduite dans Inventory constitue une première fondation, mais sa couverture actuelle n'est pas considérée comme suffisante pour un produit abouti.

Les icônes participent directement à l'identification des éléments, à la lecture des arborescences et à la représentation de l'environnement matériel de l'utilisateur.

Elles ne constituent pas uniquement un élément décoratif.

Orientation validée

Enrichir substantiellement la bibliothèque graphique existante afin de représenter une diversité beaucoup plus importante d'objets, d'emplacements, de contenants et de consommables.

Résultats recherchés

- Couverture étendue des objets de la vie quotidienne.
- Représentation pertinente de concepts génériques et spécifiques.
- Cohérence graphique de l'ensemble du catalogue.
- Bonne lisibilité aux dimensions réellement utilisées dans Inventory.
- Intégration naturelle dans les mécanismes existants.

La création manuelle d'icônes originales est une possibilité acceptée lorsque les ressources disponibles ne permettent pas d'obtenir une représentation satisfaisante.

Aucun nombre cible d'icônes n'est fixé. La pertinence et la couverture priment sur le volume du catalogue.

7. Raffinement du traitement sémantique des titres

Réflexion

L'enrichissement de la bibliothèque d'icônes doit être accompagné d'un raffinement du système existant de sélection automatique.

Une bibliothèque importante perd une partie de son intérêt si l'utilisateur doit rechercher et sélectionner manuellement chaque représentation.

Inventory doit exploiter les informations contenues dans les titres pour établir une correspondance pertinente avec son catalogue graphique.

Orientation validée

Améliorer conjointement le traitement des titres, la couverture lexicale et la résolution automatique des icônes.

Dimensions à examiner

- Reconnaissance des concepts principaux.
- Synonymes et variantes linguistiques.
- Expressions composées.
- Accents, pluriels et variations orthographiques.
- Fautes de saisie.
- Marques et références commerciales.
- Informations secondaires présentes dans les titres.
- Ambiguïtés sémantiques.
- Correspondances génériques et spécifiques.
- Absence de correspondance fiable.

Exemples de résultats recherchés

Titre saisi| Concept graphique attendu
Guitare acoustique Yamaha| Guitare
Café instantané noisette| Café
Perceuse sans fil DeWalt| Perceuse
Sac de randonnée 45 L| Sac de randonnée
Câble de recharge USB-C| Câble
Livre de gestion| Livre
Ordinateur| Ordinateur

Ces exemples illustrent les résultats attendus et ne constituent pas une spécification algorithmique.

Contraintes

- Fonctionnement entièrement local.
- Préservation du titre et de l'intention de l'utilisateur.
- Réutilisation et approfondissement des mécanismes existants.
- Absence de sélection spécifique injustifiée lorsque le titre est ambigu.

Le choix des technologies et des méthodes de résolution devra être fondé sur l'examen du système actuel et sur des résultats mesurables.

L'objectif est de réduire autant que possible le recours à la sélection manuelle.

8. Enrichissement informationnel des Actions

Réflexion

Les premières utilisations réelles montrent qu'une Action peut contenir davantage d'informations qu'une simple intention exprimée par un titre.

Une même Action peut réunir :

- Une intention principale.
- Un contexte.
- Des références utiles.
- Des conditions.
- Des contraintes.
- Des démarches complémentaires.

Ces informations doivent pouvoir être conservées et retrouvées sans transformer Inventory en gestionnaire de projets ou en agenda.

Orientation validée

Approfondir la capacité des Actions à représenter et restituer les intentions réelles de l'utilisateur.

Exemple de référence

Bien associé : Ordinateur

Action : Modifier les disponibilités au travail

Informations complémentaires :

- AEC débute le 11 janvier.
- Travailler 4 à 5 jours par semaine.
- Pas de temps supplémentaire.
- En parler à José.

Toutes ces informations appartiennent à la même Action. Elles ne doivent pas être interprétées comme des actions indépendantes.

Autres exemples

Bien associé| Action et informations complémentaires
Guitare| Apprendre So Easy to Fall in Love avec Ultimate Guitar.
Livre de gestion| Sortir et feuilleter le livre pour l'AEC à venir.
Ordinateur| Reprendre Essential / Printful — hoodie pour la tante.

État existant

Inventory V4 possède déjà un champ de notes facultatif pour les Actions.

Il convient donc d'examiner si les limites rencontrées concernent la capacité de stockage de l'information, sa saisie, sa consultation, sa présentation ou son accessibilité au moment opportun.

Résultats recherchés

- Conservation suffisante du contexte d'une intention.
- Saisie naturelle des informations complémentaires.
- Consultation efficace du contenu d'une Action.
- Restitution pertinente de l'information lorsque l'utilisateur revient sur son intention ou reçoit un rappel.
- Préservation de la simplicité des Actions.

Aucun nouveau champ, système de sous-tâches, calendrier ou changement de la relation entre une Action et un bien n'est validé à ce stade.

9. Qualification et consolidation des rappels

Réflexion

Lors d'une première période d'utilisation réelle, aucune notification Inventory n'a été observée sur le Motorola après environ trois jours.

Cette observation mérite une investigation, mais les échéances exactes des rappels configurés n'ont pas été établies.

L'absence de notification ne constitue donc pas encore la preuve d'une défaillance du système.

Orientation validée

Qualifier le fonctionnement réel des rappels sur Android physique et corriger les anomalies effectivement démontrées.

Dimensions à vérifier

- Configuration et persistance des rappels.
- Calcul des échéances.
- Planification effective par Android.
- Permissions de notification.
- Restrictions système et gestion énergétique.
- Fonctionnement lorsque l'application est fermée.
- Continuité après redémarrage du téléphone.
- Réception et ouverture des notifications.
- Cohérence entre les rappels configurés et les notifications délivrées.

Résultat recherché

Un rappel configuré doit produire le comportement attendu dans les conditions de fonctionnement prises en charge par Inventory.

La validation doit comprendre des observations sur appareil physique, et non uniquement des preuves issues du code ou de l'émulateur.

Aucune cause technique n'est présumée avant investigation.

10. Constitution d'un corpus de seeds réalistes

Réflexion

Les données de test générées arbitrairement par un agent permettent de vérifier certains mécanismes techniques, mais ne représentent pas nécessairement la complexité des besoins quotidiens.

Les données issues de l'utilisation réelle permettent de révéler des limites ergonomiques, informationnelles et sémantiques qui peuvent rester invisibles dans des scénarios artificiels.

Orientation validée

Constituer progressivement un corpus de référence à partir des situations authentiques fournies par le propriétaire du produit.

Ce corpus doit servir de support aux validations fonctionnelles, ergonomiques et sémantiques.

Corpus initial — formulations originales

Les formulations suivantes sont volontairement conservées, y compris leurs imperfections et leurs mélanges linguistiques.

Guitar action aprendre so easy ultimate guitar

Cumbia colombiana buscar la canoa algo, entre rejas

Livre gestiion sorir et feî’ete pour qec a venir

Stock choco liquide

Sucre

Cafe insta noisette attendre promotion

Ordinateur réouvrir essestial printful hoodie pour la tante

Telephone ou ordinateur

Rendez vous medecin 300$ recus pour le assurance

Faire une liste des besoins

Ordinateur

Modifier les disponibilités au travail aec debute 11 janvier

4-5jour semaine pas de ts

En parler a jose

Interprétation confirmée

Le dernier ensemble constitue une seule Action associée à l'ordinateur :

- Modifier les disponibilités au travail.
- AEC débute le 11 janvier.
- 4 à 5 jours par semaine.
- Pas de temps supplémentaire.
- En parler à José.

Les autres regroupements ambigus devront être précisés lorsque leur interprétation sera nécessaire.

Exploitation du corpus

Les seeds pourront notamment servir à éprouver :

- La création rapide.
- Le traitement des titres.
- La résolution automatique des icônes.
- La représentation des biens et consommables.
- Les besoins d'achat.
- La richesse informationnelle des Actions.
- Les rappels.
- La recherche.
- La navigation.
- La sauvegarde et la restauration.

Les formulations originales doivent rester disponibles afin de ne pas fausser les évaluations du traitement linguistique.

Les données personnelles du corpus sont destinées à la validation interne. Elles ne doivent pas être intégrées aux données par défaut d'une version distribuée au public.

Le corpus reste évolutif et sera enrichi à mesure des observations quotidiennes.

11. Dette technique résiduelle

Réflexion

L'évolution successive d'Inventory peut avoir laissé subsister des mécanismes historiques, des duplications ou des imperfections techniques.

Cependant, la présence de fichiers volumineux ou de mécanismes anciens ne démontre pas à elle seule l'existence d'une dette technique problématique.

Orientation validée

Identifier et traiter la dette technique lorsqu'elle affecte réellement la qualité, la fiabilité, la maintenabilité ou l'évolution du produit.

Principes

- Examiner les mécanismes existants avant toute intervention.
- Distinguer les choix architecturaux légitimes des imperfections techniques.
- Éviter les refactorisations sans bénéfice démontrable.
- Préserver les comportements et contrats validés.
- Ne pas reconstruire inutilement les composants existants.
- Maintenir la cohérence entre le code, les données et la documentation.

La consolidation technique doit servir le produit, et non devenir un objectif indépendant.

12. Registre des orientations validées

Les orientations suivantes sont retenues sans ordre de priorité ni dépendance d'exécution imposée.

Chantier| Finalité| État
Découvrabilité| Accessibilité des interactions existantes| Orientation validée
Cohérence et finition| Qualité ergonomique et visuelle| Orientation validée
Fluidité| Amélioration des parcours quotidiens| Orientation validée
Bibliothèque d'icônes| Enrichissement graphique| Orientation validée
Traitement des titres| Pertinence de la résolution automatique| Orientation validée
Actions| Enrichissement informationnel| Orientation validée
Rappels| Fiabilité opérationnelle sur Android| Qualification à réaliser
Seeds réalistes| Validation représentative des usages| Corpus initial constitué
Dette technique| Consolidation ciblée du socle| Orientation validée

13. Cadre d'exploitation pour le développement

Ce document constitue un référentiel d'orientations, et non un mandat global d'implémentation.

Chaque intervention fera l'objet d'une décision spécifique fondée sur une observation, un besoin ou un résultat attendu.

L'agent de développement devra examiner l'état réel du dépôt, les décisions précédemment validées, les instructions permanentes et les mécanismes existants avant de déterminer une solution.

Les orientations validées ne constituent pas une autorisation d'introduire automatiquement toutes les améliorations envisageables dans leur périmètre.

Les solutions techniques, modifications fonctionnelles et résultats observables seront définis et validés progressivement.

Aucune nouvelle version, échéance ou séquence de développement n'est imposée par ce document.

---

Conclusion

Inventory dispose désormais d'un périmètre fonctionnel suffisamment établi pour consacrer une période significative à sa maturation.

La consolidation vise autant la correction des imperfections que l'enrichissement des capacités existantes.

Elle doit permettre d'obtenir un produit plus naturel, plus riche, plus cohérent et plus fiable, sans perdre la simplicité ni l'identité qui ont guidé sa construction.

Approfondir Inventory plutôt que l'élargir.
