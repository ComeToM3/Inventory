# V4-REF-09 — Matrice cumulative de qualification

**Date :** 17 décembre 2026 · **Mandat :** V4-REF-09 · **Rapport :** [`v4-ref-09-qualification-cumulative-patrimoine.md`](../v4-ref-09-qualification-cumulative-patrimoine.md)  
**Base de couverture :** les 123 identifiants des sections 1 à 20 et des entrées C1 du [référentiel fonctionnel permanent](../../inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md). La section 21 (`RET`/`REP`/`OUV`) est appliquée comme filtre : les dispositions remplacées ne sont pas qualifiées comme exigences.  
**Sources examinées :** commit `5379791`. `lib/`, `android/`, `test/` et `pubspec.yaml` sont identiques à `c01d7b1`. Version `2.0.0+6196`, schéma 25, sauvegarde format 2 / données 10.

## Lecture

**Niveaux de preuve** (`.cursor/rules/inventory-project.mdc` §7) :
- **I** : implémentation présente et chaîne d’exécution examinée par lecture de code. C’est le niveau « fonctionnalité intégrée » quand l’appelant depuis un parcours réel est cité.
- **T** : qualification technique. La suite existante a été exécutée le 17 décembre 2026 (248 réussis, 4 ignorés, 3 échecs de tests périmés) ; une ligne marquée T n’affirme que la couverture des assertions existantes.
- **H** : preuve historique, c’est-à-dire une observation ou une réception consignée dans un rapport antérieur. Elle n’est pas rejouée.
- **P** : observation physique actuelle. **Aucune** n’a été réalisée : l’appareil n’était pas connecté.

**Classifications :**
- **AC** : acquis conforme au niveau indiqué ;
- **REG** : régression démontrée ;
- **II** : insuffisance d’implémentation ;
- **DI** : défaut d’intégration ou d’accessibilité ;
- **DC** : défaut de convergence ;
- **DJ** : différence justifiée ;
- **EA** : évolution approuvée à réaliser ;
- **RP** : disposition remplacée ou non applicable ;
- **CD** : contradiction documentaire ;
- **AO** : arbitrage ouvert ;
- **NQ** : non qualifié.

**État d’un identifiant :**
- **Conforme (I)** : toutes les dispositions examinées sont AC, DJ ou RP.
- **Partiel** : au moins une disposition présente une divergence (II, DI, DC, CD) ou une composante NQ déterminante.
- **EA** : l’essentiel de l’écart relève d’une évolution approuvée.
- **NQ** : l’identifiant n’est pas qualifiable par les moyens disponibles.

« Conforme (I) » ne vaut ni observation, ni qualification sur appareil, ni réception.

Le détail disposition par disposition (environ 370 dispositions, avec fichier:ligne et appelants) figure dans les inspections de travail [`inspections/`](inspections/), lots A à E. Les constats déterminants ont été revérifiés directement (voir le rapport, §3). **En cas d’écart de classification, la présente matrice prévaut.** C’est notamment le cas pour `ARB-06b`/`ARB-18b`, classés DC dans le lot A et EA ici, parce que `RET-18` est remplacé par une décision non encore réalisée. Les divergences sont décrites dans le [registre](registre-divergences.md) (identifiants `D09-nn`).

---

## 1. Identité et principes (IDN)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| IDN-01 | Mémoire matérielle externe, sans agenda | Quatre espaces ; Actions sans échéance ni statut | Tous | `main_navigation_screen.dart:32-39` ; table `InventoryActions` | I | AC | Principe d’usage | — |
| IDN-02 | Pas de fonctionnalité spéculative | Aucun mécanisme réseau, synchro ou onboarding trouvé | Tous | Lot A ; INV-04 | I | **NQ** | Critère de gouvernance, non démontrable par lecture | — |
| IDN-03 | Socle arborescent commun | Géométrie, session, ancrage, centrage, surfaces : **partagés**. Compactage privé à Actions ; icon-only encore actif | Tous | `lib/app/tree/*` utilisé par les deux écrans | I | **Partiel** (AC + EA) | — | D09-01, D09-02 |
| IDN-04 | Parcours complémentaires, mêmes règles | Raccourcis et fiches passent par les mêmes contrôleurs et le même moteur. Rappel : fiche sans activation. Valorisation : ✓ inline intouchable | Tous | Lot B §IDN-04 | I | **Partiel** (AC + EA + II) | — | D09-03, D09-15 |

## 2. Modèle de données (DON)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| DON-01 | `nodes`, schéma 25, écriture par Engine | Conforme | B S A | `inventory_database.dart:585` ; `inventory_engine.dart:482` | I, T | AC | Deux tests du schéma échouent par péremption (attendent 21) | D09-32 |
| DON-02 | Trois racines permanentes protégées | Conforme | B S A | `ensurePermanentRoot` ; `permanentRootProtected` | I, T | AC | — | — |
| DON-03 | Action liée à un bien, sans échéance | Conforme | Act | `inventory_database.dart:387-415` | I, T | AC | — | — |
| DON-04 | Un rappel par action ; cascade ; nœuds legacy non configurables | Conforme, sauf la cascade par changement d’objectif, qui n’annule pas la planification Android | Act | Index unique partiel ; `inventory_engine.dart:2333-2341` | I, T | **Partiel** (AC + DC) | Effet natif non observé | D09-04 |
| DON-05 | « À classer » système, en tête, protégé | Conforme | B, Act | `inventory_engine.dart:1405-1408, 2034-2038` | I | AC | — | — |
| DON-06 | Indicateur fiche non consultée, slot fixe, levé à la fiche | Conforme ; ni la cloche, ni la sous-ligne, ni la notification ne le lèvent | Tous | `TreeUnconsultedIndicator` ; `markActionSheetConsulted` | I | AC | — | — |

