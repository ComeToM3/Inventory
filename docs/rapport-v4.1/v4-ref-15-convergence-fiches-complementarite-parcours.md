# V4-REF-15 — Convergence fonctionnelle des fiches et complémentarité des parcours d’interaction

**Mandat :** V4-REF-15 (cycle Inventory 4.1, consolidation).
**Date :** 18 décembre 2026.
**Version compilée :** `14207` (`versionCode` lu dans l’APK ; sha256 `49b32d2e…291dfc`). **Non installée** : appareil déconnecté.
**Version installée sur l’appareil (dernier relevé) :** `14205`.
**Commit / push :** aucun (non autorisés).

---

## 1. État initial

- Dépôt : `HEAD = 406a64e` (`origin/main`). Modifications REF-14-C1 non commitées et conservées telles quelles : `tree_path_compaction.dart`, `tree_path_row.dart`, `tree_path_convergence_test.dart`, référentiel, matrice, registre, INDEX, rapport C1. Le fichier parallèle `v4-ref-13-audit-retrospectif-patrimoine-logiciel.md` est resté intact.
- Version applicative `2.0.0+6196`, schéma Drift 25, sauvegarde format 2 / données 10 : inchangés.
- Appareil de référence (moto g24 power, connexion TLS sans fil) : `adb devices -l` vide et découverte mDNS vide au début du mandat, puis à chaque contrôle (dernier à 17:49). Aucun réglage Android modifié.
- Constats de départ du registre :
  - **D09-03** : la section rappel de la fiche Action n’apparaît que si un rappel existe ; aucune activation n’est possible dans la fiche ;
  - **D09-22** : l’action et le rappel sont écrits par deux transactions successives.

## 2. Suivi de REF-14-C1 (§3.1)

La qualification physique de `14206` (séquence §13 du rapport C1) n’a pas pu être reprise : l’appareil est resté indisponible pendant tout le mandat. Rien n’a été refait. Les qualifications C1 restent ouvertes :

- racine autonome ;
- surfaces tactiles hors texte dans les quatre espaces ;
- triple clic et brouillons ;
- chemin Actions réel ;
- réception.

`14207` contient le code C1 inchangé ; la séquence §19 ci-dessous les reprend.

## 3. Références

- Référentiel permanent :
  - **FIC-01** (fiches, validation par le moteur) ;
  - **FIC-02** (sélecteurs, bien associé en lecture seule en modification) ;
  - **FIC-04** (activation et configuration du rappel dans la fiche) ;
  - **FIC-05** (surfaces de fréquence) ;
  - **RAP-01**, **RAP-06**, **RAP-09** et **RAP-10** ;
  - **TAC-07** (roulette `N🔔`), **TAC-09**, **TAC-10** et **TAC-14** (retrait et suppression au balayage seulement) ;
  - **IDN-04** (parcours complémentaires) ;
  - **BIE-06** (documents) ;
  - **ACT-05** et **ACT-06** ;
  - **Q5** (désactivation et report, ouvert) ; **X12** (message « nom requis » Actions).
- Registre et matrice V4-REF-09 (D09-03, D09-22) ; contrat Actions et rappels §4.4–4.5.
- Principes UX §2 bis (socle arborescent) et §3 (stabilité ergonomique).

## 4. Matrice initiale des fiches (§3.2)

Niveau de preuve : inspection du code (I), chaînes suivies du geste à la persistance. La présence d’un champ n’est pas tenue pour preuve de son fonctionnement ; les points vérifiés par test sont signalés au §16.

