# V4-REF-09-C1 — Complément de qualification physique et clôture de l’état initial

**Mandat :** V4-REF-09-C1 (qualification exclusivement ; complète [V4-REF-09](v4-ref-09-qualification-cumulative-patrimoine.md)) · **Cycle :** Inventory 4.1 · **Date :** 17 décembre 2026

**Livrables actualisés :**
- [matrice, section « Complément V4-REF-09-C1 »](_v4-ref-09/matrice-qualification.md)
- [registre, section « Complément V4-REF-09-C1 »](_v4-ref-09/registre-divergences.md)
- [préparation, §0](_v4-ref-09/synthese-preparation-v4-ref-10.md)
- [journal des observations et captures](_v4-ref-09/c1-preuves/journal-observations.md)

**Résultat :**
- La correspondance entre sources et appareil est **établie**.
- La qualification physique est **partielle** : sept minutes d’observation dans l’espace Biens, interrompues lorsque le propriétaire a repris l’appareil, sans aucune autorisation d’écriture.
- Trois divergences sont confirmées (D09-16, D09-18 et D09-19 pour le comportement), deux sont partiellement qualifiées (D09-15, D09-08), et un constat nouveau est ouvert (D09-34 : aucune alarme Android planifiée pendant près de 24 heures).
- **La clôture de l’état initial n’est pas proposée** : des qualifications déterminantes pour les rappels et les notifications restent bloquées (§13).

---

## 1. État initial et correspondance sources / appareil

| Élément | Constat | Preuve |
|---|---|---|
| Dépôt | HEAD `5379791` inchangé depuis V4-REF-09 ; `lib/`, `android/`, `test/` et `pubspec.yaml` sans modification. Seuls ajouts : documents V4-REF-09 et V4-REF-09-C1, non versionnés | `git status` |
| Version source | `2.0.0+6196` ; schéma 25 ; sauvegarde format 2 / données 10 | `pubspec.yaml` ; V4-REF-09 |
| Version installée | `2.0.0`, `versionCode 14199`, `targetSdk 36`, mise à jour le 16 décembre 2026 à 21:53:25, première installation le 25 novembre 2026 (préservée) | `adb_inventory.py version` |
| **Correspondance** | **Établie.** La SHA-256 de `base.apk` (`36081a47…650b`) est identique à celle de `build/app/outputs/apk/debug/app-debug.apk`, compilé à 21:53:14 (`versionCode 14199`). Aucune source n’a été modifiée après cette compilation. Les inspections de V4-REF-09 portent donc sur le code du binaire installé | Journal §1 |
| Modifications depuis V4-REF-09 | Aucune dans le code, les tests ou la configuration | `git status` |
| Appareil | Moto g24 power `ZT322P23HJ`, Android 14, ADB sans fil | `adb devices -l` |
| Conditions Android (E-01) | **Restriction d’arrière-plan active** (`RUN_ANY_IN_BACKGROUND: ignore`) ; **alarme exacte refusée** ; notifications autorisées ; canal `inventory_reminders_v3` | Journal §1 |
| Installation | **Aucune**, car l’APK installé est le binaire de référence | — |
| Application des instructions permanentes (dans la mesure observable) | Le garde-fou de focus a annulé un tap quand le lanceur puis Chess sont passés au premier plan. Les injections ont été arrêtées, sans remise au premier plan forcée devant l’utilisateur. Aucune application étrangère n’a été manipulée ; aucun `HOME`, `BACK` ni enregistrement vidéo. Six captures ciblées. Aucune écriture | Journal §2–3 |

## 2. Références examinées

- Référentiel fonctionnel permanent (TAC-01, 04, 05, 08, 09 ; ARB-01 à 03, 08, 10, 11, 19 ; RAP-05, 12 ; REL-05 ; CHR-03 ; DEM-02).
- Contrat Actions et rappels.
- `docs/dev-adb.md` ; `inventory-project.mdc` §6–7.
- Livrables de V4-REF-09.

**Code relu en complément (I+) :** `ReminderInterventionHandler.kt`, `ReminderActionReceiver.kt`, `inventory_engine.dart:1304-1323` (`setValuation`) et le lieu de conservation de l’état déplié (mémoire, non persistée). Ces lectures ont servi à préciser D09-08 et à classer chaque geste : sans effet persistant, ou écriture.