## 3. Grammaire arborescente (ARB)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| ARB-01 | Niveaux, indentation 16, plafond à 5 | Constantes partagées | Tous | `tree_hierarchy.dart:21-35` | I, T | AC | Rendu non observé | — |
| ARB-02 | Axe de guide, coude 11 dp | Conforme | Tous | `tree_hierarchy.dart:87-102` | I | AC | Idem | — |
| ARB-03 | Traits 1,2, rails coupés | Conforme | Tous | `tree_hierarchy.dart:114-286` | I, T | AC | Idem | — |
| ARB-04 | Ouverture et repli progressifs ; révélation Actions distincte | Conforme | Tous | `inventory_tree_controller.dart:211-236` ; `actions_tree_controller.dart:388-410` | I | AC | — | — |
| ARB-05 | Compactage `A › B › C` dans les quatre espaces | Actions : réalisé. Biens, Stock, À acheter : **absent** | Tous | `actions_tree_screen.dart:905-983` (privé) | I | **EA** | — | D09-01 |
| ARB-06 | Titre, icône et `(N)` conservés au déploiement | Biens, Stock, Actions : conformes. À acheter : `toBuyIconOnly` masque titre et compteur | A | `inventory_tree_screen.dart:2208-2209, 2335-2344` | I | **EA** | — | D09-02 |
| ARB-07 | API de compteurs directs | Conforme | Tous | `directChildCount` dans les deux contrôleurs | I | AC | — | — |
| ARB-08 | Sous-ligne unique, fermetures automatiques | Conforme, sauf le tap dans le vide, qui ne ferme rien | Tous | `tree_interaction_coordinator.dart:118-190` | I | AC (réserve) | — | D09-18 |
| ARB-09 | Zones A/B/C, Zone C réservée | Conforme | Tous | `tree_hierarchy.dart:44-50` | I | AC | — | — |
| ARB-10 | Police 15, paddings, hauteur minimale 40 | Conforme | Tous | `tree_hierarchy.dart:54-65` | I, H | AC | Rendu non observé (H : UX-04) | — |
| ARB-11 | Centrage des arbres courts sans saut | Mécanisme partagé, garde `holdTreeAnchor` | Tous | `tree_resting_align.dart` | I, H | AC | Absence de saut non observée | P |
| ARB-12 | Ancrage Y, clés d’identifiant nu | Conforme ; `path-…` déjà pris en charge | Tous | `tree_row_y_anchor.dart:9-69` | I, H | AC | Idem | P |
| ARB-13 | Défilement clampé, verrous, padding 88 | Conforme | Tous | Deux écrans | I | AC | — | — |
| ARB-14 | États vide, erreur, chargement | Conforme | Tous | `tree_empty_message.dart` | I | AC | — | — |
| ARB-15 | Composition hiérarchique 60/51–79/11 | Conforme ; `nestBoost` partagé | Tous | `tree_zone_surface.dart:99-133, 287-345` | I, T, H | AC | Rendu non observé | — |
| ARB-16 | Règles de formation des chaînes | Actions : conforme. Autres espaces : absentes | Tous | `actions_tree_screen.dart:905-983` | I | **EA** | — | D09-01 |
| ARB-17 | Déploiement progressif Actions | Conforme | Act | `actions_tree_controller.dart:311-421` | I | AC | — | — |
| ARB-18 | Compteurs, règles opérationnelles | Conforme, sauf À acheter déplié (compteur masqué) | Tous | `inventory_tree_screen.dart:2360-2369` | I | **EA** (partie À acheter) | — | D09-02 |
| ARB-19 | Contenu de la sous-ligne par espace | `InventoryInlineSheet` présent ; corps non relu | Tous | `inventory_tree_screen.dart:2843` ; `actions_tree_screen.dart:1562` | I (partiel) | **NQ** | Corps de `inventory_inline_sheet.dart` non examiné | Q-comp. |

## 4. Grammaire tactile (TAC)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| TAC-01 | Tap court : différé 350 ms, fermer puis agir | Conforme, avec deux écarts : tap sur une branche Actions sans fermeture du panneau ; repli d’un ancêtre qui masque un brouillon (hypothèse) | Tous | `inventory_tree_screen.dart:1228-1319` ; `actions_tree_screen.dart:173-320` | I, T | **Partiel** | Durées non ressenties | D09-13, D09-16 |
| TAC-02 | Appui moyen pendant le maintien (X1), exclusivités | X1 : norme = code. Renommage refusé au lieu d’être fermé ; Actions ferme le brouillon ; X2 non arbitré | Tous | Lot B §TAC-02 | I, T | **Partiel** (AC + II + DC + AO) | — | D09-10, D09-17, X2 |
| TAC-03 | Appui long et déplacement (Biens, Stock, À acheter) ; pas de drag en Actions | Conforme | B S A, Act | `inventory_tree_screen.dart:2449-2489` ; `inventory_tree_controller.dart:305-330` | I, T, H | AC | Arène gestuelle à observer (conflit d’armement C2) | P |
| TAC-04 | Triple clic, frère du même type, brouillon protégé | Biens, Stock, À acheter : conforme. Actions : champ parallèle, brouillon non protégé. La valorisation ferme le brouillon | Tous | Lot B §TAC-04 | I, T | **Partiel** | — | D09-10, D09-11, D09-19 |
| TAC-05 | Balayage LTR, matrice des slots | Conforme ; libellés Actions inexacts ; brouillon Actions fermé | Tous | `tree_gesture_policy.dart:36-53` ; `tree_swipe_row.dart` | I, T | **Partiel** (mineur) | — | D09-10, D09-14 |
| TAC-06 | Balayage RTL (objectifs, Créer une action, Acheter, Abandonner) | Conforme | B, A | `inventory_tree_screen.dart:2750-2793` | I | AC | — | — |
| TAC-07 | `N🔔` : roulette 1..90, ✓/× | Conforme ; cycle sans appelant ; libellé « Parcourir la fréquence » résiduel | Act, cloche | `reminder_interval_edit_trailing.dart:44-112` | I, T | AC (réserve) | Hit-test non observé | D09-25 |
| TAC-08 | Valorisation Zone B, niveau Stock | Cycles conformes ; **✓ de valorisation hors zone tactile** ; tap et appui moyen ouvrent l’édition (contradiction TAC-08/TAC-09) | B, S | `inventory_tree_screen.dart:2536-2556, 2663-2669` | I | **Partiel** (II + CD) | Non observé | D09-15, D09-29 |
| TAC-09 | Session d’interaction unique | Coordinateur partagé ; Actions n’intègre pas la synchronisation du brouillon ; aucun `clearTransientUi` au tap dans le vide | Tous | `tree_interaction_coordinator.dart` | I, T | **Partiel** | — | D09-10, D09-18 |
| TAC-10 | Validation et annulation inline | Biens, Stock, À acheter : conforme. ✓ de valorisation défectueux ; renommage Actions perd la saisie en échec | Tous | Lot B §TAC-10 | I | **Partiel** | — | D09-12, D09-15 |
| TAC-11 | Création rapide inline | Biens, Stock, À acheter : conforme. Actions : ligne parallèle, brouillon non protégé | Tous | Lot B §TAC-11 | I, T | **Partiel** | — | D09-10, D09-11 |
| TAC-12 | Seuil unique 56 dp, isolation du slop | Conforme | Tous | `tree_gesture_policy.dart:11-24` | I | AC | Gestes combinés (C3) non observés | P |
| TAC-13 | Panneau de balayage unique | Composant unique ; logique d’accrochage dupliquée dans les hôtes | Tous | `tree_swipe_row.dart` | I | AC (convergence mineure) | — | — |
| TAC-14 | Retrait et suppression exclusivement au balayage | Conforme | Tous | `inventory_tree_screen.dart:539-644` | I, T | AC | — | — |
| TAC-15 | Balayage d’espace dans la barre | Conforme | Tous | `main_navigation_screen.dart:807-830, 1022-1053` | I | AC | Ressenti non observé | — |

