# V4-REF-09 — Registre des divergences

**Date :** 17 décembre 2026 · **Mandat :** V4-REF-09 · **Matrice :** [`matrice-qualification.md`](matrice-qualification.md)  
**Identifiants :** `D09-nn` pour les divergences, `R-nn` pour les réserves non bloquantes. Ces identifiants sont stables et ne seront pas renumérotés.  
**Niveau de preuve :** toutes les entrées reposent sur une inspection de code (chaîne examinée) faite sur le commit `5379791`. **Aucune n’a été observée sur l’appareil**, qui n’était pas connecté. « Cause démontrée » signifie démontrée par lecture du code, non par observation. Les causes supposées sont signalées comme hypothèses.  
**Gravité :**
- **Majeure** : parcours essentiel atteint ou intégrité de la planification compromise.
- **Mineure** : écart localisé avec contournement.
- **Doc.** : écart sans effet sur l’exécution.

**Régression démontrée :** aucune. Aucune divergence ne s’accompagne d’un état antérieur conforme établi. Pour D09-07, `git log -S` montre que le parcours notification passe par `_navigateToBellEntry` depuis `069d6f1`.

---

## Groupe A — Évolutions approuvées restant à réaliser

Cause commune : décisions approuvées (section 21, annexe A) dont l’implémentation n’est pas encore faite. Ce ne sont pas des défauts.

### D09-01 — Compactage des chemins hors Actions
- **Exigences :** ARB-05, ARB-16, IDN-03 (RET-19).
- **Attendu :** chaînes `A › B › C` dans les quatre espaces, selon les règles ARB-16.
- **Constaté :**
  - Actions : réalisé (`_mustStandAlone`, `_canJoinPath`, `computeEntries`, privés à `actions_tree_screen.dart:905-983`).
  - Biens, Stock, À acheter : absent.
- **Preuves :** I.
- **Cause démontrée :** le mécanisme est implémenté dans l’écran Actions, et non dans le socle `lib/app/tree/`.
- **Interdépendances :**
  - ancrage Y (clés `path-…` déjà prises en charge) ;
  - compteurs (ARB-18) ;
  - D09-02 (À acheter) ;
  - TAC-04/TAC-11 (création sous un segment) ;
  - triple clic, sous-ligne et balayage sur une ligne composée.
- **Gravité :** évolution.
- **Nature :** extraction et mutualisation vers le socle, puis application à `InventoryTreeScreen`.

### D09-02 — Identité des branches À acheter au déploiement
- **Exigences :** ARB-06, ARB-18, ACH-02 (RET-18).
- **Attendu :** titre et `(N)` conservés au déploiement.
- **Constaté :** `toBuyIconOnly = space == toBuy && structural && expanded` (`inventory_tree_screen.dart:2208-2209`) masque le titre et le compteur.
- **Preuves :** I.
- **Cause démontrée :** branche conditionnelle conservée.
- **Interdépendances :** D09-01 (le compactage d’À acheter suppose des titres visibles) ; géométrie de la ligne.
- **Gravité :** évolution.
- **Nature :** retrait de la condition et vérification de la géométrie.

### D09-03 — Activation du rappel depuis la fiche Action
- **Exigences :** FIC-04 §1, FIC-05, RAP-01, RAP-06, IDN-04.
- **Attendu :** la fiche permet d’activer un rappel absent ; le balayage n’est pas la seule porte.
- **Constaté :** la section n’est rendue que si `_reminder != null` (`action_creation_screen.dart:622`). `_removeReminder` supprime le rappel immédiatement, hors de la validation de la fiche.
- **Preuves :** I.
- **Cause démontrée :** fonctionnalité non implémentée.
- **Interdépendances :**
  - D09-22 (atomicité de la fiche) ;
  - D09-04 et D09-06 (émission de planification) ;
  - Q5 (désactivation sans retrait) ;
  - roulette 1..90 (`ReminderIntervalWheel`, réutilisable).
- **Gravité :** évolution.
- **Nature :** fonctionnalité approuvée, à réaliser.

## Groupe B — Écritures de rappel hors des API de planification

**Cause commune démontrée :** des chemins du moteur modifient ou suppriment des rappels, ou des titres d’action, sans émettre de `ReminderScheduleRequest`. Seule la réconciliation globale du démarrage à froid les réaligne (`main_navigation_screen.dart`, jamais à la reprise à chaud). À l’inverse, `deleteAction` capture l’identifiant et émet `cancelIds` (`inventory_engine.dart:2241-2255`).

### D09-04 — Retrait par changement d’objectif sans annulation Android
- **Exigences :** BIE-03, REL-02, RAP-10, RAP-12, DON-04.
- **Attendu :** le retrait d’une action d’origine supprime son rappel et annule sa planification.
- **Constaté :** dans `_syncObjectiveActions` (`inventory_engine.dart:2323-2374`), lors d’un passage à « Aucun » ou d’un conflit d’origine, l’action est supprimée et son rappel part en cascade SQLite. Aucune émission n’a lieu ; la pastille de la cloche n’est pas rafraîchie.
- **Conditions :** rappel actif sur une action d’origine objectif, puis changement d’objectif par balayage ou par la fiche Bien.
- **Preuves :** I. Le test V4-13 couvre SQLite, sans assertion sur la planification.
- **Effet probable (hypothèse forte) :** une alarme Android orpheline peut déclencher une notification sur une action disparue jusqu’au prochain démarrage à froid. Le comportement du récepteur Kotlin sur un identifiant inexistant n’a pas été observé.
- **Interdépendances :** D09-05, D09-06, D09-07 (tap sur une notification orpheline).
- **Gravité :** **majeure** (intégrité de la planification).
- **Nature :** correction du moteur, par émission d’annulation et de rafraîchissement.

### D09-05 — Titre d’action réécrit par objectif, non propagé à la notification
- **Exigences :** BIE-03, FIC-04 §7, RAP-12.
- **Constaté :** la branche `update` de `_syncObjectiveActions` modifie le titre sans replanifier. Le texte de la notification déjà planifiée reste l’ancien.
- **Preuves :** I.
- **Cause démontrée :** voir le groupe.
- **Gravité :** mineure.
- **Nature :** correction du moteur.

