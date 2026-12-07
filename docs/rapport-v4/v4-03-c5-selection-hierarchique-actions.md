# V4-03-C5 — Sélection hiérarchique des cibles matérielles dans Actions

**Date :** 5 décembre 2026  
**Nature :** correctif fonctionnel (sélection de cibles)  
**Base :** V4-03-C4 (`2.0.0+4103` / 6103)  
**Version livrée :** `2.0.0+4104` · Motorola arm64 **6104** · SQLite **19** · sauvegarde données **5**  
**Verdict :** **SÉLECTION HIÉRARCHIQUE DES ACTIONS OPÉRATIONNELLE — PRÊTE POUR RÉCEPTION UTILISATEUR**

---

## 1. Cause

`loadRouletteTargets` ne chargeait que les **enfants directs** d’un emplacement (`item` / `item_container`). Un bien imbriqué (Guitare dans Support) n’apparaissait pas. Le contenant et ses descendants n’étaient pas distingués comme cible **et** porte d’accès.

---

## 2. Mécanique retenue

`ActionsTreeController.loadHierarchicalTargets(scope, {includeScope})` :

- Parcours DFS de la hiérarchie Biens réelle (hors projection Actions).
- Inclut chaque `item` et `item_container`.
- Ignore les emplacements imbriqués (points d’entrée séparés).
- `includeScope: true` pour un contenant : le contenant est listé en premier, puis ses descendants.
- Libellés de chemin : `Support › Guitare`.
- Une seule action créée à la confirmation, sur l’identité exacte du nœud choisi.
- Aucune action intermédiaire.

Mutualisé :

- Création rapide (triple clic / roulette inline).
- Création complète (`ActionCreationScreen` ; `+` sur emplacement ou contenant).

---

## 3. Composants adaptés

| Fichier | Rôle |
|---|---|
| `actions_tree_controller.dart` | `ActionsTargetOption`, `loadHierarchicalTargets` |
| `actions_tree_screen.dart` | Roulette rapide sur options hiérarchiques |
| `action_creation_screen.dart` | Même sélection + `includeContextAsTarget` |
| `main_navigation_screen.dart` | `+` sur contenant → picker hiérarchique |

Aucun nouveau geste, dialogue ou schéma.

---

## 4. Projection (C2 préservé)

Action sur Guitare ⇒ chemin Appartement → Chambre → Support → Guitare → Action. Support = ancêtre nécessaire sans action propre. Retrait de la dernière action ⇒ retrait des branches devenues inutiles.

---

## 5. Vérifications

| Vérification | Résultat |
|---|---|
| Tests projection + hiérarchie | OK |
| `actions_engine_test` | OK |
| `flutter analyze` (Actions) | OK |
| APK arm64 + `adb install -r` | Success → **6104** |
| SQLite appareil | **19** (données préservées) |
| Observation tactile 1–10 | Réception utilisateur |

---

## 6. Livraison

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4104` |
| APK | `dist/android/inventory-v4-03-c5-selection-hierarchique-2.0.0+4104-arm64-debug.apk` |
| versionCode | **6104** |
| Schéma | 19 (inchangé) |

Docs : contrats, blueprint, ce rapport.

---

## 7. Réserves

Parcours tactiles non rejoués dans cette session. Long-press métier Actions (C4) reste ouvert.

---

## 8. Verdict

**SÉLECTION HIÉRARCHIQUE DES ACTIONS OPÉRATIONNELLE — PRÊTE POUR RÉCEPTION UTILISATEUR.**

Implémenté · testé · installé · observation tactile en attente.

Arrêt. Pas de commit. Pas de V4-04.