## 5–8. Espaces (BIE, STO, ACH, ACT)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| BIE-01 | Responsabilité Biens, unicité des noms | Conforme | B | `inventory_engine.dart:1873-1911` | I, T | AC | — | — |
| BIE-02 | Valorisation exclusive, aucune ≠ 0 $ | Conforme ; tension rédactionnelle sur le 0 $ initial | B | `inventory_engine.dart:1304-1323` ; `inventory_creation_screen.dart:443-449` | I, T | AC (+ CD) | — | D09-28 |
| BIE-03 | Objectifs : action d’origine, actualisation en place | Conforme en SQLite. Planification Android non annulée au passage à Aucun ; titre de notification non réaligné ; OUV-08 ouvert | B, Act | `inventory_engine.dart:2324-2374` | I, T | **Partiel** (AC + II + AO) | Test V4-13 sans assertion de rappel | D09-04, D09-05 |
| BIE-04 | Création (triple clic, `+`, sélecteur) | Conforme | B | Lot C §BIE-04 | I | AC | — | — |
| BIE-05 | Photo principale 320 px WebP | Conforme ; miniature de sous-ligne non relue | B | `goods_photo_store.dart:22-129` | I, T | AC | Capture réelle non exécutée | — |
| BIE-06 | Documents justificatifs | Conforme | B | `goods_document_store.dart` | I, T | AC | Ouverture Android non observée | — |
| BIE-07 | Conversion simple ↔ contenant | Conforme, sauf conversion et déplacement dans une même validation (refus) | B | `inventory_engine.dart:1483-1525, 1634-1668` | I | **Partiel** (II mineure) | — | D09-21 |
| BIE-08 | Pas de bien simple sous la racine | Conforme | B | Gardes moteur aux cinq points d’entrée | I, T | AC | — | — |
| STO-01 | Cinq niveaux, cycle, registre | Conforme | S | `stock_quantity.dart` ; `inventory_engine.dart:1096-1161` | I, T | AC | — | — |
| STO-02 | Pas de rappel Stock | Conforme | S | `reminderEligible ≡ false` | I | AC | — | — |
| STO-03 | Référence quantitative facultative | Conforme | S | `inventory_engine.dart:530-532` | I | AC | — | — |
| ACH-01 | Besoins, quantités, Acheter et Abandonner | Conforme | A | Lot C §ACH-01 | I, T | AC | — | — |
| ACH-02 | Identité des branches visible au déploiement | Icon-only toujours actif | A | `toBuyIconOnly` | I | **EA** | — | D09-02 |
| ACH-03 | Acquisition partielle ou complète, Biens ou Stock | Conforme ; homonyme refusé (OUV-09), ce qui **bloque les acquisitions partielles successives vers Biens** | A | `inventory_engine.dart:757-968` | I, T | **Partiel** (AC + AO) | Rappel legacy en partiel : norme ambiguë | D09-23 |
| ACH-04 | Abandon | Conforme | A | `inventory_engine.dart:979-1011` | I, T | AC | — | — |
| ACT-01 | Projection dérivée | Conforme ; cohérence des caches après mutation structurelle non démontrée | Act | `actions_tree_controller.dart:153, 450-548` | I | AC (réserve NQ) | Observation requise | P |
| ACT-02 | FAB, fiche, association obligatoire | Conforme, sauf inventaire Biens vide : ni sélecteur ni `+`, enregistrement impossible | Act | `action_creation_screen.dart:553-578` | I, T | **Partiel** (DI mineur) | — | D09-20 |
| ACT-03 | Balayage Biens → Créer une action | Conforme (panneau RTL) ; l’entrée dit « LTR » | B | `inventory_tree_screen.dart:2749-2781` | I | AC (+ CD) | — | D09-27 |
| ACT-04 | Sœur au triple clic | Création conforme ; brouillon non protégé | Act | `actions_tree_screen.dart:236-255` | I | **Partiel** | — | D09-10 |
| ACT-05 | Pas de drag Actions | Conforme | Act | Absence de `LongPressDraggable` | I, T | AC | — | — |
| ACT-06 | Révélation et compactage Actions | Conforme | Act | `actions_tree_screen.dart:904-1002` | I, T | AC | Révélation non observée | P |
| ACT-07 | Commandes de ligne Actions | Conforme | Act | `actions_tree_screen.dart:1491-1579` | I, T | AC | — | — |

