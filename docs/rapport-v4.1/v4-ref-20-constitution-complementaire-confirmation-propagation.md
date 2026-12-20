# V4-REF-20 — Constitution initiale complémentaire, confirmation progressive et cohérence structurelle entre les espaces

**Mandat :** « Inventory V4.1 — Constitution initiale complémentaire et confirmation progressive des structures », étendu par « Consolidation des orientations et cohérence structurelle entre les espaces » (intégré au mandat global, sans chantier indépendant).
**Date :** 18 décembre 2026 · **Cycle :** Inventory 4.1
**Version installée :** `versionCode` 14216 (`versionName` 2.0.0, `pubspec` inchangé `2.0.0+6196`) · **Aucun commit ni push.**

## 1. Besoin et finalité

À la validation de l'orientation, V4-REF-19-C2 ne constituait que Stock, et la continuité vers Biens n'était déclenchée que par le rangement d'un produit. Le mandat demande :

- de réduire les orientations proposées à deux ;
- de doter Biens et À acheter de leurs propres référentiels ;
- de constituer chaque élément une seule fois ;
- de distinguer les éléments générés de ceux que l'utilisateur a faits siens, par une **confirmation progressive** ;
- de maintenir une **cohérence structurelle** (emplacements et biens contenants) entre Biens, Stock et À acheter, sans doublon, sans association arbitraire et sans jamais propager les produits, besoins, valeurs ou Actions.

## 2. État antérieur

Les mécanismes suivants existaient (V4-REF-19, V4-REF-19-C1 et V4-REF-19-C2) :

- quatre orientations proposées ;
- un référentiel hiérarchique de Stock ;
- des liens d'identité `environment.links` ;
- une continuité Stock → Biens au rangement d'un produit ;
- un réalignement unique des structures plates ;
- la présélection de la position par genre de lieu.

En revanche, il n'existait :

- aucun référentiel propre à Biens ni à À acheter ;
- aucune notion de confirmation ;
- aucune propagation à partir de Biens, à partir d'À acheter, ni pour les structures créées par l'utilisateur.

## 3. Références applicables

Le référentiel fonctionnel porte les entrées ENV-01 à ENV-04 et ENV-06 (nouvelle), ainsi que DON-06, SAU-02, PAR-01, LIN-02, BIE-08, ARB-05 et ARB-06. S'y ajoutent `inventory-project.mdc` §3 (socle arborescent commun) et §5 (aucun changement de schéma, de format ni de version produit), ainsi que l'arbitrage OUV-01, qui reste non tranché.

## 4. Décisions et justifications

