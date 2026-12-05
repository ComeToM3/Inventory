# Inventory — Principes ergonomiques

Statut : référentiel permanent. Préserver les décisions validées et les contrats métier de chaque version.

## 1. Réduire le coût de l'externalisation

La création rapide doit permettre une saisie minimale, avec enrichissement ultérieur. Les propriétés facultatives restent facultatives. L'arborescence est le centre opérationnel ; éviter les détours, duplications et décorations sans fonction. La densité ne doit pas compromettre la lisibilité ni la fiabilité tactile.

## 2. Manipulation directe et cohérence

Préserver les gestes validés : ouverture des branches, informations secondaires, triple clic contextuel, balayages, déplacement par appui prolongé. Réutiliser les composants communs entre espaces ; respecter leurs différences métier. Les actions destructrices restent explicites et protégées. Ne pas introduire de nouveau geste sans décision.

## 3. Stabilité géométrique

L'interaction en cours constitue l'ancre visuelle. Le centrage initial d'un arbre court ne doit pas devenir un recentrage permanent. Si le clavier ne masque pas le champ actif, conserver sa position ; sinon déplacer seulement ce qui est nécessaire. L'insertion, la validation, la fermeture du clavier, les notifications et les informations secondaires ne doivent pas provoquer d'oscillations ou de déplacements injustifiés. Respecter le défilement volontaire.

## 4. Fiabilité avant enrichissement

Les gestes partagent des états et des contraintes de layout. Lorsqu'un défaut revient, identifier les responsabilités concurrentes avant d'ajouter une compensation. Préférer une correction de cause démontrée à une succession de correctifs locaux. Ne pas refondre un composant stable sans justification.

## 5. Réception et stabilisation

La stabilisation V3 précède l'implémentation V4 et du guidage. Geler les nouveautés Android pendant cette phase. Reproduire les défauts observés, consolider les mécanismes concernés, vérifier les parcours complets dans les trois espaces et les transitions entre états. Utiliser le téléphone réel pour la réception finale ; les vidéos peuvent démontrer les déplacements transitoires. Préserver les données et distinguer implémenté, testé techniquement et observé. Respecter la politique de tests du projet.

La sortie de stabilisation repose sur la fiabilité des parcours essentiels et l'utilisation réelle, non sur l'absence théorique de tout défaut. Distinguer blocages, améliorations utiles et options facultatives ; ne pas prolonger les audits sans bénéfice concret.

## 6. Gouvernance

Vérifier l'existant avant de créer. Préserver l'interface et les décisions validées. Un mandat limité, un rapport, puis arrêt. Ce document ne déclenche aucune modification applicative et ne remplace pas les règles Cursor existantes.
