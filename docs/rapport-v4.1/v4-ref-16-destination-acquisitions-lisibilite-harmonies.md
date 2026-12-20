# V4-REF-16 — Destination des acquisitions et lisibilité des harmonies chromatiques

**Mandat :** « Consolidation V4.1 — Destination des acquisitions et lisibilité des harmonies chromatiques ». Le mandat ne portait pas d'identifiant ; **V4-REF-16** lui est attribué, à la suite de V4-REF-15 et V4-REF-15-C1.
**Cycle :** Inventory 4.1.
**Version livrée :** `versionCode 14209` (versionName 2.0.0), compilée, **non installée** (appareil absent).
**Versionnement :** aucun commit, aucun push.

---

## 1. Besoin et finalité

1. **Acquisitions.** Le balayage vers la gauche d'un besoin À acheter proposait « Acheté » et « Non acheté ». « Acheté » ouvrait toujours l'acquisition avec la destination Biens présélectionnée. Le mandat demande deux commandes distinctes, une par destination (Biens, Stock), qui réutilisent le parcours d'acquisition existant. « Non acheté » doit quitter le balayage sans perdre les autres moyens d'abandon.
2. **Lisibilité chromatique.** Dans plusieurs harmonies, surtout sombres, des textes, icônes et commandes étaient peu ou pas lisibles : valeurs financières, commandes révélées par balayage, indicateur `N🔔`, crayons, cloche et sous-lignes de rappel, informations secondaires, états de sélection et d'édition, fiches. Le mandat demande de corriger les causes communes dans le système chromatique existant, sans correctifs locaux, sans nouvelle harmonie et sans effacer l'identité des harmonies.

## 2. État antérieur