| Sujet | Décision retenue | Justification |
|---|---|---|
| Orientations | Seules **Maison ou appartement** et **Entreprise** sont proposées. Les valeurs `professional` et `organization` déjà enregistrées sont conservées, lues et maintenues par les validations ultérieures, mais elles ne constituent plus rien. Leurs nœuds plats ne sont pas réalignés. | Mandat (retrait sans altérer les données). |
| Référentiels | Stock est inchangé par rapport à C1 et C2. Biens contient des pièces seulement. À acheter est l'**union** des deux, chaque lieu y figurant une fois avec les noms de Biens (« Chambre principale »). | Mandat. Les biens contenants de Stock ne sont pas imposés à Biens. |
| Constitution unique | Le lien d'identité est conservé indépendamment du nom, de la position, de la nature et de l'existence. Un élément n'est jamais recréé, et ses sous-lieux ne le sont pas non plus après la suppression d'un parent. | Mandat (« une seule fois »). Réutilise `environment.links`. |
| Nature | Seul un nœud de la **nature du lieu** est adopté. Un homonyme d'une autre nature est signalé. | Supprime l'adoption avec nature conservée (RET-37). |
| Confirmation (ENV-06) | Une confirmation est provoquée par un changement effectif de l'état enregistré (renommage, déplacement, ajout à l'intérieur, changement de caractéristique) et remonte aux ancêtres. Le réordonnancement des frères ne confirme pas. Un déplacement confirme la nouvelle branche. Les créations manuelles sont confirmées d'emblée. | Mandat. La confirmation est distincte de DON-06, et les deux états se lèvent indépendamment. |
| Visuel | Le titre est en italique dans l'arborescence et dans les chemins compactés, avec le libellé d'accessibilité « (proposé) ». | Indication discrète, sans nouveau geste ni écran. Socle arborescent commun aux quatre espaces. |
| Propagation (ENV-03) | La propagation est **événementielle** : seule la branche de la structure touchée est propagée, du haut vers le bas, dans la même transaction. Un correspondant lié est réutilisé. À défaut, un nœud unique de même nature et de même nom est adopté sous le correspondant du parent. À défaut, le nœud est créé, non confirmé. | Mandat. Aucune migration de masse. |
| Condition | La propagation n'a lieu que si un référentiel structurel existe (liens non vides). | Sans orientation, les espaces restent indépendants, ce qui conserve les parcours antérieurs (sauvegarde et achats non orientés). |
| Suppression | Un correspondant supprimé n'est jamais recréé et rien n'est propagé sous lui. Supprimer une source ne supprime pas ses correspondants. | Mandat (« suppressions respectées », RET-39). |
| Conflits | En cas d'ambiguïté, de nature différente ou de nom de bien pris (LIN-02), la branche est **mise en attente** et signalée dans Paramètres avec l'espace concerné. L'opération de l'utilisateur n'est jamais refusée. | Aucune association arbitraire ni aucun doublon (RET-38). |
| Suivi | Un correspondant **non confirmé** suit le renommage, le déplacement et la conversion emplacement → contenant de sa source. Un correspondant confirmé n'est jamais modifié. La conversion d'un contenant en bien simple n'est pas suivie. | Mandat (conséquences des renommages, déplacements et changements de nature), sans écraser un choix de l'utilisateur. |
| Fusion d'identités | Un nœud lié sous une identité `u:<nœud>` peut être réutilisé sous une autre identité si les deux ne désignent jamais deux nœuds d'un même espace. L'identité du catalogue subsiste, et deux identités du catalogue ne fusionnent jamais. | Corrige le doublon révélé par l'essai : une structure créée par l'utilisateur puis reconnue par une validation ultérieure. |
| Acquisition | La position correspondant **par identité** au lieu du besoin est proposée et présélectionnée. La présélection par le nom n'est retenue qu'à l'intérieur de cette position. | Cohérence structurelle À acheter → Biens / Stock (ENV-04). |

## 5. Comportements attendus (synthèse)

**Validation d'une orientation.** Elle crée la hiérarchie dans les trois espaces : Stock (Cuisine › Réfrigérateur, Garde-manger…), Biens (six pièces pour Maison) et À acheter (l'union). Tous ces éléments sont en italique. Revalider ne crée rien de plus.

**Propagation d'une structure.** Exemple : Lait rangé dans Stock Cuisine › Réfrigérateur.

- Biens : la Cuisine existante est réutilisée et le Réfrigérateur est créé (bien contenant, quantité 1, sans valeur), non confirmé.
- Stock : Cuisine et Réfrigérateur passent en caractères droits.
- Le Lait reste dans Stock.

Exemple : Cave créée dans Stock. Elle apparaît dans Biens et dans À acheter, en italique.

**Inventaire antérieur.**

- **Validation de l'orientation.** À la première constitution de cette version, les éléments de base encore intacts sont enregistrés non confirmés. Tous les autres éléments sont confirmés, une seule fois.
- **Sans nouvelle validation.** Aucun élément n'est marqué. Sur l'appareil, l'arborescence s'affiche donc entièrement en caractères droits.

## 6. Réalisations et mécanismes

