# V4-14-C1 — Maintien du contexte parental et défilement hiérarchique des roulettes de position

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c1`  
**Base :** V4-14 `2.0.0+6142`  
**Livré / installé :** `2.0.0+6144` · Motorola arm64 **8144** (ADB USB)  
**APK :** `dist/android/inventory-v4-14-c1-contexte-parental-roulettes-2.0.0+6144-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-14-c1/`  
**Références :** V4-14 ; V4-12

---

## 1. Comportements initiaux (après V4-14)

| Observation | Cause |
|---|---|
| Aperçu du précédent / suivant dans la roulette | Viewport = 2 × `itemExtent` avec peek ListWheel |
| Ligne haute = élément précédent du défilement, pas le parent | Tous les candidats étaient des items de la même roue |
| Parent instable pendant le parcours des frères | Chaque cran remplaçait la ligne haute par le frère précédent |

---

## 2. Corrections réalisées

### 2.1 Surface à deux lignes

- **Haut :** contexte parental (fixe) — ou vide si racine sélectionnée.
- **Bas :** élément sélectionné seul (`viewportHeight` = `itemExtent`) + `ClipRect` / `ClipRRect` — plus de peek.
- La ligne de sélection reste en bas ; la place haute est réservée même vide (Inventaire).

### 2.2 Parent stable

- Parent = ancêtre de profondeur `depth - 1` dans la liste plate (`_directParentOf`), sinon `parentId`.
- `KeyedSubtree(key: ctx-<parentId>)` : le parent demeure pendant le parcours des frères.
- Actualisation uniquement au changement de branche.

### 2.3 Traits / graphisme V4-14

- Contexte : `drawDescentStem` vers l’enfant visible.
- Sélection : coude d’attache, sans rails vers des frères non affichés.
- Icônes, couleurs, compteurs `(N)` / `(0)`, `+` sur la ligne sélectionnée : préservés.

### 2.4 Fonctionnement

- Une seule roulette (`InventoryCompactRoulette`) pour la sélection.
- Admissibilité, création d’emplacement, fiches : inchangés.
- Transversal : tous les `InventoryParentField(compactRoulette: true)`.

---

## 3. Mécanismes réutilisés

`InventoryCompactRoulette`, `TreeHierarchyGutter` / `TreeHierarchyGuideData`, `InventoryNodeLeading`, `TreeTrailingButton` / `TreeStrokePlusIcon`, `listContainmentCandidates` + `childCount`, ordre DFS existant.

---

## 4. Preuves

| Preuve | Résultat |
|---|---|
| `flutter analyze` | OK |
| Build / `adb install -r` | **Success** · `versionCode=8144` · `versionName=2.0.0` |
| a11y fiche | `Nouveau bien` · Position `Inventaire (2)` · `Créer un emplacement` · pas d’élément voisin dans le viewport |
| Visuel racine | `_v4-14-c1/01-racine-inventaire.png` — ligne haute **vide**, Inventaire + `+` en bas, surface 2 lignes sans peek |
| Arbre inchangé | `_v4-14-c1/00-biens-arbre.png` |

**Réception au doigt (scénario mandat) :**

| Parent affiché | Élément sélectionné |
|---|---|
| *(vide)* | Inventaire |
| Inventaire | Appartement |
| Appartement | Chambre → Cuisine → Balcon (parent stable) |
| Inventaire | Garage |
| Garage | Voiture |
| puis remontée inverse | même cohérence |

Les injections ADB ne pilotent pas de façon fiable le `ListWheel` imbriqué dans le `ScrollView` de fiche (compétition gestuelle / panneau système) — d’où la validation visuelle du parcours frères / branches laissée à la réception physique.

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/inventory_parent_field.dart` | Roulette 2 lignes + parent contextuel |
| `pubspec.yaml` | `2.0.0+6144` |
| `docs/invetory-v4.md` | Pointeur |

---

## 6. Acquis préservés / limites

**Préservés :** graphisme V4-14 ; compteurs V4-12 ; V4-11…V4-13 ; roulettes non positionnelles ; arbres principaux ; création d’emplacement ; sélection de position.

**Limites :** captures automatisées du parcours frères non obtenues (gestes ADB vs ListWheel imbriqué) — logique parentale déterministe dans `_directParentOf` + `KeyedSubtree` ; réception physique pour le scénario frères / branches / sens inverse.

---

## 7. Verdict

### **CONTEXTE PARENTAL STABLE — DEUX LIGNES SANS PEEK — INSTALLÉ 8144 — RÉCEPTION TACTILE NON CONFORME**

Réception utilisateur : la roulette de position **ne répondait pas** aux gestes tactiles (sélection / parcours hiérarchique impossibles). Cause et correctif : **V4-14-C2** (`2.0.0+6146`).

**Arrêt du mandat C1** — correctif tactile engagé sous C2.
