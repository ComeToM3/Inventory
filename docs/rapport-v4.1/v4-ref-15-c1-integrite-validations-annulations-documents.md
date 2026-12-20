# V4-REF-15-C1 — Intégrité des validations, cohérence des annulations et préservation du patrimoine documentaire

**Mandat :** V4-REF-15-C1 (cycle Inventory 4.1, consolidation). **Date :** 18 décembre 2026.
**Décisions approuvées par le propriétaire :** A1, A2, A3 ; D09-37 (consolider l’enregistrement des documents) ; D09-36 (compléter la qualification).
**Verdict global :** objectifs A1, A2, A3, D09-37 et D09-36 satisfaits **en code et en test** ; qualification physique **bloquée** (appareil déconnecté) ; réception non réalisée. Aucun commit.

---

## 1. État initial

- **Dépôt :** branche `main`, modifications non commitées de V4-REF-14-C1 et V4-REF-15 présentes et préservées (`git status` examiné avant toute modification). Le fichier parallèle `docs/rapport-v4/v4-ref-13-audit-retrospectif-patrimoine-logiciel.md` n’a pas été touché.
- **Version :** `pubspec.yaml` `2.0.0+6196`, schéma Drift 25, sauvegarde format 2 / données 10 — inchangés. Dernière version compilée avant C1 : `14207` (non installée) ; dernière installée sur le Motorola : `14205`.
- **Appareil :** `adb devices -l` et `adb mdns services` vides au début, au cours et à la fin du mandat. Les qualifications physiques de REF-14-C1 et REF-15 n’ont donc pas pu être reprises.
- **Comportements concernés :** validation des fiches de modification des quatre espaces (écriture même sans changement) ; retrait du rappel depuis la fiche Action (suppression immédiate, avant la validation) ; enregistrement des documents et de la photo d’un Bien (déplacement des fichiers avant la base, nœud et documents en deux transactions) ; atomicité du niveau Stock (corrigée par REF-15 sans échec provoqué).

## 2. Références et décisions

- Référentiel fonctionnel : `FIC-01`, `FIC-04` (§4, §8), `BIE-06`, `INV-05`, `RET-15`, `REP-04`, `RAP-01`, `RAP-09`, `RAP-12`, `SAU-02`, `IDN-04`, `TAC-10.6`, `Q5`.
- Contrat : `docs/v4-contrats-actions-rappels.md` §4.4.
- Registre et matrice : `docs/rapport-v4/_v4-ref-09/` (D09-36, D09-37).
- **A1 :** une validation sans modification effective ferme sans écriture. **A2 :** le retrait volontaire d’un rappel depuis la fiche Action est différé jusqu’à la validation. **A3 :** fiche Bien préservée intégralement, aucune information d’achat non exposée introduite.
- `Q5` (désactivation, réactivation, report) n’est pas tranché : la fiche ne change toujours pas l’état activé d’un rappel.

## 3. A1 dans les quatre espaces

**Principe commun** (consigné en `FIC-01` §1) : la décision d’écrire repose sur la même détection que le dialogue d’abandon ; elle compare des **valeurs effectives**, pas l’interaction avec un champ.

| Fiche | Détection | Effet sans modification effective |
|---|---|---|
| Action (modification) | `_dirty` : titre affiché rogné, précisions sérialisées, brouillon de rappel (champs modifiés seulement), retrait demandé | `pop(false)`, aucun appel au moteur |
| Biens, Stock, À acheter (modification) | `_hasChanges` : nom rogné, parent, nature, niveau, quantité, objectif, icône, photo, documents ; référence Stock, prix cible et montant **interprétés** (`_valueChanged`) | `pop(false)`, aucun appel au moteur |

- Valeur modifiée puis rétablie, ou plusieurs valeurs toutes rétablies : pas de modification. Reformulation (« 4 » pour « 4,00 », espaces) : pas de modification. Saisie non interprétable : toujours une modification (la validation la signale).
- Préservés : horodatages (`updatedAt` de l’action, du nœud, du rappel), historique Stock, relations, objectif et action d’origine, ancre, report, acquittement, programmation.
- Effets de consultation : l’acquittement du rappel et la levée de l’indicateur « fiche non consultée » se produisent à l’ouverture, indépendamment de la validation ; conservés (test dédié).
- Création : inchangée ; aucune création valide n’est empêchée.
- La valeur financière d’un Bien se règle par une roulette (`_FinancialRoulette`) qui écrit toujours le format canonique : aucune reformulation n’y est saisissable, l’interprétation y est une sécurité.

