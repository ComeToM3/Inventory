# Inventory V3 — Référence de développement

> **Statut documentaire (V4-REF-07) : Partiellement obsolète — référence historique de clôture V3.**  
> **Point d’entrée normatif courant :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` (consolidé V4-REF-06-C2) et `docs/INDEX.md`.  
> **Dispositions remplacées depuis V3 (corps conservé tel quel) :** 4 niveaux Stock → 5 niveaux (`STO-01`, `RET-12`) ; compteurs en sous-ligne → compteurs sur titre (`ARB-07`, `ARB-18`) ; création rapide élargie aux trois espaces + sœur Actions (`TAC-11`, `ACT-04`). Les acquis V3 non remplacés sont consolidés dans le référentiel permanent.

**Version document :** 3.1.0 — 4 décembre 2026 (V3-FINAL-02)  
**Statut :** **référence V3 courante** — cycle documentaire V3 clôturable sous réserves documentées.  
**Nature :** référence fonctionnelle et organisationnelle des acquis V3. Ne constitue ni certification exhaustive ni déclaration d’achèvement du produit.  
**Référence applicative :** `2.0.0+4098` · Motorola **6098** · schéma SQLite **18** · sauvegarde format **2** / données **4**  
**Réception globale :** V3-FINAL-01 — favorable sous réserves (`docs/rapport-v3/v3-final-01-reception-globale-acquis.md`)  
**Socle de tests :** `docs/testing.md` · +112 réussis · ~4 ignorés · 0 échec  
**Départ V2 :** tag `v2.0.0` · commit `069693da02959a6af08f96ea6e6365aca09ed5ee`  
**Suite :** orientations V4 dans `docs/invetory-v4.md` (distinctes ; non implémentées)

Ce document est la **référence V3 à consulter en premier** pour l’état courant. Les rapports de mandat dans `docs/rapport-v3/` conservent la mémoire des travaux ; ils ne remplacent pas cette référence lorsqu’ils sont dépassés. L’annexe (plan directeur du 25 novembre 2026) reste historique.

---

## A. Autorité documentaire

| Rôle | Documents | Autorité |
|---|---|---|
| Principes permanents | `.cursor/rules/inventory-engineering.mdc` | Transversal — non modifié ici |
| Finalité / UX / onboarding / fondements | `docs/inventory-documents-directeurs/*` | Directeurs permanents |
| **Référence V3 courante** | **Ce fichier** | Capacités et limites V3 retenues |
| Socle de non-régression | `docs/testing.md` | Contrats de tests |
| Orientations futures | `docs/invetory-v4.md` | Blueprint V4 — pas une référence d’implémentation V3 |
| Mémoire des mandats | `docs/rapport-v3/*.md` | Historique ; une date / un mandat ≠ référence actuelle |
| Clôture V2 | `docs/Inventory-v2.md`, `docs/rapport-v2/*` | Historique V2 |
| Blueprint / essential V1 | `docs/blueprint.md`, `docs/essential-doc.md` | **Historiques** — ne pas les traiter comme référence V3 |

En cas de divergence : décision utilisateur explicite > référence V3 courante > rapport de mandat le plus récent applicable > code (implémentation, pas exigence automatique).

---

## B. Finalité et trois espaces

Inventory aide à savoir ce que l’on possède, où cela se trouve, et à gérer progressivement stock et besoins d’achat, hors ligne, sans compte.

| Espace | Responsabilité |
|---|---|
| **Biens** | Possessions, emplacements, contenants, valorisation, objectifs, retrait / historique |
| **Stock** | Produits consommables, niveaux (1 / 3/4 / 2/4 / 1/4 / 0), identité produit |
| **À acheter** | Besoins, acquisition vers Biens ou Stock, abandon, historique d’événements |

Les différences métier entre espaces sont intentionnelles.

---

## C. Capacités retenues (état courant)

Légende : **I** = implémenté · **R** = réception utilisateur favorable (6098 / parcours concernés) · **T** = protégé par le socle automatisé · **P** = reporté · **O** = orientation non approuvée pour implémentation

| Domaine | État | Notes |
|---|---|---|
| Arborescence trois espaces, racines permanentes | I · R · T | Schéma 18 |
| Création rapide et complète | I · R · T | Mécanismes distincts, même entité |
| Renommage / déplacement / organisation | I · R · T | Réserve : rename modifié non protégé comme brouillon create |
| Sous-ligne d’information + crayon | I · R | Contrats STAB / ARCH-03 ; tests coordinateur |
| Balayages contextuels (matrice par espace/type) | I · R · T (politique) | Preuve tactile ≠ seule matrice |
| Valorisation financière / sentimentale exclusive | I · T | Agrégations moteur |
| Objectifs Aucun / Vendre / Donner / Réparer | I · T | Distincts du retrait |
| Miniatures photo / icônes auto & manuelles | I · T (icônes) | Résolveur + `icon_key` |
| Orthographe d’affichage (titre stocké inchangé) | I | Hypothèse A |
| Stock / À acheter / acquisition | I · T | Parcours UI métier non tous rejoués en FINAL-01 |
| Recherche / historique / paramètres | I | Recherche UI non intégralement démontrée FINAL-01 |
| Sauvegarde `.invbackup` (moteur) | I · T | Format 2 / données 4 |
| Parcours SAF Android réel | I | **Non rejoué** FINAL-01 — réserve avant distribution |
| Portage Windows | P | Ambition conservée, non livrée |
| Synchronisation multi-appareils | P / O | Hors V3 active |
| Espace Actions / rappels V4 | O | `invetory-v4.md` uniquement |

---

## D. Grammaire interactionnelle (retenue)

Références : ARCH-03 (`lib/app/tree/`), STAB-01, réception 6098.

| Interaction | Rôle typique (Biens ; variantes selon espace/type) |
|---|---|
| Clic simple | Expansion / sélection de contexte |
| Appui moyen (~350 ms) | Sous-ligne d’information (crayon même sans info complémentaire) |
| Triple clic | Création rapide (éligibilité Biens) |
| Appui long (~850 ms) | Déplacement (drag) — touchSlop isolé du balayage |
| Balayage L→R / R→L | Actions contextuelles selon `TreeGesturePolicy` |
| Tap valorisation | Édition inline financière (cœurs → fiche) |

États transitoires coordonnés par `TreeInteractionCoordinator` / `TreeInteractionSession`. Géométrie : `TreeGeometryPolicy` (hold d’ancrage, pas de pixels figés).

---

## E. Architecture et technologies (pointeurs)

| Couche | Emplacement | Rôle |
|---|---|---|
| Présentation arbre | `lib/app/inventory_tree_screen.dart` | Rendu, scroll, branchement UI |
| Interaction arbre | `lib/app/tree/*` | Politiques, session, coordinateur |
| Contrôleur | `lib/app/inventory_tree_controller.dart` | Orchestration UI ↔ moteur |
| Métier | `lib/core/domain/inventory_engine.dart` | Source des règles |
| Modèles / racines | `inventory_models.dart`, `permanent_roots.dart` | Contrats métier |
| Persistance | `lib/core/database/` (Drift, **schéma 18**) | SQLite local |
| Sauvegarde | `lib/core/backup/` | Codec, export, restore, recovery |
| Icônes | `lib/core/icons/` | Dictionnaire, catalogue, résolveur |
| Médias | `lib/core/media/` | Photos WebP, documents |
| Pont Android SAF | `MainActivity` / document store | Hors portable Windows |

Détail des décisions d’assainissement et Option C : `v3-arch-02`, `v3-arch-03`, `v3-arch-04*` (rapports historiques applicables).

**Environnements :** Android ARM64 (référence Motorola) ; émulateur pour données isolées ; host pour `flutter test` / `analyze`. ADB : `docs/dev-adb.md`.

---

## F. Persistance et sauvegarde

| Élément | Valeur courante |
|---|---|
| SQLite / Drift | Schéma **18** — reconstruction propre si `onUpgrade` (décision ARCH-04-C2) |
| Structures retirées | `categories`, `node_categories`, `show_advanced`, `description` (nœud), etc. |
| Racines | Permanentes goods / stock / to_buy (`Inventaire`) |
| `.invbackup` | Format **2**, données **4** ; lecture formats historiques pris en charge |
| Continuité distribuée | Distincte de la reconstruction propre de développement — **ouverte** |

---

## G. Registre des réserves V3 (ouvertes)

| Réserve | Nature | Impact actuel | Réouverture si… | Avant distribution |
|---|---|---|---|---|
| Rename modifié non protégé comme brouillon create | Comportement documenté | Faible | Exigence produit explicite | Non bloquant |
| Gestes : couverture auto partielle | Limite de preuve | Faible | Régression tactile signalée | Réception ciblée utile |
| Géométrie surtout politique | Limite de preuve | Faible | Ancrage cassé en usage | Observation appareil |
| 4 tests ignorés (ARCH-05) | Lacune suite | Faible | Réécriture widget justifiée | Non bloquant |
| SAF réel non rejoué FINAL-01 | Limite de preuve | Moyen | Préparation release / données irremplaçables | **Oui — vérifier** |
| Recherche UI non intégrale FINAL-01 | Limite de preuve | Faible | Anomalie recherche | Selon usage |
| Opérations métier UI non toutes rejouées | Limite de preuve | Faible | Parcours critique cassé | Ciblé |
| Premier lancement parfois long | Historique C2 ; non bloquant emu FINAL-01 | Faible | Spinner bloquant reproduit | Surveiller |
| MàJ distribuées vs rebuild dev | Gouvernance | Moyen long terme | Première politique de mise à jour | **Décider** |

---

## H. Windows et synchronisation

- **Acquis :** Android local hors ligne.  
- **Windows :** reporté (F09) — pas livré, pas abandonné.  
- **Transfert :** ambition via `.invbackup` commun (F10) lorsque Windows existera.  
- **Synchronisation réseau / familiale :** hors V3 active ; éventuel futur distinct.  
L’établissement de cette référence Android **ne clôt pas** les ambitions multiplateformes.

---

## I. Transition vers V4

Partir de cette référence et des documents directeurs. Réutiliser : trois espaces, moteur, arbre Option C, schéma 18, sauvegarde 2/4, socle de tests.

V4 (`invetory-v4.md`) : référence courante **V4-00-C1** (Actions, rappels transversaux, Stock V3 conservé) — en attente de réception ; aucune implémentation autorisée tant qu’un mandat de réalisation n’est pas ouvert. Le rapport V4-00 est historique.

---

## Annexe — Plan directeur d’origine (25 novembre 2026)

Les sections suivantes conservent le plan directeur historique. De nombreux libellés « en attente de validation », références schéma **15**, ou jalons partiels y sont **dépassés** par les sections A–I et par les rapports ARCH / FINAL. Ne pas les utiliser comme état courant sans recoupement.

**Référence de départ V2 et rapports d’époque :** `docs/rapport-v3/v3-00-plan-directeur.md`, `v3-01-…`, `v3-02-…`, `v3-03-a-…`, `v3-05-a-…`.

---

## 1. Vision et origine

Inventory vient d’une démarche personnelle de minimalisme, d’organisation matérielle et de liberté de mouvement (vie en van, camping, mobilité résidentielle).

Le problème n’est pas de cataloguer exhaustivement des possessions. Il est de savoir ce que l’on possède, où cela se trouve, et de donner à chaque objet un emplacement logique durable. L’inventaire doit réduire la charge mentale, faciliter départs et déménagements, préparer des ensembles de matériel, éviter les achats inutiles, et permettre d’entretenir, réutiliser, vendre ou donner.

La dimension patrimoniale s’y ajoute : documenter le patrimoine matériel au fil de la vie, et le rendre compréhensible lors d’un déménagement, d’une séparation ou d’une succession. L’inventaire reste déclaratif. Il n’est ni une preuve juridique de propriété ni une expertise financière.

## 2. Philosophie et objectifs V3

**Ambition :** rendre l’inventorisation presque aussi naturelle que le rangement physique d’un objet.

Un inventaire partiel, enrichi progressivement et réellement utilisé, est préférable à un inventaire exhaustif abandonné.

Principes : sobriété fonctionnelle, densité informationnelle, manipulation directe, charge cognitive réduite, constitution progressive des données, autonomie, hors ligne, accessibilité financière, vie privée, absence de complexité artificielle.

V3 prolonge V2. Ce n’est pas une reconstruction.

| Version | Apport |
|---|---|
| V1 | Identifier les possessions et leurs emplacements. |
| V2 | Gérer les possessions, les ressources consommables et les besoins d’achat. |
| V3 | Réduire l’effort pour constituer, consulter, comprendre et maintenir cet inventaire, et le rendre disponible sur Windows tout en conservant Android. |

Les trois espaces demeurent, avec leurs responsabilités actuelles :

- **Biens** — ce que l’utilisateur possède.
- **Stock** — ce que l’utilisateur consomme.
- **À acheter** — ce dont l’utilisateur a besoin.

Aucun travail spécifique à Stock ou À acheter n’est ouvert sans besoin démontré. Une évolution du mécanisme de nom partagé (section 5, V3-F07) n’est pas un nouveau parcours Stock.

## 3. Référence officielle V2

Clôture le 25 novembre 2026. Sources : `docs/Inventory-v2.md`, `docs/rapport-v2/notes-version-2.0.0.md`, `docs/rapport-v2/m5-4-livraison-officielle-cloture-v2.md`, `docs/rapport-v2/m5-5-cloture-git-v2.md`.

| Élément | Valeur |
|---|---|
| Version | `2.0.0` (`pubspec.yaml` : `2.0.0+4051`) |
| Tag Git | `v2.0.0` |
| Commit | `069693da02959a6af08f96ea6e6365aca09ed5ee` |
| versionCode Android arm64 | `6051` (`2000 + 4051`) |
| ApplicationId | `io.github.cometom3.inventory` |
| Plateforme livrée | Android ARM64 (minSdk 24, targetSdk 36) |
| Persistance | Flutter/Dart, Drift, SQLite, schéma **15** |
| Sauvegarde V2 | `.invbackup`, format **2**, données **3** |
| Artefact | `dist/android/Inventory-v2.0.0-arm64-release-vc6051.apk` |

Réserves de réception V2 acceptées et non rejouées en clôture (acquisition complète, export/restauration bout-en-bout, caméra, documents, glisser-déposer au doigt). Elles ne deviennent pas des travaux V3. Les reprendre n’est pas un prérequis du plan.

Depuis V3-02, l’export produit le format physique **2** et le schéma de données **4**. Le JSON reste celui du schéma 3. V3 lit encore les schémas 1, 2 et 3. Le schéma SQLite reste **15**.

## 4. Périmètre fonctionnel

V3 couvre dix exigences validées, V3-F01 à V3-F10, plus deux clarifications qui ne créent pas de capacité nouvelle :

- le sens de la valorisation exclusive déjà livrée ;
- le modèle d’usage individuel déjà livré (pas de comptes).

L’arborescence devient progressivement le principal espace opérationnel des possessions. Les formulaires complets restent. Les gestes ne deviennent pas le seul mode d’interaction.

## 5. Exigences V3-F01 à V3-F10

Légende de nature : **déjà présent** · **extension** · **adaptation** · **capacité nouvelle** · **hypothèse de faisabilité**.

### V3-F01 — Création rapide dans l’arborescence

**Nature :** extension du parcours de création Biens.  
**Validé :** créer un bien depuis l’arborescence en ne saisissant que le nom. L’emplacement est celui du contexte. Réutiliser les défauts et règles existants. Permettre d’inventorier sans interrompre un rangement physique.

**V3-03-A-C2, en attente de validation visuelle :** le `+` conserve le parcours complet V2. Appui simple : navigation (emplacements et biens contenants). Appui moyennement prolongé : détails d’un bien. Appui très prolongé : organisation. Triple appui Biens : création rapide (sous-emplacement ou bien frère). La touche Suivant crée un seul élément et laisse le champ prêt. Le bien contenant n’a pas de destination rapide. Stock et À acheter n’ont pas de création rapide.

### V3-F02 — Conservation de la création complète

**Nature :** déjà présent, complété par le choix entre deux parcours.  
**Validé :** le formulaire actuel reste. Création rapide et création complète produisent la même entité. Aucune distinction persistante « bien rapide / bien complet ». Les champs facultatifs se complètent plus tard. Le `+` et le menu Ajouter ouvrent le formulaire complet, sans étape ajoutée par rapport à V2. Cette disposition reste à valider visuellement.

Le formulaire est `InventoryCreationScreen`. Les défauts moteur (quantité 1, objectif Aucun, valorisation non renseignée) sont ceux qu’un enregistrement minimal produit déjà.

### V3-F03 — Actions rapides dans l’arborescence

**Nature :** capacité nouvelle d’interaction, sur des opérations déjà présentes.  
**Validé :** révéler des actions contextuelles sans ouvrir la fiche pour les opérations courantes. Actions envisagées : modifier l’objectif, retirer le bien. Réutiliser le métier existant. Conserver le défilement vertical, l’expansion des branches, l’expansion indépendante des détails, le réordonnancement par appui prolongé, et les confirmations des opérations sensibles. Direction, amplitude et présentation des gestes ne sont pas validées. Windows doit offrir un accès équivalent sans geste tactile.

**V3-03-B, en attente de validation visuelle :** sur un bien Biens, un balayage vers la gauche révèle Vendre, Donner, Réparer et Aucun. Un balayage vers la droite révèle le retrait, qui ouvre les dialogues existants (motif puis confirmation). Une seule ligne ouverte à la fois. Le balayage d’espace est bloqué pendant l’action de ligne. Stock et À acheter n’ont pas ces actions.

**V3-06-I (consolidé) :** composant unique `_TreeSwipeRow`. Gauche → droite : Renommer (+ Retirer si bien/contenant Biens) + Supprimer, pour emplacements et items des trois espaces (hors racines). Droite → gauche : objectifs Biens ; Acheter / Abandonner pour les besoins. Renommage rapide via `_QuickAddRow` (nom brut, pas de recreate). Valorisation financière rapide Biens par tap sur la colonne prix (cœurs : fiche). Emplacement Biens → bien-contenant depuis la fiche (`convertLocationToItemContainer`, même id, descendants conservés). Acquisition : la destination affichée est commitée sans défilement préalable (`InventoryParentField` sync) ; création de position réutilise le parcours fiche. Voir `docs/rapport-v3/v3-06-i-consolidation-fonctionnelle.md`.

Le retrait passe par `InventoryEngine.withdrawItem` et `WithdrawalReason` (perte, don, bris, vente). L’objectif se met à jour via `updateItemObjective` / `updateAndOptionallyMove`. L’objectif Donner et le motif de retrait « don » restent deux faits distincts.

### V3-F04 — Objectif Donner

**Nature :** extension de l’énumération existante.  
**Validé :** objectifs exclusifs : Aucun, Vendre, Donner, Réparer. Un seul à la fois. Choisir un objectif ne sort pas le bien de l’inventaire. Pas de moteur de tâches.

**Dépôt :** `ItemObjective` = `none`, `sell`, `repair` (`inventory_models.dart`). Colonne `nodes.objective` texte, défaut `none`, **sans contrainte CHECK sur les valeurs**. Libellés dans `app_strings.dart`. Pastilles exclusives dans le formulaire Biens, générées depuis `ItemObjective.values`. L’arbre n’affiche le libellé que pour Vendre et Réparer (`InventoryInlineSheet`). Le retrait « don » existe déjà : `WithdrawalReason.donation`, réservé au statut `withdrawn`.

`donate` est ajouté à `ItemObjective`, dans le champ existant, sans migration. Les pastilles et le libellé d’arbre suivent la liste existante : Aucun, Vendre, Donner, Réparer. L’objectif ne retire pas le bien. Le retrait pour don reste distinct. L’export reste au format 2 / données 4.

### V3-F05 — Miniatures photographiques dans l’arborescence

**Nature :** capacité nouvelle de présentation, sur un fichier déjà stocké.  
**Validé :** si une photo principale existe, l’afficher en miniature à la place de l’icône. Même ordre de grandeur que l’emplacement actuel de l’icône. Ne pas augmenter la hauteur des lignes. Ne pas rogner inutilement le titre. Sans photo, conserver l’icône automatique ou manuelle. Reconnaissance rapide, pas une galerie.

**V3-03-B, en attente de validation visuelle :** `InventoryNodeLeading` affiche la photo principale dans le créneau 22×22, via `Image.file` avec `cacheWidth` / `cacheHeight` adaptés au DPR. Sans photo ou fichier invalide : icône habituelle. Pas de second fichier. Le détail replié conserve son indicateur « photo ».

### V3-F06 — Optimisation renforcée des photographies

**Nature :** adaptation du traitement existant. Paramètres **retenus** en V3-02.  
**Validé :** une seule version optimisée. WebP, côté long maximal **320** pixels, qualité **80**, proportions conservées, sans agrandir une image déjà plus petite. Les photos déjà enregistrées restent intactes. Un remplacement volontaire suit les paramètres V3. Les documents justificatifs restent hors de ce traitement.

**Dépôt :** `GoodsPhotoStore.maxLongSide` est **320**, qualité WebP **80**, EXIF retiré, un fichier `photos/<uuid>.webp`. V3-03-B corrige le passage à `flutter_image_compress` : les dimensions cibles respectent le côté long 320 (un carré 320×320 laissait le grand côté trop grand). `GoodsDocumentStore` reste une copie fidèle. Pas de migration photographique. Mesure native sur AVD `Inventory_Moto_G24_API34` : 160×320 / 320×180 / 320×320 / 120×80. Confirmation Motorola à la reconnexion.

### V3-F07 — Correction intelligente multilingue des titres

**Nature :** capacité intégrée en V3-03-C. Hors ligne, affichage seulement.

**V3-03-C :** `TitleOrthography` charge des stems Hunspell fr/en/es embarqués. Correction uniquement si une seule graphie accentuée ou à distance 1 est plausible. Puis normalisation typographique V3-02. `inventoryDisplayName` reste le seul point de présentation. En cas de doute, le mot saisi est conservé.

`InventoryName.normalizeForStorage` ne fait que trim, refus du vide et plafond de 80 caractères. Il n’écrit jamais la forme corrigée.

### V3-F08 — Conservation du titre original

**Nature :** contrat retenu. Hypothèse A. L’hypothèse B est écartée.

`nodes.name` est le texte saisi. Pas de seconde colonne, pas de titre corrigé persisté, pas de cache en base. Les titres déjà enregistrés par V2 ne sont pas réécrits : leur forme actuelle est l’original disponible.

Exemple : `sac de campig MSR` est stocké tel quel et s’affiche `Sac De Camping MSR`. La fiche de modification retrouve `sac de campig MSR`. Une modification de quantité, de valorisation ou d’emplacement ne réécrit pas le titre.

La recherche interroge `n.name` et, en complément, la forme affichée corrigée. Le résolveur d’icônes continue de lire le texte enregistré.

### V3-F09 — Disponibilité Windows autonome

**Nature :** adaptation reportée à une phase ultérieure. Aucun travail Windows dans V3-03-A.  
**Validé, plus tard :** Android conservé, Windows ajouté. Même projet Flutter, mêmes règles, même modèle, mêmes composants lorsque l’interaction le permet. Les deux installations sont autonomes et hors ligne. Pas de copie littérale du tactile sur un ordinateur. Pas de seconde application métier.

**Dépendances et ponts réellement Android-centrés dans le dépôt :**

| Zone | Constat |
|---|---|
| Sauvegarde / restauration UI | `AndroidDocumentStore` + canal `io.github.cometom3.inventory/documents` implémenté dans `MainActivity.kt` (SAF). `backup_export_controller.dart` et `backup_restore_controller.dart` passent par ce pont. |
| Documents | `file_picker` pour choisir, `open_filex` pour ouvrir. Le verrou de dépendances contient déjà `windows_file_picker` (transitif). Cela n’atteste pas un parcours Windows testé. |
| Photos | `image_picker` (caméra / galerie) et `flutter_image_compress` (WebP). Le support Windows de ces plugins n’a pas été vérifié dans ce mandat. |
| Fichiers privés | `getApplicationSupportDirectory` (`path_provider`) pour la base, `photos/` et `documents/`. API présente des deux côtés ; chemins concrets à vérifier. |
| Base | `drift` / `drift_flutter`, ouvert dans le répertoire d’assistance. Aucun `Platform.isAndroid` dans `lib/`. |
| Gestes | appui long, glisser-déposer, balayage d’espace, futur balayage de ligne. |

Aucun dossier `windows/` n’est à créer pendant V3-00. Aucune configuration de compilation ne change ici.

### V3-F10 — Compatibilité des sauvegardes Android et Windows

**Nature :** extension du mécanisme existant. Pas un nouveau format par défaut.  
**Validé :** transfert manuel d’un inventaire par `.invbackup`. Installations indépendantes. La restauration n’est pas une synchronisation. Pas de fusion, de conflits, de réplication, de serveur, de compte. Toute évolution de format doit rester justifiée et doit permettre de récupérer un inventaire V2.

**Dépôt depuis V3-02 :** format physique 2, export au schéma de données **4**, même JSON que le schéma 3. Import des formats 1 à 2 et des données 1 à 4. Une version supérieure est refusée dans l’en-tête, avant modification de SQLite et des médias actifs. Le binaire V2, plafonné à 3, refuse ainsi une archive V3 avant restauration. Médias embarqués, chemins relatifs, SHA-256 et journal inchangés. Le dialogue de fichier SAF reste le point non portable ; il relève du portage Windows, reporté.

## 6. Règles métier conservées

Inchangées, et non à « préparer » pour un usage ultérieur exclu :

- Trois espaces, hiérarchies indépendantes, pas de déplacement direct entre espaces.
- Racine permanente, ordre manuel des frères, interdiction des cycles.
- Quantité entière des biens, défaut 1.
- Valorisation **exclusive** : montant financier **ou** cœurs (1 à 5), jamais les deux. Le montant est une estimation manuelle de revente actuelle, saisie par l’utilisateur. Ce n’est pas le prix d’achat, le coût de remplacement, une valeur comptable ni un prix de marché. Le prix payé existe déjà comme champ facultatif (`purchasePriceCents`), distinct de la valorisation. Il reste facultatif. Pas de date d’estimation, d’historique de réévaluation, de dépréciation, ni de recherche de prix.
- Objectif ≠ retrait. Le retrait conserve son motif et son historique.
- Stock : niveaux 1 / 3/4 / 2/4 / 1/4 / 0 (stockage 4 / 3 / 2 / 1 / 0), quantité de référence facultative.
- À acheter : quantité souhaitée, prix cible, acquisitions et abandons.
- Une photo principale ; documents à part, non recompressés.
- Icône manuelle prioritaire sur l’icône automatique. Pas d’icône IA.
- Sauvegarde locale versionnée, restauration vérifiée, pas de destruction préalable des données actives.
- Hors ligne, sans compte.

La clarification de la valorisation ne demande aucun développement.

## 7. Exclusions explicites

Hors V3, et sans structure préparatoire :

- Comptes, authentification, profils, propriétaires, quotes-parts, patrimoine commun calculé, permissions, collaboration.
- Synchronisation familiale, synchronisation Android/Windows, fusion d’inventaires.
- Serveur obligatoire, sauvegarde cloud automatique, abonnement, publicité, restriction commerciale dans le fonctionnel.
- Dépréciation automatique, estimation automatique des prix.
- Reconnaissance d’objets par intelligence artificielle.
- Publication Marketplace, génération ou gestion d’annonces.
- Version Web. Version iOS.
- Moteur de tâches, ventes, réparations ou garanties.
- Galerie multi-photo.
- Refonte esthétique générale.
- Travaux Stock ou À acheter sans besoin démontré.

La préparation d’annonces pourra être réexaminée plus tard, seulement à l’initiative de l’utilisateur.

## 8. Principes ergonomiques

Conserver les décisions V2 : densité, composants communs, formulaires sobres, pas de texte explicatif permanent, manipulation directe, stabilité de l’arbre (pas de saut de ligne), comportements familiers.

Contraintes héritées du code, à respecter lors des gestes nouveaux :

- expansion des enfants par le chevron, distincte du tap sur la ligne ;
- détails d’un bien indépendants de l’expansion de branche ;
- colonne de montant alignée quelle que soit la profondeur ;
- appui long réservé au déplacement ;
- balayage horizontal déjà utilisé pour changer d’espace ;
- confirmation avant retrait.

Pas de refonte visuelle. L’accès clavier et souris sur Windows est une adaptation d’interaction, pas un second design system.

## 9. Analyse ciblée de l’architecture existante

Périmètre inspecté pour confronter V3 au dépôt, sans audit général de V2.

| Exigence | Composants concernés | Réutilisation | Adaptation probable | Incertitude |
|---|---|---|---|---|
| F01 | `main_navigation_screen.dart` (`_startCreation`), `InventoryCreationScreen`, `InventoryEngine.createNode` | Parent contextuel, défauts moteur, règles de nom | Entrée courte à côté du sélecteur + formulaire | Enchaînement de plusieurs créations |
| F02 | `InventoryCreationScreen` | Parcours actuel | Point d’entrée du choix rapide / complet | Modalités d’accès |
| F03 | `inventory_tree_screen.dart` (liste, DnD), `MainNavigationScreen` (swipe d’espace), `withdrawItem`, mise à jour d’objectif | Métier et confirmations | Geste de ligne + équivalent pointeur | Conflit de gestes |
| F04 | `ItemObjective`, pastilles, `InventoryInlineSheet`, chaîne `objective` | Colonne et exclusivité | Valeur `donate` et libellé | Aucune de schéma |
| F05 | Ligne d’arbre (`Icon` 22), `photoRelPath`, `GoodsPhotoStore.resolve` | Fichier WebP unique | Décodage à taille d’icône | Coût si les fichiers restent en 1280 |
| F06 | `GoodsPhotoStore`, `flutter_image_compress` | Un fichier, chemin relatif, documents à part | Constantes de taille / qualité ; éventuel ré-encodage | Choix 128 / 256 / 320 et qualité |
| F07 | `InventoryName`, `TitleOrthography`, `inventoryDisplayName`, recherche | Typographie V3-02 | Stems locaux + unique DL-1 | Mémoire, couverture partielle |
| F08 | `nodes.name`, `normalizeForStorage`, codec de sauvegarde, index de nom | Champ unique si hypothèse A | Cesser d’écrire la forme affichée dans `name` | A ou B après étude |
| F09 | Plugins listés section 5, `MainActivity.kt`, Drift, `path_provider` | Cœur Dart et SQLite | Pont fichiers, photos, ouverture, gestes, fenêtre | Support Windows des plugins natifs |
| F10 | `backup_contract.dart`, codec, exporteur, restaureur, médias | Format 2 / données 3, chemins relatifs | Remplacer le sélecteur SAF par un choix de fichier portable | Seulement si un champ nouveau force le schéma de données 4 |

Impact SQLite retenu : aucun. Hypothèse A en place. L’hypothèse B est écartée. Le schéma de données de sauvegarde passe à 4 sans changer le JSON ni le schéma SQLite.

Impact Android : tous les parcours Biens ci-dessus. Impact Windows : les mêmes règles, avec les adaptations F09, pas une implémentation parallèle.

## 10. Matrice de complexité

Complexité : faible, modérée, élevée. Pas d’estimation horaire. Un sujet élevé ne justifie pas plusieurs architectures.

| ID | Complexité | Pourquoi | Dépendances | Régression principale | Données | Sauvegarde | Étude | Décisions encore ouvertes |
|---|---|---|---|---|---|---|---|---|
| F01 | Modérée | Le moteur suffit ; l’entrée dans l’arbre dense est le travail | `createNode`, parent contextuel | Créer le mauvais type ou le mauvais parent | Nul si le nom suit le contrat F08 | Nul | Non | Accès ; enchaînement (piste) |
| F02 | Faible | Le formulaire existe | F01 pour le choix | Perdre l’accès complet | Nul | Nul | Non | Modalités d’accès |
| F03 | Modérée | Métier prêt ; gestes déjà occupés (espace, DnD, scroll, expansion) | F04 pour Donner ; confirmations de retrait | Casser le DnD ou le changement d’espace | Nul | Nul | Non | Geste exact ; équivalent Windows |
| F04 | Faible | Enum + libellé ; pas de CHECK SQL | Pastilles et détail d’arbre | Confondre objectif et retrait | Valeur nouvelle dans un champ existant | Lisible en V3 ; pas une sauvegarde V2 | Non | Aucune de fondation |
| F05 | Modérée | Tenir la hauteur de ligne et le coût de décodage | Fichier photo actuel ; mieux après F06 | Lignes plus hautes, titres rognés, saccades | Nul | Nul | Non, sauf si F06 tarde et que le 1280 coûte trop | Aucune de produit |
| F06 | Modérée | Palier 320 / qualité 80 retenu pour les nouvelles photos | `GoodsPhotoStore` ; documents exclus | Dégrader la reconnaissance ou toucher un justificatif | Anciennes photos conservées | Contrat de chemin inchangé | Faite en V3-01 | Aucune |
| F07 | Élevée | Intégrée V3-03-C, validation utilisateur en attente | F08 | Fautes ambiguës non corrigées ; mémoire lexique | Faible si unique-only | ~0,6 Mo APK | Exercée sur AVD | Validation manuelle |
| F08 | Faible une fois A retenue | Le texte saisi est enregistré. La casse d’affichage est calculée | Affichage partagé | Réécrire un titre historique | Non destructif | Même clé `name` | Faite | Aucune |
| F09 | Élevée | Plusieurs plugins et un canal Android n’ont pas d’équivalent démontré | Étude B | Android régressé en rendant le code « portable » trop tôt | Nul par le seul portage | Sélecteur de fichier | Oui | Stratégie après l’étude, pas avant |
| F10 | Modérée | Format 2 conservé. Export au schéma de données 4, même JSON | Dialogue de fichier avec le portage Windows | V2 refuse une archive V3 avant restauration : c’est le contrat | Nul | Schéma 4, lecture 1–3 conservée | Faite en V3-02 | Aucune de format |

Risques ordinaires : gestes, densité des lignes, qualité d’image, intégration Windows.  
F07 est intégrée de façon conservatrice (unique-only). Le contrat enregistre le texte saisi et calcule la présentation à l’affichage.

## 11. Impacts potentiels sur les données et sauvegardes

| Changement | SQLite | Sauvegarde | Photos existantes |
|---|---|---|---|
| Création rapide, actions, miniatures, Donner | Non | Non | Non |
| Texte saisi conservé dans `name` (A, en place) | Non | Même clé `name` | Non |
| Second titre persisté (B) | Écarté | Écarté | Non |
| Nouvelles photos 320 / qualité 80 | Non | Non | Les anciennes restent |
| Recompression des photos déjà en base | Non | Non : non retenue | Non |
| Portage Windows | Non | Reporté à une phase ultérieure | Non |
| Lecture d’un `.invbackup` V2 sur V3 | Schéma 15, sans migration | Conservée | Médias relatifs inchangés |

Les sauvegardes historiques 1 à 3 restent lisibles par V3. Un export V3 est au schéma 4. Le binaire V2 le refuse avant restauration. Ce refus est le contrat retenu, pas un défaut.

## 12. Études de faisabilité nécessaires

Réalisées en V3-01. Leurs conclusions sont inscrites aux sections F06, F07, F08 et F10. Le protocole ci-dessous reste la trace de ce qui a été demandé.

### A. Correction linguistique locale

Questions : dictionnaires libres et licences ; mélange de langues dans un titre ; mots très déformés ; marques et noms propres ; seuil à partir duquel on garde le mot saisi ; temps et mémoire sur Android et Windows ; taille embarquée ; effet de l’hypothèse A (original non stocké à part).

Critères minimaux pour dire qu’une solution locale est réaliste :

1. Hors ligne, sans compte ni serveur.
2. Licence compatible avec une application redistribuable, y compris une version gratuite. La licence exacte se vérifie avant tout ajout de dépendance.
3. Sur un échantillon réel de titres courts (fautes, accents, FR/EN/ES mêlés, marques), les corrections fausses restent rares et les mots incertains restent intacts.
4. Le coût d’affichage d’une arborescence déjà fournie reste acceptable sur le téléphone cible et sur un poste Windows modeste.
5. La taille ajoutée à l’application reste proportionnée à une app personnelle hors ligne.
6. L’original saisi n’est pas modifié par la correction.

Si un critère échoue, F07 est reporté. Le reste de V3 continue. On ne construit pas un correcteur « partiel » spéculatif pour tenir le critère.

### B. Portage Windows

Lister, pour chaque plugin et pour le canal SAF, le support Windows réel (déclaré par le paquet, puis compilable). Décider seulement ensuite : réutiliser le plugin, le remplacer sur Windows par une API déjà présente (`file_picker` est le candidat naturel du choix de fichier, à confirmer), ou borner une fonction (caméra) sans dupliquer le métier. Valider aussi SQLite via Drift et les répertoires privés. Ne pas créer le runner Windows tant que cette liste n’est pas faite.

### C. Portabilité des sauvegardes

Vérifier, sur pièces et sans nouveau mécanisme : chemins relatifs uniquement, séparateurs, journal `pending` / `db_ready` / `committed`, médias photo et documents, lecture d’un fichier produit sur l’autre système. Le critère de succès est : une archive V2 actuelle se relit, et une archive produite par le même format se relit des deux côtés. Pas de format 3 « préventif ».

### D. Optimisation photographique

Méthode courte, après V3-01 ou au début du mandat qui touche les photos : quelques photos réelles représentatives (objet petit, objet texturé, faible lumière), encodées en WebP aux paliers 128, 256 et 320, et comparées à l’actuel 1280 / qualité 80. Jugement : la miniature de la taille d’icône et la photo de fiche permettent-elles de reconnaître l’objet. Retenir le plus petit palier qui y parvient. Ne pas ouvrir de recherche au-delà de ces paliers. Ne pas appliquer le palier aux documents.

## 13. Stratégie de migration

Les données V2 se conservent. Effacer l’inventaire n’est pas une stratégie normale. Les bases de développement peuvent servir aux essais.

Ordre :

1. V3-01 a écarté l’hypothèse B. Le schéma SQLite ne bouge pas.
2. V3-02 a figé le contrat du nom et le palier photo 320 / qualité 80. Les lignes V2 restent valides. Les noms déjà enregistrés ne sont pas réécrits.
3. Aucune migration Drift n’est introduite.
4. Les photos existantes ne sont pas recompressées. Les documents ne sont pas relus par le traitement photo.
5. Donner, gestes, miniatures et Windows n’imposent pas de migration.

Porte d’entrée de l’inventaire personnel : section 18.

## 14. Feuille de route proposée

Les phases indicatives du mandat sont conservées. Leur contenu est aligné sur les dépendances du dépôt. F01 à F10 ne deviennent pas dix mandats.

| Phase | Contenu | Condition de sortie |
|---|---|---|
| **V3-00** | Ce plan. | Validation explicite de l’utilisateur. |
| **V3-01** | Études A, B, C et D dans un seul mandat. D peut se limiter au protocole ; les encodages d’essai attendent l’autorisation de toucher des fichiers de développement. | Go / no-go F07. Hypothèse A ou B. Liste d’adaptations Windows. Confirmation que le format 2 / 3 suffit, ou justification écrite d’un schéma de données 4. |
| **V3-02** | Contrats persistants retenus : écriture du nom, paramètres photo, migration seulement si V3-01 l’a exigée, lecture des sauvegardes V2 prouvée sur copie. Pas le portage complet. | Une base schéma 15 (ou sa migrée) se rouvre sans perte. Une sauvegarde V2 se restaure. Les prochains noms et les prochaines photos suivent le contrat stable. |
| **V3-03-A** | Création rapide, formulaire complet et objectif Donner. C2 harmonise les gestes et stabilise la saisie successive. Validation visuelle en attente. | L’utilisateur confirme le parcours sur l’appareil. |
| **V3-03-B** | Actions rapides et miniatures. Implémenté ; exercé sur émulateur (Motorola reporté). Validation utilisateur en attente. | Critères d’acceptation correspondants, sur Android. |
| **V3-03-C** | Correction orthographique locale d’affichage (F07). Implémentée ; exercée sur émulateur. | Validation utilisateur des titres corrigés et de la recherche. |
| **Ultérieur** | Portage Windows et transfert `.invbackup` entre plateformes. Reporté. | Les deux plateformes ouvrent un même inventaire transféré par sauvegarde, hors ligne, sans compte. |
| **V3-05-A** | Intégrité, export SAF `.invbackup` 2 / données 4, restauration avec remplacement, install vierge, médias, refus invalides, compatibilité historique sur AVD. | Rapport `v3-05-a` ; réception physique encore requise avant données personnelles irremplaçables. |
| **V3-05-A-C1** | Conservation des objectifs ; retrait du correctif UX-ARB-02 obsolète. | Objectifs Aucun/Vendre/Donner/Réparer conservés (4057). |
| **V3-05-A-C2** | Convergence Biens / Stock / À acheter (création rapide, orthographe chemins, parseur prix, niveau stock). | Rapport `v3-05-a-c2` ; 4058 sur Motorola ; validation manuelle utilisateur. |
| **V3-05** | Usage personnel réel, inventaire progressif (après V3-05-A et réception physique). | Section 18 satisfaite. Peut démarrer sans attendre Windows. |
| **V3-06** | Corrections issues de cet usage réel. Pas de perfectionnement Stock / À acheter sans constat. | Défauts réels traités, le reste noté. |
| **V3-06-I** | Consolidation AUD-02 : acquisition parent sync, champs 48 dp, renommage / balayages / valorisation rapide, emplacement→contenant. | Rapport `v3-06-i` ; `2.0.0+4083` / Motorola 6083 ; sous réserves manuelles (rename, valorisation, conversion bout-en-bout). |
| **V3-06-J** | Stabilité interactions : triple clic Biens (Listener), viewport IME sans recentrage injustifié, création/renommage sans oscillations. | Rapport `v3-06-j` ; `2.0.0+4085` / Motorola 6085 ; Cas 1 IME observé ; triple clic au doigt encore requis. |
| **V3-07** | Stabilisation, documentation, distribution. | Réception. Le modèle gratuit / payant n’est pas un chantier de cette phase fonctionnelle. |

**Recommandation de calendrier d’usage :** ne pas attendre Windows ni les raffinements de geste pour commencer l’inventaire réel. Attendre la fin de V3-02, et de préférence la création rapide (V3-03), parce que c’est elle qui rend la saisie supportable. La correction linguistique et les miniatures peuvent suivre les premières saisies si le contrat de nom et de photo est déjà figé.

## 15. Critères d’acceptation

Observables par l’utilisateur. La présence du code ou le succès d’un test ne les remplace pas.

1. Depuis l’arborescence Biens, un bien est créé avec le nom seul, sous l’emplacement du contexte, sans ouvrir le formulaire complet.
2. Le formulaire complet reste accessible et permet de renseigner tout de suite les informations utiles.
3. Les deux parcours produisent un bien de même nature : même fiche, mêmes champs, pas de marque « rapide ».
4. Objectif et retrait courants se font avec moins d’étapes qu’en ouvrant la fiche, tout en demandant encore confirmation pour le retrait.
5. Défilement, ouverture de branche, détails, et déplacement par appui long fonctionnent encore.
6. Un bien n’a qu’un objectif parmi Aucun, Vendre, Donner, Réparer. L’objectif ne le retire pas. Le don effectif reste un retrait.
7. Une photo principale apparaît en miniature à la place de l’icône, sans ligne plus haute. Sans photo, l’icône actuelle reste.
8. Un titre fautif ou sans accents devient lisible à l’affichage lorsque la correction est assez sûre, en français, anglais ou espagnol, sans traduction.
9. En modification, le texte saisi d’origine est encore là et peut être changé. Une correction incertaine laisse le mot saisi.
10. Android et Windows fonctionnent chacun hors ligne, sans compte.
11. Une sauvegarde faite sur une plateforme se restaure sur l’autre, médias compris, sans fusion.
12. Un inventaire V2 (base ou `.invbackup`) est conservé lors du passage à V3. Rien n’est effacé pour « repartir propre », sauf copie de développement explicitement sacrifiable.

Si V3-01 écarte F07, les critères 8 et 9 sont retirés du périmètre livré, pas contournés par une correction destructive.

## 16. Décisions ouvertes

### Décision indispensable

Aucune pour **valider ce plan**.

F07 est livré en V3-03-C (validation utilisateur en attente). Le portage Windows reste reporté.

### Amélioration utile (conception, pas un élargissement)

- Répartition des gestes (appui simple / moyen / long / triple) proposée en V3-03-A-C2 et non encore validée visuellement.
- Enchaîner ou non plusieurs créations rapides.
- Direction et présentation des actions rapides, et leur équivalent souris / clavier.

### Option facultative

- Destination de création rapide d’un bien contenant (non arbitrée).
- Bibliothèque d’icônes globale en Paramètres, déjà non livrée en V2, hors de ce plan.
- Modèle de distribution, licence publique, soutien financier, canaux de publication.

## 17. Risques et limitations

- F07 peut échouer honnêtement. Le plan le prévoit sans retenir le reste.
- Le balayage de ligne peut dégrader le changement d’espace ou le glisser-déposer. C’est un risque de régression ordinaire, à traiter dans le mandat concerné, pas une raison de réarchitecturer l’arbre.
- `flutter_image_compress` et `image_picker` peuvent ne pas couvrir Windows. L’étude B le dira. La caméra peut rester une capacité Android si le choix de fichier Windows couvre la photo.
- Les réserves de réception V2 sur la sauvegarde réelle sont partiellement levées par V3-05-A sur émulateur (export/restauration bout-en-bout, install vierge, médias). La réception physique et le transfert croisé Windows restent ouverts.
- Le plan V2 §7.1 mentionne miniatures régénérables et déduplication SHA-256. Le code livré (M4.2-A) n’a ni l’un ni l’autre. V3 s’aligne sur le code : un WebP, pas de second fichier, pas de déduplication à introduire.
- `normalizeForStorage` conserve le texte saisi. La présentation est calculée à l’affichage.
- Toute sauvegarde exportée par V3 est au schéma de données 4. Le binaire 2.0.0 la refuse avant restauration, y compris avant l’ajout de Donner.
- Accessibilité financière : version gratuite voulue, abonnement exclu. Aucun mécanisme de paiement, de publicité ou de limitation artificielle dans le développement fonctionnel. La distribution n’est pas une obligation liée au fait d’avoir Windows.

## 18. Conditions permettant de commencer l’utilisation personnelle réelle

L’inventaire personnel peut commencer lorsque les fondations persistantes sont stables, sans attendre le raffinement ergonomique ni Windows.

**Nécessaire :**

- Contrat de nom en place : le texte saisi est enregistré. Exercé dans l’application (V3-02 / V3-03-C / V3-05-A).
- Paramètres photo des nouvelles images figés à 320 / qualité 80, avec ciblage corrigé en V3-03-B. La mesure native sur le Motorola reste à confirmer.
- Aucune migration SQLite. Les photos et documents déjà présents ne sont pas réécrits.
- Export et restauration réels `.invbackup` (format 2 / données 4) démontrés sur émulateur (V3-05-A), y compris après installation vierge et avec conservation des médias. **Réception physique encore requise** avant données irremplaçables.
- Lecture d’archives historiques démontrée dans l’app actuelle (V3-05-A) en complément des preuves codec V3-02.
- Création rapide disponible (recommandé fortement) : sinon la saisie reprend le formulaire lourd que V3 cherche à éviter. Ce n’est pas une fondation de schéma, mais c’est la condition d’usage qui justifie d’attendre la fin du cœur de V3-03.

**Non nécessaire pour commencer :**

- Windows et le transfert croisé.
- Actions rapides, miniatures, correction orthographique d’affichage (déjà livrés ; validation UI utilisateur distincte).
- Recompression des photos déjà présentes.
- Stabilisation Stock / À acheter.
- Décision de licence ou de canal de publication.

Dès ce point — **après réception physique de la sauvegarde/restauration** — l’utilisateur peut inventorier partiellement, au fil du rangement, et compléter les fiches plus tard.

---

**Statut annexe (historique) :** ce plan s’arrêtait à V3-05-A-C2 / validations en attente.  
**État courant :** voir sections A–I en tête de document (référence `2.0.0+4098` / 6098 / schéma 18 ; FINAL-01 ; FINAL-02).  
**Arrêt documentaire V3 :** référence établie (FINAL-02). Suite V4 : réception du plan V4-00-C1 avant tout mandat de réalisation. Portage Windows toujours reporté.