- `TAC-06` §4 et `ACH-03/04` : deux slots RTL, **Acheter** (`purchaseAction`, `PurchaseAcquireScreen` avec Biens présélectionné, destination modifiable sur l'écran) et **Abandonner** (`abandonNeed`, confirmation, `abandonNeed` du moteur).
- L'abandon existait aussi dans la fiche du besoin (`inventory_creation_screen.dart`, `_abandon()` avec confirmation).
- Premiers plans : `InventoryColors.petroleum` et `petroleumDark` (alias de `dominant` / `dominantDeep`) servaient à la fois de **surface** et de **couleur de texte ou d'icône**, dans 17 fichiers. `mintDeep` (`focusAccent`), `mutedText`, terracotta fixe (`titleAction`), cœur fixe (`sentimentalHeart`) et `Colors.redAccent` étaient employés sans contrôle de contraste. Dans le thème Material, `colorScheme.primary = dominant` en toutes expressions.
- Le thème appliquait déjà, pour certains boutons et `ListTile`, la convention `isDark ? selectionAccent : dominant`. Cette convention a été généralisée.

## 3. Références et identifiants

`TAC-06`, `TAC-13`, `ACH-01`, `ACH-03`, `ACH-04`, `CHR-01` à `CHR-05`, `TAC-07`, `BIE-02`, `REL-05`, `IDN-03/04` ; `Inventory-UX-Principles.md` §2 bis ; `docs/v4-contrats-actions-rappels.md` (ne décrit pas le balayage À acheter : pas de modification nécessaire) ; V4-REF-04 (organisation Git, sans objet ici puisque aucun commit n'est autorisé).

## 4. Décisions et justifications

| Décision | Justification |
|---|---|
| Deux slots RTL **Acquérir vers Biens** · **Acquérir vers Stock**, dans cet ordre | Mandat §1. L'ordre suit celui de la barre de navigation. |
| Icônes `home_outlined` et `inventory_2_outlined` | Ce sont les icônes des destinations Biens et Stock dans la navigation : réutilisation de la grammaire visuelle existante, sans nouveau pictogramme. |
| Même écran `PurchaseAcquireScreen`, nouveau paramètre `initialDestination` | Réutilisation du parcours d'acquisition (quantités, règles, choix de produit Stock, valorisation Biens, continuité des données). La destination reste **modifiable** sur l'écran, ce qui préserve l'acquis. |
| « Non acheté » retiré du balayage ; abandon conservé dans la fiche | Mandat §1. La fiche garde sa commande **Abandonner** avec confirmation. |
| Commande « Acheté » de la fiche inchangée (Biens présélectionné) | Elle n'est pas visée par le mandat. Elle reste un parcours complet, et la destination y est modifiable. |
| Rôles de premier plan dérivés par harmonie (`HarmonyForegrounds`) | Mandat §2 : une cause commune (alias d'identité employés comme premier plan) se corrige dans le système chromatique, à un seul endroit. |
| Ajustement minimal, couleur conforme inchangée | Préserver l'identité. Les harmonies claires conservent leur dominante comme couleur d'accent, sauf Rose poudré, Pivoine et Lavande (légèrement assombries). |
| Seuils WCAG 4,5 (texte, petites icônes) et 3 (cœur, graphique) | Seuils normalisés. Ils sont mesurés contre **chaque** surface de l'harmonie, territoires compris. |
| Teintes sémantiques conservées (Action terracotta, cœur rouge, alerte rouge) | La sémantique colorielle est un acquis : seule la luminosité varie. |

## 5. Comportements attendus

### 5.1 Acquisitions (`TAC-06` §4, `ACH-03`, `ACH-04`, `RET-23`)

1. Balayage vers la gauche d'un besoin dans À acheter : deux slots, **Acquérir vers Biens** puis **Acquérir vers Stock**.
2. Chaque slot ouvre l'écran d'acquisition avec sa destination présélectionnée. Pour Stock, le choix du produit (lier ou créer) est prêt dès l'ouverture.
3. La destination reste modifiable sur l'écran ; quantités, règles et persistance sont inchangées (moteur `acquireNeed`).
4. Aucun slot d'abandon au balayage. **Abandonner** reste dans la fiche du besoin, avec confirmation.
5. Balayages des autres espaces inchangés : 4 slots Biens, aucun ailleurs (`TreeGesturePolicy.trailingSwipeCount` inchangé).

### 5.2 Lisibilité (`CHR-06`, `CHR-03`)

1. Chaque harmonie dispose des rôles `accent`, `strong`, `active`, `muted`, `action`, `heart` et `alert`, tous lisibles sur toutes ses surfaces.
2. En expression sombre, `ColorScheme.primary` = `accent` (clair) et `onPrimary` = `dominantDeep`. Les radios, interrupteurs, curseurs, libellés focalisés et textes de réglages redeviennent visibles. En expression claire, `primary` reste `dominant` (test existant `harmony_chrome_theme_test.dart` conservé).
3. Surfaces, AppBar, navigation, FAB, fonds d'arbre et titres d'harmonie : **inchangés**.

## 6. Réalisations et mécanismes

### 6.1 Acquisitions

| Fichier | Changement |
|---|---|
| `lib/app/app_strings.dart` | `acquireToGoods`, `acquireToStock` ajoutés ; `purchaseAction` conservé (fiche, écran). |
| `lib/app/purchase_acquire_screen.dart` | Paramètre `initialDestination` (Biens ou Stock, assertion) ; pour Stock, préparation des produits après la première image (`addPostFrameCallback`). |
| `lib/app/inventory_tree_screen.dart` | `_acquireFromSwipe(node, destination)` ; `onSwipeAcquire: ValueChanged<InventorySpace>?` ; `_abandonFromSwipe` et `onSwipeAbandon` retirés ; deux `TreeSwipeAction`. |
| `lib/app/tree/tree_gesture_policy.dart` | Commentaire seulement. |

**Composants réutilisés :** `PurchaseAcquireScreen`, `InventoryEngine.acquireNeed`, `TreeSwipeRow` / `TreeSwipeAction`, icônes de navigation, abandon de la fiche. **Adapté :** `PurchaseAcquireScreen` (paramètre). **Créé :** aucun mécanisme d'acquisition.

### 6.2 Lisibilité

| Élément | Changement |
|---|---|
| `lib/app/appearance/harmony_foregrounds.dart` (nouveau) | `contrastRatio` ; `HarmonyForegrounds.of(id)` mémorisé ; `surfacesOf(id)` (9 surfaces, territoires composés à 60 % comme `CHR-02`) ; deux ajustements : vers `bodyText` puis noir ou blanc (rôles d'identité), luminosité seule (rôles sémantiques). |
| `lib/app/app_theme.dart` | `InventoryColors.accent`, `strong`, `actionAccent`, `heart`, `alert` ; `mintDeep` = `active`, `mutedText` = `muted` ; `applyChrome` remplacé par `applyAppearance(ResolvedAppearanceColors)` ; `AppTheme.forHarmony` : `primary`, `onPrimary`, `onSurfaceVariant`, bordure focalisée, progression, boutons texte et contour, `ListTile`, interrupteur, curseur. |
| `lib/app/appearance/appearance_preferences.dart` | Appel de `applyAppearance`. |
| 17 fichiers d'interface | Premier plan `petroleumDark` → `strong`, `petroleum` → `accent`. **Usages de surface conservés :** fond du bouton carré sélectionné (`inventory_ui.dart`), libellé de filtre posé sur `mint` (`inventory_ui.dart`), ombre de la feuille de cloche (`bell_reminders_sheet.dart`). |
| `inventory_valuation_field.dart`, `inventory_ui.dart` | Cœur → `InventoryColors.heart` (`SentimentalHeartIndicator.color` devient optionnel, `heart` par défaut). |
| `bell_reminders_sheet.dart` | Titre et icône terracotta → `actionAccent`. |
| `reminder_duration_control.dart` | Icône active `mint` → `mintDeep` (rôle `active`). |
| `inventory_inline_sheet.dart`, `inventory_tree_screen.dart` | `Colors.redAccent` → `InventoryColors.alert`. |
| `settings_screen.dart` | Carte d'harmonie sélectionnée : bordure et coche en `accent` de l'harmonie présentée (la dominante était invisible sur les cartes sombres). |

Les surfaces citées dans le mandat sont couvertes par ces rôles : valeurs financières (`strong`), commandes de balayage (`accent`), `N🔔` (`accent`), crayons (`accent`), cloche et sous-lignes de rappel (`accent`, `muted`, `actionAccent`), informations secondaires (`muted`), ✓ / × et insertion (`active`), fiches et feuilles (thème Material).

## 7. Causes mesurées

Ratios minimaux contre les surfaces de l'harmonie, avant → après :

| Rôle | Harmonies touchées | Avant | Après |
|---|---|---|---|
| `petroleum` / `accent` | 6 sombres | 1,01 – 1,06 | ≥ 4,6 |
| `petroleumDark` / `strong` | 6 sombres | 1,06 – 1,13 | ≥ 5,7 |
| `mintDeep` / `active` | claires (territoires) | 1,8 – 2,5 | ≥ 4,5 |
| `mutedText` / `muted` | la plupart | 3,4 – 4,4 | ≥ 4,5 |
| terracotta / `action` | toutes | 1,9 – 3,0 | ≥ 4,5 |
| cœur / `heart` | sombres | 1,55 – 1,74 | ≥ 3,0 |
| `primary` Material | 6 sombres | ≈ 1,0 | ≥ 4,5 |

## 8. Interdépendances

- `InventoryColors` reste synchronisé au changement d'harmonie, par le même point d'appel qu'auparavant.
- Le moteur d'acquisition, le schéma et le format de sauvegarde ne sont pas modifiés.
- Fichiers partagés avec V4-REF-15-C1 (modifications parallèles non validées) : seuls mes changements y ont été ajoutés ; la fiche du besoin (`inventory_creation_screen.dart`) n'a pas été touchée.

## 9. Acquis

- **Conservés :** parcours d'acquisition complet, destination modifiable, abandon depuis la fiche, balayages Biens / Stock / Actions, surfaces et titres d'harmonie, `primary` des harmonies claires, couleurs conformes inchangées.
- **Enrichis :** destination choisie dès le balayage ; lisibilité dans les 21 harmonies.
- **Remplacés :** `RET-23` (slots Acheter · Abandonner).
- **Retirés :** l'abandon au balayage (décision du mandat).

## 10. Parcours complémentaires

- Acquisition : balayage (raccourci, deux destinations) et fiche « Acheté » (parcours complet), même écran et mêmes règles.
- Abandon : fiche seulement. Il reste un parcours complet, découvrable, confirmé.

## 11. Vérifications et niveau de preuve

| Vérification | Niveau | Résultat |
|---|---|---|
| `flutter analyze` (lib) | Qualification technique | Aucun problème dans `lib/` (erreurs préexistantes hors périmètre dans `build/ref11` et `integration_test`). |
| `test/app/appearance/harmony_foregrounds_test.dart` (7 tests, nouveau) | Qualification technique | Seuils atteints sur chaque surface des 21 harmonies ; identité inchangée quand conforme ; teintes sémantiques conservées ; alias publiés ; `primary` sombre lisible, `primary` clair = dominante. |
| `test/app/to_buy_acquisition_swipe_test.dart` (3 tests, nouveau) | Fonctionnalité intégrée (widget) | Depuis `MainNavigationScreen` : 2 slots présents, « Acheté » et « Abandonner » absents du balayage ; chaque slot ouvre l'écran avec la bonne destination (Stock : choix du produit ; Biens : valorisation). |
| Suite complète `flutter test` | Qualification technique | **350 réussis / 4 ignorés / 0 échec** (340 après REF-15-C1 + 10 nouveaux). |
| `harmony_chrome_theme_test.dart` existant | Non-régression | Réussi. |
| Examen des chaînes | Implémentation présente | Geste → `TreeSwipeAction` → `_acquireFromSwipe` → `PurchaseAcquireScreen(initialDestination)` → `acquireNeed` ; changement d'harmonie → `applyAppearance` → alias et thème. |
| Compilation `flutter build apk --debug --build-number=14209` | Qualification technique | `app-debug.apk`, versionCode 14209, sha256 `fffb4d930f279f665cb3deede417ad9e11b28d6ee2f72b28ee910a5617078e64`. |
| Installation sur le Motorola | — | **Non réalisée** : `adb devices -l` et `tool/adb_inventory.py devices` vides. |
| Observation sur appareil, réception | — | **Non réalisées.** |

## 12. Divergences, insuffisances, limites

1. **Titres d'harmonie (non modifiés, palette d'identité approuvée).** Dans le pire appariement titre / territoire, 31 couples sur 126 sont sous 4,5 et 2 sous 3 (Swing : « conteneur de biens » 2,90 et « lieu intermédiaire » 2,94 sur le territoire « contexte matériel »). Les titres sont en gras, ce qui rend le seuil de 3 pertinent. Leur correction toucherait l'identité des harmonies : elle est **soumise à arbitrage**, non corrigée.
2. Traits de liaison de l'arbre (accents legacy) et pastille chiffrée de la cloche (blanc sur terracotta, ≈ 3,9) : hors du mécanisme `CHR-06`, non modifiés.
3. La feuille de cloche emploie la terracotta `actionAccent`, alors que l'arbre Actions emploie le titre `action` de l'harmonie. Divergence préexistante, conservée.
4. Les contrastes de forme des boutons pleins en harmonie sombre (fond dominant sur surface sombre) ne sont pas traités ; leur libellé est lisible.
5. Les ratios sont calculés sur les couleurs déclarées. Le rendu réel (opacités, ombres, écran AMOLED) n'a pas été observé.

## 13. Identifiants normatifs concernés

`TAC-06` §4 (données et critères), `ACH-01`, `ACH-03`, `ACH-04`, `CHR-03` (tableau), **`CHR-06` (nouveau)**, **`RET-23` (nouveau)**, annexe A (deux lignes), annexe B (index).

## 14. Actualisations documentaires

- `Inventory-Referentiel-Fonctionnel-Permanent.md` : entrées ci-dessus, identifiants conservés, modifications ciblées (le fichier porte aussi les modifications de REF-15-C1).
- `docs/INDEX.md` §6 : entrée « Livré (V4-REF-16) ».
- `docs/v4-contrats-actions-rappels.md` : aucune modification nécessaire.

## 15. Arbitrages ouverts

- Correction éventuelle des titres d'harmonie les plus faibles (§12.1), notamment Swing.
- Faut-il aussi présélectionner la destination selon le contexte dans la commande « Acheté » de la fiche ? Elle présélectionne Biens aujourd'hui, sans changement demandé.

## 16. Installation et état du dépôt

- Dernière version installée connue sur le Motorola : **14205**. 14206 (REF-14-C1), 14207 (REF-15), 14208 (REF-15-C1) et 14209 (REF-16) sont compilées et non installées. La copie de 14208 est conservée dans `build/ref15c1/app-debug-14208.apk`.
- Reprise : brancher l'appareil, puis `python tool/adb_inventory.py install` (ou `adb -s <id> install -r build/app/outputs/flutter-apk/app-debug.apk`). L'installation cumulative de 14209 couvre 14206 à 14209, sans désinstallation.
- `pubspec.yaml` inchangé (`2.0.0+6196`) ; schéma et format de sauvegarde inchangés.
- Aucun commit ni push. Les travaux de REF-14-C1, REF-15 et REF-15-C1 restent non validés dans le dépôt, à côté de ceux de REF-16.

## 17. Verdict

**Objectif satisfait en code et en qualification technique** : les deux commandes d'acquisition sont intégrées et testées, et les contrastes sont corrigés à la source pour les 21 harmonies, avec des seuils vérifiés par test. **Qualification sur appareil bloquée** (appareil absent) ; **réception utilisateur en attente**. Réserve non bloquante : titres d'harmonie (§12.1), soumis à arbitrage.
