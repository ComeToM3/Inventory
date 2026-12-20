# V4-REF-17 — Consolidation des acquisitions et construction assistée de l'environnement utilisateur

**Cycle :** Inventory 4.1 · **Mandats :** V4-REF-16-C1 (étape 1) et V4-REF-17 (étapes 2 à 6) · **Date :** 18 déc. 2026
**Rapport intermédiaire :** [V4-REF-16-C1 — finalisation des contrastes et des acquisitions](v4-ref-16-c1-finalisation-contrastes-acquisitions.md)

## 1. Besoin et finalité

Le mandat global a deux objets.

- **Achever REF-16.** Il fallait corriger les contrastes résiduels et harmoniser l'acquisition depuis la fiche du besoin avec celle du balayage.
- **Aider à construire l'environnement matériel.** Une orientation facultative par contextes d'usage alimente un catalogue d'emplacements suggérés. Ces emplacements deviennent réels seulement quand l'utilisateur valide une fiche ou une acquisition qui s'en sert. Une assistance sémantique propose où ranger un objet d'après son nom.

Toutes ces aides restent sans mode spécialisé, sans création massive et sans réorganisation de l'existant.

## 2. État antérieur

- **Fiche du besoin.** Elle portait une commande unique « Acheté », avec Biens présélectionné. La correction (`RET-24`) est réalisée en V4-REF-16-C1 ; voir le rapport intermédiaire.
- **Position.** Le sélecteur (`InventoryParentField` → `InventoryHierarchyStepSelector`) ne proposait que des emplacements réels. Dans l'acquisition, la position par défaut était le premier emplacement, un choix arbitraire.
- **Moteur.** Aucune notion de contexte d'usage, de lieu suggéré ou de continuité de lieux entre Stock et Biens.
- **Sémantique.** Le résolveur de concepts (`InventoryIconResolver.resolveKey`, `TitleLinguistics`) servait aux icônes seulement.
- **Onboarding.** L'onboarding guidé est reporté (`REP-03`).

## 3. Références applicables

- Référentiel fonctionnel :
  - `ACH-03` (acquisition) ;
  - `FIC-02` (sélecteur) ;
  - `DON-02` (racines) et `DON-06` (fiche non consultée) ;
  - `LIN-02` et `LIN-04`, `ICO-01` ;
  - `SAU-02` (sauvegarde) et `PAR-01` (Paramètres) ;
  - `IDN-04` (parcours complémentaires) ;
  - `REP-03`.
- `Inventory-UX-Principles.md` §3 : stabilité, choix de l'utilisateur.

Le mandat est la décision approuvée. Aucune disposition remplacée (`RET-*`) n'est réintroduite.

## 4. Étapes, décisions et justifications

### Étape 1 — Finalisation de REF-16 (V4-REF-16-C1)

Voir le [rapport intermédiaire](v4-ref-16-c1-finalisation-contrastes-acquisitions.md).

- **Contrastes.** Les titres d'arbre sont résolus en luminosité au seuil 4,5. Le trait neutre et les accents d'attache sont portés au seuil 3. La pastille de la cloche et le bouton plein sont lisibles.
- **Fiche du besoin.** Elle propose deux commandes, Acquérir vers Biens et Acquérir vers Stock, sans destination présumée.
- **Référentiel.** `CHR-04`, `CHR-06.6–9` et `ACH-03` sont actualisés ; `RET-24` et `RET-25` sont inscrits.

### Étape 2 — Catalogue (`lib/core/environment/`)

- **`UsageContext`.** Trois familles : personnel, professionnel et organisation.
- **`SuggestedLocation`.** Chaque lieu porte :
  - un identifiant stable et un nom ;
  - ses familles et des synonymes ;
  - un indicateur `stockRelevant`.
