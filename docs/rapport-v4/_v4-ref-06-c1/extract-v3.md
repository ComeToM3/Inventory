# REF06-C1 — Extraction des décisions V3 (`docs/rapport-v3/`)

**Mandat :** V4-REF-06-C1 (documentaire, lecture seule — aucun fichier du dépôt modifié)
**Date :** 17 décembre 2026
**Livrable :** fiches `Source | Domaine | Décision | Statut | IDs suggérés`, chaîne de remplacement V3→V3 et V3→V4, contradictions documentaires.

---

## 0. Périmètre réellement lu et méthode

### 0.1 Lecture

**Lus intégralement (44 fichiers `.md` à la racine de `docs/rapport-v3/`, soit la totalité)** : `gov-01`, `env-adb-01`, `v3-00`, `v3-01`, `v3-02`, `v3-03-a`, `v3-03-a-c1`, `v3-03-a-c2`, `v3-03-b`, `v3-03-c`, `v3-05-a`, `v3-05-a-c1`, `v3-05-a-c2`, `v3-06-a`, `v3-06-aud-01`, `v3-06-aud-02`, `v3-06-b`, `v3-06-c-ajustement`, `v3-06-c-raffinement`, `v3-06-d-restauration`, `v3-06-d-uniformisation`, `v3-06-e`, `v3-06-f`, `v3-06-g`, `v3-06-h` (4 fichiers : création rapide intégrée, C1, C2, rendu initial), `v3-06-i`, `v3-06-j`, `v3-stab-01` (+ C1, C2, C3), `v3-arch-01` à `v3-arch-05` (+ `arch-04-c1/c2/c3`), `v3-final-01`, `v3-final-02`.
**Sous-dossiers** : seuls 2 `.md` existent (`_v302/verifications.md`, `_v303a/verifications.md`) — lus (checklists de sondes). Le reste (≈157 fichiers) = captures `.png`, vidéos `.mp4`, frames : **non ouverts** (preuves visuelles, pas de décision textuelle).
**Lecture complémentaire (pour qualifier « remplacé par V4 »)** : `docs/Inventory-v3.md` §A–I, `docs/Inventory-resume-avancement-v1-v4.md`, `docs/rapport-v4/v4-ref-06-…`, extraits de `v4-05-c6`, `v4-12-compteurs…`, `Inventory-Referentiel-Fonctionnel-Permanent.md` (IDs, §21 RET/REP/OUV), constantes de `lib/app/tree/tree_gesture_policy.dart` et `tree_hierarchy.dart`, `backupDataSchemaVersion` / `schemaVersion` dans `lib/`. Les rapports V4 n’ont **pas** été relus dans leur intégralité : toute mention « V4 » ci-dessous est qualifiée par la source citée, sinon marquée **« à vérifier »**.

### 0.2 Niveaux de preuve utilisés dans la colonne Statut

`I` implémenté · `C` compilé · `T` testé (suite auto) · `Inst` installé · `Obs` observé (ADB/capture, **≠ doigt**) · `Reçu-6098` réception utilisateur déclarée **collectivement** par FINAL-01 / ARCH-05 (« Base utilisateur validée 6098 ») — aucun rapport V3 ne détaille cette réception par fonction (cf. §6, C-09).

### 0.3 Légende des statuts

| Code | Sens |
|---|---|
| **RET** | Retenu, en vigueur à la clôture V3 (FINAL-02 / `Inventory-v3.md`) |
| **RET★** | Retenu, mais valeur ou périmètre modifié/enrichi par V4 (voir §4) |
| **REMP-V3** | Remplacé à l’intérieur de V3 par une décision ultérieure (ne pas réutiliser) |
| **REMP-V4** | Remplacé par V4 |
| **RETIRÉ** | Fonction abandonnée/supprimée |
| **REP** | Reporté (non abandonné) |
| **OUVERT** | Arbitrage ou réserve non clos |

### 0.4 IDs suggérés

Référentiel cible : `Inventory-Referentiel-Fonctionnel-Permanent.md` (préfixes `IDN DON ARB TAC BIE STO ACH ACT REL FIC OBJ RAP REC ICO LIN CHR NAV SAU PAR DEM INV RET REP OUV`).
`✓ ARB-03` = ID **existant** auquel rattacher/compléter. `(proposé) TAC-11` = **nouvel** ID suggéré (numéro à confirmer lors de l’intégration pour éviter une collision).

---

## 1. Chronologie réelle (par build) et ordre de lecture

L’ordre logique des numéros ≠ ordre d’exécution (FINAL-02 §11 le signale). Chronologie reconstituée par `versionCode`/date :

| Date | Build (pubspec) | Rapport(s) | Remarque |
|---|---|---|---|
| 25 nov | — | V3-00 (plan), V3-01 (faisabilité), V3-02 (fondations) | pas de changement UI |
| 25 nov | 4050→4051 | V3-03-A, **03-A-C1** | création rapide, Donner ; `+` V2 rétabli |
| 25 nov | 4052 | **03-A-C2** | seuils 350/850/350 |
| 26 nov | 4055 / 4056 | V3-03-B, V3-03-C, V3-05-A | émulateur |
| 27 nov | 4057 / 4058 | 05-A-C1, **05-A-C2** | convergence 3 espaces |
| 29 nov | 4058 | 06-AUD-01 | audit |
| 29 nov | 4059 | 06-A | compactage, ramifications, centrage |
| 29 nov | 4060 | 06-B | régression « écran blanc » corrigée |
| 29 nov | 4063 | 06-C (ajustement : chevrons supprimés) | 1ᵉʳ « 06-C » |
| 29 nov | 4064 | 06-D (restauration layout) | 1ᵉʳ « 06-D » |
| 29 nov | 4065 | 06-C (raffinement) | 2ᵉ « 06-C » — non installé |
| 29 nov | 4066 | 06-D (uniformisation interactions) | 2ᵉ « 06-D » — non installé |
| 29 nov | 4067 / 4068 / 4069 | 06-E / 06-F / 06-G | 06-F non installé seul |
| 30 nov | 4070 / 4071 / 4072 / 4073 | 06-H / H-C1 / H-C2 / H-rendu | 4073 émulateur |
| 30 nov | 4073→4083 | 06-AUD-02 → **06-I** | convergence fonctionnelle |
| 2 déc | 4085 | **06-J** | viewport / Listener |
| 3–4 déc | 4086 / 4088 / 4090 / 4091 | STAB-01, C1, C2, C3 | consolidation interaction |
| 4 déc | 4091 | ARCH-01, ARCH-02 | audits |
| 4 déc | 4092 / 4094 / 4095 / 4097 | **ARCH-04**, C1, C2, C3 | exécutés **avant** ARCH-03 |
| 4 déc | 4098 | **ARCH-03**, ARCH-05, FINAL-01, FINAL-02 | clôture V3 |

**Règle d’arbitrage appliquée dans cette extraction :** à sujet égal, la décision la **plus tardive par build** prévaut ; les décisions intermédiaires sont classées `REMP-V3`.

---

## 2. Chaînes de remplacement internes à V3 (à ne pas confondre avec des décisions courantes)

