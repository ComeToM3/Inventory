# Audit rétrospectif du patrimoine logiciel — Inventory

**Date de l’audit :** 18 décembre 2026  
**Dépôt examiné :** `c:\Users\ComeToM3\Dev\Inventory`  
**Périmètre Git de référence :** branche `main`, commit `5cc2f4870246111510f1bb1dfce71ee7ee626abc` (17 décembre 2026, 23:00, heure locale −05:00), plus l’arbre de travail non commité observé le jour de l’audit  
**Nature :** audit indépendant, rétrospectif, sans modification du produit  
**Classement :** `docs/rapport-v4/v4-ref-13-audit-retrospectif-patrimoine-logiciel.md` — prochain préfixe `v4-ref` libre après `v4-ref-12`. Ce numéro est un classement documentaire. Il ne constitue pas un mandat produit numéroté par le propriétaire.

Les formulations ci-dessous distinguent quatre statuts de connaissance :

- **Fait établi :** constaté dans le dépôt au moment de l’audit (fichier, commit, mesure).
- **Déclaration documentaire :** affirmé par un document du dépôt, sans avoir été rejoué pendant l’audit.
- **Observation de cet audit :** mesure ou lecture faite le 18 décembre 2026, statique, sans installation ni exécution de la suite de tests.
- **Indéterminé :** source absente, contradictoire ou non examinée.

---

## 1. Synthèse exécutive

Inventory est une application Android personnelle, locale et hors ligne, dont la finalité documentée est de servir de mémoire externe des possessions, de leur localisation, de leur consommation et des intentions associées, sans devenir un agenda ni un gestionnaire de tâches généraliste (`docs/inventory-documents-directeurs/Inventory-Philosophy.md`).

Le produit observable est une application Flutter/Dart, persistée en SQLite via Drift, organisée en quatre espaces — Biens, Stock, À acheter, Actions — avec un socle d’interaction arborescente commun, une sauvegarde fichier `.invbackup` versionnée, des médias locaux, un lexique d’icônes et une chaîne de rappels qui traverse le moteur Dart et des composants Kotlin (AlarmManager, notifications).

L’historique produit accessible sur `main` compte **37 commits**, tous attribués à **ComeToM3**, du **13 novembre 2026** au **17 décembre 2026**. Une version officielle **2.0.0** est étiquetée le 25 novembre 2026. Le cycle documentaire courant, Inventory 4.1, est ouvert depuis le 17 décembre 2026 et n’est pas réceptionné. Le `pubspec.yaml` porte `2.0.0+6196`. Le schéma SQLite du code est **25**. Le format de sauvegarde est **2**, données **10**.

Deux états coexistent. Le commit `5cc2f48` est la dernière publication Git. L’arbre de travail contient, non commitées, les corrections de planification et de consultation des notifications décrites par les rapports V4-REF-11 et V4-REF-12 (17 et 18 décembre 2026). Ces rapports déclarent des installations cumulatives `versionCode` 14200 puis 14201 sur un Motorola moto g24, et une suite `flutter test` à 262 réussites, 4 ignorés, 0 échec. **Cet audit n’a pas rejoué ces tests ni ces installations.**

La maturité la plus solide est documentaire et méthodologique : référentiel fonctionnel à identifiants stables, index d’autorité, rapports de mandat, registre de divergences, discipline de preuve. La réalisation fonctionnelle est opérationnelle dans son périmètre livré, avec des évolutions approuvées encore non réalisées et des écarts ouverts. La distribution est locale (APK), sans boutique et sans intégration continue dans le dépôt.

Aucune modification du produit, des tests existants, des configurations ou de l’historique Git n’a été faite pour produire ce rapport. Le seul fichier ajouté est le présent document.

---

## 2. Identification du projet

| Élément | Constat |
|---|---|
| Nom | Inventory. Paquet Android `io.github.cometom3.inventory`. Activité `.MainActivity`. |
| Dépôt | Remote `origin` : `https://github.com/ComeToM3/Inventory.git`. Branche suivie `main` = `origin/main` au commit cité. |
| Nature | Application mobile Android, monoposte, données dans le stockage privé de l’application. `publish_to: none` dans `pubspec.yaml`. |
| Langue d’interface observable | Français, chaînes centralisées dans `lib/app/app_strings.dart`. |
| Utilisateur visé | Une personne et son environnement matériel. Aucun compte, aucun serveur applicatif identifié. |
| Période observable | Premier commit produit : 13 novembre 2026, 11:17 (−05:00), `2832684`, « docs: finalize pre-development preparation ». Dernier commit : 17 décembre 2026. Derniers rapports non commités : 18 décembre 2026. |
| État actuel | Cycle 4.1 ouvert, non réceptionné (`docs/INDEX.md` §6). Travail de rappels postérieur au dernier commit, présent dans l’arbre de travail. |

### Intention, orientation, produit réalisé

**Intention documentée (permanent).** Inventory « se souvient pour l’utilisateur, mais le laisse libre d’agir ». Cinq principes : pertinence plutôt qu’exhaustivité, progressivité, utilité, mémoire plutôt que planification, liberté plutôt que productivité. Critère : l’utilité doit dépasser l’effort (`Inventory-Philosophy.md`).

**Orientations documentées non mandatées.** Environnement informationnel distribué, guidage progressif, acquisition documentaire V5, cas d’usage cuisine collective. `docs/INDEX.md` leur refuse l’autorité d’exigence tant qu’une décision explicite ne les mandate pas. Le code courant n’implémente pas ces orientations. Statut : **documentées, non réalisées**.

**Produit réalisé.** Une application locale à quatre espaces, une hiérarchie de nœuds, des règles métier dans un moteur unique, une sauvegarde portable, des rappels Android rattachés aux actions. La version applicative affichée reste `2.0.0` ; les incréments se lisent dans le `versionCode` de construction, distinct du numéro `+6196` du manifeste pub (`docs/dev-adb.md`).

**Auteur Git.** Les 37 commits de `main` sont signés `ComeToM3` `<125597257+ComeToM3@users.noreply.github.com>`. Un worktree lié `C:/Users/ComeToM3/Dev/Inventory-v5-01` pointe la branche `experiment/v5-01` sur `7158dbd` (6 décembre 2026), ancêtre de `main` (0 commit d’avance). Son arbre de travail n’a pas été examiné. Des références `refs/agents/...` portent des commits « Agent host session » : elles sont exclues du décompte produit.

La part respective du propriétaire et des assistants (règles Cursor toujours appliquées, point d’entrée Copilot, journaux d’agents) **n’est pas établie ligne à ligne**. L’historique Git n’attribue pas de second auteur humain.

---

## 3. Réalisations fonctionnelles

Le grain normatif est le référentiel permanent : environ **122** titres `### DOMAINE-nn`, plus `CHR-01` porté en titre de niveau 2, sur 3 112 lignes (`docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`, décompte de cet audit). Le tableau suivant regroupe ces exigences en capacités observables. Le statut désigne l’état le mieux étayé, pas une conformité exhaustive.

