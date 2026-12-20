# V5-DEV-05 — Organisation structurelle d'Analyse et gestion du patrimoine immatériel

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-DEV-05 — étape **E5** de V5-REF-07 |
| **Date** | 20 décembre 2026 |
| **Base** | Copie de travail : `main` @ `57209d2` **plus** V5-DEV-01 à V5-DEV-04 non commités |
| **Version technique** | `pubspec` `2.0.0+6196` inchangé ; schéma **26** et données de sauvegarde **11** inchangés ; aucun `versionCode` nouveau, aucune compilation Android, aucune installation |
| **Verdict** | **E5 réalisée sous réserves techniques identifiées** (§14) |

---

## 1. Besoin et périmètre

E4 avait rendu les acquisitions et les documents saisissables. Analyse restait un espace de consultation : aucune organisation propre, aucun rattachement depuis l'arbre, aucune terminaison ni suppression des éléments immatériels, et Biens ne signalait pas l'existence d'une acquisition.

E5 donne à Analyse son organisation :

- regroupements et éléments immatériels ;
- destination initiale « Services », créée au premier besoin ;
- rattachement à un bien physique, y compris un bien sans acquisition propre ;
- renommage et déplacement des biens admissibles, sur l'identité commune ;
- indicateur d'acquisition dans la sous-ligne de Biens ;
- terminaison, distincte de la suppression pour erreur ;
- conservation des documents.

**Hors périmètre, non engagé :** réception documentaire externe (E6), lecteur interne (E7), qualification cumulative (E8), moteur d'interprétation, Windows, quarantaine des fichiers orphelins (S-55), installation, commit et push.

**Références :** V5-REF-06-C1 ; V5-REF-07 §2.4 et étape E5 ; V5-DEV-01 à V5-DEV-04 ; référentiel permanent (ARB-19, TAC-05, BIE-06) ; réserves S-50, S-56, S-57.

## 2. État antérieur

- Le moteur savait déjà créer un regroupement ou un élément, rattacher, terminer et supprimer (E2), sans parcours dans l'arbre.
- `loadAnalysisView` créait la racine d'Analyse à la première lecture (S-57).
- Un élément créé sans position rejoignait déjà « Services », mais l'arbre n'offrait ni création, ni déplacement, ni terminaison.
- La sous-ligne de Biens montrait l'objectif, la photo et les documents, pas l'acquisition (S-56).
- La suppression d'un bien listait ses conséquences (S-50, biens). Les éléments d'Analyse n'avaient pas de commande de suppression.

## 3. Réalisations

### 3.1 Organisation propre

Analyse crée, renomme, déplace et supprime ses regroupements et ses éléments. Ces nœuds restent dans l'espace `analysis`. Ils n'apparaissent ni dans Biens, ni dans Stock, ni dans À acheter. Aucune catégorie, typologie de service ou structure n'est imposée.

« Ajouter » demande un regroupement ou un élément, puis ouvre la création rapide sous la racine. Le `+` d'un regroupement fait de même sous ce regroupement. Le `+` d'un bien membre ou hôte crée un élément rattaché à ce bien. Un élément ne peut pas contenir : il n'a pas de `+`.

### 3.2 Destination initiale

| Création | Destination |
|---|---|
| Bien physique sans position | « À classer » de Biens, règle inchangée |
| Élément sans position ni hôte | regroupement « Services » |
| Élément créé sous la racine ou sous un regroupement | cette position |
| Élément créé sur un bien | rattaché à ce bien |

« Services » est un regroupement ordinaire, créé à la racine d'Analyse au premier besoin seulement. Un patrimoine vide ne le crée pas. L'utilisateur peut le renommer, le déplacer et le réorganiser. Un élément créé là peut être relocalisé sans perdre acquisitions, documents, identité ni rattachement.

Analyse n'a pas de « À classer ». « À traiter » reste documentaire.

**S-57.** La lecture d'Analyse n'écrit plus. L'espace assure sa racine une fois, à son premier affichage, comme les autres espaces assurent la leur au chargement. La consultation d'un bien par le balayage ne crée pas cette racine.

### 3.3 Rattachement

