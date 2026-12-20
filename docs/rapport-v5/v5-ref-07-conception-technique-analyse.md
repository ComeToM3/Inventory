# V5-REF-07 — Conception technique d'Analyse et intégrité du patrimoine informationnel

| | |
|---|---|
| **Mandat** | V5-REF-07 |
| **Date** | 19 décembre 2026 |
| **Référence fonctionnelle** | [V5-REF-06-C1](v5-ref-06-c1-harmonisation-structurelle-analyse-publication.md), qui consolide [V5-REF-05](v5-ref-05-conception-fonctionnelle-cinquieme-espace.md), [C1](v5-ref-05-c1-consolidation-analyse-parcours-documentaires.md) et [C2](v5-ref-05-c2-arbitrages-finaux-cloture-conception-analyse.md) ; Blueprint V5 ; référentiel fonctionnel permanent ; `Inventory-Distributed-Environment.md` |
| **Base examinée** | Copie de travail du 19 décembre 2026 : `main` @ `5ac9dab`, **plus** les modifications 4.1 non commitées (profils Domestique et Entreprise, moteur, sauvegarde, médias), version installée 14220 |
| **Nature** | Conception technique seule. Aucune modification du produit, des données, du schéma ni de la sauvegarde. Aucune migration effective. Aucun commit |
| **Marquage** | **[E]** établi par l'examen du dépôt ; **[P]** proposition de conception ; **[R]** réserve |

---

## 0. Synthèse

**Principe.** Analyse se construit sur les fondations existantes, sans moteur arborescent ni identité parallèles :
- **Biens.** Les biens restent des lignes de `nodes`. Leur présence dans Analyse est **calculée**, sur le modèle de la projection d'Actions.
- **Structure propre.** Les regroupements et les éléments immatériels deviennent des lignes de `nodes` dans un **quatrième espace SQL, `analysis`**. Une colonne de rattachement (`host_node_id`) les place sous un bien sans toucher à la hiérarchie de Biens.
- **Acquisitions.** Elles ont leurs propres tables : achat, lignes, états des informations. Elles sont séparées de la valeur actuelle.
- **Documents.** Ils deviennent un **patrimoine partagé** : une ligne par document original, et des associations multiples vers les biens, les éléments ou les acquisitions. Le fichier de chaque document existant reste à sa place ; seule la table change.
- **Ce qui est réutilisé.** La frontière transactionnelle du moteur, le stockage fidèle aux octets, le journal de restauration, le format `.invbackup` 2 avec son manifeste SHA-256, l'« À classer » de Biens, la confirmation des structures proposées (ENV-06), l'historique des retraits et le socle arborescent.

**Verdict proposé : conception technique prête sous réserves techniques identifiées (§15).** Aucun arbitrage bloquant. Une seule réserve conditionne le premier pas d'implémentation : les modifications 4.1 non commitées des couches persistance, moteur et profils doivent être versionnées avant d'écrire le code V5 dans ces mêmes fichiers.

---

## 1. Fondations existantes qualifiées

### 1.1 Preuves issues du dépôt [E]

| Fondation | Constat | Preuve |
|---|---|---|
| Base par profil | Deux profils fixes ; chaque profil a sa base Drift et ses médias sous sa propre racine. Domestique occupe le support historique, Entreprise `profiles/business/` (4.1, non commité) | `lib/core/profiles/inventory_profile.dart` ; `InventoryDatabase.forProfile` ; rapport `v4.1-ref-aud-01-c1` |
| Schéma | Drift 25. Tables `nodes`, `purchase_events`, `stock_movements`, `actions`, `reminders`, `app_preferences`, `node_documents`, `restoration_journal_entries` | `lib/core/database/inventory_database.dart` l. 602 |
| Espaces SQL | `CHECK (space IN ('goods','stock','to_buy'))` ; contraintes de forme par espace et par type ; retrait réservé aux biens, `parent_id` nul | même fichier, l. 123-274 |
| Racines et lieux système | Racines permanentes à identifiant fixe (`…0010` à `…0012`) ; « À classer » `…0020`, protégé, créé au besoin | `permanent_roots.dart`, `system_locations.dart` ; `_ensureUnfiledGoodsLocation` (moteur l. 3118) |
| Frontière transactionnelle | Toute opération du moteur passe par `_run`, une transaction Drift unique avec erreurs typées. Une seule frontière d'écriture par base | moteur l. 4880-4907 |
| Déplacement | `_writeMove` : protections, absence de cycle, parent valide de même espace, interdiction d'un bien simple sous la racine de Biens (BIE-08) | moteur l. 1814-1858 |
| Retrait | `withdrawItem` : bien sans enfant ni action, motif et date, `parent_id` nul ; historique minimal | moteur l. 3200-3224 ; `inventory_history_screen.dart` |
| Suppression pour erreur | `deleteNodePermanently` : renvoie les chemins des documents, que l'appelant **supprime du disque** après validation | moteur l. 3226-3253 ; `inventory_tree_controller.dart` l. 837-845 |
| Documents | `node_documents` : un document = une ligne liée à **un** bien (FK CASCADE). Une copie privée par document et par bien. Types PDF, JPEG, PNG, WebP ; 15 Mo maximum | base l. 496-536 ; `goods_document_store.dart` |
| Écriture documentaire | Copie temporaire, puis promotion par **copie** (4.1), puis écriture du jeu de documents dans la transaction de la fiche, puis effacement des fichiers retirés après validation. Les copies temporaires orphelines sont purgées à l'activation du profil | `inventory_creation_screen.dart` l. 770-910 ; `_writeNodeDocuments` (moteur l. 4791) ; `profile_controller.dart` l. 424-425 |
| Acquisitions d'À acheter | `purchase_events` : quantité, prix visé (unitaire), **prix payé (unitaire ou total : non spécifié)**, destination. FK CASCADE sur le **besoin** ; `destination_node_id` sans FK | base l. 278-343 ; moteur `acquireNeed` l. 802-1031 ; `purchase_acquire_screen.dart` l. 487-509 |
| Anciens champs d'achat | `purchase_date`, `purchase_price_cents`, `purchase_place` : conservés, sauvegardés, non exposés (RET-15, INV-05) | base l. 80-87 |
| Projection | `ActionsTreeController` lit l'arborescence réelle de Biens et n'affiche une branche que si elle porte une feuille ou mène à une feuille | `actions_tree_controller.dart` l. 60-70 |
| Structures proposées | Les identifiants non confirmés sont mémorisés dans `app_preferences` (ENV-06) | moteur l. 2268-2290 |
| Sauvegarde | Format 2 : en-tête, JSON, médias avec manifeste (chemin, taille, SHA-256), dédoublonnés par chemin. Données 10 ; imports 1 à 10 ; la sauvegarde couvre le profil actif | `backup_contract.dart` ; `backup_media.dart` l. 97-131 |
| Restauration | Validation dans une base temporaire, puis journal `pending`, remplacement transactionnel, `db_ready`, bascule des dossiers `photos/` et `documents/`, puis `committed`. Récupération au démarrage | `backup_restorer.dart` ; `restoration_recovery.dart` |
| Réception Android | Aucun filtre `SEND` ni `SEND_MULTIPLE`. Canal natif `…/documents` existant (créer, ouvrir, lire, écrire) | `AndroidManifest.xml` ; `MainActivity.kt` l. 124-300 |
| Consultation | Visionneuse externe (`open_filex`) | `inventory_creation_screen.dart` l. 725 |
| Migrations Drift | Les étapes ne sont **pas** atomiques par défaut ; `user_version` est écrit après chaque étape | `drift-2.35.4/lib/internal/versioned_schema.dart` l. 105-122 ; précédent `TableMigration(nodes)` à l'étape 21 |

