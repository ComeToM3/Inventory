# V3-06-H-C2 — Réception tactile de la roulette financière

**Date :** 30 novembre 2026  
**Base :** `2.0.0+4071`  
**Version installée :** `2.0.0+4072` (`versionCode` arm64 **6072**)  
**APK :** `dist/android/Inventory-v3-06h-c2-roulette-touch-debug-arm64.apk`  
**Appareil :** `192.168.0.51:36845` (`moto_g24_power`)  
**Verdict :** INSTALLÉ — RÉCEPTION UTILISATEUR ATTENDUE

## Cause réelle

Deux facteurs combinés (pas seulement « trop petit ») :

1. **Hit-test restrictif** — la roulette était centrée dans un `SizedBox` fixe 34×56 ; les marges transparentes de la cellule financière n’appartenaient pas au `ListWheelScrollView` → le `SingleChildScrollView` de l’arbre gagnait le geste vertical.
2. **`touchSlop` arbre = 56 dp** — `MediaQuery` globale pour le long-press drag (`_dragTouchSlop`) retardait fortement l’engagement de la roulette pour les petits mouvements du doigt.
3. **Swipe / déplacement** — non en cause sur la ligne de création rapide (pas de `_GoodsSwipeRow` ni de `LongPressDraggable` sur ce rang).

Le `NotificationListener` existant bloquait déjà la remontée des notifications de scroll, mais ne pouvait pas gagner l’arène si le pointeur démarrait hors de la roulette ou sous un slop trop élevé.

## Correction

- Cellule financière en **stretch** (`LayoutBuilder`) : la zone tactile = toute la largeur/hauteur disponibles de la colonne prix ; typographie et colonnes inchangées.
- `ColoredBox(transparent)` autour du wheel pour un hit-test opaque sur tout le viewport (y compris bandes masquées par le `ShaderMask`).
- Quick-add (`showChrome: false`) : `MediaQuery` local restaurant `DeviceGestureSettings(touchSlop: kTouchSlop)` — les fiches gardent le chrome et le slop parent.
- Apparence fiches, pas 5 $, bordures absentes (C1) : préservés.
- Hauteur de ligne / indentation / largeur de colonne : non modifiées.

## Fichiers

| Fichier | Changement |
|---|---|
| `lib/app/inventory_tree_screen.dart` | Cellule prix = hit plein ; plus de `Center` 34 dp |
| `lib/app/inventory_compact_roulette.dart` | Hit opaque + `touchSlop` normal si `!showChrome` |
| `pubspec.yaml` | `+4072` |

## Observations Motorola

**Réalisé :** analyze OK ; install `6072` Success ; app relancée ; capture `docs/rapport-v3/_v3-06-h-c2/apres-install.png`.

**À valider manuellement (réception) :** petits/grands mouvements, deux sens, zones transparentes de la cellule, clavier ouvert, plusieurs profondeurs, enregistrement de la valeur.

**STOP.**