Un élément peut être rattaché à la création, rattaché ensuite, changer d'hôte, ou revenir dans un regroupement. Un bien peut héberger sans acquisition propre : il apparaît alors comme hôte, sans coût propre.

Le rattachement ne change pas la nature du bien, ne le duplique pas dans Biens et ne propage aucun environnement. Si l'hôte est déplacé, l'élément suit sa position projetée. Le retrait ou la suppression de l'hôte replace l'élément dans « Services », sans le supprimer.

### 3.4 Interactions

L'arbre réutilise le socle commun : création rapide, triple appui pour un frère, renommage, déplacement par glisser ou par sélecteur, balayage, consultation, déploiement, repli et compactage. Il n'y a pas de second moteur.

| Ligne | Commandes |
|---|---|
| Bien membre | Renommer, Déplacer ; `+` pour un élément rattaché |
| Regroupement | Renommer, Déplacer, Supprimer ; `+` |
| Élément | Renommer, Terminer, Déplacer, Supprimer |
| Ancêtre, hôte sans acquisition propre, racine | aucune commande d'écriture |

Le `+` est hors de la sémantique de ligne et hors du détecteur d'appui, comme en Biens.

### 3.5 Continuité des biens

Renommer ou déplacer un bien admissible depuis Analyse agit sur le nœud de Biens. Un renommage fait dans Analyse est relu par Biens. Un déplacement n'est accepté que vers un emplacement ou un contenant de Biens. Toute autre destination est refusée sans écriture.

Les ancêtres restent une projection. La racine reste « Inventaire ». L'ordre des biens reste celui de Biens ; Analyse ne le réordonne pas. Seuls les nœuds propres à Analyse se réordonnent entre eux.

### 3.6 Indicateur dans Biens

La sous-ligne d'un bien peut montrer deux icônes distinctes :

- trombone : documents associés, règle existante ;
- `insights_outlined` : informations d'acquisition enregistrées pour ce bien.

Une acquisition manuelle suffit, sans document. Les deux icônes coexistent si les deux conditions sont vraies. Un ancêtre, ou un bien qui ne fait qu'héberger, n'affiche pas l'indicateur d'acquisition. Aucun montant n'est montré. L'indicateur est relu après une écriture d'Analyse.

### 3.7 Acquisitions et documents des éléments

La consultation d'un élément réutilise l'écran de sujet d'E4 : acquisitions, dont plusieurs successives, et documents. Aucun mécanisme d'abonnement, de facturation récurrente ou de planification n'est ajouté.

### 3.8 Terminaison

« Terminer » retire l'élément de l'arbre actif, conserve son identité, ses acquisitions et ses documents, et enregistre le motif `ended`. L'historique reste consultable. Un élément qui a des enfants est refusé. Aucun descendant n'est terminé, supprimé ni déplacé implicitement.

### 3.9 Suppression pour erreur

La suppression d'un regroupement ou d'un élément affiche les conséquences avant confirmation : acquisitions retirées, documents conservés. Un document qui perd sa dernière association rejoint « À traiter ». Un regroupement non vide est refusé. L'annulation n'écrit rien. La suppression d'un élément n'est pas une suppression de ses documents.

## 4. Parcours disponibles

1. Ouvrir Analyse, créer un regroupement ou un élément sous la racine.
2. Créer un élément sous « Logiciels », ou sur un bien par le `+`.
3. Créer un premier élément sans position : « Services » apparaît.
4. Déplacer un élément vers un regroupement, ou le rattacher à un bien visible.
5. Renommer ou déplacer un bien membre ; le refus d'une destination incompatible est explicite.
6. Voir, dans Biens, l'indicateur d'acquisition de la Lampe, distinct du trombone.
7. Consulter un élément, ajouter une acquisition, associer un document.
8. Terminer un élément, puis le retrouver par ses acquisitions dans l'historique.
9. Supprimer un élément après lecture des conséquences ; annuler ne change rien.

## 5. Mécanismes réutilisés