| Capacité | Finalité | Comportement observable dans les sources | Statut | Preuves | Limites connues |
|---|---|---|---|---|---|
| Mémoire matérielle locale | Réduire la charge mentale sans prescrire un mode de vie | Application hors ligne, base privée, pas de compte | Réalisée, qualification non démontrée pour l’usage prolongé | Philosophy ; `INV-04` ; manifeste `allowBackup="false"` | Aucun journal d’usage réel hors appareil de qualification |
| Espace Biens | Possessions, lieux, valorisation, objectifs, médias | Nœuds `goods`, types lieu / objet / contenant, valorisation exclusive, photos et documents | Réalisée, qualification partielle | Schéma `Nodes` ; tests moteur et création ; livraison V2 ; observation physique partielle Biens (V4-REF-09-C1, déclaration) | Observation C1 limitée à Biens ; pas rejouée ici |
| Espace Stock | Consommables en niveaux, sans rappel configurable | Quantités en cinq niveaux ; mouvements | Réalisée, qualification non démontrée sur appareil dans cet audit | `STO-01` / `STO-02` ; `test/core/domain/stock_engine_test.dart`, `stock_quantity_test.dart` | Réception tactile non refaite |
| Espace À acheter | Besoins, acquisition, abandon | Nœuds `to_buy`, événements d’achat | Réalisée, avec écart de présentation | `ACH-*` ; `purchase_engine_test.dart` ; `purchase_acquire_screen.dart` | `D09-02` : au déploiement, titre et compteur masqués (`toBuyIconOnly`), alors que la norme `ARB-06` exige leur conservation |
| Espace Actions | Intentions projetées sur les biens, pas un second inventaire | Quatrième destination, création, notes, projection | Réalisée, qualification incomplète | `ACT-*` ; tests `actions_engine`, `act05`, `act06`, `act07` | `D09-10` / `X3` : brouillon de création sœur non protégé comme dans les autres espaces. `D09-35` : arbre Actions non rechargé après création d’un bien avec objectif (constat appareil, non corrigé) |
| Socle arborescent commun | Une grammaire de gestes et de géométrie pour les quatre espaces | Tap, appui moyen, appui long, triple clic, balayages, session, ancrage | Réalisée pour la grammaire ; partiellement réalisée pour le compactage | `lib/app/tree/*` ; `IDN-03`, `TAC-*`, `ARB-*` ; tests geste et géométrie | Compactage `A › B › C` réalisé dans Actions seulement (`D09-01`, évolution approuvée). Réception du doigt hors filet automatisé (`docs/testing.md` §3) |
| Rappels et notifications | Réactiver une intention sans imposer une date de réalisation | Rappel par action, récurrence en jours, report en minutes, cloche, alarmes Android | Partiellement réalisée ; parties récemment qualifiées sur appareil | `RAP-*` ; Kotlin `android/.../reminders/` ; V4-REF-11 et V4-REF-12 | Activation depuis la fiche non réalisée (`D09-03`, `FIC-04`). Désactivation et report dans l’application inatteignables (`Q5`). Travail REF-11/12 non commité. Délivrance en arrière-plan et réception visuelle encore ouvertes dans le rapport REF-12 |
| Recherche et historique | Retrouver et revoir | Écrans et contrôleurs dédiés | Réalisée, qualification non démontrée dans cet audit | `inventory_search_*`, `inventory_history_*` ; tests associés | Périmètre exact des filtres non revalidé ici |
| Apparence : 21 harmonies | Continuité chromatique, y compris au démarrage | Bibliothèque, chrome, cache de lancement | Réalisée et qualifiée dans des rapports de mandat | `CHR-01`…`CHR-05` ; tests `test/app/appearance/` ; rapports `v4-ux-03*` | Cet audit n’a pas ouvert l’application. Le complément graphique des surfaces natives de rappel est dans l’arbre non commité |
| Sauvegarde `.invbackup` | Emporter et restituer l’inventaire, y compris les médias | Format 2, données 1 à 10 acceptées à l’import, empreinte SHA-256 | Réalisée ; tests de round-trip présents | `SAU-02` ; `lib/core/backup/` ; `test/core/backup/` | Non exécutés pendant cet audit. Aucune preuve, dans cet audit, d’une restauration sur un second appareil |
| Icônes et langue des titres | Rendre les nœuds reconnaissables et orthographier l’affichage | Résolveur, catalogue, dictionnaire, pipelines de titres | Réalisée, avec tests de sondage | `ICO-*`, `LIN-*` ; `lib/core/icons/`, `title_linguistics.dart` | Une part importante du volume Dart est lexicale (voir §11). Les dictionnaires orthographiques sont des ressources tierces |
| Paramètres et démarrage | Préférences d’apparence, ouverture locale | Écran paramètres, cache chromatique de démarrage | Réalisée | `PAR-01`, `DEM-01`, `SAU-03` | Continuité au froid qualifiée dans des rapports UX antérieurs, non rejouée |
| Environnement distribué, guidage, V5, pilote cuisine | Mutualisation, acquisition documentaire, apprentissage progressif | Documents prospectifs et `docs/rapport-v5/` (29 fichiers Markdown de recherche) | Documentées, non réalisées comme produit courant | `INDEX.md` §4.1 et §4.4 ; `Inventory-V5-Blueprint.md` | Ne doivent pas être présentées comme des fonctions livrées |
| Migration des données V1 imposée | Reprendre toute base V1 | Décision V2 : la migration n’est plus une obligation de développement | Abandonnée comme obligation | `docs/Inventory-v2.md` §0.2 | Les migrations de schéma ultérieures, elles, sont présentes (schéma 25) |

Évolutions approuvées encore à réaliser, explicitement distinguées des défauts par le registre : compactage hors Actions (`D09-01`), identité des branches À acheter au déploiement (`D09-02`), activation du rappel dans la fiche Action (`D09-03`). Source : `docs/rapport-v4/_v4-ref-09/registre-divergences.md`.

Arbitrages ouverts listés par l’index au 17 décembre 2026, et non tranchés par cet audit : `OUV-01`, `OUV-02`, `OUV-04`, `OUV-05`, `OUV-06`, `OUV-08`, `OUV-09`, `Q5`, `Q6`, `X2`, `X3`.

---

## 4. Architecture et technologies

### 4.1 Stack observable

| Couche | Choix observé | Justification documentée |
|---|---|---|
| Client | Flutter, Dart SDK `^3.12.0` | Fondation posée le 13 novembre 2026 (`4966a0a`, « Flutter and Drift foundation ») |
| UI | Material, localisation Flutter | `uses-material-design: true` |
| Persistance | Drift `^2.35.4`, `drift_flutter`, SQLite, `schemaVersion` 25 | `SAU-01` ; contraintes CHECK dans `inventory_database.dart` |
| Préférences | `shared_preferences` | Apparence et miroir de chrome pour le natif |
| Images | `image_picker`, `flutter_image_compress`, `flutter_svg` | Photos de biens, icônes SVG |
| Fichiers | `file_picker`, `open_filex`, `path_provider` | Sauvegarde et documents, sélecteur système |
| Notifications | `flutter_local_notifications` 18.0.1, plus une chaîne Kotlin propre | Le commentaire du manifeste conserve des récepteurs du plugin pour d’anciennes planifications ; la récurrence V4 est portée par `ReminderAlarmReceiver` |
| Fuseaux | `timezone`, `flutter_timezone` | Heures de rappel |
| Intégrité des fichiers | `crypto` (SHA-256) | En-tête et médias de `.invbackup` |
| Android | `minSdk` 24, `targetSdk` 36, `applicationId` cité | `android/app/build.gradle.kts` |
| Analyse statique | `flutter_lints` | Présent en dépendance de développement |
| Génération | `build_runner`, `drift_dev` | `inventory_database.g.dart` (10 234 lignes, exclu du volume « code propre ») |

Aucune dépendance réseau applicative (client HTTP, authentification, synchronisation) n’apparaît dans `pubspec.yaml`.

### 4.2 Organisation des responsabilités

Déclaration du document de reconstruction `docs/Inventory-resume-avancement-v1-v4.md`, toujours lisible dans l’arborescence actuelle :

- `lib/main.dart`, `lib/app/inventory_app.dart` : ouverture de la base, moteur, ordonnanceur, interface.
- `lib/core/domain/inventory_engine.dart` : porte d’écriture métier (`INV-02`). 3 995 lignes dans l’arbre de travail.
- `lib/core/database/inventory_database.dart` : tables et contraintes.
- `lib/app/tree/` : gestes, session, géométrie, sans entrée-sortie métier.
- `lib/app/inventory_tree_screen.dart` (3 187 lignes) : Biens, Stock, À acheter.
- `lib/app/actions/` : projection Actions.
- `lib/core/backup/` : export, restauration, journal de reprise.
- `lib/core/reminders/` et `android/.../reminders/` : planification système, distincte de la vérité métier SQLite.
- `lib/core/icons/` : résolution et lexiques (le dictionnaire seul fait 3 564 lignes).

Le même document décrit l’application comme une sédimentation V1→V4 dans un seul binaire, et non comme une suite de réécritures. Cette lecture est cohérente avec l’historique Git court et les couches encore nommées dans le schéma de sauvegarde (données 1 = V1 sans `space`, jusqu’à données 10).

### 4.3 Modèle de données