### D09-06 — Renommage d’un bien par la fiche, non propagé aux rappels
- **Exigences :** RAP-12, FIC-04 §7, IDN-04.
- **Constaté :**
  - `renameNode` (parcours inline) réconcilie ;
  - le renommage par la fiche Bien (`updateAndOptionallyMove`) ne réconcilie pas.
- **Effet :** deux parcours du même résultat aboutissent à des états différents (IDN-04).
- **Preuves :** I.
- **Gravité :** mineure.
- **Nature :** correction du moteur et convergence des parcours.

## Groupe C — Parcours depuis la notification

### D09-07 — La notification n’ouvre pas la fiche et n’acquitte pas
- **Exigences :** NAV-03, RAP-03, RAP-05, RAP-07.
- **Attendu :** le tap ou « Consulter » ouvre la fiche de l’action et acquitte l’attention.
- **Constaté :** la chaîne est `_openReminderFromNotification` → `_navigateToBellEntry` → `ActionsTreeScreen.openDetailForAction` (`actions_tree_screen.dart:323-350`). Elle fait `clearTransientUi`, puis `reload`, puis recherche la feuille dans `visibleRows`. **Si la feuille n’est pas visible, elle s’arrête silencieusement.** Sinon, elle ouvre seulement la sous-ligne. Ni fiche ni acquittement.
- **Commentaire du code :** `main_navigation_screen.dart:330` affirme à tort « Opening the fiche acknowledges ».
- **Rapports historiques :** V4-RAP-04-C2 et V4-RAP-04-C4 décrivent un parcours vers la fiche. Ils ne sont pas réécrits.
- **Preuves :** I.
- **Cause démontrée :** réutilisation de la localisation dans l’arbre à la place de l’ouverture de la fiche.
- **Interdépendances :** D09-08 ; DON-06 (indicateur de fiche non consultée) ; D09-04 (notification orpheline).
- **Gravité :** **majeure** (parcours essentiel des rappels).
- **Régression :** non démontrée.
- **Nature :** correction d’intégration.

### D09-08 — « Consulter » et « Reporter » lancés par un récepteur (Android 12+)
- **Exigences :** RAP-02, RAP-05.
- **Constaté :** les actions de notification utilisent `PendingIntent.getBroadcast` (`ReminderAlarmController.kt:451, 578`) ; `ReminderActionReceiver.kt:37` appelle `context.startActivity` ; `targetSdk = 36`.
- **Hypothèse non vérifiée :** Android 12+ restreint les lancements d’activité depuis un récepteur (« trampoline »). Si la restriction s’applique, « Consulter » n’ouvrirait pas l’application, et « Reporter » (seule surface du report, cf. Q5) pourrait ne pas aboutir à l’écran attendu. L’effet exact dépend du traitement du report (en arrière-plan ou dans l’activité), non tranché ici.
- **Preuves :** I sur les prémisses ; aucune observation.
- **Qualification requise :** appareil réel et logcat filtré sur le package `io.github.cometom3.inventory`.
- **Gravité :** potentiellement majeure ; classée **NQ**.
- **Nature :** qualification préalable, puis correction éventuelle.

### D09-09 — Heure modifiée après un acquittement : attention réapparue
- **Exigences :** RAP-07, RAP-09.
- **Constaté :** déplacer l’heure souhaitée après un acquittement recalcule une occurrence qui peut précéder l’acquittement selon le calcul, et l’attention réapparaît. C’est un cas limite.
- **Preuves :** I (déduction du calcul `inventory_engine.dart:3211-3231`).
- **Gravité :** mineure.
- **Nature :** correction de règle après confirmation de l’intention.

## Groupe D — Intégration de l’hôte Actions à la session commune

**Cause commune démontrée :** `ActionsTreeScreen` utilise le coordinateur partagé, mais conserve un champ de saisie et une logique d’engagement propres. Il n’appelle pas `syncDraftFromText`, et duplique le détecteur de tap (X13) et l’accrochage du balayage.

### D09-10 — Brouillon sœur Actions détruit implicitement (X3 confirmé et étendu)
- **Exigences :** TAC-02, TAC-04, TAC-05, TAC-09, TAC-11, ACT-04, NAV-02.
- **Attendu :** un brouillon non vide est protégé ; un geste concurrent ne le détruit pas ; le changement d’espace le conserve.
- **Constaté :** dans Actions, le brouillon est fermé par l’appui moyen, le balayage, un tap ailleurs et le changement d’espace (`actions_tree_screen.dart:117-128`). Biens, Stock et À acheter sont conformes.
- **Preuves :** I.
- **Gravité :** **majeure** (perte de saisie).
- **Nature :** convergence vers le mécanisme commun.

### D09-11 — Ligne de saisie Actions parallèle
- **Exigences :** TAC-04, TAC-10, TAC-11, IDN-03.
- **Constaté :** ligne propre (✓ et ×, icône statique) au lieu de la ligne de création partagée.
- **Preuves :** I.
- **Gravité :** mineure.
- **Nature :** mutualisation. Elle résout D09-10 du même mouvement.

### D09-12 — Renommage Actions : saisie perdue en échec, écriture inutile
- **Exigence :** TAC-10.
- **Constaté :** en cas d’échec, le champ est fermé et la saisie perdue ; un nom inchangé est quand même écrit.
- **Preuves :** I.
- **Gravité :** mineure.

### D09-13 — Tap sur une branche Actions sans fermeture du panneau de feuille
- **Exigences :** TAC-01, TAC-05.
- **Constaté :** un panneau de balayage ouvert sur une feuille reste ouvert au tap sur une branche.
- **Preuves :** I.
- **Gravité :** mineure.

### D09-14 — Libellés Actions
- **Exigences :** TAC-05, TAC-14.
- **Constaté :** « Modifier » et « Retirer cette action ? » ne suivent pas les libellés de la matrice (sans effet fonctionnel).
- **Preuves :** I.
- **Gravité :** mineure.

## Groupe E — Session commune Biens / Stock / À acheter