## 3. Périmètre effectivement qualifié

| Prévu par le mandat | Réalisé |
|---|---|
| §3.1 Environnement | **Complet** |
| §3.2 Intégrité des rappels (D09-04 à 06) | Non observé, faute d’autorisation d’écriture. **Constat nouveau D09-34** par lecture passive |
| §3.2 Notifications (D09-07, 08) | Non observé, faute de notification réelle et d’autorisation. D09-08 précisé par lecture |
| §3.2 Valorisation (D09-15, 19) | D09-19 observé ; D09-15 : position observée, toucher non testé (écriture) |
| §3.2 Saisies et session (D09-10, 12, 13, 16, 17, 18) | D09-16 et D09-18 observés ; les autres non observés (appareil repris, ou écriture) |
| §3.3 Matrice (ARB-19, réserves P) | Observations Biens : 16 identifiants partiellement, plus DEM-02 |
| §3.4 Réserves R-01 à R-06 | Aucune qualifiée (§11) |
| Comparaison entre espaces | **Non réalisée** : seul Biens a été observé |

## 4. Méthode

- **Lectures passives :** `dumpsys` (paquet, alarmes, notifications), `appops` et empreintes.
- **Démarrage :** `ensure` (démarrage à froid, le processus étant arrêté).
- **Gestes :** uniquement par `tool/adb_inventory.py`, ou par une rafale de taps encadrée par deux contrôles du focus. Lecture de l’interface par `uiautomator`, refusée si Inventory n’a pas le focus.
- **Classement préalable de chaque geste :**
  - sans effet persistant : ouvrir et annuler, brouillon non validé, replier et déplier ;
  - écriture : soumis à autorisation, et donc non réalisé.
- **Captures :** uniquement lorsque l’état n’était pas lisible autrement.

**Autorisation demandée sans réponse.** Une demande d’autorisation a été soumise en cours de mandat :
- toucher le ✓ (réécriture à l’identique) ;
- utiliser un bien temporaire pour D09-04, 05, 06 et 12 ;
- simuler l’intention de tap sur une notification pour D09-07.

La demande a été fermée sans réponse. Elle est donc traitée comme un refus.

## 5. Observations par divergence et par disposition

Le détail des conditions, des gestes et des résultats figure dans le journal.

| Divergence | Attendu (norme) | Inspection (V4-REF-09) | Observation (C1) | Conclusion |
|---|---|---|---|---|
| D09-15 (TAC-08, TAC-10) | ✓ actionnable | ✓ hors de la zone tactile du parent | ✓ rendu en `[468,698][538,768]`, hors de la colonne du montant `[538..636]`, sur le titre | Position **confirmée** ; réponse au toucher **NQ** |
| D09-16 (TAC-01, 04, 09) | Brouillon protégé | Hypothèse : masquage et refus | Masqué au repli d’Appartement ; appui moyen et triple clic **refusés sans signal** ; brouillon **intact** au redéploiement | **Confirmée** ; gravité requalifiée en **mineure** (pas de perte) |
| D09-18 (TAC-09, ARB-08) | Le tap dans le vide ferme les états transitoires | Aucun `clearTransientUi` | Sous-ligne maintenue après deux taps dans deux zones vides | **Confirmée** |
| D09-19 (TAC-09 §4 contre la matrice) | Contradiction | Le code ferme le brouillon | Brouillon non vide **détruit** à l’ouverture de la valorisation ; aucun nœud créé | Comportement **confirmé** ; **arbitrage** maintenu. Fait nouveau pour l’arbitrage : la fermeture perd la saisie |
| D09-08 (RAP-02, RAP-05) | « Consulter » et « Reporter » fonctionnels | Relais (trampoline) supposé | I+ : « Reporter » lance son menu depuis le récepteur ; « Consulter » met d’abord son intervention en file, puis lance l’application depuis le récepteur ; « Vu » et le tap sur le corps ne passent pas par ce relais | **Partiellement qualifiée** ; observation réelle requise |
| D09-04, 05, 06, 07, 10, 12, 13, 17 | — | — | Non observés | **NQ** (cause par entrée dans le registre) |

