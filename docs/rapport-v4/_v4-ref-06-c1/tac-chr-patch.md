# V4-REF-06-C1 — Patch proposé : TAC · CHR · ICO · LIN (référentiel fonctionnel permanent)

**Mandat :** V4-REF-06-C1 (documentaire uniquement) · **Date de lecture :** 17 décembre 2026
**Destinataire :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`
**Nature :** proposition de texte de remplacement. **Rien n'a été modifié dans le dépôt** (lecture seule ; scripts de contrôle exécutés hors dépôt).
**Auteur / statut :** sous-agent de rédaction — le propriétaire (agent parent) fusionne ou rejette. Aucune décision produit n'est créée ici ; les points qui exigent un arbitrage sont listés en §1 et §9.

---

## 0. Méthode, base lue, conventions

### 0.1 Documents et sources lus intégralement

- Rapports V3 : `v3-stab-01` (+ C1, C2, C3), `v3-06-d-uniformisation-interactions`, `v3-03-a-c2-harmonisation-interactions-tactiles`, `v3-arch-03-consolidation-architecturale-arborescence` ; en complément `v3-06-i-consolidation-fonctionnelle`, `v3-06-h-c1`.
- `docs/Inventory-v3.md` (sections A–I et exigences V3-F01…F10, règles §6–§8), `Inventory-UX-Principles.md`.
- Code (lecture seule) : `lib/app/tree/*` (`tree_gesture_policy`, `tree_row_press`, `tree_swipe_row`, `tree_interaction_coordinator`, `tree_interaction_session`, `tree_geometry_policy`), `inventory_tree_screen.dart` (séquence de taps, press, drag, drop, quick-add, swipe), `actions/actions_tree_screen.dart`, `inventory_tree_controller.resolveOrganizeDrop`, `main_navigation_screen.dart` (balayage d'espace), `appearance/{chromatic_harmony,harmony_chrome,tree_zone_surface,harmony_launch_cache}.dart`, `app_theme.dart`, `core/icons/inventory_icon_resolver.dart`, `core/domain/{inventory_name,system_locations,inventory_models}.dart`, `inventory_engine.moveNode`.
- Rapports V4 : `v4-ux-01` (+ C1, C2), `v4-ux-02` (+ C1, C2), `v4-ux-03` (+ C1, C2, C3, C4) ; ICO/LIN : `rapport-v2/m5-1-icones-automatiques`, `v4-09` (+ C1…C10). Aucun fichier `*ico*` supplémentaire n'existe hors `v4-09*` et `_v4-09/icon-validation-board.md` (planche d'annexe, non normative).
- Extraits parents `docs/rapport-v4/_v4-ref-06-c1/extract-v3.md` et `extract-v4-details.md` (consultés pour éviter les collisions d'ID et reprendre les écarts déjà signalés E2, E6, E15, E17, E19).

### 0.2 Base du référentiel au moment de la lecture

Le fichier cible est **en cours de modification parallèle** (2 296 lignes à la 1ʳᵉ lecture, > 2 360 à la dernière ; TAC-01…06, TAC-09, ICO-01, LIN-01 ont changé entre deux lectures). En conséquence :

- chaque bloc « REMPLACEMENT » ci-dessous est une **entrée complète** (même gabarit à 14 champs) qui **supplante intégralement** la version courante de l'`ID` ; les ajouts introduits par l'agent parent entre-temps ont été repris quand ils ont été vus (TAC-06 : 4 crans sans « Aucun » ; TAC-09 : brouillon protégé/OUV-05 ; ICO-01 : priorités 1→5, C10 ; LIN-01 : pipelines) ;
- pour chaque entrée, une ligne **Δ** (hors bloc) liste ce que le patch ajoute ou corrige, afin de faciliter une fusion manuelle si le texte courant a encore évolué ;
- les chiffres issus du code (compteurs, couleurs) ont été **recalculés par script** sur les sources et non recopiés des rapports (§5 et §8 le disent explicitement).

### 0.3 Marqueurs de preuve utilisés dans les textes proposés

| Marqueur | Sens (règle 7.2 / 11) |
|---|---|
| **[D]** | Décision documentée (rapport de mandat, contrat, blueprint) |
| **[C]** | Constaté par **lecture du code** (implémenté) — ni compilé, ni testé, ni observé sauf mention |
| **[T]** | Protégé par un test automatisé existant (valeur/contrat) |
| **[O]** | Observé sur appareil par un rapport source (ADB/capture) — jamais « réceptionné » |
| **[Calc]** | Valeur **calculée par script** depuis les sources (contrastes, invariants) |

Aucun élément de ce patch n'est présenté comme « réceptionné par l'utilisateur » : aucune réception favorable n'est attribuable à ces rapports (verdicts « en attente de validation » ou « réception esthétique non déclarée »).

---

## 1. Écarts, contradictions et réserves détectés (à arbitrer ou à consigner)

Classés par importance. « Norme » = ce que le patch propose d'écrire ; « Impact » = effet sur la norme/le code.

| # | Écart | Sources en tension | Résolution proposée dans le patch | Reste ouvert / impact |
|---|---|---|---|---|
| **X1** | **Déclenchement de l'appui moyen** : V3-03-A-C2 §4 et STAB-01-C3 §2 disent « ≥ 350 ms **au relâchement** » ; le code (V4, C7/ARCH-04-C3) ouvre la sous-ligne **pendant le maintien**, au franchissement de 350 ms (`Timer`), avant le relâchement. | V3-03-A-C2 §4 ; STAB-01-C3 §2 ; `TreeRowPressDetector`, `_TreeItemState` | TAC-02 : norme = **pendant le maintien** (motif : devancer la bulle d'accessibilité OEM — C7). Texte V3 marqué historique. | Aucun (écart documentaire). |
| **X2** | **Appui moyen puis maintien jusqu'à 850 ms (espaces drag)** : V3-03-A-C2 §7 écrit « un appui ≥ 850 ms lance l'organisation **sans ouvrir les détails au préalable** ». Dans le code actuel, la sous-ligne s'ouvre à 350 ms ; au démarrage du drag (850 ms) `onDragStarted` la **referme**. | V3-03-A-C2 §7 ; `_TreeItemState`, `TreeInteractionCoordinator.onDragStarted` | TAC-02/TAC-03 : décrire le comportement **effectif [C]** (ouverture transitoire puis fermeture). | **Arbitrage utile** : conserver (ouverture transitoire) ou supprimer ? Non qualifié sur appareil. À ne pas corriger sans décision. |
| **X3** | **Brouillon non vide en Actions** : TAC-09/TAC-11 posent « un brouillon de création non vide n'est jamais fermé silencieusement ». Dans `ActionsTreeScreen`, `syncDraftFromText` n'est jamais appelé → `draftNonEmpty` reste faux ; tap sur une autre ligne, appui moyen sur une feuille, `_onActionPress`, etc. exécutent `_closeQuick()` (qui efface le texte) sans condition. | TAC-09/11 ; `actions_tree_screen.dart` l. 162-231, 291 | TAC-09 : norme conservée (protection commune) + **divergence code déclarée** (Annexe A). | **Écart code ↔ norme** à arbitrer (corriger le code, ou restreindre la norme à Biens/Stock/À acheter). Ne pas masquer. |
| **X4** | **Famille « Pastels » vs « Élégance »** : CHR-01 libelle les 5 dernières harmonies « Pastels » (et Velours « Pastels / nocturne »). Le code (`ChromaticHarmonyFamily.elegance`, `AppStrings.harmonyFamilyElegance = 'Élégance'`) et le rapport C3 disent **Élégance** ; Velours est sombre. De même « nocturne » (colonne Expression) = `ChromaticExpression.dark` (« sombre »). | CHR-01 ; `chromatic_harmony.dart` ; UX-03-C3 §1 | CHR-01 corrigé : **Élégance**, expression **claire/sombre**. | Aucun. |
| **X5** | **Coquille `selectedBag`** dans la liste des compléments chrome de CHR-01 ; le champ est `selectedRow`. Liste incomplète (omet `selectionAccent`, `neutralSurface`). | CHR-01 ; `harmony_chrome.dart` | CHR-01 : liste complète des 16 champs avec valeurs. | Aucun. |
| **X6** | **Barre de navigation inférieure** : UX-03 §3 (fond `neutralSurface`, libellés `navUnselected`) est **remplacé** par UX-03-C2 (fond = `dominant`, libellés/icônes non sélectionnés `onDominant`, indicateur `selectionAccent`, icône sélectionnée `dominant`, `systemNavigationBarColor = dominant`). `navUnselected` est conservé comme champ « legacy ». | UX-03 §3 ; UX-03-C2 §2 ; `app_theme.dart` | CHR-03 : norme = C2. UX-03 marqué historique sur ce point. | Aucun. |
| **X7** | **Géométrie des territoires** : CHR-02 écrit « inset nest 4 ». Le code applique un **retrait gauche suivant l'indentation réelle** (`leftForDepth = 4 + 8 + indentForDepth(depth)`) et un **peek de 4 dp à droite et en bas** (`edgePeek`) ; il n'y a pas d'inset horizontal « par niveau » constant. | CHR-02 ; UX-01-C2 §2 ; `tree_zone_surface.dart` | CHR-02 : formulation exacte. | Aucun. |
| **X8** | **Palettes historiques du Minéral et des titres** : UX-01 (`#34463B`…), UX-02 (surfaces `#ADC5B5`/`#C4CDDF`), UX-03 (dominante `#23463B`), C7 (titres `#287C83`…, AppBar `#0B3D3A`) sont **toutes remplacées** par UX-03-C2 (Minéral = bleu ardoise `#293E52`). Les 21 jeux actuels sont ceux du code. | UX-01/02/03/C7 ; UX-03-C2 ; code | CHR-01 : ne cite que les valeurs du code ; mentions historiques exclues. | Aucun. |
| **X9** | **Chevron** : `Inventory-v3.md` §8 (« expansion des enfants par le chevron ») et l'aide intégrée `AppStrings.helpBrowseBody` parlent encore d'un chevron et d'une sous-ligne ouverte « en touchant la ligne » d'un bien ; V3-06-A/C ont **retiré les chevrons** (tap court de la ligne) et le tap sur un bien simple n'a **aucun effet** (appui moyen = sous-ligne). | V3 §8 ; `app_strings.dart` l. 842 ; V3-06-A/C | TAC-01 : norme = tap court, sans chevron. | **Dette documentaire/UI** : aide intégrée obsolète (hors mandat — à signaler, ne pas corriger ici). Résout E17. |
| **X10** | **Création rapide Stock/À acheter** : V3-F01/V3-03-A-C2 : « pas de création rapide » → remplacé par V3-05-A-C2 (convergence). | V3-F01 ; V3-05-A-C2 ; contrats §3.8 | TAC-04 : norme = les trois espaces (+ sœur Actions). Texte V3-F01 historique. | Aucun. |
| **X11** | **Création « successive » vs « cycle unique »** : V3-03-A-C2 §8 (champ vidé, clavier conservé, réarmement) est **remplacé** par V3-06-D §2 (cycle unique : une création → fermeture du champ et du clavier). | V3-03-A-C2 §8 ; V3-06-D §2 ; code `_submitQuickAdd` | TAC-10/TAC-04 : cycle unique. | Réserve V3 « enchaînement de créations rapides non arbitré » : conservée en OUV. |
| **X12** | **Retour utilisateur sur nom vide en création rapide** : Biens/Stock/À acheter : validation silencieuse (aucun effet) ; Actions (`_confirmSisterCreate`) : message `nameRequired`. | `inventory_tree_screen.dart` l. 1142 ; `actions_tree_screen.dart` l. 365 | TAC-10 : norme = aucune écriture ; l'**écart de feedback** est consigné en Annexe A (non tranché). | Harmonisation éventuelle = décision produit mineure. |
| **X13** | **Deux implémentations de la détection de press** : `TreeRowPressDetector` (Actions, Zone B, cloche) et `_TreeItemState` (Listener inline de Biens/Stock/À acheter) portent la même sémantique. UX-04 §6.3 la classe « divergence résiduelle non justifiée » (= E19). | UX-04 §6.3 ; `tree_row_press.dart` ; `inventory_tree_screen.dart` l. 2248-2308 | Annexe A : **dette**, pas une particularité **S** ; la matrice ne doit pas l'ériger en différence métier. | Mutualisation hors mandat. |
| **X14** | **Tap sur la 3ᵉ frappe d'un emplacement Actions** : reset sans création (ACT-06 §4). Cohérent TAC-04/11. Pas un écart — consigné pour exhaustivité. | — | TAC-04. | — |
| **X15** | **Contrastes titre/maître** : les rapports C3 ne citent que des exemples ≥ 4,5. Le **calcul** [Calc] donne `inventory`/`master` < 4,5 pour **Jazz (4,13), Funk (3,99), Swing (4,05)** et `dominant`/`selectionAccent` < 4,5 pour Rose poudré (3,46), Pivoine (3,95), Lavande (3,53), Améthyste (4,48). Palettes **prescrites** par le propriétaire (« aucune palette altérée pour le contraste », C3 §4.3). | UX-03-C3 §4.3 ; Table D ci-dessous | CHR-01 : consigné comme **réserve factuelle** (non défaut décidé). | Arbitrage éventuel (palette) = décision propriétaire ; rien à corriger sans mandat. |
| **X16** | **Photo — taille** : BIE-05 (version lue) cite « côté long ≤ 1280 px » (V2 M4-2a) ; V3-F06 et le code (`GoodsPhotoStore.maxLongSide = 320`) disent **320 px**, WebP q80. | BIE-05 ; V3-F06 ; `goods_photo_store.dart` | **Hors périmètre du lot** — signalé pour correction par le propriétaire du référentiel (V3 a remplacé V2). | À corriger dans BIE-05 (cf. §4 ICO-05 qui cite 320). |
| **X17** | **Lexique et comptes** : les rapports `v4-09`…`c10` donnent des comptes successifs (351 → 402 → 1 212 clés ; 967 → 3 550 termes ; 791 → 798 représentations distinctes). Les valeurs normatives sont celles de **c10/code** ; vérifiées ici : `familyCount = 1212`, `termCount = 3550`, **1 041** overrides (970 Lucide, 12 Tabler, 19 Phosphor, 40 originaux) + **171** clés Material sans override. | `v4-09-c7` ; `v4-09-c10` ; `inventory_icon_dictionary.dart` ; `inventory_icon_overrides.dart` | ICO-02 : chiffres du code, datés. | Les chiffres dérivent à chaque mandat lexical : voir règle de péremption en ICO-02. |
| **X18** | **« Coordination `et` »** : C3 écrit « `et` non traité comme abstention » ; le code n'abstient que sur `ou`/`or` (`_isCoordinatedAmbiguity`). Conforme ; le référentiel doit dire **`ou`/`or` seulement**. | `v4-09-c3` ; resolver | LIN-04. | — |
| **X19** | **Teinte des glyphes** : V4-09-C1 « teinte applicative `#1F4E4A` » est **remplacée** par UX-02-C2 (icône = couleur du **titre**, rôle chromatique). | `v4-09-c1` §1 ; `v4-ux-02-c2` §3 | ICO-05 / CHR-04 : icône = titre. | — |
| **X20** | **Rappels/RTL Stock** : `Stock : typiquement pas de RTL` → précis : `trailingSwipeCount(stockProduct) = 0` [T]. | TAC-06 | TAC-06 reformulé (« aucun »). | — |

---

## 2. Table des paramètres gestuels (insertion en tête du §4, avant TAC-01)

> Proposition : insérer ce bloc **avant** `### TAC-01`. C'est une table de référence, pas un `ID` ; les entrées TAC renvoient à ses lignes. Source de vérité : `TreeGesturePolicy` (valeurs [T]) et les écrans (valeurs [C]).

````markdown
#### Table des paramètres gestuels (source unique — `TreeGesturePolicy` + écrans d'arbre)

| Paramètre | Valeur | Rôle exact | Source de vérité | Preuve |
|---|---:|---|---|---|
| `mediumPress` | **350 ms** | Seuil d'appui moyen. Un `Timer` est armé au **pointer-down** ; à l'échéance, si le pointeur est toujours actif et non annulé, la sous-ligne bascule **pendant le maintien**. | `TreeGesturePolicy.mediumPress` | [T] valeur · [C] |
| `longPress` | **850 ms** | Délai du `LongPressDraggable` (drag) ; borne **haute exclue** de l'appui moyen (`isMediumPress` : 350 ≤ held < 850). Relâchement ≥ 850 ms sans drag : ignoré (ni tap, ni info). | `TreeGesturePolicy.longPress` | [T] · [C] |
| `tripleGap` | **350 ms** | Intervalle **maximal entre deux relâchements** de taps consécutifs sur la **même** ligne (`sameTapTarget`). Sert aussi de **durée de différé** de l'expansion d'un contenant (TAC-01). | `TreeGesturePolicy.tripleGap` | [T] valeur · [C] |
| `scrollArmDelay` | **180 ms** | Pointeur maintenu n'importe où sur la liste (Biens/Stock/À acheter) → `pressArmed = true` → défilement **verrouillé** (`NeverScrollableScrollPhysics`) pour que le drag gagne l'arène sur le `ScrollView`. Désarmé au relâchement/annulation ; **non armé en Actions** (pas de drag). | `TreeGesturePolicy.scrollArmDelay` ; `_armPressForDrag` | [C] |
| `dragTouchSlop` | **56 dp** (distance euclidienne) | (1) **Annulation d'un tap/appui moyen** si le pointeur s'écarte de plus de 56 dp du point d'appui ; (2) touchSlop effectif **du seul `LongPressDraggable`** = max(56, slop plateforme). **Jamais** appliqué autour du balayage de ligne (ARCH-04-C3). Le seuil historique de 18 px (annulation du tap) est **abandonné** (STAB-01-C1). | `TreeGesturePolicy.dragTouchSlop` | [T] valeur · [C] isolation |
| Slop du balayage horizontal | slop **plateforme** (`kTouchSlop` = 18 dp à défaut de réglage appareil) | Reconnaissance `onHorizontalDrag*` de `TreeSwipeRow` ; plus bas que 56 volontairement. | `MediaQuery.gestureSettings` (non surchargé) | [C] |
| `swipeActionSlot` | **44 dp** | Largeur d'un slot d'action de balayage ; icône 20 dp ; coins d'ink 8 ; fond du panneau `chipFill`. Extent du panneau = `n × 44`. | `TreeGesturePolicy.swipeActionSlot` | [T] · [C] |
| Seuil de verrouillage du panneau | **50 %** de l'extent | À la fin du geste : offset ≥ 50 % de l'extent (dans le sens du geste) → panneau **ouvert plein** ; sinon **fermé** (offset 0). Pas de vitesse. | `_onSwipeDragEnd` | [C] |
| `expandHoverDelay` | **650 ms** | Pendant un drag, survol continu d'un contenant **replié** (cible `nest`) → expansion automatique ; minuterie remise à zéro si la cible ou le type de drop change. | `TreeGesturePolicy.expandHoverDelay` | [C] |
| `autoScrollEdge` / `autoScrollStep` | **56 dp** / **28 dp** | Pendant un drag : pointeur à < 56 dp du bord haut/bas de la liste → défilement de ±28 dp par tick (`Timer.periodic` **80 ms**, `jumpTo`, borné à `[0, maxScrollExtent]`) ; arrêt hors bande, en fin de course ou fin de drag. | `TreeGesturePolicy` ; `_startAutoScroll` | [C] |
| Zones de drop (`verticalRatio`) | **0,28 / 0,72** | Ratio vertical du pointeur dans la ligne cible. Pairs **et** `nest` possible : < 0,28 → avant ; > 0,72 → après ; entre → `nest`. Pairs sans `nest` : < 0,5 avant, ≥ 0,5 après. | `InventoryTreeController.resolveOrganizeDrop` | [C] |
| Balayage d'espace | **280 px/s** ; garde de bord **28 dp** | Balayage horizontal **sur la barre de navigation inférieure** : vitesse ≥ 280 (gauche → espace suivant, droite → précédent, rotation cyclique des 4 espaces) ; ignoré si le geste débute à ≤ 28 dp d'un bord (retour système). | `_swipeVelocity`, `_edgeBackGuard` (`main_navigation_screen.dart`) | [C] |
| Longueur maximale d'un nom | **80** | Champ de création/renommage rapide (`maxLength`). | `InventoryName.maxLength` | [C] |

Aucun de ces paramètres n'est réglable par l'utilisateur. Tests existants : `test/app/tree/tree_gesture_and_geometry_test.dart` et `tree_interaction_coordinator_test.dart` verrouillent 350/850/350, 56, 44 et les comptes de crans ; les autres valeurs ne sont pas protégées par un test.
````

**Δ :** table nouvelle (dispersait 5 valeurs dans TAC-01/03/05 ; en ajoute 9 : `scrollArmDelay` précisé, seuils 50 %, zones de drop 28/72, auto-scroll 80 ms, slop swipe plateforme, balayage d'espace, longueur 80, définition de `tripleGap`).

---

## 3. Remplacements TAC-01 … TAC-06, TAC-09, TAC-10

### 3.1 TAC-01 — Tap court

**Δ :** définit le tap court (durée + tolérance 56 dp) ; **expansion différée de 350 ms** pour tout contenant éligible (et non plus « Biens seulement ») ; expansion **immédiate** des racines/« À classer » ; bien simple sans effet ; double tap sans effet ; ordonnancement avec swipe/info/brouillon ; Actions (hôtes, feuilles) ; résolution E17 (chevron) ; critères Complet/Partiel/Incorrect.

````markdown
### TAC-01 — Tap court

- **Finalité :** Ouvrir/replier une branche, et amorcer la séquence de taps du triple clic (TAC-04). Sélection primaire sans ouvrir de contenu.
- **Besoin :** Explorer l'arbre d'un seul geste, sans chevron ni bouton dédié.
- **Justification :** V3 §D ; V3-03-A-C2 §4, §7, §15 ; V3-06-A / V3-06-C (chevrons retirés) ; V3-STAB-01-C1 (seuil d'annulation unique) ; ARCH-03 §8-9 ; V4-11-C1 (hôtes d'actions). Résout E17 : l'expansion se fait par **tap sur la ligne** (le « chevron » de V3 §8 et de l'aide intégrée est obsolète).
- **Comportement attendu :**
  1. **Définition [D/C].** Tap court = pointeur **relâché avant 350 ms** (`mediumPress`) **et** déplacé de **≤ 56 dp** (`dragTouchSlop`, distance euclidienne depuis le point d'appui). Au-delà de 56 dp le tap est **annulé** (le geste appartient au défilement, au balayage ou au drag). Le tremblement ≤ 56 dp reste un tap (STAB-01-C1 : le seuil de 18 px rejetait les doigts réels).
  2. **Traité au relâchement**, jamais au pointer-down. Détecteur par `Listener` (pas de `TapGestureRecognizer`) pour résister aux reconstructions des totaux Biens (V3-06-J).
  3. **Contenant (`canContain`) éligible à la création rapide** (Biens, Stock, À acheter : tout nœud sauf racine permanente et « À classer », avec `parentId` non nul) : la bascule expansion/repli est **différée de 350 ms** (`tripleGap`) pour laisser sa chance au triple clic. Un 2ᵉ tap dans la fenêtre **annule** la bascule ; sans 2ᵉ tap elle s'exécute à l'échéance.
  4. **Racine permanente et « À classer »** (non éligibles à la création rapide) : bascule **immédiate**, sans différé.
  5. **Bien simple** (non `canContain`) : **aucun effet propre** ; le tap n'alimente que la séquence TAC-04 et n'ouvre **pas** la sous-ligne (TAC-02).
  6. **Double tap** (2 taps dans la fenêtre, pas de 3ᵉ) : **aucun effet** — bascule annulée, compteur expiré. Compromis assumé (V3-03-A-C2 §15), à reconfirmer en usage.
  7. **Actions [C]** : nœud matériel `canContain` **ou hôte d'actions** (`hasExpandableContent`) : bascule différée de 350 ms via `toggleExpanded` sous `TreeRowYAnchor.runKeeping` ; la révélation des feuilles d'intention est distincte de l'expansion matérielle (ARB-04/ARB-17) ; segment de path : révélation (ARB-16) ; **feuille Action** : aucun effet propre (séquence TAC-04 uniquement).
  8. **Ordonnancement avec les autres états :** un balayage ouvert est **fermé puis le tap est traité** (il n'est pas consommé) ; une sous-ligne ouverte n'est fermée qu'au **premier tap** d'une séquence (la fermer entre les taps 2-3 casserait la reconnaissance — V3-06-H) ; la bascule d'un parent ferme son champ rapide **vide** (ou en renommage) mais **refuse de replier** le parent d'un brouillon de création **non vide** ; les autres fermetures de champ rapide sont celles de TAC-09 ; tap ignoré pendant un déplacement (`moving`/`dragging`).
  9. **Contrôles hors détecteur :** `+`, crayon, colonne rappel, Zone B (TAC-08) et Zone C ont leur propre cible ; un tap dessus n'est pas un tap de ligne.
- **Conditions :** Ligne pressable ; aucun état exclusif bloquant (TAC-09) ; `enabled` (pas d'opération `moving`).
- **Règles et paramètres :** table des paramètres gestuels (`mediumPress` 350 · `longPress` 850 · `tripleGap` 350 · `dragTouchSlop` 56). Pas de réglage utilisateur.
- **États :** repos → appuyé → relâché court → séquence (1/2/3 taps) → bascule différée | bascule immédiate | aucun effet.
- **Exceptions :** held ≥ 350 ms → TAC-02 ; held ≥ 850 ms (espaces drag) → TAC-03 ; déplacement > 56 dp → annulé ; racines : pas de triple clic (donc bascule immédiate).
- **Interactions :** TAC-04 (séquence) ; TAC-09 (exclusions) ; ARB-04 (expansion) ; ARB-12 (ancrage Y) ; ARB-16/17 (Actions) ; TAC-08 (Zone B).
- **Applicabilité espaces :** Biens (**C**) · Stock (**C**) · À acheter (**C**) · Actions (**A** : hôtes d'actions et paths ; feuilles sans effet).
- **Données / persistance :** Session UI uniquement.
- **Critères de conformité observables :**
  - **Complet :** tap court sur un contenant éligible → bascule ≈ 350 ms plus tard, sans sous-ligne ; sur la racine Inventaire → immédiat ; sur un bien simple → rien ; deux taps → rien ; mouvement 40 dp → tap pris, 70 dp → pas de tap.
  - **Partiel :** bascule toujours immédiate (triple clic fragile) ou toujours différée (racine lente).
  - **Incorrect :** tap court qui ouvre la sous-ligne ou arme le drag ; seuil d'annulation ≠ 56 dp (régression STAB-01-C1) ; ancre Y non conservée.
- **Références :** `TreeGesturePolicy` ; `inventory_tree_screen.dart` (`_onRowPress`, `_onShortTap`, `_toggleChildren`) ; `actions_tree_screen.dart` (`_onShortTap`) ; V3-STAB-01-C1 ; V3-03-A-C2.
- **Statut décision :** Retenu — délai de 350 ms sur contenants : acceptabilité **non exprimée** par l'utilisateur (réserve V3-03-A-C2 §16 / OUV-04-bis).
````

### 3.2 TAC-02 — Appui moyen

**Δ :** déclenchement **pendant le maintien** (X1) ; borne [350 ; 850[ ; annulation par déplacement ; effet transitoire avant drag (X2) ; fermetures (scroll, premier tap, espace) ; exclusivité (`infoOpenId`) ; blocage par brouillon ; type d'éléments ; `+`/crayon hors détecteur ; Zone B ; a11y.

````markdown
### TAC-02 — Appui moyen

- **Finalité :** Ouvrir/fermer la sous-ligne d'information (et son crayon) sans naviguer ni modifier.
- **Besoin :** Consulter le secondaire d'un élément sans quitter l'arbre.
- **Justification :** V3-06-D §4 ; V3-STAB-01-C3 ; ARCH-03 §8 ; C7 / ARCH-04-C3 (devancer les bulles d'accessibilité OEM) ; V4-12 (branches Actions).
- **Comportement attendu :**
  1. **Déclenchement [C/D] :** un `Timer(350 ms)` est armé au pointer-down de la ligne ; s'il arrive à échéance alors que le pointeur est toujours actif, non annulé (déplacement ≤ 56 dp) et sans autre déclenchement, la sous-ligne **bascule pendant le maintien** (pas au relâchement). Au relâchement, plus aucune action (le medium est déjà traité). *Historique :* V3-03-A-C2/STAB-01-C3 parlaient d'un déclenchement « au relâchement » ; remplacé en V4 (X1).
  2. **Fenêtre :** maintien dans [350 ms ; 850 ms[ (`isMediumPress`). Un relâchement ≥ 850 ms sans drag est ignoré.
  3. **Portée :** **tous** les types — emplacement, bien-contenant, bien simple, produit Stock, besoin, racine (sous-ligne + crayon, pas de drag), feuille et branche Actions. L'ouverture est **indépendante du contenu** : sous-ligne vide autorisée (34 dp) et crayon toujours monté (V3-STAB-01-C3) ; le contenu par espace est défini en ARB-19.
  4. **Exclusivité :** une seule sous-ligne (`infoOpenId`). L'ouverture ferme le balayage, l'édition de valorisation, l'éditeur de rappel, et un champ rapide **vide** ou en renommage ; elle remet à zéro la séquence de taps. Elle est **refusée** si un brouillon de création **non vide** est présent (le brouillon n'est pas fermé).
  5. **Ancrage :** la ligne tenue ne se déplace pas (`runKeepingRowY` / `TreeRowYAnchor.runKeeping`) ; la hauteur de la sous-ligne s'ajoute sous la ligne.
  6. **Fermetures automatiques (sans bloquer le geste suivant) :** nouveau medium sur la même ligne ; premier tap d'une séquence ailleurs ; ouverture d'une autre sous-ligne, d'une création rapide (`+`/triple), d'un balayage, d'un drag ; défilement utilisateur (`UserScrollNotification` non idle) ; changement d'espace (`clearTransientUi`). Actions de la sous-ligne (crayon, photo, documents) : la sous-ligne reste ouverte pendant l'édition et se ferme au retour (`settleAfterMutation`).
  7. **Espaces avec drag (Biens/Stock/À acheter) — effet transitoire [C] :** si le maintien se prolonge jusqu'à 850 ms, le drag démarre et `onDragStarted` **referme** la sous-ligne ouverte à 350 ms. (V3-03-A-C2 §7 affirmait « sans ouvrir les détails au préalable » : écart documentaire consigné — X2 ; non qualifié sur appareil.) En Actions (pas de drag), la sous-ligne reste ouverte.
  8. **Hors détecteur :** un maintien sur le `+` ne passe pas par le détecteur de ligne : aucune sous-ligne, seulement le libellé statique « Ajouter » (jamais le titre de la ligne — C3 STAB-01). Un maintien sur Zone B (`$`/♥) ouvre l'édition de valorisation (TAC-08), **pas** la sous-ligne.
  9. **Accessibilité :** la ligne exclut les sémantiques enfants (`excludeSemantics`) pour éviter une bulle multiligne OEM ; pas de Tooltip descriptif dans l'arbre.
- **Conditions :** Ligne ; pas de brouillon de création non vide ; pas d'opération `moving`/`dragging` ; détecteur actif (`enabled`).
- **Règles et paramètres :** `mediumPress` 350 ms ; `longPress` 850 ms ; `dragTouchSlop` 56 dp (annulation) ; `TreeRowPressDetector` (Actions) / `_TreeItemState` (Biens/Stock/À acheter) — deux implémentations d'une même règle (dette, X13).
- **États :** info ouverte / fermée ; `infoOpenId` unique.
- **Exceptions :** brouillon de création non vide → refus silencieux ; renommage en cours → n'ouvre pas de sous-ligne sur la ligne en édition (`onMediumHold` nul en renommage Actions).
- **Interactions :** `TreeInteractionCoordinator.toggleInfo` ; ARB-08/ARB-19 (contenu) ; ARB-12 (ancrage) ; TAC-03 (effet transitoire) ; TAC-08 (Zone B) ; TAC-09.
- **Applicabilité espaces :** Biens, Stock, À acheter (**C**) ; Actions (**C**, feuilles et branches).
- **Données / persistance :** Aucune (lecture).
- **Critères de conformité observables :**
  - **Complet :** la sous-ligne apparaît à ≈ 350 ms **avant** le relâchement, sous le doigt, la ligne ne bouge pas ; refermée par re-medium, scroll, premier tap ailleurs ; crayon présent même sans contenu ; aucune infobulle de titre.
  - **Partiel :** ouverture seulement au relâchement ; crayon absent quand le contenu est vide.
  - **Incorrect :** medium qui déclenche drag/balayage ; sous-ligne qui efface un brouillon non vide ; deux sous-lignes ouvertes.
- **Références :** V3-06-D §4-5 ; V3-STAB-01-C3 §2,5 ; ARCH-03 §8 ; ARCH-04-C3 ; V4-12 ; `tree_row_press.dart` ; `inventory_tree_screen.dart` (`_TreeItemState`).
- **Statut décision :** Retenu — effet transitoire X2 **non arbitré**.
````

### 3.3 TAC-03 — Appui long + déplacement

**Δ :** armement du scroll (180 ms), `maxSimultaneousDrags`, retour haptique, feedback vide, source à 35 %, cible `nest` surlignée, règles de drop (28/72 %, pairs/nest, cycles, bien simple sous Inventaire), bandeau « Racine de l'inventaire », auto-scroll 56/28/80 ms, expansion au survol 650 ms, placement (dernier de la fratrie), erreurs, protections, effets sur les autres états, résultat visible sans confirmation.

````markdown
### TAC-03 — Appui long + déplacement

- **Finalité :** Réorganiser la hiérarchie (changer de parent) ou l'ordre des pairs par manipulation directe.
- **Besoin :** Déplacer/réordonner sans mode « organiser » ni menu.
- **Justification :** V3-06-E/F ; V3-03-A-C2 §4,6 ; ARCH-03 §9 ; ARCH-04-C3 (slop isolé, aucun feedback descriptif) ; RET-11 (pas de drag en Actions) ; UX-04 D6/D10.
- **Comportement attendu :**
  1. **Armement.** Pointeur maintenu n'importe où sur la liste : après **180 ms** (`scrollArmDelay`) le défilement est **verrouillé** (`pressArmed`) tant que le doigt reste ; verrou aussi pendant un drag et pendant un balayage de ligne actif. Désarmé au relâchement/annulation.
  2. **Démarrage.** `LongPressDraggable` à **850 ms**, `maxSimultaneousDrags = 1` ; retour haptique au démarrage ; **aucun feedback flottant** (`SizedBox.shrink` — une bulle titrée se lisait comme une info sur appui soutenu, ARCH-04-C3) ; la ligne source reste en place à **35 %** d'opacité ; cible `nest` : fond `mintSoft` + bord de 2 dp.
  3. **Isolation du slop.** Le touchSlop **élevé à 56 dp** n'enveloppe **que** le sous-arbre du draggable ; `TreeSwipeRow` garde le slop plateforme (sinon un balayage lent perd contre le long press — ARCH-04-C3).
  4. **Conditions de démarrage (`canStartDrag`).** Nœud non protégé (ni racine permanente, ni « À classer ») ; pas d'opération `moving` ; **pas de brouillon de création non vide** (`allowDrag` faux → `maxSimultaneousDrags = 0` ; le brouillon n'est jamais effacé par un drag — ARCH-03 §11).
  5. **À l'engagement :** ferme la sous-ligne, le balayage, la valorisation, un champ rapide **vide** ou en renommage ; remet à zéro la séquence de taps.
  6. **Résolution de la cible (`resolveOrganizeDrop`, ratio vertical du pointeur dans la ligne cible) :** cible = source → aucun ; `nest` valide ssi la cible `canContain`, n'est pas la source ni un de ses descendants (anti-cycle), n'est pas déjà son parent, et — en Biens — la source n'est pas un bien simple visant la racine permanente ; `reorder` valide ssi source et cible sont **pairs** (même parent). Pairs **et** `nest` possibles : ratio < 0,28 → **avant** ; > 0,72 → **après** ; au centre → **nest**. Pairs sans `nest` : moitié haute avant, moitié basse après.
  7. **Expansion au survol :** survol continu **650 ms** d'un contenant replié en mode `nest` → expansion automatique ; minuterie réarmée si la cible ou le mode change.
  8. **Auto-scroll :** pointeur à < 56 dp du bord haut/bas de la liste → ±28 dp par tick de 80 ms (`jumpTo`, borné) ; arrêt hors bande / fin de course / fin de drag.
  9. **Bandeau « Racine de l'inventaire » :** visible pendant le drag d'un **emplacement** (`canBeRoot`) ; le déposer dessus appelle `moveNode(id, null)`, résolu par le moteur en **racine permanente de l'espace**.
  10. **Dépôt :** `nest` → `moveNode(source, cible)` (ajoutée en **dernier** rang de la fratrie) ; `before/after` → `placeSiblingBefore/After` ; dépôt sur son propre parent en `nest` = **aucun effet** ; dépôt hors cible = annulation. Verrou `_moving` pendant l'écriture. **Aucune confirmation** : le résultat visible suffit (V3-06-F). Erreurs : cycle, destination invalide, nœud indisponible, échec de réordonnancement → message dédié.
  11. **Fin :** minuteries d'expansion, d'armement et d'auto-scroll annulées ; indicateurs d'insertion en **overlay** (aucune hauteur de layout : pas de saut de liste).
- **Conditions :** Biens, Stock, À acheter ; nœud non protégé ; `enabled`.
- **Règles et paramètres :** `longPress` 850 ms ; `scrollArmDelay` 180 ms ; `dragTouchSlop` 56 dp ; `expandHoverDelay` 650 ms ; `autoScrollEdge` 56 / `autoScrollStep` 28 / tick 80 ms ; zones 0,28 / 0,72 (table des paramètres gestuels). Pas de mode « Organiser » dédié (retiré V2/UX-CORR-02-R2).
- **États :** armé → en drag → survol (`none` | `before` | `after` | `nest` | racine) → déposé / annulé.
- **Exceptions :** racines permanentes et « À classer » : ni source, ni balayage ; **Actions = N** (aucun `pressArmed`, aucun draggable) ; brouillon non vide : drag bloqué ; bien contenant : peut être source et cible.
- **Interactions :** `TreeInteractionCoordinator.canStartDrag/onDragStarted/onDragEnded` ; `InventoryTreeController.resolveOrganizeDrop/canAcceptDrop/canAcceptReorder` ; Engine (`moveNode`, `placeSiblingBefore/After`) ; TAC-02 (effet transitoire X2) ; TAC-09 ; ARB-12/13.
- **Applicabilité espaces :** Biens, Stock, À acheter (**C**) ; Actions (**N**).
- **Données / persistance :** Déplacement/ordre (`nodes.parent_id`, `sibling_order`).
- **Critères de conformité observables :**
  - **Complet :** hold 850 ms + glissement déplace ; zones avant/après/dans conformes ; liste qui défile aux bords ; contenant replié s'ouvre après ≈ 650 ms de survol ; un balayage horizontal lent n'initie pas de drag ; un brouillon non vide n'est jamais perdu.
  - **Partiel :** drag sans auto-scroll ; expansion au survol absente.
  - **Incorrect :** drag armé en Actions ; slop 56 appliqué au balayage ; bulle descriptive pendant le drag ; cycle accepté par l'UI.
- **Références :** `TreeGesturePolicy` ; `inventory_tree_screen.dart` (`_onDragUpdate`, `_setHoverTarget`, `_applyOrganizeDrop`, `_RootDropTarget`) ; `inventory_tree_controller.dart` ; V3-ARCH-03 §9, §11 ; V3-ARCH-04-C3.
- **Statut décision :** Retenu.
````

### 3.4 TAC-04 — Triple clic

**Δ :** séquence formalisée (3 taps, intervalles ≤ 350 ms, durée < 350 ms, mouvement ≤ 56 dp) ; réinitialisations ; éligibilité exacte (`_quickEligible`) ; frère du **même type** ; placement ; valeurs initiales ; brouillon ; Actions (feuille → sœur ; autre nœud → reset) ; ligne native/icône dynamique ; cycle unique ; X10/X11.

````markdown
### TAC-04 — Triple clic

- **Finalité :** Création rapide d'un élément **frère** (ou d'une action sœur) en saisissant seulement le nom.
- **Besoin :** Inventorier sans interrompre un rangement physique ; enrichir plus tard (Principes UX §1, §2 bis).
- **Justification :** V3-F01 ; V3-03-A-C1/C2 ; V3-06-D §1-2 ; V3-06-H ; V3-05-A-C2 (extension à Stock/À acheter) ; ACT-02/06 (Actions) ; UX §2 bis (mécanique commune, contenu spécialisé).
- **Comportement attendu :**
  1. **Séquence.** Trois taps **courts** (chacun < 350 ms de maintien, déplacement ≤ 56 dp) sur la **même ligne**, chaque intervalle entre deux relâchements ≤ `tripleGap` (350 ms). La séquence est **réinitialisée** par : autre ligne, appui moyen, drag, balayage, ouverture/fermeture d'un champ rapide, changement d'espace, expiration (> 350 ms).
  2. **Différé d'expansion.** Sur un contenant, l'expansion du 1ᵉʳ tap est différée de 350 ms (TAC-01) : un triple clic n'entraîne aucun repli/réouverture visible. Deux taps seuls = aucun effet.
  3. **Éligibilité (`_quickEligible`) [C] :** nœud non protégé (ni racine permanente, ni « À classer »), avec parent ; en Biens, un **bien simple dont le parent est la racine permanente** n'est pas éligible (pas de bien simple sous Inventaire — BIE-08). Racine Inventaire : **aucune** création rapide ; le `+` reste inchangé.
  4. **Effet (Biens/Stock/À acheter) :** crée un **frère du même type enregistré** (emplacement → emplacement ; bien simple → bien simple ; bien-contenant → bien-contenant ; produit Stock → produit ; besoin → besoin), placé **immédiatement après** l'ancre (`afterAnchor`, `placeSiblingAfter`) ; si l'ancre est ouverte, le champ apparaît **après sa sous-arborescence visible**, jamais au bas de la branche du parent. Rien n'est copié de l'ancre (ni enfants, ni valorisation, ni photo, ni `icon_key`).
  5. **Valeurs initiales (défauts moteur du type) :** quantité 1 (hors Stock, où le niveau initial est celui du moteur), objectif Aucun, valorisation 0 $ (Biens, via la roulette financière du champ) ; `awaitingSheetConsultation = true` (indicateur DON-06, matrice des poseurs). Création rapide et création complète produisent la **même entité** (aucune marque persistante « rapide »).
  6. **Actions :** 3 taps sur une **feuille Action** → action **sœur** pour le même bien (`target`) ; 3ᵉ tap sur un nœud matériel (emplacement/bien) → **reset sans création** ; pas de roulette de biens (RET-04). Détail de la création : TAC-11.
  7. **Champ natif :** ligne identique aux frères (gouttière, coude, icône à la position standard, titre 15/w600/couleur de rôle, croix de fin en Zone C) ; **icône dynamique** : résolue sur le texte saisi pendant la frappe (ICO-01) ; roulette financière **Biens, bien simple/contenant seulement**, hauteur fixe 34 dp, sans cadre.
  8. **Cycle unique (TAC-10) :** validation → **un** élément → champ et clavier fermés ; ancre Y conservée ; aucune boucle de saisie successive (V3-06-D §2 remplace V3-03-A-C2 §8).
  9. **Protections :** un brouillon non vide n'est fermé ni par un appui moyen, ni par une autre création, ni par le repli de son parent, ni par un balayage, ni par un drag (TAC-09) ; une nouvelle création est refusée tant qu'un brouillon est présent.
- **Conditions :** Éligibilité (3) ; pas d'opération `moving`/`dragging` ; pas de brouillon non vide ailleurs.
- **Règles et paramètres :** `tripleGap` 350 ms ; `mediumPress` 350 ms ; `dragTouchSlop` 56 dp ; longueur de nom ≤ 80 ; pose de l'indicateur DON-06 selon la matrice des poseurs.
- **États :** compteur 0→1→2→3 ; quick create ouvert / en enregistrement.
- **Exceptions :** racine permanente, « À classer » ; bien simple sous la racine (Biens) ; 3ᵉ tap emplacement Actions (reset) ; destination d'un **bien-contenant** : frère du même type (arbitrée V3-06-D) ; **réserve ouverte** : acceptabilité du différé de 350 ms.
- **Interactions :** TAC-01 ; TAC-10 ; TAC-11 ; TAC-09 ; DON-06 ; BIE-04/BIE-08 ; ICO-01 ; LIN-02 (unicité à la validation).
- **Applicabilité espaces :** Biens, Stock, À acheter (**A**) ; Actions (**S**, sœur).
- **Données / persistance :** Création via Engine (`createNodeAt` + `placeSiblingAfter`).
- **Critères de conformité observables :**
  - **Complet :** trois taps rapides ouvrent un champ nommé juste après la ligne ; un nom valide crée un frère du même type et ferme champ et clavier ; deux taps ne font rien ; racine : rien ; Actions : sœur sur feuille, reset sur emplacement.
  - **Partiel :** création correcte mais champ placé en fin de branche ; icône non dynamique.
  - **Incorrect :** création d'un **enfant** ; copie de données de l'ancre ; roulette de biens sur un emplacement Actions ; effacement d'un brouillon non vide ; boucle de créations.
- **Références :** V3-F01/F02 ; V3-06-D §1-2 ; V3-06-H, H-C1, H-C2 ; V3-05-A-C2 §6 ; ACT-06 ; `inventory_tree_screen.dart` (`_onShortTap`, `_onTripleTap`, `_openQuickAdd`, `_submitQuickAdd`, `_QuickAddRow`) ; `actions_tree_screen.dart`.
- **Statut décision :** Retenu — Stock/À acheter inclus (V3-F01 initial dépassé, X10).
````

### 3.5 TAC-05 — Balayage LTR

**Δ :** détection (GestureDetector, slop plateforme) ; présentation (overlay, ligne immobile) ; engagement (50 %) ; matrice par espace/type chiffrée ; aucune exécution par le geste ; fermetures ; verrouillage du scroll et du balayage d'espace ; Actions (3 slots fixes, feuilles seulement) ; divergence `reminderEligible`.

````markdown
### TAC-05 — Balayage LTR

- **Finalité :** Révéler les commandes de ligne : renommer, retirer, supprimer et, en Actions, activer le rappel.
- **Besoin :** Actions contextuelles courantes sans ouvrir la fiche.
- **Justification :** V3-03-B ; V3-06-I §5 ; V4-15-C2 (retrait/suppression centralisés au balayage) ; ARCH-03 §9 ; V4-05-C6/C7 (pas de rappel nœud ; activation 7 j en Actions).
- **Comportement attendu :**
  1. **Détection :** glissement horizontal vers la droite sur la ligne (`GestureDetector.onHorizontalDrag*`, slop plateforme — **pas** 56 dp). Offset = somme des déplacements `dx`, borné à `[0 ; extent]`.
  2. **Présentation :** panneau en **overlay** à gauche, fond `chipFill`, icônes seules de 20 dp dans des slots de **44 dp** (libellé en `Semantics`, aucun Tooltip) ; **la ligne ne se translate pas** (icône, titre, indentation, rails immobiles) ; largeur visible = offset borné ; `HitTestBehavior.translucent`.
  3. **Engagement :** au relâchement, offset ≥ **50 %** de l'extent (`count × 44`) → ouvert plein ; sinon fermé. **Le balayage seul n'exécute rien** : une action n'agit qu'au **tap** sur son slot ; Retirer et Supprimer ouvrent ensuite leurs dialogues/confirmations existants.
  4. **Contenu et ordre (LTR) :** **Renommer**, [**Retirer** — Biens item/contenant], **Supprimer**, [**Rappel** — réservé ; `reminderEligible(node)` = faux pour tout nœud, donc jamais présent sur un nœud matériel].
  5. **Matrice (`leadingSwipeCount`) [T] :** Biens emplacement non protégé **2** ; Biens bien simple/bien-contenant **3** ; Stock emplacement/produit **2** ; À acheter emplacement/besoin **2** ; racines permanentes et « À classer » **0** (pas de balayage).
  6. **Actions [C] :** **feuilles** seulement, **3 slots fixes** : Renommer · Supprimer · **Activer le rappel** (crée un rappel de **7 jours** actif ; sans effet si déjà actif, sans panneau ni dialogue) ; **branches et paths : pas de balayage**.
  7. **Renommer :** remplace la ligne par le champ rapide prérempli du **nom brut** (jamais le nom affiché) → `renameNode` (même id, parent, ordre, descendants, valorisation, médias, `icon_key` intacts) ; racine : fiche seulement.
  8. **Une seule ligne ouverte :** un nouveau balayage ferme le précédent. **Fermetures :** tap sur la ligne (fermer puis traiter le tap), défilement utilisateur, début d'un autre geste, ouverture d'une sous-ligne/création/valorisation, changement d'espace.
  9. **Verrous :** défilement vertical gelé pendant un balayage actif ; `pointerOnSwipeable` posé **de façon synchrone** au pointer-down pour que le balayage d'espace ne gagne pas le même trait ; balayage d'espace bloqué tant qu'un panneau est ouvert (`blocksSpaceSwipe`).
  10. **Avec un champ rapide :** un brouillon de création **non vide** est conservé ; un champ vide ou un renommage est fermé au début du balayage. Pas de balayage pendant un drag ou une opération `moving`.
- **Conditions :** `swipeEnabled` (nœud non protégé) ; ligne `enabled` ; Actions : feuille.
- **Règles et paramètres :** `swipeActionSlot` 44 dp ; seuil 50 % ; extent = `n × 44` (table des paramètres gestuels).
- **États :** fermé → en cours (`rowSwipeActive`) → ouvert (`swipeNodeId`, offset = extent) → fermé.
- **Exceptions :** ids protégés → 0 slot ; branches Actions ; Actions : le slot Rappel reste affiché même si le rappel est déjà actif (sans effet).
- **Interactions :** TAC-09 ; TAC-13 (présentation commune, proposé) ; TAC-14 (retrait/suppression) ; RAP-06 ; Engine (`renameNode`, retrait, `deleteNodePermanently`) ; ARB-13.
- **Applicabilité espaces :** Biens, Stock, À acheter (**A**) ; Actions (**S**, feuilles).
- **Données / persistance :** Mutations à l'exécution du slot choisi, jamais au geste.
- **Critères de conformité observables :**
  - **Complet :** compte de slots conforme à la matrice ; panneau qui recouvre sans déplacer la ligne ; seuil 50 % ; aucune mutation au geste ; activation 7 j sur feuille Actions ; refus sur racine.
  - **Partiel :** panneau correct mais ligne qui glisse ; fermeture manquante au scroll.
  - **Incorrect :** cran rappel sur un nœud matériel ; balayage sur branche Actions ; exécution au relâchement ; deux panneaux ouverts.
- **Références :** `tree_gesture_policy.dart` ; `tree_swipe_row.dart` ; V3-06-I §5-6 ; V4-15-C2 ; V4-05-C6/C7 ; `test/app/tree/*`.
- **Statut décision :** Retenu.
````

### 3.6 TAC-06 — Balayage RTL

**Δ :** libellés/ordre exacts ; slot « Aucun » retiré (repris de la version courante) ; objectif actif signalé (`selected`) ; **aucune bascule vers Aucun au swipe** (tap sur l'objectif déjà actif = no-op métier) ; comptes [T] ; Stock/emplacements 0 ; Acheter/Abandonner détails ; confirmations.

````markdown
### TAC-06 — Balayage RTL

- **Finalité :** Poser un objectif (Biens) ou traiter un besoin (À acheter) depuis la ligne.
- **Besoin :** Intentions et besoins gérés sans ouvrir la fiche.
- **Justification :** V3-03-B ; V3-06-I §5 ; V4-ACT-02/06 (Créer une action remplace Aucun) ; contrats §3.3-3.4 ; V4-13 (objectifs ↔ actions in-place).
- **Comportement attendu :**
  1. **Détection / présentation / engagement :** identiques à TAC-05, vers la **gauche** ; panneau à droite ; offset borné à `[-extent ; 0]` ; seuil 50 % ; le geste n'exécute rien.
  2. **Biens, bien simple ou bien-contenant :** **4 slots, dans cet ordre** : **Vendre · Donner · Réparer · Créer une action**. Le slot de l'objectif **courant** est signalé (`selected`). **Aucun n'existe plus au balayage** : retirer un objectif se fait **sur la fiche Bien** uniquement ; toucher l'objectif déjà actif ne le bascule pas vers Aucun. « Créer une action » ouvre la fiche Action avec le bien **préassocié** et **ne modifie pas l'objectif** (REL-01).
  3. **Effets des objectifs :** `updateItemObjective` (champs conservés) ; l'objectif crée/actualise/retire l'action `objective_*` correspondante selon V4-13 (BIE-03/REL-02) ; objectif ≠ retrait ≠ suppression.
  4. **À acheter, besoin :** **2 slots** : **Acheter** (ouvre le parcours d'acquisition, ACH-03) · **Abandonner** (confirmation, retire le besoin, ACH-04) ; libellés **toujours distincts** de Supprimer (LTR).
  5. **Stock, emplacements (tous espaces), racines, « À classer » :** **0 slot** — pas de RTL (`trailingSwipeCount = 0`).
  6. **Actions :** aucun balayage RTL (le balayage LTR des feuilles est TAC-05).
- **Conditions :** `swipeEnabled` ; type concerné (item/contenant Biens ; besoin À acheter).
- **Règles et paramètres :** `trailingSwipeCount` = 4 (Biens item/contenant) · 2 (besoin) · 0 sinon [T] ; extent = `n × 44`.
- **États :** fermé / ouvert ; slot « objectif courant » mis en évidence.
- **Exceptions :** Stock = LTR seul ; emplacements sans RTL ; l'ancien slot Aucun n'est plus proposé (RET).
- **Interactions :** BIE-03 ; REL-01/REL-02 ; ACH-03/04 ; TAC-05/09 ; ACT-03.
- **Applicabilité espaces :** Biens (**S**) ; À acheter (**S**) ; Stock (**N**) ; Actions (**N**).
- **Données / persistance :** Engine (objectif, actions, achat/abandon).
- **Critères de conformité observables :**
  - **Complet :** 4 slots Biens dans l'ordre ci-dessus ; 2 slots besoin ; 0 ailleurs ; « Créer une action » sans effet sur l'objectif ; objectif courant visible.
  - **Partiel :** compte correct mais ordre ou mise en évidence manquants.
  - **Incorrect :** slot Aucun au balayage ; « Créer une action » qui change l'objectif ; Acheter exécuté sans écran d'acquisition ; RTL sur Stock.
- **Références :** `trailingSwipeCount` ; `inventory_tree_screen.dart` (`_TreeItem` swipe) ; V4-ACT-02 §3.3 ; V4-ACT-06 §3 ; V4-13 ; contrats §3.3.
- **Statut décision :** Retenu.
````

### 3.7 TAC-09 — Session d'interaction

**Δ :** matrice de transitions (ARCH-03 §8) ; dimensions d'état et coexistences ; `clearTransientUi` déclencheurs ; blocages ; fermeture au scroll ; balayage d'espace ; priorité drag/balayage ; **divergence Actions** (X3) ; réserve OUV-05 maintenue (déjà dans la version courante).

````markdown
### TAC-09 — Session d'interaction

- **Finalité :** Garantir qu'un seul mode transitoire domine et que chaque geste ait des entrées/sorties prévisibles.
- **Besoin :** Éviter les conflits entre gestes qui partagent des états et des contraintes de layout (UX §4).
- **Justification :** V3-ARCH-03 §7-11 ; V3-STAB-01 §4 ; V3-06-G §1 ; ARCH-04-C3.
- **Comportement attendu :**
  1. **Un coordinateur, une session immuable.** `TreeInteractionCoordinator` (`ChangeNotifier`, **aucune règle Engine**) possède `TreeInteractionSession`. Le même sous-système sert les quatre espaces ; l'écran garde les contrôleurs Flutter (texte, focus, scroll).
  2. **Dimensions et coexistence :** sous-ligne (exclusive, 1 id) · balayage · création/renommage rapide · valorisation inline · éditeur de rappel (exclusif avec info/swipe/valuation, V4-05-C1) · déplacement · séquence de taps · expansion (persistante, hors coordinateur) · clavier/viewport. Peuvent coexister : expansion, défilement, arbre au repos, info d'un autre état persistant.
  3. **Matrice des transitions [D/C]** (ARCH-03 §8) :

     | Interaction | Entrée | Ferme / bloque | Sortie |
     |---|---|---|---|
     | Info (medium) | held ≥ 350 ms ; pas de brouillon non vide | ferme swipe, valuation, éditeur rappel, quick vide ; **bloquée** par brouillon non vide | toggle id |
     | Triple clic / `+` | 3 taps ≤ 350 ms / bouton | ferme info, swipe, valuation | valider / croix / vide |
     | Renommage | slot LTR | ferme info, swipe, valuation | valider / croix |
     | Balayage | drag horizontal, nœud éligible | ferme info/valuation ; **conserve** un brouillon non vide ; ferme quick vide ou renommage | snap / fermeture |
     | Drag | hold ≥ 850 ms ; `canStartDrag` | **bloqué** par brouillon non vide ; sinon ferme quick vide/info/swipe | drop / annulation |
     | Valorisation | tap/medium Zone B | ferme info, swipe, quick | ✓ / × |
     | `clearTransientUi` | tap dans le vide ; changement d'espace | ferme info, swipe, éditeur rappel ; quick **seulement si vide ou renommage** | — |
     | Défilement utilisateur | `UserScrollNotification` non idle | ferme info + swipe | — |

  4. **Protection des brouillons.** Un champ de **création non vide** n'est jamais fermé implicitement (medium, autre création, repli du parent, balayage, `clearTransientUi`, drag) ; seule la **croix** (perte volontaire) ou la validation le ferme. Un champ vide est jetable. Le **renommage modifié** n'est pas protégé (réserve **OUV-05**). Aucun dialogue de confirmation n'est ajouté.
  5. **Fermer puis agir :** un balayage ouvert ne consomme pas le geste suivant (il se ferme et le geste s'exécute).
  6. **Balayage d'espace :** `blocksSpaceSwipe` = drag/armement, balayage de ligne actif, panneau ouvert ou pointeur sur ligne balayable (`pointerOnSwipeable`) ; le geste de changement d'espace est porté par la **barre de navigation** (TAC-15, proposé), donc les gestes horizontaux de ligne restent libres.
  7. **Géométrie :** `TreeGeometryPolicy.holdTreeAnchor` est vrai si création/renommage ouvert, info, valorisation, éditeur de rappel, drag ou viewport réduit par le clavier → pas de recentrage pendant l'interaction (ARB-11).
  8. **Aucun Tooltip descriptif** dans l'arbre ; `Semantics` seulement.
- **Conditions :** Arbre (quatre espaces).
- **Règles et paramètres :** `clearTransientUi` ; `blocksSpaceSwipe` ; `quickDraftBlocks` ; `canStartDrag` ; `holdTreeAnchor` ; `infoOpenId` unique.
- **États :** instantané de session immuable (`infoOpenId`, `swipeNodeId/offset`, `quick*`, `valuation*`, `reminderTarget*`, `draggingId/pressArmed`, `tap*`, `pendingNav*`, `draftNonEmpty`).
- **Exceptions :** renommage toujours fermable ; création vide fermable ; ouverture d'une sous-ligne par recherche/cloche (`openDetailInfo`) ferme swipe/valuation/éditeur mais n'est pas une configuration.
- **Interactions :** TAC-01…06, 08, 10, 11 ; ARB-08/11/12/13 ; NAV-01/02.
- **Applicabilité espaces :** Commun (**C**).
- **Données / persistance :** UI uniquement.
- **Critères de conformité observables :**
  - **Complet :** un seul mode dominant ; brouillon non vide intact après chaque geste listé ; balayage ouvert fermé sans perdre le geste suivant ; changement d'espace ne laisse aucun état fantôme.
  - **Partiel :** protection correcte dans certains espaces seulement (voir divergence).
  - **Incorrect :** deux sous-lignes ; drag qui efface un brouillon ; balayage d'espace gagnant un balayage de ligne.
- **Références :** `tree_interaction_coordinator.dart` ; `tree_interaction_session.dart` ; `tree_geometry_policy.dart` ; V3-ARCH-03 §7-11 ; V3-STAB-01 ; `test/app/tree/tree_interaction_coordinator_test.dart`.
- **Statut décision :** Retenu — **divergence code ↔ norme en Actions** (X3 / Annexe A) : `ActionsTreeScreen` ne synchronise pas `draftNonEmpty` ; la protection du brouillon de création sœur n'y est pas effective. **Non arbitré.**
````

### 3.8 TAC-10 — Validation / annulation inline

**Δ :** commit par action « Terminé » du clavier (pas de ✓ en quick-add) ; verrou synchrone ; `onEditingComplete` neutralisé ; échecs ; règles de renommage (inchangé, vide) ; ✓/× de valorisation/rappel (géométrie + hit-test, V4-16) ; messages ; cycle unique.

````markdown
### TAC-10 — Validation / annulation inline

- **Finalité :** Valider ou abandonner une saisie dans la ligne (création/renommage rapide, valorisation, intervalle de rappel).
- **Besoin :** Commit explicite, annulation sans perte involontaire, aucun double envoi.
- **Justification :** V3-03-A-C2 §2-3 ; V3-06-D §2 ; V3-06-I §6-7 ; V3-STAB-01-C2 §8 ; V4-16 (zone tactile du ✓) ; ARCH-03 §11.
- **Comportement attendu :**
  1. **Création/renommage rapide (champ natif) :** validation par l'**action « Terminé »** du clavier (`TextInputAction.done`, `onSubmitted`) ; **pas de ✓** dans cette ligne ; annulation/fin par la **croix** en Zone C (libellé `finishEntry`). Longueur ≤ 80.
  2. **Anti-doublon :** verrou **synchrone** `quickSaving` posé **avant** toute opération asynchrone ; `onEditingComplete` neutralisé (`() {}`) pour empêcher le `nextFocus` implicite qui rejouait la validation ; contrôles désactivés pendant l'enregistrement.
  3. **Nom vide :** aucune écriture ; le champ reste ouvert (Biens/Stock/À acheter : silencieux ; Actions : message « nom requis » — écart consigné, X12).
  4. **Succès :** un seul élément créé ; champ et clavier **fermés** ; ancre Y conservée ; pas de snackbar de succès (le résultat visible suffit). **Cycle unique** (V3-06-D §2) : aucune boucle de saisie.
  5. **Échec :** le texte saisi est **restauré**, le champ reste ouvert, message explicite (nom requis / trop long / doublon de nom de bien avec emplacement en conflit / racine refusant un bien simple / emplacement système protégé / indisponible / erreur générique).
  6. **Renommage :** nom **inchangé** → fermeture sans écriture ; sinon `renameNode` ; mêmes messages d'erreur ; un renommage modifié n'est pas protégé comme un brouillon (OUV-05).
  7. **Valorisation inline et intervalle de rappel (Actions) :** contrôles **✓ / ×** : valeur **fixe en Zone B**, ✓ en **overlay à gauche** de Zone B, × **remplaçant le `+`** en Zone C (aucun saut de taille ou de position). **Règle de géométrie :** tout contrôle en overlay doit rester **dans** le hit-test de son hôte (V4-16 : un ✓ hors des bornes envoyait le tap au corps de ligne et annulait la saisie sans `setReminderInterval`).
  8. **Croix = perte volontaire** d'un brouillon ; Échap/retour système suivent les règles de fermeture de TAC-09.
- **Conditions :** Champ rapide / édition de valorisation / éditeur d'intervalle ouvert.
- **Règles et paramètres :** `quickSaving` ; `maxLength` 80 ; géométrie ✓ hors Zone B (overlay gauche) ; ×/`+` partagent Zone C (40 dp).
- **États :** idle → saisie → saving → fermé | saisie restaurée (échec).
- **Exceptions :** `InventoryException` → message dédié ; nom inchangé en renommage ; roulette financière désactivée pendant l'enregistrement.
- **Interactions :** TAC-04 ; TAC-08 ; TAC-11 ; TAC-09 ; LIN-02 ; Engine (`createNodeAt`, `renameNode`, `updateItemValuation`, `setReminderInterval`).
- **Applicabilité espaces :** Commun (**C**) ; sœur Actions (**S**).
- **Données / persistance :** DB (via Engine).
- **Critères de conformité observables :**
  - **Complet :** une validation = un seul enregistrement, même sur double soumission IME ; échec → saisie intacte ; croix → fermeture ; ✓ tappable sur toute sa surface ; aucun saut de valeur à l'ouverture.
  - **Partiel :** champ fermé après échec ; ✓ en partie hors hit-test.
  - **Incorrect :** deux éléments créés par une soumission ; saisie perdue après échec ; focus qui saute au champ suivant.
- **Références :** `inventory_tree_screen.dart` (`_submitQuickAdd`, `_submitQuickRename`, `_QuickAddRow`) ; `actions_tree_screen.dart` (`_confirmSisterCreate`) ; V3-03-A-C2 §3 ; V3-06-D §2 ; V4-16-ajustements §2.
- **Statut décision :** Retenu.
````

---

## 4. Entrées nouvelles proposées (TAC)

> IDs : `TAC-12…15` sont les **premiers numéros libres** au moment de la lecture (index §Annexe B : `TAC-01…11`). Les extraits parents proposent `TAC-12` à deux endroits (touchSlop dans `extract-v3`, centralisation du retrait dans `extract-v4-details`) : **collision à trancher** ; la numérotation ci-dessous les départage (12 = seuils, 13 = panneau, 14 = retrait/suppression, 15 = balayage d'espace). Mettre à jour l'index Annexe B et la matrice en conséquence.

### 4.1 TAC-12 — Seuils de reconnaissance et isolation du touchSlop

````markdown
### TAC-12 — Seuils de reconnaissance et isolation du touchSlop

- **Finalité :** Fixer en un endroit les seuils qui départagent tap, appui moyen, appui long, défilement et balayage, et interdire leur contradiction.
- **Besoin :** Éviter les gestes « morts » (zone entre deux seuils où aucun geste ne gagne) et les régressions par déplacement d'un paramètre.
- **Justification :** V3-STAB-01-C1 §3-5 (18 px vs 56 px) ; ARCH-04-C3 (slop sur le balayage) ; ARCH-03 §9 (`TreeGesturePolicy`).
- **Comportement attendu :**
  1. **Un seul seuil d'annulation du tap :** `dragTouchSlop` = 56 dp, le même que celui qui autorise défilement et appui long. Aucun seuil intermédiaire (le 18 px de V3-06-J est abandonné).
  2. **Isolation :** le touchSlop **élevé** n'enveloppe que le `LongPressDraggable` ; il n'enveloppe jamais `TreeSwipeRow` (le balayage garde le slop plateforme, plus bas), ni la roulette du champ rapide (slop plateforme local, hit-test plein de la cellule).
  3. **Durées :** 350 / 850 / 350 ms, regroupées dans `TreeGesturePolicy`, sans réglage utilisateur.
  4. **Politique, pas pixels figés :** les valeurs sont des paramètres de politique ; toute modification doit être qualifiée sur les gestes combinés (tap, triple, medium, long, balayage, scroll).
- **Conditions :** Toute ligne d'arbre et toute zone de ligne.
- **Règles et paramètres :** voir la table des paramètres gestuels.
- **États :** —
- **Exceptions :** roulettes (slop plateforme local) ; Zone B (détecteur isolé, TAC-08).
- **Interactions :** TAC-01…06 ; TAC-08 ; TAC-09.
- **Applicabilité espaces :** Commun (**C**).
- **Données / persistance :** N/A.
- **Critères de conformité observables :**
  - **Complet :** un trait de 40 dp sur une ligne produit un tap ; un trait > 56 dp défile ou balaye ; un balayage lent n'est pas capté par le drag.
  - **Incorrect :** un seuil d'annulation différent de 56 dp ; slop 56 appliqué au balayage ou à la roulette rapide.
- **Références :** `tree_gesture_policy.dart` ; V3-STAB-01-C1 ; ARCH-04-C3 ; `test/app/tree/tree_gesture_and_geometry_test.dart`.
- **Statut décision :** Retenu (subdivise TAC-01/03/05).
````

### 4.2 TAC-13 — Panneau de balayage : présentation et engagement

````markdown
### TAC-13 — Panneau de balayage : présentation et engagement

- **Finalité :** Définir le composant unique de balayage de ligne, commun aux quatre espaces.
- **Besoin :** Une présentation stable (la ligne ne bouge pas) et un engagement explicite (aucune exécution accidentelle).
- **Justification :** V3-06-H §1 ; V3-06-I §1,5 ; V4-UX-01-C1 §2 (fond de ligne transparent) ; ARCH-03 §13 (un seul moteur gestuel).
- **Comportement attendu :** `TreeSwipeRow` unique (pas de `Dismissible`/`Slidable`) ; panneau en overlay (`ClipRect` + `OverflowBox`), `chipFill`, slots de 44 dp à icône seule de 20 dp ; extent = `n × 44` ; la ligne est transparente (les surfaces hiérarchiques CHR-02 restent visibles) ; **clic explicite obligatoire** sur un slot ; seuil d'ouverture 50 % ; `Semantics` par slot (étiquette, rôle bouton, activé) ; l'icône d'un slot « objectif courant » est signalée (couleur d'accent de chrome).
- **Conditions :** Ligne balayable (TAC-05/06).
- **Règles et paramètres :** `swipeActionSlot` 44 dp ; `chipFill` d'harmonie ; coins d'ink 8.
- **États :** fermé / en cours / ouvert.
- **Exceptions :** Actions : 3 slots LTR seulement (feuilles).
- **Interactions :** TAC-05/06/09 ; CHR-02 (transparence) ; CHR-03 (`chipFill`).
- **Applicabilité espaces :** Commun (**C**), contenu spécialisé.
- **Données / persistance :** N/A.
- **Critères de conformité observables :** **Complet :** surfaces de zone visibles à travers les lignes balayables ; ligne immobile ; slot actif lisible. **Incorrect :** fond de ligne opaque masquant les territoires (régression V4-UX-01-C1) ; seconde implémentation de panneau.
- **Références :** `tree_swipe_row.dart` ; V3-06-I ; V4-UX-01-C1.
- **Statut décision :** Retenu (subdivise TAC-05/06).
````

### 4.3 TAC-14 — Retrait et suppression exclusivement au balayage

````markdown
### TAC-14 — Retrait et suppression exclusivement au balayage

- **Finalité :** Un seul point d'entrée pour retirer de l'inventaire ou supprimer.
- **Besoin :** Éviter les parcours dupliqués (fiche + balayage).
- **Justification :** V4-15-C2 §1-2 ; V4-16-ajustements §3 ; V3-06-I §5.
- **Comportement attendu :** **Retirer de l'inventaire** (motif + confirmation + historique) et **Supprimer** (`deleteNodePermanently`, refus de la racine et d'un nœud non vide) n'existent **plus sur les fiches** ; ils sont au **balayage LTR** (TAC-05). Restent sur la fiche : Biens emplacement → *Transformer en contenant* ; Stock produit → *Mouvements de stock* ; À acheter besoin → *Acheter*, *Abandonner*. Actions : retrait via le balayage dédié des feuilles. Protections métier, motifs, historique inchangés ; **Retirer ≠ Abandonner ≠ Supprimer** (libellés toujours distincts).
- **Conditions :** Nœud non protégé.
- **Règles et paramètres :** matrice LTR de TAC-05.
- **États :** —
- **Exceptions :** racines permanentes (aucun balayage).
- **Interactions :** TAC-05 ; RET-05 ; FIC-01 ; BIE-01 ; ACH-04.
- **Applicabilité espaces :** Biens, Stock, À acheter (**A**) ; Actions (**S**).
- **Données / persistance :** Engine.
- **Critères de conformité observables :** **Complet :** aucun bouton Retirer/Supprimer sur les fiches Biens/Stock/À acheter ; balayage conforme. **Incorrect :** double accès ; Supprimer sans protection.
- **Références :** V4-15-C2 ; V4-16-ajustements.
- **Statut décision :** Retenu (décision de centralisation).
````

### 4.4 TAC-15 — Balayage d'espace

````markdown
### TAC-15 — Balayage d'espace (barre de navigation)

- **Finalité :** Passer d'un espace à l'autre d'un geste.
- **Besoin :** Navigation rapide sans conflit avec les balayages de ligne.
- **Justification :** V3-03-B §10 ; ARCH-01 §5 ; V3 §8 (« balayage horizontal déjà utilisé pour changer d'espace »).
- **Comportement attendu :** le geste est capté **sur la barre de navigation inférieure uniquement** (`GestureDetector` translucide autour de `NavigationBar`) ; fin de geste à vitesse ≥ **280 px/s** : gauche → espace suivant, droite → précédent, **rotation cyclique** des quatre espaces ; ignoré si le geste commence à ≤ **28 dp** d'un bord (retour système prédictif) ; ignoré si un arbre ou l'écran Actions `blocksSpaceSwipe` ; au changement, `clearTransientUi` de l'espace quitté ; entrée dans Actions : `reloadActionsOnly`. Le corps de l'arbre garde les gestes horizontaux de ligne.
- **Conditions :** Shell ; aucun balayage/drag/panneau actif.
- **Règles et paramètres :** 280 px/s ; garde 28 dp.
- **États :** index d'espace.
- **Exceptions :** geste débuté sur un bord.
- **Interactions :** NAV-01/02 ; TAC-09 ; TAC-05.
- **Applicabilité espaces :** Les quatre (**C**).
- **Données / persistance :** UI.
- **Critères de conformité observables :** **Complet :** balayage sur la barre change d'espace en boucle ; balayage de ligne jamais capté comme changement d'espace. **Incorrect :** changement d'espace par balayage dans le corps de l'arbre.
- **Références :** `main_navigation_screen.dart` (`_onSwipeStart/_onSwipeEnd/_swipeSpace`).
- **Statut décision :** Retenu — le qualificatif « barre inférieure seulement » suit le code (**[C]**) ; l'extrait V3 le marquait « à vérifier ».
````

---

## 5. Palette CHR complète (valeurs recalculées sur le code)

> Source de vérité : `lib/app/appearance/chromatic_harmony.dart` (`ChromaticHarmonies.all`, ordre de présentation Musicales → Matières → Nocturnes → Élégance) et `harmony_chrome.dart` (`HarmonyChromePalettes`). Les tables A–D ont été **générées par script** depuis ces deux fichiers (aucune retranscription manuelle) ; contrôles faits : les dominantes, accents et convergences de la table CHR-01 courante sont **identiques** au code pour les 21 harmonies (0 écart).

### 5.1 Invariants observés dans les 21 palettes ([Calc], non des décisions)

Utiles pour **créer** une 22ᵉ harmonie sans incohérence ; à citer comme « règles de dérivation constatées », pas comme contrat :

1. `neutralSurface` = `lightConvergence` (21/21).
2. `onDominant` = `#FFFFFF` (21/21).
3. Harmonies **claires** (15) : `card` = `#FFFFFF` ; `treeGuide` = `#8A9695` ; `selectionAccent` = surface `materialContext` ; `bodyText` = `dominantDeep`.
4. Harmonies **sombres** (6 : Nocturne, Éclipse, Midnight Jazz, Forêt nocturne, Ambre, Velours) : `card` = surface `structuralParent` ; `selectionAccent` = titre `materialContext` ; `treeGuide` clair propre à l'harmonie ; `isDark = true` ⇔ `expression = dark`.
5. `dominant` = titre `inventory` pour Classique, Pigments naturels, Encre et papier, Porcelaine seulement (les autres diffèrent).

*Les tables A (titres), B (surfaces), C1/C2 (chrome) et D (contrastes) sont reproduites **dans le bloc de remplacement CHR-01** ci-dessous (§5.2), afin que le texte à fusionner soit complet en un seul endroit.*


### 5.2 Remplacements CHR-01 … CHR-05

**Δ CHR-01 :** index complet (id, famille, expression) ; **Tables A–D** (titres, surfaces, chrome ×2, contrastes) ; famille **Élégance** (X4) ; liste exacte des 16 champs (X5) ; réserve de contraste (X15) ; règles de persistance/parse ; historiques exclus (X8).

````markdown
## CHR-01 — Bibliothèque des 21 harmonies

**Définition.** Une harmonie = un jeu complet et **fixe** de couleurs : 6 couleurs de **titre/icône** (une par rôle perceptuel, CHR-04), 4 **surfaces** de territoire (zones, CHR-02), 1 **convergence lumineuse**, et un **chrome applicatif** de 16 champs (AppBar, navigation, fiches, champs, chips, textes, traits d'arbre…). Aucun curseur utilisateur : l'expression claire/sombre est portée par l'harmonie (pas de réglage de mode sombre indépendant).

- **Registre :** `ChromaticHarmonies.all` (ordre de présentation : Musicales → Matières → Nocturnes → Élégance) + `HarmonyChromePalettes.forId`. **Défaut produit : Minéral** (`AppearanceDefaults.harmony`).
- **Familles (4) :** Musicales (4) · Matières (7) · Nocturnes (5) · **Élégance** (5, dont Velours sombre). **Expressions :** 15 claires · 6 sombres. *(Le libellé « Pastels » de versions antérieures est abandonné ; libellés = `AppStrings.harmonyFamily*`.)*
- **Persistance :** clé `appearance.harmony` (valeur = `id` ci-dessous) en `app_preferences` (Drift, source de vérité) ; miroir de démarrage (CHR-05). Valeur inconnue/absente → **Minéral**. Clés `appearance.presence` / `appearance.surface_clarity` : conservées en base/sauvegarde pour compatibilité, **lues mais non appliquées**.
- **Règles d'usage :** les harmonies **historiques** (Jazz, Funk, Swing, Classique, Minéral C2) sont préservées à l'identique ; tout ajout se fait par une entrée de registre, sans nouveau mécanisme.
- **Réserve de contraste [Calc] (non défaut décidé) :** palettes prescrites par le propriétaire (aucune retouche pour le contraste, UX-03-C3 §4.3). Table D : `onDominant`/`dominant` ≥ 5,90 (21/21) ; `bodyText`/`neutralSurface` ≥ 8,82 ; `mutedText`/`neutralSurface` ≥ 5,00 ; en revanche **`inventory`/`master` < 4,5 pour Jazz (4,13), Funk (3,99), Swing (4,05)** (titre en texte) et **`dominant`/`selectionAccent` < 4,5 pour Améthyste (4,48), Pivoine (3,95), Lavande (3,53), Rose poudré (3,46)** (paire de composants, seuil WCAG non textuel 3,0 : respecté par les 21).
- **Preuves :** *testé* — `flutter test test/app/appearance/` (20/20 en C3 ; 23/23 en C4) ; *observé* — planches de 21 captures Motorola (C3), AppBar/navigation Δ RGB 0 mesuré sur 21 (Graphite : mesure partielle) ; **réception esthétique non déclarée** ; observation 21 × 4 espaces **non exhaustive**.

**Index des 21 harmonies (ordre de présentation).**

| # | Harmonie | Famille | Expression | `id` (clé `appearance.harmony`) |
|---|---|---|---|---|
| 1 | Jazz | Musicales | claire | `jazz` |
| 2 | Funk | Musicales | claire | `funk` |
| 3 | Swing | Musicales | claire | `swing` |
| 4 | Classique | Musicales | claire | `classique` |
| 5 | Minéral | Matières | claire | `mineral` |
| 6 | Graphite | Matières | claire | `graphite` |
| 7 | Pigments naturels | Matières | claire | `pigments_naturels` |
| 8 | Encre et papier | Matières | claire | `encre_et_papier` |
| 9 | Titane | Matières | claire | `titane` |
| 10 | Porcelaine | Matières | claire | `porcelaine` |
| 11 | Obsidienne | Matières | claire | `obsidienne` |
| 12 | Nocturne | Nocturnes | sombre | `nocturne` |
| 13 | Éclipse | Nocturnes | sombre | `eclipse` |
| 14 | Midnight Jazz | Nocturnes | sombre | `midnight_jazz` |
| 15 | Forêt nocturne | Nocturnes | sombre | `foret_nocturne` |
| 16 | Ambre | Nocturnes | sombre | `ambre` |
| 17 | Rose poudré | Élégance | claire | `rose_poudre` |
| 18 | Améthyste | Élégance | claire | `amethyste` |
| 19 | Pivoine | Élégance | claire | `pivoine` |
| 20 | Lavande | Élégance | claire | `lavande` |
| 21 | Velours | Élégance | sombre | `velours` |

**Table A — Titres et icônes (6 rôles perceptuels, `HarmonyTitlePalette`).**

| Harmonie | `inventory` | `intermediateLocation` | `materialContext` | `containingGoods` | `goods` | `action` |
|---|---|---|---|---|---|---|
| Jazz | `#626052` | `#526B69` | `#123D39` | `#796647` | `#29345F` | `#481338` |
| Funk | `#66604B` | `#57736D` | `#284516` | `#776849` | `#173C70` | `#650D46` |
| Swing | `#655F56` | `#63766C` | `#533017` | `#6C7660` | `#173E55` | `#52182E` |
| Classique | `#2C4C3B` | `#055233` | `#053C27` | `#054F5C` | `#123476` | `#300C5E` |
| Minéral | `#354652` | `#40566B` | `#183C59` | `#315F65` | `#234B38` | `#28143F` |
| Graphite | `#303B42` | `#344B5A` | `#183C59` | `#315F65` | `#234B38` | `#28143F` |
| Pigments naturels | `#41463E` | `#4B5847` | `#304D3B` | `#3B5A60` | `#354B69` | `#503C56` |
| Encre et papier | `#292F36` | `#34443C` | `#183D2E` | `#264B55` | `#20385F` | `#38243F` |
| Titane | `#303B49` | `#405267` | `#233F59` | `#325A61` | `#34483C` | `#41344E` |
| Porcelaine | `#45515D` | `#5C6469` | `#30566A` | `#526078` | `#344C40` | `#67405E` |
| Obsidienne | `#292D30` | `#41464B` | `#243C4A` | `#364E50` | `#303D57` | `#49314D` |
| Nocturne | `#B8C4D4` | `#A9BBD1` | `#A0C9E3` | `#B1CCD1` | `#D1C6E9` | `#E0B6D9` |
| Éclipse | `#D2D4D5` | `#BFC7C9` | `#B2CDD0` | `#C5C4D5` | `#B5C8E0` | `#D9B9C8` |
| Midnight Jazz | `#D1C4D8` | `#BFB1D0` | `#C7B5E6` | `#DBC29A` | `#A9C5E2` | `#E1AFC7` |
| Forêt nocturne | `#B6C9B9` | `#B4C5A4` | `#9ED4B1` | `#B1CECA` | `#B3C6E1` | `#E2B5A2` |
| Ambre | `#D9C8B5` | `#C7B99D` | `#E3C18B` | `#D1B7A3` | `#B6C9C5` | `#DBA9BC` |
| Rose poudré | `#65434F` | `#79515C` | `#71384F` | `#655477` | `#344F65` | `#853D62` |
| Améthyste | `#514260` | `#655478` | `#573579` | `#365D60` | `#35466E` | `#803F69` |
| Pivoine | `#753A51` | `#885264` | `#842C51` | `#3D6550` | `#46547C` | `#713765` |
| Lavande | `#555570` | `#69617F` | `#51457D` | `#566440` | `#315C70` | `#79496E` |
| Velours | `#DCC5D2` | `#D1B6C7` | `#F0B9D0` | `#C6B9E1` | `#B9D4D6` | `#E8C1A5` |

**Table B — Surfaces hiérarchiques (4 zones, `HarmonySurfacePalette`) et convergence lumineuse.**

| Harmonie | `master` | `structuralParent` | `materialContext` | `materialContainer` | `lightConvergence` |
|---|---|---|---|---|---|
| Jazz | `#D6D0C5` | `#E1DCD2` | `#C8D0C7` | `#D8D0DE` | `#F7F8F6` |
| Funk | `#D4CEB9` | `#E0DDC8` | `#C2CCAF` | `#D6C8D7` | `#F7F8F6` |
| Swing | `#D6CEC2` | `#E3D9CA` | `#CEC5B2` | `#CED8D8` | `#F7F8F6` |
| Classique | `#DDDCD4` | `#E4E0D4` | `#B7CBB9` | `#B9C9D0` | `#F7F8F6` |
| Minéral | `#D5D9DE` | `#E0DED5` | `#ADBFD2` | `#C4D2C5` | `#F7F8F6` |
| Graphite | `#D5D7D8` | `#E2E1DE` | `#C5CCD0` | `#CDD1CE` | `#F7F8F6` |
| Pigments naturels | `#D6D2C7` | `#E1DCD0` | `#AEBBAC` | `#B8C2C9` | `#F5F3ED` |
| Encre et papier | `#E2DFD6` | `#E9E5DA` | `#D2D6CF` | `#D1D6DF` | `#FAF8F2` |
| Titane | `#C9CFD4` | `#DCE0E2` | `#B4C0CA` | `#C6C8D1` | `#F5F7F8` |
| Porcelaine | `#E9E9E5` | `#F0EEE8` | `#D9E1E4` | `#E0DBE5` | `#F7F8F6` |
| Obsidienne | `#BFC2C4` | `#D5D6D6` | `#ADB4BA` | `#BFC1C9` | `#F7F8F6` |
| Nocturne | `#202A3A` | `#303747` | `#293E53` | `#393449` | `#171E2B` |
| Éclipse | `#252729` | `#343638` | `#303B40` | `#3B393F` | `#1B1D20` |
| Midnight Jazz | `#2D2939` | `#3B3445` | `#3C344F` | `#494038` | `#211D2B` |
| Forêt nocturne | `#22332B` | `#343E32` | `#30483C` | `#41483D` | `#192720` |
| Ambre | `#352C25` | `#45382D` | `#4A3C2D` | `#41403A` | `#241E19` |
| Rose poudré | `#E5D7DB` | `#EDE2DF` | `#D7B8C5` | `#C9C4D5` | `#F7F8F6` |
| Améthyste | `#DED7E6` | `#E8E0EB` | `#C6B5D8` | `#C8D5D2` | `#F7F8F6` |
| Pivoine | `#EAD7DD` | `#F0E3E5` | `#DDB2C3` | `#C3D2C5` | `#F7F8F6` |
| Lavande | `#E0DFE9` | `#EBE8EF` | `#C9C5E0` | `#D5D9C8` | `#F7F8F6` |
| Velours | `#40303C` | `#4C3947` | `#59394D` | `#454052` | `#2D222E` |

**Table C1 — Chrome applicatif : identité (`HarmonyChromePalette`, 1/2).**

| Harmonie | `dominant` | `dominantDeep` | `selectionAccent` | `selectionSoft` | `focusAccent` | `neutralSurface` | `card` |
|---|---|---|---|---|---|---|---|
| Jazz | `#34364D` | `#252636` | `#C8D0C7` | `#E6EBE6` | `#7E8783` | `#F7F8F6` | `#FFFFFF` |
| Funk | `#38492C` | `#28341F` | `#C2CCAF` | `#E4E9D9` | `#7A8A62` | `#F7F8F6` | `#FFFFFF` |
| Swing | `#533B30` | `#3C2A22` | `#CEC5B2` | `#EAE5DB` | `#8A7B6A` | `#F7F8F6` | `#FFFFFF` |
| Classique | `#2C4C3B` | `#1D3327` | `#B7CBB9` | `#DDE7DF` | `#6E8F78` | `#F7F8F6` | `#FFFFFF` |
| Minéral | `#293E52` | `#1E2E3D` | `#ADBFD2` | `#D9E3EC` | `#6A8499` | `#F7F8F6` | `#FFFFFF` |
| Graphite | `#30363A` | `#222629` | `#C5CCD0` | `#DFE3E5` | `#82888C` | `#F7F8F6` | `#FFFFFF` |
| Pigments naturels | `#41463E` | `#2E312B` | `#AEBBAC` | `#D2DAD1` | `#7D867B` | `#F5F3ED` | `#FFFFFF` |
| Encre et papier | `#292F36` | `#1D2126` | `#D2D6CF` | `#E6E8E5` | `#868B8A` | `#FAF8F2` | `#FFFFFF` |
| Titane | `#343D49` | `#242B33` | `#B4C0CA` | `#D6DCE2` | `#7A8590` | `#F5F7F8` | `#FFFFFF` |
| Porcelaine | `#45515D` | `#303941` | `#D9E1E4` | `#EAEEF0` | `#96A0A7` | `#F7F8F6` | `#FFFFFF` |
| Obsidienne | `#242629` | `#191B1D` | `#ADB4BA` | `#D2D6D9` | `#6F7479` | `#F7F8F6` | `#FFFFFF` |
| Nocturne | `#151D30` | `#101624` | `#A0C9E3` | `#3D4E5F` | `#6F8DA4` | `#171E2B` | `#303747` |
| Éclipse | `#161719` | `#101113` | `#B2CDD0` | `#454E51` | `#7B8D90` | `#1B1D20` | `#343638` |
| Midnight Jazz | `#241D30` | `#1B1624` | `#C7B5E6` | `#4F485F` | `#8E80A6` | `#211D2B` | `#3B3445` |
| Forêt nocturne | `#14261F` | `#0F1C17` | `#9ED4B1` | `#3E5749` | `#6E977E` | `#192720` | `#343E32` |
| Ambre | `#2A201A` | `#201814` | `#E3C18B` | `#594C39` | `#A28963` | `#241E19` | `#45382D` |
| Rose poudré | `#805363` | `#5A3A45` | `#D7B8C5` | `#E9D8DF` | `#B08B99` | `#F7F8F6` | `#FFFFFF` |
| Améthyste | `#59436F` | `#3E2F4E` | `#C6B5D8` | `#E0D6EA` | `#9582A9` | `#F7F8F6` | `#FFFFFF` |
| Pivoine | `#873D59` | `#5E2B3E` | `#DDB2C3` | `#ECD5DE` | `#B67D93` | `#F7F8F6` | `#FFFFFF` |
| Lavande | `#626183` | `#45445C` | `#C9C5E0` | `#E1DFEE` | `#9B98B6` | `#F7F8F6` | `#FFFFFF` |
| Velours | `#352332` | `#281A26` | `#F0B9D0` | `#644C5B` | `#AF8499` | `#2D222E` | `#4C3947` |

**Table C2 — Chrome applicatif : lignes, textes, traits (2/2).**

| Harmonie | `outline` | `mutedText` | `chipFill` | `selectedRow` | `navUnselected` | `onDominant` | `bodyText` | `treeGuide` | `isDark` |
|---|---|---|---|---|---|---|---|---|---|
| Jazz | `#D3D5D4` | `#5C5E68` | `#E6E8E6` | `#E9EBE9` | `#6E707A` | `#FFFFFF` | `#252636` | `#8A9695` | `false` |
| Funk | `#D4D7CF` | `#5E6656` | `#E6EADF` | `#E9EDE3` | `#6F7864` | `#FFFFFF` | `#28341F` | `#8A9695` | `false` |
| Swing | `#D7D3CC` | `#6A625A` | `#EAE6DF` | `#EDE9E3` | `#7A7168` | `#FFFFFF` | `#3C2A22` | `#8A9695` | `false` |
| Classique | `#D4D6D1` | `#5B675F` | `#E6EBE6` | `#E9EEE9` | `#6D7A72` | `#FFFFFF` | `#1D3327` | `#8A9695` | `false` |
| Minéral | `#D2D6DA` | `#5A646E` | `#E4E9EE` | `#E8ECF0` | `#6B7682` | `#FFFFFF` | `#1E2E3D` | `#8A9695` | `false` |
| Graphite | `#A5A6A7` | `#494D50` | `#EEF0EF` | `#ECEEEE` | `#55585D` | `#FFFFFF` | `#222629` | `#8A9695` | `false` |
| Pigments naturels | `#A9ABA9` | `#545852` | `#E8E9E1` | `#E5E7DF` | `#5F625F` | `#FFFFFF` | `#2E312B` | `#8A9695` | `false` |
| Encre et papier | `#A3A4A6` | `#45494D` | `#F3F2EC` | `#F1F1EA` | `#51545A` | `#FFFFFF` | `#1D2126` | `#8A9695` | `false` |
| Titane | `#A6A8AC` | `#4C5259` | `#E9EDF0` | `#E7EBEE` | `#575D66` | `#FFFFFF` | `#242B33` | `#8A9695` | `false` |
| Porcelaine | `#ABAEB1` | `#575F66` | `#F2F4F3` | `#F0F3F2` | `#616972` | `#FFFFFF` | `#303941` | `#8A9695` | `false` |
| Obsidienne | `#A1A2A3` | `#414345` | `#EAECEB` | `#E7E9E9` | `#4E4F53` | `#FFFFFF` | `#191B1D` | `#8A9695` | `false` |
| Nocturne | `#565B67` | `#A7C2D6` | `#273341` | `#324050` | `#A0B7C9` | `#FFFFFF` | `#CCDEEB` | `#98B5C8` | `true` |
| Éclipse | `#595A5C` | `#B3C4CA` | `#2D3235` | `#394043` | `#AAB9BF` | `#FFFFFF` | `#D4E0E3` | `#A3B7BD` | `true` |
| Midnight Jazz | `#5E5966` | `#C0B5D8` | `#352F41` | `#423B50` | `#B5ACCB` | `#FFFFFF` | `#DED5ED` | `#AFA9CA` | `true` |
| Forêt nocturne | `#596058` | `#A6C9B6` | `#293C31` | `#344A3D` | `#9FBDAE` | `#FFFFFF` | `#CBE3D5` | `#97BBAA` | `true` |
| Ambre | `#665C54` | `#D3BC9D` | `#3B3227` | `#4A3F30` | `#C5B299` | `#FFFFFF` | `#EADBC4` | `#C0B093` | `true` |
| Rose poudré | `#BBAEB3` | `#7D606A` | `#F1ECED` | `#F0EAEB` | `#856A75` | `#FFFFFF` | `#5A3A45` | `#8A9695` | `false` |
| Améthyste | `#B0AAB6` | `#645672` | `#EEECF1` | `#ECE9EF` | `#6D607D` | `#FFFFFF` | `#3E2F4E` | `#8A9695` | `false` |
| Pivoine | `#BDA8B0` | `#825264` | `#F2EBED` | `#F1E9EB` | `#895D6F` | `#FFFFFF` | `#5E2B3E` | `#8A9695` | `false` |
| Lavande | `#B3B2BC` | `#6A697F` | `#EFEFF2` | `#EDEDF1` | `#737289` | `#FFFFFF` | `#45445C` | `#8A9695` | `false` |
| Velours | `#6B5D67` | `#DBB7CA` | `#443441` | `#54404E` | `#CCAEBF` | `#FFFFFF` | `#F0D7E3` | `#C8ABBD` | `true` |

**Table D — Contrastes WCAG 2.x *calculés* à partir des valeurs ci-dessus (aucune mesure sur appareil).**

| Harmonie | `onDominant` / `dominant` | `bodyText` / `neutralSurface` | `mutedText` / `neutralSurface` | `inventory` (titre) / `master` | `dominant` / `selectionAccent` |
|---|---:|---:|---:|---:|---:|
| Jazz | 11.79 | 13.99 | 6.05 | 4.13 | 7.47 |
| Funk | 9.73 | 12.31 | 5.61 | 3.99 | 5.82 |
| Swing | 10.31 | 12.75 | 5.62 | 4.05 | 6.02 |
| Classique | 9.53 | 12.68 | 5.55 | 6.92 | 5.56 |
| Minéral | 11.02 | 13.03 | 5.66 | 6.89 | 5.86 |
| Graphite | 12.25 | 14.31 | 8.01 | 7.95 | 7.54 |
| Pigments naturels | 9.68 | 11.90 | 6.54 | 6.41 | 4.84 |
| Encre et papier | 13.51 | 15.24 | 8.55 | 10.14 | 9.18 |
| Titane | 11.00 | 13.31 | 7.35 | 7.23 | 5.93 |
| Porcelaine | 8.11 | 11.03 | 6.10 | 6.67 | 6.12 |
| Obsidienne | 15.17 | 16.21 | 9.33 | 7.76 | 7.23 |
| Nocturne | 16.80 | 12.10 | 9.01 | 8.18 | 9.56 |
| Éclipse | 17.94 | 12.52 | 9.38 | 10.08 | 10.71 |
| Midnight Jazz | 16.24 | 11.64 | 8.50 | 8.47 | 8.64 |
| Forêt nocturne | 15.83 | 11.45 | 8.62 | 7.64 | 9.43 |
| Ambre | 15.91 | 12.10 | 8.98 | 8.37 | 9.29 |
| Rose poudré | 6.30 | 9.27 | 5.25 | 6.11 | 3.46 |
| Améthyste | 8.55 | 11.45 | 6.33 | 6.51 | 4.48 |
| Pivoine | 7.39 | 10.42 | 5.90 | 6.15 | 3.95 |
| Lavande | 5.90 | 8.82 | 5.00 | 5.45 | 3.53 |
| Velours | 14.61 | 11.26 | 8.43 | 7.60 | 8.73 |

Minima sur les 21 harmonies : 5.90 · 8.82 · 5.00 · 3.99 · 3.46.
````

````markdown
### CHR-02 — Composition territoriale

- **Finalité :** Donner à l'arbre une hiérarchie visuelle par territoires imbriqués qui se dissolvent vers la colonne des valeurs.
- **Besoin :** Lisibilité de l'imbrication sans bordures, ombres ni séparateurs ; continuité de la surface de travail.
- **Justification :** UX-01 (C1, C2) ; UX-02 (C1, C2) ; contrat de composition (équations ci-dessous) ; UX-04.
- **Comportement attendu :** composition en **5 passes, dans cet ordre** (ordre de peinture du viewport `_RenderChromaticWorkSurface`) :
  1. **Fond maître plein cadre** (viewport entier, pas une « carte » flottante), couleur `master` — uniforme.
  2. **Territoires** (un par span de zone, nest croissant ; `nestLevel == 0` = coque maître **non peinte**) : rectangle arrondi (rayon **12**), dégradé **vertical** `[couleur du territoire parent → couleur propre @ 11 % → propre @ 100 %]` (**fusion supérieure 11 %** de la hauteur) ; la couleur « parent » est celle de la zone englobante (maître si le parent est de nest 0).
  3. **Densité 60 %** : **un seul** `saveLayer` d'alpha 0,60 autour de **tous** les territoires (jamais d'alpha par niveau — l'alpha cumulé assombrissait l'imbrication, UX-02-C1).
  4. **Lumière de convergence globale** : un unique dégradé horizontal sur **tout** le viewport vers `lightConvergence`, opacité 0 jusqu'à **51 %** de la largeur, 1 à `min(79 % de la largeur ; début de la colonne des valeurs/commandes)` ; linéaire entre les deux. Équivalence : `B = lerp(M, T, 0,60 × A)` puis `C = lerp(B, L, t)` avec `t = clamp((x − 0,51) / 0,28, 0, 1)` (borne haute raccourcie si la colonne des valeurs commence avant 79 %).
  5. **Contenu fonctionnel** (lignes, titres, icônes, traits, valeurs, `+`) peint **après**, hors opacité et hors lumière.
- **Géométrie des territoires [C] :** bord **gauche** = `leftForDepth(depth)` = 4 (padding de ligne) + 8 (slot de l'indicateur non consulté) + `indentForDepth(depth)` — la limite suit l'**indentation réelle** (le parent reste visible à gauche des enfants) ; bord **droit** et **bas** = **peek de 4 dp** (`edgePeek`) à l'intérieur du span ; pas d'inset horizontal constant « par niveau ». Zones filtrées par le **rôle** (CHR-04), pas par la profondeur.
- **Conditions :** Surface de travail des quatre espaces ; recalcul à l'ouverture/repli (spans sur les lignes visibles, y compris slots de path Actions via `nestBoost`) ; synchronisation au défilement (`markNeedsPaint`).
- **Règles et paramètres :** `AppearanceDefaults` fixes : `matterDensity` 0,60 · `lightTransitionStart` 0,51 · `lightTransitionFull` 0,79 · `topFusionHeight` 0,11 · `surfaceCornerRadius` 12 · `surfaceInsetPerNest` 4 (utilisé comme `edgePeek`). Non réglables ; `presence`/`clarity` historiques ignorés.
- **États :** —
- **Exceptions :** Stock / À acheter sans descendants : surface maître seule (attendu) ; lignes balayables : fond transparent (TAC-13) ; zones `goods`/`action` : aucune surface propre.
- **Interactions :** ARB-15 ; CHR-01/04 ; TAC-13 ; ARB-16 (`nestBoost`) ; ARB-09 (colonne des valeurs).
- **Applicabilité espaces :** Les quatre (**C**).
- **Données / persistance :** Préférence d'harmonie uniquement.
- **Critères de conformité observables :**
  - **Complet :** fond maître continu sur toute la hauteur, hors de l'arbre aussi ; imbrication alignée sur l'indentation ; colonne valeurs/`+` uniformément `lightConvergence` (mesure observée Minéral ≈ `#F7F8F6`, Δ ≤ 2) ; aucune bande grisâtre ni assombrissement cumulatif ; repli/ouverture sans saut de fond.
  - **Partiel :** composition correcte hors espace Actions (paths sans `nestBoost` → territoires plats).
  - **Incorrect :** alpha par territoire ; lumière peinte **sous** les territoires ; dégradé horizontal sur le fond maître ; carte maître centrée sur fond scaffold.
- **Références :** `tree_zone_surface.dart` ; `chromatic_harmony.dart` (`AppearanceDefaults`) ; UX-01-C1/C2 ; UX-02, C1, C2 ; `chromatic_composition_contract_test.dart`.
- **Statut décision :** Retenu — conformité graphique *observée* sur Motorola (UX-02-C2 : 4 espaces, 4 harmonies) ; **réception esthétique non déclarée**.
````

````markdown
### CHR-03 — AppBar = Navigation = dominante

- **Finalité :** Cadre applicatif unifié par la dominante de l'harmonie.
- **Besoin :** Identité cohérente et surface de travail encadrée de façon continue.
- **Justification :** UX-03 ; **UX-03-C2** (remplace UX-03 §3 pour la navigation) ; UX-03-C3 (Δ RGB 0 sur 21).
- **Comportement attendu :** correspondance **champ de chrome → composant** (une seule source : `HarmonyChromePalettes` → `AppTheme.forHarmony`) :

  | Composant | Valeur |
  |---|---|
  | AppBar : fond / texte et icônes | `dominant` / `onDominant` ; `elevation 0`, `scrolledUnderElevation 0`, `surfaceTintColor` **transparent** ; titre 20 sp w600 |
  | Barre d'état système | `dominantDeep` (icônes claires) |
  | Barre de navigation inférieure : fond | `dominant` ; `surfaceTintColor` transparent ; élévation 0 |
  | Navigation : libellés (12 sp, w600 sélectionné / w500 sinon) | `onDominant` (blanc) |
  | Navigation : icône non sélectionnée / sélectionnée (24) | `onDominant` / `dominant` |
  | Navigation : indicateur de sélection | `selectionAccent` |
  | Barre de navigation système (Android) | `dominant` (`systemNavigationBarColor`) |
  | Fond de scaffold | `neutralSurface` |
  | FAB | fond `selectionAccent`, icône `dominant`, élévation 3, cercle |
  | Cartes / dialogues / feuilles inférieures | `card` ; cartes : bord `outline`, coins 12 ; feuilles : coins supérieurs 16 |
  | Chips / sélecteurs | `chipFill` (alias d'identité synchronisés) |
  | Champs : focus | `focusAccent` |
  | Textes | `bodyText` (principal), `mutedText` (secondaire) |
  | Ligne sélectionnée | `selectedRow` ; lavis `selectionSoft` (conteneur secondaire) |
  | Traits d'arbre | `treeGuide` (CHR-02/ARB-03) |

  `navUnselected` subsiste comme champ **legacy** (UX-03 §3), **non utilisé** par la navigation depuis C2.
- **Conditions :** Toujours ; reconstruit immédiatement au changement d'harmonie (`ListenableBuilder` sur `AppearancePreferences`).
- **Règles et paramètres :** `Brightness` Material = expression de l'harmonie ; `useMaterial3` ; pas de système de thème parallèle ; `SystemUiOverlayStyle` aligné sur la dominante.
- **États :** claire / sombre.
- **Exceptions :** pastille de geste système Android claire au-dessus de la barre (comportement OS) ; sémantiques non identitaires conservées (`sentimentalHeart`, erreurs Material, accents de guide legacy).
- **Interactions :** CHR-01/05 ; DEM-01 ; NAV-01 ; TAC-13.
- **Applicabilité espaces :** Shell (**C**).
- **Données / persistance :** Préférence d'harmonie.
- **Critères de conformité observables :** **Complet :** AppBar et navigation = `dominant` (Δ RGB **0** mesuré sur 21 harmonies, UX-03-C3 ; Graphite partiel) ; libellés/icônes non sélectionnés blancs ; indicateur `selectionAccent`. **Incorrect :** barre de navigation sur `neutralSurface` (UX-03 historique) ; tint M3 non transparent ; thème parallèle.
- **Références :** `app_theme.dart` ; `harmony_chrome.dart` ; UX-03 ; UX-03-C2 §2-3 ; UX-03-C3 §4.1.
- **Statut décision :** Retenu — navigation selon **C2**.
````

````markdown
### CHR-04 — Rôles titres / icônes / surfaces

- **Finalité :** Colorer un titre, son icône et son territoire selon la **nature informationnelle** de l'élément.
- **Besoin :** Discrimination perceptuelle des natures sans dépendre de la profondeur ni ajouter de badge.
- **Justification :** UX-01 §2.2, §4 ; UX-02-C2 §3 (icône = titre) ; UX-03-C3.
- **Comportement attendu :**
  1. **Détermination du rôle (`chromaticRoleFor`) [C] :** feuille Action → `action` ; `item` → `goods` ; `item_container` → `containingGoods` ; `location` : racine permanente → `inventory` ; avec **au moins un enfant direct** `item`/`item_container` → `materialContext` ; sinon (y compris enfants **non encore chargés**) → `intermediateLocation`. En Stock/À acheter, les feuilles matérielles partagent le rôle `goods`.
  2. **Rôle → surface (`surfaceZoneForRole`) :** `inventory` → `master` ; `intermediateLocation` → `structuralParent` ; `materialContext` → `materialContext` ; `containingGoods` → `materialContainer` ; `goods` et `action` → **aucune** surface propre.
  3. **Titre = icône :** l'icône d'un nœud (glyphe ou SVG) et son titre utilisent **la même couleur de rôle** (`inventoryTitleColorForNode`) ; idem pour l'icône dynamique du champ rapide et les icônes d'action sœur ; la photo miniature remplace l'icône (ICO-05). Les **traits** de liaison, boutons `+` et indicateurs de rappel restent hors recoloration (`treeGuide` / accents d'attache legacy).
  4. **Jamais selon la profondeur seule** ; aucune progression pâle → foncé imposée.
  5. **Valeurs :** couleurs par harmonie = **tables A (titres) et B (surfaces)** de CHR-01. *(Les teintes C7 `#287C83`/`#4279BD`… et les titres fixes V3 `#0B3D3A`/`#3D5A73` sont historiques.)*
- **Conditions :** Lignes d'arbre, champ rapide, projection Actions.
- **Règles et paramètres :** rôles (6) : `inventory`, `intermediateLocation`, `materialContext`, `containingGoods`, `goods`, `action` ; zones (4) : `master`, `structuralParent`, `materialContext`, `materialContainer`.
- **États :** — (un emplacement change de rôle quand ses enfants se chargent).
- **Exceptions :** un emplacement dont les enfants ne sont pas encore chargés est `intermediateLocation` jusqu'au chargement.
- **Interactions :** CHR-01/02 ; ICO-05 ; ARB-15.
- **Applicabilité espaces :** Les quatre (**C**) ; rôle `action` : Actions (**S**).
- **Données / persistance :** —
- **Critères de conformité observables :** **Complet :** titre et icône même couleur de rôle ; deux emplacements de même nature, même teinte quelle que soit la profondeur. **Incorrect :** couleur dictée par la profondeur ; icône ≠ titre ; traits recolorés par rôle.
- **Références :** `chromatic_harmony.dart` (`chromaticRoleFor`, `surfaceZoneForRole`) ; UX-01 ; UX-02-C2.
- **Statut décision :** Retenu.
````

````markdown
### CHR-05 — Continuité de démarrage

- **Finalité :** Éviter le flash de couleur au démarrage à froid.
- **Besoin :** Confort : la dominante choisie dès la première phase accessible.
- **Justification :** UX-03-C4.
- **Comportement attendu :**
  1. **Miroir** `HarmonyLaunchCache` dans `FlutterSharedPreferences` : clés `appearance.harmony` (id) et `appearance.harmony_dominant` (ARGB 32 bits) — **pas** un réglage indépendant ; **Drift reste la source de vérité** ; resynchronisé après `load()`, `setHarmony()` et restauration d'inventaire.
  2. **Natif (Android) :** 21 thèmes `LaunchTheme.<id>` + drawables `launch_background_<id>` ; `MainActivity.onCreate` : `setTheme(launchThemeRes)` → `installSplashScreen()` → fenêtre et barres peintes avec la dominante miroir → `super.onCreate()`. Thèmes `night` alignés sur le jour (plus de `Theme.Black`).
  3. **Flutter :** `main()` lit le miroir **avant** `runApp` et initialise `AppearancePreferences` avec cette harmonie ; le scaffold de démarrage utilise la dominante.
  4. **Repli :** miroir absent/invalide → **Minéral** (`#293E52`). Mise à jour de l'APK : miroir conservé.
  5. **Icône de lanceur :** fond adaptatif fixe Minéral `#293E52` (non dynamique par harmonie — limite plateforme).
  6. **Limite documentée :** sur Android 12+, le splash système (overlay logo) est ancré au thème d'activité ; un bref flash du repli Minéral peut subsister selon l'OEM (Motorola) — comportement **best-effort**, pas une garantie.
  7. **Contrainte de build :** `LaunchTheme` ne doit pas parenter `LaunchTheme.mineral` (cycle `ResourceCycle` bloquant le release) ; le défaut Minéral est inliné dans les `styles.xml` (DEM-01).
- **Conditions :** Android.
- **Règles et paramètres :** clés ci-dessus ; 21 thèmes ; repli Minéral ; aucune temporisation artificielle.
- **États :** miroir présent / absent.
- **Exceptions :** splash système OEM ; icône non dynamique.
- **Interactions :** CHR-01/03 ; DEM-01 ; SAU-02 (restauration → resync).
- **Applicabilité espaces :** Application.
- **Données / persistance :** `SharedPreferences` (miroir) + Drift (référence).
- **Critères de conformité observables :** **Complet :** fenêtre Activity et phase Flutter = dominante (Δ RGB 0 mesuré sur 9/21 harmonies en cold start, C4) ; repli Minéral si miroir absent. **Partiel :** flash système bref selon OEM. **Incorrect :** fond clair ou noir par défaut avant la dominante ; miroir traité comme réglage autonome.
- **Références :** `harmony_launch_cache.dart` ; `HarmonyLaunchCache.kt` ; `MainActivity.kt` ; UX-03-C4 §3-9.
- **Statut décision :** Retenu — splash natif **best-effort** ; qualification cold 21/21 **non bouclée** (9/21 + contrôles ciblés).
````

---

## 6. ICO / LIN — règles manquantes retrouvées (V2 M5-1 et V4-09 … C10)

> Constats sur la version courante : `ICO-01` contient les priorités 1→5 et les corrections C10 ; **manquent** : règles d'élection (rôles de jetons, scores, abstention, mesures), pipeline linguistique d'interprétation (DL-1 unique, préfixes, abréviations, clitiques, protections), gouvernance du lexique (collisions, marques nues, hyperonymes, retraits/rétablissements), ressources graphiques et licences, comptes chiffrés, sélecteur manuel, affichage (photo/glyphe/taille/couleur), unicité (clé exacte, portée, parcours). Proposition : ICO-01 enrichi + ICO-02…05 + LIN-01 enrichi + LIN-02 enrichi + LIN-03/04. MED-01 : seul le renvoi change.

### 6.1 ICO-01 — Catalogue et résolveur

**Δ :** chaîne de priorité complète (manuel > expressions > jetons > `preferredType` > générique) avec la règle d'abstention ; clés stables ; déterminisme et absence de cloud/IA ; stabilité du titre stocké ; renvois ICO-02…05, LIN-03/04 ; critères ; « jamais » (marques nues, abréviations ambiguës).

````markdown
### ICO-01 — Catalogue et résolveur

- **Finalité :** Associer à chaque élément matériel un glyphe local, stable et reconnaissable, sans effort de l'utilisateur.
- **Besoin :** Reconnaissance visuelle rapide (leading de ligne, fiches, sélecteurs) sans cloud ni IA.
- **Justification :** V2 M5-1 ; V4-09 … V4-09-C10 ; V3-F07/F08 (le résolveur lit le **texte stocké**).
- **Comportement attendu :**
  1. **Chaîne de décision déterministe (`InventoryIconResolver.resolveKey`)**, dans cet ordre : **(1)** `icon_key` **manuel** (jamais écrasé, y compris au renommage) → **(2)** expressions **multi-mots** du dictionnaire (priorité maximale) → **(3)** jetons mono-mot/synonymes → **(4)** bonus `preferredType` si le type du nœud correspond → **(5)** glyphe **générique du type** (`NodeType`).
  2. **Abstention** : si le titre coordonne deux concepts de contenu par `ou`/`or` (ex. « Téléphone ou ordinateur »), ou si le meilleur score est trop faible et non expression, la résolution renvoie « rien » → glyphe générique du type. L'abstention est **préférée** à une association trompeuse (LIN-04).
  3. **Clés stables :** les clés du catalogue ne sont **ni renommées ni supprimées** ; seule leur **représentation** peut changer (override). Les `icon_key` manuels déjà stockés continuent de se résoudre.
  4. **Local et reproductible :** Material + SVG vendored + originaux ; aucune ressource réseau à l'exécution ; dictionnaire **généré** (`tool/gen_icon_dictionary.py` → `inventory_icon_dictionary.dart`, ne jamais éditer à la main) ; icône résolue **à l'affichage** (pas de cache disque).
  5. **Titre stocké intact :** la résolution lit `nodes.name` ; aucune forme corrigée n'est écrite ; l'orthographe d'affichage n'entre pas dans la résolution (LIN-01).
  6. **Ce que la résolution ne fait pas :** pas de reconnaissance par IA ; pas d'élection par **marque nue** ; pas de contexte parent au-delà du `NodeType` ; pas de bibliothèque d'associations globales en Paramètres (abandonnée V2, M5-1 R3).
  7. **Exemples d'acceptation [D] :** « Bureau » (emplacement) → `business` ; « Bureau meuble » (bien) → `desk` ; « Boîte à outils » > « boîte » ; « Sac de randonnée 45 L » → `hiking_pack` (mesure « L » préservée) ; « Perceuse sans fil DeWalt » → `drill` ; « Cafetière »/« cafetiere » → `coffee_maker` ; « Hache à bois » → `hand_saw` ; « Télécommande universelle » → abstention (pas `tv`) ; « The box » → `box` (pas `tea`).
- **Conditions :** Affichage leading des nœuds matériels (projection Actions via leurs cibles) ; champ rapide (icône mise à jour pendant la frappe) ; fiches.
- **Règles et paramètres :** voir ICO-02 (catalogue), ICO-03 (lexique), LIN-03/04 (interprétation et élection).
- **États :** manuel · auto · abstention · générique.
- **Exceptions :** titre inconnu → générique du type ; ambiguïté disjonctive → abstention ; partage de glyphe entre synonymes proches toléré (ICO-02).
- **Interactions :** ICO-02…05 ; LIN-01/03/04 ; MED-01 ; CHR-04 (couleur) ; BIE-05 (photo).
- **Applicabilité espaces :** Matériels — Biens, Stock, À acheter ; Actions par projection de la cible.
- **Données / persistance :** `nodes.icon_key` (exception manuelle ; **exporté** en sauvegarde) ; catalogue/dictionnaire **non sauvegardés**.
- **Critères de conformité observables :**
  - **Complet :** même titre → même icône (stable) ; manuel stable après renommage ; non-régressions C10 et exemples ci-dessus ; `flutter test test/core/icons/` vert (14/14 à C10).
  - **Partiel :** résolution correcte mais sans abstention sur ambiguïté disjonctive.
  - **Incorrect :** association trompeuse ; `icon_key` manuel écrasé ; icône dépendant de l'orthographe d'affichage ou de Hunspell.
- **Références :** `core/icons/inventory_icon_resolver.dart` ; V2 M5-1 §4 ; V4-09-C3, C10 ; `testing.md`.
- **Statut décision :** Retenu.
````

### 6.2 ICO-02 — Ressources graphiques, licences et inventaire chiffré (nouveau)

````markdown
### ICO-02 — Catalogue graphique : ressources, licences et inventaire

- **Finalité :** Définir ce que contient le catalogue d'icônes et comment il peut évoluer sans casser les données.
- **Besoin :** Couverture large, glyphes distinctifs, licences commerciales saines, empreinte maîtrisée.
- **Justification :** V4-09 ; C1 (hybride) ; C4/C5/C6 (expansion) ; C7 (réconciliation) ; M5-1 §2-3,7.
- **Comportement attendu :**
  1. **Trois sources**, par ordre de préférence de rendu : **Material Icons** (police Flutter embarquée) conservée quand le glyphe est déjà distinctif ; **SVG vendored** — Lucide (ISC), Tabler (MIT), Phosphor Light (MIT) ; **SVG originaux Inventory** quand rien d'adéquat. Résolution du rendu : `InventoryIconCatalog.specFor` → `InventoryIconOverrides` (SVG) sinon Material ; rendu unifié par `InventoryGlyph` (police ou `flutter_svg`).
  2. **Inventaire chiffré (lecture du code, 17 déc. 2026) [C] :** **1 212** clés de catalogue ; **1 041** overrides SVG (**970** Lucide · **12** Tabler · **19** Phosphor · **40** originaux) ; **171** clés restées en Material ; identité `1 041 + 171 = 1 212` (C7) ; **627** fichiers SVG distincts par empreinte SHA-256 (C7, **recalculé** sur le code : 627, 0 fichier manquant) ; **798** « représentations distinctes » techniques (627 + 171 ; **proxy**, pas une unicité visuelle) ; **3 550** termes lexicaux, **1 212/1 212** clés couvertes (`termCount`/`familyCount`).
  3. **Règle de péremption :** ces chiffres évoluent à chaque mandat lexical/graphique ; la source de vérité est le code généré ; tout chiffre cité dans un rapport est daté. Ne pas figer d'objectif quantitatif dans le référentiel.
  4. **Licences (obligations intégrées) :** `assets/icons/<source>/LICENSE` + `assets/icons/NOTICE.txt` ; aucune ressource de provenance ou de licence insuffisante ; approvisionnement **hors exécution** (`tool/vendor_c5_icons.py`, `tool/expand_c6_*.py`) ; **aucun** téléchargement à l'exécution ; Iconoir et le pack SVG Material Symbols écartés (C5).
  5. **Partage de glyphe :** plusieurs clés peuvent partager un même fichier lorsque la famille le justifie (liquides, vêtements, câbles, lames…) ; les partages « génériques » (forme neutre) relèvent d'une revue humaine ; **aucun partage d'`IconData` Material** entre clés non surchargées. Aucun orphelin d'override (0 en C7).
  6. **Qualité :** style outline cohérent (traits), lisibilité à ~26–28 dp (taille d'arbre), couleur = rôle du titre (ICO-05/CHR-04).
  7. **Évolution :** ajouter une clé = entrée de catalogue + SVG/override + lexique + régénération du dictionnaire + test ; **ne jamais** renommer/supprimer une clé existante.
- **Conditions :** Mandat explicite d'enrichissement (le périmètre produit ne l'impose pas).
- **Règles et paramètres :** voir comptes ci-dessus ; `InventoryIconOrigin` = `lucide | tabler | phosphor | original` (Material = repli).
- **États :** override SVG / Material.
- **Exceptions :** pas de glyphe « télécommande », « scie à main » distinct, « guitare » réaliste historique (limites C10/C1 documentées).
- **Interactions :** ICO-01/03/04/05 ; CHR-04 ; `pubspec.yaml` (assets, `flutter_svg`).
- **Applicabilité espaces :** Matériels.
- **Données / persistance :** assets embarqués ; hors sauvegarde.
- **Critères de conformité observables :** **Complet :** `1 041 + 171 = 1 212` ; aucun fichier manquant ; licences/notices présentes ; tests d'unicité de fichiers et de planche verts. **Incorrect :** clé renommée/supprimée ; ressource sans licence ; appel réseau à l'exécution.
- **Références :** `inventory_icon_catalog.dart` ; `inventory_icon_overrides.dart` ; `inventory_icon_spec.dart` ; V4-09, C1, C4–C7.
- **Statut décision :** Retenu — réception visuelle par l'utilisateur **non déclarée** (planches fournies pour réception).
````

### 6.3 ICO-03 — Lexique : gouvernance et non-régressions (nouveau)

````markdown
### ICO-03 — Lexique d'icônes : gouvernance des associations

- **Finalité :** Encadrer comment les termes du lexique désignent des clés, pour qu'une évolution n'introduise pas d'association trompeuse.
- **Besoin :** Reconnaissance fiable FR-QC/EN, sans bruit de synonymes ni de marques.
- **Justification :** V4-09-C5…C10 ; M5-1 §3.
- **Comportement attendu :**
  1. **Langues :** français (variantes FR-QC et familières) prioritaire, anglais courant en complément ; **aucune nouvelle langue** sans mandat.
  2. **Un terme normalisé → un gagnant.** Générateur à déduplication **boost maximal** (et non « premier arrivé », C7) ; collisions résiduelles (≈ 209 classées) : synonymes proches, hyperonymes (`meat`), clés historiques vs expansion — documentées, conservées si légitimes.
  3. **Redondance :** deux formes brutes qui se réduisent à la **même forme normalisée** (accents, tirets, apostrophes) ne sont pas dupliquées ; la forme la plus naturelle est conservée (C9).
  4. **Marques :** une marque **nue** n'élit aucune icône (dewalt, makita, dyson… seuls) ; un composé **type + marque/modèle** reste valide (« Perceuse Makita », « Chargeur MagSafe », « Sac Osprey ») ; une marque ne supplante jamais un concept matériel explicite. Exception rétablie C10 : composés camelCase protégés (« HomePod », « Echo Dot » → `speaker`).
  5. **Précision sémantique :** un terme trop large ou d'un autre objet est **retiré** de la clé (ex. « roman/essai » ≠ livre-objet en C9, **rétablis** en C10 comme désignations naturelles d'un livre) ; un terme sans glyphe adéquat est **retiré sans réassociation** (« télécommande » ≠ `tv`).
  6. **Corrections de référence C10 :** hache/hachette/cognée → `hand_saw` ; scie égoïne → `hand_saw` ; ventilateur sur pied/de table → `air` ; ciseaux à ongles → `scissors` (coupe-ongles → `nail_clipper`) ; épinglette → `badge` (épinette → `lu_tree_pine`) ; instruments : `guitar` limité à guitare/basse ; `violon` → `instrument_violin` ; `ukulélé` → `instrument_ukulele` ; `drums` → `instrument_drums`.
  7. **Non-régressions obligatoires :** pioche → `lu_pickaxe` ; scie circulaire → `circular_saw` ; ventilateur de plafond → `ceiling_fan` ; guitare, café, perceuse, câble, livre, ordinateur, boîte à outils, sac à dos, sac de couchage, cafetière, chargeur → clés dédiées (sondages `test/core/icons/`).
  8. **Gouvernance :** toute évolution lexicale s'accompagne d'un sondage de non-régression ; les ajouts ne doivent pas « absorber » un concept voisin (cas `guitar` absorbant les instruments, C9).
- **Conditions :** Mandat lexical ; régénération du dictionnaire.
- **Règles et paramètres :** `tool/gen_icon_dictionary.py` (RAW + prefers) ; sondages `sondage-*.tsv` en annexes `_v4-09-c*`.
- **États :** —
- **Exceptions :** ambiguïtés naturelles résiduelles (« volume », « basket ») laissées au résolveur ; couverture mince (542 clés ≤ 2 termes en C8).
- **Interactions :** ICO-01/02 ; LIN-03/04.
- **Applicabilité espaces :** Matériels.
- **Données / persistance :** dictionnaire généré, hors sauvegarde.
- **Critères de conformité observables :** **Complet :** sondages C3/C6/C8/C9/C10 verts (`flutter test test/core/icons/`, 14/14 en C10) ; aucune marque nue ne résout ; non-régressions C10. **Incorrect :** association objet ≠ désignation ; terme éditorialisé à la main dans le fichier généré.
- **Références :** V4-09-C5…C10 ; `inventory_icon_dictionary.dart` (généré).
- **Statut décision :** Retenu — qualification **expert/ciblée**, pas une relecture humaine des 3 550 termes.
````

### 6.4 ICO-04 — Choix manuel et `icon_key` (nouveau)

````markdown
### ICO-04 — Choix manuel d'icône (`icon_key`)

- **Finalité :** Permettre de corriger l'icône automatique, avec exception persistante.
- **Besoin :** Garder la main sur les cas non reconnus.
- **Justification :** V2 M5-1 §2,6 ; V4-09 §3 (picker alimenté par `selectableKeys`) ; V3-06-I §8 ; `nodes.icon_key` (schéma 14 en V2).
- **Comportement attendu :** **sélecteur compact** `InventoryIconPickerSheet` ouvert depuis le **préfixe du champ Nom** de la fiche (création et modification, trois espaces matériels) ; toutes les clés sélectionnables du catalogue y figurent automatiquement ; entrée « **Automatique…** » qui **réinitialise** (`icon_key = null`) ; la clé manuelle **prime** sur toute résolution et n'est **jamais écrasée** (ni par un renommage, ni par un enrichissement lexical) ; création rapide : pas de `iconKey` (résolution auto), icône dynamique pendant la frappe ; `renameNode` ne touche pas `icon_key`. Cette capacité **remplace** la décision V2-00 « pas de sélecteur à la création ».
- **Conditions :** Fiche Bien/Stock/À acheter ouverte.
- **Règles et paramètres :** valeur = clé stable du catalogue ; clé inconnue/absente → résolution automatique ; seul `icon_key` est **sauvegardé** (pas le dictionnaire).
- **États :** manuel / automatique.
- **Exceptions :** choix manuel **jamais rejoué bout-en-bout sur appareil** dans M5-1 (réserve historique, implémenté).
- **Interactions :** ICO-01/02 ; FIC-01 ; SAU-02.
- **Applicabilité espaces :** Biens, Stock, À acheter (**C**) ; Actions : N/A (hérite de la cible).
- **Données / persistance :** `nodes.icon_key` (+ backup).
- **Critères de conformité observables :** **Complet :** choix manuel affiché et conservé après renommage et après restauration de sauvegarde ; « Automatique » rétablit la résolution. **Incorrect :** clé manuelle perdue au renommage.
- **Références :** `inventory_icon_picker_sheet.dart` ; `inventory_creation_screen.dart` ; M5-1 §2,6.
- **Statut décision :** Retenu.
````

### 6.5 ICO-05 — Rendu de l'icône de ligne (nouveau)

````markdown
### ICO-05 — Rendu du leading : glyphe, photo, taille et couleur

- **Finalité :** Définir ce qui occupe le créneau d'icône de la ligne.
- **Besoin :** Reconnaissance rapide sans augmenter la hauteur de ligne ni charger l'arbre.
- **Justification :** V3-F05 ; V4-09-C1 §1 ; V4-UX-02-C2 §3 ; UX-04.
- **Comportement attendu :** créneau **22×22** (`InventoryNodeLeading`) ; **photo principale** (si présente et fichier valide) **à la place** du glyphe, `Image.file` avec `cacheWidth/cacheHeight` adaptés au DPR, sans second fichier ; sans photo ou fichier invalide → glyphe résolu (ICO-01) ; la photo ne modifie **pas** la hauteur de ligne (`minRowHeight` 40) ; photos : WebP, côté long **320** px, qualité 80, EXIF retiré (V3-F06) ; sous-ligne Biens : icônes « image » / « document » (ARB-19) ; **couleur du glyphe = couleur de titre du rôle** (CHR-04) — la teinte applicative fixe `#1F4E4A` de V4-09-C1 est **abandonnée** ; glyphe de taille d'arbre ≈ 18–28 dp selon le rendu (police ou SVG) ; accessibilité : l'icône est décorative (le titre porte la sémantique).
- **Conditions :** Ligne d'arbre, champ rapide, fiches, sélecteurs.
- **Règles et paramètres :** 22×22 ; `minRowHeight` 40 ; couleur de rôle.
- **États :** photo / glyphe SVG / glyphe Material / générique.
- **Exceptions :** projection Actions : icône de la cible ; couleur `action` pour les feuilles d'action.
- **Interactions :** ICO-01 ; CHR-04 ; BIE-05 ; ARB-10/19.
- **Applicabilité espaces :** Biens (photo) ; Stock, À acheter (glyphe) ; Actions (cible).
- **Données / persistance :** lecture.
- **Critères de conformité observables :** **Complet :** photo miniature dans le créneau sans changer la hauteur ; couleur = titre. **Incorrect :** photo qui agrandit la ligne ; glyphe de teinte fixe ≠ titre.
- **Références :** `inventory_node_leading.dart` ; `inventory_glyph.dart` ; V3-F05/F06 ; V4-UX-02-C2.
- **Statut décision :** Retenu.
````

### 6.6 LIN-01, LIN-02, LIN-03, LIN-04

**Δ LIN-01 :** consigne que **résolution** et **affichage** utilisent deux pipelines indépendants (C3 : `includeDisplayOrthography:false`) ; règles d'`Orthography` (stems, DL-1 unique, protections, LRU 256, jamais de traduction). **Δ LIN-02 :** clé exacte, portée, parcours couverts, erreur, doublons historiques, renvoi OUV (E14). **LIN-03/04 :** nouveaux.

````markdown
### LIN-01 — Orthographe d'affichage et pipelines linguistiques

- **Finalité :** Lisibilité des titres sans altérer ce qui est stocké ; interprétation robuste pour l'iconographie.
- **Besoin :** Confort de lecture + reconnaissance malgré fautes/variantes, sans réécrire la base.
- **Justification :** V3-03-C ; V3-F07/F08 ; V4-09-C2/C3/C9/C10.
- **Comportement attendu :**
  1. **Stockage :** `nodes.name` = **texte saisi** (trim, vide refusé, ≤ 80 caractères) ; aucune forme corrigée n'est jamais écrite ; titres existants non réécrits ; la fiche de modification retrouve la saisie brute.
  2. **Trois pipelines distincts :** (a) `InventoryName.normalizeForStorage` (persistance) ; (b) **`TitleOrthography` — affichage seulement** (`inventoryDisplayName`) ; (c) **`TitleLinguistics` — interprétation** (icônes, unicité) — LIN-03. (b) ne nourrit **pas** (c) : la résolution d'icônes appelle `interpret(…, includeDisplayOrthography: false)` et est donc **indépendante de Hunspell**.
  3. **Orthographe d'affichage (b) :** correction **uniquement** si une seule graphie plausible (stems Hunspell fr/en/es embarqués) ; sinon **un seul** candidat à distance de Damerau-Levenshtein 1 ; en cas de doute, **mot conservé** ; protections (majuscules, chiffres, tirets techniques, mots < 4 lettres) ; typographie V3-02 après correction ; jamais de traduction ni de score inventé. La recherche interroge `nodes.name` **et** la forme affichée.
  4. **Protections de casse lexicales :** `Lampe` en début = contenu ; `Yamaha`/`DeWalt`/`USB-C` = secondaires/protégés ; camelCase et multi-mots (HomePod, Echo Dot) selon le lexique C10.
- **Conditions :** Affichage de tout titre ; résolution automatique d'icône.
- **Règles et paramètres :** plafond 80 ; stems hors ligne ; aucune dépendance réseau.
- **États :** —
- **Exceptions :** correction impossible → saisie affichée telle quelle.
- **Interactions :** ICO-01 ; LIN-02/03/04 ; REC-01 ; INV (titre).
- **Applicabilité espaces :** Tous.
- **Données / persistance :** `name` brut uniquement.
- **Critères de conformité observables :** **Complet :** « sac de campig MSR » stocké tel quel, affiché « Sac De Camping MSR », fiche : saisie brute ; la résolution d'icône ne change pas si le lexique d'orthographe est absent/chargé. **Incorrect :** normalisation destructive du stockage ; résolution dépendante de Hunspell.
- **Références :** `title_orthography.dart` ; `title_linguistics.dart` ; `testing.md` ; V3-03-C ; V4-09-C2/C3.
- **Statut décision :** Retenu.
````

````markdown
### LIN-02 — Unicité des noms de biens

- **Finalité :** Éviter les homonymes de biens matériels.
- **Besoin :** Clarté d'identité, notamment à l'association d'une action à un bien.
- **Justification :** V4-ACT-02 §3.6 ; V4-ACT-03.
- **Comportement attendu :**
  1. **Clé de comparaison :** `uniquenessKey(name) = TitleLinguistics.normalize(name)` (minuscules, repli d'accents, ponctuation/espaces assouplis) — **sans** interprétation, synonymes, abréviations productives ni similarité floue. Titre stocké inchangé.
  2. **Portée :** `item` et `item_container`, `space = goods`, **indépendamment de l'emplacement**. **Hors portée :** emplacements (**OUV-01**), Stock, À acheter, titres d'actions.
  3. **Parcours couverts :** création (fiche, création rapide, création indirecte depuis la fiche Action), renommage (fiche et renommage rapide), acquisition vers Biens, conversion emplacement → contenant et changement de nature (entrée dans le domaine d'unicité).
  4. **Refus :** création ou renommage **vers** une clé déjà prise par **un autre id actif** → `duplicateGoodsName` avec nœud et emplacement en conflit (présentation : nom + emplacement). **Doublons historiques tolérés** : aucun fusion/renommage automatique ; un nœud déjà du domaine peut **réenregistrer** sa propre clé.
  5. **Homonyme à la saisie (fiche Action, mode création) :** présenter nom + emplacement et permettre l'**association explicite** ; pour créer un autre bien, **qualifier** le nom.
  6. **Limite UX connue :** l'acquisition d'un besoin vers Biens est **refusée** tant qu'un homonyme existe ; le parcours d'association explicite hors fiche Action **n'existe pas** (ACT-03 §11) — candidat OUV (E14).
- **Conditions :** Biens (item/contenant).
- **Règles et paramètres :** plafond 80 ; clé = `normalize`.
- **États :** —
- **Exceptions :** emplacements non soumis (**OUV-01**) ; historiques conservés.
- **Interactions :** LIN-01/03 ; ACT-02/03 ; ACH-03 ; BIE-01/04.
- **Applicabilité espaces :** Biens.
- **Données / persistance :** vérification moteur (pas de colonne).
- **Critères de conformité observables :** **Complet :** création/renommage de « Piles » refusé si « piles » actif existe ; deux acquisitions du même libellé vers Biens : la seconde refusée ; un ancien doublon reste modifiable. **Incorrect :** fusion automatique ; similarité sémantique ; blocage d'un historique.
- **Références :** `inventory_name.dart` ; `inventory_engine.dart` ; contrats §3.6 ; ACT-03.
- **Statut décision :** Retenu — OUV-01 (emplacements) et E14 (acquisition vers homonyme) **ouverts**.
````

````markdown
### LIN-03 — Interprétation des titres (`TitleLinguistics`)

- **Finalité :** Normaliser et élargir un titre pour l'**appariement** lexical, sans jamais le modifier.
- **Besoin :** Reconnaître variantes, fautes, abréviations et morphologie légère FR/EN/ES.
- **Justification :** V4-09-C2 ; C3 §3.2 ; C9.
- **Comportement attendu :**
  1. **API :** `normalize` (accents, ponctuation, tirets, **élisions par apostrophe** `l'`/`d'`/`qu'`), `singularize` (morphologie légère : `eaux`, `ves`… ; pluriel `-s` seulement si longueur > 4), `interpret` → `TitleInterpretation` (`original` intact, `normalized`, `expandedNormalized`, `surfaceTokens`, `matchingTokens`, `protectedTokens`).
  2. **Rattrapage de fautes :** DL-1 **unique** contre les termes mono-mot du **lexique domaine** (pas d'orthographe d'affichage) ; **préfixe unique** (tête ≥ 4 caractères à complétion lexicale unique, ex. `rando` → `randonnee`) ; abréviations productives **minimales** (`ordi`, `tel`…). En cas de doute, jeton **inchangé**. Abréviations très ambiguës (`tele`) non forcées.
  3. **Protections :** majuscules/chiffres/tirets techniques (`DeWalt`, `USB-C`, `DCD791`) ; clitique `l` **jamais** avalé hors apostrophe (`45 L` conserve `l` → mesure).
  4. **Séparation stricte :** n'écrit rien en base ; indépendant de `TitleOrthography`.
- **Conditions :** Résolution d'icône ; clé d'unicité (`normalize` seul).
- **Règles et paramètres :** DL-1 = 1 ; préfixe ≥ 4 ; pluriel `-s` si > 4 ; clitiques restreints (`d`, `l`, `qu`).
- **États :** —
- **Exceptions :** fautes à distance > 1, abréviations ambiguës, lemmatisation profonde : **non traitées**.
- **Interactions :** ICO-01/03 ; LIN-01/02/04.
- **Applicabilité espaces :** Matériels (+ unicité Biens).
- **Données / persistance :** aucune.
- **Critères de conformité observables :** **Complet :** `ordi` → `ordinateur` ; `percuse` → `perceuse` ; `L'ordinateur portable` sans `l` ; `45 L` conserve `l` ; `USB-C` intact. **Incorrect :** correction non unique appliquée ; titre réécrit.
- **Références :** `title_linguistics.dart` ; V4-09-C2 §3-6 ; C3 §3.2.
- **Statut décision :** Retenu.
````

````markdown
### LIN-04 — Élection du concept principal (résolution sémantique)

- **Finalité :** Choisir **l'objet désigné** par un titre contenant plusieurs concepts.
- **Besoin :** « Sac de randonnée » désigne un sac, pas une randonnée ; une abstention vaut mieux qu'un faux positif.
- **Justification :** V4-09-C3 ; C6 ; C9 ; C10.
- **Comportement attendu :**
  1. **Rôles de jetons :** `content` · `complement` (après `de`/`of`) · `modifier` · `secondary` (marques/modèles) · `measure` (nombre + unité, forme `\d+`) · `stop` (stopwords FR/EN/ES légers, dont `the` — bloque `the → thé`).
  2. **Score d'une candidate :** `priority` de l'entrée + poids de correspondance (**80** expression / **10** jeton) + **40** si `preferredType` = type du nœud + pour une expression ou un terme multi-mot **60 + 25 × nb de mots** + bonus de tête nominale (**+35**, plus **3 × (8 − rang)** pour la précocité à gauche) ; **−45** pour un `complement`, **−55** pour un `modifier`/`secondary`. Tri par score puis ancre la plus à gauche.
  3. **Marque seule :** un jeton `secondary` n'est pas élu s'il existe un autre contenu/complément.
  4. **Abstention :** (a) coordination par **`ou`/`or`** de ≥ 2 concepts `content` de score ≥ 40 → aucune clé ; (b) meilleur score < 20 sans expression → aucune clé. (La conjonction **`et`** n'abstient **pas** — trop fréquente comme simple liaison.)
  5. **Mesures** (`45 L`) exclues de l'élection ; résultat « aucune clé » → glyphe générique du type (ICO-01).
  6. **Généralisation :** mécanismes par **classes** (position, complément, mesure, expression lexicalisée), jamais une table titre → icône.
- **Conditions :** Résolution automatique (aucun `icon_key` manuel).
- **Règles et paramètres :** poids ci-dessus [C] (code : `consider`, `_isCoordinatedAmbiguity`) ; sondages C3/C6/C8/C9/C10.
- **États :** clé élue / abstention.
- **Exceptions :** homonymes très courts, hyperonymes (`meat`) laissés au gagnant du dictionnaire ; contexte parent non exploité.
- **Interactions :** ICO-01/03 ; LIN-03.
- **Applicabilité espaces :** Matériels.
- **Données / persistance :** aucune.
- **Critères de conformité observables :** **Complet :** « Sac de randonnée 45 L » → `hiking_pack` ; « Téléphone ou ordinateur » → abstention ; « DeWalt » seul → générique ; « The box » ≠ thé. **Incorrect :** marque seule élue ; coordination `ou` résolue ; `l` de `45 L` avalé.
- **Références :** `inventory_icon_resolver.dart` ; V4-09-C3 §3.1, §6 ; `test/core/icons/`.
- **Statut décision :** Retenu — les poids numériques sont des **constantes d'implémentation** (Annexe A) ; la **norme** est la hiérarchie de priorités (objet > usage > complément > marque) et l'abstention.
````

### 6.7 MED-01 — mise à jour minimale

````markdown
### MED-01 — Correspondance titre ↔ icône

- **Finalité :** Icône automatique stable.
- **Besoin :** Reconnaissance rapide.
- **Justification :** V2 M5-1 ; V4-09 … C10.
- **Comportement attendu :** Résolution par la chaîne **ICO-01** ; interprétation **LIN-03** ; élection et abstention **LIN-04** ; associations gouvernées par **ICO-03** ; pas d'invention hors règles ; forçage manuel **ICO-04**.
- **Conditions :** Affichage ligne / fiche / champ rapide.
- **Règles et paramètres :** Voir ICO-01…04, LIN-03/04.
- **États :** résolue / abstention / défaut.
- **Exceptions :** `icon_key` manuel prioritaire.
- **Interactions :** ICO-01…05 ; LIN-01…04.
- **Applicabilité espaces :** Les quatre (projection Actions via nœuds).
- **Données / persistance :** `icon_key`.
- **Critères de conformité observables :** Même titre → même icône stable ; abstention documentée.
- **Références :** M5-1 ; V4-09 … C10.
- **Statut décision :** Retenu.
````

---

## 7. Matrice d'applicabilité — mises à jour suggérées

Légende du référentiel : **C** commun obligatoire · **A** commun adapté · **S** spécifique · **N** non applicable · **?** insuffisamment défini.

**7.1 Lignes à corriger dans la matrice courante**

| Mécanisme | Biens | Stock | À acheter | Actions | Motif |
|---|---|---|---|---|---|
| Swipe RTL objectifs | S | N | N | N | inchangé — mais précisé « 4 crans : Vendre · Donner · Réparer · Créer une action » (TAC-06) |
| Long drag | C | C | C | N | inchangé — mais ajouter « bandeau racine : emplacements » (TAC-03) |
| Triple create | A | A | A | S (sœur) | préciser « 3ᵉ tap emplacement Actions = reset » (TAC-04) |

**7.2 Lignes à ajouter**

| Mécanisme | Biens | Stock | À acheter | Actions | Remarque |
|---|---|---|---|---|---|
| Tap court : expansion **différée 350 ms** (contenants éligibles) | C | C | C | A (nœuds `canContain`/hôtes ; feuilles : N) | TAC-01 |
| Tap court : racine et « À classer » (immédiat) | C | C | C | A | TAC-01 |
| Appui moyen : déclenchement **pendant le maintien** | C | C | C | C | TAC-02 |
| Effet transitoire medium→drag (info ouverte puis fermée) | C | C | C | N | TAC-02/03 — **non arbitré (X2)** |
| Armement du scroll (180 ms) | C | C | C | N | TAC-03 |
| Zones de drop 28/72 % ; expansion au survol 650 ms ; auto-scroll | C | C | C | N | TAC-03 |
| Bandeau « Racine de l'inventaire » | C (emplacements) | C | C | N | TAC-03 |
| Balayage LTR — nombre de slots | 2 / 3 | 2 | 2 | S (feuilles : 3) | TAC-05 |
| Balayage — panneau (50 %, 44 dp) | C | C | C | A | TAC-13 |
| Retrait/suppression exclusivement au balayage | A | A | A | S | TAC-14 |
| Brouillon de création **protégé** (`draftNonEmpty`) | C | C | C | **divergent** (non câblé) | TAC-09 — X3 |
| Retour sur nom vide (quick) | silencieux | silencieux | silencieux | message `nameRequired` | TAC-10 — X12 |
| Balayage d'espace (barre inférieure) | C | C | C | C | TAC-15 |
| Détecteur de press | **dette** (Listener local) | idem | idem | `TreeRowPressDetector` | X13 — ne **pas** noter **S** |
| Harmonie (21) / composition 5 passes / chrome | C | C | C | C | CHR-01…03 |
| Rôle chromatique `action` | N | N | N | S | CHR-04 |
| Surface de zone (4 zones ; `goods`/`action` sans surface) | C | C | C | A (`nestBoost` paths) | CHR-02/04 |
| Icône : résolution auto + manuel + photo | C (+photo) | C | C | A (cible) | ICO-01/04/05 |
| Unicité des noms | S | N | N | N | LIN-02 |

---

## 8. Cartographie des relations — lignes à ajouter

| Origine | Destinataire | Déclencheur | Données | Effet | Persistance |
|---|---|---|---|---|---|
| Triple clic | Champ rapide | 3 taps ≤ 350 ms | ancre, type, placement | Ouvre le champ après l'ancre | UI → Engine à la validation |
| Champ rapide | Résolveur d'icône | frappe | texte brut, `NodeType` | Icône dynamique | — |
| Drop (nest) | Engine | dépôt | source, cible | `moveNode` (dernier rang) | DB |
| Drop (racine) | Engine | dépôt sur le bandeau | source (emplacement) | `moveNode(id, null)` → racine permanente | DB |
| `setHarmony` | Thème, arbre, miroir | choix | id | recompose chrome + surfaces + miroir | Drift + SharedPreferences |
| Fiche (choix manuel) | Résolveur | sélection | `icon_key` | prime sur l'auto | `nodes.icon_key` |
| Renommage | Résolveur / unicité | validation | nom brut | nouvelle icône auto (sauf manuel) ; contrôle LIN-02 | `nodes.name` |

---

## 9. Arbitrages restants (à ne pas trancher sans décision du propriétaire)

1. **X2** — effet transitoire « sous-ligne ouverte à 350 ms puis refermée au démarrage du drag » : conserver ou supprimer ?
2. **X3** — protection du brouillon de création sœur en **Actions** : corriger le code (synchroniser `draftNonEmpty`) ou limiter la norme à Biens/Stock/À acheter ?
3. **X12** — harmoniser le retour sur nom vide (silencieux vs message) ?
4. **TAC-01** — acceptabilité du différé de 350 ms (réserve V3-03-A-C2 §16, jamais exprimée) ; alternative « déclencheur distinct » jamais retenue.
5. **X15** — contrastes sous 4,5 de certaines paires (titre/maître Musicales ; dominante/accent Élégance) : palettes prescrites ; aucun changement sans mandat.
6. **E14 / LIN-02** — parcours d'association explicite d'un homonyme à l'acquisition (OUV candidat).
7. **Numérotation TAC-12…15** : collision avec les propositions des extraits parents (voir §4).

---

## 10. Annexe A (implémentation) — lignes à ajouter

| Attendu (norme) | Code constaté | Statut |
|---|---|---|
| Seuils 350/850/350, 56, 44 | `TreeGesturePolicy` + tests de valeur | Intégré |
| Slop 56 isolé du swipe | `MediaQuery` autour du seul `LongPressDraggable` ; `TreeSwipeRow` sans surcharge | Intégré |
| Annulation du tap > 56 dp | `TreeRowPressDetector` / `_TreeItemState` (`distance > dragTouchSlop`) | Intégré |
| Medium pendant le maintien | `Timer(mediumPress)` dans les deux détecteurs | Intégré |
| Deux détecteurs de press | `TreeRowPressDetector` (Actions, Zone B, cloche) vs `_TreeItemState` (Biens/Stock/À acheter) | **Divergence résiduelle non justifiée** (dette, X13) |
| Brouillon protégé | Biens/Stock/À acheter : `syncDraftFromText` ; Actions : jamais appelé | **Divergent** (X3) |
| Feedback nom vide | Biens : silencieux ; Actions : message | **Divergent** (X12) |
| Expansion différée 350 ms | `_onShortTap` (`Timer(tripleGap)`) — Biens/Stock/À acheter et Actions | Intégré |
| Zones de drop 0,28/0,72 | `resolveOrganizeDrop` | Intégré |
| Racine par `moveNode(id, null)` | moteur : `PermanentRoots.idFor(space)` | Intégré |
| Balayage d'espace 280 px/s, garde 28 dp, barre inférieure | `main_navigation_screen.dart` | Intégré |
| Poids du résolveur (80/10/40/60+25n/35/−45/−55) | `inventory_icon_resolver.dart` | Constantes d'implémentation (non normatives) |
| CHR : 21 harmonies, 16 champs chrome | `ChromaticHarmonies`, `HarmonyChromePalettes` ; dominante/accent/convergence = CHR-01 courant (0 écart) | Intégré |
| Aide intégrée « chevron » | `AppStrings.helpBrowseBody`, `helpMoveBody` (bandeau racine : existe) | **Obsolète** (X9) — hors mandat |
| Photo côté long 320 px | `GoodsPhotoStore.maxLongSide = 320` | Intégré ; BIE-05 courant cite 1280 (X16) |

## 11. Niveaux de preuve (règle 7.2) — ce que ce patch établit, et ce qu'il n'établit pas

| Affirmation | Niveau établi par ce travail |
|---|---|
| Valeurs des paramètres gestuels et des palettes | **Implémenté** (lecture du code) ; valeurs 350/850/350/56/44 aussi **testées** (valeur) par la suite existante ; **recalcul par script** des palettes et des contrastes |
| Comportements gestuels (séquences, drag, swipe) | **Implémenté** (lecture du code) ; **non compilé, non testé, non observé** dans ce mandat ; gestes ADB ≠ doigt (rapports sources) |
| Rendu chromatique | **Observé** par les rapports UX-01/02/03 sur Motorola (captures, mesures pixel) ; **non réobservé** ici ; **réception esthétique non déclarée** |
| Lexique/icônes | **Testé** par les rapports (`test/core/icons/` 14/14 en C10) ; non rejoué ici ; **réception visuelle non déclarée** |
| Aucun élément | **Réceptionné** par l'utilisateur |

Aucune vérification n'a été exécutée sur appareil, aucun build ni test n'a été lancé, le dépôt n'a pas été modifié.

*Fin du patch.*
