# V4-14 — Harmonisation arborescente des roulettes de sélection de position

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14`  
**Base :** V4-13 `2.0.0+6139`  
**Livré / installé :** `2.0.0+6142` · Motorola arm64 **8142** (ADB USB)  
**APK :** `dist/android/inventory-v4-14-roulettes-position-arborescentes-2.0.0+6142-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-14/`  
**Références :** V4-10-C1 ; V4-11…C2 ; V4-12 ; V4-13 ; UX-CORR-06

---

## 1. Sélecteurs identifiés

| Emplacement | Composant | Usage |
|---|---|---|
| Fiche Biens (création / édition) | `InventoryParentField` + `compactRoulette` | Position |
| Fiche Stock / À acheter | idem | Position |
| Acquisition (`PurchaseAcquireScreen`) | idem | Destination |
| Autres roulettes (valorisation, Actions cible, etc.) | `InventoryCompactRoulette` texte | **Hors périmètre** (pas un sélecteur de position arborescent) |

---

## 2. Constats initiaux

| Aspect | Avant |
|---|---|
| Contenu | Libellés texte centrés (parfois chemin si homonymes) — sans icônes, couleurs nature, traits ni compteurs |
| Indentation | Absente de la roulette compacte |
| Commande `+` | `InventorySquareIconButton` encadré à droite du sélecteur |
| Mécanisme | `ListWheelScrollView` / snap / admissibilité via `listContainmentCandidates` — à conserver |

---

## 3. Corrections

### 3.1 Représentation arborescente

- Lignes de roulette rendues via `TreeHierarchyGutter` + `InventoryNodeLeading` + titre coloré + `AppStrings.contentCount` (y compris `(0)`).
- Traits / indentation : `TreeHierarchy.guideForDepth` sur la liste plate des candidats (mêmes règles V4-10-C1).
- Défilement conjoint : chaque item porte son gutter ; le `ListWheel` déplace lignes et traits ensemble.
- `listContainmentCandidates` expose `childCount` (enfants matériels directs).

### 3.2 Commande d’ajout

- Suppression du `+` carré encadré.
- `TreeTrailingButton` + `TreeStrokePlusIcon` sur la **ligne sélectionnée** (`Créer un emplacement`), comme dans les arbres.
- `_quickCreateLocation` inchangé (pousse une fiche emplacement, conserve la saisie, recharge les candidats).

### 3.3 Fonctionnement roulette

- Toujours `InventoryCompactRoulette` (fling, snap, sélection).
- Admissibilité / exclusion de sous-arbre / `forChildType` inchangés.
- Extension optionnelle `itemBuilder` — les roulettes non positionnelles restent textuelles.

### 3.4 Transversal

- Tous les `InventoryParentField(compactRoulette: true)` (Biens, Stock, À acheter, acquisition).

---

## 4. Mécanismes réutilisés

`TreeHierarchy` / `TreeHierarchyGutter` / `TreeHierarchyGuidePainter`, `InventoryNodeLeading`, `inventoryTitleColorForNode`, `TreeTrailingButton`, `TreeStrokePlusIcon`, `InventoryCompactRoulette`, `listContainmentCandidates`, `AppStrings.contentCount`.

---

## 5. Preuves

| Preuve | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| Build / `adb install -r` | **Success** · `versionCode=8142` |
| Arbre Biens | `_v4-14/01-biens-arbre.png` |
| Type picker | `_v4-14/09-type.png` |
| Fiche · roulette Position | `_v4-14/10-fiche-roulette.png` — `Inventaire (2)` + `+` arbre ; `Appartement (3)` indenté avec trait |
| Scroll roulette | `_v4-14/11-roulette-scroll.png` |
| a11y | `Inventaire (2) · Créer un emplacement` ; `Appartement (3)` |

Réception doigt : défilement, sélection, création d’emplacement depuis le `+` de ligne, poursuite de la fiche sans perte de saisie.

---

## 6. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/inventory_parent_field.dart` | Roulette arborescente + `+` intégré |
| `lib/app/inventory_compact_roulette.dart` | `itemBuilder` optionnel |
| `lib/app/inventory_tree_controller.dart` | `childCount` dans les candidats |
| `pubspec.yaml` | `2.0.0+6142` |
| `docs/invetory-v4.md` | Pointeur |

---

## 7. Acquis / limites

**Préservés :** V4-11…V4-13 ; arbres principaux ; objectifs / Actions / rappels ; règles d’admissibilité ; compteurs V4-12.

**Limites :** viewport roulette = 2 lignes (peek) ; chrome carte du sélecteur conservé pour identifier la zone de saisie ; option `allowRoot` synthétique hors nœud réel (rare dans les fiches actuelles).

---

## 8. Verdict

### **ROULETTES DE POSITION HARMONISÉES AVEC L’ARBRE — INSTALLÉES — RÉCEPTION UTILISATEUR**

**Arrêt** — pas de chantier suivant.
