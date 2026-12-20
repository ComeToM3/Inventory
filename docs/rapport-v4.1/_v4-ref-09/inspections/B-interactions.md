# REF-09 · Lot B — Qualification par inspection de code : interactions arborescentes

**Nature :** qualification par **lecture de code seule** (aucun build, test, adb ni git modifiant ; aucun fichier du dépôt modifié).
**Date :** 17 décembre 2026 · dépôt `c:\Users\ComeToM3\Dev\Inventory` (arbre de travail non commité : seuls des documents sont modifiés/non suivis ; `lib/` non modifié d'après `git status`).
**Référence normative :** `Inventory-Referentiel-Fonctionnel-Permanent.md` (en-tête, §4 TAC-01..10/12..15, TAC-11, ACT-04..07, IDN-04, MSG-01, NAV-01..03, §21, annexe A) ; `Inventory-UX-Principles.md` §2 bis / §2 ter.
**Niveau de preuve maximal atteint :** « implémentation présente » et « chaîne d'exécution examinée » (fonctionnalité intégrée, par lecture). **Aucun** comportement observé, aucune qualification sur appareil, aucune réception. Les seuils temporels et spatiaux ne sont vérifiés que comme **valeurs et câblage**, pas comme ressenti tactile.

## Abréviations des fichiers

| Code | Fichier |
|---|---|
| ITS | `lib/app/inventory_tree_screen.dart` (Biens / Stock / À acheter) |
| ATS | `lib/app/actions/actions_tree_screen.dart` |
| TIC | `lib/app/tree/tree_interaction_coordinator.dart` |
| TIS | `lib/app/tree/tree_interaction_session.dart` |
| TGP | `lib/app/tree/tree_gesture_policy.dart` |
| TRP | `lib/app/tree/tree_row_press.dart` |
| TSR | `lib/app/tree/tree_swipe_row.dart` |
| TTC | `lib/app/tree/tree_trailing_controls.dart` |
| MNS | `lib/app/main_navigation_screen.dart` |
| ICR | `lib/app/inventory_compact_roulette.dart` |
| RIET | `lib/app/reminders/reminder_interval_edit_trailing.dart` |
| ACS | `lib/app/actions/action_creation_screen.dart` |
| ICS | `lib/app/inventory_creation_screen.dart` |
| ITC | `lib/app/inventory_tree_controller.dart` |

Espaces : **B** Biens · **S** Stock · **A** À acheter · **Act** Actions.

Classifications : AC = Acquis conforme (code) · II = Insuffisance d'implémentation · DI = Défaut d'intégration/accessibilité · DC = Défaut de convergence · DJ = Différence justifiée · EA = Évolution approuvée à réaliser · RP = Disposition remplacée/non applicable · CD = Contradiction documentaire · AO = Arbitrage ouvert · NQ = Non qualifié.

---

## TAC-01 — Tap court

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-01.1 définition | Tap = relâché < 350 ms, déplacement ≤ 56 dp, traité au relâchement par `Listener`. | B/S/A : `Listener` opaque ; mouvement > 56 dp annule (`_pressStartedAt = null`) ; au relâchement `held < 850` → `onRowPress(held)` ; ≥ 350 déjà traité par le timer. Act : `TreeRowPressDetector` même règle (`_cancelled`). | B S A Act | ITS:2249-2309 (appelant `_TreeItem.build` → `widget.onRowPress` → ITS:1647 `_onRowPress`) ; TRP:78-115 (appelant ATS:1056, ATS:1350) ; TGP:11-18 | AC | Deux implémentations de la même règle (X13, voir Mutualisation). |
| TAC-01.3 différé contenant éligible | Bascule différée de 350 ms ; 2ᵉ tap l'annule. | `_onShortTap` : éligible + `canContain` → `setPendingNav` + `Timer(tripleGap)` → `_toggleChildren` si `tapCount == 1` ; 2ᵉ tap → `_cancelPendingNav`. | B S A | ITS:1282-1313 ; TIC:401-442 | AC | Délai non ressenti (appareil). |
| TAC-01.4 racine / « À classer » | Bascule immédiate. | `!_quickEligible` (protégé ou sans parent) → `_runNavigationTap` → `_toggleChildren` immédiat. | B S A | ITS:863-873, 1284-1287, 1315-1319 | AC | — |
| TAC-01.5-6 bien simple, double tap | Aucun effet propre ; deux taps = rien. | Bien simple : pas de timer, seul le compteur avance ; 2 taps : compteur à 2, bascule annulée, expiration. | B S A | ITS:1295-1313 | AC | — |
| TAC-01.7 Actions | Contenant ou hôte d'actions : bascule différée sous ancrage Y ; segment de chemin : révélation ; feuille : séquence seule. | `canContain || hasExpandableContent` → `Timer(tripleGap)` → `toggleExpanded` sous `_rowAnchor.runKeeping` ; segment → `_revealPathNode` ; feuille → compteur. | Act | ATS:281-320 (appelant ATS:173-187 ← ATS:694) ; ATS:1188-1190 → ATS:130-137 ; ATS:202-234 | AC | La racine Actions est aussi différée (conforme au texte §7, sans bénéfice puisque le 3ᵉ tap sur branche ne crée rien). |
| TAC-01.8a fermer puis agir (B/S/A, feuille Act) | Un balayage ouvert est fermé et le tap traité. | `_onRowPress` : `_closeSwipe()` puis traitement ; `_onActionPress` idem. | B S A Act (feuilles) | ITS:1254-1259 ; ATS:205-207 | AC | — |
| TAC-01.8b fermer puis agir (branche Act) | Idem sur toute ligne. | `_onBranchPress` → `_onShortTap` **sans** `closeSwipe` : le panneau d'une feuille reste ouvert. | Act (branches) | ATS:173-187 vs ATS:205-207 | DC | Divergence D9. |
| TAC-01.8c refus de replier le parent d'un brouillon | Le parent direct d'un brouillon non vide ne se replie pas ; champ vide fermé. | Garde `_quickDraft && _quickParentId == node.id && expanded` → retour ; champ vide fermé avant repli. | B S A | ITS:1228-1250 | AC | — |
| TAC-01.8d repli d'un ancêtre | Le brouillon ne doit pas être fermé implicitement (TAC-04 §9). | Le repli d'un **grand-parent** n'est pas gardé ; le champ n'est plus rendu (ancre absente des entrées visibles) mais la session reste ouverte avec texte. | B S A | ITS:1228-1235 ; rendu ITS:1569-1571 ; ITC:233-236 | II | Hypothèse (chaîne lue, non observée) — divergence D5. |
| TAC-01 réserve 350 ms | Acceptabilité du différé. | Non exprimée par l'utilisateur. | B S A Act | — | AO | OUV-04-bis / V3-03-A-C2 §16. |

## TAC-02 — Appui moyen

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-02.1 pendant le maintien (X1) | Timer 350 ms armé au pointer-down, bascule avant relâchement. | B/S/A : `Timer(_gestureMediumPress)` → `onRowPress(mediumPress)` ; relâchement ignoré si déjà tiré. Act : `onMediumHold` du détecteur partagé. | B S A Act | ITS:2260-2269, 2295 ; TRP:59-68, 110 ; ATS:695, 766-769 | AC | X1 vérifié : norme = code. |
| TAC-02.2 fenêtre [350 ; 850[ | Relâchement ≥ 850 sans drag ignoré. | `held >= longPress → return` dans les deux détecteurs. | B S A Act | ITS:2298 ; TRP:112 ; ATS:174, 203 | AC | — |
| TAC-02.3 portée et crayon | Tous types ; sous-ligne même vide ; crayon toujours monté. | B/S/A : `_toggleInfo` sans condition de contenu ; crayon `onEdit` toujours non nul. | B S A Act (feuilles) | ITS:1260-1269, 2811-2878 ; ATS:795-810 | AC | — |
| TAC-02.3b branches Actions | Crayon toujours monté. | Sous-ligne de branche sans crayon, Zone C réservée vide. | Act (branches) | ATS:1524-1579 | DJ | ACT-07 / annexe A « documenté ». |
| TAC-02.4a exclusivité (création) | Ferme balayage, valorisation, rappel, champ vide ; refusée si brouillon de création non vide. | `syncDraftFromText` puis `if (_quickDraft) return` ; `toggleInfo` ferme swipe/valuation/reminder/quick ; `resetTapSequence`. | B S A | ITS:1264-1268 ; TIC:127-142 | AC | — |
| TAC-02.4b exclusivité (renommage) | Un renommage en cours est **fermé** par l'appui moyen. | `_quickDraft` = `quickOpen && draftNonEmpty` inclut le renommage (prérempli, `draftNonEmpty: true`) → appui moyen **refusé** silencieusement. | B S A | ITS:217, 1266 ; TIC:276 | II | Divergence D7. |
| TAC-02.4c exclusivité (Actions) | Brouillon de création non vide : refus, brouillon conservé. | Feuille : `if (quickCreateOpen) _closeQuick()` inconditionnel ; branche : fermeture si `!draftNonEmpty`, toujours vrai (jamais synchronisé). | Act | ATS:190-200, 161-171 | DC | X3 confirmé — D1. |
| TAC-02.5 ancrage | Ligne tenue immobile. | `_runKeepingRowY` / `_rowAnchor.runKeeping`. | B S A Act | ITS:286-292 ; ATS:166-170, 195-199 | AC | Géométrie non observée. |
| TAC-02.6 fermetures automatiques | Re-medium, premier tap ailleurs, autre sous-ligne, création, balayage, drag, scroll, changement d'espace. | `clearInfoUnlessInTripleSequence`, `openQuickCreate`, `beginSwipe`, `onDragStarted` effacent `infoOpenId` ; `UserScrollNotification` ferme ; `clearTransientUi` au changement d'espace. | B S A Act | ITS:1274-1278, 1806-1822 ; ATS:828-838 ; TIC:172-179, 183-203, 236-258, 358-374 ; MNS:666-670, 682-686 | AC | — |
| TAC-02.7 effet transitoire (X2) | Non arbitré. | Ouverture à 350 ms puis `onDragStarted` → `clearedInfo()` à 850 ms. | B S A | ITS:2260-2269, 2468 → ITS:389-411 → TIC:358-374 | AO | X2 vérifié dans le code. |
| TAC-02.8 hors détecteur | `+` : pas de sous-ligne ; Zone B : valorisation. | `+` et Zone B hors du `Listener` de ligne (frères du `draggable` dans la `Row`). | B S A | ITS:2522, 2536-2713, 2959-2999 | AC | — |
| TAC-02.9 accessibilité | `excludeSemantics`, pas de Tooltip. | `Semantics(excludeSemantics: true)` sur la ligne ; aucun Tooltip. | B S A Act | ITS:2238-2247 ; ATS:1049-1056, 1346-1350 | AC | Bulles OEM non observées. |

## TAC-03 — Appui long + déplacement

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-03.1 armement 180 ms | Verrou de défilement après 180 ms, levé au relâchement. | `Listener` de liste → `_armPressForDrag` → `Timer(scrollArmDelay)` → `setPressArmed(true)` ; `lockScroll` → `NeverScrollableScrollPhysics`. | B S A | ITS:1795-1803, 330-345, 1785-1828 | AC | Arme aussi hors ligne et sur nœuds protégés (conflit C2). |
| TAC-03.2 démarrage | 850 ms, `maxSimultaneousDrags` 1, haptique, aucun feedback, source à 35 %, cible `nest` mintSoft + 2 dp. | Conforme. | B S A | ITS:2461-2489, 2428 | AC | — |
| TAC-03.3 isolation du slop | 56 dp seulement autour du draggable. | `MediaQuery(touchSlop: max(56, plateforme))` enveloppe le seul `LongPressDraggable` ; `TreeSwipeRow` est **au-dessus**, slop ambiant. | B S A | ITS:2449-2460, 2795-2806 | AC | — |
| TAC-03.4-5 conditions et engagement | Nœud non protégé, pas `moving`, pas de brouillon non vide ; ferme info/swipe/valuation/quick vide. | `canDrag` + `allowDrag: _ix.canStartDrag` ; `_onDragStarted` re-vérifie, ferme quick vide/renommage, `onDragStarted` efface info/swipe/valuation. | B S A | ITS:1639, 2444-2448, 389-411 ; TIC:343-374 | AC | — |
| TAC-03.6-8 cible, survol, auto-scroll | Ratios 0,28/0,72 ; anti-cycle ; survol 650 ms ; ±28 dp / 80 ms à < 56 dp. | `resolveOrganizeDrop` conforme ; `_scheduleExpand` 650 ms ; `Timer.periodic(80 ms)` `jumpTo` borné. | B S A | ITC:305-330 ; ITS:2123-2135, 744-778, 702-742 | AC | `canAcceptDrop` (anti-cycle, BIE-08) non relu en détail. |
| TAC-03.9-10 bandeau racine, dépôt, erreurs | Racine → `moveNode(id, null)` ; nest/before/after ; erreurs dédiées ; aucune confirmation. | `_RootDropTarget` → `_commitMove(dragged, null)` ; `_applyOrganizeDrop` ; messages par code. | B S A | ITS:1903-1924, 780-859 | AC | Résolution `null` → racine permanente : moteur non examiné. |
| TAC-03 Actions = N | Aucun draggable, aucun `pressArmed`. | Ni `LongPressDraggable` ni armement dans ATS ; verrou seulement `rowSwipeActive`. | Act | ATS:151-153, 816, 1045-1048 | AC | — |
| TAC-03 qualification tactile | Drag effectif sous le doigt. | — | B S A | — | NQ | Timing et arène gestuelle à qualifier sur appareil. |

## TAC-04 — Triple clic

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-04.1 séquence et réinitialisation | 3 taps même ligne, intervalles ≤ 350 ms ; reset par autre ligne, medium, drag, balayage, champ, espace, expiration. | `sameTapTarget` / `incrementTap` / `resetTapSequence` appelés par `toggleInfo`, `openQuick*`, `closeQuick`, `_onDragStarted`, `_onSwipeDragStart` ; changement d'espace via `clearTransientUi` (ne remet pas le compteur, expiration naturelle). | B S A Act | TIC:401-442, 138, 246, 268, 284 ; ITS:403, 440 | AC | — |
| TAC-04.3 éligibilité | Non protégé, avec parent ; pas de bien simple sous la racine Biens. | `_quickEligible` conforme ; `_onTripleTap` re-garde. | B S A | ITS:863-873, 1322-1332 | AC | — |
| TAC-04.4 effet | Frère du même type, juste après l'ancre ou sa sous-arborescence visible ; rien de copié. | `openQuickCreate(type: node.type, afterAnchor)` ; rendu après la dernière entrée de la sous-arborescence ; `createNodeAt` + `placeSiblingAfter` ; valeurs par défaut du type. | B S A | ITS:1322-1332, 1564-1593, 1134-1214 | AC | — |
| TAC-04.5 valeurs initiales | Quantité 1 (hors Stock), objectif Aucun, 0 $ (Biens), `awaitingSheetConsultation`. | Conforme. | B S A | ITS:1151-1162 | AC | — |
| TAC-04.6 Actions | Sœur sur feuille ; reset sur nœud matériel. | Feuille : `_openSisterQuickCreate` (cible identique) ; branche : `tapCount >= 3 → reset`. | Act | ATS:218-255, 314-319 | AC | — |
| TAC-04.7a champ natif (B/S/A) | Ligne identique aux frères, icône dynamique, roulette Biens seulement, 34 dp. | `_QuickAddRow` : gouttière, `InventoryGlyph.forName(controller.text)`, roulette si Biens + item, hauteur 34. | B S A | ITS:3003-3186 | AC | — |
| TAC-04.7b champ sœur (Actions) | Même ligne native. | Widget distinct `_ActionsSisterCreateRow` : × et ✓ (deux colonnes), icône statique. | Act | ATS:1662-1767 | DC | D3. |
| TAC-04.8 cycle unique | Validation → un élément → champ et clavier fermés ; ancre Y conservée. | B/S/A : `_closeQuickAdd` sous `_runKeepingRowY`. Act : `setState(_closeQuick)` sans ancrage. | B S A Act | ITS:1194-1197 ; ATS:381 | AC | Ancre Y Actions non garantie par le code (non observée). |
| TAC-04.9a protections (B/S/A) | Brouillon non vide conservé par medium, autre création, repli du parent, balayage, drag. | Gardes `_quickDraft`, `quickDraftBlocks`, `beginSwipe` conservant le brouillon. | B S A | ITS:904, 1231-1235, 1266, 431-442 ; TIC:183-203, 343-348 | AC | Réserves D5 (ancêtre) et D6 (valorisation). |
| TAC-04.9b protections vs valorisation | Matrice TAC-09 : la valorisation « ferme quick » ; §4 : un brouillon non vide n'est **jamais** fermé implicitement. | `openValuation` → `clearedQuick()` sans garde ; texte laissé dans le contrôleur puis effacé à la création suivante. | B S A (Biens seul a Zone B éditable) | TIC:302-319 ; ITS:1028-1044, 906 | CD | D6. |
| TAC-04.9c protections (Actions) | Idem. | Aucune protection effective. | Act | voir D1 | DC | X3. |

## TAC-05 — Balayage LTR

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-05.1 détection | `onHorizontalDrag*`, slop plateforme, offset borné. | Conforme ; bornes `[-trailing ; leading]` (B/S/A), `[0 ; 3×44]` (Act). | B S A Act | TSR:103-115 ; ITS:444-452 ; ATS:539-545 | AC | — |
| TAC-05.2 présentation | Overlay à gauche, chipFill, slots 44, icône 20, ligne immobile. | `Positioned` + `ClipRect` + `OverflowBox` ; enfant non translaté. | B S A Act | TSR:55-131 | AC | — |
| TAC-05.3 engagement | ≥ 50 % → ouvert ; sinon fermé ; exécution au seul tap. | Seuil `>=` (B/S/A) / `>` (Act) ; actions sur `InkWell.onTap`. | B S A Act | ITS:454-466 ; ATS:547-555 ; TSR:156-158 | AC | Écart `>=`/`>` sans effet pratique. |
| TAC-05.4-5 matrice B/S/A | Biens emplacement 2, item/contenant 3 ; Stock 2 ; À acheter 2 ; protégés 0 ; jamais de slot Rappel. | `leadingSwipeCount` ; `reminderEligible = false` ; liste construite Renommer · [Retirer] · Supprimer. | B S A | TGP:36-53 ; ITS:2724-2748, 1606 | AC | — |
| TAC-05.6 Actions | Feuilles : Renommer · Supprimer · Activer (7 j, sans effet si actif) ; pas de branches. | Conforme ; `initialIntervalDays = 7` ; retour si déjà actif. | Act | ATS:1491-1519, 257-279 ; `reminder_models.dart`:120 | AC | — |
| TAC-05.6b libellés Actions | Renommer ; Supprimer distinct de Retirer (TAC-14). | Slot Renommer étiqueté « Modifier » ; dialogue de suppression titré « Retirer cette action ? ». | Act | ATS:1496 ; ATS:463 ; `app_strings.dart`:56, 488 | DC | D13 (mineure). |
| TAC-05.7 Renommer (B/S/A) | Champ prérempli du nom brut → `renameNode`. | `_openQuickRename` (`node.name`) ; ligne remplacée par `_QuickAddRow(rename)`. | B S A | ITS:968-978, 1607-1627 | AC | — |
| TAC-05.8 unicité et fermetures | Un seul panneau ; fermé par tap, scroll, autre geste, sous-ligne, création, valorisation, espace. | `swipeNodeId` unique ; fermetures via coordinateur et `UserScrollNotification`/`ScrollUpdateNotification`. | B S A Act | TIC:183-225 ; ITS:1806-1822 ; ATS:828-838 | AC | Exception : tap sur branche Actions (D9). |
| TAC-05.9 verrous | Scroll gelé pendant balayage ; `pointerOnSwipeable` synchrone ; balayage d'espace bloqué. | Conforme. | B S A Act | ITS:417-429, 1786 ; ATS:515-526, 816 ; TIS:83-84 | AC | — |
| TAC-05.10a brouillon (B/S/A) | Non vide conservé ; vide ou renommage fermé. | `_onSwipeDragStart` + `beginSwipe`. | B S A | ITS:431-442 ; TIC:183-203 | AC | — |
| TAC-05.10b brouillon (Actions) | Idem. | `quickCreateOpen && !draftNonEmpty` toujours vrai → brouillon non vide fermé. | Act | ATS:528-537 | DC | D1. |

## TAC-06 — Balayage RTL

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-06.2 Biens item/contenant | 4 slots Vendre · Donner · Réparer · Créer une action ; courant signalé ; pas d'Aucun. | Conforme ; `selected: node.objective == objective` ; retoucher l'objectif actif ne le retire pas. | B | ITS:2750-2781, 468-491 ; TGP:56-61 | AC | — |
| TAC-06.2b Créer une action | Ouvre la fiche Action préassociée sans changer l'objectif. | `closeSwipe` + `onCreateAction` → `_startActionCreationForGoods(fixedTarget)`. | B | ITS:1680-1688 ; MNS:698-736 | AC | — |
| TAC-06.3 effets des objectifs | `updateItemObjective` ; actions `objective_*` mises à jour en place. | UI appelle `updateItemObjective` ; synchronisation côté moteur non relue ici. | B | ITS:468-491 | AC | Synchronisation BIE-03 hors périmètre de ce lot. |
| TAC-06.4 À acheter | Acheter (écran d'acquisition) · Abandonner (confirmation). | `_acquireFromSwipe` → `PurchaseAcquireScreen` (repli fiche si contrôleurs absents) ; `_abandonFromSwipe` avec dialogue. | A | ITS:2782-2793, 646-700 | AC | — |
| TAC-06.5-6 zéro slot ailleurs | Stock, emplacements, racines, Actions : 0. | `trailingSwipeCount` ; Actions `trailing: const []`. | S, emplacements, Act | TGP:56-61 ; ATS:1511 | AC | — |

## TAC-07 — Trailing `N🔔`

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-07.1 tap → roulette | Rappel actif : ✓ · roulette 1..90 · × ; brouillon jusqu'à ✓ ; × sans mutation. | `onReminderTrailingTap` → `_startReminderIntervalEdit` → `ReminderIntervalEditTrailing` ; commit `setReminderInterval` seulement si changé. | Act | ATS:787-793, 402-436, 1450-1459 ; RIET:44-112 | AC | — |
| TAC-07.2 cloche | Même éditeur depuis la liste de la cloche. | `ReminderIntervalEditTrailing` réutilisé ; `cancelPendingEdit` à la fermeture. | cloche | `bell_reminders_sheet.dart`:75-82, 236, 695 ; MNS:283-295 | AC | — |
| TAC-07.3 absence de N🔔 | Pas de N🔔 si absent/désactivé. | `activeReminder = reminder.enabled ? reminder : null`. | Act | ATS:729-733 | AC | — |
| TAC-07.4 cycle prédéfini | Remplacé ; ne pas réintroduire. | `cycleReminderInterval` / `quickCycleDays` sans appelant d'interface. | — | `inventory_engine.dart`:2874 ; `reminder_models.dart`:131 | RP | Code mort (dette). |
| TAC-07.5 résidus | Libellé a11y « Parcourir la fréquence » obsolète. | Toujours émis ; docstring « Tap cycles presets ». | Act, cloche | `app_strings.dart`:47, 54 ; TTC:74-77, 96-99 | II | D14 (mineure, déjà consignée dans la norme). |
| TAC-07.6 interaction brouillon | Éditeur de rappel exclusif avec info/swipe/valuation (pas avec le brouillon). | `_startReminderIntervalEdit` → `_ix.closeQuick()` inconditionnel. | Act | ATS:402-404 | DC | D1. |

## TAC-08 — Valorisation Zone B / niveau Stock

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-08.1 finance medium | Appui moyen sur $ → édition ✓/×. | `_ValuationValuePress(onMediumHold: onValuationTap)` via `TreeRowPressDetector`. | B | ITS:2662-2681, 2959-2999 | AC | — |
| TAC-08.1b finance tap | TAC-08 : « appui moyen » ; TAC-09 matrice : « tap/medium Zone B ». | Le **tap** ouvre aussi l'édition (`onTap: onValuationTap`). | B | ITS:2667-2668 | CD | D11. |
| TAC-08.2 cœurs | Tap = cycle persisté 1→5→1 ; medium = brouillon ✓/×. | `onTap: onCycleSentimental` → `updateItemValuation(cycled)` ; `onMediumHold: onValuationTap` ; tap en édition = cycle brouillon. | B | ITS:2645-2661, 1386-1401, 2567-2592 | AC | — |
| TAC-08.3 Stock | Tap cycle de niveau. | `TreeTrailingButton(onCycleStockLevel)` → `cycleStockLevel`. | S | ITS:2629-2644, 1373-1384 | AC | — |
| TAC-08.4 ✓ de valorisation | ✓ tappable sur toute sa surface (règle V4-16). | ✓ positionné `left: -actionColumnWidth` **hors** des bornes du `SizedBox`/`Stack` hôte : non atteignable par le hit-test Flutter ; le tap tombe sur le corps de ligne. | B | ITS:2536-2556 ; motif identique corrigé pour le rappel (rapport V4-16 §2) | II | D2 (cause démontrée par lecture ; non observée). |

## TAC-09 — Session d'interaction

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-09.1 coordinateur unique | `TreeInteractionCoordinator` sans règle Engine, même sous-système pour les quatre espaces. | Même classe, une instance par écran (3 `InventoryTreeScreen` + 1 `ActionsTreeScreen`) ; aucune commande Engine. | B S A Act | TIC:13-17 ; ITS:151 ; ATS:51 | AC | — |
| TAC-09.3 matrice (B/S/A) | Transitions info / quick / renommage / balayage / drag / valorisation / scroll. | Conforme hors D6 et D7. | B S A | TIC:83-374 ; ITS:1254-1313, 1806-1822 | AC | — |
| TAC-09.3b `clearTransientUi` au tap dans le vide | Tap dans le vide → ferme info, swipe, rappel, quick vide. | Seuls appelants : changement d'espace (MNS:667-669, 683-685) et `openDetailForAction` (ATS:324). Aucun détecteur de tap dans le vide. | B S A Act | ITS:295-303 ; ATS:117-128 | II | D8. |
| TAC-09.4a protection des brouillons (B/S/A) | Jamais fermé implicitement. | Effective via `syncDraftFromText` (listener du champ). | B S A | ITS:231, 250-252 ; TIC:71-76 | AC | Réserves D5, D6. |
| TAC-09.4b protection (Actions) | Idem. | `ActionsTreeScreen` n'appelle jamais `syncDraftFromText` ; nombreuses fermetures inconditionnelles. | Act | voir D1 | DC | X3 confirmé et étendu. |
| TAC-09.5 fermer puis agir | Le balayage ouvert ne consomme pas le geste suivant. | Conforme (sauf branche Actions, D9). | B S A Act | ITS:1256-1259 ; ATS:205-207 | AC | — |
| TAC-09.6 balayage d'espace | `blocksSpaceSwipe` = drag/armement, balayage actif, panneau ouvert, pointeur balayable. | Conforme ; B/S/A ajoute `_dragging != null`. | B S A Act | TIS:83-84 ; ITS:213 ; ATS:109 ; MNS:820-823 | AC | — |
| TAC-09.7 géométrie | `holdTreeAnchor` si quick, info, valuation, rappel, drag, clavier. | Conforme. | B S A Act | TIC:59-67 ; ITS:221-223, 1843 ; ATS:111-113, 853 | AC | — |
| TAC-09.8 pas de Tooltip | `Semantics` seulement. | Aucun `Tooltip` dans les arbres (`_ValuationEditButton.tooltip` = libellé sémantique). | B S A Act | ITS:2929-2951 ; TTC:7-49 | AC | FAB hors arbre : voir MSG-01. |

## TAC-10 — Validation / annulation inline

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-10.1 création/renommage (B/S/A) | « Terminé » valide ; pas de ✓ ; croix en Zone C ; ≤ 80. | `textInputAction.done`, `onSubmitted` ; croix `finishEntry` ; `maxLength`. | B S A | ITS:3099-3133, 3167-3180 | AC | — |
| TAC-10.2 anti-doublon (B/S/A) | Verrou synchrone avant async ; `onEditingComplete` neutralisé. | `_quickSaving = true` (setter synchrone vers le coordinateur) avant `await` ; `onEditingComplete: () {}` ; champ désactivé. | B S A | ITS:1144-1146, 990, 3131 | AC | — |
| TAC-10.2b anti-doublon (Actions) | Idem. | `setQuickSaving(true)` avant `await` ; `onEditingComplete` par défaut (action `done` → perte de focus, pas de `nextFocus`). | Act | ATS:359-391, 1712-1733 | AC | Neutralisation non explicite ; effet déduit du comportement Flutter par défaut. |
| TAC-10.3 nom vide | B/S/A silencieux ; Actions message (écart X12). | Conforme à la description, écart maintenu. | B S A Act | ITS:1142-1143, 983-984 ; ATS:364-367 | DC | D15 (consigné X12). |
| TAC-10.4 succès | Un élément ; champ et clavier fermés ; pas de snackbar. | Conforme. | B S A Act | ITS:1193-1197 ; ATS:381 | AC | — |
| TAC-10.5a échec (B/S/A, sœur Act) | Texte restauré, champ ouvert, message. | B/S/A : texte réinjecté ; Act création : contrôleur intact, `setQuickSaving(false)`. | B S A Act | ITS:1198-1213 ; ATS:383-391 | AC | — |
| TAC-10.5b échec (renommage Actions) | Texte restauré, champ ouvert. | `_commitRename` ferme le champ et vide le texte **avant** `renameAction` ; en échec : message seul, saisie perdue. | Act | ATS:438-448 | II | D4. |
| TAC-10.6 renommage inchangé | Fermeture sans écriture. | B/S/A conforme ; Act appelle toujours `renameAction`. | B S A Act | ITS:985-989 ; ATS:438-443 | II | D4 (hypothèse : no-op éventuel du moteur non vérifié). |
| TAC-10.7a ✓/× rappel (Actions) | ✓ dans le hit-test ; × en Zone C. | `ReminderIntervalEditTrailing` : ✓ · roulette · × disposés dans la largeur réservée. | Act, cloche | RIET:36-112 | AC | — |
| TAC-10.7b ✓/× valorisation | Idem. | ✓ hors hit-test. | B | ITS:2542-2556 | II | D2. |
| TAC-10.8 ✓ dans les lignes de saisie Actions | Pas de ✓ dans la ligne de création/renommage rapide. | Ligne sœur et renommage Actions portent ✓ + × (deux colonnes). | Act | ATS:1423-1449, 1736-1761 | DC | D3. |

## TAC-11 — Création rapide inline

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-11.1 frère même type, racine exclue | — | Conforme (voir TAC-04.3/4.4). | B S A | ITS:863-873, 1322-1332 | AC | — |
| TAC-11.2 Actions sœur, pas de roulette de biens | — | Conforme. | Act | ATS:236-255 | AC | — |
| TAC-11.3 cycle unique | — | Conforme. | B S A Act | ITS:1194-1197 ; ATS:381 | AC | — |
| TAC-11.4a ligne native, placement (B/S/A) | — | Conforme. | B S A | ITS:1564-1593, 3003-3186 | AC | — |
| TAC-11.4b ligne native (Actions) | — | Widget distinct, ✓ supplémentaire. | Act | ATS:1662-1767 | DC | D3. |
| TAC-11.5 roulette financière Biens seulement | — | `_showFinancialRoulette` = Biens + item, hors renommage. | B | ITS:3041-3042 | AC | — |
| TAC-11.6a brouillon protégé (B/S/A) | — | Conforme (réserves D5, D6). | B S A | voir TAC-09.4a | AC | — |
| TAC-11.6b brouillon protégé (Actions) | — | Non protégé. | Act | voir D1 | DC | X3. |
| TAC-11.7 indicateur, `+` enfant → fiche | — | `awaitingSheetConsultation: true` (B/S/A et Act) ; `+` → `_startCreation(initialParent)`. | B S A Act | ITS:1161, 2699-2709 ; ATS:379 ; MNS:841-843, 538-600 | AC | — |

## TAC-12 — Seuils et isolation du touchSlop

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-12.1 seuil unique 56 dp | Un seul seuil d'annulation du tap. | Les deux détecteurs utilisent `dragTouchSlop` ; aucun 18 px résiduel. | B S A Act | ITS:2279 ; TRP:94 ; ITS:47 | AC | — |
| TAC-12.2 isolation | 56 dp sur le draggable seulement ; balayage et roulette au slop plateforme. | Conforme ; la roulette force `kTouchSlop` (constante) plutôt que le réglage appareil. | B S A Act | ITS:2449-2460 ; ICR:235-244 ; RIET:76-84 ; ATS:1483-1490 | AC | Nuance constante / réglage appareil. |
| TAC-12.3 durées regroupées | 350 / 850 / 350 dans `TreeGesturePolicy`. | Alias de module vers la politique, aucune valeur locale. | B S A Act | TGP:11-24 ; ITS:40-48 | AC | — |
| TAC-12.4 gestes combinés | Qualification de toute modification sur gestes combinés. | — | — | — | NQ | Conflit C3 (tap + balayage/scroll sous 56 dp) à observer sur appareil. |

## TAC-13 — Panneau de balayage

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-13.1 composant unique | `TreeSwipeRow` unique, overlay, ligne transparente. | Seul widget de balayage ; fond transparent. | B S A Act | TSR:24-133 (appelants ITS:2795, ATS:1491) | AC | — |
| TAC-13.2 engagement et sémantique | Clic explicite ; 50 % ; `Semantics` par slot ; slot courant signalé. | Conforme (`mintDeep` pour `selected`). | B S A Act | TSR:135-171 | AC | — |
| TAC-13.3 logique d'engagement | Un seul moteur. | Calcul d'offset et d'accrochage dupliqué dans chaque hôte ; Actions code `× 3` en dur au lieu de la politique. | B S A Act | ITS:444-466 ; ATS:539-555 | DC | Mineure (Mutualisation). |

## TAC-14 — Retrait et suppression au balayage

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-14.1 fiches | Aucun Retirer/Supprimer sur les fiches B/S/A ; restent Mouvements, Acheter/Abandonner, Transformer. | Conforme. | B S A | ICS:1539-1580 | AC | — |
| TAC-14.2 balayage | Retirer (motif + confirmation), Supprimer (confirmation, protections). | `_withdrawFromSwipe`, `_deleteFromSwipe` avec dialogues et codes d'erreur. | B S A | ITS:539-644 | AC | — |
| TAC-14.3 Actions | Suppression via balayage des feuilles. | `_deleteAction` avec confirmation. | Act | ATS:458-490 | AC | Libellés : D13. |

## TAC-15 — Balayage d'espace

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| TAC-15.1 surface et seuils | Barre seulement ; ≥ 280 px/s ; gauche → suivant ; cyclique ; garde 28 dp. | `GestureDetector` translucide autour de `NavigationBar` ; `primaryVelocity` ; modulo 4. | les quatre | MNS:1022-1053, 807-830, 678-691, 42-43 | AC | — |
| TAC-15.2 garde-fous | Ignoré si `blocksSpaceSwipe` ; `clearTransientUi` de l'espace quitté ; `reloadActionsOnly` à l'entrée. | Conforme. | les quatre | MNS:820-823, 682-690 | AC | Brouillon Actions détruit (D1). |
| TAC-15.3 ressenti | — | — | — | — | NQ | Vitesse et garde de bord à observer. |

## ACT-04 — Sœur triple clic

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| ACT-04.1 triple sur action | Champ titre vide, même cible, validation. | `_renameController.clear()` ; `createActionForGoods(target, title)`. | Act | ATS:236-255, 359-392 | AC | Rang de la nouvelle action parmi les sœurs non examiné. |
| ACT-04.2 indicateur | `awaitingSheetConsultation`. | Conforme. | Act | ATS:376-380 | AC | — |
| ACT-04.3 emplacement | Triple sur nœud matériel = reset. | Conforme. | Act | ATS:314-319 | AC | — |
| ACT-04.4 roulette de biens (RET-04) | Retirée. | Absente. | Act | — | RP | — |
| ACT-04.5 brouillon | Protection TAC-09/11. | Non effective. | Act | voir D1 | DC | X3. |

## ACT-05 — Pas de drag en Actions

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| ACT-05.1 | Pas de `LongPressDraggable` ; pas de `pressArmed` ; scroll libre. | Conforme. | Act | ATS:151-153, 816, 1045-1048 | AC | — |

## ACT-06 — Révélation et compactage

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| ACT-06.1 compactage / révélation | Chemins condensés ; segment révélable ; révélation indépendante du compactage. | `_condenseActionsSlots` / `_canJoinPath` / `_mustStandAlone` ; segment → `_pathRevealId`. | Act | ATS:904-1002, 130-149, 1135-1273 | AC | Repli par défaut des feuilles (contrôleur) non relu ; segment par `GestureDetector.onTap` (arène) et non par le détecteur commun. |
| ACT-06.2 exceptions du chemin | Pas de `+`, balayage ni déplacement. | Ligne de chemin sans swipe ni `+`. | Act | ATS:1135-1273 | AC | — |

## ACT-07 — Commandes de ligne Actions

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| ACT-07.1 | Feuilles balayables ; branches sans `+` ni balayage. | Conforme. | Act | ATS:1491-1519, 1121-1125 | AC | — |
| ACT-07.2 | Info de branche sans crayon ; Zone C réservée. | Conforme. | Act | ATS:1524-1579 | AC | — |

## IDN-04 — Parcours complémentaires

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| IDN-04.a création | Triple (rapide) ↔ `+`/menu/FAB (fiche), même entité. | Rapide `createNodeAt` ; complet `_startCreation` → `InventoryCreationScreen` ; Actions FAB → `ActionCreationScreen`. | B S A Act | ITS:1151 ; MNS:538-600, 693-736, 776-783 | AC | Écriture moteur de la fiche non relue en détail. |
| IDN-04.b rappel | Balayage + roulette ↔ fiche à la création et à la modification. | Fiche : section temporelle seulement si un rappel existe ; aucune activation. | Act | ACS:622-657 ; ATS:257-279 | EA | FIC-04 (annexe A). |
| IDN-04.c fréquence | Roulette inline ↔ fiche, mêmes bornes 1..90. | `ReminderDefaults.min/maxIntervalDays` partagés. | Act | RIET:44-54 ; `reminder_desired_time_selector.dart`:85-89 | AC | — |
| IDN-04.d valorisation / niveau | Inline ↔ fiche. | Inline Zone B ; fiche `InventoryValuationField`. | B S | ITS:1046-1091 | AC | ✓ inline défectueux (D2) : le parcours complet reste seul utilisable. |
| IDN-04.e objectif | RTL ↔ fiche Bien. | Fiche : choix exclusifs d'objectif. | B | ICS:301-320 ; ITS:468-491 | AC | — |
| IDN-04.f renommage | Balayage ↔ fiche. | Conforme. | B S A Act | ITS:968-1021 ; ATS:492-506 | AC | — |
| IDN-04.g retrait / suppression | Surface unique décidée. | Balayage seul. | B S A Act | ICS:1539 | DJ | TAC-14 / exception IDN-04. |
| IDN-04.h ordre des pairs | Surface unique (drag) ; mode Organiser retiré. | Drag seul. | B S A | ITS:780-859 | DJ | RET-13. |
| IDN-04.i changement de parent | Drag ↔ sélecteur de position de la fiche. | `InventoryParentField` → `InventoryHierarchyStepSelector` partagé. | B S A | ICS:1630, 1721 ; `inventory_parent_field.dart`:189 | AC | Sélecteur non qualifié au-delà de la lecture. |
| IDN-04.j consultation | Appui moyen ↔ fiche (crayon). | Crayon de sous-ligne → fiche. | B S A Act | ITS:2860-2877 ; ATS:803-809 | AC | — |
| IDN-04.k mêmes règles | Aucune seconde règle métier par geste. | Raccourcis passent par les mêmes contrôleurs/moteur. | les quatre | — | AC | Vérification par lecture des appels, non par test. |

## MSG-01 — Messagerie in-arbre

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| MSG-01.1 | SnackBar flottant, pas de MaterialBanner. | Conforme ; `clearMaterialBanners`. | les quatre | `inventory_messages.dart`:6-35 | AC | — |
| MSG-01.2 | Pas de succès ordinaire. | Création/édition sans message. | les quatre | ITS:1362 ; MNS:599, 644 | AC | — |
| MSG-01.3 | Succès « spéciaux » seulement. | Retrait, suppression, achat, abandon. | B S A | ITS:568, 621, 668, 695 | AC | « Spéciaux » non énumérés par la norme. |
| MSG-01.4a | Pas de Tooltip dans l'arbre. | Conforme. | les quatre | voir TAC-09.8 | AC | — |
| MSG-01.4b | Pas de Tooltip « Ajouter… ». | FAB Actions `tooltip: 'Ajouter une action'`. | Act | MNS:780 | DC | D12 (mineure). |

## NAV-01 / NAV-02 / NAV-03

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| NAV-01 | Quatre destinations, `IndexedStack`. | Conforme. | les quatre | MNS:982-988, 1026-1052 | AC | — |
| NAV-02.1 | État par espace conservé. | `IndexedStack` conserve écrans, scroll et expansion ; `reloadActionsOnly` sans reset ; brouillon B/S/A non vide conservé. | les quatre | MNS:666-675, 678-691 | AC | Non observé. |
| NAV-02.2 | Saisie en cours conservée (`NAV-02`, UX §3). | Brouillon sœur Actions détruit au changement d'espace. | Act | ATS:117-128 ; TIC:83-99 | DC | D1. |
| NAV-03.1 cloche | Ouvre la fiche ; acquitte. | `_openActionFicheFromBell` → `_startActionEdit` → `ActionCreationScreen` acquitte. | Act | MNS:298-313 ; ACS:104-106 | AC | — |
| NAV-03.2 notification « Consulter » | Ouvre la fiche ; acquitte. | Ouvre la **sous-ligne** dans l'arbre (`openDetailForAction`), pas la fiche ; aucun acquittement (`consult` ignoré côté Dart). | Act | `ReminderInterventionHandler.kt`:176-214 → MNS:315-334, 395-420 → ATS:323-350 ; `reminder_scheduler.dart`:147-149 | DI | D10. |

---

## Divergences

| # | Exigence | Attendu | Constaté | Conditions | Preuve | Cause | Interdépendances | Gravité |
|---|---|---|---|---|---|---|---|---|
| D1 | TAC-09 §4, TAC-11 §6, TAC-04 §9, ACT-04, NAV-02 (X3) | Brouillon de création sœur non vide jamais fermé implicitement. | Fermé et vidé par : appui moyen sur feuille (ATS:194) ou branche (ATS:162) ; premier tap sur une autre ligne (ATS:226, 291) ; début de balayage (ATS:530) ; tap `N🔔` (ATS:403) ; changement d'espace / `clearTransientUi` (ATS:121 → TIC:84) ; nouveau triple ailleurs (via le premier tap). | Champ sœur ouvert avec texte. | Lecture : aucun appel à `syncDraftFromText` ni listener sur `_renameController` dans ATS ; `openQuickCreate` pose `draftNonEmpty: false` (TIC:255) ; appels `_closeQuick` inconditionnels. | **Démontrée** (code). | Coordinateur partagé correct ; défaut d'intégration de l'hôte Actions. X3 annexe A confirmé et **étendu** (tap ailleurs et `N🔔` non mentionnés). En B/S/A, un tap sur une autre ligne ne ferme pas le champ. | Majeure |
| D2 | TAC-10 §7, TAC-08 | ✓ de valorisation tappable sur toute sa surface. | ✓ en `Positioned(left: -actionColumnWidth)` dans un `Stack` `Clip.none` de largeur `price + action` : hors bornes, donc hors hit-test. Le tap atteint le corps de ligne (`_onRowPress`, tap court) ; l'édition reste ouverte sans enregistrement. | Biens, édition $ ou ♥ ouverte. | Lecture ITS:2536-2556 ; même motif diagnostiqué et corrigé pour le rappel (rapport V4-16 §2, RIET). Aucun test ne tape ce ✓. | **Démontrée** par lecture (règle de hit-test Flutter) ; non observée sur appareil. | IDN-04.d : seule la fiche permet alors de valoriser. Acquis V4-07-C1 « ✓ Valeur × » : réception tactile jamais consignée. | Majeure |
| D3 | TAC-10 §1, TAC-04 §7, IDN-03 | Ligne de saisie native commune ; validation par « Terminé » ; croix seule en Zone C. | Actions : `_ActionsSisterCreateRow` et renommage inline propres, × + ✓ sur deux colonnes ; icône statique. | Toujours. | ATS:1423-1449, 1662-1767 vs ITS:3003-3186. | Démontrée (implémentation parallèle). | Mutualisation du champ rapide. | Mineure |
| D4 | TAC-10 §5-6 | Échec de renommage : texte restauré ; nom inchangé : pas d'écriture. | Actions : champ fermé et vidé avant `renameAction` ; échec → message seul ; titre inchangé → appel d'écriture. | Renommage Actions. | ATS:438-448. | Démontrée ; effet du nom inchangé côté moteur = hypothèse. | — | Mineure |
| D5 | TAC-04 §9, TAC-09 §4 | Brouillon non vide jamais fermé ni masqué implicitement. | Repli d'un **ancêtre** non parent direct : champ non rendu, session ouverte ; `quickDraftBlocks` reste vrai → appui moyen, triple et drag refusés sans cause visible jusqu'au redéploiement. | B/S/A, brouillon sous un contenant dont on replie un ancêtre. | ITS:1228-1235 (garde parent direct seulement), ITS:1569-1571 (rendu conditionné à l'ancre visible), ITC:233-236 (repli non récursif). | **Hypothèse** (chaîne lue entièrement, non observée). | TAC-02, TAC-03, TAC-04. | Majeure (conditions rares) |
| D6 | TAC-09 §4 vs matrice TAC-09 | §4 : jamais fermé implicitement. Matrice : la valorisation « ferme quick ». | `openValuation` → `clearedQuick()` sans garde ; brouillon perdu. | Biens, brouillon non vide puis tap/medium sur une Zone B. | TIC:302-319 ; ITS:1028-1044, 906. | Démontrée (code) ; norme ambiguë. | TAC-08. | Majeure si §4 prévaut — arbitrage |
| D7 | TAC-02 §4 | L'appui moyen ferme un renommage en cours. | Refusé silencieusement (`_quickDraft` inclut le renommage) ; triple ailleurs refusé aussi (ITS:904, non spécifié). | B/S/A, renommage ouvert non vidé. | ITS:217, 1266 ; TIC:276. | Démontrée. | OUV-05 (renommage non protégé). | Mineure |
| D8 | TAC-09 matrice | Tap dans le vide → `clearTransientUi`. | Aucun appelant hors changement d'espace et navigation cloche. | Les quatre espaces. | Appelants listés exhaustivement (MNS:667-685 ; ATS:324). | Démontrée (pas de détecteur). | Fermetures TAC-02/05. | Mineure |
| D9 | TAC-01 §8, TAC-05 §8 | Tap sur une ligne : fermer le panneau puis agir. | Tap sur une branche Actions ne ferme pas le panneau ouvert d'une feuille. | Actions. | ATS:173-187. | Démontrée. | — | Mineure |
| D10 | NAV-03, RAP-04/07 | « Consulter » depuis la notification ouvre la fiche et acquitte. | Ouvre la sous-ligne de consultation dans l'arbre ; aucun acquittement (le cas `consult` est ignoré ; l'acquittement n'existe qu'à l'ouverture de la fiche ou par « Vu »). | Notification d'un rappel d'action, chaud ou froid (`initialReminderId`). | Kotlin `handleConsult` → `reminder_id` → MNS:315-334 → MNS:395-420 → ATS:323-350 ; `reminder_scheduler.dart`:147-149 ; ACS:104-106. | Démontrée par lecture ; non observée. | Cloche (l'entrée reste), RAP-04 §2. Le commentaire MNS:330 affirme l'inverse. | Majeure |
| D11 | TAC-08 vs TAC-09 | TAC-08 : medium sur $. TAC-09 : tap/medium. | Tap et medium ouvrent l'édition $. | Biens. | ITS:2663-2669. | Norme contradictoire. | — | Mineure |
| D12 | MSG-01 | Pas de Tooltip « Ajouter… ». | FAB Actions avec Tooltip. | Actions. | MNS:780. | Démontrée. | C7 (AppBar sans Tooltip). | Mineure |
| D13 | TAC-05 §6, TAC-14 | Libellés Renommer / Supprimer distincts de Retirer. | « Modifier » pour Renommer ; titre « Retirer cette action ? » pour la suppression. | Actions. | ATS:1496, 463 ; `app_strings.dart`:56, 488. | Démontrée. | Accessibilité. | Mineure |
| D14 | TAC-07 | Résidu « Parcourir la fréquence » à retirer. | Toujours émis ; docstring de cycle. | Actions, cloche. | `app_strings.dart`:47, 54 ; TTC:74-77. | Démontrée (déjà consignée). | — | Mineure |
| D15 | TAC-10 §3 (X12) | Comportement commun sur nom vide. | Actions : message ; B/S/A : silencieux. | — | ATS:364-367. | Démontrée (consignée). | — | Mineure |
| D16 | IDN-04, FIC-04 | Activation du rappel dans la fiche. | Absente. | — | ACS:622-657. | Évolution non réalisée. | Q4 résolu. | Évolution à réaliser |

Verdict sur les divergences antérieures : **X1** confirmé (norme = code). **X2** confirmé dans le code, non arbitré. **X3** confirmé et étendu (D1).

## Conflits d'interactions

| # | Gestes en concurrence | Mécanisme d'arbitrage | Constat | Statut |
|---|---|---|---|---|
| C1 | Appui moyen vs drag (B/S/A) | Timer 350 ms (Listener hors arène) puis `LongPressDraggable` 850 ms | La sous-ligne s'ouvre puis se referme au démarrage du drag (X2). | AO |
| C2 | Armement 180 ms vs défilement lent | `pressArmed` → `NeverScrollableScrollPhysics` | Un doigt posé > 180 ms puis glissé verticalement ne fait pas défiler ; au-delà de 56 dp le draggable rejette aussi → geste « mort » jusqu'au relâchement. L'armement vaut aussi sur la racine, la Zone B et le vide, où aucun drag n'est possible. | Hypothèse, NQ (compromis TAC-03 §1, contraire à la finalité TAC-12) |
| C3 | Tap (Listener, 56 dp) vs balayage (arène, ~18 dp) et vs scroll | Le `Listener` n'est pas dans l'arène | Un tremblement horizontal de 18 à 56 dp démarre un balayage (qui remet à zéro la séquence, ITS:440) **et** produit un tap au relâchement : le triple clic peut être cassé. Vertical : scroll + tap (voulu par TAC-01). | Hypothèse, NQ |
| C4 | Triple clic vs tap d'expansion | Différé 350 ms | Pas de repli/réouverture parasite sur contenant éligible ; deux taps = rien. | AC |
| C5 | Balayage de ligne vs balayage d'espace | Surfaces séparées (barre) + `pointerOnSwipeable` + `blocksSpaceSwipe` | Pas de capture croisée. | AC |
| C6 | Zone B vs corps de ligne | Détecteur isolé hors du `Listener` de ligne | Conforme, sauf le ✓ en débordement qui retombe sur le corps de ligne (D2). | D2 |
| C7 | Roulettes vs scroll et drag de l'arbre | Slop local + `NotificationListener` qui consomme | Conforme ; `pressArmed` verrouille aussi le scroll de l'arbre pendant la manipulation (sans effet visible). | AC |
| C8 | Tap sur une feuille Actions pendant l'édition d'un rappel | `onPress` → annulation seule | Le tap est consommé par l'annulation, quelle que soit la feuille. | Choix non spécifié |
| C9 | Segment de chemin Actions | `GestureDetector.onTap` (arène) dans un `SingleChildScrollView` horizontal | Ne passe pas par le détecteur commun ; robustesse aux reconstructions (V3-06-J) non établie. | NQ |

## Mutualisation

| Responsabilité | B/S/A | Actions | Verdict |
|---|---|---|---|
| Session / coordinateur | `TreeInteractionCoordinator` (ITS:151) | Même classe (ATS:51) | Mutualisé (instances par écran) |
| Politique gestuelle | `TreeGesturePolicy` | Idem ; `× 3` codé en dur (ATS:542, 549) | Mutualisé, écart mineur |
| Détection tap / appui moyen | `Listener` inline dans `_TreeItemState` (ITS:2249-2309) | `TreeRowPressDetector` (TRP), aussi utilisé par Zone B et la cloche | **Dupliqué** (X13) ; écarts : pas de garde multi-pointeur ni de flag d'annulation dans ITS, coordonnées globales vs locales |
| Panneau de balayage | `TreeSwipeRow` | `TreeSwipeRow` | Mutualisé ; offset et accrochage dupliqués dans les hôtes (TAC-13.3) |
| Champ rapide création / renommage | `_QuickAddRow` | `_ActionsSisterCreateRow` + TextField inline | **Parallèle** (D3) |
| Synchronisation du brouillon | `syncDraftFromText` | Absente | **Non intégré** (D1) |
| Contrôles ✓/× inline | Overlay ad hoc (ITS:2536-2713, défectueux) | `ReminderIntervalEditTrailing` disposé | Deux implémentations ; celle d'Actions respecte la règle V4-16 |
| Ancrage Y / alignement / géométrie | `TreeRowYAnchor`, `TreeRestingAlign`, `TreeGeometryPolicy` | Idem | Mutualisé |
| Roulette compacte | `InventoryCompactRoulette` | Idem (RIET) | Mutualisé |
| Sélecteur de position / cible | `InventoryHierarchyStepSelector` (fiche) | Idem (ACS:564) | Mutualisé |
| Drag | `LongPressDraggable` + `ITC.resolveOrganizeDrop` | Aucun (ACT-05) | Différence justifiée |

Actions utilise **le même coordinateur et la même session**, pas une implémentation parallèle du sous-système d'état. La divergence est dans l'**intégration de l'hôte** : synchronisation du brouillon absente, fermetures inconditionnelles, champ de saisie propre.

## Limites de la qualification

- Lecture de code seule : aucun test exécuté, aucune compilation, aucune observation sur appareil. Les durées (350 / 850 / 180 / 650 ms), slops et vitesses ne sont vérifiés que comme valeurs câblées.
- Comportements Flutter invoqués (hit-test hors bornes, `onEditingComplete` par défaut, réglages de `LongPressDraggable`) : déduits de la sémantique connue du framework, pas vérifiés dans ses sources pour la version utilisée.
- Non relus en détail : moteur (`moveNode(null)`, `renameAction` à l'identique, synchronisation objectif ↔ actions), repli par défaut des feuilles Actions, écriture complète des fiches.
- Retour système / Échap : TAC-10 §8 renvoie à TAC-09, qui ne définit pas le retour système ; non qualifié.

## Synthèse par classification (141 dispositions)

| Classification | Nombre |
|---|---:|
| Acquis conforme (code) | 103 |
| Défaut de convergence | 16 |
| Insuffisance d'implémentation | 8 |
| Non qualifié | 3 |
| Différence justifiée | 3 |
| Contradiction documentaire | 2 |
| Arbitrage ouvert | 2 |
| Disposition remplacée / non applicable | 2 |
| Défaut d'intégration / accessibilité | 1 |
| Évolution approuvée à réaliser | 1 |