Tables Drift observées : `Inventories`, `Nodes`, `PurchaseEvents`, `StockMovements`, `InventoryActions`, `Reminders`, `LocalVerificationEntries`, `AppPreferences`, `NodeDocuments`, `RestorationJournalEntries`.

Le modèle central est un nœud hiérarchique. L’espace (`goods`, `stock`, `to_buy`) et le type de nœud spécialisent le comportement. Les actions et les rappels sont des tables satellites. Les contraintes CHECK sont présentées par le référentiel et par le résumé d’avancement comme la spécification exécutable des combinaisons interdites (valorisation hors Biens, rappel de stock, etc.). Cet audit a confirmé la présence du schéma et du numéro 25 ; il n’a pas rejoué les tests de contraintes.

### 4.4 Interfaces

Quatre destinations (`NAV-01`), cloche de rappels, fiches de création et d’édition, sélecteur hiérarchique pas à pas, roulettes métier, recherche, historique, paramètres, aide, à propos. Gestes documentés de `TAC-01` à `TAC-15`. Navigation rappel → fiche Action : corrigée dans l’arbre non commité selon V4-REF-12, par réutilisation de l’ouverture déjà utilisée depuis la cloche.

### 4.5 Persistance et sauvegarde

Base dans le stockage d’application. Sauvegarde : magic `INVENTORY-BACKUP`, identifiant `inventory-backup`, format 2, données courantes 10, imports 1–10, extension `invbackup`, plafond fichier 512 Mio, plafonds de nœuds et de médias (`lib/core/backup/backup_contract.dart`). Empreinte SHA-256 du payload et des médias (`backup_codec.dart`). Préférences d’apparence hors du cœur métier (`SAU-03`).

### 4.6 Intégrations externes

Système Android : caméra optionnelle, sélecteur de photos, notifications, alarmes, démarrage après redémarrage, vibreur, alarme exacte si elle est accordée, fenêtre d’alerte système pour une bannière, activité de report. Sonde `ReminderCoarseUsageProbe` : le commentaire de code (V4-RAP-04-C8) indique une lecture bornée des transitions écran et verrouillage, sans copie des noms de paquets ni des activités d’autres applications. La permission `PACKAGE_USAGE_STATS` est déclarée. Cet audit n’a pas observé son exercice sur appareil.

Ressources tierces embarquées : dictionnaires orthographiques (NOTICE Grammalecte / Dicollecte, français, et licences en, es, fr sous `assets/spelling/`), icônes Phosphor, Lucide, Tabler et un jeu « original » (`pubspec.yaml`, `assets/icons/`).

### 4.7 Distribution et maintenance

Construction Flutter vers APK. Installation de qualification décrite dans `docs/dev-adb.md` : `adb install -r` ou `tool/adb_inventory.py`, jamais `flutter install`, conservation du `firstInstallTime` comme preuve d’installation cumulative. `versionCode` = numéro passé à la construction, ou à défaut le `+` du pubspec ; pas de décalage fixe dans Gradle.

Aucun workflow d’intégration continue dans `.github/` (seul `copilot-instructions.md`). Pas de publication pub.dev. Les APK sous `dist/android/` sont ignorés par Git (`.gitignore` : `/dist/`).

Mécanismes d’évolution observables : migrations de schéma jusqu’à 25, versions de payload de sauvegarde, identifiants normatifs stables, section de dispositions remplacées, règles d’ingénierie versionnées (`.cursor/rules/`).

### 4.8 Sécurité et protection des données

Faits : pas de compte ; `allowBackup="false"` ; règles `backup_rules` et `dataExtractionRules` référencées ; sauvegarde volontaire par fichier à empreinte ; récepteurs de rappel `exported="false"` ; activité de report `exported="false"`. Permissions sensibles présentes pour la fonction de rappel (alarme exacte, affichage par-dessus, statistiques d’usage bornées dans le code commenté). Intégrité métier : écritures via le moteur, contraintes SQL, annulation de planification lorsque les chemins corrigés émettent une `ReminderScheduleRequest`.

Le registre a qualifié de majeurs, avant correction, des chemins qui modifiaient des rappels sans réaligner Android (`D09-04` à `D09-06`). V4-REF-11 déclare ces trois écarts corrigés et qualifiés au niveau du magasin d’alarmes, dans du code non commité. La cause de l’absence de planification observée entre le 16 et le 17 décembre (`D09-34`) reste non établie ; le rapport la juge compatible avec une restriction d’arrière-plan. Une délivrance le 18 décembre est déclarée observée.

---

## 5. Complexité et problématiques résolues

Le volume n’est pas pris comme mesure de qualité. Les problématiques suivantes sont celles dont le dépôt montre à la fois un problème, une approche et une trace vérifiable.

### 5.1 Un seul modèle pour plusieurs métiers

**Contexte.** Biens, Stock et À acheter partagent une hiérarchie, avec des règles incompatibles (valorisation, quantités, statuts).  
**Difficulté.** Éviter trois modèles divergents et des états illégaux.  
**Approche.** Table `nodes` spécialisée par colonnes et par contraintes CHECK ; racines permanentes ; moteur unique.  
**Résultat observable.** Schéma 25, tests d’invariants de racines, d’unicité de noms, de stock et d’achats.  
**Preuve.** `inventory_database.dart` ; `test/core/domain/` ; `DON-01`, `DON-02`.  
**Limite.** La concentration du moteur (près de 4 000 lignes) est le coût de cette centralisation.

### 5.2 Grammaire d’interaction partagée

**Contexte.** Quatre espaces doivent se manipuler de la même façon sans confondre leurs données.  
**Difficulté.** Un second moteur gestuel par espace casserait la continuité ; une copie visuelle ne suffit pas.  
**Approche.** Socle `lib/app/tree/` (session, politique de geste, géométrie, ancrage). Les écrans spécialisent les données et les commandes. Règle de projet : une consolidation se vérifie sur les quatre espaces.  
**Résultat observable.** Le socle existe et les tests de geste et de géométrie existent. Le registre montre que la convergence n’est pas finie : compactage seulement dans Actions, brouillon sœur Actions divergent, ligne de saisie Actions parallèle (`D09-01`, `D09-10`, `D09-11`).  
**Preuve.** `IDN-03` ; `lib/app/tree/` ; registre groupe D.  
**Limite.** La ressemblance des espaces ne prouve pas l’identité des mécanismes. Le registre le démontre par contre-exemples.

### 5.3 Mémoire prospective sans agenda

**Contexte.** Les rappels doivent réactiver une intention (intervalle en jours, heure souhaitée, report en minutes) sans devenir un calendrier.  
**Difficulté.** La vérité métier (SQLite) et la planification Android (alarmes, notifications, processus tué, alarme exacte refusée) divergent facilement.  
**Approche.** Le moteur émet des requêtes de planification (`reconcile`, `cancel`). Kotlin tient les alarmes. Réconciliation au démarrage à froid. Repli vers une alarme inexacte si l’alarme exacte est refusée (commentaire manifeste, V4-RAP-04-C8).  
**Résultat observable.** Chaîne présente. Écarts d’intégrité identifiés par inspection le 17 décembre, puis déclarés corrigés et observés sur le magasin natif (V4-REF-11). Consultation depuis la notification déclarée corrigée (V4-REF-12), avec un test qui échoue sur l’ancien comportement et réussit après correction (pouvoir de détection décrit dans le rapport).  
**Preuve.** `reminder_policy.dart`, `reminder_scheduler.dart`, Kotlin reminders, rapports REF-11 et REF-12, tests `reminders_engine_test.dart` et `notification_consultation_test.dart` (ce dernier non suivi par Git au moment de l’audit).  
**Limite.** La délivrance réelle dépend de l’environnement Android (restriction d’arrière-plan, alarme exacte). Le code corrigé n’est pas dans l’historique publié.

### 5.4 Sauvegarde compatible avec des sédiments de versions

**Contexte.** Le fichier doit survivre aux ajouts V2–V4 (espaces, médias, actions, notes, rappels, acquittement) et refuser un fichier incohérent.  
**Difficulté.** Distinguer le cadrage du fichier et le schéma de données ; importer l’ancien sans transformer silencieusement.  
**Approche.** Format 2 stable, donnée 1 à 10 commentée dans `backup_contract.dart`, vérification SHA-256, tests de round-trip, d’interruption média et d’assainissement.  
**Résultat observable.** Contrat et tests présents. `docs/testing.md` fixe la référence courante à format 2 / données 10.  
**Preuve.** `lib/core/backup/` ; `test/core/backup/` ; `SAU-02`.  
**Limite.** Tests non exécutés dans cet audit.

