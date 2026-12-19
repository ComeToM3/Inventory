# Inventory — Pérennité technologique et durabilité informationnelle

## 1. Finalité

Inventory doit être conçu pour accompagner durablement l'utilisateur dans la gestion de sa vie matérielle.

Son efficacité ne doit pas uniquement être évaluée lors de son installation ou de ses premières utilisations, mais également après plusieurs années d'accumulation de connaissances, de photographies, de documents et de justificatifs.

L'enrichissement fonctionnel d'Inventory ne doit pas compromettre sa simplicité, sa fluidité, son autonomie, son accessibilité ni sa maintenabilité.

La pérennité du produit repose sur quatre dimensions complémentaires :

- La sobriété des ressources.
- La durabilité informationnelle.
- L'indépendance technologique.
- La maintenabilité et la sécurité.

## 2. Principes directeurs

### 2.1. Sobriété plutôt que puissance

Privilégier les technologies les moins exigeantes en ressources qui répondent adéquatement aux besoins fonctionnels.

Une technologie plus puissante, plus récente ou plus précise ne constitue pas nécessairement une meilleure solution si son bénéfice réel ne justifie pas son coût en stockage, en mémoire, en calcul ou en énergie.

### 2.2. Durabilité informationnelle plutôt qu'accumulation numérique

Inventory doit permettre l'accumulation durable des connaissances relatives à la vie matérielle, sans entraîner une croissance disproportionnée des ressources nécessaires à leur conservation et à leur exploitation.

La valeur de l'information doit être distinguée du volume numérique nécessaire à sa représentation.

### 2.3. Maintenabilité plutôt que nouveauté

Privilégier des technologies dont le fonctionnement, les dépendances, les conditions d'exploitation et les possibilités de maintenance peuvent être maîtrisés.

L'adoption systématique des versions les plus récentes ne constitue pas un objectif en soi.

### 2.4. Indépendance plutôt que dépendance technologique

Inventory doit conserver la maîtrise de son fonctionnement, de ses données et de son évolution, indépendamment des technologies externes utilisées.

Le remplacement d'un composant technologique ne devrait pas nécessiter une reconstruction du produit ni compromettre les connaissances déjà accumulées.

### 2.5. Autonomie locale plutôt que dépendance à une infrastructure distante

Privilégier les solutions locales pour le traitement, la conservation, l'exploitation, la sauvegarde et la récupération des informations.

Le recours éventuel à une infrastructure distante doit répondre à un besoin démontré et non compenser prématurément une absence d'optimisation locale.

## 3. Empreinte initiale de l'application

L'ajout de capacités de reconnaissance visuelle et documentaire introduit de nouvelles ressources logicielles :

- Moteurs d'inférence.
- Modèles préentraînés.
- Moteurs OCR.
- Modèles linguistiques.
- Bibliothèques de traitement documentaire.
- Dépendances natives.

Leur sélection doit tenir compte de leur empreinte réelle sur les appareils mobiles.

Les dimensions suivantes doivent être évaluées séparément :

- Taille du téléchargement.
- Taille après installation.
- Espace supplémentaire nécessaire à l'exécution.
- Consommation de mémoire vive.
- Temps de démarrage.
- Temps de traitement.
- Consommation énergétique.
- Échauffement de l'appareil.

L'enrichissement d'Inventory ne doit pas pénaliser disproportionnellement les utilisateurs qui n'exploitent pas les nouvelles capacités.

## 4. Optimisation des traitements

Les ressources technologiques doivent être mobilisées selon les besoins réels de l'utilisateur.

Les pistes à privilégier comprennent :

- Sélection de modèles légers lorsque leur qualité est suffisante.
- Chargement des moteurs à la demande.
- Libération appropriée des ressources inutilisées.
- Adaptation de la résolution des images au traitement nécessaire.
- Extraction directe du texte lorsqu'un document le permet.
- Traitement progressif des documents volumineux.
- Maîtrise des traitements simultanés.
- Réutilisation des résultats déjà obtenus.
- Nettoyage des ressources temporaires.
- Optimisation de la distribution Android.

La pertinence de ces mécanismes doit être démontrée expérimentalement avant leur adoption.

Pour la recherche V5, le §12 bis du Blueprint V5 (`docs/Inventory-V5-Blueprint.md`) précise la délégation adaptative des ressources de calcul, la sobriété computationnelle et la proportionnalité des traitements. Il distingue les mesures démontrées des hypothèses.

## 5. Croissance cumulative des données

La taille initiale d'Inventory ne représente qu'une partie de son empreinte à long terme.