| Sujet | Étape 1 | … | Décision finale V3 | Rapport final |
|---|---|---|---|---|
| Déclencheur création rapide | `+` ouvre un champ nom sous le contenant ; icône « fiche complète » ; saisie enchaînée (03-A) | `+` = parcours V2 (type → fiche) ; **triple appui** Biens, fenêtre **400 ms** (03-A-C1) | triple appui, fenêtre **350 ms**, 3 espaces ; `+` = fiche | 03-A-C2, 05-A-C2, 06-D |
| Types éligibles au triple clic | emplacement + bien simple, Biens seul ; contenant non arbitré (C1) | emplacement → *enfant* (06-A) | **frère du même type** pour emplacement, bien simple et bien-contenant ; racine exclue | 06-D (unif.) |
| Position du champ rapide | après le dernier descendant du parent (défaut 06-A) | après l’ancre / premier enfant (06-A) | frère juste après la cible ; si cible ouverte, **après sa sous-arborescence visible** | 06-D |
| Cycle de création | saisie enchaînée, champ conservé (03-A, 03-A-C2 §8, 06-A §5) | — | **cycle unique** : une validation → un élément → fermeture champ + clavier | 06-D §2 ; confirmé ARCH-02 §8 (« single-shot ») |
| Ouverture d’un nœud | chevron (36 dp) | chevron supprimé (06-C ajust.) ; tap court ouvre/ferme | tap court ; **sans chevron** | 06-C, 06-D, ARCH-03 |
| Seuil d’annulation du clic de ligne | 18 px (`Listener`, 06-J) | 56 px unifié (STAB-01-C1) | `_dragTouchSlop` = 56 | STAB-01-C1 |
| `touchSlop` 56 | global à toute la liste (ARCH-04-C2) | limité au sous-arbre `LongPressDraggable` (ARCH-04-C3) | **isolé du swipe** | ARCH-04-C3, ARCH-03 §9 |
| Balayage | gauche = objectifs (176 dp) ; droite = Retirer (72 dp, 03-B) | droite = Retirer + Supprimer, bande unique (06-G) | `_TreeSwipeRow`, **44 dp par action**, bande en overlay sans translation (06-H), matrice par espace/type (06-I) | 06-I, ARCH-03 |
| Miniature photo | dans le créneau icône de la ligne principale (03-B) | ligne principale = icône ; photo 18 dp en **sous-ligne** (06-C raffinement) | photo en sous-ligne ; icône sur la ligne | 06-C, 06-D |
| Centrage de l’arbre court | inset différé post-frame (UX-ARB-02) → `Opacity(0)` (06-A, **régression**) → inset one-shot (06-B) → `Center` natif + expansion silencieuse (06-H-rendu) → `Center` recalcule à chaque hauteur (cause J) | `_restingTreeViewport` (06-J) | `_RestingTreeAlign` : haut fixé au 1ᵉʳ layout ; recentrage seulement si hauteur de repos change hors interaction ; décision de gel dans `TreeGeometryPolicy` | STAB-01, ARCH-03 |
| Messages | `MaterialBanner` (pousse le layout) | `SnackBar` flottant (06-F) ; succès ordinaires supprimés (06-H) | `SnackBar` flottant ; erreurs + succès « spéciaux » seulement | 06-F, 06-H |
| Couleurs de type | `#0B3D3A / #3D5A73 / #062E2C` (06-D) | `#0B3D3A / #2B6CB0 / #5C6564` (06-E) | (couleurs concrètes supplantées par V4 — §4) | 06-E |
| Infobulle `+`/crayon/swipe | `Tooltip` « Ajouter dans <titre> » → « Ajouter » (STAB-01-C3) | `Tooltip` supprimés → `Semantics` (ARCH-04-C1) ; ghost de drag vidé (ARCH-04-C3) | **aucune bulle descriptive dans l’arbre** | ARCH-04-C1/C3 |
| Titre stocké | `display()` écrit à l’enregistrement (V2) | texte brut (V3-02) | brut ; affichage calculé | V3-02, 03-C |
| Correcteur orthographique | NO-GO (V3-01) | GO « unique-only » (03-C) | service local `TitleOrthography` | 03-C |
| Schéma SQLite | 15 → 16 → 17/18 (migrations soustractives, incident FK) | recréation propre si `from < to` | **18**, reconstruction si montée de version (dev) | ARCH-04-C2 |
| Objectifs `sell` | réparation one-shot UX-ARB-02 | supprimée | objectifs conservés | 05-A-C1 |

---

## 3. Fiches de décisions

### 3.1 Arborescence — structure, hiérarchie visuelle, compactage

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| UX-ARB-01 ; 06-B ; AUD-02 §3-4 ; ARCH-05 §7 | Arbre / racine | Une racine permanente « Inventaire » par espace (`ensurePermanentRoot`) : visible, **non supprimable, non déplaçable, sans drag, sans balayage, sans création rapide**, renommable **par la fiche seulement** ; appui moyen → sous-ligne + crayon autorisé. Ne pas interdire le renommage manuel « pour protéger ». | **RET** · I T Obs Reçu-6098 | ✓ DON-02 · ✓ ARB-01 · ✓ TAC-09 |
| 06-E §5-6 ; AUD-02 §3,10 ; 06-I | Arbre / racine Biens | **Aucun bien simple directement sous la racine Biens** (nouvelles écritures : `createNode`, `_writeMove`, `acquireNeed`, drop, `+` racine = Emplacement + Bien-contenant, création rapide, bascule contenant→simple refusée). Les biens simples déjà présents restent lisibles/éditables/déplaçables. Stock / À acheter non concernés. Aucune migration. | **RET** · I T Obs | (proposé) BIE-05 |
| 06-A §6-8, §7 ; 06-C ajust./raffinement ; 06-D resto ; 06-E §3-4 ; 06-H §3 | Ramifications | **Principe** : ramifications fines à angle droit dessinées par **un seul** `CustomPainter` non interactif (`_HierarchyGuidePainter`), de l’icône parente à l’icône enfant, interrompues au dernier enfant (`continuesBelow`), traits en `passThrough` sur sous-ligne et champ rapide, antialias, **même axe/inset 4** que la ligne principale, aucun second système de guides. Géométrie des lignes = hauteur naturelle (icône 22 + padding vertical 6), pas de hauteur forcée 40, **pas de `StackFit.expand` sans hauteur bornée** (cause régression 06-D). | **RET★** (principe) · I Obs | ✓ ARB-03 · ✓ ARB-02 |
| 06-A §7 ; 06-C ajust. §4 ; 06-C raffinement §2 | Compactage / dimensions V3 | Valeurs successives : indent/niveau 8→6,5→18→**22 dp**, plafond 48→42→54→**66 dp**, trait 1,0 dp, couleur `#8A9695`, gap trait→icône 1 dp, gap icône→texte 8 dp, icône 22 dp, colonne chevron 36→0. | **REMP-V4** (valeurs) — code actuel : `indentPerLevel` 16 (3+11+2), plafond 5 niveaux, trait 1,2 dp (`tree_hierarchy.dart`) | ✓ ARB-01 · ✓ ARB-02 · ✓ ARB-03 |
| 06-A ; 06-C ajust. §2.3 ; 06-C raffinement §1 | Chevrons | **Chevrons retirés** dans les trois espaces ; ouverture/fermeture par tap court de la ligne (V3-03-A-C2) ; largeur récupérée dans la hiérarchie. | **RET** · I Obs | ✓ ARB-04 · ✓ TAC-01 |
| 06-A §7 ; 06-D unif. §6 ; AUD-02 §3 ; 06-G §2 | Colonnes et lignes | Colonne valorisation/niveau **56 dp**, colonne action **40 dp**, icône 22, titre 15 / sous-titre 12,5, padding vertical ligne 6 ; sous-ligne hauteur fixe **34 dp**, crayon compact (IconButton 34 / icône 18) aligné sur la colonne action ; largeur de tête secondaire `max(indent + 22, axe de peinture)`. | **RET★** : 56 / 40 confirmés (`priceColumnWidth`, `actionColumnWidth`, `minRowHeight` 40) ; reste = à vérifier | ✓ ARB-09 · ✓ ARB-10 |
| 06-A §2 ; 06-B ; 06-H-rendu §1-4 ; 06-J ; STAB-01 §6-7 ; ARCH-03 §12 | Centrage initial / viewport | Contrat final : **pas de flash racine-seule** (spinner jusqu’à `isInitialLocationsExpandDone`, expansion initiale **sans notifications intermédiaires**, 1 notification finale) ; centrage des arbres courts par `_RestingTreeAlign` (haut fixé au 1ᵉʳ layout, **aucun recentrage continu**, pas d’espace artificiel dans l’étendue de défilement) ; arbre long ancré en haut. **Ne jamais masquer l’arbre** (`Opacity`/`IgnorePointer` interdits — régression 06-B). Pas de délai arbitraire / animation / faux chargement. | **RET★** · I T(policy) Obs Reçu-6098 | ✓ ARB-11 · ✓ ARB-14 |
| 06-J §2,5 ; STAB-01 | Viewport / clavier | `_restingTreeViewport` (hauteur clavier fermé conservée même si `viewInsets==0` pendant le resize) ; `_ensureQuickFieldVisible` : `jumpTo` minimal, **seulement** si le champ est hors zone utile, à l’**ouverture** de l’IME uniquement, sans re-soustraire les insets ; `_runKeepingRowY` autour de l’ouverture/fermeture des champs. Plus de `ensureVisible(alignment 0,9)`. | **RET** · I Obs (cas 1 ; cas 2 « champ bas masqué » **non qualifié**) | ✓ ARB-11 · ✓ ARB-12 |
| 06-A §12 ; 06-J §5 ; STAB-01-C2 §8 | Ancrage Y | Maintien de Y par `_runKeepingRowY`/`_correctRowY` sur expand/collapse/info ; **mais pas** sur l’insertion du champ rapide (STAB-01-C2 : conflit avec `_RestingTreeAlign`, focus seulement si taille réelle, sinon `_closeQuickAdd`). | **RET** (règles) | ✓ ARB-12 |
| 06-E §1-2 ; 06-F §1,5 | Défilement / drop | Indicateurs d’insertion et `_RootDropTarget` en **overlay** (zéro hauteur de layout) ; auto-scroll 80 ms, arrêt si plus de drag ; hint de drag supprimé ; verrouillage de l’ancre au début du drag. | **RET** · I Obs partielle | ✓ ARB-13 · ✓ TAC-03 |
| AUD-02 §3 ; 05-A-C2 §2-6 | Compteurs / totaux | V3 n’a **pas de décision sur des compteurs d’enfants au titre**. Total financier sous un contenant en sous-ligne (Biens ; vide Stock/À acheter). Un compteur d’enfants n’existait qu’en sous-ligne (`contentCountLabel`, enfants déjà chargés) selon V4-12 §1. **Divergence** : plusieurs rapports V3 relèvent `Inventaire (5)`, `Salon (1)` à l’écran (06-B, FINAL-01, ARCH-04-C2) — source du libellé (titre vs sémantique) non précisée. | **REMP-V4** (compteur au titre `Nom (N)`, enfants matériels directs, `ensureDirectChildCounts`) | ✓ ARB-07 · cf. C-01 |