### D09-15 — ✓ de valorisation hors de la zone tactile
- **Exigences :** TAC-08, TAC-10, IDN-04.
- **Attendu :** le ✓ valide la valeur en cours d’édition.
- **Constaté :** le ✓ est un `Positioned(left: -actionColumnWidth)` dans un `Stack(clipBehavior: Clip.none)` de largeur `priceColumnWidth + actionColumnWidth` (`inventory_tree_screen.dart:2536-2556`). Flutter ne teste pas les zones tactiles hors des limites du parent ; le ✓ est donc affiché mais inerte. La validation reste possible par d’autres voies (clavier).
- **Preuves :** I ; cause démontrée par la sémantique de hit-test de Flutter.
- **Limite :** non observé sur l’appareil.
- **Interdépendance :** modèle correct déjà présent dans `ReminderIntervalEditTrailing`.
- **Gravité :** **majeure** (contrôle principal du parcours rapide).
- **Nature :** correction de mise en page.

### D09-16 — Brouillon masqué par le repli d’un ancêtre (hypothèse)
- **Exigences :** TAC-01, TAC-04, TAC-09.
- **Constaté :** le repli d’un ancêtre d’un brouillon ouvert ne semble pas protéger le brouillon, qui disparaîtrait de la vue.
- **Preuves :** I partielle ; **hypothèse**.
- **Gravité :** à confirmer.
- **Nature :** observation, puis correction éventuelle.

### D09-17 — Appui moyen refusé pendant un renommage
- **Exigence :** TAC-02.
- **Constaté :** l’appui moyen est ignoré au lieu de fermer proprement le renommage.
- **Preuves :** I.
- **Interdépendance :** OUV-05 (renommage).
- **Gravité :** mineure.

### D09-18 — Tap dans le vide sans fermeture
- **Exigences :** TAC-09, ARB-08.
- **Constaté :** aucun `clearTransientUi` au tap hors ligne.
- **Preuves :** I.
- **Gravité :** mineure.

### D09-19 — Ouverture de la valorisation et brouillon ouvert
- **Exigences :** TAC-09 §4 et la matrice de session.
- **Constaté :** les deux textes divergent sur la protection du brouillon à l’ouverture de la valorisation ; le code ferme le brouillon.
- **Classification :** **contradiction documentaire, à arbitrer**.
- **Gravité :** doc. / mineure.

## Groupe F — Métier

### D09-20 — Fiche Action avec un inventaire Biens vide
- **Exigences :** ACT-02, FIC-02.
- **Constaté :** ni sélecteur ni `+`, donc enregistrement impossible, sans explication.
- **Preuves :** I.
- **Gravité :** mineure.

### D09-21 — Conversion et déplacement dans une même validation
- **Exigence :** BIE-07.
- **Constaté :** la combinaison est refusée.
- **Preuves :** I.
- **Gravité :** mineure.

### D09-22 — Enregistrement de la fiche Action en deux transactions
- **Exigence :** FIC-04 §4.
- **Constaté :** l’action et le rappel sont écrits en deux appels `_run` successifs ; un échec intermédiaire laisse un état partiel.
- **Preuves :** I.
- **Gravité :** mineure. Préalable à D09-03.

### D09-23 — Acquisitions partielles successives vers Biens refusées
- **Exigences :** ACH-03 ; OUV-09.
- **Constaté :** la deuxième acquisition partielle d’un même besoin vers Biens crée un homonyme, refusé par l’unicité des noms.
- **Preuves :** I.
- **Classification :** **arbitrage ouvert** ; conséquence nouvelle d’OUV-09.
- **Gravité :** majeure pour ce parcours.

### D09-24 — Info-bulle sur le FAB Actions
- **Exigence :** MSG-01.
- **Constaté :** une info-bulle subsiste (`main_navigation_screen.dart:780`).
- **Gravité :** mineure.

### D09-25 — Résidus : code inatteignable et commentaires obsolètes
- **Exigences :** TAC-07, FIC-05, RAP-04 (Q5).
- **Constaté :**
  - code sans appelant : `cycleReminderInterval`, `quickCycleDays`, `setReminderEnabled`, `ReminderConfigPanel`, `ReminderDurationControl`, `ReminderEnabledToggle`, `configureNodeReminder`, `isDrawerOccurrenceVisible` ;
  - libellé a11y « Parcourir la fréquence » ;
  - commentaires obsolètes `main_navigation_screen.dart:359-360` (« J0–J2 window ») et `tree_trailing_controls.dart:74-77`.
- **Interdépendance :** Q5 détermine le sort d’une partie de ce code.
- **Gravité :** dette.

## Groupe G — Contradictions documentaires

| ID | Références en tension | Constat | Suite |
|---|---|---|---|
| D09-26 | ICO-05 (leading 22×22 avec photo) contre BIE-05 et le code (18 dp, photo en sous-ligne) | Le code suit BIE-05 | Arbitrage rédactionnel |
| D09-27 | ACT-03 « balayage LTR » contre TAC-06 et le contrat (panneau RTL) | Le code suit TAC-06 | Correction rédactionnelle |
| D09-28 | BIE-02 « ne pas forcer 0 $ » contre TAC-04 et TAC-11 (0 $ initial à la création) | Le code suit TAC-04 et TAC-11 | Arbitrage |
| D09-29 | TAC-08 (appui moyen sur $) contre TAC-09 (tap) | Le code accepte les deux | Arbitrage |
| D09-30 | Le référentiel mentionne une dette du contrat Actions §3.4/§4.4 déjà résorbée par V4-REF-07 | Mention périmée | Actualisation |
| D09-31 | `docs/dev-adb.md` (série `8xxx`) contre les installations réelles (`14xxx`) | Convention non suivie | Actualisation ou décision |

## Groupe H — Qualification technique (tests, hors produit)

### D09-32 — Tests périmés
- **Constaté :**
  - `inventory_database_test.dart` attend le schéma 21 au lieu de 25 (2 échecs) ;
  - `inventory_creation_test.dart` ne compile plus (signature changée) ;
  - `integration_test` appelle `addInside`, qui n’existe plus.