| Dimension | Biens | Stock | À acheter | Actions |
|---|---|---|---|---|
| Accès, création complète | `+` / bouton flottant → choix du type → `InventoryCreationScreen` | idem | idem | bouton flottant → `ActionCreationScreen` ; balayage Biens « Créer une action » → fiche préassociée |
| Accès, création rapide | ligne de saisie inline (`TreeQuickEntryRow`) | idem | idem | action sœur inline (indicateur de fiche non consultée) |
| Accès, modification | crayon de la sous-ligne → fiche | idem | idem | crayon de la sous-ligne → fiche ; cloche ou notification → fiche au-dessus des formulaires ouverts |
| Informations modifiables | nom, emplacement, type (simple ↔ contenant), quantité, valorisation, objectif, photo, documents, icône | nom, emplacement, niveau, référence, icône | nom, emplacement, quantité restante, prix cible, icône | titre, précisions ; rappel (fréquence, heure) **seulement s’il existait** |
| Informations conservées sans être modifiables | code-barres, date, prix et lieu d’achat (conservés à la modification) | — | — | bien associé (lecture seule, FIC-02) |
| Valeurs initiales | quantité 1, sans valorisation | niveau plein | quantité 1 | titre vide (ACT-06) ; **pas d’activation possible** |
| Relations | parent modifiable (`InventoryParentField`) | idem | idem | bien associé imposé ou choisi à la création ; nouveau bien par `+` (mode nom) |
| Commandes propres | Transformer en contenant | Historique des mouvements | Acheté, Abandonner | Retirer le rappel (immédiat) |
| Retrait / suppression | balayage seulement (TAC-14) | idem | idem | balayage seulement |
| Validation | `_persistCreate` / `_persistEdit` ; validation de formulaire puis moteur | **deux écritures** : produit, puis niveau | une écriture | **deux écritures** : action, puis rappel (D09-22) |
| Erreurs | message dans la barre d’actions, saisie conservée | idem | idem | idem |
| Modifications non enregistrées | `_hasChanges` → « Abandonner la création / les modifications ? » ; en création, Retour revient au choix du type sans confirmation (UX-01) | idem | idem | `_dirty` → même dialogue sur Retour, × et Annuler |
| Enregistrer sans modification | réécriture (horodatage) | idem | idem | réécriture (horodatage) |
| Retour à l’arborescence | `settleAfterMutation(parentId)` ; projection Actions rechargée après Biens (D09-35) | idem | idem | `_actionsController.reload()` (expansions conservées) |
| Actualisation | titres et compteurs par le contrôleur ; cloche par `onReminderSurfaceChanged` | idem | idem | idem |

Mécanismes communs :

- `InventoryActionBar` (Annuler / Enregistrer) ;
- `confirmDiscardChanges` ;
- `InventoryHierarchyStepSelector` / `InventoryParentField` ;
- `InventoryCompactRoulette` (fréquence) ;
- moteur unique `InventoryEngine` (une opération publique = une transaction).

Particularités justifiées :

- champs propres à chaque espace ;
- bien associé immuable en Actions (FIC-02) ;
- commandes de fiche de TAC-14 ;
- retour sans confirmation au choix du type en création matérielle (UX-01).

Défauts d’intégration :

- **D09-03** : activation absente ;
- **D09-22** : action et rappel écrits en deux temps ;
- **D09-36** (nouveau) : niveau Stock écrit à part, en création comme en modification ;
- **D09-37** (nouveau) : documents des Biens écrits après le nœud.

Arbitrages : voir §23.

## 5. Mécanismes

- **Transaction du moteur.** `_run` enveloppe `_db.transaction` ; les opérations qui touchent les rappels retournent une `ReminderScheduleRequest`, émise après la validation par `_emitReminderSchedule`, qui appelle le crochet de planification Android puis `onReminderSurfaceChanged` (cloche). L’échec de la planification n’annule pas les données (le domaine reste la source de vérité ; réconciliation au démarrage, RAP-12).
- **Écriture d’un rappel d’action.** `_insertReminder` (création, ancre = maintenant) et `_mutateReminderRow` (nouvelle ancre seulement si l’intervalle change ou à la réactivation ; l’heure seule conserve l’ancre).
- **Balayage 7 jours.** `_activateActionReminder` → `configureActionReminder(intervalDays: 7, enabled: true)`.
- **Roulette de ligne.** `setReminderInterval`.

## 6. Causes

- **D09-22** : la fiche appelait `updateAction` puis `configureActionReminder`, deux opérations publiques, donc deux transactions. Il n’existait aucune opération du moteur pour écrire une action et son rappel ensemble.
- **D09-03** : la section rappel était conditionnée par `_reminder != null` ; il n’existait aucun état de brouillon d’activation.
- **D09-36** : même cause que D09-22. La fiche composait `updateStockProduct` ou `createNode`, puis `setStockLevel`.

## 7. D09-22 — Intégrité transactionnelle de la fiche Action (§3.3)

Traité avant FIC-04, comme le demande le mandat.