- **`EnvironmentCatalog`.** 18 lieux, conformes à la liste du mandat. Le Bureau est commun aux familles personnelle et professionnelle.
- **Structure minimale de Stock.** Elle exclut Chambre, Salon, Espace de travail et Administration. Ce sont des lieux de vie ou de gestion, non des lieux de provisions ou de fournitures.
- **Correspondance des noms.** `TitleLinguistics.normalize` et `singularize`, appliqués mot par mot : insensible à la casse, aux accents et au pluriel.
- **`EnvironmentAffinity`.** C'est une table de correspondance entre les concepts du résolveur existant et des lieux. Ce n'est **pas** un moteur sémantique parallèle : l'élection du concept reste celle de `LIN-04`.

### Étape 3 — Orientation (`ENV-01`)

- **Persistance.** `EnvironmentPreferences` enregistre la clé `environment.contexts` dans `app_preferences`. La table était déjà exportée et restaurée génériquement, donc **aucun changement de schéma ni de format de sauvegarde**.
- **Accès.** `EnvironmentScope` est optionnel (`maybeOf`) : un écran isolé ou un test sans scope n'a ni orientation ni suggestion.
- **Invite de première utilisation.** Elle est proposée une fois, seulement si l'orientation n'a jamais reçu de réponse et que `InventoryEngine.hasUserContent()` est faux. « Commencer sans orientation » et la fermeture de l'invite valent réponse.
- **Paramètres.** Une section Orientation est placée avant Apparence, avec le même sélecteur à cases.
- **Décision d'ingénierie.** L'invite n'est pas proposée à un inventaire existant. Sur un inventaire déjà construit, elle serait une interruption sans contrepartie ; Paramètres suffit.

### Étape 4 — Matérialisation (`ENV-03`, moteur)

- **Points d'entrée.**
  - `createNode(parentSuggestion:)`.
  - `acquireNeed(destinationSuggestion:)`. En Stock, la suggestion n'est admise qu'avec un nouveau produit ; sinon le moteur refuse avec `invalidPurchaseDestination`.
- **Atomicité.** La matérialisation a lieu dans la transaction de l'écriture (`_run` = `_db.transaction`). Tout échec ultérieur, comme un homonyme ou une valeur invalide, annule aussi le lieu.
- **Réutilisation.** Un emplacement ou contenant actif du même espace, non protégé, qui porte le nom ou un synonyme est réutilisé. S'il y en a plusieurs, le moteur refuse avec `ambiguousSuggestedLocation`, plutôt que d'associer au hasard.
- **Création.**
  - L'emplacement est créé sous la racine permanente.
  - Il est marqué `awaitingSheetConsultation`, c'est-à-dire créé sans fiche (`DON-06`).
  - Les colonnes de valeur sont explicitement nulles. Leurs valeurs par défaut (quantité 1, valorisation financière) violeraient la contrainte `CHECK` d'un emplacement.
- **Continuité Stock → Biens.** Une matérialisation en Stock établit aussi le lieu dans Biens s'il n'y existe pas. Biens décrit l'environnement matériel commun : le produit Stock « Café » rangé en Cuisine rend Cuisine réelle dans Biens. L'inverse n'est pas fait, car un lieu de Biens n'est pas nécessairement un lieu de provisions.
- **Garde.** Un parent réel et une suggestion fournis ensemble, ou un lieu non offert dans l'espace (Chambre en Stock), sont refusés avec `invalidHierarchy`.

### Étape 5 — Interface et assistance (`ENV-02`, `ENV-04`)

- **`HierarchyStepOption.place`.** Les lieux suggérés sont des options du **même** sélecteur, sans faux nœud.
  - **Place.** Elles suivent les emplacements réels, au niveau des enfants de la racine, là où la matérialisation les placera.
  - **Apparence.** Le nom est en italique et en couleur atténuée, avec la marque « suggéré ». Le pictogramme est celui que le lieu portera une fois réel (`InventoryGlyph.forName`).
  - **Accessibilité.** L'annonce est « …, emplacement suggéré, créé seulement à la validation ».