## 9. Relations (REL)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| REL-01 | Biens → Actions (création) | Conforme | B → Act | `inventory_tree_screen.dart:1680-1687` | I | AC | — | — |
| REL-02 | Objectifs → Actions | SQLite conforme ; planification Android et notification non réalignées | B → Act | Voir BIE-03 | I, T | **Partiel** | — | D09-04, D09-05 |
| REL-03 | Actions → Biens par identité | Conforme | Act | `getPath(targetId)` ; association explicite | I | AC | — | — |
| REL-04 | À acheter → Biens/Stock | Conforme | A | Voir ACH-03 | I, T | AC | — | — |
| REL-05 | Cloche transversale, pastille | Conforme ; rafraîchissement après un « Vu » natif à confirmer | Tous | `main_navigation_screen.dart:199-209, 911-930` | I, T | AC (réserve) | — | R-03 |

## 10. Fiches et sélecteurs (FIC)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| FIC-01 | Fiches par type, indicateur | Conforme | Tous | Lot C §FIC-01 | I, T | AC | — | — |
| FIC-02 | Sélecteur hiérarchique pas-à-pas | Conforme, sauf inventaire Biens vide en Actions | Tous | `InventoryHierarchyStepSelector` | I, T | AC (+ DI, cf. ACT-02) | — | D09-20 |
| FIC-03 | Roulettes métier | Dollars et 1..90 conformes ; roulette de report : surface notification seulement | B, Act | Lot C §FIC-03 | I, T | AC | Report : voir RAP-02 | — |
| FIC-04 | Fiche Action : activation et configuration du rappel | Configuration d’un rappel existant conforme. **Activation absente.** Enregistrement en deux transactions ; restitution Android incomplète | Act | `action_creation_screen.dart:622` | I | **EA** (+ II) | — | D09-03, D09-22, D09-05, D09-06 |
| FIC-05 | Surfaces de fréquence distinctes | Ligne et cloche conformes ; fiche seulement pour un rappel existant ; cycle et panneau inatteignables | Act | Lot D §FIC-05 | I | **EA** (fiche) | — | D09-03, D09-25 |

## 11. Objectifs et précisions (OBJ)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| OBJ-01 | Précisions multi-puces restituées | Conforme ; plafond de 2000 tronqué silencieusement (Q6) | Act | `action_consultation_body.dart` ; `inventory_engine.dart:2428-2437` | I, T | AC (+ AO Q6) | — | Q6 |
| OBJ-02 | Origine d’action | Conforme | Act | CHECK SQLite ; libellé « Objectif · … » | I, T | AC | — | — |
| OBJ-03 | Manipulation individuelle des précisions | Conforme | Act | `action_notes_editor.dart` | I | AC | — | — |

## 12. Rappels et notifications (RAP)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| RAP-01 | Récurrence en jours, défaut 7, nouvelle ancre | Conforme ; activation depuis la fiche absente | Act | `reminder_policy.dart:9-78` ; `inventory_engine.dart:3207-3231` | I, T | AC (+ EA) | — | D09-03 |
| RAP-02 | Report en minutes, journée civile | Politique conforme (Dart et Kotlin). Seule surface : action « Reporter » de la notification, lancée par un récepteur | Act | `ReminderActionReceiver.kt:28-37` ; `targetSdk = 36` | I, T | **NQ** (risque) | Blocage Android 12+ possible (hypothèse) ; in-app = Q5 | D09-08, Q5 |
| RAP-03 | Axes orthogonaux | Conforme, sauf « Consulter » depuis la notification, qui n’acquitte pas | Act | Lot D §RAP-03 | I, T | **Partiel** (DI) | — | D09-07 |
| RAP-04 | Cloche : décision G, pastille, bulle | Conforme (sans plafond d’âge, une entrée par rappel, Vu et Consulter, pas de Reporter) | Tous | `inventory_engine.dart:2565-2621` ; `bell_reminders_sheet.dart` | I, T | AC | Rendu non observé ; commentaire J0–J2 résiduel | D09-25 |
| RAP-05 | Notifications Android | Canal, mode persistant, groupe, alarme exacte avec repli : conformes. Le tap mène à la sous-ligne, pas à la fiche. Consulter et Reporter : NQ | Act | Lot D §RAP-05 | I | **Partiel** (DI + NQ) | Livraison réelle non observée | D09-07, D09-08 |
| RAP-06 | Activation par balayage (7 j, 08:00) | Conforme ; seule porte effective | Act | `actions_tree_screen.dart:257-279` | I, T | AC (+ EA) | — | D09-03 |
| RAP-07 | Acquittement de l’attention | Bulle et fiche conformes ; notification « Consulter » sans acquittement | Act | `action_creation_screen.dart:106` ; `main_navigation_screen.dart:315-420` | I, T | **Partiel** (DI) | — | D09-07 |
| RAP-08 | Bulle, composition et interactions | Conforme ; sous-ligne repliée après une édition (réserve) | Cloche | `bell_reminders_sheet.dart` | I | AC (réserve) | — | R-04 |
| RAP-09 | Heure souhaitée et ancrage | Conforme ; cas limite où l’heure déplacée après un acquittement fait réapparaître l’attention | Act | `inventory_engine.dart:3211-3231` | I, T | **Partiel** (II mineure) | Déduit du calcul | D09-09 |
| RAP-10 | Désactivation et retrait | Retrait par la fiche et suppression manuelle conformes ; retrait par objectif sans annulation Android ; désactivation = Q5 | Act | `inventory_engine.dart:2241-2255, 2333-2341` | I, T | **Partiel** (DC + AO) | — | D09-04, Q5 |
| RAP-11 | Occurrences et décomptes | Conforme ; « Pertinent » persiste après acquittement (réserve du contrat) | Act | `app_strings.dart:98-158` | I, T | AC (réserve) | — | R-02 |
| RAP-12 | Replanification et réconciliation | Conforme pour les API de rappel, le démarrage, la restauration et le boot. Exceptions : synchronisation d’objectif et renommage par la fiche Biens | Act | `inventory_engine.dart:3312-3330` | I, T | **Partiel** (DC) | — | D09-04, D09-06 |

