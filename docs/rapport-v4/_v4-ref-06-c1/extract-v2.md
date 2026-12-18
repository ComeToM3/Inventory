# V4-REF-06-C1 — Extraction des décisions V2 (`docs/rapport-v2/*.md`)

Mandat documentaire (lecture seule, aucun fichier du dépôt modifié, aucun commit). 45 fichiers lus intégralement (voir §Z).

**Légende statut** : `VIGUEUR` = dernier état connu dans V2 et jamais contredit ; `VIGUEUR?` = dernier état V2 mais validation utilisateur formelle absente (rapports « EN ATTENTE ») ou dépendant d'un doute ; `REMPLACÉ` = supplanté dans V2 (voir chaîne) ; `ABANDONNÉ` = explicitement non livré / retiré ; `PLAN` = prévu, jamais livré ; `HIST` = preuve/processus sans valeur normative.

**Chronologie utile (ordre réel, pas ordre des mandats)** : 17 nov spec/V2-00/M1.1 → 18 nov M1.2-C, M1.3, M2.1, M2.1-C*, M2.2, M3.1, UX-01 → 21 nov UX-03, M4.1-A/B, M4.2-A/B, M5.1, M5.2, M5.3-A, INTER-01 → 22 nov UX-CORR-01, M5.3-B/C → 23 nov UX-CORR-02, -03 → 24 nov UX-CORR-02-R/-R2, -04/05/06, UX-CONV-01/02, UX-ARB-01/02 → 25 nov INTER-02/03/03-C, M5.3-D, M5.4, M5.5.
(*M2.1-C est daté « 17 novembre » alors qu'il suit M2.1 daté du 18 : anomalie de date, ordre logique conservé.)

**Schéma Drift (jalons)** : v5 `space` (M1.1) · v6 Stock quarts (M2.1) · v7 `stock_reference` (M2.1-C) · v8 À acheter/`purchase_events` (M2.2) · v9 `sibling_order` (M3.1) · v10 `show_advanced` + `app_preferences` (M4.1-A) · v11 champs avancés Biens (M4.1-B) · v12 `photo_rel_path` (M4.2-A) · v13 `node_documents` (M4.2-B) · v14 `icon_key` (M5.1) · v15 journal restauration `db_ready` (M5.3-A). Sauvegarde : `format_version` 2 / `data_schema_version` 3 (M5.2).

---

## 1. Architecture, espaces, navigation (ARB / NAV / TAC)

| Source | Domaine | Décision précise | Statut | IDs |
|---|---|---|---|---|
| spec-prélim §6.1, M1.1 | Espaces | Colonne `nodes.space` ∈ `goods`/`stock`/`to_buy` (défaut `goods`) ; parent et enfant **même espace** (garde moteur `spaceMismatch` + validation backup) ; `moveNode` ne change jamais `space` ; IDs V1 préservés. CHECK SQL `space IN (…)` seulement sur bases neuves (pas rétro-appliqué aux tables migrées) | VIGUEUR | ARB NAV |
| spec-prélim §8, V2-00 | Espaces | Un seul moteur (`InventoryEngine`) et un seul arbre (`InventoryTreeScreen/Controller`) paramétrés par espace ; pas de 3 moteurs ni 3 tables ; homonymes inter-espaces **non liés** ; aucun transfert automatique entre espaces (seule exception : acquisition explicite) | VIGUEUR | ARB TAC |
| M1.2, M1.2-C | Navigation | `NavigationBar` à 3 destinations Biens/Stock/À acheter ; démarrage sur Biens ; titre AppBar `Inventory · <espace>` ; 3 contrôleurs d'arbre + `IndexedStack` (états d'expansion/scroll indépendants conservés en session) ; **onglet actif non persisté** (cold start → Biens) | VIGUEUR | NAV |
| UX-01 | Navigation | Navigateur imbriqué **par espace** : la barre inférieure reste visible pendant création/édition ; la saisie d'un formulaire est conservée au changement d'onglet (pas de brouillon SQLite) ; Recherche/Historique/Paramètres restent en `rootNavigator` plein écran | VIGUEUR | NAV FIC |
| UX-01 | Retour | Retour système par étapes : formulaire → sélecteur de type → arbre (sans dialogue en création) ; en modification, dialogue d'abandon si changements ; bouton Annuler garde la confirmation d'abandon | VIGUEUR | NAV FIC |
| UX-03 | Navigation | Toucher l'onglet actif = retour à l'arborescence, formulaire « garé » (Offstage, pas de `pop`) ; FAB/Ajouter reprend la pile si présente | VIGUEUR | NAV |
| UX-03 | Navigation | Balayage horizontal du corps entre espaces, **circulaire** (Biens→Stock→À acheter→Biens), seuil de vitesse, ignore bords ≤ 28 px et drag long-press | VIGUEUR? (jamais contredit ni re-testé ensuite) | NAV SAU? |
| M1.3 | Actions contextuelles | Recherche et Historique masqués hors espace concerné ; ouverture d'un résultat ramène dans l'arbre de l'espace ; création uniquement dans l'espace courant (fuites « Historique Biens depuis Stock » = P1 corrigé) | REMPLACÉ partiellement : M2.1/M2.2 ont rétabli Recherche + Historique **propres** à Stock et À acheter | NAV ACT |
| M2.1, M2.2 | Recherche / historique par espace | Recherche scopée `space` active sur Stock et À acheter ; trois historiques distincts non mélangés : retraits Biens, mouvements Stock (`stock_movements`), achats/abandons (`purchase_events`) | VIGUEUR | NAV STO ACH |
| UX-ARB-01 | Racine | **Emplacement racine permanent** « Inventaire » par espace (type `location`, IDs stables `…0010` Biens / `…0011` Stock / `…0012` À acheter) ; `ensurePermanentRoot` idempotent, **réparente** les anciennes racines sous elle, ne renomme pas ; non supprimable (`permanentRootProtected`), non déplaçable, non draggable, pas de champ Position/Supprimer sur sa fiche ; `createNode` exige un `parentId` (plus de racine libre) ; déposer « à la racine » = nest sous la racine permanente ; pas de migration de schéma | VIGUEUR? (rapport « EN ATTENTE », mais INTER-02 donne Biens validé) | ARB |
| UX-ARB-01 | Ajout | **FAB global supprimé** ; ajout par `+` contextuel de ligne et menu ⋯ → Ajouter (parent = racine permanente) ; ajout rapide d'emplacement dans la fiche (quick-add position) conservé | VIGUEUR? | ARB NAV |
| UX-ARB-02-expansion | Expansion | États **séparés** `_expanded` (enfants) et `_infoOpenIds` (détails). Emplacement : chevron **et** ligne = enfants. Bien-contenant : chevron = enfants **seulement**, ligne = détails **seulement** (4 combinaisons). Bien simple : ligne = détails. Sous-ligne affichée **avant** les enfants. Objectif/photo/docs/valorisation n'influencent pas l'expansion | VIGUEUR? (« EN ATTENTE » ; confirmé par INTER-03-C/aide) | ARB |
| UX-ARB-02-expansion | État initial | Emplacements dépliés par défaut ; biens-contenants repliés. **Remplace** « expand-all initial » de UX-03 (supprimé) | VIGUEUR? | ARB |
| UX-ARB-02-ancrage | Ancrage visuel | Cause : `Align(bottomCenter)` dans le `SingleChildScrollView`. Correction : ancrage **haut** du contenu ; inset haut ponctuel `_initialTopInset` mesuré **une seule fois** après l'expand initial (contenu court centré une fois), verrouillé (`_initialTopInsetLocked`, verrouillé aussi par un scroll utilisateur) ; `_runKeepingRowY` conserve le Y de la ligne manipulée (jumpTo si clamp) ; `ClampingScrollPhysics`, un seul scroll, pas de padding permanent. Dimensions/indentations/colonnes inchangées. Réintroduire un `Align` bas permanent = régression (INTER-03) | VIGUEUR? | ARB |
| UX-ARB-01 §7, UX-02, UX-03 | Colonnes de ligne | Colonne valorisation (Zone B) largeur 56 : cœur/montant/niveau Stock **centrés sur le même axe** ; colonne actions (Zone C) largeur 40 : `+` et crayon Modifier centrés ; zone tactile 40 dp ; `+` tracé CustomPaint 2.2 (taille 18) ; contour du cœur 2.2 ; **plus d'encerclement** des `+`/cœurs (UX-ARB-01 remplace les cercles 40 → 28 dp d'UX-02/03) ; Modifier (crayon) sous le `+` dans la sous-ligne | VIGUEUR? | ARB ICO |
| UX-01/UX-02 | Zone pouce | `InventoryThumbBody` : contenu de formulaire/sélecteur ancré dans une bande stable (~30 % de hauteur clavier fermé), footer docké hors scroll, `resizeToAvoidBottomInset: true`, pas de bascule bas↔haut à l'ouverture IME (Δ résiduel −183 px = scroll vers le champ) | VIGUEUR | FIC |
| M1.1 / spec §3.3 | Moteur | Types `location`/`item`/`item_container`, statuts `active`/`withdrawn` (+ `acquired`/`abandoned` pour À acheter), toute écriture métier via `InventoryEngine` en transaction ; anti-cycle ; `canAcceptDrop` | VIGUEUR | ARB TAC |