- **Nature :** défauts de test, non du produit.

### D09-33 — Tests qui écrivent dans les annexes historiques
- **Constaté :** `test/core/domain/title_linguistics_sondage_test.dart:57` et ses analogues réécrivent `docs/rapport-v4/_v4-09-c2/sondage-interpretation.tsv` et les fichiers C7 à C10. Pendant ce mandat, le fichier C2 a été modifié (par exemple `construction` devenu `drill`, `shopping_bag` devenu `hiking_pack`) et **restauré** par `git checkout`. Les fichiers C7 à C10 ont été réécrits à l’identique.
- **Nature :** hygiène des tests, qui ne doivent pas écrire dans des preuves historiques.

---

## Réserves non bloquantes

| ID | Réserve | Référence |
|---|---|---|
| R-01 | Sous-ligne de bulle repliée après une édition | RAP-08 |
| R-02 | Libellé « Pertinent » persistant après acquittement | RAP-11 |
| R-03 | Pastille non rafraîchie après un « Vu » natif (à confirmer) | REL-05 |
| R-04 | Balayage sans effet visible sur un rappel déjà actif | RAP-06 |
| R-05 | Cloche masquée pendant un formulaire | RAP-04 |
| R-06 | Conflits d’armement C2, C3, C9 non observés | TAC-03, TAC-12 |

## Divergences antérieures réexaminées

| Réf. | Conclusion V4-REF-09 |
|---|---|
| X1 | Norme et code concordent : conforme |
| X2 | Confirmée ; arbitrage ouvert |
| X3 | Confirmée et **étendue** : D09-10 |
| X12 | Nom vide : confirmée, mineure (intégrée au lot B) |
| X13 | Détecteur de tap dupliqué : confirmée (groupe D) |
| Q5 | Confirmée : surfaces inatteignables (D09-25) ; report seulement dans la notification (D09-08) |
| Q6 | Confirmée : troncature à 2000 |
| OUV-09 | Confirmé ; conséquence nouvelle D09-23 |
| Annexe A | Lignes revérifiées individuellement ; écarts levés et nouveaux écarts reportés ci-dessus |

---

## Complément V4-REF-09-C1 (17 décembre 2026)

**Rapport :** [`v4-ref-09-c1-complement-qualification-physique-etat-initial.md`](../v4-ref-09-c1-complement-qualification-physique-etat-initial.md) · **Journal :** [`c1-preuves/journal-observations.md`](c1-preuves/journal-observations.md)

**Version observée :** `versionCode 14199`, binaire identique à l’APK compilé depuis les sources inspectées.

Les entrées ci-dessus (V4-REF-09) sont conservées telles quelles. Ce complément ajoute les observations physiques (**P**), les lectures de code complémentaires (**I+**) et l’état actualisé.

**États :**
- **Confirmée** : observée conformément à l’inspection.
- **Infirmée.**
- **Partiellement qualifiée.**
- **Non reproductible.**
- **NQ** : non qualifiée, avec la cause indiquée.
- **Arbitrage.**

### Divergences prioritaires

| ID | Observation ou complément | Reproductibilité | État après C1 | Limite restante |
|---|---|---|---|---|
| D09-04 | Non observé : exige un objectif avec rappel, puis un passage à « Aucun », c’est-à-dire une écriture non autorisée | — | **NQ** (autorisation) | Cause par inspection inchangée ; voir aussi D09-34 |
| D09-05 | Idem, et le titre n’est visible que sur une notification réelle | — | **NQ** (autorisation, notification réelle) | — |
| D09-06 | Non observé : renommages par la fiche et inline sur un bien avec rappel (écriture) | — | **NQ** (autorisation) | Moyen identifié pour une prochaine fois : lecture du magasin natif de planification (`run-as`, sans écriture), avant et après |
| D09-07 | Aucune notification réelle disponible : prochaine alarme le 18 décembre entre 8 h et 9 h. La simulation de l’intention de tap (`am start` avec extras) n’a pas été autorisée | — | **NQ** (notification réelle, autorisation) | Cause par inspection inchangée |
| D09-08 | **I+ :** `ReminderInterventionHandler.kt:176-215` met d’abord en file une intervention « Consulter » durable, puis appelle `startActivity` depuis le récepteur. `ReminderActionReceiver.kt:28-37` lance `ReminderSnoozeActivity` (menu de report) depuis le récepteur. « Vu » s’exécute entièrement dans le récepteur, sans lancer d’activité. Le tap sur le corps utilise `PendingIntent.getActivity` (`ReminderAlarmController.kt:474`), sans relais | — | **Partiellement qualifiée.** Hypothèse précisée : si Android bloque le relais, « Reporter » n’ouvre pas son menu, ce qui rend le report impossible ; « Consulter » n’ouvre pas l’application, mais son intervention serait appliquée au prochain lancement ; « Vu » et le tap sur le corps ne sont pas concernés | Observation sur une notification réelle et lecture du logcat requises. Inventory est en restriction d’arrière-plan et l’alarme exacte est refusée : la délivrance demain matin peut être retardée |
| D09-10 | Non observé : appareil repris par son propriétaire avant l’espace Actions | — | **NQ** (appareil indisponible) | Observation sans écriture possible |
| D09-12 | Non observé : provoquer un échec de renommage peut écrire si le renommage réussit | — | **NQ** (autorisation) | — |
| D09-13 | Non observé (Actions) | — | **NQ** (appareil indisponible) | Sans écriture possible |
| D09-15 | **P :** le ✓ « Enregistrer » est rendu en `[468,698][538,768]`, à gauche de la colonne du montant `[538..636]`, sur la zone du titre de la ligne. Non touché : si le ✓ répond, `setValuation` → `_writeNode` réécrit le nœud même si la valeur est inchangée | 1 ouverture | **Partiellement qualifiée** (position confirmée ; réponse au toucher NQ) | Autorisation d’une réécriture à l’identique requise |
| D09-16 | **P :** repli de l’ancêtre Appartement avec un brouillon non vide sous Chambre › Support. Le brouillon est masqué ; l’appui moyen sur Stationnement et le triple clic sur Jeep Patriot sont **refusés sans signal** ; au redéploiement, le brouillon réapparaît **intact** | 1 fois par geste | **Confirmée** (hypothèse levée). **Gravité requalifiée en mineure** : pas de perte de saisie, mais un blocage silencieux | Ressenti non évalué par l’utilisateur ; espaces Stock et À acheter non observés |
| D09-17 | Non observé : interruption avant l’ouverture du renommage (journal, étape 18) | — | **NQ** (appareil indisponible) | Sans écriture possible, en abandonnant le renommage sans le soumettre |
| D09-18 | **P :** sous-ligne de Chambre ouverte ; tap dans le vide sous l’arbre, puis au-dessus : la sous-ligne reste ouverte | 2 taps, 2 zones | **Confirmée** | Biens seulement |
| D09-19 | **P :** un brouillon non vide `Qtest` disparaît à l’ouverture de la valorisation de Support, sans création de nœud. La saisie est perdue | 1 fois | **Comportement confirmé ; arbitrage maintenu.** L’observation montre que la norme de la matrice (fermer) entraîne une perte de saisie, contraire à TAC-09 §4 | Décision du propriétaire |