### 5.5 Identité visuelle continue sur un démarrage Android

**Contexte.** Vingt et une harmonies, y compris nocturnes, doivent rester cohérentes de l’écran de lancement jusqu’aux surfaces natives de rappel.  
**Difficulté.** Le thème Flutter n’est pas encore là au premier frame ; les activités Kotlin ne voient pas la palette Dart.  
**Approche.** Cache de lancement et projection des jetons de chrome vers les préférences lues par Kotlin. Rapports UX-03 documentent la bibliothèque et la continuité. V4-REF-12 étend ce cache aux surfaces de report et de bannière, sans recopier les 21 palettes en Kotlin.  
**Résultat observable.** Code d’apparence et tests chromatiques. Le rapport REF-12 décrit l’alignement ; il laisse la réception visuelle au propriétaire.  
**Preuve.** `lib/app/appearance/` ; `HarmonyLaunchCache.kt` ; rapports `v4-ux-03*`.

### 5.6 Tenir une norme plus stable que le code

**Contexte.** Des dizaines de mandats ont modifié le comportement. Le code ne doit pas devenir la norme par défaut.  
**Difficulté.** Dispositions remplacées, contradictions entre blueprints, écarts d’implémentation.  
**Approche.** Référentiel à identifiants stables, statuts (retenu, restant à réaliser, divergence), section de succession, annexe A de confrontation code/norme (lecture du 17 décembre 2026), registre `D09-nn` qui ne modifie pas la norme.  
**Résultat observable.** Document de 3 112 lignes, index d’autorité, rapports qui citent les identifiants touchés.  
**Preuve.** Référentiel ; `docs/INDEX.md` ; annexe A ; registre.  
**Limite.** L’annexe A est une lecture de code, pas une observation sur appareil. Les suivis REF-11 et REF-12 mettent à jour le registre, pas encore le commit.

### 5.7 Recherche tenue à l’écart du produit

**Contexte.** Présentation adaptative des rappels, sélecteur hiérarchique, explorations V5.  
**Approche documentée.** Laboratoires et `rapport-v5/` conservés comme recherche. L’index interdit de les lire comme un mandat. Des prototypes ont été portés ensuite dans le produit (commentaire de `ReminderAdaptivePresenter` : porté depuis un laboratoire, sans les modes forcés).  
**Résultat observable.** 29 rapports Markdown dans `docs/rapport-v5/`. Dossier `dist/lab` et `dist/proto` présents localement, ignorés avec `lab/` et `proto/` selon le commit `7fa34f2`.  
**Limite.** Cet audit n’a pas qualifié le contenu de chaque recherche.

---

## 6. Historique et évolution

Les dates sont celles des commits (`%aI`) ou des en-têtes de documents. Les motivations non écrites ne sont pas reconstruites. La densité de commits est faible parce que les travaux ont été regroupés : le message et le contenu d’un commit couvrent souvent un cycle entier, et non une journée de fichiers.

| Phase | Dates observables | Trace | Ce qui change |
|---|---|---|---|
| Préparation | 13 novembre 2026, matin | `2832684` | Documentation avant code |
| Fondation | 13 novembre 2026 | `4966a0a` | Flutter, Drift, Android |
| Premier développement | 13 novembre 2026 | `2bf390c` « through DEV-10 » | Socle d’inventaire jusqu’au mandat DEV-10, d’après le message |
| V2 espaces | 17–24 novembre 2026 | `99bf5ff`, `1d6b69b` | Espaces, stock simplifié, médias, achats, organisation, UX d’arbre |
| Livraison 2.0.0 | 25 novembre 2026 | Tag annoté `v2.0.0` sur `069693d` | `versionName` 2.0.0, `versionCode` arm64 6051, `pubspec` alors `2.0.0+4051`, APK nommé dans le message de tag. `docs/Inventory-v2.md` : schéma 15, sauvegarde format 2 données 3, statut « livré » |
| V3 | Document clos au 4 décembre 2026 | `docs/Inventory-v3.md` (statut V4-REF-07 : partiellement obsolète) | Socle `lib/app/tree`, objectifs, orthographe. Référence applicative documentée `2.0.0+4098`, schéma 18. Réception V3-FINAL-01 déclarée favorable sous réserves. Commit de consolidation des fondations : `a141e95` (5 décembre 2026) |
| V4 fonctionnel | 5–6 décembre 2026 | Série `75c3859` … `7158dbd` | Actions, rappels, persistance, sauvegarde étendue, contrats, graines de démonstration. Plusieurs commits portent le même horodatage à la minute : consolidation Git, non chronologie fine |
| V4 qualifié par mandats | 6–16 décembre 2026 | Rapports `v4-act-*`, `v4-rap-*`, `v4-ux-*`, `v4-14`… et commits du 16 décembre `fc007a2`, `54f494d`, `73e49e4`, `c01d7b1` | Rappels contextuels, harmonies, parcours Actions, sélecteurs. APK de mandat jusqu’à `2.0.0+6195` présents dans `dist/android/` |
| Gouvernance | 11–17 décembre 2026 | `f9236ef`, puis V4-REF-04 à V4-REF-10-C1, dernier commit `5cc2f48` | Règles d’ingénierie, référentiel permanent, index, cycle 4.1, sécurisation documentaire. Aucune fonctionnalité nouvelle autorisée par l’ouverture du cycle |
| Intégrité des rappels | 17–18 décembre 2026 | Rapports REF-11 et REF-12, fichiers non commités | Corrections moteur et notifications. Déclarées installées en 14200 puis 14201, `firstInstallTime` du 25 novembre 2026 conservé |

**Changement d’orientation documenté.** V2 décide que la migration obligatoire des données V1 n’est plus une obligation (`Inventory-v2.md` §0.2). Les principes directeurs restent ; le référentiel V4 remplace les blueprints comme norme courante (`INDEX.md`). Des dispositions sont enregistrées comme remplacées (`RET-*`) plutôt qu’effacées : cinq niveaux de stock au lieu de quatre, compteurs sur le titre, compactage étendu hors d’Actions comme exigence encore à réaliser, conservation du titre au déploiement à la place de l’affichage icône seule.

**Expérimentations.** Rapports V5, laboratoires de rappels, sélecteur hiérarchique (`v4-14-r01-*`), aides de qualification UX conservées par dérogation (`tool/_qualify_ux03_c3.py` et voisins). L’index marque certaines aides comme non rejouables en l’état (`KEYCODE_HOME` dans un script).

**Dernier état observable.** Code publié : `5cc2f48`, version manifeste `2.0.0+6196`, schéma 25. Code de travail : mêmes versions de schéma et de sauvegarde, d’après REF-11, avec correctifs de rappels non commités. Appareil de qualification : dernier état **déclaré** par REF-12, `versionCode` 14201, installation cumulative. Cet audit n’a pas interrogé l’appareil.

---

## 7. Gestion du projet et méthodes de travail

Pratiques **récurrentes**, visibles de V2 jusqu’au cycle 4.1 :