- Arbre : `TreeSwipeRow`, `TreeQuickEntryRow`, `TreeTrailingButton`, `TreeInteractionCoordinator`, `TreeGesturePolicy`.
- Dialogues : `InventoryDialog`, `confirmInventoryAction`, `confirmInventoryDeletion`.
- Destination : `InventoryHierarchyStepSelector`.
- Consultation, acquisition et documents : écrans d'E4.
- Actualisation : `watchAnalysisSources`.
- Sous-ligne : `InventoryInlineSheet`.
- Moteur : `createAnalysisGroup`, `createAnalysisItem`, `hostAnalysisItem`, `moveAnalysisNode`, `endAnalysisItem`, `deleteNodePermanently`, `readDeletionImpact`, `renameNode`.

Ajouts limités : `moveFromAnalysis`, `reorderAnalysisDisplay`, `nodeHasAcquisitionInfo`, et le sélecteur `analysis_move.dart`.

## 6. Preuves

Niveau indiqué pour chaque preuve. Aucune n'est une observation sur l'appareil.

| Sujet | Preuve | Niveau |
|---|---|---|
| Lecture sans racine | `analysis_e5_engine_test` : une lecture n'ajoute aucun nœud | test exécuté |
| « Services » au premier besoin | même fichier : absent avant, créé une fois, réutilisé | test exécuté |
| Rattachement, changement d'hôte, détachement, hôte déplacé | même fichier | test exécuté |
| Déplacement d'un bien depuis Analyse ; destination regroupement refusée sans écriture | même fichier | test exécuté |
| Indicateur vrai pour une acquisition propre, faux pour un hôte et un ancêtre | même fichier | test exécuté |
| Terminaison : acquisitions et documents conservés | même fichier | test exécuté |
| Deux acquisitions successives sur un même élément | même fichier | test exécuté |
| Suppression : document conservé, dernière association vers « À traiter » | même fichier | test exécuté |
| Regroupement vide supprimé ; regroupement non vide refusé | même fichier | test exécuté |
| Retrait de l'hôte : élément replacé dans « Services » | même fichier | test exécuté |
| Profils isolés | même fichier | test exécuté |
| Indicateur visible sur la Lampe, documents et acquisition ; absent pour la Table hôte | `analysis_e5_screens_test` | test exécuté ; rendu observé en test |
| Création sous un regroupement ; annulation sans écriture | même fichier | test exécuté |
| Terminaison annulée puis confirmée ; historique | même fichier | test exécuté |
| Suppression annulée ; bien conservé | même fichier | test exécuté |
| Renommage d'un bien dans Analyse relu dans Biens | même fichier | test exécuté |
| Renommage dans Biens relu dans Analyse | `analysis_space_test`, acquis d'E3, toujours valide | test exécuté |
| Sauvegarde et restauration de regroupement, élément et hôte | `backup_data11_test`, acquis d'E1 | test exécuté, suite complète |
| Cinq espaces, Biens, Stock, À acheter, Actions | suite complète | test exécuté |

Captures, polices réelles, environnement de test, dossier `_v5-dev-05/` :

| Fichier | Observation |
|---|---|
| `e5-indicateur-biens.png` | Sous-ligne de la Lampe : trombone et indicateur d'acquisition, sans montant |
| `e5-arbre-analyse.png` | Arbre avec `+` sur les regroupements et les biens membres ou hôtes ; pas de `+` sur les ancêtres ni sur la racine ; « Services » absent |
| `e5-balayage-element.png` | Balayage de « Suite » : Renommer, Terminer, Déplacer, Supprimer |

Les éléments rattachés restent repliés sous leur hôte au premier affichage, comme en E3 (`Ordinateur (1)`, `Table (1)`). Ils s'ouvrent avec l'hôte.

## 7. Vérifications

- Tests ciblés E5 : moteur **9**, écrans **5**, tous réussis. La preuve visuelle est ignorée dans la suite courante.
- Non-régression Analyse : `analysis_space_test`, `analysis_e4_screens_test`, `analysis_tree_controller_test`, réussis.
- Suite complète `flutter test --concurrency=1` : **629 réussis, 0 échec, 7 ignorés**.
- `flutter analyze` des fichiers touchés : aucun constat. L'analyse du projet entier conserve les constats antérieurs, plus des erreurs hors `lib` dans `build/ref11` et `integration_test`, non introduites par E5.
- Aucune compilation Android, aucune installation.

