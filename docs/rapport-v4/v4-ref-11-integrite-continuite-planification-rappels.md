# V4-REF-11 — Consolidation de l’intégrité et de la continuité de planification des rappels

**Mandat :** V4-REF-11 (cycle Inventory 4.1). **Date :** 17 décembre 2026, de 23:14 à 23:35 (heure de l’appareil).
**Périmètre :** D09-04, D09-05, D09-06, D09-34 et la condition d’environnement E-01 ([registre](_v4-ref-09/registre-divergences.md)).
**Statut :** modifications du code et des tests **non commitées** (« Aucun commit ni push sans autorisation ultérieure »). Aucune intervention suivante n’est engagée (D09-07, D09-08).

---

## 1. État initial

**Dépôt.** `main` = `origin/main` = `5cc2f48` ; arbre de travail propre au début du mandat. Version applicative `2.0.0+6196`, schéma Drift 25, sauvegarde format 2 / données 10 : inchangés.

**Appareil** (Motorola moto g24 power, série ADB `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp`), relevés passifs du 17 décembre à 23:14 :

| Élément | Valeur |
|---|---|
| Version installée | `versionCode 14199`, `firstInstallTime` 2026-11-25 23:22:32, `lastUpdateTime` 2026-12-16 21:53:25 |
| Premier plan | Inventory, derrière le volet de notifications |
| Alarme exacte | `SCHEDULE_EXACT_ALARM granted=false` |
| Notifications | `POST_NOTIFICATIONS granted=true` ; canal `inventory_reminders_v3`, importance 4 |
| Restriction d’arrière-plan | `RUN_ANY_IN_BACKGROUND` **absent** d’`appops` ; Inventory **absent** des « Restricted packages » d’AlarmManager ; compartiment de veille ACTIVE (10) |
| Alarmes Inventory en attente | 1 : `ACTION_FIRE`, `origWhen` 2026-12-18 08:00, fenêtre +1 h (inexacte) |
| Magasin natif `inventory_reminder_schedules` | 1 entrée : rappel personnel « Apprendre So Easy » / « Guitare », intervalle 1 jour, 08:00, occurrence d’attention du 17 décembre 08:00 |
| Notification Inventory affichée | 1 (même rappel), `when` 2026-12-17 22:23:59 |

**Changement d’environnement depuis C1.** La restriction d’arrière-plan relevée par V4-REF-09-C1 (`RUN_ANY_IN_BACKGROUND: ignore`, Inventory dans « Restricted packages ») **n’est plus présente**. Je n’ai modifié aucun réglage ; l’auteur et la date du changement ne sont pas établis. L’alarme exacte reste refusée.

**Évolution pendant le mandat, hors de mon intervention.** Entre 23:14 et 23:23, la connexion ADB sans fil a été perdue puis rétablie. À 23:23, l’écran Paramètres était au premier plan et l’occurrence d’attention du rappel personnel avait disparu du magasin (acquittement ou retrait de la notification depuis le téléphone). Aucune injection n’a été faite pendant cette période ; Inventory a été ramené au premier plan par `ensure`, sans manipulation des Paramètres.

## 2. Références applicables

- Référentiel fonctionnel : BIE-03 (objectifs et action d’origine), REL-02 (objectifs → Actions), DON-04 (un rappel par action, cascade), RAP-05 (notifications Android), RAP-10 (retrait), RAP-12 (replanification et réconciliation), FIC-04 §7, IDN-04 (parcours complémentaires convergents).
- Contrat Actions et rappels (`docs/v4-contrats-actions-rappels.md`), clauses en vigueur.
- Constats d’origine : registre V4-REF-09, groupe B (D09-04 à D09-06), complément C1 (D09-34, E-01) ; [rapport C1](v4-ref-09-c1-complement-qualification-physique-etat-initial.md).
- Procédures : `docs/dev-adb.md`, `docs/testing.md` (isolation REF-10), `.cursor/rules/inventory-project.mdc` §5 à §7.

## 3. Mécanismes examinés

**Chaîne métier → planification.**
1. Une mutation du moteur (`InventoryEngine`) produit une `ReminderScheduleRequest` (`reconcileIds`, `cancelIds`, `reconcileAll`, `cancelAll`).
2. Après la transaction, `_emitReminderSchedule` appelle le hook de planification, puis `onReminderSurfaceChanged` (cloche).
3. `ReminderScheduler.handle` annule (`cancelIds`) ou réconcilie (`reconcileIds`). Réconcilier un rappel absent, désactivé ou non planifiable revient à l’annuler.
4. Côté natif, `ReminderAlarmController` :
   - `upsertAndSchedule` annule puis ré-arme ;
   - `cancelReminder` retire l’entrée du magasin, annule l’alarme et retire la notification affichée.

