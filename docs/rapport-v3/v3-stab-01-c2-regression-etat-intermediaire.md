# V3-STAB-01-C2 — Transition vers la création rapide

**Date :** 3 décembre 2026  
**Base :** V3-STAB-01-C1, `2.0.0+4088` / Motorola **6088**, correction partielle  
**Livré :** `2.0.0+4090` → Motorola **6090**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

## 1. Résumé exécutif

Le triple clic activait l’état de création rapide, mais `_runKeepingRowY` et `_RestingTreeAlign` se contredisaient à l’insertion du champ. Le focus restait attaché à un champ hors vue ou mal posé : Biens ne répondait plus, Stock et À acheter continuaient.

La transition n’utilise plus la correction de défilement à l’ouverture. Le focus n’est demandé que si le champ a une taille réelle. Sinon l’état est abandonné. La roulette financière du champ rapide reprend une hauteur fixe.

## 2. Retour utilisateur corrigé

Sur 6088 : clic simple rétabli ; triple clic sans champ ; arbre Biens gelé ensuite ; Stock et À acheter OK. C1 partiellement utile, stabilisation non validée.

## 3. Défaut reproduit

Sur 6088 / sondes 6089 :

1. Ouverture forcée de la création rapide (sonde, seuils inchangés).
2. Logs : `QA open end … fieldContext=true focusAttached=true`.
3. Écran : pas de champ visible.
4. État `_quickParentId` encore actif.
5. Biens : plus de réaction tactile utile. Stock : intact.

Le gel n’est pas une absence d’événements au départ : l’ouverture aboutit, puis l’espace Biens devient inutilisable.

## 4. Erreur terminal C1

Les journaux de build C1 (`423786`, `423787`) ne contiennent que des succès Gradle. Aucune exception Flutter liée à la création rapide n’y figure. Les traces `ROW up ignored` de C1 concernaient le seuil de 18 px, déjà corrigé.

Limite : l’erreur vue par l’utilisateur pendant C1 n’a pas été retrouvée dans les fichiers de terminal conservés.

## 5. Cartographie de la transition

1. Taps → `_onShortTap` → `_onTripleTap`
2. `_quickEligible` (parent, type, racine)
3. `_openQuickAdd` : état `_quickParentId` / type / ancre
4. Expand parent si besoin
5. Insertion `_QuickAddRow` si parent étendu et ancre visible
6. Focus + `_ensureQuickFieldVisible`
7. Validation / croix → `_closeQuickAdd`

Point de rupture : entre (3) et (6). L’état passait à ouvert pendant que (5)/(6) laissaient un champ inutilisable.

## 6. Différences entre espaces

Même écran d’arbre. Biens seul affiche la roulette financière sur un bien simple. Les rebuilds de totaux Biens restent différés (V3-06-J). Le gel observé venait de l’état de création, pas d’un autre recognizer Biens.

## 7. Cause racine

Deux mécanismes tiraient sur la géométrie à l’ouverture :

- `_RestingTreeAlign` conserve le haut de l’arbre court.
- `_runKeepingRowY` recalait l’ancre par `jumpTo` après insertion.

Le champ s’ouvrait hors de la zone utile ou sans géométrie exploitable, tout en recevant le focus. Biens restait alors coincé avec un état de création incohérent.

## 8. Correction

1. Ouverture / renommage rapide : `setState` seul pour poser le champ ; plus de `_runKeepingRowY` sur cette insertion. L’expand du parent conserve `_runKeepingRowY`.
2. `_revealAndFocusQuickField` : attendre la pose, vérifier taille > 0, révéler, puis focus. Sinon `_closeQuickAdd`.
3. Roulette du champ rapide : hauteur fixe 34 dp (plus de `LayoutBuilder` + `ListWheel` sous `IntrinsicHeight`).
4. `_RestingTreeAlign` : largeur finie dans un `ScrollView` (évite une largeur infinie).

## 9. Acquis préservés

Seuil C1 (56 px), `Listener`, viewport de repos, ancrage sans recentrage permanent, protection des saisies non vides, gestes, règles des trois espaces, densités et métiers.

## 10. Créations successives

Non exécutées jusqu’à validation d’écriture. Le triple clic ADB reste hors fenêtre de 350 ms ; les seuils n’ont pas été élargis pour la simulation.

## 11. Parcours combinés (APK 6090)

| Parcours | Résultat |
|---|---|
| Renommage via balayage → champ « uhh » + clavier + X | Observé |
| Fermeture par X | Champ et clavier retirés |
| Clic simple (plier / déplier) après fermeture | Observé |
| Stock / À acheter / retour Biens | Observé |

Création par triple clic, séries de créations, clavier bas / haut : à réceptionner au doigt.

## 12. Non-régression

Clic simple Biens rétabli après fermeture du champ. Navigation des trois espaces OK. Aucune possession personnelle créée, renommée de façon persistante, déplacée ou effacée (renommage annulé par X).

## 13. Preuves sur l’APK final

- `versionCode` **6090**, `versionName` 2.0.0
- Capture : champ de renommage « uhh », clavier, bouton X
- Après X : arbre utilisable ; Stock et À acheter accessibles
- Montants inchangés (Inventaire 5 645 $, Jeep 4 000 $, etc.)

## 14. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` (`2.0.0+4090`)
- `docs/rapport-v3/v3-stab-01-c2-regression-etat-intermediaire.md`

## 15. Version

| Élément | Valeur |
|---|---|
| APK | `app-arm64-v8a-debug.apk` |
| Install | `adb install -r` sur Motorola |
| Signature | Debug, compatible avec 6088 |

Builds intermédiaires 6089 (sondes) remplacées par 6090 sans instrumentation.

## 16. Intégrité des données

Aucune désinstallation. Aucune écriture durable de validation. Noms et montants contrôlés sur captures : inchangés.

## 17. Non effectué

- Triple clic et trois créations successives au doigt
- Création Stock / À acheter
- Déplacement après création
- Cas champ bas masqué par le clavier

Justification : ADB ne tient pas la fenêtre de 350 ms ; pas de modification des seuils ; pas d’écriture sur l’inventaire personnel.

## 18. Résiduels

| Classe | Élément |
|---|---|
| Bloquant connu | Aucun dans le mécanisme corrigé |
| Significatif | Triple clic / créations à confirmer au doigt |
| Facultatif | — |

## 19. Réception physique

1. Triple clic sur un élément admissible Biens → champ visible et focus.
2. Trois créations avec noms clairement identifiables, puis retrait si inutile.
3. Annulation champ vide / saisie non vide.
4. Info → triple clic ; renommage → triple clic ; changement d’espace → création.
5. Même contrôles légers dans Stock et À acheter.

## 20. Verdict

**EN ATTENTE DE VALIDATION UTILISATEUR**

Cause démontrée et corrigée. 6090 installé. Champ rapide observé via renommage. Triple clic de création à valider au doigt.