- **`InventoryParentField`.** Il gagne quatre paramètres :
  - `offerSuggestedPlaces`, `selectedPlace` et `onPlaceSelected` pour les lieux suggérés ;
  - `assistName` et `assistType` pour les propositions, jusqu'à trois puces sous le sélecteur ;
  - `preselectAssisted` pour la présélection.
- **Ordre et sélection des propositions.** Les propositions réelles passent avant les suggestions. Un lieu suggéré déjà représenté par un réel est masqué. Si un lieu choisi devient réel, par exemple créé via `+`, la sélection bascule sur le réel.
- **Fiche de création.** Elle ne propose les lieux qu'en Biens et Stock, en création seulement. Les puces de proposition n'y changent pas la position courante.
  - Après validation, la position devient le lieu réel, si bien que « Continuer » ne le recrée pas.
  - Le `+` imbriqué transmet le lieu choisi (`initialSuggestedParent`) : l'emplacement créé y est rangé, et le lieu ne devient réel qu'à la validation de cette fiche.
- **Acquisition.** La présélection automatique prend la meilleure proposition au lieu du premier emplacement. Elle ne s'applique que si rien n'est choisi : un choix explicite n'est jamais remplacé, et l'espace n'est jamais choisi par l'assistance.
- **Contrôleur.** `createNodeAt(parentSuggestion:)` et `acquireNeed(destinationSuggestion:)` sont prolongés. Après matérialisation, la racine est rafraîchie. Pour la continuité Biens, `refreshChildren` recharge les enfants de la racine Biens sans perdre son état de dépliage (`NAV-02`), plutôt qu'un rechargement complet.

## 5. Mécanismes réutilisés, étendus ou créés

| Mécanisme | Sort |
|---|---|
| `InventoryHierarchyStepSelector`, `InventoryParentField` | Étendus (options suggérées, propositions) — pas de second sélecteur |
| `InventoryIconResolver.resolveKey`, `TitleLinguistics` | Réutilisés (concept, normalisation) |
| `InventoryGlyph.forName` | Réutilisé (pictogramme du futur lieu) |
| `InventoryEngine._run`, `_ensurePermanentRoot`, `awaitingSheetConsultation` | Réutilisés |
| `app_preferences` et son export générique | Réutilisés (aucun schéma, aucun format) |
| `ChoiceChip` Material | Réutilisé (propositions) |
| `EnvironmentCatalog`, `EnvironmentAffinity`, `EnvironmentPreferences`, `EnvironmentScope`, `UsageContextSelector` | Créés |
| `InventoryErrorCode.ambiguousSuggestedLocation`, `InventoryEngine.hasUserContent`, `InventoryTreeController.refreshChildren` | Créés |

## 6. Comportements, règles et exceptions

Le détail normatif figure dans `ENV-01` à `ENV-04` du référentiel. Points saillants :

- **Consulter ou sélectionner ne crée rien.** Un emplacement n'est créé qu'à la validation.
- **Pas de retour au virtuel.** Un lieu matérialisé est un emplacement ordinaire : on peut le renommer, le déplacer ou le supprimer, mais il ne redevient pas une suggestion.
- **Changer d'orientation est sans effet sur les données.** Seule l'offre de lieux suggérés change.
- **Liberté de l'utilisateur.**
  - Les emplacements personnalisés restent libres (`+`).
  - Il peut ignorer toute proposition et choisir n'importe quel emplacement réel ou suggéré.

## 7. Acquis préservés et parcours complémentaires

- **Acquisition (`ACH-03`).** Inchangés :
  - le partiel et le complet ;
  - la règle D03 (conserver ou remettre à 1) ;
  - la règle D06 (prix payé distinct de la valeur) ;
  - le refus d'homonyme `duplicateGoodsName` et la transaction unique ;
  - le balayage et la fiche du besoin vers Biens et vers Stock.
