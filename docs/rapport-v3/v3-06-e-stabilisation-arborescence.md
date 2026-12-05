# V3-06-E — Stabilisation du déplacement et consolidation graphique

**Date :** 29 novembre 2026  
**Base :** `2.0.0+4066`  
**Version installée :** `2.0.0+4067` (`versionCode` arm64 **6067**)  
**Appareil :** Motorola `192.168.0.51:46041` (`ZT322P23HJ`)  
**Verdict :** CORRECTIONS LIVRÉES — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Cause réelle de l’instabilité pendant le déplacement

Boucle de rétroaction :

1. les indicateurs d’insertion (`_InsertIndicator`) **occupaient de la hauteur de layout** (~7 dp) ;
2. chaque microchangement de cible / zone (before / nest / after) ajoutait ou retirait cette hauteur ;
3. la liste se décalait sous le doigt ;
4. la position relative aux bords changeait → **auto-scroll** plus agressif ;
5. le `AnimatedContainer` avec padding vertical au nest aggravait les sauts de hauteur.

Ce n’était pas un recentrage `_initialTopInset` (déjà verrouillé), mais bien le couple **indicateurs layout + auto-scroll**.

## 2. Correction A — Déplacement

- Indicateurs d’insertion en **overlay** (`Positioned` / `_InsertIndicatorLine`) : **zéro hauteur de layout**.
- Nest : `DecoratedBox` sans padding vertical animé.
- Auto-scroll : cadence 80 ms (au lieu de 40) ; arrêt si plus de drag.
- Verrouillage explicite de `_initialTopInsetLocked` au début du drag.

Conservés : cibles, nest, reorder, auto-scroll près des bords, moteur `move` / `placeSibling*`.

## 3–4. Ramifications — cause et mécanisme

**Cause :** décalage d’axe entre ligne principale (`Padding` horizontal 4) et sous-ligne infos (sans le même inset) + traits sans antialias.

**Mécanisme final :**

- même inset horizontal 4 sur la sous-ligne ;
- mêmes `_iconCenterX` / `_branchConnectorEndX` ;
- mode `passThrough` inchangé pour infos / quick-add ;
- `isAntiAlias = true` ;
- un seul `_HierarchyGuidePainter` (pas de second système).

## 5. Restriction racine Inventaire (Biens)

Nouvelle règle moteur : sous `InventorySpace.goods`, un `NodeType.item` (bien simple) **ne peut pas** avoir pour parent la racine permanente.

Appliqué dans :

- `createNode`
- `_writeMove`
- `acquireNeed` (destination Biens)
- UI drop (`canAcceptDrop`)
- sélecteur de types du `+` racine : **Emplacement** + **Bien-contenant** seulement
- `InventoryParentField` / `listContainmentCandidates(forChildType: item)` : Inventaire omis pour un bien simple
- bascule « contenant » : refus de repasser en simple si parent = Inventaire
- création rapide : pas de frère simple sous Inventaire

Stock / À acheter : **non** concernés.

## 6. Compatibilité données / sauvegardes

Aucune migration. Les biens simples déjà sous Inventaire restent **lisibles et éditables**. L’utilisateur peut les déplacer volontairement. Les sauvegardes anciennes restent restaurables.

## 7. Alignement infos secondaires

- Padding start de la sous-ligne retiré.
- Gouttière alignée sur la ligne principale (inset 4 + même largeur hiérarchique).
- Contenu secondaire démarre comme le titre ; crayon / miniature / docs / objectif conservés ; hauteur 34 dp.

## 8. Couleurs retenues

| Type | Constante | Valeur |
|---|---|---|
| Emplacement | `titleLocation` | petroleum `#0B3D3A` |
| Bien-contenant | `titleContainer` | `#2B6CB0` |
| Bien simple | `titleItem` | `#5C6564` |

Via `inventoryTitleColor(NodeType)`. Icônes inchangées. Pas de badges / fonds.

## 9. Composants réutilisés

`InventoryTreeScreen`, `LongPressDraggable` / `DragTarget`, `InventoryEngine`, `PermanentRoots`, `InventoryInlineSheet`, `_HierarchyGuidePainter`, `_TypePickerScreen`, `InventoryParentField`.

## 10. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `lib/app/inventory_tree_controller.dart`
- `lib/app/inventory_inline_sheet.dart`
- `lib/app/inventory_creation_screen.dart`
- `lib/app/inventory_parent_field.dart`
- `lib/app/main_navigation_screen.dart`
- `lib/app/purchase_acquire_screen.dart`
- `lib/app/app_theme.dart`
- `lib/app/app_strings.dart`
- `lib/core/domain/inventory_engine.dart`
- `lib/core/domain/inventory_exception.dart`
- `pubspec.yaml` → `2.0.0+4067`
- APK : `dist/android/Inventory-v3-06e-stabilisation-debug-arm64.apk`

## 11. Garanties préservées

Centrage initial, triple clic frère, cycle unique création rapide, infos secondaires indépendantes, miniatures, gestes, ordre manuel, racine permanente, trois espaces (règle C limitée à Biens).

## 12. Observations Motorola

| Observation | Résultat |
|---|---|
| Install `adb -s 192.168.0.51:46041 install -r` | OK — `6067` |
| Arbre Biens avec données existantes (dont biens simples sous Inventaire) | Visible |
| `+` Inventaire → types | **Emplacement** + **Bien-contenant** seulement (pas de bien simple) |
| Drag tactile fin / continuité visuelle des traits | **À valider manuellement** |

Captures : `dist/android/v3-06e-*.png`

## 13. Compilation et installation

```text
flutter build apk --debug --target-platform=android-arm64 --split-per-abi
adb -s 192.168.0.51:46041 install -r dist/android/Inventory-v3-06e-stabilisation-debug-arm64.apk
```

(sans `flutter install`)

## 14. Réserves

- Stabilité drag et continuité des traits : démonstration ADB limitée ; réception au doigt requise.
- Distinction chromatique : soumise à la perception utilisateur.
- Port de connexion Wi‑Fi variable : toujours relire `adb devices -l`.

## 15. Verdict

**CORRECTIONS LIVRÉES — RÉCEPTION UTILISATEUR ATTENDUE**