## 4. A2 et préservation des rappels

- **État de la fiche :** un seul booléen `_reminderOn` (rappel présent dans la fiche) remplace `_reminderDrafted` et `_reminderRemoved`. `_removesReminder` = rappel enregistré et `_reminderOn` faux.
- **Retrait :** purement local (`setState`). Le rappel et sa programmation restent inchangés ; la ligne `N🔔` n’est pas modifiée avant la validation.
- **Validation :** `updateAction(removeReminder: true)` supprime le rappel dans la même transaction que le titre et les précisions (`_deleteActionReminder`), puis émet `cancelIds` **après** la validation (`_emitReminderSchedule`). `reminder` et `removeReminder` sont exclusifs (`ArgumentError`).
- **Annulation :** dialogue d’abandon (le retrait est une modification) puis aucun effet.
- **Échec :** transaction annulée ; rappel, `updatedAt`, programmation conservés ; la fiche reste ouverte avec le retrait toujours affiché.
- **Réactivation :** après le retrait d’un rappel enregistré, « Activer le rappel » restitue sa configuration enregistrée ; si rien d’autre ne change, la validation n’écrit rien et le rappel garde son identité et ses états temporels (A1). Modifier ensuite l’intervalle reconfigure le **même** rappel (nouvelle ancre, `RAP-09`). Un rappel jamais enregistré part des défauts 7 j / 08:00.
- **Préservés :** défauts, bornes 1..90, valeur historique > 90 lisible, ancrage, acquittement, report, récurrence, cloche, balayage, roulette de ligne, notifications (mécanismes non modifiés).

## 5. Mécanismes documentaires examinés

- `GoodsDocumentStore` / `GoodsPhotoStore` : copie temporaire (`documents/tmp`, `photos/tmp`), promotion vers le dossier permanent, suppression au mieux, résolution.
- `InventoryCreationScreen` : `_commitDocumentsForSave`, `_commitPhotoForSave`, `_persistCreate`, `_persistEdit`, `_discardPendingMedia`, `dispose`.
- Moteur : `createNode`, `updateAndOptionallyMove`, `syncNodeDocuments`, `deleteNodePermanently` (ordre déjà correct : base puis fichiers).
- Sauvegarde : `BackupMedia.collectReferenced` (export : tout fichier référencé doit exister, sinon `mediaMissing`), `activateStaging` / `restorePrevious` (permutation des arborescences entières `photos/` et `documents/`), `BackupExporter.cleanupOrphanTemps` (modèle du balayage au démarrage).

## 6. Causes et correction de D09-37

**Causes établies (lecture du code) :**
1. La promotion **déplaçait** le temporaire (`rename`) avant l’écriture en base : après un échec, la saisie perdait ses fichiers.
2. Nœud puis documents en **deux transactions** (`saveEditedNode` / `createNodeAt` puis `syncNodeDocuments`) : modification partielle possible ; en création, nœud créé sans documents puis doublon à la nouvelle tentative.
3. L’ancienne photo était supprimée **avant** la synchronisation des documents ; en cas d’échec, la nouvelle photo était supprimée alors que le nœud la référençait : **référence vers un fichier absent**, qui bloque ensuite tout export (`mediaMissing`).

**Correction (« fichiers d’abord, base atomique, suppressions ensuite ») :**
- `promoteTemp` (documents et photo) **copie** ; le temporaire reste jusqu’à la validation.
- `createNode(documents:)` et `updateAndOptionallyMove(documents:)` écrivent les documents dans la transaction du nœud via `_writeNodeDocuments`, extrait de `syncNodeDocuments` (qui l’utilise toujours).
- Après validation : suppression de l’ancienne photo et des documents retirés, libération des temporaires.
- En cas d’échec : `_deleteUncommittedCopies` supprime seulement les copies jamais référencées ; temporaires et état de la fiche conservés.
- Au démarrage (`inventory_app.dart`) : `discardOrphanTemps` balaie `photos/tmp` et `documents/tmp` (aucune fiche ne peut alors détenir de temporaire).

## 7. Garanties d’intégrité et de récupération