## 13–14. Recherche, icônes, linguistique (REC, ICO, LIN, MED)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| REC-01 | Recherche par espace, absente en Actions | Conforme | B S A | `inventory_engine.dart:288-447` | I | AC | Pertinence non observée | — |
| REC-02 | Historique par espace | Conforme | B S A | `main_navigation_screen.dart:464-500` | I | AC | — | — |
| ICO-01 | Catalogue et résolveur, priorités, abstention | Conforme | Tous | `inventory_icon_resolver.dart:138-325` | I, T | AC | — | — |
| ICO-02 | Sources locales et licences | Conforme | Tous | `pubspec.yaml:38-42` | I, T | AC | Planches non réexaminées | — |
| ICO-03 | Gouvernance lexicale | Conforme | Tous | Dictionnaire statique | I, T | AC | Sondage C2 : sortie actuelle ≠ annexe historique (évolution du résolveur, sans contre-norme) | D09-33 |
| ICO-04 | Choix manuel `icon_key` | Conforme | Tous | `inventory_icon_picker_sheet.dart` | I, T | AC | — | — |
| ICO-05 | Rendu du leading | Code : 18 dp, glyphe seul, photo en sous-ligne (cohérent avec BIE-05). ICO-05 dit 22×22 avec photo | Tous | `inventory_node_leading.dart:12-152` | I | **CD** | — | D09-26 |
| LIN-01 | Orthographe d’affichage, stockage intact | Conforme | Tous | `inventory_name.dart` ; `title_orthography.dart` | I, T | AC | — | — |
| LIN-02 | Unicité des noms de biens | Conforme | B | `uniquenessKey` ; `duplicateGoodsName` | I, T | AC | — | — |
| LIN-03 | Interprétation des titres | Conforme | Tous | `title_linguistics.dart` | I, T | AC | — | — |
| LIN-04 | Élection du concept principal | Conforme | Tous | `inventory_icon_resolver.dart` | I, T | AC | — | — |
| MED-01 | Correspondance titre ↔ icône | Conforme | Tous | Couleur et résolution partagées | I, T | AC | — | — |

## 15–19. Graphique, navigation, persistance, paramètres, démarrage

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| CHR-01 | 21 harmonies, 4 familles, 15 claires et 6 sombres | Conforme (comptage du registre) | Tous | `chromatic_harmony.dart:26-61, 149-641` | I, T, H | AC | Rendu de 21 harmonies × 4 espaces non observé | P |
| CHR-02 | Composition territoriale | Conforme | Tous | `tree_zone_surface.dart` | I, T, H | AC | Idem | P |
| CHR-03 | AppBar = navigation = dominante | Conforme | Tous | `app_theme.dart:77-307` | I, T, H | AC | Idem | P |
| CHR-04 | Rôles titres, icônes, surfaces | Conforme | Tous | `chromatic_harmony.dart:682-717` | I, T | AC | — | — |
| CHR-05 | Continuité de démarrage | Conforme | — | `HarmonyLaunchCache` Dart et Kotlin ; 21 `LaunchTheme` | I, H | AC | Splash OEM non observé | P |
| NAV-01 | Quatre destinations, `IndexedStack` | Conforme | Tous | `main_navigation_screen.dart:982-988` | I | AC | — | — |
| NAV-02 | Conservation des contextes et saisies | Conforme, sauf le brouillon sœur Actions, perdu au changement d’espace | Tous | `actions_tree_screen.dart:117-128` | I | **Partiel** | — | D09-10 |
| NAV-03 | Navigation rappel → fiche | Cloche : conforme. Notification : sous-ligne sans fiche ni acquittement ; rien si la feuille n’est pas visible | Act | `main_navigation_screen.dart:315-420` ; `actions_tree_screen.dart:323-350` | I | **Partiel** (DI) | — | D09-07 |
| SAU-01 | SQLite Drift, schéma 25, migrations | Conforme ; OUV-06 ouvert | — | `inventory_database.dart:585-624` | I, T | AC (+ AO) | Migrations non rejouées sur données réelles | — |
| SAU-02 | Sauvegarde `.invbackup` format 2 / données 10 | Conforme (journal, reprise, `cancelAll` et `reconcileAll`) | — | `backup_contract.dart` ; `backup_restorer.dart` | I, T | AC | Aller-retour sur fichier réel non observé | P |
| SAU-03 | Préférences d’apparence | Conforme | — | `appearance_preferences.dart:56-76` | I | AC | — | — |
| PAR-01 | Écran Paramètres | Conforme | — | `settings_screen.dart` | I | AC | — | — |
| DEM-01 | Démarrage à froid chromatique | Conforme | — | `main.dart:10-16` ; `MainActivity.kt:61-95` | I, H | AC | — | P |
| DEM-02 | Package, `allowBackup=false` | Conforme | — | `build.gradle.kts:17, 28` ; manifeste | I | AC | — | — |

## 20. Invariants et messagerie (INV, MSG)

| ID | Attendu | État constaté | Espaces | Mécanismes et preuves | Niv. | Classif. | Limites | Suite |
|---|---|---|---|---|---|---|---|---|
| INV-01 | Pas de dates métier | Conforme | Act | Schéma sans échéance | I | AC | — | — |
| INV-02 | Écriture métier par l’Engine | Conforme | Tous | Recherche des écritures Drift dans `lib/app` : préférence d’apparence seulement | I | AC | — | — |
| INV-03 | Garde-fou de retrait sous actions | Conforme | B | `_requireNoActionsInSubtree` ; FK `RESTRICT` | I, T | AC | — | — |
| INV-04 | Local, hors ligne | Conforme (aucune permission `INTERNET`, aucune dépendance réseau) | — | Manifeste ; `pubspec.yaml` | I | AC | — | — |
| INV-05 | Colonnes retirées de l’UI conservées | Conforme, sauvegarde comprise | B | `inventory_database.dart:76-85` ; codec | I, T | AC | — | — |
| MSG-01 | Messagerie in-arbre, sans info-bulle | Conforme ; info-bulle sur le FAB Actions | Tous | `main_navigation_screen.dart:780` | I | AC (écart mineur) | — | D09-24 |

---

## Synthèse quantitative

Dénominateur : **123 identifiants**. Une ligne « AC (réserve) » ou « AC (+ CD/AO) » est comptée Conforme, car la réserve ne porte pas sur le comportement exigé.

