# V4-13 — Consolidation fonctionnelle des objectifs et de la création des Actions depuis les fiches Biens

**Date :** 11 décembre 2026  
**Identifiant :** `v4-13`  
**Base :** V4-12 `2.0.0+6138`  
**Livré / installé :** `2.0.0+6139` · Motorola arm64 **8139** (ADB USB)  
**APK :** `dist/android/inventory-v4-13-objectifs-actions-fiches-biens-2.0.0+6139-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-13/`  
**Références :** contrats V4 §3.4 ; V4-12 ; blueprint V4 objectifs → actions

---

## 1. Mécanismes initiaux

| Zone | Constat |
|---|---|
| Domaine | `updateAndOptionallyMove` / création appelaient déjà `_syncObjectiveActions` / `_ensureObjectiveAction` |
| Changement d’objectif | **Suppression** de l’action d’`origin` précédente puis **création** d’une nouvelle → perte de notes / id / rappel lié |
| Fiche Biens | Objectifs Aucun / Vendre / Donner / Réparer + bouton distinct **« Ajouter une action »** (bascule Actions + création manuelle) |
| Annulation fiche | Pas de persistance (déjà correct) |
| Actions manuelles | Distinctes via `ActionOrigin.manual` (déjà correct) |

**Incohérence principale :** double validation (objectif + bouton) et perte d’informations complémentaires au changement d’objectif.

---

## 2. Corrections

### 2.1 Fiche Biens

- Suppression du bouton « Ajouter une action » et du hook `onCreateAction` / `_createActionFromGoodsFiche`.
- L’enregistrement de la fiche (ou le balayage objectif arbre, déjà branché sur `updateItemObjective`) reste le seul point de validation.

### 2.2 Cycle de vie (`_syncObjectiveActions`)

| Transition | Comportement |
|---|---|
| Aucun → Vendre / Donner / Réparer | Création de l’action d’origine correspondante (sans rappel) |
| Objectif inchangé | No-op — pas de duplication ; pas de recréation après retrait manuel |
| Changement d’objectif | **Actualisation in-place** (même `id`, notes conservées, titre / `origin` mis à jour) |
| Objectif → Aucun | Retrait de l’action d’`origin` objectif précédente (cascade rappel SQLite) |
| Actions manuelles | Non modifiées |

### 2.3 Restitution

- Après création / édition Biens : `reloadActionsOnly` sur le contrôleur Actions.
- Sous-ligne / fiche : objectif déjà porté par le nœud rafraîchi.
- Visibilité Actions : refresh à l’onglet (acquis V4-11) + refresh post-save.

---

## 3. Mécanismes réutilisés

`_ensureObjectiveAction`, `ActionOrigin.forObjective`, `updateAndOptionallyMove`, `updateItemObjective` (balayage), anti-doublon `(target, origin)`, `reloadActionsOnly`.

---

## 4. Preuves

| Preuve | Résultat |
|---|---|
| `actions_engine_test` (transitions + notes conservées + manuel intact + pas de recréation après delete) | OK |
| `flutter analyze` (fichiers touchés) | OK (info préexistante) |
| Build / `adb install -r` | **Success** · `versionCode=8139` |
| Captures | `_v4-13/01-biens.png`, `02-actions.png` |

Réception doigt : choisir Vendre → Enregistrer → Action « Vendre » ; changer en Donner → même action, notes gardées ; Aucun → action objectif retirée ; actions manuelles inchangées ; annuler la fiche → aucun effet.

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/core/domain/inventory_engine.dart` | Sync in-place |
| `lib/app/inventory_creation_screen.dart` | Bouton retiré |
| `lib/app/main_navigation_screen.dart` | Hook retiré ; refresh Actions |
| `lib/app/app_strings.dart` | Libellé bouton retiré |
| `test/core/domain/actions_engine_test.dart` | Préservation notes / id |
| `pubspec.yaml` | `2.0.0+6139` |
| `docs/invetory-v4.md` | Pointeur |

---

## 6. Acquis / limites

**Préservés :** V4-11…V4-12 ; création Actions depuis l’espace Actions ; distinction `origin` ; retrait manuel sans recréation auto ; rappels / roulettes / compactage / ancrage.

**Limites :** le retrait objectif → Aucun utilise toujours la suppression SQL de l’action d’origine (comportement antérieur) ; pas d’enrichissement de fiche Action dans ce mandat.

**Écart documentaire :** contrats §3.4 décrivaient delete+recreate ; V4-13 impose l’actualisation in-place pour préserver les compléments — appliqué ici.

---

## 7. Verdict

### **OBJECTIFS ↔ ACTIONS CONSOLIDÉS — BOUTON REDONDANT RETIRÉ — INSTALLÉ — RÉCEPTION UTILISATEUR**

**Arrêt** — pas de chantier suivant.