## 2. Biens (BIE)

| Source | Domaine | Décision | Statut | IDs |
|---|---|---|---|---|
| spec §3.3, M5.4 notes | Valorisation | Exclusive : **financière** (cents CAD unitaires) **ou sentimentale 1–5** **ou absente** ; totaux sous-arbre via CTE (sentimental non cumulé) ; réservée à Biens | VIGUEUR | BIE |
| UX-01 | Valorisation | À la création d'un bien Biens : mode `$` + `0` par défaut ; champ vide en mode `$` → 0 $ ; biens existants non migrés | VIGUEUR | BIE FIC |
| UX-CORR-05 | Valorisation | `TextField` remplacés par **roulette financière** (montant unique visible, drag vertical + fling, **pas de 5 $**, min 0, plafond = int max, pas de clavier) et **5 cœurs cliquables** (n-ième = n/5, pas de compteur numérique, aucune note tant que non choisie) ; hauteur fixe 48 dp = puces de mode ; anciennes valeurs non multiples de 5 $ affichées telles quelles, **pas d'arrondi silencieux** (1er geste → cran suivant). Composant partagé avec l'acquisition vers Biens | VIGUEUR? | BIE FIC |
| UX-03 | Affichage sentimental | `SentimentalHeartIndicator` : contour toujours visible, remplissage **bas→haut** 1–5, Zone B de la ligne, uniquement si valorisation sentimentale ; pas de doublon « n / 5 » dans la sous-ligne | VIGUEUR | BIE ICO |
| M1.1/spec | Quantité | Biens : entier ≥ 1 (CHECK + domaine) | VIGUEUR | BIE |
| UX-01 | Types | Biens : Emplacement + **Bien** ; contenant = interrupteur « Est un contenant » (`item`/`item_container`) ; plus d'entrée « Bien-contenant » séparée | VIGUEUR | BIE FIC |
| UX-CONV-02 | Contenant | La capacité « contenant » est **goods-only** (`_supportsItemKind` exclut Stock/À acheter) | VIGUEUR | BIE |
| UX-CORR-04 | Fiche Biens | Fiche en **5 lignes** : L1 nom (+icône) · switch contenant ; L2 Position (roulette + `+` rapide) ; L3 quantité · objectif ; L4 libellé valorisation + valorisation ; L5 photo + documents. Section « Informations avancées » (ExpansionTile) **retirée de l'UI** | VIGUEUR? | BIE FIC |
| UX-CORR-06 | Fiche Biens | Boutons icône carrés (`InventorySquareIconButton`, coins 12, 48×48, icône 22) pour `$`, cœur, `+` position, −/+ quantité ; Objectif = 3 `OutlinedButton` exclusifs (fond mintSoft + bordure petroleum si actif) ; médias sous titre unique « Photo et document » ; hauteurs de rangée 48 dp conservées | VIGUEUR? | BIE FIC |
| UX-ARB-02 | Objectif | Enum `none|sell|repair` (`ItemObjective`) ; **défaut Aucun** création/réparation ; rangée Objectif pleine largeur ; correction ponctuelle des `sell` accidentels (`ux_arb_02_objective_none_repair`) ; affiché en sous-ligne (Vendre/Réparer) si renseigné ; Biens seulement | VIGUEUR | OBJ BIE ACT? |
| M3 / M1.2-C | Retrait | Retrait avec motif (perte/don/casse/vente) → historique Biens ; suppression d'un contenant non vide refusée (« Supprimez d'abord le contenu… ») ; `deleteNodePermanently` supprime aussi photo/documents | VIGUEUR | BIE HIS |
| M4.1-B, UX-CORR-03 | Champs hérités | M4.1-B avait ajouté `barcode_ref`, `purchase_date`, `purchase_price_cents`, `purchase_place` ; **UX-CORR-03 les retire de l'UI** (colonnes SQLite + backup inchangés, valeurs legacy relues en `_preserved*` et renvoyées telles quelles à l'enregistrement, `null` en création). Reste en UI : objectif, photo, documents | VIGUEUR (UI) ; colonnes = données orphelines | BIE FIC |
| UX-CORR-03 | Sobriété | Aides permanentes (`mainPhotoHelp`, `supportingDocumentsHelp`) retirées ; Galerie/Caméra/Document sur **une ligne** (3 `OutlinedButton.icon` Expanded) ; `GoodsDocumentsField` = liste seule | VIGUEUR | FIC BIE |

