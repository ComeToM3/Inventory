# V4-REF-06-C1 — Extraction des décisions V1 (`docs/rapport-v1/*.md`)

Mandat : documentaire, lecture seule. Aucun fichier du dépôt modifié, aucun commit.
Niveau de preuve de cet extrait : **lu intégralement** (38/38 fichiers, contenu complet). Les statuts « retenu / remplacé / retiré / incertain » sont **déduits de la chronologie interne V1** (DEV-01 → DEV-34), pas d'un croisement avec le code ni avec les documents V2–V4 (non lus ici).

**Légende statut**
- **retenu** : dernière décision connue de V1, non contredite plus tard dans V1.
- **remplacé (→ X)** : supplanté par une décision V1 ultérieure (X).
- **retiré** : abandonné explicitement.
- **incertain** : réserve ouverte, non arbitrée, ou décision citée mais source absente.
- « Source » = nom de fichier sous `docs/rapport-v1/` (abrégé `dev-NN` = `rapport-dev-NN.md`).

**Remarque de cadrage** : V1 ne contient **aucun** espace Stock, À acheter, Actions, ni rappels/notifications. Tout le contenu relève de Biens + socle arborescent + fiches + sauvegarde + chrome. Les préfixes proposés (ARB, TAC, BIE, FIC, REC, HIS, BAK, CHR, NAV, PAR, DON, ICO) sont des **suggestions de rattachement**, pas des IDs existants.

---

## 0. Chaîne d'évolution (pour lire les statuts)

| Sujet | Séquence V1 |
|---|---|
| Navigation | 4 onglets (dev-04) → 3 onglets + Paramètres en menu (dev-13-5) → **page unique + AppBar + ⋮ (dev-20)** |
| Types de nœuds | 4 types : emplacement / contenant / bien / bien-contenant (dev-02/03) → **3 types** (dev-17) → conversion simple↔contenant (dev-32) |
| Consultation d'un nœud | page fiche (dev-07) → fiche dépliable + édition inline (dev-23) → sous-ligne compacte (dev-24) → cycle d'expansion 3 puis 4 clics + édition par page de création réutilisée (dev-25/26) |
| Déplacement | écran « Déplacer » par sélecteur (dev-08) → bouton Déplacer côte à côte avec Modifier (dev-20) → écran retiré, **glisser-déposer** (dev-22…26) + champ Position dans le formulaire (dev-21) |
| Catégories / description | introduites (dev-02/09) → **retirées** (dev-17) |
| Création | formulaire minimal type+nom (dev-06) → fiche complète immédiate (dev-17) → fiche compacte ordre Position/Quantité/Valorisation/Nom (dev-19) |
| Messages | SnackBar bas (dev-11) → SnackBar haut (dev-21) → **MaterialBanner** (dev-29) |
| Valeur par défaut d'un bien | 0 $ CAD (dev-03/06) → **aucune valorisation** (dev-17) |

---

## 1. Fiches — ARBRE (socle hiérarchique)

**[ARB-01] Hiérarchie, racines, profondeur**
- Source : dev-03, dev-05
- Domaine : arbre / données
- Décision : seuls les **emplacements** peuvent être racines. Chaîne du parent vérifiée jusqu'à une racine emplacement active, avec détection de boucle, **sans profondeur maximale** (test : 6 niveaux). Liste visible aplatie, sans limite logique de profondeur ; seule l'indentation est plafonnée.
- Statut : retenu
- Mots-clés : racine, canBeRoot, profondeur illimitée, invalidHierarchy, aplatissement

**[ARB-02] Placements permis**
- Source : dev-03 §H
- Domaine : arbre / biens
- Décision : tout type sous tout parent « capable de contenir », y compris un emplacement sous un contenant. Aucune restriction supplémentaire inventée. Parent doit exister, être actif, capable de contenir (`parentNotFound`, `parentInactive`, `parentCannotContain`).
- Statut : retenu (la notion « contenant » devient « bien-contenant » après dev-17 ; pas de re-statuation explicite du cas emplacement sous bien-contenant — voir §7 incertitudes)
- Mots-clés : capacité de contenir, parentCannotContain, emplacement sous contenant