### 3.2 Arborescence — sous-lignes d’information

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| 03-A-C2 §4 ; 06-D unif. §4-5 ; STAB-01-C3 §2,5 ; ARCH-01 §5 | Sous-ligne / ouverture | **Appui moyen ≥ 350 ms et < 850 ms au relâchement** ouvre/ferme la sous-ligne pour **tous les types** (emplacement, contenant, bien simple, produit Stock, besoin ; racine : sous-ligne + crayon). **Ouverture indépendante du contenu** : le crayon est monté dès que la sous-ligne est ouverte, même sans photo/document/objectif ; sous-ligne vide autorisée (34 dp). `_infoOpenIds` (devenu `infoOpenId` unique) **indépendant** de l’expansion. Pas de « filler ». | **RET** · I T(coord.) Obs Reçu-6098 | ✓ ARB-08 · ✓ TAC-02 |
| 06-G §1 ; ARCH-03 §8 | Sous-ligne / exclusivité et fermetures | **Une seule** sous-ligne ouverte. Fermetures automatiques (sans bloquer l’action demandée) : tap/appui court ailleurs, expand/collapse, ouverture d’une autre info, création rapide (`+`/triple), `+` contextuel, début de drag, début de balayage, défilement utilisateur (`UserScrollNotification`), changement d’espace (`clearTransientUi`). Actions dans la sous-ligne (crayon, photo, documents) : reste ouverte pendant l’édition, fermeture au retour (`settleAfterMutation`). Un balayage ouvert ne consomme pas le geste suivant (fermeture puis exécution). | **RET** · I T Obs | ✓ ARB-08 · ✓ TAC-09 |
| STAB-01-C3 §1,4,7 ; ARCH-04-C1 §2-4 | Sous-ligne / `+` et bulles | Le `+` et le crayon sont **hors** du `Listener` de ligne (un maintien sur le `+` ne passe pas par `_onRowPress`) ; leur libellé est un `Semantics` statique (« Ajouter », « Modifier »…), **aucun `Tooltip`**. | **RET** · I Obs (3 espaces, ADB) | (proposé) TAC-11 |
| 06-C raffinement §D ; 03-B §3-4,6 ; 06-D unif. §6 | Sous-ligne / contenu Biens | Contenu : miniature photo **18 dp** (`InventoryGoodsPhotoThumb`, repli sur icône générique), documents, objectif (si ≠ Aucun), crayon ; Biens uniquement pour photo/docs/objectif. Décodage `cacheWidth/Height` ≈ 22×DPR (22–88), `FilterQuality.low`. | **RET★** (V4-12 retire chemin et compteur de la sous-ligne ; ajoute icônes image/doc) | ✓ ARB-08 · (proposé) BIE-07 |
| 06-G §2 ; 06-E §7 | Sous-ligne / alignement | Même inset horizontal (4) que la ligne principale ; pas de gouttière pleine (icône+gap) sur la sous-ligne ; axes ancestraux en `passThrough`. | **RET** · I Obs | ✓ ARB-02 · ✓ ARB-03 |
| AUD-01 §5 ; 06-D unif. §5 | Sous-ligne / indépendance | `_infoOpenIds` indépendant de `isExpanded` : quatre combinaisons pour un contenant. | **RET** | ✓ ARB-04 · ✓ ARB-08 |

### 3.3 Création rapide

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| 03-A-C1 §1 ; 03-A-C2 §4 ; 06-D unif. §1 ; 05-A-C2 §6 | Création rapide / déclencheur | **Triple appui** (3 taps ≤ **350 ms**, même ligne) = création rapide d’un **frère** : bien simple → bien simple ; bien-contenant → bien-contenant (sans copier enfants/valorisation/photo) ; emplacement → emplacement ; **racine : aucune**. Valeurs initiales normales du type ; quantité 1, objectif Aucun, valorisation 0 $, `icon_key` null. Persistance : `placeSiblingAfter` sur la cible. Trois espaces (paramètres adaptés : pas de valorisation hors Biens ; Stock plein ; À acheter qty 1). Le `+` reste « création d’enfant → type → fiche complète ». | **RET★** (Actions : sœur sur même cible — ACT-04) · I T(coord.) Obs | ✓ TAC-04 · ✓ BIE-04 · ✓ ACT-04 |
| 03-A-C2 §3-7,15 | Création rapide / navigation différée | Premier appui d’un **emplacement** : expansion différée de 350 ms si un triple est possible (évite le repli-réouverture) ; sur un bien simple, appui simple sans action. Compromis assumé ; alternative « déclencheur distinct » jamais retenue. | **RET** (à reconfirmer en usage — réserve 03-A-C2 §16) | ✓ TAC-01 · ✓ TAC-04 |
| 03-A-C2 §2-3 ; 06-D unif. §2 | Création rapide / anti-doublon | Verrou synchrone `_quickSaving` posé **avant** toute opération asynchrone ; `onEditingComplete: () {}` (empêche `nextFocus`) ; croix = fin de session ; échec → saisie restaurée, champ conservé ; **cycle unique** (une création puis fermeture champ + clavier). | **RET** · I Obs partielle | ✓ TAC-10 · ✓ TAC-04 |
| 06-A §3-5 ; 06-D unif. §1 | Création rapide / placement | `parentId` (destination), nœud d’ancrage visuel et ordre persisté **dissociés** ; le champ apparaît juste après la ligne ciblée (ou après sa sous-arborescence visible si ouverte), jamais en bas de toute la branche du parent. | **RET** | ✓ TAC-04 · ✓ ARB-12 |
| 06-H §3-5 ; H-C1 ; H-C2 | Création rapide / ligne native | Champ = **ligne native** : mêmes padding/inset/gouttière/`_HierarchyGuidePainter` **avec coude** que les frères, icône à la position standard, **icône dynamique** (même résolveur `InventoryIconResolver` sur le nom saisi, `ListenableBuilder`), titre sans bordure ni fond, typographie 15 / w600 / couleur de type, croix d’annulation en colonne action. Pas de snackbar de succès. | **RET** · I Obs partielle | ✓ TAC-04 · ✓ ICO-01 |
| 06-H §6 ; H-C1 ; H-C2 ; STAB-01-C2 §8 | Création rapide / roulette financière | **Biens seulement** : roulette `InventoryCompactRoulette` 34 × itemExtent 17 dans la colonne prix (pas 5 $), valeur initiale 0 $, enregistrée via `createNodeAt(valuation:)`, `showChrome:false` (sans bordure/fond) ; hit-test **plein** de la cellule financière + `touchSlop` normal local (`kTouchSlop`) pour engager la roulette ; hauteur fixe 34 dp (pas de `LayoutBuilder`+`ListWheel` sous `IntrinsicHeight`). Fiches : 48 dp, chrome conservé. | **RET** · I Obs partielle (réception tactile H-C2 non détaillée) | ✓ FIC-03 · ✓ TAC-08 |
| STAB-01 §7 ; STAB-01-C2 ; ARCH-03 §11 | Création rapide / brouillon | Un champ **non vide n’est jamais fermé silencieusement** (appui moyen, autre création, repli du parent, balayage, `clearTransientUi`, **démarrage d’un drag**). Seule la **croix** (ou la validation) efface. Un champ **vide** est jetable. Le renommage modifié reste **non protégé** (réserve documentée). | **RET** · I T Obs | ✓ TAC-09 · ✓ TAC-10 |
| STAB-01-C2 §8 ; 06-J | Création rapide / transition | Ouverture : `setState` seul (pas de `_runKeepingRowY` sur l’insertion) ; focus demandé **seulement si** le champ a une taille réelle, sinon `_closeQuickAdd` ; `_RestingTreeAlign` en largeur finie dans un `ScrollView`. | **RET** | ✓ ARB-12 |
| 03-A §6 ; 06-H §2 | Création rapide / retour | « Aucun message de succès : la ligne qui apparaît est la confirmation. » | **RET** | (proposé) MSG-01 |
| 05-A-C2 §6 ; AUD-01 §11 | Création rapide / portée | Création rapide **commune aux trois espaces** (V3-F01 initial = Biens seulement : texte de `Inventory-v3.md` §D/V3-F01 à actualiser, cf. C-05). | **RET** | ✓ TAC-04 |
| 03-A-C1 §9-10 ; 03-A-C2 §16 | Création rapide / arbitrages | Destination d’un bien-contenant : **tranchée en 06-D (frère)**. Fenêtre 400 ms → 350 ms. Délai de 350 ms emplacement : à valider en usage. | **RET** / **OUVERT** (acceptabilité ergonomique, jamais exprimée par rapport dédié) | ✓ TAC-04 |