- **Exigences avant le code.** Plans V2 et V3, puis référentiel permanent à identifiants. Chaque entrée porte finalité, comportement, règles, exceptions, statut de décision.
- **Mandats bornés.** Un périmètre, un rapport, un arrêt. Les rapports V4 citent le mandat (`V4-REF-12`, `V4-ACT-07`, etc.). La règle de projet interdit d’enchaîner le mandat suivant.
- **Périmètre.** Le cycle 4.1 exclut toute fonctionnalité nouvelle, tout changement de version applicative non mandaté, et le tranchage des arbitrages ouverts.
- **Versions.** `versionName` 2.0.0 maintenu. `versionCode` contrôlé à l’installation. Tag `v2.0.0`. Séries d’APK nommées par mandat.
- **Documentation à deux niveaux.** Norme courante d’un côté, archives `rapport-v1` à `rapport-v5` de l’autre, avec `INDEX.md` et `INDEX-ARCHIVES.md`. Interdiction écrite de réécrire un rapport historique.
- **Collaboration humain–assistant.** Règles toujours appliquées (`.cursor/rules/inventory-engineering.mdc`, `inventory-project.mdc`). Point d’entrée Copilot qui renvoie à ces règles et n’a pas d’autorité propre (V4-REF-10-C1). Références d’agents dans Git, hors historique produit. La méthode est établie. La répartition de l’écriture reste indéterminée.
- **Risques.** Registre de divergences avec gravité, cause, niveau de preuve. Données de l’appareil traitées comme données utilisateur : installation cumulative seulement.
- **Qualification.** Échelle explicite : décision, exigence, implémentation, fonctionnalité intégrée, comportement observé, qualification technique, qualification sur appareil, réception utilisateur (`inventory-project.mdc` §7).
- **Non-régression.** `docs/testing.md` : créer un test pour un contrat, une invariant ou une régression démontrée ; ne pas affaiblir une assertion pour obtenir un vert. Commande documentée : `flutter test --concurrency=1`.
- **Amélioration de processus.** V4-REF-08 ouvre un cycle de maturation. V4-REF-10 isole les sorties de qualification pour qu’une suite de tests n’écrive plus dans les annexes historiques.

Pratiques **ponctuelles** ou incomplètes : pas de CI ; commits très agrégés (plusieurs sujets au même horodatage le 6 et le 16 décembre) ; correctifs REF-11/12 laissés hors Git en attente d’autorisation, donc invisibles pour qui ne lit que `main` ; worktree `experiment/v5-01` arrêté sur un ancêtre.

---

## 8. Assurance qualité

### 8.1 Ce qui existe

| Moyen | Disponibilité | Condition et périmètre | Rejoué dans cet audit |
|---|---|---|---|
| Tests Dart | 52 fichiers `*_test.dart` sous `test/` ; 256 déclarations `test(` et 10 `testWidgets(` (expressions en début de ligne) | Domaine, base, sauvegarde, icônes, gestes, apparence, parcours d’actions et de notification | Non |
| Dernier résultat documenté | V4-REF-12, 18 décembre 2026 | 262 réussis, 4 ignorés, 0 échec. Le total 266 correspond au décompte statique. `flutter analyze` : 17 diagnostics préexistants, 0 nouveau | Non |
| Résultat antérieur documenté | V4-REF-10 | 253 réussis, 4 ignorés, 0 échec, avant les tests REF-11 (7) et REF-12 (2) | Non |
| Tests d’intégration | `integration_test/dev17_android_smoke_test.dart`, `dev34_alignment_smoke_test.dart` | REF-10 : le smoke V1 est obsolète par construction et n’a pas été actualisé | Non |
| Qualification appareil | Rapports et `docs/dev-adb.md`, outil `tool/adb_inventory.py` | Motorola moto g24, Android 14, SDK 34, `targetSdk` 36, d’après REF-12 | Non. Aucune commande ADB émise |
| Compilation | APK locaux | 136 fichiers `*.apk` sous `dist/android/` (ignorés par Git). Série v1.0.0 à v1.0.15, release taguée v2.0.0, nombreux APK de mandat jusqu’à `+6195`. L’arbre `build/` contient aussi un APK de debug ; il n’est pas retenu comme artefact de publication | Non recompilé. Empreintes non recalculées |
| Distribution | Tag et APK nommés | Pas de fiche boutique, pas de pipeline `.github/workflows` | — |
| Anomalies | Registre `D09-01` à `D09-35` et réserves `R-nn` | Inspection du 17 décembre sur `5379791`, puis suivis. Groupe B et parcours notification : déclarés corrigés en partie. Restent ouverts notamment `D09-01` à `D09-03`, `D09-10` et suivants non repris, `D09-35`, `Q5`, `X2`, `X3`, réception arrière-plan | Lecture seulement |

### 8.2 Ce que les preuves permettent de dire

Le filet automatisé, **s’il est conforme aux rapports**, couvre des invariants déterministes et des raccords de widgets. `testing.md` exclut explicitement le triple clic au doigt, l’appui de 350 ms, le clavier, le ressenti d’ancrage et les dialogues système.

La qualification sur appareil est réelle dans les rapports de décembre, à des dates et des `versionCode` nommés, sur un seul téléphone de référence. Elle n’est pas une réception du cycle 4.1. L’index indique : réception = décision du propriétaire.

Les 4 tests ignorés sont rattachés par REF-10 au socle historique ARCH-05. Leur liste exacte n’a pas été réouverte ici.

---

## 9. Compétences professionnelles mobilisées

L’auteur Git identifiable est ComeToM3. Les compétences ci-dessous sont celles que le patrimoine démontre comme **travail du dépôt**, sans attribuer chaque ligne à une personne plutôt qu’à un assistant. Limite commune : fenêtre du 13 novembre au 18 décembre 2026 ; pas de second contributeur Git ; pas de rejeu des preuves dynamiques dans cet audit.

| Compétence | Contexte | Réalisation | Résultat observable | Références | Limite de l’affirmation |
|---|---|---|---|---|---|
| 1. Analyse des besoins | Possessions, consommation, achats, intentions | Principes, critères d’utilité, exclusions (pas d’agenda, pas de gestion de projet) | Référentiel et philosophie cohérents avec le découpage en quatre espaces | Philosophy ; `IDN-01`, `IDN-02` | Les besoins sont ceux écrits par le projet, pas une étude utilisateurs externe |
| 2. Conception de produit | Progressivité, espaces autonomes et imbriqués | Quatre entrées légitimes, inventaire partiel accepté | Écrans et règles séparés par espace, relations explicites `REL-*` | Philosophy « Cohérence fonctionnelle » ; UX §2 ter | Certaines relations restent en arbitrage (`OUV-09`) |
| 3. Conception ergonomique | Manipulation directe d’un arbre | Grammaire `TAC`, géométrie, 21 harmonies, stabilité de contexte | Socle `lib/app/tree`, rapports UX, tests de politique gestuelle | `Inventory-UX-Principles.md` ; rapports `v4-ux-*` | La qualité ressentie n’a pas été constatée pendant cet audit. Des écarts visuels sont encore normatifs (`D09-01`, `D09-02`) |
| 4. Développement logiciel | Application complète | Dart/Flutter, Kotlin de rappel, tests | ~41 000 lignes Dart hors généré, 26 fichiers Kotlin, suite de tests | `lib/`, `android/`, `test/` | Maîtrise personnelle et génération assistée non séparables |
| 5. Architecture | Monolithe local à responsabilités nommées | Moteur, schéma, socle d’interaction, pont OS | Frontières décrites et globalement respectées dans l’arborescence | Résumé V1–V4 ; `INV-02` | Fichiers très longs ; duplication résiduelle côté Actions |
| 6. Gestion des données | Hiérarchie contrainte, historique de formats | Schéma 25, payload 1–10, SHA-256 | Contrat de sauvegarde et tests de round-trip présents | `backup_contract.dart` ; `SAU-*` | Tests non relancés |
| 7. Infrastructure | Poste de qualification Android | Procédure ADB, installation cumulative, `versionCode` | Outil `tool/adb_inventory.py`, rapports d’installation | `dev-adb.md` ; REF-11, REF-12 | Un seul appareil documenté. Pas de CI ni de boutique |
| 8. Sécurité et risques | Données personnelles sur le téléphone | Hors ligne, backup Android désactivé, sauvegarde volontaire, permissions minimisées dans les commentaires | Manifeste et codec | Manifeste ; `ReminderCoarseUsageProbe.kt` | Permissions privilégiées réelles. Comportement d’usage non observé ici. Écarts de planification déjà survenus |
| 9. Assurance qualité | Contrats et régressions | Filet, niveaux de preuve, registre | Dernier vert documenté 262/4/0 ; divergences tracées jusqu’à correction ou report | `testing.md` ; registre ; REF-12 | Résultat historique. Quatre tests ignorés. Intégration V1 obsolète |
| 10. Gestion de projet | Cycles V1 à 4.1 | Mandats, arrêt, périmètre, versions | 291 rapports Markdown de cycle, commits séparés par domaine lors des consolidations (messages REF-04) | `rapport-v1` … `rapport-v4` ; règles projet §5 | Équipe d’une seule identité Git. Découpage temporel des commits peu fin |
| 11. Gouvernance des connaissances | Norme distincte du code et des archives | Index, statuts, succession `RET`, annexes | Un lecteur peut savoir quel document fait foi | `docs/INDEX.md` ; référentiel §« Modalités » | L’index daté du 17 décembre ne décrit pas encore REF-11/12 comme commités, ce qui est exact : ils ne le sont pas |
| 12. Recherche | Sélection d’interactions, perception des rappels, V5 | Laboratoires puis portage partiel | Rapports de recherche et commentaires de portage | `rapport-v5/` ; `v4-14-r01-*` ; `ReminderAdaptivePresenter.kt` | Une recherche n’est pas une fonction livrée |
| 13. Amélioration des processus | Dérives de qualification et d’autorité | Isolation des sorties, règles d’ingénierie, point d’entrée unique | `testing.md` §7 ; règles V4-REF-08 ; Copilot recentré | V4-REF-10, REF-10-C1 | Effet sur la durée au-delà de décembre 2026 : non observable |
| 14. Spécifique : intégrité asynchrone mobile | Alarmes, processus arrêté, parcours complémentaires | Requêtes de planification, tests à pouvoir de détection, journal `dumpsys` / logcat cité dans les rapports | Corrections D09-04 à D09-08 déclarées | REF-11, REF-12 | Non commité. Réception propriétaire encore ouverte sur plusieurs points |