### 1.2 Bilan

| Catégorie | Éléments |
|---|---|
| **Réutilisables directement** | `_run` ; `_writeMove` et BIE-08 ; « À classer » de Biens ; racines permanentes (`_ensurePermanentRoot`) ; confirmation ENV-06 ; stockage fidèle aux octets et ses contrôles ; promotion par copie ; purge des temporaires ; manifeste SHA-256 ; journal de restauration ; validation en base temporaire ; sélecteur hiérarchique des cibles d'Actions (`loadHierarchicalTargets`) ; widgets du socle arborescent (balayage, chemins compactés, compteurs, sous-lignes) ; écran d'historique ; `crypto` (SHA-256) ; `file_picker` ; canal natif des documents |
| **À étendre** | `nodes` : espace `analysis`, `host_node_id`, terminaison ; `InventorySpace` ; `withdrawItem` et `deleteNodePermanently` (rattachements, documents conservés) ; `acquireNeed` (écrit aussi l'acquisition) ; écriture documentaire de la fiche Bien (qualification) ; sauvegarde (données 11) et restauration (contrôles) ; navigation à cinq destinations ; panneau RTL des biens (emplacement « Analyse ») |
| **À créer** | Tables `documents`, `document_links`, `acquisitions`, `acquisition_lines`, `acquisition_field_states` ; reprise idempotente ; agrégateur ; contrôleur de projection d'Analyse ; fiche d'acquisition ; écran « À traiter » ; historique d'Analyse ; réception Android ; quarantaine des fichiers orphelins |
| **Acquis à préserver** | Valeur actuelle ≠ prix payé (ACH-03 D06) ; « aucune » ≠ 0 $ ; règles de Biens (BIE-08, LIN-02, protections) ; fiche Bien sans information financière ; FIC-01 (valider sans changement n'écrit rien) ; IDN-04 ; NAV-02 ; imports 1 à 10 ; isolement des profils ; ACT-05 (pas de glisser dans Actions) |

---

## 2. Architecture

### 2.1 Responsabilités

| Composant | Responsabilité | Nature |
|---|---|---|
| `InventoryEngine` (existant) | **Seule frontière d'écriture** de la base. Opérations sur les nœuds, y compris ceux d'Analyse ; déplacements selon les règles d'espace | Étendu |
| `lib/core/domain/analysis/` | Règles d'Analyse : appartenance, agrégation, reprise, doublons, qualification. Dart pur, appelé **dans** `_run` pour les écritures | Créé |
| `AcquisitionAggregator` | Calcul des montants propres et agrégés par devise, avec états (absent, incertain, à vérifier) | Créé, pur |
| `DocumentStore` (évolution de `GoodsDocumentStore`) | Copie fidèle, empreinte, promotion, quarantaine, résolution des chemins | Étendu |
| `DocumentReception` | Import interne et partage Android, dossier de réception durable, reprise | Créé |
| `AnalysisTreeController` | Projection : biens admissibles et ancêtres, structure propre, rattachements, ligne virtuelle « À traiter », agrégats | Créé, sur le modèle d'`ActionsTreeController`, socle arborescent commun |
| Fiche d'acquisition, écran « À traiter », historique d'Analyse | Parcours propres à Analyse | Créés, sur les conventions de fiche existantes (FIC-01, dialogue d'abandon) |
| Fiche Bien | Ajout qualifié, requalification, consultation | Étendue |
| Sauvegarde et restauration | Données 11, imports 1 à 11, nouveaux contrôles | Étendues |

**Règle.** Aucun second moteur d'écriture, aucune seconde session gestuelle (`inventory-project.mdc` §3). Une source de données distincte (acquisitions, structure propre) justifie un contrôleur métier distinct, pas un moteur arborescent parallèle.

### 2.2 Représentation structurelle

| Élément fonctionnel | Représentation [P] |
|---|---|
| **Bien commun** | Ligne `nodes` existante (`goods`). Rien n'est copié. Renommage et déplacement passent par les opérations existantes, depuis Biens comme depuis Analyse : la répercussion est **structurelle**, car il n'y a qu'une ligne |
| **Bien admissible** | Calculé : bien actif ayant au moins une ligne d'acquisition confirmée, **ou** associé à un document qualifié « facture ou reçu d'achat » |
| **Ancêtre structurel** | Calculé : chaîne `parent_id` de Biens jusqu'à la racine. Non éditable dans Analyse |
| **Racine d'Analyse** | Racine permanente `analysis`, identifiant fixe `…0013`, créée au besoin par `_ensurePermanentRoot` |
| **Regroupement propre** | `nodes` : `space = 'analysis'`, `node_type = 'location'`, parent dans l'espace `analysis` |
| **Élément immatériel** | `nodes` : `space = 'analysis'`, `node_type = 'item'`, champs de valeur et quantité nuls |
| **Rattachement à un bien** | `host_node_id` → bien actif (`goods`, `item` ou `item_container`) ; le `parent_id` vaut alors la racine d'Analyse. Réservé aux éléments immatériels. Les enfants d'un élément rattaché restent sous lui par `parent_id` |
| **« Services »** | Regroupement ordinaire à identifiant connu `…0030` : renommable et supprimable, recréé au besoin avec le même identifiant. Il est proposé non confirmé (ENV-06) tant que l'utilisateur ne l'a pas adopté |
| **« À traiter »** | Ligne **virtuelle** en tête d'Analyse (aucun nœud) : documents sans association, plus, plus tard, les propositions en attente |
| **« À classer » de Biens** | Inchangé : `ensureUnfiledGoodsLocation` pour un bien nouveau sans position ; visible dans Analyse comme ancêtre |
| **Élément terminé** | `status = 'withdrawn'`, `withdrawal_reason = 'ended'`, `withdrawn_at` = date de fin, `parent_id` et `host_node_id` nuls (même principe que le retrait) |

**Pourquoi `nodes` plutôt que des tables propres.** Les opérations existantes servent sans duplication : renommage, déplacement, absence de cycle, ordre des frères, icône, création rapide, confirmation ENV-06, sauvegarde des nœuds. Le rattachement par une colonne dédiée, et non par `parent_id`, évite que les requêtes de Biens rencontrent un enfant d'un autre espace. `_hasActiveChildren`, `_requireNoChildren` et les compteurs ne filtrent pas l'espace et ne sont donc pas affectés.

**Effet de l'ajout de `analysis` à `InventorySpace`.** Les `switch` exhaustifs de l'interface devront traiter la valeur. Le compilateur désigne ainsi chaque point de contact, ce qui facilite la vérification ; c'est aussi un coût de mise en œuvre (§14, étape E1).

### 2.3 Ordre d'affichage à la racine d'Analyse [P]

« À traiter » (s'il n'est pas vide), puis « À classer » de Biens (s'il est visible), puis les branches de Biens dans leur ordre de Biens, puis la structure propre dans son ordre. Aucun réordonnancement ne mêle les deux origines. Les ajustements relèvent de la qualification ergonomique.

### 2.4 Déplacements depuis Analyse [P]

| Glissé | Cible | Opération |
|---|---|---|
| Bien | Emplacement ou contenant de Biens visible | `moveNode` existant : règles de Biens complètes |
| Bien | Regroupement propre, élément, racine d'Analyse | Refus avec message (MSG-01), sans écriture |
| Élément immatériel | Regroupement, racine d'Analyse | `moveNode` dans l'espace `analysis` ; `host_node_id` remis à nul |
| Élément immatériel | Bien visible | `hostAnalysisItem` : `parent_id` = racine d'Analyse, `host_node_id` = bien |
| Regroupement | Racine, regroupement | `moveNode` dans l'espace `analysis` ; jamais sous Biens |

---

## 3. Modèle informationnel

### 3.1 Tables nouvelles [P] (schéma Drift 26)

Toutes les tables portent `inventory_id` (FK `inventories`, RESTRICT), comme l'existant, et appartiennent à la base du profil.

**`documents`** : un document original.

| Colonne | Contrainte |
|---|---|
| `id` | PK, UUID v4 |
| `rel_path` | Non nul, unique, `documents/<uuid>.<ext>`, chemin sûr |
| `display_name`, `mime_type` | Non nuls |
| `byte_size` | Entier > 0 |
| `content_sha256` | Nul tant que non calculé (documents migrés) ; ensuite 64 caractères hexadécimaux |
| `qualification` | `purchase_proof` ou `other` ou `unqualified` |
| `origin` | `fiche`, `import`, `share`, `migration` ou `restore` |
| `source_ref` | Nul ; unique avec `origin` lorsqu'il est renseigné (idempotence de la réception et de la migration) |
| `created_at`, `updated_at` | — |

**`document_links`** : une association.

| Colonne | Contrainte |
|---|---|
| `id` | PK |
| `document_id` | FK `documents`, RESTRICT |
| `node_id` | FK `nodes`, RESTRICT : bien (`goods`) ou élément (`analysis`) |
| `acquisition_id` | FK `acquisitions`, RESTRICT |
| — | Exactement une cible : `node_id` ou `acquisition_id` |
| `sort_index`, `created_at` | Ordre d'affichage |
| — | Unicité de la paire document-cible |

**`acquisitions`** : un achat, c'est-à-dire une transaction.

| Colonne | Contrainte |
|---|---|
| `id` | PK |
| `acquired_on` | Nul ou `yyyy-MM-dd` (date locale) |
| `supplier`, `reference` | Texte nul |
| `currency` | Code ISO 4217, `CAD` par défaut |
| `subtotal_cents`, `tax_cents`, `fees_cents`, `total_cents` | Entiers nuls, signés (remboursements et rabais) ; unités mineures de la devise |
| `origin` | `manual`, `document`, `to_buy`, `legacy_fields` ou `engine` |
| `source_ref` | Unique avec `origin` (identifiant d'événement ou de bien repris) |
| `review_state` | `confirmed`, `to_review` ou `proposed` (le dernier est réservé, voir §5.4) |
| `duplicate_of_id` | Nul ; FK `acquisitions` SET NULL ; signal de doublon possible |
| `created_at`, `updated_at` | — |

**`acquisition_lines`** : ce que l'achat concerne.

| Colonne | Contrainte |
|---|---|
| `id` | PK |
| `acquisition_id` | FK, CASCADE (une ligne n'existe pas sans son achat) |
| `subject_node_id` | FK `nodes`, RESTRICT ; nul pour une ligne non attribuée |
| `description`, `reference` | Texte nul |
| `quantity` | Entier ≥ 1 ou nul |
| `unit_amount_cents`, `line_amount_cents`, `line_tax_cents` | Entiers nuls, signés, dans la devise de l'achat |
| `sort_index`, `created_at`, `updated_at` | — |

**`acquisition_field_states`** : état et provenance d'une information lorsqu'ils diffèrent de « établie, saisie ».

| Colonne | Contrainte |
|---|---|
| `id` | PK |
| `acquisition_id` | FK, CASCADE |
| `line_id` | FK, CASCADE ; nul pour un champ de l'achat |
| `field` | Nom du champ |
| `state` | `uncertain`, `user_corrected` ou `proposed` |
| `provenance` | `manual`, `document`, `to_buy`, `legacy_fields` ou `engine` |
| `detail` | JSON nul : valeur d'origine, motif |
| — | Unicité du triplet achat-ligne-champ |

**Modifications de `nodes`** (reconstruction de table, précédent de l'étape 21) :
- `space` accepte `analysis` ;
- nouvelle branche de forme : élément `analysis` de type `item`, sans quantité ni valeur ;
- branche de retrait : espace `analysis`, motif `ended` ;
- colonne `host_node_id` : FK `nodes`, RESTRICT, réservée aux éléments `analysis` de type `item`, avec un parent égal à la racine d'Analyse.

**`node_documents`** est supprimée après migration de son contenu, dans la même transaction (§7).

### 3.2 États des informations

| État fonctionnel | Représentation |
|---|---|
| Établie | Valeur présente, sans ligne d'état ; provenance = `origin` de l'achat |
| Absente | `NULL` (jamais 0) |
| Calculée | Non stockée. Calculée à la lecture (par exemple quantité × prix unitaire quand le montant de ligne est absent) et signalée « calculée » |
| Incertaine | Ligne d'état `uncertain` (par exemple portée d'un prix repris, §7.3) |
| Corrigée par l'utilisateur | Ligne d'état `user_corrected`, valeur d'origine dans `detail` |
| Proposée (moteur, plus tard) | Achat `review_state = 'proposed'`, ou ligne d'état `proposed` |

### 3.3 Relations

```text
nodes (goods)  ◄──subject── acquisition_lines ──► acquisitions ◄── document_links ──► documents
     ▲  ▲                         ▲                                     │
     │  └──── host ── nodes (analysis, item)                            │
     └──────────────────── document_links (node) ──────────────────────┘
```

### 3.4 Règles de calcul

**Appartenance d'un bien.** Bien actif ayant au moins une ligne dans un achat non proposé, **ou** associé directement à un document `purchase_proof`.

**Coût propre d'un élément**, par devise : somme des lignes qui le concernent.
- Montant de ligne, sinon quantité × prix unitaire (calculé), sinon absent.
- La taxe de ligne est ajoutée si elle est présente.

**Montants non ventilés d'un achat** = total − somme des lignes, lorsque les deux sont connus. Ils sont affichés à l'achat et à la racine, **jamais répartis** entre les éléments.

**Agrégat d'une branche** = somme des coûts propres de ses descendants actifs (biens, éléments rattachés, structure propre).

**Total actif de la racine** = somme des totaux des achats ayant au moins une ligne sur un élément actif. Il est décomposé en éléments, non ventilé et lignes non attribuées.

**Achats sans ligne active** (éléments retirés ou terminés) : ils relèvent de l'historique et des totaux cumulés.

---

## 4. Invariants

| N° | Invariant | Garde |
|---|---|---|
| I1 | Un bien = une ligne `nodes`. Aucune table ne duplique son nom ni sa position | Modèle |
| I2 | Les informations d'acquisition n'existent que dans les tables d'acquisition. Aucune écriture ne les recopie vers `financial_value_cents`, ni l'inverse | Revue, test |
| I3 | Un montant provient d'un achat ou d'une ligne, jamais d'un document. Un document partagé n'est pas compté deux fois | Agrégateur, test |
| I4 | Un rattachement actif désigne un bien actif. Retrait et suppression replacent d'abord les éléments rattachés dans « Services », dans la même transaction | Moteur ; FK RESTRICT pour la suppression ; requête de contrôle |
| I5 | Un bien n'a jamais de parent dans l'espace `analysis`. Un nœud `analysis` n'a jamais de parent dans Biens | `_requireValidParent` (même espace) ; CHECK sur `host_node_id` |
| I6 | Chaque ligne `documents` a son fichier. Aucun fichier de `documents/` n'est référencé deux fois. Un fichier non référencé n'est jamais effacé automatiquement : il est mis en quarantaine | Contrôle de sauvegarde et de restauration ; quarantaine |
| I7 | Dissocier, requalifier, déplacer, retirer ou terminer ne supprime aucun document | Moteur |
| I8 | Les montants sont des entiers en unités mineures avec une devise. Aucune somme ne mélange deux devises | Agrégateur |
| I9 | Les sources reprises (`purchase_events`, anciens champs) ne sont jamais modifiées par Analyse | Reprise en lecture seule |
| I10 | La reprise est idempotente : unicité de l'origine et de la référence de source | Index unique |
| I11 | Une écriture métier = une transaction `_run`. Les fichiers sont copiés **avant** et supprimés **après** la validation, jamais pendant | Conventions existantes, étendues |

---

## 5. Parcours et transitions d'état

### 5.1 Document

```text
reçu (dossier de réception) ─import─► documents [À traiter : aucune association]
   ─associer─► associé (≥ 1 lien) ─dissocier le dernier─► À traiter
   ─qualifier ou requalifier─► (unqualified | other | purchase_proof)   [indépendant des associations]
   ─supprimer explicitement─► liens retirés (transaction) → fichier supprimé après validation
```

**Association d'une facture à un bien** (fiche Bien, « À traiter » ou fiche d'acquisition) : le bien devient admissible, par calcul et sans écriture supplémentaire.

**Changement qui ferait sortir un bien** (requalification vers « autre », dissociation, suppression) : l'interface calcule d'abord les biens qui sortiraient et demande confirmation (V5-REF-06-C1 §3.5, §3.6).

### 5.2 Acquisition

| Transition | Effet |
|---|---|
| Créer (fiche manuelle, document, transition depuis Biens, achat d'À acheter) | Achat, lignes, liens, états : une seule transaction |
| Modifier | Valeur reprise ou proposée modifiée : état `user_corrected`, valeur d'origine conservée |
| Supprimer | Achat, lignes et états (CASCADE) ; liens vers l'achat retirés ; documents conservés |
| `to_review` → `confirmed` | Résolution d'un doublon possible : confirmer deux achats distincts, ou supprimer explicitement l'un d'eux |

### 5.3 Éléments et biens

| Opération | Transaction |
|---|---|
| Retrait d'un bien (Biens) | Éléments rattachés replacés dans « Services » (créé ou confirmé au besoin), puis `withdrawItem` existant. Les achats restent liés : ils passent dans l'historique par calcul |
| Suppression pour erreur d'un bien | Rattachements replacés. Lignes visant le bien supprimées, achats devenus sans ligne supprimés. Liens du bien et de ces achats retirés, documents **conservés** (ils peuvent rejoindre « À traiter »). Le nœud est supprimé. Les fichiers ne sont supprimés que sur choix explicite dans la confirmation |
| Terminer un élément | Refus s'il a des enfants. Sinon `withdrawn` / `ended` ; achats conservés |
| Supprimer un élément | Comme pour un bien, dans l'espace `analysis` |
| Acquisition depuis À acheter vers Biens | `acquireNeed` existant **plus** un achat `to_buy` (référence de source = événement) dans la même transaction. L'acquisition ne dépend plus du besoin, dont la suppression efface les événements (CASCADE) |

### 5.4 Propositions futures

Le moteur d'interprétation, lorsqu'il sera mandaté, écrira des achats `proposed` et des états `proposed`, liés au document, avec la provenance `engine`.

Ces achats sont **exclus** des agrégats et de l'appartenance jusqu'à validation par l'utilisateur, qui les fait passer en `confirmed` ou en `user_corrected`.

Aucun parcours de cette conception n'en dépend, et rien n'écrit `proposed` avant ce mandat. Réserver la valeur dans la contrainte évite de reconstruire la table plus tard.

---

## 6. Stratégie documentaire

| Exigence | Mécanisme [P] |
|---|---|
| Original conservé | Copie fidèle aux octets (inchangée) ; SHA-256 enregistré ; aucune recompression |
| Stockage unique | Une ligne `documents` = un fichier ; associations multiples par `document_links` |
| Qualification | `documents.qualification`, choisie à l'ajout (« Facture ou reçu d'achat » / « Autre document ») ; les documents migrés sont `unqualified` ; requalifiable |
| Consultation depuis les espaces | Fiche Bien : liens au bien. Fiche d'élément : liens à l'élément. Fiche d'acquisition : liens à l'achat. « À traiter » : documents sans lien. Même fichier partout |
| Dissociation | Suppression d'un lien seulement |
| Suppression explicite | Commande sur le document : liste des associations, conséquences sur l'appartenance, confirmation. Transaction, puis effacement du fichier ; un échec d'effacement laisse un orphelin mis en quarantaine |
| Doublons | Empreinte identique à la réception : signal et proposition d'utiliser le document existant. Aucune fusion automatique. Signal d'achat probable en double (même document, ou même fournisseur, date, total et devise) : `duplicate_of_id`, sans fusion |
| Documents historiques | Migrés tels quels (même fichier, même nom, même date, `origin = migration`) ; empreinte calculée en arrière-plan |
| Interruptions | Copie temporaire, promotion par copie, transaction, effacements après validation (conventions existantes). Fichiers promus orphelins (échec entre promotion et validation, ou effacement non abouti) : **quarantaine** `documents_quarantine/` au démarrage du profil, si le journal de restauration est vide et la base saine. Signal discret, jamais d'effacement automatique |

**Transition depuis le mécanisme actuel.** Chaque ligne `node_documents` devient un document, avec le même identifiant, le même `rel_path` et la qualification `unqualified`, et une association au même bien, dans le même ordre. Aucun fichier n'est déplacé, renommé ni réécrit. Deux copies d'un même fichier attachées à deux biens restent deux documents : elles seront signalées comme doublons une fois les empreintes calculées, jamais fusionnées d'office.

---

## 7. Migration et reprise

### 7.1 Étape de schéma 25 → 26 (`onUpgrade`)

1. **Copie de sûreté.** `VACUUM INTO 'inventory.pre-v26.sqlite'`, hors transaction, dans la racine du profil. Mécanisme transitoire, retiré par le mandat qui clôt la qualification V5, après réception.
2. **Transaction explicite** englobant tout le reste, y compris `PRAGMA user_version = 26`, transactionnel en SQLite. Drift n'en ouvre pas par défaut. Une interruption laisse donc la base en 25, et l'étape est rejouée entière au lancement suivant.
3. **Contenu de la transaction :**
   - création des tables nouvelles ;
   - reconstruction de `nodes` (`TableMigration`) ;
   - copie de `node_documents` vers `documents` et `document_links` ;
   - comparaison des comptes ;
   - suppression de `node_documents` ;
   - `PRAGMA foreign_key_check` vide, faute de quoi l'étape échoue.
4. **Aucun fichier n'est touché.**

### 7.2 Reprise des acquisitions (applicative, au démarrage du profil)

Elle est distincte du schéma pour pouvoir être rejouée après la restauration d'une sauvegarde antérieure.

- **Déclencheur.** La préférence `analysis.reprise.v1` est absente. Elle est sauvegardée avec les préférences, donc rétablie par une restauration de données 11.
- **Atomicité.** Une transaction `_run`. La préférence est écrite dans la même transaction, avec le compte rendu : date, achats `to_buy` repris, achats `legacy_fields` repris, paires signalées, événements sans bien.

| Source | Règle |
|---|---|
| Événement `acquire` vers `goods` dont le bien existe (actif ou retiré) | Un achat `to_buy`. `acquired_on` = date locale de `created_at` ; une ligne (bien, quantité, montant) |
| Événement dont le bien n'existe plus | Non repris ; compté |
| Bien ayant au moins un ancien champ d'achat | Un achat `legacy_fields` ; `acquired_on`, `supplier` ← lieu, montant ; quantité nulle |
| Les deux sources pour un même bien, sans élément qui les distingue | Achat `legacy_fields` en `to_review`, avec `duplicate_of_id` vers l'achat `to_buy`. L'agrégateur exclut un achat `to_review` doté d'un `duplicate_of_id` : la paire est comptée une fois, sur l'événement |
| Documents | Aucun achat ; restent `unqualified` |

### 7.3 Portée du prix payé [R]

Le prix payé d'À acheter n'est spécifié ni comme unitaire ni comme total (§1.1).
- **Quantité 1 :** il devient le montant de la ligne.
- **Quantité supérieure à 1 :** il devient le montant de la ligne avec l'état `uncertain` et le motif « portée unitaire ou totale inconnue ». L'agrégat le compte et se signale « à vérifier ».

Rien n'est inventé ; l'utilisateur corrige. Le même traitement s'applique au prix d'un ancien champ quand la quantité du bien dépasse 1.

### 7.4 Réussite, interruption, récupération, vérification

| Condition | Traitement |
|---|---|
| Préalables | Journal de restauration vide ; `assertSqliteHealthy` ; espace disque suffisant pour la copie (sinon migration différée, base ouverte en lecture et message) |
| Réussite | Comptes égaux (`node_documents` = `documents` = liens migrés) ; FK vides ; `integrity_check` ok ; reprise journalisée |
| Interruption pendant l'étape 26 | Annulation, base restée en 25, nouvelle tentative au lancement |
| Échec répété | Base laissée en 25, application bloquée avec message (sur le modèle de l'état « inutilisable » de la récupération) ; la copie de sûreté reste disponible |
| Interruption pendant la reprise | Annulation, nouvelle tentative au lancement suivant |
| Vérification après installation | Contrôle des fichiers : chaque `documents.rel_path` existe. Un manque **antérieur** est signalé sans bloquer, comme aujourd'hui (le fichier n'est pas touché par la migration) |

**Préalable sur l'appareil de référence.** Avant la première installation de la version 26 : `.invbackup` exportée par le propriétaire, et archive des données privées selon `docs/dev-adb.md`. La migration est d'abord rejouée sur une **copie** de la base réelle, hors appareil.

---

## 8. Garanties transactionnelles

| Situation | Garantie |
|---|---|
| Opération touchant plusieurs espaces (retrait avec rattachements, suppression, achat d'À acheter avec acquisition) | Une transaction `_run` ; elle réussit entièrement ou échoue entièrement |
| Fiche Bien, fiche d'acquisition | Promotion des fichiers, puis une transaction, puis libération des temporaires. En cas d'échec, effacement des copies promues et conservation des temporaires pour une nouvelle tentative (convention 4.1 existante) |
| Annulation d'une fiche | Temporaires supprimés ; aucune écriture (FIC-01) |
| Réception | Copie native immédiate dans le dossier durable, puis import idempotent (référence de source), puis suppression du fichier reçu après validation |
| Fichiers et base | La base fait foi. Un fichier sans ligne part en quarantaine. Une ligne sans fichier est signalée par la sauvegarde (refus d'export, `mediaMissing`, comme aujourd'hui) et par la vérification au démarrage |

---

## 9. Sauvegarde et restauration

| Point | Conception [P] |
|---|---|
| Version | Format d'encadrement **2 inchangé** ; données **11** : `documents`, `document_links`, `acquisitions`, `acquisition_lines`, `acquisition_field_states` ; nœuds avec `space = analysis` et `host_node_id` ; plus de `node_documents` |
| Imports | Données 1 à 10 : `node_documents` transformée comme à la migration (§7.1), puis reprise (§7.2) après validation. Données 11 : tel quel. Une version antérieure refuse 11 dans l'en-tête (mécanisme existant) |
| Médias | Manifeste construit depuis **toutes** les lignes `documents`, y compris « À traiter », et depuis les photos. Dédoublonnage par chemin (existant) ; SHA-256 vérifié (existant) |
| Validation | `BackupCandidate` en base temporaire (FK, CHECK) ; règles métier étendues (rattachements, devises, états) ; ordre d'insertion topologique des nœuds (parents et hôtes d'abord), à vérifier dans `BackupDataWriter` |
| Restauration | Journal inchangé (`pending` → `db_ready` → `committed`). `_verifyMatchesSnapshot` et `referencedMediaRelPaths` étendus aux nouvelles tables. Le dossier de réception (§10) n'est pas touché par la bascule `photos/` et `documents/` |
| Profils | Sauvegarde et restauration du profil actif (4.1) : Analyse suit le profil |
| Preuves exigées avant toute migration des données utilisateur | Aller-retour export-import en 11 ; import de sauvegardes 1, 3, 9 et 10 de test, suivi de la reprise ; interruption simulée à chaque état du journal ; migration rejouée sur une copie réelle ; comparaisons de comptes et d'empreintes |

---

## 10. Réception et continuité documentaire

| Parcours | Conception [P] |
|---|---|
| Partage Android | `MainActivity` (`singleTop`) : filtres `SEND` et `SEND_MULTIPLE`, types `application/pdf`, `image/jpeg`, `image/png`, `image/webp`. **Copie native immédiate** des URI (permission temporaire) vers `<support>/reception/<uuid>.<ext>` avec un descripteur JSON (nom, type, taille, date). Limite de 15 Mo appliquée pendant la copie. Signal à Flutter par le canal existant (`consumePendingShare`). Aucune dépendance nouvelle |
| Profil de destination | Profil actif, nommé sur l'écran de réception ; choix proposé si les deux profils existent. Changement de profil refusé pendant une saisie (règle 4.1 D9) |
| Import interne | `file_picker` en sélection multiple, puis même chemin d'import |
| Import | Contrôle du type et de la taille ; SHA-256 ; signal de doublon ; promotion ; ligne `documents` (`origin` = `share` ou `import`, `source_ref` = identifiant de réception) ; suppression du fichier reçu après validation |
| Association | Directe (choix d'un bien ou d'un élément par le sélecteur hiérarchique d'Actions, ou création) ou différée (« À traiter ») |
| Plusieurs documents | Un descripteur par fichier ; import un par un, chacun idempotent ; échec isolé signalé sans perdre les autres |
| Consultation pendant la saisie | Immédiatement : visionneuse externe existante. Ensuite : visionneuse interne (images avec `Image.file` ; PDF avec `PdfRenderer` d'Android par le canal existant), sans dépendance nouvelle |
| Reprise après interruption | Au démarrage du profil, chaque fichier restant dans `reception/` est importé. Un fichier déjà importé (référence de source connue) est simplement supprimé |
| Non associés | Conservés indéfiniment dans « À traiter » ; inclus dans la sauvegarde |

Le moteur d'interprétation n'intervient dans aucun de ces parcours.

---

## 11. Agrégations et continuité historique

| Exigence | Mécanisme |
|---|---|
| Pas de double comptage | Montants issus des achats et lignes seulement (I3) ; paire reprise comptée une fois (§7.2) ; achats proposés exclus |
| Propres ou agrégés | Coût propre (lignes de l'élément) distinct de l'agrégat de branche ; ancêtres sans montant propre |
| Achats multiples | Somme sur toutes les lignes de l'élément |
| Historique | Achats d'éléments retirés ou terminés : exclus des agrégats actifs, inclus dans les totaux cumulés et par période |
| Absents, incertains | Un agrégat contenant un montant absent est marqué « incomplet » ; un montant incertain, « à vérifier ». Jamais converti en 0 |
| Devises | Agrégats par devise ; le dollar canadien d'abord, les autres devises à part ; aucune conversion |
| Cohérence après les opérations | Aucun agrégat stocké : calcul à la lecture sur la structure courante, d'où la cohérence par construction après déplacement, retrait, terminaison, dissociation ou suppression. Cache invalidé par `onStructureChanged` et par les écritures d'Analyse |

---

## 12. Continuité Windows

| Catégorie | Contenu | Exigence pour Android dès maintenant |
|---|---|---|
| Règles métier communes | Appartenance, agrégation, reprise, qualification, doublons, transitions | Dart pur sans Flutter ni plateforme (`lib/core/domain/analysis/`), testé unitairement |
| Patrimoine informationnel | Identifiants UUID v4 ; dates UTC ISO 8601 et dates locales `yyyy-MM-dd` ; montants entiers avec devise ; documents identifiés par ligne **et** par empreinte ; provenance | Aucun identifiant dérivé d'un chemin ni d'un rang ; empreinte calculée pour tous les documents |
| Mécanismes de plateforme | Partage Android, `PdfRenderer`, racines de stockage, sélecteurs, notifications | Isolés derrière le canal natif et `DocumentStore` |
| Parcours d'interaction | Gestes, densité, consultation | Propres à chaque environnement ; règles communes |
| Interfaces avec le moteur | Achats et états `proposed`, provenance `engine`, document source | Statut réservé, aucun mécanisme |
| Échange | `.invbackup` 11, autoportant et vérifié | Aucun protocole, aucune synchronisation imposée |

La distinction entre la ligne `documents` (connaissance) et le fichier (ressource) prépare une conservation répartie (`Inventory-Distributed-Environment.md` §9) sans la présumer.

---

## 13. Imperfections 4.1 touchant une dépendance V5

| Constat | Effet sur V5 | Classement |
|---|---|---|
| Modifications 4.1 non commitées dans la base, la sauvegarde, les médias, le moteur (diff de 2 555 lignes) et les profils | V5 écrira dans les mêmes fichiers ; risque d'écraser ou de mêler un chantier parallèle (`inventory-project.mdc` §5) | **Bloquant pour E1** : versionnement préalable (pas la clôture administrative de 4.1) |
| Profils : choix initial non observé directement, réception en attente | Analyse dépend de la racine de profil | Non bloquant ; E1 s'appuie sur le code tel qu'il est versionné |
| `deleteNodePermanently` efface les fichiers des documents | Contraire à la conservation décidée | Corrigé par E4 ; non bloquant |
| Aucune purge des fichiers promus orphelins | Fichiers inutiles, sans perte | Corrigé par E4 (quarantaine) ; non bloquant |
| Suppression d'un besoin partiellement acquis : les `purchase_events` disparaissent (CASCADE) | Acquisitions passées perdues **avant** la reprise ; perte non récupérable si elle a déjà eu lieu | Non bloquant ; neutralisé par E2 (reprise) et E4 (achat écrit à l'acquisition). Peut être signalé en parallèle |
| Portée du prix payé non spécifiée (ACH-03) | Montants repris incertains si la quantité dépasse 1 | Non bloquant ; correction de libellé possible en parallèle par décision du propriétaire |

---

## 14. Découpage de l'implémentation Android

| Étape | Objectif et périmètre | Dépend de | Acquis à préserver | Résultat observable | Validation | Risques d'intégrité |
|---|---|---|---|---|---|---|
| **E0** | Versionner les modifications 4.1 de persistance, moteur et profils (mandat 4.1) ; autoriser le changement de schéma et de sauvegarde (mandat V5) | — | Travaux 4.1 intacts | État Git propre sur ces fichiers | `git status` ; suite 4.1 | Écrasement d'un chantier parallèle |
| **E1** | Fondations : schéma 26 (tables, `nodes`, `InventorySpace.analysis`), migration documentaire, sauvegarde 11, imports 1 à 11, restauration étendue. Écriture documentaire de la fiche Bien sur les nouvelles tables, à comportement identique | E0 | Tout le comportement visible actuel ; documents ; imports | Application identique ; documents intacts ; aller-retour de sauvegarde | Tests de migration (interruption injectée, idempotence, comptes, FK) ; tests de sauvegarde ; suite complète ; rejeu sur copie réelle | Perte ou altération de documents ; migration partielle |
| **E2** | Domaine Analyse pur : appartenance, agrégateur, reprise journalisée, opérations moteur (achats, lignes, liens, rattachements, terminaison) | E1 | Biens, À acheter, Stock inchangés | Reprise exécutée (compte rendu) ; aucune interface | Tests unitaires des invariants I1 à I11 ; reprise sur jeux 1 à 10 | Double comptage ; fusion ; écriture dans les sources |
| **E3** | Espace Analyse en lecture : cinquième destination, projection, « À traiter », historique, agrégats | E2 | NAV-02 ; socle arborescent des quatre espaces ; IDN-04 | Biens repris visibles à leur position commune ; totaux | Tests de projection et d'agrégation ; ouverture des quatre autres espaces | Régression du socle commun |
| **E4** | Parcours des biens : fiche d'acquisition (saisie manuelle), transition RTL « Analyse », qualification et requalification (R1), association et dissociation, « À traiter », suppression conservant les documents, achat écrit par `acquireNeed`, quarantaine | E3 | Fiche Bien sans finances ; FIC-01 ; BIE-06 (sauf disposition remplacée) ; ACH-03 | Facture ajoutée → bien dans Analyse ; dissociation sans perte | Tests de parcours et d'échec ; examen des chaînes geste → persistance → restitution | Sortie d'Analyse non confirmée ; fichier perdu |
| **E5** | Organisation immatérielle : regroupements, éléments, rattachement, « Services », Terminer, déplacements depuis Analyse (règles de Biens pour les biens), replacement au retrait et à la suppression | E3 (E4 conseillée) | BIE-08 ; LIN-02 ; TAC-05 et TAC-14 | Service rattaché, déplacé, terminé ; retrait d'un bien porteur | Tests de déplacement et de refus ; rattachement orphelin impossible | Rattachement vers un bien inactif ; cycle |
| **E6** | Réception : partage Android simple et multiple, import interne multiple, signal de doublon | E1, E3 | Isolement des profils | Facture partagée depuis une autre application → « À traiter » | Tests d'import et de reprise ; test natif de copie ; appareil | Perte d'un document reçu ; mauvais profil |
| **E7** | Consultation interne (images, PDF par `PdfRenderer`) | E4 | Visionneuse externe toujours disponible | Document consulté pendant la saisie | Test natif ; appareil | — |
| **E8** | Qualification cumulative et livraison : suite complète, analyse, compilation, `versionCode`, migration sur appareil après sauvegarde, actualisations normatives (NAV-01, TAC-06, TAC-15, BIE-06, REP-04, SAU-*, RET), rapport | E1 à E7 | Données de l'appareil (installation cumulative seulement) | Analyse sur le Motorola de référence | Qualification sur appareil ; réception du propriétaire | Données utilisateur |

E5, E6 et E7 peuvent s'ordonner selon la priorité du propriétaire une fois E3 livrée. Une seule montée de schéma (26) est prévue : toutes les tables sont créées en E1, même si leurs parcours arrivent plus tard. Cela évite des migrations successives des données de l'appareil.

---

## 15. Risques, limites, arbitrages et verdict

### 15.1 Réserves techniques

| N° | Réserve | Conséquence concrète si elle est ignorée |
|---|---|---|
| RT1 | Versionner les modifications 4.1 des couches persistance, moteur et profils avant E1 | Écrasement ou mélange de la consolidation 4.1, dont la séparation des profils dont dépendent les racines documentaires |
| RT2 | Prouver l'atomicité de la migration 26 (interruption injectée) et la rejouer sur une copie de la base réelle avant toute installation sur l'appareil | Documents rendus inaccessibles ou base partiellement migrée sur les données du propriétaire |
| RT3 | Portée du prix payé non spécifiée | Montants repris marqués incertains pour les quantités supérieures à 1 ; totaux « à vérifier » |

### 15.2 Limites

- Quantités entières seulement : pas de quantité fractionnaire (kg, litres).
- Agrégats calculés à la lecture : le coût est linéaire. Il est acceptable pour l'ordre de grandeur d'un inventaire personnel (limite de 100 000 nœuds de la sauvegarde) et sera mesuré en E3.
- Empreintes des documents migrés calculées en différé : le signal de doublon n'est complet qu'après ce calcul.
- La quarantaine occupe de l'espace jusqu'à une décision de purge.
- Ce rapport n'établit aucune preuve d'exécution : examen du dépôt seulement.

### 15.3 Arbitrages techniques

**Aucun n'est bloquant.** Choix d'ingénierie retenus, révisables sur décision :
- l'espace SQL `analysis` dans `nodes` ;
- le rattachement par `host_node_id` ;
- « Services » à identifiant connu ;
- la conservation des documents à la suppression pour erreur, avec effacement sur choix explicite ;
- le profil actif comme destination de la réception.

Les mandats E0 et E1 devront autoriser explicitement :
- le changement de schéma (26) ;
- le changement de format de données de sauvegarde (11) ;
- les `versionCode`.

### 15.4 Verdict

**Conception technique prête sous réserves techniques identifiées** (RT1 à RT3). RT1 conditionne seulement le début d'E1. RT2 conditionne l'installation sur l'appareil de référence. RT3 n'empêche rien et reste signalée dans les données reprises.

Aucune implémentation n'est engagée.
