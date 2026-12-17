# V4-14-C9-C1 — Scroll Position sans rebuild de fiche en cours de geste

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c9-c1`  
**Base :** C9 `8158` — défilement encore **non effectif** sur Moto malgré install  
**Build :** `2.0.0+6159` · arm64 **8159**  
**APK :** `dist/android/inventory-v4-14-c9-c1-scroll-sans-rebuild-geste-2.0.0+6159-arm64-debug.apk`  
**Install Moto :** **OK** — `versionCode=8159` · `firstInstallTime` préservé  

---

## Cause

C9 émettait `onSelect` à chaque `ScrollUpdate`. La fiche (`InventoryThumbBody` → `SingleChildScrollView`) faisait `setState`, reconstruisait le `ListView` **pendant** le drag et annulait le geste — sensation d’immobilité sur appareil (le test widget masquait partiellement cet effet).

## Correction

- Index visuel local (`ValueNotifier`) pour le bandeau parent pendant le drag.
- `onSelect` **uniquement** sur `ScrollEnd`.
- `ListView` passé en `child` stable du `ValueListenableBuilder` (pas de rebuild liste sur cran).
- `PrimaryScrollController.none` + `AlwaysScrollableScrollPhysics` pour mieux gagner face au scroll de fiche.

## Vérifications

| Niveau | Résultat |
|---|---|
| Test widget | `parent_tree_selector_scroll_test.dart` — PASS |
| Analyze | OK |
| Install Moto | **8159** |
| Réception | en attente utilisateur |

## Verdict

### **CORRECTIF INSTALLÉ (8159) — RÉCEPTION EN ATTENTE — ARRÊT**