**Observations de conformité, dans Biens seulement :**
- **Rendu :** guides, indentation, coudes et compteurs (ARB-01 à 03, 10) ; centrage d’un arbre court (ARB-11) ; barre d’application et barre de navigation de la même dominante (CHR-03).
- **Gestes :** triple clic qui ouvre un brouillon frère du même type (TAC-04) ; panneau gauche-droite d’un contenant (TAC-05) ; roulette de valorisation (TAC-08).
- **Surfaces :** sous-ligne d’un contenant, avec total et crayon (ARB-19, partiellement) ; pastille de la cloche (REL-05).

## 6. Résultats comparatifs entre espaces

**Non établis.** Les observations s’arrêtent à Biens. Stock, À acheter et Actions n’ont pas été ouverts. Aucune conclusion de Biens n’est étendue aux autres espaces, ni aux autres harmonies.

## 7. Preuves obtenues

Dans [`_v4-ref-09/c1-preuves/`](_v4-ref-09/c1-preuves/) :
- le journal : environnement, 18 interactions numérotées, bilan des données ;
- six captures : état initial, valorisation ouverte, brouillon saisi, valorisation avec brouillon, repli de l’ancêtre, sous-ligne d’un contenant.

Les sorties `dumpsys` sont citées dans le journal sans être archivées en entier, par sobriété.

## 8. Constats confirmés, infirmés, nouveaux

- **Confirmés :** D09-16, D09-18, D09-19 (comportement).
- **Partiellement qualifiés :** D09-15, D09-08.
- **Infirmés :** aucun. Aucune observation ne contredit l’inspection.
- **Nouveau constat : D09-34.** Le 17 décembre à 22:16, aucune alarme Inventory n’était planifiée. Les dernières annulations faites par l’application remontent au 16 décembre (19:15 à 22:09), toutes pour le 17 décembre à 08:00, et aucune délivrance n’est tracée. Une alarme a été replanifiée au démarrage à froid, pour le 18 décembre à 08:00, en mode inexact. La cause n’est pas établie (trois hypothèses dans le registre). Gravité potentiellement majeure, car un rappel peut être manqué.
- **Nouvelle condition hors produit : E-01.** Restriction d’arrière-plan et alarme exacte refusée sur l’appareil de référence.

## 9. Hypothèses restant ouvertes

- **D09-08 :** blocage réel du relais par Android 14 pour « Reporter » et « Consulter ».
- **D09-34 :** cause de l’absence de planification.
- **D09-04 :** effet d’une alarme orpheline à son déclenchement.
- **Comportement de la délivrance sous E-01** : retard, regroupement ou suppression.

## 10. Couverture cumulative avant et après le complément

Dénominateur : 123 identifiants.

| Mesure | Après V4-REF-09 | Après C1 |
|---|---:|---:|
| Examinés dans le code | 123 | 123 |
| Avec au moins une observation physique (partielle) | 0 | **17** (16 en Biens ou côté système, plus DEM-02) |
| Observés de manière exhaustive | 0 | 0 |
| États : conforme / partiel / EA / CD / NQ | 87 / 25 / 7 / 1 / 3 | 87 / 25 / 7 / 1 / 3 (inchangés) |
| Divergences (D09-nn) | 33 | 34 |
| Divergences prioritaires du mandat (§3.2, 13) : confirmées / partiellement qualifiées / NQ | — | 3 / 2 / 8 |
| Réserves qualifiées | 0 / 6 | 0 / 6 |

## 11. Opérations non réalisées et raisons

| Opération | Raison |
|---|---|
| D09-04, 05, 06 (objectif, renommages) | Écriture : autorisation non accordée |
| D09-07 (tap sur la notification) | Pas de notification réelle avant le 18 décembre vers 8 h ; simulation non autorisée (risque d’acquittement) |
| D09-08 (« Consulter » et « Reporter » réels) | Notification réelle requise ; condition E-01 |
| D09-12 (échec de renommage Actions) | Écriture possible : non autorisée |
| D09-15 (toucher le ✓) | Réécriture du nœud même à valeur inchangée : non autorisée |
| D09-10, 13, 17 ; R-05 ; comparaison entre espaces ; ARB-19 hors Biens | Sans écriture, mais **appareil repris par son propriétaire** (journal, étape 18). Injections arrêtées conformément à `inventory-project.mdc` §6 |
| R-01, R-02, R-04 | Écriture ou acquittement : non autorisés |
| R-03 | Notification réelle requise |
| R-06 (conflits C2, C3, C9) | Appareil indisponible |
| Modification des réglages batterie et alarme exacte | Paramètres Android : application étrangère, hors du périmètre autorisé |
| Tests automatisés | Interdits par le mandat |

