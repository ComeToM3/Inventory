# V4-17 — Consolidation transversale des sélecteurs hiérarchiques

**Date :** 14 décembre 2026  
**Identifiant :** `v4-17`  
**Base :** mécanisme validé V4-14-C10 (pas à pas, sans scroll interne)  
**Build :** `2.0.0+6172` · arm64 **12172**  
**APK :** `dist/android/inventory-v4-17-consolidation-selecteurs-hierarchiques-2.0.0+6172-arm64-debug.apk`  
**Install Moto :** **OK** — `versionCode=12172` · `firstInstallTime` préservé  
**Données :** non modifiées  

---

## 1. Usages recensés

| Usage | Avant | Après V4-17 |
|---|---|---|
| Position — fiches Biens / Stock / À acheter | `InventoryParentField` → step C10 | **Idem**, via composant mutualisé |
| Position — acquisition (À acheter → destination) | `InventoryParentField` step C10 | **Idem**, mutualisé |
| Cible bien — fiche Action (création sous lieu / contenant) | `InventoryCompactRoulette` (pathLabel) | **`InventoryHierarchyStepSelector`** |
| Création rapide Actions (triple tap lieu, projection) | Roulette compacte inline | **Inchangée** (projection Actions hors mandat) |
| Roulettes financières / rappels / stock / durée | `InventoryCompactRoulette` | **Inchangées** (besoins distincts) |
| Dropdown position (`compactRoulette: false`) | Chemin legacy encore présent | **Retiré** |

---

## 2. Mutualisation

| Composant | Rôle |
|---|---|
| `InventoryHierarchyStepSelector` | UI partagée : parent · sélection · `+` · ↑ · ↓ · surface 80 dp · pas de scroll |
| `HierarchyStepOption` | Option DFS réutilisable (id, label, depth, childCount?, node?) |
| `InventoryParentField` | Charge les candidats de containment puis délègue au sélecteur |

Réutilisation ultérieure prévue : association d’un bien depuis une fiche Action — **non développée** ici ; l’API du sélecteur le permet déjà.

---

## 3. Retraits

- Dropdown / `compactRoulette` dans `InventoryParentField`
- Roulette compacte comme sélecteur de cible sur `ActionCreationScreen`
- Paramètre `compactRoulette` aux call-sites

---

## 4. Particularités préservées

| Contexte | Particularité |
|---|---|
| Position | `+` création d’emplacement ; compteurs ; Inventaire centré ; `allowRoot` / `forChildType` |
| Cible Action | Pas de `+` ; labels = noms de biens ; profondeurs relatives au contexte ; sync titre miroir |
| Projection Actions | Roulette inline création rapide **conservée** |
| Autres roulettes | Fréquence, heure, valorisation $, niveaux stock — **intactes** |

---

## 5. Vérifications

| Niveau | Résultat |
|---|---|
| Analyze | OK |
| Tests | `parent_tree_selector_scroll_test` · `actions_tree_controller_test` — PASS |
| Installé | **12172** · Inventory au premier plan |
| Réception | en attente propriétaire |

---

## 6. Verdict

**Objectif satisfait dans le périmètre vérifié.** Réception propriétaire en attente — arrêt.