- **`ActionReminderDraft`** (`reminder_models.dart`) : intervalle, heure et minute facultatifs. Un champ nul conserve la valeur enregistrée ; un nouveau rappel prend les défauts (7 j, 08:00) et naît activé.
- **`_writeActionReminder`** : création ou mise à jour du rappel d’une action **à l’intérieur de la transaction appelante**. Il est extrait de `configureActionReminder`, qui l’utilise désormais : comportement inchangé pour le balayage et les autres appelants.
- **`createAction`**, **`createActionWithNewSimpleGoods`** et **`updateAction`** acceptent `reminder:`. L’action, ses précisions, l’association au bien (ou le nouveau bien), l’origine et le rappel sont écrits dans une seule transaction. La planification est émise une fois, après la validation. En modification avec rappel, la demande de planification du rappel couvre aussi l’actualisation du contenu de la notification liée au titre.
- **Fiche** : une seule écriture par validation, quel que soit le parcours (création sur bien existant, nouveau bien, modification).
- **Échec** : rien n’est écrit, aucune planification n’est émise, la fiche reste ouverte avec sa saisie et son brouillon (test : action supprimée pendant que la fiche est ouverte → « action indisponible », saisie et fréquence intactes, aucun rappel).
- **Intégrité locale et programmation Android** : l’intégrité est garantie par la transaction ; la programmation Android est une conséquence post-validation, sans effet sur les données en cas d’échec. Ce comportement préexistant est conservé.

## 8. D09-03 / FIC-04 — Activation et configuration dans la fiche (§3.4)

- En création, et en modification d’une action sans rappel : bouton **« Activer le rappel »**. Il reprend le libellé existant `reminderActivate` et l’icône du balayage (`notifications_outlined`).
- L’activation ouvre un **brouillon** (7 jours, 08:00) avec les composants existants `ReminderIntervalDaysSelector` (roulette 1..90, valeur historique > 90 lisible) et `ReminderDesiredTimeSelector` (heures, minutes). **Rien n’est écrit ni programmé avant la validation.**
- « Retirer le rappel » sur un brouillon l’abandonne sans écriture. Sur un rappel **déjà enregistré**, il garde le comportement de FIC-04 §8 : retrait immédiat, avec sa planification.
- En modification d’un rappel existant, seuls les champs changés sont transmis : l’heure seule conserve l’ancre (FIC-04 §5, RAP-09) ; un nouvel intervalle pose une nouvelle ancre.
- La fiche ne modifie jamais l’état activé ou désactivé d’un rappel existant. **Q5 n’est pas tranché.**
- En modification, le bouton d’activation n’apparaît qu’une fois le rappel existant lu, pour qu’un brouillon ne puisse pas écraser un rappel encore inconnu.
- Créer une action sans activer ne crée aucun rappel (test).
- Complémentarité avec le balayage : même opération interne `_writeActionReminder`. Un test compare un rappel activé par balayage et un rappel activé par défaut dans la fiche : intervalle, état, heure, minute, ancre, report et acquittement sont identiques.

## 9. Validations et annulations

- **Validation.** Une écriture atomique. Les erreurs sont associées à des messages existants (`nameRequired`, `actionUnavailable`, `actionSaveError`…). Saisie conservée.
- **Annulation.** Un brouillon de rappel est une modification non enregistrée : Annuler, × ou Retour ouvrent « Abandonner la création / les modifications ? ». Abandonner ne produit **aucun effet**, ni action, ni rappel, ni planification (tests). Une modification annulée de la fréquence ou de l’heure d’un rappel existant laisse l’enregistrement inchangé, horodatage compris (test).
- **Fiche Stock (D09-36).** Nom, emplacement, référence, icône et niveau forment désormais une seule validation, en création comme en modification. `_writeStockLevel` reprend le corps de `setStockLevel` : mêmes mouvements de stock (initial plein, puis correction) et mêmes effets sur les rappels.

## 10. Complémentarité des parcours rapides et des fiches (§3.5)

| Capacité | Parcours rapide | Fiche | Mêmes règles ? |
|---|---|---|---|
| Renommage | balayage « Renommer » (nom inchangé = aucune écriture, TAC-10.6) | champ nom | même opération du moteur ; la fiche réécrit même sans changement (§23, A1) |
| Valorisation | ✓ inline | valorisation | même validation du moteur |
| Stock | tap du niveau (`cycleStockLevel`) | niveau (désormais dans la validation) | mêmes mouvements et effets |
| Besoins | quantité et prix inline | fiche | mêmes opérations |
| Objectifs | balayage | fiche Bien | `_syncObjectiveActions` commun |
| Intention, précisions | renommage et sœur inline | fiche Action | `updateAction` commun |
| Rappels | balayage 7 j, roulette `N🔔` | fiche (activation, fréquence, heure) | `_writeActionReminder` / `_mutateReminderRow` communs ; test d’équivalence |
| Hiérarchie, déplacements | glisser-déposer | parent dans la fiche | `_writeMove` commun |

