# V4-07-C1 — Valorisation directe Biens ($ / ♥)

**Date :** 7 décembre 2026  
**Livré / installé :** `2.0.0+6128` · Motorola arm64 **8128** (Wi‑Fi ADB)  
**App précédente :** `8127` — **données préservées** (`firstInstallTime` 2026-11-25 conservé)  
**Base :** V4-07 `2.0.0+6126` · sauvegarde schéma 7 inchangée

---

## 1. Modifications

| Domaine | Contenu |
|---|---|
| ♥ sentimental | Cycle au **clic simple** (1→2→…→5→1), persistance immédiate — même principe que les niveaux Stock |
| $ financier | Roulette **conservée** |
| Appui soutenu Zone B | Isolé via `TreeRowPressDetector` : medium sur $ / ♥ ouvre l’édition ; medium sur le corps de ligne = info (inchangé) |
| Édition inline | Disposition **`✓ Valeur ×`** : valeur **fixe** en Zone B ; ✓ en overlay à gauche ; × en Zone C (remplace `+`) — pas de saut de taille/emplacement |
| Édition ♥ | Cœur cliquable (cycle brouillon) + ✓ / × — plus de roulette 1–5 |

Mécanismes réutilisés : `TreeRowPressDetector`, `TreeTrailingButton`, `InventoryCompactRoulette` ($), `SentimentalHeartIndicator`, session `openValuation` / `confirm` / `cancel`.

---

## 2. Validations

| Preuve | Résultat |
|---|---|
| `sentimental_cycle_test` + `tree_gesture_and_geometry_test` | OK |
| `flutter analyze` (fichiers touchés) | infos `sort_child_properties_last` corrigées ; pas d’erreur |
| Build APK arm64 `+6128` | OK |
| Install Motorola Wi‑Fi `adb install -r` | **Success** · `versionCode=8128` · `firstInstallTime` conservé |

---

## 3. Limites

- Réception tactile utilisateur de l’appui moyen Zone B vs ligne : en attente.
- Pas de nouveau dialogue ni de nouvelle grammaire hors trailing existant.

---

## 4. Verdict

### **VALORISATION DIRECTE BIENS CORRIGÉE — ACQUIS PRÉSERVÉS — INSTALLÉ MOTOROLA**

**Arrêt.**