## 3. Stock (STO) — insistance

| Source | Domaine | Décision | Statut | IDs |
|---|---|---|---|---|
| spec §9.1 | Stock | Solde ≥ 0, zéro **conservé** (pas de transfert auto vers À acheter), opérations atomiques solde+mouvement, refus de négatif | VIGUEUR (principe) ; opérations supply/consume/correct **REMPLACÉES** par niveaux | STO |
| V2-00 D01/D02 | Quantités | « Fractions 3 décimales, unités, pièce/portion entières, conversions auto g↔kg / mL↔L » | **REMPLACÉ** (M2.1 quarts → M2.1-C niveaux) ; D02 mis à jour : mesures physiques facultatives, **aucune** conversion | STO |
| M2.1 | Quantités | Quarts d'unité (1 unité = 4 quarts), unités préréglées + « Autre unité », coût unitaire, feuilles Approvisionner/Consommer/Corriger, solde `0,25/0,5/0,75/entiers` | **REMPLACÉ** par M2.1-C | STO |
| M2.1-C | Niveaux | **Quatre états** `StockLevel` : `full=4`, `half=2`, `quarter=1`, `empty=0` stockés dans `nodes.quantity` ; labels `1`, `½`, `¼`, `0` ; cycle `next` 1→½→¼→0→1 ; CHECK création `quantity IN (0,1,2,4)` pour produits Stock ; création démarre à `full` | VIGUEUR | STO |
| M2.1-C | Fiche produit | Nom, parent, **quantité de référence facultative** (`stock_reference` entier ≥ 1, fiche seulement) ; **aucune** unité/coût/poids/fraction à la création ; Supprimer (mode modification) ; Historique | VIGUEUR | STO FIC |
| M2.1-C | Données internes | Sentinelle `stock_unit = 'niveau'` (jamais affichée, évite NOT NULL) ; `unit_cost_cents` NULL et non exposé ; migration v7 : ≤0→0, 1→¼, 2/3→½, ≥4→1 ; pas de drop destructif | VIGUEUR (dette technique) | STO |
| M2.1-C | Historique | Ledger `stock_movements` réutilisé : `initial` à la création (niveau 1), `correct` à chaque changement ; UI « Création · 1 » / « Changement de niveau · X → Y » + date ; types `supply`/`consume` subsistent dans le moteur mais ne sont plus exposés | VIGUEUR | STO HIS |
| M2.1-C | Contrôle ligne | Produit Stock : indicateur de niveau en Zone B/C (à gauche du `+`, tap = cycle) ; emplacements/contenants gardent `+ Ajouter` | VIGUEUR? (voir contradiction C3) | STO ICO |
| UX-CORR-01 | Contrôle | Stepper `InventoryStockLevelStepper` − / niveau / + (full→half→quarter→empty, pas de quarts) dans l'arbre **et** la fiche (« Niveau restant ») ; en édition `setStockLevel` immédiat journalisé ; `stockReference` conservé | VIGUEUR? (contradit/complète M2.1-C : voir C3) | STO FIC |
| UX-CORR-01 | Création | Sélecteur Stock : **Emplacement + Produit** uniquement (plus de « Bien contenant ») | VIGUEUR | STO FIC |
| UX-CORR-01 | Focus | Création : autofocus du champ Nom (`FocusNode`, IME affiché sans 2ᵉ tap) ; pas de focus forcé en modification | VIGUEUR | FIC |
| UX-CONV-02 | Fiche Stock | Titre `labelLarge` + champ 48 dp (même coquille que Biens, `_buildGoodsNameField`) ; Position = roulette compacte ; niveau par boutons carrés ; quantité de référence titre externe 48 dp, entier facultatif, **helper retiré** ; pas de valorisation/médias/objectif/contenant | VIGUEUR? | STO FIC |
| M2.2 §9 | Stock destination | Voir §4 (acquisition) | VIGUEUR | STO ACH |
| M2.1 | Libellé | Sous-titre Stock force `inventoryCompactValuation` (plus de coût `× 8` quarts) ; icône de ligne reste « Bien simple » pour produit Stock (P2 cosmétique, I-14 reporté) | HIST / réserve | STO ICO |
| INTER-02 | Maturité | Stock jugé « suffisant / non peaufiné » ; polish Stock explicitement **non requis** avant clôture ; « réappro » = pas de flux séparé (cycle + historique) | VIGUEUR | STO |

## 4. À acheter (ACH) — acquisition / abandon — insistance