---

## 10. Matrice de maturité

Évaluation relative à une application personnelle locale, pas à un service multi-utilisateurs. Pas de note globale.

| Dimension | Niveau | Justification | Preuve |
|---|---|---|---|
| Définition fonctionnelle | **4 — Consolidé** | Référentiel unique, identifiants stables, statuts, dispositions remplacées, contradictions arbitrées ou laissées ouvertes nommément. Le cycle qui doit aligner le code n’est pas clos : le niveau 5 exigerait une définition tenue dans la durée au-delà de cette fenêtre de cinq semaines. | Référentiel permanent ; `INDEX.md` §2 et §6 |
| Réalisation fonctionnelle | **3 — Opérationnel** | Les quatre espaces, la persistance, la sauvegarde, l’apparence et une chaîne de rappels existent et ont des parcours atteints. Des exigences approuvées restent non réalisées et des défauts ouverts sont documentés. | Code `lib/` ; registre ; tag `v2.0.0` |
| Architecture | **3 — Opérationnel** | Découpage moteur / persistance / interaction / OS cohérent et étendu sans réécriture, documenté. Pas de revue d’architecture indépendante rejouée ici. Concentration du moteur et écarts de mutualisation. | Résumé V1–V4 ; arborescence ; `INV-02` |
| Expérience utilisateur | **3 — Opérationnel** | Grammaire et identité chromatique spécifiées, implémentées et couvertes par des rapports de mandat. Écarts de présentation encore dans le produit. Réception tactile non renouvelée par cet audit. | Principes UX ; `CHR-*` ; `TAC-*` ; rapports UX |
| Assurance qualité | **3 — Opérationnel** | Filet de contrats, procédure, registre, qualifications datées sur appareil. Dernier vert non rejoué. Pas de CI. Une partie des preuves physiques reste partielle. | `testing.md` ; REF-09 à REF-12 |
| Sécurité et intégrité | **3 — Opérationnel** | Modèle local, backup système coupé, empreintes de sauvegarde, contraintes SQL. Des écarts majeurs de planification ont existé et sont déclarés corrigés hors commit. Permissions Android privilégiées assumées pour les rappels. | Manifeste ; `backup_codec.dart` ; registre groupe B |
| Documentation | **4 — Consolidé** | Autorité, archives, rapports exploitables sans mémoire de l’auteur, procédures de test et d’appareil. Le niveau 5 supposerait un usage de cette gouvernance au-delà du cycle en cours. | 348 fichiers Markdown sous `docs/` ; index |
| Gestion de projet | **4 — Consolidé** | Mandat, périmètre, version, preuve et arrêt sont des mécanismes répétés de V2 à 4.1, pas une note isolée. Un seul auteur Git : la pratique collégiale n’est pas démontrée. | Règles projet ; série de rapports ; messages de commits REF-04 et REF-10 |
| Distribution ou déploiement | **2 — Partiel** | Construction d’APK, tag 2.0.0, installation cumulative documentée sur un téléphone. Pas de canal public, pas de pipeline, binaires non versionnés. | Tag `v2.0.0` ; `dist/android/` ; `publish_to: none` |
| Maintenabilité et évolutivité | **3 — Opérationnel** | Migrations, formats versionnés, tests de contrat, règles de réutilisation. Fichiers centraux très longs, dettes résiduelles, correctifs courants hors historique. | Schéma 25 ; payload 10 ; `git status` de l’audit |

---

## 11. Indicateurs factuels

Méthode : lecture Git et parcours Python du disque le 18 décembre 2026. Lignes = nombre de sauts de ligne, UTF-8, remplacement des octets illisibles. Périmètre : arbre de travail, donc **y compris** les modifications non commitées. Exclus : `*.g.dart`, `build/`, `.dart_tool/`, dépendances d’outillage. Les indicateurs ne mesurent ni la productivité ni la compétence.

| Indicateur | Valeur | Périmètre et méthode |
|---|---|---|
| Premier commit produit | 2026-11-13 11:17 −05:00 `2832684` | `git log --reverse` sur `main` |
| Dernier commit produit | 2026-12-17 23:00 −05:00 `5cc2f48` | `git log -1` |
| Commits sur `main` | 37 | `git rev-list --count HEAD`. Auteur unique ComeToM3 |
| Commits « Agent host session » | Présents sous `refs/agents/`, exclus du décompte | `git show-ref`. Ce ne sont pas des versions du produit |
| Tag | 1 : `v2.0.0` annoté, 25 novembre 2026 | `git tag -l`, message de tag |
| Branches | `main` ; `experiment/v5-01` (worktree séparé, ancêtre, 0 commit d’avance) | `git worktree list`, `git rev-list --count main..experiment/v5-01` |
| Version manifeste | `2.0.0+6196` | `pubspec.yaml` |
| Schéma SQLite | 25 | `inventory_database.dart` |
| Sauvegarde | format 2, données 10, import minimal 1 | `backup_contract.dart` |
| Dart projet `lib/` | 102 fichiers, 41 015 lignes, hors `*.g.dart` | Généré : 1 fichier, 10 234 lignes |
| Plus gros fichiers Dart | Moteur 3 995 ; dictionnaire d’icônes 3 564 ; écran d’arbre 3 187 ; catalogue d’icônes 1 300 ; surcharges d’icônes 1 071 | Le lexique d’icônes pèse dans le volume |
| Kotlin | 26 fichiers, 4 336 lignes | `android/**/*.kt` |
| Tests | 52 fichiers, 256 `test(`, 10 `testWidgets(` | Regex en début de ligne. 2 fichiers d’intégration en plus (261 lignes) |
| Python d’outillage | 31 fichiers, 10 830 lignes | `tool/` |
| Documentation Markdown | 348 fichiers, 63 171 lignes | `docs/**/*.md` |
| Rapports de cycle | v1 : 38 ; v2 : 45 ; v3 : 44 ; v4 : 135 ; v5 : 29 | Fichiers `*.md` au premier niveau de chaque dossier, y compris REF-11 et REF-12 non suivis |
| Référentiel | 3 112 lignes, 122 titres `### DOMAINE-nn` | `CHR-01` est un titre `##`, non compté dans les 122 |
| Fichiers d’icônes | 1 101 | `assets/icons/`, toutes bibliothèques et notices |
| APK locaux | 136 | `dist/android/**/*.apk`, ignorés par Git |
| CI | 0 workflow | `.github/` ne contient que `copilot-instructions.md` |
| Couverture de code | Non déterminée | Aucun rapport de couverture trouvé comme référence courante |

Résultat de tests **documenté** et non rejoué : 262 réussis, 4 ignorés, 0 échec (18 décembre 2026, V4-REF-12).

---

## 12. Études de cas professionnelles

### Cas A — Référentiel fonctionnel à autorité explicite

