# V4-05-C7 — Consolidation ergonomique et cohérence des arborescences

**Date :** 5 décembre 2026  
**Base :** V4-05-C6 + réceptions C7 ; correctif palette/géométrie  
**Livré / installé :** `2.0.0+6125` · Motorola arm64 **8125**  
**APK :** `dist/android/inventory-v4-05-c7-palette-geometrie-2.0.0+6125-arm64-debug.apk`  
**SQLite / sauvegarde :** schéma **22** / données **7** (inchangés)  
**Données :** inventaire d’expérimentation conservé (`firstInstallTime` 2026-11-25)  
**Références :** UX §2 bis ; C3–C6 ; palette approuvée utilisateur ; ARCH-04-C3

---

## 1. Causes identifiées

| Problème | Cause | Nature |
|---|---|---|
| Palette non conforme | `title*` divergents (sauge, pétrole AppBar, gris) ; item unique pour Biens/Stock/À acheter | Identité incomplète |
| Traits = rails verticaux | `indentPerLevel` 12 avec axe au **centre** d’icône → coude ~1 px | Géométrie mal couplée |
| Traits dans les icônes (antérieur) | Axes confondus sous clamp ; coude trop serré vs rayon | Géométrie |
| Acquis gestes/rappels | Conservés (C6–C7) ; hors périmètre de ce correctif | — |

---

## 2. Choix ergonomiques

### Chromatique (palette approuvée — titres **et** icônes)

| Nature | Constante | Couleur |
|---|---|---|
| Emplacement | `titleLocation` | `#287C83` |
| Contenant | `titleContainer` | `#4279BD` |
| Bien | `titleItem` | `#92702C` |
| Produit Stock | `titleStockProduct` | `#38875B` |
| Besoin À acheter | `titleToBuyNeed` | `#8660B5` |
| Action | `titleAction` | `#C16B48` |

- Emplacement / contenant : **même identité** dans les quatre espaces.
- Feuille `item` : couleur selon l’espace (`inventoryTitleColor(type, space:)` / `inventoryTitleColorForNode`).
- AppBar / chrome restent sur `petroleum` `#0B3D3A` (marque) — distinct du bleu pétrole arborescent, pour contraste sur surface claire.
- **Filiation :** verticales d’ancêtres = gris neutre ; coude / descente de la ligne = accent adouci de la nature de l’élément (`guideAccentFor`, lerp 0,28).

### Géométrie (indent **et** tracé conjointement)

Cause du rail : coude horizontal = `indent − gap − rayon` ≈ 12 − 2 − 9 ≈ **1 px**.

| Paramètre | C7 cassé | Correctif |
|---|---|---|
| Icône | 18 | **18** |
| Axe de guide | centre icône | **gauche du slot** (`branchFromIconLeft` 3) |
| Coude min. | ~1 px | **`minElbowRun` 11** |
| `indentPerLevel` | 12 | **16** (= 3 + 11 + 2) |
| `maxVisualIndent` | 60 | **80** (5 pas) |

Pas de retour à l’indent « large » (~22) seul : l’axe décalé dans le glyphe parent allonge le horizontal sans élargir excessivement la profondeur Actions. Mesure Motorola : segments horizontaux ≈ **18–23 px** (~11 dp) ; pas d’axes à x confondus (26 / 54 / 82…).

Terminaison dernier enfant : `continuesBelow` faux → coude en L, pas de descente sous le joint. Pas de traversée du disque icône (arrêt avant `indent − gap`).

---

## 3. Mécanismes réutilisés

- `InventoryColors` + `inventoryTitleColor` / `inventoryTitleColorForNode` (socle visuel)
- `TreeHierarchy` / `TreeHierarchyGutter` / `TreeHierarchyGuidePainter` (`guideAxisX`)
- Quatre espaces via le même gutter ; Actions : feuilles `titleAction`

Pas de second moteur arborescent.

---

## 4. Corrections livrées (fichiers)

- `lib/app/app_theme.dart` — palette approuvée + `guideAccentFor`
- `lib/app/inventory_ui.dart` — couleur selon type **et** espace
- `lib/app/inventory_node_leading.dart` — icônes via `inventoryTitleColorForNode`
- `lib/app/tree/tree_hierarchy.dart` — géométrie dérivée + peintre `guideAxisX`
- `lib/app/inventory_tree_screen.dart` · `actions_tree_screen.dart` — branchement couleurs
- `docs/invetory-v4.md` — pointeur C7 `+6125`

---

## 5. Preuves Motorola

| Parcours | Résultat |
|---|---|
| `adb install -r` split arm64 `+6125` | **Success** · `versionCode=8125` · `firstInstallTime` 2026-11-25 conservé |
| Biens | Emplacements `#287C83` ; Support `#4279BD` ; biens ocre — échantillons PNG |
| Stock | Produits `#38875B` (Café, etc.) — échantillons PNG |
| À acheter | Besoins `#8660B5` — échantillons PNG |
| Actions | Branches typées ; feuilles terracotta ; rappels `N`🔔 inchangés |
| Géométrie | Guides aux pas 16 dp ; coudes mesurés ; captures `dist/android/c7-verify/c7g-*.png` |

---

## 6. Réserves

- Réception physique du contraste ocre / violet / vert et de la longueur perçue des coudes.
- Au-delà de la profondeur 5, `maxVisualIndent` fusionne les axes (même politique qu’auparavant, seuil relevé).
- Descriptions automatiques d’image peuvent encore sous-estimer les horizontaux ; les mesures pixel primeront en litige.

---

## 7. Verdict

### **ACQUIS ARBORESCENTS RÉTABLIS — GRAMMAIRE VISUELLE ET INTERACTIVE CONSOLIDÉE — PRÊT POUR RÉCEPTION PHYSIQUE.**

Palette approuvée centralisée. Embranchements réels sous indent compact. Pas de V4-06 / V4-07. Pas de commit / push. **Arrêt.**