| Source | Domaine | Décision | Statut | IDs |
|---|---|---|---|---|
| M2.2 §4 | Modèle | Nœud `space=to_buy`, `node_type=item` : `desired_quantity`, `quantity` (= restant), `target_price_cents` facultatif ; statuts `active`/`acquired`/`abandoned` (via `NodeStatus`, `NeedStatus` supprimé en INTER-03-C) ; emplacements/contenants to_buy sans quantité ni prix ; quantités entières ≥ 0 (actif : restant ≥ 1) | VIGUEUR | ACH |
| M2.2 §5 | Formulaire besoin | Nom, quantité souhaitée/restante, parent, prix cible facultatif. **Aucun** fournisseur, marque, magasin, photo, priorité, notes ; `updateToBuyNeed` réaligne desired/remaining selon acquisition partielle | VIGUEUR | ACH FIC |
| UX-CONV-02 | Fiche besoin | Libellé « Article à acheter » ; coquille Biens (titre + 48 dp) ; Position roulette ; stepper carré ; prix cible décimal précis au clavier conservé, **helper retiré** | VIGUEUR? | ACH FIC |
| M2.2 §7 | Acquisition | Action **Acheté** : quantité acquise, destination **Biens ou Stock**, emplacement parent (ou produit Stock existant), prix payé facultatif. **Partiel** : restant diminue, statut `active` ; **complet** : restant 0, statut `acquired`, détaché de l'arbre | VIGUEUR | ACH |
| M2.2 §8 | Destination Biens | Crée un bien **distinct** ; valorisation none/financière/sentimentale **explicite** ; le prix payé n'est **jamais** recopié en valeur financière (D06 : prix payé ≠ valeur du bien) | VIGUEUR | ACH BIE |
| M2.2 §9 | Destination Stock | Nouveau produit → niveau `1`. Produit existant → choix explicite **conserver le niveau OU remettre à 1**. **Aucune fusion automatique sur le nom** (D03). Quantité d'achat ≠ indicateur Stock | VIGUEUR | ACH STO |
| M2.2 §10 | Abandon | Action **Abandonner** : retire des actifs, événement `abandon`, **aucun** bien/produit créé ; distinct de la suppression définitive (bouton Supprimer + confirmation existante) (D04) | VIGUEUR | ACH |
| M2.2 §11 | Historique | Table `purchase_events` (date, article, quantité, prix cible, prix payé, destination, refs) ; écran dédié (non mélangé Biens/Stock) : « Abandon ×1 », « Achat ×2 → Stock », « Achat ×2 → Biens » | VIGUEUR | ACH HIS |
| M2.2 §12 | Intégrité | `acquireNeed`/`abandonNeed` en **une** transaction ; échec destination → besoin inchangé ; garde `_saving` anti double soumission UI | VIGUEUR | ACH |
| UX-CONV-02 | Écran acquisition | Quantité stepper carré 48 dp ; destination = **2 `OutlinedButton` exclusifs** (remplace `SegmentedButton`) ; position roulette si création ; prix payé précis au clavier (helper retiré) ; valorisation `InventoryValuationField` si Biens | VIGUEUR? | ACH FIC |
| INTER-02, INTER-01 I-19 | Priorité | Priorité besoins (basse/normale/haute) **jamais implémentée** ; reportée V3 | PLAN/ABANDONNÉ V2 | ACH |
| M5.3-C | Acquisition Stock | Acquisition complète + association Stock existant observée sur Motorola (Cafe `acquired` qté 0, Riz niveau conservé) | HIST (preuve) | ACH STO |

## 5. Actions V2 / objectifs (ACT / OBJ) — constat

Les rapports V2 **ne définissent aucun espace ni module « Actions »** (au sens V3/V4). Les seules notions voisines en V2 :
- **Objectif** de fiche Biens `Aucun/Vendre/Réparer` (voir §2) — c'est le seul embryon ACT/OBJ de V2 (aucune échéance, rappel, liste d'actions, ni notification).
- **Actions contextuelles** de l'arbre (M1.3) : visibilité Recherche/Historique/Ajouter par espace ; bandeau « actions à venir » (`spaceComingSoon`) de M1.2 retiré en M2.2.
- **Actions métier à l'achat** : Acheté (partiel/complet) et Abandonner (§4) ; **retrait** Biens (§2).
- V3 explicitement hors périmètre (M5.4/M5.5/INTER-02 §P3) : priorité besoins, mesures physiques, dédup SHA, streaming backup, miniatures d'arbre, collab/sync.
- Aucun mécanisme de rappel/notification (RAP) n'existe en V2 ; permissions : CAMÉRA seulement.

## 6. Médias, photos, documents (FIC / BIE)

| Source | Domaine | Décision | Statut | IDs |
|---|---|---|---|---|
| spec §10, V2-00 D07/D08 | Principe | Fichiers dans stockage privé applicatif, SQLite = références uniquement (aucun BLOB) ; sélecteur Android (Photo Picker, DocumentsUI) sans accès stockage général | VIGUEUR | BIE FIC |
| M4.2-A | Photo | **Une** photo principale par bien (Biens uniquement) ; `image_picker` + `flutter_image_compress` ; côté long ≤ **1280 px**, pas d'agrandissement, **WebP q80**, `keepExif:false` ; fichier `files/photos/<uuid>.webp`, colonne `photo_rel_path` (v12) ; temporaires `photos/tmp/` vidés ; remplacement : ancienne supprimée seulement après succès SQL ; échec après promote → fichier promu retiré ; annulation conserve l'ancienne ; mesure : 1,50 Mo → 80 Ko ; suppression du bien efface le WebP | VIGUEUR | BIE FIC |
| M4.2-A | Non livré | `media_assets`, dédup SHA-256, `ref_count`, vignette séparée, galerie multi-photo | **ABANDONNÉ V2** (I-11 P3) | BIE |
| M4.2-B | Documents | Multi-documents par bien ; `file_picker` + `open_filex` (ouverture lecture seule par app Android, pas de lecteur interne) ; types **PDF/JPEG/PNG/WebP**, **15 Mo** max, copie fidèle sans recompression ; `documents/<uuid>.<ext>`, `documents/tmp/` ; table `node_documents` (id, inventory_id, node_id, display_name, rel_path, mime_type, byte_size, sort_index, created_at, FK CASCADE) ; message « Ce fichier dépasse la limite de 15 Mo. » ; retrait UI = marquage local, fichiers effacés après sync réussi ; Annuler attend le nettoyage des temporaires ; `GoodsDocumentStore` distinct de `GoodsPhotoStore` | VIGUEUR | BIE FIC |
| M4.2-A/B | Caméra | Capture : permission Android exercée, bout-en-bout **jamais prouvé** (AVD) ; ne pas publier en galerie = intention, non vérifiée | VIGUEUR? (non démontré) | BIE FIC |
| UX-CORR-06 | UI médias | Titre unique « Photo et document » ; boutons Galerie (ou Remplacer) / Caméra / **Reçus** (types inchangés) | VIGUEUR? | FIC BIE |
| M4.2-A/B | Stock / À acheter | Aucune section photo/docs/avancées (observé) ; « GoodsMainPhotoField goods-only » préservé par UX-CONV | VIGUEUR | STO ACH |

