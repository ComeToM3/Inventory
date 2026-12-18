# REF-09 — Lot C « Métier » — Qualification par inspection de code (lecture seule)

**Date :** 17 décembre 2026 · **Nature :** inspection statique du code et des références ; aucun build, test, ADB, ni modification du dépôt.
**Norme :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` (en-tête, §21, Annexe A lus) ; contrat `docs/v4-contrats-actions-rappels.md` (clauses non remplacées ; copie de travail **modifiée non commitée** selon `git status`).
**État du dépôt :** `git status` ne montre **aucune modification sous `lib/`** ; seuls des documents sont modifiés / non suivis. Le code lu est donc celui du dernier commit.
**Niveau de preuve de tout ce document :** *implémentation présente* + *chaîne examinée* (lecture de code). Aucun *comportement observé*, aucune *qualification technique ou sur appareil*. « Acquis conforme (code) » ne vaut ni qualification ni réception.

**Divergences de l'Annexe A déjà signalées et vérifiées (non reconduites comme nouvelles) :** activation du rappel dans la fiche absente (FIC-04) — **confirmée** (`action_creation_screen.dart:622` `if (_reminder != null)`) ; `toBuyIconOnly` (ACH-02/ARB-06) — **confirmée** (`inventory_tree_screen.dart:2208-2209, 2335`) ; cycle `cycleReminderInterval` sans appelant d'interface — **confirmé** (seule occurrence `inventory_engine.dart:2874`) ; panneau `ReminderConfigPanel` nœud inatteignable — **confirmé** (`inventory_tree_screen.dart:1707-1714` conditionné à `TreeGesturePolicy.reminderEligible ≡ false`, `tree_gesture_policy.dart:45`) ; acquisition homonyme sans association (OUV-09) — **confirmée** ; `_syncObjectiveActions` in-place — **confirmé au niveau SQLite** (mais voir D1/D2 pour la planification OS).

Conventions : `eng` = `lib/core/domain/inventory_engine.dart` ; `ics` = `lib/app/inventory_creation_screen.dart` ; `acs` = `lib/app/actions/action_creation_screen.dart` ; `atc` = `lib/app/actions/actions_tree_controller.dart` ; `ats` = `lib/app/actions/actions_tree_screen.dart` ; `its` = `lib/app/inventory_tree_screen.dart` ; `itc` = `lib/app/inventory_tree_controller.dart` ; `mns` = `lib/app/main_navigation_screen.dart` ; `pas` = `lib/app/purchase_acquire_screen.dart`. Toute opération publique du moteur passe par `_run` → `_db.transaction` (`eng:3518-3531`).

---

## BIE-01 — Responsabilité Biens

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-01 (a) contenu de l'espace | Emplacements, biens, contenants, valeurs, objectifs, docs/photos, historique de retrait. | Tous présents et atteignables : création (fiche/triple clic), valorisation, objectif, photo, documents, retrait avec motif, historique. | Biens | `eng:482` `createNode` ; `eng:2000` `withdrawItem` ; `mns:464-500` `_openHistory` → `InventoryHistoryScreen` | Acquis conforme (code) | Pas d'observation. |
| BIE-01 (b) unicité noms item/container | Refus d'un nom en collision pour bien / bien-contenant actifs. | `_requireUniqueGoodsName` appelé à la création, renommage, modification, conversion, acquisition, création indirecte ; emplacements hors règle. | Biens | `eng:1873-1911` ; appelants `eng:595, 806, 1556, 1615, 1657, 1694, 2275` | Acquis conforme (code) | Tolérance des jumeaux historiques (`eng:1881-1891`) non observée. |
| BIE-01 (c) parcours CRUD | Créer, lire, modifier, retirer, supprimer. | Retrait et suppression atteignables **uniquement par balayage LTR** (`its:539-643`), pas depuis la fiche Bien (aucun appel `withdrawItem` / `deleteNodePermanently` dans `ics`). Messages d'erreur métier mappés. | Biens | `its:1689-1694` → `itc:814` → `eng:2000` ; `its:1668` → `itc:828` → `eng:2029` | Acquis conforme (code) | La norme ne précise pas la surface du retrait ; l'absence dans la fiche n'est pas qualifiée d'écart. |

## BIE-02 — Valorisation

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-02 (a) modes exclusifs | Financière ou sentimentale ou absente ; changer de mode efface l'ancienne. | Les trois colonnes `value_mode`/`financial_value_cents`/`sentimental_value` sont toujours réécrites ensemble. Stock/À acheter refusent toute valorisation. | Biens | `eng:1304-1323` `setValuation` ; `eng:1713-1722` `_writeItemDetails` ; `eng:508-511` | Acquis conforme (code) | — |
| BIE-02 (b) aucune ≠ 0 $ | `valuation == null` distinct de 0 $. | Mode « aucune » → `null` persistant (`ics:921`, `ics:1136-1138`) ; 0 $ = `FinancialValuation(0)` explicite. | Biens | `ics:920-953` | Acquis conforme (code) | — |
| BIE-02 (c) défaut à la création | Ne pas « forcer » ni « inventer » 0 $. | Fiche de création : mode financier **pré-sélectionné à 0 $**, retirable par l'utilisateur (`ics:443-449`, `ics:901-918`). Conforme à TAC-04 §5, TAC-11 §5 et UX-01 (V2, « VIGUEUR »), qui fixent explicitement 0 $ initial. | Biens | `ics:443-449`, `ics:1296-1300` | Contradiction documentaire | Voir D10 : formulation de BIE-02 en tension avec TAC-04/TAC-11. |
| BIE-02 (d) totaux sous-arbre | Descendants actifs, cents × quantité, sans sentimental ni retirés ; overflow contrôlé. | CTE récursive filtrée `status='active'`, `value_mode='financial'` ; somme contrôlée (`_addCents`), overflow signalé par racine. | Biens | `eng:196-284` | Acquis conforme (code) | Affichage Zone B non examiné. |
| BIE-02 (e) roulette $ | Cran 5 $, plafond 100 000 $, hors-cran legacy conservé jusqu'au premier geste. | `financialStepCents = 500`, `financialMaxStepIndex = 20000` (= 100 000 $), `_offStepCents` inséré dans la roue. | Biens | `inventory_valuation_field.dart:41-45, 180-278` | Acquis conforme (code) | Pas d'observation gestuelle (TAC-08 hors lot). |
| BIE-02 (f) prix payé ≠ valeur | Le prix payé n'alimente pas la valorisation. | `paidPriceCents` va au registre `purchase_events` uniquement ; valorisation du bien acquis = choix explicite, défaut « aucune ». | À acheter → Biens | `eng:757-968` ; `pas:46, 201-203` | Acquis conforme (code) | — |

## BIE-03 — Objectifs bien (et REL-02)

Chaîne : fiche Bien `ics:1131-1160` → `itc:616` `saveEditedNode` → `eng:1459` `updateAndOptionallyMove` → `eng:1503-1506` → `eng:2324` `_syncObjectiveActions`. Balayage : `its:1671-1677` → `its:468` → `itc:726` `updateItemObjective` → même méthode moteur. Création avec objectif : `eng:659-661` → `_ensureObjectiveAction`.

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-03 §1 Aucun → objectif | Création d'une action d'origine, sans rappel, anti-doublon bien+origine, indicateur posé. | `_ensureObjectiveAction` : recherche par origine, sinon insertion titre d'objectif, `awaitingSheetConsultation: true`, aucun rappel. | Biens → Actions | `eng:2376-2391`, `eng:2493-2505` | Acquis conforme (code) | Anti-doublon uniquement moteur (pas d'index unique `target+origin`, `inventory_database.dart:382-386`). |
| BIE-03 §2 objectif inchangé | Aucune écriture, pas de recréation. | `if (previous == next) return;` | Biens | `eng:2329` | Acquis conforme (code) | — |
| BIE-03 §3a changement en place (SQLite) | Même id, même bien, origine et titre mis à jour, notes et rappel conservés. | `UPDATE` de la ligne existante (origin, title, updatedAt) ; notes et ligne `reminders` intactes ; l'éventuel conflit d'origine cible est supprimé. | Biens / Actions | `eng:2344-2369` | Acquis conforme (code) | Pas d'assertion de test sur le rappel (rappel déjà noté par le référentiel). |
| BIE-03 §3b restitution du nouveau titre dans la notification | Les surfaces du rappel lisent la même configuration (FIC-04 §7). | Aucune `ReminderScheduleRequest` émise après la réécriture du titre ; la notification native conserve l'ancien titre jusqu'à la prochaine réconciliation globale (démarrage). `updateAction` le fait pourtant (`eng:2225-2233`). | Actions / notification | `eng:2355-2368` ; `reminder_scheduler.dart:431-444` (titre figé à l'`upsert`) | Insuffisance d'implémentation | D2. Effet natif non observé. |
| BIE-03 §4 titre personnalisé | Non tranché. | Réécriture systématique au libellé d'objectif. | Actions | `eng:2360-2365` | Arbitrage ouvert | OUV-08. |
| BIE-03 §5a passage à Aucun (SQLite) | Retrait de l'action d'objectif et, en cascade, de son rappel ; actions manuelles intactes. | `DELETE` filtré sur `origin = previousOrigin` ; cascade `reminders.action_id ON DELETE CASCADE`. | Biens / Actions | `eng:2333-2342` ; `inventory_database.dart:468, 629` | Acquis conforme (code) | — |
| BIE-03 §5b passage à Aucun (planification OS) | Le rappel disparu ne doit plus être planifié (contrat §8 « Retrait cible → Cancel »). | Aucune annulation émise : `updateAndOptionallyMove` ne retourne pas de `ReminderScheduleRequest`, contrairement à `deleteAction` (`eng:2241-2255`). Même lacune pour la suppression du conflit (`eng:2349-2353`). La pastille de cloche n'est pas notifiée non plus (`onReminderSurfaceChanged` appelé seulement par `_emitReminderSchedule`, `eng:3329`). | Actions / notification / cloche | `eng:2333-2353` ; `reminder_scheduler.dart:333-348` (seul rattrapage : `reconcileAll` au démarrage, `inventory_app.dart:73`) | Insuffisance d'implémentation | D1. Effet natif (tir d'une alarme orpheline) = hypothèse forte, non observée. |
| BIE-03 §6 retrait manuel | Objectif conservé, aucune recréation (même objectif réenregistré). | `deleteAction` ne touche pas le nœud ; resauvegarde identique = no-op. Changement vers un autre objectif après retrait manuel → création (conforme au contrat §3.4 « Retrait manuel »). | Actions / Biens | `eng:2241-2255`, `eng:2329`, `eng:2345-2373` | Acquis conforme (code) | — |
| BIE-03 §7 actions manuelles | Jamais modifiées ni retirées. | Toutes les écritures de synchronisation filtrent par `origin` objectif ou par id de l'action d'objectif. | Actions | `eng:2335-2339, 2346-2356` | Acquis conforme (code) | — |
| BIE-03 §8 surfaces d'objectif | Fiche ou balayage ; Aucun seulement dans la fiche ; « Créer une action » ne change pas l'objectif. | Balayage : 3 objectifs + « Créer une action », pas de slot Aucun ; toucher l'objectif actif = no-op ; fiche : choix exclusif incl. Aucun (`ics:300-325`). Projection rafraîchie après fiche (`mns:640-643`) et au changement d'onglet (`mns:673-675`). | Biens / Actions | `its:2750-2781` ; `its:1680-1687` | Acquis conforme (code) | — |
| BIE-03 (RET-05) bouton « Ajouter une action » fiche Bien | Retiré. | Absent de `ics` (aucun appel de création d'action). | Biens | `ics` (recherche négative, chaîne de la fiche examinée) | Disposition remplacée/non applicable | Recherche textuelle négative + lecture de la fiche. |
| BIE-03 (justification) dette éditoriale Q7 | Le référentiel affirme que le contrat §3.4 décrit encore suppression puis création. | La copie de travail du contrat (modifiée, non commitée) porte déjà l'actualisation en place « APPROUVÉ (amendé V4-13 / consolidé V4-REF-06-C2) ». | Doc | contrat l.149-154 ; référentiel l.1033, l.2902, l.2924 | Contradiction documentaire | D9. |

## BIE-04 — Création Biens

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-04 (a) triple clic | Création rapide d'un frère, indicateur posé. | Création rapide avec `awaitingSheetConsultation: true`. | Biens | `its:1159-1161` → `itc:919` → `eng:482` | Acquis conforme (code) | Mécanique gestuelle (TAC-04) hors lot, non examinée. |
| BIE-04 (b) `+` ligne → fiche | Le `+` ouvre la fiche de création. | `onAddChild` → fiche ; fiche validée : indicateur non posé (défaut `false`). | Biens | `its:1640-1646`, `its:2700-2708` ; `itc:935` | Acquis conforme (code) | — |
| BIE-04 (c) sélecteur de position | Sélecteur hiérarchique, `+` crée un emplacement. | `InventoryParentField` (`forChildType`, `allowRoot:false`) + `_quickCreateLocation`. | Biens | `ics:1630-1651`, `ics:883-899` | Acquis conforme (code) | Rendu du sélecteur non observé. |

## BIE-05 — Photo principale

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-05 (a) format | Une photo, côté long ≤ 320, WebP q80, sans EXIF, `photos/<uuid>.webp`, référence SQLite seule. | Constantes et chemin conformes ; colonne `photo_rel_path`. | Biens | `goods_photo_store.dart:22-23, 62-129` | Acquis conforme (code) | — |
| BIE-05 (b) remplacement / annulation | Remplacement atomique ; Annuler conserve l'ancienne. | Nouvelle photo promue avant l'écriture ; ancienne supprimée seulement après succès ; promue supprimée en cas d'échec. | Biens | `ics:1127-1163`, `ics:1196-1199` | Acquis conforme (code) | Nettoyage du temporaire à l'annulation non suivi en détail. |
| BIE-05 (c) suppression du bien | Le fichier est effacé. | Effacé après la transaction de suppression (hors transaction ; un échec disque laisserait un orphelin). | Biens | `itc:828-843` | Acquis conforme (code) | — |
| BIE-05 (d) miniature 18 dp, pas de levée DON-06 | Miniature sous-ligne ; la photo seule ne lève pas l'indicateur. | Non examiné (sous-ligne / ARB-19 hors lot). | Biens | `its:1262` (commentaire seulement) | Non qualifié (hors chaîne examinée) | — |

## BIE-06 — Documents

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-06 (a) types / taille / copie | PDF/JPEG/PNG/WebP, ≤ 15 Mo, copie fidèle. | `allowedExtensions`, `maxBytes = 15 Mo`, pas de recompression. | Biens | `goods_document_store.dart:10-15, 124, 140` | Acquis conforme (code) | — |
| BIE-06 (b) ouverture | Lecture seule via application Android. | `open_filex`. | Biens | `ics:7`, `ics:348` | Acquis conforme (code) | Non observé. |
| BIE-06 (c) persistance | `node_documents` CASCADE, retrait, fichiers effacés. | FK CASCADE ; `syncNodeDocuments` puis effacement des chemins retirés ; suppression du bien efface les fichiers. | Biens | `inventory_database.dart:529` ; `ics:1171-1177` ; `itc:831-836` | Acquis conforme (code) | Écriture des documents = transaction distincte de l'écriture du bien (voir D6, même schéma). |

## BIE-07 — Conversion simple ↔ contenant

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-07 (a) simple → contenant | Toujours possible, même id/nom/qté/valorisation/parent. | Seul `node_type` change. | Biens | `eng:1634-1668` | Acquis conforme (code) | — |
| BIE-07 (b) contenant → simple | Refus si enfants, message. | `_requireNoChildren` → `nodeHasChildren` → « cannotConvertWithChildren ». | Biens | `eng:1646-1648`, `eng:3620-3629` ; `ics:1248-1249` | Acquis conforme (code) | — |
| BIE-07 (c) transaction unique avec éventuel déplacement | Conversion et déplacement validés ensemble. | La conversion est écrite **avant** le déplacement ; contenant sous la racine, converti en simple **et** déplacé vers un emplacement dans la même validation → refus `permanentRootRejectsSimpleItem` (contrôle sur l'ancien parent). L'UI le permet (le contrôle du switch lit le parent du formulaire). | Biens | `eng:1483-1485` puis `eng:1523-1525` ; `eng:1649-1655` ; `ics:276-290` | Insuffisance d'implémentation | D5. Atomicité préservée (rien n'est écrit). |
| BIE-07 (d) goods-only | Pas de contenant en Stock/À acheter via ce switch. | `_supportsItemKind = _isItem && !_isStock && !_isToBuy`. | Biens | `ics:132` | Acquis conforme (code) | — |

## BIE-08 — Pas de bien simple sous la racine Biens

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| BIE-08 (a) gardes moteur | Refus sur create, move, acquire, création indirecte, bascule contenant→simple. | `_rejectGoodsSimpleUnderPermanentRoot` appelé dans chacun. | Biens | `eng:590, 801, 1650, 1768, 2270` | Acquis conforme (code) | — |
| BIE-08 (b) surfaces | `+` racine = emplacement / contenant ; fiche Action sans emplacement → « À classer ». | Fiche : bascule automatique en contenant sous la racine (`ics:430-435`, `ics:1644-1648`) ; fiche Action : `parentId null` → « À classer » (`eng:2173-2174`). | Biens / Actions | idem | Acquis conforme (code) | — |

## STO-01 / STO-02 / STO-03 — Stock

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| STO-01 (a) cinq niveaux et libellés | 4/3/2/1/0, libellés `1 · 3/4 · 2/4 · 1/4 · 0` ; `½`/`¼` en lecture legacy. | Conforme. | Stock | `stock_quantity.dart:8-52` | Acquis conforme (code) | — |
| STO-01 (b) cycle, zéro conservé, registre | `next` cyclique ; zéro conservé ; mouvement à chaque changement. | `cycleStockLevel`/`setStockLevel` écrivent niveau + `stock_movements` dans la même transaction. | Stock | `eng:1096-1161` ; appelant `its:1373-1376, 1750` | Acquis conforme (code) | Création avec niveau ≠ 1 : `createNodeAt` puis `setStockLevel` en deux transactions (`ics:1013-1033`). |
| STO-01 (c) supply/consume non exposés | Aucun parcours UI. | Seuls des libellés d'historique existent. | Stock | `app_strings.dart:403-404` | Acquis conforme (code) | Recherche négative. |
| STO-02 pas de rappel configurable | `reminderEligible=false`, aucune UI de rappel nœud. | Politique `false`, moteur refuse toute configuration de nœud ; aucune mention de rappel dans la fiche. | Stock (et nœuds matériels) | `tree_gesture_policy.dart:45` ; `eng:2765-2802, 3242-3247` | Acquis conforme (code) | — |
| STO-03 référence facultative | Entier ≥ 1, fiche seulement, sans unité. | Validation ≥ 1 moteur et fiche ; sentinelle `niveau` non affichée. | Stock | `eng:530-532, 1077-1079` ; `ics:967-973` | Acquis conforme (code) | — |

## ACH-01 / ACH-02 / ACH-03 / ACH-04 — À acheter (et REL-04)

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| ACH-01 (a) besoins et quantités | Création, organisation, quantité restante / désirée. | `createNode` besoin (quantité, prix cible) ; `updateToBuyNeed` (désiré réaligné, déplacement). | À acheter | `eng:561-565`, `eng:712-750` | Acquis conforme (code) | — |
| ACH-01 (b) RTL Acheter / Abandonner | Deux slots. | `swipeHasPurchase` → 2 slots ; aussi depuis la fiche. | À acheter | `tree_gesture_policy.dart:42, 59` ; `its:1695-1706`, `its:648-700` ; `ics:1340, 1352-1380` | Acquis conforme (code) | — |
| ACH-01 (c) rappel legacy du besoin | Supprimé à l'acquisition complète et à l'abandon, planification annulée. | `_deleteReminderForNodeId` + `cancelIds`. | À acheter | `eng:941-944`, `eng:984`, `eng:3120-3129` | Acquis conforme (code) | — |
| ACH-02 identité des branches | Titre, icône et compteur visibles au déploiement. | `toBuyIconOnly` masque encore le titre déplié. | À acheter | `its:2208-2209, 2335` | Évolution approuvée à réaliser | Déjà en Annexe A. |
| ACH-03 (a) parcours | RTL Acheter → écran de quantité. | Écran dédié, quantité bornée 1..restant. | À acheter | `its:648-669` → `pas:174-243` | Acquis conforme (code) | — |
| ACH-03 (b) destination | Biens ou Stock. | Deux boutons exclusifs ; parent requis selon destination. | → Biens/Stock | `pas:293-345` ; `eng:776-781` | Acquis conforme (code) | — |
| ACH-03 (c) partiel / complet | Restant décrémenté ; besoin `acquired` à zéro. | Conforme. | À acheter | `eng:939-956` | Acquis conforme (code) | — |
| ACH-03 (d) Biens : bien distinct, valorisation explicite, prix payé ≠ valeur | Nouveau bien, valorisation au choix, prix au registre. | Bien neuf (quantité acquise, objectif Aucun, indicateur posé) ; valorisation défaut « aucune » ; prix au registre seulement. | → Biens | `eng:788-842`, `eng:957-968` ; `pas:46, 440-461` | Acquis conforme (code) | — |
| ACH-03 (e) Stock nouveau / existant | Nouveau → niveau 1 ; existant → conserver ou remettre à 1. | Conforme ; remise à 1 journalisée. | → Stock | `eng:843-936` ; `pas:353-415` | Acquis conforme (code) | — |
| ACH-03 (f) transaction, anti-double soumission, échec | Une transaction ; besoin inchangé si échec. | `_run` ; garde `_saving`. | À acheter | `eng:766-973` ; `pas:175, 181-184` | Acquis conforme (code) | — |
| ACH-03 (g) rappel legacy en acquisition **partielle** | Norme : « rappel besoin legacy supprimé » (sans distinguer partiel). | Supprimé seulement si complet ; conservé si partiel (le besoin subsiste). Sans effet visible (rappels nœud jamais planifiés). | À acheter | `eng:941-944` | Non qualifié (norme ambiguë sur le partiel) | — |
| ACH-03 (h) homonyme Biens | Refus explicite ; association non livrée. | Refus `duplicateGoodsName`. **Conséquence non documentée :** une seconde acquisition partielle vers Biens est toujours refusée, car la première a créé un bien actif du même nom. | → Biens | `eng:806-810`, `eng:825` ; `pas:222-224` | Arbitrage ouvert | OUV-09 ; D7. |
| ACH-04 abandon | Retire le besoin, supprime le rappel legacy, journalise. | Confirmation, statut `abandoned`, parent nul, événement. | À acheter | `its:671-700` ; `ics:1352-1380` → `eng:979-1011` | Acquis conforme (code) | — |
| REL-04 À acheter → Biens/Stock | Besoin retiré ; destination créée ou liée. | Voir ACH-03. | → Biens/Stock | idem | Acquis conforme (code) | — |

## ACT-01 / ACT-02 / ACT-03 — Actions

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| ACT-01 (a) projection | Feuilles sous le parent du bien ; emplacements visibles ; biens hors rôle masqués. | `hostIdForTarget = parentId` ; projection = emplacements + hôtes + ancêtres. | Actions | `atc:153-154, 484-548` | Acquis conforme (code) | — |
| ACT-01 (b) « À classer » vide masqué | Masqué si vide. | `getChildren` filtre sous la racine. | Actions / Biens | `eng:110-120` | Acquis conforme (code) | — |
| ACT-01 (c) cohérence après mutations Biens | Projection cohérente après mutations. | Rafraîchissement au retour sur l'onglet et après la fiche (`reloadActionsOnly`) ; caches d'enfants rechargés **sans `force`** (`atc:470-479`). | Actions | `mns:640-643, 673-675` ; `atc:450-482` | Non qualifié (cohérence des caches après déplacement/création structurelle non démontrable par lecture) | À observer. |
| ACT-02 (a) FAB → fiche, titre vide | FAB → fiche ; titre jamais prérempli. | Titre `''` en création libre et préassociée. | Actions | `mns:693-736` → `acs:108-118` | Acquis conforme (code) | Repli `title ?? target.name` subsiste sans appelant qui l'utilise (`atc:568`). |
| ACT-02 (b) association obligatoire | Refus d'enregistrer sans bien. | Message `actionsNeedGoods`. | Actions | `acs:431-437` | Acquis conforme (code) | — |
| ACT-02 (c) cible restreinte aux biens | DON-03 admet emplacement / bien / contenant ; ACT-02 parle d'association « à un bien ». | UI : seuls bien et contenant sélectionnables ; moteur admet aussi l'emplacement. | Actions | `acs:89-90, 281-286` ; `eng:2439-2451` | Différence justifiée | Restriction UI cohérente avec ACT-06 / contrat §3.3. |
| ACT-02 (d) sélecteur plein + mode nom | Sélecteur hiérarchique ; `+` = « Nouveau bien » ; homonymes proposés. | Conforme lorsque l'inventaire Biens a au moins un nœud. | Actions | `acs:563-578`, `acs:300-343`, `acs:410-420` | Acquis conforme (code) | — |
| ACT-02 (e) inventaire Biens vide | La fiche (FAB, « y compris espace vide ») permet de créer le bien par `+`. | Si la racine Biens n'a aucun enfant visible, la fiche affiche seulement un message : **ni sélecteur, ni `+`** → aucune association possible, enregistrement impossible. | Actions | `acs:558-562` ; `atc:229-255` (parcours depuis les enfants de la racine) ; `eng:110-120` | Défaut d'intégration/accessibilité | D4. |
| ACT-02 (f) transaction / rollback doublon | Création atomique ; doublon → rollback. | `createAction`, `createActionWithNewSimpleGoods` sous `_run` ; unicité contrôlée dans la transaction. | Actions | `eng:2105-2124, 2165-2189, 2257-2315` | Acquis conforme (code) | — |
| ACT-02 (g) édition, retraits | Bien en lecture seule ; pas de `+` de branche ; pas de création d'emplacement. | `_canPickTarget` faux en édition ; nom du bien affiché seul ; `+` cible = mode nom. | Actions | `acs:82-83, 580-591` | Acquis conforme (code) | — |
| ACT-03 (a) balayage Biens → fiche | Préassocie le bien ; ne change pas l'objectif. | Slot dans le panneau RTL ; ouvre la fiche `fixedTarget` ; aucune écriture d'objectif. | Biens → Actions | `its:1680-1687` → `mns:698-704` → `acs:108-112` | Acquis conforme (code) | — |
| ACT-03 (b) sens du balayage | « Cran LTR ». | Le code place le slot dans le panneau **RTL** (droite → gauche), conformément à TAC-06 §2 et au contrat §3.3 (« Balayage gauche »). | Biens | `its:2749-2781` | Contradiction documentaire | D8. |

## REL-01 / REL-02 / REL-03

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| REL-01 création depuis un bien | Balayage « Créer une action » → fiche préassociée. | Voir ACT-03 (a). | Biens → Actions | `its:1680-1687` | Acquis conforme (code) | — |
| REL-02 (a) synchronisation | Identique à BIE-03. | Voir BIE-03 (y compris D1/D2). | Biens / Actions | `eng:2324-2374` | Acquis conforme (code) | Conformité SQLite seulement ; D1/D2 portées par BIE-03. |
| REL-02 (b) projection après enregistrement | La projection montre l'action actualisée. | `reloadActionsOnly` après fiche Bien et à l'entrée dans l'onglet. | Actions | `mns:640-643, 673-675` | Acquis conforme (code) | — |
| REL-03 (a) projection par `target_node_id` | Suivre renommage et déplacement. | Chemin rechargé par `getPath(targetId)`. | Actions | `atc:470-479` | Acquis conforme (code) | Voir ACT-01 (c). |
| REL-03 (b) pas de lien par homonymie | Jamais. | Association explicite (`_associateMatch`) seulement. | Actions | `acs:321-331` ; contrat §3.3 | Acquis conforme (code) | — |

## FIC-01 / FIC-02 / FIC-03

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| FIC-01 (a) fiches par type, validation moteur | Formulaires par type ; erreurs métier restituées. | Fiche unique paramétrée ; erreurs `InventoryException` mappées. | Tous | `ics:1225-1255` ; `acs:461-470` | Acquis conforme (code) | — |
| FIC-01 (b) indicateur | Non posé si fiche présentée ; levé à la 1re ouverture complète. | Créations par fiche : `false` ; ouverture en édition : `markSheetConsulted`. | Tous | `itc:935` ; `atc:564` ; `ics:463-471` ; `acs:153-161` | Acquis conforme (code) | — |
| FIC-02 (a) position | `+` = créer un emplacement ; flèches. | `InventoryParentField` + `_quickCreateLocation`. | Biens/Stock/À acheter | `ics:1630-1651, 1720-1735` | Acquis conforme (code) | — |
| FIC-02 (b) cible Action | `+` = mode nom ; retour sans perte ; édition lecture seule. | Conforme (hors D4). | Actions | `acs:300-319, 508-531` | Acquis conforme (code) | — |
| FIC-02 (c) titre jamais prérempli | Titre vide. | Conforme. | Actions | `acs:108-118` | Acquis conforme (code) | — |
| FIC-03 (a) roulette $ | — | Voir BIE-02 (e). | Biens | `inventory_valuation_field.dart` | Acquis conforme (code) | — |
| FIC-03 (b) durée 1..90 | Roulette 1..90. | Fiche et ligne : 1..90 + valeur legacy > 90 conservée. | Actions | `reminder_desired_time_selector.dart:64-104` ; `reminder_interval_edit_trailing.dart:45-49` | Acquis conforme (code) | — |
| FIC-03 (c) report en minutes | Roulette de report. | Non examiné (domaine RAP). | — | — | Non qualifié (hors chaîne examinée) | — |

## FIC-04 — Fiche Action : activation et configuration du rappel

Chaîne : `mns:738-762` → `acs` ; enregistrement `acs:356-391` → `atc:624` `updateAction` → `eng:2195` ; puis `eng:2805` `configureActionReminder` ; retrait `acs:191-217` → `eng:3049`.

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| FIC-04 §1 activation dans la fiche | Activer à la création et à la modification sans balayage ; défauts 7 j / 08:00. | Commandes affichées seulement si un rappel existe ; aucune activation en création ni en édition sans rappel. | Actions | `acs:622` `if (_reminder != null)` ; `acs:173-189` | Évolution approuvée à réaliser | Déjà en Annexe A ; confirmé. |
| FIC-04 §2 fréquence 1..90, legacy | 1..90 ; > 90 conservé sans réduction. | `legacyDays` ajouté à la roue. | Actions | `acs:629-635` ; `reminder_desired_time_selector.dart:83-94` | Acquis conforme (code) | Seulement pour un rappel existant. |
| FIC-04 §3 heure / minute | 00..23 / 00..59 ; défaut 08:00. | `ReminderDesiredTimeSelector` ; bornes moteur et CHECK SQLite. | Actions | `acs:642-648` ; `eng:3197-3205` ; `inventory_database.dart:471-472` | Acquis conforme (code) | Idem. |
| FIC-04 §4a validation / annulation | Validation inscrit ; annulation n'altère rien. | Valeurs écrites seulement à « Enregistrer » ; fermeture avec modifications → confirmation d'abandon. | Actions | `acs:219-242, 345-354, 374-386` | Acquis conforme (code) | — |
| FIC-04 §4b atomicité de l'enregistrement | Enregistrement cohérent (principes INV-02 / ingénierie §10). | Titre/précisions puis rappel = **deux transactions** ; si la seconde échoue, la première reste écrite et la fiche affiche une erreur générique. | Actions | `acs:368-386` | Insuffisance d'implémentation | D6. |
| FIC-04 §5 prochaine occurrence | Nouvelle ancre si l'intervalle change ; pas de rattrapage. | `resetAnchor = intervalChanged || reactivating` ; heure seule : ancre conservée. | Actions | `eng:3189-3240` | Acquis conforme (code) | Politique d'échéance (RAP-09) non relue. |
| FIC-04 §6 conservation | Titre/précisions ne réinitialisent pas le rappel ; changement d'objectif conserve le rappel. | `updateAction` ne touche pas `reminders` ; synchronisation en place. | Actions | `eng:2195-2239`, `eng:2344-2369` | Acquis conforme (code) | — |
| FIC-04 §7a restitution après changement d'objectif | Ligne, fiche, cloche, notification lisent la même configuration. | Notification native non reconcilée après réécriture du titre (BIE-03 §3b). | Notification | `eng:2355-2368` | Insuffisance d'implémentation | D2. |
| FIC-04 §7b restitution après renommage du bien | Idem. | Renommage par balayage → reconciliation (`eng:1568-1588`) ; renommage par **fiche** Bien (`updateAndOptionallyMove`) → aucune ; la notification garde l'ancien nom du bien (sous-titre). | Biens / notification | `eng:1538-1592` vs `eng:1459-1527` ; `eng:2733-2736` | Défaut de convergence | D3. |
| FIC-04 §8 retrait | Supprime rappel et planification, même avant l'enregistrement. | `deleteReminder` immédiat avec `cancelIds`. | Actions | `acs:191-217` ; `eng:3049-3058` | Acquis conforme (code) | — |
| FIC-04 (Q5) désactiver / réactiver / reporter | Non tranché. | Aucune commande ajoutée. | Actions | — | Arbitrage ouvert | Q5. |

## FIC-05 — Surfaces de fréquence

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| FIC-05 (1) tap trailing | Roulette 1..90 + ✓/× (arbre et cloche). | `_startReminderIntervalEdit` / `_commitReminderIntervalEdit` → `setReminderInterval` ; cloche idem. | Actions / cloche | `ats:402-436, 788-792` ; `bell_reminders_sheet.dart:236` | Acquis conforme (code) | — |
| FIC-05 (2) fiche | Roulette 1..90 aussi à l'activation. | Seulement si un rappel existe. | Actions | `acs:622` | Évolution approuvée à réaliser | Même écart que FIC-04 §1. |
| FIC-05 (3) cycle 1→3→7→14→30 | Ne pas réintroduire. | Aucun appelant d'interface ; code moteur résiduel. | — | `eng:2873-2883` | Disposition remplacée/non applicable | Dette déjà notée. |
| FIC-05 (4) panneau jours/semaines | Inatteignable. | Inatteignable (`reminderEligible ≡ false`). | — | `its:1707-1714, 2836-2842` | Acquis conforme (code) | Voir D9 pour la mention « contrat §4.4 = dette ». |

## OBJ-01 / OBJ-02 / OBJ-03 — Précisions et origine

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| OBJ-01 (a) puces sérialisées, restitution | `ActionNotes`, puces fiche / sous-ligne / bulle. | Éditeur multi-puces ; `ActionConsultationBody` partagé arbre + cloche. | Actions | `acs:84-86, 616-621` ; `action_consultation_body.dart:46-71` | Acquis conforme (code) | — |
| OBJ-01 (b) T1–T4 / plafond 2000 | Q6 ouvert. | Troncature silencieuse à 2000 maintenue. | Actions | `eng:2428-2437` | Arbitrage ouvert | Q6 ; déjà documenté. |
| OBJ-02 origine | `origin` persisté ; affichage sobre. | CHECK SQLite ; libellé « Objectif · … » ; drapeau plein/contour. | Actions | `inventory_database.dart:421-423` ; `action_consultation_body.dart:62-67, 83-84` | Acquis conforme (code) | — |
| OBJ-03 (a) manipulation individuelle | Ajout, retrait, édition, ordre conservé. | `TreeStrokePlusIcon`, `Icons.close`, contrôleurs ordonnés. | Actions | `action_notes_editor.dart:10-103` ; `acs:128-139` | Acquis conforme (code) | — |
| OBJ-03 (b) sans sous-tâches ; enregistrable sans précision | Pas de cases ; zéro point valide. | Conforme (`clearNotes` si vide). | Actions | `acs:365-373` | Acquis conforme (code) | — |

## REC-01 / REC-02 — Recherche et historique

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| REC-01 (a) recherche par espace | Filtres moteur, espace isolé. | Critère `space` imposé par le contrôleur de l'espace ; « À classer » vide exclu. | Biens/Stock/À acheter | `itc:586-591` → `eng:288-447` | Acquis conforme (code) | Pertinence des résultats non observée. |
| REC-01 (b) AppBar masquée sur Actions | Pas de recherche sur Actions. | Condition `!_isActions`. | Actions | `mns:931-940` | Acquis conforme (code) | — |
| REC-02 historique | Écrans distincts selon l'espace. | Stock → mouvements ; À acheter → achats/abandons ; Biens → retirés. Menu absent sur Actions. | Biens/Stock/À acheter | `mns:464-500, 962-966` | Acquis conforme (code) | — |

## INV-03 — Garde-fou retrait sous actions (interaction demandée)

| ID (disposition) | Attendu | Constaté | Espaces | Mécanismes | Classification | Limites |
|---|---|---|---|---|---|---|
| INV-03 refus de retrait / suppression | Refus si des actions existent dans le sous-arbre ; message. | `_requireNoActionsInSubtree` dans `withdrawItem` et `deleteNodePermanently`, plus FK `ON DELETE RESTRICT` ; message `nodeHasActionsError`. | Biens | `eng:2006-2007, 2041-2042, 2453-2464` ; `inventory_database.dart:419-420` ; `its:576, 629` | Acquis conforme (code) | — |

---

## Divergences

| # | Exigence | Attendu | Constaté | Conditions | Preuve | Cause | Interdépendances | Gravité |
|---|---|---|---|---|---|---|---|---|
| D1 | BIE-03 §5, REL-02, RAP-10, contrat §4.8 / §8 | Passer un objectif à Aucun retire l'action et son rappel, **et** annule la planification Android. | Lignes `actions`/`reminders` supprimées (cascade), mais aucun `cancelIds` émis ; alarme native et pastille de cloche non actualisées jusqu'au prochain démarrage (`reconcileAll`). Même lacune pour la suppression d'un conflit d'origine. | Action d'objectif portant un rappel actif ; passage à Aucun par la fiche Bien ; application gardée en mémoire jusqu'à l'échéance. | Lecture `eng:2333-2353` (pas d'émission) vs `eng:2241-2255` (`deleteAction` émet) ; `eng:3312-3330` ; `reminder_scheduler.dart:274-348` ; `inventory_app.dart:73` ; `mns:183-192` (pas de reconcile au resume). | **Absence d'émission : démontrée.** Tir effectif d'une notification orpheline : hypothèse forte (planification native autonome), non observée. | RAP-12, RAP-04 (cloche), FIC-04 §7. | Majeure |
| D2 | BIE-03 §3, FIC-04 §7 | Après changement d'objectif, la notification montre le nouveau titre. | Titre réécrit en SQLite sans reconciliation ciblée ; notification native avec l'ancien titre (« Vendre » au lieu de « Donner ») jusqu'au démarrage suivant. | Action d'objectif avec rappel actif ; changement d'objectif. | `eng:2355-2368` vs `eng:2225-2233` ; `reminder_scheduler.dart:431-444`. | Démontrée (absence d'émission) ; effet visuel non observé. | RAP-05. | Mineure |
| D3 | FIC-04 §7, IDN-04 (parcours complémentaires) | Renommer un bien met à jour la notification quel que soit le parcours. | Balayage « Renommer » reconcilie ; fiche Bien ne reconcilie pas. | Bien cible d'une action à rappel actif, renommé via la fiche. | `eng:1568-1588` vs `eng:1459-1527` ; sous-titre = nom du bien `eng:2733-2736`. | Démontrée (deux chemins d'écriture non convergents). | REL-03 (projection, elle, à jour). | Mineure |
| D4 | ACT-02, FIC-02 | La fiche Action ouverte par le FAB permet de créer le bien par `+` (mode nom), y compris sans bien existant. | Si Biens n'a aucun nœud visible sous la racine, seul un message s'affiche : pas de sélecteur, donc pas de `+` ; l'action ne peut pas être enregistrée depuis Actions. | Inventaire Biens vide (ou seulement « À classer » vide). | `acs:553-578` ; `atc:229-255` ; `eng:110-120`. | Démontrée (branche `_targets.isEmpty` sans `+`). | DON-05, IDN-04. | Mineure (contournement : créer d'abord un bien dans Biens) |
| D5 | BIE-07, BIE-08 | Conversion et déplacement dans une même validation. | Contenant sous la racine converti en simple **et** déplacé vers un emplacement en une validation → refus ; il faut deux enregistrements. | Fiche Bien en édition : choisir d'abord un nouvel emplacement, puis basculer en simple. | `eng:1483-1485` avant `eng:1523-1525` ; `eng:1649-1655` ; `ics:276-290`. | Démontrée (ordre des écritures). | — | Mineure (aucune donnée altérée) |
| D6 | FIC-04 §4, INV-02 / ingénierie §10 | Enregistrement de la fiche Action cohérent : tout ou rien, ou état restitué clairement. | `updateAction` puis `configureActionReminder` dans deux transactions ; un échec de la seconde laisse titre/précisions écrits avec un message d'erreur générique. | Modification simultanée du texte et du rappel, échec du second appel. | `acs:368-386`. Schéma analogue : fiche Bien + documents (`ics:1131-1184`), création Stock + niveau (`ics:1013-1033`). | Démontrée (structure) ; probabilité d'échec faible. | — | Mineure |
| D7 | ACH-03 (partiel), OUV-09 | Acquisitions partielles successives possibles vers Biens. | La 1re crée un bien actif portant le nom du besoin ; toute acquisition suivante vers Biens est refusée (`duplicateGoodsName`). Seuls contournements : renommer le bien ou le besoin, ou choisir Stock. | Besoin de quantité > 1, acquisitions partielles vers Biens. | `eng:806-810, 825` ; test `purchase_engine_test.dart:~156-168` (refus homonyme). | Démontrée. Conséquence de OUV-09, **non décrite** dans OUV-09 ni ACH-03. | ACH-03, LIN-02, contrat §3.6. | Majeure (à arbitrer par le propriétaire ; ne pas fusionner silencieusement) |
| D8 | ACT-03 | Sens du balayage cohérent entre les références. | ACT-03 dit « Cran LTR » ; TAC-06 §2 et le contrat §3.3 placent « Créer une action » dans le panneau RTL / balayage gauche. Le code suit TAC-06. | — | Référentiel l.1198 vs l.790-791 ; contrat l.106 ; `its:2749-2781`. | Démontrée (rédaction). | REL-01. | Mineure (documentaire) |
| D9 | BIE-03 (Justification), §21 Q2, FIC-05 (4), §21 « Dettes doc » | Le référentiel décrit l'état réel du contrat. | Le référentiel affirme que le contrat §3.4 dit encore « supprimer puis recréer » (Q7) et que §4.4 décrit la durée en semaines ; la copie de travail du contrat porte déjà l'in-place (§3.4, l.149-154) et 1..90 (§4.4, l.275-281). | Contrat modifié **non commité** (`git status` : `M`). | Référentiel l.1033, 2902, 2510, 2924 vs contrat l.149-154, 275-281. | Démontrée ; origine probable : chantier documentaire parallèle non consolidé (hypothèse). | Annexe A, INDEX. | Mineure (documentaire) |
| D10 | BIE-02 vs TAC-04 §5, TAC-11 §5, UX-01 | Une règle unique sur la valorisation initiale. | BIE-02 : « aucune ≠ 0 $ », « Incorrect : forcer 0 $ », « ne pas inventer 0 $ ». TAC-04/11 + UX-01 : 0 $ initial en création. Le code applique 0 $ pré-sélectionné et retirable. | Création d'un bien (fiche ou triple clic). | Référentiel l.1016-1026 vs l.735, 2775 ; `extract-v2.md:41` ; `ics:443-449`. | Démontrée (rédaction) ; lecture conciliable : défaut explicite, retirable, distinct de « aucune ». | BIE-02, TAC-04, TAC-11. | Mineure (documentaire) |

**Observations d'hygiène hors divergence (sans gravité) :** commentaire mal placé « Present only when a reminder already exists » au-dessus de `_preservedBarcodeRef` (`ics:77`) ; repli `title ?? target.name` sans appelant qui l'emploie (`atc:568`).

## Synthèse par classification (105 dispositions)

| Classification | Nombre |
|---|---|
| Acquis conforme (code) | 81 |
| Insuffisance d'implémentation | 5 (BIE-03 §3b, §5b ; BIE-07 c ; FIC-04 §4b, §7a) |
| Défaut d'intégration/accessibilité | 1 (ACT-02 e) |
| Défaut de convergence | 1 (FIC-04 §7b) |
| Différence justifiée | 1 (ACT-02 c) |
| Évolution approuvée à réaliser | 3 (ACH-02 ; FIC-04 §1 ; FIC-05 (2)) |
| Disposition remplacée/non applicable | 2 (RET-05 ; cycle FIC-05 (3)) |
| Contradiction documentaire | 3 (BIE-02 c ; BIE-03 Q7 ; ACT-03 b) — D9/D10 détaillent |
| Arbitrage ouvert | 4 (OUV-08 ; OUV-09 ; Q5 ; Q6) |
| Non qualifié | 4 (BIE-05 d ; ACH-03 g ; ACT-01 c ; FIC-03 c) |

**Verdict :** périmètre métier largement implémenté et cohérent au niveau SQLite/Engine (transactions, gardes INV-03, BIE-08, unicité, in-place objectif). Les écarts nouveaux portent surtout sur la **réconciliation de la planification OS** hors des méthodes de rappel (D1 majeure, D2/D3 mineures), un **blocage d'acquisitions partielles successives vers Biens** à arbitrer (D7), et un **défaut d'accessibilité en inventaire vide** (D4). Aucune qualification technique ni sur appareil n'a été réalisée.