**Contenu des notifications.** Titre = titre de l’action ; corps = nom du bien cible. Seules ces deux données métier l’affectent.

**Ré-armement hors application.** `ReminderLifecycleReceiver` ré-arme depuis le magasin natif sur démarrage de l’appareil, mise à jour du paquet, changement d’heure ou de fuseau et changement d’autorisation d’alarme exacte. Après un arrêt forcé ou une alarme perdue, seule la réconciliation globale du **démarrage à froid** (`main_navigation_screen.dart`) ré-aligne ; la reprise à chaud ne le fait pas (RAP-12, constat antérieur).

**Armement.** `ReminderExactAlarmScheduler.arm` utilise une alarme exacte si elle est autorisée, sinon `setAndAllowWhileIdle` (inexacte, fenêtre d’une heure observée).

**Parcours d’interface concernés** (chaînes examinées) :

| Parcours | Méthode du moteur |
|---|---|
| Fiche Bien (« Modifier » → « Enregistrer ») | `updateAndOptionallyMove` |
| Balayage objectif dans Biens | `updateAndOptionallyMove` (via `updateItemObjective`) |
| Renommage inline (balayage → « Renommer ») | `renameNode` |
| `updateDetails`, `updateItemDetails` | Non appelées par l’interface ; convergées par cohérence |

Retrait d’un bien (`withdrawItem`, `deleteNodePermanently`) : refusé tant que le sous-arbre porte des Actions ; aucune orpheline possible par ce chemin.

## 4. Causes

| ID | Cause | Niveau |
|---|---|---|
| D09-04 | `_syncObjectiveActions` supprimait l’action d’origine (passage à « Aucun » ou conflit d’origine) ; le rappel partait en cascade SQLite **sans** `cancelIds`, donc sans annulation de l’alarme ni rafraîchissement de la cloche | Démontrée par lecture ; confirmée par test (échec sur le moteur d’origine) |
| D09-05 | La branche de mise à jour en place réécrivait le titre de l’action sans `reconcileIds` | Idem |
| D09-06 | `updateAndOptionallyMove` (fiche) renommait sans réconcilier, alors que `renameNode` (inline) réconciliait | Idem |
| D09-34 | **Non établie.** Voir §8 | Hypothèses restantes |

## 5. Corrections

Toutes dans `lib/core/domain/inventory_engine.dart`, sans nouveau mécanisme : réutilisation de `ReminderScheduleRequest` et de `_emitReminderSchedule`.

- `_syncObjectiveActions` renvoie désormais la demande de planification :
  - suppression de l’action d’origine (« Aucun ») ou d’un conflit : leurs rappels vont en `cancelIds` ;
  - mise à jour en place : les rappels **actifs** de l’action conservée vont en `reconcileIds`.
- `updateAndOptionallyMove` adopte le schéma des autres mutations : transaction, puis émission. Il fusionne la demande issue de l’objectif et, si le nom stocké a changé, la réconciliation des rappels qui affichent ce bien.
- Helpers ajoutés :
  - `_reminderIdsForAction` ;
  - `_reconcileRemindersTargeting`, désormais partagé avec `renameNode` ;
  - `_mergeSchedules`.
- `updateDetails` et `updateItemDetails` : même réconciliation sur changement de nom.

Aucune modification : schéma, format de sauvegarde, code natif, règles temporelles, interface, `pubspec.yaml`. Le fichier n’était pas au format `dart format` avant l’intervention ; il n’a pas été reformaté. Diff hors espaces : 117+/30-.

## 6. Acquis préservés