Aucune nouvelle modification rapide n’a été ajoutée. Aucune commande réservée à l’arborescence n’a été ajoutée aux fiches (TAC-14 vérifié dans le code).

## 11. Règles de création et de modification (§3.6)

- **Champs obligatoires** : nom ou titre ; emplacement pour les fiches matérielles ; bien associé pour une action.
- **Absence d’information** : précisions vides = absence (`clearNotes`) ; prix cible et référence vides = absence ; sans rappel ≠ rappel par défaut (aucun rappel créé sans activation).
- **Préremplissage** : titre d’action jamais prérempli (ACT-06) ; défauts du rappel seulement à l’activation.
- **Détection des modifications** : `_hasChanges` / `_dirty`, désormais étendus au brouillon de rappel.
- **Conservation** : champs d’achat et de code-barres des Biens conservés ; titre, précisions et bien associé sans effet sur le rappel (test) ; heure seule sans effet sur l’ancre (test).
- **Écritures inutiles** : « Enregistrer » sans modification réécrit l’horodatage dans toutes les fiches. Aucune règle approuvée ne vise les fiches (TAC-10.6 vise le renommage rapide). Non corrigé ; proposé à l’arbitrage (§23, A1).

## 12. Continuité fiche ↔ arborescence (§3.7)

- **Espace actif, expansions, défilement** : inchangés. Le retour de la fiche Action recharge l’arbre en conservant les expansions (`preserveExpansion`) ; le retour d’une fiche matérielle stabilise la position par `settleAfterMutation`.
- **Brouillons** : la fiche ouverte depuis une notification ne dépile pas les formulaires en cours (test REF-13-C1, toujours vert).
- **Actualisation immédiate** : après création avec rappel, le contrôleur Actions expose le rappel (`reminderForAction`, source de `N🔔`) dès le retour (test) ; la cloche est notifiée par `onReminderSurfaceChanged`, désormais aussi pour une création avec rappel.
- **Compactage et projections** : non touchés.

## 13. Cohérence graphique (§3.8)

Aucune refonte. Le bouton d’activation est un `TextButton.icon` aligné à gauche, comme « Retirer le rappel ». Il reprend l’espacement de la section (20 dp) et l’icône du balayage. Palettes, géométrie de l’arborescence, gestes et seuils sont inchangés.

## 14. Constitution progressive (§3.9)

Constat : la fiche Action montre seulement « Activer le rappel », puis les réglages à la demande. Les fiches matérielles montrent les champs propres à leur type ; les champs d’achat des Biens sont conservés sans être modifiables.

Améliorations qui demandent une décision, **non implémentées** :

- (P1) rendre consultables dans la fiche Bien les informations d’achat conservées ;
- (P2) ne pas écrire quand rien n’a changé (A1) ;
- (P3) rendre différé, jusqu’à la validation, le retrait d’un rappel enregistré, aujourd’hui immédiat par norme (FIC-04 §8).

## 15. Acquis préservés

- Balayage 7 jours, roulette `N🔔` et cloche : appelants inchangés ; `configureActionReminder` garde son contrat (tests existants verts).
- FIC-02 / ACT-06 : bien associé immuable, mode nom, titre vide.
- Indicateur de fiche non consultée, acquittement à l’ouverture.
- Retrait immédiat d’un rappel enregistré (FIC-04 §8).
- Valeurs historiques > 90 lisibles et non réduites.
- Règles d’ancrage.
- Planification après validation.
- Mouvements de stock et effets sur les rappels de `setStockLevel`.
- Code REF-14-C1 non modifié.
- Schéma, formats et version inchangés.

## 16. Tests et pouvoir de détection

Nouveaux fichiers :

- `test/app/actions/action_fiche_reminder_test.dart` : 17 tests ;
  - moteur : création avec et sans rappel ; échec sans action ; échec avec nouveau bien sans bien ni action ; échec en modification sans changement de titre, de précisions ni de rappel ; activation sur action existante ; défauts ; équivalence balayage ↔ fiche ; ancre ; conservation ;
  - fiche : activer, configurer et valider ; création sans activation ; abandon ; retrait du brouillon ; activation en modification ; annulation d’un rappel existant > 90 ; échec avec saisie conservée ;
- `test/app/stock_fiche_validation_test.dart` : 7 tests (moteur et fiche, création et modification) ;
- `test/app/inventory_creation_test.dart` : surcharge de test `createNode` complétée du paramètre `stockLevel`, sans changement de comportement.