| État | Nombre | Part |
|---|---:|---:|
| Conforme au niveau inspection (I), dont 48 avec un test existant exécuté (T) | 87 | 71 % |
| Partiel (divergence ou composante non qualifiée déterminante) | 25 | 20 % |
| Évolution approuvée dominante (EA) | 7 | 6 % |
| Contradiction documentaire dominante (CD) | 1 | 1 % |
| Non qualifié (NQ) | 3 | 2 % |
| Régression démontrée | 0 | 0 % |
| **Couvert par un examen de code** | **123** | **100 %** |
| Couvert par une observation physique actuelle | **0** | **0 %** |

Des identifiants classés Conforme portent des réserves P (observation requise) : ARB-11, ARB-12, TAC-03, TAC-12, ACT-01, ACT-06, CHR-01 à 03, CHR-05, SAU-02, DEM-01.

---

## Complément V4-REF-09-C1 — Observations physiques du 17 décembre 2026

**Rapport :** [`v4-ref-09-c1-complement-qualification-physique-etat-initial.md`](../v4-ref-09-c1-complement-qualification-physique-etat-initial.md) · **Journal :** [`c1-preuves/journal-observations.md`](c1-preuves/journal-observations.md)

**Version qualifiée :** `versionCode 14199`. Sa SHA-256 est identique à celle de l’APK compilé à partir des sources inspectées (voir le rapport C1, §1).

**Limites :**
- Les observations portent sur **l’espace Biens seulement**, avec l’harmonie active de l’appareil (non relevée). Elles ne valent pas pour les autres espaces, ni pour les autres harmonies.
- Elles ont été interrompues quand l’appareil a été repris par son propriétaire (journal, étape 18).
- Aucune écriture n’a été autorisée. Les lignes ci-dessus (V4-REF-09) restent la base. Ce tableau n’ajoute que les preuves **P** et l’état qui en résulte.

| ID | Observation physique | Conditions | Effet sur la qualification | État après C1 |
|---|---|---|---|---|
| ARB-01, ARB-02, ARB-03, ARB-10 | Niveaux indentés, axes de guide, coudes, compteurs `(N)`, montants en zone B, lignes de densité régulière | Biens, arbre de 7 lignes | Rendu conforme à l’inspection, dans Biens | Conforme (I + P partielle : Biens) |
| ARB-08 | La sous-ligne reste ouverte après deux taps dans le vide | Biens, sous-ligne de Chambre | Confirme D09-18 | Conforme (réserve **confirmée**) |
| ARB-11 | Arbre court centré verticalement au repos. Pendant la session (brouillon masqué), pas de recentrage après repli, ce qui est cohérent avec la garde `holdTreeAnchor` | Biens | Centrage observé ; absence de saut observée sur un repli | Conforme (I + P partielle) |
| ARB-19 | Sous-ligne d’un contenant Biens : total de valorisation (« 1 835 $ ») et crayon « Modifier » | Biens, Chambre | Contenu observé pour un contenant Biens seulement. Corps de `inventory_inline_sheet.dart` toujours non relu | **NQ** (partiellement observé) |
| TAC-01 | Tap court : replier et déplier conformes. Repli d’un ancêtre avec brouillon : brouillon masqué, conservé au redéploiement | Biens | **D09-16 confirmé**, sans perte de saisie | Partiel |
| TAC-04 | Triple clic : brouillon frère du même type, placé après le sous-arbre. Ouverture de la valorisation : brouillon non vide détruit | Biens, Chambre et Support | Biens conforme pour la création ; **D09-19 confirmé** | Partiel |
| TAC-05 | Panneau gauche-droite d’un contenant : « Renommer », « Retirer de l’inventaire », « Supprimer la fiche » | Biens, Support | Slots conformes dans Biens | Partiel (inchangé, écarts Actions non observés) |
| TAC-08 | Édition de valorisation : roulette 10 / 15 / 20 $ ; ✓ rendu en `[468,698][538,768]`, hors de la colonne du montant `[538..636]` et sur la zone du titre | Biens, Support | Position du ✓ observée. Réponse au toucher **non testée**, car elle implique une écriture non autorisée | Partiel (D09-15 partiellement qualifié) |
| TAC-09 | Le tap dans le vide ne ferme pas la sous-ligne. Le brouillon non vide est protégé contre le tap dans le vide. Pendant le masquage, l’appui moyen et le triple clic sont refusés sans signal | Biens | **D09-16 et D09-18 confirmés** | Partiel |
| REL-05 | Pastille chiffrée « 1 » sur la cloche | Biens | Présence observée ; rafraîchissement non testé | Conforme (réserve R-03 maintenue) |
| RAP-05 | Alarme exacte refusée ; repli inexact observé (`window=+1h`) | Système | Repli conforme à l’inspection | Partiel (inchangé) |
| RAP-12 | Démarrage à froid : 0 alarme en attente avant, 1 après | Système | Réconciliation au démarrage observée. **Nouveau constat D09-34** : aucune planification entre le 16 décembre 22:09 et l’ouverture du 17 décembre | Partiel |
| CHR-03 | Barre d’application et barre de navigation de la même dominante | Biens, harmonie non relevée | Observé pour une harmonie | Conforme (I + P partielle) |
| DEM-02 | Package `io.github.cometom3.inventory` installé ; `targetSdk 36` | Système | Confirmé | Conforme (I + P) |

**Couverture cumulative après C1** (dénominateur 123) :
- **Inspection de code :** 123 identifiants, inchangé.
- **Observation physique partielle :** 16 identifiants (ARB-01, 02, 03, 08, 10, 11, 19 ; TAC-01, 04, 05, 08, 09 ; REL-05 ; RAP-05, 12 ; CHR-03), auxquels s’ajoute DEM-02, confirmé par relevé système. Elles portent sur Biens et sur l’environnement Android ; aucune n’est exhaustive pour son identifiant.
- **Répartition des états :** inchangée (87 / 25 / 7 / 1 / 3). Aucune observation n’a contredit l’inspection.

---

## Suivi V4-REF-11 — Intégrité de planification des rappels (17 décembre 2026)

**Rapport :** [`v4-ref-11-integrite-continuite-planification-rappels.md`](../v4-ref-11-integrite-continuite-planification-rappels.md)

**Version qualifiée :** `versionCode 14200`. Les lignes ci-dessus restent la base ; ce tableau n’indique que l’état qui résulte de REF-11. Code non commité à la livraison.

