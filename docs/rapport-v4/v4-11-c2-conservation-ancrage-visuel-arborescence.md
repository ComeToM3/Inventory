# V4-11-C2 — Conservation de l’ancrage visuel lors des interactions arborescentes

**Date :** 11 décembre 2026  
**Identifiant :** `v4-11-c2`  
**Base :** V4-11-C1 `2.0.0+6136`  
**Livré / installé :** `2.0.0+6137` · Motorola arm64 **8137** (ADB USB)  
**APK :** `dist/android/inventory-v4-11-c2-ancrage-visuel-2.0.0+6137-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-11-c2/`  
**Références :** V4-11 ; V4-11-C1 ; V3-06-J ; UX §2 bis

---

## 1. Comportements constatés et causes

| Observation | Cause établie |
|---|---|
| Saut de l’élément manipulé à l’expand/repli (surtout Actions, arbres courts) | V4-11 : `TreeRestingAlign` **recentrait à chaque** changement de hauteur enfant lorsque `allowRecenter` |
| Actions : expand / révélation / décompactage chemin sans correction de scroll | `_runKeepingRowY` existait en Biens/Stock/À acheter, **absent** d’Actions |
| Recentage différé après interaction | Même recentrage systématique post-layout, indépendant de l’ancrage |

Le centrage **initial** (premier layout / changement de slot) restait pertinent ; le conflit était recentrage vs point d’interaction.

---

## 2. Corrections

### 2.1 Priorité ancrage sur recentrage (`TreeRestingAlign`)

Restauration de la politique V3-06-J : centrage seulement si `_childTop == null` ou `(slotChanged && allowRecenter)`.  
Les variations de hauteur de contenu **conservent** le top précédent (déploiement autour du point de consultation).  
IME / quick-add / info : `allowRecenter` faux → top tenu.

### 2.2 Ancrage Y commun (`TreeRowYAnchor`)

Extraction du mécanisme `_runKeepingRowY` / `_correctRowY` dans `lib/app/tree/tree_row_y_anchor.dart`.  
Mesure Y list-locale, correction `jumpTo` du delta après 1–2 frames.  
Résolution des clés `path-…` pour le décompactage de chaîne.

### 2.3 Branchement

| Espace | Usage |
|---|---|
| Biens / Stock / À acheter | Délègue à `TreeRowYAnchor` (expand, info, quick-add déjà couverts) |
| Actions | Expand / révélation Actions, info sous-ligne, reveal / clear path |

---

## 3. Mécanismes réutilisés

`TreeRestingAlign`, `TreeGeometryPolicy.holdTreeAnchor`, scroll `ClampingScrollPhysics`, clés de ligne existantes, politique V3-06-J.

---

## 4. Résultats observables / preuves

| Preuve | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| Tests controller / géométrie | OK |
| Build APK arm64 `+6137` | OK |
| `adb install -r` USB | **Success** · `versionCode=8137` · `firstInstallTime` 2026-11-25 conservé |
| Captures 4 espaces | `_v4-11-c2/01-biens.png` … `04-actions.png` |

À valider au doigt : expand/repli, révélation Actions, compactage/décompactage chemin, passage arbre court ↔ défilable, sans recentrage différé — l’élément manipulé reste sous le regard.

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/tree/tree_row_y_anchor.dart` | Créé |
| `lib/app/tree/tree_resting_align.dart` | Plus de recentrage sur croissance |
| `lib/app/tree/tree.dart` | Export |
| `lib/app/inventory_tree_screen.dart` | Délégation ancre |
| `lib/app/actions/actions_tree_screen.dart` | Ancre sur interactions |
| `pubspec.yaml` | `2.0.0+6137` |
| `docs/invetory-v4.md` | Pointeur |

---

## 6. Acquis préservés / limites

**Préservés :** V4-11 / C1 (états, Actions repliées, compactage local, déploiement progressif, centrage **initial**) ; gestes ; traits ; densités ; données utilisateur.

**Limites :** si la géométrie impose un clamp (contenu qui remplit le viewport), le déplacement est minimal via scroll ; pas d’indicateur décoratif d’ancrage.

---

## 7. Verdict

### **ANCRAGE VISUEL LIVRÉ ET INSTALLÉ — RÉCEPTION UTILISATEUR**

**Arrêt** — pas de chantier suivant.