### Réserves

| ID | État après C1 | Raison |
|---|---|---|
| R-01 | **NQ** | Exige une édition dans la bulle, donc une écriture (nouvelle ancre) |
| R-02 | **NQ** | Exige un acquittement |
| R-03 | **NQ** | Exige un « Vu » sur une notification réelle. La pastille « 1 » est observée, mais pas son rafraîchissement |
| R-04 | **NQ** | Un balayage sur un rappel actif peut écrire ; non autorisé |
| R-05 | **NQ** | Observable sans écriture (formulaire de création annulé), mais l’appareil a été repris avant |
| R-06 | **NQ** | Conflits C2, C3 et C9 non provoqués (appareil indisponible) |

### Nouveau constat

### D09-34 — Aucune planification Android entre le 16 décembre 22:09 et l’ouverture du 17 décembre
- **Exigences :** RAP-05, RAP-12.
- **Attendu :** tant qu’un rappel actif existe, une alarme Android est planifiée pour sa prochaine occurrence. La réconciliation globale ne fait que réaligner.
- **Constaté (P, lectures passives) :**
  - le 17 décembre à 22:16, le processus était arrêté et **aucune alarme Inventory n’était en attente** ;
  - l’historique système liste 10 suppressions `alarm_cancelled`, faites par l’application le 16 décembre entre 19:15 et 22:09:38, toutes visant le 17 décembre à 08:00 ;
  - aucune délivrance n’est enregistrée ;
  - après le démarrage à froid de 22:18, une alarme est planifiée pour le 18 décembre à 08:00, avec une fenêtre d’une heure ;
  - la cloche affichait « 1 ».
- **Conséquence probable :** le rappel dû le 17 décembre à 08:00 n’a pas fait l’objet d’une alarme Android. Une notification aurait pu être délivrée puis retirée sans trace ; aucune notification n’était affichée à 22:16.
- **Cause : non établie. Hypothèses :**
  - (a) une dernière opération du 16 décembre à 22:09 a annulé sans replanifier, par exemple une annulation globale ou un chemin du groupe B ;
  - (b) un arrêt forcé ou une mise à jour du paquet a vidé les alarmes après la dernière replanification (opérations de qualification du 16 décembre) ;
  - (c) un effet propre au constructeur, lié à la restriction d’arrière-plan.

  L’historique ne permet pas de trancher.
- **Interdépendances :** groupe B (D09-04 à D09-06) ; RAP-12 (aucune réconciliation à la reprise à chaud) ; condition d’environnement E-01.
- **Gravité :** potentiellement majeure, car un rappel peut être manqué.
- **Nature :** qualification ciblée préalable (journal applicatif et `dumpsys alarm` autour d’opérations identifiées), puis correction éventuelle.

### Condition d’environnement (hors produit)

**E-01.** Sur l’appareil de référence, Inventory est en **restriction d’arrière-plan** (`RUN_ANY_IN_BACKGROUND: ignore`, réglage batterie « Restreint ») et l’**alarme exacte est refusée**. Ce réglage relève du propriétaire de l’appareil, et sa modification passe par les Paramètres Android, hors du périmètre autorisé. Il conditionne toute qualification de la délivrance des notifications. Le référentiel ne prévoit pas de comportement applicatif pour ce cas ; ce n’est pas une divergence.

---

## Suivi V4-REF-10 (17 décembre 2026)

**Rapport :** [`v4-ref-10-securisation-perennisation-patrimoine.md`](../v4-ref-10-securisation-perennisation-patrimoine.md)

Les entrées V4-REF-09 et C1 ci-dessus restent l’état initial de référence. Ce suivi ne porte que sur les divergences hors produit traitées par V4-REF-10.

| ID | Traitement | État après REF-10 | Limite restante |
|---|---|---|---|
| D09-31 | `docs/dev-adb.md` actualisé : `versionCode = flutter.versionCode`, sans décalage propre au projet. APK universel : `N`. Découpage par ABI : `N+1000/+2000/+4000`. La règle « `+2000` / 8xxx » ne valait que pour l’APK arm64 découpé. Contrôles du code produit et installé, empreinte `base.apk` et `firstInstallTime`. Aucune nouvelle convention | **Levée (documentaire)** | Procédure non rejouée sur l’appareil (intervention interdite par le mandat) |
| D09-32 | `inventory_database_test` : 21 → 25 (DON-01, SAU-01). `inventory_creation_test` : `awaitingSheetConsultation` transmis. Suite : 253 réussis, 4 ignorés (ARCH-05), 0 échec | **Levée pour `test/`** | `integration_test/dev17_android_smoke_test.dart` est obsolète par construction (parcours V1 remplacés). Il n’a pas été actualisé ; mandat dédié et appareil requis (`docs/testing.md` §8) |
| D09-33 | Sorties de qualification redirigées vers `build/qualification/`. Promotion explicite par `INVENTORY_PROMOTE_QUALIFICATION=1` (`docs/testing.md` §7). Empreintes de `docs/` identiques avant et après la suite complète, hors documents volontairement modifiés | **Levée** | Les outils historiques C7, C8 et C9 réécrivent aussi `lib/core/icons/` : à ne pas relancer hors mandat |