### 3.4 Gestes, seuils et reconnaissance tactile

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| 03-A-C2 §5 ; ARCH-03 §9 ; Inventory-v3 §D | Seuils temporels | `mediumPress` **350 ms** · `longPress` **850 ms** (délai `LongPressDraggable`) · `tripleGap` **350 ms** · `scrollArmDelay` **180 ms** ; regroupés dans `TreeGesturePolicy` ; **pas de réglage utilisateur**. Code actuel : mêmes valeurs (+ `expandHoverDelay` 650 ms). | **RET** · I T(valeurs) Reçu-6098 | ✓ TAC-01…04 |
| STAB-01-C1 §3-5 ; ARCH-04-C3 §4-5 ; ARCH-03 §9 | `touchSlop` | `dragTouchSlop` = **56 dp** : seuil d’annulation du clic de ligne **et** seuil du défilement/appui long ; **isolé** : n’enveloppe que le sous-arbre `LongPressDraggable` (jamais `_TreeSwipeRow`). Le seuil de 18 px est **abandonné**. Code actuel : `dragTouchSlop = 56`. | **RET** · I T Obs | ✓ TAC-03 · (proposé) TAC-12 |
| 06-J §5 ; STAB-01 §3 | Reconnaissance de ligne | Press de ligne par **`Listener`** (pas `TapGestureRecognizer`) — résiste aux `notifyListeners` des totaux Biens ; notification des totaux **différée** (`addPostFrameCallback`) ; ignore les traits > slop et les appuis ≥ long-press. | **RET** · I Obs | (proposé) TAC-12 |
| 06-H-rendu §5 | Triple clic / fermeture d’info | Ne fermer l’info que hors séquence triple (**premier tap**), clear synchrone sans correction de scroll (sinon `setState`/`_runKeepingRowY` entre taps 2–3 cassent la séquence). | **RET** | ✓ TAC-04 |
| 03-A-C2 §4 ; ARCH-03 §8 | Appui long / drag | ≥ 850 ms ; racine exclue ; ferme info/swipe/quick vide ; **bloqué** si brouillon de création non vide (`canStartDrag`, `maxSimultaneousDrags=0`). Drag Biens/Stock/À acheter. | **RET★** (Actions : pas de drag, RET-11) | ✓ TAC-03 · ✓ RET-11 |
| ARCH-04-C3 §1-5 | Feedback de drag | `feedback` = `SizedBox.shrink()` (aucun ghost titré) ; retour = `childWhenDragging` + cibles de drop. Hypothèse « Tooltip » **réfutée** : la « bulle » était le feedback du drag. | **RET** · I Obs | (proposé) TAC-11 |
| 06-H §1 ; 06-I §5 ; 03-B §10 | Balayage / présentation | `_TreeSwipeRow` unique (pas de `Dismissible`/`Slidable`) ; bande `chipFill` **superposée** en overlay (révélation par `ClipRect`/`OverflowBox`) — **la ligne ne se translate pas** (icône, titre, indentation, ramifications immobiles) ; **44 dp par action** ; **clic explicite obligatoire** : le balayage seul ne retire, ne supprime, n’achète, ne change pas l’objectif ; `HitTestBehavior.deferToChild` sur la ligne glissée ; référence visuelle `_SwipeActionButton` ; icônes seules (libellés = `Semantics`). | **RET** · I T(matrice) Obs partielle | ✓ TAC-05 · ✓ TAC-06 · (proposé) TAC-13 |
| 06-I §5 ; ARCH-04-C3 §6 ; ARCH-03 §8-9 | Balayage / matrice par espace-type | **Gauche→droite (LTR)** : Renommer + Supprimer pour tout emplacement et produit Stock ; Biens item/contenant : Renommer + Retirer + Supprimer. **Droite→gauche (RTL)** : Biens item/contenant : Vendre · Donner · Réparer · Aucun ; Besoin À acheter : Acheter · Abandonner ; emplacements, produits Stock : aucune action RTL. **Racine : aucun balayage.** Contrôles : Retirer = motif + confirmation + historique ; Supprimer = `deleteNodePermanently` (refus racine et nœud non vide) ; Abandonner ≠ Supprimer (libellés toujours distincts) ; Acheter **ouvre** `PurchaseAcquireScreen`. | **RET★** (V4 ajoute « Créer une action » — ACT-03 ; retire rappel nœud) · I T(matrice) Obs LTR/RTL partiels | ✓ TAC-05 · ✓ TAC-06 · ✓ ACT-03 |
| 06-I §6 ; AUD-02 §5 | Renommage rapide | Balayage → Renommer → `_QuickAddRow(rename:true)` **prérempli avec le nom brut** (jamais le nom affiché) → `InventoryEngine.renameNode` (même id, parent, ordre, descendants, quantité, valorisation, médias, historique ; `icon_key` non touché) ; racine : fiche seulement. | **RET** · I T(engine) Obs (champ+X) | ✓ TAC-05 · ✓ TAC-10 |
| 06-I §7 ; AUD-02 §7 | Valorisation inline | Tap sur la **colonne prix** (Biens, hors sentimental / niveau Stock) → roulette financière existante + ✓/× ; **aucune mutation silencieuse** ; « Aucune » ≡ 0 $ ; les **cœurs** sentimentaux : fiche seulement (compacité). | **RET★** (V4-05-C4 « Zone B éditable » ; cœurs inline = **à vérifier**) | ✓ TAC-08 · ✓ BIE-02 |
| 03-B §10 ; ARCH-01 §5 | Balayage d’espace | Changement d’espace par balayage sur la **barre de navigation inférieure** uniquement (le corps de l’arbre garde les gestes horizontaux de ligne) ; `blocksSpaceSwipe` pendant drag/arming/swipe/panneau ouvert. | **RET★** (4 destinations en V4 : à vérifier) | ✓ NAV-01 · ✓ TAC-09 |
| ARCH-03 §4-11 ; ARCH-05 | Coordination | `TreeGesturePolicy` (seuils, matrice) · `TreeInteractionSession` (immuable) · `TreeInteractionCoordinator` (`ChangeNotifier`, aucune règle Engine) · `TreeGeometryPolicy` ; **un seul** moteur gestuel pour les trois espaces ; pas de Riverpod/go_router ; états coexistants autorisés (expansion/info/géométrie), exclusions explicites (info ↔ swipe ↔ valuation ↔ draft…). Matrice des transitions §8 d’ARCH-03. | **RET★** (réutilisé par Actions : `TreeHierarchy`, press detector, swipe) | ✓ TAC-09 · ✓ IDN-03 |
| ARCH-02 §9, §13 ; ARCH-03 §16 | Pistes P1–P7 | Pistes ergonomiques (contenu de sous-ligne, préservation de contexte, séries de créations, signaux d’état, actions contextuelles) = **hypothèses non approuvées** ; ne pas figer timings, liste des boutons de swipe, couleurs, paddings en loi permanente. | **OUVERT** (non approuvé) | — |

