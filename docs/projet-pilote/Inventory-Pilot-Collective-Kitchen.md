# Inventory --- Projet pilote en cuisine collective

**Date :** 3 décembre 2026\
**Statut :** réflexion prospective --- expérimentation non autorisée et non commencée\
**Contexte :** cuisine d'un centre d'hébergement pour jeunes du CIUSSS\
**Nature :** cas d'utilisation et stratégie d'intervention, indépendants du développement logiciel.

## 1. Positionnement

Inventory est généraliste par conception, adaptable par utilisation et spécialisé uniquement par le contenu que l'utilisateur choisit d'y organiser.

Sa raison d'être est de constituer une mémoire externe active de la vie matérielle : connaître ses ressources, se souvenir de ses intentions et anticiper ses besoins. Le projet pilote n'est ni sa raison d'être, ni une cible commerciale, ni une exigence de développement. Il représente un terrain éventuel d'évaluation de ses capacités génériques.

La stabilisation V3, sa finalisation et les évolutions ultérieures demeurent prioritaires. Aucune fonctionnalité sectorielle n'est autorisée par ce document.

## 2. Problème observé

Les surplus alimentaires sont récupérés et congelés pour limiter le gaspillage. Cependant, ils peuvent s'accumuler, être oubliés ou être redécouverts trop tard pour permettre une décongélation appropriée. Des volumes de 3 à 10 litres rendent particulièrement difficile une réutilisation improvisée le jour même.

Le menu suit généralement un cycle de six semaines, susceptible de changer selon la saison ou l'ordre des repas. Certaines préparations reviennent plusieurs fois dans un cycle. Les quantités sont généralement connues en kilogrammes ou en litres.

Le problème est donc moins la conservation physique que la conservation, l'actualisation et la restitution de l'information au moment opportun. Ces observations sont qualitatives; aucun taux de gaspillage ou gain financier n'a encore été mesuré.

## 3. Hypothèse d'intervention

Une tablette commune, protégée, nettoyable et éventuellement fixée au mur, pourrait servir de mémoire collective des surplus congelés. Son emplacement devrait faciliter l'enregistrement au moment où l'information est produite, ainsi que la consultation par le responsable des décongélations.

Inventory pourrait fonctionner localement, sans comptes individuels, serveur ou gestion informatique des permissions. Seul l'espace Stock serait nécessaire au scénario principal, avec les notifications envisagées pour les versions futures. Il n'est pas nécessaire d'inventorier toute la cuisine.

L'application n'a pas besoin de connaître le menu, ses recettes ou son cycle. Des rappels personnalisés pourraient anticiper une occasion de réutilisation, indépendamment de la date limite de conservation. Un changement de menu implique simplement de réviser les rappels concernés.

## 4. Fonctionnement envisagé

### Entrées

Le cuisinier qui récupère un surplus l'identifie, le quantifie, respecte les procédures de conservation et actualise Inventory. Tous les cuisiniers concernés peuvent enregistrer une entrée.

### Sorties

Le responsable des décongélations consulte les rappels, vérifie les disponibilités physiques, prépare les décongélations selon les procédures de l'établissement et actualise les quantités sorties. En cas d'absence, son remplaçant assume cette responsabilité.

Dans le périmètre du congélateur, une sortie correspond normalement à une mise en décongélation; les pertes, rejets et corrections doivent également être pris en compte. Une sortie ne prouve pas à elle seule que le produit a été consommé.

### Continuité des produits

Une fiche produit reste disponible lorsque sa quantité atteint zéro. Lors d'une nouvelle production, elle peut être réutilisée plutôt que recréée. L'inventaire se construit progressivement à partir des préparations réellement récupérées.

Exemple fictif : sauce bolognaise, 10 L disponibles, sortie de 6 L, solde de 4 L, sortie du solde, fiche conservée à zéro, nouvelle entrée de 8 L.

Un changement de menu ne nécessite pas de supprimer les anciennes fiches. Une désignation peut être corrigée, mais un produit encore présent ne doit pas être renommé de manière à masquer son identité réelle.

## 5. Stratégie d'apprentissage et d'adoption

Le principal enjeu est l'utilisation régulière et collective. Une application techniquement fiable ne garantit pas la fiabilité de son contenu.

