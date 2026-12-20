# V4-REF-21 — Stabilisation de l'environnement initial et préparation à la réception

- **Mandat :** « Inventory V4.1 — Stabilisation de l'environnement initial et préparation à la réception » (propriétaire, 18/12/2026)
- **Cycle :** Inventory 4.1
- **Date :** 18 décembre 2026
- **Appareil :** Motorola moto g24 power, `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp`
- **Versions :** 14216 → **14217** installée cumulativement (`versionName` 2.0.0, `pubspec` inchangé `2.0.0+6196`, schéma 25, sauvegarde format 2 / données 10)
- **Aucun commit ni push.**
- **Données de l'appareil :** effacées seulement après autorisation explicite du propriétaire et une sauvegarde vérifiée (§7, §8).

## 1. Besoin et finalité

Le mandat a quatre volets :

- stabiliser les acquis de V4-REF-20 et rendre l'orientation initiale cohérente (obligatoire sur un inventaire vierge) ;
- rendre identifiables les travaux du cycle 4.1 et distinguer ce cycle de la version technique ;
- adapter la cadence de qualification ;
- préparer une réception sur un inventaire vierge sans risque de perte de l'inventaire actuel du Motorola.

## 2. État antérieur

- **Invite d'orientation** (V4-REF-17 à V4-REF-20). Elle était **facultative** : « Commencer sans orientation », et toute fermeture valait « sans orientation ». Un inventaire vierge pouvait donc démarrer sans aucune structure de base.
- **Constitution unique.** Elle était testée pour la revalidation, le renommage, le déplacement, la suppression et le changement d'orientation. Le **changement de nature** n'était pas couvert.
- **Documentation.** Les travaux 4.1 (V4-REF-08 et suivants) portent le même préfixe `v4-ref-` que ceux de V4, dans le même dossier, sans registre. Deux fichiers portent le numéro 13. V4-REF-18-C1 était absent de l'index. Le nom du cycle (« 4.1 ») et la version technique (2.0.0, `versionCode` 14xxx) n'étaient mis en relation nulle part.
- **Qualification.** Aucune règle de cadence. Les suites complètes étaient de fait relancées à chaque étape.

## 3. Références