Les acquis suivants sont vérifiés par test et/ou observation (§9, §12) :
- **Actions manuelles / générées :** le passage à « Aucun » ne retire que l’action d’origine ; l’action manuelle du même bien et son rappel restent intacts (test).
- **Mise à jour en place V4-13 :** même identifiant d’action et de rappel après changement d’objectif (test ; observation S2 : même rappel `47068f64`).
- **Paramètres temporels :** ancrage, intervalle, heure, report et acquittement inchangés après changement d’objectif et renommages (tests ; observations S2 à S4 : premier rappel le 25 décembre à 08:00, 7 jours).
- **Rappels désactivés :** aucune replanification sur renommage (test).
- **Aucune demande parasite :** une fiche enregistrée sans changement de nom ni d’objectif n’émet rien (test).
- **Rappel indépendant d’un autre bien :** inchangé (test ; observations S1 à S6 pour le rappel personnel).
- **Renommage inline (V4-12) :** comportement conservé (test existant et nouveau ; observation S3).
- **Compteurs, récurrence, sauvegarde et restauration :** non touchés par la modification ; suite complète verte (§9). Non requalifiés physiquement.

## 7. Cohérence métier / planification / Android

Pour chaque opération observée, les quatre niveaux concordent immédiatement, sans redémarrage :
- **état métier** : l’interface montre l’objectif et le nom ;
- **planification gérée par Inventory** : magasin natif ;
- **alarmes Android** : `dumpsys alarm` ;
- **délivrance** : non observable avant la première échéance.

Voir §12. La délivrance d’une notification modifiée n’a pas pu être observée, car la première échéance d’un nouveau rappel est au plus tôt le lendemain (voir §15).

## 8. Conditions Android et D09-34 / E-01

**Faits établis pour D09-34** (relevés système du 17 décembre à 23:14, lecture seule) :
- La dernière opération applicative sur les alarmes d’Inventory date du 16 décembre à 22:09:38. C’est la paire ordinaire d’une réconciliation (annulation, puis annulation et ré-armement), qui laisse une alarme armée pour le 17 décembre à 08:00.
- Cette alarme a disparu ensuite sans annulation applicative enregistrée ni délivrance connue.
- **Aucun arrêt forcé ni mise à jour du paquet après 22:09:38** (`dumpsys activity exit-info`). Les arrêts forcés et mises à jour datent tous de 21:14 à 21:53 le 16 décembre. **L’hypothèse (b) du registre (arrêt forcé ou mise à jour postérieurs) est infirmée.**
- Le processus a été tué par le système le 16 décembre à 23:42:56, motif « cached idle & background restricted ». Même motif les 17 décembre à 08:36, 11:10 et 14:07. À ces dates, la restriction d’arrière-plan (E-01) était en vigueur.
- Le 17 décembre, la notification du rappel n’apparaît qu’à 22:23:59, après l’ouverture d’Inventory par l’utilisateur à 22:17 (démarrage `next-top-activity`) et le démarrage à froid C1 de 22:18. **Le phénomène s’est donc reproduit le 17 décembre** ; l’origine exacte de cette notification tardive (rattrapage à la réconciliation) n’est pas démontrée.
- Le tampon `events` du journal Android ne remonte qu’au 17 décembre à 22:17 : la période critique n’y figure plus. La cause ne peut pas être tranchée par les journaux disponibles.

**Hypothèses restantes :**
- (a) un chemin du groupe B (désormais corrigé) : peu compatible, la dernière paire du 16 décembre étant une réconciliation ordinaire ;
- (c) un effet de la restriction d’arrière-plan ou du constructeur sur l’alarme inexacte d’une application restreinte : **le plus compatible avec les faits, non démontré**.

**Aucune correction applicative n’est fondée sur D09-34** : aucune cause dans le code n’est démontrée.

**E-01, état au 17 décembre à 23:23 :**
- restriction d’arrière-plan **levée** (par un tiers, hors mandat) ;
- alarme exacte **refusée** ;
- Inventory absent des paquets restreints ;
- compartiment ACTIVE.

La comparaison avec et sans alarme exacte exige de modifier une autorisation système. Elle est **suspendue** (« Aucune modification des paramètres système sans autorisation spécifique »).

**Continuité observée à l’installation :**
- la mise à jour 14199 → 14200 a tué puis relancé le processus par diffusion système (récepteurs de mise à jour du paquet) ;
- l’alarme du rappel personnel a été ré-armée (nouvel objet `20b8245`, 2026-12-18 08:00, fenêtre +1 h).

## 9. Tests

**Tests ciblés ajoutés** dans le fichier existant `test/core/domain/reminders_engine_test.dart`, groupe « V4-REF-11 — planification après mutation métier ». Ils réutilisent la capture `onReminderSchedule` du fichier.