**[ARB-03] Anti-cycle et déplacement**
- Source : dev-03, dev-08
- Domaine : arbre
- Décision : auto-parent et cycles indirects refusés **avant** toute écriture (`cycleDetected`). `moveNode` ne modifie que `parent_id` ; descendants et associations suivent sans réécriture. Un emplacement peut redevenir racine. Un nœud retiré ne peut ni être déplacé ni recevoir d'enfant.
- Statut : retenu (autorité = moteur ; l'UI DnD ajoute `canAcceptDrop` en miroir)
- Mots-clés : moveNode, cycleDetected, descendants suivent, racine

**[ARB-04] Chargement et cache d'arbre**
- Source : dev-05, dev-06, dev-07, dev-08, dev-09
- Domaine : arbre
- Décision : racines et enfants actifs chargés **à la demande**, conservés en mémoire pendant la session. Après une écriture confirmée : seule la branche concernée (racines ou enfants du parent) est relue ; branches ouvertes et défilement conservés. Versions de lecture par parent pour invalider les instantanés antérieurs (déplacement, écriture). Écriture confirmée **jamais** présentée comme échouée si seule la relecture échoue (erreur de relecture distincte + réessai). Pas de nœud fantôme.
- Statut : retenu
- Mots-clés : cache, relecture ciblée, invalidation, lecture obsolète, écriture confirmée vs relecture, loadRoots

**[ARB-05] État d'ouverture non persisté**
- Source : dev-07
- Domaine : arbre
- Décision : l'ouverture des branches n'est pas persistée entre processus ; seulement pendant la session (« périmètre de session »).
- Statut : retenu (aucune décision contraire)
- Mots-clés : session, expansion, persistance UI

**[ARB-06] États vide / chargement / erreur / auto-guérison**
- Source : dev-05, dev-15, dev-16
- Domaine : arbre / chrome
- Décision : états chargement, vide (« Aucun emplacement… » + bouton Ajouter), erreur de lecture avec **Réessayer**, message sans détail technique. Si `roots == null` sans chargement → rechargement automatique (anti-arbre blanc). Démarrage « unreliable » (récupération) offre Réessayer.
- Statut : retenu
- Mots-clés : état vide, réessayer, self-heal, recovery unreliable

**[ARB-07] Ordre d'affichage des enfants**
- Source : dev-28
- Domaine : arbre
- Décision : dans `getChildren` : **biens simples d'abord**, puis emplacements / biens-contenants ; tri alphabétique **dans** chaque groupe. Aucune modification de `parent_id`. Racines (emplacements seuls) inchangées. Pas de tri manuel ni de migration. Cause : l'ancien tri par nom seul intercalait un sous-emplacement entre des biens.
- Statut : retenu (l'ordre alphabétique est celui de SQLite — binaire ; tri localisé non spécifié, dev-03 ; la capitalisation d'affichage dev-32 ne le change pas)
- Mots-clés : tri, _byTreeDisplay, biens avant emplacements, ordre binaire

**[ARB-08] Cycle d'expansion par clic (4 clics)**
- Source : dev-25 (3 clics), dev-26 (4 clics)
- Domaine : arbre / tactile
- Décision : chevron **et** corps de ligne appellent le même cycle (état par `node.id`, phases `closed → children → info → childrenKeep → closed`).
  - Parent avec enfants : clic 1 = enfants ; clic 2 = enfants + sous-ligne (✎) ; clic 3 = enfants seuls (sous-ligne masquée) ; clic 4 = fermé.
  - Feuille / contenant sans enfant chargé (`loadedChildCount == 0`) : clic 1 = sous-ligne ; clic 2 = fermé.
  - `+` enfant indépendant du cycle.
- Statut : retenu ; la version à 3 clics (dev-25) est **remplacée (→ dev-26)**. Version dev-23 « chevron = enfants seulement, corps = fiche » **remplacée (→ dev-25)**.
- Mots-clés : _cycleExpand, _RowPhase, childrenKeep, expandAndLoadChildren, 4 clics

**[ARB-09] Sous-ligne de consultation**
- Source : dev-24, dev-25
- Domaine : arbre / fiches
- Décision : consultation = **une seule sous-ligne** horizontale `info · info` + icône ✎, sans fond « carte », sans répétition du nom ni du prix, sans « Aucune valorisation », sans Supprimer. Exemples : bien `Qté : 1 · Ess2`, emplacement racine `Emplacement`, emplacement imbriqué `Ess2 → Dest`. ✎ ouvre `InventoryCreationScreen(existing: node)`.
- Statut : retenu
- Mots-clés : InventoryInlineSheet, sous-ligne, ✎, consultation compacte, pas de carte

**[ARB-10] Ligne fermée sobre**
- Source : dev-24
- Domaine : arbre / graphique
- Décision : fond transparent (sauf survol DnD), pas de carte, espacement d'origine (régression visuelle dev-23 corrigée : fond `selectedRow`/`mintSoft`, `bottom: 4`, padding supplémentaire). Éléments de ligne : chevron · icône de type · nom · sous-titre/total · prix · `+` enfant.
- Statut : retenu
- Mots-clés : selectedRow, mintSoft, régression visuelle, ligne originale

**[ARB-11] Grille de colonnes de la ligne (cartésienne)**
- Source : dev-34 (cite DEV-33, absent du dossier)
- Domaine : arbre / graphique
- Décision : une grille unique par ligne, indépendante du type : **Zone A** (indentation + chevron + icône + nom + sous-titre, `Expanded`, seule zone indentée) ; **Zone B** montant propre, largeur fixe 72 (× text scaler), aligné à droite ; **Zone C** bouton `+` ou vide, largeur fixe 40 **toujours réservée**. `+` hors du `LongPressDraggable`. Prix vide → Zone B vide mais réservée ; pas de `0 $` inventé. Pas de défilement horizontal.
- Statut : retenu
- Mots-clés : _priceColumnWidth 72, _actionColumnWidth 40, alignement montants, grille, text scaler

**[ARB-12] Indentation**
- Source : dev-05, dev-34, double-screening
- Domaine : arbre / graphique
- Décision : indentation plafonnée. Valeur observée v1.0.11 : 14 px (screening). DEV-33 (non lu) cité par dev-34 : `_indentPerLevel = 8`, `_maxVisualIndent = 48`, appliquée **uniquement** en Zone A.
- Statut : retenu (8/48) ; 14 px **remplacé (→ DEV-33)** ; source DEV-33 absente → valeurs reprises de dev-34
- Mots-clés : indentation compacte, _indentPerLevel, plafond visuel

**[ARB-13] Noms longs**
- Source : dev-32, dev-34
- Domaine : arbre / données
- Décision : arbre : `maxLines: 1` + ellipse ; la zone A cède l'espace aux colonnes B/C (pas de chevauchement). Nom complet dans le champ de modification. Voir aussi [BIE-09].
- Statut : retenu
- Mots-clés : ellipsis, maxLines, nom long

**[ARB-14] Totaux financiers de sous-arbre**
- Source : dev-13-6, dev-14, dev-32, dev-34
- Domaine : arbre / biens
- Décision : `InventoryEngine.getSubtreeFinancialTotals` fait autorité. Périmètre d'un nœud = lui-même (si bien financier) + **tous les descendants actifs** ; contribution d'un bien = `cents × quantité` entier ; **exclus** : biens retirés, supprimés, valorisations sentimentales (jamais converties). Pas de double comptage (CTE récursive, garde anti-cycle). Indépendant de l'expansion UI (SQL, branche fermée incluse). Débordement int64 contrôlé → `SubtreeFinancialOverflow` (message court, pas de dialogue). Aucune contribution → libellé **« Sans valeur financière »** (distinct de `0,00 $ CAD`). Ligne : **sous-titre gris = total sous-arbre ; trailing (Zone B) = valeur propre**. Exemple : bureau 120 $ + moniteur 250 + clavier 5 + souris 10 → sous-arbre 385 $, valeur propre 120 $. Actualisé après modification, déplacement, restauration.
- Statut : retenu pour le calcul. Le libellé « Sans valeur financière » et le format `1 × 120,00 $ CAD` : **incertain** (cf. dev-17/29 qui ne montrent « rien » ou `N $` seul ; voir C-09)
- Mots-clés : totaux, getSubtreeFinancialTotals, sentimental exclu, overflow, valeur propre vs sous-arbre

**[ARB-15] Compteur `(n)`**
- Source : dev-13-6, dev-14 (A1), dev-16 (R1), dev-25
- Domaine : arbre
- Décision : `(n)` = nombre d'enfants **directs déjà chargés**, pas le total de descendants ; peut rester affiché après repli (cache). Défaut P3 connu, « amélioration UX souhaitable », non corrigé dans le dossier.
- Statut : incertain (ouvert)
- Mots-clés : compteur, loadedChildCount, ambiguïté pédagogique

**[ARB-16] Alignement bas de l'arbre (zone pouce)**
- Source : dev-20, dev-17, double-screening Partie II
- Domaine : arbre / tactile
- Décision : liste courte = groupe de lignes **en bas** (ordre naturel, sans `reverse`) ; liste longue = `SingleChildScrollView` + `minHeight` + `Align.bottomCenter` (défilement normal). Le vide en haut est **volontaire**.
- Statut : retenu (explicitement protégé : « ne pas inverser l'alignement pouce »)
- Mots-clés : thumb zone, bottomCenter, liste courte, vide haut voulu

**[ARB-17] Navigation Recherche → arbre**
- Source : dev-23, dev-10
- Domaine : arbre / recherche
- Décision : un résultat de recherche déclenche `revealNode` + `openDetailFor` dans l'arbre (remplace l'ouverture d'une page de fiche). Un déplacement depuis Recherche ne développe pas les branches de l'Inventaire.
- Statut : retenu (non rejoué à l'écran après dev-23 ; voir prod-readiness)
- Mots-clés : revealNode, openDetailFor, recherche → arbre

**[ARB-18] Ouverture d'un bien au tap (historique de décision)**
- Source : dev-05, dev-07, dev-13-5, dev-14
- Domaine : arbre / fiches
- Décision : dev-07 : tap sur contenant = déplier ; tap sur bien simple = fiche. dev-13-5/14 : A2 « tap sur un bien ouvre la fiche, sélection sans navigation non séparée » (P3 reporté).
- Statut : remplacé (→ cycle ARB-08)
- Mots-clés : tap, sélection vs ouverture

---

## 2. Fiches — TACTILE / INTERACTION

**[TAC-01] Glisser-déposer (déplacement)**
- Source : dev-22, dev-23, dev-26, dev-34
- Domaine : tactile / arbre
- Décision : **appui court** sur le corps = cycle d'expansion ; **appui long** = saisie `LongPressDraggable`. Appui long : 280 ms (dev-23) → **450 ms** (dev-26) pour séparer du clic d'expansion. Draggable posé **uniquement sur l'en-tête de ligne** (pas sur le formulaire déplié). `pointerDragAnchorStrategy` ; feedback en `rootOverlay: true` (non découpé par le scroll). Survol d'une cible valide → **surbrillance menthe**. Survol prolongé (~650 ms) d'une branche fermée → `expand` sans commit. Bords de la liste → **auto-scroll**. Dépôt valide → `InventoryTreeController.moveNode` → bannière haut « Élément déplacé. ». Même parent → no-op. Dépôt hors cible / invalide → aucune écriture. Destinations : emplacement, bien-contenant, **cible « Racine de l'inventaire »** si `canBeRoot`. Refus : bien simple, soi-même, descendants/cycles (moteur + `canAcceptDrop`). Le bouton `+` reste hors du draggable. En édition active : `maxSimultaneousDrags: 0` sur la ligne.
- Statut : retenu (seuils 450 ms / 650 ms ; 280 ms remplacé)
- Mots-clés : LongPressDraggable, DragTarget, hover expand, auto-scroll, rootOverlay, canAcceptDrop, racine de l'inventaire, déplacement

**[TAC-02] Correctif de course du DnD (invariant d'implémentation)**
- Source : dev-23
- Domaine : tactile
- Décision : le dépôt se fait sur **`details.data`**, jamais sur l'état `_dragging` (qui était vidé par `onDragEnd` avant `onAccept` et faisait abandonner silencieusement le dépôt).
- Statut : retenu
- Mots-clés : details.data, onAccept, race condition, dépôt silencieux

**[TAC-03] Limites de preuve du DnD**
- Source : dev-22, dev-23, dev-26, dev-28, dev-31
- Domaine : tactile
- Décision : DnD validé uniquement par `adb shell input motionevent` (DOWN + pause + MOVE/UP) ; `input swipe` / `draganddrop` **ne déclenchent pas** le long-press Flutter. Jamais confirmé « au doigt » par le propriétaire (D5 « en attente » dans dev-31). Hover-expand, auto-scroll, refus visuel cycle : **non vérifiés**.
- Statut : incertain (réserve produit ouverte)
- Mots-clés : preuve tactile, motionevent, validation au doigt, D5

**[TAC-04] Retour Android prédictif et garde de formulaire**
- Source : dev-17, dev-18
- Domaine : tactile / nav
- Décision : `android:enableOnBackInvokedCallback="true"` ; formulaires en `PopScope` : `canPop = false` si modifications non enregistrées → dialogue d'abandon (partagé création/édition). Pile Navigator inchangée, pas de geste custom inversé.
- Statut : retenu (geste balayage « non filmé parcours par parcours »)
- Mots-clés : predictive back, PopScope, confirmDiscardChanges, abandon

**[TAC-05] Zone pouce des formulaires (`InventoryThumbBody`)**
- Source : dev-17, dev-18, dev-20, dev-21, double-screening B
- Domaine : tactile / chrome
- Décision : si hauteur > 520 et clavier fermé → contenu aligné en bas ; sinon défilement naturel ; padding clavier respecté. Appliqué : état vide, type picker, création, Paramètres (Sauvegarder/Restaurer en bas), consultation. Actions principales en bas d'écran (Modifier en bas dès dev-18). Champ Nom en bas du formulaire (IME/pouce) = **voulu**.
- Statut : retenu
- Mots-clés : InventoryThumbBody, pouce, clavier, bas d'écran, seuil 520

**[TAC-06] Clavier et saisie**
- Source : dev-09, dev-32, double-screening
- Domaine : tactile
- Décision : `TextCapitalization.sentences` conservé (aide, non garantie) ; action clavier « suivant » dans le formulaire (dev-09, non rejouée) ; `adjustResize`.
- Statut : retenu
- Mots-clés : IME, textCapitalization, adjustResize

**[TAC-07] Accessibilité de base**
- Source : dev-04, dev-29, app-completeness
- Domaine : tactile / chrome
- Décision : stepper `−`/`+` avec tooltips FR « Diminuer/Augmenter la quantité » et état désactivé exposé ; message bandeau avec bouton « Fermer le message » ; textes jusqu'à 1,5× et 2× sans débordement observé (dev-04, ancienne barre d'onglets ; zones de commande mesurées ~103×80 dp ; libellés de `NavigationBar` plafonnés à 1,3× par Material — barre désormais retirée). Revue TalkBack complète **non faite**.
- Statut : retenu (TalkBack : incertain)
- Mots-clés : a11y, tooltip, semantics, TalkBack, text scale

**[TAC-08] Notifications de confirmation (messages)**
- Source : dev-11, dev-21, dev-29
- Domaine : tactile / chrome
- Décision : messages de résultat **en haut**, sous l'AppBar, pour ne pas masquer les actions du bas (`showInventoryMessage` / `showInventoryMessageOn`). Forme : SnackBar flottant haut (dev-21) → **MaterialBanner** sous AppBar avec fermeture explicite + disparition auto ~3 s (dev-29), sémantique bornée `[0,182][720,301]`. Messages backup/restore : bandeau haut **en plus** du texte de statut Paramètres.
- Statut : retenu (MaterialBanner) ; SnackBar bas **remplacé (→ dev-21)** ; SnackBar haut **remplacé (→ dev-29)**
- Mots-clés : MaterialBanner, showInventoryMessage, auto-dismiss 3 s, notification haut

---

## 3. Fiches — BIENS (types, valorisation, sortie)

**[BIE-01] Trois types de nœuds**
- Source : dev-17, dev-18, dev-22, dev-32
- Domaine : biens
- Décision : `NodeType` = `location` / `item` / `item_container` ; CHECK SQL v4. Libellés UI : **Emplacement / Bien simple / Bien-contenant**. Contenant autonome retiré (anciens `container` → `item_container`, qté 1, valorisation nulle). Filtres de recherche : « Biens simples » et « Biens-contenants » distincts. **Aucun quatrième type** (dev-32 le confirme).
- Statut : retenu ; 4 types (dev-02/03/06) **retirés**
- Mots-clés : NodeType, item_container, contenant retiré, 3 types

**[BIE-02] Conversion bien simple ↔ bien-contenant**
- Source : dev-32
- Domaine : biens / fiches
- Décision : en modification, sélecteur **« Nature du bien »** (`SegmentedButton` Bien simple / Bien-contenant). `convertItemKind` dans la même transaction (`updateAndOptionallyMove`). Simple → contenant : toujours possible, même id/nom/qté/valorisation/parent. Contenant → simple : seulement **sans enfant**, sinon `nodeHasChildren` + message « Retirez ou déplacez d'abord le contenu avant de passer en bien simple. ». Enfants jamais déplacés ni supprimés automatiquement. Création directe en bien-contenant reste possible. Icône « valise » + bouton `+` après conversion.
- Statut : retenu ; « type immuable » (dev-03 §H) **remplacé (→ dev-32)** ; cas bloqué prouvé par tests moteur seulement (capture non nette)
- Mots-clés : convertItemKind, nature du bien, SegmentedButton, bien valorisé avec enfants

**[BIE-03] Un bien valorisé peut contenir (valorisation + contenance)**
- Source : dev-32
- Domaine : biens
- Décision : le besoin « bureau 120 $ contenant moniteur/clavier/souris » (ou voiture valorisée) = **bien-contenant valorisé**, qui est déjà `isItem` (qté+valorisation) **et** `canContain`. Total sous-arbre = propre + enfants une fois (385 $).
- Statut : retenu
- Mots-clés : bien-contenant valorisé, 385 $, pas de 4ᵉ type

**[BIE-04] Valorisation exclusive : aucune / financière / sentimentale**
- Source : dev-03, dev-09, dev-17, dev-18, dev-19
- Domaine : biens / fiches
- Décision : une valorisation est **soit** financière (CAD, entier de cents ≥ 0, montant **unitaire**) **soit** sentimentale (entier 1–5), **soit aucune**. Changer de mode **efface** l'ancienne valeur (dans la même écriture) ; retour au financier propose vide/0 sans réapparition de l'ancienne valeur. `aucune` ≠ `0 $` : `valuation == null` → rien n'est affiché ; `FinancialValuation(0)` saisi explicitement → affiché. Défaut à la création d'un bien : quantité 1, **pas de valorisation** (schéma v4 : `value_mode IS NULL` autorisé). Colonnes de mode inactives nulles. Saisie décimale convertie en cents sans flottant.
- Statut : retenu ; défaut « 0 $ CAD » (dev-03/06) **remplacé (→ dev-17)**
- Mots-clés : FinancialValuation, SentimentalValuation, valuation null, aucune valorisation, cents, exclusivité

**[BIE-05] Quantité et total exact**
- Source : dev-03, dev-07, dev-09
- Domaine : biens
- Décision : quantité entière ≥ 1, biens seulement. Total = quantité × unitaire en entier ; dépassement 64 bits → `financialTotalOverflow`, **jamais arrondi**, refusé à la création, à la modification de quantité, du montant, et à l'enregistrement groupé (le couple **final** est validé). Total recalculé pendant l'édition ; dépassement bloque l'enregistrement.
- Statut : retenu
- Mots-clés : overflow, totalForQuantity, invalidQuantity, int64

**[BIE-06] Sentimental non additionné**
- Source : dev-13-6, dev-32
- Domaine : biens
- Décision : la valeur sentimentale n'est jamais convertie ni additionnée aux dollars ; elle ne contribue pas aux totaux.
- Statut : retenu
- Mots-clés : sentimental, ♡, pas d'agrégation

**[BIE-07] Catégories et description : abandonnées**
- Source : dev-17, dev-22
- Domaine : biens / fiches
- Décision : catégories (API moteur, UI, filtres, modèle `InventoryCategory`) et champ **description** retirés. Tables `categories` / `node_categories` vidées par migration, conservées vides (forme des sauvegardes) ; colonne `description` conservée, forcée à NULL ; payload de sauvegarde accepte encore les listes et les ignore. Aucun texte « catégorie » ne subsiste (filtres, backup). Le champ « état » (condition) : dev-21 indique seulement que l'ancienne UI d'édition (condition, switches, slider) n'a pas été portée sur le modèle dev-19 ; sa suppression n'est **jamais énoncée comme décision** (incertain).
- Statut : **retiré** (dettes P3 : tables et colonne encore au schéma)
- Mots-clés : catégories, description, condition/état, dette de forme backup, schéma v4

**[BIE-08] Sortie d'inventaire : Retirer vs Supprimer**
- Source : dev-03, dev-11, dev-26
- Domaine : biens / historique
- Décision : **Retirer** (biens et biens-contenants seulement) = motif obligatoire **Perte / Don / Bris / Vente**, date, détachement du parent (`parentId = null`), informations/valeur conservées ; nœud retiré inactif (non modifiable, non déplaçable, sans enfant) ; confirmation distincte avec nom + motif. **Supprimer** = fiche créée par erreur, irréversible, confirmation avec nom, aucune trace. D02 : retrait/suppression d'un nœud ayant un enfant **refusé** (`nodeHasChildren` / `cannotWithdrawWithChildren`), sans cascade ni déplacement automatique. Emplacement : Supprimer seulement. Bien déjà retiré : non supprimable (`nodeInactive`).
- Statut : retenu ; restrictions « retiré non supprimable / non modifiable / sans réactivation » = **choix conservateurs jamais arbitrés explicitement** (dev-03 H, rappelé dev-11) → incertain côté arbitrage produit
- Mots-clés : withdrawItem, deleteNodePermanently, D02, D07, motifs, nodeInactive, pas de restauration

**[BIE-09] Règles de nom**
- Source : dev-03, dev-32, double-screening
- Domaine : biens / données
- Décision : nom rogné, refusé si vide (y compris espaces Unicode). **Limite de saisie 80** caractères ; un nom historique > 80 peut être re-sauvegardé identique, un nouveau nom > 80 est refusé ; aucune troncature en base. **Capitalisation** (`InventoryName.display` / `normalizeForStorage`) : trim ; si le nom contient déjà une majuscule → inchangé (`iPhone`, `USB-C`, `4K`, `eBay`, `macOS`) ; sinon première lettre en majuscule seulement. Appliquée à l'**affichage** (arbre, recherche, positions, historique, retirés) et à l'**écriture seulement quand le nom change** (pas de migration de masse ni de réécriture à l'import/restore).
- Statut : retenu (voir C-03 : contredit la recommandation du double screening « ne pas muter en base »)
- Mots-clés : InventoryName, nameTooLong, capitalisation, marques/sigles, 80 caractères

**[BIE-10] Retrait accessible dans l'UI (régression/rétablissement)**
- Source : prod-readiness (PR-01), dev-26
- Domaine : biens / fiches
- Décision : après suppression des pages détail/édition (dev-23), l'action Retirer n'était plus atteignable (P1). Rétablie dans la page de modification (dev-26) en **2ᵉ rangée** : `Retirer de l'inventaire` (biens) | `Supprimer`.
- Statut : retenu
- Mots-clés : PR-01, régression D07, deuxième rangée d'actions

---

## 4. Fiches — FICHES / FORMULAIRES

**[FIC-01] Création : fiche complète immédiate, trois types**
- Source : dev-17, dev-19
- Domaine : fiches
- Décision : FAB → choix du type (exactement 3 cartes ; contexte « Dans : <parent> » conservé) → fiche complète immédiate. Titres : « Nouveau bien simple » / « Nouveau bien-contenant » / « Nouvel emplacement ». Cartes de type : icône + titre + exemple + chevron (dev-13-5).
- Statut : retenu ; formulaire minimal « type + nom » (dev-06) **remplacé (→ dev-17)**
- Mots-clés : InventoryTypeChoiceCard, FAB, type picker, fiche complète

**[FIC-02] Ordre des champs et barre d'actions**
- Source : dev-19, dev-21
- Domaine : fiches
- Décision : **bien** : Position → Quantité → Valorisation → Nom → barre `Annuler | + | Créer`. **Emplacement** : Position → Nom → `Annuler | Créer` (sans quantité, valorisation ni `+` central). Édition : même ordre, sans `+` central ; barre `Annuler | Enregistrer`. Un composant partagé `InventoryActionBar` (2 ou 3 actions configurables).
- Statut : retenu
- Mots-clés : InventoryActionBar, Position/Quantité/Valorisation/Nom, ordre des champs

**[FIC-03] Champ Position (sélecteur de parent in-fiche)**
- Source : dev-19, dev-21, dev-29, dev-22
- Domaine : fiches / arbre
- Décision : Position = **liste déroulante dans la fiche** (plus de page de sélection), `InventoryParentField`, candidats `listContainmentCandidates` (hors sous-arbre en édition), `+` à côté pour créer un emplacement. Rendu `DropdownMenu` Material 3 (dev-29) avec **indentation par profondeur** et libellé fermé court ; menu sous le champ sans recouvrir « Position ». Le changement de Position en édition suit les mêmes règles moteur.
- Statut : retenu ; `DropdownButtonFormField` plat (UI-001) **remplacé (→ dev-29)** ; écran « Déplacer » séparé **retiré** (dev-22)
- Mots-clés : InventoryParentField, DropdownMenu, depth, Position, parent selector

**[FIC-04] `+` Position (création rapide d'emplacement)**
- Source : dev-19
- Domaine : fiches
- Décision : `+` ouvre la fiche emplacement → enregistre → revient avec **parent = nouvel emplacement** ; données du bien conservées ; annulation sans effet. Disponible pour biens et biens-contenants.
- Statut : retenu
- Mots-clés : création rapide, + position, emplacement imbriqué

**[FIC-05] `+` central (création en série)**
- Source : dev-19
- Domaine : fiches
- Décision : mêmes validations que Créer → enregistre → **attend le succès** → réinitialise nom / quantité 1 / valorisation aucune → **conserve la position** → reste sur la fiche. Échec : pas de reset. Absent pour un emplacement.
- Statut : retenu
- Mots-clés : saisie en série, + central, reset après succès

**[FIC-06] Ligne de valorisation `$` / `♡` / valeur**
- Source : dev-19, dev-21
- Domaine : fiches / icônes
- Décision : composant `InventoryValuationField` : `$` | `♡` | champ numérique ; **toggle exclusif** ; re-toucher le mode actif = aucune valorisation ; changement de mode efface le champ ; financier CAD (y compris `0` saisi) ; sentimental entier 1–5 ; vide ≠ 0 auto. Mode sentimental proposé à la création depuis dev-18 (absent en dev-17).
- Statut : retenu
- Mots-clés : InventoryValuationField, $, ♡, toggle, sentimental à la création

**[FIC-07] Modification = même page que la création**
- Source : dev-21, dev-23, dev-25
- Domaine : fiches
- Décision : édition via `InventoryCreationScreen(existing: node)` (titre « Modifier Bien simple »), champs préremplis, sans nouvel écran ni formulaire inline (l'édition inline de dev-23 est **remplacée → dev-25**). Après enregistrement : retour + bannière haut. Abandon protégé. Fiche « retiré » non retouchée.
- Statut : retenu ; pages détail/édition/controller dédiés **retirés** (dev-22/23)
- Mots-clés : existing:, réutilisation, page unique création/édition, NodeEditScreen supprimé

**[FIC-08] Atomicité édition + déplacement**
- Source : dev-26 ; contexte dev-08 (screening), prod-readiness PR-02
- Domaine : fiches / données
- Décision : l'enregistrement d'une modification avec changement de Position est une **transaction moteur unique** (`updateAndOptionallyMove`, `saveEditedNode`) ; si le déplacement échoue, les champs ne sont pas persistés ; pas de succès trompeur. (Avant : `updateItemDetails` puis `moveNode` séparés = état partiel possible.) Même mécanisme pour la conversion de nature.
- Statut : retenu
- Mots-clés : updateAndOptionallyMove, saveEditedNode, atomicité, transaction composée

**[FIC-09] Garde-fous de soumission**
- Source : dev-06, dev-07, dev-08, dev-09, dev-11, dev-16
- Domaine : fiches
- Décision : nom vide refusé ; confirmation avant abandon d'une saisie ; double soumission empêchée (y compris double appui dans un dialogue de confirmation : réponse unique) ; échec d'écriture conserve la saisie et permet le réessai ; message de succès seulement après écriture réellement confirmée ; garde anti-double ouverture de la création ; `catch` large (y compris `Error`) pour ne pas bloquer sur « Création… » ; mapping `DriftRemoteException` → codes métier.
- Statut : retenu
- Mots-clés : double soumission, DriftRemoteException, saisie conservée, succès réel

**[FIC-10] Position des actions de fiche**
- Source : dev-18, dev-20, dev-24, dev-26
- Domaine : fiches
- Décision : actions regroupées en bas (dev-18) ; Modifier | Déplacer côte à côte (dev-20, ensuite Déplacer supprimé) ; **Supprimer uniquement en mode Modifier**, jamais en consultation ; 2ᵉ rangée Retirer | Supprimer ; style destructif et confirmation nommée pour Supprimer.
- Statut : retenu (Déplacer retiré, voir TAC-01)
- Mots-clés : Supprimer en modification, rangées d'actions, style destructif

**[FIC-11] Fiche d'un bien retiré (historique)**
- Source : dev-11, dev-32
- Domaine : fiches / historique
- Décision : lecture seule ; propriétés encore persistées (nom, type, motif, date, quantité, valeur) ; **pas de chemin** (`getPath` exige un nœud actif) ni d'emplacement inventé ; sans action d'édition.
- Statut : retenu
- Mots-clés : WithdrawnNodeDetails, historique lecture seule, pas de chemin

---

## 5. Fiches — RECHERCHE, HISTORIQUE (transverses → BIE / ARB)

**[REC-01] Recherche par nom + filtres**
- Source : dev-10, dev-13-5, dev-17, dev-22, dev-29
- Domaine : recherche (rattachement suggéré ARB / BIE)
- Décision : `InventoryEngine.searchNodes` transactionnel (SELECT SQLite, récursion pour descendants et chemins). Nom : sous-chaîne, insensible à la casse, **accents significatifs**, `%` et `_` littéraux. Nœuds **actifs** seulement (retirés exclus ; pas de recherche dans l'historique). Filtres combinables : type, branche (descendants actifs, **sans** le nœud choisi), réinitialisation. Résultats dédupliqués : nom, type, **chemin complet**, badge `qté × montant` ou sentimental (dev-13-6). Saisie temporisée ; réponses obsolètes ignorées ; réessai en erreur ; critères conservés au retour. Chips : Tous / Biens simples / Biens-contenants / Emplacements ; panneau « Autres filtres » (branche). Catégorie : filtre **retiré**.
- Statut : retenu (filtre catégorie retiré → dev-17)
- Mots-clés : searchNodes, EXISTS, chemin, chips, autres filtres, debounce

**[REC-02] Chemin du résultat = ancêtres seulement**
- Source : dev-29 (UI-004)
- Domaine : recherche
- Décision : le chemin affiché retire le dernier segment s'il égale le nom du résultat (`Ess26 → Boite` et non `Ess26 → Boite → cable_usb`) ; correction de **présentation** (le CTE SQL inclut le nom).
- Statut : retenu
- Mots-clés : full_path, chemin ancêtres, redondance

**[REC-03] Chips coupés**
- Source : dev-29 (UI-003)
- Domaine : recherche / graphique
- Décision : rangée de chips scrollable horizontalement avec padding de fin 24 ; le chip « Emplacements » est entièrement atteignable après défilement ; troncature initiale tolérée.
- Statut : retenu
- Mots-clés : chips, scroll horizontal, padding fin

**[REC-04] Placement de la Recherche**
- Source : dev-04, dev-13-5, dev-20
- Domaine : recherche / nav
- Décision : onglet (dev-04/13-5) → **icône d'AppBar ouvrant une route** (dev-20).
- Statut : retenu (onglet remplacé)
- Mots-clés : recherche AppBar, route

**[HIS-01] Historique des retraits**
- Source : dev-11, dev-13-5, dev-20
- Domaine : biens / historique
- Décision : `getWithdrawnItems` : liste nom · type · **motif · date** (ex. `Lampe · Bien · Don · 14/11/2026 14:13`), icône, chevron ; états vide / chargement / erreur / réessai. Accès par menu ⋮ (dev-20). Pas de restauration d'un bien retiré, pas de recherche dans l'historique, pas de suppression en masse.
- Statut : retenu
- Mots-clés : InventoryHistoryScreen, getWithdrawnItems, motif, date, pas de restauration

---

## 6. Fiches — NAVIGATION, CHROME, ICÔNES, PARAMÈTRES

**[NAV-01] Navigation globale : page unique**
- Source : dev-20, app-completeness
- Domaine : nav
- Décision : une seule destination principale (Inventaire + FAB). AppBar : titre « Inventory », icône Recherche, menu ⋮ (Ajouter / Historique / Paramètres, + Aide dev-30). Piles : Inventaire → Recherche | Historique | Paramètres | création/édition → retour. **Bottom navigation explicitement écartée** en V1 (réduirait la zone d'arbre ; destinations non égales). Drawer à quatre destinations, FAQ, onboarding lourd = inutiles. Suppression de la barre d'onglets custom et de l'`IndexedStack` multi-destinations.
- Statut : retenu ; 4 onglets (dev-04) et 3 onglets (dev-13-5) **remplacés (→ dev-20)** ; retour Android « vers Inventaire depuis une autre destination » (dev-04) devenu pile Navigator normale
- Mots-clés : AppBar, menu ⋮, FAB, bottom nav refusée, IndexedStack supprimé

**[NAV-02] Menu ⋮ : entrée « Ajouter » redondante avec le FAB**
- Source : double-screening (UI-009)
- Domaine : nav
- Décision : conservée en V1 (« ne pas corriger sans besoin exprimé »). Rôle réel : seule voie pour ajouter un **emplacement racine** supplémentaire (avec l'état vide) ; le FAB Emplacement demande un parent.
- Statut : retenu
- Mots-clés : UI-009, emplacement racine, _addRoot, FAB Emplacement

**[NAV-03] FAB « Emplacement » : choix du parent**
- Source : dev-16
- Domaine : nav / arbre
- Décision : le FAB Emplacement créait toujours une racine (défaut P-bug) ; corrigé : le FAB propose le choix du **parent** ; racines supplémentaires via l'état vide ou ⋮ ; `+` de ligne = enfant contextuel.
- Statut : retenu
- Mots-clés : _quickAdd, _addRoot, _addChild, FAB

**[CHR-01] Palette et thème**
- Source : dev-04, dev-13-5, app-completeness
- Domaine : chrome / graphique
- Décision : thème **clair** Material 3 uniquement (thème sombre : V2, décision UX ouverte). Palette : pétrole `#0B3D3A`, accent menthe `#76ADA4`, surfaces claires, cartes bordées discrètes. Locale **français** seule (`flutter_localizations`). Maquette de référence : `docs/Maquette d'interface de Inventory.png`. Composants : `InventoryColors`, `AppTheme.light`, `inventory_ui.dart`. Écarts maquette tolérés : onglets libellés, tap bien, filtres plus riches, historique non « poussé ».
- Statut : retenu ; thème provisoire gris-bleu (dev-04) **remplacé (→ dev-13-5)**
- Mots-clés : pétrole, menthe, Material 3, thème clair, locale fr, maquette

**[CHR-02] Identité Android : icône et splash**
- Source : dev-30
- Domaine : chrome / icônes
- Décision : pictogramme « cadres imbriqués » (hiérarchie de contenants) sur fond pétrole, accents menthe ; icônes legacy + adaptive + monochrome Android 13+. Splash : fond `@color/splash_background` pétrole + `splash_icon`, Android 12+ via `values-v31`, sans animation ni délai artificiel. Non validé graphiquement par le propriétaire.
- Statut : retenu (proposition V1 ; approbation propriétaire = ouverte)
- Mots-clés : ic_launcher, adaptive icon, monochrome, splash pétrole

**[CHR-03] À propos, Aide, confidentialité, licences**
- Source : dev-30, app-completeness, dev-31
- Domaine : chrome / params
- Décision : Paramètres → « Aide » et « À propos » ; Aide aussi dans ⋮. `AboutScreen` : nom, version/build (`package_info_plus`), éditeur « ComeToM3 » (issu du certificat), texte confidentialité (local, hors compte, `.invbackup` non chiffré, pas de sync cloud, **aucune permission INTERNET**), licences via `showLicensePage`. `HelpScreen` courte : organisation, consultation, déplacement (appui long), gestion, sauvegarde. Écartés : FAQ, onboarding multi-écrans, centre d'aide web, télémétrie, comptes, notifications push. Pas de licence Inventory ni site/e-mail inventés.
- Statut : retenu ; libellé éditeur et pictogramme = décisions propriétaire ouvertes
- Mots-clés : AboutScreen, HelpScreen, package_info_plus, confidentialité, hors ligne

**[CHR-04] Libellé « build » dans À propos**
- Source : dev-30, dev-31
- Domaine : chrome
- Décision : émulateur : `Version 1.0.12 (build 13)` ; release arm64 : `(build 2013)` (le `buildNumber` expose le versionCode split). Cosmétique P3, **non corrigé**.
- Statut : incertain (voir C-10)
- Mots-clés : buildNumber, versionCode split, P3

**[PAR-01] Paramètres : contenu et hiérarchie des boutons**
- Source : dev-12, dev-13, dev-18, dev-30, double-screening (UI-010)
- Domaine : params
- Décision : Paramètres = Sauvegarder l'inventaire, Restaurer une sauvegarde, avertissement de confidentialité, Aide, À propos ; actions en zone basse (`InventoryThumbBody`) ; AppBar pétrole. Deux `FilledButton` de même poids : Restaurer gagnerait un style outlined (**V2 acceptable**, non fait).
- Statut : retenu ; hiérarchie outlined = incertain (reportée)
- Mots-clés : SettingsScreen, Sauvegarder, Restaurer, UI-010

**[PAR-02] Version, signature, distribution**
- Source : dev-01, dev-15, dev-18…dev-30, prod-readiness
- Domaine : params / données
- Décision : `applicationId` `io.github.cometom3.inventory`, `minSdk 24` / `targetSdk 36` ; release **signée production** (keystore hors dépôt, `android/key.properties`, pas de repli debug) ; ARM64 seul, `--split-per-abi` ; `versionCode` arm64 = 2000 + build number (2001, 2002… 2013) ; incrément de version à chaque livraison pour mise à jour **sans désinstallation** (même certificat) ; APK dans `dist/android/` ; pas de publication automatique ; sauvegarde chiffrée indépendante du keystore **non prouvée** (P2 ops). Build 32 bits bloqué par Windows Application Control : non requis.
- Statut : retenu (procédural — gardé car engage des contraintes de compatibilité des mises à jour)
- Mots-clés : signing, keystore, versionCode, split-per-abi, sideload

---

## 7. Fiches — SAUVEGARDE / DONNÉES

**[BAK-01] Format `.invbackup` v1**
- Source : dev-12, dev-17
- Domaine : sauvegarde
- Décision : magique `INVENTORY-BACKUP` + LF, en-tête JSON UTF-8 + LF, payload JSON UTF-8 ; `format_id = inventory-backup`, `format_version = 1`, `data_schema_version = 1` ; `payload_length` + `payload_sha256` (hex) sur les octets exacts ; payload `inventory`, `nodes`, `categories`, `node_categories` (tableaux triés par clé primaire, cents entiers, nulls JSON, biens **retirés inclus**). Instantané logique via **une** transaction de lecture (pas de copie brute du fichier SQLite ; tables métier seulement). `BackupCodec` réutilisé par la restauration. `normalizeLegacyNode` à la lecture : `container` → `item_container`, `0 $` → non renseigné ; anciennes catégories ignorées. Export nouveau modèle : listes catégories vides. `data_schema_version` reste 1 malgré les schémas SQLite v3/v4.
- Statut : retenu
- Mots-clés : BackupCodec, BackupSnapshotReader, SHA-256, normalizeLegacyNode, data_schema_version

**[BAK-02] Export : parcours et garde-fous**
- Source : dev-12, dev-14, dev-15
- Domaine : sauvegarde / params
- Décision : action « Sauvegarder l'inventaire » → **avertissement de confidentialité** (fichier non chiffré ; SHA-256 ≠ chiffrement) → sélecteur SAF `ACTION_CREATE_DOCUMENT` → temporaire privé vérifié → écriture → relecture optionnelle → états *vérifié / écrit non vérifiable / échoué / annulé*. Message « Export vérifié : le fichier a été écrit et relu avec succès. ». Annulation à l'avertissement : aucun succès. Nom `inventory-AAAAMMJJ-HHMMSS.invbackup`.
- Statut : retenu
- Mots-clés : SAF, ACTION_CREATE_DOCUMENT, Export vérifié, avertissement

**[BAK-03] Restauration : protocole transactionnel**
- Source : dev-13
- Domaine : sauvegarde / données
- Décision : SAF `ACTION_OPEN_DOCUMENT` (lecture limitée) → `decodeAndVerify` → règles métier (`BackupPayload`) → reconstruction dans une base SQLite mémoire isolée (`integrity_check`, `foreign_key_check`, relecture) → **ne pas toucher** la base active → confirmation explicite de **remplacement (jamais fusion)** avec résumé (ex. « 11 élément(s), 1 bien(s) retiré(s) ») → `synchronous = FULL` → écrire `pending` → transaction : effacer tables métier, insérer snapshot, marquer `committed`, vérifier comptes → succès UI seulement après finalisation ; journal nettoyé après acquittement. Annulation : « Restauration annulée. » ; fichier invalide : « Fichier de sauvegarde invalide… L'inventaire actuel n'a pas été modifié ». Succès : « Restauration effectuée. L'inventaire a été remplacé. » puis réinitialisation de tous les contrôleurs (`resetAfterRestore`).
- Statut : retenu
- Mots-clés : RestorationJournalEntries, pending/committed, resetAfterRestore, replace not merge, BackupRestorer

**[BAK-04] Reprise au démarrage**
- Source : dev-13, dev-16
- Domaine : sauvegarde / chrome
- Décision : `RestorationRecovery` lit le journal : `pending` → message « n'a pas été appliquée… » (`notApplied`) ; `committed` → « La restauration a été effectuée. » (`completed`) ; état non fiable (`unreliable`) → **bloque les écritures normales**, avec bouton Réessayer (ajouté dev-16). Journal acquitté puis inventaire cohérent.
- Statut : retenu (coupure au commit exact non reproduite ; `unreliable` « non crash-testé »)
- Mots-clés : notApplied, completed, unreliable, journal

**[BAK-05] Exclusion des sauvegardes système**
- Source : dev-13, dev-15
- Domaine : sauvegarde / params
- Décision : `allowBackup=false`, `fullBackupContent` (`backup_rules.xml`), `dataExtractionRules` (cloud + device-transfer exclus) empaquetés dans l'APK. Aucune permission INTERNET en release.
- Statut : retenu (transferts D2D/OEM non exercés)
- Mots-clés : Auto Backup, data_extraction_rules, allowBackup false

**[BAK-06] Schéma SQLite et migrations**
- Source : dev-01, dev-02, dev-13, dev-17
- Domaine : données
- Décision : Drift/SQLite dans le stockage privé (`files/inventory.sqlite`). Versions : v1 (table technique) → v2 (4 tables métier) → v3 (+ journal de restauration) → **v4** (3 types, `value_mode` NULL permis, catégories vidées, reconstruction de `nodes`). Migrations non destructives pour la donnée utilisateur, testées sur un vrai fichier ; clés étrangères actives à l'ouverture ; **aucun `pm clear` ni désinstallation** sans autorisation explicite. `_migrateToV4` : container→item_container (qté 1, valo nulle) ; financier 0 → non renseigné (les « 0 $ » hérités du défaut disparaissent — voulu) ; description NULL ; DELETE catégories ; reconstruction. Table technique `local_verification_entries` conservée.
- Statut : retenu
- Mots-clés : schemaVersion 4, _migrateToV4, migration non destructive, PRAGMA foreign_keys

**[BAK-07] Moteur unique de transactions**
- Source : dev-03, dev-06, screening-avancement
- Domaine : données
- Décision : `InventoryEngine` = **seul point de passage des écritures** ; chaque opération publique dans une transaction Drift (lectures comprises) ; validations avant écritures ; rollback complet ; `InventoryException` + `InventoryErrorCode` (jamais SQL ni donnée personnelle dans `toString()`) ; widgets sans accès tables. Arbre/états de présentation en `ChangeNotifier` + `Navigator` natifs (écart Riverpod/go_router documenté, **jamais arbitré**).
- Statut : retenu ; Riverpod/go_router : incertain
- Mots-clés : point de passage unique, InventoryEngine, ChangeNotifier, Riverpod, go_router

---

## 8. Liste complète des fichiers effectivement lus (38/38, contenu complet)

`rapport-dev-01.md`, `rapport-dev-02.md`, `rapport-dev-03.md`, `rapport-dev-04.md`, `rapport-dev-05.md`, `rapport-dev-06.md`, `rapport-dev-07.md`, `rapport-dev-08.md`, `screening-avancement-dev-08.md`, `rapport-dev-09.md`, `rapport-dev-10.md`, `rapport-dev-11.md`, `rapport-dev-12.md`, `rapport-dev-13.md`, `rapport-dev-13-5.md`, `rapport-dev-13-6.md`, `rapport-dev-14.md`, `rapport-dev-15.md`, `rapport-dev-16.md`, `rapport-dev-17.md`, `rapport-dev-18.md`, `rapport-dev-19.md`, `rapport-dev-20.md`, `rapport-dev-21.md`, `rapport-dev-22.md`, `rapport-dev-23.md`, `rapport-dev-24.md`, `rapport-dev-25.md`, `rapport-dev-26.md`, `rapport-dev-28.md`, `rapport-dev-29.md`, `rapport-dev-30.md`, `rapport-dev-31.md`, `rapport-dev-32.md`, `rapport-dev-34.md`, `rapport-app-completeness-v1.md`, `rapport-double-screening-v1.md`, `rapport-production-readiness-v1.md`.

Constats de couverture :
- Le dossier compte **38** fichiers ; il n'y a **ni `rapport-dev-27.md` ni `rapport-dev-33.md`**. DEV-27 est référencé indirectement (dev-28 : « correctifs 1.0.10 » du DnD) ; DEV-33 est référencé par dev-34 (indentation compacte 8/48). Ces deux mandats **n'ont pas de source** dans ce dossier : toute décision qui en dépend est marquée *incertain/citée*.
- Les liens internes (`../../lib/...`, `docs/rapport/captures-*`) pointent vers d'anciens emplacements (`docs/rapport/` avant `docs/rapport-v1/`) : non suivis, non pertinents pour les décisions.
- Les documents cités mais **non lus** car hors périmètre : `docs/06-ux-ui.md`, `docs/09-backup-recovery.md`, PRD/SRS, blueprint, maquette PNG. Le statut « obsolète » de `06-ux-ui.md` (trois onglets, Paramètres séparés) est affirmé par app-completeness / prod-readiness, pas vérifié.

---

## 9. Décisions non triviales qu'un résumé générique « quatre espaces » omettrait

(Un résumé du type « Biens / Stock / À acheter / Actions sur socle arborescent » perd les points suivants, tous spécifiques à V1 et non triviaux.)

1. **Seuil et durée tactiles** : appui long 450 ms (280 ms abandonné), hover-expand ~650 ms, auto-scroll aux bords, dépôt via `details.data`, draggable sur l'en-tête seul, `+` hors draggable, cible « Racine de l'inventaire » [TAC-01/02].
2. **Cycle d'expansion à 4 clics** (enfants → enfants+infos → enfants seuls → fermé) et cycle à 2 clics pour les feuilles [ARB-08].
3. **Sous-ligne unique ✎** (sans doublon nom/prix, sans Supprimer) plutôt qu'une carte/fiche [ARB-09/10].
4. **Édition = même écran que création** ; Supprimer et Retirer **uniquement** en édition, en 2ᵉ rangée [FIC-07/10, BIE-10].
5. **Atomicité édition + changement de position** (transaction moteur unique) [FIC-08].
6. **Conversion simple ↔ contenant** avec refus si enfants ; bien valorisé qui contient [BIE-02/03].
7. **Valorisation exclusive à trois états** (aucune ≠ 0 $), cents entiers, overflow int64 jamais arrondi, sentimental jamais additionné [BIE-04…06].
8. **Totaux de sous-arbre** : valeur propre en trailing, total en sous-titre, indépendants de l'expansion ; « Sans valeur financière » ≠ 0 [ARB-14].
9. **Grille de colonnes** montants/actions (72 / 40, réservée même sans `+`) [ARB-11].
10. **Ordre des enfants** : biens simples d'abord, puis emplacements/contenants, alphabétique par groupe [ARB-07].
11. **Alignement bas (pouce)** volontaire, seuil 520, champs en bas, actions en bas [ARB-16, TAC-05].
12. **Messages en haut** (bannière sous AppBar, 3 s, fermable) [TAC-08].
13. **Position = DropdownMenu indenté in-fiche**, `+` emplacement rapide, `+` central en série avec conservation de la position [FIC-03…05].
14. **Règles de nom** : max 80 (historique préservé), capitalisation conditionnelle (aucune majuscule présente), au changement seulement [BIE-09].
15. **Catégories et description supprimées**, tables vides conservées pour compat backup [BIE-07].
16. **D02/D07** : pas de cascade ; retrait réservé aux biens ; motifs Perte/Don/Bris/Vente ; retiré gelé ; fiche historique sans chemin [BIE-08, FIC-11].
17. **Protocole de restauration** : remplacement (jamais fusion), base temporaire mémoire, journal `pending/committed`, `synchronous=FULL`, état `unreliable` bloquant, reset de tous les contrôleurs [BAK-03/04].
18. **Format `.invbackup`** (cadre + SHA-256, non chiffré, avertissement obligatoire, `data_schema_version` figé à 1) [BAK-01/02].
19. **Exclusion Auto Backup / pas d'INTERNET** comme garantie de confidentialité [BAK-05, CHR-03].
20. **Bottom navigation explicitement refusée**, Paramètres/Historique/Aide en ⋮, Recherche en AppBar [NAV-01].
21. **Palette pétrole/menthe**, thème clair seul, français seul ; thème sombre/i18n = V2 [CHR-01].
22. **Retour prédictif + PopScope** conditionnel aux modifications [TAC-04].
23. **Règle d'ingénierie de preuve** : validations « ADB synthétique » ≠ geste humain ; DnD jamais validé au doigt [TAC-03].
24. **Régression découverte par audit** : le retrait avait disparu de l'UI après la simplification des fiches (P1 PR-01) → leçon : toute simplification de fiche doit conserver D07 [BIE-10].
25. **Compteur `(n)` = enfants chargés** (ambiguïté connue non corrigée) [ARB-15].
26. **Rejets explicites du double screening** : ne pas remplacer le dropdown parent par un flux navigationnel, ne pas inverser l'alignement pouce, ne pas imposer Title Case, ne pas muter les noms à l'import/restore [BIE-09, FIC-03, ARB-16].

---

## 10. Contradictions et tensions internes à V1

| ID | Constat | Sources | Lecture |
|---|---|---|---|
| **C-01** | **Nombre de destinations** : « quatre destinations dans la barre inférieure » (dev-04, en écart avec `06-ux-ui.md` « trois ») → « trois onglets, Paramètres via ⋮ » (dev-13-5) → « onglets supprimés » (dev-20). | dev-04, dev-13-5, dev-20, app-completeness | Chaîne chronologique, pas contradiction vivante. Doc `06-ux-ui.md` jugée obsolète mais **non corrigée**. |
| **C-02** | **Déplacement** : écran dédié « Déplacer » (dev-08) ; « Déplacement dédié (écran Move) conservé » (dev-21) ; retiré une version plus tard (dev-22) au profit du DnD. `node_move_test.dart` compile encore **en échec** (fichiers absents) après dev-32 (dette de test). | dev-08, dev-20, dev-21, dev-22, dev-32 | dev-21 et dev-22 sont consécutifs : dev-21 n'anticipait pas la suppression. Dette : test orphelin. |
| **C-03** | **Capitalisation des noms** : double screening (Partie II/III) recommande « ne pas muter en base pendant V1 » et rejette la capitalisation automatique ; dev-29 la déclare « hors mandat » ; dev-32 l'implémente (affichage + écriture quand le nom change). | double-screening, dev-29, dev-32 | Contradiction de recommandation, tranchée par mandat dev-32 (la règle « n'altère pas si majuscule présente » est le garde-fou). Statut « validé par le propriétaire » **non tracé**. |
| **C-04** | **Contrôle d'expansion** : dev-23 (« Chevron → enfants uniquement », corps = fiche) vs dev-25 (chevron et corps = même cycle) ; dev-25 (3 clics) vs dev-26 (4 clics). | dev-23, dev-25, dev-26 | Remplacements successifs ; seule dev-26 vaut. |
| **C-05** | **Emplacement des actions Retirer/Supprimer** : menu « Plus d'actions » de la fiche (dev-11) ; boutons Déplacer/Retirer (dev-13-5) ; Supprimer au menu ⋮ (dev-18) ; Retrait dans ⋮ de la fiche (dev-20) ; ⋮ de la fiche (dev-23) ; Supprimer seulement en Modifier (dev-24) ; Retirer + Supprimer en 2ᵉ rangée (dev-26). | dev-11…dev-26, prod-readiness | Chaîne ; prod-readiness (PR-01) montre qu'une étape a **perdu** le retrait. |
| **C-06** | **Types de nœuds / catégories / description** : modèle à quatre types, catégories et description (dev-02, 03, 09, 10 filtres, 13-5 carte « Contenant ») vs trois types sans catégories ni description (dev-17). Les docs PRD/SRS/blueprint sont signalés **encore** inchangés (PR-04). | dev-02…dev-17, prod-readiness | Remplacement approuvé ; **divergence documentaire ouverte** (à signaler en C1). |
| **C-07** | **Valeur par défaut** : bien créé avec `0 $ CAD` (dev-03/06/07, rapports DEV-07 « 0,00 $ CAD ») vs aucune valorisation (dev-17). PRD ancien parle encore de 0 $ par défaut. | dev-03, dev-06, dev-17, prod-readiness | Remplacé ; effet de migration : les « 0 $ implicites » disparaissent. |
| **C-08** | **Messages** : SnackBar bas (dev-11…) → SnackBar haut (dev-21) → MaterialBanner (dev-29). dev-29 note que le SnackBar « haut » avait une zone sémantique quasi plein écran (UI-005). | dev-11, dev-21, dev-29 | Chaîne. |
| **C-09** | **Affichage du prix en ligne** : résumé `1 × 120,00 $ CAD` en secondaire + libellé « Sans valeur financière » (dev-13-5/13-6) vs « `N $` si financier, **rien** sinon » (dev-17) vs « dedup : trailing seul si présent » (dev-29) vs « sous-titre = total sous-arbre, trailing = valeur propre » (dev-34). Cas intermédiaire : emplacement/parent sans contribution — libellé « Sans valeur financière » **jamais retiré ni confirmé** après dev-17. | dev-13-5, dev-13-6, dev-17, dev-29, dev-34 | **Incertain** : l'état courant du libellé « Sans valeur financière » et du format `CAD` compact n'est pas tranché dans les sources lues. |
| **C-10** | **Libellé build** : `build 13` (dev-30, émulateur) vs `build 2013` (dev-31, release). | dev-30, dev-31 | P3 ouvert, non arbitré. |
| **C-11** | **Preuve de restauration sur Moto** : dev-28 rapporte une restauration réelle sur Moto après `pm clear` (« persistance confirmée », critère PRD démontré) ; dev-31 (numérotée après) affirme « restauration E2E **non exécutée** » et « non validée ». Les horodatages cités se chevauchent (dev-31 : mise à jour 1.0.12 à 19:46 le 15/11 ; dev-28 : export `…201405` à 20:14 le même jour sur 1.0.11). | dev-28, dev-31 | **Incertain** : soit fuseau/horodatage différent, soit dev-31 ignore dev-28. Ne pas trancher ; à signaler en réception. |
| **C-12** | **Tap sur un bien** : « sélection sans navigation non séparée » (P3 A2, dev-14) vs cycle d'expansion (dev-25/26). | dev-13-5, dev-14, dev-25 | Dépassé par ARB-08 ; la demande « sélection sans navigation » n'a jamais été explicitement abandonnée. |
| **C-13** | **Indentation** : 14 px (screening v1.0.11) vs 8/48 (dev-34 citant DEV-33). | double-screening, dev-34 | Chronologique ; DEV-33 absent. |
| **C-14** | **Durée d'appui long** : 280 ms (dev-23) vs 450 ms (dev-26) ; DEV-27 (1.0.10, absent) a aussi touché le DnD. | dev-23, dev-26, dev-28 | Valeur courante 450 ms ; intermédiaire inconnu. |
| **C-15** | **Verdicts de distribution** : dev-15 « GO distribution V1 » ; dev-16 « NO-GO nouvelle version » ; dev-31 « GO sous réserves, usage personnel contrôlé, distribution large non couverte » ; prod-readiness « validé sous réserves » (build 1.0.8, retrait absent). | dev-15, dev-16, dev-31, prod-readiness | Verdicts datés de versions différentes ; **aucune clôture finale V1 tracée** (DnD au doigt en attente). |
| **C-16** | **`data_schema_version = 1`** du format `.invbackup` alors que le schéma SQLite est en v4 et que le contenu (catégories) a changé : compatibilité legacy assurée par `normalizeLegacyNode` plutôt que par versionnage de format. | dev-12, dev-17 | Choix implicite non motivé comme décision ; à noter pour toute évolution de format. |
| **C-17** | **Écart architecture documentée / code** : Riverpod + `go_router` « retenus » (architecture, blueprint) vs `ChangeNotifier`/`Navigator` natifs en code. | screening-avancement-dev-08 | Signalé, **jamais arbitré** dans V1. |

---

## 11. Réserves de lecture

- Ce document est une **extraction**, non une validation. Les niveaux de preuve (« observé », « testé ») restent ceux des rapports d'origine et, pour l'essentiel, concernent l'**émulateur** ; peu de choses ont été confirmées sur appareil physique et aucune interaction tactile (DnD, cycle 4 clics, création au pouce) n'a été confirmée par le propriétaire dans ce dossier.
- Aucune vérification contre le code actuel, les spécifications ou V2–V4 n'a été faite ; les statuts « retenu » signifient « dernier état connu **dans V1** ».
- Les dumps techniques, listes de tests, hash, captures et procédures git/ADB ont été ignorés, sauf lorsqu'ils encodent une contrainte (injection DnD, versionCode, signature).
