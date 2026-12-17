# V4-14-C10 — Simplification du sélecteur de position

**Date :** 13 décembre 2026  
**Identifiant :** `v4-14-c10`  
**Mandat :** navigation à deux flèches (+ · bas · haut) — plus de défilement interne  
**Build :** `2.0.0+6168` · arm64 **12168**  
**APK :** `dist/android/inventory-v4-14-c10-selecteur-pas-a-pas-2.0.0+6168-arm64-debug.apk`  
**Install Moto :** **OK** — `versionCode=12168` · `firstInstallTime` préservé  
**Données :** non modifiées  

---

## 1. Solution

Présentation inchangée : parent (ligne 1) · position (ligne 2) · Inventaire centré hors parent.

Boutons dans le champ, centrés verticalement à droite, ordre **+ | ↑ | ↓** :

| Contrôle | Comportement |
|---|---|
| `+` | inchangé (`TreeTrailingButton` / création rapide) |
| ↑ | position admissible précédente |
| ↓ | position admissible suivante (DFS) |
| Limites | flèches désactivées (couleur atténuée, `onPressed` null) |

Mécanismes retirés du sélecteur : `ListView`, geste eager, clip de bande, `ScrollController`, verrou fiche `InventoryThumbScrollLock`.  
`InventoryThumbBody` simplifié (scroll fiche normal). Autres roulettes / composants inchangés.

Fichiers : `lib/app/inventory_parent_field.dart`, `lib/app/inventory_thumb_layout.dart`, `lib/app/app_strings.dart`, test adapté.

---

## 2. Vérifications

| Niveau | Résultat |
|---|---|
| Analyze | OK |
| Tests | `parent_tree_selector_scroll_test.dart` — **2 PASS** |
| Compilé | APK arm64 **12168** |
| Installé | **12168** sur Moto (`ensure` OK, Inventory au premier plan) |
| Observation / réception | en attente propriétaire |

---

## 3. Verdict

**Objectif satisfait dans le périmètre vérifié (implémenté · compilé · testé · installé).**  
Réception physique propriétaire en attente — arrêt.