| Garantie | Mécanisme | Preuve |
|---|---|---|
| Documents et photo existants conservés en cas d’échec | suppressions après validation seulement | T |
| Aucune référence vers un fichier absent | photo et documents référencés seulement après copie ; copie retirée seulement si non validée | T (`collectReferenced` après échec et après succès) |
| Aucune perte silencieuse | temporaires conservés jusqu’au succès | T |
| Aucun doublon à la nouvelle tentative | transaction unique ; copies de l’échec retirées | T (création et modification) |
| Pas de réussite partielle présentée comme complète | la fiche reste ouverte avec l’erreur ; aucune écriture partielle | T |
| Saisie conservée | état en attente non vidé avant succès | T |
| Annulation sans altération | `_discardPendingMedia` ne touche que les temporaires | T |
| Récupération après interruption | base toujours cohérente (une transaction) ; balayage des temporaires au démarrage | T (balayage) ; I (transaction) |

**Limite :** une interruption entre la copie et la validation, ou entre la validation et la suppression d’un fichier remplacé, peut laisser un fichier permanent **non référencé** : aucune perte, encombrement seulement. Le balayer exigerait de confronter le dossier à la base au démarrage, en concurrence possible avec une restauration ; non fait (voir §18).

## 8. Fiche Bien préservée (A3)

Aucune modification de `build`, des champs, des commandes, des libellés ni de la présentation de la fiche Bien ; les changements C1 de `inventory_creation_screen.dart` portent sur la détection des modifications et sur les flux d’enregistrement. Rien n’est introduit sur les informations d’achat (colonnes conservées, non exposées, `INV-05`). Aucune extraction, reconnaissance ni interprétation documentaire.

## 9. D09-36

Échec provoqué par un déclencheur SQLite sur `stock_movements` (`movement_type = 'correct'`) :
- moteur, création : aucun produit ; après retrait du déclencheur, un seul produit au bon niveau ;
- moteur, modification : nom, niveau, `updatedAt` et historique inchangés ;
- fiche, création : fiche ouverte, message d’erreur, nom et niveau conservés, aucun produit ; nouvelle tentative : un seul produit ;
- fiche, modification : saisie conservée, historique intact ; nouvelle tentative : un seul mouvement de correction.
La limite consignée par REF-15 (« aucun test ne provoque un échec au moment de l’écriture du niveau ») est levée.

## 10. Préservation des acquis

- REF-15 : activation dans la fiche, brouillon, validation transactionnelle, équivalence avec le balayage, valeur > 90 — tests REF-15 inchangés et réussis.
- REF-14-C1 : aucun fichier arborescent modifié par C1.
- Parcours rapides (balayage, roulette de ligne, renommage rapide, valorisation) : non modifiés.
- Création « créer et continuer » : inchangée (les temporaires restants sont toujours retirés).
- Restauration et export : formats inchangés ; la correction supprime une cause de blocage de l’export.

## 11. Tests et pouvoir de détection

**Nouveaux tests :**
- `test/app/actions/action_fiche_reminder_test.dart` (+10) : retrait validé avec annulation Android après validation ; échec pendant le retrait ; exclusivité ; A1 sans modification ; A1 valeurs rétablies ; retrait puis annulation ; retrait validé avec d’autres modifications ; retrait puis réactivation sans écriture ; réactivation puis nouvel intervalle ; échec de validation après retrait.
- `test/app/fiche_validation_integrity_test.dart` (14) : A1 Biens, Stock, À acheter, modification effective, consultation ; D09-36 moteur et fiche (création, modification) ; D09-37 modification en échec puis nouvelle tentative, création en échec puis nouvelle tentative, annulation, promotion par copie, balayage des temporaires. Sélecteur de fichiers et répertoire applicatif simulés (`FilePickerPlatform`, `PathProviderPlatform`).
- Surcharges de test adaptées à la nouvelle signature (`node_details_test.dart`, `inventory_creation_test.dart`).

**Mutations (code muté, fichier de test exécuté, code restauré) :**

| Mutation | Résultat |
|---|---|
| M1 Action : écriture sans modification | détectée |
| M2 Fiche matérielle : écriture sans modification | détectée |
| M3 Comparaison textuelle brute | détectée |
| M4 Retrait jamais transmis | détectée |
| M5 Réactivation aux défauts | détectée |
| M6 Suppression sans annulation Android | détectée |
| M7 Promotion par déplacement | détectée |
| M8 Documents hors transaction du nœud (modification) | détectée |
| M9 Ancienne photo supprimée avant validation | détectée |
| M10 Copies non retirées après échec | détectée |
| M11 Balayage absent | détectée |
| M12 Temporaires non libérés après validation | **survivante** : masquée par `dispose` (la fiche se ferme après succès et libère ses temporaires) ; la libération explicite est redondante |
| M13 Niveau Stock écrit après la création | détectée |
| M14 Bien et documents en deux transactions (création) | détectée |

## 12. Suite complète