## 8. Acquis préservés

Identité unique des biens, projection sélective, agrégats, parcours d'acquisition et de documents d'E4, conservation des originaux, cinq espaces, schéma 26, données 11, nom « Inventaire », compactage commun. Stock et À acheter ne reçoivent pas la structure d'Analyse.

## 9. Écarts et choix

- Le déplacement d'un bien depuis Analyse suit les règles de Biens. L'ordre des frères de Biens ne se change que dans Biens (V5-REF-07 §2.4).
- « Services », lorsqu'il est créé et que la confirmation d'environnement est suivie, naît non confirmé, comme un lieu proposé. Une action de l'utilisateur le confirme.
- La création sous la racine passe par « Ajouter ». La racine n'a pas de `+`, comme les racines protégées des autres espaces n'exposent pas les mêmes commandes que leurs enfants. Le `+` des regroupements et des biens reste le parcours contextuel.

## 10. Réserves

| N° | État |
|---|---|
| S-50 | **Levée.** Les suppressions de biens, d'acquisitions, de documents, de regroupements et d'éléments d'Analyse affichent leurs conséquences. |
| S-56 | **Levée.** La sous-ligne de Biens signale l'acquisition, sans attendre la consultation. |
| S-57 | **Levée.** Une lecture n'écrit pas. La racine est assurée au premier affichage de l'espace. |
| S-53 | Maintenue jusqu'à la qualification physique. |
| S-54 | Maintenue et élargie aux parcours d'E5. |
| S-55 | Maintenue. Quarantaine non engagée. |
| S-58 | **Nouvelle.** Organisation d'Analyse, indicateur, terminaison et suppression observés seulement en environnement de test. |
| S-14, S-40 | Maintenues. Préalables à toute installation. |

## 11. Limitations

- Aucune observation sur le Motorola.
- Le sélecteur de déplacement et le refus d'un dépôt incompatible sont implémentés et filtrés ; le refus sans écriture est prouvé au moteur. Le geste de dépôt incompatible n'a pas été rejoué à l'écran.
- E6, E7 et E8 ne sont pas engagées.

## 12. Conditions d'une première qualification cumulative sur Android

1. Rejeu de la migration 26 et de la reprise sur une copie des bases réelles (S-14, S-40).
2. Installation cumulative `install -r`, sans désinstallation.
3. Observation des parcours d'E5 sur l'appareil (S-54, S-58), y compris S-53.
4. Mandat explicite. Ce mandat n'autorise pas l'installation.

## 13. Actualisations documentaires

- Référentiel permanent : ARB-19, TAC-05, mention d'icône de sous-ligne, Annexe A.
- `docs/INDEX.md` §6.8, `docs/rapport-v5/README.md`, `docs/Inventory-V5-Blueprint.md` §11, `docs/testing.md`.
- `docs/rapport-v5/v5-suivi-consolidation.md` : S-50, S-54, S-56, S-57, S-58.

## 14. Verdict

**E5 réalisée sous réserves techniques identifiées.**

Analyse organise le patrimoine matériel projeté et le patrimoine immatériel, avec les mécanismes communs. Les réserves restantes sont la qualification sur appareil et les préalables d'installation. E6 n'est pas engagée. Aucune installation, aucun commit, aucun push.

## 15. Fichiers

**Créés :** `lib/app/analysis/analysis_move.dart`, `test/core/domain/analysis/analysis_e5_engine_test.dart`, `test/app/analysis/analysis_e5_screens_test.dart`, `docs/rapport-v5/_v5-dev-05/`, ce rapport.

**Modifiés pour E5 :** `inventory_engine_analysis.dart`, `analysis_tree_controller.dart`, `analysis_tree_screen.dart`, `inventory_inline_sheet.dart`, `inventory_tree_controller.dart`, `inventory_tree_screen.dart`, `main_navigation_screen.dart`, `app_strings.dart`, `analysis_space_test.dart`, `analysis_e4_screens_test.dart`, et les documents du §13.
