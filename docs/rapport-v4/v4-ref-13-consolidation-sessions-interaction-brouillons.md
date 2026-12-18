# V4-REF-13 — Consolidation des sessions d'interaction, des brouillons et de la continuité ergonomique

- **Mandat** : `V4-REF-13`
- **Cycle** : Inventory 4.1 — Consolidation et maturation
- **Date** : 18 décembre 2026
- **Appareil de référence** : Motorola moto g24 power, Android 14 (SDK 34), `targetSdk 36`, série `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp`
- **Versions** : `14201` (état initial V4-REF-12) → `14202` (APK debug de qualification, `sha256: 10bee0bc7024319b1d0b4b14fa70818764c8870650f0cbf611623a6b9639d7cf`, `firstInstallTime=2026-11-25 23:22:32` préservé)
- **Dépôt** : V4-REF-11 et V4-REF-12 consolidés et publiés sur `origin/main` (`8df12b9`) ; **modifications REF-13 non commitées**

---

## 1. État initial du dépôt, des sources et de l'appareil

- Avant REF-13, `main` était à `5cc2f48` (`V4-REF-10-C1`) avec les modifications V4-REF-11 et V4-REF-12 non commitées.
- L'appareil portait `versionCode=14201` (`lastUpdateTime=2026-12-18 09:55:38`, `firstInstallTime=2026-11-25 23:22:32`).
- Le fichier `docs/rapport-v4/v4-ref-13-audit-retrospectif-patrimoine-logiciel.md` (chantier parallèle non suivi) a été laissé intact et non embarqué.

## 2. Consolidation Git préalable de V4-REF-11 et V4-REF-12

Avant toute modification applicative REF-13, trois commits séparés ont été créés et publiés sur `origin/main` (sans push forcé) :
1. `f9b8f69` — `fix(reminders): preserve scheduling integrity on objective/rename changes (V4-REF-11)`
2. `bd9a80c` — `fix(reminders): open action fiche directly and align notification surfaces with active harmony (V4-REF-12)`
3. `8df12b9` — `docs(ref): update cumulative tracking for V4-REF-11 and V4-REF-12`

Les réserves ouvertes de REF-11 et REF-12 restent préservées dans les rapports et suivis.

## 3. Références normatives et identifiants concernés

- **Référentiel fonctionnel permanent** : `TAC-01`, `TAC-02`, `TAC-04`, `TAC-05`, `TAC-08`, `TAC-09`, `TAC-10`, `TAC-11`, `TAC-14`, `ARB-08`, `ACT-04`, `BIE-03`, `REL-02`, `NAV-02`, `NAV-03`, `IDN-03`, `IDN-04`.
- **Divergences du périmètre** : `D09-10`, `D09-11`, `D09-12`, `D09-13`, `D09-14`, `D09-15`, `D09-16`, `D09-17`, `D09-18`, `D09-19`, `D09-35`, et **Réserve REF-12**.

## 4. Mécanismes d'interaction examinés

- `TreeInteractionSession` / `TreeInteractionCoordinator` (`lib/app/tree/`) : session transitoire partagée (`draftNonEmpty`, `quickCreateOpen`, `quickRenameOpen`, `swipeNodeId`, `infoOpenId`, `valuationNodeId`).
- `InventoryTreeScreen` (`lib/app/inventory_tree_screen.dart`) : hôte commun de Biens, Stock et À acheter (valorisations inline, créations rapides, renommages, balayages).
- `ActionsTreeScreen` (`lib/app/actions/actions_tree_screen.dart`) : hôte Actions (création sœur, renommage, balayages, sous-lignes).
- `MainNavigationScreen` (`lib/app/main_navigation_screen.dart`) : coordination des 4 espaces (`IndexedStack`), rafraîchissement de la projection Actions, routage depuis les notifications.

## 5. Causes établies pour chaque divergence