L'intervention s'inspire d'une démarche d'intervention humaine : observer les pratiques, comprendre les obstacles, communiquer des attentes claires, intégrer le comportement souhaité aux routines et ajuster le dispositif à partir de l'expérience.

-   **Communication :** expliquer le problème des surplus oubliés et le bénéfice concret pour le travail des cuisiniers.
-   **Apprentissage :** démontrer une entrée, une consultation, une sortie et une correction à partir d'un exemple réel ou simulé.
-   **Consignes :** préciser qui intervient, quand, comment et dans quel but.
-   **Participation :** recueillir les observations des cuisiniers et les associer à la mise en place de la routine.
-   **Environnement :** rendre la tablette accessible, utilisable et entretenue selon les exigences du milieu.
-   **Rétroaction :** communiquer les résultats collectifs et les difficultés rencontrées, sans surveillance individuelle.
-   **Continuité :** transmettre les consignes aux remplaçants et nouveaux employés.

La routine doit prolonger les pratiques existantes, non imposer un processus administratif parallèle. Le guidage applicatif explique comment utiliser Inventory; le guidage organisationnel explique quand, pourquoi et par qui il doit être utilisé.

Les modèles COM-B (Michie et al., 2011), d'acceptation technologique (Davis, 1989), de formation des habitudes (Lally et al., 2010) et de cognition distribuée (Hutchins, 1995) constituent des pistes théoriques pour approfondir cette stratégie. Ils ne démontrent pas l'efficacité du dispositif proposé.

## 6. Consignes communes envisagées

**Lors d'une congélation :** identifier et quantifier le surplus, respecter les procédures de conservation, enregistrer ou actualiser le produit.

**Pour le responsable des décongélations :** consulter les rappels quotidiennement, vérifier le stock physique, effectuer les sorties nécessaires et actualiser les quantités.

**En cas d'écart :** vérifier la disponibilité réelle et corriger l'information avant de planifier la production. Inventory est une aide à la décision, non un substitut au jugement professionnel.

Ces consignes sont une proposition à discuter avec l'équipe et la gestionnaire, non une procédure institutionnelle approuvée.

## 7. Risques et réponses envisagées

  ---------------------------------------------------------------------------------------------------------
  Situation                           Réponse envisagée
  ----------------------------------- ---------------------------------------------------------------------
  Entrée oubliée                      Vérification physique et correction.

  Sortie non enregistrée              Actualisation par le responsable; clarification de la routine.

  Responsable absent                  Transmission de la responsabilité au remplaçant.

  Menu modifié                        Révision des rappels.

  Plusieurs lots identiques           Préserver les dates et quantités distinctes; respecter la rotation.

  Sortie partielle ou rejet           Actualiser le solde réel.

  Rappel non traité                   Maintenir l'information utile; définir une routine de consultation.

  Tablette indisponible               Procédure temporaire et sauvegarde approuvées.

  Nouvel employé                      Intégration des consignes à son apprentissage.
  ---------------------------------------------------------------------------------------------------------

Le risque central est la perte de confiance : une information incorrecte peut réduire la consultation, ce qui peut à son tour diminuer l'actualisation. Les vérifications physiques et la clarté des responsabilités permettent de limiter ce risque sans complexifier le logiciel.

## 8. Capacités génériques à évaluer après maturation du produit

-   Quantités réelles en kg ou L et actualisation simple des entrées et sorties.
-   Conservation des fiches à disponibilité nulle.
-   Dates de préparation et de congélation pertinentes.
-   Rappels personnalisés d'utilisation indépendants des rappels de conservation.
-   Distinction des lots lorsque leurs dates diffèrent, éventuellement par des entrées distinctes.
-   Visibilité et traitement fiable des notifications sur une tablette commune.
-   Ergonomie de saisie, sauvegarde et récupération.

Cette liste est une grille d'évaluation, pas un cahier des charges. Le modèle Stock actuel repose notamment sur des niveaux relatifs; la disponibilité effective des quantités absolues et des rappels devra être vérifiée dans le produit final. La V4 est documentée mais non implémentée. Ne développer aucune capacité exclusivement pour ce pilote. Évaluer d'abord si l'existant suffit, puis seulement la pertinence d'une amélioration générique.

## 9. Démarche éventuelle de mise en place

