# Inventory — Principes ergonomiques

Statut : référentiel permanent. Préserver les décisions validées et les contrats métier de chaque version.

## 1. Réduire le coût de l'externalisation

La création rapide doit permettre une saisie minimale, avec enrichissement ultérieur. Les propriétés facultatives restent facultatives. L'arborescence est le centre opérationnel ; éviter les détours, duplications et décorations sans fonction. La densité ne doit pas compromettre la lisibilité ni la fiabilité tactile.

## 2. Manipulation directe et cohérence

Préserver les gestes validés : ouverture des branches, informations secondaires, triple clic contextuel, balayages, déplacement par appui prolongé. Réutiliser les composants communs entre espaces ; respecter leurs différences métier. Les actions destructrices restent explicites et protégées. Ne pas introduire de nouveau geste sans décision.

## 2 bis. L’arborescence comme socle commun

L’arborescence est une infrastructure fonctionnelle et ergonomique **commune**. Elle n’appartient à aucun espace métier. Biens, Stock, À acheter et Actions en sont des spécialisations.

**Commun (à centraliser / réutiliser) :** représentation hiérarchique, connexions, indentation et espacements, gestes et reconnaissance, expansion / repli, sessions d’interaction, création rapide inline, sous-lignes, balayages contextuels, consultation / modification, maintien de position, clavier, confirmations et annulations.

**Propre à chaque espace :** données représentées, règles de visibilité, informations pertinentes, contenu des contrôles de création et de modification, opérations métier autorisées, conséquences métier.

**Exemple :** le triple clic est une mécanique commune. Dans Biens / Stock / À acheter, le contenu est un champ de saisie (création sibling). Dans Actions (V4-ACT-02), le triple clic porte sur une **action** existante pour créer rapidement une action sœur associée au même bien — sans roulette ni second moteur gestuel. Cette différence de contenu ne justifie pas une seconde session ni une seconde politique géométrique.

**Création rapide vs création complète (mécanique commune) :** le triple clic ouvre la création rapide ; le `+` de ligne (espaces matériels) ou le `+` flottant (Actions, V4-ACT-02) ouvre la fiche de création complète. La spécialisation porte sur le contenu, le point d’ancrage et les opérations métier autorisées, pas sur l’idée de déclencheur rapide vs complet. Distinguer : mécanique commune · spécialisation du contenu · autorisation métier · exécution.

**Réutilisation réelle :** ne pas confondre cohérence visuelle et mutualisation architecturale. Deux écrans semblables à implémentations d’interaction indépendantes ne satisfont pas l’exigence. Examiner les composants communs avant de spécialiser ; adapter ou extraire les responsabilités communes sans reconstruire arbitrairement le stable. Une source de données distincte peut justifier un contrôleur métier distinct, pas automatiquement un moteur arborescent distinct. Pas d’unification forcée en monolithe : mutualiser les responsabilités communes. Toute divergence doit répondre à un besoin métier réel et être justifiée explicitement.

## 3. Stabilité géométrique

L'interaction en cours constitue l'ancre visuelle. Le centrage initial d'un arbre court ne doit pas devenir un recentrage permanent. Si le clavier ne masque pas le champ actif, conserver sa position ; sinon déplacer seulement ce qui est nécessaire. L'insertion, la validation, la fermeture du clavier, les notifications et les informations secondaires ne doivent pas provoquer d'oscillations ou de déplacements injustifiés. Respecter le défilement volontaire.

## 4. Fiabilité avant enrichissement

Les gestes partagent des états et des contraintes de layout. Lorsqu'un défaut revient, identifier les responsabilités concurrentes avant d'ajouter une compensation. Préférer une correction de cause démontrée à une succession de correctifs locaux. Ne pas refondre un composant stable sans justification.

## 5. Réception et consolidation continue

Toute consolidation arborescente ou interactive doit vérifier les parcours dans **tous les espaces qui partagent le socle** (Biens, Stock, À acheter, Actions) et les transitions entre états. Utiliser le téléphone réel pour la réception finale ; les vidéos peuvent démontrer les déplacements transitoires. Préserver les données et distinguer implémenté, testé techniquement et observé. Respecter la politique de tests du projet.

La confiance repose sur la fiabilité des parcours essentiels et l'utilisation réelle, non sur l'absence théorique de tout défaut. Distinguer blocages, améliorations utiles et options facultatives ; ne pas prolonger les audits sans bénéfice concret. Une stabilisation de phase (ex. V3) n'exclut pas les consolidations ultérieures du socle commun.

## 6. Gouvernance

Vérifier l'existant avant de créer. Préserver l'interface et les décisions validées. Un mandat limité, un rapport, puis arrêt. Ce document ne déclenche aucune modification applicative et ne remplace pas les règles Cursor existantes.