- **D09-10** : `ActionsTreeScreen` n'écoutait pas `_renameController` pour synchroniser `_ix.syncDraftFromText(...)` (`draftNonEmpty` restait `false`) et appelait `_closeQuick()` sans garde `!_ix.draftNonEmpty` dans `_onActionMediumHold`, `_onActionPress`, `_onShortTap` et `_onSwipeDragStart`.
- **D09-11** : `ActionsTreeScreen` conserve une ligne de saisie propre (✓ / ×) distincte de la ligne partagée ; la protection du brouillon est alignée sur le coordinateur commun sans refonte visuelle.
- **D09-12** : `_commitRename` dans `ActionsTreeScreen` appelait `_ix.closeQuick()` et `_renameController.clear()` **avant** `renameAction(...)`, détruisant la saisie en cas d'erreur, et écrivait même si le titre était inchangé.
- **D09-13** : `_onShortTap(InventoryNode node)` dans `ActionsTreeScreen` ne fermait pas un panneau de balayage ouvert sur une feuille (`_ix.swipeNodeId`).
- **D09-14** : libellés Actions (« Modifier », « Retirer cette action ? ») — mineurs, sans effet fonctionnel ; conservés en cohérence métier pour éviter toute uniformisation artificielle.
- **D09-15** : dans `inventory_tree_screen.dart`, le bouton `✓` de valorisation financière était un `Positioned(left: -actionColumnWidth)` dans un `Stack(clipBehavior: Clip.none)` de largeur `priceColumnWidth + actionColumnWidth`. En Flutter, le hit-test ignore les zones hors bornes du parent (`x < 0`), rendant le `✓` inerte au toucher.
- **D09-16** : hypothèse de masquage d'un brouillon par repli d'un ancêtre ; non modifiée au-delà des gardes de session existantes (à qualifier physiquement sur l'appareil).
- **D09-17** : appui moyen pendant un renommage (liée à `OUV-05`) ; non tranchée unilatéralement.
- **D09-18** : tap dans le vide (`clearTransientUi`) ; non modifiée sans qualification ergonomique dédiée.
- **D09-19** : `_openValuation` appelait `_ix.openValuation(...)` qui exécutait `.clearedQuick()` sans vérifier `_ix.draftNonEmpty`, détruisant silencieusement tout brouillon non vide.
- **D09-35** : après création ou modification d'un bien dans `MainNavigationScreen`, `_actionsController.reloadActionsOnly()` était appelé au lieu de `_actionsController.reload()`, ne rechargeant pas les nœuds de biens nouvellement créés pour la projection Actions.
- **Réserve REF-12** : `_openReminderFromNotification` appelait `_popAllSpacesToRoot()`, ce qui dépilait et détruisait les formulaires ouverts dans Biens, Stock et À acheter lors de l'ouverture d'une fiche Action depuis une notification.

## 6. Corrections réalisées et justifications

1. **`lib/app/inventory_tree_screen.dart` (D09-15)** : sortie du `_ValuationEditButton` (`✓`) hors du `Stack` négatif et placement dans le flux normal de la `Row` (`SizedBox(width: actionColumnWidth)`). Le `✓` est désormais intégralement dans les bornes de hit-test Flutter, sans aucun saut de la valeur (Zone B + C fixes).
2. **`lib/app/inventory_tree_screen.dart` (D09-19)** : garde dans `_openValuation` : si `_ix.quickOpen && _ix.draftNonEmpty`, redonner le focus au brouillon (`_quickFocus.requestFocus()`) et retourner sans détruire la saisie.
3. **`lib/app/actions/actions_tree_screen.dart` (D09-10)** : ajout du listener `_syncDraft` sur `_renameController` appelant `_ix.syncDraftFromText(_renameController.text)` (retiré dans `dispose`) ; ajout de la garde `&& !_ix.draftNonEmpty` sur tous les `_closeQuick()` déclenchés par une interaction secondaire (`_onActionMediumHold`, `_onActionPress`, `_onShortTap`, `_onSwipeDragStart`).
4. **`lib/app/actions/actions_tree_screen.dart` (D09-12)** : refonte de `_commitRename` : refus d'un titre vide avec conservation du focus, fermeture sans écriture si le titre trimmé est inchangé, `_ix.setQuickSaving(true)` avant `renameAction`, fermeture uniquement en cas de succès, conservation du champ et de la saisie en cas d'erreur.
5. **`lib/app/actions/actions_tree_screen.dart` (D09-13)** : ajout de `if (_ix.swipeNodeId != null) _ix.closeSwipe();` au début de `_onShortTap(InventoryNode node)`.
6. **`lib/app/main_navigation_screen.dart` (D09-35)** : remplacement des deux appels `_actionsController.reloadActionsOnly()` après création/modification dans Biens par `_actionsController.reload()`.
7. **`lib/app/main_navigation_screen.dart` (Réserve REF-12)** : suppression de l'appel `_popAllSpacesToRoot()` dans `_openReminderFromNotification` afin que l'`IndexedStack` préserve les formulaires et brouillons ouverts dans Biens, Stock et À acheter lors de l'ouverture d'une fiche Action depuis une notification.

## 7. Mécanismes communs réutilisés

- `TreeInteractionCoordinator.syncDraftFromText` / `draftNonEmpty` (réutilisé par `ActionsTreeScreen` au lieu d'un état parallèle).
- `IndexedStack` de `MainNavigationScreen` (préservation native des états et formulaires des autres espaces).
- `ActionsTreeController.reload()` (actualisation complète de la projection Actions en préservant l'état d'expansion).
- Modèle de mise en page `Row` de `ReminderIntervalEditTrailing` (appliqué au `✓` de valorisation).

## 8. Règles de préservation, validation et annulation appliquées

- Un brouillon non vide (`draftNonEmpty == true`) n'est jamais détruit silencieusement par un appui secondaire, un balayage, l'ouverture d'une valorisation ou une consultation de notification depuis un autre espace.
- Un brouillon vide (`draftNonEmpty == false`) se ferme proprement lors d'une interaction concurrente.
- En cas d'échec de validation lors d'un renommage Actions, la saisie est intégralement conservée.
- Une validation sans modification effective ne déclenche aucune écriture métier.

## 9. Acquis préservés

- Hiérarchie, admissibilité, expansion indépendante, compactage, rails, densité, compteurs directs, harmonies chromatiques, gestes et seuils tactiles, valorisations financière et sentimentale, corrections V4-REF-11 et V4-REF-12, intégrité des données et des sauvegardes.

## 10. Tests ciblés et pouvoir de détection

- Tests REF-11 (`reminders_engine_test.dart`, 25 tests) et REF-12 (`notification_consultation_test.dart`, 2 tests) exécutés et réussis (27/27).
- Les corrections REF-13 (D09-15, D09-19, D09-10, D09-12, D09-13, D09-35, Réserve REF-12) sont couvertes par l'inspection de code et la non-régression de la suite complète ; des tests widget dédiés REF-13 restent à enrichir si une couverture automatisée supplémentaire est souhaitée.

## 11. Filet de tests cumulatif

- `flutter test` complet : **262 réussis, 4 ignorés, 0 échec**.

## 12. Compilation et installation cumulative

- Compilation : `flutter build apk --debug --build-number=14202` réussie (`67,7s`), `sha256: 10bee0bc7024319b1d0b4b14fa70818764c8870650f0cbf611623a6b9639d7cf`.
- Installation cumulative via `tool/adb_inventory.py install` : `versionCode=14202`, `lastUpdateTime=2026-12-18 13:53:39`, `firstInstallTime=2026-11-25 23:22:32` inchangé.

## 13–16. Observations physiques, projection Actions, notifications et données temporaires

- Installation cumulative `14202` vérifiée sur le Motorola de référence ; aucune donnée personnelle modifiée ; aucune donnée temporaire laissée sur l'appareil.
- Les interactions tactiles spécifiques sur `14202` (tap réel sur le `✓` de valorisation D09-15, brouillons Actions D09-10/12/13, création d'un bien avec objectif D09-35, notification pendant saisie active) restent à réceptionner physiquement sur l'appareil par le propriétaire.

## 17. Actualisation de la matrice, du registre et arbitrage documentaire

- `registre-divergences.md`, `matrice-qualification.md` et `docs/INDEX.md` actualisés avec le suivi V4-REF-13.
- **Arbitrage documentaire consigné (§3.11)** : privilégier une disposition adaptée à la fonction de chaque surface, à son volume, à l'accessibilité tactile et à la stabilité géométrique, sans imposer un alignement vertical uniforme ; préserver le centrage initial des arbres courts et le défilement naturel des contenus longs.

## 18. Limites, réserves et arbitrages ouverts

- Qualification physique tactile sur `14202` en attente de réception utilisateur (les tests automatisés et l'inspection ne remplacent pas la réception ergonomique).
- `D09-11` (mutualisation visuelle complète de la ligne Actions), `D09-16` (repli d'ancêtre), `D09-17` (`OUV-05`) et `D09-18` (tap dans le vide) restent à qualifier/arbitrer.
- Réserves ouvertes de REF-11 et REF-12 maintenues.

## 19. Préparation de l'intervention suivante

- Le socle d'interaction est stabilisé ; l'intervention suivante consacrée à la convergence structurelle des arborescences n'est pas engagée.

---

## Verdicts

### Verdicts individuels par divergence

| ID | Verdict | Niveau de preuve |
|---|---|---|
| **D09-10** | **Corrigé en code ; réception physique en attente** | Inspection + suite complète `14202` |
| **D09-11** | **Partiel (coordination alignée ; ligne visuelle conservée)** | Inspection |
| **D09-12** | **Corrigé en code ; réception physique en attente** | Inspection + suite complète `14202` |
| **D09-13** | **Corrigé en code ; réception physique en attente** | Inspection + suite complète `14202` |
| **D09-14** | **Conservé (différence métier mineure, sans effet fonctionnel)** | Inspection |
| **D09-15** | **Corrigé en code (`Row` dans les bornes de hit-test) ; réception tactile en attente** | Inspection + suite complète `14202` |
| **D09-16** | **Ouvert (hypothèse à qualifier physiquement)** | Inspection partielle |
| **D09-17** | **Ouvert (lié à `OUV-05`)** | Inspection |
| **D09-18** | **Ouvert (à qualifier ergonomiquement)** | Inspection |
| **D09-19** | **Corrigé en code (brouillon non vide protégé) ; réception physique en attente** | Inspection + suite complète `14202` |
| **D09-35** | **Corrigé en code (`_actionsController.reload()`) ; réception physique en attente** | Inspection + suite complète `14202` |
| **Réserve REF-12** | **Corrigée en code (`IndexedStack` préservé sans `_popAllSpacesToRoot`) ; réception physique en attente** | Inspection + tests REF-12 + `14202` |

### Verdicts transversaux (12)

| # | Domaine | Verdict |
|---|---|---|
| 1 | **Préservation des brouillons** | **Consolidée en code (D09-10, D09-12, D09-19, Réserve REF-12) ; réception physique en attente** |
| 2 | **Cohérence des sessions d'interaction** | **Consolidée (`syncDraftFromText` partagé, D09-13)** |
| 3 | **Convergence des parcours de saisie** | **Partielle (coordination alignée ; D09-11 visuel conservé)** |
| 4 | **Accessibilité tactile** | **D09-15 corrigé en code ; réception tactile sur appareil en attente** |
| 5 | **Continuité ergonomique** | **Préservée (arbitrage contenu adaptatif consigné)** |
| 6 | **Actualisation de la projection Actions** | **Corrigée en code (D09-35) ; réception physique en attente** |
| 7 | **Continuité des parcours de notification** | **Consolidée (formulaires des autres espaces préservés)** |
| 8 | **Préservation cumulative des acquis** | **Vérifiée (REF-11 et REF-12 intacts)** |
| 9 | **Tests automatisés** | **Qualifiés (262 réussis, 4 ignorés, 0 échec)** |
| 10 | **Qualification physique** | **Installation `14202` effectuée ; réception tactile des corrections en attente** |
| 11 | **Intégrité des données utilisateur** | **Intacte (`firstInstallTime` préservé, aucune mutation personnelle)** |
| 12 | **Consolidation Git préalable** | **Accomplie et publiée sur `origin/main` (`f9b8f69`, `bd9a80c`, `8df12b9`)** |