## 12. Arbitrages et autorisations nécessaires

**Autorisations, limitées à leur objet :**
1. **D09-15 :** toucher le ✓ avec la valeur inchangée (réécriture à l’identique).
2. **D09-04, 05, 06, 12 et D09-34 :** jeu temporaire. Créer un bien temporaire avec un objectif, son action et son rappel ; changer l’objectif ; renommer par la fiche puis inline ; lire le magasin natif de planification (`run-as`, lecture seule) ; supprimer ensuite le bien temporaire et son action.
3. **D09-07 :** simuler l’intention de tap sur la notification pour le rappel en attention, ou attendre une notification réelle.
4. **D09-08 et R-03 :** une notification réelle, appareil connecté. Le propriétaire touche « Consulter » et « Reporter » ; lecture du logcat ensuite.
5. **R-01, R-02, R-04 :** écriture ou acquittement sur un rappel, éventuellement celui du jeu temporaire.

**Décisions du propriétaire :**
- **E-01 :** lever la restriction d’arrière-plan et accorder l’alarme exacte pour la qualification, ou qualifier dans les conditions actuelles.
- **D09-19 :** protection du brouillon ou fermeture.
- **Arbitrages antérieurs inchangés :** Q5, X2 et OUV-05, OUV-08, OUV-09.

## 13. Conditions de poursuite du cycle Inventory 4.1

- **Intervention 2 (sécurisation du patrimoine) :** possible sans condition de qualification préalable, car elle ne touche pas au code applicatif. Elle suppose un mandat qui autorise le commit.
- **Interventions 3 (intégrité des rappels) et 4 (notifications) :** **bloquées** jusqu’à la qualification physique de D09-04, D09-34, D09-07 et D09-08 (autorisations 2 à 4) et à la décision sur E-01. Sinon, le propriétaire peut décider de les engager sur la seule base de l’inspection, en acceptant le risque.
- **Intervention 5 (convergence interactionnelle) :** peut s’appuyer sur D09-16, 18 et 19 confirmés. Elle reste conditionnée à l’arbitrage de D09-19 et aux observations d’Actions (D09-10, 13), qui ne nécessitent pas d’écriture.

## 14. Verdicts

| Axe | Verdict |
|---|---|
| Correspondance sources / appareil | **Établie** (empreinte identique, aucune modification postérieure) |
| Qualification physique | **Partielle, interrompue** : Biens seulement ; appareil repris ; aucune autorisation d’écriture |
| Intégrité des rappels | **Non qualifiée physiquement** pour D09-04 à 06. **Constat nouveau D09-34** observé, cause non établie |
| Parcours des notifications | **Non qualifié physiquement** ; D09-08 précisé par lecture |
| Valorisation | **Partiellement qualifiée** : D09-19 confirmé ; position de D09-15 confirmée, toucher NQ |
| Protection des saisies | **Partiellement qualifiée** : perte confirmée à la valorisation (D09-19) ; masquage sans perte (D09-16) ; Actions (D09-10) et renommage (D09-12) NQ |
| Cohérence interactionnelle | **Partiellement qualifiée** : D09-18 confirmé ; D09-13 et D09-17 NQ ; aucune comparaison entre espaces |
| Réserves antérieures | **Non qualifiées** (0 sur 6), causes documentées |
| Couverture cumulative | Code : 123/123. Observation physique partielle : 17/123. Exhaustive : 0 |
| Préparation des interventions suivantes | **Établie pour l’intervention 2** ; **conditionnelle pour 3 à 5** (blocages listés au §12) |

**Clôture de l’état initial :** **non proposée.** Les connaissances et les limites sont documentées, mais les qualifications déterminantes pour les interventions 3 et 4 restent bloquées par les autorisations, la disponibilité de l’appareil, l’absence de notification réelle et la condition E-01. Le mandat s’arrête ici : ni la sécurisation du patrimoine, ni V4-REF-10, ni aucune autre intervention n’est engagée.
