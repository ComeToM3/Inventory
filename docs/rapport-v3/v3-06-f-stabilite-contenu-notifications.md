# V3-06-F — Stabilité géométrique du contenu et notifications

**Date :** 29 novembre 2026  
**Base :** `2.0.0+4067`  
**Version compilée :** `2.0.0+4068` (`versionCode` arm64 **6068**)  
**Appareil cible :** Motorola Moto G24 Power  
**Verdict :** CODE LIVRÉ — INSTALLATION MOTOROLA BLOQUÉE (hôte Wi‑Fi injoignable)

## 1. Causes confirmées (code)

| Cause | Mécanisme | Effet observé |
|---|---|---|
| Confirmations « Ordre mis à jour » / « Élément déplacé » | `showInventoryMessage` → **`MaterialBanner`** | Le Scaffold **réserve de la hauteur** en haut : le contenu monte/descend à l’apparition et à la disparition |
| Commentaire de drag | `if (dragging != null)` + `AppStrings.dragHint` dans la `Column` de l’arbre | À l’activation du long-press, **insertion d’un bloc texte** dans le flux → saut vertical sous le doigt |
| Zone « déposer à la racine » | `_RootDropTarget` dans la même `Column` | Même classe de problème pour les emplacements déplaçables (hauteur ajoutée au drag) |

Hypothèse écartée pour ce mandat : recentrage `_initialTopInset` (déjà verrouillé en V3-06-E).  
Les indicateurs d’insertion overlay de V3-06-E sont conservés.

## 2. Mécanismes de notification concernés

Point commun applicatif : `lib/app/inventory_messages.dart` (`showInventoryMessage` / `showInventoryMessageOn`), utilisé dans Biens / Stock / À acheter et écrans associés.

Avant : `MaterialBanner` (layout).  
Après : `SnackBar` **floating** (overlay, sans modification des dimensions du body).

Les bannières historiques encore affichées sont nettoyées via `clearMaterialBanners()`.

## 3. Commentaires et confirmations supprimés

- Affichage de `AppStrings.dragHint` pendant le drag.
- `showInventoryMessage(…, organizeReorderSuccess)` (« Ordre mis à jour. »).
- `showInventoryMessage(…, moveSuccess)` (« Élément déplacé. »).

Les chaînes restent dans `app_strings.dart` (non référencées) ; pas de campagne de nettoyage hors périmètre.

## 4. Notifications conservées

Erreurs et messages utiles inchangés en **appel**, désormais via SnackBar floating, notamment :

- Erreurs de déplacement / réordonnancement.
- Erreurs de création / sauvegarde.
- Autres `showInventoryMessage` (création réussie, retrait, etc.).

## 5. Indépendance layout

- Messages : overlay SnackBar floating + marge, durée 3 s, action de fermeture.
- Hint drag : retiré (plus d’espace réservé).
- `_RootDropTarget` : passé en **`Positioned` overlay** dans un `Stack` sur la zone liste (cible conservée, sans voler de hauteur au contenu).

## 6. Corrections transversales

Une seule adaptation de `showInventoryMessage` suffit pour tous les espaces qui l’utilisent.  
Pas de nouveau framework de notifications.

## 7. Composants réutilisés

`ScaffoldMessenger`, `SnackBar` floating, `Stack` / `Positioned`, moteurs drag V3-06-E.

## 8. Fichiers modifiés

- `lib/app/inventory_messages.dart`
- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` → `2.0.0+4068`
- APK : `dist/android/Inventory-v3-06f-stabilite-notifications-debug-arm64.apk`

## 9. Observations Motorola

| Étape | Résultat |
|---|---|
| Compilation ARM64 split-per-abi | OK — `versionCode 6068` |
| `adb devices -l` / mDNS | Aucun appareil |
| Ping `192.168.0.51` | Hôte injoignable (téléphone hors réseau / veille Wi‑Fi) |
| `adb install -r` | **Non exécuté** |

Dès reconnexion ADB (Wi‑Fi ou USB) :

```text
adb devices -l
adb -s <identifiant_actif> install -r dist/android/Inventory-v3-06f-stabilite-notifications-debug-arm64.apk
```

## 10. Limites

- Validation tactile des scénarios A–E **non démontrée** sur appareil dans ce mandat.
- Les messages de succès non liés au drag (ex. création) apparaissent désormais en SnackBar bas ; ils ne doivent plus pousser l’arbre.

## 11. Verdict

**CODE LIVRÉ — INSTALLATION MOTOROLA BLOQUÉE (hôte Wi‑Fi injoignable)**

Causes layout confirmées et corrigées ; APK `6068` prêt. Réception manuelle après réinstallation.