- **Contexte.** Plusieurs cycles (V1 à V4) et des centaines de pages de rapports.
- **Problème.** Savoir ce qui est exigé, ce qui est remplacé, ce qui est seulement une archive.
- **Contribution identifiable.** Mise en place d’un point d’entrée normatif, d’un index de statuts et d’une annexe qui confronte la norme au code sans abaisser la norme.
- **Approche.** Identifiants stables, procédure d’actualisation, registres de divergences séparés.
- **Résultat observable.** Un intervenant peut citer `ARB-05` ou `D09-03` et savoir si c’est une exigence, un écart ou une évolution à faire.
- **Compétences.** Analyse des exigences, gouvernance des connaissances, gestion de projet.
- **Preuves.** Référentiel ; `docs/INDEX.md` ; annexe A ; registre D09.
- **Limites.** Lecture de code du 17 décembre pour l’annexe. Arbitrages encore ouverts. Le référentiel n’a pas été relu ligne à ligne dans cet audit.

### Cas B — Socle d’interaction pour quatre espaces

- **Contexte.** Biens, Stock, À acheter et Actions partagent la manipulation d’un arbre et divergent sur les données.
- **Problème.** Éviter quatre applications gestuelles.
- **Contribution identifiable.** Extraction `lib/app/tree/` et règle de mutualisation vérifiée sur les quatre espaces.
- **Approche.** Session, politique de geste, géométrie ; les écrans gardent le métier.
- **Résultat observable.** Modules et tests présents. Le registre montre les endroits où Actions diverge encore.
- **Compétences.** Conception ergonomique, architecture, maîtrise de la complexité.
- **Preuves.** `lib/app/tree/` ; `IDN-03` ; tests `tree_gesture_and_geometry_test.dart`, `tree_interaction_coordinator_test.dart` ; V4-UX-04.
- **Limites.** Qualification du doigt incomplète par nature du filet. Compactage transversal non fait.

### Cas C — Rappels : de l’écart d’intégrité à la qualification sur appareil

- **Contexte.** Une action a un rappel en base et une alarme dans Android. Les deux peuvent se désynchroniser.
- **Problème.** Suppressions et renommages sans replanification ; notification qui n’ouvrait pas la fiche.
- **Contribution identifiable.** Diagnostic par chaîne d’exécution, tests qui échouent sur l’ancien code, correction, installation cumulative, lecture du magasin d’alarmes.
- **Approche.** Le moteur émet `cancelIds` / `reconcileIds`. L’ouverture de fiche existante est réutilisée. Les `PendingIntent` d’activité remplacent un lancement depuis un récepteur.
- **Résultat observable.** Rapports REF-11 et REF-12, code correspondant dans l’arbre de travail, tests ajoutés.
- **Compétences.** Intégrité des données, développement Android, assurance qualité.
- **Preuves.** `inventory_engine.dart` (diff non commité) ; Kotlin reminders ; `notification_consultation_test.dart` ; rapports.
- **Limites.** Non publié dans Git. Cet audit n’a pas rejoué les tests ni regardé le téléphone. Réception arrière-plan et cause historique du 16–17 décembre encore ouvertes dans le rapport.

### Cas D — Sauvegarde versionnée

- **Contexte.** Le fichier doit accepter les inventaires des versions successives et refuser un contenu altéré.
- **Problème.** Compatibilité et intégrité sans backend.
- **Contribution identifiable.** Contrat de format, empreintes, import 1–10, tests d’interruption.
- **Approche.** Séparer cadrage et schéma de données ; plafonds ; journal de restauration.
- **Résultat observable.** Code et tests de `lib/core/backup` et `test/core/backup`.
- **Compétences.** Gestion des données, fiabilité.
- **Preuves.** `backup_contract.dart` ; `SAU-02` ; tests `backup_*`.
- **Limites.** Non exécutés ici. Pas de preuve, dans cet audit, d’un échange de fichier entre deux appareils.

### Cas E — Harmonies et continuité de démarrage

- **Contexte.** L’identité visuelle fait partie du produit, y compris la première image Android et les dialogues natifs.
- **Problème.** Trois technologies dessinent l’écran : thème de lancement, Flutter, activités Kotlin.
- **Contribution identifiable.** Bibliothèque de 21 harmonies, cache de lancement, projection de jetons vers le natif.
- **Approche.** Une source de palette, un miroir, pas une seconde bibliothèque Kotlin.
- **Résultat observable.** `lib/app/appearance/`, tests chromatiques, rapports UX-03, extension REF-12.
- **Compétences.** Conception d’interface, intégration Android.
- **Preuves.** `chromatic_harmony.dart`, `harmony_launch_cache.dart`, `HarmonyLaunchCache.kt`, rapports `v4-ux-03*`.
- **Limites.** Réception visuelle du dialogue nocturne laissée ouverte par REF-12.

---

## 13. Présentation pour le CV

**Inventory — application Android de mémoire matérielle (2026).** Conception et réalisation d’une application locale hors ligne (Flutter, Dart, SQLite/Drift, Kotlin) pour suivre possessions, consommables, besoins et intentions, avec sauvegarde fichier versionnée et rappels système. Exigences tenues dans un référentiel à identifiants stables, distinct du code et des archives. Qualification par tests de contrats et par installations cumulatives sur un appareil de référence. Dépôt : historique Git de 37 commits du 13 novembre au 17 décembre 2026, version étiquetée 2.0.0.

Formulation à n’employer qu’avec les réserves suivantes, si le CV doit rester exact : le cycle de consolidation 4.1 n’est pas réceptionné ; une partie des correctifs de rappels de décembre 2026 n’est pas commitée ; il n’y a pas de distribution publique ni de mesure d’usage au-delà de l’appareil de qualification.

---

## 14. Présentation pour le portfolio

Inventory est un outil personnel : il garde la trace de ce que l’on possède, de ce qui se consomme, de ce qu’il faut acheter et de ce que l’on a l’intention de faire, sans compte en ligne et sans emploi du temps imposé. L’application tourne sur Android. Les données restent sur l’appareil. Un fichier `.invbackup` permet de les emporter ; son format accepte les exports des étapes précédentes du produit et vérifie leur empreinte.

Le travail notable n’est pas seulement l’écran. C’est la façon dont quatre espaces partagent une même manipulation — toucher, maintenir, balayer, replier — tout en gardant des règles métiers différentes, jusque dans les contraintes de la base. C’est aussi une chaîne de rappels qui relie une ligne dans la base à une alarme Android, avec des corrections documentées lorsque ces deux états se séparent. C’est enfin une documentation qui dit ce qui est décidé, ce qui est construit, ce qui diverge et ce qui a été remplacé.

Période visible dans le dépôt : novembre et décembre 2026. Version officielle étiquetée : 2.0.0 (25 novembre 2026). État au 18 décembre 2026 : produit utilisable dans le périmètre livré, cycle de maturation ouvert, preuves de tests et d’appareil citées dans les rapports et non rejouées pour cet audit.

Pièces montrables sans données personnelles : extraits du référentiel (un identifiant et son statut), schéma de responsabilités, contrat de sauvegarde, un test de non-régression, un rapport de mandat qui sépare décision, réalisation et limite. Les rapports de qualification sur téléphone contiennent des identifiants d’appareil et des libellés d’inventaire : les montrer exige une relecture et un accord.

---

## 15. Registre de preuves