`flutter test test` : **340 réussis, 4 ignorés, 0 échec** (316 avant C1). `flutter analyze lib` : 8 signalements antérieurs, aucun nouveau. Le nouveau test ajoute deux remarques `depend_on_referenced_packages` (`cross_file`, `path_provider_platform_interface`), sur le précédent des tests de sauvegarde ; aucune dépendance ajoutée.

## 13. Compilation et installation

`flutter build apk --debug --build-number=14208` : `versionCode='14208'`, `versionName='2.0.0'`, sha256 `a93f21f1b18e08892a65c98040a2f5ea903df44bbce1575099884dd6d5576c97`. **Non installée** : aucun appareil (`adb devices -l` vide à trois reprises).

## 14. Suivi des qualifications physiques antérieures

| Version | Objet | État |
|---|---|---|
| 14206 (REF-14-C1) | racine non condensée, surfaces tactiles des chemins | non observée |
| 14207 (REF-15) | activation du rappel dans la fiche, fiche Stock | non observée |
| 14208 (C1) | A1, A2, documents | non observée |

Séquence à reprendre dès le retour du Motorola : `install -r` de 14208 (cumulatif, couvre 14206 et 14207), puis les séquences REF-14-C1 §13, REF-15 §19 et, pour C1, sur des données `ZZ-…` : fiche Action avec rappel validée sans modification (rappel et horodatage inchangés) ; retrait puis annulation (rappel conservé, notification conservée) ; retrait puis validation ; fiche Bien avec document ajouté puis validée ; données temporaires retirées ensuite.

## 15. Observations du mandat

Aucune observation sur appareil. Comportements établis par examen du code et par tests (niveaux de preuve distincts, `inventory-project.mdc` §7).

## 16. Données temporaires

Aucune donnée créée sur l’appareil. Données de test en mémoire et répertoires temporaires des tests, supprimés en fin de test. Rappel personnel et données utilisateur non touchés.

## 17. Normatif

- Référentiel : `FIC-01` (§1 A1, §2 validation d’un seul tenant, §3 A3, implémentation), `FIC-04` (§4, §8 remplacé, états, implémentation, qualification), `BIE-06` (garanties d’intégrité, limite), section 21 `RET-22`, annexe A (trois lignes).
- Contrat `v4-contrats-actions-rappels.md` §4.4 : activation réalisée, retrait différé, A1.
- Registre : suivi C1 (D09-36 qualifiée, D09-37 corrigée, constat de la référence pendante). Matrice : suivi C1. `INDEX.md` : §6.2 et entrée « Livré (V4-REF-15-C1) ».
- Aucune autre règle temporelle modifiée ; aucune référence concurrente créée.

## 18. Limites et arbitrages

- **Fichiers permanents non référencés après interruption** (D09-37) : aucune perte ; un balayage par confrontation avec la base est possible mais touche au démarrage et à la restauration — à soumettre au propriétaire si l’encombrement devient un sujet.
- **M12 survivante** : redondance assumée, sans risque.
- **Qualification physique** et **réception** : ouvertes (appareil indisponible).
- `Q5` non tranché ; aucune autre question ouverte par C1.

## Verdicts

| Objet | Implémenté | Testé | Observé | Réceptionné | Verdict |
|---|---|---|---|---|---|
| A1 (quatre espaces) | oui | oui, mutations | non | non | Satisfait en code et en test |
| A2 | oui | oui, mutations | non | non | Satisfait en code et en test |
| A3 | préservée | inspection | non | non | Satisfait |
| D09-37 | oui | oui, mutations | non | non | Corrigée ; limite consignée |
| D09-36 | oui (REF-15) | oui, échec provoqué | non | non | Qualifiée en test |
| Validations et annulations | oui | oui | non | non | Cohérentes en test |
| Mécanismes temporels | inchangés hors A2 | oui (REF-15 + C1) | non | non | Préservés en test |
| Sauvegarde et restauration | formats inchangés | export après échec et succès | non | non | Compatible |
| Acquis | préservés | suite 340 / 4 / 0 | non | non | Aucune régression détectée en test |
| Périmètre V4.1 | consolidation seule | — | — | — | Respecté (aucun champ, aucune fonctionnalité, aucun schéma) |
| Couverture automatisée | 24 tests nouveaux | 13/14 mutations détectées | — | — | Suffisante pour les garanties visées |
| Qualification physique | — | — | non | — | **Bloquée** (appareil déconnecté) |
| Données utilisateur | non touchées | — | — | — | Préservées |

Arrêt après livraison ; aucune intervention suivante engagée. Aucun commit ni push.