## 7. Informations avancées & préférence globale (FIC)

| Source | Décision | Statut | IDs |
|---|---|---|---|
| V2-00, M4.1-A | Préférence globale « Afficher les informations avancées par défaut » (`app_preferences.show_advanced_by_default`) = **défaut des nouvelles fiches seulement** ; état individuel `nodes.show_advanced` figé à l'enregistrement ; fiches migrées = 0 ; masquer ≠ supprimer | VIGUEUR pour les données ; **UI sans effet** depuis UX-CORR-04 | FIC |
| UX-CORR-04 | La section repliable disparaît (`InventoryAdvancedSection` supprimé en INTER-03-C) ; Settings garde l'interrupteur et la table/colonne sont exportées | **Résidu non tranché** (voir C8) | FIC |

## 8. Mode Organiser / déplacement / DnD (ARB / SAU)

Chaîne d'évolution (statut final en dernière ligne).

| Source | Décision | Statut | IDs |
|---|---|---|---|
| M3.1 / D09 | `nodes.sibling_order` (v9, seed déterministe par `(inventory, space, parent)`) ; menu ⋯ → **Organiser**, bannière, bouton Terminer ; Monter/Descendre + glisser ; **Déplacer vers…** (réutilise le sélecteur) ; persistance immédiate sans bouton Enregistrer ; nouveaux nœuds en fin de fratrie ; `moveNode` place en fin de fratrie ; destinations filtrées (soi, descendant, type incompatible, autre espace) | REMPLACÉ | ARB |
| UX-03 | Mode Organiser **retiré** ; détails : **Déplacer vers…** + Modifier ; parcours parent → position (En premier / Après… / En dernier) → `relocateNode` ; long-press vers contenant conservé | REMPLACÉ | ARB |
| M5.3-B | Organiser **restauré** (P1 « régression vs M3.1/D09 ») avec Monter/Descendre, Déplacer vers…, DnD frère | REMPLACÉ | ARB |
| UX-CORR-01 | Monter/Descendre sur la **ligne principale** en Organiser | REMPLACÉ | ARB |
| UX-CORR-02 | Un seul geste (appui long → glisser → relâcher) **en mode Organiser** ; `resolveOrganizeDrop` ; cible racine ; suppression Monter/Descendre/Déplacer vers… | REMPLACÉ | ARB |
| UX-CORR-02-R | DnD **toujours actif** hors Organiser ; verrouillage anticipé du scroll (~180 ms) + `touchSlop` 56 px (cause : le scroll gagnait sur le doigt réel) | VIGUEUR (mécanisme) | ARB SAU |
| UX-CORR-02-R2 | **Menu Organiser/Terminer/bannière supprimés** (état `_organizing`, chaînes `organize*`). Résolution par **position verticale** sur la ligne : frères non nestables : moitié haute = avant, basse = après ; frères nestables : bandes haut/bas = réordre, centre = **nest** ; nest sur le parent actuel rejeté ; `placeSiblingAfter` + indicateur d'insertion (barre mint) ; aide « Déplacement » mise à jour. **Aucune validation tactile utilisateur écrite** | **VIGUEUR? (état final)** | ARB SAU |
| INTER-03-C | Supprimés : `moveSibling`, `listSiblings`, `relocateNode`, `isSameParentDrop` + chaînes `chooseDestination`, `moveHere`, `moveTo`, etc. ; **conservés** : `resolveOrganizeDrop`, `canAcceptReorder`, `canAcceptDrop`, `reorderSiblings`, `placeSiblingBefore/After`, `moveNode`, chaînes `moveSuccess/moveError/invalidDestination/cyclicDestination/dropToRoot/organizeReorder*` | VIGUEUR | ARB |

## 9. Formulaires, convergence graphique (FIC)

| Source | Décision | Statut | IDs |
|---|---|---|---|
| UX-CONV-01/02 | Conventions Biens propagées à Stock/À acheter/Acquisition : contrôles **48 dp**, gap rangées 12, gap titre→contrôle 6, titres `labelLarge` **au-dessus**, rayon boutons 12, icônes 22, boutons carrés (`InventorySquareIconButton`), outlined exclusifs (`inventoryGoodsOutlinedStyle`), `InventoryParentField(compactRoulette: true)` partout, **plus de helperText permanents** (`stockReferenceHint`, `targetPriceHint`, `paidPriceHint` supprimés), chrome circulaire `_StepButton` et paramètre `compact` supprimés | VIGUEUR? | FIC |
| UX-CONV-02 | Variantes métier préservées : niveau Stock en quarts, référence quantitative, prix cible/prix payé au clavier (non roulette — arbitrage B non demandé), pas de valorisation/médias/objectif/contenant hors Biens | VIGUEUR | FIC |
| UX-CONV-02 §7 | Mode Dropdown de `InventoryParentField` encore présent mais plus utilisé (candidat suppression) | HIST / dette | FIC |
| UX-01/UX-CORR-01 | Valeurs par défaut/clavier : Nom après la position (UX-01), autofocus création (UX-CORR-01) | VIGUEUR | FIC |
| INTER-03 | Source de vérité unique : fiche = `InventoryCreationScreen`, parent = `InventoryParentField`+`InventoryCompactRoulette`, valorisation = `InventoryValuationField`, quantité = `InventoryQuantityStepper`, niveau Stock = `InventoryStockLevelStepper`. Interdit comme régression de gouvernance : second formulaire avancé, mode Organiser parallèle, Align bas permanent. Mutualisation Biens/Stock du stepper **déconseillée avant V3** | VIGUEUR | FIC TAC |

