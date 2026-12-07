# V4-05-C3 — Arbitrages fonctionnels et ergonomiques

**Date :** 5 décembre 2026  
**Statut :** arbitrages utilisateur consolidés  
**Référence :** rapport d'analyse `docs/rapport-v4/v4-05-c3-grammaire-informationnelle-ergonomie.md`

---

## 1. Orientation générale

Améliorer la capacité informationnelle et interactive des arborescences en exploitant prioritairement les fonctionnalités existantes.

Préserver la sobriété, la densité, la continuité ergonomique et les responsabilités propres aux quatre espaces d'Inventory.

La cohérence ergonomique repose sur des mécanismes communs, sans imposer une uniformité artificielle des contenus ou des fonctionnalités.

Lorsqu'aucune information pertinente ne justifie une représentation ou une interaction supplémentaire, préserver la simplicité existante.

---

## 2. Décisions approuvées

### 2.1. Identité visuelle des Actions

Les Actions doivent bénéficier d'une identité visuelle distinctive, cohérente avec les conventions existantes de différenciation des éléments arborescents.

Cette distinction concerne les intentions elles-mêmes et non les branches matérielles projetées dans Actions.

### 2.2. Rappel comme information interactive

Lorsqu'un rappel est configuré, sa présence et sa fréquence doivent être représentées dans la ligne arborescente.

La fréquence est exprimée en jours, accompagnée d'une icône de cloche.

Exemple : 7 accompagné d'une cloche représente un rappel configuré tous les sept jours.

Cette information constitue également un accès direct à la modification du rappel.

La représentation doit respecter les états métier existants et ne pas confondre fréquence, pertinence et prochaine échéance.

Cette capacité concerne exclusivement les éléments admissibles dans Stock, À acheter et Actions.

### 2.3. Valorisation sentimentale interactive

La valorisation sentimentale doit pouvoir être modifiée directement depuis sa représentation dans l'arborescence.

Préserver les règles métier existantes et rechercher une interaction cohérente avec les mécanismes de modification directe déjà disponibles.

### 2.4. Origine des Actions

L'utilisateur doit pouvoir distinguer une action créée manuellement d'une action issue d'un objectif.

Exploiter les informations existantes sans introduire de nouvelle classification métier.

La représentation doit rester sobre et suffisamment explicite.

### 2.5. Précisions associées aux Actions

Permettre à l'utilisateur d'ajouter des précisions facultatives dans la fiche d'une action.

L'intitulé exprime l'intention, tandis que les précisions permettent de conserver son contexte, notamment :

- Une piste de solution.
- Une information utile à sa réalisation.
- Une condition préalable.
- Une raison d'attendre.
- Un élément de réflexion ou de préparation.

Ces précisions prennent la forme d'un texte libre, sans imposer de structure particulière.

Lorsqu'elles existent, elles doivent pouvoir être consultées dans la sous-ligne d'information de l'action.

Cette capacité ne doit pas introduire de statuts, de priorités, d'étapes, de dépendances ou de mécanismes de gestion de tâches.

Elle prolonge la fonction de mémoire externe d'Inventory.

---

## 3. Maintien des comportements existants

### 3.1. Consultation des branches Actions

Ne pas introduire de consultation supplémentaire dans les branches projetées lorsqu'aucune information pertinente ne la justifie actuellement.

Cette décision n'exclut pas une évolution ultérieure si de nouveaux besoins apparaissent.

### 3.2. Gestion temporelle des rappels

Conserver une gestion des rappels cohérente avec l'utilisation d'Inventory, sans introduire de mécanismes supplémentaires de planification.

L'affichage explicite de la prochaine échéance n'est pas retenu à ce stade.

---

## 4. Possibilités reportées

- Modification directe du prix cible dans À acheter.
- Quantité de référence Stock en consultation.
- Informations relatives aux acquisitions partielles.
- Indicateur permanent d'objectif dans la ligne Biens.
- Affichage explicite de la prochaine échéance d'un rappel.

Ces possibilités ne constituent ni des exigences actuelles ni des anomalies à corriger.

---

## 5. Liberté d'implémentation

Les décisions approuvées définissent les résultats fonctionnels et ergonomiques attendus.

Elles ne prescrivent pas les composants, les couleurs exactes, les dimensions, les états d'interaction ou les solutions techniques.

Ces choix doivent découler de l'examen du dépôt réel, des conventions établies et des instructions permanentes d'ingénierie.

Préserver les acquis cumulés et privilégier la réutilisation effective des mécanismes existants.

---

## 6. Périmètre fonctionnel

Les évolutions approuvées comprennent quatre améliorations de représentation et d'interaction, ainsi qu'une nouvelle capacité de conservation des précisions associées aux Actions.

Cette nouvelle capacité doit respecter les garanties existantes de persistance, d'intégrité et de sauvegarde.

Les propositions reportées ne doivent pas être intégrées automatiquement au développement des décisions approuvées.

Le présent document constitue la référence décisionnelle du prochain mandat d'implémentation.