L'utilisation régulière peut entraîner une accumulation importante de :

- Photographies des biens.
- Factures et reçus.
- Documents justificatifs.
- Informations structurées.
- Données historiques.
- Sauvegardes.

Cette croissance peut atteindre plusieurs gigaoctets, voire davantage dans certains contextes d'utilisation intensive.

Inventory doit anticiper cette réalité plutôt que considérer le stockage comme une ressource implicitement illimitée.

## 6. Conservation proportionnée des informations

Distinguer les différentes catégories de ressources numériques :

| Ressource | Orientation |
|---|---|
| Information structurée | Conservation durable |
| Document justificatif original | Préservation de son intégrité |
| Photo d'identification | Optimisation selon son utilité réelle |
| Miniature | Représentation légère et reproductible lorsque possible |
| Fichier intermédiaire | Conservation uniquement si nécessaire |
| Cache | Reconstructible et maîtrisé |
| Sauvegarde | Conservation et gestion explicites |

L'extraction réussie d'informations depuis un document ne justifie pas automatiquement la suppression de celui-ci.

Aucune optimisation ne doit entraîner une perte silencieuse d'informations ou compromettre la valeur d'un justificatif.

## 7. Prévention de la duplication

Une même ressource documentaire peut concerner plusieurs biens ou plusieurs informations.

Inventory doit privilégier une conservation unique de la ressource physique lorsque cela est possible, accompagnée des associations nécessaires.

Une facture concernant plusieurs biens ne doit pas nécessiter autant de copies physiques que de biens associés.

La déduplication doit également être étudiée pour les documents identiques importés à plusieurs reprises.

Toute suppression doit respecter les associations encore existantes et l'intégrité des informations conservées.

## 8. Maîtrise du stockage local

Inventory doit rester exploitable lorsque son volume de données augmente significativement.

Les mécanismes à étudier comprennent :

- Compression adaptée à la nature des ressources.
- Déduplication documentaire.
- Maîtrise des caches et fichiers temporaires.
- Mesure de l'espace réellement occupé.
- Détection des situations de stockage insuffisant.
- Sauvegarde et restauration de volumes importants.
- Gestion explicite des ressources devenues inutiles.

Le manque d'espace disponible ne doit jamais provoquer de corruption, de perte silencieuse ou de confirmation erronée d'une opération.

La maîtrise du stockage doit être intégrée à l'architecture du produit, et non uniquement traitée comme une fonctionnalité de nettoyage ultérieure.

## 9. Conservation et archivage à long terme

Le caractère local d'Inventory ne signifie pas nécessairement que l'ensemble des ressources doit demeurer indéfiniment sur le stockage interne d'un téléphone.

Plusieurs possibilités locales pourront être étudiées :

- Stockage interne de l'appareil.
- Carte mémoire sur les appareils compatibles.
- Archivage sur ordinateur.
- Archivage sur support externe.
- Séparation éventuelle entre les informations immédiatement disponibles et certaines ressources archivées.

Ces possibilités devront respecter :

- L'intégrité des documents.
- La cohérence des associations.
- La disponibilité des informations.
- La portabilité de l'inventaire.
- La sauvegarde et la récupération.
- La compréhension du fonctionnement par l'utilisateur.

Aucune stratégie d'archivage particulière n'est arrêtée à ce stade.

## 10. Positionnement relatif au cloud

Une infrastructure cloud pourrait ultérieurement apporter une valeur complémentaire, notamment pour la sauvegarde distante, la disponibilité des ressources, la synchronisation ou l'extension des capacités de stockage.

Cependant, avant la commercialisation d'Inventory, les solutions locales doivent être privilégiées, étudiées et optimisées.

Le cloud ne constitue pas actuellement un préalable au fonctionnement du produit.

Son éventuelle introduction devra répondre à des besoins démontrés, en tenant compte :

- Des coûts d'exploitation.
- De la confidentialité.
- De la sécurité.
- De la disponibilité des services.
- De la dépendance envers des fournisseurs externes.
- De la portabilité des données.
- De la liberté de choix de l'utilisateur.
- De la viabilité commerciale à long terme.

L'orientation locale n'exclut donc pas définitivement le cloud, mais établit une priorité dans l'ordre de conception et de développement.

## 11. Qualification commerciale des technologies

Toute technologie externe intégrée à Inventory doit faire l'objet d'une qualification préalable de ses droits d'exploitation.

Les critères recherchés sont :