### 3.5 Objectifs → actions

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| V3-00 §3 F04 ; 03-A §8 ; 03-B §9 | Objectifs | `ItemObjective` = `none / sell / donate / repair` ; **Donner** = valeur de plus (colonne `objective` sans CHECK de valeur, pas de migration) ; ordre des pastilles Aucun, Vendre, Donner, Réparer ; une active ; défaut Aucun ; **distinct** du retrait `WithdrawalReason.donation` (choisir Donner laisse le bien actif) ; affichage en sous-ligne **seulement si ≠ Aucun**. | **RET★** | ✓ BIE-03 · ✓ OBJ-02 |
| 03-B §9 ; 06-I §5 ; AUD-02 §4 | Objectifs / geste | Objectif posé par balayage RTL (Biens) via `updateItemObjective` → `updateAndOptionallyMove` (champs conservés). Objectif ≠ retrait ≠ suppression. | **RET★** | ✓ TAC-06 · ✓ BIE-03 |
| 05-A-C1 | Objectifs / intégrité | `repairAccidentalSellObjectivesOnce` (UX-ARB-02) **supprimé** : il réécrivait tous les `sell` en `none` à chaque accès Biens tant que la préférence `ux_arb_02_objective_none_repair` n’était pas posée (détruisait seed, restaurations, objectifs volontaires). Objectifs conservés après redémarrage, `force-stop`, restauration, réinstallation. | **RET** · I Obs(émulateur) | ✓ INV-02 · ✓ BIE-03 |
| V3-00 §3 ; Inventory-v3 §C (« Espace Actions / rappels V4 : O ») | Objectifs → actions | **V3 n’a aucune notion d’action** : l’objectif n’est qu’une étiquette de nœud. Aucun lien objectif→action n’existe dans les rapports V3. Le passage « objectif → action `objective_*` » (anti-doublon, retrait manuel sans recréation) est une décision **V4** (contrats §3.4). | **REMP-V4** (prolongé) | ✓ REL-02 · ✓ BIE-03 · ✓ ACT-01 |
| ARCH-01 §11 ; ARCH-02 §21 | Actions ↔ bien (anticipation) | Contraintes posées pour V4 : action = **référence** à `nodes.id` (stable au renommage/déplacement, vérifié T2) ; table nouvelle, **pas de copie de nœud** ; ne pas ajouter Actions comme 4ᵉ `InventorySpace` réutilisant les règles de contenance ; ne pas dupliquer `InventoryTreeScreen` (second contrat de gestes) ; sauvegarde = bump `backupDataSchemaVersion` + lecture 1…N ; devenir d’un bien supprimé/retiré = arbitrage V4. | **RET★** (réalisé : projection sans 4ᵉ `space`, FK RESTRICT — resume §2.3-2.4) | ✓ ACT-01 · ✓ REL-03 · ✓ INV-03 |
| 06-I §8 | Reclassement | Emplacement → bien-contenant (fiche Biens « Transformer en bien-contenant ») : même id, nom, parent, ordre, descendants, médias, historique ; `quantity=1`, `objective=none`, valorisation vide ; refus : racine, hors Biens, type ≠ location ; pas de transition inverse, pas de migration. | **RET** · I (UI non rejouée sur Motorola) — V4 : à vérifier | (proposé) BIE-06 |

### 3.6 Trois espaces — convergence et acquisition

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| AUD-02 §1-3,12 ; 05-A-C2 §2-5 | Convergence | Un seul `InventoryTreeScreen` / `InventoryTreeController` / `InventoryCreationScreen` / `InventoryParentField` / `InventoryCompactRoulette` pour les trois espaces ; divergences **justifiées** (DJ) : objectifs/médias/roulette financière/retrait = Biens ; niveaux + quantité de référence = Stock ; prix cible, `×N`, Acheter/Abandonner = À acheter ; interdiction du bien simple sous Inventaire = Biens. Divergences historiques injustifiées (DH) corrigées : création rapide, chemins orthographiés, parseur monétaire, niveau Stock. | **RET** | ✓ IDN-03 · ✓ BIE-01 · ✓ STO-01 · ✓ ACH-01 |
| 05-A-C2 §6 ; 06-I | Parseur / niveau Stock | Un seul `parseCadCents` (`_parseCents` supprimé) ; **niveau de Stock persisté à Enregistrer** (état local, Annuler restaure) ; chemins de désambiguïsation via `InventoryName.display`. | **RET** · I T | ✓ STO-01 · ✓ FIC-01 |
| AUD-02 §10 ; 06-I §1-3 | Acquisition | **Destination = sélection réelle** : `InventoryParentFieldState._syncSelectionWithCandidates` commit le 1ᵉʳ candidat admissible (ou efface une sélection devenue inadmissible) ; `+` de création de position (`showQuickAdd`) réutilise la création d’emplacement des fiches ; aucun candidat → message explicite, **sans** réautoriser Inventaire pour un bien simple. Parcours réel observé (Friteuse → Appartement). | **RET★** (la **roulette de position** V3 est remplacée par le sélecteur hiérarchique V4 — RET-09) | ✓ REL-04 · ✓ FIC-02 · (proposé) REL-06 |
| AUD-02 §11 ; 06-I §4 | Champs 48 dp | Prix cible, quantité de référence, prix payé : hauteur `valuationControlHeight` (48), **pas d’`isDense`** sur `TextField` sans icône (cause : le décorateur perd `kMinInteractiveDimension`) ; « Abandonner » : `maxLines 1` + ellipsis. | **RET** · I Obs (structure) | ✓ FIC-01 · (proposé) FIC-05 |
| AUD-02 §7,9 ; 05-A-C2 §12 | Prix cible | Reste **texte** (pas de roulette) ; quantité/prix cible non dans la bande de balayage. | **RET** | ✓ ACH-01 |
| 03-B ; AUD-02 §3 | Miniatures | Biens uniquement (V3-F05) ; Stock / À acheter non étendus. | **RET** | ✓ ARB-08 · (proposé) BIE-07 |
| Inventory-v3 §B vs 05-A-C2 §5, FINAL-01 | Stock niveaux | V3 documenté : niveaux **1 / ½ / ¼ / 0** (4 niveaux) dans les rapports ; `Inventory-v3.md` §B actuel écrit 5 niveaux (1, ¾, ½, ¼, 0) — graduation V4-04-C2. | **REMP-V4** (4→5 niveaux) · cf. C-02 | ✓ STO-01 |