| Test | Protège |
|---|---|
| Objectif → Aucun : annulation exacte, action manuelle et rappel d’un autre bien intacts | D09-04, indépendance |
| Action d’origine sans rappel retirée : aucune demande | Sobriété |
| Conflit d’origine : rappel du conflit annulé, rappel conservé réconcilié | D09-04 (conflit) |
| Changement d’objectif : réconciliation, titre actualisé, échéance intacte (avec report actif) | D09-05 |
| Renommage inline, fiche, `updateDetails`, `updateItemDetails` : une demande identique chacun, même présentation, échéance intacte | D09-06 / IDN-04 |
| Fiche sans changement : aucune demande | Non-régression |
| Rappel désactivé : pas de replanification | Non-régression |

**Pouvoir de détection :** sur le moteur d’origine (correction mise de côté temporairement, puis restaurée à l’identique, 117+/30-), les 4 tests D09-04, D09-05 et D09-06 **échouent**. Les 3 tests de non-régression passent dans les deux cas.

**Résultats :**
- `flutter test test/core/domain/reminders_engine_test.dart` : 25 réussis.
- `flutter analyze lib test tool` : 17 diagnostics, tous antérieurs ; aucun sur les lignes modifiées (seule l’info `prefer_initializing_formals` de la ligne 49, antérieure).
- `flutter test --concurrency=1` : **260 réussis, 4 ignorés (ARCH-05), 0 échec** (REF-10 : 253 / 4 / 0, plus les 7 nouveaux).
- `git status` après la suite : seuls les deux fichiers modifiés (isolation REF-10 respectée).

## 10. Qualification cumulative

| Niveau (`inventory-project.mdc` §7) | D09-04 | D09-05 | D09-06 |
|---|---|---|---|
| Exigence normative | BIE-03, RAP-10, RAP-12 | BIE-03, RAP-12 | RAP-12, IDN-04 |
| Implémentation présente | Oui | Oui | Oui |
| Fonctionnalité intégrée (chaîne examinée) | Fiche et balayage objectif | Balayage objectif (observé) ; fiche par code | Fiche et inline |
| Qualification technique | Tests ciblés + suite | Idem | Idem |
| Qualification sur appareil réel | Magasin et alarme (S5) | Magasin (S2) | Magasin (S3, S4) |
| Délivrance de notification | Non applicable (annulation) | **Non observée** | **Non observée** |
| Réception utilisateur | Non | Non | Non |

## 11. Version installée et preuves cumulatives

- **Compilation :** `flutter build apk --debug --build-number=14200` → `output-metadata.json` : `versionCode 14200`, `versionName 2.0.0`. SHA-256 de l’APK : `546aa418088bd0dfb30bf7f2ecb6cc41fbf91752c478a5fc65d5a31a61520ed0`.
- **Installation :** `python tool/adb_inventory.py -s <série> install …` → `Success`.
- **Relevé après installation :**
  - `versionCode 14200` ;
  - **`firstInstallTime` 2026-11-25 23:22:32 inchangé** (installation cumulative, données conservées) ;
  - `lastUpdateTime` 2026-12-17 23:23:36.
- **Empreinte :** la SHA-256 de `base.apk` installé est **identique** à celle de l’APK local.
- **Preuves locales** (non versionnées, `build/ref11/`) :
  - relevés initiaux ;
  - extraits filtrés sur Inventory des dumps d’alarmes et de notification (dumps bruts supprimés, car ils contenaient des données d’autres applications) ;
  - journal des états S1 à S6 ;
  - sortie de la suite de tests.

## 12. Observations physiques et temporelles

**Conditions communes :**
- version 14200 ;
- Inventory au premier plan, vérifié avant chaque injection par `tool/adb_inventory.py` (aucun geste annulé, aucune perte de focus) ;
- alarme exacte refusée ; restriction d’arrière-plan absente.

**Relevés :** magasin natif lu par `run-as`, `dumpsys alarm` filtré sur Inventory, arbre d’interface lu par `uiautomator` (Inventory seulement).

