# V4-14-C9-C2 — Consolidation tactile et ergonomique du sélecteur hiérarchique

**Date :** 12 décembre 2026  
**Identifiant :** `v4-14-c9-c2`  
**Mandat :** exclusivité fiche/sélecteur · présentation racine Inventaire · surface ~80 dp  
**Base :** C9-C1 (`8159`) + correctif eager (`8160`)  
**Build :** `2.0.0+6161` · arm64 **8161**  
**APK :** `dist/android/inventory-v4-14-c9-c2-consolidation-tactile-ergonomique-2.0.0+6161-arm64-debug.apk`  
**Install Moto :** **OK** — `versionCode=8161` · `firstInstallTime` préservé  
**Données :** non modifiées  

---

## 1. Exclusivité du défilement

**Cause :** le geste eager déplaçait la bande Position, mais le `SingleChildScrollView` de `InventoryThumbBody` restait actif — défilement simultané des deux surfaces.

**Correction :** réutilisation du pattern arbres (`lockScroll` → `NeverScrollableScrollPhysics`) :

- `InventoryThumbScrollLock` (InheritedWidget) sur `InventoryThumbBody`
- Verrouillage au `onStart` du geste Position ; déverrouillage au `onEnd` / `onCancel` / `dispose`
- Eager recognizer conservé pour gagner l’arena ; le verrou empêche tout mouvement de fiche **y compris aux extrémités**

Hors sélecteur, physique `ClampingScrollPhysics` inchangée.

## 2. Présentation Inventaire (racine maître)

Lorsque la position n’a pas de parent contextuel (`_directParentOf == null`, typiquement Inventaire), un rendu centré occupe toute la surface (~80 dp) — plus de bande parent vide poussant le libellé en bas.

Les autres positions gardent parent (haut) / sélection (bas). La géométrie à deux bandes et le `ListView` restent stables → continuité du scroll aux transitions racine ↔ enfants.

## 3. Confort

| Avant | Après |
|---|---|
| 2 × 34 = 68 dp | 2 × 40 = **80 dp** |

Icônes, textes et `+` : tailles `TreeHierarchy` / `InventoryNodeLeading` inchangées.

## 4. Mécanismes réutilisés

- Eager vertical drag (C9-C2 interim) + commit `onSelect` au relâchement (C9-C1)
- `lockScroll` / `NeverScrollableScrollPhysics` (arbres Biens / Actions)
- `_ParentTreeRow`, candidats DFS, `_directParentOf`

## 5. Vérifications

| Niveau | Résultat |
|---|---|
| Tests | `parent_tree_selector_scroll_test.dart` — **2 PASS** (verrou fiche ; centrage Inventaire + transition) |
| Analyze | OK |
| Compilé | arm64 `--build-number=6161` |
| Installé | **8161** sur Moto (`ensure` : shade notifications — aucune injection) |
| Captures / vidéos | aucune |

## 6. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — RÉCEPTION ERGONOMIQUE EN ATTENTE — ARRÊT**