1.  Terminer la stabilisation V3 et poursuivre la maturation d'Inventory selon sa propre feuille de route, sans échéance imposée par le pilote.
2.  Utiliser le produit personnellement et simuler le scénario de cuisine avec des données fictives hors du travail.
3.  Lorsque le produit est suffisamment fiable, présenter le problème et une démonstration fonctionnelle à la gestionnaire de secteur, avec laquelle un échange de proximité est envisageable.
4.  Si elle manifeste un intérêt, déterminer les autorisations, les exigences institutionnelles, les responsabilités, le matériel et les modalités de l'expérimentation.
5.  Établir une situation de référence, former les participants et réaliser un pilote limité à une cuisine. Deux cycles de menu (douze semaines) constituent une durée indicative, à convenir avec l'établissement.
6.  Évaluer les résultats et décider collectivement de poursuivre, adapter ou arrêter le dispositif.

Aucune expérimentation professionnelle, même individuelle, ni installation sur un appareil institutionnel ne doit être entreprise sans autorisation appropriée. L'accord de la gestionnaire ne présume pas des autres approbations requises.

## 10. Évaluation envisagée

  ---------------------------------------------------------------------------------------------------------------------
  Indicateur                          Méthode ou intérêt
  ----------------------------------- ---------------------------------------------------------------------------------
  Surplus congelés                    Quantités entrantes par période et unité.

  Surplus effectivement réutilisés    Quantités incorporées aux repas, distinctes des simples sorties du congélateur.

  Gaspillage                          Quantités rejetées et raisons, selon les pratiques autorisées.

  Durée de stockage                   Temps entre entrée et sortie, par lot si possible.

  Décongélations improvisées          Fréquence des situations insuffisamment anticipées.

  Exactitude du stock                 Comparaison ponctuelle entre information et disponibilité physique.

  Adoption                            Régularité des actualisations et consultations, appréciée collectivement.

  Charge de travail                   Temps de saisie, difficultés et perception des cuisiniers.

  Valeur économique                   Production ou achats réellement évités, moins coûts du dispositif.
  ---------------------------------------------------------------------------------------------------------------------

Comparer des périodes aussi comparables que possible, en tenant compte des stocks initiaux et finaux, des variations de menus et de fréquentation. Ne pas additionner directement kg et litres. Un taux de réutilisation doit reposer sur un périmètre et un dénominateur cohérents, idéalement des lots suivis jusqu'à leur devenir.

Aucune économie n'est actuellement démontrée. Une expérimentation locale peut fournir des observations empiriques utiles, mais ne constitue pas automatiquement une étude scientifique contrôlée ni une preuve causale.

## 11. Limites et précautions institutionnelles

Inventory ne remplace ni les procédures de salubrité, ni l'étiquetage, ni la traçabilité obligatoire. Les dates estimées et rappels ne constituent pas une garantie de sécurité alimentaire. Les méthodes et délais de décongélation, notamment pour les gros volumes, relèvent des protocoles de l'établissement.

Le matériel, son nettoyage, son installation, son alimentation, la sécurité informatique et les sauvegardes doivent être approuvés. Le pilote ne nécessite aucune donnée nominative concernant les jeunes hébergés ou les employés. Clarifier également les conditions d'utilisation d'un logiciel développé personnellement dans le milieu professionnel.

## 12. Portée générale et règle de gouvernance

Le même modèle peut soutenir un appartement, un atelier, une microferme, un véhicule aménagé ou une cuisine collective. Les contextes changent; les responsabilités fondamentales de Biens, Stock, À acheter et Actions demeurent les mêmes.

Face à un besoin observé : vérifier d'abord si Inventory y répond déjà; envisager ensuite une amélioration générique si elle présente une utilité réelle; écarter par défaut les fonctionnalités exclusivement sectorielles, notamment la gestion institutionnelle des menus.

La valeur d'une mémoire externe dépend aussi de la facilité avec laquelle son actualisation s'intègre aux habitudes humaines. Dans un contexte collectif, elle peut soutenir la continuité de l'information entre les quarts de travail.

**Le projet pilote est un moyen éventuel d'évaluer Inventory, non une raison de le développer.**

## 13. Décision actuelle

Conserver cette réflexion pour reprise ultérieure. Aucun déploiement, engagement institutionnel, développement spécialisé ou changement du blueprint V4 n'est décidé. La prochaine priorité reste V3-STAB-01 --- consolidation structurelle du système d'interaction, suivie de la réception physique et de l'utilisation réelle.