| # | Heure | Opération (parcours réel) | Attendu | Obtenu | Preuve |
|---|---|---|---|---|---|
| S1 | 23:29 | Bien-contenant « ZZ-REF11 Velo » créé à la racine avec l’objectif Réparer ; action générée « Réparer » ; balayage → « Activer le rappel » (7 jours) | Nouvelle entrée et nouvelle alarme ; rappel personnel inchangé | Magasin : 2 entrées (`47068f64` « Réparer » / « ZZ-REF11 Velo », premier rappel le 25 décembre à 08:00). Alarmes : 18 décembre 08:00 et 25 décembre 08:00 | Magasin, `dumpsys alarm` |
| S2 | 23:29 | Biens, balayage objectif → « Vendre » | **D09-05** : même rappel, titre actualisé, échéance intacte | `47068f64` titre « Vendre » ; premier rappel le 25 décembre à 08:00, 7 jours ; 2 alarmes | Magasin |
| S3 | 23:30 | Biens, balayage → « Renommer » → « ZZ-REF11 Velo A » | Corps actualisé (V4-12 conservé) | Corps « ZZ-REF11 Velo A » ; échéance intacte | Magasin |
| S4 | 23:31 | Appui moyen → « Modifier » → nom « ZZ-REF11 Velo AB » → « Enregistrer » | **D09-06** : corps actualisé comme en inline | Corps « ZZ-REF11 Velo AB » ; échéance intacte | Magasin |
| S5 | 23:31 | Fiche → objectif « Aucun » → « Enregistrer » | **D09-04** : entrée retirée et alarme annulée immédiatement ; rappel personnel intact | Magasin : 1 entrée (personnelle). 1 alarme (18 décembre 08:00). L’action n’apparaît plus dans Actions | Magasin, `dumpsys alarm`, interface |
| S6 | 23:32 | Balayage → « Supprimer la fiche » → confirmation nommant « ZZ-REF11 Velo AB » | Retour à l’état antérieur | Biens « Inventaire (2) », lignes identiques à l’état initial ; magasin et alarmes identiques à S5 | Interface, magasin |

**Observation temporelle ouverte :** la délivrance de l’alarme du rappel personnel, prévue le **18 décembre entre 08:00 et 09:00** (inexacte), sans restriction d’arrière-plan. Elle n’est **pas accomplie** à la livraison. Elle constitue le premier test réel de continuité hors premier plan dans les conditions actuelles. À relever : notification Inventory affichée, `when` dans la fenêtre, alarme suivante armée pour le 19 décembre.

**Constat annexe, hors périmètre, non corrigé** — nouvelle entrée **D09-35** du registre :
- après la création d’un bien avec objectif, l’onglet Actions n’affichait pas l’action générée tant qu’aucun rechargement complet n’avait eu lieu (fermeture du tiroir des rappels) ;
- après le retrait, le compteur de la racine Actions restait à « Inventaire (3) » ;
- cause probable, par lecture : la création depuis Biens et le changement d’onglet n’appellent que `reloadActionsOnly`, qui ne recharge pas la projection des biens (`main_navigation_screen.dart:597, 642, 674, 689`).

## 13. Jeu temporaire créé et retiré

| Élément | Création | Retrait |
|---|---|---|
| Bien-contenant « ZZ-REF11 Velo » (renommé A puis AB), racine Biens, objectif Réparer → Vendre → Aucun | S1 | S6 (« Supprimer la fiche », suppression définitive confirmée) |
| Action générée (origine objectif, titre Réparer puis Vendre) | S1, automatique | S5 (objectif Aucun) |
| Rappel `47068f64…` (7 jours, 08:00) | S1 | S5 (annulé avec l’action) |

**Vérification du retrait :** arbre Biens identique à l’état initial ; magasin natif et alarmes réduits au seul rappel personnel.

**Données personnelles :**
- aucune donnée personnelle modifiée par l’intervention ;
- le rappel personnel `ad6b783a` n’a fait l’objet d’aucune opération ; entrée identique de S1 à S6 ;
- l’acquittement constaté à 23:23 est antérieur à toute injection et n’est pas le fait de l’intervention.

**Aides temporaires** (`build/ref11/ui.py`, `state.py`) : hors dépôt ; `ui.py` retiré ; `state.py` à supprimer après le relevé du 18 décembre.

## 14. Matrice et registre

- [Registre](_v4-ref-09/registre-divergences.md) : section « Suivi V4-REF-11 » ajoutée (D09-04 à 06, D09-34, E-01, D09-35). Entrées d’origine non réécrites.
- [Matrice](_v4-ref-09/matrice-qualification.md) : section « Suivi V4-REF-11 » (BIE-03, REL-02, DON-04, RAP-05, RAP-10, RAP-12).
- [Synthèse](_v4-ref-09/synthese-preparation-v4-ref-10.md) : §0 ter (intervention 3 réalisée en partie ; prérequis de l’intervention 4).
- `docs/INDEX.md` §6.5 : livrable référencé.
- **Référentiel fonctionnel :** aucune actualisation (intervention d’implémentation ; la norme n’a pas changé).