### 3.7 Notifications V3 (messagerie d’interface — aucune notification système)

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| 06-F §1-2,5-6 | Messages / canal | Point d’entrée unique `showInventoryMessage`/`showInventoryMessageOn` (`lib/app/inventory_messages.dart`) ; **`MaterialBanner` → `SnackBar` flottant** (overlay, marge, durée **3 s**, action de fermeture, `clearMaterialBanners`) : **jamais de hauteur de layout** prise au corps de l’écran. Pas de nouveau framework de notifications. | **RET** · I Obs partielle | (proposé) MSG-01 |
| 06-F §3 ; 06-H §2 | Messages / supprimés | Supprimés : `dragHint`, « Ordre mis à jour. », « Élément déplacé. », `creationSuccess` (« Élément ajouté. »), `editSuccess` (« Modifications enregistrées. »), succès objectif/quantité/déplacement/réordonnancement (déjà muets). Principe : **un résultat immédiatement visible ne se double pas d’un message** ; chaînes laissées dans `app_strings.dart` (non nettoyées). | **RET** | (proposé) MSG-01 |
| 06-F §4 ; 06-H §2 ; 06-I §3 | Messages / conservés | Conservés : **erreurs** (création, sauvegarde, déplacement), confirmations **dialogales** avant retrait/suppression, succès de parcours spéciaux (retrait, suppression, abandon, **acquisition** « Achat enregistré. »), sauvegarde/restauration (Paramètres). | **RET** | (proposé) MSG-01 · ✓ ACH-01 |
| ARCH-04-C1 §2-5 ; ARCH-04-C2 §1 | Infobulles | Tous les `Tooltip` / `IconButton.tooltip` de l’**arbre** supprimés (3 espaces) → `Semantics`. Tooltips **hors arbre** (fiche, barre d’actions, navigation) : non touchés, portée à décider. | **RET** (arbre) / **OUVERT** (hors arbre) | (proposé) TAC-11 |
| ARCH-01 §11 ; V3-00 ; Inventory-v3 §C | Notifications système / rappels | **Aucune** notification système, aucun planificateur, aucun rappel en V3. L’intervalle de 7 jours = choix produit, non démontré (fondements §3). | **REMP-V4** (cloche, AlarmManager, notifications Android — RAP-01…06) | ✓ RAP-04 · ✓ RAP-05 |
| GOV-01 §4-5 | Principes rappels (V4) | Les 8 principes du blueprint V4 (sélectif, ressources/actions, mémoire externe active, rappel jusqu’à réalisation/abandon, 7 j par défaut modifiable, 1 notification active par action, report sans modifier la fréquence, cloche commune aux 4 espaces) ont été vérifiés présents ; seule clarification : « Inventorisation sélective et progressive, sans obligation d’exhaustivité ». | **RET★** | ✓ IDN-01 · ✓ RAP-01…04 |