- Autorisation explicite d'exploitation commerciale.
- Droit d'intégration dans une application propriétaire.
- Droit de redistribution.
- Absence de redevance obligatoire.
- Absence d'autorisation individuelle nécessaire.
- Absence de plafond de revenus ou d'utilisateurs.
- Absence d'obligation d'ouverture du code propriétaire.
- Identification des obligations légales et contractuelles.
- Qualification des dépendances, modèles et ressources associés.

Les versions effectivement utilisées doivent être identifiées et documentées.

Toute évolution significative d'une dépendance doit préserver les droits d'exploitation établis.

## 12. Sécurité et maintenance des dépendances

Une technologie commercialement admissible doit également pouvoir être maintenue dans le temps.

La découverte d'une vulnérabilité ne doit pas nécessairement imposer l'adoption immédiate de la dernière version disponible.

Les stratégies envisageables comprennent, selon leur faisabilité :

1. Mise à jour officielle compatible.
2. Report ciblé d'un correctif vers une version antérieure.
3. Correction interne du composant.
4. Maintenance d'une version dérivée.
5. Remplacement de la technologie concernée.

La possibilité juridique de modifier un logiciel ne garantit pas sa maintenabilité technique.

Les capacités de compilation, de correction, de validation et de redistribution des composants devront donc être évaluées.

Le maintien d'une version ancienne ne doit pas être privilégié au détriment de la sécurité effective du produit.

## 13. Remplaçabilité technologique

Les composants externes doivent fournir des capacités techniques sans devenir indissociables des règles métier d'Inventory.

Le remplacement d'un moteur de reconnaissance visuelle, d'un moteur OCR ou d'une bibliothèque documentaire devrait préserver :

- Les données existantes.
- Les informations déjà validées.
- Les associations documentaires.
- L'arborescence.
- Les mécanismes de sauvegarde.
- Les parcours utilisateur.
- Les autres fonctionnalités du produit.

Cette indépendance doit être obtenue par une conception proportionnée, sans introduire prématurément une architecture complexe.

## 14. Continuité de fonctionnement

L'indisponibilité, la défaillance ou la neutralisation temporaire d'une technologie externe ne devrait pas rendre Inventory inutilisable.

Les mécanismes fondamentaux de gestion manuelle de l'inventaire doivent conserver leur autonomie.

Une capacité d'assistance doit enrichir le produit sans devenir une condition obligatoire de son utilisation.

## 15. Expérimentation du vieillissement du produit

Les expérimentations ne doivent pas uniquement porter sur un inventaire nouvellement créé.

Elles doivent progressivement considérer des volumes représentatifs d'une utilisation prolongée et intensive.

Les évaluations devront notamment porter sur :

- La croissance réelle du stockage.
- La fluidité des arborescences.
- Les performances de recherche.
- L'exploitation analytique.
- La consultation documentaire.
- Les traitements successifs.
- La consommation de mémoire.
- Les opérations de sauvegarde et de restauration.
- Le comportement en situation de stockage insuffisant.
- La préservation de l'intégrité des données.

Les volumes expérimentaux doivent être justifiés par des scénarios plausibles d'utilisation et non par des seuils arbitraires.

## 16. Critères de pérennité

Inventory doit tendre vers un fonctionnement dans lequel :

- L'enrichissement fonctionnel ne dégrade pas disproportionnellement les performances.
- L'accumulation des connaissances ne provoque pas une accumulation numérique inutile.
- Les technologies externes restent maintenables et remplaçables.
- Les droits d'exploitation commerciale sont préservés.
- Les données restent accessibles, intègres et récupérables.
- Les solutions locales sont privilégiées avant le recours à une infrastructure distante.
- L'utilisateur conserve la maîtrise de son patrimoine informationnel.

## 17. Portée du document

Ce document constitue une orientation transversale pour l'évolution d'Inventory.

Il ne constitue pas une autorisation d'implémentation immédiate des solutions évoquées.

Les principes directeurs doivent guider les expérimentations, la conception, les arbitrages technologiques et la préparation à la commercialisation.

Les mécanismes précis devront être retenus selon leur pertinence, leur faisabilité et les résultats obtenus.

## Conclusion

Inventory doit être conçu pour durer, et non simplement pour fonctionner.

Sa réussite repose sur sa capacité à conserver et exploiter durablement les connaissances relatives à la vie matérielle, tout en maîtrisant les ressources numériques nécessaires à cette mission.

**Plus Inventory accumule de connaissances utiles, plus sa valeur doit augmenter, sans que son coût d'utilisation, de conservation et de maintenance devienne disproportionné.**