## 10. Icônes automatiques (ICO)

| Source | Décision | Statut | IDs |
|---|---|---|---|
| spec §11.2, V2-00 | Attribution automatique locale à la création (titre + type) ; **pas de sélecteur dans le formulaire de création (DÉCIDÉ)** ; Paramètres : bibliothèque, associations, exceptions, reset ; aucune IA/réseau | Partiellement REMPLACÉ (voir C7) | ICO |
| M5.1 | `InventoryIconCatalog` (185 clés → 177 glyphes Material, aucune dépendance), `InventoryIconDictionary` (967 termes/expressions FR-QC + EN, ~200 expressions, ~125 termes accentués, ≥ 21 familles) généré par `tool/gen_icon_dictionary.py`, `InventoryIconResolver` déterministe : 1) exception manuelle `icon_key` 2) expressions multi-mots 3) jetons/synonymes 4) bonus `preferredType` 5) icône générique du type. Exemples : « Bureau » (lieu) → `business`, « Bureau meuble » (bien) → `desk`, « Boîte à outils » > « boîte » | VIGUEUR | ICO |
| M5.1 | `nodes.icon_key` (v14) = **exception manuelle uniquement**, non écrasée au renommage ; sélecteur compact (`InventoryIconPickerSheet`) via préfixe du champ Nom dans la fiche ; « Automatique (générique)… » pour réinitialiser ; icône résolue **à l'affichage** (pas de cache) ; seul `icon_key` est exporté en sauvegarde | VIGUEUR | ICO |
| M5.1 R3, INTER-01 I-06 | Bibliothèque Paramètres / associations globales : **non livrée**, abandon probable V2 | ABANDONNÉ | ICO |
| M5.1 R1/R2, I-05 | Couverture non exhaustive, pluriels FR approximatifs : enrichir au fil des retours | VIGUEUR (limite) | ICO |

## 11. Sauvegarde / restauration (SAU)