## 15. Limites

- **Délivrance non observée** pour D09-05 et D09-06 : le texte affiché d’une notification réelle modifiée n’a pas été vu. La première échéance d’un nouveau rappel est au plus tôt le lendemain, et il n’existe aucun moyen autorisé de la provoquer plus tôt.
- **Notification déjà affichée puis modifiée** (titre ou nom changés pendant qu’elle est visible) : non observée. Le retrait d’une notification affichée par `cancelReminder` est établi par lecture seulement.
- **D09-34 :** cause non établie (journaux de la période expirés). La continuité hors premier plan sans restriction n’est pas encore observée (§12, relevé du 18 décembre).
- **E-01 :** comparaison avec et sans alarme exacte suspendue (autorisation système requise). L’auteur de la levée de la restriction d’arrière-plan est inconnu.
- **Parcours fiche pour D09-05 :** couvert par test et par chaîne de code (même méthode `updateAndOptionallyMove`), observé physiquement pour le seul balayage.
- **Contrôle du rappel personnel :** son entrée de magasin et son alarme sont stables de S1 à S6 ; sa délivrance reste à observer.

## 16. Préparation de la suite

- **Observation à accomplir** (sans nouveau mandat de développement) : délivrance du 18 décembre, 08:00-09:00 (§12).
- **D09-34 :** si la délivrance du 18 décembre échoue alors que la restriction est levée, la cause applicative redevient plausible (absence de réconciliation à la reprise à chaud, RAP-12). Sinon, la restriction d’arrière-plan (E-01) devient la cause la plus probable du 17 décembre.
- **Pour trancher**, il faudrait, sous mandat :
  - un journal persistant côté application des armements et délivrances ;
  - ou une observation pendant une restriction réactivée par le propriétaire.
- **Intervention 4 (notifications, D09-07 / D09-08) :**
  - D09-04 ne produit plus d’alarme orpheline par changement d’objectif ; la notification orpheline à router (D09-07) ne subsiste que pour des données antérieures ou des cas non qualifiés ;
  - la délivrance réelle reste le prérequis commun ;
  - E-01 : alarme exacte toujours refusée.
- **D09-35** (rafraîchissement de l’arbre Actions) : à rattacher à la convergence interactionnelle ou aux corrections mineures, selon l’arbitrage du propriétaire.
- **Versionnement :** deux fichiers et cinq documents à commiter après autorisation. Organisation suggérée (V4-REF-04) :
  - un commit « rappels » (moteur et tests) ;
  - un commit « références » (rapport, registre, matrice, synthèse, `INDEX.md`).

---

## Verdicts

| # | Objet | Verdict | Fondement |
|---|---|---|---|
| 1 | D09-04 | **Corrigé ; qualifié sur appareil (planification et alarme)** | Tests (échec avant, succès après) ; S5 |
| 2 | D09-05 | **Corrigé ; qualifié au niveau du magasin, délivrance non observée** | Tests ; S2 |
| 3 | D09-06 | **Corrigé ; parcours convergents au niveau du magasin, délivrance non observée** | Tests ; S3, S4 |
| 4 | D09-34 | **Ouvert : cause non établie** ; hypothèse (b) infirmée ; reproduit le 17 décembre | §8 |
| 5 | E-01 | **Ouvert** : restriction levée hors mandat ; alarme exacte refusée ; comparaison suspendue | §8 |
| 6 | Intégrité métier | **Préservée** (manuel / généré, V4-13, temporels, désactivé) | Tests, S1 à S6 |
| 7 | Cohérence des planifications | **Établie pour les opérations observées** : métier, magasin et alarmes concordent sans redémarrage | §12 |
| 8 | Continuité effective | **Non acquise** : délivrance hors premier plan non encore observée (relevé du 18 décembre) | §12, §15 |
| 9 | Préservation cumulative | **Préservée dans la couverture des tests et observations** ; compteurs et sauvegarde non requalifiés physiquement | §6, §9 |
| 10 | Tests | **Satisfaisant** : 260 / 4 / 0 ; tests à pouvoir de détection démontré | §9 |
| 11 | Qualification physique | **Partielle** : planification qualifiée ; délivrance ouverte | §10, §12 |
| 12 | Données utilisateur | **Préservées** : installation cumulative (`firstInstallTime` inchangé), jeu temporaire retiré, rappel personnel intact | §11, §13 |