Mutations (chacune réintroduite puis retirée) :

| Mutation | Résultat |
|---|---|
| Rappel de modification écrit hors transaction (ancien D09-22) | détectée |
| Rappel de création écrit après la transaction | détectée |
| Section rappel conditionnée au rappel enregistré (ancien D09-03) | détectée |
| Brouillon ignoré à la création | détectée |
| Brouillon non protégé par le dialogue d’abandon | détectée |
| Retrait du brouillon sans effet | détectée |
| Écriture prématurée à l’activation | détectée |
| Défauts ignorés pour un nouveau rappel | survivante, puis détectée après ajout d’un test |
| Niveau Stock omis en modification (fiche) | détectée |
| Niveau Stock omis en création (fiche) | détectée |
| Niveau ignoré par `updateStockProduct` | détectée |

Non couverts :

- échec provoqué exactement pendant l’écriture du niveau Stock : l’atomicité repose sur la transaction unique, examinée dans le code ;
- course au chargement du rappel en modification, protégée par conception et non testée ;
- délivrance réelle d’une notification.

## 17. Suite complète

`flutter test` : **316 réussis, 4 ignorés (ARCH-05), 0 échec**, après toutes les modifications du code. Le dernier ajout est une assertion dans le test de création ; le fichier ciblé a été réexécuté (17/17).

`flutter analyze lib` : 8 signalements antérieurs, aucun nouveau. Fichiers de test du mandat : aucun signalement. Les erreurs de `build/ref11/` et `integration_test/dev17_*` sont antérieures (D09-32).

## 18. Build et installation

- `flutter build apk --debug --build-number=14207` : réussi ; `aapt` : `versionCode='14207'`, `versionName='2.0.0'`, package `io.github.cometom3.inventory`.
- **Installation non réalisée** : aucun appareil (`adb devices -l` vide, mDNS vide). Aucune autre méthode n’a été tentée et aucun réglage Android n’a été modifié.

## 19. Observations physiques

Aucune (appareil indisponible). Séquence prévue pour la reprise, avec les garde-fous `tool/adb_inventory.py` :

1. `adb devices -l` ; `tool/adb_inventory.py -s <série> install build/app/outputs/flutter-apk/app-debug.apk` (`install -r`) ; contrôler `versionCode 14207` et un `firstInstallTime` inchangé.
2. **REF-14-C1** : rejouer la séquence §13 du rapport C1 (racine, surfaces hors texte dans les quatre espaces), inchangée.
3. **FIC-04, création** :
   - Actions, bouton flottant ; choisir un bien réel en lecture seule ;
   - « Activer le rappel » : vérifier 7 jours / 08:00 ;
   - régler 3 jours et 18:30, titre `ZZ-REF15-A`, Enregistrer ;
   - vérifier `3🔔` sur la ligne et la même configuration à la réouverture.
4. **Annulation** : nouvelle fiche, « Activer le rappel », Annuler → dialogue → Abandonner. Aucune action, aucun changement de la cloche.
5. **Modification** :
   - créer `ZZ-REF15-B` sans rappel ;
   - ouvrir sa fiche et activer ;
   - modifier le titre, Enregistrer ;
   - vérifier le titre et `7🔔`.
6. **Équivalence** : balayage 7 jours sur une action temporaire `ZZ-REF15-C` ; comparer avec la fiche.
7. **Stock** : créer `ZZ-REF15-S` au niveau 1/4 par la fiche, puis modifier son nom et son niveau ; vérifier l’historique (initial, puis correction).
8. **Retrait des données temporaires** :
   - supprimer les actions `ZZ-REF15-*` par balayage (« Supprimer cette action ? »), ce qui annule leur planification ;
   - supprimer `ZZ-REF15-S` ;
   - ne toucher ni au rappel `ad6b783a` ni aux données réelles.

## 20. Matrice finale des fiches

Seules les lignes modifiées par rapport au §4 figurent ici ; les autres sont inchangées.