Restent ouverts sans changement : les qualifications physiques (groupe B, D09-07, D09-08, D09-10 à D09-19), D09-34, la condition E-01, les divergences applicatives et les arbitrages.

---

## Suivi V4-REF-11 (17 décembre 2026)

**Rapport :** [`v4-ref-11-integrite-continuite-planification-rappels.md`](../v4-ref-11-integrite-continuite-planification-rappels.md)

Les entrées ci-dessus restent l’état initial de référence. Version qualifiée : `versionCode 14200` (SHA-256 `546aa418…0ed0`), alarme exacte refusée, restriction d’arrière-plan absente. Modifications du code **non commitées** à la livraison.

| ID | Traitement | État après REF-11 | Limite restante |
|---|---|---|---|
| D09-04 | `_syncObjectiveActions` émet `cancelIds` pour les rappels des actions d’origine supprimées (« Aucun », conflit). Tests ciblés : échec sur le moteur d’origine, succès après. Appareil : entrée du magasin natif et alarme retirées immédiatement après « Aucun » par la fiche ; rappel indépendant intact | **Corrigée ; qualifiée sur appareil (planification)** | Notification déjà affichée puis retirée : retrait établi par lecture seulement |
| D09-05 | La mise à jour en place émet `reconcileIds` pour les rappels actifs de l’action conservée. Appareil : titre du magasin « Réparer » → « Vendre » sur le même rappel, échéance intacte | **Corrigée ; qualifiée au niveau du magasin** | Délivrance du titre actualisé non observée (première échéance le lendemain au plus tôt) |
| D09-06 | `updateAndOptionallyMove` réconcilie les rappels du bien quand le nom stocké change, via le helper partagé avec `renameNode` ; `updateDetails` et `updateItemDetails` alignés. Appareil : corps actualisé par la fiche comme en inline, échéance intacte | **Corrigée ; parcours convergents (magasin)** | Délivrance non observée |
| D09-34 | Relevés : dernière opération applicative du 16 décembre 22:09:38 = réconciliation ordinaire ; **aucun arrêt forcé ni mise à jour postérieurs** (hypothèse b infirmée) ; processus tué par le système le 16 décembre 23:42 (« cached idle & background restricted ») ; phénomène reproduit le 17 décembre (notification affichée seulement après l’ouverture de 22:17) ; journaux de la période expirés | **Ouverte ; cause non établie.** Hypothèse (c), restriction d’arrière-plan, la plus compatible | Délivrance du 18 décembre 08:00-09:00, sans restriction, à observer. Aucune correction applicative fondée |
| E-01 | Restriction d’arrière-plan **levée** depuis C1, hors mandat, auteur inconnu ; alarme exacte toujours refusée ; Inventory absent des paquets restreints, compartiment ACTIVE | **Ouverte (environnement modifié)** | Comparaison avec et sans alarme exacte suspendue (autorisation système requise) |

### Nouveau constat

### D09-35 — Arbre Actions non rechargé après la création d’un bien avec objectif
- **Exigences :** REL-02, BIE-03 (l’action d’origine apparaît dans Actions).
- **Constaté (P, 14200) :**
  - après la création d’un bien-contenant avec objectif depuis Biens, l’onglet Actions n’affichait pas l’action générée, même après changement d’onglet ; elle est apparue après un rechargement complet (fermeture du tiroir des rappels) ;
  - après le retrait de l’action, le compteur de la racine Actions est resté à « Inventaire (3) ».
- **Cause probable (lecture) :** la création depuis Biens et le changement d’onglet n’appellent que `reloadActionsOnly` (`main_navigation_screen.dart:597, 642, 674, 689`), qui ne recharge pas la projection des biens. Le commentaire de `createActionWithNewSimpleGoods` reconnaît ce besoin de rechargement complet pour un bien nouveau.
- **Gravité :** mineure (affichage ; les données sont exactes).
- **Nature :** correction de rafraîchissement, hors périmètre REF-11. Non corrigée.

Restent ouverts : D09-07, D09-08, D09-34, E-01, D09-35, les autres qualifications physiques et divergences, les arbitrages.

---

## Suivi V4-REF-12 (18 décembre 2026)

**Rapport :** [`v4-ref-12-consultation-interaction-notifications.md`](../v4-ref-12-consultation-interaction-notifications.md)

Version qualifiée : `versionCode 14201` (SHA-256 `389aca4c…6168`, installation cumulative). Modifications **non commitées** à la livraison.

| ID | Traitement | État après REF-12 | Limite restante |
|---|---|---|---|
| D09-07 | `_openReminderFromNotification` appelle désormais `_popAllSpacesToRoot()` + `_openActionFicheFromBell(entry)` (mécanisme existant de la cloche). Tests ciblés (`notification_consultation_test.dart`, pouvoir de détection démontré) + simulation `am start` sur `14201` (autre espace, action masquée, rappel inexistant) | **Corrigée ; qualifiée (tests + simulation appareil)** | Appui physique sur notification métier réelle en arrière-plan / processus inactif |
| D09-08 | `Consulter` et `Reporter` basculés sur `PendingIntent.getActivity` directs. Journaux `14200` : `BAL_ALLOW_VISIBLE_WINDOW` en premier plan (blocage trampoline non reproduit dans cette condition ; correction conservée préventivement pour arrière-plan / processus inactif). Complément graphique : `ReminderSnoozeActivity` et `ReminderOverlayBanner` alignés sur `HarmonyLaunchCache.chrome` (harmonie sombre `nocturne` synchronisée) | **Correction préventive et harmonisation graphique en place** | Réception visuelle du dialogue `nocturne` et test arrière-plan par le propriétaire sur `14201` |
| D09-34 | Relevé du 18 décembre à 09:55 : le rappel personnel `ad6b783a` s'est déclenché (`attention=2026-12-18 08:00`, cloche à `1`) et a ré-armé `2026-12-19 08:00:00.000` (`window=0`) | **Délivrance observée** | Cause historique de l'incident du 16–17 déc. reste compatible avec la restriction d'arrière-plan |
| E-01 | Paramètres Inventory : « Fonctionnement en arrière-plan : Limité » ; alarme du 19 déc. programmée avec `window=0` (horaires précis actifs) | **Suivi actualisé** | — |