### 3.8 Sauvegarde, données, médias

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| V3-01 §10 ; V3-02 §8-9 ; V3-05-A §6 | Sauvegarde / format | `.invbackup` **format 2**, **données 4** en V3 : même JSON que données 3 ; le bump existe pour qu’un lecteur plafonné à 3 **refuse avant toute écriture** (`unsupportedVersion`) ; V3 lit données 1…4 et formats 1–2 ; données ≥ 5 refusées. Intégrité : longueur + SHA-256 du payload ; chemins média relatifs (`/`, jamais `\`, absolu, `..`). Journal `pending → db_ready → committed` dans la base (ne voyage pas). | **RET★** (principe) / **REMP-V4** (valeur : données 5 `actions`, 6 `reminders`, 7 `notes` ; code actuel **10**) | ✓ SAU-02 |
| V3-05-A §6-12 | Sauvegarde / qualification | Émulateur (4056) : export SAF réel (Paramètres → dialogue non chiffré → DocumentsUI), **restauration avec remplacement** (parasite absent, 5 médias SHA-256 identiques), **réinstallation vierge + restauration**, archives historiques format 1 et 2/3 restaurées, refus (tronqué, altéré, empreinte, format 99) sans toucher l’inventaire. Interruption pendant restauration : **non rejouée** (couverte par tests). Remplacement, pas fusion. | **RET** · Obs (émulateur) — réception physique **non faite** | ✓ SAU-02 |
| FINAL-01 §11 ; Inventory-v3 §G | Sauvegarde / SAF | Parcours SAF réel **non rejoué** en FINAL-01 (risque inventaire personnel) ; réserve « Moyen — **à vérifier avant toute distribution** ». | **OUVERT** | ✓ SAU-02 |
| V3-02 §3-4 ; V3-01 §7 ; 03-C | Titre | `nodes.name` = texte saisi (trim, vide refusé, 80 caractères max sauf réenregistrement d’un historique plus long) ; **aucun** `display()` à l’écriture ; affichage calculé par `inventoryDisplayName` ; titres existants non réécrits ; recherche = `moor_contains` sur le nom stocké **+** correspondance sur la forme affichée ; icônes lues sur le nom stocké. | **RET** · T Obs | ✓ LIN-01 · (proposé) INV-06 |
| 03-C §3-11 ; V3-01 §4-5 | Orthographe d’affichage | `TitleOrthography` (hors ligne, déterministe) : protège majuscules/chiffres/tirets/mots < 4 lettres ; mot connu (fr/en/es) conservé ; accent restauré si une seule surface ; sinon **un seul** candidat DL-1 ; en cas de doute → original ; typographie V3-02 après correction ; cache LRU 256 ; stems ~570 Ko gzip ; jamais de traduction ; jamais de score inventé. Coûts mesurés : ~1,5 s au boot (AVD), PSS ~350 Mo (~160 Mo Dart) — réserve. Hunspell runtime écarté (50 s / mot). | **RET★** (raffiné par V4-09-C2 : à vérifier) · I T(sonde) Obs | ✓ LIN-01 |
| V3-02 §6 ; 03-B §5 | Photos | WebP qualité 80, `keepExif:false`, un fichier `photos/<uuid>.webp`, côté long **≤ 320** (`maxLongSide`, **dimensions cibles exactes** car `calcScale` fixait le *petit* côté à 320) ; anciennes photos non recomprimées ; documents = copie fidèle (`documents/`) sans recompression. Code actuel : `maxLongSide = 320`. | **RET** · I Obs(AVD) — encodeur Motorola non remesuré | (proposé) DON-07 |
| ARCH-02 §16-19 ; ARCH-04 §8 ; ARCH-04-C1 §6 | Données historiques | `barcode_ref`, `purchase_*`, `node_documents`/fichiers, `condition`, `stock_unit` : **information non abandonnée** (UI retirée ≠ donnée abandonnée) — jamais supprimées, migrées vers le vide ni omises de la sauvegarde ; toute réflexion sur leur réexposition = autre mandat. Retirés (sans valeur informationnelle) : `show_advanced` + préférence + interrupteur Paramètres, `description`, `categories`/`node_categories`, `unit_cost_cents`. Contrat JSON données 4 conservé (clés nulles/vides) ; backup « données 5 nettoyé » = **OUVERT**. | **RET** (précision contraignante) | (proposé) INV-05 · ✓ DON-01 |
| ARCH-04-C2 §3-5 ; Inventory-v3 §F | Schéma SQLite | Schéma 18 propre ; `onUpgrade` → **reconstruction propre** (`_recreateCurrentSchema`) au lieu de chaînes de migrations (source de l’incident FK v17) ; `pm clear` sur le package Inventory autorisé en développement (autorisation utilisateur C2) ; continuité = sauvegarde/restauration. Code actuel : `schemaVersion` **25** (recréation si `from < 20` selon resume §2.6). | **RET★** pour le dev · **OUVERT** : politique de **mise à jour des installations distribuées** (FINAL-02 §18.5 ; `Inventory-v3.md` §G) | ✓ SAU-01 · (proposé) SAU-04 |
| ARCH-04 §5-13 | Paramètres | Option « Afficher les informations avancées par défaut » **supprimée** (n’avait plus de lecteur UI depuis UX-CORR-04). Paramètres restants : Aide, À propos, Enregistrer, Restaurer. | **RET** | ✓ PAR-01 |
| 06-I §8 ; 05-A ; FINAL-01 | Icônes | Icône manuelle (`icon_key`) prioritaire sur l’auto ; vide/inconnu = résolution/générique ; sélecteur depuis le préfixe du champ nom de la fiche (3 espaces) ; création rapide = résolution auto (pas de `iconKey`) ; `renameNode` ne touche pas `icon_key`. Choix manuel **jamais rejoué bout-en-bout** sur appareil (réserve M5.1). | **RET** · T(resolver) | ✓ ICO-01 |
| V3-01 §8 ; Inventory-v3 §H ; FINAL-02 §14 | Windows / sync | Windows **reporté, non abandonné** (VS C++ absent, `flutter_image_compress` sans Windows, SAF à remplacer, gestes à concevoir) ; transfert `.invbackup` inter-plateformes ambition F10 ; synchronisation hors V3. | **REP** | ✓ REP-01 · ✓ REP-02 |

### 3.9 Qualité, tests, gouvernance

| Source | Domaine | Décision | Statut | IDs suggérés |
|---|---|---|---|---|
| ARCH-05 §1-16 ; FINAL-01 §4-5 | Socle de tests | `flutter test --concurrency=1` → +112 ~4 / 0 échec ; fixtures adaptées aux racines permanentes (pas d’assertion affaiblie) ; `test/helpers/engine_fixtures.dart` ; 4 tests ignorés justifiés ; `dev34_tree_alignment_test` supprimé ; tests coordinateur/politique/géométrie/icônes/racines ajoutés ; `docs/testing.md`. Un test de constante/matrice **≠ preuve tactile**. | **RET** (contrats) | ✓ INV-02 |
| ARCH-02 §20.5 ; ARCH-05 §21 | Ce qu’on ne fige pas | Ne pas figer en test : seuils ms, liste exacte des boutons de swipe, couleurs, paddings, texte d’infobulle, structure interne des widgets. Figer : invariants métier (id stable, pas de cycle, racine protégée, valorisation exclusive, objectif ≠ retrait, Stock, atomicité acquisition, `icon_key`, titre brut, refus de version inconnue, brouillon non vide protégé, ouverture de sous-ligne indépendante du contenu). | **RET** | — |
| FINAL-01 ; FINAL-02 §3,19 | Réception V3 | « Réception globale favorable sous réserves » ; « Référence V3 établie sous réserves » (`2.0.0+4098` / Motorola 6098 / schéma 18 / sauvegarde 2·4) ; pas une certification ni une clôture multiplateforme. Registre des réserves : `Inventory-v3.md` §G. | **RET** | — |
| GOV-01 §2-3 | Hiérarchie documentaire | Philosophie > fondements > UX > onboarding > blueprints > spécifications > rapports ; les directeurs n’autorisent rien hors blueprint/spec/mandat. | **RET** | ✓ IDN-01 |
| FINAL-02 §10-12 | Nommage des rapports | Convention `<seq>-<cycle>-<domaine>-<mandat>…` **proposée, non appliquée** ; remplacée de fait par `.cursor/rules` §7.1 (`<cycle>-<domaine>-<nn>…`). | **REMP-V4** (règle permanente §7.1) · cf. C-10 | — |
| ENV-ADB-01 ; V3-STAB-01 §13 | Environnement ADB | Le port d’**association** TLS ≠ port de **connexion** ; relire `adb devices -l` (le port change) ; `adb install -r`, jamais `flutter install` ; procédure dans `docs/dev-adb.md`. Les garde-fous de périmètre Android (package exclusif, premier plan avant injection, pas de HOME) relèvent désormais de §7.3 de la règle permanente. | **RET★** (outillage ; hors norme produit) | — |

---

## 4. Ce qui a été remplacé par V4 vs ce qui doit rester

### 4.1 Remplacé / retiré / dépassé par V4 (ne pas reporter tel quel dans le référentiel)

| Élément V3 | V4 | Source V4 | Verdict |
|---|---|---|---|
| Absence de rappels / notifications système (V3 = SnackBar seulement) | Rappels **Actions uniquement** ; cloche commune ; notifications Android (AlarmManager) ; cycle 1→3→7→14→30 j | V4-05-C6, RAP-04 ; resume §7 | **Ajouté** — les SnackBars V3 ne sont **pas** retirés par ce que j’ai pu vérifier (à confirmer) |
| Rappels directs sur Stock / À acheter / Biens (arbitrages V4-05-C2…C5) | Rappels **nœud** refusés (`reminderEligible=false`, `configureNodeReminder` refuse) ; lignes legacy `node_id` conservées non planifiées | V4-05-C6 ; RET-01 ; STO-02 | **Remplacé** : **Stock V3 = niveaux sans rappel** → rien à restaurer côté Stock |
| Stock temporel spécialisé (plan V4-00) | Abandonné ; Stock V3 conservé | RET-10 ; V4-00-C1 | **Abandonné** |
| Stock 4 niveaux (1, ½, ¼, 0) | 5 niveaux (1, ¾, ½, ¼, 0) | V4-04-C2 ; STO-01 | **Remplacé** |
| Compteur d’enfants en sous-ligne ; chemin d’emplacement en sous-ligne | Compteur **au titre** `Nom (N)` ; plus de chemin ni de compteur en sous-ligne ; icônes image/doc | V4-12 | **Remplacé** |
| Indent 22 / plafond 66 / trait 1,0 / `#8A9695` | `indentPerLevel` 16, plafond 5 niveaux, trait 1,2, couleurs d’harmonie | V4-10, UX-04 ; code | **Remplacé** (principes ramification restent) |
| Couleurs de type `#0B3D3A / #2B6CB0 / #5C6564` | Rôles chromatiques `chromaticRoleFor`, harmonies | UX-01…03 ; CHR-04 | **Remplacé** (principe « type = couleur unique, pas de badge » reste) |
| Roulette de **position** (fiche, acquisition) | Sélecteur hiérarchique pas-à-pas linéaire | V4-14…17 ; RET-09 | **Remplacé** (roulette **financière** reste) |
| Objectif = simple étiquette | Objectif → action `objective_*` (sans rappel) | contrats §3.4 ; BIE-03/REL-02 | **Prolongé** |
| Sauvegarde données 4 | données 5 (`actions`), 6 (`reminders`), 7 (`notes`) ; code **10** | resume §6 ; `backup_contract.dart` | **Remplacé** (mécanisme de versionnement reste) |
| Schéma SQLite 18 | 22 (resume) ; code **25** | resume §2.6 ; code | **Remplacé** (politique « recréer si `from < 20` » reste) |
| `Inventory-v3.md` §D « triple clic : éligibilité Biens » | Trois espaces (+ sœur sur Actions) | 05-A-C2 ; TAC-04 | **Dépassé** (cf. C-05) |
| Drag partout | Pas de drag Actions | RET-11 | **Retiré** (Actions seulement) |
| Balayage Biens (objectifs / retrait) | + « Créer une action » ; bouton « Ajouter action » fiche retiré | ACT-03 ; RET-05 | **Enrichi** |
| Plan FINAL-02 de nommage | Règle §7.1 | rule | **Remplacé** |

### 4.2 Doit rester (acquis V3 non remplacés, à porter au référentiel)

1. Racine permanente par espace et ses protections ; pas de bien simple sous la racine Biens (BIE-05 proposé).
2. Gestes : tap court / **350 ms** / **850 ms** / triple **350 ms** ; `dragTouchSlop` 56 isolé du swipe ; `Listener` de ligne ; swipe **overlay sans translation**, 44 dp/action, **clic explicite obligatoire**, racine non balayable ; matrices LTR/RTL par espace/type (hors ajouts V4).
3. Sous-ligne : appui moyen, tous types, **indépendante du contenu**, crayon toujours, une seule ouverte, fermetures automatiques listées en 06-G.
4. Création rapide : frère du même type, cycle unique, ligne native, brouillon non vide **jamais** détruit sans croix, icône dynamique, roulette financière Biens seulement.
5. Centrage `_RestingTreeAlign`, expansion initiale silencieuse, jamais d’arbre masqué, pas de recentrage pendant interaction, révélation minimale du champ rapide.
6. Ramifications : un seul painter non interactif, icône→icône, `passThrough` sur sous-ligne/champ, pas de chevrons.
7. **Aucune bulle descriptive** dans l’arbre (Semantics seulement) ; messagerie `SnackBar` flottant, succès ordinaires non notifiés.
8. Titre stocké brut / affichage calculé / orthographe locale unique-only ; recherche sur nom stocké + forme affichée ; icône manuelle > auto.
9. Intégrité : conservation des objectifs ; barcode/achat/documents **non abandonnés** ; refus de version de sauvegarde inconnue **avant** écriture ; restauration = remplacement ; photos 320/q80, documents fidèles.
10. Convergence des trois espaces (un seul moteur gestuel/arborescent ; divergences = métier) ; acquisition à destination effectivement retenue ; champs 48 dp.
11. Windows/sync : reportés, non abandonnés.

### 4.3 Points V4 à vérifier avant d’écrire au référentiel (non tranchés ici)

- Cœurs sentimentaux éditables en inline (V3 : fiche seulement) — V4-05-C4 / V4-07-C1.
- « Retrait/Suppression » du balayage Biens — V4-15-C2 (« centralisation retrait/suppression arborescence »).
- Création de position depuis l’acquisition (`+`) après V4-14…17.
- `Transformer en bien-contenant` (fiche) toujours présent ?
- Balayage d’espace sur barre inférieure à 4 destinations.
- SnackBar flottant toujours canal des messages à côté de la cloche.

---

## 5. Réserves V3 ouvertes à la clôture (Inventory-v3 §G + rapports)

| Réserve | Source | Statut |
|---|---|---|
| Rename modifié non protégé comme brouillon de création | ARCH-03 §11, ARCH-05 §11 | OUVERT (faible) |
| Gestes : couverture auto partielle ; réception tactile = 6098 collectif | FINAL-01 §8,13 | OUVERT |
| Géométrie surtout « policy » (pas de test de coordonnées) | ARCH-05 §14 | OUVERT |
| 4 tests ignorés (recherche, FAB, 2 `node_move`) | ARCH-05 §15 | OUVERT |
| SAF réel non rejoué | FINAL-01 §11 | OUVERT (moyen) |
| Recherche UI et opérations métier UI non intégralement rejouées | FINAL-01 §6-8 | OUVERT |
| Premier lancement parfois long (spinner jusqu’à force-stop vu en C2) | ARCH-04-C2 §11 ; FINAL-01 §10 | OUVERT (faible) |
| Politique de mise à jour distribuée vs reconstruction | FINAL-02 §18 | OUVERT |
| Cas « champ bas masqué par le clavier » ; séries de créations ; triple clic Biens (3 types) | 06-J §13 ; STAB-01 §16 | OUVERT (à recevoir au doigt) |
| Interrupteur / préférences hors arbre : tooltips fiche/navigation | ARCH-04-C1 §16 | OUVERT |
| Après dépassement de l’écran, le repli d’un arbre ne le recentre pas | STAB-01 §14 | OUVERT (facultatif) |
| Drag complet au doigt jamais démontré (ADB) | ARCH-04-C2 §2 ; ARCH-03 §19 | OUVERT |
| Backup données 5 « nettoyé » | ARCH-04-C1 §7 | OUVERT (dépassé par bumps V4) |
| Valorisation 0 $ → absente à l’import (`normalizeLegacyNode`) | 03-A §9 | RET (comportement antérieur) |

---

## 6. Contradictions et divergences documentaires constatées

| ID | Constat | Impact | Traitement proposé |
|---|---|---|---|
| C-01 | **Compteurs** : V4-12 §1 dit que le compteur était absent du titre avant V4-12 ; plusieurs rapports V3 (06-B, FINAL-01, ARCH-04-C2) citent `Inventaire (5)`, `Salon (1)`, `Inventaire (0)` à l’écran. Source (titre, sémantique, dump UIAutomator) non précisée. | Provenance de ARB-07 ambiguë | Ne pas attribuer de décision V3 « compteur au titre » ; ARB-07 = V4-12 |
| C-02 | `Inventory-v3.md` §B annonce **5 niveaux** Stock ; les rapports V3 (05-A-C2, ARCH-05, FINAL-01) parlent de **4 niveaux** 1/½/¼/0. | §B a été touché après V3 (V4-04-C2) | Signaler ; STO-01 = 5 niveaux (V4) |
| C-03 | Création **successive** (03-A, 03-A-C2 §8, 06-A §5) vs **cycle unique** (06-D §2, ARCH-02 §8 « single-shot »). | Risque de réintroduire une boucle | Dernier gagne : cycle unique |
| C-04 | Direction des balayages : 03-B « gauche = objectifs, droite = retrait » (sens du doigt) vs 06-I/ARCH-03 « LTR / RTL » (gauche→droite = Retirer/Supprimer ; droite→gauche = objectifs). | Confusion de vocabulaire | Normaliser en LTR/RTL (sens du geste) |
| C-05 | `Inventory-v3.md` §D / V3-F01 : « création rapide (éligibilité **Biens**) » ; 05-A-C2 l’étend aux 3 espaces (ARCH-01 §6 le note comme « au-delà du texte initial »). | Document de référence V3 partiellement dépassé | Actualiser la ligne §D (hors ce mandat) |
| C-06 | Numéros dupliqués : deux « 06-C » (ajustement 4063 / raffinement 4065), deux « 06-D » (restauration 4064 / uniformisation 4066), quatre « 06-H ». Ordre réel ≠ ordre numérique. | Risque de citer le mauvais rapport | Citer par `fichier + build` (§1) |
| C-07 | Certains rapports 06-C raffinement, 06-D unif., 06-F : **jamais installés** (ADB absent) ; leurs décisions n’ont été reçues qu’indirectement via builds suivants (06-E, 06-G). | Niveau de preuve par rapport | Statut « Reçu-6098 collectif » uniquement |
| C-08 | 06-C raffinement §3 liste `inventory_inline_sheet.dart` pour miniature secondaire, tandis que 03-B plaçait la photo dans `InventoryNodeLeading` (ligne principale). | Deux emplacements de miniature | 06-C prévaut (sous-ligne) |
| C-09 | ARCH-03, ARCH-05, STAB-01… concluent « EN ATTENTE DE VALIDATION UTILISATEUR » ; FINAL-01/02 et ARCH-05 en-tête citent « base utilisateur validée 6098 » / « réception 6098 favorable » **sans rapport de réception dédié**. | Ne pas inventer de validation par fonction (règle §11) | Citer « déclaré par FINAL-01 §3,8 », pas « validé » |
| C-10 | FINAL-02 §10 propose une convention de nommage `<seq>-<cycle>-…` ; la règle permanente §7.1 impose `<cycle>-<domaine>-<nn>-…`. | Deux conventions | La règle permanente prévaut |
| C-11 | `V3-03-C` rouvre le GO de l’orthographe après le NO-GO de V3-01 (« unique-only ») ; V3-01 reste cité dans plusieurs rapports comme « NO-GO ». | Lecture trompeuse de V3-01 | Chronologie §2 |
| C-12 | `v3-arch-02 §14` classe `description` / catégories « décision après inspection » ; `arch-04` les supprime sans inspection de sauvegardes réelles (autorisation utilisateur C2 / dev). | Précédent de purge | Documenté §3.8 |
| C-13 | Le texte de `Inventory-v3.md` §E–F décrit schéma 18 / sauvegarde 2·4 comme « courant » alors que le code actuel est schéma 25 / données 10. | Lecture « courant » ambiguë | Lire comme « clôture V3 » |

---

## 7. Limites de cette extraction

- **Aucune réception utilisateur n’est ajoutée ni inférée** : « Reçu-6098 » est une déclaration de FINAL-01/ARCH-05, collective, non détaillée par fonction.
- Les valeurs numériques V3 (indent, couleurs) sont données **à titre historique** ; elles ne doivent pas servir de norme (§4.1).
- Les preuves visuelles (`png`/`mp4`) des sous-dossiers n’ont pas été examinées.
- Les rapports V4 n’ont pas été relus intégralement : les verdicts REMP-V4 reposent sur `Inventory-resume-avancement-v1-v4.md`, `v4-ref-06`, le référentiel permanent, `v4-05-c6`, `v4-12` et les constantes du code ; la section 4.3 liste ce qui reste à confirmer.
- Aucun fichier du dépôt n’a été modifié ; aucune commande de build/test/ADB exécutée.