| Identifiant | Compétence ou réalisation | Nature de la preuve | Référence exacte | État de validation | Restriction de diffusion |
|---|---|---|---|---|---|
| P-01 | Identité du produit | Manifeste et paquet | `pubspec.yaml` ; `android/app/build.gradle.kts` ; `AndroidManifest.xml` | Lu le 18 déc. 2026 | Aucune donnée personnelle dans ces fichiers |
| P-02 | Finalité | Document directeur | `docs/inventory-documents-directeurs/Inventory-Philosophy.md` | Document permanent | Diffusable comme texte de conception |
| P-03 | Exigences | Référentiel | `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` | Norme active ; annexe A = lecture de code du 17 déc. 2026 | Diffusable. Ne pas le présenter comme un rapport de tests |
| P-04 | Autorité documentaire | Index | `docs/INDEX.md` (en-tête 17 déc. 2026, avec ajouts non commités jusqu’à REF-12) | Lu ; le fichier est modifié dans l’arbre de travail | Diffusable |
| P-05 | Historique | Git | `main` `5cc2f48` ; tag `v2.0.0` ; 37 commits | Constaté par `git log` | Messages de commits diffusables. Ne pas compter les refs `refs/agents` comme des versions |
| P-06 | Livraison 2.0.0 | Tag annoté | Tag `v2.0.0`, commit `069693d`, 25 nov. 2026 | Message de tag lu. APK non recalculé | Le binaire est local, ignoré par Git |
| P-07 | Modèle et moteur | Code | `lib/core/database/inventory_database.dart` ; `lib/core/domain/inventory_engine.dart` | Lu en tête et par recherches. Le moteur contient un diff non commité | Extraire un fragment court. Pas de base utilisateur dans le source |
| P-08 | Sauvegarde | Contrat et tests | `lib/core/backup/backup_contract.dart` ; `test/core/backup/` | Code lu. Tests non exécutés | Diffusable |
| P-09 | Interaction | Code et tests | `lib/app/tree/` ; `test/app/tree/` | Présence constatée | Diffusable |
| P-10 | Apparence | Code et rapports | `lib/app/appearance/` ; `docs/rapport-v4/v4-ux-03-unification-identite-chromatique.md` et correctifs C1–C4 | Rapports historiques | Captures d’annexes : vérifier qu’elles ne montrent pas de données personnelles avant diffusion |
| P-11 | Filet de tests | Inventaire et résultat déclaré | `test/**/*_test.dart` ; `docs/testing.md` ; §8–9 de `docs/rapport-v4/v4-ref-12-consultation-interaction-notifications.md` | Décompte statique 266 déclarations. Résultat 262/4/0 non rejoué | Le rapport REF-12 cite un libellé d’inventaire personnel : ne pas le recopier |
| P-12 | Qualification appareil | Rapports | `docs/rapport-v4/v4-ref-09-c1-complement-qualification-physique-etat-initial.md` ; `v4-ref-11-integrite-continuite-planification-rappels.md` ; `v4-ref-12-consultation-interaction-notifications.md` | Déclarations datées. Appareil non contacté par cet audit | **Diffusion restreinte** : identifiant d’appareil, horodatages, libellés d’inventaire |
| P-13 | Divergences | Registre | `docs/rapport-v4/_v4-ref-09/registre-divergences.md` | Lu, y compris suivis REF-10 à REF-12 (fichier modifié, non commité) | Même restriction que P-12 pour les passages qui citent l’inventaire du téléphone |
| P-14 | Procédure Android | Procédure et outil | `docs/dev-adb.md` ; `tool/adb_inventory.py` | Lus en partie. Non exécutés | Ne pas y joindre de code d’appairage Wi-Fi |
| P-15 | APK historiques | Binaires locaux | `dist/android/` (136 APK, gitignore) | Présence constatée. Empreintes non recalculées | Binaires de travail. Ne pas publier sans vérifier qu’aucune base n’y est embarquée. Le tag V2 nomme un APK et un SHA-256 |
| P-16 | Ressources tierces | Notices | `assets/spelling/NOTICE.txt` ; `assets/icons/NOTICE.txt` | NOTICE français lue en tête | Redistribution soumise aux licences citées (MPL pour le dictionnaire français Grammalecte / Dicollecte) |
| P-17 | Règles d’ingénierie | Règles de travail | `.cursor/rules/inventory-engineering.mdc` ; `.cursor/rules/inventory-project.mdc` | Appliquées comme règles du dépôt | Diffusables comme méthode. Elles ne sont pas une norme produit |
| P-18 | Recherche non livrée | Archives | `docs/rapport-v5/` (29 Markdown) ; `docs/Inventory-V5-Blueprint.md` | Présence constatée. Contenu non audité en détail | À étiqueter « recherche », jamais « fonction livrée » |
| P-19 | État non publié | Statut Git | `git status` du 18 déc. 2026 : correctifs rappels, tests, INDEX, registre, rapports REF-11 et REF-12 | Constaté avant la rédaction de ce rapport | Indiquer « non commité » dans toute présentation |

Pièces aptes à une extraction ultérieure : une entrée du référentiel avec son statut ; le commentaire de versions dans `backup_contract.dart` ; un test de `reminders_engine_test.dart` ou `notification_consultation_test.dart` montrant le comportement attendu ; le tableau de suivi du registre (sans les libellés personnels) ; le message du tag `v2.0.0`.

---

## 16. Limites et informations à compléter

- La suite `flutter test` et `flutter analyze` n’ont pas été exécutées. Le chiffre 262/4/0 est une déclaration du 18 décembre 2026.
- L’appareil de qualification n’a pas été contacté. Les `versionCode` 14199, 14200 et 14201, le `firstInstallTime` et les observations de notification sont documentaires.
- L’annexe A et le registre initial sont une inspection de code, assumée comme telle par leurs auteurs.
- Le worktree `Inventory-v5-01` n’a pas été lu.
- `build/` et les APK n’ont pas été ouverts ni empreintés à nouveau.
- La couverture de tests n’est pas connue.
- Aucune mesure d’usage hors qualification (nombre de personnes, durée d’usage quotidien) n’existe dans le dépôt.
- La part humaine et la part d’assistant dans le code ne sont pas traçables.
- Des arbitrages produit restent ouverts (`OUV-*`, `Q5`, `Q6`, `X2`, `X3`). Les présenter comme tranchés serait inexact.
- `docs/INDEX.md` n’a pas été mis à jour pour citer le présent audit : le mandat d’audit n’autorisait qu’un livrable, ce rapport.
- Le numéro `v4-ref-13` est un classement de fichier. Si le propriétaire réserve cette séquence à un mandat produit, le fichier peut être renommé sans changer son contenu.

Informations qui compléteraient le dossier, si elles sont produites plus tard par une décision séparée : rejeu de la suite de tests sur le commit ou sur l’arbre courant, avec date ; réception écrite du propriétaire sur le cycle 4.1 ; commit ou identification stable des correctifs REF-11/12 ; confirmation que les APK de `dist/` ne contiennent pas de base personnelle.

---

## 17. Verdict

**Complétude de l’audit.** Suffisante pour identifier le produit, ses réalisations, ses pratiques et ses preuves, au niveau documentaire et statique. Insuffisante pour confirmer, le 18 décembre 2026, le dernier vert de tests ou l’état réel du téléphone.

**État observable du projet.** Application Android locale fonctionnellement avancée, version manifeste `2.0.0+6196`, schéma 25, cycle de maturation 4.1 ouvert et non réceptionné. Dernière publication Git le 17 décembre 2026. Correctifs de rappels des 17 et 18 décembre présents seulement dans l’arbre de travail.

**Fiabilité.** Élevée pour l’existence des fichiers, l’historique `main`, les versions de schéma et de sauvegarde, et le contenu des normes. Moyenne pour les comportements d’appareil et les résultats de tests, qui reposent sur des rapports datés et non rejoués. Les écarts ouverts sont mieux documentés que dans beaucoup de dépôts de cette taille : le registre dit ce qui n’est pas tenu.

**Réalisations les mieux documentées pour un dossier professionnel.**

1. Le référentiel fonctionnel et la séparation norme / code / archive.
2. Le socle d’interaction arborescente et ses limites de mutualisation, elles-mêmes écrites.
3. La sauvegarde `.invbackup` versionnée.
4. La chaîne de rappels et la qualification ciblée de décembre 2026, à condition de dire qu’elle n’est pas commitée.
5. L’identité chromatique et la continuité de démarrage.

**Vérifications restantes.** Exécuter la suite de tests. Lire le `versionCode` installé si une qualification future est autorisée. Faire réceptionner les parcours de notification encore ouverts. Trancher ou reporter explicitement les arbitrages. Décider du sort Git des modifications REF-11 et REF-12.

**Intégrité de l’intervention.** Aucun commit, tag, branche, push, installation ou modification du code, des tests existants et des configurations. Le seul ajout est ce rapport. L’arbre de travail contenait déjà, avant l’audit, les modifications listées en P-19 ; elles n’ont pas été altérées pour les besoins de ce document.

**Arrêt.** L’audit s’arrête à la livraison de ce rapport.
