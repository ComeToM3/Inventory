# V3-06-H — Rendu initial, layout adaptatif et triple clic

**Date :** 30 novembre 2026  
**Base :** `2.0.0+4072`  
**Build :** `2.0.0+4073` (`versionCode` x86_64 **8073**)  
**APK :** `dist/android/Inventory-v3-06h-rendu-initial-debug-x86_64.apk`  
**Environnement :** émulateur `Inventory_Moto_G24_API34` (`emulator-5554`)  
**Verdict :** INSTALLÉ SUR ÉMULATEUR — RÉCEPTION PHYSIQUE MOTOROLA EN ATTENTE

## 1. Cause du rendu initial progressif

Chronologie **avant** :

1. Spinner pendant `roots == null`.
2. Première peinture : racine seule (`inset = 0`).
3. `_expandLocationsInitial` appelait `notifyListeners()` **à chaque** emplacement → ouverture progressive visible.
4. Une fois `isInitialLocationsExpandDone`, `_scheduleInitialTopInset` mesurait et injectait un `SizedBox` supérieur → **saut** vers le centre.

Le correcteur orthographique n’intervient pas dans cette séquence.

## 2. Chronologie après correction

1. Spinner tant que `roots == null` **ou** `!isInitialLocationsExpandDone`.
2. Expand des emplacements **sans** notifications intermédiaires.
3. Une seule notification finale → première peinture de l’arbre déjà expansé.
4. Centrage natif (`ConstrainedBox` + `Center`) — plus d’inset différé.

## 3. Centrage adaptatif

Composant réutilisé : `InventoryThumbBody` (fiches / pickers).

Mécanisme commun arbre + fiches :

- `ConstrainedBox(minHeight: hauteurUtile)`
- `Center(child: contenu)`

Équivalent de `max(0, (disponible − contenu) / 2)` sans bande fixe à 30 %.

Fiches : `hauteurUtile = maxHeight + viewInsets.bottom` (stabilité clavier UX-02 conservée).

## 4. Espaces vides / défilement asymétrique

**Cause :** l’ancien `SizedBox(height: _initialTopInset)` faisait partie du contenu scrollable → espace vide supérieur artificiel, asymétrique.

**Correction :** suppression de l’inset programmatique ; l’étendue de scroll = contenu réel uniquement.

## 5. Triple clic — diagnostic et correction

**Cause confirmée (V3-06-G) :** chaque short-tap appelait `_closeInfo(keepRowId:…)` → `setState` / `_runKeepingRowY` entre les taps 2 et 3, cassant la séquence.

**Correction :** fermer les infos seulement hors séquence triple (premier tap) ; clear synchrone, sans correction de scroll.

Seuils temporels inchangés (`_gestureTripleGap` 350 ms).

## 6. Fichiers modifiés

| Fichier | Rôle |
|---|---|
| `lib/app/inventory_tree_controller.dart` | Expand initial silencieux |
| `lib/app/inventory_tree_screen.dart` | Spinner jusqu’à expand ; Center natif ; triple clic |
| `lib/app/inventory_thumb_layout.dart` | Centrage adaptatif (plus de bande 30 %) |
| `pubspec.yaml` | `+4073` |

## 7. Compilation / installation émulateur

| Étape | Résultat |
|---|---|
| `emulator -list-avds` | `Inventory_Moto_G24_API34` |
| Démarrage AVD | `emulator-5554` boot OK |
| `flutter build apk --debug --split-per-abi --target-platform=android-x64` | OK |
| `adb -s emulator-5554 install -r` | Success — `versionCode=8073` |

## 8. Preuves visuelles

Dossier : `docs/rapport-v3/_v3-06-h-rendu/`

| Artefact | Observation |
|---|---|
| `cold-start.mp4` | Enregistrement démarrage à froid (~6 s) |
| `cold-frame-*.png` | Frames extraites (splash / chargement / suite) |
| `arbre-final.png` / `arbre-stable.png` | Arbre long : ancré en haut, scrollable (attendu) |
| `fiche-picker-centree.png` | Contenu court centré (picker Emplacement / Bien) |
| `fiche-bien-creation.png` | Fiche « Nouveau bien » + clavier ; pas de bande 30 % |

## 9. Démontré vs réserves

**Démontré sur émulateur :**

- Install 8073.
- Arbre complet après démarrage (Inventaire + emplacements ouverts).
- Picker centré.
- Fiche création utilisable avec clavier.

**Non démontré ici (réception Motorola / gestes fins) :**

- Absence absolue de flash Inventaire-seul sur appareil réel (vidéo émulateur partielle).
- Triple clic fiable au doigt (saisie `adb input tap` trop grossière ; capture `apres-triple-clic` non concluante).
- Fluidité tactile swipe / drag / medium-press.

**STOP.**
