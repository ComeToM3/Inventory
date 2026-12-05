# V3-06-C — Raffinement des ramifications et repositionnement des miniatures

**Date :** 29 novembre 2026  
**Base :** `2.0.0+4064` (V3-06-D)  
**Version compilée :** `2.0.0+4065` (`versionCode` arm64 **6065**)  
**Appareil cible :** Motorola Moto G24 Power (`ZT322P23HJ`)  
**Verdict :** CODE LIVRÉ — INSTALLATION MOTOROLA BLOQUÉE (ADB ABSENT)

## 1. Corrections réalisées

### A — Décalage hiérarchique

- Indentation par niveau : `18` → **`22` dp**
- Plafond : `54` → **`66` dp**
- Frères : même axe (`depth` identique → même `_indentForDepth`)
- Enfants : décalés à droite de `22` dp par rapport au parent
- Pas de nouvelle colonne ; pas de retour des chevrons

### B — Continuité des ramifications

Cause des interruptions : le `CustomPaint` ne couvrait que la hauteur d’icône (`22`), alors que le padding vertical `6` laissait des bandes non peintes entre les lignes.

Correction :

- padding vertical déplacé sur la colonne texte uniquement ;
- gouttière hiérarchique en `IntrinsicHeight` + `StackFit.expand` (hauteur bornée) ;
- traits peints sur toute la hauteur de ligne, d’icône à icône ;
- mode `passThrough` pour la ligne d’informations secondaires et la création rapide (tiges verticales sans coude) ;
- couleur de trait : `#8A9695` (plus lisible que `outline` `#D5DADC`) ;
- arrêt au bord d’icône (`_branchToIconGap = 1`) ; interruption au dernier enfant via `continuesBelow`.

Même `_HierarchyGuidePainter` — pas de second système.

### C — Distinction frères / descendants

Les axes parent + continuité verticale + indent `22` distinguent notamment :

```text
Inventaire
├─ Hghjk
│  └─ Hgvjklp
├─ HDD / Uhh / …
```

Aucun réordonnancement automatique ; ordre persisté inchangé.

### D — Miniatures

- Ligne principale : toujours l’icône type / choisie (`InventoryNodeLeading` sans photo).
- Ligne secondaire : `InventoryGoodsPhotoThumb` à la place de `Icons.photo_outlined` (même emplacement, taille `18`).
- Fichier optimisé existant via `GoodsPhotoStore.resolve` ; repli sur le pictogramme générique si illisible.
- Biens uniquement ; Stock / À acheter non étendus.

## 2. Dimensions finales

| Élément | Valeur |
|---|---:|
| Indent / niveau | `22 dp` |
| Indent max | `66 dp` |
| Icône principale | `22 dp` |
| Gap icône → texte | `8 dp` |
| Gap trait → icône | `1 dp` |
| Épaisseur trait | `1 dp` |
| Couleur trait | `#8A9695` |
| Miniature secondaire | `18 dp` |
| Padding ligne vertical | `6 dp` (texte) |
| Colonne chevron | `0` (toujours absente) |

## 3. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `lib/app/inventory_node_leading.dart`
- `lib/app/inventory_inline_sheet.dart`
- `pubspec.yaml` → `2.0.0+4065`
- Artefact : `dist/android/Inventory-v3-06c-raffinement-debug-arm64.apk`

## 4. Composants réutilisés

- `_HierarchyGuidePainter` / `_guideForDepth` / `continuesBelow` / `drawDescentStem`
- `GoodsPhotoStore` (fichier photo existant)
- `InventoryInlineSheet` (emplacement indicateur photo)
- `inventoryIconForNode` (icône principale)

## 5. Garanties préservées

Gestes, création rapide, centrage initial, scroll, fiches, métier, colonnes valorisation, boutons `+`, hauteurs de ligne (padding inchangé), relations et ordre, absence de chevrons, racine `Inventaire`, trois espaces pour A/B/C.

## 6. Observations Motorola

| Étape | Résultat |
|---|---|
| `adb devices -l` | **Aucun appareil** (ni USB `ZT322P23HJ`, ni endpoint Wi‑Fi) |
| Tentatives `adb connect 192.168.0.51:5555` / ports courants | Connexion refusée (`10061`) |
| Compilation ARM64 split-per-abi | **OK** — `versionCode 6065` |
| `adb install -r` | **Non exécuté** — pas d’identifiant ADB actif |
| Captures avant/après sur appareil | Avant disponible : `dist/android/v3-06d-fixed.png` (4064). Après : **en attente** d’installation |

### Information nécessaire pour finaliser l’installation

Sur le Motorola : **Options pour les développeurs → Débogage sans fil** doit être actif.

Fournir l’une des options suivantes :

1. **USB** : reconnecter le câble (serial attendu `ZT322P23HJ`) ; ou  
2. **Wi‑Fi** : l’adresse affichée `IP:port` (ex. `192.168.0.51:XXXXX`) et, si demandé, le code d’appairage pour `adb pair IP:PORT_PAIRING`.

Dès qu’un identifiant apparaît dans `adb devices -l`, commande prévue :

```bash
adb -s <identifiant_actif> install -r dist/android/Inventory-v3-06c-raffinement-debug-arm64.apk
```

Sans `flutter install`, sans wipe.

## 7. Limites

- Validation visuelle réelle (continuité, miniature, scénario Hghjk/Hgvjklp/HDD) **non démontrée** sur Motorola faute d’ADB.
- Analyse statique OK ; rebuild debug arm64 OK.

## 8. Verdict

**CODE LIVRÉ — INSTALLATION MOTOROLA BLOQUÉE (ADB ABSENT)**

Les quatre corrections sont implémentées et l’APK `6065` est prêt. L’installation et les observations appareil restent en attente de reconnexion ADB (USB ou Wi‑Fi avec `IP:port`).
