# Inventory — Référentiel fonctionnel, structurel, graphique et ergonomique permanent

**Statut :** référentiel permanent — **point d’entrée normatif** du fonctionnement attendu d’Inventory.  
**Date de constitution :** 17 décembre 2026 · mandat **V4-REF-06**  
**Consolidations :** 17 décembre 2026 · **V4-REF-06-C1** (exhaustivité, granularité) · **V4-REF-06-C2** (responsabilités, séparation norme / implémentation / qualification, compactage transversal, information structurelle, parcours complémentaires, configuration des rappels, visibilité de la cloche, objectifs in-place) · 20 décembre 2026 · **V5-CONS-03** (NAV-01, cinq destinations ; Annexe A, niveaux de qualification E1 à E5 et première installation cumulative ; aide A7) · 20 décembre 2026 · **V5-CONS-04** (CHR-05, DEM-01 : continuité chromatique du démarrage, logo d’harmonie, `RET-53`) · 20 décembre 2026 · **V5-CONS-05** (CHR-07, CHR-05, DEM-01 : identité ScoopInventoryBox, animation de chargement, `RET-54`) · 20 décembre 2026 · **V5-CONS-06** (CHR-05, CHR-07, DEM-01 : continuité visuelle du démarrage, `RET-55`) · 20 décembre 2026 · **V5-CONS-07** (CHR-05, CHR-07, DEM-01 : démarrage statique ScoopInventoryBox, `RET-56`) · 20 décembre 2026 · **V5-CONS-08** (CHR-05, CHR-07, DEM-01 : proportions et rendu natif ScoopInventoryBox, `RET-57`) · 20 décembre 2026 · **V5-CONS-09** (PAR-01 : présentation matricielle des harmonies, `RET-58`) · 20 décembre 2026 · **V5-CONS-09-C1** (PAR-01 : correction graphique des cases) · 20 décembre 2026 · **V5-CONS-10** (SAU-02, PAR-01 : gestion assistée des sauvegardes, `RET-59`) · 20 décembre 2026 · **V5-CONS-11** (ENV-02, ENV-03, ENV-06, DON-06 : structures initiales pédagogiques, `RET-60`) · 20 décembre 2026 · **V5-CONS-12** (PAR-01, ARB-09, ARB-10, ICO-05 : aperçu des rappels et ergonomie tactile de l’arborescence, `RET-61`, `RET-62`)  
**Ne remplace pas :** la responsabilité propre de la Philosophie, des Principes UX, des Fondements scientifiques, du Guidage progressif, de la Pérennité technologique, de l’Environnement distribué, des contrats spécialisés encore en vigueur, ni des rapports historiques.  
**Ne constitue pas :** preuve de conformité applicative, certification, ni autorisation de développer une orientation prospective.

## Comment utiliser ce document

1. Avant un développement : identifier les entrées `ID` concernées, leur **statut** (exigence réalisée, évolution approuvée encore à réaliser, orientation, arbitrage) et leurs **Interactions**.
2. Après une décision approuvée : actualiser seulement les `ID` du périmètre (procédure : **Modalités d’actualisation**).
3. Pour une vérification cumulative : traiter chaque `ID` comme une exigence compréhensible seule.
4. Lire chaque entrée selon la séparation **Norme** · **Implémentation** · **Qualification** ci-dessous. L’annexe A confronte le code ; elle ne modifie pas la norme.

## Responsabilités documentaires

| Catégorie | Responsabilité | Où la lire |
|---|---|---|
| Référentiel universel de jugement et d’ingénierie | Principes transversaux d’intervention logicielle | `.cursor/rules/inventory-engineering.mdc` — non modifié par C2 |
| Documents directeurs d’Inventory | Finalité, fondements, orientations durables | `docs/inventory-documents-directeurs/` hors le présent catalogue |
| Références normatives courantes | Fonctionnalités, comportements, règles et garanties attendus | **Le présent document**, point d’entrée. Un contrat spécialisé reste la source du détail auquel une entrée **renvoie**, tant que cette clause n’est pas marquée remplacée |
| Règles d’ingénierie spécifiques | Modalités techniques et opérationnelles d’intervention | `.cursor/rules/inventory-project.mdc` (V4-REF-08), procédures `docs/testing.md` et `docs/dev-adb.md` — hors de ce catalogue |
| Blueprints et mandats | Périmètre de développement et évolutions alors autorisées | `invetory-v4.md`, `Inventory-v3.md`, rapports de mandat. Un blueprint ne prime pas une entrée ultérieure qui couvre le même comportement |
| Rapports et archives | Traçabilité des décisions, réalisations, preuves et enseignements | `docs/rapport-v*/`. Aucune autorité normative autonome lorsqu’une entrée courante existe |
| Code applicatif | Implémentation effective | Sources. Jamais norme automatique |
| Qualification | Preuves et limites des vérifications | Rapports de mandat et annexe A. Distincte de l’exigence |

Une définition concurrente est signalée par l’entrée et par la section 21. Le successeur est l’entrée nommée. Le texte historique n’est pas réécrit.

## Statuts à ne pas confondre

| Statut | Sens dans ce document |
|---|---|
| Principe permanent | Orientation de conception stable (directeurs, IDN) |
| Fondement ou hypothèse | Justification scientifique ou de conception. N’est pas une exigence |
| Exigence approuvée | Comportement attendu, qu’il soit déjà présent dans le code ou non |
| Évolution approuvée restant à réaliser | Exigence retenue dont l’implémentation actuelle ne doit pas être présumée |
| Orientation prospective | Vision non mandatée (distribution, guidage, reconnaissance). Pas une fonctionnalité à implémenter sur la foi du directeur seul |
| Expérimentation | Laboratoire ou recherche. Pas une norme, sauf reprise explicite par une décision ultérieure |
| Décision ouverte | Arbitrage identifié, non tranché |
| Disposition remplacée | Règle antérieure dont le successeur est nommé. Conservée pour la traçabilité |

L’absence, l’inaccessibilité ou l’insuffisance d’une implémentation n’est pas une décision de retrait.

## Séparation norme, implémentation et qualification

Chaque entrée se lit ainsi :

| Champ | Nature |
|---|---|
| Finalité, Besoin, Justification, Comportement attendu, Conditions, Règles et paramètres, États, Exceptions, Interactions, Applicabilité, Données / persistance (effets métier), Critères de conformité, Statut décision | **Norme** |
| Noms de classes, méthodes, fichiers et variables cités dans une entrée | **Implémentation indicative**, utile à la traçabilité. Ils peuvent changer si le comportement et les garanties sont préservés |
| Versions de schéma, formats de sauvegarde, règles d’intégrité, de compatibilité, de sécurité et de récupération **lorsqu’une entrée les pose comme contrat** | **Contrainte technique approuvée**, distincte d’un détail remplaçable |
| Annexe A, mentions « testé / observé / installé / réceptionné » | **Qualification**. Une case « intégré » décrit une lecture de code à la date indiquée. Elle ne prouve ni la réception ni l’absence de régression |

Les paramètres nécessaires à reproduire un comportement validé (seuils gestuels, roulette 1..90, heure 08:00, pastille numérique, règles de chaîne) restent dans la norme. Ils ne sont pas généralisés au point de devenir invérifiables.

## Autorité et succession des décisions

| Rang | Source | Rôle |
|---|---|---|
| 1 | Décision utilisateur explicite, y compris le mandat qui actualise ce référentiel | Tranche le périmètre qu’elle énonce |
| 2 | Le présent référentiel | Point d’entrée du fonctionnement attendu déjà consolidé |
| 3 | Contrat spécialisé, pour la clause à laquelle une entrée renvoie, si cette clause n’est pas marquée remplacée | Détail spécialisé (programmation des rappels, matrice d’acquittement) |
| 4 | Documents directeurs | Finalité et orientations. Ils ne créent pas une exigence absente d’une entrée |
| 5 | Blueprint de version | Périmètre historique non repris, ou dette éditoriale identifiée |
| 6 | Rapport de mandat applicable | Reconstruction d’une décision non encore portée par une entrée |
| 7 | Code | Implémentation |
| 8 | Éléments de qualification | Preuves et limites |

Une décision ultérieure ne remplace une antérieure que dans le périmètre qu’elle couvre. Deux décisions validées qui couvrent le même comportement sans que l’une désigne l’autre comme remplacée restent une contradiction ouverte (section 21).

## Modalités d’actualisation du référentiel (pérennité)

Après chaque évolution **validée par l’utilisateur**, actualiser uniquement les entrées `ID` dont le périmètre a été explicitement modifié. Ne pas réécrire l’historique des rapports.

### Procédure

1. Identifier les `ID` concernés (matrice, Interactions, relations).
2. Mettre à jour : comportement, règles, états, exceptions, critères, références, statut.
3. Si un comportement indépendant apparaît : créer un nouvel `ID` (ne pas surcharger une entrée générique) ; noter la subdivision dans l’entrée parente.
4. Si retrait / remplacement / report : mettre à jour la section 21 (`RET`/`REP`/`OUV`).
5. Mettre à jour la matrice d’applicabilité et la cartographie des relations si l’interdépendance change.
6. Mettre à jour l’annexe A (lecture de code) **sans** changer la norme pour coller au code.
7. Consigner dans le rapport de mandat la liste des `ID` actualisés.
8. Marquer une évolution approuvée dont l’implémentation n’est pas établie comme **restant à réaliser**. Ne pas la décrire comme le comportement actuel du code.
9. Si un contrat ou un blueprint dit encore l’inverse, nommer ici le successeur et laisser la dette éditoriale visible. Ne pas réécrire le rapport historique.
10. Conserver les acquis complémentaires que la décision ne vise pas.

### Exigences documentaires pour les futurs rapports

Tout rapport de développement / correction / consolidation qui affecte un acquis doit restituer :

| Champ | Contenu attendu |
|---|---|
| Besoin et objectif | Intention du mandat |
| État fonctionnel antérieur | Référence aux `ID` avant changement |
| Décisions retenues | Formulations normatives, pas seulement techniques |
| Justifications | Pourquoi cette décision (ou « non documentée historiquement ») |
| Comportements détaillés | Conditions, déclencheurs, enchaînements, résultats |
| Règles, paramètres, exceptions | Seuils, grilles, refus |
| Acquis concernés / préservés / modifiés / retirés | Liste d’`ID` |
| Interdépendances affectées | Origine → destinataire |
| Divergences et limites | Code / qualification |
| État réel implémentation | Présent / partiel / absent / divergent |
| État réel qualification | Non qualifié / testé / observé / réceptionné |
| Entrées référentiel à actualiser | Liste explicite |
| Arbitrages restants | Questions ouvertes, options, décision nécessaire |
| Décision, réalisation, qualification | Trois états distincts |
| Dispositions remplacées | Ancienne règle, successeur, ce qui demeure |
| Justifications conservées | Pourquoi la décision existe |
| Acquis complémentaires préservés | Ce que le mandat ne devait pas effacer |

Sans ces éléments, l’actualisation du référentiel reste incomplète et devra être reconstituée ultérieurement. Ces exigences sont préparées pour une intégration ultérieure aux règles d’ingénierie. Le référentiel d’ingénierie n’est pas modifié par C2.

---

## Schéma d’identifiants

Format `<DOMAINE>-<nn>`. Préfixes : `IDN` · `DON` · `ARB` · `TAC` · `BIE` · `STO` · `ACH` · `ACT` · `REL` · `FIC` · `OBJ` · `RAP` · `REC` · `ICO` · `LIN` · `CHR` · `NAV` · `SAU` · `PAR` · `ENV` · `DEM` · `INV` · `RET`/`REP`/`OUV`.

**Traçabilité des subdivisions (C1) :** les IDs existants sont préservés ; les comportements indépendants ajoutés portent des IDs nouveaux (`ARB-16`…, `RAP-07`…, `OBJ-03`, `FIC-05`, `BIE-05`/`06`, `STO-03`, `ACH-03`/`04`, `TAC-11`, `MED-01`, `ARB-17`…`19`) avec renvoi à l’entrée parente le cas échéant.

**C2 :** aucun ID renommé. Ajout `IDN-04`. `ARB-05`, `ARB-06`, `ARB-16`, `ACH-02`, `FIC-04` changent de portée ou de définition attendue ; l’ancienne portée reste nommée dans l’entrée et en section 21 (`RET-18`, `RET-19`).

---

# 1. Identité, philosophie et principes fondamentaux

### IDN-01 — Finalité — mémoire matérielle externe

- **Finalité :** Réduire la charge mentale liée aux possessions sans imposer planning ni productivité.
- **Besoin :** Se souvenir de ce que l’on possède, où, et des intentions associées.
- **Justification :** `Inventory-Philosophy.md` — raison d’être.
- **Comportement attendu :** Représente ressources, localisation, consommation, intentions et besoins ; ne prescrit pas le mode de vie.
- **Conditions :** Toujours.
- **Règles et paramètres :** Cinq principes — pertinence, progressivité, utilité, mémoire, liberté.
- **États :** N/A
- **Exceptions :** Orientations V5 / distribution hors V4 actif.
- **Interactions :** Cadre toute fonctionnalité ; utilité > effort.
- **Applicabilité espaces :** Transversal
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de gestionnaire de projets génériques ni d’agenda métier.
- **Références :** Philosophy ; GOV-01
- **Statut décision :** Retenu

### IDN-02 — Critère d’utilité des fonctionnalités

- **Finalité :** Éviter l’accumulation de mécanismes à faible valeur.
- **Besoin :** Gouverner les évolutions.
- **Justification :** Philosophy — critère directeur.
- **Comportement attendu :** Retenir une capacité seulement si utilité > effort.
- **Conditions :** Avant mandat d’implémentation.
- **Règles et paramètres :** Autonomie locale, simplicité, manipulation directe, sobriété, intégrité.
- **États :** N/A
- **Exceptions :** —
- **Interactions :** Tout mandat produit.
- **Applicabilité espaces :** Transversal
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de fonctionnalité spéculative hors mandat.
- **Références :** Philosophy ; `inventory-engineering.mdc`
- **Statut décision :** Retenu

### IDN-03 — Socle arborescent commun (principe)

- **Finalité :** Une grammaire d’interaction et de représentation partagée.
- **Besoin :** Continuité entre les quatre espaces.
- **Justification :** UX Principles §2 bis ; règles d’ingénierie Inventory (`.cursor/rules/inventory-project.mdc` §3).
- **Comportement attendu :** Mutualiser gestes, session, géométrie, création rapide, sous-lignes, balayages ; spécialiser données, visibilité, opérations métier.
- **Conditions :** Toute évolution arborescente.
- **Règles et paramètres :** Différence de contenu ≠ second moteur ; pas de monolithe forcé.
- **États :** N/A
- **Exceptions :** Particularités métier documentées (révélation des feuilles Actions, opérations interdites sur les branches Actions, besoins À acheter en lignes normales). Le compactage de chemins n’est plus une exception d’espace (**ARB-05**, **RET-19**). L’icon-only À acheter est remplacé (**ARB-06**, **RET-18**).
- **Interactions :** ARB-*, TAC-*, espaces.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** N/A
- **Critères de conformité observables :** Responsabilités communes dans `lib/app/tree/`.
- **Références :** UX §2 bis ; V4-UX-04
- **Statut décision :** Retenu — exceptions d’espace du path et de l’icon-only **actualisées en C2**

### IDN-04 — Parcours complémentaires

- **Finalité :** Atteindre un même résultat utile par un raccourci et par un parcours complet.
- **Besoin :** Accélérer l’usage courant tout en gardant chaque capacité découvrable depuis la fiche ou l’interface appropriée.
- **Justification :** V4-REF-06-C2 ; Principes UX §2 ter. Prolonge la distinction déjà posée entre triple clic et fiche (`+` / FAB), sans la limiter à la création.
- **Comportement attendu :**
  1. **Parcours rapide :** geste, commande contextuelle, manipulation directe ou édition inline.
  2. **Parcours complet :** création, consultation, modification ou configuration depuis la fiche ou l’interface dédiée.
  3. Le raccourci n’est pas un préalable. Si une capacité concerne une entité, le parcours complet de cette entité permet de l’exercer.
  4. Les deux parcours lisent et écrivent les mêmes données, appliquent les mêmes règles et laissent des états cohérents.
  5. Ils réutilisent le mécanisme commun. Une seconde règle métier par geste est hors norme.
- **Conditions :** Capacité déjà attendue pour l’entité. Ce principe ne crée pas de commande supplémentaire lorsqu’un parcours complet existe déjà et suffit.
- **Règles et paramètres :** Ne pas multiplier systématiquement les commandes ni dupliquer les traitements.
- **États :** —
- **Exceptions :** Une capacité dont la seule surface approuvée est un geste le reste jusqu’à décision contraire. Les surfaces de désactivation, de réactivation et de report des rappels restent ouvertes (**Q5**) : ce principe ne les crée pas.
- **Interactions :**
  - Création : triple clic ou sœur (**TAC-11**, **ACT-04**) et fiche (**FIC-01**, **ACT-02**, **BIE-04**).
  - Rappel : balayage puis roulette (**RAP-06**, **TAC-07**) et fiche Action à la création comme à la modification (**FIC-04**).
  - Fréquence : roulette inline et roulette de fiche, mêmes bornes 1..90 (**FIC-05**).
  - Valorisation et niveau : édition inline (**TAC-08**) et fiche.
  - Objectif : balayage Biens et fiche Bien (**BIE-03**).
  - Précisions : fiche (**OBJ-03**) ; restitution dans l’arbre et la cloche, sans seconde saisie.
- **Applicabilité espaces :** Transversal, selon les capacités de chaque espace
- **Données / persistance :** Celles de la capacité concernée. Un raccourci n’écrit pas un autre modèle.
- **Critères de conformité observables :**
  - **Complet :** le résultat du raccourci et celui de la fiche sont les mêmes données ; la fiche permet la capacité sans geste préalable lorsque **FIC-04** ou l’entrée de la capacité l’exige.
  - **Incorrect :** règle métier différente selon le geste ; obligation de balayer l’arbre avant de pouvoir configurer dans la fiche une capacité que la fiche doit porter.
  - **Hors principe :** ajouter une commande dont aucun besoin approuvé n’est identifié.
- **Références :** UX §2 ter ; V4-REF-06-C2
- **Statut décision :** Exigence approuvée (C2)
- **Implémentation :** les parcours rapides cités sont présents dans le code examiné en C1. Le parcours complet du rappel dans la fiche, y compris à la création, est réalisé en code par **V4-REF-15** (**FIC-04**) : balayage et fiche écrivent le même enregistrement par la même opération du moteur. Qualification sur appareil en attente.
- **Qualification :** non requalifiée dans C2 (mandat documentaire).

---

# 2. Modèle de données, entités, hiérarchies et relations

### DON-01 — Nœuds d’inventaire (`nodes`)

- **Finalité :** Identité permanente des éléments matériels et structurels.
- **Besoin :** Emplacements, biens, contenants, stock, besoins.
- **Justification :** Référence V3 ; contrats V4 réutilisent.
- **Comportement attendu :** `id` stable, `parentId`, `space`, `type`, `name`, statut, timestamps ; propriétés selon type.
- **Conditions :** Écriture via `InventoryEngine` uniquement.
- **Règles et paramètres :** Espaces SQL `goods|stock|to_buy`. Types `location|item|item_container` (+ spécialisations).
- **États :** active / withdrawn (selon contrats).
- **Exceptions :** Racines permanentes ; « À classer ».
- **Interactions :** Actions → nœuds Biens ; rappels → actions.
- **Applicabilité espaces :** Biens/Stock/À acheter (Actions = projection)
- **Données / persistance :** Drift schéma **25** ; backup données **10**.
- **Critères de conformité observables :** CRUD préserve `id` ; pas d’écriture hors Engine.
- **Références :** `Inventory-v3.md` ; `testing.md` ; `inventory_models.dart`
- **Statut décision :** Retenu

### DON-02 — Racines permanentes

- **Finalité :** Ancrage stable par espace matériel.
- **Besoin :** Inventaire racine non destructible.
- **Justification :** V2 UX-ARB-01 ; V3 06-B / AUD-02 ; `PermanentRoots`.
- **Comportement attendu :** UUID fixes par espace ; **non** supprimable / déplaçable / draggable / balayable ; **pas** de création rapide sur la racine ; renommage **par la fiche seulement** (ne pas interdire le renommage manuel « pour protéger ») ; appui moyen → sous-ligne + crayon autorisé ; `createNode` exige un parent (plus de racine libre).
- **Conditions :** Bootstrap / `ensurePermanentRoot`.
- **Règles et paramètres :** Trois racines goods/stock/to_buy.
- **États :** Toujours présentes si DB valide.
- **Exceptions :** —
- **Interactions :** Parents ultimes ; BIE-08 (pas de bien simple sous racine Biens).
- **Applicabilité espaces :** Biens, Stock, À acheter
- **Données / persistance :** IDs stables DB + backup.
- **Critères de conformité observables :** Impossible de retirer/déplacer/balayer une racine ; rename fiche OK.
- **Références :** `permanent_roots.dart` ; V3 AUD-02
- **Statut décision :** Retenu

### DON-03 — Actions

- **Finalité :** Intentions distinctes des nœuds, liées à un bien.
- **Besoin :** Mémoire d’intention sans agenda.
- **Justification :** Contrats V4 §3.
- **Comportement attendu :** `id`, `target_node_id` (Biens actif admissible), `title`, `origin`, `notes`, timestamps. Pas d’état Accompli/Abandonné ni échéance.
- **Conditions :** Cible `location|item|item_container` goods active.
- **Règles et paramètres :** Plusieurs actions / bien ; action sans rappel possible ; retrait action ≠ retrait bien.
- **États :** Existante / absente.
- **Exceptions :** Objectifs → actions `objective_*` sans rappel.
- **Interactions :** RAP-* ; projection ACT-* ; garde-fou retrait.
- **Applicabilité espaces :** Affichage Actions ; création aussi depuis Biens.
- **Données / persistance :** Table actions ; RESTRICT cible ; CASCADE rappels.
- **Critères de conformité observables :** Pas d’action orpheline admissible.
- **Références :** `v4-contrats` §3 ; ACT-02…07
- **Statut décision :** Retenu

### DON-04 — Rappels

- **Finalité :** Mémoire périodique sur action.
- **Besoin :** Réactiver l’attention sans date métier.
- **Justification :** V4-05-C6 ; RAP-04-C1.
- **Comportement attendu :** Un rappel / action. Champs `interval_days`, `enabled`, `anchor_at`, `snooze_until`, `acknowledged_occurrence_at`, heure locale.
- **Conditions :** Configurable uniquement sur action.
- **Règles et paramètres :** Lignes `node_id` legacy non planifiables / non configurables / pas de conversion auto.
- **États :** enabled/disabled ; report ; attention acquittée ou non.
- **Exceptions :** Suspension dérivée Stock legacy (§4.7) hors nouveau configurable.
- **Interactions :** Cloche, notifs, trailing Actions.
- **Applicabilité espaces :** Config Actions ; cloche 4 espaces.
- **Données / persistance :** Schéma 25 ; backup 10.
- **Critères de conformité observables :** Pas de création auto à la création d’élément.
- **Références :** contrats §4 ; V4-05-C6
- **Statut décision :** Retenu (recentré Actions)

### DON-05 — Emplacement système « À classer »

- **Finalité :** Destination technique des biens sans emplacement.
- **Besoin :** Parent admissible obligatoire.
- **Justification :** ACT-03 ; contrats §3.7.
- **Comportement attendu :** Enfant direct Inventaire, en tête, visible si non vide ; id `SystemLocations.unfiledGoodsId` ; protections structurantes.
- **Conditions :** Création indirecte bien (fiche Action, équivalents).
- **Règles et paramètres :** Indicateur fiche non consultée non applicable.
- **États :** Visible / masqué vide.
- **Exceptions :** —
- **Interactions :** Unicité ; projection.
- **Applicabilité espaces :** Biens (+ projection)
- **Données / persistance :** Id système stable.
- **Critères de conformité observables :** Engine refuse rename/delete/move/convert.
- **Références :** contrats §3.7 ; `system_locations.dart`
- **Statut décision :** Retenu

### DON-06 — Indicateur fiche non consultée

- **Finalité :** Signaler créations sans ouverture de fiche complète.
- **Besoin :** Repérer ce qui n’a pas été consulté/enrichi.
- **Justification :** ACT-02 §3.8 ; ACT-07.
- **Comportement attendu :** Point vert fixe à gauche avant traits ; pose/levée selon matrice poseurs ; disparition définitive à l’ouverture fiche complète.
- **Conditions :** Créations sans fiche (triple clic, objectif→action, acquisition nouveau, sœur, bien indirect, élément de base constitué dans Stock, Biens ou À acheter — emplacement, bien contenant ou élément simple — et correspondant établi par propagation — ENV-02, ENV-03, V4-REF-19, V4-REF-19-C1, V4-REF-20, V5-CONS-11). Indépendant de la confirmation des structures (ENV-06) : consulter ne confirme pas, confirmer ne vaut pas consultation.
- **Règles et paramètres :** Non levé par sous-ligne seule, cloche, rename rapide, expansion.
- **États :** `awaitingSheetConsultation` true/false.
- **Exceptions :** « À classer » ; racines ; fiches Créer validées.
- **Interactions :** `TreeUnconsultedIndicator`.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** Colonne + backup.
- **Critères de conformité observables :** Slot largeur constant ; pas de décalage indentation.
- **Références :** contrats §3.8 ; ACT-07
- **Statut décision :** Retenu

---

# 3. Grammaire arborescente commune

### ARB-01 — Racines et niveaux hiérarchiques

- **Finalité :** Représenter la profondeur.
- **Besoin :** Hiérarchie lisible.
- **Justification :** V3/V4 arbre.
- **Comportement attendu :** Indentation bornée ; profondeur visuelle clampée (`maxVisualIndent`).
- **Conditions :** Arbre.
- **Règles et paramètres :** `indentPerLevel` = `branchFromIconLeft` + `minElbowRun` + `branchToIconGap` (3+11+2).
- **États :** Profondeur 0…n.
- **Exceptions :** —
- **Interactions :** Guides, zones chromatiques.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Niveaux distincts jusqu’à profondeur visuelle 5.
- **Références :** `tree_hierarchy.dart` ; V4-10
- **Statut décision :** Retenu

### ARB-02 — Indentation et alignement

- **Finalité :** Aligner enfants sous parents.
- **Besoin :** Scan vertical.
- **Justification :** V3 Option C / V4-05-C7.
- **Comportement attendu :** Axe de guide à gauche de l’icône ; coude horizontal minimal 11 dp.
- **Conditions :** Rendu ligne.
- **Règles et paramètres :** Voir ARB-01.
- **États :** —
- **Exceptions :** —
- **Interactions :** Traits de liaison.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Axes distincts par niveau.
- **Références :** `tree_hierarchy.dart`
- **Statut décision :** Retenu

### ARB-03 — Ramifications et traits de liaison

- **Finalité :** Montrer la filiation.
- **Besoin :** Comprendre l’appartenance.
- **Justification :** V4-10 / C1.
- **Comportement attendu :** Rails coupés si branche close ; `continuesBelow` selon frères suivants.
- **Conditions :** Arbre non vide.
- **Règles et paramètres :** `strokeWidth` 1.2 ; couleur `treeGuide` d’harmonie.
- **États :** Ouvert / replié.
- **Exceptions :** Pas de rail traversant sous-arbre clos.
- **Interactions :** Gutter + peintre.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de rail orphelin injustifié.
- **Références :** V4-10 ; `TreeHierarchyGuidePainter`
- **Statut décision :** Retenu

### ARB-04 — Ouverture et repli progressifs

- **Finalité :** Contrôler la densité.
- **Besoin :** Explorer sans tout ouvrir.
- **Justification :** V3/V4.
- **Comportement attendu :** Tap court toggle expand si contenu expandable.
- **Conditions :** Nœud expandable.
- **Règles et paramètres :** État `_expanded` par contrôleur ; session par espace.
- **États :** expanded / collapsed / loading / error.
- **Exceptions :** Actions — révélation des feuilles distincte du expand matériel.
- **Interactions :** Ancrage Y.
- **Applicabilité espaces :** Commun + adaptation Actions
- **Données / persistance :** Session UI
- **Critères de conformité observables :** Branche ouverte montre enfants.
- **Références :** contrôleurs arbre
- **Statut décision :** Retenu

### ARB-05 — Compactage des chemins hiérarchiques

- **Finalité :** Densifier les ancêtres structuraux par des chaînes `A › B › C`, dans les quatre espaces.
- **Besoin :** Réduire la hauteur des chaînes qui n’ont pas à occuper une ligne propre, sans perdre l’identité des éléments ni le contexte hiérarchique.
- **Justification :** V4-08-C2 et V4-11-C1 ont établi le mécanisme pour la projection Actions. **V4-REF-06-C2** généralise ce mécanisme. La décision historique limitée à Actions est **RET-19**. La densification par padding (**ARB-10**) demeure ; elle ne tient pas lieu de compactage de chemins. L’icon-only (**RET-18**) n’est plus le compactage d’À acheter.
- **Comportement attendu :**
  1. Le compactage dépend de la structure représentée, des conditions de visibilité et du déploiement. Il ne dépend pas du seul nom de l’espace.
  2. Les ancêtres éligibles consécutifs forment une chaîne (règles : **ARB-16**).
  3. Un segment touché se révèle temporairement ; une interaction ailleurs recondense la chaîne.
  4. Le déploiement d’une branche qui doit montrer ses enfants la sort de la chaîne et la présente en ligne propre, avec son identité (**ARB-06**).
  5. Les compteurs applicables, les ramifications, les traits de liaison, l’ancrage visuel et les conventions graphiques (territoires, `nestBoost`) accompagnent la chaîne.
  6. Les interactions individuelles autorisées sur un élément révélé ou autonome restent celles de son espace.
  7. **Racine permanente (V4-REF-14-C1, OUV-10) :** la racine de chaque espace garde toujours sa propre ligne, quels que soient le nombre, la nature et l’état d’expansion de ses enfants. Elle conserve titre, icône, compteur et commandes autorisées ; dans Biens, Stock et À acheter, son `+` reste immédiatement accessible. Les niveaux descendants continuent de se condenser. Dans Actions, la racine suit les règles de la projection, sans `+` de branche.
  8. **Révélation préalable :** un chemin ne porte aucune commande individuelle (`+`, balayage, appui moyen, renommage, modification rapide, départ de déplacement) puisqu’il représente plusieurs nœuds. Le segment révélé retrouve toutes les interactions autorisées pour son nœud. Le dépôt direct d’un déplacement sur un segment reste permis là où le déplacement l’est.
  9. **Surfaces tactiles des segments :** chaque segment reçoit les touchers sur toute la hauteur de la ligne et sur sa largeur. Chaque séparateur `›` est partagé en deux moitiés, rattachées aux segments voisins ; l’espace libre après le dernier segment revient au nœud le plus profond, dont la gouttière porte l’icône. L’extension est invisible : hauteur, densité, titres et espacements inchangés.
- **Conditions :** Chaîne d’ancêtres éligibles de longueur ≥ 2, dans Biens, Stock, À acheter ou Actions.
- **Règles et paramètres :** Seuil ≥ 2 ; révélation et reconstruction selon ARB-16 ; `nestBoost = longueur de la chaîne − 1` pour les territoires. Une chaîne de longueur 1 reste une ligne ordinaire.
- **États :** condensé / segment révélé / ligne autonome.
- **Exceptions :** Particularités métier conservées — Actions : pas de `+`, de balayage ni de déplacement sur un chemin ; révélation des feuilles indépendante du déploiement matériel (**ARB-17**, **ACT-06**). À acheter : les besoins restent des lignes normales. Biens et Stock : le padding de densité (**ARB-10**) continue de s’appliquer aux lignes, y compris aux lignes autonomes.
- **Interactions :** ARB-06, ARB-10, ARB-12, ARB-16, ARB-17, ARB-18, CHR, ACT-06.
- **Applicabilité espaces :** Les quatre. Réalisée hors Actions par **V4-REF-14**.
- **Données / persistance :** Présentation seulement. Aucune réécriture des nœuds.
- **Critères de conformité observables :**
  - **Complet :** dans chaque espace, une chaîne éligible ≥ 2 s’affiche en chemin interactif ; chaque segment reste identifiable ; la révélation, la recondensation et la reconstruction fonctionnent ; les compteurs et l’ancrage sont conservés ; les particularités d’espace ci-dessus sont respectées.
  - **Partiel :** chemin sans territoires, sans révélation, ou sans compteurs de segment.
  - **Incorrect :** réserver le mécanisme au seul espace Actions ; masquer le titre d’un segment ; appliquer au chemin une opération interdite dans cet espace (déplacement en Actions, par exemple).
  - **Absent :** aucune condensation alors qu’une chaîne ≥ 2 est éligible.
- **Références :** V4-08-C2 ; V4-11-C1 ; UX-04 ; V4-REF-06-C2 ; UX §2 bis
- **Statut décision :** Exigence approuvée (généralisation C2). L’exclusivité Actions est remplacée (**RET-19**). Points 7 à 9 décidés par **V4-REF-14-C1** (OUV-10 résolu ; éligibilité de la racine remplacée, **RET-21**).
- **Implémentation :** **V4-REF-14** mutualise le mécanisme dans le socle (`TreePathCompaction`, `TreePathRow`) et l’applique aux quatre espaces. Biens, Stock et À acheter : segment touché révélé, recondensation au geste suivant ailleurs, territoires avec `nestBoost`, ancrage, dépôt d’un déplacement dans un segment (imbrication). Sur un chemin, ni `+`, ni balayage, ni départ de déplacement : ces commandes reviennent sur le segment révélé (point 8). **V4-REF-14-C1** : `TreePathCompaction.condense` n’admet aucune ligne de profondeur 0 (règle commune aux quatre espaces) ; `TreePathRow` étend les surfaces tactiles (point 9). Un nœud porteur d’un état de travail garde sa ligne (consultation, balayage, valorisation, renommage, hôte ou ancre d’un champ rapide, cible d’éditeur de rappel, source de déplacement, chargement ou erreur).
- **Qualification :** tests automatisés ciblés (`test/app/tree_path_convergence_test.dart`), avec mutations détectées. Observé sur le Motorola de référence (14204) : formation, révélation et recondensation dans Biens et À acheter (données réelles, par repli et sans écriture) et dans Stock (donnée temporaire retirée). Actions : aucune chaîne ≥ 2 sur les données réelles ; régression écartée par les tests existants. **V4-REF-14-C1** : racine permanente, surfaces tactiles (hauteur, moitiés de séparateur, espace final), interactions du segment révélé et géométrie inchangée (hauteur 40, texte au même rectangle) couvertes par des tests ciblés avec mutations détectées. Observation physique de ces points en attente : appareil déconnecté pendant l’intervention. Réception utilisateur non réalisée.


### ARB-06 — Conservation de l’information structurelle au déploiement

- **Finalité :** Garder identifiable une branche lorsqu’elle s’ouvre.
- **Besoin :** Comprendre la hiérarchie au moment où elle se déploie, en particulier dans À acheter où les emplacements encadrent les besoins.
- **Justification :** V4-08-C2 avait retenu l’icône seule pour les ancêtres structuraux dépliés d’À acheter. **V4-REF-06-C2** remplace cette présentation : le déploiement ne fait pas disparaître les informations nécessaires à l’identification et à la hiérarchie. L’ancienne règle est **RET-18**. **Q1** est tranché dans ce sens.
- **Comportement attendu :**
  1. Ouvrir une branche conserve son titre, son icône et les compteurs qui s’appliquent (**ARB-18**).
  2. Le nœud reste dans la liste. Le masquage du titre n’est pas une forme acceptable de densité.
  3. Dans À acheter, cette conservation vaut pour les emplacements et contenants ouverts. Les besoins restent des lignes complètes.
  4. Le compactage (**ARB-05**) peut réunir des ancêtres encore éligibles en une chaîne dont **chaque segment reste nommé**. Il ne remplace pas le titre par une icône seule.
  5. La réduction de padding au déploiement (**ARB-10**) demeure. Elle raccourcit la ligne ; elle n’enlève pas le titre, l’icône ni le compteur.
  6. Les autres règles de visibilité métier restent celles de leur entrée (projection Actions, masquage d’un « À classer » vide, feuilles repliées par défaut, etc.).
- **Conditions :** Toute branche déployée des quatre espaces. Le cas qui corrige l’ancienne exception est À acheter.
- **Règles et paramètres :** Titre visible = nom affiché, distinct du nom stocké si un compteur `(N)` s’y ajoute. L’accessibilité peut répéter ce libellé ; elle ne s’y substitue pas.
- **États :** déployé avec identité visible / replié avec identité visible.
- **Exceptions :** Aucune exception icon-only. Une chaîne compactée affiche les noms des segments, non une icône sans titre.
- **Interactions :** ACH-02 ; ARB-05 ; ARB-10 ; ARB-18 ; guides ARB.
- **Applicabilité espaces :** Les quatre.
- **Données / persistance :** Présentation. Le nom stocké ne change pas.
- **Critères de conformité observables :**
  - **Complet :** un emplacement À acheter ouvert montre titre, icône et `(N)` applicable ; le nœud est présent ; un chemin compacté nomme ses segments.
  - **Incorrect :** ancêtre déplié réduit à l’icône ; titre lisible seulement au repli, en recherche ou par le lecteur d’écran ; nœud retiré de la liste à l’ouverture.
- **Références :** V4-08-C2 (disposition remplacée) ; V4-12 ; UX §1 ; V4-REF-06-C2
- **Statut décision :** Exigence approuvée (C2). **Q1** résolu. **RET-18**.
- **Implémentation :** **V4-REF-14** retire `toBuyIconOnly` : une branche déployée garde titre, icône et `(N)` dans les quatre espaces. Divergence levée.
- **Qualification :** test automatisé (À acheter, branche déployée « titre (N) ») avec mutation détectée ; observé sur le Motorola de référence (14204) : « Costco (4) » déployé conserve titre et compteur. Réception utilisateur non réalisée.


### ARB-07 — Compteurs de contenu
- **Finalité :** Estimer le contenu `(N)` sur le titre.
- **Besoin :** Anticiper l’ouverture sans sous-ligne.
- **Justification :** V4-12 (réceptionné) ; API unifiée UX-04 (`directChildCount`).
- **Comportement attendu :** Vue d’ensemble — compteurs d’enfants matériels directs sur titres des contenants ; détails = **ARB-18**. Actions : même logique matérielle (hors feuilles d’intention).
- **Conditions :** Types `canContain`.
- **Règles et paramètres :** Voir ARB-18 (préchargement, `(0)`, exclusion Actions, retrait sous-ligne).
- **États :** null si cache non chargé → `(N)`.
- **Exceptions :** Délai court possible (limite V4-12).
- **Interactions :** ARB-18 ; ARB-19.
- **Applicabilité espaces :** Commun (**C**) / Actions adapté (**A**)
- **Données / persistance :** Cache contrôleur
- **Critères de conformité observables :** Voir ARB-18.
- **Références :** V4-12 ; UX-04
- **Statut décision :** Retenu — C-ARB-07 **résolue** via ARB-18


### ARB-08 — Sous-lignes contextuelles

- **Finalité :** Info secondaire sous la ligne.
- **Besoin :** Enrichir sans quitter l’arbre.
- **Justification :** V3 STAB-01-C3 ; 06-G ; ARCH-03 ; V4-12.
- **Comportement attendu :** Appui moyen (TAC-02) ouvre/ferme pour **tous les types** (y compris racine) ; **indépendante du contenu** (crayon même si vide ; sous-ligne vide autorisée) ; **une seule** ouverte ; fermetures auto sans bloquer l’action : tap ailleurs, expand/collapse, autre info, création rapide, `+`, début drag/swipe, scroll utilisateur, changement d’espace ; contenu selon espace (ARB-19 / Actions) ; photo 18 dp en sous-ligne Biens (pas sur leading) ; `+`/crayon **hors** Listener ligne ; **aucun Tooltip** (Semantics seulement).
- **Conditions :** Ligne concernée.
- **Règles et paramètres :** Pass-through guides ; exclusivité TAC-09.
- **États :** ouverte / fermée / vide
- **Exceptions :** Actions pendant édition sous-ligne : reste ouverte jusqu’au retour.
- **Interactions :** TAC-02/09 ; ARB-19 ; DON-06 (ne lève pas seul).
- **Applicabilité espaces :** Commun (**A** contenu)
- **Données / persistance :** Lecture
- **Critères de conformité observables :**
  - **Complet :** medium ouvre même sans média ; une seule ouverte ; fermetures listées.
  - **Incorrect :** filler obligatoire ; Tooltip descriptif ; photo sur leading à la place de l’icône.
- **Références :** STAB/ARCH-03 ; 06-G ; V4-12
- **Statut décision :** Retenu

### ARB-09 — Zones A / B / C

- **Finalité :** Titre | valeurs | commandes.
- **Besoin :** Stabilité géométrique.
- **Justification :** V3/V4 ; UX-02 ; V5-CONS-12 (lisibilité et surface tactile des caractéristiques, `RET-62`).
- **Comportement attendu :** Zone B `priceColumnWidth` 64 ; Zone C `actionColumnWidth` 48 ; rappel 52. Les surfaces des caractéristiques (valeur, fraction, `N🔔`) occupent toute la colonne et la hauteur de la rangée principale. Actions : Zone C réservée même si vide sur branches.
- **Conditions :** Lignes avec trailing.
- **Règles et paramètres :** Actions sans Zone B prix.
- **États :** —
- **Exceptions :** —
- **Interactions :** Lumière de convergence.
- **Applicabilité espaces :** Commun + adaptation
- **Données / persistance :** N/A
- **Critères de conformité observables :** Titres ne chevauchent pas Zone C.
- **Références :** `TreeHierarchy` ; UX-04
- **Statut décision :** Retenu

### ARB-10 — Géométrie et densité des lignes

- **Finalité :** Hauteur tactile cohérente.
- **Besoin :** Harmoniser les quatre espaces.
- **Justification :** UX-04 ; V4-08-C2 (valeurs finales) ; V4-08-C1 **supersédé** pour typo/padding réduits ; V5-CONS-12 (`RET-62`).
- **Comportement attendu :**
  - Police titre arbre **16** (`titleFontSize` — **pas** de réduction typographique 13,5/12,5 de C1).
  - Compacité **par padding/hauteur uniquement** : `locationVerticalPadding` = **2** replié / **0** déplié ; `contentVerticalPadding` **7**. Le padding réduit au déploiement ne retire ni le titre, ni l’icône, ni le compteur (**ARB-06**).
  - Plancher **`minRowHeight` 48 dp** tous espaces (rangée principale, environ +20 % par rapport à 40) ; trailing SizedBox. La sous-ligne informationnelle conserve **`secondaryRowHeight` 34 dp**, sa typographie et sa densité.
  - Paramètres dans `TreeHierarchy` — pas de second moteur densitaire. Indentation horizontale inchangée.
- **Conditions :** Toutes lignes arbre.
- **Règles et paramètres :** Valeurs C1 (13,5/12,5 ; pad 3/1) **retirées**.
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :**
  - **Complet :** titres 16 ; rangée principale 48 ; sous-ligne 34 ; parents dépliés plus bas ; densités comparables.
  - **Incorrect :** réintroduire réduction typographique pour densifier.
- **Références :** `TreeHierarchy` ; V4-08-C2 ; UX-04 ; E12 extract V4
- **Statut décision :** Retenu — E12 **corrigé**

### ARB-11 — Centrage des arborescences courtes

- **Finalité :** Confort initial.
- **Besoin :** Arbres peu peuplés.
- **Justification :** V4-11.
- **Comportement attendu :** `TreeRestingAlign` si `!holdTreeAnchor`.
- **Conditions :** Viewport > contenu.
- **Règles et paramètres :** Hold si quick/info/valuation/reminder/drag/IME.
- **États :** centré / ancré.
- **Exceptions :** Pas de recentrage pendant interaction.
- **Interactions :** `TreeGeometryPolicy`.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de saut sous le doigt.
- **Références :** `tree_resting_align` ; V4-11-C2
- **Statut décision :** Retenu

### ARB-12 — Ancrage visuel (Y)

- **Finalité :** Préserver la position pendant les changements de layout.
- **Besoin :** Expand / info / path.
- **Justification :** V4-11-C2 ; UX-04.
- **Comportement attendu :** `TreeRowYAnchor.runKeeping` ; clés = id nu (paths `path-…`, sœurs `sister-…`).
- **Conditions :** Interaction layout.
- **Règles et paramètres :** Clés préfixées `branch-`/`action-` = défaut (corrigé UX-04).
- **États :** —
- **Exceptions :** —
- **Interactions :** Expand/info/path.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Y stable après correction.
- **Références :** `tree_row_y_anchor` ; UX-04
- **Statut décision :** Retenu

### ARB-13 — Défilement

- **Finalité :** Parcourir les grands arbres.
- **Besoin :** Contenu > viewport.
- **Justification :** V3/V4.
- **Comportement attendu :** `ClampingScrollPhysics` ; lock si swipe (et drag Biens) ; padding bas 88.
- **Conditions :** Contenu long.
- **Règles et paramètres :** Actions : pas `pressArmed` sans drag.
- **États :** —
- **Exceptions :** —
- **Interactions :** Ferme info/swipe au scroll utilisateur.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Scroll fluide hors lock légitime.
- **Références :** écrans arbre ; UX-04
- **Statut décision :** Retenu

### ARB-14 — États vides, erreur, chargement

- **Finalité :** Feedback clair.
- **Besoin :** Éviter écran silencieux.
- **Justification :** UX-04.
- **Comportement attendu :** Spinner sémantique ; `TreeEmptyMessage` ; retry / add root selon espace.
- **Conditions :** Liste vide ou erreur.
- **Règles et paramètres :** Actions : `actionsNeedGoods` sans add root.
- **États :** loading / error / empty / ready.
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Message lisible + action de reprise si erreur.
- **Références :** `tree_empty_message.dart`
- **Statut décision :** Retenu

### ARB-15 — Composition graphique hiérarchique

- **Finalité :** Territoires imbriqués lisibles.
- **Besoin :** Continuité de surface.
- **Justification :** UX-02-C2.
- **Comportement attendu :** Master fill + territoires `saveLayer` densité 60 % + lumière 51→79 % ; fusion 11 % ; `nestLevel == 0` non peint.
- **Conditions :** Rôles de zone.
- **Règles et paramètres :** Paths Actions : `nestBoost`.
- **États :** —
- **Exceptions :** —
- **Interactions :** Harmonie.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Continuité chromatique surface de travail.
- **Références :** `tree_zone_surface` ; `AppearanceDefaults`
- **Statut décision :** Retenu

---

# 4. Grammaire tactile et interactions

#### Table des paramètres gestuels (source unique — `TreeGesturePolicy` + écrans d'arbre)

| Paramètre | Valeur | Rôle exact | Source de vérité | Preuve |
|---|---:|---|---|---|
| `mediumPress` | **350 ms** | Seuil d'appui moyen. Un `Timer` est armé au **pointer-down** ; à l'échéance, si le pointeur est toujours actif et non annulé, la sous-ligne bascule **pendant le maintien**. | `TreeGesturePolicy.mediumPress` | [T] valeur · [C] |
| `longPress` | **850 ms** | Délai du `LongPressDraggable` (drag) ; borne **haute exclue** de l'appui moyen (`isMediumPress` : 350 ≤ held < 850). Relâchement ≥ 850 ms sans drag : ignoré (ni tap, ni info). | `TreeGesturePolicy.longPress` | [T] · [C] |
| `tripleGap` | **350 ms** | Intervalle **maximal entre deux relâchements** de taps consécutifs sur la **même** ligne (`sameTapTarget`). Sert aussi de **durée de différé** de l'expansion d'un contenant (TAC-01). | `TreeGesturePolicy.tripleGap` | [T] valeur · [C] |
| `scrollArmDelay` | **180 ms** | Pointeur maintenu n'importe où sur la liste (Biens/Stock/À acheter) → `pressArmed = true` → défilement **verrouillé** (`NeverScrollableScrollPhysics`) pour que le drag gagne l'arène sur le `ScrollView`. Désarmé au relâchement/annulation ; **non armé en Actions** (pas de drag). | `TreeGesturePolicy.scrollArmDelay` ; `_armPressForDrag` | [C] |
| `dragTouchSlop` | **56 dp** (distance euclidienne) | (1) **Annulation d'un tap/appui moyen** si le pointeur s'écarte de plus de 56 dp du point d'appui ; (2) touchSlop effectif **du seul `LongPressDraggable`** = max(56, slop plateforme). **Jamais** appliqué autour du balayage de ligne (ARCH-04-C3). Le seuil historique de 18 px (annulation du tap) est **abandonné** (STAB-01-C1). | `TreeGesturePolicy.dragTouchSlop` | [T] valeur · [C] isolation |
| Slop du balayage horizontal | slop **plateforme** (`kTouchSlop` = 18 dp à défaut de réglage appareil) | Reconnaissance `onHorizontalDrag*` de `TreeSwipeRow` ; plus bas que 56 volontairement. | `MediaQuery.gestureSettings` (non surchargé) | [C] |
| `swipeActionSlot` | **44 dp** | Largeur d'un slot d'action de balayage ; icône 20 dp ; coins d'ink 8 ; fond du panneau `chipFill`. Extent du panneau = `n × 44`. | `TreeGesturePolicy.swipeActionSlot` | [T] · [C] |
| Seuil de verrouillage du panneau | **50 %** de l'extent | À la fin du geste : offset ≥ 50 % de l'extent (dans le sens du geste) → panneau **ouvert plein** ; sinon **fermé** (offset 0). Pas de vitesse. | `_onSwipeDragEnd` | [C] |
| `expandHoverDelay` | **650 ms** | Pendant un drag, survol continu d'un contenant **replié** (cible `nest`) → expansion automatique ; minuterie remise à zéro si la cible ou le type de drop change. | `TreeGesturePolicy.expandHoverDelay` | [C] |
| `autoScrollEdge` / `autoScrollStep` | **56 dp** / **28 dp** | Pendant un drag : pointeur à < 56 dp du bord haut/bas de la liste → défilement de ±28 dp par tick (`Timer.periodic` **80 ms**, `jumpTo`, borné à `[0, maxScrollExtent]`) ; arrêt hors bande, en fin de course ou fin de drag. | `TreeGesturePolicy` ; `_startAutoScroll` | [C] |
| Zones de drop (`verticalRatio`) | **0,28 / 0,72** | Ratio vertical du pointeur dans la ligne cible. Pairs **et** `nest` possible : < 0,28 → avant ; > 0,72 → après ; entre → `nest`. Pairs sans `nest` : < 0,5 avant, ≥ 0,5 après. | `InventoryTreeController.resolveOrganizeDrop` | [C] |
| Balayage d'espace | **280 px/s** ; garde de bord **28 dp** | Balayage horizontal **sur la barre de navigation inférieure** : vitesse ≥ 280 (gauche → espace suivant, droite → précédent, rotation cyclique des 4 espaces) ; ignoré si le geste débute à ≤ 28 dp d'un bord (retour système). | `_swipeVelocity`, `_edgeBackGuard` (`main_navigation_screen.dart`) | [C] |
| Longueur maximale d'un nom | **80** | Champ de création/renommage rapide (`maxLength`). | `InventoryName.maxLength` | [C] |

Aucun de ces paramètres n'est réglable par l'utilisateur. Tests existants : `test/app/tree/tree_gesture_and_geometry_test.dart` et `tree_interaction_coordinator_test.dart` verrouillent 350/850/350, 56, 44 et les comptes de crans ; les autres valeurs ne sont pas protégées par un test.

### TAC-01 — Tap court

- **Finalité :** Ouvrir/replier une branche, et amorcer la séquence de taps du triple clic (TAC-04). Sélection primaire sans ouvrir de contenu.
- **Besoin :** Explorer l'arbre d'un seul geste, sans chevron ni bouton dédié.
- **Justification :** V3 §D ; V3-03-A-C2 §4, §7, §15 ; V3-06-A / V3-06-C (chevrons retirés) ; V3-STAB-01-C1 (seuil d'annulation unique) ; ARCH-03 §8-9 ; V4-11-C1 (hôtes d'actions). Résout E17 : l'expansion se fait par **tap sur la ligne** (le « chevron » de V3 §8 et de l'aide intégrée est obsolète).
- **Comportement attendu :**
  1. **Définition [D/C].** Tap court = pointeur **relâché avant 350 ms** (`mediumPress`) **et** déplacé de **≤ 56 dp** (`dragTouchSlop`, distance euclidienne depuis le point d'appui). Au-delà de 56 dp le tap est **annulé** (le geste appartient au défilement, au balayage ou au drag). Le tremblement ≤ 56 dp reste un tap (STAB-01-C1 : le seuil de 18 px rejetait les doigts réels).
  2. **Traité au relâchement**, jamais au pointer-down. Détecteur par `Listener` (pas de `TapGestureRecognizer`) pour résister aux reconstructions des totaux Biens (V3-06-J).
  3. **Contenant (`canContain`) éligible à la création rapide** (Biens, Stock, À acheter : tout nœud sauf racine permanente et « À classer », avec `parentId` non nul) : la bascule expansion/repli est **différée de 350 ms** (`tripleGap`) pour laisser sa chance au triple clic. Un 2ᵉ tap dans la fenêtre **annule** la bascule ; sans 2ᵉ tap elle s'exécute à l'échéance.
  4. **Racine permanente et « À classer »** (non éligibles à la création rapide) : bascule **immédiate**, sans différé.
  5. **Bien simple** (non `canContain`) : **aucun effet propre** ; le tap n'alimente que la séquence TAC-04 et n'ouvre **pas** la sous-ligne (TAC-02).
  6. **Double tap** (2 taps dans la fenêtre, pas de 3ᵉ) : **aucun effet** — bascule annulée, compteur expiré. Compromis assumé (V3-03-A-C2 §15), à reconfirmer en usage.
  7. **Actions [C]** : nœud matériel `canContain` **ou hôte d'actions** (`hasExpandableContent`) : bascule différée de 350 ms via `toggleExpanded` sous `TreeRowYAnchor.runKeeping` ; la révélation des feuilles d'intention est distincte de l'expansion matérielle (ARB-04/ARB-17) ; segment de path : révélation (ARB-16) ; **feuille Action** : aucun effet propre (séquence TAC-04 uniquement).
  8. **Ordonnancement avec les autres états :** un balayage ouvert est **fermé puis le tap est traité** (il n'est pas consommé) ; une sous-ligne ouverte n'est fermée qu'au **premier tap** d'une séquence (la fermer entre les taps 2-3 casserait la reconnaissance — V3-06-H) ; la bascule d'un parent ferme son champ rapide **vide** (ou en renommage) mais **refuse de replier** le parent d'un brouillon de création **non vide** ; les autres fermetures de champ rapide sont celles de TAC-09 ; tap ignoré pendant un déplacement (`moving`/`dragging`).
  9. **Contrôles hors détecteur :** `+`, crayon, colonne rappel, Zone B (TAC-08) et Zone C ont leur propre cible ; un tap dessus n'est pas un tap de ligne.
- **Conditions :** Ligne pressable ; aucun état exclusif bloquant (TAC-09) ; `enabled` (pas d'opération `moving`).
- **Règles et paramètres :** table des paramètres gestuels (`mediumPress` 350 · `longPress` 850 · `tripleGap` 350 · `dragTouchSlop` 56). Pas de réglage utilisateur.
- **États :** repos → appuyé → relâché court → séquence (1/2/3 taps) → bascule différée | bascule immédiate | aucun effet.
- **Exceptions :** held ≥ 350 ms → TAC-02 ; held ≥ 850 ms (espaces drag) → TAC-03 ; déplacement > 56 dp → annulé ; racines : pas de triple clic (donc bascule immédiate).
- **Interactions :** TAC-04 (séquence) ; TAC-09 (exclusions) ; ARB-04 (expansion) ; ARB-12 (ancrage Y) ; ARB-16/17 (Actions) ; TAC-08 (Zone B).
- **Applicabilité espaces :** Biens (**C**) · Stock (**C**) · À acheter (**C**) · Actions (**A** : hôtes d'actions et paths ; feuilles sans effet).
- **Données / persistance :** Session UI uniquement.
- **Critères de conformité observables :**
  - **Complet :** tap court sur un contenant éligible → bascule ≈ 350 ms plus tard, sans sous-ligne ; sur la racine Inventaire → immédiat ; sur un bien simple → rien ; deux taps → rien ; mouvement 40 dp → tap pris, 70 dp → pas de tap.
  - **Partiel :** bascule toujours immédiate (triple clic fragile) ou toujours différée (racine lente).
  - **Incorrect :** tap court qui ouvre la sous-ligne ou arme le drag ; seuil d'annulation ≠ 56 dp (régression STAB-01-C1) ; ancre Y non conservée.
- **Références :** `TreeGesturePolicy` ; `inventory_tree_screen.dart` (`_onRowPress`, `_onShortTap`, `_toggleChildren`) ; `actions_tree_screen.dart` (`_onShortTap`) ; V3-STAB-01-C1 ; V3-03-A-C2.
- **Statut décision :** Retenu — délai de 350 ms sur contenants : acceptabilité **non exprimée** par l'utilisateur (réserve V3-03-A-C2 §16 / OUV-04-bis).

### TAC-02 — Appui moyen

- **Finalité :** Ouvrir/fermer la sous-ligne d'information (et son crayon) sans naviguer ni modifier.
- **Besoin :** Consulter le secondaire d'un élément sans quitter l'arbre.
- **Justification :** V3-06-D §4 ; V3-STAB-01-C3 ; ARCH-03 §8 ; C7 / ARCH-04-C3 (devancer les bulles d'accessibilité OEM) ; V4-12 (branches Actions).
- **Comportement attendu :**
  1. **Déclenchement [C/D] :** un `Timer(350 ms)` est armé au pointer-down de la ligne ; s'il arrive à échéance alors que le pointeur est toujours actif, non annulé (déplacement ≤ 56 dp) et sans autre déclenchement, la sous-ligne **bascule pendant le maintien** (pas au relâchement). Au relâchement, plus aucune action (le medium est déjà traité). *Historique :* V3-03-A-C2/STAB-01-C3 parlaient d'un déclenchement « au relâchement » ; remplacé en V4 (X1).
  2. **Fenêtre :** maintien dans [350 ms ; 850 ms[ (`isMediumPress`). Un relâchement ≥ 850 ms sans drag est ignoré.
  3. **Portée :** **tous** les types — emplacement, bien-contenant, bien simple, produit Stock, besoin, racine (sous-ligne + crayon, pas de drag), feuille et branche Actions. L'ouverture est **indépendante du contenu** : sous-ligne vide autorisée (34 dp) et crayon toujours monté (V3-STAB-01-C3) ; le contenu par espace est défini en ARB-19.
  4. **Exclusivité :** une seule sous-ligne (`infoOpenId`). L'ouverture ferme le balayage, l'édition de valorisation, l'éditeur de rappel, et un champ rapide **vide** ou en renommage ; elle remet à zéro la séquence de taps. Elle est **refusée** si un brouillon de création **non vide** est présent (le brouillon n'est pas fermé).
  5. **Ancrage :** la ligne tenue ne se déplace pas (`runKeepingRowY` / `TreeRowYAnchor.runKeeping`) ; la hauteur de la sous-ligne s'ajoute sous la ligne.
  6. **Fermetures automatiques (sans bloquer le geste suivant) :** nouveau medium sur la même ligne ; premier tap d'une séquence ailleurs ; ouverture d'une autre sous-ligne, d'une création rapide (`+`/triple), d'un balayage, d'un drag ; défilement utilisateur (`UserScrollNotification` non idle) ; changement d'espace (`clearTransientUi`). Actions de la sous-ligne (crayon, photo, documents) : la sous-ligne reste ouverte pendant l'édition et se ferme au retour (`settleAfterMutation`).
  7. **Espaces avec drag (Biens/Stock/À acheter) — effet transitoire [C] :** si le maintien se prolonge jusqu'à 850 ms, le drag démarre et `onDragStarted` **referme** la sous-ligne ouverte à 350 ms. (V3-03-A-C2 §7 affirmait « sans ouvrir les détails au préalable » : écart documentaire consigné — X2 ; non qualifié sur appareil.) En Actions (pas de drag), la sous-ligne reste ouverte.
  8. **Hors détecteur :** un maintien sur le `+` ne passe pas par le détecteur de ligne : aucune sous-ligne, seulement le libellé statique « Ajouter » (jamais le titre de la ligne — C3 STAB-01). Un maintien sur Zone B (`$`/♥) ouvre l'édition de valorisation (TAC-08), **pas** la sous-ligne.
  9. **Accessibilité :** la ligne exclut les sémantiques enfants (`excludeSemantics`) pour éviter une bulle multiligne OEM ; pas de Tooltip descriptif dans l'arbre.
- **Conditions :** Ligne ; pas de brouillon de création non vide ; pas d'opération `moving`/`dragging` ; détecteur actif (`enabled`).
- **Règles et paramètres :** `mediumPress` 350 ms ; `longPress` 850 ms ; `dragTouchSlop` 56 dp (annulation) ; `TreeRowPressDetector` (Actions) / `_TreeItemState` (Biens/Stock/À acheter) — deux implémentations d'une même règle (dette, X13).
- **États :** info ouverte / fermée ; `infoOpenId` unique.
- **Exceptions :** brouillon de création non vide → refus silencieux ; renommage en cours → n'ouvre pas de sous-ligne sur la ligne en édition (`onMediumHold` nul en renommage Actions).
- **Interactions :** `TreeInteractionCoordinator.toggleInfo` ; ARB-08/ARB-19 (contenu) ; ARB-12 (ancrage) ; TAC-03 (effet transitoire) ; TAC-08 (Zone B) ; TAC-09.
- **Applicabilité espaces :** Biens, Stock, À acheter (**C**) ; Actions (**C**, feuilles et branches).
- **Données / persistance :** Aucune (lecture).
- **Critères de conformité observables :**
  - **Complet :** la sous-ligne apparaît à ≈ 350 ms **avant** le relâchement, sous le doigt, la ligne ne bouge pas ; refermée par re-medium, scroll, premier tap ailleurs ; crayon présent même sans contenu ; aucune infobulle de titre.
  - **Partiel :** ouverture seulement au relâchement ; crayon absent quand le contenu est vide.
  - **Incorrect :** medium qui déclenche drag/balayage ; sous-ligne qui efface un brouillon non vide ; deux sous-lignes ouvertes.
- **Références :** V3-06-D §4-5 ; V3-STAB-01-C3 §2,5 ; ARCH-03 §8 ; ARCH-04-C3 ; V4-12 ; `tree_row_press.dart` ; `inventory_tree_screen.dart` (`_TreeItemState`).
- **Statut décision :** Retenu — effet transitoire X2 **non arbitré**.

### TAC-03 — Appui long + déplacement

- **Finalité :** Réorganiser la hiérarchie (changer de parent) ou l'ordre des pairs par manipulation directe.
- **Besoin :** Déplacer/réordonner sans mode « organiser » ni menu.
- **Justification :** V3-06-E/F ; V3-03-A-C2 §4,6 ; ARCH-03 §9 ; ARCH-04-C3 (slop isolé, aucun feedback descriptif) ; RET-11 (pas de drag en Actions) ; UX-04 D6/D10.
- **Comportement attendu :**
  1. **Armement.** Pointeur maintenu n'importe où sur la liste : après **180 ms** (`scrollArmDelay`) le défilement est **verrouillé** (`pressArmed`) tant que le doigt reste ; verrou aussi pendant un drag et pendant un balayage de ligne actif. Désarmé au relâchement/annulation.
  2. **Démarrage.** `LongPressDraggable` à **850 ms**, `maxSimultaneousDrags = 1` ; retour haptique au démarrage ; **aucun feedback flottant** (`SizedBox.shrink` — une bulle titrée se lisait comme une info sur appui soutenu, ARCH-04-C3) ; la ligne source reste en place à **35 %** d'opacité ; cible `nest` : fond `mintSoft` + bord de 2 dp.
  3. **Isolation du slop.** Le touchSlop **élevé à 56 dp** n'enveloppe **que** le sous-arbre du draggable ; `TreeSwipeRow` garde le slop plateforme (sinon un balayage lent perd contre le long press — ARCH-04-C3).
  4. **Conditions de démarrage (`canStartDrag`).** Nœud non protégé (ni racine permanente, ni « À classer ») ; pas d'opération `moving` ; **pas de brouillon de création non vide** (`allowDrag` faux → `maxSimultaneousDrags = 0` ; le brouillon n'est jamais effacé par un drag — ARCH-03 §11).
  5. **À l'engagement :** ferme la sous-ligne, le balayage, la valorisation, un champ rapide **vide** ou en renommage ; remet à zéro la séquence de taps.
  6. **Résolution de la cible (`resolveOrganizeDrop`, ratio vertical du pointeur dans la ligne cible) :** cible = source → aucun ; `nest` valide ssi la cible `canContain`, n'est pas la source ni un de ses descendants (anti-cycle), n'est pas déjà son parent, et — en Biens — la source n'est pas un bien simple visant la racine permanente ; `reorder` valide ssi source et cible sont **pairs** (même parent). Pairs **et** `nest` possibles : ratio < 0,28 → **avant** ; > 0,72 → **après** ; au centre → **nest**. Pairs sans `nest` : moitié haute avant, moitié basse après.
  7. **Expansion au survol :** survol continu **650 ms** d'un contenant replié en mode `nest` → expansion automatique ; minuterie réarmée si la cible ou le mode change.
  8. **Auto-scroll :** pointeur à < 56 dp du bord haut/bas de la liste → ±28 dp par tick de 80 ms (`jumpTo`, borné) ; arrêt hors bande / fin de course / fin de drag.
  9. **Bandeau « Racine de l'inventaire » :** visible pendant le drag d'un **emplacement** (`canBeRoot`) ; le déposer dessus appelle `moveNode(id, null)`, résolu par le moteur en **racine permanente de l'espace**.
  10. **Dépôt :** `nest` → `moveNode(source, cible)` (ajoutée en **dernier** rang de la fratrie) ; `before/after` → `placeSiblingBefore/After` ; dépôt sur son propre parent en `nest` = **aucun effet** ; dépôt hors cible = annulation. Verrou `_moving` pendant l'écriture. **Aucune confirmation** : le résultat visible suffit (V3-06-F). Erreurs : cycle, destination invalide, nœud indisponible, échec de réordonnancement → message dédié.
  11. **Fin :** minuteries d'expansion, d'armement et d'auto-scroll annulées ; indicateurs d'insertion en **overlay** (aucune hauteur de layout : pas de saut de liste).
- **Conditions :** Biens, Stock, À acheter ; nœud non protégé ; `enabled`.
- **Règles et paramètres :** `longPress` 850 ms ; `scrollArmDelay` 180 ms ; `dragTouchSlop` 56 dp ; `expandHoverDelay` 650 ms ; `autoScrollEdge` 56 / `autoScrollStep` 28 / tick 80 ms ; zones 0,28 / 0,72 (table des paramètres gestuels). Pas de mode « Organiser » dédié (retiré V2/UX-CORR-02-R2).
- **États :** armé → en drag → survol (`none` | `before` | `after` | `nest` | racine) → déposé / annulé.
- **Exceptions :** racines permanentes et « À classer » : ni source, ni balayage ; **Actions = N** (aucun `pressArmed`, aucun draggable) ; brouillon non vide : drag bloqué ; bien contenant : peut être source et cible.
- **Interactions :** `TreeInteractionCoordinator.canStartDrag/onDragStarted/onDragEnded` ; `InventoryTreeController.resolveOrganizeDrop/canAcceptDrop/canAcceptReorder` ; Engine (`moveNode`, `placeSiblingBefore/After`) ; TAC-02 (effet transitoire X2) ; TAC-09 ; ARB-12/13.
- **Applicabilité espaces :** Biens, Stock, À acheter (**C**) ; Actions (**N**).
- **Données / persistance :** Déplacement/ordre (`nodes.parent_id`, `sibling_order`).
- **Critères de conformité observables :**
  - **Complet :** hold 850 ms + glissement déplace ; zones avant/après/dans conformes ; liste qui défile aux bords ; contenant replié s'ouvre après ≈ 650 ms de survol ; un balayage horizontal lent n'initie pas de drag ; un brouillon non vide n'est jamais perdu.
  - **Partiel :** drag sans auto-scroll ; expansion au survol absente.
  - **Incorrect :** drag armé en Actions ; slop 56 appliqué au balayage ; bulle descriptive pendant le drag ; cycle accepté par l'UI.
- **Références :** `TreeGesturePolicy` ; `inventory_tree_screen.dart` (`_onDragUpdate`, `_setHoverTarget`, `_applyOrganizeDrop`, `_RootDropTarget`) ; `inventory_tree_controller.dart` ; V3-ARCH-03 §9, §11 ; V3-ARCH-04-C3.
- **Statut décision :** Retenu.

### TAC-04 — Triple clic

- **Finalité :** Création rapide d'un élément **frère** (ou d'une action sœur) en saisissant seulement le nom.
- **Besoin :** Inventorier sans interrompre un rangement physique ; enrichir plus tard (Principes UX §1, §2 bis).
- **Justification :** V3-F01 ; V3-03-A-C1/C2 ; V3-06-D §1-2 ; V3-06-H ; V3-05-A-C2 (extension à Stock/À acheter) ; ACT-02/06 (Actions) ; UX §2 bis (mécanique commune, contenu spécialisé).
- **Comportement attendu :**
  1. **Séquence.** Trois taps **courts** (chacun < 350 ms de maintien, déplacement ≤ 56 dp) sur la **même ligne**, chaque intervalle entre deux relâchements ≤ `tripleGap` (350 ms). La séquence est **réinitialisée** par : autre ligne, appui moyen, drag, balayage, ouverture/fermeture d'un champ rapide, changement d'espace, expiration (> 350 ms).
  2. **Différé d'expansion.** Sur un contenant, l'expansion du 1ᵉʳ tap est différée de 350 ms (TAC-01) : un triple clic n'entraîne aucun repli/réouverture visible. Deux taps seuls = aucun effet.
  3. **Éligibilité (`_quickEligible`) [C] :** nœud non protégé (ni racine permanente, ni « À classer »), avec parent ; en Biens, un **bien simple dont le parent est la racine permanente** n'est pas éligible (pas de bien simple sous Inventaire — BIE-08). Racine Inventaire : **aucune** création rapide ; le `+` reste inchangé.
  4. **Effet (Biens/Stock/À acheter) :** crée un **frère du même type enregistré** (emplacement → emplacement ; bien simple → bien simple ; bien-contenant → bien-contenant ; produit Stock → produit ; besoin → besoin), placé **immédiatement après** l'ancre (`afterAnchor`, `placeSiblingAfter`) ; si l'ancre est ouverte, le champ apparaît **après sa sous-arborescence visible**, jamais au bas de la branche du parent. Rien n'est copié de l'ancre (ni enfants, ni valorisation, ni photo, ni `icon_key`).
  5. **Valeurs initiales (défauts moteur du type) :** quantité 1 (hors Stock, où le niveau initial est celui du moteur), objectif Aucun, valorisation 0 $ (Biens, via la roulette financière du champ) ; `awaitingSheetConsultation = true` (indicateur DON-06, matrice des poseurs). Création rapide et création complète produisent la **même entité** (aucune marque persistante « rapide »).
  6. **Actions :** 3 taps sur une **feuille Action** → action **sœur** pour le même bien (`target`) ; 3ᵉ tap sur un nœud matériel (emplacement/bien) → **reset sans création** ; pas de roulette de biens (RET-04). Détail de la création : TAC-11.
  7. **Champ natif :** ligne identique aux frères (gouttière, coude, icône à la position standard, titre 15/w600/couleur de rôle, croix de fin en Zone C) ; **icône dynamique** : résolue sur le texte saisi pendant la frappe (ICO-01) ; roulette financière **Biens, bien simple/contenant seulement**, hauteur fixe 34 dp, sans cadre.
  8. **Cycle unique (TAC-10) :** validation → **un** élément → champ et clavier fermés ; ancre Y conservée ; aucune boucle de saisie successive (V3-06-D §2 remplace V3-03-A-C2 §8).
  9. **Protections :** un brouillon non vide n'est fermé ni par un appui moyen, ni par une autre création, ni par le repli de son parent, ni par un balayage, ni par un drag (TAC-09) ; une nouvelle création est refusée tant qu'un brouillon est présent.
- **Conditions :** Éligibilité (3) ; pas d'opération `moving`/`dragging` ; pas de brouillon non vide ailleurs.
- **Règles et paramètres :** `tripleGap` 350 ms ; `mediumPress` 350 ms ; `dragTouchSlop` 56 dp ; longueur de nom ≤ 80 ; pose de l'indicateur DON-06 selon la matrice des poseurs.
- **États :** compteur 0→1→2→3 ; quick create ouvert / en enregistrement.
- **Exceptions :** racine permanente, « À classer » ; bien simple sous la racine (Biens) ; 3ᵉ tap emplacement Actions (reset) ; destination d'un **bien-contenant** : frère du même type (arbitrée V3-06-D) ; **réserve ouverte** : acceptabilité du différé de 350 ms.
- **Interactions :** TAC-01 ; TAC-10 ; TAC-11 ; TAC-09 ; DON-06 ; BIE-04/BIE-08 ; ICO-01 ; LIN-02 (unicité à la validation).
- **Applicabilité espaces :** Biens, Stock, À acheter (**A**) ; Actions (**S**, sœur).
- **Données / persistance :** Création via Engine (`createNodeAt` + `placeSiblingAfter`).
- **Critères de conformité observables :**
  - **Complet :** trois taps rapides ouvrent un champ nommé juste après la ligne ; un nom valide crée un frère du même type et ferme champ et clavier ; deux taps ne font rien ; racine : rien ; Actions : sœur sur feuille, reset sur emplacement.
  - **Partiel :** création correcte mais champ placé en fin de branche ; icône non dynamique.
  - **Incorrect :** création d'un **enfant** ; copie de données de l'ancre ; roulette de biens sur un emplacement Actions ; effacement d'un brouillon non vide ; boucle de créations.
- **Références :** V3-F01/F02 ; V3-06-D §1-2 ; V3-06-H, H-C1, H-C2 ; V3-05-A-C2 §6 ; ACT-06 ; `inventory_tree_screen.dart` (`_onShortTap`, `_onTripleTap`, `_openQuickAdd`, `_submitQuickAdd`, `_QuickAddRow`) ; `actions_tree_screen.dart`.
- **Statut décision :** Retenu — Stock/À acheter inclus (V3-F01 initial dépassé, X10).

### TAC-05 — Balayage LTR

- **Finalité :** Révéler les commandes de ligne : renommer, retirer, supprimer et, en Actions, activer le rappel.
- **Besoin :** Actions contextuelles courantes sans ouvrir la fiche.
- **Justification :** V3-03-B ; V3-06-I §5 ; V4-15-C2 (retrait/suppression centralisés au balayage) ; ARCH-03 §9 ; V4-05-C6/C7 (pas de rappel nœud ; activation 7 j en Actions).
- **Comportement attendu :**
  1. **Détection :** glissement horizontal vers la droite sur la ligne (`GestureDetector.onHorizontalDrag*`, slop plateforme — **pas** 56 dp). Offset = somme des déplacements `dx`, borné à `[0 ; extent]`.
  2. **Présentation :** panneau en **overlay** à gauche, fond `chipFill`, icônes seules de 20 dp dans des slots de **44 dp** (libellé en `Semantics`, aucun Tooltip) ; **la ligne ne se translate pas** (icône, titre, indentation, rails immobiles) ; largeur visible = offset borné ; `HitTestBehavior.translucent`.
  3. **Engagement :** au relâchement, offset ≥ **50 %** de l'extent (`count × 44`) → ouvert plein ; sinon fermé. **Le balayage seul n'exécute rien** : une action n'agit qu'au **tap** sur son slot ; Retirer et Supprimer ouvrent ensuite leurs dialogues/confirmations existants.
  4. **Contenu et ordre (LTR) :** **Renommer**, [**Retirer** — Biens item/contenant], **Supprimer**, [**Rappel** — réservé ; `reminderEligible(node)` = faux pour tout nœud, donc jamais présent sur un nœud matériel]. **Cohérence sémantique (V4-REF-14, confirmée C1) :** une même opération porte le même libellé dans les quatre espaces (Renommer, Supprimer, y compris dans les confirmations) ; « Retirer » reste réservé au retrait de l’inventaire de Biens, opération métier distincte.
  5. **Matrice (`leadingSwipeCount`) [T] :** Biens emplacement non protégé **2** ; Biens bien simple/bien-contenant **3** ; Stock emplacement/produit **2** ; À acheter emplacement/besoin **2** ; racines permanentes et « À classer » **0** (pas de balayage). **Analyse (V5-DEV-05) :** bien membre **2** (Renommer, Déplacer) ; regroupement **3** (Renommer, Déplacer, Supprimer) ; élément immatériel **4** (Renommer, Terminer, Déplacer, Supprimer) ; ancêtre, hôte sans acquisition propre et racine **0**. Terminer retire l’élément de l’arbre actif et conserve identité, acquisitions et documents. Supprimer un regroupement ou un élément affiche les conséquences ; un regroupement non vide est refusé ; les documents sont conservés.
  6. **Actions [C] :** **feuilles** seulement, **3 slots fixes** : Renommer · Supprimer · **Activer le rappel** (crée un rappel de **7 jours** actif ; sans effet si déjà actif, sans panneau ni dialogue) ; **branches et paths : pas de balayage**.
  7. **Renommer :** remplace la ligne par le champ rapide prérempli du **nom brut** (jamais le nom affiché) → `renameNode` (même id, parent, ordre, descendants, valorisation, médias, `icon_key` intacts) ; racine : fiche seulement.
  8. **Une seule ligne ouverte :** un nouveau balayage ferme le précédent. **Fermetures :** tap sur la ligne (fermer puis traiter le tap), défilement utilisateur, début d'un autre geste, ouverture d'une sous-ligne/création/valorisation, changement d'espace.
  9. **Verrous :** défilement vertical gelé pendant un balayage actif ; `pointerOnSwipeable` posé **de façon synchrone** au pointer-down pour que le balayage d'espace ne gagne pas le même trait ; balayage d'espace bloqué tant qu'un panneau est ouvert (`blocksSpaceSwipe`).
  10. **Avec un champ rapide :** un brouillon de création **non vide** est conservé ; un champ vide ou un renommage est fermé au début du balayage. Pas de balayage pendant un drag ou une opération `moving`.
- **Conditions :** `swipeEnabled` (nœud non protégé) ; ligne `enabled` ; Actions : feuille.
- **Règles et paramètres :** `swipeActionSlot` 44 dp ; seuil 50 % ; extent = `n × 44` (table des paramètres gestuels).
- **États :** fermé → en cours (`rowSwipeActive`) → ouvert (`swipeNodeId`, offset = extent) → fermé.
- **Exceptions :** ids protégés → 0 slot ; branches Actions ; Actions : le slot Rappel reste affiché même si le rappel est déjà actif (sans effet).
- **Interactions :** TAC-09 ; TAC-13 (présentation commune, proposé) ; TAC-14 (retrait/suppression) ; RAP-06 ; Engine (`renameNode`, retrait, `deleteNodePermanently`) ; ARB-13.
- **Applicabilité espaces :** Biens, Stock, À acheter (**A**) ; Actions (**S**, feuilles) ; Analyse (**S**, matrice du point 5, V5-DEV-05).
- **Données / persistance :** Mutations à l'exécution du slot choisi, jamais au geste.
- **Critères de conformité observables :**
  - **Complet :** compte de slots conforme à la matrice ; panneau qui recouvre sans déplacer la ligne ; seuil 50 % ; aucune mutation au geste ; activation 7 j sur feuille Actions ; refus sur racine.
  - **Partiel :** panneau correct mais ligne qui glisse ; fermeture manquante au scroll.
  - **Incorrect :** cran rappel sur un nœud matériel ; balayage sur branche Actions ; exécution au relâchement ; deux panneaux ouverts.
- **Références :** `tree_gesture_policy.dart` ; `tree_swipe_row.dart` ; V3-06-I §5-6 ; V4-15-C2 ; V4-05-C6/C7 ; `test/app/tree/*`.
- **Statut décision :** Retenu.

### TAC-06 — Balayage RTL

- **Finalité :** Poser un objectif (Biens) ou traiter un besoin (À acheter) depuis la ligne.
- **Besoin :** Intentions et besoins gérés sans ouvrir la fiche.
- **Justification :** V3-03-B ; V3-06-I §5 ; V4-ACT-02/06 (Créer une action remplace Aucun) ; contrats §3.3-3.4 ; V4-13 (objectifs ↔ actions in-place).
- **Comportement attendu :**
  1. **Détection / présentation / engagement :** identiques à TAC-05, vers la **gauche** ; panneau à droite ; offset borné à `[-extent ; 0]` ; seuil 50 % ; le geste n'exécute rien.
  2. **Biens, bien simple ou bien-contenant :** **5 slots, dans cet ordre** : **Vendre · Donner · Réparer · Créer une action · Analyse**. Le slot de l'objectif **courant** est signalé (`selected`). **Aucun n'existe plus au balayage** : retirer un objectif se fait **sur la fiche Bien** uniquement ; toucher l'objectif déjà actif ne le bascule pas vers Aucun. « Créer une action » ouvre la fiche Action avec le bien **préassocié** et **ne modifie pas l'objectif** (REL-01). « Analyse » ouvre la consultation d'Analyse du bien — acquisitions, documents, nouvelle acquisition préremplie, position en lecture seule — sans rien écrire à l'ouverture ni changer l'objectif ; le retour rend Biens dans son contexte (V5-REF-05-C2 §5, V5-REF-06-C1, réalisé par V5-DEV-04 ; l'ordre, après « Créer une action », est un choix d'implémentation).
  3. **Effets des objectifs :** `updateItemObjective` (champs conservés) ; l'objectif crée/actualise/retire l'action `objective_*` correspondante selon V4-13 (BIE-03/REL-02) ; objectif ≠ retrait ≠ suppression.
  4. **À acheter, besoin (V4-REF-16) :** **2 slots, dans cet ordre** : **Acquérir vers Biens** · **Acquérir vers Stock**. Chacun ouvre le parcours d'acquisition (ACH-03) avec sa destination présélectionnée, modifiable sur l'écran ; aucune destination n'est présumée. Icônes : celles des destinations Biens et Stock de la barre de navigation. L'abandon ne figure plus au balayage ; il reste accessible depuis la fiche du besoin (ACH-04). Remplace « Acheter · Abandonner » (**RET-23**).
  5. **Stock, emplacements (tous espaces), racines, « À classer » :** **0 slot** — pas de RTL (`trailingSwipeCount = 0`).
  6. **Actions :** aucun balayage RTL (le balayage LTR des feuilles est TAC-05).
- **Conditions :** `swipeEnabled` ; type concerné (item/contenant Biens ; besoin À acheter).
- **Règles et paramètres :** `trailingSwipeCount` = 4 (Biens item/contenant) · 2 (besoin) · 0 sinon [T] ; extent = `n × 44`.
- **États :** fermé / ouvert ; slot « objectif courant » mis en évidence.
- **Exceptions :** Stock = LTR seul ; emplacements sans RTL ; l'ancien slot Aucun n'est plus proposé (RET).
- **Interactions :** BIE-03 ; REL-01/REL-02 ; ACH-03/04 ; TAC-05/09 ; ACT-03.
- **Applicabilité espaces :** Biens (**S**) ; À acheter (**S**) ; Stock (**N**) ; Actions (**N**).
- **Données / persistance :** Engine (objectif, actions, acquisition).
- **Critères de conformité observables :**
  - **Complet :** 5 slots Biens dans l'ordre ci-dessus ; 2 slots besoin (Biens, Stock) ouvrant l'acquisition vers la destination choisie ; 0 ailleurs ; « Créer une action » sans effet sur l'objectif ; objectif courant visible.
  - **Partiel :** compte correct mais ordre ou mise en évidence manquants.
  - **Incorrect :** slot Aucun au balayage ; « Créer une action » qui change l'objectif ; acquisition exécutée sans écran d'acquisition ; slot Stock ouvrant une acquisition destinée aux Biens ; slot d'abandon au balayage ; RTL sur Stock.
- **Références :** `trailingSwipeCount` ; `inventory_tree_screen.dart` (`_TreeItem` swipe) ; V4-ACT-02 §3.3 ; V4-ACT-06 §3 ; V4-13 ; contrats §3.3.
- **Statut décision :** Retenu.

### TAC-07 — Trailing rappel `N🔔` (édition roulette)

- **Finalité :** Ajuster la fréquence depuis la ligne Actions (et la cloche).
- **Besoin :** Réglage rapide sans fiche complète.
- **Justification :** **V4-RAP-01** (+ C1) : tap `N🔔` → roulette inline **1..90** j + ✓/× ; V4-16 (hit-test) ; le cycle V4-05-C5 est remplacé. **V4-REF-06-C2** interdit de le réintroduire (**Q3** résolu). Les contrats et le blueprint qui décrivent encore le cycle sont une dette éditoriale, non une norme concurrente en vigueur.
- **Comportement attendu :** Tap `N🔔` (rappel **actif**) ouvre `ReminderIntervalEditTrailing` : ✓ (gauche) · roulette 1..90 · × (Zone C) ; brouillon jusqu’à ✓ ; ×/abandon = aucune mutation. Même éditeur depuis la **liste cloche**. Fiche = 1..90 + heure (**FIC-04/05**). Cycle `1→3→7→14→30` : **plus d’appelant UI** (`cycleReminderInterval` / `quickCycleDays` = code mort + test isolé) — **non** norme d’usage courante.
- **Conditions :** Rappel actif ; feuille Actions / entrée cloche ; pas de N🔔 si absent/disabled.
- **Règles et paramètres :** Orthogonal à report minutes (RAP-02). Libellé a11y « Parcourir la fréquence » = **résidu** obsolète.
- **États :** idle / editing
- **Exceptions :** —
- **Interactions :** FIC-04/05 ; RAP-01/04/08 ; TAC-09
- **Applicabilité espaces :** Actions (+ cloche)
- **Données / persistance :** `interval_days` (+ nouvel `anchor_at` si intervalle change)
- **Critères de conformité observables :**
  - **Complet :** tap ouvre roulette 1..90 ; ✓ persiste ; × annule ; fiche inchangée pour 1..90.
  - **Incorrect :** absence de moyen d’ajuster ; réintroduire le cycle prédéfini.
- **Références :** V4-RAP-01 ; V4-16 ; `onReminderTrailingTap` → `_startReminderIntervalEdit`
- **Statut décision :** Retenu (roulette RAP-01). **Q3** / **OUV-07** résolus en C2 : la roulette est la norme ; le cycle ne revient pas.


### TAC-08 — Valorisation Zone B / niveau Stock

- **Finalité :** Édition inline des valeurs.
- **Besoin :** Ajuster sans fiche.
- **Justification :** V4-07-C1 (réceptionne/ supersède V4-05-C4 pour ♥) ; V4-05-C4 finance ; Stock STO-01.
- **Comportement attendu :**
  - **Finance ($)** : **appui moyen** sur Zone B → édition inline (roulette) + ✓/× (V4-07-C1).
  - **Cœurs (♥)** : **tap** = cycle immédiat **1→…→5→1** persisté ; **appui moyen** = édition brouillon ✓/× (V4-07-C1 — remplace « roulette 1–5 seule » de C4).
  - **Stock** : tap / stepper sur niveau (1 · 3/4 · 2/4 · 1/4 · 0).
- **Conditions :** `valuationEditable` / produit stock.
- **Règles et paramètres :** Pas d’arrondi silencieux des montants hors pas.
- **États :** idle / editing
- **Exceptions :** —
- **Interactions :** BIE-02 ; STO-01 ; Engine
- **Applicabilité espaces :** Biens / Stock
- **Données / persistance :** nodes
- **Critères de conformité observables :**
  - **Complet :** medium $ ouvre éditeur ; tap ♥ cycle ; Stock cyclable.
  - **Incorrect :** forcer medium pour cycler les cœurs ; confondre avec TAC-02 info.
- **Références :** V4-07-C1 ; V4-05-C4 ; `valuationEditable`
- **Statut décision :** Retenu — E6 extract V4 **corrigé**

### TAC-09 — Session d'interaction

- **Finalité :** Garantir qu'un seul mode transitoire domine et que chaque geste ait des entrées/sorties prévisibles.
- **Besoin :** Éviter les conflits entre gestes qui partagent des états et des contraintes de layout (UX §4).
- **Justification :** V3-ARCH-03 §7-11 ; V3-STAB-01 §4 ; V3-06-G §1 ; ARCH-04-C3.
- **Comportement attendu :**
  1. **Un coordinateur, une session immuable.** `TreeInteractionCoordinator` (`ChangeNotifier`, **aucune règle Engine**) possède `TreeInteractionSession`. Le même sous-système sert les quatre espaces ; l'écran garde les contrôleurs Flutter (texte, focus, scroll).
  2. **Dimensions et coexistence :** sous-ligne (exclusive, 1 id) · balayage · création/renommage rapide · valorisation inline · éditeur de rappel (exclusif avec info/swipe/valuation, V4-05-C1) · déplacement · séquence de taps · expansion (persistante, hors coordinateur) · clavier/viewport. Peuvent coexister : expansion, défilement, arbre au repos, info d'un autre état persistant.
  3. **Matrice des transitions [D/C]** (ARCH-03 §8) :

     | Interaction | Entrée | Ferme / bloque | Sortie |
     |---|---|---|---|
     | Info (medium) | held ≥ 350 ms ; pas de brouillon modifié | ferme swipe, valuation, éditeur rappel, champ rapide non modifié ; **refusée** par un brouillon modifié, qui est révélé et focalisé | toggle id |
     | Triple clic / `+` | 3 taps ≤ 350 ms / bouton | ferme info, swipe, valuation, champ rapide non modifié ; **refusé** par un brouillon modifié (révélé) | valider / croix / vide |
     | Renommage | slot LTR | ferme info, swipe, valuation, champ rapide non modifié ; **refusé** par un brouillon modifié (révélé) | valider / croix |
     | Repli d'une branche | tap court | **refusé** si la branche masquerait un brouillon modifié (révélé) ; sinon ferme le champ rapide non modifié qu'elle masque | branche repliée |
     | Balayage | drag horizontal, nœud éligible | ferme info/valuation ; **conserve** un brouillon modifié ; ferme le champ rapide non modifié | snap / fermeture |
     | Drag | hold ≥ 850 ms ; `canStartDrag` | **bloqué** par un brouillon modifié ; sinon ferme champ rapide non modifié/info/swipe | drop / annulation |
     | Valorisation | tap/medium Zone B | ferme info, swipe, champ rapide non modifié ; **refusée** par un brouillon modifié (révélé) | ✓ / × |
     | Éditeur de rappel | balayage rappel (Actions) | ferme info, swipe, valuation, champ rapide non modifié ; **refusé** par un brouillon modifié (révélé) | ✓ / × |
     | `clearTransientUi` | tap dans le vide (hors des lignes, quatre espaces) ; changement d'espace | ferme info, swipe, éditeur rappel ; champ rapide **seulement s'il est non modifié** ; ni validation ni annulation | — |
     | Défilement utilisateur | `UserScrollNotification` non idle | ferme info + swipe | — |

  4. **Protection des brouillons.** Un brouillon est **modifié** lorsque son texte rogné est non vide (création) ou différent du nom d'origine rogné (renommage ; un champ prérempli n'est pas une modification, un nom entièrement effacé en est une — V4-REF-14). Un brouillon modifié n'est jamais fermé ni masqué implicitement (medium, autre création, renommage, repli d'un ancêtre, balayage, valorisation, éditeur de rappel, `clearTransientUi`, drag) : le geste concurrent est refusé et le champ est **révélé et focalisé**, sans refus silencieux ni brouillon invisible bloquant. Seule la **croix** (perte volontaire) ou la validation le ferme. Un champ **non modifié** (création vide, renommage au nom inchangé) est jetable : il se ferme et le geste s'exécute. Aucun dialogue de confirmation, aucune validation implicite, aucune persistance après fermeture de l'application (V4-REF-13-C1 ; RET-20).
  5. **Fermer puis agir :** un balayage ouvert ne consomme pas le geste suivant (il se ferme et le geste s'exécute).
  6. **Balayage d'espace :** `blocksSpaceSwipe` = drag/armement, balayage de ligne actif, panneau ouvert ou pointeur sur ligne balayable (`pointerOnSwipeable`) ; le geste de changement d'espace est porté par la **barre de navigation** (TAC-15, proposé), donc les gestes horizontaux de ligne restent libres.
  7. **Géométrie :** `TreeGeometryPolicy.holdTreeAnchor` est vrai si création/renommage ouvert, info, valorisation, éditeur de rappel, drag ou viewport réduit par le clavier → pas de recentrage pendant l'interaction (ARB-11).
  8. **Aucun Tooltip descriptif** dans l'arbre ; `Semantics` seulement.
- **Conditions :** Arbre (quatre espaces).
- **Règles et paramètres :** `clearTransientUi` ; `blocksSpaceSwipe` ; `quickDraftBlocks` (champ ouvert et modifié) ; `quickDisposable` (champ ouvert non modifié) ; `canStartDrag` ; `holdTreeAnchor` ; `infoOpenId` unique.
- **États :** instantané de session immuable (`infoOpenId`, `swipeNodeId/offset`, `quick*`, `valuation*`, `reminderTarget*`, `draggingId/pressArmed`, `tap*`, `pendingNav*`, `draftModified`, `quickRenameOriginal`).
- **Exceptions :** champ non modifié (création vide, renommage inchangé) fermable ; ouverture d'une sous-ligne par recherche/cloche (`openDetailInfo`) ferme swipe/valuation/éditeur mais n'est pas une configuration.
- **Interactions :** TAC-01…06, 08, 10, 11 ; ARB-08/11/12/13 ; NAV-01/02.
- **Applicabilité espaces :** Commun (**C**).
- **Données / persistance :** UI uniquement.
- **Critères de conformité observables :**
  - **Complet :** un seul mode dominant ; brouillon modifié intact et visible après chaque geste listé ; balayage ouvert fermé sans perdre le geste suivant ; changement d'espace ne laisse aucun état fantôme.
  - **Partiel :** protection correcte dans certains espaces seulement (voir divergence).
  - **Incorrect :** deux sous-lignes ; drag qui efface un brouillon ; balayage d'espace gagnant un balayage de ligne.
- **Références :** `tree_interaction_coordinator.dart` ; `tree_interaction_session.dart` ; `tree_geometry_policy.dart` ; V3-ARCH-03 §7-11 ; V3-STAB-01 ; `test/app/tree/tree_interaction_coordinator_test.dart`.
- **Statut décision :** Retenu. Critère « modifié » et protection du renommage modifié décidés par V4-REF-13-C1 (RET-20 ; OUV-05 résolu pour cette disposition). Divergence Actions (X3) levée en code par V4-REF-13 et V4-REF-13-C1 : même coordinateur, mêmes règles ; niveau de qualification dans le rapport V4-REF-13-C1. **V4-REF-14** : un renommage entièrement effacé est modifié (décision confirmée par **V4-REF-14-C1** ; un titre vide reste inadmissible à l'enregistrement, TAC-10) ; un brouillon modifié masqué par une actualisation ou un repli est révélé au geste suivant, jamais fermé (Biens, Stock, À acheter).

### TAC-10 — Validation / annulation inline

- **Finalité :** Valider ou abandonner une saisie dans la ligne (création/renommage rapide, valorisation, intervalle de rappel).
- **Besoin :** Commit explicite, annulation sans perte involontaire, aucun double envoi.
- **Justification :** V3-03-A-C2 §2-3 ; V3-06-D §2 ; V3-06-I §6-7 ; V3-STAB-01-C2 §8 ; V4-16 (zone tactile du ✓) ; ARCH-03 §11.
- **Comportement attendu :**
  1. **Création/renommage rapide (champ natif) :** validation par l'**action « Terminé »** du clavier (`TextInputAction.done`, `onSubmitted`) ; **pas de ✓** dans cette ligne ; annulation/fin par la **croix** en Zone C (libellé `finishEntry`). Longueur ≤ 80. Ligne commune aux quatre espaces, renommage et sœur Actions compris (`TreeQuickEntryRow`, V4-REF-13-C1).
  2. **Anti-doublon :** verrou **synchrone** `quickSaving` posé **avant** toute opération asynchrone ; `onEditingComplete` neutralisé (`() {}`) pour empêcher le `nextFocus` implicite qui rejouait la validation ; contrôles désactivés pendant l'enregistrement.
  3. **Nom vide :** aucune écriture ; le champ reste ouvert (Biens/Stock/À acheter : silencieux ; Actions : message « nom requis » — écart consigné, X12).
  4. **Succès :** un seul élément créé ; champ et clavier **fermés** ; ancre Y conservée ; pas de message de succès (le résultat visible suffit, MSG-01). **Cycle unique** (V3-06-D §2) : aucune boucle de saisie.
  5. **Échec :** le texte saisi est **restauré**, le champ reste ouvert, message explicite (nom requis / trop long / doublon de nom de bien avec emplacement en conflit / racine refusant un bien simple / emplacement système protégé / indisponible / erreur générique).
  6. **Renommage :** nom **inchangé** → fermeture sans écriture ; sinon `renameNode` ; mêmes messages d'erreur ; un renommage modifié est protégé comme un brouillon de création (TAC-09 §4 ; OUV-05 résolu par V4-REF-13-C1).
  7. **Valorisation inline et intervalle de rappel (Actions) :** contrôles **✓ / ×** : valeur **fixe en Zone B**, ✓ **à gauche** de Zone B, dans les bornes de la ligne (V4-REF-13, D09-15), × **remplaçant le `+`** en Zone C (aucun saut de taille ou de position). **Règle de géométrie :** tout contrôle doit rester **dans** le hit-test de son hôte (V4-16 : un ✓ hors des bornes envoyait le tap au corps de ligne et annulait la saisie sans `setReminderInterval`).
  8. **Croix = perte volontaire** d'un brouillon ; Échap/retour système suivent les règles de fermeture de TAC-09.
- **Conditions :** Champ rapide / édition de valorisation / éditeur d'intervalle ouvert.
- **Règles et paramètres :** `quickSaving` ; `maxLength` 80 ; géométrie ✓ à gauche de Zone B, dans le hit-test de la ligne ; ×/`+` partagent Zone C (40 dp).
- **États :** idle → saisie → saving → fermé | saisie restaurée (échec).
- **Exceptions :** `InventoryException` → message dédié ; nom inchangé en renommage ; roulette financière désactivée pendant l'enregistrement.
- **Interactions :** TAC-04 ; TAC-08 ; TAC-11 ; TAC-09 ; LIN-02 ; Engine (`createNodeAt`, `renameNode`, `updateItemValuation`, `setReminderInterval`).
- **Applicabilité espaces :** Commun (**C**) ; sœur Actions (**S**).
- **Données / persistance :** DB (via Engine).
- **Critères de conformité observables :**
  - **Complet :** une validation = un seul enregistrement, même sur double soumission IME ; échec → saisie intacte ; croix → fermeture ; ✓ tappable sur toute sa surface ; aucun saut de valeur à l'ouverture.
  - **Partiel :** champ fermé après échec ; ✓ en partie hors hit-test.
  - **Incorrect :** deux éléments créés par une soumission ; saisie perdue après échec ; focus qui saute au champ suivant.
- **Références :** `inventory_tree_screen.dart` (`_submitQuickAdd`, `_submitQuickRename`, `_QuickAddRow`) ; `actions_tree_screen.dart` (`_confirmSisterCreate`) ; V3-03-A-C2 §3 ; V3-06-D §2 ; V4-16-ajustements §2.
- **Statut décision :** Retenu.

### TAC-12 — Seuils de reconnaissance et isolation du touchSlop

- **Finalité :** Fixer en un endroit les seuils qui départagent tap, appui moyen, appui long, défilement et balayage, et interdire leur contradiction.
- **Besoin :** Éviter les gestes « morts » (zone entre deux seuils où aucun geste ne gagne) et les régressions par déplacement d'un paramètre.
- **Justification :** V3-STAB-01-C1 §3-5 (18 px vs 56 px) ; ARCH-04-C3 (slop sur le balayage) ; ARCH-03 §9 (`TreeGesturePolicy`).
- **Comportement attendu :**
  1. **Un seul seuil d'annulation du tap :** `dragTouchSlop` = 56 dp, le même que celui qui autorise défilement et appui long. Aucun seuil intermédiaire (le 18 px de V3-06-J est abandonné).
  2. **Isolation :** le touchSlop **élevé** n'enveloppe que le `LongPressDraggable` ; il n'enveloppe jamais `TreeSwipeRow` (le balayage garde le slop plateforme, plus bas), ni la roulette du champ rapide (slop plateforme local, hit-test plein de la cellule).
  3. **Durées :** 350 / 850 / 350 ms, regroupées dans `TreeGesturePolicy`, sans réglage utilisateur.
  4. **Politique, pas pixels figés :** les valeurs sont des paramètres de politique ; toute modification doit être qualifiée sur les gestes combinés (tap, triple, medium, long, balayage, scroll).
- **Conditions :** Toute ligne d'arbre et toute zone de ligne.
- **Règles et paramètres :** voir la table des paramètres gestuels.
- **États :** —
- **Exceptions :** roulettes (slop plateforme local) ; Zone B (détecteur isolé, TAC-08).
- **Interactions :** TAC-01…06 ; TAC-08 ; TAC-09.
- **Applicabilité espaces :** Commun (**C**).
- **Données / persistance :** N/A.
- **Critères de conformité observables :**
  - **Complet :** un trait de 40 dp sur une ligne produit un tap ; un trait > 56 dp défile ou balaye ; un balayage lent n'est pas capté par le drag.
  - **Incorrect :** un seuil d'annulation différent de 56 dp ; slop 56 appliqué au balayage ou à la roulette rapide.
- **Références :** `tree_gesture_policy.dart` ; V3-STAB-01-C1 ; ARCH-04-C3 ; `test/app/tree/tree_gesture_and_geometry_test.dart`.
- **Statut décision :** Retenu (subdivise TAC-01/03/05).
### TAC-13 — Panneau de balayage : présentation et engagement

- **Finalité :** Définir le composant unique de balayage de ligne, commun aux quatre espaces.
- **Besoin :** Une présentation stable (la ligne ne bouge pas) et un engagement explicite (aucune exécution accidentelle).
- **Justification :** V3-06-H §1 ; V3-06-I §1,5 ; V4-UX-01-C1 §2 (fond de ligne transparent) ; ARCH-03 §13 (un seul moteur gestuel).
- **Comportement attendu :** `TreeSwipeRow` unique (pas de `Dismissible`/`Slidable`) ; panneau en overlay (`ClipRect` + `OverflowBox`), `chipFill`, slots de 44 dp à icône seule de 20 dp ; extent = `n × 44` ; la ligne est transparente (les surfaces hiérarchiques CHR-02 restent visibles) ; **clic explicite obligatoire** sur un slot ; seuil d'ouverture 50 % ; `Semantics` par slot (étiquette, rôle bouton, activé) ; l'icône d'un slot « objectif courant » est signalée (couleur d'accent de chrome).
- **Conditions :** Ligne balayable (TAC-05/06).
- **Règles et paramètres :** `swipeActionSlot` 44 dp ; `chipFill` d'harmonie ; coins d'ink 8.
- **États :** fermé / en cours / ouvert.
- **Exceptions :** Actions : 3 slots LTR seulement (feuilles).
- **Interactions :** TAC-05/06/09 ; CHR-02 (transparence) ; CHR-03 (`chipFill`).
- **Applicabilité espaces :** Commun (**C**), contenu spécialisé.
- **Données / persistance :** N/A.
- **Critères de conformité observables :** **Complet :** surfaces de zone visibles à travers les lignes balayables ; ligne immobile ; slot actif lisible. **Incorrect :** fond de ligne opaque masquant les territoires (régression V4-UX-01-C1) ; seconde implémentation de panneau.
- **Références :** `tree_swipe_row.dart` ; V3-06-I ; V4-UX-01-C1.
- **Statut décision :** Retenu (subdivise TAC-05/06).
### TAC-14 — Retrait et suppression exclusivement au balayage

- **Finalité :** Un seul point d'entrée pour retirer de l'inventaire ou supprimer.
- **Besoin :** Éviter les parcours dupliqués (fiche + balayage).
- **Justification :** V4-15-C2 §1-2 ; V4-16-ajustements §3 ; V3-06-I §5.
- **Comportement attendu :** **Retirer de l'inventaire** (motif + confirmation + historique) et **Supprimer** (`deleteNodePermanently`, refus de la racine et d'un nœud non vide) n'existent **plus sur les fiches** ; ils sont au **balayage LTR** (TAC-05). Restent sur la fiche : Biens emplacement → *Transformer en contenant* ; Stock produit → *Mouvements de stock* ; À acheter besoin → *Acheter*, *Abandonner*. Actions : retrait via le balayage dédié des feuilles. Protections métier, motifs, historique inchangés ; **Retirer ≠ Abandonner ≠ Supprimer** (libellés toujours distincts).
- **Conditions :** Nœud non protégé.
- **Règles et paramètres :** matrice LTR de TAC-05.
- **États :** —
- **Exceptions :** racines permanentes (aucun balayage).
- **Interactions :** TAC-05 ; RET-05 ; FIC-01 ; BIE-01 ; ACH-04.
- **Applicabilité espaces :** Biens, Stock, À acheter (**A**) ; Actions (**S**).
- **Données / persistance :** Engine.
- **Critères de conformité observables :** **Complet :** aucun bouton Retirer/Supprimer sur les fiches Biens/Stock/À acheter ; balayage conforme. **Incorrect :** double accès ; Supprimer sans protection.
- **Références :** V4-15-C2 ; V4-16-ajustements.
- **Statut décision :** Retenu (décision de centralisation).
### TAC-15 — Balayage d'espace (barre de navigation)

- **Finalité :** Passer d'un espace à l'autre d'un geste.
- **Besoin :** Navigation rapide sans conflit avec les balayages de ligne.
- **Justification :** V3-03-B §10 ; ARCH-01 §5 ; V3 §8 (« balayage horizontal déjà utilisé pour changer d'espace »).
- **Comportement attendu :** le geste est capté **sur la barre de navigation inférieure uniquement** (`GestureDetector` translucide autour de `NavigationBar`) ; fin de geste à vitesse ≥ **280 px/s** : gauche → espace suivant, droite → précédent, **rotation cyclique** des cinq espaces (NAV-01) ; ignoré si le geste commence à ≤ **28 dp** d'un bord (retour système prédictif) ; ignoré si un arbre ou l'écran Actions `blocksSpaceSwipe` ; au changement, `clearTransientUi` de l'espace quitté ; entrée dans Actions : `reloadActionsOnly`. Le corps de l'arbre garde les gestes horizontaux de ligne.
- **Conditions :** Shell ; aucun balayage/drag/panneau actif.
- **Règles et paramètres :** 280 px/s ; garde 28 dp.
- **États :** index d'espace.
- **Exceptions :** geste débuté sur un bord.
- **Interactions :** NAV-01/02 ; TAC-09 ; TAC-05.
- **Applicabilité espaces :** Les cinq (**C**), conséquence de NAV-01.
- **Données / persistance :** UI.
- **Critères de conformité observables :** **Complet :** balayage sur la barre change d'espace en boucle ; balayage de ligne jamais capté comme changement d'espace. **Incorrect :** changement d'espace par balayage dans le corps de l'arbre.
- **Références :** `main_navigation_screen.dart` (`_onSwipeStart/_onSwipeEnd/_swipeSpace`).
- **Statut décision :** Retenu — le qualificatif « barre inférieure seulement » suit le code (**[C]**) ; l'extrait V3 le marquait « à vérifier ».


# 5–8. Espaces Biens, Stock, À acheter, Actions

### BIE-01 — Responsabilité Biens

- **Finalité :** Possessions et structure.
- **Besoin :** Mémoire matérielle.
- **Justification :** V3 B.
- **Comportement attendu :** Emplacements, biens, contenants, valeurs, objectifs, docs/photos, historique de retrait. Voir aussi **BIE-08** (pas de bien simple sous la racine).
- **Conditions :** `space=goods`.
- **Règles et paramètres :** Unicité noms item/container.
- **États :** —
- **Exceptions :** —
- **Interactions :** Actions ; rappels via actions ; BIE-08.
- **Applicabilité espaces :** Biens
- **Données / persistance :** nodes + médias
- **Critères de conformité observables :** Parcours CRUD.
- **Références :** `Inventory-v3.md` ; ACT-03
- **Statut décision :** Retenu

### BIE-02 — Valorisation

- **Finalité :** Prix ou cœurs, ou absence volontaire.
- **Besoin :** Estimer patrimoine / attachement sans forcer une valeur.
- **Justification :** V1 (dev-17 : aucune ≠ 0 $) ; V2 UX-CORR-05 ; V3 ; V4-05-C4.
- **Comportement attendu :** Modes **exclusifs** : financière (cents CAD) **ou** sentimentale (1–5) **ou absente** (`valuation == null`). Changer de mode efface l’ancienne. **`aucune` ≠ `0 $`**. Totaux sous-arbre : descendants actifs, `cents × quantité` ; **exclut** sentimentales/retirés ; Zone B = valeur propre. Montant = estimation manuelle de revente actuelle (ni prix d’achat ni marché). Gestes d’édition : **TAC-08** (medium $ ; tap cycle ♥ + medium brouillon). Indicateur ♥ : `SentimentalHeartIndicator` — remplissage bas→haut, 4 traits gauche (niveaux 2–5), niveau 5 plein ; couleur `sentimentalHeart`. Roulette $ : cran **5 $**, plafond **100 000 $** ; hors-cran legacy conservé jusqu’au premier geste (fiche).
- **Conditions :** Items Biens.
- **Règles et paramètres :** Zone B ; overflow int64 contrôlé.
- **États :** none / financial / sentimental
- **Exceptions :** Libellé « Sans valeur financière » vs vide : V1 **incertain** ; minimal = ne pas inventer `0 $`.
- **Sauvegarde et restauration :** les quatre états — aucune, 0 $, montant positif, sentimentale — sont restitués **à l'identique** (SAU-02, V4.1-REF-22). Seules les sauvegardes V1 (données de schéma 1), où 0 $ était le défaut de création antérieur à dev-17, voient leur 0 $ financier lu comme « aucune » (`RET-43`).
- **Interactions :** TAC-08 ; ACH-03 (D06) ; recherche ; SAU-02.
- **Applicabilité espaces :** Biens
- **Données / persistance :** valuation
- **Critères de conformité observables :**
  - **Complet :** exclusive ; aucune ≠ 0 $ ; ♥ cycle/tap ; totaux $ sans sentimental ; 0 $ explicite conservé après export puis restauration.
  - **Incorrect :** forcer 0 $ ; convertir sentimental en $ ; effacer un 0 $ explicite à la restauration d'une sauvegarde postérieure à V1.
- **Références :** V1 ; UX-CORR-05 ; V4-07-C1 ; V4-16-ajust
- **Statut décision :** Retenu — E6

### BIE-03 — Objectifs bien

- **Finalité :** Lier au bien une intention structurelle Vendre, Donner ou Réparer, et la retrouver comme Action.
- **Besoin :** Changer d’objectif sans perdre ce qui a été ajouté à l’Action, et sans la recréer.
- **Justification :** Contrats §3.4 pour la création, l’anti-doublon et le retrait manuel. **V4-13** remplace, pour le seul changement d’objectif, la suppression suivie d’une création. **V4-REF-06-C2** retient cette décision comme norme fonctionnelle. Le texte du contrat qui décrit encore une suppression puis une création est une dette éditoriale (**Q7**), non un arbitrage de produit ouvert. **Q2** est donc résolu sur le fond.
- **Comportement attendu :**
  1. **Aucun → Vendre, Donner ou Réparer.** Création d’une action d’origine correspondante, sans rappel. Anti-doublon sur le couple bien + origine. Indicateur de fiche non consultée posé.
  2. **Objectif inchangé.** Aucune écriture. Pas de duplication. Pas de recréation si l’action d’origine a été retirée à la main.
  3. **Changement d’objectif** (Vendre, Donner, Réparer entre eux). Actualisation de l’action existante :
     - même identifiant ;
     - même bien associé ;
     - origine mise à jour vers le nouvel objectif ;
     - précisions (notes) conservées ;
     - rappel et paramètres temporels conservés, parce que la ligne d’action n’est pas supprimée — c’est le défaut que V4-13 corrigeait (perte du rappel lié) ;
     - titre réécrit au libellé du nouvel objectif (V4-13 : titre et origine mis à jour).
  4. **Titre personnalisé.** Savoir si un titre modifié par l’utilisateur doit survivre au changement d’objectif n’est pas tranché (**OUV-08**). La norme établie reste la réécriture au libellé d’objectif. Conserver le titre personnalisé serait une autre décision.
  5. **Passage à Aucun.** Retrait de l’action d’origine objectif et, en cascade, de son rappel. Les actions manuelles restent.
  6. **Retrait manuel** de l’action d’origine. L’objectif du bien est conservé. Aucune recréation automatique, y compris si l’objectif est enregistré de nouveau à l’identique.
  7. **Actions manuelles.** Jamais modifiées, retirées ou fusionnées par un changement d’objectif.
  8. **Modifications autorisées par ailleurs.** L’utilisateur peut modifier les précisions et le rappel de cette action (**FIC-04**, **OBJ-03**). Le balayage « Créer une action » crée une action manuelle et ne change pas l’objectif. Le bouton « Ajouter une action » de la fiche Bien est retiré (**RET-05**). Annuler la fiche Bien n’écrit rien.
- **Conditions :** Bien de l’espace Biens. Validation par enregistrement de la fiche ou par balayage d’objectif.
- **Règles et paramètres :** Une action d’origine objectif par bien. Les origines manuelles sont un autre ensemble.
- **États :** Aucun / Vendre / Donner / Réparer.
- **Exceptions :** Deux origines objectif en conflit : les résoudre sans laisser deux actions d’objectif. Le traitement exact d’un conflit déjà présent en base n’est pas davantage spécifié ici.
- **Interactions :** REL-02 ; ACT-01 ; DON-06 ; INV-03 ; RAP-10 (cascade à Aucun) ; FIC-04
- **Applicabilité espaces :** Biens, et projection Actions
- **Données / persistance :** Objectif du bien ; action (identifiant stable au changement) ; rappel seulement en cascade lors du passage à Aucun ou du retrait de l’action.
- **Critères de conformité observables :**
  - **Complet :** après Vendre puis Donner, la même action porte l’origine Donner, les mêmes précisions, le même rappel s’il existait, et le titre « Donner » ; une action manuelle du même bien est intacte ; Aucun retire l’action d’objectif et son rappel ; supprimer cette action à la main laisse l’objectif du bien et ne la recrée pas.
  - **Incorrect :** supprimer puis recréer l’action au changement, ce qui changerait l’identifiant et perdrait précisions ou rappel.
  - **Ouvert :** un titre saisi par l’utilisateur et différent du libellé d’objectif (**OUV-08**).
- **Références :** V4-13 ; contrats §3.4 (création, anti-doublon, retrait manuel encore valables ; suppression-puis-création au changement = texte remplacé)
- **Statut décision :** Exigence approuvée (V4-13, consolidée C2). **Q2** résolu. **OUV-08** ouvert.
- **Implémentation :** la synchronisation dans le moteur met à jour la ligne en place et réécrit le titre au libellé d’objectif. Trace technique, non obligation de conserver ce nom de méthode.
- **Qualification :** V4-13 : tests du moteur (même identifiant, notes conservées, titre réécrit, action manuelle intacte, pas de recréation après retrait), analyse, installation `2.0.0+6139`. Le test cité ne contient pas d’assertion sur les champs du rappel ; la conservation du rappel est la finalité déclarée de l’actualisation en place et la conséquence de ne pas supprimer la ligne. Le rapport V4-13 conclut à une réception utilisateur sur le scénario doigt décrit. C2 ne requalifie pas ce parcours.


### BIE-04 — Création Biens

- **Finalité :** Ajouter des éléments.
- **Besoin :** Progressivité.
- **Justification :** V3.
- **Comportement attendu :** Triple clic rapide ; `+` ligne → fiche ; sélecteur position.
- **Conditions :** —
- **Règles et paramètres :** Indicateur selon matrice poseurs.
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Biens
- **Données / persistance :** nodes
- **Critères de conformité observables :** Nœud visible.
- **Références :** V3 ; ACT-02 poseurs
- **Statut décision :** Retenu

### STO-01 — Responsabilité Stock

- **Finalité :** Consommables et niveaux.
- **Besoin :** Disponibilité proportionnelle, pas de stock comptable.
- **Justification :** V2 M2.1-C (4 niveaux) **enrichi** par V4-04-C2 (cinq niveaux) ; V3.
- **Comportement attendu :** Cinq niveaux stockés en quarts **4/3/2/1/0**, libellés d’affichage **`1` · `3/4` · `2/4` · `1/4` · `0`** (V4-04-C2 — homogènes ; `½`/`¼` = parse legacy seulement). Cycle `next` ; zéro **conservé** ; pas de conversions d’unités. `stock_reference` facultatif fiche. Ledger `stock_movements` ; supply/consume non exposés UI.
- **Conditions :** `space=stock` produits.
- **Règles et paramètres :** Remplace les quatre niveaux M2.1-C (RET-12).
- **États :** 5 niveaux
- **Exceptions :** Artefacts `stock_unit='niveau'` / `unit_cost_cents` NULL.
- **Interactions :** ACH-03 (créer à 1 ou conserver/remettre à 1).
- **Applicabilité espaces :** Stock
- **Données / persistance :** quantity/level + movements
- **Critères de conformité observables :**
  - **Complet :** libellés `3/4`/`2/4`/`1/4` ; cinq crans ; pas de fusion auto.
  - **Incorrect :** n’afficher que ¾/½/¼ comme glyphes uniques si la norme d’affichage est fractionnelle homogène ; quatre niveaux sans `3/4`.
- **Références :** V4-04-C2 ; `stock_quantity.dart`
- **Statut décision :** Retenu — E7 **corrigé**

### STO-02 — Pas de rappel Stock configurable

- **Finalité :** Éviter une double grammaire.
- **Besoin :** Intentions → Actions.
- **Justification :** V4-05-C6.
- **Comportement attendu :** `reminderEligible=false` ; pas de config nœud.
- **Conditions :** Toujours.
- **Règles et paramètres :** Legacy `node_id` non planifiable.
- **États :** —
- **Exceptions :** Mentions blueprint Partie II = dette documentaire (A1).
- **Interactions :** RAP Actions.
- **Applicabilité espaces :** Stock (et nœuds matériels)
- **Données / persistance :** legacy possible
- **Critères de conformité observables :** Aucune UI rappel nœud.
- **Références :** V4-05-C6
- **Statut décision :** Retenu (retrait rappel nœud)

### ACH-01 — Responsabilité À acheter

- **Finalité :** Besoins d’achat.
- **Besoin :** Suivre les manques.
- **Justification :** V3.
- **Comportement attendu :** Besoins, quantités, acquisition Biens/Stock, abandon ; RTL Acquérir vers Biens / Acquérir vers Stock (V4-REF-16, TAC-06) ; abandon depuis la fiche du besoin.
- **Conditions :** `space=to_buy`.
- **Règles et paramètres :** Acquisition/abandon : rappel besoin legacy supprimé si présent.
- **États :** —
- **Exceptions :** —
- **Interactions :** Purchase flow.
- **Applicabilité espaces :** À acheter
- **Données / persistance :** nodes + events
- **Critères de conformité observables :** Acquisition crée/lie destination.
- **Références :** V3 ; contrats §4.8
- **Statut décision :** Retenu

### ACH-02 — Identité des branches À acheter

- **Finalité :** Renvoyer, depuis le domaine Achats, à la conservation de l’information structurelle.
- **Besoin :** Une seule définition pour l’ouverture des emplacements d’À acheter.
- **Justification :** V4-08-C2 (icon-only, remplacé) ; **V4-REF-06-C2**.
- **Comportement attendu :** Identique à **ARB-06** pour À acheter : titre, icône et compteur applicable restent visibles à l’ouverture. Les besoins restent des lignes complètes. Les autres règles de visibilité d’À acheter (acquisition, abandon, rappel de besoin hérité) sont inchangées (**ACH-01**, **ACH-03**, **ACH-04**).
- **Conditions :** Espace À acheter.
- **Règles et paramètres :** Voir ARB-06. Pas de seconde définition.
- **États :** —
- **Exceptions :** —
- **Interactions :** ARB-05 ; ARB-06 ; ARB-18
- **Applicabilité espaces :** À acheter
- **Données / persistance :** Présentation
- **Critères de conformité observables :** Voir ARB-06.
- **Références :** V4-REF-06-C2 ; RET-18
- **Statut décision :** Exigence approuvée (C2). **Q1** résolu.
- **Implémentation :** `toBuyIconOnly` retiré par **V4-REF-14** (voir **ARB-06**). Divergence levée.
- **Qualification :** voir **ARB-06** (test automatisé ; observé sur appareil, 14204). Réception utilisateur non réalisée.


### ACT-01 — Projection dérivée

- **Finalité :** Montrer les intentions dans le contexte matériel.
- **Besoin :** Sans 4ᵉ `space` SQL.
- **Justification :** ACT-02.
- **Comportement attendu :** Feuilles sous parent du bien ; emplacements visibles ; biens hors rôle masqués.
- **Conditions :** Onglet Actions.
- **Règles et paramètres :** Pas de copie intégrale Biens ; « À classer » vide masqué.
- **États :** —
- **Exceptions :** —
- **Interactions :** DON-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** Lecture Biens+actions
- **Critères de conformité observables :** Projection cohérente après mutations Biens.
- **Références :** contrats §3.2
- **Statut décision :** Retenu

### ACT-02 — FAB / fiche création Action

- **Finalité :** Créer une action (libre ou préassociée).
- **Besoin :** Parcours principal Actions.
- **Justification :** ACT-06 ; contrats §3.3.
- **Comportement attendu :** FAB `+` (y compris espace vide) → fiche ; titre **vide** (jamais prérempli du nom du bien) ; association **obligatoire à la validation** ; sélecteur plein Inventaire (FIC-02) ; mode création bien via `+` ; `createAction` / `createActionWithNewSimpleGoods` transactionnel (échec → rollback) ; pas de `+` ligne/chemin branches ; pas de création d’emplacement depuis Actions ; édition = bien **lecture seule**.
- **Conditions :** Actions.
- **Règles et paramètres :** `awaitingSheetConsultation` selon poseurs DON-06.
- **États :** —
- **Exceptions :** —
- **Interactions :** FIC-02 ; LIN-02 ; DON-05 ; ACT-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** actions (+ bien éventuel)
- **Critères de conformité observables :**
  - **Complet :** FAB crée ; titre vide ; association à la validation ; rollback si doublon.
  - **Incorrect :** préremplir titre ; `+` branche ; changer le bien en édition.
- **Références :** ACT-06 ; ACT-05
- **Statut décision :** Retenu — E4

### ACT-03 — Balayage Biens → Créer une action

- **Finalité :** Créer depuis une possession.
- **Besoin :** Raccourci.
- **Justification :** ACT-06.
- **Comportement attendu :** Cran LTR préassocie le bien ; ne change pas l’objectif.
- **Conditions :** Item/container Biens.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Fiche Action.
- **Applicabilité espaces :** Biens → Actions
- **Données / persistance :** actions
- **Critères de conformité observables :** Fiche préremplie cible.
- **Références :** contrats §3.3
- **Statut décision :** Retenu

### ACT-04 — Sœur triple clic

- **Finalité :** Ajouter une intention sur le même bien.
- **Besoin :** Rapidité.
- **Justification :** ACT-06 ; R3.
- **Comportement attendu :** Triple clic **sur une action** → champ titre **vide** → validation ; même `target_node_id` ; **pas** de roulette ni préremplissage ; pose indicateur (`awaitingSheetConsultation`) ; triple clic emplacement Actions = reset sans création.
- **Conditions :** Action leaf.
- **Règles et paramètres :** Contrats §3.2 « écarté saisie sœur » **supersédé** par §3.3/R3/ACT-06 (saisie inline retenue — dette doc §3.2).
- **États :** —
- **Exceptions :** —
- **Interactions :** Quick create.
- **Applicabilité espaces :** Actions
- **Données / persistance :** actions
- **Critères de conformité observables :** Nouvelle feuille.
- **Références :** ACT-06
- **Statut décision :** Retenu

### ACT-05 — Pas de drag Actions

- **Finalité :** Éviter le conflit avec la consultation.
- **Besoin :** Stabilité.
- **Justification :** UX-04 / C7.
- **Comportement attendu :** Pas de `LongPressDraggable` ; pas de `pressArmed`.
- **Conditions :** Actions.
- **Règles et paramètres :** Organisation via Biens.
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Actions
- **Données / persistance :** N/A
- **Critères de conformité observables :** Scroll libre ; medium info fiable.
- **Références :** UX-04
- **Statut décision :** Retenu (retrait drag)

### ACT-06 — Révélation et compactage dans Actions

- **Finalité :** Garder lisible la projection des intentions.
- **Besoin :** Voir les actions sans déployer toute la hiérarchie matérielle, et pouvoir l’inspecter.
- **Justification :** V4-11. Le compactage lui-même est le mécanisme transversal **ARB-05** / **ARB-16**. Cette entrée conserve ce qui est propre à Actions.
- **Comportement attendu :** Les feuilles d’action sont repliées par défaut. Les chaînes d’emplacements éligibles sont compactées. La révélation d’une feuille est indépendante du compactage des emplacements (**ARB-17**). Ouvrir un emplacement dans cette projection conserve son identité (**ARB-06**).
- **Conditions :** Espace Actions.
- **Règles et paramètres :** Voir ARB-16, points 1 et 6 pour la particularité « actions hébergées ».
- **États :** feuilles masquées / feuilles révélées ; chaîne condensée / segment révélé.
- **Exceptions :** Pas de `+`, de balayage ni de déplacement sur un chemin.
- **Interactions :** ARB-05 ; ARB-16 ; ARB-17 ; ACT-07
- **Applicabilité espaces :** Actions
- **Données / persistance :** Présentation
- **Critères de conformité observables :**
  - **Complet :** feuilles masquées au chargement ; chemin sur les emplacements éligibles ; révéler des actions ne décompacte pas les emplacements à leur place ; titres conservés.
  - **Incorrect :** traiter la révélation des feuilles comme le compactage des emplacements.
- **Références :** V4-11-C1 ; ARB-05
- **Statut décision :** Particularité Actions retenue. Le compactage n’est plus exclusif à cet espace (**RET-19**).
- **Implémentation :** présente dans l’écran Actions.
- **Qualification :** examinée avec V4-11 et la lecture C1. Non requalifiée en C2.

### ACT-07 — Commandes de ligne Actions

- **Finalité :** Agir sur les intentions.
- **Besoin :** Rename / delete / rappel sur feuilles.
- **Justification :** ACT / RAP.
- **Comportement attendu :** Swipe leaves ; **pas** `+` branches ; **pas** swipe branches ; info branch sans crayon (`showEditButton: false`) ; Zone C réserve vide sur branches.
- **Conditions :** Leaves vs branches.
- **Règles et paramètres :** `+` branch volontairement retiré (RET-03).
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP activate.
- **Applicabilité espaces :** Actions
- **Données / persistance :** —
- **Critères de conformité observables :** Leaves swipeables ; branches sans `+`.
- **Références :** ACT-02 retraits ; UX-04
- **Statut décision :** Retenu

---

# 9. Relations et communications entre espaces

### REL-01 — Biens → Actions (création)

- **Finalité :** Ouvrir une intention depuis un bien.
- **Besoin :** Continuité.
- **Justification :** ACT-06.
- **Comportement attendu :** Balayage « Créer une action ».
- **Conditions :** Item Biens.
- **Règles et paramètres :** Préassociation `target_node_id`.
- **États :** —
- **Exceptions :** —
- **Interactions :** ACT-03
- **Applicabilité espaces :** Biens → Actions
- **Données / persistance :** —
- **Critères de conformité observables :** Fiche ouverte.
- **Références :** contrats §3.3
- **Statut décision :** Retenu

### REL-02 — Objectifs → Actions
- **Finalité :** Synchroniser Actions d’origine objectif avec l’objectif Bien.
- **Besoin :** Une intention structurelle ↔ une action traçable.
- **Justification :** §3.4 + **V4-13**.
- **Comportement attendu :** Identique à **BIE-03**. Après enregistrement du bien, la projection Actions montre l’action actualisée. **OUV-08** demeure pour le titre personnalisé.
- **Conditions :** Changement d’objectif validé (fiche ou balayage).
- **Règles et paramètres :** Anti-doublon `origin` ; in-place sur changement.
- **États :** —
- **Exceptions :** —
- **Interactions :** BIE-03 ; ACT-01 ; RAP (cascade)
- **Applicabilité espaces :** Biens / Actions
- **Données / persistance :** actions (+ cascade reminders)
- **Critères de conformité observables :** Voir BIE-03 ; sous-ligne/fiche Actions reflètent le nouvel objectif.
- **Références :** V4-13 ; contrats §3.4
- **Statut décision :** Retenu — norme V4-13 consolidée en C2. **Q2** résolu. **OUV-08** ouvert. La mention « réceptionné » ne dépasse pas ce que le rapport V4-13 déclare ; C2 ne l’a pas revérifiée.


### REL-03 — Actions → Biens (identité)

- **Finalité :** Suivre renommage / déplacement.
- **Besoin :** Cohérence.
- **Justification :** §3.2.
- **Comportement attendu :** Projection via `target_node_id` ; pas de lien par homonymie.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** DON-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** —
- **Critères de conformité observables :** Sous-ligne nom à jour.
- **Références :** contrats
- **Statut décision :** Retenu

### REL-04 — À acheter → Biens / Stock

- **Finalité :** Acquérir.
- **Besoin :** Combler un besoin.
- **Justification :** V3.
- **Comportement attendu :** Parcours acquisition ; options de destination.
- **Conditions :** Need.
- **Règles et paramètres :** Supprime rappel besoin legacy.
- **États :** —
- **Exceptions :** —
- **Interactions :** ACH-01
- **Applicabilité espaces :** Achats → Biens/Stock
- **Données / persistance :** nodes
- **Critères de conformité observables :** Besoin retiré ; destination créée ou liée.
- **Références :** V3 ; §4.8
- **Statut décision :** Retenu

### REL-05 — Cloche transversale

- **Finalité :** Attention multi-espaces.
- **Besoin :** Consulter les dus.
- **Justification :** RAP-04 ; contrats §10.1.
- **Comportement attendu :** La cloche est dans la barre des quatre espaces. La définition unique de la visibilité, de la pastille, de l’acquittement et des libellés est **RAP-04**. Vu et Consulter sont les commandes de la bulle. Reporter dans l’application reste **Q5**.
- **Conditions :** Ensemble d’attention défini par RAP-04.
- **Règles et paramètres :** Pastille = nombre d’entrées de cet ensemble ; absente si zéro. Pas de seconde règle de membership ici.
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP-*
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** `acknowledged_occurrence_at`
- **Critères de conformité observables :** Entrées = ensemble d’attention ; pastille chiffre = longueur liste.
- **Références :** contrats §10.1 ; `main_navigation_screen` Badge
- **Statut décision :** Retenu — aligné RAP-04 / E9

---

# 10. Fiches, formulaires, sélecteurs et roulettes

### FIC-01 — Fiches création / édition

- **Finalité :** Saisie complète.
- **Besoin :** Enrichissement.
- **Justification :** V3/V4.
- **Comportement attendu :** Formulaires par type ; validation Engine ; progressivité des champs.
  1. **Validation sans modification effective (décision A1, V4-REF-15-C1).** Dans les fiches de modification des quatre espaces, valider sans avoir modifié aucune valeur ferme la fiche **sans écriture** : ni horodatage, ni historique, ni relation, ni configuration temporelle, ni programmation, ni mouvement de stock, ni synchronisation d’objectif, ni document ne sont réécrits. Une valeur modifiée puis rétablie, ou plusieurs valeurs toutes rétablies, ne constituent pas une modification. La détection compare les **valeurs effectives** (texte rogné, montant ou nombre interprété, sélection), non l’interaction avec un champ. Les effets de consultation propres à l’ouverture (acquittement du rappel, indicateur de fiche non consultée) sont conservés. Une création valide n’est jamais empêchée.
  2. **Validation d’un seul tenant.** Ce que la fiche enregistre (champs, niveau Stock, rappel d’une Action, documents d’un Bien) est validé dans une seule transaction du moteur ; un échec ne laisse ni création ni modification partielle et la fiche conserve la saisie.
  3. **Fiche Bien préservée (décision A3, V4-REF-15-C1).** Champs, commandes et présentation de la fiche Bien sont conservés à l’identique ; les informations d’achat non exposées restent non exposées (**INV-05**, **RET-15**). Aucune reconnaissance, extraction ni interprétation documentaire (**REP-04**).
- **Conditions :** Via `+` / FAB / menu.
- **Règles et paramètres :** Indicateur non posé si fiche présentée. Le dialogue d’abandon et la fermeture sans écriture reposent sur la même détection des modifications.
- **États :** —
- **Exceptions :** —
- **Interactions :** Poseurs DON-06 ; FIC-04 ; BIE-06 ; TAC-10.6 (même principe sur les renommages rapides)
- **Applicabilité espaces :** Selon espace
- **Données / persistance :** DB
- **Critères de conformité observables :** Enregistrement OK / erreur. Fiche validée sans modification effective : fermée, aucune donnée ni horodatage changé.
- **Références :** V3 ; ACT ; V4-REF-15 ; V4-REF-15-C1
- **Statut décision :** Retenu. Points 1 et 3 décidés par **V4-REF-15-C1** (A1, A3).
- **Implémentation :** **V4-REF-15-C1.** Fiche Action : `_dirty` (titre affiché rogné, précisions sérialisées, brouillon de rappel) ; fiche des Biens, Stock et À acheter : `_hasChanges`, qui interprète référence, prix cible et montant. Testé dans les quatre espaces (mutations détectées) ; non observé sur appareil.

### FIC-02 — Sélecteur hiérarchique pas-à-pas

- **Finalité :** Choisir parent / cible.
- **Besoin :** Remplacer le dropdown.
- **Justification :** V4-17 ; **ACT-06** amende le `+` cible Action (E4).
- **Comportement attendu :**
  - UI partagée `InventoryHierarchyStepSelector` / `InventoryParentField` ; surface ~**80 dp** ; commandes **`+` · ↑ · ↓** ; **pas** de scroll interne de roulette position ; dropdown / `compactRoulette` position **retirés**.
  - **Position** (fiches Biens/Stock/À acheter / acquisition) : `+` = **créer un emplacement** ; flèches DFS précédent/suivant ; limites = flèches désactivées.
  - **Présélection prédictive** (fiches de création Biens/Stock sans parent contextuel, acquisition ; V4-REF-19, ENV-04) : le champ Position ne présente que des emplacements réels ; d'après le nom, le meilleur emplacement adapté est présélectionné tant que l'utilisateur n'a pas choisi, et jusqu'à trois emplacements adaptés sont proposés sous le sélecteur. Les destinations virtuelles sont retirées (**RET-28**).
  - **Cible bien — fiche Action** : `+` = **bascule mode nom** (« Nouveau bien », nom seul) — **pas** création d’emplacement ; retour mode sélection **sans** perdre intention/précisions ; profondeurs relatives au contexte ; **édition** = bien associé **lecture seule**.
  - Titre d’action **jamais** prérempli du nom du bien (ACT-06 — **supersède** « sync titre miroir » V4-17).
  - Création rapide roulette biens depuis emplacement Actions : **retirée** (ACT-06 / RET-04 — E5).
- **Conditions :** Fiches position / cible Action.
- **Règles et paramètres :** Différence `+` position vs `+` cible = **particularité justifiée** (métier), pas dette.
- **États :** mode sélection / mode création (cible Action)
- **Exceptions :** —
- **Interactions :** ACT-02/06 ; Parent field ; DON-05
- **Applicabilité espaces :** Biens/Stock/Achats/Actions (cible)
- **Données / persistance :** N/A
- **Critères de conformité observables :**
  - **Complet :** `+` position crée emplacement ; `+` Action ouvre champ nom ; titre action vide à l’ouverture.
  - **Incorrect :** créer un emplacement depuis le `+` cible Action ; préremplir le titre avec le nom du bien.
- **Références :** V4-17 ; ACT-06 ; E4/E5 extract V4
- **Statut décision :** Retenu — E4/E5 **corrigés**

### FIC-03 — Roulettes métier

- **Finalité :** Valeurs numériques.
- **Besoin :** Saisie dense.
- **Justification :** V3/V4.
- **Comportement attendu :** Finance, stock, durée rappel 1–90 j, snooze minutes.
- **Conditions :** Édition inline / fiche.
- **Règles et paramètres :** `InventoryCompactRoulette`.
- **États :** —
- **Exceptions :** —
- **Interactions :** TAC-08
- **Applicabilité espaces :** Selon champ
- **Données / persistance :** DB
- **Critères de conformité observables :** Valeur commitée.
- **Références :** V4-RAP-01 ; V4-17
- **Statut décision :** Retenu

### FIC-04 — Fiche Action — activation et configuration du rappel

- **Finalité :** Activer et configurer entièrement un rappel depuis la fiche, à la création comme à la modification.
- **Besoin :** Régler la mémoire périodique sans devoir d’abord l’activer dans l’arborescence.
- **Justification :** V4-RAP-01 (roulette 1..90, heure, validation et annulation) ; V4-05-C5 (champs temporels lorsque un rappel existe) ; **V4-REF-06-C2**, qui étend la fiche à l’activation elle-même. Le balayage (**RAP-06**) et la roulette de ligne (**TAC-07**) restent les parcours rapides (**IDN-04**). **Q4** est tranché : la fiche ne dépend plus d’une activation préalable.
- **Comportement attendu :**
  1. **Activation dans la fiche.** À la création et à la modification, l’utilisateur peut activer un rappel sans balayage préalable. Tant qu’il ne choisit pas d’autres valeurs, les défauts établis s’appliquent : intervalle **7** jours, heure **08:00** locale (**RAP-01**, **RAP-09**). Créer une action n’active pas un rappel tout seul.
  2. **Fréquence.** Roulette de **1 à 90** jours inclus. Une valeur historique supérieure à 90 reste lisible et n’est pas réduite silencieusement ; elle est remplacée seulement si l’utilisateur valide une nouvelle valeur dans la plage (V4-RAP-01). Le cycle prédéfini 1→3→7→14→30 est une disposition remplacée : il ne revient pas (**FIC-05**, **RET** implicite déjà portée par l’abandon d’usage ; C2 interdit de le réintroduire).
  3. **Heure et minute.** Deux choix, heures 00..23 et minutes 00..59. Défaut 08:00.
  4. **Validation et annulation.** La validation inscrit la fréquence, l’heure et la minute et aligne la prochaine occurrence. L’annulation, ou la fermeture qui abandonne l’édition en cours, ne modifie ni l’intervalle ni l’heure déjà enregistrés, et ne retire pas le rappel (§8). Même discipline que la roulette inline : le brouillon n’est pas validé par un toucher extérieur involontaire. Une validation sans modification effective n’écrit rien (**FIC-01** §1) : si la configuration initiale est rétablie exactement, le rappel, son identité et ses états temporels (ancre, report, acquittement) sont conservés.
  5. **Prochaine occurrence.** Première échéance = premier matin de l’heure choisie, strictement après l’ancre plus l’intervalle complet. Changer l’intervalle pose une nouvelle ancre et recalcule. Pas de rattrapage en rafale (**RAP-09**).
  6. **Conservation.** Modifier le titre, les précisions ou le bien associé ne réinitialise pas la fréquence, l’heure, l’ancre, le report ni l’acquittement. Le changement d’objectif d’un bien conserve le rappel de l’action d’origine (**BIE-03**).
  7. **Récurrence et restitution.** Un rappel activé se retrouve sur la ligne (`N🔔`), dans la fiche, dans la consultation et, lorsqu’une attention est due, dans la cloche et la notification. Ces surfaces lisent la même configuration (**RAP-01**, **RAP-04**, **RAP-05**).
  8. **Retrait (décision A2, V4-REF-15-C1 ; remplace le retrait immédiat, RET-22).** Retirer un rappel enregistré depuis la fiche est une **modification non validée** : le rappel et sa programmation restent inchangés jusqu’à la validation de la fiche. La validation applique le retrait avec les autres modifications, dans la même transaction ; l’annulation de la programmation Android n’a lieu qu’après la validation locale. L’annulation de la fiche conserve le rappel ; un échec conserve les données, la programmation et la saisie. Le retrait d’un brouillon jamais enregistré n’écrit rien. Réactiver dans la même fiche un rappel enregistré qu’on vient de retirer restitue sa configuration enregistrée ; réactiver un rappel jamais enregistré part des défauts (§1). Ce retrait n’est pas la désactivation (**Q5**).
- **Conditions :** Fiche de création ou de modification d’une Action.
- **Règles et paramètres :** Bornes 1..90 ; défauts 7 j et 08:00 ; unicité d’un rappel par action. **Désactivation** sans suppression, **réactivation** d’un rappel désactivé autrement que par une nouvelle activation, et **report** depuis l’application : surfaces non tranchées (**Q5**). Ce mandat ne les crée pas.
- **États :** sans rappel / brouillon temporel / rappel enregistré / rappel enregistré dont le retrait attend la validation.
- **Exceptions :** Valeur legacy > 90 conservée jusqu’à une validation dans la plage. Report legacy en jours conservé jusqu’à son échéance (**RAP-02**), distinct de la fréquence.
- **Interactions :** RAP-01 ; RAP-06 ; RAP-09 ; RAP-10 ; RAP-12 ; TAC-07 ; FIC-05 ; IDN-04
- **Applicabilité espaces :** Actions (configuration). Présentation du rappel : transversale.
- **Données / persistance :** Une ligne de rappel par action : intervalle, activation, ancre, heure, minute, report, acquittement. La validation et le balayage écrivent ce même enregistrement. La planification OS est réconciliée (**RAP-12**).
- **Critères de conformité observables :**
  - **Complet :** depuis une fiche de création encore sans rappel, activer, choisir une fréquence dans 1..90, choisir l’heure et la minute, valider, puis retrouver la même configuration sur la ligne et à la réouverture ; annuler laisse l’état antérieur ; le balayage 7 jours reste possible et ouvre les mêmes champs.
  - **Incorrect :** exiger le balayage avant que la fiche montre les commandes ; réintroduire le cycle prédéfini ; réduire silencieusement une valeur > 90 ; créer un rappel parce qu’une action a été enregistrée sans activation.
  - **Ouvert (Q5) :** aucune exigence nouvelle sur une commande « désactiver », « réactiver » ou « reporter » dans la fiche ou la bulle.
- **Références :** V4-RAP-01 ; V4-05-C5 ; contrats §4.4–4.5 (détail de grille) ; V4-REF-06-C2
- **Statut décision :** Exigence approuvée (C2). **Q4** résolu. **Q5** ouvert. Le cycle n’est pas réintroduit (**Q3** résolu).
- **Implémentation :** **V4-REF-15.** La fiche de création et la fiche de modification sans rappel proposent « Activer le rappel ». L’activation ouvre un brouillon (7 j, 08:00) avec la roulette 1..90 et l’heure ; rien n’est écrit avant la validation. La validation écrit l’action et le rappel dans **une seule transaction** du moteur (`createAction`, `createActionWithNewSimpleGoods`, `updateAction` avec `ActionReminderDraft`) ; la planification Android est émise après la validation locale, en une seule demande. Un échec ne laisse aucun état partiel et la fiche conserve la saisie. L’annulation d’un brouillon ne produit aucun effet ; « Retirer le rappel » sur un brouillon l’abandonne simplement. En modification, seuls les champs changés sont transmis (l’heure seule conserve l’ancre, §5). **V4-REF-15-C1 :** le retrait d’un rappel enregistré est différé jusqu’à la validation (`updateAction(removeReminder:)`, même transaction ; annulation Android émise après) ; une fiche validée sans modification effective se ferme sans écriture. La fiche ne change jamais l’état activé d’un rappel existant (**Q5**). Le bouton d’activation n’apparaît qu’après la lecture du rappel existant.
- **Qualification :** roulette, heure, validation et annulation qualifiées pour un rappel déjà actif (V4-RAP-01, observations). V4-REF-15 : activation dans la fiche, validation transactionnelle, échec sans état partiel, annulation sans effet, valeur historique > 90 lisible, équivalence avec le balayage — **tests ciblés** (mutations détectées). V4-REF-15-C1 : retrait différé, annulation après retrait, retrait validé avec d’autres modifications, échec après retrait, réactivation, rétablissement exact sans écriture — **tests ciblés** (mutations détectées). Installation et observation sur appareil **non réalisées** (appareil déconnecté). Réception utilisateur non réalisée.


# 11. Objectifs, intentions et précisions

### OBJ-01 — Précisions d’action (notes)
- **Finalité :** Détails libres structurés (précisions) sur une action.
- **Besoin :** Clarifier l’intention sans sous-tâches.
- **Justification :** V4-15-C1 (remplace « texte libre » V4-05-C3 §2.5 — structure métier = puces, sans statut/priorité).
- **Comportement attendu :** Points sérialisés newline (`ActionNotes`) ; UI puces ; restitution fiche / sous-ligne / bulle. Manipulation = **OBJ-03**.
- **Conditions :** Actions.
- **Règles et paramètres :** Colonne `notes` ; plafond 2000. Parse : trim ; retrait puce de tête `•-*·` ; lignes vides ignorées.
- **États :** 0..n points
- **Exceptions / réserves techniques (lecture statique — Q6) :**
  - **T1** : point commençant par `-/* /• /·` perd ce caractère à la relecture.
  - **T2** : « legacy mono-bloc = 1 point » seulement **sans** `\n` ; multiligne → plusieurs points.
  - **T3** : >2000 car. → troncature silencieuse des points suivants (**Q6** : refuser vs tronquer).
  - **T4** : Entrée dans un point → deux points à la relecture.
- **Interactions :** OBJ-03 ; RAP-08 ; ARB-19
- **Applicabilité espaces :** Actions
- **Données / persistance :** `actions.notes`
- **Critères de conformité observables :**
  - **Complet :** puces sur toutes surfaces ; ordre conservé.
  - **Incorrect / risque :** transformation silencieuse (T1–T4) vs ingénierie §9.
- **Références :** V4-15-C1 ; contradictions-rap §2.7
- **Statut décision :** Retenu — Q6 ouvert (T3) ; T1/T2/T4 = correctifs techniques candidats


### OBJ-02 — Origine d’action

- **Finalité :** Traçabilité de création.
- **Besoin :** Anti-doublon objectifs.
- **Justification :** §3.1 / §3.4.
- **Comportement attendu :** `origin` manuel vs `objective_*` ; affichage sobre.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** §3.4
- **Applicabilité espaces :** Actions
- **Données / persistance :** `actions.origin`
- **Critères de conformité observables :** Origin persisté.
- **Références :** contrats
- **Statut décision :** Retenu

---

# 12. Rappels, temporalité et notifications

### RAP-01 — Récurrence en jours
- **Finalité :** Mémoire périodique sans agenda.
- **Besoin :** Réactivation d’attention.
- **Justification :** Contrats §4.4–4.5.
- **Comportement attendu :** Intervalle entier ≥ 1 jour, saisi de 1 à 90 (**FIC-05**). Défaut à l’activation : **7** jours. Premier avis après un intervalle complet. Heure par défaut 08:00, modifiable dans la fiche (**RAP-09**, **FIC-04**). Changer l’intervalle pose une nouvelle ancre. Pas de rattrapage en rafale. Enregistrer une action sans activer de rappel n’en crée pas. L’activation peut venir du balayage (**RAP-06**) ou de la fiche (**FIC-04**).
- **Conditions :** Rappel activé sur une action.
- **Règles et paramètres :** Surfaces : **FIC-05** et **TAC-07**. Le cycle prédéfini est remplacé (**Q3** résolu). Valeur historique > 90 : conservée jusqu’à une nouvelle validation dans la plage.
- **États :** enabled / disabled
- **Exceptions :** —
- **Interactions :** RAP-06…12 ; Policy
- **Applicabilité espaces :** Actions (config) ; présentation transversale
- **Données / persistance :** reminders
- **Critères de conformité observables :**
  - **Complet :** échéance cohérente ; changement fréquence recalcule ; une attention à la fois.
  - **Incorrect :** file d’occurrences ; échéance métier type calendrier.
- **Références :** contrats §4
- **Statut décision :** Retenu


### RAP-02 — Report en minutes

- **Finalité :** Différer la présentation le jour même.
- **Besoin :** Intervention ponctuelle.
- **Justification :** RAP-04-C1/C2 ; contrats §4.6.
- **Comportement attendu :** Presets **5/10/15/30/60** ; refuse si reprise après minuit ; ne change pas interval/anchor ; n’acquitte pas. **Surface atteignable :** action **Reporter** de la **notification** uniquement. Bulle cloche = **pas** de Reporter (**X7**). Panneau in-app orphelin (**Q5**).
- **Conditions :** Attention courante ; notification (ou surface future si Q5).
- **Règles et paramètres :** Legacy snooze jours conservé jusqu’échéance ; durée libre contractuelle **sans UI**.
- **États :** snoozed
- **Exceptions :** —
- **Interactions :** RAP-05 (notif) ; RAP-04 (hors bulle).
- **Applicabilité espaces :** Notification (in-app : Q5)
- **Données / persistance :** `snooze_until`
- **Critères de conformité observables :**
  - **Complet :** report depuis notif ; reprise sensorielle à échéance.
  - **Inaccessible :** Reporter depuis la bulle (état actuel).
- **Références :** contrats §4.6 ; contradictions-rap §5.8
- **Statut décision :** Retenu — Q5 ouvert

### RAP-03 — Axes orthogonaux

- **Finalité :** Séparer programmation / présentation / prise de connaissance.
- **Besoin :** Clarté métier.
- **Justification :** §4.9.
- **Comportement attendu :** Dismiss ≠ acquittement ; Consulter/Vu acquittent ; Reporter diffère.
- **Conditions :** Toujours.
- **Règles et paramètres :** Matrice événements §4.9.
- **États :** —
- **Exceptions :** —
- **Interactions :** Consulter / Vu / Reporter.
- **Applicabilité espaces :** —
- **Données / persistance :** `acknowledged_*`
- **Critères de conformité observables :** Matrice respectée.
- **Références :** RAP-04-C1
- **Statut décision :** Retenu

### RAP-04 — Cloche

- **Finalité :** Montrer, dans l’application, les rappels dont l’attention courante est due et non prise en compte.
- **Besoin :** Retrouver une intention rappelée sans dépendre de la notification, et sans transformer la cloche en historique ni en liste de tâches.
- **Justification :** La règle de visibilité a un successeur explicite. Le détail de programmation reste le contrat §4 et §10.1 dans sa rédaction **V4-RAP-04-C1**. La ligne d’en-tête du contrat qui résume encore la bulle « J0–J2 » est l’état après V4-RAP-01 ; elle n’est pas la clause en vigueur.
- **Chronologie de la visibilité :**
  1. **V4-RAP-01-C3** (11 décembre 2026), réalisée et qualifiée (tests, installation, observation partielle). Une occurrence est visible dans le tiroir les jours J0, J1 et J2. Elle disparaît au début de J3. L’action, la configuration, l’ancre, l’intervalle et la planification restent. La prochaine échéance fait réapparaître la même ligne. Une seule occurrence, la dernière due, est montrée. La pastille égale le nombre d’entrées alors visibles. Les échéances futures sont absentes. Le libellé « pertinent » des Actions est distinct du tiroir.
  2. **V4-RAP-01-C4.** Géométrie de la bulle (ancrage, demi-écran, absence de voile). Ne change pas qui entre dans la liste.
  3. **V4-RAP-01-C5.** Qualification du cycle J0–J2, sans correction de produit.
  4. **V4-RAP-01-C6.** Libellés d’âge dans la bulle : Aujourd’hui, Hier, Avant-hier, plus le décompte vers la prochaine échéance. Le rapport laisse la visibilité J0–J2 hors de son périmètre. Ces libellés n’ont pas remplacé le filtre.
  5. **V4-RAP-03** puis **V4-RAP-04.** Conception : proposer que la cloche garde les attentions non prises en compte au-delà de J2. Ce n’était pas encore la norme.
  6. **V4-RAP-04-C1** (16 décembre 2026). Décision **G** explicite, contrats approuvés pour engager la tranche 1, code alors inchangé : la cloche contient les dus non acquittés, **sans limite d’ancienneté**. J0–J2 cesse d’être un critère d’exclusion. L’âge peut rester un libellé. Une entrée par rappel. La pastille compte cet ensemble. Cette décision remplace le filtre d’âge de C3, et seulement ce filtre (**RET-07**).
  7. **V4-RAP-04-C2.** Réalisation de G. Le rapport précise qu’il n’y a pas eu de réception ergonomique utilisateur dans ce mandat.
- **Comportement attendu (norme successeur) :**
  1. **Visibilité.** Entrée présente si le rappel est activé, si sa cible est admissible, s’il n’est pas sous un report encore en cours, et si l’attention courante est due et non acquittée. Aucun plafond J3. Une nouvelle échéance met à jour la même ligne ; les occurrences ne s’empilent pas.
  2. **Acquittement.** Distinct de la visibilité : Consulter ou Vu retire l’entrée et ne change pas la récurrence (**RAP-07**). Ouvrir ou fermer la bulle n’acquitte pas.
  3. **Report.** Distinct : il masque l’entrée tant que le report n’est pas échu, sans acquitter ni changer l’intervalle (**RAP-02**). Sa surface dans l’application reste **Q5**.
  4. **Récurrence.** L’intervalle et l’ancre ne dépendent pas de l’affichage dans la cloche (**RAP-01**).
  5. **Notification.** Canal de présentation séparé (**RAP-05**). Effacer la notification n’acquitte pas et ne retire pas, à soi seul, l’entrée de la cloche.
  6. **Décompte.** Aujourd’hui, Hier, Avant-hier, et un libellé sobre pour un âge supérieur, informent. Ils n’excluent pas (**RAP-11**). Le décompte « prochain » parle de l’échéance suivante, non de l’âge.
  7. **Pastille.** Nombre entier des entrées visibles selon le point 1. Absente si ce nombre est zéro. Elle ne compte pas les rappels configurés encore non dus, ni ceux qui sont acquittés ou reportés.
  8. **Bulle.** Commandes Vu et Consulter. Pas de Reporter dans la bulle. La configuration du rappel n’est pas détruite lorsqu’une entrée quitte la liste.
  9. **Profils (ENV-01, décision D6).** La cloche, sa pastille et la bulle sont **transversales** : elles réunissent les rappels des profils ouverts, dans l'ordre commun, chaque entrée identifiée par le nom de son profil dès que deux profils existent. **Vu** et les réglages de la bulle agissent dans la base du profil de l'entrée, **sans changer de profil** ; **Consulter** une entrée de l'autre profil active ce profil (refusé pendant une saisie, ENV-01 point 5) puis ouvre la fiche Action.
- **Conditions :** Cloche de la barre, dans les quatre espaces.
- **Règles et paramètres :** Une entrée par rappel. L’échéance affichée est la dernière due sur la grille, non la seule prochaine échéance déjà future après replanification.
- **États :** visible / masqué par report / retiré par acquittement / absent tant que non dû.
- **Exceptions :** Cible inactive ou rappel de nœud hérité : non listé. Limites de livraison du système : la présence dans la cloche n’atteste pas qu’une notification a été montrée.
- **Interactions :** RAP-01 ; RAP-02 ; RAP-03 ; RAP-05 ; RAP-07 ; RAP-08 ; RAP-11 ; REL-05
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** État d’acquittement de l’occurrence. La configuration du rappel survit à la disparition de la ligne.
- **Critères de conformité observables :**
  - **Complet :** un rappel dû depuis plus de deux jours et non acquitté reste dans la cloche ; Vu ou Consulter le retire ; la configuration demeure ; la prochaine échéance peut le faire revenir comme nouvelle attention ; la pastille égale le nombre de lignes ; J3 ne vide plus la liste à lui seul.
  - **Incorrect :** appliquer encore le filtre J0–J2 comme condition d’entrée ; traiter le libellé d’âge, le report, l’acquittement ou la notification comme la même règle ; empiler plusieurs occurrences du même rappel.
- **Références :** V4-RAP-01-C3 à C6 ; V4-RAP-04-C1 décision G ; V4-RAP-04-C2 ; contrats §10.1 révisé ; RET-07
- **Statut décision :** Exigence approuvée. Le remplacement du filtre d’âge est explicite (C1 des contrats, 16 décembre 2026). Il n’y a pas d’arbitrage ouvert sur ce point. **Q5** (Reporter dans l’application) reste ouvert et ne modifie pas la visibilité.
- **Implémentation :** V4-RAP-04-C2 décrit la liste sans plafond d’âge. C2 du présent référentiel n’a pas relu le code de la cloche.
- **Qualification :** J0–J2 a été testé et en partie observé (C3, C5, C6). La visibilité sans plafond a été implémentée et couverte par des tests cités dans C2 ; elle n’y a pas reçu de réception ergonomique utilisateur. Ne pas déclarer cette réception.

### RAP-05 — Notifications Android

- **Finalité :** Présenter hors application.
- **Besoin :** Perceptibilité.
- **Justification :** RAP-04-C3…C8.
- **Comportement attendu :** Canal `inventory_reminders_v3` HIGH ; ongoing ; groupe attention ; actions Consulter/Reporter/Vu ; alarme exacte + repli ; overlay conditionnel ; FSI non retenue.
- **Conditions :** Autorisations OS.
- **Règles et paramètres :** File durable + pont SQLite ; limites OEM. **Profils (ENV-01, D6) :** chaque planification native porte une clé `<profil>:<rappel>` (identifiant de notification, étiquette et pont SQLite en dérivent), de sorte que deux rappels d'identifiant identique dans les deux bases restent distincts ; une clé sans profil est historique et désigne Domestique. Les rappels du profil inactif continuent d'être notifiés ; le texte nomme le profil dès que deux profils existent. Vu et Reporter, application arrêtée, écrivent dans la base du profil de la clé ; Consulter active ce profil puis ouvre la fiche.
- **États :** —
- **Exceptions :** —
- **Interactions :** Scheduler natif.
- **Applicabilité espaces :** Système
- **Données / persistance :** OS + DB
- **Critères de conformité observables :** Notif cohérente avec attention.
- **Références :** RAP-04-C3–C8
- **Statut décision :** Retenu

### RAP-06 — Activation arborescente

- **Finalité :** Créer un rappel par un geste, sans ouvrir la fiche.
- **Besoin :** Parcours rapide.
- **Justification :** Activation historique par balayage, défaut 7 jours. **V4-REF-06-C2** conserve ce parcours et ajoute le parcours complet **FIC-04**. L’un n’abolit pas l’autre (**IDN-04**).
- **Comportement attendu :** Balayage gauche vers la droite sur une feuille d’action : rappel activé à 7 jours et 08:00, puis repère `N🔔`. La fiche ouverte ensuite montre la même configuration et permet de la modifier. Le balayage n’est pas exigé avant la fiche.
- **Conditions :** Feuille d’action.
- **Règles et paramètres :** Pas de rappel créé par le seul enregistrement d’une action. Même enregistrement que la fiche.
- **États :** —
- **Exceptions :** —
- **Interactions :** FIC-04 ; TAC-07 ; RAP-01
- **Applicabilité espaces :** Actions
- **Données / persistance :** Rappel de l’action
- **Critères de conformité observables :**
  - **Complet :** après le balayage, repère visible et fiche cohérente (7 jours, 08:00, modifiables).
  - **Incorrect :** faire du balayage la seule porte d’activation.
- **Références :** contrats §4.4 ; FIC-04 ; V4-REF-06-C2
- **Statut décision :** Parcours rapide retenu. Le parcours fiche **FIC-04** est implémenté (V4-REF-15) ; défauts identiques (7 j, 08:00) vérifiés par test. Non qualifié sur appareil.
- **Implémentation :** le balayage vers un rappel à 7 jours est présent à la lecture C1. L’activation par la fiche ne l’est pas.
- **Qualification :** le geste d’activation n’est pas requalifié en C2.

---

# 13. Recherche et historique

### REC-01 — Recherche

- **Finalité :** Retrouver des nœuds.
- **Besoin :** Accès direct.
- **Justification :** V3.
- **Comportement attendu :** Filtres Engine ; UI recherche ; AppBar masquée sur Actions.
- **Conditions :** AppBar Biens/Stock/Achats.
- **Règles et paramètres :** Espaces isolés selon filtre.
- **États :** —
- **Exceptions :** —
- **Interactions :** Reveal node.
- **Applicabilité espaces :** Biens/Stock/Achats
- **Données / persistance :** Lecture
- **Critères de conformité observables :** Résultats pertinents.
- **Références :** `Inventory-v3.md` ; engine search
- **Statut décision :** Retenu

### REC-02 — Historique

- **Finalité :** Retraits / événements.
- **Besoin :** Mémoire passée.
- **Justification :** V3.
- **Comportement attendu :** Écrans historique distincts de l’inventaire actif.
- **Conditions :** Menu.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Selon espace
- **Données / persistance :** DB historique
- **Critères de conformité observables :** Entrées listées.
- **Références :** V3
- **Statut décision :** Retenu

---

# 14. Bibliothèque d’icônes et traitement linguistique

### ICO-01 — Catalogue et résolveur

- **Finalité :** Associer à chaque élément matériel un glyphe local, stable et reconnaissable, sans effort de l'utilisateur.
- **Besoin :** Reconnaissance visuelle rapide (leading de ligne, fiches, sélecteurs) sans cloud ni IA.
- **Justification :** V2 M5-1 ; V4-09 … V4-09-C10 ; V3-F07/F08 (le résolveur lit le **texte stocké**).
- **Comportement attendu :**
  1. **Chaîne de décision déterministe (`InventoryIconResolver.resolveKey`)**, dans cet ordre : **(1)** `icon_key` **manuel** (jamais écrasé, y compris au renommage) → **(2)** expressions **multi-mots** du dictionnaire (priorité maximale) → **(3)** jetons mono-mot/synonymes → **(4)** bonus `preferredType` si le type du nœud correspond → **(5)** glyphe **générique du type** (`NodeType`).
  2. **Abstention** : si le titre coordonne deux concepts de contenu par `ou`/`or` (ex. « Téléphone ou ordinateur »), ou si le meilleur score est trop faible et non expression, la résolution renvoie « rien » → glyphe générique du type. L'abstention est **préférée** à une association trompeuse (LIN-04).
  3. **Clés stables :** les clés du catalogue ne sont **ni renommées ni supprimées** ; seule leur **représentation** peut changer (override). Les `icon_key` manuels déjà stockés continuent de se résoudre.
  4. **Local et reproductible :** Material + SVG vendored + originaux ; aucune ressource réseau à l'exécution ; dictionnaire **généré** (`tool/gen_icon_dictionary.py` → `inventory_icon_dictionary.dart`, ne jamais éditer à la main) ; icône résolue **à l'affichage** (pas de cache disque).
  5. **Titre stocké intact :** la résolution lit `nodes.name` ; aucune forme corrigée n'est écrite ; l'orthographe d'affichage n'entre pas dans la résolution (LIN-01).
  6. **Ce que la résolution ne fait pas :** pas de reconnaissance par IA ; pas d'élection par **marque nue** ; pas de contexte parent au-delà du `NodeType` ; pas de bibliothèque d'associations globales en Paramètres (abandonnée V2, M5-1 R3).
  7. **Exemples d'acceptation [D] :** « Bureau » (emplacement) → `business` ; « Bureau meuble » (bien) → `desk` ; « Boîte à outils » > « boîte » ; « Sac de randonnée 45 L » → `hiking_pack` (mesure « L » préservée) ; « Perceuse sans fil DeWalt » → `drill` ; « Cafetière »/« cafetiere » → `coffee_maker` ; « Hache à bois » → `hand_saw` ; « Télécommande universelle » → abstention (pas `tv`) ; « The box » → `box` (pas `tea`).
- **Conditions :** Affichage leading des nœuds matériels (projection Actions via leurs cibles) ; champ rapide (icône mise à jour pendant la frappe) ; fiches.
- **Règles et paramètres :** voir ICO-02 (catalogue), ICO-03 (lexique), LIN-03/04 (interprétation et élection).
- **États :** manuel · auto · abstention · générique.
- **Exceptions :** titre inconnu → générique du type ; ambiguïté disjonctive → abstention ; partage de glyphe entre synonymes proches toléré (ICO-02).
- **Interactions :** ICO-02…05 ; LIN-01/03/04 ; MED-01 ; CHR-04 (couleur) ; BIE-05 (photo).
- **Applicabilité espaces :** Matériels — Biens, Stock, À acheter ; Actions par projection de la cible.
- **Données / persistance :** `nodes.icon_key` (exception manuelle ; **exporté** en sauvegarde) ; catalogue/dictionnaire **non sauvegardés**.
- **Critères de conformité observables :**
  - **Complet :** même titre → même icône (stable) ; manuel stable après renommage ; non-régressions C10 et exemples ci-dessus ; `flutter test test/core/icons/` vert (14/14 à C10).
  - **Partiel :** résolution correcte mais sans abstention sur ambiguïté disjonctive.
  - **Incorrect :** association trompeuse ; `icon_key` manuel écrasé ; icône dépendant de l'orthographe d'affichage ou de Hunspell.
- **Références :** `core/icons/inventory_icon_resolver.dart` ; V2 M5-1 §4 ; V4-09-C3, C10 ; `testing.md`.
- **Statut décision :** Retenu.

### ICO-02 — Catalogue graphique : ressources, licences et inventaire

- **Finalité :** Définir ce que contient le catalogue d'icônes et comment il peut évoluer sans casser les données.
- **Besoin :** Couverture large, glyphes distinctifs, licences commerciales saines, empreinte maîtrisée.
- **Justification :** V4-09 ; C1 (hybride) ; C4/C5/C6 (expansion) ; C7 (réconciliation) ; M5-1 §2-3,7.
- **Comportement attendu :**
  1. **Trois sources**, par ordre de préférence de rendu : **Material Icons** (police Flutter embarquée) conservée quand le glyphe est déjà distinctif ; **SVG vendored** — Lucide (ISC), Tabler (MIT), Phosphor Light (MIT) ; **SVG originaux Inventory** quand rien d'adéquat. Résolution du rendu : `InventoryIconCatalog.specFor` → `InventoryIconOverrides` (SVG) sinon Material ; rendu unifié par `InventoryGlyph` (police ou `flutter_svg`).
  2. **Inventaire chiffré (lecture du code, 17 déc. 2026) [C] :** **1 212** clés de catalogue ; **1 041** overrides SVG (**970** Lucide · **12** Tabler · **19** Phosphor · **40** originaux) ; **171** clés restées en Material ; identité `1 041 + 171 = 1 212` (C7) ; **627** fichiers SVG distincts par empreinte SHA-256 (C7, **recalculé** sur le code : 627, 0 fichier manquant) ; **798** « représentations distinctes » techniques (627 + 171 ; **proxy**, pas une unicité visuelle) ; **3 550** termes lexicaux, **1 212/1 212** clés couvertes (`termCount`/`familyCount`).
  3. **Règle de péremption :** ces chiffres évoluent à chaque mandat lexical/graphique ; la source de vérité est le code généré ; tout chiffre cité dans un rapport est daté. Ne pas figer d'objectif quantitatif dans le référentiel.
  4. **Licences (obligations intégrées) :** `assets/icons/<source>/LICENSE` + `assets/icons/NOTICE.txt` ; aucune ressource de provenance ou de licence insuffisante ; approvisionnement **hors exécution** (`tool/vendor_c5_icons.py`, `tool/expand_c6_*.py`) ; **aucun** téléchargement à l'exécution ; Iconoir et le pack SVG Material Symbols écartés (C5).
  5. **Partage de glyphe :** plusieurs clés peuvent partager un même fichier lorsque la famille le justifie (liquides, vêtements, câbles, lames…) ; les partages « génériques » (forme neutre) relèvent d'une revue humaine ; **aucun partage d'`IconData` Material** entre clés non surchargées. Aucun orphelin d'override (0 en C7).
  6. **Qualité :** style outline cohérent (traits), lisibilité à ~26–28 dp (taille d'arbre), couleur = rôle du titre (ICO-05/CHR-04).
  7. **Évolution :** ajouter une clé = entrée de catalogue + SVG/override + lexique + régénération du dictionnaire + test ; **ne jamais** renommer/supprimer une clé existante.
- **Conditions :** Mandat explicite d'enrichissement (le périmètre produit ne l'impose pas).
- **Règles et paramètres :** voir comptes ci-dessus ; `InventoryIconOrigin` = `lucide | tabler | phosphor | original` (Material = repli).
- **États :** override SVG / Material.
- **Exceptions :** pas de glyphe « télécommande », « scie à main » distinct, « guitare » réaliste historique (limites C10/C1 documentées).
- **Interactions :** ICO-01/03/04/05 ; CHR-04 ; `pubspec.yaml` (assets, `flutter_svg`).
- **Applicabilité espaces :** Matériels.
- **Données / persistance :** assets embarqués ; hors sauvegarde.
- **Critères de conformité observables :** **Complet :** `1 041 + 171 = 1 212` ; aucun fichier manquant ; licences/notices présentes ; tests d'unicité de fichiers et de planche verts. **Incorrect :** clé renommée/supprimée ; ressource sans licence ; appel réseau à l'exécution.
- **Références :** `inventory_icon_catalog.dart` ; `inventory_icon_overrides.dart` ; `inventory_icon_spec.dart` ; V4-09, C1, C4–C7.
- **Statut décision :** Retenu — réception visuelle par l'utilisateur **non déclarée** (planches fournies pour réception).
### ICO-03 — Lexique d'icônes : gouvernance des associations

- **Finalité :** Encadrer comment les termes du lexique désignent des clés, pour qu'une évolution n'introduise pas d'association trompeuse.
- **Besoin :** Reconnaissance fiable FR-QC/EN, sans bruit de synonymes ni de marques.
- **Justification :** V4-09-C5…C10 ; M5-1 §3.
- **Comportement attendu :**
  1. **Langues :** français (variantes FR-QC et familières) prioritaire, anglais courant en complément ; **aucune nouvelle langue** sans mandat.
  2. **Un terme normalisé → un gagnant.** Générateur à déduplication **boost maximal** (et non « premier arrivé », C7) ; collisions résiduelles (≈ 209 classées) : synonymes proches, hyperonymes (`meat`), clés historiques vs expansion — documentées, conservées si légitimes.
  3. **Redondance :** deux formes brutes qui se réduisent à la **même forme normalisée** (accents, tirets, apostrophes) ne sont pas dupliquées ; la forme la plus naturelle est conservée (C9).
  4. **Marques :** une marque **nue** n'élit aucune icône (dewalt, makita, dyson… seuls) ; un composé **type + marque/modèle** reste valide (« Perceuse Makita », « Chargeur MagSafe », « Sac Osprey ») ; une marque ne supplante jamais un concept matériel explicite. Exception rétablie C10 : composés camelCase protégés (« HomePod », « Echo Dot » → `speaker`).
  5. **Précision sémantique :** un terme trop large ou d'un autre objet est **retiré** de la clé (ex. « roman/essai » ≠ livre-objet en C9, **rétablis** en C10 comme désignations naturelles d'un livre) ; un terme sans glyphe adéquat est **retiré sans réassociation** (« télécommande » ≠ `tv`).
  6. **Corrections de référence C10 :** hache/hachette/cognée → `hand_saw` ; scie égoïne → `hand_saw` ; ventilateur sur pied/de table → `air` ; ciseaux à ongles → `scissors` (coupe-ongles → `nail_clipper`) ; épinglette → `badge` (épinette → `lu_tree_pine`) ; instruments : `guitar` limité à guitare/basse ; `violon` → `instrument_violin` ; `ukulélé` → `instrument_ukulele` ; `drums` → `instrument_drums`.
  7. **Non-régressions obligatoires :** pioche → `lu_pickaxe` ; scie circulaire → `circular_saw` ; ventilateur de plafond → `ceiling_fan` ; guitare, café, perceuse, câble, livre, ordinateur, boîte à outils, sac à dos, sac de couchage, cafetière, chargeur → clés dédiées (sondages `test/core/icons/`).
  8. **Gouvernance :** toute évolution lexicale s'accompagne d'un sondage de non-régression ; les ajouts ne doivent pas « absorber » un concept voisin (cas `guitar` absorbant les instruments, C9).
- **Conditions :** Mandat lexical ; régénération du dictionnaire.
- **Règles et paramètres :** `tool/gen_icon_dictionary.py` (RAW + prefers) ; sondages `sondage-*.tsv` en annexes `_v4-09-c*`.
- **États :** —
- **Exceptions :** ambiguïtés naturelles résiduelles (« volume », « basket ») laissées au résolveur ; couverture mince (542 clés ≤ 2 termes en C8).
- **Interactions :** ICO-01/02 ; LIN-03/04.
- **Applicabilité espaces :** Matériels.
- **Données / persistance :** dictionnaire généré, hors sauvegarde.
- **Critères de conformité observables :** **Complet :** sondages C3/C6/C8/C9/C10 verts (`flutter test test/core/icons/`, 14/14 en C10) ; aucune marque nue ne résout ; non-régressions C10. **Incorrect :** association objet ≠ désignation ; terme éditorialisé à la main dans le fichier généré.
- **Références :** V4-09-C5…C10 ; `inventory_icon_dictionary.dart` (généré).
- **Statut décision :** Retenu — qualification **expert/ciblée**, pas une relecture humaine des 3 550 termes.
### ICO-04 — Choix manuel d'icône (`icon_key`)

- **Finalité :** Permettre de corriger l'icône automatique, avec exception persistante.
- **Besoin :** Garder la main sur les cas non reconnus.
- **Justification :** V2 M5-1 §2,6 ; V4-09 §3 (picker alimenté par `selectableKeys`) ; V3-06-I §8 ; `nodes.icon_key` (schéma 14 en V2).
- **Comportement attendu :** **sélecteur compact** `InventoryIconPickerSheet` ouvert depuis le **préfixe du champ Nom** de la fiche (création et modification, trois espaces matériels) ; toutes les clés sélectionnables du catalogue y figurent automatiquement ; entrée « **Automatique…** » qui **réinitialise** (`icon_key = null`) ; la clé manuelle **prime** sur toute résolution et n'est **jamais écrasée** (ni par un renommage, ni par un enrichissement lexical) ; création rapide : pas de `iconKey` (résolution auto), icône dynamique pendant la frappe ; `renameNode` ne touche pas `icon_key`. Cette capacité **remplace** la décision V2-00 « pas de sélecteur à la création ».
- **Conditions :** Fiche Bien/Stock/À acheter ouverte.
- **Règles et paramètres :** valeur = clé stable du catalogue ; clé inconnue/absente → résolution automatique ; seul `icon_key` est **sauvegardé** (pas le dictionnaire).
- **États :** manuel / automatique.
- **Exceptions :** choix manuel **jamais rejoué bout-en-bout sur appareil** dans M5-1 (réserve historique, implémenté).
- **Interactions :** ICO-01/02 ; FIC-01 ; SAU-02.
- **Applicabilité espaces :** Biens, Stock, À acheter (**C**) ; Actions : N/A (hérite de la cible).
- **Données / persistance :** `nodes.icon_key` (+ backup).
- **Critères de conformité observables :** **Complet :** choix manuel affiché et conservé après renommage et après restauration de sauvegarde ; « Automatique » rétablit la résolution. **Incorrect :** clé manuelle perdue au renommage.
- **Références :** `inventory_icon_picker_sheet.dart` ; `inventory_creation_screen.dart` ; M5-1 §2,6.
- **Statut décision :** Retenu.
### ICO-05 — Rendu du leading : glyphe, photo, taille et couleur

- **Finalité :** Définir ce qui occupe le créneau d'icône de la ligne.
- **Besoin :** Reconnaissance rapide sans augmenter la hauteur de ligne ni charger l'arbre.
- **Justification :** V3-F05 ; V4-09-C1 §1 ; V4-UX-02-C2 §3 ; UX-04.
- **Comportement attendu :** créneau **21×21** (`InventoryNodeLeading`) ; **photo principale** (si présente et fichier valide) **à la place** du glyphe, `Image.file` avec `cacheWidth/cacheHeight` adaptés au DPR, sans second fichier ; sans photo ou fichier invalide → glyphe résolu (ICO-01) ; la photo ne modifie **pas** la hauteur de ligne (`minRowHeight` 48) ; photos : WebP, côté long **320** px, qualité 80, EXIF retiré (V3-F06) ; sous-ligne Biens : icônes « image » / « document » / « acquisition » (ARB-19), photo de sous-ligne 18 dp inchangée ; **couleur du glyphe = couleur de titre du rôle** (CHR-04) — la teinte applicative fixe `#1F4E4A` de V4-09-C1 est **abandonnée** ; glyphe de taille d'arbre ≈ 18–28 dp selon le rendu (police ou SVG) ; accessibilité : l'icône est décorative (le titre porte la sémantique).
- **Conditions :** Ligne d'arbre, champ rapide, fiches, sélecteurs.
- **Règles et paramètres :** 21×21 ; `minRowHeight` 48 ; couleur de rôle.
- **États :** photo / glyphe SVG / glyphe Material / générique.
- **Exceptions :** projection Actions : icône de la cible ; couleur `action` pour les feuilles d'action.
- **Interactions :** ICO-01 ; CHR-04 ; BIE-05 ; ARB-10/19.
- **Applicabilité espaces :** Biens (photo) ; Stock, À acheter (glyphe) ; Actions (cible).
- **Données / persistance :** lecture.
- **Critères de conformité observables :** **Complet :** photo miniature dans le créneau sans changer la hauteur ; couleur = titre. **Incorrect :** photo qui agrandit la ligne ; glyphe de teinte fixe ≠ titre.
- **Références :** `inventory_node_leading.dart` ; `inventory_glyph.dart` ; V3-F05/F06 ; V4-UX-02-C2.
- **Statut décision :** Retenu.

### LIN-01 — Orthographe d'affichage et pipelines linguistiques

- **Finalité :** Lisibilité des titres sans altérer ce qui est stocké ; interprétation robuste pour l'iconographie.
- **Besoin :** Confort de lecture + reconnaissance malgré fautes/variantes, sans réécrire la base.
- **Justification :** V3-03-C ; V3-F07/F08 ; V4-09-C2/C3/C9/C10.
- **Comportement attendu :**
  1. **Stockage :** `nodes.name` = **texte saisi** (trim, vide refusé, ≤ 80 caractères) ; aucune forme corrigée n'est jamais écrite ; titres existants non réécrits ; la fiche de modification retrouve la saisie brute.
  2. **Trois pipelines distincts :** (a) `InventoryName.normalizeForStorage` (persistance) ; (b) **`TitleOrthography` — affichage seulement** (`inventoryDisplayName`) ; (c) **`TitleLinguistics` — interprétation** (icônes, unicité) — LIN-03. (b) ne nourrit **pas** (c) : la résolution d'icônes appelle `interpret(…, includeDisplayOrthography: false)` et est donc **indépendante de Hunspell**.
  3. **Orthographe d'affichage (b) :** correction **uniquement** si une seule graphie plausible (stems Hunspell fr/en/es embarqués) ; sinon **un seul** candidat à distance de Damerau-Levenshtein 1 ; en cas de doute, **mot conservé** ; protections (majuscules, chiffres, tirets techniques, mots < 4 lettres) ; typographie après correction (point 5) ; jamais de traduction ni de score inventé. La recherche interroge `nodes.name` **et** la forme affichée.
  4. **Protections de casse lexicales :** `Lampe` en début = contenu ; `Yamaha`/`DeWalt`/`USB-C` = secondaires/protégés ; camelCase et multi-mots (HomePod, Echo Dot) selon le lexique C10.
  5. **Typographie d'affichage (capitalisation sélective des titres, FR / EN / ES) :** majuscule initiale sur chaque mot significatif, en conservant en minuscules les articles, déterminants, prépositions, conjonctions et mots de liaison appropriés à la langue (« Salle de Bain », « Maison ou Appartement », « Machine à Café », « Boîte en Plastique », « Couteau du Chef », « Crème pour les Mains », « Sel et Poivre », « Box of Tools », « Aceite de Oliva y Sal ») ; le premier mot est toujours capitalisé s'il est entièrement en minuscules. Les formes élidées (`d'`, `l'`, `qu'`, apostrophe droite ou courbe) gardent leur préfixe en minuscules en cours de titre et capitalisent le mot suivant (« Huile d'Olive », « Chambre d'Amis » ; « L'Atelier » en début de titre). Tout mot contenant déjà une majuscule est laissé intact (acronymes, marques, références techniques, graphies particulières : `iPhone`, `USB-C`, `M4`, `MSR`, `North Face`). Une seule fonction (`InventoryName.display`) sert les arborescences, fiches, chemins, sélecteurs, recherche et rappels ; titres stockés, identités, unicité (LIN-02), résolution d'icônes et sémantique inchangés. Remplace la casse de phrase de V4.1-REF-22 (`RET-44`) et la capitalisation de chaque mot (`RET-42`).
- **Conditions :** Affichage de tout titre ; résolution automatique d'icône.
- **Règles et paramètres :** plafond 80 ; stems hors ligne ; aucune dépendance réseau.
- **États :** —
- **Exceptions :** correction impossible → saisie affichée telle quelle.
- **Interactions :** ICO-01 ; LIN-02/03/04 ; REC-01 ; INV (titre).
- **Applicabilité espaces :** Tous.
- **Données / persistance :** `name` brut uniquement.
- **Critères de conformité observables :** **Complet :** « sac de campig MSR » stocké tel quel, affiché « Sac de Camping MSR », fiche : saisie brute ; « salle de bain » → « Salle de Bain », « huile d'olive » → « Huile d'Olive », « machine à café » → « Machine à Café » ; la résolution d'icône ne change pas si le lexique d'orthographe est absent/chargé. **Incorrect :** normalisation destructive du stockage ; résolution dépendante de Hunspell.
- **Références :** `title_orthography.dart` ; `title_linguistics.dart` ; `testing.md` ; V3-03-C ; V4-09-C2/C3.
- **Statut décision :** Retenu.

### LIN-02 — Unicité des noms de biens

- **Finalité :** Éviter les homonymes de biens matériels.
- **Besoin :** Clarté d'identité, notamment à l'association d'une action à un bien.
- **Justification :** V4-ACT-02 §3.6 ; V4-ACT-03.
- **Comportement attendu :**
  1. **Clé de comparaison :** `uniquenessKey(name) = TitleLinguistics.normalize(name)` (minuscules, repli d'accents, ponctuation/espaces assouplis) — **sans** interprétation, synonymes, abréviations productives ni similarité floue. Titre stocké inchangé.
  2. **Portée :** `item` et `item_container`, `space = goods`, **indépendamment de l'emplacement**. **Hors portée :** emplacements (**OUV-01**), Stock, À acheter, titres d'actions.
  3. **Parcours couverts :** création (fiche, création rapide, création indirecte depuis la fiche Action), renommage (fiche et renommage rapide), acquisition vers Biens, conversion emplacement → contenant et changement de nature (entrée dans le domaine d'unicité).
  4. **Refus :** création ou renommage **vers** une clé déjà prise par **un autre id actif** → `duplicateGoodsName` avec nœud et emplacement en conflit (présentation : nom + emplacement). **Doublons historiques tolérés** : aucun fusion/renommage automatique ; un nœud déjà du domaine peut **réenregistrer** sa propre clé.
  5. **Homonyme à la saisie (fiche Action, mode création) :** présenter nom + emplacement et permettre l'**association explicite** ; pour créer un autre bien, **qualifier** le nom.
  6. **Limite UX connue :** l'acquisition d'un besoin vers Biens est **refusée** tant qu'un homonyme existe ; le parcours d'association explicite hors fiche Action **n'existe pas** (ACT-03 §11) — candidat OUV (E14).
- **Conditions :** Biens (item/contenant).
- **Règles et paramètres :** plafond 80 ; clé = `normalize`.
- **États :** —
- **Exceptions :** emplacements non soumis (**OUV-01**) ; historiques conservés.
- **Interactions :** LIN-01/03 ; ACT-02/03 ; ACH-03 ; BIE-01/04.
- **Applicabilité espaces :** Biens.
- **Données / persistance :** vérification moteur (pas de colonne).
- **Critères de conformité observables :** **Complet :** création/renommage de « Piles » refusé si « piles » actif existe ; deux acquisitions du même libellé vers Biens : la seconde refusée ; un ancien doublon reste modifiable. **Incorrect :** fusion automatique ; similarité sémantique ; blocage d'un historique.
- **Références :** `inventory_name.dart` ; `inventory_engine.dart` ; contrats §3.6 ; ACT-03.
- **Note C1 :** acquisition homonyme sans UI d’association → **OUV-09**.
- **Statut décision :** Retenu — OUV-01 (emplacements) et E14 (acquisition vers homonyme) **ouverts**.

### LIN-03 — Interprétation des titres (`TitleLinguistics`)

- **Finalité :** Normaliser et élargir un titre pour l'**appariement** lexical, sans jamais le modifier.
- **Besoin :** Reconnaître variantes, fautes, abréviations et morphologie légère FR/EN/ES.
- **Justification :** V4-09-C2 ; C3 §3.2 ; C9.
- **Comportement attendu :**
  1. **API :** `normalize` (accents, ponctuation, tirets, **élisions par apostrophe** `l'`/`d'`/`qu'`), `singularize` (morphologie légère : `eaux`, `ves`… ; pluriel `-s` seulement si longueur > 4), `interpret` → `TitleInterpretation` (`original` intact, `normalized`, `expandedNormalized`, `surfaceTokens`, `matchingTokens`, `protectedTokens`).
  2. **Rattrapage de fautes :** DL-1 **unique** contre les termes mono-mot du **lexique domaine** (pas d'orthographe d'affichage) ; **préfixe unique** (tête ≥ 4 caractères à complétion lexicale unique, ex. `rando` → `randonnee`) ; abréviations productives **minimales** (`ordi`, `tel`…). En cas de doute, jeton **inchangé**. Abréviations très ambiguës (`tele`) non forcées.
  3. **Protections :** majuscules/chiffres/tirets techniques (`DeWalt`, `USB-C`, `DCD791`) ; clitique `l` **jamais** avalé hors apostrophe (`45 L` conserve `l` → mesure).
  4. **Séparation stricte :** n'écrit rien en base ; indépendant de `TitleOrthography`.
- **Conditions :** Résolution d'icône ; clé d'unicité (`normalize` seul).
- **Règles et paramètres :** DL-1 = 1 ; préfixe ≥ 4 ; pluriel `-s` si > 4 ; clitiques restreints (`d`, `l`, `qu`).
- **États :** —
- **Exceptions :** fautes à distance > 1, abréviations ambiguës, lemmatisation profonde : **non traitées**.
- **Interactions :** ICO-01/03 ; LIN-01/02/04.
- **Applicabilité espaces :** Matériels (+ unicité Biens).
- **Données / persistance :** aucune.
- **Critères de conformité observables :** **Complet :** `ordi` → `ordinateur` ; `percuse` → `perceuse` ; `L'ordinateur portable` sans `l` ; `45 L` conserve `l` ; `USB-C` intact. **Incorrect :** correction non unique appliquée ; titre réécrit.
- **Références :** `title_linguistics.dart` ; V4-09-C2 §3-6 ; C3 §3.2.
- **Statut décision :** Retenu.
### LIN-04 — Élection du concept principal (résolution sémantique)

- **Finalité :** Choisir **l'objet désigné** par un titre contenant plusieurs concepts.
- **Besoin :** « Sac de randonnée » désigne un sac, pas une randonnée ; une abstention vaut mieux qu'un faux positif.
- **Justification :** V4-09-C3 ; C6 ; C9 ; C10.
- **Comportement attendu :**
  1. **Rôles de jetons :** `content` · `complement` (après `de`/`of`) · `modifier` · `secondary` (marques/modèles) · `measure` (nombre + unité, forme `\d+`) · `stop` (stopwords FR/EN/ES légers, dont `the` — bloque `the → thé`).
  2. **Score d'une candidate :** `priority` de l'entrée + poids de correspondance (**80** expression / **10** jeton) + **40** si `preferredType` = type du nœud + pour une expression ou un terme multi-mot **60 + 25 × nb de mots** + bonus de tête nominale (**+35**, plus **3 × (8 − rang)** pour la précocité à gauche) ; **−45** pour un `complement`, **−55** pour un `modifier`/`secondary`. Tri par score puis ancre la plus à gauche.
  3. **Marque seule :** un jeton `secondary` n'est pas élu s'il existe un autre contenu/complément.
  4. **Abstention :** (a) coordination par **`ou`/`or`** de ≥ 2 concepts `content` de score ≥ 40 → aucune clé ; (b) meilleur score < 20 sans expression → aucune clé. (La conjonction **`et`** n'abstient **pas** — trop fréquente comme simple liaison.)
  5. **Mesures** (`45 L`) exclues de l'élection ; résultat « aucune clé » → glyphe générique du type (ICO-01).
  6. **Généralisation :** mécanismes par **classes** (position, complément, mesure, expression lexicalisée), jamais une table titre → icône.
- **Conditions :** Résolution automatique (aucun `icon_key` manuel).
- **Règles et paramètres :** poids ci-dessus [C] (code : `consider`, `_isCoordinatedAmbiguity`) ; sondages C3/C6/C8/C9/C10.
- **États :** clé élue / abstention.
- **Exceptions :** homonymes très courts, hyperonymes (`meat`) laissés au gagnant du dictionnaire ; contexte parent non exploité.
- **Interactions :** ICO-01/03 ; LIN-03.
- **Applicabilité espaces :** Matériels.
- **Données / persistance :** aucune.
- **Critères de conformité observables :** **Complet :** « Sac de randonnée 45 L » → `hiking_pack` ; « Téléphone ou ordinateur » → abstention ; « DeWalt » seul → générique ; « The box » ≠ thé. **Incorrect :** marque seule élue ; coordination `ou` résolue ; `l` de `45 L` avalé.
- **Références :** `inventory_icon_resolver.dart` ; V4-09-C3 §3.1, §6 ; `test/core/icons/`.
- **Statut décision :** Retenu — les poids numériques sont des **constantes d'implémentation** (Annexe A) ; la **norme** est la hiérarchie de priorités (objet > usage > complément > marque) et l'abstention.

# 15. Identité graphique et harmonies chromatiques

## CHR-01 — Bibliothèque des 21 harmonies

**Définition.** Une harmonie = un jeu complet et **fixe** de couleurs : 6 couleurs de **titre/icône** (une par rôle perceptuel, CHR-04), 4 **surfaces** de territoire (zones, CHR-02), 1 **convergence lumineuse**, et un **chrome applicatif** de 16 champs (AppBar, navigation, fiches, champs, chips, textes, traits d'arbre…). Aucun curseur utilisateur : l'expression claire/sombre est portée par l'harmonie (pas de réglage de mode sombre indépendant).

- **Registre :** `ChromaticHarmonies.all` (ordre de présentation : Musicales → Matières → Nocturnes → Élégance) + `HarmonyChromePalettes.forId`. **Défaut produit : Minéral** (`AppearanceDefaults.harmony`).
- **Familles (4) :** Musicales (4) · Matières (7) · Nocturnes (5) · **Élégance** (5, dont Velours sombre). **Expressions :** 15 claires · 6 sombres. *(Le libellé « Pastels » de versions antérieures est abandonné ; libellés = `AppStrings.harmonyFamily*`.)*
- **Persistance :** clé `appearance.harmony` (valeur = `id` ci-dessous) en `app_preferences` (Drift, source de vérité) ; miroir de démarrage (CHR-05). Valeur inconnue/absente → **Minéral**. Clés `appearance.presence` / `appearance.surface_clarity` : conservées en base/sauvegarde pour compatibilité, **lues mais non appliquées**.
- **Règles d'usage :** les harmonies **historiques** (Jazz, Funk, Swing, Classique, Minéral C2) sont préservées à l'identique ; tout ajout se fait par une entrée de registre, sans nouveau mécanisme.
- **Réserve de contraste [Calc] (non défaut décidé) :** palettes prescrites par le propriétaire (aucune retouche pour le contraste, UX-03-C3 §4.3). Table D : `onDominant`/`dominant` ≥ 5,90 (21/21) ; `bodyText`/`neutralSurface` ≥ 8,82 ; `mutedText`/`neutralSurface` ≥ 5,00 ; en revanche **`inventory`/`master` < 4,5 pour Jazz (4,13), Funk (3,99), Swing (4,05)** (titre en texte) et **`dominant`/`selectionAccent` < 4,5 pour Améthyste (4,48), Pivoine (3,95), Lavande (3,53), Rose poudré (3,46)** (paire de composants, seuil WCAG non textuel 3,0 : respecté par les 21).
- **Preuves :** *testé* — `flutter test test/app/appearance/` (20/20 en C3 ; 23/23 en C4) ; *observé* — planches de 21 captures Motorola (C3), AppBar/navigation Δ RGB 0 mesuré sur 21 (Graphite : mesure partielle) ; **réception esthétique non déclarée** ; observation 21 × 4 espaces **non exhaustive**.

**Index des 21 harmonies (ordre de présentation).**

| # | Harmonie | Famille | Expression | `id` (clé `appearance.harmony`) |
|---|---|---|---|---|
| 1 | Jazz | Musicales | claire | `jazz` |
| 2 | Funk | Musicales | claire | `funk` |
| 3 | Swing | Musicales | claire | `swing` |
| 4 | Classique | Musicales | claire | `classique` |
| 5 | Minéral | Matières | claire | `mineral` |
| 6 | Graphite | Matières | claire | `graphite` |
| 7 | Pigments naturels | Matières | claire | `pigments_naturels` |
| 8 | Encre et papier | Matières | claire | `encre_et_papier` |
| 9 | Titane | Matières | claire | `titane` |
| 10 | Porcelaine | Matières | claire | `porcelaine` |
| 11 | Obsidienne | Matières | claire | `obsidienne` |
| 12 | Nocturne | Nocturnes | sombre | `nocturne` |
| 13 | Éclipse | Nocturnes | sombre | `eclipse` |
| 14 | Midnight Jazz | Nocturnes | sombre | `midnight_jazz` |
| 15 | Forêt nocturne | Nocturnes | sombre | `foret_nocturne` |
| 16 | Ambre | Nocturnes | sombre | `ambre` |
| 17 | Rose poudré | Élégance | claire | `rose_poudre` |
| 18 | Améthyste | Élégance | claire | `amethyste` |
| 19 | Pivoine | Élégance | claire | `pivoine` |
| 20 | Lavande | Élégance | claire | `lavande` |
| 21 | Velours | Élégance | sombre | `velours` |

**Table A — Titres et icônes (6 rôles perceptuels, `HarmonyTitlePalette`).**

| Harmonie | `inventory` | `intermediateLocation` | `materialContext` | `containingGoods` | `goods` | `action` |
|---|---|---|---|---|---|---|
| Jazz | `#626052` | `#526B69` | `#123D39` | `#796647` | `#29345F` | `#481338` |
| Funk | `#66604B` | `#57736D` | `#284516` | `#776849` | `#173C70` | `#650D46` |
| Swing | `#655F56` | `#63766C` | `#533017` | `#6C7660` | `#173E55` | `#52182E` |
| Classique | `#2C4C3B` | `#055233` | `#053C27` | `#054F5C` | `#123476` | `#300C5E` |
| Minéral | `#354652` | `#40566B` | `#183C59` | `#315F65` | `#234B38` | `#28143F` |
| Graphite | `#303B42` | `#344B5A` | `#183C59` | `#315F65` | `#234B38` | `#28143F` |
| Pigments naturels | `#41463E` | `#4B5847` | `#304D3B` | `#3B5A60` | `#354B69` | `#503C56` |
| Encre et papier | `#292F36` | `#34443C` | `#183D2E` | `#264B55` | `#20385F` | `#38243F` |
| Titane | `#303B49` | `#405267` | `#233F59` | `#325A61` | `#34483C` | `#41344E` |
| Porcelaine | `#45515D` | `#5C6469` | `#30566A` | `#526078` | `#344C40` | `#67405E` |
| Obsidienne | `#292D30` | `#41464B` | `#243C4A` | `#364E50` | `#303D57` | `#49314D` |
| Nocturne | `#B8C4D4` | `#A9BBD1` | `#A0C9E3` | `#B1CCD1` | `#D1C6E9` | `#E0B6D9` |
| Éclipse | `#D2D4D5` | `#BFC7C9` | `#B2CDD0` | `#C5C4D5` | `#B5C8E0` | `#D9B9C8` |
| Midnight Jazz | `#D1C4D8` | `#BFB1D0` | `#C7B5E6` | `#DBC29A` | `#A9C5E2` | `#E1AFC7` |
| Forêt nocturne | `#B6C9B9` | `#B4C5A4` | `#9ED4B1` | `#B1CECA` | `#B3C6E1` | `#E2B5A2` |
| Ambre | `#D9C8B5` | `#C7B99D` | `#E3C18B` | `#D1B7A3` | `#B6C9C5` | `#DBA9BC` |
| Rose poudré | `#65434F` | `#79515C` | `#71384F` | `#655477` | `#344F65` | `#853D62` |
| Améthyste | `#514260` | `#655478` | `#573579` | `#365D60` | `#35466E` | `#803F69` |
| Pivoine | `#753A51` | `#885264` | `#842C51` | `#3D6550` | `#46547C` | `#713765` |
| Lavande | `#555570` | `#69617F` | `#51457D` | `#566440` | `#315C70` | `#79496E` |
| Velours | `#DCC5D2` | `#D1B6C7` | `#F0B9D0` | `#C6B9E1` | `#B9D4D6` | `#E8C1A5` |

**Table B — Surfaces hiérarchiques (4 zones, `HarmonySurfacePalette`) et convergence lumineuse.**

| Harmonie | `master` | `structuralParent` | `materialContext` | `materialContainer` | `lightConvergence` |
|---|---|---|---|---|---|
| Jazz | `#D6D0C5` | `#E1DCD2` | `#C8D0C7` | `#D8D0DE` | `#F7F8F6` |
| Funk | `#D4CEB9` | `#E0DDC8` | `#C2CCAF` | `#D6C8D7` | `#F7F8F6` |
| Swing | `#D6CEC2` | `#E3D9CA` | `#CEC5B2` | `#CED8D8` | `#F7F8F6` |
| Classique | `#DDDCD4` | `#E4E0D4` | `#B7CBB9` | `#B9C9D0` | `#F7F8F6` |
| Minéral | `#D5D9DE` | `#E0DED5` | `#ADBFD2` | `#C4D2C5` | `#F7F8F6` |
| Graphite | `#D5D7D8` | `#E2E1DE` | `#C5CCD0` | `#CDD1CE` | `#F7F8F6` |
| Pigments naturels | `#D6D2C7` | `#E1DCD0` | `#AEBBAC` | `#B8C2C9` | `#F5F3ED` |
| Encre et papier | `#E2DFD6` | `#E9E5DA` | `#D2D6CF` | `#D1D6DF` | `#FAF8F2` |
| Titane | `#C9CFD4` | `#DCE0E2` | `#B4C0CA` | `#C6C8D1` | `#F5F7F8` |
| Porcelaine | `#E9E9E5` | `#F0EEE8` | `#D9E1E4` | `#E0DBE5` | `#F7F8F6` |
| Obsidienne | `#BFC2C4` | `#D5D6D6` | `#ADB4BA` | `#BFC1C9` | `#F7F8F6` |
| Nocturne | `#202A3A` | `#303747` | `#293E53` | `#393449` | `#171E2B` |
| Éclipse | `#252729` | `#343638` | `#303B40` | `#3B393F` | `#1B1D20` |
| Midnight Jazz | `#2D2939` | `#3B3445` | `#3C344F` | `#494038` | `#211D2B` |
| Forêt nocturne | `#22332B` | `#343E32` | `#30483C` | `#41483D` | `#192720` |
| Ambre | `#352C25` | `#45382D` | `#4A3C2D` | `#41403A` | `#241E19` |
| Rose poudré | `#E5D7DB` | `#EDE2DF` | `#D7B8C5` | `#C9C4D5` | `#F7F8F6` |
| Améthyste | `#DED7E6` | `#E8E0EB` | `#C6B5D8` | `#C8D5D2` | `#F7F8F6` |
| Pivoine | `#EAD7DD` | `#F0E3E5` | `#DDB2C3` | `#C3D2C5` | `#F7F8F6` |
| Lavande | `#E0DFE9` | `#EBE8EF` | `#C9C5E0` | `#D5D9C8` | `#F7F8F6` |
| Velours | `#40303C` | `#4C3947` | `#59394D` | `#454052` | `#2D222E` |

**Table C1 — Chrome applicatif : identité (`HarmonyChromePalette`, 1/2).**

| Harmonie | `dominant` | `dominantDeep` | `selectionAccent` | `selectionSoft` | `focusAccent` | `neutralSurface` | `card` |
|---|---|---|---|---|---|---|---|
| Jazz | `#34364D` | `#252636` | `#C8D0C7` | `#E6EBE6` | `#7E8783` | `#F7F8F6` | `#FFFFFF` |
| Funk | `#38492C` | `#28341F` | `#C2CCAF` | `#E4E9D9` | `#7A8A62` | `#F7F8F6` | `#FFFFFF` |
| Swing | `#533B30` | `#3C2A22` | `#CEC5B2` | `#EAE5DB` | `#8A7B6A` | `#F7F8F6` | `#FFFFFF` |
| Classique | `#2C4C3B` | `#1D3327` | `#B7CBB9` | `#DDE7DF` | `#6E8F78` | `#F7F8F6` | `#FFFFFF` |
| Minéral | `#293E52` | `#1E2E3D` | `#ADBFD2` | `#D9E3EC` | `#6A8499` | `#F7F8F6` | `#FFFFFF` |
| Graphite | `#30363A` | `#222629` | `#C5CCD0` | `#DFE3E5` | `#82888C` | `#F7F8F6` | `#FFFFFF` |
| Pigments naturels | `#41463E` | `#2E312B` | `#AEBBAC` | `#D2DAD1` | `#7D867B` | `#F5F3ED` | `#FFFFFF` |
| Encre et papier | `#292F36` | `#1D2126` | `#D2D6CF` | `#E6E8E5` | `#868B8A` | `#FAF8F2` | `#FFFFFF` |
| Titane | `#343D49` | `#242B33` | `#B4C0CA` | `#D6DCE2` | `#7A8590` | `#F5F7F8` | `#FFFFFF` |
| Porcelaine | `#45515D` | `#303941` | `#D9E1E4` | `#EAEEF0` | `#96A0A7` | `#F7F8F6` | `#FFFFFF` |
| Obsidienne | `#242629` | `#191B1D` | `#ADB4BA` | `#D2D6D9` | `#6F7479` | `#F7F8F6` | `#FFFFFF` |
| Nocturne | `#151D30` | `#101624` | `#A0C9E3` | `#3D4E5F` | `#6F8DA4` | `#171E2B` | `#303747` |
| Éclipse | `#161719` | `#101113` | `#B2CDD0` | `#454E51` | `#7B8D90` | `#1B1D20` | `#343638` |
| Midnight Jazz | `#241D30` | `#1B1624` | `#C7B5E6` | `#4F485F` | `#8E80A6` | `#211D2B` | `#3B3445` |
| Forêt nocturne | `#14261F` | `#0F1C17` | `#9ED4B1` | `#3E5749` | `#6E977E` | `#192720` | `#343E32` |
| Ambre | `#2A201A` | `#201814` | `#E3C18B` | `#594C39` | `#A28963` | `#241E19` | `#45382D` |
| Rose poudré | `#805363` | `#5A3A45` | `#D7B8C5` | `#E9D8DF` | `#B08B99` | `#F7F8F6` | `#FFFFFF` |
| Améthyste | `#59436F` | `#3E2F4E` | `#C6B5D8` | `#E0D6EA` | `#9582A9` | `#F7F8F6` | `#FFFFFF` |
| Pivoine | `#873D59` | `#5E2B3E` | `#DDB2C3` | `#ECD5DE` | `#B67D93` | `#F7F8F6` | `#FFFFFF` |
| Lavande | `#626183` | `#45445C` | `#C9C5E0` | `#E1DFEE` | `#9B98B6` | `#F7F8F6` | `#FFFFFF` |
| Velours | `#352332` | `#281A26` | `#F0B9D0` | `#644C5B` | `#AF8499` | `#2D222E` | `#4C3947` |

**Table C2 — Chrome applicatif : lignes, textes, traits (2/2).**

| Harmonie | `outline` | `mutedText` | `chipFill` | `selectedRow` | `navUnselected` | `onDominant` | `bodyText` | `treeGuide` | `isDark` |
|---|---|---|---|---|---|---|---|---|---|
| Jazz | `#D3D5D4` | `#5C5E68` | `#E6E8E6` | `#E9EBE9` | `#6E707A` | `#FFFFFF` | `#252636` | `#8A9695` | `false` |
| Funk | `#D4D7CF` | `#5E6656` | `#E6EADF` | `#E9EDE3` | `#6F7864` | `#FFFFFF` | `#28341F` | `#8A9695` | `false` |
| Swing | `#D7D3CC` | `#6A625A` | `#EAE6DF` | `#EDE9E3` | `#7A7168` | `#FFFFFF` | `#3C2A22` | `#8A9695` | `false` |
| Classique | `#D4D6D1` | `#5B675F` | `#E6EBE6` | `#E9EEE9` | `#6D7A72` | `#FFFFFF` | `#1D3327` | `#8A9695` | `false` |
| Minéral | `#D2D6DA` | `#5A646E` | `#E4E9EE` | `#E8ECF0` | `#6B7682` | `#FFFFFF` | `#1E2E3D` | `#8A9695` | `false` |
| Graphite | `#A5A6A7` | `#494D50` | `#EEF0EF` | `#ECEEEE` | `#55585D` | `#FFFFFF` | `#222629` | `#8A9695` | `false` |
| Pigments naturels | `#A9ABA9` | `#545852` | `#E8E9E1` | `#E5E7DF` | `#5F625F` | `#FFFFFF` | `#2E312B` | `#8A9695` | `false` |
| Encre et papier | `#A3A4A6` | `#45494D` | `#F3F2EC` | `#F1F1EA` | `#51545A` | `#FFFFFF` | `#1D2126` | `#8A9695` | `false` |
| Titane | `#A6A8AC` | `#4C5259` | `#E9EDF0` | `#E7EBEE` | `#575D66` | `#FFFFFF` | `#242B33` | `#8A9695` | `false` |
| Porcelaine | `#ABAEB1` | `#575F66` | `#F2F4F3` | `#F0F3F2` | `#616972` | `#FFFFFF` | `#303941` | `#8A9695` | `false` |
| Obsidienne | `#A1A2A3` | `#414345` | `#EAECEB` | `#E7E9E9` | `#4E4F53` | `#FFFFFF` | `#191B1D` | `#8A9695` | `false` |
| Nocturne | `#565B67` | `#A7C2D6` | `#273341` | `#324050` | `#A0B7C9` | `#FFFFFF` | `#CCDEEB` | `#98B5C8` | `true` |
| Éclipse | `#595A5C` | `#B3C4CA` | `#2D3235` | `#394043` | `#AAB9BF` | `#FFFFFF` | `#D4E0E3` | `#A3B7BD` | `true` |
| Midnight Jazz | `#5E5966` | `#C0B5D8` | `#352F41` | `#423B50` | `#B5ACCB` | `#FFFFFF` | `#DED5ED` | `#AFA9CA` | `true` |
| Forêt nocturne | `#596058` | `#A6C9B6` | `#293C31` | `#344A3D` | `#9FBDAE` | `#FFFFFF` | `#CBE3D5` | `#97BBAA` | `true` |
| Ambre | `#665C54` | `#D3BC9D` | `#3B3227` | `#4A3F30` | `#C5B299` | `#FFFFFF` | `#EADBC4` | `#C0B093` | `true` |
| Rose poudré | `#BBAEB3` | `#7D606A` | `#F1ECED` | `#F0EAEB` | `#856A75` | `#FFFFFF` | `#5A3A45` | `#8A9695` | `false` |
| Améthyste | `#B0AAB6` | `#645672` | `#EEECF1` | `#ECE9EF` | `#6D607D` | `#FFFFFF` | `#3E2F4E` | `#8A9695` | `false` |
| Pivoine | `#BDA8B0` | `#825264` | `#F2EBED` | `#F1E9EB` | `#895D6F` | `#FFFFFF` | `#5E2B3E` | `#8A9695` | `false` |
| Lavande | `#B3B2BC` | `#6A697F` | `#EFEFF2` | `#EDEDF1` | `#737289` | `#FFFFFF` | `#45445C` | `#8A9695` | `false` |
| Velours | `#6B5D67` | `#DBB7CA` | `#443441` | `#54404E` | `#CCAEBF` | `#FFFFFF` | `#F0D7E3` | `#C8ABBD` | `true` |

**Table D — Contrastes WCAG 2.x *calculés* à partir des valeurs ci-dessus (aucune mesure sur appareil).**

| Harmonie | `onDominant` / `dominant` | `bodyText` / `neutralSurface` | `mutedText` / `neutralSurface` | `inventory` (titre) / `master` | `dominant` / `selectionAccent` |
|---|---:|---:|---:|---:|---:|
| Jazz | 11.79 | 13.99 | 6.05 | 4.13 | 7.47 |
| Funk | 9.73 | 12.31 | 5.61 | 3.99 | 5.82 |
| Swing | 10.31 | 12.75 | 5.62 | 4.05 | 6.02 |
| Classique | 9.53 | 12.68 | 5.55 | 6.92 | 5.56 |
| Minéral | 11.02 | 13.03 | 5.66 | 6.89 | 5.86 |
| Graphite | 12.25 | 14.31 | 8.01 | 7.95 | 7.54 |
| Pigments naturels | 9.68 | 11.90 | 6.54 | 6.41 | 4.84 |
| Encre et papier | 13.51 | 15.24 | 8.55 | 10.14 | 9.18 |
| Titane | 11.00 | 13.31 | 7.35 | 7.23 | 5.93 |
| Porcelaine | 8.11 | 11.03 | 6.10 | 6.67 | 6.12 |
| Obsidienne | 15.17 | 16.21 | 9.33 | 7.76 | 7.23 |
| Nocturne | 16.80 | 12.10 | 9.01 | 8.18 | 9.56 |
| Éclipse | 17.94 | 12.52 | 9.38 | 10.08 | 10.71 |
| Midnight Jazz | 16.24 | 11.64 | 8.50 | 8.47 | 8.64 |
| Forêt nocturne | 15.83 | 11.45 | 8.62 | 7.64 | 9.43 |
| Ambre | 15.91 | 12.10 | 8.98 | 8.37 | 9.29 |
| Rose poudré | 6.30 | 9.27 | 5.25 | 6.11 | 3.46 |
| Améthyste | 8.55 | 11.45 | 6.33 | 6.51 | 4.48 |
| Pivoine | 7.39 | 10.42 | 5.90 | 6.15 | 3.95 |
| Lavande | 5.90 | 8.82 | 5.00 | 5.45 | 3.53 |
| Velours | 14.61 | 11.26 | 8.43 | 7.60 | 8.73 |

Minima sur les 21 harmonies : 5.90 · 8.82 · 5.00 · 3.99 · 3.46.

### CHR-02 — Composition territoriale

- **Finalité :** Donner à l'arbre une hiérarchie visuelle par territoires imbriqués qui se dissolvent vers la colonne des valeurs.
- **Besoin :** Lisibilité de l'imbrication sans bordures, ombres ni séparateurs ; continuité de la surface de travail.
- **Justification :** UX-01 (C1, C2) ; UX-02 (C1, C2) ; contrat de composition (équations ci-dessous) ; UX-04.
- **Comportement attendu :** composition en **5 passes, dans cet ordre** (ordre de peinture du viewport `_RenderChromaticWorkSurface`) :
  1. **Fond maître plein cadre** (viewport entier, pas une « carte » flottante), couleur `master` — uniforme.
  2. **Territoires** (un par span de zone, nest croissant ; `nestLevel == 0` = coque maître **non peinte**) : rectangle arrondi (rayon **12**), dégradé **vertical** `[couleur du territoire parent → couleur propre @ 11 % → propre @ 100 %]` (**fusion supérieure 11 %** de la hauteur) ; la couleur « parent » est celle de la zone englobante (maître si le parent est de nest 0).
  3. **Densité 60 %** : **un seul** `saveLayer` d'alpha 0,60 autour de **tous** les territoires (jamais d'alpha par niveau — l'alpha cumulé assombrissait l'imbrication, UX-02-C1).
  4. **Lumière de convergence globale** : un unique dégradé horizontal sur **tout** le viewport vers `lightConvergence`, opacité 0 jusqu'à **51 %** de la largeur, 1 à `min(79 % de la largeur ; début de la colonne des valeurs/commandes)` ; linéaire entre les deux. Équivalence : `B = lerp(M, T, 0,60 × A)` puis `C = lerp(B, L, t)` avec `t = clamp((x − 0,51) / 0,28, 0, 1)` (borne haute raccourcie si la colonne des valeurs commence avant 79 %).
  5. **Contenu fonctionnel** (lignes, titres, icônes, traits, valeurs, `+`) peint **après**, hors opacité et hors lumière.
- **Géométrie des territoires [C] :** bord **gauche** = **axe vertical du trait de branchement** dont descend la ligne de tête du groupe, c'est-à-dire l'axe de guide du parent (`leftForDepth(depth)` = 4 (padding de ligne) + 8 (slot de l'indicateur non consulté) + `TreeHierarchy.branchAxisXForDepth(depth)` = `guideAxisX(depth − 1)`) — le coude d'attache est inclus dans le territoire du groupe, le territoire d'un enfant commence sur l'axe de descente de son parent, et le parent reste visible à gauche des enfants ; racine sans branchement : bord de l'icône ; au-delà de `maxVisualIndent`, où les axes fusionnent, le bord ne dépasse jamais le bord de l'icône (décision du propriétaire du 18/12/2026, V4-REF-18-C1, RET-27) ; bord **droit** et **bas** = **peek de 4 dp** (`edgePeek`) à l'intérieur du span ; pas d'inset horizontal constant « par niveau ». Zones filtrées par le **rôle** (CHR-04), pas par la profondeur.
- **Conditions :** Surface de travail des quatre espaces ; recalcul à l'ouverture/repli (spans sur les lignes visibles, y compris slots de path Actions via `nestBoost`) ; synchronisation au défilement (`markNeedsPaint`).
- **Règles et paramètres :** `AppearanceDefaults` fixes : `matterDensity` 0,60 · `lightTransitionStart` 0,51 · `lightTransitionFull` 0,79 · `topFusionHeight` 0,11 · `surfaceCornerRadius` 12 · `surfaceInsetPerNest` 4 (utilisé comme `edgePeek`). Non réglables ; `presence`/`clarity` historiques ignorés.
- **États :** —
- **Exceptions :** Stock / À acheter sans descendants : surface maître seule (attendu) ; lignes balayables : fond transparent (TAC-13) ; zones `goods`/`action` : aucune surface propre.
- **Interactions :** ARB-15 ; CHR-01/04 ; TAC-13 ; ARB-16 (`nestBoost`) ; ARB-09 (colonne des valeurs).
- **Applicabilité espaces :** Les quatre (**C**).
- **Données / persistance :** Préférence d'harmonie uniquement.
- **Critères de conformité observables :**
  - **Complet :** fond maître continu sur toute la hauteur, hors de l'arbre aussi ; imbrication alignée sur l'indentation ; colonne valeurs/`+` uniformément `lightConvergence` (mesure observée Minéral ≈ `#F7F8F6`, Δ ≤ 2) ; aucune bande grisâtre ni assombrissement cumulatif ; repli/ouverture sans saut de fond.
  - **Partiel :** composition correcte hors espace Actions (paths sans `nestBoost` → territoires plats).
  - **Incorrect :** alpha par territoire ; lumière peinte **sous** les territoires ; dégradé horizontal sur le fond maître ; carte maître centrée sur fond scaffold.
- **Références :** `tree_zone_surface.dart` ; `chromatic_harmony.dart` (`AppearanceDefaults`) ; UX-01-C1/C2 ; UX-02, C1, C2 ; `chromatic_composition_contract_test.dart`.
- **Statut décision :** Retenu — conformité graphique *observée* sur Motorola (UX-02-C2 : 4 espaces, 4 harmonies) ; **réception esthétique non déclarée**.

### CHR-03 — AppBar = Navigation = dominante

- **Finalité :** Cadre applicatif unifié par la dominante de l'harmonie.
- **Besoin :** Identité cohérente et surface de travail encadrée de façon continue.
- **Justification :** UX-03 ; **UX-03-C2** (remplace UX-03 §3 pour la navigation) ; UX-03-C3 (Δ RGB 0 sur 21).
- **Comportement attendu :** correspondance **champ de chrome → composant** (une seule source : `HarmonyChromePalettes` → `AppTheme.forHarmony`) :

  | Composant | Valeur |
  |---|---|
  | AppBar : fond / texte et icônes | `dominant` / `onDominant` ; `elevation 0`, `scrolledUnderElevation 0`, `surfaceTintColor` **transparent** ; titre 20 sp w600 |
  | Barre d'état système | `dominantDeep` (icônes claires) |
  | Barre de navigation inférieure : fond | `dominant` ; `surfaceTintColor` transparent ; élévation 0 |
  | Navigation : libellés (12 sp, w600 sélectionné / w500 sinon) | `onDominant` (blanc) |
  | Navigation : icône non sélectionnée / sélectionnée (24) | `onDominant` / `dominant` |
  | Navigation : indicateur de sélection | `selectionAccent` |
  | Barre de navigation système (Android) | `dominant` (`systemNavigationBarColor`) |
  | Fond de scaffold | `neutralSurface` |
  | FAB | fond `selectionAccent`, icône `dominant`, élévation 3, cercle |
  | Cartes / dialogues / feuilles inférieures | `card` ; cartes : bord `outline`, coins 12 ; feuilles : coins supérieurs 16 |
  | Chips / sélecteurs | `chipFill` (alias d'identité synchronisés) |
  | Champs : focus | rôle `active` (CHR-06, issu de `focusAccent`) |
  | Textes | `bodyText` (principal), rôle `muted` (secondaire, issu de `mutedText`, CHR-06) |
  | `ColorScheme.primary` | `dominant` en expression claire ; rôle `accent` (CHR-06) en expression sombre, `onPrimary` = `dominantDeep` (V4-REF-16) |
  | Ligne sélectionnée | `selectedRow` ; lavis `selectionSoft` (conteneur secondaire) |
  | Traits d'arbre | `treeGuide` (CHR-02/ARB-03) |

  `navUnselected` subsiste comme champ **legacy** (UX-03 §3), **non utilisé** par la navigation depuis C2.
- **Conditions :** Toujours ; reconstruit immédiatement au changement d'harmonie (`ListenableBuilder` sur `AppearancePreferences`).
- **Règles et paramètres :** `Brightness` Material = expression de l'harmonie ; `useMaterial3` ; pas de système de thème parallèle ; `SystemUiOverlayStyle` aligné sur la dominante.
- **États :** claire / sombre.
- **Exceptions :** pastille de geste système Android claire au-dessus de la barre (comportement OS) ; sémantiques non identitaires conservées (`sentimentalHeart`, erreurs Material, accents de guide legacy).
- **Interactions :** CHR-01/05 ; DEM-01 ; NAV-01 ; TAC-13.
- **Applicabilité espaces :** Shell (**C**).
- **Données / persistance :** Préférence d'harmonie.
- **Critères de conformité observables :** **Complet :** AppBar et navigation = `dominant` (Δ RGB **0** mesuré sur 21 harmonies, UX-03-C3 ; Graphite partiel) ; libellés/icônes non sélectionnés blancs ; indicateur `selectionAccent`. **Incorrect :** barre de navigation sur `neutralSurface` (UX-03 historique) ; tint M3 non transparent ; thème parallèle.
- **Références :** `app_theme.dart` ; `harmony_chrome.dart` ; UX-03 ; UX-03-C2 §2-3 ; UX-03-C3 §4.1.
- **Statut décision :** Retenu — navigation selon **C2**.

### CHR-04 — Rôles titres / icônes / surfaces

- **Finalité :** Colorer un titre, son icône et son territoire selon la **nature informationnelle** de l'élément.
- **Besoin :** Discrimination perceptuelle des natures sans dépendre de la profondeur ni ajouter de badge.
- **Justification :** UX-01 §2.2, §4 ; UX-02-C2 §3 (icône = titre) ; UX-03-C3.
- **Comportement attendu :**
  1. **Détermination du rôle (`chromaticRoleFor`) [C] :** feuille Action → `action` ; `item` → `goods` ; `item_container` → `containingGoods` ; `location` : racine permanente → `inventory` ; avec **au moins un enfant direct** `item`/`item_container` → `materialContext` ; sinon (y compris enfants **non encore chargés**) → `intermediateLocation`. En Stock/À acheter, les feuilles matérielles partagent le rôle `goods`.
  2. **Rôle → surface (`surfaceZoneForRole`) :** `inventory` → `master` ; `intermediateLocation` → `structuralParent` ; `materialContext` → `materialContext` ; `containingGoods` → `materialContainer` ; `goods` et `action` → **aucune** surface propre.
  3. **Titre = icône :** l'icône d'un nœud (glyphe ou SVG) et son titre utilisent **la même couleur de rôle** (`inventoryTitleColorForNode`) ; idem pour l'icône dynamique du champ rapide et les icônes d'action sœur ; la photo miniature remplace l'icône (ICO-05). Les **traits** de liaison, boutons `+` et indicateurs de rappel restent hors recoloration (`treeGuide` / accents d'attache legacy) ; leur lisibilité relève de CHR-06 (V4-REF-16-C1).
  4. **Jamais selon la profondeur seule** ; aucune progression pâle → foncé imposée.
  5. **Valeurs :** couleurs par harmonie = **tables A (titres) et B (surfaces)** de CHR-01. La table A donne les couleurs d'identité ; la couleur affichée est leur résolution lisible (CHR-06.6) : identique quand elle est conforme, sinon seule sa luminosité change. *(Les teintes C7 `#287C83`/`#4279BD`… et les titres fixes V3 `#0B3D3A`/`#3D5A73` sont historiques.)*
- **Conditions :** Lignes d'arbre, champ rapide, projection Actions.
- **Règles et paramètres :** rôles (6) : `inventory`, `intermediateLocation`, `materialContext`, `containingGoods`, `goods`, `action` ; zones (4) : `master`, `structuralParent`, `materialContext`, `materialContainer`.
- **États :** — (un emplacement change de rôle quand ses enfants se chargent).
- **Exceptions :** un emplacement dont les enfants ne sont pas encore chargés est `intermediateLocation` jusqu'au chargement.
- **Interactions :** CHR-01/02 ; ICO-05 ; ARB-15.
- **Applicabilité espaces :** Les quatre (**C**) ; rôle `action` : Actions (**S**).
- **Données / persistance :** —
- **Critères de conformité observables :** **Complet :** titre et icône même couleur de rôle ; deux emplacements de même nature, même teinte quelle que soit la profondeur. **Incorrect :** couleur dictée par la profondeur ; icône ≠ titre ; traits recolorés par rôle.
- **Références :** `chromatic_harmony.dart` (`chromaticRoleFor`, `surfaceZoneForRole`) ; UX-01 ; UX-02-C2.
- **Statut décision :** Retenu.

### CHR-05 — Continuité de démarrage

- **Finalité :** Continuité visuelle et chromatique entre le lancement Android, le chargement d’Inventory et l’interface principale.
- **Besoin :** Le fond, le logo et le chrome de démarrage suivent l’harmonie du dernier profil actif, sans résidu de l’identité pétrole historique.
- **Justification :** UX-03-C4 ; mandat de continuité chromatique au démarrage (20 décembre 2026, `RET-53`). Géométrie : CHR-07 (`RET-54`, `RET-56`, `RET-57`).
- **Comportement attendu :**
  1. **Miroir** `HarmonyLaunchCache` dans `FlutterSharedPreferences` : `appearance.harmony` (id), dominante, `dominantDeep`, `onDominant`, `selectionAccent` et les autres champs chrome déjà miroités — **pas** un réglage indépendant ; **Drift reste la source de vérité**. Resynchronisé après `load()` du profil actif, `setHarmony()`, changement de profil (`makeActive`) et restauration d’inventaire.
  2. **Natif (Android) :** 21 thèmes `LaunchTheme.<id>` + `launch_background_<id>`. Fond = dominante ; logo = pose finale ScoopInventoryBox centrée, couleurs de l’harmonie (`splash_icon_<id>`, raster 288 px non qualifié par densité, marge 29,2 %, canevas 288 dp, coins et halo dans le cercle utile 192 dp). L’icône système Android 12+ est le même raster. `MainActivity.onCreate` : `setTheme` → `installSplashScreen()` → fenêtre = `launch_background_<id>` (dominante + logo) et barres (statut `dominantDeep`, navigation dominante) → `super.onCreate()`. Thèmes `night` alignés sur le jour. `NormalTheme` ne réimpose plus le fond Minéral.
  3. **Splash système Android 12+ :** `SplashScreen.setSplashScreenTheme(LaunchTheme.<id>)` persiste le thème pour le **prochain** démarrage à froid, après sync du miroir, en `onCreate` et en `onStop`. L’API ne restyle pas le splash déjà affiché.
  4. **Flutter :** `main()` lit le miroir **avant** `runApp`. L’écran de chargement reprend la dominante et le même logo coloré, à la même pose, position et proportion apparente. Aucune animation, aucun indicateur supplémentaire. L’interface s’ouvre dès la fin du chargement réel.
  5. **Repli :** miroir absent/invalide → **Minéral** (`#293E52`). Mise à jour de l’APK : miroir conservé.
  6. **Icône de lanceur :** fond adaptatif fixe Minéral `#293E52` ; pose finale ScoopInventoryBox selon le chrome Minéral (traits blancs, halo `#ADBFD2`). Non dynamique par harmonie — limite plateforme.
  7. **Contrainte de build :** `LaunchTheme` ne doit pas parenter `LaunchTheme.mineral` (cycle `ResourceCycle`) ; le défaut Minéral est inliné dans les `styles.xml` (DEM-01).
- **Conditions :** Android. Le thème persisté s’applique au lancement suivant, pour les deux profils, dès lors que le miroir a été écrit par le profil actif.
- **Règles et paramètres :** 21 thèmes ; splash natif et chargement Flutter = même pose finale ; canevas apparent 288 dp, marge 29,2 % ; traits ≥ 4,5 sur la dominante ; halo ≥ 3,0 (seuil graphique) ; aucune temporisation artificielle.
- **États :** miroir présent / absent ; thème splash persisté / non encore persisté.
- **Exceptions :** icône de lanceur non dynamique ; premier démarrage avant toute persistance du thème (repli manifeste Minéral) ; le splash déjà à l’écran n’est pas recoloré ; variation OEM résiduelle possible.
- **Interactions :** CHR-01/03/06/07 ; DEM-01 ; SAU-02 (restauration → resync) ; SAU-03 ; ENV-01 (harmonie du profil actif).
- **Applicabilité espaces :** Application.
- **Données / persistance :** `SharedPreferences` (miroir) + thème splash persisté par le système + Drift (référence).
- **Critères de conformité observables :** **Complet :** splash (après thème persisté), fenêtre Activity et chargement Flutter = dominante du dernier profil actif et même pose finale centrée ; changement d’harmonie ou de profil visible au lancement suivant ; plus de pétrole `#0B3D3A` ni de menthe `#76ADA4` sur lanceur. **Incorrect :** logo absent du splash puis apparition Flutter ; rupture de position, de proportion ou d’harmonie entre splash et chargement ; animation au démarrage ; `NormalTheme` Minéral entre splash et Flutter ; miroir traité comme réglage autonome.
- **Références :** `harmony_launch_cache.dart` ; `HarmonyLaunchCache.kt` ; `MainActivity.kt` ; `inventory_launch_mark.dart` ; `scoop_inventory_box.dart` ; UX-03-C4 ; CHR-07.
- **Statut décision :** Retenu. Implémentation présente (V5-CONS-08) ; cold start 14234 non observé (appareil en veille) ; réception en attente.

### CHR-06 — Lisibilité des premiers plans

- **Finalité :** Garder lisibles les textes, valeurs, icônes et commandes dans chaque harmonie, claire ou sombre.
- **Besoin :** Les alias d'identité (`dominant`, `dominantDeep`, `focusAccent`) étaient employés comme couleur de premier plan ; dans les harmonies sombres, ils sont quasi noirs sur des surfaces sombres (ratio ≈ 1:1) ; dans les harmonies claires, `focusAccent` et `mutedText` sont insuffisants sur les territoires teintés.
- **Justification :** V4-REF-16 (décision du propriétaire : corriger les contrastes insuffisants en exploitant le système chromatique existant).
- **Comportement attendu :**
  1. **Source unique :** `HarmonyForegrounds.of(harmonie)` dérive des rôles de premier plan à partir des couleurs de l'harmonie ; `InventoryColors.applyAppearance` les publie (`accent`, `strong`, `mintDeep` = `active`, `mutedText` = `muted`, `actionAccent`, `heart`, `alert`) ; `AppTheme.forHarmony` les applique au thème Material.
  2. **Rôles et bases :** `accent` (commandes et icônes) = `dominant` en clair, `selectionAccent` en sombre ; `strong` (valeurs et textes appuyés) = `dominantDeep` en clair, `bodyText` en sombre ; `active` (validation, focus, insertion, sélection) = `focusAccent` ; `muted` = `mutedText` ; sémantiques : Action terracotta `#C16B48`, cœur `#D32F2F`, alerte `#FF5252`.
  3. **Seuils :** ratio WCAG ≥ **4,5** pour les rôles portant du texte ou de petites icônes, ≥ **3** pour le cœur (graphique), contre **chaque** surface de l'harmonie : `neutralSurface`, `card`, `chipFill`, `selectedRow`, `selectionSoft`, `master`, territoires composés à 60 % (CHR-02), `lightConvergence`.
  4. **Ajustement minimal :** une couleur conforme reste inchangée. Sinon, les rôles d'identité glissent vers `bodyText` (puis noir ou blanc) ; les rôles sémantiques ne changent que de luminosité (teinte et saturation conservées).
  5. **Surfaces inchangées :** `petroleum` / `petroleumDark` restent la dominante pour les fonds (bouton carré sélectionné, libellé posé sur `mint`, ombre de la cloche) ; AppBar, navigation, FAB et surfaces (CHR-01/02/03) ne changent pas.
  6. **Titres et icônes d'arbre (V4-REF-16-C1) :** chaque couleur de la table A est résolue par `HarmonyForegrounds.titles` au seuil **4,5** sur toutes les surfaces ci-dessus, en ne modifiant que sa luminosité (teinte et saturation conservées, à l'arrondi 8 bits près) ; `ResolvedAppearanceColors.title` en est la source unique. Une couleur conforme reste exacte (Classique, Minéral…) ; les six rôles restent distincts. Mesure : 31 couleurs sur 126 ajustées, la plus forte étant Swing (≈ 26 % de luminosité).
  7. **Traits de liaison (V4-REF-16-C1) :** le trait neutre (`treeGuide`) = `HarmonyForegrounds.treeStroke`, ≥ **3** sur les surfaces de l'arbre (`master`, territoires, `lightConvergence`) ; l'accent d'attache (`InventoryColors.guideAccentFor`, mélange titre legacy / trait inchangé) est porté au même seuil par la luminosité seule. Les couleurs legacy des accents sont conservées (CHR-04.3).
  8. **Pastille chiffrée de la cloche (V4-REF-16-C1) :** terracotta à la luminosité la plus proche de `#C16B48` qui atteint **3** contre la dominante de l'AppBar et porte un chiffre à **4,5** (chiffre foncé `#1A1A1A` ou blanc, selon le meilleur contraste) ; `InventoryColors.bellBadge` / `onBellBadge`.
  9. **Bouton plein (V4-REF-16-C1) :** fond `ColorScheme.primary`, libellé `onPrimary` ; inchangé en expression claire (dominante, `onDominant`) ; en expression sombre, la forme prend l'accent lisible et reste perceptible (≥ 3 sur `neutralSurface`).
- **Conditions :** Toujours ; recalculé au changement d'harmonie (mémorisé par harmonie).
- **Règles et paramètres :** `HarmonyForegrounds.textMinimum` = 4,5 ; `graphicMinimum` = 3.
- **États :** clair / sombre.
- **Exceptions :** la feuille de cloche emploie la terracotta sémantique `actionAccent`, l'arbre Actions le titre `action` de l'harmonie : distinction conservée (sémantique Action contre rôle d'arbre).
- **Interactions :** CHR-01/02/03/04 ; TAC-13 (panneau de balayage) ; TAC-07 (fréquence `N🔔`) ; BIE-02 (valeurs) ; REL-05 (cloche).
- **Applicabilité espaces :** Les quatre (**C**) et les fiches.
- **Données / persistance :** — (dérivé de la préférence d'harmonie).
- **Critères de conformité observables :** **Complet :** chaque rôle, chaque titre d'arbre, le trait neutre, les accents d'attache, la pastille et le bouton plein atteignent leur seuil dans les 21 harmonies (`harmony_foregrounds_test.dart`) ; commandes du balayage, `N🔔`, crayon, ✓ / ×, valeurs et sous-lignes visibles en harmonie sombre. **Incorrect :** premier plan égal à la dominante d'une harmonie sombre ; teinte sémantique perdue (cœur non rouge, Action non terracotta).
- **Références :** `harmony_foregrounds.dart` ; `app_theme.dart` ; V4-REF-16.
- **Statut décision :** Retenu (V4-REF-16 ; titres, traits, pastille et bouton plein : V4-REF-16-C1). Réalisé en code et en test ; qualification sur appareil et réception attendues.

### CHR-07 — Identité ScoopInventoryBox

- **Finalité :** Donner à Inventory un symbole unique : cube isométrique lumineux dans un viseur à quatre coins.
- **Besoin :** Remplacer les cadres imbriqués sur le lanceur, le splash, le chargement et la notification, sans perdre l’adaptation chromatique de CHR-05. Démarrage sobre : pose finale dès le splash natif.
- **Justification :** Mandat de refonte graphique ScoopInventoryBox (20 décembre 2026, `RET-54`). Simplification du démarrage (20 décembre 2026, `RET-56`) : l’animation n’est plus un comportement de démarrage. Harmonisation des proportions (20 décembre 2026, `RET-57`).
- **Comportement attendu :**
  1. **Pose finale :** cube tridimensionnel rigide en projection isométrique ; quatre coins de focalisation formant un cadre ouvert ; le cube occupe environ les deux tiers de la largeur du cadre ; traits épais, homogènes, extrémités arrondies ; halo autour des arêtes et des coins. Lisible à petite échelle.
  2. **Surfaces :** lanceur, splash natif, chargement Flutter et icône de notification (`ic_launcher`) : pose finale statique. Couleurs de démarrage : traits `onDominant`, halo `selectionAccent` (CHR-05). Lanceur : chrome Minéral ; occupation du symbole réduite d’environ 20 % par rapport à CONS-07, marges comparables aux icônes Android courantes ; adaptive et monochrome conservés.
  3. **Démarrage :** un seul logo centré, dès le splash natif Android. Continuité splash → chargement Flutter : même logo, même position, mêmes proportions apparentes (canevas 288 dp, marge 29,2 %, zone sûre 192 dp), même harmonie. Aucune animation, aucun indicateur supplémentaire, aucun délai artificiel. L’interface apparaît dès la fin du chargement réel.
  4. **Référence de mouvement (non exécutée au démarrage) :** trajectoire cartésienne conservée pour une éventuelle utilisation future. Repère : origine = pose finale ; `+X` droite ; `+Y` haut. Points proportionnels : entrée `(4, −8)`, montée `(4, 0)`, sommet `(−3, 4)`, retour `(2, 2)`, stabilisation `(0, 0)`. Trajectoire courbe continue ; rotation principale autour de Y ; oscillations multidirectionnelles amorties ; les quatre coins suivent le cube sans tourner ; aucune déformation ; durée de référence 1 600 ms, une seule fois.
- **Conditions :** Chargement d’Inventory. Android pour splash, lanceur et notification.
- **Règles et paramètres :** Définition identifiable dans `scoop_inventory_box.dart` (géométrie, viseur, halo, canevas de démarrage). Cube / cadre = 2/3 au repos. La trajectoire et le mouvement de référence ne sont pas implémentés au démarrage.
- **États :** chargement statique / interface.
- **Exceptions :** lanceur non dynamique par harmonie (CHR-05) ; premier démarrage avant persistance du thème (repli Minéral).
- **Interactions :** CHR-05 ; DEM-01.
- **Applicabilité espaces :** Application.
- **Données / persistance :** aucune. Raster Android régénérable par `tool/export_scoop_inventory_box_rasters.dart`.
- **Critères de conformité observables :** **Complet :** cube isométrique et quatre coins sur lanceur, splash et chargement ; un seul logo centré, sans animation ni rupture splash → Flutter ; ouverture dès la fin du chargement. **Incorrect :** animation au démarrage ; logo absent du splash ; rupture de position ou de proportion ; cadres imbriqués ; indicateur de chargement supplémentaire ; délai artificiel.
- **Références :** `scoop_inventory_box.dart` ; `inventory_launch_mark.dart` ; `inventory_app.dart`.
- **Statut décision :** Retenu. Implémentation présente (V5-CONS-08) ; cold start 14234 non observé ; réception en attente.

# 16. Navigation et conservation des contextes

### NAV-01 — Barre à cinq destinations

- **Finalité :** Changer d’espace.
- **Besoin :** Accès.
- **Justification :** V3/V4 ; cinquième destination Analyse approuvée par V5-REF-05-C2 et V5-REF-06-C1, réalisée par V5-DEV-03. La mention antérieure « quatre destinations » est remplacée ; elle ne décrit plus le produit.
- **Comportement attendu :** Biens / Stock / À acheter / Actions / Analyse ; `IndexedStack`.
- **Conditions :** Shell.
- **Règles et paramètres :** Session contrôleur par espace.
- **États :** index
- **Exceptions :** —
- **Interactions :** clearTransient selon règles.
- **Applicabilité espaces :** Les cinq
- **Données / persistance :** UI
- **Critères de conformité observables :** Onglet actif clair ; les cinq destinations sont présentes.
- **Références :** `main_navigation_screen.dart`
- **Statut décision :** Retenu
- **Qualification :** Implémenté. Cinq espaces observés sur l’appareil 14239 (V5-CONS-13), dont Analyse chargé sur un profil temporaire isolé. Réception en attente. Une preuve de test n’est pas une observation physique.

### NAV-02 — Conservation de contexte

- **Finalité :** Ne pas perdre scroll / expand.
- **Besoin :** Continuité.
- **Justification :** V4-11.
- **Comportement attendu :** État par espace conservé à la navigation. Un changement de profil (ENV-01) ouvre les espaces du profil activé à leur état initial ; il est refusé tant qu'une saisie est ouverte, qui n'est donc jamais perdue.
- **Conditions :** Changement d’onglet ; changement de profil.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Contrôleurs.
- **Applicabilité espaces :** Les cinq. Conséquence directe de NAV-01 ; le comportement de conservation n’est pas modifié.
- **Données / persistance :** UI
- **Critères de conformité observables :** Retour au même endroit.
- **Références :** V4-11
- **Statut décision :** Retenu

### NAV-03 — Navigation rappel → fiche

- **Finalité :** Depuis notif / cloche.
- **Besoin :** Prise de connaissance.
- **Justification :** §10.1.
- **Comportement attendu :** Ouvre fiche action ; acquitte si Consulter. Rappel d'un autre profil : ce profil est d'abord activé (ENV-01, RAP-04 point 9).
- **Conditions :** `reminder_id`, ou clé native `<profil>:<rappel>` (RAP-05).
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** ack
- **Critères de conformité observables :** Fiche visible.
- **Références :** contrats
- **Statut décision :** Retenu

---

# 17. Persistance, sauvegarde et restauration

### SAU-01 — SQLite Drift

- **Finalité :** Vérité locale.
- **Besoin :** Offline.
- **Justification :** V3/V4.
- **Comportement attendu :** `schemaVersion` 26 (fondations d'Analyse, V5-DEV-01 ; montée 25 → 26 en une transaction avec copie de sûreté `inventory.pre-v26.sqlite`) ; Engine only writes ; `from < 20` recreate. **Une base par profil** (ENV-01) : Domestique à l'emplacement historique, Entreprise sous `profiles/business/` ; mêmes schéma et moteur ; aucune requête ne lit deux bases.
- **Conditions :** App.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Backup.
- **Applicabilité espaces :** —
- **Données / persistance :** DB file
- **Critères de conformité observables :** Intégrité CHECK.
- **Références :** `inventory_database` ; testing
- **Statut décision :** Retenu

### SAU-02 — Backup `.invbackup`

- **Finalité :** Export / import local.
- **Besoin :** Portabilité et récupération.
- **Justification :** V2 M5.2/M5.3-A (protocole) ; V3-05 ; V4 ; V5-DEV-01 (data schema **11** courant).
- **Comportement attendu :** Format 2 ; data schema courant **11** (imports 1–11 ; `node_documents` des données 1–10 converti en documents et associations comme à la migration 26) ; SHA-256 payload ; médias référencés, y compris les documents sans association ; dictionnaire/glyphes **hors** backup ; orientation (`environment.contexts`, ENV-01), liens d'identité des structures (`environment.links`, ENV-03), confirmation des structures (`environment.unconfirmed`, `environment.confirmation`, ENV-06) et révision de structure (`environment.structure`, ENV-02) exportés et restaurés avec les autres préférences, sans changement de format ; la clé retirée `environment.stock_suggestions` (V4-REF-18) d'une sauvegarde antérieure est restaurée telle quelle et ignorée (V4-REF-19). **Sauvegarde :** chaque profil **existant** peut être sauvegardé individuellement ; une commande unique sauvegarde tous les profils existants, un fichier indépendant par profil, sans créer un profil absent. L'export d'un profil contient ses seules données. Nom de fichier : `Inventory-<Profil>-AAAA-MM-JJ.invbackup` ; une seconde sauvegarde du même jour ajoute `-2`, `-3`… sans écrasement. Les métadonnées techniques restent dans le fichier. **État de protection**, par profil existant : date de la dernière sauvegarde réussie, disponibilité effective du fichier, modifications depuis cette sauvegarde, nécessité éventuelle d'en refaire une. Quatre états : à jour, à actualiser, inaccessible, aucune. Un historique d'export ne suffit pas : le fichier doit encore être lisible. **Invitation :** lorsque le patrimoine a changé depuis la dernière sauvegarde, ou qu'aucune sauvegarde n'existe alors que le profil a un contenu utilisateur, une bulle (MSG-01) invite une fois pour cette empreinte ; pas de rappel fondé seulement sur le temps, pas d'Action artificielle. **Emplacement :** dossier dédié persistant, privilégié `Documents/Inventory/Sauvegardes` ; l'utilisateur peut le connaître, l'ouvrir et le modifier sans le rechercher à chaque sauvegarde. Si le stockage Android l'exige, un sélecteur de dossier ou, pour un seul profil, le sélecteur de fichier existant. Distinction fichiers sur l'appareil / copies sur support ou fournisseur externe. **Restauration :** le profil actif seulement ; elle remplace sa base, ses médias et ses préférences, jamais celles de l'autre profil. Toute sauvegarde, y compris antérieure aux profils, peut être restaurée dans l'un ou l'autre profil ; la confirmation nomme le profil remplacé et avertit, en couleur d'erreur, quand l'orientation de la sauvegarde ne comprend pas l'usage du profil (rien n'est converti). Restauration : confirmation explicite ; journal **`pending` → remplacement SQLite → `db_ready` → vérif médias → `committed`** ; échec avant remplacement = inventaire antérieur conservé ; recovery selon état. Post-restore rappels : annulation des seuls rappels du profil restauré + `reconcile` de ce profil. Export SAF non chiffré averti. En cas de sauvegarde de plusieurs profils, le résultat de chacun est nommé.
- **Conditions :** Paramètres.
- **Règles et paramètres :** Plafond sécurité historique 512 Mio (V2) ; chemins relatifs sanitizés.
- **États :** pending / db_ready / committed / unreliable
- **Exceptions :** Import V1 sans médias conservé (compat). Normalisations d'import limitées aux formats qui les justifient : Contenant historique → bien contenant sans valorisation (V1) ; valorisation financière de 0 $ → aucune **uniquement** pour les données de schéma 1 (défaut de création antérieur à dev-17, `RET-43`) ; à partir du schéma 2, toute valorisation enregistrée (aucune, 0 $, montant, sentimentale) est restituée à l'identique (BIE-02, V4.1-REF-22).
- **Interactions :** Scheduler ; médias BIE-05/06 ; valorisation BIE-02.
- **Applicabilité espaces :** —
- **Données / persistance :** Fichier + staging
- **Critères de conformité observables :**
  - **Complet :** roundtrip métier + médias, valorisations comprises (0 $ explicite conservé) ; recovery ne laisse pas d’écritures en `unreliable` non signalé.
  - **Incorrect :** succès UI avant `committed` ; perte silencieuse si échec mid-restore.
- **Références :** `backup_contract` ; M5.2 ; M5.3-A
- **Statut décision :** Retenu

### SAU-03 — Préférences d’apparence

- **Finalité :** Harmonie choisie.
- **Besoin :** Personnalisation.
- **Justification :** UX-03.
- **Comportement attendu :** Drift appearance + miroir launch. **Par profil** (ENV-01) : chaque base garde son harmonie ; seule celle du profil actif est appliquée et recopiée dans le miroir de lancement ; un changement de profil applique la sienne.
- **Conditions :** Paramètres.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** CHR-05
- **Applicabilité espaces :** —
- **Données / persistance :** DB + SharedPreferences
- **Critères de conformité observables :** Persiste après restart.
- **Références :** `appearance_preferences`
- **Statut décision :** Retenu

---

# 18. Paramètres et préférences

### PAR-01 — Écran Paramètres

- **Finalité :** Réglages, diagnostic des rappels, opérations sur les données et accès à l'assistance.
- **Besoin :** Contrôle utilisateur ; vue d'ensemble de l'état sans parcourir une page unique.
- **Justification :** V3/V4 ; organisation hiérarchique (audit `v4.1-ux-aud-01`, arbitrages A1 à A7 du propriétaire, 19 décembre 2026 ; **RET-46**, **RET-47**).
- **Comportement attendu :**
  1. **Accueil.** Menu ⋮ → Paramètres ouvre une page d'accueil qui ne modifie rien : une ligne par rubrique (icône, titre, résumé d'état succinct, chevron), répartie en groupes qui ne sont que des séparations visuelles, sans niveau de navigation supplémentaire. Ordre : **Préférences** (Profil, Apparence) ; **Rappels et notifications** ; **Données** (Sauvegarde et restauration) ; **Assistance** (Aide, À propos). Les résumés sont relus au retour d'une page et au retour au premier plan.
  2. **Profil** (page dédiée, remplace la page Orientation, **RET-49**). Correspondances en attente (« À relier », par espace) en tête de page ; explication ; les deux profils (ENV-01), l'actif marqué, « Ouvrir » sur l'autre, « Pas encore créé » s'il n'existe pas ; indicateur pendant l'activation ; refus et échecs signalés par message (MSG-01). Résumé : nom du profil actif ; nombre d'éléments à relier, signalé en couleur d'erreur.
  3. **Apparence** (page dédiée). 21 harmonies par famille, présentées en grille compacte de cases carrées homogènes et entièrement sélectionnables ; quatre colonnes sur l'appareil de référence, adaptation aux autres largeurs ; chaque case a pour fond la dominante de l'harmonie, trois cercles des surfaces `master`, `materialContext` et `materialContainer`, et le nom centré en `onDominant` (une ligne si simple, jusqu'à deux lignes complètes si composé, sans coupure de mot ni troncature) ; sélection discrète sans déplacement des autres éléments ; application immédiate (SAU-03). Résumé : nom et aperçu chromatique de l'harmonie courante.
  4. **Rappels et notifications** (page dédiée). Configuration assistée, sans réglage métier propre à Inventory (les rappels se règlent depuis l'action, FIC-04) : aperçu représentatif d'une notification (titre de l'action et bien associé, commandes Consulter / Reporter / Vu), sans prétendre reproduire l'apparence système ; conséquences de l'état des capacités sur l'affichage et le déclenchement ; groupes **Essentiel** (Notifications, Horaires précis, Fonctionnement en arrière-plan), **Présentation** (Bannière de notification, Son, Vibration, Écran verrouillé, Bannière persistante), **Contexte** (Ne pas déranger, Transitions d'écran) ; statut Disponible / Limité / Désactivé / À vérifier ; intervention indiquée lorsqu'une capacité n'est pas disponible ; renvois vers les réglages Android et relecture au retour ; essai (immédiat, différé, retrait). L'« Alerte plein écran système », non utilisée (RAP-05), n'est pas présentée (**RET-47**). Résumé : « Tout est disponible », ou les insuffisances essentielles distinguées des options limitées ou désactivées ; un statut illisible (« À vérifier ») n'est pas une insuffisance. Les contrats temporels des rappels sont inchangés.
  5. **Sauvegarde et restauration** (page dédiée). Trois responsabilités : état de protection et commandes de sauvegarde ; emplacement et accès aux fichiers ; restauration. L'état est présenté pour chaque profil existant (SAU-02). Chaque commande sous son explication ; échecs et avertissements persistants sous la commande concernée, « Réessayer » pour la restauration (MSG-01). Résumé d'accueil : à jour, à actualiser, inaccessible, ou aucune sauvegarde disponible.
  6. **Aide, À propos** : pages inchangées ; l'Aide reste aussi atteignable par le menu ⋮ (IDN-04).
- **Conditions :** Menu ⋮, dans les quatre espaces.
- **Règles et paramètres :** Une page par responsabilité ; l'accueil ne porte aucune commande.
- **États :** Opération de sauvegarde ou de restauration en cours : quitter la page est refusé (retour système ou flèche), avec un message temporaire ; possible dès la fin de l'opération.
- **Exceptions :** Contrôleur de profils, scope d'apparence ou planificateur absents (tests) : la rubrique correspondante n'est pas affichée.
- **Interactions :** CHR ; ENV-01 à ENV-03 ; RAP-05 ; SAU-02 ; SAU-03 ; MSG-01.
- **Applicabilité espaces :** —
- **Données / persistance :** Préférences ; aucun état propre aux Paramètres.
- **Critères de conformité observables :**
  - **Complet :** accueil sans commande, groupes et résumés présents ; chaque rubrique ouvre sa page ; Profil, Apparence et sauvegarde inchangés dans leurs effets ; page Rappels : aperçu, groupes, conséquences, interventions, diagnostic et essais ; retour refusé pendant une opération.
  - **Incorrect :** commande de sauvegarde ou de restauration visible hors de sa page ; carte « Alerte plein écran système » ; niveau de navigation pour un groupe ; page quittée pendant une opération.
- **Références :** `settings_screen` (accueil) ; `lib/app/settings/` ; RAP-04-C7 ; `v4.1-ux-aud-01` et son complément `-c1`.
- **Statut décision :** Retenu ; organisation hiérarchique approuvée le 19 décembre 2026 (A1 à A7). Aide actualisée par V5-CONS-03 (A7) : cinq espaces et usages disponibles ; relue sur 14239 (V5-CONS-13) ; réception en attente. Présentation matricielle des harmonies (V5-CONS-09, `RET-58`) : implémentée ; correction graphique V5-CONS-09-C1 installée 14236 et observée sur le Motorola ; réception en attente.

---

# 18 bis. Environnement utilisateur et assistance

Ces entrées (V4-REF-17) aident à construire l'environnement matériel sans mode, édition ni séparation de données. Elles sont distinctes de l'onboarding guidé, qui reste reporté (REP-03).

### ENV-01 — Profils Domestique et Entreprise

- **Finalité :** Séparer deux inventaires d'usage différent dans une seule application, sans mélange de données ni mécanisme parallèle.
- **Besoin :** Tenir un inventaire domestique et un inventaire d'entreprise indépendants, et passer de l'un à l'autre sans réinstallation.
- **Justification :** V4-REF-17 (contextes d'usage) ; V4-REF-21 (orientation obligatoire, **RET-40**) ; conception `v4.1-ref-aud-01` (décisions D0 à D11) et arbitrages du propriétaire du 19 décembre 2026 (D0, D3, D6, D10), réalisés par `v4.1-ref-aud-01-c1` (**RET-48**, **RET-49**).
- **Comportement attendu :**
  1. **Deux profils fixes**, **Domestique** et **Entreprise** : ni création, ni renommage, ni suppression, ni profil supplémentaire. Un seul est **actif** à la fois ; les quatre espaces, les fiches et la restauration portent sur lui. La sauvegarde peut couvrir chaque profil existant, sans changer le profil ouvert (SAU-02).
  2. **Indépendance.** Chaque profil a sa propre base, ses médias (photos, documents), ses préférences — orientation, liens et confirmation des structures (ENV-02/03/06), apparence (SAU-03) — et ses rappels. Aucune donnée métier ne passe d'un profil à l'autre : ni copie, ni propagation, ni transfert, ni migration.
  3. **Première utilisation.** Sans aucune base existante, Inventory demande de **choisir un profil** (choix exclusif, « Commencer ») avant tout autre écran ; seul le profil choisi est créé. L'autre est créé à sa **première activation**, vierge.
  4. **Constitution initiale.** Un profil créé vierge reçoit l'orientation de son usage — Domestique : **Maison ou appartement** ; Entreprise : **Entreprise** — et sa structure de base (ENV-02), une seule fois. Un inventaire déjà commencé (contenu utilisateur) n'est ni orienté ni constitué.
  5. **Changement de profil.** Paramètres › **Profil** (PAR-01) : les deux profils, l'actif marqué, « Ouvrir » sur l'autre (« Pas encore créé » s'il n'existe pas). Le changement est **refusé avec un message** tant qu'une fiche, une saisie ou une édition de la cloche est ouverte, ou qu'une activation est en cours. Après changement : arborescences du profil, à leur état initial de navigation (NAV-02), apparence du profil, message de confirmation.
  6. **Marqueur.** Le nom du profil actif figure en permanence, discrètement, sous le titre de l'AppBar, dans les quatre espaces.
  7. **Profil retenu.** Le dernier profil actif est rouvert au démarrage suivant.
- **Conditions :** Choix à la première utilisation : aucune base de profil présente. Changement : Paramètres › Profil, ou Consulter d'un rappel de l'autre profil (RAP-04, RAP-05).
- **Règles et paramètres :** Le registre des profils mémorise les profils créés et le profil actif ; il est écrit atomiquement. **Registre illisible** : aucun inventaire de remplacement n'est créé ; Inventory propose d'ouvrir l'une des bases présentes, sinon de choisir un profil si aucune base n'existe. **Base d'un profil créé introuvable** : signalée ; elle n'est jamais recréée silencieusement, l'autre base peut être ouverte. **Échec d'activation** : le profil précédent reste ouvert, message. Base historique (antérieure aux profils, sans registre) : adoptée comme profil Domestique, données inchangées.
- **États :** profil non créé · créé, inactif · actif ; registre absent · valide · illisible.
- **Exceptions :** Aucune migration ni redistribution des données existantes (D3) : une base historique devient Domestique telle quelle, y compris une orientation Entreprise déjà enregistrée. Les valeurs retirées **Travail autonome** et **Organisation** (**RET-35**) restent conservées et lues, jamais proposées. Restauration d'une sauvegarde : SAU-02.
- **Interactions :** ENV-02 ; ENV-03 ; ENV-06 ; PAR-01 ; SAU-01 à SAU-03 ; RAP-04 ; RAP-05 ; NAV-02 ; NAV-03.
- **Applicabilité espaces :** Transversale (les quatre espaces).
- **Données / persistance :** Registre `profiles.json` (support de l'application) ; base et médias de Domestique à la racine historique, d'Entreprise sous `profiles/business/` ; `app_preferences` clé `environment.contexts` dans chaque base (valeurs : `personal`, `professional`, `business`, `organization`) ; aucun schéma nouveau.
- **Critères de conformité observables :**
  - **Complet :** choix exclusif sur installation vierge, un seul profil créé ; l'autre créé à sa première activation, vierge et constitué pour son usage ; aucune donnée visible dans l'autre profil ; changement refusé pendant une saisie ; marqueur toujours présent ; profil rouvert au redémarrage ; registre illisible sans création silencieuse.
  - **Incorrect :** inventaire de remplacement créé sur registre illisible ou base manquante ; donnée, média, préférence ou rappel d'un profil visible ou modifié dans l'autre ; saisie perdue par un changement de profil ; sélecteur d'orientation multiple ; troisième profil.
- **Références :** `InventoryProfile`, `ProfileStorage`, `ProfileRegistry` (`lib/core/profiles/`) ; `ProfileController`, `ProfileSession`, `profile_screens` (`lib/app/profiles/`) ; `profile_settings_page` ; `profiles_test`.
- **Statut décision :** Retenu — V4-REF-17 ; V4-REF-21 (**RET-40**, remplacé) ; profils D0 à D11 (`v4.1-ref-aud-01`, 19 décembre 2026 ; **RET-48**, **RET-49**).
- **Implémentation :** `v4.1-ref-aud-01-c1` ; qualification : rapport correspondant (tests, compilation ; réception sur appareil en attente).

### ENV-02 — Structures hiérarchiques de base de Stock, Biens et À acheter

- **Finalité :** Donner aux trois espaces matériels un point de départ réel, aussitôt utilisable, sans imposer de structure définitive.
- **Besoin :** Ranger dès la première création dans un lieu familier, et retrouver ce lieu dans l'arborescence de chaque espace.
- **Justification :** V4-REF-17 (catalogue) ; V4-REF-19 (constitution initiale ; remplace les lieux virtuels, **RET-28**) ; V4-REF-19-C1 (référentiels hiérarchiques distinguant emplacements et biens contenants, **RET-31**) ; V4-REF-20 (constitution complémentaire de Biens et À acheter, constitution unique, nature, **RET-35**, **RET-36**, **RET-37**) ; V4-REF-21-C1 (une branche par orientation sous Inventaire, **RET-41**) ; V5-CONS-11 (arborescences pédagogiques distinctes, éléments simples, **RET-60**).
- **Comportement attendu :** Catalogue unique de lieux, réutilisé par la constitution, la propagation, la reconnaissance et l'assistance. Chaque lieu a une **identité**, une **nature** — **emplacement** (pièce, zone), **bien contenant** (meuble, appareil : un bien qui contient) ou **élément simple** (ce que le contenant peut recevoir) —, le cas échéant un **lieu parent**, et un nom par espace (« Chambre » dans Stock, « Chambre principale » dans Biens et À acheter). Référentiels sobres par orientation, chacun dans sa **branche** : un **emplacement parent d'orientation**, du nom de l'orientation, directement sous la racine permanente Inventaire de chaque espace, contient les lieux du référentiel (V4-REF-21-C1, **RET-41**). C'est un emplacement ordinaire du référentiel — lié par identité dans les trois espaces, non confirmé à sa constitution, librement renommable, déplaçable et supprimable — soumis aux mêmes règles de constitution unique, de confirmation et de propagation que les autres lieux. Orientations cumulées : deux branches distinctes sous Inventaire.
  - **Maison ou appartement** (emplacement parent « Maison ou appartement ») — Biens : Chambre principale › Bureau › Ordinateur ; Salon › Étui à guitare › Guitare, Bibliothèque › Livre ; Garage › Support de musculation › Haltères, Coffre à outils › Perceuse. Stock : Cuisine › Réfrigérateur › Lait, Garde-manger › Riz, Congélateur › Légumes surgelés ; Salle de bain › Armoire › Dentifrice ; Buanderie › Étagère › Savon à lessive. À acheter : l'union des **structures** (emplacements et contenants), chaque lieu une fois, sans élément simple ni besoin d'achat.
  - **Entreprise** (emplacement parent « Entreprise ») — Biens : Bureau › Poste de travail › Ordinateur, Classeur › Documents ; Atelier › Coffre à outils › Perceuse, Établi › Étau ; Entrepôt › Zone de manutention › Chariot. Stock : Réserve › Étagère › Matières premières, Bac de rangement › Emballages ; Espace administratif › Armoire › Papier, Tiroir › Stylos ; Espace d'entretien › Armoire › Désinfectant. À acheter : l'union des structures, sans élément simple.

  Chaque profil reçoit ainsi, dans Biens et dans Stock, trois emplacements, cinq contenants et cinq éléments simples, plus l'emplacement d'orientation. Biens et Stock sont volontairement distincts ; aucune relation n'est prédéterminée entre leurs éléments simples. Les propositions restent **non confirmées** (ENV-06) : elles ne sont pas présentées comme des possessions avérées. Aucune action, aucun rappel, aucune valeur financière, aucune quantité comptée ni aucun besoin d'achat n'est généré. Actions et Analyse n'ont pas de patrimoine initial.

  **Trois notions distinctes (V4-REF-21).** Le **référentiel initial** est la définition, dans le catalogue de code, des lieux de base de chaque orientation et de chaque espace : ce n'est pas une donnée de l'inventaire et il ne modifie rien par lui-même. Les **structures constituées** sont les nœuds ordinaires créés ou adoptés une seule fois à partir de lui, liés par identité (ENV-03) et **non confirmés** — titre en italique — tant qu'aucune intervention effective ne les a touchés (ENV-06). Les **structures de l'utilisateur** sont celles qu'il a confirmées par l'usage ou créées lui-même : affichées normalement, jamais modifiées par la constitution, la propagation ni le suivi (ENV-03). Un élément passe de la deuxième à la troisième catégorie, jamais l'inverse.

  Les structures et les éléments simples de Stock ne sont pas imposés à Biens ; ils y apparaissent quand ils servent (ENV-03), et seulement les structures. Orientations cumulées : union dans l'ordre du catalogue, chaque lieu une fois par espace. Les lieux des référentiels antérieurs (Cuisine et Chambre secondaire domestiques de Biens, Accueil, Administration, etc.) et ceux de Travail autonome, d'Organisation, Espace de travail et Production restent au catalogue pour la **reconnaissance** et l'identité ; un inventaire déjà constitué n'en reçoit aucun nouvel élément. Les noms des biens (contenants et éléments simples) constitués en Biens sont distincts dans un même profil (LIN-02). Stock peut constituer des homonymes de branches distinctes (« Armoire »). La constitution crée des **nœuds ordinaires** de la nature du lieu — emplacements ; contenants (Stock et À acheter sans quantité, Biens quantité 1 sans valorisation) ; éléments simples (Biens quantité 1 sans valorisation ; Stock niveau plein d'un produit nouvellement créé, sans quantité comptée) — marqués « fiche non consultée » (DON-06) et **non confirmés** (ENV-06) : consultables, renommables, déplaçables, supprimables, pouvant recevoir contenu et sous-éléments ; aucune catégorie permanente ne les distingue. Seul un lien d'identité (ENV-03) mémorise d'où ils viennent.
- **Conditions :** Constitution initiale d'un profil vierge, selon l'orientation de son usage (ENV-01 point 4, **RET-48**) ; restauration ou démarrage pour la correction des structures antérieures ci-dessous.
- **Règles et paramètres :** **Constitution unique.** Chaque élément d'un référentiel initial est constitué automatiquement **une seule fois** par espace : son lien est conservé durablement, indépendamment de son nom, de sa position, de sa nature et de son existence ; il n'est jamais recréé — revalidation, changement d'orientation, renommage, déplacement, suppression —, ni ses sous-lieux après suppression d'un parent ; ces garanties traversent sauvegardes et restaurations. Parcours des lieux parents d'abord, Stock puis Biens puis À acheter. Pour chaque lieu non lié, parmi les nœuds actifs de la nature attendue **directement sous le nœud du lieu parent** (la racine de l'espace pour l'emplacement d'orientation ; le nœud lié du parent, où que l'utilisateur l'ait déplacé), ainsi que, pour un lieu situé directement dans l'emplacement d'orientation, **directement sous la racine** de l'espace (la pièce que l'utilisateur y a déjà créée tient lieu de celle du référentiel ; plusieurs candidats entre ces deux niveaux → signalé) : unique nœud **de la nature du lieu** portant ce nom ou un synonyme → **adopté** (lié, ni renommé, ni déplacé, ni converti) ; nœud du même nom d'**une autre nature** → signalé, jamais adopté ni converti (**RET-37**) ; plusieurs → signalé, ni choisi ni créé ; aucun → créé, sauf bien de Biens (contenant ou élément simple) dont le nom est déjà pris (LIN-02) → signalé. Un nœud déjà lié à un autre lieu du catalogue n'est jamais candidat ; un nœud déjà lié à une structure de l'utilisateur (ENV-03) l'est, les deux identités n'en formant plus qu'une (celle du catalogue) lorsqu'elles ne désignent jamais deux nœuds d'un même espace. Les sous-lieux d'un lieu supprimé, ambigu ou non contenant ne sont ni créés ni adoptés. Correspondance de nom insensible à la casse, aux accents et au pluriel ; synonymes catalogués (Frigo, Cellier, Chambre à coucher, Chambre d'amis, Réception…). Un homonyme situé dans une autre branche est un lieu distinct. Résultat restitué par espace : créés, reconnus, signalés ; « déjà en place » sinon. **Structure plate antérieure** (V4-REF-19, Stock, **une seule fois**, tant que la préférence `environment.structure` n'indique pas une constitution hiérarchique) : chaque nœud lié **non personnalisé** d'une orientation proposée — emplacement directement sous la racine, au nom du lieu, sans icône ni photo ; son contenu n'est pas une personnalisation — est rangé sous le nœud de son lieu parent et prend la nature du lieu, identité, contenu et liens conservés ; son élément Biens intact est réaligné de même. Le « Bureau » domestique plat (lien `office`) devient le bureau de la Chambre (lien `desk`) lorsque Travail autonome n'a jamais été déclaré ; un Bureau de Chambre déjà constitué n'est retiré au profit de l'ancien que s'il est intact, à sa place ; un Bureau de Chambre personnalisé ou de l'utilisateur est conservé et l'ancien reste tel quel. Les nœuds plats d'une orientation retirée ne sont ni déplacés ni convertis. Nœud renommé, déplacé, orné ou ambigu : ni déplacé ni converti. **Structure antérieure aux branches d'orientation** (V4-REF-19-C2 à V4-REF-21, **une seule fois**, tant que `environment.structure` n'indique pas `oriented`) : dans chaque espace, chaque nœud lié d'un lieu de l'emplacement d'orientation resté **directement sous la racine** est rangé dans l'emplacement d'orientation, constitué à la place de la première de ces pièces ou adopté (un « Maison » ou « Entreprise » de l'utilisateur sous la racine) ; identité, nom, nature, contenu, liens et état de confirmation conservés — une pièce déjà confirmée confirme son nouveau parent (ENV-06) ; une pièce déplacée ailleurs par l'utilisateur reste où elle est ; si toutes les pièces liées de l'orientation ont été supprimées ou déplacées dans un espace, aucun emplacement d'orientation vide n'y est créé. Cette correction s'applique au démarrage et après une restauration, sans rien créer d'autre — ni lieu jamais constitué, ni orientation jamais validée, ni élément du référentiel pédagogique nouveau sur un inventaire déjà constitué — ; elle rattache encore les nœuds déjà liés d'un lieu retiré du référentiel courant. Elle s'applique aussi à la validation suivante pour une structure plate (V4-REF-19), composée avec le réalignement ci-dessus. Après cette constitution, rien n'est plus réaligné ni rattaché. Un inventaire déjà commencé n'est ni orienté ni constitué (ENV-01).
- **États :** lieu non constitué · constitué (lié), non confirmé ou confirmé (ENV-06).
- **Exceptions :** Rien n'est constitué dans Actions ni dans Analyse ; cocher sans valider, retirer une orientation ou tourner l'écran ne constitue ni ne réorganise rien ; la constitution ne propage rien (ENV-03).
- **Interactions :** ENV-01 ; ENV-03 ; ENV-04 ; ENV-06 ; DON-06 ; LIN-02 ; BIE-08 ; PAR-01.
- **Applicabilité espaces :** Stock, Biens, À acheter.
- **Données / persistance :** `nodes` ordinaires ; liens `environment.links` (ENV-03) ; `environment.unconfirmed` (ENV-06) ; `environment.structure` ; catalogue de code.
- **Critères de conformité observables :**
  - **Complet :** dans les trois arborescences dès la constitution d'un profil vierge, une branche par orientation directement sous Inventaire, hiérarchie et natures du référentiel à l'intérieur (trois emplacements, cinq contenants, cinq éléments simples dans Biens et dans Stock) ; structures antérieures rattachées une fois sans doublon ; Biens et Stock distincts ; À acheter sans élément simple ni besoin fictif ; aucun doublon ni recréation à la répétition ; personnalisations et suppressions respectées ; inventaire déjà constitué inchangé.
  - **Incorrect :** lieu virtuel ou ligne de présentation ; groupe de suggestions ; recréation d'un lieu renommé, déplacé ou supprimé ; doublon d'un homonyme du même parent ; adoption ou conversion d'un nœud d'une autre nature ; choix arbitraire entre homonymes ; lieu d'orientation constitué directement sous Inventaire ; emplacement d'orientation vide recréé, ou pièce replacée après un choix de l'utilisateur ; constitution pour une orientation retirée ; création dans Actions ou Analyse ; réécriture d'un inventaire existant par le nouveau référentiel ; élément proposé présenté comme possession confirmée.
- **Références :** `EnvironmentCatalog.baseFor` ; `CataloguePlace.nameIn` ; `EnvironmentConstitution.resolve` / `uniting` ; `InventoryEngine.constituteEnvironment` / `reviseEnvironmentStructure` ; `CataloguePlace.orientation` ; `environment_stock_structure_test` ; `environment_constitution_test` ; `environment_catalog_test`. Dépendances au mono-environnement : rapport V4-REF-19 §13.
- **Statut décision :** Retenu — V4-REF-17 ; constitution V4-REF-19 (**RET-28**) ; hiérarchie V4-REF-19-C1 (**RET-31**) ; compatibilité des structures plates V4-REF-19-C2 (**RET-34**) ; trois espaces, constitution unique, nature V4-REF-20 (**RET-35**, **RET-36**, **RET-37**) ; trois notions distinctes V4-REF-21 ; branches d'orientation V4-REF-21-C1 (**RET-41**) ; arborescences pédagogiques V5-CONS-11 (**RET-60**)

### ENV-03 — Identité des structures et propagation entre les espaces

- **Finalité :** Qu'un lieu réel de l'utilisateur existe dans chaque espace où il sert, une seule fois, avec la même identité, sans écraser ses choix.
- **Besoin :** Ni recréation, ni doublon, ni association arbitraire ; cohérence structurelle de Biens, Stock et À acheter.
- **Justification :** V4-REF-17 ; identité V4-REF-18 (**RET-26**) ; continuité à l'usage V4-REF-19 (**RET-29**) ; continuité hiérarchique V4-REF-19-C1 (**RET-33**) ; propagation structurelle V4-REF-20 (**RET-36**, **RET-38**, **RET-39**).
- **Comportement attendu :** Chaque structure — emplacement ou bien contenant — constituée, adoptée, créée ou confirmée par l'utilisateur est **liée** à son nœud dans chaque espace sous une identité : le lieu du catalogue ou, pour une structure de l'utilisateur, l'identifiant de son nœud d'origine ; renommage, déplacement, changement de nature et suppression la conservent. **Référentiel structurel évolutif :** référentiels initiaux (ENV-02), structures confirmées par l'usage (ENV-06) et structures créées par l'utilisateur. **Propagation :** après une intervention de l'utilisateur qui crée une structure, y ajoute un élément, la renomme, la déplace ou en change une caractéristique — création, acquisition, déplacement de produit ou de sous-arbre, fiche —, les structures de sa branche (ses ancêtres emplacements et contenants, et elle-même) sont établies dans les deux autres espaces, du haut vers le bas, dans la même transaction, **identité, nature et hiérarchie conservées** : correspondant déjà lié → réutilisé ; sinon, sous le correspondant du parent, unique nœud disponible de même nature portant ce nom ou un synonyme → adopté ; aucun → créé, nœud ordinaire « fiche non consultée » et non confirmé (bien contenant de Biens : quantité 1, sans valorisation, **valorisable ensuite**). Exemples : Beurre rangé dans Stock Cuisine › Réfrigérateur → Biens Cuisine (créée) › Réfrigérateur (créé) ; À acheter a déjà Cuisine › Réfrigérateur ; Cave créée dans Stock → Cave dans Biens et À acheter. Les éléments simples constitués ne sont jamais propagés. Les **produits, biens simples, besoins, valeurs et actions ne sont jamais propagés** ; le produit Stock reste dans Stock. Chaque espace garde ses particularités (valorisation, niveaux, besoins). **Suivi :** les correspondants encore **non confirmés** suivent le renommage, le déplacement (sous le correspondant du nouveau parent) et la conversion d'emplacement en bien contenant de leur source, sans être confirmés ; un correspondant **confirmé** appartient à l'utilisateur : jamais modifié.
- **Conditions :** Validation effective de l'opération ; aucune écriture à la consultation ni à la sélection. Seulement lorsqu'un référentiel structurel existe (au moins une structure de base constituée une fois) : sans orientation, les espaces restent indépendants. La constitution et la propagation elles-mêmes ne déclenchent aucune propagation.
- **Règles et paramètres :** Correspondant déjà lié, même supprimé depuis : jamais recréé, et rien n'est propagé sous lui (**RET-39**). Un bien contenant de Biens n'est adopté que sous le correspondant de son parent (**RET-38**). Plusieurs candidats, nœud du même nom d'une autre nature, ou nom de bien déjà pris (LIN-02) : branche **en attente** dans cet espace, jamais d'association arbitraire ni de doublon ; signalée dans Paramètres (« À relier », avec l'espace, en tête de la page Profil et dénombrée sur l'accueil, PAR-01) et retentée au prochain usage. Une structure déjà liée sous une autre identité est réutilisée lorsque les deux identités ne désignent jamais deux nœuds d'un même espace (une seule identité subsiste, celle du catalogue le cas échéant) ; deux éléments distincts de l'utilisateur gardent chacun leur correspondant. L'opération elle-même n'est jamais refusée pour cette raison. Supprimer une source ne supprime pas ses correspondants. La conversion d'un contenant en bien simple et le réordonnancement des frères ne sont pas propagés. Les structures des versions antérieures sont propagées à leur prochaine utilisation, sans migration de masse. Échec de l'opération : annulation complète, propagation comprise.
- **États :** non établi · en attente (ambiguïté, nature, LIN-02) · établi (lié).
- **Exceptions :** Lors du réalignement unique d'une structure plate (ENV-02), l'élément Biens intact est rangé sous l'élément Biens de son parent et prend la nature du nœud Stock ; une branche réalignée qui contient déjà des produits est propagée.
- **Interactions :** DON-02 ; DON-06 ; ACH-03 ; REL-04 ; ENV-02 ; ENV-04 ; ENV-06 ; LIN-02 (jamais contournée) ; BIE-02 ; BIE-08 ; OUV-01 (non tranché : la résolution n'exige pas l'unicité des noms d'emplacements).
- **Applicabilité espaces :** Stock, Biens, À acheter (dans les deux sens).
- **Données / persistance :** `app_preferences` clé `environment.links` (espace → identité → nœud ; identité = lieu du catalogue ou `u:<nœud d'origine>` ; JSON tolérant ; lien vers un nœud absent conservé comme trace de la suppression). Sauvegardés et restaurés comme les autres préférences, sans changement de schéma ni de format.
- **Critères de conformité observables :**
  - **Complet :** seule la branche utilisée établie, hiérarchie et natures conservées ; correspondants existants réutilisés ; suppressions respectées ; correspondants non confirmés suivant leur source, confirmés intacts ; liens conservés à la sauvegarde ; attente signalée.
  - **Incorrect :** propagation d'un produit, besoin, valeur ou action ; propagation par la constitution, la consultation ou sans orientation ; synchronisation systématique ; nature convertie ; doublon d'un homonyme ou d'un nom de bien ; association à l'un de plusieurs candidats ou par seul nom à un nœud d'une autre nature ; recréation après suppression ; modification d'un correspondant confirmé ; échec de l'opération de l'utilisateur à cause de la propagation.
- **Références :** `InventoryEngine._propagate` / `_followCorrespondents` / `pendingCorrespondences` / `correspondingPosition` / `placeOfLinkedNodes` ; `EnvironmentConstitution.resolve` / `uniting` ; `EnvironmentLinks.merging` ; `environment_stock_structure_test`.
- **Statut décision :** Retenu — V4-REF-17 ; identité V4-REF-18 (**RET-26**) ; continuité à l'usage V4-REF-19 (**RET-29**) ; continuité hiérarchique V4-REF-19-C1 (**RET-33**) ; réalignement V4-REF-19-C2 (**RET-34**) ; propagation structurelle V4-REF-20 (**RET-36**, **RET-38**, **RET-39**)

### ENV-04 — Présélection prédictive de la position

- **Finalité :** Placer d'emblée un objet là où il se range d'après son nom.
- **Besoin :** Gagner du temps sans perdre le contrôle.
- **Justification :** V4-REF-17 ; présélection directe V4-REF-19 (**RET-30**) ; destinations hiérarchiques V4-REF-19-C1 ; position correspondante à l'acquisition V4-REF-20 ; réutilise le résolveur de concepts (ICO-01, LIN-04).
- **Comportement attendu :** Le concept élu pour le titre désigne des **genres de lieux** par ordre de pertinence (Café → garde-manger, cuisine ; Lait → réfrigérateur, cuisine ; Shampooing → salle de bain ; Papier imprimante → armoire à fournitures, bureau ; Chemise → commode, chambre ; Perceuse → armoire à outils, atelier…), rapprochés des **nœuds réels** — emplacements et biens contenants — par lien d'identité, sinon par nom ou synonyme selon leur nature (« Bureau » emplacement = pièce de travail ; bien contenant = meuble). Des lieux de structures différentes peuvent partager un genre. Entre plusieurs nœuds du meilleur genre, celui dont un ancêtre est lui aussi adapté l'emporte (le réfrigérateur de la cuisine plutôt que celui du garage). Ainsi Café → Cuisine › Garde-manger ; Lait → Cuisine › Réfrigérateur ; Shampooing → Salle de bain. Lorsque le meilleur groupe correspond à **un seul** nœud, il est **présélectionné directement dans le champ Position existant** ; jusqu'à trois nœuds adaptés restent proposés sous le sélecteur, libellés avec leur parent (« Cuisine › Réfrigérateur »). Tant que l'utilisateur n'a pas choisi, la présélection suit le nom ; sans correspondance, la position par défaut revient. Tout choix explicite (sélecteur, proposition, `+`) est définitif pour la fiche. Même logique (`InventoryParentField`) à la création et à l'acquisition. **À l'acquisition**, la position qui correspond **par identité** au lieu du besoin dans l'espace de destination (ENV-03 : correspondant de la structure la plus proche du besoin qui en a un) est proposée en premier et présélectionnée ; une présélection par le nom n'est retenue qu'à l'intérieur de cette position.
- **Conditions :** Création depuis « Ajouter » sans parent contextuel (Biens, Stock) ; acquisition (toujours). Un parent contextuel (ajout dans un emplacement) n'est jamais remplacé : propositions seulement.
- **Règles et paramètres :** Ne choisit jamais l'espace (Biens/Stock) ; n'écrase ni information existante ni choix de l'utilisateur. Meilleur groupe ambigu : aucune présélection, homonymes proposés et libellés par leur chemin. La nature du produit filtre les positions possibles. Nom vidé (« créer et continuer ») : position conservée. La correspondance d'acquisition ne repose jamais sur le seul nom.
- **États :** position par défaut · présélectionnée · choisie.
- **Exceptions :** Emplacements (type) non assistés ; titre sans concept et besoin sans structure correspondante : aucune proposition ; modification de fiche et besoins À acheter : sans assistance.
- **Interactions :** ICO-01 ; LIN-04 ; ENV-02 ; ENV-03 ; FIC-02 ; ACH-03 ; REL-04.
- **Applicabilité espaces :** Biens, Stock.
- **Données / persistance :** Aucune (table d'affinités de code ; liens ENV-03 lus).
- **Critères de conformité observables :**
  - **Complet :** exemples présélectionnés ; position correspondante à l'acquisition ; choix libre et préservé ; abstention si ambigu ou inconnu.
  - **Incorrect :** second moteur sémantique ; destination virtuelle ; position ou espace imposés ou changés après un choix.
- **Références :** `EnvironmentAffinity.preselect` / `suggest` ; `InventoryParentField.preselectFromName` / `correspondenceSourceId` ; `InventoryEngine.correspondingPosition` ; `InventoryIconResolver.resolveKey` ; `environment_assistance_test`.
- **Statut décision :** Retenu — V4-REF-17 ; présélection directe V4-REF-19 (**RET-30**) ; destinations hiérarchiques V4-REF-19-C1 ; correspondance d'acquisition V4-REF-20

### ENV-05 — Arborescence Stock assistée

- **Statut décision :** **Retiré — V4-REF-19** (**RET-28**). Le groupe « Emplacements suggérés » de l'arborescence Stock, son seuil de repli automatique et sa préférence (`environment.stock_suggestions`) sont remplacés par la structure de base réelle (ENV-02). La clé éventuellement présente dans une base ou une sauvegarde antérieure est ignorée, sans effet ni erreur. Historique : rapport V4-REF-18.

### ENV-06 — Confirmation progressive des structures

- **Finalité :** Distinguer, sans les séparer, les structures que l'utilisateur a faites siennes de celles proposées automatiquement.
- **Besoin :** Voir ce qui n'a encore jamais servi, sans geste, écran ni parcours supplémentaire.
- **Justification :** V4-REF-20 ; éléments simples constitués V5-CONS-11.
- **Comportement attendu :** Les éléments générés automatiquement — constitution (ENV-02), y compris les éléments simples proposés, ou propagation (ENV-03) — sont **réels mais non confirmés**. Ils ne sont pas présentés comme des possessions avérées. Ils sont confirmés par une **intervention effective** de l'utilisateur : renommage, déplacement, ajout d'un élément à l'intérieur (création, acquisition, déplacement vers lui), modification effective d'une caractéristique (icône, photo, quantité, valorisation, document…). La confirmation remonte aux **ancêtres** (une branche utilisée est réelle) ; elle ne descend pas et ne touche ni les frères ni les correspondants des autres espaces. Un déplacement confirme l'élément et sa nouvelle branche, pas l'ancienne. Un élément créé par l'utilisateur est confirmé d'emblée. Indication visuelle discrète : **titre en italique** dans l'arborescence et dans les chemins compactés, même couleur et même graisse ; libellé d'accessibilité « (proposé) ».
- **Conditions :** Effective = l'état enregistré du nœud change.
- **Règles et paramètres :** Ne confirment pas : constitution, propagation, suivi d'une source (ENV-03), consultation de la fiche, dépliage d'une branche, sélection, réordonnancement des frères, validation d'une fiche sans changement. Distinct de « fiche non consultée » (DON-06) : chacun se lève indépendamment. Aucun nouveau parcours obligatoire ; personnalisation et suppression restent libres.
- **États :** non confirmé · confirmé.
- **Exceptions :** Inventaire d'une version antérieure : à la première constitution de cette version, les éléments liés encore exactement tels que constitués (nom et nature du lieu, sous le parent attendu, sans icône, photo, valorisation, document, action ni contenu autre que d'autres éléments de base) sont enregistrés non confirmés ; les autres, et les ancêtres de tout élément touché ou garni, sont confirmés ; une seule fois.
- **Interactions :** ENV-02 ; ENV-03 ; DON-06 ; ARB-05 ; ARB-06 ; SAU-02.
- **Applicabilité espaces :** Stock, Biens, À acheter.
- **Données / persistance :** `app_preferences` clés `environment.unconfirmed` (liste des nœuds non confirmés) et `environment.confirmation` (enregistrement initial fait) ; sauvegardées et restaurées avec les autres préférences, sans changement de schéma ni de format ; valeur illisible = tout confirmé, rien perdu.
- **Critères de conformité observables :**
  - **Complet :** éléments générés en italique, droits après intervention effective, ancêtres compris ; consultation et dépliage sans effet ; état conservé à la sauvegarde.
  - **Incorrect :** confirmation par consultation, constitution ou propagation ; nouveau geste, dialogue ou écran ; confusion avec DON-06 ; élément de l'utilisateur affiché comme proposé.
- **Références :** `InventoryNode.awaitingConfirmation` ; `InventoryEngine._confirmBranch` / `_isEffectiveChange` / `_registerFormerBaseNodes` / `unconfirmedNodeIds` ; `inventoryTitleFontStyle` ; `environment_stock_structure_test` ; `environment_assistance_test`.
- **Statut décision :** Retenu — V4-REF-20

---

# 19. Démarrage et cycle de vie applicatif

### DEM-01 — Cold start chromatique

- **Finalité :** Continuité visuelle.
- **Besoin :** Confort : dominante et chrome du dernier profil actif dès le démarrage ; un seul logo centré, dès le splash natif.
- **Justification :** UX-03-C4 ; CHR-05 actualisé (continuité chromatique au démarrage) ; CHR-07 (identité statique de démarrage).
- **Comportement attendu :** Voir CHR-05 et CHR-07. Pose finale dès le splash natif ; continuité jusqu’au chargement Flutter ; ouverture dès la fin du chargement réel.
- **Conditions :** Launch.
- **Règles et paramètres :** Aucune temporisation artificielle ; canevas de démarrage 288 dp ; marge 29,2 %.
- **États :** —
- **Exceptions :** thème splash non encore persisté ; icône de lanceur non dynamique ; OEM.
- **Interactions :** CHR-05 ; CHR-07
- **Applicabilité espaces :** App
- **Données / persistance :** prefs + thème splash persisté
- **Critères de conformité observables :** Pas de flash clair injustifié Flutter ; pas de transition Minéral imposée par `NormalTheme` ; splash natif et chargement Flutter = même logo centré ; ouverture dès la fin du chargement.
- **Références :** CHR-05 ; CHR-07
- **Statut décision :** Retenu

### DEM-02 — Package et backup Android

- **Finalité :** Identité applicative.
- **Besoin :** Sécurité / qualification.
- **Justification :** REF.
- **Comportement attendu :** Package `io.github.cometom3.inventory` ; `allowBackup=false`.
- **Conditions :** AndroidManifest.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** App
- **Données / persistance :** —
- **Critères de conformité observables :** Package exact.
- **Références :** v4-ref ; manifest
- **Statut décision :** Retenu

---

# 20. Règles transversales et invariants

### INV-01 — Pas de dates métier V4

- **Finalité :** Liberté (mémoire ≠ planification).
- **Besoin :** Philosophy / blueprint.
- **Justification :** Blueprint V4.
- **Comportement attendu :** Pas d’échéance d’action exposée ; récurrence interne OK.
- **Conditions :** V4.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP
- **Applicabilité espaces :** —
- **Données / persistance :** —
- **Critères de conformité observables :** Pas de date due UI métier.
- **Références :** `invetory-v4.md`
- **Statut décision :** Retenu

### INV-02 — Écriture métier via Engine

- **Finalité :** Intégrité.
- **Besoin :** Une source de vérité.
- **Justification :** Engineering / testing.
- **Comportement attendu :** UI → Engine → DB.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** —
- **Données / persistance :** DB
- **Critères de conformité observables :** Pas d’écriture Drift directe depuis UI.
- **Références :** testing.md
- **Statut décision :** Retenu

### INV-03 — Garde-fou retrait sous actions

- **Finalité :** Protection.
- **Besoin :** §3.5.
- **Justification :** Contrats.
- **Comportement attendu :** Refuse withdraw/delete si actions dans le sous-arbre ; retirer les actions d’abord.
- **Conditions :** Nœuds Biens.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** ACT
- **Applicabilité espaces :** Biens
- **Données / persistance :** —
- **Critères de conformité observables :** Exception métier.
- **Références :** contrats §3.5
- **Statut décision :** Retenu

### INV-04 — Local / offline

- **Finalité :** Autonomie.
- **Besoin :** Philosophy.
- **Justification :** Philosophy.
- **Comportement attendu :** Pas de compte cloud requis en V4.
- **Conditions :** —
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** —
- **Données / persistance :** Local
- **Critères de conformité observables :** Fonctionne offline.
- **Références :** Philosophy
- **Statut décision :** Retenu

---

# 3 bis / 11 bis / 12 bis — Entrées ajoutées V4-REF-06-C1

### ARB-16 — Formation, séparation et reconstruction des chaînes

- **Finalité :** Densifier les ancêtres structuraux sans perdre la navigation locale ni l’identité des segments.
- **Besoin :** Réduire la hauteur tout en permettant l’inspection d’un segment.
- **Justification :** V4-08-C2 ; V4-11-C1. **V4-REF-06-C2** conserve ces règles et les applique selon la structure, la visibilité et le déploiement, dans les quatre espaces (**ARB-05**, **RET-19**).
- **Comportement attendu :**
  1. **Éligibilité :** nœud structural (emplacement ou contenant ; jamais la racine, qui garde sa ligne — ARB-05.7, **RET-21**) qui, dans la visibilité et le déploiement courants, n’a pas à occuper une ligne propre, et qui n’est pas en révélation temporaire. Dans la projection Actions, un nœud qui héberge directement des actions n’est pas éligible. La présence de feuilles d’action plus bas dans le sous-arbre ne suffit pas à l’exclure (V4-11-C1).
  2. **Ligne propre :** nœud déplié qui affiche déjà un enfant matériel autre qu’un simple emplacement intermédiaire, ou plusieurs enfants. Il sort alors de la chaîne et conserve titre, icône et compteur (**ARB-06**).
  3. **Formation :** chaînes consécutives éligibles de longueur ≥ 2, affichées `A › B › C`. Seuil établi en V4-08-C1 et conservé.
  4. **Séparation :** toucher un segment le révèle temporairement. Une interaction ailleurs recondense la chaîne (V4-08-C2).
  5. **Reconstruction :** le repli, lorsqu’il n’y a plus d’enfants matériels affichés, rend le nœud à nouveau éligible.
  6. **Indépendance (Actions) :** ouvrir, fermer ou révéler des intentions ne pilote pas le compactage des emplacements (V4-11-C1 annule le couplage V4-11 §2.3).
- **Conditions :** Les quatre espaces, dès qu’une chaîne éligible existe.
- **Règles et paramètres :** `nestBoost = longueur − 1` ; ancrage vertical des chaînes (V4-11-C2). Chaque segment reste nommé.
- **États :** condensé · segment révélé · ligne propre.
- **Exceptions :** Chaîne de longueur 1 : pas de chemin. Aucune commande individuelle sur un chemin, dans les quatre espaces (ARB-05.8) ; dépôt sur un segment permis hors Actions. Racine : jamais condensée.
- **Interactions :** ARB-05 ; ARB-06 ; ARB-17 ; CHR ; expansion.
- **Applicabilité espaces :** Les quatre (**ARB-05**)
- **Données / persistance :** Présentation seulement.
- **Critères de conformité observables :**
  - **Complet :** chaîne ≥ 2 ; ligne propre lorsque le déploiement affiche le contenu prévu au point 2 ; révélation et recondensation ; dans Actions, indépendance des feuilles d’intention ; segments nommés.
  - **Partiel :** chemin sans territoires imbriqués.
  - **Incorrect :** lier l’éligibilité à la seule présence de feuilles dans le sous-arbre ; réserver les règles à Actions alors qu’une chaîne équivalente est éligible ailleurs.
- **Références :** V4-08-C2 ; V4-11-C1 ; V4-11-C2 ; UX-04 ; V4-REF-06-C2
- **Statut décision :** Règles retenues et généralisées (C2). E1 (retrait de « feuille d’action » comme condition de ligne propre) demeure.
- **Implémentation :** **V4-REF-14** : formation (`TreePathCompaction.condense`) et ligne propre (`mustStandAlone`) communes aux quatre espaces. Chaque espace ne fournit que l’éligibilité de ses nœuds et ce qui prolonge une chaîne : un emplacement intermédiaire (Biens, Stock, À acheter) ; une branche matérielle non-bien (Actions). Une consultation ouverte exclut aussi le nœud dans Actions.
- **Qualification :** voir **ARB-05**.

### ARB-17 — Déploiement progressif (Actions)

- **Finalité :** Ouvrir un niveau à la fois.
- **Besoin :** Éviter le déploiement massif des ancêtres d’hôtes d’action au refresh.
- **Justification :** V4-11-C1.
- **Comportement attendu :** Refresh/reload charge la projection **sans** auto-ouvrir les ancêtres liés aux Actions ; `toggleExpanded` ouvre un nœud à la fois ; `ensureExpanded` réservé aux parcours intentionnels (création, etc.) ; descendants plus profonds restent repliés jusqu’à ouverture utilisateur.
- **Conditions :** Espace Actions.
- **Règles et paramètres :** Isolation `_expanded` matériel vs `_actionsRevealed`.
- **États :** replié / ouvert niveau N.
- **Exceptions :** Parcours création pouvant forcer expansion ciblée.
- **Interactions :** ARB-16 ; NAV-02.
- **Applicabilité espaces :** Actions (règle progressive explicitée) ; les autres espaces : expand utilisateur sans auto-expand ancêtres Actions (N/A path).
- **Données / persistance :** État UI contrôleur.
- **Critères de conformité observables :**
  - **Complet :** refresh/reload sans auto-expand des ancêtres d’hôtes ; ouverture un nœud à la fois ; intentions masquées par défaut (`_actionsRevealed`) distinct de `_expanded`.
  - **Incorrect :** cascade d’ouverture au reload ; critères formulés comme « Guitare sous Support » (narration pré-ACT-04 — feuilles sous le **parent** du bien).
- **Références :** V4-11-C1 ; ACT-04
- **Statut décision :** Retenu

### ARB-18 — Compteurs — règles opérationnelles

- **Finalité :** Afficher `(N)` sur le titre des contenants.
- **Besoin :** Anticiper le contenu sans ouvrir la sous-ligne.
- **Justification :** V4-12 (réceptionné) ; API unifiée UX-04.
- **Comportement attendu :**
  - `N` = enfants matériels **directs** (`getChildren` / cache) ; **exclut** les Actions.
  - Affichage `Nom (N)` via `AppStrings.contentCount` **sans** modifier le nom stocké.
  - Visible replié et déplié ; `(0)` si vide.
  - Préchargement sans déplier : `ensureDirectChildCounts` (Biens/Stock/À acheter) ; équivalent matériel Actions.
  - Segments de path Actions : compteurs sur chaque segment `canContain`.
  - **Retiré** de la sous-ligne info.
  - Items sans compteur.
  - **Au déploiement :** `(N)` reste visible avec le titre (**ARB-06**). L’ancienne exception icon-only est **RET-18**. Masquage retiré du code par V4-REF-14. Dans un chemin compacté, chaque segment porte son compteur.
  - Sélecteur hiérarchique (FIC-02) : même libellé `Nom (N)`.
  - Actions : N = enfants matériels Biens (peut **dépasser** les lignes visibles de projection).
- **Conditions :** Types `canContain`.
- **Règles et paramètres :** `ensureDirectChildCounts` sur conteneurs visibles ; actualisation après création/move/retrait.
- **États :** null (cache non chargé → pas d’affichage) → `(N)`.
- **Exceptions :** Bref délai possible (limite V4-12).
- **Interactions :** ARB-07 ; ARB-06/08 ; FIC-02.
- **Applicabilité espaces :** Les quatre (**C** / **A** Actions matériels).
- **Données / persistance :** Cache contrôleur (non DB).
- **Critères de conformité observables :**
  - **Complet :** titres `Inventaire (2)` ; items sans `(n)` ; sous-ligne sans compteur/chemin ; sélecteur cohérent.
  - **Partiel :** compteur absent tant que cache non chargé.
  - **Incorrect :** compteur inclut des Actions ; compteur en sous-ligne uniquement.
- **Références :** V4-12 ; UX-04 D7 ; contradictions-rap E1–E11
- **Statut décision :** Retenu

### ARB-19 — Sous-ligne — contenu par espace (post V4-12)

- **Finalité :** Informations secondaires pertinentes.
- **Besoin :** Enrichir sans quitter l’arbre.
- **Justification :** V4-12 ; V3 STAB ; V4-05-C4 (branches Actions).
- **Comportement attendu :**
  - **Biens :** objectif (si ≠ Aucun) · icône image · icône document · icône d’acquisition — conjointement ; **pas** de chemin ; **pas** de compteur ; **pas** de montant. L’icône document signale des documents associés. L’icône d’acquisition (`insights`) signale des informations d’acquisition enregistrées pour ce bien, y compris une saisie sans document. Un ancêtre, ou un bien qui ne fait qu’héberger un élément, n’affiche pas l’icône d’acquisition (V5-DEV-05).
  - **Stock / Achats :** total sous-arbre pour contenants le cas échéant ; pas de nouveaux champs imposés V4-12.
  - **Actions feuilles :** origine, notes/précisions, rappel (consultation).
  - **Actions branches :** sous-ligne matériau via `InventoryInlineSheet` (geste medium) — autorisée V4-12 (levant le refus V4-05-C4 pour branches).
  - Sous-ligne vide autorisée.
- **Conditions :** Appui moyen (ARB-08 / TAC).
- **Règles et paramètres :** Alignement indentation+1 ; pass-through guides.
- **États :** ouverte / fermée / vide.
- **Exceptions :** —
- **Interactions :** OBJ-01 ; ICO ; médias.
- **Applicabilité espaces :** Commun adapté (**A**).
- **Données / persistance :** Lecture.
- **Critères de conformité observables :** Contenu conforme à l’espace ; absence de chemin/compteur en sous-ligne Biens.
- **Références :** V4-12
- **Statut décision :** Retenu (enrichit ARB-08)

### FIC-05 — Sélecteurs de fréquence — surfaces distinctes

- **Finalité :** Clarifier les UI de durée/fréquence **atteignables**.
- **Besoin :** Éviter la confusion cycle / fiche / panneau orphelin.
- **Justification :** V4-RAP-01 ; V4-15-C1 ; analyse contradictions-rap §2.5–2.6.
- **Comportement attendu :**
  1. **Tap trailing** `N🔔` (arbre Actions **et** cloche) : roulette inline **1..90** j + ✓/× — **TAC-07**.
  2. **Fiche Action** (création et modification, avec activation dans la fiche) : roulette **1..90** (+ legacy >90 en lecture) + heure/minute — **FIC-04**.
  3. **Cycle rapide** 1→3→7→14→30 : disposition **remplacée**. **V4-REF-06-C2** interdit de le réintroduire. **Q3** est résolu.
  4. **`ReminderDurationControl` / panneau nœud** : jours/semaines — **inatteignable** (`reminderEligible≡false`) — **Q5** ; contrats §4.4 « durée libre semaines » = dette.
- **Conditions :** Rappel actif pour la roulette de ligne (1). Fiche (2) : aussi à l’activation, avant qu’un rappel existe (**FIC-04**).
- **Règles et paramètres :** Plafond UI 90 j (legacy >90 conservé en lecture).
- **États :** —
- **Exceptions :** —
- **Interactions :** TAC-07 ; RAP-01 ; FIC-04.
- **Applicabilité espaces :** Actions.
- **Données / persistance :** `interval_days`.
- **Critères de conformité observables :**
  - **Complet :** (1)+(2) atteignables ; 1..90 en arbre et fiche.
  - **Incorrect :** présenter le cycle ou le panneau semaines comme surfaces courantes.
- **Références :** V4-RAP-01 ; V4-15-C1 ; contradictions-rap
- **Statut décision :** Retenu — **Q3** résolu en C2 (cycle non réintroduit). La fiche couvre aussi l’activation (**FIC-04**).

### OBJ-03 — Manipulation individuelle des précisions

- **Finalité :** Ajouter, modifier, retirer chaque point indépendamment.
- **Besoin :** Structurer l’intention sans sous-tâches.
- **Justification :** V4-15-C1.
- **Comportement attendu :** Liste à puces éditables ; ajout (`TreeStrokePlusIcon`) ; retrait (`Icons.close` / `TreeTrailingButton`) ; édition individuelle ; ordre conservé ; Action enregistrable **sans** précision ; pas de cases à cocher ni échéances par point ; plafond notes 2000.
- **Conditions :** Fiche Action (édition).
- **Règles et paramètres :** Sérialisation newline `ActionNotes` ; legacy sans `\n` → 1 point (voir OBJ-01 T2).
- **États :** 0..n points.
- **Exceptions :** Réserves T1–T4 (OBJ-01 / Q6).
- **Interactions :** OBJ-01 ; restitution sous-ligne / bulle (`ActionConsultationBody`).
- **Applicabilité espaces :** Actions.
- **Données / persistance :** `actions.notes` (pas de nouvelle colonne).
- **Critères de conformité observables :**
  - **Complet :** ajout 2ᵉ point, modif, retrait, restitution multi-puces.
  - **Incorrect :** sous-tâches / checkboxes ; troncature non signalée si Q6 = refuser.
- **Références :** V4-15-C1 ; contradictions-rap
- **Statut décision :** Retenu (subdivision OBJ-01)

### RAP-07 — Acquittement de l’attention courante

- **Finalité :** Clore la présentation d’une occurrence due.
- **Besoin :** Distinguer prise de connaissance et programmation.
- **Justification :** RAP-04-C1 §4.9–4.10.
- **Comportement attendu :** **Consulter** = ouverture effective fiche action → acquitte + retire surfaces ; **Vu** = acquittement explicite sans fiche ; pose `acknowledged_occurrence_at` ; **ne** désactive **pas** le rappel ; nouvelle case de grille ultérieure = nouvelle attention.
- **Conditions :** Attention courante (due, enabled, hors snooze, non acquittée).
- **Règles et paramètres :** Une entrée d’attention / rappel ; dismiss shade ≠ acquittement ; cold start app ≠ acquittement.
- **États :** non acquitté / acquitté (occurrence).
- **Exceptions :** —
- **Interactions :** RAP-03 ; RAP-04 ; RAP-05 ; NAV-03.
- **Applicabilité espaces :** Surfaces cloche (4) + notifs.
- **Données / persistance :** `acknowledged_occurrence_at`.
- **Critères de conformité observables :**
  - **Complet :** Consulter/Vu retire cloche+notif ; programmation inchangée ; prochaine échéance peut réalerter.
  - **Incorrect :** dismiss = ack ; ouverture app seule = ack.
- **Références :** contrats §4.9–4.10 ; RAP-04-C1/C2
- **Statut décision :** Retenu

### RAP-08 — Bulle de rappel — composition et interactions

- **Finalité :** Restituer le contexte d’attention.
- **Besoin :** Comprendre quoi / pourquoi sans perdre le fil.
- **Justification :** RAP-01-C4 ; RAP-04-C6…C8 ; V4-15-C1.
- **Comportement attendu :** Ancrage cloche (caret) ; pas de scrim ; hauteur ≤ ½ écran − caret ; sous-lignes déployées à l’ouverture ; ligne = drapeau + titre + (bien) + `N🔔` ; sous-ligne = origine · précisions puces · décompte ; commandes **Vu** / **Consulter** / crayon ; édition intervalle inline (TAC-07) ; fermer bulle = `cancelPendingEdit` (pas de commit involontaire). **Pas de Reporter** dans la bulle.
- **Conditions :** Ensemble d’attention non vide ou ouverture cloche.
- **Règles et paramètres :** Une entrée / rappel ; pas de plafond d’âge J2 ; sections Aujourd’hui / Rappels précédents.
- **États :** —
- **Exceptions :** Limites OEM.
- **Interactions :** RAP-04/07 ; OBJ-01 ; TAC-07.
- **Applicabilité espaces :** AppBar transversal.
- **Données / persistance :** Lecture attention.
- **Critères de conformité observables :**
  - **Complet :** Vu/Consulter ; multi-puces ; pastille sync ; pas de validation involontaire.
  - **Incorrect :** Reporter in-bulle présenté comme acquis.
- **Références :** RAP-01-C1…C4 ; RAP-04-C6–C8 ; contradictions-rap §5.5
- **Statut décision :** Retenu — X7

### RAP-09 — Heure souhaitée et ancrage

- **Finalité :** Ancrer la grille au matin local (personnalisable en fiche).
- **Besoin :** Prévisibilité de l’avis.
- **Justification :** Contrats §4.5 ; V4-RAP-01 ; V4-15-C1.
- **Comportement attendu :** Défaut produit **08:00** locale ; fiche : roulettes h/min ; activation → `anchor_at` ; première échéance = premier matin strictement après `anchor_at + interval_days` ; modification intervalle = nouvel `anchor_at` ; pas de rattrapage en rafale.
- **Conditions :** Rappel enabled.
- **Règles et paramètres :** `morning` calculé ; snooze orthogonal.
- **États :** —
- **Exceptions :** Inexactitude AlarmManager acceptée (contrats).
- **Interactions :** RAP-01 ; FIC-04.
- **Applicabilité espaces :** Actions.
- **Données / persistance :** `anchor_at` ; heure désirée selon schéma courant.
- **Critères de conformité observables :** Changement fréquence recalcule ; pas de file d’occurrences.
- **Références :** §4.5 ; ReminderDesiredTimeSelector
- **Statut décision :** Retenu

### RAP-10 — Désactivation et retrait de rappel

- **Finalité :** Arrêter volontairement la mémoire périodique.
- **Besoin :** Contrôle utilisateur.
- **Justification :** Contrats §4.5·4–5 ; blueprint §5.5.
- **Comportement attendu :**
  - **Retrait** (fiche « Retirer le rappel ») : suppression immédiate + cancel OS — **surface existante**.
  - **Désactivation** `enabled=false` (sans delete) : prévue par contrat ; `setReminderEnabled` **sans appelant UI** ; panneau nœud orphelin — **Q5**.
  - Cascade si action retirée ; réactivation via swipe = 7 j + nouvel `anchor_at`.
- **Conditions :** Rappel existant.
- **Règles et paramètres :** Disable ≠ delete action (concept) ; UI disable = **Q5**.
- **États :** enabled / disabled / absent.
- **Exceptions :** —
- **Interactions :** RAP-06 ; FIC-04 ; DON-04.
- **Applicabilité espaces :** Actions.
- **Données / persistance :** reminders + OS.
- **Critères de conformité observables :**
  - **Complet (retrait) :** plus de N🔔 ni planification après delete.
  - **Inaccessible :** désactiver sans retirer (état actuel — Q5).
- **Références :** contrats §4.4–4.5 ; contradictions-rap §2.6 / §5.11
- **Statut décision :** Retenu (retrait) ; désactivation = **Q5**

### RAP-11 — Occurrences et décomptes affichés

- **Finalité :** Informer sur le temps relatif à l’attention.
- **Besoin :** Lisibilité temporelle sans agenda.
- **Justification :** RAP-01-C6 ; C6 restitution.
- **Comportement attendu :** Libellés de décompte / pertinence selon règles C6 ; pas de date d’échéance métier exposée comme planning ; une attention courante à la fois.
- **Conditions :** Surfaces bulle / consultation.
- **Règles et paramètres :** Pas d’accumulation d’occurrences UI.
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP-08 ; INV-01.
- **Applicabilité espaces :** Surfaces rappel.
- **Données / persistance :** Calculé.
- **Critères de conformité observables :** Libellés cohérents ; pas de calendrier.
- **Références :** RAP-01-C6
- **Statut décision :** Retenu

### RAP-12 — Replanification et réconciliation

- **Finalité :** Maintenir la planification OS alignée sur la DB.
- **Besoin :** Fiabilité après restore / ouverture.
- **Justification :** Contrats §5/§8 ; SAU-02 ; RAP-04.
- **Comportement attendu :** Toute mutation rappel → recalcul prochaine case ; post-restore `cancelAll` + `reconcile` ; ouverture app recalcule sans écrire une fréquence nouvelle ; retards OS ne modifient pas `interval_days`.
- **Conditions :** Mutations / restore / cold start.
- **Règles et paramètres :** File durable + pont SQLite.
- **États :** —
- **Exceptions :** Limites OEM exact alarm.
- **Interactions :** SAU-02 ; RAP-05.
- **Applicabilité espaces :** Système.
- **Données / persistance :** DB + AlarmManager.
- **Critères de conformité observables :** Après restore, pas d’alarmes orphelines incohérentes ; dues réapparaissent selon policy.
- **Références :** backup_contract ; ReminderPolicy
- **Statut décision :** Retenu

### BIE-05 — Médias (photo principale)

- **Finalité :** Attacher une image au bien.
- **Besoin :** Reconnaissance visuelle.
- **Justification :** V2 M4-2a (D08) ; acquis V3 conservés.
- **Comportement attendu :** **Une** photo principale, Biens uniquement ; côté long ≤ **320 px** (V3-02 corrige le ciblage ; V2 citait 1280 — **norme = 320** / `GoodsPhotoStore.maxLongSide`) ; WebP **q80**, `keepExif:false` ; `photos/<uuid>.webp` ; remplacement atomique ; Annuler conserve l’ancienne ; suppression bien efface le fichier ; miniature **sous-ligne** 18 dp ; ne lève pas seul DON-06. Pas de galerie multi / dédup SHA (abandonnés V2).
- **Conditions :** Item Biens.
- **Règles et paramètres :** SQLite = référence uniquement (pas de BLOB).
- **États :** absente / présente.
- **Exceptions :** Capture caméra : preuve bout-en-bout historiquement limitée.
- **Interactions :** ARB-19 ; SAU-02.
- **Applicabilité espaces :** Biens (**S**) ; Stock/Achats (**N**)
- **Données / persistance :** `photo_rel_path` + fichier
- **Critères de conformité observables :**
  - **Complet :** photo fiche + miniature sous-ligne ; restore média ; long side ≤ 320.
  - **Incorrect :** BLOB SQLite ; multi-photos ; recompresser anciennes à l’ouverture.
- **Références :** V3-02 ; `goods_photo_store.dart` ; V2 M4-2a (historique 1280)
- **Statut décision :** Retenu

### BIE-06 — Documents justificatifs

- **Finalité :** Attacher des documents au bien.
- **Besoin :** Preuves / manuels / reçus.
- **Justification :** V2 M4-2b (D07) ; V3.
- **Comportement attendu :** Multi-documents Biens ; types **PDF/JPEG/PNG/WebP** ; max **15 Mo** ; copie fidèle sans recompression ; ouverture lecture seule via app Android (pas de lecteur interne) ; **ajout qualifié** : le bouton Reçus propose « Facture ou reçu d'achat » ou « Autre document », ce choix étant la qualification (R1 ; un document antérieur reste « Non qualifié », sans inférence) ; requalification depuis la liste ; **dissociation** depuis la fiche = association retirée à la validation, **original conservé** — sans autre association, il passe dans « À traiter » d'Analyse ; la suppression définitive d'un original n'a lieu que par sa suppression explicite, avec confirmation, depuis Analyse (invariant I7 de V5-REF-07, V5-DEV-04 ; remplace RET-52) ; un bien qui perdrait sa dernière preuve d'achat sans acquisition sort d'Analyse, après confirmation explicite ; icône sous-ligne si présents ; titre UI « Photo et document » / bouton Reçus.
- **Conditions :** Item Biens.
- **Règles et paramètres :** Message si > 15 Mo ; tmp nettoyés.
  - **Intégrité de l’enregistrement (D09-37, V4-REF-15-C1).** Les fichiers nouveaux sont copiés dans le dossier permanent avant la validation, la copie temporaire restant en place ; le nœud et ses documents (et la photo) sont validés dans **une seule transaction** ; les fichiers qui ne sont plus référencés (photo remplacée ou retirée) et les copies temporaires ne sont supprimés qu’**après** la validation ; un document dissocié garde son fichier (I7). En cas d’échec : aucune modification partielle, aucune référence vers un fichier absent, documents et photo existants conservés, copies nouvelles retirées, saisie conservée, nouvelle tentative sans doublon. L’annulation n’altère rien. Au démarrage, les copies temporaires laissées par une interruption sont balayées ; aucun fichier permanent n’est supprimé par ce balayage.
- **États :** 0..n docs
- **Exceptions :** Après une interruption entre la copie et la validation (ou entre la validation et la suppression d’un fichier remplacé), un fichier permanent non référencé peut subsister : aucune perte, encombrement seulement (limite consignée en V4-REF-15-C1).
- **Interactions :** ARB-19 ; SAU-02 (une référence vers un fichier absent bloquerait l’export) ; FIC-01.
- **Applicabilité espaces :** Biens (**S**)
- **Données / persistance :** `documents` + `document_links` + fichiers (schéma 26 ; `node_documents` jusqu'au schéma 25)
- **Critères de conformité observables :**
  - **Complet :** ajout/ouverture/retrait ; restore ; refus > 15 Mo.
  - **Incorrect :** recompression destructive ; docs hors Biens imposés.
- **Références :** V2 M4-2b
- **Statut décision :** Retenu

### BIE-07 — Conversion bien simple ↔ contenant

- **Finalité :** Changer la nature sans perdre l’identité.
- **Besoin :** Évolution de l’usage d’un bien.
- **Justification :** V1 dev-32 ; V2 UX-01 (switch contenant).
- **Comportement attendu :** Simple → contenant : toujours possible (même id/nom/qté/valorisation/parent). Contenant → simple : **seulement sans enfant**, sinon refus (`nodeHasChildren`) avec message d’exiger le retrait/déplacement du contenu. Transaction unique avec éventuel move. Contenant = goods-only (pas Stock/Achats).
- **Conditions :** Item Biens en modification.
- **Règles et paramètres :** Enfants jamais déplacés/supprimés automatiquement.
- **États :** item / item_container
- **Exceptions :** —
- **Interactions :** DON-01 ; ARB capacité contenir ; INV-03 si actions.
- **Applicabilité espaces :** Biens
- **Données / persistance :** `node_type`
- **Critères de conformité observables :**
  - **Complet :** conversion sans perte d’id ; refus contenant→simple si enfants.
  - **Incorrect :** conversion destructive silencieuse du contenu.
- **Références :** V1 dev-32 ; UX-CONV-02
- **Statut décision :** Retenu

### STO-03 — Référence quantitative Stock (hors unités physiques)

- **Finalité :** Mémo facultatif de quantité de référence.
- **Besoin :** Contextualiser le niveau sans reintroduire un stock comptable.
- **Justification :** V2 M2.1-C ; V4-04-C2 (niveaux).
- **Comportement attendu :** `stock_reference` entier ≥ 1 **facultatif**, fiche seulement ; **aucune** unité/coût/conversion physique exposée (D01/D02 remplacés/abandonnés). Pilotage UI = niveaux STO-01.
- **Conditions :** Produit Stock.
- **Règles et paramètres :** Sentinelle technique `stock_unit='niveau'` non affichée.
- **États :** —
- **Exceptions :** —
- **Interactions :** STO-01 ; ACH-03
- **Applicabilité espaces :** Stock
- **Données / persistance :** `stock_reference`
- **Critères de conformité observables :** Champ optionnel sans forcer d’unité ; niveaux inchangés.
- **Références :** M2.1-C ; V4-04-C2
- **Statut décision :** Retenu

### ACH-03 — Parcours d’acquisition

- **Finalité :** Transformer un besoin en bien ou stock.
- **Besoin :** Combler un manque.
- **Justification :** V2 M2.2 (D03–D06) ; V3 ; contrats §4.8.
- **Comportement attendu :** Entrées : RTL **Acquérir vers Biens** ou **Acquérir vers Stock** (destination présélectionnée, V4-REF-16) ; fiche du besoin, commandes **Acquérir vers Biens** et **Acquérir vers Stock** (mêmes destinations et mêmes icônes que le balayage ; aucune destination présumée, V4-REF-16-C1, RET-24). Écran unique → quantité acquise ; destination **Biens ou Stock**, modifiable sur l'écran ; **partiel** / **complet** ; Biens : crée bien distinct, valorisation explicite ; **prix payé ≠ valeur** (D06) ; vers Biens, quantité > 1 et prix saisi : choix explicite « Une unité » ou « Toute la quantité » (sans choix, refus) ; l'acquisition d'Analyse est écrite dans la même transaction, avec la clé de reprise qui empêche tout doublon (V5-DEV-04, S-48) ; Stock n'entre pas dans Analyse ; Stock nouveau → niveau **1** ; Stock existant → conserver **ou** remettre à 1 (D03) ; transaction unique ; rappel besoin legacy supprimé ; `purchase_events`. Position : la présélection désigne l'emplacement réel le mieux adapté au besoin (ENV-04, même logique qu'à la création) au lieu du premier emplacement ; un choix explicite n'est jamais remplacé ; acquérir dans un emplacement de base de Stock établit la continuité Biens (ENV-03) ; l'espace reste celui choisi (V4-REF-17, V4-REF-19).
- **Conditions :** Need À acheter.
- **Règles et paramètres :** Garde anti double soumission ; échec → besoin inchangé. **Homonyme Biens :** refus `duplicateGoodsName` tant qu’un bien actif homonyme existe — **pas** d’association explicite livrée (ACT-03) → **OUV-09**.
- **États :** partial / complete
- **Exceptions :** —
- **Interactions :** REL-04 ; STO-01 ; BIE-02 ; LIN-02
- **Applicabilité espaces :** À acheter → Biens/Stock
- **Données / persistance :** nodes + `purchase_events`
- **Critères de conformité observables :**
  - **Complet :** partiel/complet ; D03/D06 ; refus homonyme explicite.
  - **Partiel :** refus homonyme sans parcours « associer à l’existant ».
  - **Incorrect :** fusion/incrément silencieux ; recopier prix payé.
- **Références :** M2.2 ; §4.8 ; ACT-03
- **Statut décision :** Retenu — E14 documenté

### ACH-04 — Abandon de besoin

- **Finalité :** Renoncer à un besoin.
- **Besoin :** Nettoyer la liste.
- **Justification :** V3 ; §4.8.
- **Comportement attendu :** Commande **Abandonner** de la fiche du besoin, avec confirmation (le balayage RTL ne la porte plus depuis V4-REF-16, RET-23) ; retire le besoin ; supprime rappel besoin legacy si présent. Distinct de Supprimer (TAC-05).
- **Conditions :** Need.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** ACH-01.
- **Applicabilité espaces :** À acheter.
- **Données / persistance :** DB.
- **Critères de conformité observables :** Besoin absent après abandon.
- **Références :** §4.8
- **Statut décision :** Retenu

### TAC-11 — Création rapide inline (triple clic)

- **Finalité :** Créer sans fiche complète.
- **Besoin :** Progressivité.
- **Justification :** V3-03-A-C2 ; 06-D ; 06-H ; ACT-06 ; UX-04.
- **Comportement attendu :**
  1. Triple taps ≤ `tripleGap` 350 ms → **frère du même type** (emplacement/item/item_container) ; **racine exclue**.
  2. Trois espaces matériels ; Actions = **sœur** même cible (RET-04 : pas roulette biens).
  3. **Cycle unique** (une validation → un élément → fermeture champ+clavier) — remplace la saisie enchaînée V3-03-A.
  4. Ligne native (guides, icône dynamique via résolveur, typo titre) ; placement juste après la cible (ou après sa sous-arborescence visible).
  5. Biens : roulette financière compacte Zone B (0 $ initial) ; hors Biens : pas de valorisation.
  6. Brouillon **non vide** jamais fermé silencieusement (medium, autre create, repli, swipe, clearTransient, début drag) — seule croix/validation ; vide jetable.
  7. Pose indicateur DON-06 selon matrice ; `+` reste création enfant → fiche.
- **Conditions :** Types éligibles ; pas racine ; pas BIE-08 violation.
- **Règles et paramètres :** `_quickSaving` avant async ; seuils `TreeGesturePolicy`.
- **États :** draft / saving
- **Exceptions :** Expand différé 350 ms sur emplacement (premier tap) si triple possible.
- **Interactions :** DON-06 ; TAC-09/10 ; ICO-01 ; ACT-06
- **Applicabilité espaces :** Biens/Stock/Achats (**A**) ; Actions (**S** sœur)
- **Données / persistance :** Engine create / `placeSiblingAfter`
- **Critères de conformité observables :**
  - **Complet :** frère même type ; cycle unique ; brouillon non vide protégé ; ligne native.
  - **Incorrect :** création successive sans fermeture ; destruction silencieuse du brouillon ; enfant au lieu de frère (sauf `+`).
- **Références :** V3-06-D/H ; ACT-06 ; UX-04
- **Statut décision :** Retenu


### MED-01 — Correspondance titre ↔ icône

- **Finalité :** Icône automatique stable.
- **Besoin :** Reconnaissance rapide.
- **Justification :** V2 M5-1 ; V4-09 … C10.
- **Comportement attendu :** Résolution par la chaîne **ICO-01** ; interprétation **LIN-03** ; élection et abstention **LIN-04** ; associations gouvernées par **ICO-03** ; pas d'invention hors règles ; forçage manuel **ICO-04**.
- **Conditions :** Affichage ligne / fiche / champ rapide.
- **Règles et paramètres :** Voir ICO-01…04, LIN-03/04.
- **États :** résolue / abstention / défaut.
- **Exceptions :** `icon_key` manuel prioritaire.
- **Interactions :** ICO-01…05 ; LIN-01…04.
- **Applicabilité espaces :** Les quatre (projection Actions via nœuds).
- **Données / persistance :** `icon_key`.
- **Critères de conformité observables :** Même titre → même icône stable ; abstention documentée.
- **Références :** M5-1 ; V4-09 … C10.
- **Statut décision :** Retenu.

### BIE-08 — Pas de bien simple sous la racine Biens

- **Finalité :** Forcer un emplacement (ou contenant) avant un bien simple.
- **Besoin :** Hiérarchie matérielle lisible.
- **Justification :** V3-06-E ; AUD-02 ; 06-I.
- **Comportement attendu :** Nouvelles écritures refusent un `item` directement sous la racine Biens (`createNode`, move, acquire, drop, `+` racine = Emplacement + Bien-contenant seulement, création rapide, bascule contenant→simple). Biens simples **déjà** présents restent lisibles/éditables/déplaçables. Stock / À acheter non concernés. Aucune migration.
- **Conditions :** `space=goods`.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** Legacy sous racine toléré en lecture.
- **Interactions :** DON-02 ; BIE-07 ; ACH-03 ; TAC-11
- **Applicabilité espaces :** Biens
- **Données / persistance :** garde Engine
- **Critères de conformité observables :**
  - **Complet :** impossible de créer/déposer un bien simple sous Inventaire Biens.
  - **Incorrect :** autoriser `+` racine → Bien simple.
- **Références :** V3-06-E ; AUD-02
- **Statut décision :** Retenu

### MSG-01 — Messagerie in-arbre

- **Finalité :** Feedback sans pousser le layout.
- **Besoin :** Erreurs et succès spéciaux uniquement.
- **Justification :** V3-06-F ; 06-H.
- **Comportement attendu :** **bulle d'information** compacte immédiatement sous l'AppBar, au format graphique de la bulle des rappels (largeur, marges, bordure, rayon, surface et contraste de l'harmonie) ; hauteur ajustée au contenu ; sans titre, sans flèche vers la cloche, sans bouton de fermeture ; apparition automatique à l'émission, **disparition après 3 s** ; un nouveau message **remplace** le précédent (aucun empilement) ; la bulle ne déplace pas l'arbre et laisse passer les gestes vers le contenu. **Pas** de message de succès ordinaire (la ligne créée/modifiée est la confirmation) ; erreurs et succès « spéciaux » seulement ; **aucune bulle descriptive** (Tooltip) sur `+`/crayon/swipe — Semantics statiques. Canal commun à tous les écrans (arbres, fiches, Paramètres, confirmations d'opérations).
- **Conditions :** Mutations arbre / Engine ; résultats d'opérations (sauvegarde, restauration, validations).
- **Règles et paramètres :** Distinct de la cloche rappels (V4) : seule la présentation est partagée ; états, déclencheurs, persistance et interventions restent propres à chaque bulle. Durée 3 s ; annonce en région vivante (accessibilité).
- **États :** absente ; visible (3 s, relancées par un nouveau message) ; retrait animé.
- **Exceptions :** les décisions (confirmations, choix) restent des dialogues ; les erreurs bloquantes et avertissements importants qui appellent une action restent affichés à leur emplacement avec leur intervention (Paramètres : échec ou écriture non vérifiée de la sauvegarde ; échec ou refus de la restauration, avec « Réessayer »).
- **Interactions :** TAC-10 ; RAP-04 (canal distinct)
- **Applicabilité espaces :** Les quatre (arbre)
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de MaterialBanner poussant l’arbre ; pas de Tooltip « Ajouter… » ; aucun message d'information persistant ni bouton « Fermer le message » ; bulle absente 3 s après l'émission ; une seule bulle à la fois.
- **Références :** V3-06-F/H ; ARCH-04-C1 ; harmonisation des messages internes (post-V4.1-REF-22) ; harmonisation des dialogues (MSG-02)
- **Statut décision :** Retenu

### MSG-02 — Dialogues de confirmation, d'avertissement et de décision

- **Finalité :** Demander une décision sans encombrer l'écran ni dépayser l'utilisateur.
- **Besoin :** Dialogues compacts, cohérents entre parcours équivalents, lisibles dans les 21 harmonies.
- **Justification :** Mandat « Harmonisation générale des dialogues et messages internes » (19 décembre 2026, post-V4.1-REF-22) ; **RET-51**.
- **Comportement attendu :**
  1. **Un seul format** pour tous les dialogues d'Inventory : surface des bulles de l'AppBar (carte, bordure, rayon et ombre de l'harmonie, MSG-01), titre court, texte, puis une rangée de commandes alignée à droite — commande secondaire (Annuler, Continuer la saisie…) en texte, commande principale pleine.
  2. **Compacité** : hauteur ajustée au contenu, marges réduites ; un contenu trop long défile dans le dialogue, qui reste dans l'écran.
  3. **Position** : le centre de la commande principale est placé au **milieu vertical de l'écran**, quelle que soit la hauteur du dialogue, tant que celui-ci tient entre les marges ; sinon il est borné aux marges (barres système et clavier exclus).
  4. **Couleurs** : surface, textes, bordures et boutons de l'harmonie active ; voile d'arrière-plan teinté par la dominante profonde de l'harmonie (partagé avec les feuilles modales).
  5. **Proportionnalité des suppressions** : les commandes de suppression (élément, action, photo, document, abandon d'un besoin ou des modifications) utilisent la **couleur principale de l'harmonie active** plutôt qu'un fond rouge systématique ; le rôle d'erreur reste disponible pour les erreurs et situations d'attention particulière (ex. remplacement intégral de l'inventaire par restauration, avertissement d'orientation). La confirmation de suppression d'un élément ou d'une action est proportionnée : **une seule confirmation** si l'élément est vide et sans information complémentaire renseignée (les valeurs automatiques, initiales ou techniques et les structures proposées par défaut ne comptent pas comme fiche renseignée) ; **une seconde confirmation explicite** indiquant la perte des informations associées lorsque la fiche contient des informations utilisateur (note/état, valorisation, objectif, photo, document, icône manuelle, achat/code-barres, quantité > 1, référence Stock, prix cible À acheter ; ou précisions / rappel pour une action). Les protections métier existantes (interdiction de supprimer un emplacement ou contenant non vide, ou un élément portant des actions) demeurent inchangées.
- **Conditions :** Toute confirmation, tout avertissement ou choix modal.
- **Règles et paramètres :** Les confirmations existantes et leurs effets sont inchangés (Annuler ou toucher le voile = aucune opération) ; une seule réponse prise en compte. La bulle des rappels, la fiche de report native et les feuilles (icônes) gardent leur comportement propre.
- **États :** —
- **Exceptions :** —
- **Interactions :** MSG-01 ; CHR-06 ; SAU-02 ; FIC-01 ; TAC-*.
- **Applicabilité espaces :** Les quatre ; Paramètres.
- **Données / persistance :** N/A
- **Critères de conformité observables :**
  - **Complet :** aucun dialogue générique Material ; commande principale à mi-hauteur pour un dialogue court comme pour un dialogue de plusieurs lignes ; dialogue très long borné et défilant ; rôle d'erreur sur toutes les opérations destructives ; voile teinté par l'harmonie.
  - **Incorrect :** dialogue à la présentation générique, espacements Material par défaut ; suppression présentée comme une commande ordinaire ; voile noir indépendant de l'harmonie.
- **Références :** `inventory_dialog.dart` (`InventoryDialog`, `showInventoryDialog`, `confirmInventoryAction`) ; `inventory_dialog_test`.
- **Statut décision :** Retenu — harmonisation des dialogues (19 décembre 2026).

### INV-05 — Données UI retirées non abandonnées

- **Finalité :** Préserver l’information hors interface.
- **Besoin :** Ne pas perdre barcode / achat / documents legacy.
- **Justification :** V3 ARCH-02/04 ; UX-CORR-03/04.
- **Comportement attendu :** Colonnes `barcode_ref`, `purchase_*` et documents : **non abandonnées** (conservées, sauvegardées, non migrées vers le vide) même si UI retirée. Réexposition = autre mandat. Distinguer de `show_advanced` / catégories / `description` **retirés** sans valeur (RET-15).
- **Conditions :** Persistance / backup.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** SAU-02 ; BIE-06
- **Applicabilité espaces :** Biens (principalement)
- **Données / persistance :** DB + backup
- **Critères de conformité observables :** Roundtrip conserve les champs legacy non exposés.
- **Références :** V3 ARCH-04 ; UX-CORR-03
- **Statut décision :** Retenu

---

# 21. Décisions de retrait, remplacement et report

| ID | Décision | Statut | Remplacé par / note | Réf. |
|---|---|---|---|---|
| RET-01 | Rappel direct nœud Biens/Stock/Achats | **Retiré** | Rappels Actions only | V4-05-C6 |
| RET-02 | Bien comme niveau intermédiaire Actions | **Remplacé** | Projection sous parent | ACT-02 |
| RET-03 | `+` création branches Actions | **Retiré** | FAB + sœur | ACT-02/06 |
| RET-04 | Triple clic emplacement → roulette biens (Actions) | **Retiré** | Sœur sur action | ACT-02 |
| RET-05 | Bouton Ajouter action fiche Biens | **Retiré** | Balayage Créer action | V4-13 |
| RET-06 | Report jours/semaines défaut 1 j | **Remplacé** | Minutes intra-journée | RAP-04-C1 |
| RET-07 | Cloche J0–J2 | **Remplacé** | Sans plafond d’âge | RAP-04-C1 |
| RET-08 | Consultation sans effet métier | **Remplacé** | Consulter/Vu = acquittement | RAP-04-C1 |
| RET-09 | Dropdown position | **Remplacé** | HierarchyStepSelector | V4-17 |
| RET-10 | Stock temporel spécialisé (plan V4-00) | **Abandonné** | Stock V3 | V4-00-C1 |
| RET-11 | Drag organise Actions | **Retiré** | Organisation via Biens | UX-04/C7 |
| RET-12 | Quatre niveaux Stock (1/½/¼/0) | **Enrichi** | Cinq niveaux (+¾) | V4-04-C2 |
| RET-13 | Mode Organiser (menu/bannière/Monter-Descendre) | **Retiré** | DnD appui long permanent | UX-CORR-02-R2 |
| RET-14 | Cycle d’expansion 4 clics (V1) | **Remplacé** | Expand / medium info (V3+) | V3 ARCH/STAB |
| RET-15 | Section UI « Informations avancées » + champs barcode/purchase_* | **Retiré de l’UI** | Colonnes/préférence peuvent subsister (résidu) | UX-CORR-03/04 |
| RET-16 | Unités / conversions physiques Stock | **Abandonné** | Niveaux uniquement | M2.1-C ; D02 |
| RET-17 | Long-press DnD 450 ms (V1) | **Remplacé** | 850 ms + medium 350 ms | `TreeGesturePolicy` |
| RET-18 | Ancêtre À acheter déplié = icône seule (titre et compteur seulement en accessibilité) | **Remplacé** | Titre, icône et compteur restent visibles au déploiement | ARB-06 ; V4-REF-06-C2 |
| RET-19 | Compactage de chemins réservé à Actions | **Remplacé** (portée) | Même mécanisme dans les quatre espaces ; règles de chaîne conservées ; hors Actions = évolution à réaliser | ARB-05 ; ARB-16 ; V4-REF-06-C2 |
| RET-20 | Protection fondée sur le brouillon « non vide » ; renommage modifié non protégé ; geste concurrent refusé sans signal | **Remplacé** | Critère « modifié » (création non vide ; renommage différent du nom d'origine) ; geste refusé avec révélation et focus du champ ; champ non modifié jetable | TAC-09 §4 ; TAC-10.6 ; OUV-05 ; V4-REF-13-C1 |
| RET-22 | Retrait d’un rappel enregistré depuis la fiche Action immédiat, avant l’enregistrement du reste de la fiche (FIC-04 §8 antérieur) | **Remplacé** | Retrait différé jusqu’à la validation, appliqué dans la même transaction ; annulation et échec conservent le rappel ; annulation Android après la validation | FIC-04 §8 ; V4-REF-15-C1 (A2) |
| RET-23 | Balayage RTL d’un besoin À acheter : **Acheter** (« Acheté », destination Biens présélectionnée) · **Abandonner** (« Non acheté ») | **Remplacé** | **Acquérir vers Biens** · **Acquérir vers Stock**, chacun avec sa destination présélectionnée ; abandon conservé dans la fiche du besoin | TAC-06 §4 ; ACH-01/03/04 ; V4-REF-16 |
| RET-24 | Fiche du besoin : commande unique **Acheté**, destination Biens présélectionnée | **Remplacé** | **Acquérir vers Biens** · **Acquérir vers Stock** dans la fiche, comme au balayage ; destination toujours explicite ; « Abandonner » conservé | ACH-03 ; V4-REF-16-C1 |
| RET-26 | Lieu suggéré masqué et réutilisé dès qu'un emplacement **de n'importe quelle profondeur** porte son nom ou un synonyme (V4-REF-17) | **Remplacé** | Représentation par identité (lien de matérialisation) puis contexte (racine de l'espace) ; homonymes de branches distinctes coexistants ; ambiguïté à la racine refusée | ENV-02 ; ENV-03 ; V4-REF-18 |
| RET-28 | Lieux suggérés **virtuels** : destinations « suggéré » du sélecteur de position et de l'assistance (V4-REF-17), groupe « Emplacements suggérés » de l'arborescence Stock avec son seuil de repli et sa préférence `environment.stock_suggestions` (ENV-05, V4-REF-18), matérialisation à la validation (`parentSuggestion`, `destinationSuggestion`, refus `ambiguousSuggestedLocation`) | **Remplacé** | Structure de base de Stock **réelle**, constituée à la validation de l'orientation initiale ou par commande de Paramètres, sans recréation ni doublon ; sélecteur limité aux emplacements réels | ENV-02 ; ENV-05 (retiré) ; FIC-02 ; SAU-02 ; V4-REF-19 |
| RET-29 | Lieu matérialisé en Stock établi **aussitôt** dans Biens (ENV-03, V4-REF-17/18) | **Remplacé** | Continuité vers Biens à la première utilisation effective d'un emplacement de base (contenu placé) ; ambiguïté en attente, signalée, jamais arbitrée | ENV-03 ; V4-REF-19 |
| RET-30 | Fiche de création : assistance de destination par **propositions seulement**, position courante conservée (ENV-04, V4-REF-17) | **Remplacé** | Présélection directe dans le champ Position lorsque la correspondance est unique, sans parent contextuel, révocable et jamais imposée après un choix ; même logique qu'à l'acquisition | ENV-04 ; V4-REF-19 |
| RET-31 | Structure de base **plate** de Stock (V4-REF-19) : listes d'emplacements sous la racine (Réfrigérateur, Garde-manger, Salle de bain, Buanderie, Bureau ; Bureau, Atelier, Véhicule, Réserve ; Entrepôt, Réception, Production, Expédition, Maintenance), tous de nature emplacement ; trois familles (« Entreprise et organisation » réunies) | **Remplacé** | Référentiels **hiérarchiques** distinguant emplacements et biens contenants, quatre environnements (Maison ou appartement, Travail autonome, Entreprise, Organisation) ; structures plates existantes conservées telles quelles (liens, nature, position) | ENV-01 ; ENV-02 ; V4-REF-19-C1 |
| RET-32 | Commande « Préparer les emplacements de base » de Paramètres ; cases d'orientation appliquées immédiatement sans constitution (V4-REF-19) | **Remplacé** | « Valider » de Paramètres enregistre l'orientation et constitue automatiquement, comme l'invite de première utilisation ; répétable sans doublon | ENV-01 ; ENV-02 ; PAR-01 ; V4-REF-19-C1 |
| RET-33 | Continuité vers Biens **du seul lieu de base racine**, établi comme emplacement sous la racine Biens, déclenchée par tout contenu non emplacement (V4-REF-19) | **Remplacé** | Continuité **hiérarchique** de la branche utilisée, nature de chaque nœud Stock conservée, déclenchée par le rangement d'un produit ; bien contenant identifié par son nom (LIN-02) | ENV-03 ; V4-REF-19-C1 |
| RET-35 | Quatre environnements proposés (Maison ou appartement, Travail autonome, Entreprise, Organisation) ; constitution limitée à Stock (V4-REF-19-C1) | **Remplacé** | Deux orientations proposées (Maison ou appartement, Entreprise), constituant Stock, Biens et À acheter ; Travail autonome et Organisation retirés des propositions, valeurs enregistrées et données constituées conservées, plus rien constitué pour elles | ENV-01 ; ENV-02 ; V4-REF-20 |
| RET-36 | « Rien n'est constitué dans Biens ni À acheter » ; Biens vide tant qu'aucun produit n'est rangé ; continuité Stock → Biens seule, déclenchée par le rangement d'un produit dans une branche de base (V4-REF-19, V4-REF-19-C1) | **Remplacé** | Référentiels propres à Biens et À acheter constitués à la validation ; propagation structurelle entre les trois espaces, déclenchée par toute intervention effective de l'utilisateur sur une structure, structures de l'utilisateur comprises | ENV-02 ; ENV-03 ; V4-REF-20 |
| RET-37 | Homonyme d'une autre nature **adopté**, nature conservée, à la constitution (V4-REF-19-C1, V4-REF-19-C2) | **Remplacé** | Seul un nœud de la nature du lieu est adopté ; un homonyme d'une autre nature est signalé, jamais adopté ni converti | ENV-02 ; ENV-03 ; V4-REF-20 |
| RET-38 | Bien contenant de Biens adopté s'il est l'unique bien de ce nom **n'importe où** dans Biens, sans être déplacé (V4-REF-19-C1) | **Remplacé** | Adopté seulement sous le correspondant de son parent ; un bien de ce nom ailleurs met la branche en attente (LIN-02) | ENV-03 ; V4-REF-20 |
| RET-39 | Élément Biens d'un ancêtre supprimé : la branche « se rattache plus haut » (V4-REF-19-C1) | **Remplacé** | Une suppression arrête la propagation : rien n'est recréé ni propagé sous un correspondant supprimé | ENV-03 ; V4-REF-20 |
| RET-40 | Invite d'orientation de première utilisation **facultative** : « Commencer sans orientation », fermeture de l'invite valant « sans orientation » (V4-REF-17 à V4-REF-20) | **Remplacé** | Sur un inventaire vierge, au moins une orientation est obligatoire ; l'invite ne se ferme que par « Valider » ; « sans orientation » subsiste pour les inventaires existants et par Paramètres | ENV-01 ; V4-REF-21 |
| RET-41 | Lieux de premier niveau d'un référentiel (Cuisine, Accueil…) constitués **directement sous la racine** Inventaire de chaque espace, orientations cumulées mêlées au même niveau (V4-REF-19 à V4-REF-21) | **Remplacé** | Un emplacement parent par orientation (« Maison ou appartement », « Entreprise ») directement sous Inventaire, contenant ses lieux ; structures déjà constituées rattachées une seule fois, identités, contenu, liens et interventions conservés | ENV-02 ; V4-REF-21-C1 |
| RET-42 | Typographie d'affichage des titres : capitale initiale de **chaque** mot entièrement en minuscules (« Salle De Bain », « Huile D'olive ») — V3-02, `InventoryName.display` jusqu'à V4-REF-21-C1 | **Remplacé** | Casse de phrase : capitale initiale du seul premier mot, mots suivants dans leur casse enregistrée ; stockage, unicité et icônes inchangés | LIN-01 ; V4.1-REF-22 |
| RET-43 | Restauration : toute valorisation financière de 0 $ lue comme « aucune », quel que soit le format de la sauvegarde (`normalizeLegacyNode`, V2 ; règle issue de la migration dev-17 des 0 $ implicites V1) | **Remplacé** | 0 $ explicite restitué à l'identique ; la lecture « aucune » est limitée aux données de schéma 1 (V1), où 0 $ était le défaut de création | BIE-02 ; SAU-02 ; V4.1-REF-22 |
| RET-44 | Typographie d'affichage des titres : casse de phrase (capitale initiale du seul premier mot, V4.1-REF-22) | **Remplacé** | Capitalisation sélective des titres (FR / EN / ES) : majuscule initiale sur chaque mot significatif, mots de liaison en minuscules, formes élidées (`d'`, `l'`) traitées, mots déjà dotés d'une majuscule préservés | LIN-01 ; ajustement post-V4.1-REF-22 |
| RET-45 | Messages d'information internes en `SnackBar` flottant en bas d'écran, avec action « Fermer le message » rendant le message persistant (Flutter 3.44) ; confirmations de sauvegarde et de restauration répétées en texte permanent dans Paramètres | **Remplacé** | Bulle d'information temporaire sous l'AppBar, au format de la bulle des rappels, sans fermeture manuelle, retirée après 3 s, remplacée sans empilement ; seuls les échecs et avertissements de sauvegarde/restauration restent affichés dans Paramètres | MSG-01 ; harmonisation post-V4.1-REF-22 |
| RET-46 | Paramètres en **page unique** : Aide et À propos en tête, puis Orientation, Apparence, Rappels et textes de sauvegarde à la suite ; boutons Sauvegarder et Restaurer **ancrés en pied** de page, séparés de leurs explications ; section « Rappels » (V3/V4, RAP-04-C7, V4-REF-17) | **Remplacé** | Accueil à rubriques avec résumés d'état, groupes visuels (Préférences, Rappels et notifications, Données, Assistance) et une page dédiée par responsabilité ; commandes de données dans leur page, sous leur explication ; « Rappels et notifications » ; retour refusé pendant une opération | PAR-01 ; ENV-01 ; ENV-03 ; audit `v4.1-ux-aud-01` (A1, A3, A5) |
| RET-48 | Invite d'orientation de première utilisation (sélection multiple de Maison ou appartement et Entreprise, « Valider » obligatoire, RET-40) et constitution à la validation | **Remplacé** | Choix exclusif d'un profil à la première utilisation ; constitution initiale selon l'usage du profil, une seule fois, sur base vierge | ENV-01 ; ENV-02 ; `v4.1-ref-aud-01` (D4, D5) |
| RET-49 | Page Paramètres › Orientation : sélecteur multiple des orientations et commande « Valider » (V4-REF-17 à V4.1 `ux-aud-01-c1`) | **Remplacé** | Page Paramètres › Profil (deux profils fixes, « Ouvrir ») ; « À relier » conservé en tête de page | PAR-01 ; ENV-01 ; `v4.1-ref-aud-01` (D11) |
| RET-51 | Dialogues Material génériques (`AlertDialog`, marges et position par défaut, voile noir) ; suppression d'une action, abandon d'un besoin, abandon des modifications et retrait d'une photo ou d'un document présentés comme des commandes ordinaires | **Remplacé** | Format unique `InventoryDialog` (MSG-02) : compact, commande principale à mi-hauteur de l'écran, voile de l'harmonie ; rôle d'erreur pour toutes les opérations destructives | MSG-02 ; harmonisation des dialogues |
| RET-50 | Planification native identifiée par l'identifiant du rappel seul ; annulation globale (`cancelAll`) au démarrage et après restauration | **Remplacé** | Clé `<profil>:<rappel>` ; annulation et reconstruction par profil ; clés sans profil lues comme Domestique et retirées à sa reconstruction | RAP-05 ; SAU-02 ; `v4.1-ref-aud-01` (D6) |
| RET-52 | Retrait du dernier lien d'un document depuis la fiche Bien supprimant le document et son fichier (V4 ; V5-DEV-01 pour le dernier lien) ; suppression pour erreur d'un bien effaçant les fichiers de ses documents (S-10) | **Remplacé** | Conservation de l'original (I7) : dissociation, suppression d'une acquisition et suppression pour erreur d'un bien ne suppriment aucun original ; sans association, « À traiter » ; suppression définitive par commande explicite avec confirmation des associations retirées | BIE-06 ; V5-REF-07 (I7) ; V5-DEV-04 |
| RET-53 | Splash et lanceur : logo aux couleurs pétrole `#0B3D3A` / menthe `#76ADA4`, inchangé lors de l’alignement des fonds sur la dominante (UX-03-C4) ; `NormalTheme` encore fixé sur le fond Minéral ; splash système Android 12+ best-effort seulement par `setTheme` en `onCreate` | **Remplacé** | Logo de démarrage aux couleurs de l’harmonie (`onDominant` / `selectionAccent`), géométrie alors conservée ; lanceur recoloré en chrome Minéral ; thème splash persisté pour le lancement suivant (`setSplashScreenTheme`) ; `NormalTheme` transparent. Géométrie ensuite remplacée par `RET-54` | CHR-05 ; DEM-01 |
| RET-54 | Identité graphique « cadres imbriqués » (splash, lanceur, chargement Flutter) | **Remplacé** | Cube isométrique lumineux et quatre coins de focalisation ; pose finale statique sur le lanceur ; animation ScoopInventoryBox pendant le chargement Flutter seulement. Présence du logo sur le splash natif ensuite remplacée par `RET-55` | CHR-07 ; CHR-05 ; DEM-01 |
| RET-55 | Splash natif : pose finale ScoopInventoryBox visible avant le chargement Flutter, puis disparition et reprise de la trajectoire depuis le bas | **Remplacé** | Splash natif = fond d’harmonie seul (icône système transparente) ; première apparition du logo = animation Flutter. Disposition ensuite remplacée par `RET-56` | CHR-05 ; CHR-07 ; DEM-01 |
| RET-56 | Animation ScoopInventoryBox au démarrage ; splash natif sans logo (`RET-55`) | **Remplacé** | Pose finale statique dès le splash natif ; même logo, position, proportions et harmonie au chargement Flutter ; trajectoire et mouvement conservés en référence documentaire seulement | CHR-05 ; CHR-07 ; DEM-01 |
| RET-57 | Démarrage CONS-07 : raster splash 192 px, marge 16 %, viseur hors cercle utile 192 dp ; fenêtre Activity en dominante seule entre splash et Flutter ; lanceur plus saturé | **Remplacé** | Canevas 288 dp, marge 29,2 %, raster splash 288 px ; coins et halo dans la zone sûre ; fenêtre = fond + logo jusqu’au premier frame Flutter ; lanceur ≈ 20 % moins occupant ; barres statut `dominantDeep` | CHR-05 ; CHR-07 ; DEM-01 |
| RET-58 | Page Apparence : liste verticale de tuiles (bandeau chromatique, nom, coche) | **Remplacé** | Grille compacte de cases carrées homogènes, colonnes adaptées à la largeur, couleurs propres, noms simples sur une ligne et composés sur plusieurs, sélection discrète sans changement de géométrie | PAR-01 |
| RET-59 | Sauvegarde manuelle du seul profil actif, sélecteur de destination à chaque export, nom `inventory-<profil>-<horodatage>`, aucun état de protection ni résumé Paramètres | **Remplacé** | Gestion assistée : état par profil existant fondé sur le fichier encore lisible ; sauvegarde d'un profil ou de tous les profils existants, un fichier chacun ; dossier dédié persistant ; noms courts datés sans écrasement ; invitation unique par empreinte | SAU-02 ; PAR-01 |
| RET-60 | Référentiels initiaux de V4-REF-20/21 : Biens surtout des pièces ; Stock domestique sans éléments simples ; Entreprise Accueil, Administration, Entrepôt, etc. | **Remplacé** | Arborescences pédagogiques distinctes par profil et par espace : trois emplacements, cinq contenants, cinq éléments simples ; À acheter = structures seulement ; inventaires déjà constitués inchangés | ENV-02 ; ENV-03 ; ENV-06 ; V5-CONS-11 |
| RET-61 | Page Rappels et notifications limitée au diagnostic des capacités, sans aperçu de notification ni conséquences concrètes de chaque état | **Remplacé** | Aperçu représentatif (titre d’action et bien associé) ; distinction Essentiel / Présentation / Contexte ; conséquences sur l’affichage et le déclenchement ; intervention indiquée ; diagnostic, réglages Android et essais conservés | PAR-01 ; RAP-05 ; V5-CONS-12 |
| RET-62 | Rangée principale d’arbre `minRowHeight` 40 ; titre 15 ; Zone B 56 ; Zone C 40 ; rappel 44 ; caractéristiques en 12 dp | **Remplacé** | Rangée principale 48 ; titre 16 ; icône 21 ; Zone B 64 ; Zone C 48 ; rappel 52 ; caractéristiques 14 dp ; sous-ligne 34 inchangée | ARB-09 ; ARB-10 ; ICO-05 ; TAC-07 ; TAC-08 ; V5-CONS-12 |
| RET-47 | Carte de diagnostic « Alerte plein écran système » (statut fixe « Non utilisée ») dans Paramètres (RAP-04-C7) | **Retiré** | Aucune présentation utilisateur ; la capacité reste non utilisée (RAP-05) et la lecture native `fullScreenAlertStatus` subsiste sans affichage | PAR-01 ; RAP-05 ; audit `v4.1-ux-aud-01` (A4) |
| RET-34 | Structure plate de V4-REF-19 **conservée telle quelle** à la validation hiérarchique : liens « conservés » laissant Réfrigérateur et Garde-manger emplacements racine, Cuisine vide, Bureau racine doublé par Chambre › Bureau (V4-REF-19-C1) | **Remplacé** | Réalignement unique des nœuds plats non personnalisés (parent et nature du référentiel, identité et contenu conservés), reprise du Bureau domestique par la Chambre, Biens réaligné ; personnalisés et ambigus intacts | ENV-02 ; ENV-03 ; V4-REF-19-C2 |
| RET-25 | Titres d'arbre affichés tels que la table A ; traits de liaison et pastille de la cloche hors du mécanisme de lisibilité | **Remplacé** | Table A = couleurs d'identité, résolues en luminosité au seuil 4,5 ; trait neutre, accents d'attache et pastille à leur seuil (CHR-06.6 à 9) | CHR-04 ; CHR-06 ; V4-REF-16-C1 |
| RET-27 | Bord gauche des territoires chromatiques au début de l'icône de la ligne de tête (`4 + 8 + indentForDepth(depth)`) | **Remplacé** | Bord gauche sur l'axe vertical du trait de branchement du groupe (`guideAxisX(depth − 1)`), plafonné au bord de l'icône ; branchements, indentation, couleurs et hauteurs inchangés | CHR-02 ; V4-REF-18-C1 |
| RET-21 | Racine éligible au compactage (ARB-16.1 « emplacement, contenant ou racine ») ; chemin « Inventaire › … » possible | **Remplacé** | Racine toujours sur sa ligne, avec titre, compteur et commandes ; descendants condensés | ARB-05.7 ; ARB-16.1 ; OUV-10 ; V4-REF-14-C1 |
| REP-01 | Windows autonome | **Reporté** | — | V3 |
| REP-02 | Sync multi-appareils | **Reporté** | — | V3/V4 |
| REP-03 | Onboarding guidé | **Reporté** | Orientation Onboarding.md. L'orientation ENV-01 (V4-REF-17 ; obligatoire à la première utilisation depuis V4-REF-21) est distincte et limitée : elle ne guide aucun parcours | GOV |
| REP-04 | OCR / photo assist V5 | **Reporté** | V5 blueprint | V5 |
| REP-05 | Assistance durées V4-06 | **Reporté** | Non engagé | invetory-v4 §9 |
| OUV-01 | Unicité noms emplacements | **Ouvert** | — La constitution et la continuité n'en dépendent pas (identité et contexte, ENV-02/03, V4-REF-18/19 : homonymes signalés, jamais arbitrés) ; homonymes d'emplacements toujours admis | ACT-02 |
| OUV-02 | Branches Actions devenues inutiles | **Ouvert** | — | invetory-v4 §12 |
| OUV-03 | Interrupteur Paramètres « infos avancées » | **Résolu V3** (ARCH-04 : option **supprimée**) ; colonnes barcode/purchase = **INV-05** (conservées) | — | V3 ARCH-04 |
| OUV-04 | Expansion initiale exacte (emplacements vs contenants) | **Ouvert** | Textes V2 UX-ARB-02 ambigus ; V3 expansion silencieuse sans figer l’état initial exact | V2 C2 ; V3 STAB |
| OUV-05 | Rename modifié non protégé comme brouillon création | **Résolu V4-REF-13-C1** (limité à la protection) | Renommage modifié protégé, renommage inchangé jetable (TAC-09 §4, TAC-10.6) ; RET-20 | V3 ARCH-03 ; V4-REF-13-C1 |
| OUV-06 | Politique upgrade installations distribuées vs recreate schéma | **Ouvert** | Dev = recreate `from < 20` | V3 FINAL-02 ; SAU-01 |
| OUV-07 / **Q3** | Cycle rapide `N🔔` contre roulette 1..90 | **Résolu C2** | Roulette = norme ; cycle non réintroduit. Dette éditoriale des textes qui décrivent encore le cycle | FIC-05 ; TAC-07 ; V4-REF-06-C2 |
| OUV-08 | Conservation d’un titre d’action personnalisé lors d’un changement d’objectif | **Ouvert** | Norme établie = réécriture au libellé d’objectif (V4-13). Conserver le titre saisi exigerait une décision nouvelle | BIE-03 ; V4-13 |
| OUV-09 | Association explicite d’un bien homonyme à l’acquisition (hors fiche Action) | **Ouvert** | Refus si un bien actif homonyme existe ; pas de parcours « associer à l’existant » | ACH-03 ; E14 |
| OUV-10 | Commandes portées par un chemin matériel (Biens, Stock, À acheter) | **Résolu V4-REF-14-C1** | Racine jamais condensée, `+` toujours accessible (RET-21) ; aucune commande individuelle sur un chemin, révélation préalable ; dépôt sur un segment conservé ; surfaces tactiles étendues (ARB-05.7 à 9) | ARB-05 ; ARB-16 ; V4-REF-14 ; V4-REF-14-C1 |
| **Q1** | Titre et compteur d’un ancêtre À acheter déplié | **Résolu C2** | Ils restent visibles. Icon-only = RET-18 | ARB-06 |
| **Q2** | Changement d’objectif : actualiser l’action ou la supprimer puis la recréer | **Résolu C2** | Actualisation en place (V4-13). Le contrat §3.4 qui dit encore l’inverse = dette éditoriale Q7 | BIE-03 |
| **Q4** / A5 | Configurer le rappel dans la fiche sans activation préalable dans l’arbre | **Résolu C2** | La fiche le permet à la création et à la modification. Le balayage reste un raccourci. Implémentation de la fiche réalisée en code (V4-REF-15) ; qualification sur appareil en attente | FIC-04 |
| **Q5** | Surfaces de désactivation, de réactivation et de report dans l’application | **Ouvert** | Le report depuis la notification existe. Désactiver sans supprimer, réactiver autrement que par une nouvelle activation, et reporter depuis la bulle ou la fiche : pas de décision suffisante. C2 ne les crée pas | RAP-02 ; RAP-10 ; FIC-04 |
| **Q6** | Dépassement 2000 car. précisions : refuser vs tronquer | **Ouvert** | T1–T4 = réserves de lecture, non des décisions | OBJ-01 |

### Propositions non validées

Orientations V5 non mandatées ; laboratoires RAP-03 R01/R02 ; options iconographiques non retenues hors des règles ICO. L’environnement distribué, la mutualisation des ressources, la reconnaissance documentaire et visuelle et le guidage progressif restent des orientations prospectives (documents directeurs). Ils ne sont pas des exigences de ce catalogue.

### Remontée V1/V2/V3/V4 (C1 follow-up)

Extractions annexées : `docs/rapport-v4/_v4-ref-06-c1/extract-v1.md`, `extract-v2.md`, `extract-v3.md`, `extract-v4-details.md` ([Extract V1](bf20941c-1147-4f83-850b-0e2eaf41384d), [Extract V2](897851e7-f6e1-449c-a332-e0858b1d0a04), [Extract V3](2b58a3f7-1dd9-4edb-a598-59b21a5549d7), [Extract V4 details](61d7b0ae-1442-498f-b690-1eda0101b962)).

**V3 intégré :** DON-02 ; ARB-08 ; TAC-09/11 ; BIE-05 photo **320** ; BIE-08 ; MSG-01 ; INV-05 ; OUV-05/06. Compteurs titre = **V4-12** (C-V3-01).

**V4 détails intégrés :** ARB-10/16/17 ; TAC-06/07/08 ; BIE-02/03 ; STO-01 ; ACH-03 ; ACT-02/04 ; FIC-02 ; RAP-04/REL-05 ; LIN-02 ; OUV-07/08/09 ; Annexe A.

**Contradictions/RAP :** `contradictions-rap.md` — TAC-07 roulette ; Q1–Q7 ([Contradictions RAP](9a73a51f-aa51-4173-8a5a-6824ac6454c8)).

**TAC/CHR/ICO/LIN :** `tac-chr-patch.md` — table gestuelle ; TAC-01…06/09/10/12…15 ; ICO-01…05 ; LIN-01…04 ; CHR-01…05 ; X1–X3 ([TAC-CHR patch](fcc6d2b3-137c-4cf8-ab4b-c33728b03bbc)).

**Dettes doc :** `Inventory-v3.md` §B/§D ; contrats §3.4 (in-place) / §3.2 (sœur) ; blueprint Partie II (A1).

---

# Matrice d’applicabilité

Légende : **C** commun obligatoire · **A** commun adapté · **S** spécifique · **N** non applicable · **?** insuffisamment défini

| Mécanisme | Biens | Stock | À acheter | Actions |
|---|---|---|---|---|
| Indentation / guides | C | C | C | C |
| Expand / repli | C | C | C | A (révélation) |
| Compteurs | C | C | C | A (matériels) |
| Sous-ligne | A | A | A | A |
| Zone B valeurs | A | A | A | N |
| Zone C commandes | C (+) | C (+) | C (+) | A (réserve ; + absent branches) |
| Path `A › B › C` (ARB-05) | C (V4-REF-14) | C (V4-REF-14) | C (V4-REF-14) | C — socle commun (V4-REF-14) |
| Identité au déploiement (ARB-06) | C | C | C (icon-only retiré, V4-REF-14) | C |
| Icon-only ancêtres | N (RET-18) | N | N (RET-18) | N |
| Medium info | C | C | C | C |
| Triple create | A | A | A | S (sœur) |
| Long drag | C | C | C | N |
| Swipe LTR | A | A | A | S (leaves) |
| Swipe RTL objectifs | S | N | N | N |
| Swipe RTL achat | N | N | S | N |
| RAP config | N | N | N | S |
| Cloche AppBar | C | C | C | C |
| FAB + | N | N | N | S |
| Valorisation | S | N | N | N |
| Niveaux stock | N | S | N | N |
| Indicateur vert | C | C | C | C |
| Sélecteur position | C | C | C | A (cible) |
| Structure de base (ENV-02) | A | A | A | N |
| Propagation structurelle (ENV-03) | C | C | C | N |
| Confirmation progressive (ENV-06) | C | C | C | N |
| Présélection de la position (ENV-04) | A | A | N | N |
| Recherche AppBar | C | C | C | N |
| Path formation / révélation (ARB-16) | A — évolution à réaliser | A — évolution à réaliser | A — évolution à réaliser | A — présent (lecture C1) |
| Déploiement progressif (ARB-17) | A | A | A | S |
| Compteurs titre (ARB-18) | C | C | C | A |
| Médias / documents | S | N | N | N |
| Acquisition / abandon | N | N | S | N |
| Précisions multi-puces | N | N | N | S |
| Fréquence rappel (roulette 1..90 ; fiche ou ligne) | N | N | N | S |
| Activation rappel dans la fiche (FIC-04) | N | N | N | S — réalisée en code (V4-REF-15) |

Les **S** qui demeurent sont des particularités métier (objectifs Biens, niveaux Stock, projection Actions, pas de déplacement en Actions). Le compactage de chemins et l’identité au déploiement ne sont plus des **S** d’espace. Une case « évolution à réaliser » est une exigence dont le code lu en C1 ne montre pas encore la réalisation.

---

# Cartographie des relations

| Origine | Destinataire | Déclencheur | Données | Effet | Persistance |
|---|---|---|---|---|---|
| Biens balayage | Fiche Action | Cran Créer | target | Ouvre fiche préassociée | — |
| Objectif bien | Action | set objective | origin | Crée / in-place / retire (V4-13) | DB actions |
| Action | Projection | reload | path | Recalcule rows | UI |
| Swipe rappel | Reminder | activer | 7 j, 08:00 | même enregistrement que la fiche | reminders + planification |
| Fiche Action | Reminder | activer ou modifier | 1..90, heure, minute | parcours complet FIC-04, écrit avec l’action dans la même transaction (V4-REF-15) | reminders + planification |
| Reminder due | Notif/Cloche | échéance | attention | Présentation | OS+DB |
| Consulter | Reminder | fiche | ack | Retire surfaces | acknowledged_* |
| Acquisition | Biens/Stock | validate | mapping | Crée/lie | DB |
| setHarmony | Launch cache | set | harmony | Miroir | SharedPreferences |
| Backup restore | Engine+Scheduler | restore | snapshot | Recharge+reconcile | DB+OS |

**Composants communs critiques :** `lib/app/tree/*`, `TreeZoneLayout`, `AppearanceScope`, `InventoryEngine`, `ReminderPolicy`, `InventoryHierarchyStepSelector`, `BellRemindersDrawer`.

---

## Contradictions — résolution C1

| ID | Sujet | Résolution | Norme retenue | Reste ouvert |
|---|---|---|---|---|
| A1 | Blueprint Partie I+II vs V4-05-C6 (rappel Stock) | Norme = **C6**. Dette **étendue** (Partie I §8/§8.1/§12 aussi). | STO-02, RET-01 | Q7 |
| A2 | « Consultation sans effet » vs RAP-04-C1 | Norme = **acquittement** Consulter/Vu (RET-08) ; ouvrir/fermer bulle ≠ ack. | RAP-03, RAP-04/07 | Q7 |
| A3 | Report « 1 jour » vs minutes | Norme = **minutes** (RET-06). | RAP-02 | Q7 |
| A4 | Note contrat §4.6 « panneau jours » | Note périmée **et** trompeuse : panneau minutes **inatteignable** (Q5). | RAP-02 | Q5 + Q7 |
| A5 / **Q4** | Temporalité fiche avant activation | **Résolu C2.** La fiche active et configure à la création et à la modification, sans balayage préalable. Le balayage reste le raccourci. | FIC-04 | Réalisée en code (V4-REF-15) |
| C-ARB-05 | Exclusivité path Actions | **Portée remplacée en C2** (**RET-19**). Les règles de chaîne restent. V4-08-C2 reste l’origine du mécanisme, limitée alors à Actions. | ARB-05, ARB-16 | Réalisation hors Actions |
| C-ARB-06 / **Q1** | Icon-only = disparition ? | **Résolu C2.** Titre, icône et compteur restent au déploiement (**RET-18**). Le nœud reste dans la liste, comme déjà en V4-08-C2. | ARB-06, ACH-02 | Code encore icon-only |
| C-ARB-07 | Compteurs incomplets | **Résolu** V4-12 → ARB-18 (E1–E11). | ARB-07, ARB-18 | — |
| C-BIE-REL / **Q2** | Objectif A→B : §3.4 vs V4-13 | **Résolu C2** : actualisation en place. Aucun et retrait manuel inchangés. Contrat §3.4 non réécrit = **Q7**. | BIE-03, REL-02 | OUV-08 |
| C-TAC-07 / **Q3** | Cycle vs roulette | **Résolu C2** : roulette 1..90 ; cycle non réintroduit. | TAC-07, FIC-05 | Dette éditoriale |
| **X1** | Medium press : relâchement (V3) vs pendant maintien (code V4) | Norme = **pendant le maintien** (TAC-02) ; textes V3 historiques. | TAC-02 | — |
| **X2** | Medium puis drag : ouverture transitoire sous-ligne | Comportement [C] documenté ; **arbitrage** conserver/supprimer. | TAC-02/03 | X2 |
| **X3** | Protection brouillon Actions | Norme commune TAC-09. Divergence levée en code (V4-REF-13, V4-REF-13-C1). | TAC-09/11 | — |
| **X4** | Famille Pastels vs Élégance | **Corrigé** CHR-01 = Élégance. | CHR-01 | — |
| E9 | Pastille compteur | **Résolu :** Badge numérique = effectif. | RAP-04, REL-05 | — |
| C-FIC-04 / **Q4** | Accessibilité temporelle | **Résolu C2** (même ligne que A5). La citation « RAP-04-C7 » comme source de l’activation par balayage reste erronée : le rapport `v4-05-c7` porte sur la palette et les guides. | FIC-04 | — |
| **Q5** / X7 | Désactiver / Reporter in-app | Concepts contractuels ; UI inatteignable ; bulle = Vu/Consulter. | RAP-02/04/08/10 | Q5 |
| **Q6** | Précisions T1–T4 | Norme puces ; réserves + politique 2000. | OBJ-01/03 | Q6 |
| X2–X5 | Dettes contrats cycle / semaines / heure / décompte | Normes RAP-01 prévalent. | RAP-* | Q3/Q7 |
| C-OBJ-01 | Précisions individuelles | **Résolu** V4-15-C1 (+ réserves Q6). | OBJ-01, OBJ-03 | Q6 |
| C-V3-01 | Compteurs V3 vs V4-12 | **Résolu :** ARB-07/18 = V4-12. | ARB-07/18 | — |
| C-V3-05 | Création rapide §D | **Résolu :** trois espaces (+ sœur). | TAC-04/11 | Éditorial |
| C-V3-02 | Niveaux Stock §B | **Résolu :** cinq (V4-04-C2). | STO-01 | Éditorial |

## Correspondance acquis V4-REF-05 ↔ entrées référentiel

| Acquis REF-05 (domaine) | Entrées REF-06 / C1 | Notes |
|---|---|---|
| Socle arborescent ×4 / `lib/app/tree/*` | IDN-03, ARB-01…19, TAC-01…15 | UX-04 ; particularités S documentées |
| Chromatique 21 / 60·11·51–79 / AppBar=nav / launch | CHR-01…05, DEM-01 | |
| Actions projection / FAB / sœur / indicateur / notes | ACT-01…07, DON-06, OBJ-01/03, TAC-11 | |
| Rappels Actions / minutes / cloche / notifs | RAP-01…12, FIC-04/05, TAC-07, REL-05 | |
| Valorisation / Stock 5 niveaux / Achats | BIE-02, STO-01/03, ACH-01/03/04 | |
| Sélecteur pas-à-pas | FIC-02, RET-09 | |
| Backup format2 / data11 / schema26 | SAU-01/02 | Gestion assistée V5-CONS-10 : format et données inchangés ; état de protection, dossier SAF, export multi-profils. Tests ciblés ; non installé |
| Navigation 5 onglets / cloche / session | NAV-01…03, REL-05 | |
| Retrait rappel nœud | RET-01, STO-02 | |
| Retrait bien niveau Actions | RET-02, ACT-01 | |
| Retrait + branches / roulette biens Actions | RET-03/04 | |
| Retrait report jours / J0–J2 / consult sans effet | RET-06/07/08 | |
| Médias / documents | BIE-05/06 | Remontés C1 depuis V2 |
| Path / identité au déploiement | ARB-05/06/16, ACH-02, RET-18/19 | C2 : path transversal ; icon-only remplacé. Réalisés par V4-REF-14 |
| Compteurs titre | ARB-07/18 | |
| Objectifs in-place V4-13 | BIE-03, REL-02 | Norme consolidée C2 ; OUV-08 ouvert |

**Exclusions volontaires (non des pertes) :** laboratoires RAP-03 R01/R02 non validés ; orientations V5 ; Stock temporel V4-00 (RET-10).

**Regroupements :** ACH-02 → ARB-06 ; ARB-18 détaille ARB-07 ; OBJ-03 subdivise OBJ-01 ; FIC-05 clarifie TAC-07/FIC-04.

**Aucun acquis REF-05 en vigueur n’est volontairement omis** ; les détails V1/V2 additionnels sont intégrés lorsqu’une décision encore applicable a été retrouvée (médias, documents, acquisition, abandon, icônes).

---

# Annexe A — Confrontation code (17 déc. 2026 · enrichi C1)

*Norme = corps du référentiel. Ci-dessous : lecture de code de C1 (17 décembre 2026), sans nouveau test ni appareil en C2. Les écarts ouverts par C2 (compactage hors Actions, identité au déploiement, activation du rappel dans la fiche) sont marqués **Divergence**. Ils ne modifient pas la norme.*

*V5-CONS-03 : les lignes 4.1 qui disent encore « non compilé » ou « prochaine livraison cumulative » décrivent l’état avant V5-CONS-01. Cette livraison a installé le `versionCode` 14222, qui les comprend. L’installation n’est ni une observation physique de chaque parcours, ni une réception. Les lignes V5 ci-dessous distinguent implémentation, test, observation sur appareil et réception.*

| Attendu | Code | Statut |
|---|---|---|
| Clés Y nues Actions | `_rowKeyFor(node/action.id)` | Intégré |
| nestBoost paths | `computeEntries` | Intégré |
| minRowHeight / Zone C réserve | présent | Intégré |
| reminder via `_ix` | `openReminderEditor isAction` | Intégré |
| + branches Actions | absent | Absent — conforme RET-03 |
| Swipe branches Actions | absent | Absent — conforme ACT |
| Edit info branch Actions | `showEditButton: false` | Absent — documenté |
| N🔔 si rappel actif | présent | Intégré |
| Temporalité fiche Action | « Activer le rappel » en création et en modification ; brouillon validé avec l’action en une transaction (V4-REF-15) | Intégré (FIC-04) ; qualification sur appareil en attente. Le balayage 7 j reste conforme à RAP-06 |
| Config rappel | balayage, roulette, fiche (activation comprise) | Intégré (FIC-04, IDN-04) |
| Path hors Actions | `TreePathCompaction` / `TreePathRow` dans Biens, Stock, À acheter (V4-REF-14) ; racine exclue et surfaces tactiles étendues (V4-REF-14-C1) | Intégré (ARB-05, ARB-16) |
| toBuyIconOnly | retiré (V4-REF-14) ; titre, icône, `(N)` au déploiement | Intégré (ARB-06) |
| Libellés du balayage (TAC-05) | Actions « Modifier » et matériel « Supprimer la fiche » remplacés par **Renommer** / **Supprimer** ; confirmation Actions « Retirer cette action ? » devenue « Supprimer cette action ? » (le retrait est l’opération distincte de Biens) — V4-REF-14 ; icônes et opérations inchangées | Intégré (D09-14) |
| Balayage RTL besoin (TAC-06 §4) | `_acquireFromSwipe(node, destination)` → `PurchaseAcquireScreen(initialDestination)` ; slots Biens / Stock ; `_abandonFromSwipe` retiré (V4-REF-16) | Intégré ; qualification sur appareil en attente |
| Lisibilité des premiers plans (CHR-06) | `HarmonyForegrounds` ; alias de premier plan dans `InventoryColors` ; `ColorScheme.primary` sombre = `accent` (V4-REF-16) ; titres résolus, `treeStroke`, `guideAccentFor` borné, `bellBadge`, bouton plein `primary` (V4-REF-16-C1) | Intégré ; qualification sur appareil en attente |
| Acquisition depuis la fiche du besoin (ACH-03) | `_openAcquire(destination)` ; commandes Acquérir vers Biens / Stock ; `PurchaseAcquireScreen.initialDestination` obligatoire (V4-REF-16-C1) | Intégré ; qualification sur appareil en attente |
| Orientation (ENV-01) | `EnvironmentPreferences` (`app_preferences`, une par base de profil), `EnvironmentScope` ; orientation fixée par la constitution initiale du profil (`ProfileSession.constituteIfBlank`). Invite `showFirstUseOrientation` et page Orientation **retirées** (`RET-48`, `RET-49`) | Intégré ; tests ; compilé `14219`, non installé ; réception en attente |
| Structure de base de Stock (ENV-02) | `EnvironmentCatalog` hiérarchique (`type`, `parent`, `kind`) ; `InventoryEngine.constituteStockStructure` (parents d'abord, `_insertBaseNode`) ; validation de l'orientation (V4-REF-19, V4-REF-19-C1) | Intégré ; tests moteur et widget ; réalignement des structures plates (V4-REF-19-C2) ; installé 14215, non exercé sur l'inventaire de l'appareil (données utilisateur) ; réception en attente |
| Identité et continuité Biens (ENV-03) | `EnvironmentLinks` (`environment.links`) ; `_establishGoodsContinuity` hiérarchique (création de produit, acquisition, `_writeMove`) ; `pendingGoodsContinuity` (V4-REF-18/19/19-C1) | Intégré ; tests moteur et sauvegarde ; installé 14215 |
| Présélection de la position (ENV-04) | `EnvironmentAffinity.preselect` / `suggest` (genres, départage hiérarchique) ; `InventoryParentField.preselectFromName`, libellés « Parent › Nom » ; création (`assistPosition`) et acquisition (V4-REF-19, V4-REF-19-C1) | Intégré ; tests widget ; installé 14215 ; réception en attente |
| Arborescence Stock assistée (ENV-05) | Retirée V4-REF-19 (`TreeSuggestedRows`, `environment.stock_suggestions`) | Retiré (RET-28) |
| Trois espaces, deux orientations (ENV-01/02, V4-REF-20) | `EnvironmentCatalog.baseFor`, `UsageContext.offered`, `InventoryEngine.constituteEnvironment` | Intégré ; tests moteur, catalogue et widget ; installé 14216, non exercé sur l'inventaire de l'appareil (données utilisateur) ; réception en attente |
| Branches d'orientation (ENV-02, V4-REF-21-C1) | `CataloguePlace.orientation` (`home`, `company`) ; `_constitute` (candidats racine des pièces d'orientation, `_orientationMembersAtRoot`, `_attachToOrientation`) ; `reviseEnvironmentStructure` au démarrage et après restauration (`InventoryApp`) ; révision `environment.structure` = `oriented` | Intégré ; suite complète ; installé 14218 (V4.1-REF-22) ; rattachement unique observé sur l'appareil (« Maison ou appartement » sous Inventaire, six pièces) ; réception en attente |
| Structures initiales pédagogiques (ENV-02, V5-CONS-11) | `EnvironmentCatalog` : arbres distincts Biens/Stock, `NodeType.item`, `isBaseOf` d'À acheter sans éléments simples ; `_insertBaseNode` (quantité 1 en Biens ; niveau plein sans quantité comptée en Stock) ; `constituteIfBlank` seulement sur inventaire vierge ; `reviseEnvironmentStructure` sans créer de lieu jamais lié | Intégré ; suite complète 654 réussis, 7 ignorés, 0 échec ; installé 14238 après réinitialisation autorisée ; arbre domestique observé ; réception en attente |
| Aperçu des rappels et ergonomie tactile (PAR-01, ARB-09/10, V5-CONS-12) | `RemindersSettingsPage`, `ReminderNotificationPreview` ; `TreeHierarchy` 48 / 16 / 64 / 48 / 52 ; surfaces Zone B et `N🔔` | Intégré ; suite complète 658 réussis, 7 ignorés, 0 échec ; installé 14239 ; aperçu, groupes et rangées 48 dp observés ; valeurs financières, cœurs et `N🔔` non présents dans les données, non exercés ; réception en attente |
| Fidélité des valorisations restaurées (BIE-02, SAU-02, V4.1-REF-22) | `BackupPayload.normalizeLegacyNode(…, dataSchemaVersion)` : 0 $ → aucune pour le schéma 1 seulement | Intégré ; test d'aller-retour des quatre états ; installé 14218 ; réception en attente |
| Bulle d'information temporaire (MSG-01) | `showInventoryMessage` : bulle unique en overlay racine sous l'AppBar, contenant visuel partagé avec la bulle des rappels (`inventory_bubble.dart`), 3 s, remplacement sans empilement, gestes transmis au contenu ; Paramètres limité aux échecs et avertissements (`RET-45`) | Intégré ; tests widget ciblés ; **non compilé ni installé** (prochaine livraison cumulative) ; réception en attente |
| Profils Domestique et Entreprise (ENV-01, SAU-01 à 03, RAP-04/05) | `ProfileRegistry`, `ProfileStorage`, `ProfileController`, `ProfileSession` ; écrans de première utilisation et de récupération ; page Profil ; marqueur dans l'AppBar ; cloche transversale `BellReminderSource` ; clés natives `ReminderNativeKey` et `ReminderSqliteBridge.resolve` ; sauvegarde du profil actif (`RET-48` à `RET-50`) | Intégré depuis `14220` (`main.dart` sans base fixe ; `14219` laissait les profils inaccessibles) ; suite complète et tests Android exécutés ; installé sur l'appareil de référence, changement de profil et isolation observés en V5-CONS-13 ; réception en attente |
| Dialogues (MSG-02) | `InventoryDialog`, `showInventoryDialog`, `confirmInventoryAction` ; 12 dialogues migrés (arbres, Actions, fiches, Paramètres) ; voile `InventoryColors.scrim` partagé avec les feuilles modales ; bouton compact sélectionné en `onPetroleum` au lieu du blanc fixe (`RET-51`) | Intégré ; tests ciblés ; non compilé (prochaine livraison cumulative) ; réception en attente |
| Paramètres hiérarchiques (PAR-01) | `settings_screen` (accueil, résumés relus au retour et au premier plan) ; pages `lib/app/settings/` (Orientation, Apparence, Rappels et notifications, Sauvegarde et restauration ; `SettingsPageScaffold`, `SettingsGroupHeader`) ; classement des capacités `ReminderCapabilities` partagé par la page et le résumé ; `PopScope` pendant une opération de sauvegarde ; carte plein écran retirée (`RET-46`, `RET-47`) ; grille matricielle des harmonies (`HarmonyMatrixSpec`, `RET-58`) ; résumé de protection des sauvegardes (V5-CONS-10) | Intégré ; tests widget ciblés ; installé avec 14222 (V5-CONS-01) ; Paramètres observés ; réception en attente. Aide réécrite par V5-CONS-03 (A7), présente dans 14239 et relue sur l’appareil (V5-CONS-13) ; écart de formulation sur « Services » consigné ; réception en attente. Grille Apparence (V5-CONS-09) : tests ciblés ; installée 14235. Correction graphique V5-CONS-09-C1 : fond dominant, trois cercles, quatre colonnes ; installée 14236 ; observée sur le Motorola. Sauvegarde assistée V5-CONS-10 : tests ciblés ; APK debug compilé, non installé |
| Capitalisation sélective des titres (LIN-01) | `InventoryName.display` : mots significatifs capitalisés, mots de liaison FR/EN/ES en minuscules, élisions (`d'`, `l'`) traitées, mots contenant déjà une majuscule préservés (remplace la casse de phrase V4.1-REF-22, `RET-44`) | Intégré ; tests unitaires et widget ciblés ; **non compilé ni installé** (prochaine livraison cumulative) ; réception en attente |
| Propagation structurelle (ENV-03, V4-REF-20) | `_propagate` (création, acquisition, déplacement, `_writeNode`), `_followCorrespondents`, `EnvironmentConstitution.uniting`, `pendingCorrespondences` ; remplace `_establishGoodsContinuity` | Intégré ; tests moteur ; installé 14216 ; réception en attente |
| Confirmation progressive (ENV-06, V4-REF-20) | `environment.unconfirmed`, `_confirmBranch`, `_isEffectiveChange`, `_registerFormerBaseNodes`, `InventoryNode.awaitingConfirmation`, titre italique (`inventoryTitleFontStyle`) | Intégré ; tests moteur, sauvegarde et widget ; installé 14216 ; réception en attente |
| Position correspondante à l'acquisition (ENV-04, V4-REF-20) | `InventoryParentField.correspondenceSourceId`, `InventoryEngine.correspondingPosition` | Intégré ; tests moteur et widget ; réception en attente |
| Report minutes UI | presets | Intégré |
| reminderEligible nœuds | `false` | Intégré |
| Path formation/stand-alone | `TreePathCompaction.condense` / `mustStandAlone` (socle, V4-REF-14 ; anciennement `_canJoinPath` / `_mustStandAlone` dans Actions) | Intégré (ARB-16) |
| Déploiement progressif Actions | pas d’auto-expand ancêtres refresh | Intégré (ARB-17) |
| Compteurs titre + ensure* | `directChildCount` | Intégré (ARB-18) |
| Objectif change in-place | `_syncObjectiveActions` | Intégré (BIE-03) |
| Précisions multi-puces | `ActionNotes` + UI C1 | Intégré (OBJ-03) |
| Fiche temporelle si reminder | `_reminderOn` (rappel enregistré non retiré, ou brouillon) ; retrait appliqué à la validation (V4-REF-15-C1) | Intégré (FIC-04, V4-REF-15, V4-REF-15-C1) |
| Validation sans modification effective | Fiche Action `_dirty`, fiches matérielles `_hasChanges` (valeurs interprétées) : fermeture sans écriture | Intégré (FIC-01 §1, V4-REF-15-C1) |
| Documents et photo d’un Bien | Copie vers le dossier permanent, nœud et documents dans une transaction (`createNode` / `updateAndOptionallyMove` avec `documents`), suppressions après validation, balayage des temporaires au démarrage ; depuis V5-DEV-04 : ajout qualifié (`NodeDocumentWrite.qualification`), requalification, dissociation sans suppression de l'original | Intégré (BIE-06, D09-37, V4-REF-15-C1, V5-DEV-04) |
| Fondations d'Analyse (V5-DEV-01, étape E1 de V5-REF-07) | Schéma 26 : `documents`, `document_links`, `acquisitions`, `acquisition_lines`, `acquisition_field_states` ; `nodes.space = analysis`, `host_node_id`, retrait `ended` ; `InventorySpace.analysis` et racine `…0013` ; migration transactionnelle `_migrateToSchema26` ; sauvegarde données 11 ; fiche Bien écrivant sur `documents` / `document_links`. V5-CONS-03 ajoute les contrôles préalables (intégrité, journal `db_ready`, écriture, espace mesuré, copie vérifiée) | Implémenté. Tests de migration et d'interruption. Installé par V5-CONS-01 (`14222`) : migration et reprise observées sur copie de la base réelle, puis sur l'appareil. Les contrôles préalables de V5-CONS-03 sont dans 14239 ; non rejoués, la base étant déjà en 26. Réception en attente. Écart maintenu : pas d'ouverture en lecture seule si la migration est refusée |
| Domaine Analyse (V5-DEV-02, étape E2 de V5-REF-07) | Règles pures `lib/core/domain/analysis/` (appartenance, projection, agrégation par devise, doublons, intégrité) ; opérations `InventoryAnalysisOperations` (achats, lignes, états, documents, rattachements, terminaison) ; reprise journalisée `analysis.reprise.v1` des achats d'À acheter et des anciens champs ; retrait et suppression pour erreur traitant rattachements et lignes ; suppression d'un besoin précédée de la reprise de ses achats (S-12). `acquireNeed` écrit l'acquisition dans sa transaction (V5-DEV-04, S-48) | Implémenté et testé. Installé avec 14222, présent dans 14239. Parcours d'écriture observés sur le profil temporaire de V5-CONS-13. Réception en attente |
| Espace Analyse en lecture (V5-DEV-03, étape E3 de V5-REF-07) | Cinquième destination à droite d'Actions (`MainNavigationScreen`, projection comme Actions) ; `lib/app/analysis/` sur le socle arborescent commun (zones, guides, icônes et noms de Biens, compactage ARB-16, gestes et consultation communs) ; `loadAnalysisView` / `watchAnalysisSources` ; zone B = agrégat de branche par devise avec marqueurs `+` `?` `…` et `—` pour l'inconnu ; consultation des nœuds, de la racine, d'« À traiter » et des acquisitions ; historique ; ouverture de document mutualisée (`document_opening.dart`) | Implémenté, intégré et testé ; rendu observé en environnement de test. Installé avec 14222, présent dans 14239. Consultations et montants observés sur le profil temporaire de V5-CONS-13 ; arrondi compact de la zone B à juger en réception. S-52 clos : compactage ARB-16 et racine « Inventaire », l'exemple de V5-REF-06-C1 est illustratif. Réception en attente |
| Parcours d'acquisition et patrimoine documentaire (V5-DEV-04, étape E4 de V5-REF-07) | Commande « Analyse » au balayage RTL des biens (5e emplacement) → `AnalysisSubjectScreen` ; fiche d'acquisition `AcquisitionEditorScreen` validée par `saveAcquisition` (une transaction) ; écran d'acquisition vivant (modifier, supprimer avec conséquences, doublon résolu explicitement, valeur d'origine d'une correction) ; actions de document (`analysis_document_actions.dart` : ouvrir, qualifier, dissocier, associer, préparer une acquisition, supprimer définitivement) ; « À traiter » espace de traitement ; `acquireNeed` écrivant l'acquisition (`PaidPriceScope`) ; conséquences de la suppression pour erreur (`readDeletionImpact`) ; anciens champs d'achat figés | Implémenté, intégré et testé ; rendu observé en environnement de test. Installé avec 14222, présent dans 14239. Parcours d'acquisition et documents observés sur le profil temporaire de V5-CONS-13. S-56 levée par V5-DEV-05. Écart maintenu : quarantaine documentaire non réalisée (S-55). Réception en attente |
| Continuité chromatique du démarrage (CHR-05, DEM-01) | Miroir launch enrichi (`dominantDeep`, accents) ; 21 `splash_icon_<id>` ; `setSplashScreenTheme` ; `NormalTheme` transparent ; `InventoryLaunchMark` au chargement Flutter ; lanceur recoloré chrome Minéral | Implémenté ; tests appearance ciblés ; non compilé ni installé ; observation appareil en attente |
| Identité ScoopInventoryBox (CHR-07, CHR-05, DEM-01) | Cube isométrique + viseur ; rasters Android pose finale ; animation Flutter 1 600 ms pendant le chargement réel ; réduction d’animations respectée | Implémenté ; tests appearance ciblés ; installé ensuite en 14223 ; observation appareil : rupture splash final puis animation |
| Continuité visuelle du démarrage (CHR-05, CHR-07, DEM-01) | Splash natif sans logo ; icône système transparente ; Flutter porte la première apparition de ScoopInventoryBox | Implémenté ; tests appearance ciblés ; installé 14224 ; cold start observé sur Motorola. Disposition de démarrage ensuite remplacée par V5-CONS-07 |
| Démarrage statique ScoopInventoryBox (CHR-05, CHR-07, DEM-01) | Pose finale dès le splash natif ; chargement Flutter aligné (canevas apparent 288 dp, marge raster 16 %) ; animation et mécanismes exclusifs retirés ; trajectoire conservée en documentation | Implémenté ; tests appearance ciblés ; installé 14230 ; cold start observé sur Motorola. Proportions ensuite actualisées par V5-CONS-08 |
| Proportions et rendu natif ScoopInventoryBox (CHR-05, CHR-07, DEM-01) | Marge 29,2 % ; raster splash 288 px ; fenêtre Activity avec logo ; lanceur moins occupant ; statut `dominantDeep` | Implémenté ; tests appearance ciblés ; installé 14234 ; cold start 14234 non observé (appareil en veille) |
| Organisation d'Analyse et patrimoine immatériel (V5-DEV-05, étape E5 de V5-REF-07) | Regroupements et éléments propres ; « Services » créé au premier besoin ; rattachement à un bien ; `moveFromAnalysis` ; renommage et déplacement des biens membres sur l'identité commune ; indicateur d'acquisition en sous-ligne de Biens ; terminaison `ended` ; suppression avec conséquences et documents conservés ; lecture d'Analyse sans écriture de racine | Implémenté, intégré et testé ; rendu observé en environnement de test. Installé avec 14222, présent dans 14239. Création, indicateur, terminaison et retrait observés sur le profil temporaire de V5-CONS-13 ; suppression définitive non exécutée. Annonces de conséquences incomplètes consignées dans ce rapport. S-50, S-56 et S-57 levées. Écart : ordre des biens modifiable dans Biens seulement. Réception en attente |
| Cycle vs roulette | roulette utilisée ; cycle encore dans le code sans appelant d’interface ; panneau jours/semaines inatteignable | Conforme à FIC-05 pour l’usage. Cycle = dette, non norme |
| Tap trailing `N🔔` | roulette ; `cycleReminderInterval` sans appelant d’interface | **Conforme** à la roulette. Q3 résolu. Le code mort du cycle et les textes de contrat qui le décrivent encore sont une dette, non une norme |
| Titre action après changement objectif | réécrit au libellé d’objectif | Conforme à V4-13 / BIE-03. Q2 résolu. OUV-08 ouvert si l’on voulait conserver un titre personnalisé |
| Pastille cloche chiffrée | `Badge` label = `_bellVisibleCount` | **Intégré** (E9) |
| Bulle Reporter | Absent (Vu/Consulter seulement) | **Conforme §10.1** ; X7 corrigé dans RAP-04 |
| Désactiver rappel / snooze in-app | `setReminderEnabled` / panneau orphelin | **Inatteignable** — Q5 |
| Acquisition homonyme Biens | `duplicateGoodsName` ; pas d’assoc UI | **Partiel** — OUV-09 |
| Densité police 16 / pad 0–2 / rangée 48 | `TreeHierarchy` | Intégré (ARB-10, V5-CONS-12) |
| `+` cible Action = mode nom | `action_creation_screen` | Intégré (FIC-02) |
| Icon-only + sous-ligne V4-12 | titre/`(N)` non visibles déplié | **Divergence** ARB-06. Q1 résolu en norme ; code non aligné |
| Medium press pendant maintien | Timer 350 ms ouvre sous-ligne | **X1** — norme = code (V3 « au relâchement » historique) |
| Medium puis drag referme info | ouverture 350 → fermeture à 850 | **X2** — non arbitré |
| Brouillon sœur Actions | `syncDraftFromText`, gardes `quickDraftBlocks` (V4-REF-13-C1) | **X3** levé en code ; qualification : rapport V4-REF-13-C1 |
| Famille Élégance | `ChromaticHarmonyFamily.elegance` | **X4** corrigé (ex-Pastels) |

### Anomalies signalées — analyse

| Signalement | Verdict |
|---|---|
| Disparition commandes arbre Actions | Non régression non autorisée pour `+`/swipe branches : **retraits volontaires**. Leaves conservent swipe. |
| Disparition cloche Actions | N🔔 présent si rappel **actif** ; absence sans rappel = **C7**. Cloche AppBar présente. |
| Disparition paramètres temporels fiche | Présents si un rappel existe. Absents à la création et avant le balayage jusqu’à V4-REF-15, qui ajoute l’activation dans la fiche (**FIC-04**). |
| Impossibilité configurer rappel | Le balayage puis la roulette et la fiche permettent de configurer ; depuis V4-REF-15, la fiche active aussi un rappel absent (**FIC-04**). |
| Incohérences compactage | La norme C2 attend le mécanisme dans les quatre espaces. Seul Actions le réalise à la lecture C1. Ce n’est plus une particularité volontaire. |
| Disparition emplacements À acheter | Les nœuds restent. Les titres des ancêtres dépliés sont masqués. C2 exige qu’ils restent visibles (**ARB-06**). |

**Lecture V4-REF-09 (17 déc. 2026) :** les lignes ci-dessus ont été réexaminées. Les écarts confirmés et les écarts nouvellement révélés figurent au [registre des divergences V4-REF-09](../rapport-v4.1/_v4-ref-09/registre-divergences.md) (`D09-nn`). Cela vaut en particulier pour la ligne « Objectif change in-place » : le changement est intégré en SQLite, mais la planification Android n’est pas réalignée (D09-04, D09-05). Le registre ne modifie pas la norme.

---

# Annexe B — Index

IDN-01…04 · DON-01…06 · ARB-01…19 · TAC-01…15 · BIE-01…08 · STO-01…03 · ACH-01…04 · ACT-01…07 · REL-01…05 · FIC-01…05 · OBJ-01…03 · RAP-01…12 · REC-01…02 · ICO-01…05 · LIN-01…04 · MED-01 · MSG-01 · CHR-01…07 · NAV-01…03 · SAU-01…03 · PAR-01 · DEM-01…02 · INV-01…05 · RET-01…23 · REP · OUV (§21).

**Total après C2 :** les entrées C1, plus IDN-04. Aucun identifiant renommé. 21 harmonies · matrices · relations · contradictions · correspondance REF-05 · modalités.

**Lecture C2 de l’annexe A :** les lignes antérieures décrivent le code lu le 17 décembre 2026. Lorsqu’une ligne contredit ARB-05, ARB-06 ou FIC-04, la norme est l’entrée, et la ligne d’annexe enregistre l’écart.

*Fin du référentiel permanent. Actualisation selon section « Modalités d’actualisation » après décision utilisateur explicite.*

---