- **Sélecteur (`FIC-02`).** Le `+`, les flèches et la cible de la fiche Action (`action_creation_screen`) sont inchangés : `place` est nul et le rendu est identique.
- **Hiérarchie.** Les règles sont inchangées : pas de bien simple sous la racine Biens (`BIE-08`), racines protégées, « À classer » exclu des correspondances.
- **Sauvegarde.** Le format et la version du schéma de données sont inchangés. L'orientation fait l'aller-retour avec les autres préférences, et les lieux matérialisés sont des nœuds ordinaires (test d'aller-retour).
- **Arborescences.** Aucune modification des quatre arbres. Les lieux suggérés n'y figurent pas.

## 8. Vérifications et niveau de preuve

| Vérification | Niveau |
|---|---|
| `flutter analyze lib test` : aucune erreur ; seul avertissement préexistant `backup_payload.dart:315` (cast inutile) ; remarques informatives préexistantes ou d'autres chantiers | Qualification technique |
| Suite complète `flutter test` : **395 réussis / 4 ignorés / 0 échec** (référence avant mandat : 350 / 4 / 0) | Qualification technique |
| `environment_catalog_test` (10) : catalogue, offre par espace, correspondances, affinités, ordre réel puis suggéré | Qualification technique |
| `environment_materialization_test` (13) : aucune écriture sans validation ; création dans Biens et dans Stock avec continuité Biens ; réutilisation insensible à la casse ; pas de doublon ; ambiguïté refusée ; annulation sur homonyme ; lieu persistant après suppression de l'objet ; refus Chambre en Stock et parent plus suggestion ; acquisition vers Biens et vers Stock ; Stock existant plus suggestion refusé, besoin inchangé | Qualification technique |
| `environment_preferences_test` (6) : sans orientation mémorisée ; familles multiples ; valeurs inconnues ; nœuds intacts au changement ; aller-retour de sauvegarde (orientation, Cuisine matérialisée dans Biens et Stock, non consultée) | Qualification technique |
| `environment_assistance_test` (8, interface) : suggestion choisie sans création puis matérialisée à la validation avec l'objet dedans ; réel avant suggéré et masquage ; sans orientation, aucune suggestion ; présélection d'acquisition, matérialisation en Stock et en Biens ; choix explicite non remplacé ; invite sur inventaire vierge seulement ; Paramètres modifiables, inventaire intact | Qualification technique |
| Tests C1 (contrastes, fiche du besoin) | Qualification technique (rapport intermédiaire) |
| Chaînes examinées : de la fiche ou de l'acquisition jusqu'à la transaction moteur, la persistance, l'arbre et la sauvegarde | Fonctionnalité intégrée (examen) |
| APK debug `14210` compilé | Compilation |
| Installation sur le Motorola de référence (Wi-Fi, `ZT322P23HJ`) | **Réalisée** : `install -r` cumulatif via `tool/adb_inventory.py` ; `versionCode` 14205 → **14210** ; `firstInstallTime` inchangé (données conservées) ; SHA-256 du `base.apk` installé = celle de l'APK local (`e18b5ba1…deac23`). Aucune désinstallation, aucune réinitialisation. Installation seule : **aucune observation d'interface** effectuée |
| Observation fonctionnelle sur appareil | **Non réalisée** (le premier plan était une application étrangère ; aucune interaction avec elle) |
| Réception utilisateur | En attente |

## 9. Divergences, limites et risques résiduels

- **Pas d'observation sur appareil** de 14206 à 14210. La lisibilité réelle des lignes suggérées et des puces sur les 21 harmonies n'est vérifiée que par construction : les couleurs sont `mutedText`, au seuil 4,5 en CHR-06.
- **Affinités.** La table couvre les concepts courants du lexique. Un titre sans concept n'obtient aucune proposition ; c'est le comportement voulu, sans heuristique arbitraire.
- **Réutilisation stricte.** Elle repose sur le nom ou un synonyme catalogué. Un emplacement réel nommé autrement, mais dont le nom élit un concept de lieu, peut être *proposé* par l'assistance. Il ne masque pas pour autant le lieu suggéré correspondant. Ce choix est délibéré : seule une correspondance certaine évite un doublon apparent sans association arbitraire.
- **Homonymes d'emplacements (`OUV-01`).** L'arbitrage reste ouvert. La matérialisation ne le tranche pas : en cas d'ambiguïté, elle refuse et laisse l'utilisateur choisir.
- **Synonymes.** Le catalogue rattache Cellier et Arrière-cuisine à Garde-manger. Ce rattachement est un choix de catalogue, modifiable sans effet sur les données.

## 10. Identifiants normatifs

- **Créés :** `ENV-01` à `ENV-04`, section 18 bis ; préfixe `ENV` ajouté au schéma d'identifiants.
- **Complétés :** `DON-06` (nouvel acteur qui pose l'indicateur), `FIC-02`, `ACH-03`, `SAU-02`, `PAR-01`.
- **Matrice d'applicabilité :** nouvelle ligne pour les emplacements suggérés et l'assistance de destination (`ENV-02` à `ENV-04`).
- **`REP-03` :** reste **reporté**, avec une note : `ENV-01` est distinct et limité.
- **Étape 1 :** `CHR-04`, `CHR-06`, `RET-24` et `RET-25`.

## 11. Actualisations documentaires

- **Référentiel fonctionnel :** entrées ci-dessus et annexe A, avec trois lignes intégrées en attente de qualification sur appareil.
- **`docs/INDEX.md` §6 :** livraisons V4-REF-16-C1 et V4-REF-17.
- **Aucune** disposition remplacée par REF-17 ; aucune entrée `RET` nouvelle.

## 12. Arbitrages ouverts

Aucun nouveau. `OUV-01`, l'unicité des noms d'emplacements, reste ouvert ; la matérialisation le respecte en refusant l'ambiguïté.

## 13. Version et dépôt

- **Version :** pubspec inchangé, `2.0.0+6196`. Build `14210` compilé par `flutter build apk --debug --build-number=14210` dans `build/app/outputs/flutter-apk/app-debug.apk`.
- **Installation :** réalisée le 18 déc. 2026 (19 h 22) sur le Motorola de référence, connexion Wi-Fi, identifiant `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp`, par `python tool/adb_inventory.py -s <id> install build/app/outputs/flutter-apk/app-debug.apk`. Contrôles : package `io.github.cometom3.inventory` vérifié ; `versionCode` lu avant (14205) et après (14210) ; `firstInstallTime` inchangé (2026-11-25 23:22:32) ; SHA-256 du `base.apk` installé identique à l'APK local.
- **Conséquence de l'écart d'installation.** L'appareil portait 14205. Les livraisons 14206 à 14209 (REF-14-C1, REF-15, REF-15-C1, REF-16) n'y avaient donc pas été installées ; elles le sont désormais avec REF-17, par installation cumulative. Leur qualification physique reste à faire.
- **Premier plan au moment de l'installation.** Les Paramètres Android étaient au premier plan. Aucune action n'a été faite dans cette application, et aucune injection n'a eu lieu. Le garde-fou `focus` a renvoyé `focus_absent` : il n'a pas été nécessaire puisque l'installation ne passe pas par l'interface.
- **Dépôt :** aucun commit ni push. Les modifications coexistent avec le travail non commité des chantiers antérieurs (REF-15-C1, REF-16), à séparer par domaine lors d'un mandat de consolidation.

## 14. Verdict

Objectif **satisfait en code et en qualification technique** sur les six points du mandat :

1. finalisation REF-16 ;
2. orientation ;
3. catalogue ;
4. matérialisation ;
5. assistance sémantique ;
6. qualification cumulative, avec une suite complète sans échec.

**Installation réalisée** (`versionCode` 14210, cumulative, données conservées). **Qualification fonctionnelle sur appareil et réception utilisateur en attente** : l'observation des parcours (orientation, suggestions, matérialisation, acquisition) n'a pas encore été faite.