| Source | Décision | Statut | IDs |
|---|---|---|---|
| M5.2 | `.invbackup` : en-tête `INVENTORY-BACKUP\n` + JSON à 6 champs + payload ; **format 2 / data_schema 3** ; payload = `u32be json_len` + JSON UTF-8 + pour chaque `media_files[i]` `u32be taille` + octets ; **SHA-256 sur tout le payload** + contrôle de longueur ; plafond de sécurité **512 Mio** (le plafond produit 32 Mio est abandonné, D10) ; tables : inventaire, nœuds (3 espaces + champs avancés/ordre/icône/photo), `stock_movements`, `purchase_events`, `app_preferences`, `node_documents`, catégories (forme conservée, vidée à l'import) ; médias = fichiers réellement référencés, chemins relatifs `photos/…` `documents/…` ; **hors sauvegarde** : dictionnaire/glyphes d'icônes | VIGUEUR | SAU |
| M5.2 | Validation : troncature → `lengthMismatch` ; altération → `checksumMismatch` ; version hors plage → `unsupportedVersion` ; manifeste/blobs/SHA média incohérents → `mediaMissing`/`checksumMismatch` ; chemins `..`/absolus/hors préfixes refusés ; références sans média refusées ; médias orphelins refusés ; validation métier + insertion dans candidate SQLite (mémoire) avant confirmation | VIGUEUR | SAU |
| M5.2 / M5.3-A | Restauration : copie SAF → temp, staging médias, validation, **confirmation UI explicite** (« Remplacer l'inventaire ? » + résumé), journal `pending` → remplacement SQLite → **`db_ready`** → activation + vérification SHA des médias live → **`committed`** → nettoyage → accusé UI ; échec avant remplacement : ancien inventaire gardé ; `RestorationRecovery` : `pending`→notApplied ; `db_ready`+staging complet → finalise ; `db_ready` irrécupérable ou `committed` avec fichier manquant → `unreliable` (écritures bloquées) | VIGUEUR | SAU |
| M5.3-A | Export : avertissement « Fichier non chiffré » → « Choisir une destination » (SAF CREATE), nom `inventory-AAAAMMJJ-HHMMSS.invbackup`, via `AndroidDocumentStore` (flux Kotlin, pas de Base64) ; export progressif disque | VIGUEUR | SAU |
| M5.2, M5.3-A (I-18) | Compatibilité V1 : import `format_version=1` + `data_schema_version=1–2` (JSON pur, sans médias, `space`→`goods`, `container`→`item_container`) **conservé** ; export V2 seulement ; V2→V1 hors périmètre ; pas de moteur de migration additionnel | VIGUEUR | SAU |
| M5.2 | Décodage charge le fichier entier en RAM (I-04, plafond 512 Mio) ; streaming SHA reporté | VIGUEUR (limite P2) | SAU |
| M5.4 | Export effectif de bout en bout sur l'inventaire personnel, restauration contrôlée et médias après restart : **non démontrés** en réception finale (réserves acceptées) | HIST (réserve) | SAU |

## 12. Livraison V2 (HIST / TAC)

| Source | Décision | Statut |
|---|---|---|
| M5.4, notes 2.0.0 | `2.0.0+4051`, versionCode arm64 **6051** (= 2000 + build number via `--split-per-abi`), arm64-v8a uniquement, minSdk 24 / target 36, signature de production « Inventory V1 » (même clé que V1.0.15), `applicationId io.github.cometom3.inventory` ; APK release dans `dist/` (hors Git, SHA-256 consigné) | HIST |
| M5.4 | `install -r` debug→release impossible (signatures différentes) → désinstallation autorisée (Inventory seulement), sauvegarde pré-wipe refusée par l'utilisateur | HIST |
| M5.5 | Commit `069693d`, tag annoté `v2.0.0`, publié ; rapport M5.5 non inclus dans le commit | HIST |
| spec §9 / M5.3-D | Aucun test/commit/install sans autorisation ; Motorola Moto G24 Power `ZT322P23HJ` = appareil de réception (ADB seulement ; gestes doigt/caméra/DnD non prouvés) | HIST |

## 13. Décisions « D01–D10 » (V2-00) et sort final

| Id | Décision V2-00 | Sort final |
|---|---|---|
| D01 | Stock : fractions 3 décimales, unités, zéro OK | REMPLACÉ (quarts → niveaux 1/½/¼/0) |
| D02 | Conversions g↔kg / mL↔L automatiques | ABANDONNÉ (aucune conversion ; mesures facultatives non livrées) |
| D03 | Pas de fusion auto sur le nom | VIGUEUR (choix explicite conserver/remettre à 1) |
| D04 | Abandonner vs suppression définitive confirmée | VIGUEUR |
| D05 | Historique d'achat minimal, partiel/complet | VIGUEUR (`purchase_events`) |
| D06 | Prix payé ≠ valeur du bien | VIGUEUR |
| D07 | PDF/JPEG/PNG/WebP 15 Mo ; facture = document | VIGUEUR (bouton « Reçus ») |
| D08 | Sélecteur Android, capture privée, WebP 1280/q80 | VIGUEUR (caméra non prouvée) |
| D09 | Mode « Organiser » ; déplacement distinct ; ordre migré V1 | REMPLACÉ (DnD appui long unique ; `sibling_order` conservé) |
| D10 | `.invbackup` V2 + médias ; import V1 ; pas de plafond fixe produit | VIGUEUR (plafond sécurité 512 Mio) |

---

# FIN DE RAPPORT

## A. Fichiers lus (45/45, intégralement)

`spécification-technique-préliminaire-v2` · `v2-00-consolidation-plan` · `m1.1-espaces-migration` · `m1.2-navigation-trois-espaces` · `m1.2-c-consolidation` · `m1.3-contextualisation-actions` · `m2.1-stock` · `m2.1-c-simplification-stock` · `m2.2-a-acheter` · `m3.1-mode-organiser` · `m4-1a-informations-avancees` · `m4-1b-champs-avances-biens` · `m4-2a-photo-principale` · `m4-2b-documents-justificatifs` · `m5-1-icones-automatiques` · `m5-2-sauvegarde-restauration-v2` · `m5-3-a-securisation-sauvegarde` · `m5-3-b-validation-fonctionnelle` · `m5-3-c-reception-motorola` · `m5-3-d-validation-finale-preflight` · `m5-4-livraison-officielle-cloture-v2` · `m5-5-cloture-git-v2` · `notes-version-2.0.0` · `git-01-c-corrections` · `ux-01-navigation-formulaires` · `ux-01-c-formulaires-clavier` (**fichier vide : 2 octets CRLF, aucun contenu**) · `ux-02-ergonomie-indicateurs` · `ux-03-consolidation-ergonomie` · `ux-arb-01-emplacement-racine-permanent` · `ux-arb-02-ancrage-visuel` · `ux-arb-02-expansion-details` · `ux-conv-01-audit-convergence-formulaires` · `ux-conv-02-convergence-ergonomique-modulaire` · `ux-corr-01-creation-quantite-organisation` · `ux-corr-02-organisation-unifiee` · `ux-corr-02-r-validation-tactile` · `ux-corr-02-r2-reorganisation-finale` · `ux-corr-03-simplification-biens` · `ux-corr-04-fiche-biens-unifiee` · `ux-corr-05-valorisation-tactile` · `ux-corr-06-compacite-alignement-biens` · `inter-01-consolidation-reserves` · `inter-02-consolidation-maturite-v2` · `inter-03-audit-residus-techniques` · `inter-03-c-assainissement-technique`.

Les sous-dossiers de preuves (`_m22_shots`, `_m31_shots`, `_ux*`, `_m53d`, `_m54`…) sont des images/artefacts : non lus (hors `*.md`).

## B. Décisions détaillées non évidentes (à ne pas perdre)

1. **Racine permanente** « Inventaire » : IDs fixes par espace, réparentage auto des anciennes racines, jamais renommée de force, `createNode` sans `parentId` interdit ; FAB global supprimé (UX-ARB-01).
2. **Expansion** : chevron ≠ ligne pour les bien-contenants (4 combinaisons enfants × détails) ; état initial = emplacements dépliés / contenants repliés ; sous-ligne placée avant les enfants (UX-ARB-02).
3. **Ancrage** : correction par ancrage haut + inset initial mesuré une seule fois, verrouillé ; conservation du Y de la ligne manipulée ; interdit de recentrer automatiquement ensuite.
4. **Stock = pur indicateur de proportion** (4 états), pas de quantité cumulable ; l'acquisition vers Stock n'incrémente pas, elle crée un produit à 1 ou propose conserver/remettre à 1. Colonnes `stock_unit='niveau'` et `unit_cost_cents` NULL sont des artefacts de compatibilité CHECK.
5. **Valorisation** : prix payé jamais recopié ; roulette par pas de 5 $ sans arrondi silencieux des anciennes valeurs ; « aucune valorisation » reste un état ; défaut Biens = `$` 0 à la création.
6. **Photo** : une seule, Biens seulement, 1280 px/WebP q80, copie unique sans dédup, nettoyage temporaires garanti ; **documents** fidèles octet pour octet ; suppression d'un bien nettoie les fichiers ; fichiers = `files/photos|documents/<uuid>`.
7. **Icônes** : exception `icon_key` jamais écrasée ; résolution à l'affichage ; aucune bibliothèque Paramètres ; dictionnaire non sauvegardé.
8. **Sauvegarde** : `format_version` (fichier) ≠ `schemaVersion` Drift (15) ≠ `data_schema_version` (3) ; journal à trois états ; recovery qui ne se fie plus à `committed` sans contrôler les fichiers ; plafond 512 Mio ; import V1 gardé sans médias.
9. **DnD final** : zones haut/centre/bas par ligne ; nest sur son parent actuel refusé ; scroll armé ~180 ms + `touchSlop` 56 ; aucun mode Organiser ; DnD toujours actif.
10. **Colonnes de ligne** : valorisation 56 / actions 40 ; cercles supprimés ; cœur/montant/niveau centrés sur un même axe.
11. **Cohérence de coquille de formulaire** : 48 dp, 12/6, titres externes, plus d'aides permanentes ; `InventoryParentField` dropdown mort-vivant.
12. **Règle de preuve** : tous les rapports UX récents (UX-CORR-02-R/R2…UX-ARB) sont « EN ATTENTE » côté tactile ; la seule validation utilisateur explicite écrite est INTER-02 (« Biens suffisamment complet pour un usage quotidien »). Stock/À acheter jamais validés par l'utilisateur.
13. **Caméra, ouverture de document, DnD au doigt, export SAF sur inventaire personnel, acquisition en réception finale** : jamais démontrés bout-en-bout sur appareil réel.

## C. Contradictions et incohérences internes à V2

- **C1 — Mode Organiser** : D09/M3.1 (mode dédié) → UX-03 retire → M5.3-B le rétablit comme « régression P1 » (ignorant que UX-03 l'avait retiré volontairement) → UX-CORR-01/02 → UX-CORR-02-R2 le supprime. Les notes 2.0.0 (« appui long/glisser-déposer ») et INTER-02/03 confirment l'état final ; mais INTER-03 R-07 constate que le plan `docs/Inventory-v2.md` (D09, critère §15.8) le présente encore comme référence.
- **C2 — Expansion initiale** : UX-03 « expansion initiale unique de tous les emplacements **et contenants** » ; UX-ARB-02 « expand-all supprimé, démarrage replié » puis (6047) « emplacements dépliés, contenants repliés ». Le texte « démarrage replié » du Diagnostic s'oppose au paragraphe « État initial (6047) » dans le **même** rapport.
- **C3 — Contrôle Stock dans l'arbre** : M2.1-C pastille/cercle à tap-cycle ; UX-02/UX-03 cercle 28–40 dp en Zone B ; UX-CORR-01 remplace par − / glyphe / + dans l'arbre ; UX-ARB-01 retire les encerclements (centrage « cœur / montant / niveau ») ; M5.3-B/C/D observent encore des « cycles de badge ». L'interaction finale dans l'arbre (tap-cycle vs stepper) n'est pas établie de façon univoque.
- **C4 — Unités/Stock** : spec §7.4/V2-00 D01–D02 (décimales, unités, conversions) vs M2.1 (quarts + unités + coût) vs M2.1-C (aucune unité/coût) ; le plan directeur a été « aligné » deux fois. Le ledger conserve `supply`/`consume` alors que les feuilles Approvisionner/Consommer/Corriger ont été supprimées.
- **C5 — Acquisition → Stock** : plan §5.4 (« la quantité augmente ») vs M2.1-C ; M2.2 tranche pour M2.1-C (plan à corriger).
- **C6 — Types de création** : M2.1 « contenant Stock = `item_container` sans quantité » et M2.2 « contenants to_buy sans quantité » vs UX-01 (« Stock/À acheter : trois choix inchangés ») vs UX-CORR-01/UX-CONV-02 (Stock/À acheter : Emplacement + produit/article uniquement ; contenant goods-only). Les données `item_container` éventuelles en Stock/À acheter restent supportées côté moteur.
- **C7 — Icônes** : « pas de sélecteur dans le formulaire de création (DÉCIDÉ) » (spec/V2-00) vs M5.1 qui ajoute un sélecteur (préfixe du champ Nom, créer/modifier) tout en omettant la bibliothèque Paramètres prévue.
- **C8 — Informations avancées** : M4.1-A/B construit préférence globale + section repliable + champs ; UX-CORR-03 retire 4 champs de l'UI ; UX-CORR-04 retire la section ; INTER-03-C supprime le widget. Reste : interrupteur Paramètres, `app_preferences`, `nodes.show_advanced`, colonnes `barcode_ref/purchase_*` sans effet UI (UX-CORR-04 le reconnaît). Non traité par INTER-03.
- **C9 — Plafond sauvegarde** : « pas de plafond fixe produit » (D10) vs plafond de sécurité 512 Mio (M5.2) — sémantiquement compatible mais à lire comme limite réelle.
- **C10 — Migration V1** : M1.2-C « la migration V1→V2 n'est plus une obligation de validation » vs M5.2/M5.3-A import V1 conservé et testé ; spec « IDs V1 préservés obligatoire ».
- **C11 — Statut des rapports UX** : UX-ARB-01/02, UX-CORR-02-R/R2…06, UX-CONV-02 restent « EN ATTENTE DE VALIDATION » alors que le produit est livré en 2.0.0 ; INTER-02 les « supplante en pratique » par la satisfaction sur Biens. Les valeurs de statut `VIGUEUR?` ci-dessus reflètent cela.
- **C12 — Cercles** : diamètre commun 40 (UX-02) → 28 visible/40 tactile (UX-03) → plus de cercle (UX-ARB-01) — seul le dernier est normatif.
- **C13 — Documents internes** : V2-00 cite `docs/rapport-v2/rapport-v2-00-consolidation-plan.md`, nom réel `v2-00-consolidation-plan.md` ; spec cite `docs/plan/` absent ; M2.2 mentionne un commit de consolidation `99bf5ff` jamais détaillé ; versionnement `1.0.15+2017` (jusqu'à 6049) vs `2.0.0+4051` release.
- **C14 — Fichier vide** : `ux-01-c-formulaires-clavier.md` ne contient rien, alors que UX-01/UX-02 s'y réfèrent (« UX-01-C préservée », centrage dynamique −351 px corrigé) : la décision UX-01-C n'est connue que par ces renvois.
- **C15 — Dates** : M2.1-C daté 17 nov (après M2.1 du 18) ; M1.2-C daté 17–18 nov.

## D. Limites de cette extraction

- Lecture documentaire uniquement : aucun contrôle du code, de `docs/Inventory-v2.md` ni de la base ; les statuts sont déduits des rapports V2 seuls.
- Les captures/dumps (`_m*`, `_ux*`) n'ont pas été examinés.
- Aucune décision V3/V4 n'a été inférée ; le mapping ARB/TAC/BIE/STO/ACH/ACT/FIC/RAP/ICO/CHR/NAV/SAU/OBJ/REC est indicatif (`RAP`, `CHR`, `REC` : aucun contenu en V2 ; `ACT` : seulement l'objectif et les actions d'achat).