- **Référentiel fonctionnel :** ENV-01, ENV-02, ENV-03, ENV-06, REP-03, SAU-02, l'entrée de valorisation (« aucune ≠ 0 $ ») et la section 21.
- **Règles :** `inventory-project.mdc` §5 (données de l'appareil), §6 (Android), §7 (preuve), §8 (rapports) et §11 (cycle).
- **Procédures :** `testing.md` et `dev-adb.md`.
- **Rapports :** V4-REF-08 §10 (ouverture de 4.1 sans renumérotation) et V4-REF-20.

## 4. Décisions et justifications

| Sujet | Décision | Justification |
|---|---|---|
| Orientation à la première utilisation | **Obligatoire.** L'invite ne se ferme que par « Valider », inactif tant qu'aucune orientation n'est cochée. Le bouton « Commencer sans orientation » est retiré. Toucher hors de la fenêtre et Retour sont neutralisés (`barrierDismissible: false`, `PopScope`). Rien n'est enregistré avant la validation : si l'application est quittée, l'invite revient. | Mandat. Remplace la disposition facultative (**RET-40**). |
| « Sans orientation » | Conservé comme **état**, pour un inventaire existant non orienté, une réponse d'une version antérieure ou des orientations retirées dans Paramètres. | Ne pas transformer des données existantes. Paramètres reste libre. |
| Trois notions | Le **référentiel initial** est la définition dans le catalogue de code. Les **structures constituées** sont des nœuds liés, non confirmés, en italique. Les **structures de l'utilisateur** sont confirmées ou créées par lui, affichées normalement et jamais modifiées par la constitution. | Mandat (« distinguer clairement »). Formulées dans ENV-02 et dans le texte d'aide. |
| Constitution unique | Acquis de V4-REF-20 conservé sans modification du moteur. Ajout d'un test pour le changement de nature. | La garantie existait ; seul ce cas n'était pas couvert. |
| Identification 4.1 | Dossier, préfixe et série inchangés (`v4-ref-nn`). L'appartenance est établie par le numéro (V4-REF-08 et suivants), l'en-tête « Cycle : Inventory 4.1 » et le registre `INDEX.md` §6.6. Aucun fichier renommé. | Préserver les rapports et leurs références. Renuméroter casserait la continuité (rapport V4-REF-08 §10). |
| Fichier `v4-ref-13-audit-…` | Déclaré **hors série** dans le registre. V4-REF-13 désigne la consolidation des sessions. Fichier non renommé. Règle ajoutée : un audit sans mandat se rattache au mandat dont il relève (`-aud-nn`). | Collision constatée. Son en-tête dit lui-même qu'il s'agit d'un classement et non d'un mandat. |
| Cycle et version | Tableau dans `INDEX.md` §6.6 et paragraphe dans `inventory-project.mdc` §11. Le cycle nomme un périmètre de travaux. La version se compose du `versionName`/`pubspec`, du `versionCode`, du schéma et du format de sauvegarde. | Mandat. Aucune modification de version applicative. |
| Cadence | Pendant le développement : tests ciblés et analyse des fichiers modifiés. À la clôture d'un ensemble cohérent ou sur demande : suite complète, analyse cumulative, compilation, installation et rapport, une seule fois. | Mandat. Aucun test retiré. La suite complète reste exigée pour toute livraison installée. |
| Sauvegarde | Deux formes complémentaires : une **copie brute exacte** (`run-as tar`) et un `.invbackup` **au format officiel**, produit par le code de l'application. | Une forme exacte, et une forme restaurable depuis l'application sans PC. |
| Réinitialisation | Procédure préparée (`pm clear`), **non exécutée**. | Exige l'autorisation explicite du propriétaire (mandat §4). |

## 5. Comportements attendus

**Inventaire vierge.** L'invite « Pour quels usages ? » s'ouvre et affiche « Choisissez au moins un usage pour commencer. ». « Valider » devient actif dès qu'une orientation est cochée. La validation constitue les structures de Biens, Stock et À acheter (V4-REF-20).

**Inventaire existant.** Rien ne change : pas d'invite. Paramètres permet toujours de valider, de retirer ou de laisser vide l'orientation sans rien supprimer.

## 6. Réalisations

### Code

| Fichier | Changement |
|---|---|
| `lib/app/environment/usage_context_selector.dart` | L'invite est non fermable sans choix. `showFirstUseOrientation` n'enregistre qu'une réponse non vide. |
| `lib/app/app_strings.dart` | `orientationSkip` retiré. `orientationRequired` ajouté. `orientationHelp` sans « Facultatif » et explicite sur les éléments proposés et ceux de l'utilisateur. |
| `lib/app/environment/environment_preferences.dart` | Commentaire : origines possibles de l'état « sans orientation ». |
| `main_navigation_screen.dart` | Inchangé. Il ne constitue que sur un choix non vide. |

### Tests

| Fichier | Changement |
|---|---|
| `test/app/environment_assistance_test.dart` | « sans orientation : rien créé » remplacé par « au moins une orientation obligatoire » : bouton inactif, toucher extérieur et Retour sans effet, décochage, puis validation et constitution. |
| `test/core/domain/environment_stock_structure_test.dart` | Ajout de « nature changée : ni recréé ni reconverti à la revalidation ». |

### Documentation

| Document | Changement |
|---|---|
| Référentiel fonctionnel | ENV-01, ENV-02, REP-03, annexe A (orientation) et RET-40. |
| `docs/INDEX.md` | En-tête, §4.5, entrée V4-REF-18-C1, entrée V4-REF-21 et nouveau §6.6 (transition, cycle et version, registre, document hors série). |
| `docs/INDEX-ARCHIVES.md` | Ligne `rapport-v4` seulement. La ligne `rapport-v5` appartient à un chantier parallèle et n'a pas été touchée. |
| `docs/testing.md` | §9 « Cadence de qualification » et commandes ciblées au §6. |
| `docs/dev-adb.md` | Moment de l'installation ; section « Sauvegarde et réinitialisation des données d'Inventory ». |
| `.cursor/rules/inventory-project.mdc` | §7 cadence, §8 nommage dans le cycle 4.1, §11 cycle et version. |

**Aide temporaire.** Un harnais de qualification de la sauvegarde (`test/_tmp_ref21_backup_harness_test.dart`) a été créé puis **retiré** dès la vérification faite.

## 7. Sauvegarde de l'inventaire du Motorola

**Emplacement :** `C:\Users\ComeToM3\Inventory-sauvegardes\2026-12-18-motorola-v14216\`, hors du dépôt, avec une notice `LISEZ-MOI.txt`.

**Contenu sauvegardé :**

- base Drift en schéma 25, journal `delete` : 22 nœuds, 2 actions, 1 rappel, 4 préférences (dont l'orientation « Maison ou appartement » et l'harmonie « nocturne ») ;
- aucun média, aucun mouvement de stock, aucun achat ;
- les `shared_prefs` : caches d'apparence et planification du rappel.

| Fichier | Nature | Vérification | Niveau |
|---|---|---|---|
| `donnees-privees.tar` (SHA-256 `9fe9b94e…61ed`) | Copie brute de `files/` et `shared_prefs/`, en lecture seule (`run-as … tar`) | Base extraite identique à la base de l'appareil (`4ef271f2…e09f`) ; `integrity_check` = ok ; **réinjection** de l'archive dans un dossier jetable du cache d'Inventory sur l'appareil : base identique à l'octet près, dossier retiré, base active inchangée | Comportement observé : chemin de restauration exacte éprouvé sans écraser les données |
| `inventory-20261218-motorola-v14216.invbackup` (SHA-256 `764de084…be6c`, déterministe) | Format officiel, produit par `BackupExporter.buildFileBytes` à partir d'une copie de travail | `decodeAndVerify`, puis `BackupRestorer.prepareFromPath` et `apply` dans une **base vierge**, avec comparaison table par table : les 8 tables métier sont identiques, sauf la normalisation connue (§12). Copie identique déposée dans `Download/` de l'appareil, empreinte vérifiée. | Qualification technique du chemin officiel de restauration |

Les sept sauvegardes `.invbackup` déjà présentes dans `Download/` n'ont pas été touchées.

## 8. Réinitialisation : préparation, autorisation, exécution

**Commande prévue, après autorisation :** `adb -s <id> shell pm clear io.github.cometom3.inventory`. La procédure complète est dans `dev-adb.md`.

**Périmètre effacé.** Tout le dossier privé `/data/data/io.github.cometom3.inventory` :

- `files/inventory.sqlite`, `files/photos/` et `files/documents/` (vides) ;
- `shared_prefs/`, `cache/`, `code_cache/` et `app_flutter/`.

La commande annule aussi les alarmes d'Inventory (présentes dans `dumpsys alarm`) et ses notifications.

**Autorisations susceptibles d'être réinitialisées** (relevé avant opération) :

- `POST_NOTIFICATIONS` (accordée par l'utilisateur) ;
- `SCHEDULE_EXACT_ALARM` (autorisé).

Inventory les redemandera.

**Ce qui n'est pas touché :**

- l'APK 14217, son `versionCode` et `firstInstallTime` (2026-11-25) ;
- `Download/`, avec les huit `.invbackup` ;
- les autres applications ;
- le PC, le dépôt et les travaux non commités.

Il n'existe pas de stockage externe propre à Inventory.

**Après la réinitialisation :**

1. Contrôler `version`, puis `ensure` et `focus`.
2. Inventory démarre sur un inventaire vierge et affiche l'invite d'orientation obligatoire.

**Retour à l'inventaire actuel :**

- par Paramètres › Restaurer (`.invbackup` dans `Download/`) ;
- ou exactement, par la copie brute.

**Exécution.** La réinitialisation a été **autorisée explicitement** par le propriétaire le 18/12/2026, à la clôture du mandat, puis exécutée.

1. **Copie exacte complémentaire de l'état courant** (`donnees-privees-avant-reinitialisation-v14217.tar`, SHA-256 `6e79fb9f…47f0`), prise juste avant l'effacement. Base `b9578a68…c946` :
   - identique à la base de l'appareil ;
   - `integrity_check` = ok, 22 nœuds, 2 actions, 1 rappel ;
   - contenu identique à la sauvegarde initiale, sauf les `updated_at` des racines permanentes.
2. `pm clear io.github.cometom3.inventory` → `Success`.
3. **Contrôles après effacement :**
   - `versionCode` 14217 et `firstInstallTime` 2026-11-25 inchangés ;
   - `files/` et `shared_prefs/` absents ;
   - les huit `.invbackup` de `Download/` présents ;
   - `POST_NOTIFICATIONS` et `SCHEDULE_EXACT_ALARM` **conservées**.
4. `ensure` et `focus` (premier plan confirmé). Le dump d'interface montre l'invite obligatoire, observée sur l'appareil :
   - « Pour quels usages ? » et « Choisissez au moins un usage pour commencer. » ;
   - les deux orientations ;
   - « Valider » seul, sans « Commencer sans orientation ».

   Aucune exception au journal.
5. **Réception commencée par le propriétaire.** Sans aucune injection de ma part, une orientation a ensuite été validée sur l'appareil. Biens présente les six pièces de base, chacune annoncée « (proposé) » (`ENV-06`), sous « Inventaire (6) ».

## 9. Acquis

**Préservés :**

- constitution, confirmation, correspondance et propagation de V4-REF-20 (moteur inchangé) ;
- Paramètres : orientation libre, y compris vide ;
- l'invite ne s'affiche jamais sur un inventaire existant ;
- tous les tests existants.

**Enrichis :**

- couverture de la constitution unique (changement de nature) ;
- documentation de la cadence et de la sauvegarde.

**Remplacé :** l'invite facultative (RET-40).

**Retiré :** aucune capacité. Le bouton « Commencer sans orientation » disparaît avec la disposition remplacée.

## 10. Parcours complémentaires

La première utilisation et Paramètres partagent le même sélecteur (`UsageContextSelector`) et le même moteur (`constituteEnvironment`). Seule l'invite de première utilisation devient obligatoire.

## 11. Vérifications et niveau de preuve

**Pendant le développement**, selon la nouvelle cadence :

- `environment_stock_structure_test --plain-name "nature changée"` ;
- `environment_assistance_test --plain-name "orientation et structure de base"` (5 tests).

| Vérification | Résultat | Niveau |
|---|---|---|
| Suite complète `flutter test --concurrency=1`, une fois à la clôture | **466 réussis / 4 ignorés / 0 échec** | Qualification technique |
| `flutter analyze lib test` | 13 constats, tous préexistants. Aucun dans les fichiers touchés. | Qualification technique |
| Compilation | `--build-number=14217`, `output-metadata` 14217, SHA-256 `89d176a6…f086` | Compilation |
| Installation | `adb_inventory.py install` (`install -r`), 14216 → 14217. `firstInstallTime` inchangé. `base.apk` identique à l'APK. | Installation |
| Démarrage et données | `ensure`/`focus` au premier plan. Pas d'invite (inventaire non vierge). Arborescence Biens affichée, aucune exception au journal. Base comparée à la sauvegarde : contenu identique, seuls les `updated_at` des trois racines permanentes ont changé (réécriture habituelle au démarrage). `integrity_check` = ok. | Comportement observé |
| Sauvegardes | §7 | Voir §7 |
| Inventaire vierge après réinitialisation | Invite obligatoire affichée telle que spécifiée (§8). Constitution de Biens observée après la validation faite par le propriétaire. | Qualification sur appareil réel (affichage) ; réception utilisateur en cours |

**Non vérifiés sur l'appareil :**

- le refus du toucher extérieur et de Retour (couvert par le test widget) ;
- les arborescences Stock et À acheter après la constitution.

La réception utilisateur est en cours.

**Observation hors périmètre.** Les noms s'affichent avec une majuscule à chaque mot (« Chambre Principale », « Salle De Bain »). Le nom stocké garde la graphie du catalogue (« Chambre principale »). Cela vient de la typographie d'affichage existante (`InventoryName.display`, convention V3-02), commune à tous les noms. Ce mandat ne l'a pas modifiée.

## 12. Divergences et limites

- **Valorisation à 0 $ dans les sauvegardes (préexistante, non corrigée).** La règle d'import `normalizeLegacyNode` transforme toute valorisation financière de 0 $ en « non valorisé ». Elle s'applique à chaque restauration, pas seulement aux formats anciens. Or le référentiel pose « aucune ≠ 0 $ », et la création dans Biens donne 0 $ par défaut.
  - **Sur l'inventaire du Motorola :** « Bureau 1 » et « laptop asus » reviendraient sans valorisation par le chemin officiel. La copie brute les conserve.
  - **Antériorité :** signalé dès V3-03-A.
  - **Traitement :** sa correction modifie le comportement de restauration (SAU). Elle relève d'une décision et d'un mandat distincts.
- **Restauration brute.** Elle suppose Inventory arrêté et un `versionCode` installé identique ou supérieur. Elle n'a été éprouvée que dans un dossier jetable, sans écrasement.
- **Réinitialisation.** Elle peut retirer les autorisations de notification et d'alarme exacte. Le propriétaire devra les accorder de nouveau.
- **Documentation.** La convention 4.1 garde le préfixe `v4-`. L'appartenance au cycle repose sur le registre et l'en-tête, pas sur le nom de fichier.

## 13. Identifiants normatifs

- **Actualisés :** ENV-01, ENV-02, REP-03 et l'annexe A (orientation).
- **Créé :** RET-40.
- **Interactions inchangées :** ENV-03, ENV-06, SAU-02, PAR-01.

## 14. Actualisations documentaires

Voir §6. Aucun rapport historique n'a été réécrit.

## 15. Arbitrages ouverts

1. **Réinitialisation** (`pm clear`, §8) : **autorisée** par le propriétaire et exécutée.
2. **Valorisation à 0 $ normalisée à la restauration** (§12) : le propriétaire décide d'**ouvrir plus tard un mandat de correction distinct**. Divergence consignée ; rien n'est modifié ici.

OUV-01 et les autres arbitrages restent inchangés.

## 16. Verdict

**Objectif satisfait au niveau de la qualification technique. Version 14217 installée et démarrée, données conservées.**

- La sauvegarde complète est réalisée et vérifiée sous deux formes, complétée par une copie exacte prise juste avant l'effacement.
- La réinitialisation est **exécutée sur autorisation**, limitée à Inventory. Les sauvegardes, les autres applications et le dépôt sont préservés.
- L'invite obligatoire est observée sur l'appareil.
- La réception sur une base vierge est **en cours** par le propriétaire.