| ID | Apport REF-11 | Preuves | État après REF-11 |
|---|---|---|---|
| BIE-03 | Passage à « Aucun » : annulation de la planification. Changement d’objectif : titre réaligné, mise à jour en place conservée | I, T, P (magasin natif, alarmes) | Conforme pour la planification ; délivrance du titre non observée ; OUV-08 inchangé |
| REL-02 | Idem | I, T, P | Conforme pour la planification ; D09-35 (affichage Actions) ouvert |
| DON-04 | La cascade par changement d’objectif annule désormais la planification Android | I, T, P | Conforme |
| RAP-10 | Retrait par objectif avec annulation immédiate observée | I, T, P | Conforme, sauf la désactivation (Q5, inchangé) |
| RAP-12 | Synchronisation d’objectif et renommage par la fiche réconcilient ; ré-armement à la mise à jour du paquet observé. D09-34 : cause non établie ; pas de réconciliation à la reprise à chaud (inchangé) | I, T, P | **Partiel** (continuité hors premier plan non observée) |
| RAP-05 | Alarme exacte toujours refusée ; repli inexact (`window=+1h`) ; restriction d’arrière-plan levée hors mandat (E-01) | P | Partiel (délivrance à observer le 18 décembre) |
| IDN-04 | Renommage inline et par fiche : même demande de planification et même présentation | T, P (magasin) | Convergence établie pour ce parcours |

---

## Suivi V4-REF-12 — Consultation et interaction des notifications (18 décembre 2026)

**Rapport :** [`v4-ref-12-consultation-interaction-notifications.md`](../v4-ref-12-consultation-interaction-notifications.md)

**Version qualifiée :** `versionCode 14201`. Code non commité à la livraison.

| ID | Apport REF-12 | Preuves | État après REF-12 |
|---|---|---|---|
| NAV-03 | Tap / Consulter depuis notification ouvre directement `ActionCreationScreen` (même depuis un autre espace et action masquée) | I, T, P (simulation `am start`) | Conforme (tests + simulation) ; arrière-plan réel à réceptionner |
| RAP-02 | `Reporter` cible `ReminderSnoozeActivity` directement (`PendingIntent.getActivity`), harmonisée sur la palette active (`HarmonyLaunchCache.chrome`, thème sombre `nocturne`) | I, P (`14200` réel, `14201` cache synchronisé) | Conforme en code ; réception visuelle `14201` en attente |
| RAP-03 | Paramètres temporels préservés lors de la consultation | T | Conforme |
| RAP-05 | Délivrance réelle du 18 déc. observée (`ad6b783a`, `attention=2026-12-18 08:00`) ; ré-armement `window=0` | P | Observé (D09-34) |
| RAP-07 | Distinction Consulter (ouvre fiche + acquitte) / Vu / Reporter / retrait préservée ; rappel inexistant ignoré sans recréation | I, T, P (simulation) | Conforme (tests + simulation) |

---

## Suivi V4-REF-13 — Sessions d'interaction, brouillons et continuité ergonomique (18 décembre 2026)

**Rapport :** [`v4-ref-13-consolidation-sessions-interaction-brouillons.md`](../v4-ref-13-consolidation-sessions-interaction-brouillons.md)

**Version installée :** `versionCode 14202` (suite `flutter test` : 262 / 4 / 0). Code REF-13 non commité à la livraison.

| ID | Apport REF-13 | Preuves | État après REF-13 |
|---|---|---|---|
| TAC-08 / IDN-04 | D09-15 : bouton `✓` de valorisation déplacé dans la `Row` (dans les bornes de hit-test) | I, T (suite) | Corrigé en code ; réception tactile `14202` en attente |
| TAC-09 / TAC-10 | D09-10, D09-12, D09-19 : protection des brouillons non vides et conservation sur erreur de renommage Actions | I, T (suite) | Corrigé en code ; réception physique en attente |
| TAC-01 / TAC-05 | D09-13 : fermeture du balayage feuille au tap sur branche Actions | I, T (suite) | Corrigé en code ; réception physique en attente |
| BIE-03 / REL-02 | D09-35 : rechargement complet de la projection Actions après mutation Biens | I, T (suite) | Corrigé en code ; réception physique en attente |
| NAV-02 / NAV-03 | Réserve REF-12 : préservation des formulaires des autres espaces lors de la consultation d'une notification | I, T (REF-12) | Corrigé en code ; réception physique en attente |

---

## Suivi V4-REF-13-C1 — Achèvement de la qualification de la convergence interactionnelle (18 décembre 2026)

**Rapport :** [`v4-ref-13-c1-achevement-qualification-convergence-interactionnelle.md`](../v4-ref-13-c1-achevement-qualification-convergence-interactionnelle.md)

**Version installée :** `versionCode 14203` (suite : 278 / 4 / 0). Inscrit a posteriori par V4-REF-14 à partir du rapport C1 et du registre ; aucune preuve nouvelle.

| ID | Apport C1 | Preuves | État après C1 |
|---|---|---|---|
| TAC-09 §4 / TAC-10.6 | Critère « modifié » ; renommage modifié protégé ; geste concurrent refusé avec révélation et focus (RET-20, OUV-05) | I, T | Corrigé en code ; physique non réalisée (triple tap hors de portée de l’outil) |
| TAC-11 / IDN-03 | Ligne de saisie commune `TreeQuickEntryRow` (D09-11) | I, T | Corrigé en code |
| TAC-01 / ARB-13 | Tap dans le vide `TreeEmptySpaceTap` (D09-18) | I, T, P (Biens) | Observé dans Biens ; Actions non observé |
| TAC-08 | Géométrie du ✓ (D09-15) | I, T, P (géométrie) | Toucher non qualifié |
| NAV-02 | `reload` Actions non destructif | I, T | Corrigé en code |

---

## Suivi V4-REF-14 — Convergence structurelle, compactage et identité des branches (18 décembre 2026)

**Rapport :** [`v4-ref-14-convergence-structurelle-arborescences-compactage.md`](../v4-ref-14-convergence-structurelle-arborescences-compactage.md)

**Version installée :** `versionCode 14205` (suite : 288 / 4 / 0 ; `firstInstallTime` inchangé). Observations physiques sur `14204` ; `14205` ne diffère que par le titre du dialogue de suppression Actions. Aucun commit.

