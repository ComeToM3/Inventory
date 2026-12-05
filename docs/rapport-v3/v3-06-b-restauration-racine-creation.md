# V3-06-B — Restauration de la racine Inventaire et du parcours fondamental de création

**Date :** 29 novembre 2026  
**Version précédente fautive :** `2.0.0+4059` (`versionCode` 6059)  
**Version corrective installée :** `2.0.0+4060` (`versionCode` 6060)  
**Appareil :** Motorola Moto G24 Power `ZT322P23HJ`  
**Verdict :** RÉGRESSION CORRIGÉE — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Cause exacte de la régression

La régression a été introduite pendant V3-06-A dans `InventoryTreeScreen`, pour masquer le saut de centrage initial.

Mécanisme fautif :

1. l’arbre était rendu derrière `Opacity(0)` tant que `_initialTopInsetLocked` restait faux ;
2. `IgnorePointer` bloquait en même temps toutes les interactions ;
3. le chemin de secours (après 120 tentatives de mesure) verrouillait `_initialTopInsetLocked = true` **sans** `setState()`.

Conséquence observable :

- l’écran affichait AppBar + navigation, mais une zone centrale blanche ;
- la racine `Inventaire`, les `+` et le contenu existant restaient invisibles et non utilisables ;
- le menu `⋯ → Ajouter` pouvait encore exister hors arbre, mais le parcours fondamental visible dans l’arborescence disparaissait.

Ce n’était **pas** une suppression de la racine permanente en base, ni une perte de données.

## 2. Comportement antérieur identifié

Historique / contrats validés :

- UX-ARB-01 : racine permanente `Inventaire` par espace, créée via `ensurePermanentRoot` ;
- chargement : `InventoryTreeController.loadRoots()` appelle `ensurePermanentRoot` ;
- création : `+` contextuel et menu `Ajouter` ciblent cette racine ;
- avant V3-06-A : l’arbre restait visible pendant le calcul one-shot de `_initialTopInset`.

Les données Motorola observées après correction confirment la conservation des nœuds préexistants (`Hghjk`, `HDD`, `Ggfh`, `Hf × 2`, besoins `Friteuse` / `Combine Decathlon`).

## 3. Modifications minimales effectuées

Correction locale uniquement dans le rendu d’arbre :

1. retrait du masquage `Opacity` / `IgnorePointer` autour du contenu ;
2. conservation du calcul one-shot de `_initialTopInset` ;
3. verrouillage de secours désormais via `setState()` ;
4. stabilisation mineure de la gouttière hiérarchique (`SizedBox` hauteur fixe + `StackFit.expand`) pour éviter une ambiguïté de layout.

Aucune modification du moteur, du schéma, des données, ni du modèle de racine.

## 4. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` → `2.0.0+4060`
- `docs/rapport-v3/v3-06-b-restauration-racine-creation.md`

Artefact :

- `dist/android/Inventory-v3-06b-debug-arm64.apk`

## 5. Fonctionnalités restaurées

- Affichage immédiat de la racine `Inventaire`.
- Accessibilité visuelle et tactile de l’arborescence.
- Accès aux boutons `+` contextuels.
- Accès au parcours `⋯ → Ajouter`.
- Création d’un nouvel emplacement sous `Inventaire`.
- Conservation des éléments après redémarrage.

## 6. Fonctionnalités préservées

Conservées depuis V3-06-A lorsqu’elles n’étaient pas fautives :

- création rapide contextuelle ;
- ordre persisté via `placeSiblingAfter` / `placeSiblingBefore` ;
- ramifications compactes ;
- indentation réduite ;
- mécanismes métier Biens / Stock / À acheter.

## 7. Scénarios réellement démontrés sur Motorola

| Scénario | Résultat | Preuve |
|---|---|---|
| Avant correctif : écran blanc sans arbre | Confirmé | `dist/android/v3-06b-before.png`, `v3-06b-after-wait.png` |
| Installation `2.0.0+4060` sans désinstallation | OK | `adb install -r`, `versionCode=6060` |
| Racine `Inventaire` visible dans Biens | OK | UI + capture `v3-06b-goods-restored.png` |
| Données préexistantes intactes | OK | `Hghjk`, `HDD`, `Ggfh`, `Hf × 2` |
| Menu `Ajouter` accessible | OK | type picker Emplacement / Bien |
| Création d’un emplacement sous Inventaire | OK | `ChaletV306B` créé ; compteur `Inventaire (5)` |
| Stock : racine Inventaire présente | OK | `Inventaire (0)` + `Ajouter dans Inventaire` |
| À acheter : racine Inventaire présente | OK | `Inventaire (2)` + besoins existants |
| Persistance après force-stop / relance | OK | `ChaletV306B` toujours présent |

## 8. Scénarios restant à valider manuellement

- Création d’un bien directement sous Inventaire, au doigt.
- Création via le `+` contextuel de la ligne Inventaire, au doigt.
- Perception ergonomique complète du centrage initial (un micro-saut possible est de nouveau accepté plutôt qu’un écran blanc).
- Validation utilisateur explicite de la restauration.

Environnement vide isolé non créé : les données personnelles / de développement présentes sur le Motorola ont été préservées. Le cas Stock avec `Inventaire (0)` démontre néanmoins la présence de la racine sans enfants.

## 9. Version effectivement installée

| Champ | Valeur |
|---|---|
| versionName | `2.0.0` |
| buildNumber Flutter | `4060` |
| versionCode Android arm64 | `6060` |
| Installation | `adb -s ZT322P23HJ install -r dist/android/Inventory-v3-06b-debug-arm64.apk` |
| Application | laissée ouverte sur le Motorola |

## 10. Distinctions de preuve

- **Implémenté :** retrait du masquage initial fautif + verrouillage sûr.
- **Inspecté :** code V3-06-A, UX-ARB-01, contrôleur/moteur de racine permanente.
- **Démontré sur Motorola :** retour de la racine, création d’emplacement, conservation des données, présence dans les trois espaces, persistance après redémarrage.
- **Non validé par l’utilisateur :** réception manuelle finale.

## 11. Verdict

**RÉGRESSION CORRIGÉE — RÉCEPTION UTILISATEUR ATTENDUE**

La cause était un masquage initial de l’arbre incompatible avec le fonctionnement fondamental. La racine `Inventaire` et le parcours de création sont restaurés en `2.0.0+4060`, sans perte de données observée.