Restent ouverts : réception physique arrière-plan / visuelle `14201`, D09-35, les autres qualifications physiques et divergences, les arbitrages.

---

## Suivi V4-REF-13 (18 décembre 2026)

**Rapport :** [`v4-ref-13-consolidation-sessions-interaction-brouillons.md`](../v4-ref-13-consolidation-sessions-interaction-brouillons.md)

Consolidation Git préalable publiée (`f9b8f69` REF-11, `bd9a80c` REF-12, `8df12b9` suivis). Version `14202` compilée (`sha256: 10bee0bc…d7cf`) et installée cumulativement. Modifications REF-13 **non commitées**.

| ID | Traitement | État après REF-13 |
|---|---|---|
| D09-10 | `ActionsTreeScreen` synchronise `draftNonEmpty` via `_syncDraft` et garde tous les `_closeQuick()` par `!_ix.draftNonEmpty` | **Corrigée en code ; réception physique en attente** |
| D09-11 | Coordination alignée sur `TreeInteractionCoordinator` ; ligne visuelle conservée | **Partiel** |
| D09-12 | `_commitRename` ignore les titres inchangés et conserve la saisie en cas d'échec | **Corrigée en code ; réception physique en attente** |
| D09-13 | `_onShortTap(InventoryNode)` ferme le panneau de balayage ouvert | **Corrigée en code ; réception physique en attente** |
| D09-14 | Libellés Actions conservés (différence métier mineure) | **Conservé** |
| D09-15 | `✓` de valorisation déplacé dans le flux `Row` (dans les bornes de hit-test Flutter) | **Corrigée en code ; réception tactile en attente** |
| D09-16 / 17 / 18 | Non modifiés unilatéralement (`D09-17` lié à `OUV-05`) | **Ouverts** |
| D09-19 | `_openValuation` protège tout brouillon non vide (`draftNonEmpty`) | **Corrigée en code ; réception physique en attente** |
| D09-35 | `_actionsController.reload()` appelé après création/modification dans Biens | **Corrigée en code ; réception physique en attente** |
| Réserve REF-12 | `_popAllSpacesToRoot()` retiré de `_openReminderFromNotification` (`IndexedStack` préserve les formulaires des autres espaces) | **Corrigée en code ; réception physique en attente** |

**Arbitrage documentaire (contenu adaptatif) :** privilégier une disposition adaptée à la fonction de chaque surface, à son volume, à l'accessibilité tactile et à la stabilité géométrique, sans imposer un alignement vertical uniforme ; préserver le centrage initial des arbres courts et le défilement naturel des contenus longs.

## Suivi V4-REF-13-C1 (18 décembre 2026)

**Rapport :** [`v4-ref-13-c1-achevement-qualification-convergence-interactionnelle.md`](../v4-ref-13-c1-achevement-qualification-convergence-interactionnelle.md)

Version `14203` installée cumulativement (`firstInstallTime` inchangé). Suite complète `278 / 4 / 0`. Aucun commit.

| ID | Implémenté | Testé | Observé physiquement | Reçu | État après C1 |
|---|---|---|---|---|---|
| D09-10 | oui | oui | non | non | Corrigée en code ; qualification physique à faire |
| D09-11 | oui (`TreeQuickEntryRow`) | oui | non | non | Corrigée en code ; qualification physique à faire |
| D09-12 | oui | oui | non | non | Corrigée en code ; qualification physique à faire |
| D09-13 | oui | oui | non (Actions) | non | Corrigée en code ; qualification physique à faire |
| D09-15 | oui | oui | géométrie seule (Biens) | non | Corrigée en code ; toucher du ✓ à qualifier |
| D09-16 | oui | oui | non | non | Corrigée en code ; qualification physique à faire |
| D09-17 | oui | oui | non | non | Corrigée en code ; qualification physique à faire |
| D09-18 | oui | oui | **oui (Biens)** ; Actions non | non | Corrigée en code ; Actions à qualifier |
| D09-19 | oui | oui | non | non | Corrigée en code ; qualification physique à faire |
| D09-35 | oui | oui | non | non | Corrigée en code ; qualification physique à faire |
| Réserve REF-12 | oui | oui | non | non | Notification : propriétaire |

Restent ouverts : réception de l'ensemble ; qualification physique des brouillons (ligne rapide inaccessible à l'outil de tap) ; parcours de notification (propriétaire) ; X12.

## Suivi V4-REF-14 (18 décembre 2026)

**Rapport :** [`v4-ref-14-convergence-structurelle-arborescences-compactage.md`](../v4-ref-14-convergence-structurelle-arborescences-compactage.md)

Versions `14204` (observations) et `14205` (livrée) installées cumulativement. Suite complète `288 / 4 / 0`. Aucun commit.

| ID | Implémenté | Testé | Observé physiquement | Reçu | État après REF-14 |
|---|---|---|---|---|---|
| D09-01 | oui (socle `TreePathCompaction`, `TreePathRow`) | oui, mutations détectées | **oui** : Biens, À acheter (données réelles, repli), Stock (donnée temporaire) | non | **Levée** ; commandes sur chemin matériel : OUV-10 |
| D09-02 | oui (`toBuyIconOnly` retiré) | oui, mutation détectée | **oui** (« Costco (4) ») | non | **Levée** |
| D09-14 | oui (Renommer, Supprimer, « Supprimer cette action ? ») | oui, mutation détectée | panneau Stock | non | **Levée** — révise le classement REF-13 « conservé » : même sens, norme TAC-05.6 |
| Réserves C1 | brouillon masqué révélé ; renommage effacé protégé ; actualisations ciblées | oui | non (triple tap) | non | Corrigées en code |

Nouvel arbitrage : **OUV-10** (commandes portées par un chemin matériel).

