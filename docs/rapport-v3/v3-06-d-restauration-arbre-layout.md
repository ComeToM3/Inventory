# V3-06-D — Restauration de l’arborescence (régression layout)

**Date :** 29 novembre 2026  
**Version précédente fautive :** `2.0.0+4063` (`versionCode` 6063)  
**Version corrective installée :** `2.0.0+4064` (`versionCode` 6064)  
**Appareil :** Motorola Moto G24 Power `ZT322P23HJ`  
**Verdict :** RÉGRESSION CORRIGÉE — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Cause exacte

Régression introduite pendant V3-06-C dans `InventoryTreeScreen`, lors du retrait de la hauteur forcée `40` de la gouttière hiérarchique.

Mécanisme fautif :

1. la colonne leading restait un `Stack(fit: StackFit.expand)` ;
2. sans hauteur bornée, dans une `Row` d’un `SingleChildScrollView`, la contrainte verticale max est **infinie** ;
3. le layout de chaque ligne échouait silencieusement → zone centrale blanche (AppBar + navigation encore visibles).

Ce n’était **pas** une perte de données ni une suppression de la racine permanente.

## 2. Acquis consultés

| Acquis | Source |
|---|---|
| Écran blanc / Opacity V3-06-A | V3-06-B |
| Densité sans hauteur forcée 40 | V3-06-C |
| Racine `Inventaire`, `+`, trois espaces | UX-ARB-01 ; V3-06-B |

## 3. Correction minimale

Dans `lib/app/inventory_tree_screen.dart` uniquement :

- retrait de `StackFit.expand` ;
- hauteur dérivée de l’icône (enfant non positionné) ;
- traits via `Positioned.fill` + `CustomPaint` ;
- conservation des ajustements V3-06-C (pas de chevron, axe icône, indent 18/54).

`pubspec.yaml` → `2.0.0+4064`.

## 4. Preuves Motorola

| Scénario | Résultat |
|---|---|
| Avant : Biens blanc sans arbre (`6063`) | Confirmé (`v3-06d-current.png`, dump « Chargement » puis zone vide) |
| `adb install -r` `6064` sans wipe | OK |
| Biens : `Inventaire (5)` + `Hghjk`, `HDD`, `Ggfh`, `Hf × 2`, `ChaletV306B` | OK |
| Stock : `Inventaire (0)` + `Ajouter dans Inventaire` | OK |
| À acheter : `Inventaire (2)` + `Friteuse`, `Combine Decathlon` | OK |
| Boutons `+` présents | OK |

Captures : `dist/android/v3-06d-*.png`  
APK : `dist/android/Inventory-v3-06d-debug-arm64.apk`

## 5. À valider manuellement

- Perception densités / ramifications V3-06-C au doigt.
- Ouverture/fermeture, création rapide, DnD, gestes.

## 6. Version installée

| Champ | Valeur |
|---|---|
| versionName | `2.0.0` |
| buildNumber Flutter | `4064` |
| versionCode arm64 | `6064` |
| Installation | `adb -s ZT322P23HJ install -r dist/android/Inventory-v3-06d-debug-arm64.apk` |

## 7. Verdict

**RÉGRESSION CORRIGÉE — RÉCEPTION UTILISATEUR ATTENDUE**

Cause : `StackFit.expand` sans hauteur bornée après retrait de la colonne chevron. Arbre et données restaurés en `2.0.0+4064`.