| Composant | Statut | Rôle |
|---|---|---|
| `EnvironmentCatalog` / `CataloguePlace` | Étendu | Référentiels par espace (`baseFor`, `nameIn`). Introduit `UsageContext.offered` et maintient les orientations retirées hors des propositions. |
| `EnvironmentConstitution.resolve` | Étendu | Les candidats sont filtrés par nature. Ajoute la règle `uniting` (fusion d'identités). |
| `EnvironmentLinks` | Étendu | `isEmpty`, `merging`. |
| `InventoryEngine` | Étendu | Constitution des trois espaces. `_propagate` / `_propagateInto` couvrent les trois espaces et les deux sens. `_followCorrespondents` assure le suivi. La confirmation passe par `_confirmBranch`, `_isEffectiveChange` et `_registerFormerBaseNodes`. `pendingCorrespondences` liste les branches en attente avec leur espace. `correspondingPosition` est ajouté. `onStructureChanged` est appelé une fois par opération validée (profondeur de `_run`). |
| `InventoryNode.awaitingConfirmation` | Créé | État exposé par le moteur. |
| `inventoryTitleFontStyle` | Créé | Style commun, appliqué dans `inventory_tree_screen` et `tree_path_row` ; aucun second moteur. |
| `InventoryParentField` | Étendu | `correspondenceSourceId`, utilisé par `purchase_acquire_screen`. |
| `main_navigation_screen` | Étendu | Recharge les arborescences des espaces dont la structure a changé, sans perte de contexte. |
| `settings_screen` | Adapté | Deux orientations ; liste « À relier » avec l'espace ; restitution des créations par espace. |
| `AppStrings` | Étendu | `unconfirmedNode`, `environmentStructureError`. |

**Réutilisation.**

- Le catalogue, les liens d'identité, la transaction `_run`, la grammaire de création, le sélecteur d'orientation et le champ Position sont réutilisés.
- Aucun nouveau geste, écran ou dialogue n'est introduit.
- Aucun lieu virtuel, aucun groupe de suggestions.
- Un seul environnement.

## 7. Règles, états, exceptions

Le texte normatif complet se trouve dans le référentiel fonctionnel : ENV-02 (constitution unique, structures plates), ENV-03 (propagation, attente, fusion, suivi) et ENV-06 (confirmation, inventaire antérieur). Les règles suivantes sont à retenir :

- un échec de l'opération annule tout, propagation comprise ;
- la constitution et la propagation ne propagent rien elles-mêmes ;
- une valeur `environment.unconfirmed` illisible signifie que tout est confirmé, sans perte de données.

## 8. Interdépendances

- **DON-06.** La « fiche non consultée » est posée sur les éléments générés et levée indépendamment de la confirmation.
- **LIN-02.** Elle n'est jamais contournée.
- **BIE-08.** Les biens contenants de Biens sont valorisables ensuite.
- **ACH-03 et REL-04.** L'acquisition propage la branche de destination.
- **Sauvegarde (SAU-02).** Les nouvelles clés sont des préférences déjà sauvegardées.
- **Socle arborescent.** L'italique s'applique aux quatre espaces. Actions ne porte jamais d'élément généré.

## 9. Acquis

**Préservés.**

- Présélection par le nom.
- Réalignement unique C2.
- Restitution « créés / reconnus / signalés ».
- Indépendance des espaces sans orientation.
- Parcours de sauvegarde et d'achat.
- Données des orientations retirées.

**Enrichis.**

- Constitution sur trois espaces.
- Continuité, devenue une propagation bidirectionnelle des structures, y compris les structures de l'utilisateur.
- Acquisition par identité.

**Remplacés.** RET-35 à RET-39 (section 12).

**Retirés.** Aucune capacité. Les deux orientations sortent seulement des propositions.

## 10. Conséquences sur les parcours complémentaires

Les parcours complets (Ajouter, fiche, Paramètres) et rapides (création inline, déplacement, acquisition) passent par les mêmes méthodes du moteur. Ils confirment et propagent donc de la même manière. Les arborescences déjà chargées sont rechargées après propagation.

## 11. Vérifications et niveau de preuve

| Vérification | Résultat | Niveau |
|---|---|---|
| Tests ciblés : `environment_stock_structure_test` (réécrit : référentiels, constitution unique, confirmation, propagation, versions antérieures, liens malformés, sauvegarde et restauration), `environment_constitution_test`, `environment_catalog_test`, `environment_preferences_test`, `environment_assistance_test` (italique, acquisition par identité) | Réussis | Qualification technique |
| Suite complète `flutter test` | **465 réussis / 4 ignorés / 0 échec** | Qualification technique |
| `flutter analyze` sur les fichiers touchés | Aucun problème nouveau. Les erreurs préexistantes concernent des artefacts hors périmètre (`build/ref11`, `integration_test/dev17…`, `tool/eval_title_orthography.dart`). | Qualification technique |
| Construction | `flutter build apk --debug --build-number=14216`. `output-metadata` indique `versionCode` 14216. SHA-256 `60300235…50cc`. | Compilation |
| Installation | `tool/adb_inventory.py install` (`install -r`) sur le Motorola moto g24 power (`adb-ZT322P23HJ-…`), 14215 → 14216. `firstInstallTime` 2026-11-25 23:22:32 inchangé. Le `base.apk` installé a la même empreinte que l'APK. | Installation réalisée, données conservées |
| Démarrage | `ensure` puis `focus` (`inventory_fg=yes`). Le dump d'interface, réalisé sans injection, montre l'arborescence Biens de l'utilisateur en caractères droits (aucun « (proposé) »). Le journal ne contient aucune exception. | Comportement observé |

**Non vérifié sur l'appareil.** La constitution, la confirmation et la propagation n'ont pas été exercées sur l'inventaire de l'appareil, car ce sont des données utilisateur et aucune autorisation ne permet de les modifier. Ces comportements sont établis par les tests. La réception utilisateur est en attente.

## 12. Divergences, insuffisances, limites

- **Inventaire existant.** Les structures existantes ne sont propagées qu'à leur prochaine utilisation, sans migration de masse. Un inventaire déjà organisé ne voit donc pas immédiatement ses pièces dans les trois espaces.
- **« Chambre » et « Chambre principale ».** Stock « Chambre » et Biens « Chambre principale » sont une même identité nommée différemment. Une « Chambre secondaire » créée dans Stock par l'utilisateur est une structure de l'utilisateur, distincte de la Chambre secondaire du catalogue tant qu'aucune validation ne la reconnaît. Une validation ultérieure la reconnaît et fusionne les deux identités.
- **Correspondants confirmés.** Un correspondant confirmé ne suit plus sa source. Ses divergences de nom ou de position entre espaces sont alors voulues.
- **Branches en attente.** Elles ne sont visibles que dans Paramètres.
- **Analyse statique.** `flutter analyze` sur tout le dépôt garde ses erreurs préexistantes hors périmètre.

## 13. Identifiants normatifs

- **Actualisés :** ENV-01, ENV-02, ENV-03, ENV-04, DON-06, SAU-02, PAR-01, et l'annexe A (lignes ENV, 14216).
- **Créé :** ENV-06. ENV-05 reste retiré.
- **Ajoutés en section 21 :** RET-35 (quatre orientations), RET-36 (rien dans Biens ni À acheter, continuité Stock → Biens seule), RET-37 (homonyme d'une autre nature adopté), RET-38 (bien contenant adopté n'importe où dans Biens) et RET-39 (rattachement plus haut après suppression).

## 14. Actualisations documentaires

- Référentiel fonctionnel : section ENV réécrite sur ses identifiants, entrées liées, matrice, annexe A et section 21.
- `docs/INDEX.md` §6 : entrée « Livré (V4-REF-20) ».
- Les rapports V4-REF-19, V4-REF-19-C1 et V4-REF-19-C2 n'ont pas été réécrits.

## 15. Arbitrages ouverts

Aucun n'a été sollicité. OUV-01 (unicité des noms d'emplacements) reste ouvert ; la résolution n'en dépend pas.

## 16. Verdict

**Objectif satisfait au niveau de la qualification technique, version cumulative 14216 installée et démarrée. La qualification fonctionnelle sur l'appareil et la réception utilisateur sont en attente.**

Les modifications coexistent avec le travail non commité des chantiers antérieurs (REF-13 à REF-19). Elles sont à séparer par domaine lors d'un mandat de commit. Aucun commit ni push n'a été fait.