## Suivi V4-REF-14-C1 (18 décembre 2026)

**Rapport :** [`v4-ref-14-c1-accessibilite-tactile-fonctionnelle-chemins.md`](../v4-ref-14-c1-accessibilite-tactile-fonctionnelle-chemins.md)

Consolidation REF-13 à REF-14 publiée (`736e1ea`…`406a64e`). Version `14206` compilée, non installée (appareil déconnecté). Suite `292 / 4 / 0`. Modifications C1 non commitées.

| ID | Implémenté | Testé | Observé physiquement | Reçu | État après C1 |
|---|---|---|---|---|---|
| OUV-10 | oui (racine exclue, surfaces étendues) | oui, mutations détectées | non (appareil déconnecté) | non | **Résolu** (décision C1) ; qualification physique ouverte |
| D09-01 | oui | oui | 14204 (REF-14) ; points C1 non observés | non | Levée ; réserves C1 physiques ouvertes |

Restent ouverts : qualification physique de 14206 (racine, surfaces tactiles hors texte, quatre espaces) ; triple clic et brouillons (outil trop lent) ; réception.

## Suivi V4-REF-15 (18 décembre 2026)

**Rapport :** [`v4-ref-15-convergence-fiches-complementarite-parcours.md`](../v4-ref-15-convergence-fiches-complementarite-parcours.md)

Version `14207` compilée, non installée (appareil déconnecté). Suite `316 / 4 / 0`. Aucun commit.

| ID | Implémenté | Testé | Observé physiquement | Reçu | État après REF-15 |
|---|---|---|---|---|---|
| D09-22 | oui : `ActionReminderDraft` ; `createAction`, `createActionWithNewSimpleGoods` et `updateAction` écrivent le rappel dans leur transaction (`_writeActionReminder`, partagé avec `configureActionReminder`) ; une seule demande de planification, émise après la validation | oui, mutations détectées (rappel écrit hors transaction en création et en modification) | non | non | **Corrigée en code** |
| D09-03 | oui : « Activer le rappel » (création et modification sans rappel) ; brouillon 7 j / 08:00 ; roulette 1..90 et heure réutilisées ; retrait d’un brouillon sans écriture ; activation masquée tant que le rappel existant n’est pas lu | oui, mutations détectées (section conditionnée au rappel enregistré, brouillon ignoré, abandon non protégé, retrait sans effet, écriture prématurée) | non | non | **Réalisée en code** ; qualification physique ouverte |

### Nouveaux constats

### D09-36 — Niveau de la fiche Stock écrit hors de la validation
- **Exigences :** FIC-01 (validation par le moteur) ; principe du moteur « une opération publique = une transaction ».
- **Constaté :** la fiche Stock écrivait le nom, l’emplacement, la référence et l’icône (`updateStockProduct`, ou `createNode` en création), puis le niveau par un second appel (`setStockLevel`). Un échec du second appel laissait le produit enregistré sans son niveau ; en création, une nouvelle tentative pouvait créer un doublon.
- **Correction V4-REF-15 :** `updateStockProduct` et `createNode` acceptent un niveau facultatif, écrit dans la même transaction par `_writeStockLevel` (corps de `setStockLevel`, partagé). Mêmes mouvements de stock et mêmes effets sur les rappels qu’avant. Tests ciblés, trois mutations détectées.
- **Limite :** aucun test ne provoque un échec au moment précis de l’écriture du niveau ; l’atomicité repose sur la transaction unique du moteur, examinée dans le code.
- **État :** **corrigée en code** ; qualification physique ouverte.

### D09-37 — Documents des Biens écrits après le nœud
- **Exigences :** FIC-01 ; BIE-06.
- **Constaté :** en modification d’un Bien, `saveEditedNode` puis `syncNodeDocuments` sont deux transactions ; les fichiers sont promus hors de la base. Un échec de la seconde laisse le nœud modifié, la fiche affichée en erreur, les fichiers nouvellement promus supprimés.
- **Preuves :** I.
- **Non corrigée :** la correction toucherait la promotion des fichiers et la synchronisation des documents (périmètre média), au-delà d’une composition d’opérations du moteur. Gravité mineure : une nouvelle validation réapplique l’état voulu, sans doublon.
- **État :** **ouverte**.

## Suivi V4-REF-15-C1 (18 décembre 2026)

**Rapport :** [`v4-ref-15-c1-integrite-validations-annulations-documents.md`](../v4-ref-15-c1-integrite-validations-annulations-documents.md)

Décisions approuvées par le propriétaire : A1 (fermeture sans écriture sans modification effective), A2 (retrait du rappel différé jusqu’à la validation), A3 (fiche Bien préservée). Version `14208` compilée, non installée (appareil déconnecté). Suite `340 / 4 / 0`. Aucun commit.

| ID | Implémenté | Testé | Observé physiquement | Reçu | État après C1 |
|---|---|---|---|---|---|
| D09-36 | oui (REF-15) | oui : échec provoqué à l’écriture du mouvement de correction, en création et en modification (moteur et fiche) ; saisie conservée, nouvelle tentative sans doublon, historique intact ; mutation « niveau écrit après la création » détectée | non | non | **Corrigée et qualifiée en test** ; la limite de REF-15 est levée |
| D09-37 | oui : copie au lieu du déplacement ; nœud, photo et documents dans une transaction (`createNode` et `updateAndOptionallyMove` avec `documents`) ; suppressions après validation ; copies nouvelles retirées en cas d’échec ; balayage des temporaires au démarrage | oui : échec en création et en modification, annulation, nouvelle tentative, balayage, export lisible ; mutations détectées | non | non | **Corrigée en code** ; limite : fichiers permanents non référencés possibles après interruption (encombrement, aucune perte) |

### Constat associé à D09-37

Avant C1, un échec de la synchronisation des documents en modification laissait la photo nouvellement promue supprimée alors que le nœud la référençait déjà : une référence vers un fichier absent, qui bloque ensuite tout export de sauvegarde (`mediaMissing`). L’ancienne photo était déjà supprimée et les documents en attente perdus. Corrigé par la même intervention.
