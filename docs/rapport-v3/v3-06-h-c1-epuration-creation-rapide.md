# V3-06-H-C1 — Épuration visuelle de la création rapide

**Date :** 30 novembre 2026  
**Base :** `2.0.0+4070`  
**Version installée :** `2.0.0+4071` (`versionCode` arm64 **6071**)  
**APK :** `dist/android/Inventory-v3-06h-c1-epuration-debug-arm64.apk`  
**Appareil :** `192.168.0.51:36845` (`moto_g24_power`)  
**Verdict :** INSTALLÉ — RÉCEPTION UTILISATEUR ATTENDUE

## Corrections (visuelles uniquement)

### Champ titre
- Toutes les bordures / focus / fond / soulignement retirés (`InputBorder.none` + thème local `filled: false`, `isCollapsed: true`).
- Typographie inchangée (15 / w600 / couleur de type).
- Curseur conservé ; largeur = `Expanded` entre icône et colonne prix.

### Roulette financière (quick-add seulement)
- Nouveau flag `showChrome: false` sur `InventoryCompactRoulette`.
- Sans bordure, sans fond, sans cadre arrondi.
- Valeur sélectionnée en w600 / petroleumDark (comme le prix de ligne).
- Peek de la valeur suivante et pas 5 $ inchangés.
- Fiches complètes : `showChrome` par défaut `true` — inchangé.

## Fichiers
- `lib/app/inventory_tree_screen.dart` — `_QuickAddRow`
- `lib/app/inventory_compact_roulette.dart` — `showChrome`
- `pubspec.yaml` — `+4071`

## Install
`adb -s 192.168.0.51:36845 install -r` → Success (`versionCode=6071`).

## Captures
- `docs/rapport-v3/_v3-06-h-c1/avant-epuration.png` — état à l’écran avant rebuild (contexte arbre).
- `docs/rapport-v3/_v3-06-h-c1/apres-install.png` — après install 6071.
- Comparaison fine du champ en édition : à valider manuellement (triple clic) — non capturée automatiquement.

**STOP.**