| Dimension | Biens | Stock | À acheter | Actions |
|---|---|---|---|---|
| Informations modifiables | inchangé | inchangé | inchangé | titre, précisions, **rappel : activation, fréquence et heure, avec ou sans rappel préalable** |
| Valeurs initiales | inchangé | inchangé | inchangé | titre vide ; rappel absent tant qu’il n’est pas activé ; à l’activation, 7 j / 08:00 |
| Validation | deux transactions si des documents changent (D09-37, ouvert) | **une transaction** (D09-36 corrigée) | une transaction | **une transaction** (D09-22 corrigée) |
| Modifications non enregistrées | inchangé | inchangé | inchangé | brouillon de rappel inclus |
| Actualisation | inchangé | inchangé | inchangé | `N🔔` et cloche actualisés dès le retour, y compris pour une création avec rappel |

## 21. Données temporaires

Aucune donnée temporaire créée sur l’appareil : aucune intervention. Les tests utilisent des bases en mémoire et des noms `ZZ …`. Données personnelles intactes.

## 22. Actualisation normative

- **Référentiel** :
  - FIC-04 : implémentation et qualification ;
  - IDN-04 : implémentation ;
  - RAP-06 : statut ;
  - Q4 : réalisation ;
  - matrice des espaces, cartographie des relations, correspondance A5 ;
  - annexe A : temporalité de la fiche, configuration du rappel, fiche temporelle, anomalies.
  Aucune exigence modifiée ; aucune disposition remplacée ; section 21 inchangée.
- **Registre** : suivi REF-15 (D09-22, D09-03) ; nouveaux constats D09-36 (corrigé) et D09-37 (ouvert).
- **Matrice de qualification** : suivi REF-15.
- **INDEX** : §6.2 (FIC-04 réalisé en code) et livraison REF-15.
- La matrice comparative des fiches est conservée dans ce rapport (§4, §20). Aucune référence concurrente.

## 23. Limites, arbitrages et verdicts

**Arbitrages proposés au propriétaire (non tranchés) :**

- **A1.** « Enregistrer » sans modification : fermer sans écriture dans toutes les fiches, comme TAC-10.6 pour le renommage rapide ? Aujourd’hui, l’horodatage est réécrit.
- **A2.** Retrait d’un rappel enregistré depuis la fiche : rester immédiat (FIC-04 §8) ou devenir différé jusqu’à la validation, comme le brouillon ?
- **A3.** Consultation des informations d’achat conservées dans la fiche Bien (P1).
- **X12** (message « nom requis » Actions) et **Q5** (désactivation, réactivation, report) restent ouverts et n’ont pas été touchés.

**Limites :**

- aucune qualification physique (appareil déconnecté) ;
- D09-37 non corrigé (périmètre média) ;
- l’atomicité Stock n’est pas testée par un échec provoqué au point exact ;
- délivrance des notifications non observée ;
- réception utilisateur non réalisée.

**Verdicts :**

| Objet | Verdict | Niveau de preuve |
|---|---|---|
| D09-22 | **Corrigée** | Implémentation, chaîne examinée, tests avec mutations |
| D09-03 / FIC-04 | **Réalisés en code** | Implémentation, intégration (fiche ↔ moteur ↔ contrôleur), tests |
| Intégrité des validations | **Satisfaite** pour la fiche Action et la fiche Stock ; **partielle** pour les Biens avec documents (D09-37) | I, T |
| Intégrité des annulations | **Satisfaite** (aucun effet, tests) | T |
| Configuration initiale des rappels | **Satisfaite** (défauts, bornes, valeur historique, ancrage) | T |
| Convergence des fiches | **Partielle** : mécanismes communs réels (barre d’actions, dialogue d’abandon, moteur, transaction) ; écarts A1 et D09-37 restants | I, T |
| Complémentarité | **Satisfaite** pour les rappels (équivalence testée) ; inchangée ailleurs | I, T |
| Cohérence métier | **Préservée** ; aucune règle modifiée | I, T |
| Sessions | **Préservées** (tests REF-13-C1 verts) | T |
| Actualisation | **Satisfaite** en test (`N🔔`, cloche) | T |
| Graphisme | **Préservé** ; un bouton ajouté selon les conventions existantes | I |
| Constitution progressive | **Évaluée** ; améliorations P1 à P3 soumises, non implémentées | I |
| Préservation cumulative | **Satisfaite** en test (suite 316 / 4 / 0) | T |
| Couverture automatisée | **Bonne** (24 tests ciblés, 11 mutations détectées) ; limites §16 | T |
| Qualification physique | **Non réalisée** (appareil indisponible) ; séquence §19 prête | — |
| Intégrité des données | **Préservée** : aucune donnée de l’appareil touchée ; schéma et formats inchangés | — |

Arrêt après livraison. Les divergences résiduelles générales et la qualification finale 4.1 ne sont pas engagées.