| ID | Apport REF-14 | Preuves | État après REF-14 |
|---|---|---|---|
| ARB-05 / ARB-16 / IDN-03 | D09-01 : `TreePathCompaction` et `TreePathRow` dans le socle ; quatre espaces ; exclusion des nœuds porteurs d’un état de travail ; dépôt dans un segment | I, T (mutations détectées), P (Biens, À acheter sur données réelles par repli ; Stock sur donnée temporaire retirée) | **Conforme** sous réserve d’OUV-10 ; Actions : aucune chaîne réelle observable, tests existants verts |
| ARB-06 / ARB-18 / ACH-02 | D09-02 : `toBuyIconOnly` retiré | I, T (mutation détectée), P (« Costco (4) » déployé) | **Conforme** ; réception en attente |
| TAC-09 §4 | Brouillon modifié masqué révélé, jamais fermé ; hôte d’un champ rapide non condensé ; renommage effacé = modifié | I, T (mutations détectées) | Corrigé en code ; physique non réalisée (triple tap) |
| TAC-05 / TAC-14 | D09-14 : libellés Renommer / Supprimer dans les quatre espaces ; titre « Supprimer cette action ? » | I, T (mutation détectée), P (panneau Stock « Renommer · Supprimer ») | **Conforme** |

---

## Suivi V4-REF-14-C1 — Accessibilité tactile et fonctionnelle des chemins compactés (18 décembre 2026)

**Rapport :** [`v4-ref-14-c1-accessibilite-tactile-fonctionnelle-chemins.md`](../v4-ref-14-c1-accessibilite-tactile-fonctionnelle-chemins.md)

**Consolidation Git préalable :** REF-13, REF-13-C1 et REF-14 publiés sur `origin/main` (`736e1ea`, `b97680f`, `2186b33`, `406a64e`). **Version compilée :** `14206` (suite : 292 / 4 / 0), **non installée** : appareil déconnecté d’adb pendant l’intervention. Modifications C1 non commitées.

| ID | Apport C1 | Preuves | État après C1 |
|---|---|---|---|
| ARB-05.7 / ARB-16.1 | Racine jamais condensée (règle du socle, profondeur 0) ; titre, compteur et `+` conservés ; descendants condensés (OUV-10, RET-21) | I, T (mutation détectée) | Conforme en test ; physique en attente |
| ARB-05.8 | Révélation préalable ; segment révélé : appui moyen, balayage, triple clic ; dépôt sur segment conservé | I, T | Conforme en test ; physique en attente |
| ARB-05.9 | Surfaces tactiles : hauteur de ligne, moitiés de séparateur, espace final → nœud le plus profond ; géométrie inchangée (hauteur 40, texte au même rectangle) | I, T (trois mutations détectées) | Conforme en test ; physique en attente |
| TAC-05 / TAC-09 §4 | Cohérence sémantique et renommage effacé confirmés | T (inchangé) | Décision confirmée |

---

## Suivi V4-REF-15 — Convergence des fiches et complémentarité des parcours (18 décembre 2026)

**Rapport :** [`v4-ref-15-convergence-fiches-complementarite-parcours.md`](../v4-ref-15-convergence-fiches-complementarite-parcours.md)

**Version compilée :** `14207` (suite : 316 / 4 / 0), **non installée** : appareil déconnecté. Aucun commit. La matrice comparative des fiches est conservée dans le rapport (§4 et §20).

| ID | Apport REF-15 | Preuves | État après REF-15 |
|---|---|---|---|
| FIC-04 | Activation dans la fiche (création, modification) ; brouillon sans écriture ; validation d’un seul tenant ; annulation sans effet ; valeur > 90 lisible ; ancre conservée si seule l’heure change | I, T (mutations détectées) | **Implémenté et testé** ; physique et réception en attente |
| FIC-05 | La surface « fiche » couvre l’activation | I, T | Conforme en test |
| RAP-06 / IDN-04 | Balayage et fiche : même opération du moteur, même rappel par défaut (test d’équivalence) | I, T | Conforme en test |
| RAP-01 / RAP-09 | Défauts 7 j / 08:00 ; nouvelle ancre au changement d’intervalle seulement | T | Conforme en test |
| FIC-01 (Stock) | D09-36 : niveau validé avec les autres champs, en création et en modification | I, T (mutations détectées) | Corrigé en code |
| FIC-01 (Biens) | D09-37 : documents écrits après le nœud | I | Ouvert |

---

## Suivi V4-REF-15-C1 — Intégrité des validations, des annulations et des documents (18 décembre 2026)

**Rapport :** [`v4-ref-15-c1-integrite-validations-annulations-documents.md`](../v4-ref-15-c1-integrite-validations-annulations-documents.md)

**Version compilée :** `14208` (suite : 340 / 4 / 0), **non installée** : appareil déconnecté. Aucun commit.

| ID | Apport C1 | Preuves | État après C1 |
|---|---|---|---|
| FIC-01 §1 (A1) | Fermeture sans écriture dans les quatre espaces ; valeurs rétablies ; montants et références interprétés ; consultation conservée | I, T (mutations détectées) | **Implémenté et testé** ; physique et réception en attente |
| FIC-04 §8 (A2) | Retrait différé, appliqué dans la transaction de validation ; annulation et échec conservent le rappel ; réactivation restitue la configuration enregistrée ; annulation Android après validation | I, T (mutations détectées) | **Implémenté et testé** ; remplace RET-22 |
| FIC-01 §3 (A3) | Fiche Bien inchangée (champs, commandes, présentation) | I (diff sans changement d’interface) | Conforme |
| BIE-06 (D09-37) | Intégrité des documents et de la photo : échec, annulation, nouvelle tentative, interruption | I, T (mutations détectées) | **Corrigé en code** ; limite d’orphelins permanents consignée |
| FIC-01 (Stock, D09-36) | Échec provoqué à l’écriture du niveau | T (mutation détectée) | **Qualifié en test** |
| SAU-02 | Aucune référence vers un fichier absent après échec ; export lisible (`collectReferenced`) ; schéma et format inchangés | T | Compatible |
