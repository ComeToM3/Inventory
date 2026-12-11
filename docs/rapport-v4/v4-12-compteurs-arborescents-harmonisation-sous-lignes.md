# V4-12 — Compteurs arborescents et harmonisation des sous-lignes d’information

**Date :** 11 décembre 2026  
**Identifiant :** `v4-12`  
**Base :** V4-11-C2 `2.0.0+6137`  
**Livré / installé :** `2.0.0+6138` · Motorola arm64 **8138** (ADB USB)  
**APK :** `dist/android/inventory-v4-12-compteurs-sous-lignes-2.0.0+6138-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-12/`  
**Références :** V4-11 / C1 / C2 ; UX-ARB-02 ; consolidation V4

---

## 1. Comportements initiaux

| Exigence | Constat |
|---|---|
| Compteurs | Nombre d’enfants seulement en sous-ligne info (`contentCountLabel`), et seulement si les enfants étaient déjà chargés — absent du titre, absent si contenant jamais ouvert |
| Actions · sous-ligne | Feuilles d’action : appui moyen OK ; **branches** : pas de sous-ligne (refus explicite V4-05-C4) |
| Contenu info Biens | Répétait le **chemin** d’emplacement ; compteur aussi en sous-ligne ; photo miniature + docs + objectif déjà présents pour les biens |

---

## 2. Corrections

### 2.1 Compteurs d’enfants matériels directs

- Titre des emplacements / contenants : `Nom (N)` via `AppStrings.contentCount`, sans modifier le nom stocké.
- `N` = enfants matériels **directs** (cache `_children`), indépendamment de l’expansion ; `(0)` si vide.
- Exclut les Actions (non présentes dans `getChildren`).
- Préchargement sans déplier : `ensureDirectChildCounts` (Biens/Stock/À acheter) et `ensureDirectMaterialChildCounts` (Actions).
- Visible replié / déplié ; actualisé au rechargement parent après création / déplacement / retrait.
- Appliqué aux quatre espaces (branches + segments de chemin condensé Actions).

### 2.2 Sous-ligne Actions (branches)

- Même geste validé (appui moyen / `onMediumHold` + `TreeRowYAnchor`).
- Sous-ligne matériau via `InventoryInlineSheet` (pas de nouvelle grammaire).
- Feuilles d’action : inchangées (origine, notes, rappel).

### 2.3 Pertinence des infos complémentaires

- **Plus de chemin** en sous-ligne (déjà exprimé par l’arbre).
- Compteur retiré de la sous-ligne (désormais au titre).
- Biens : objectif (si défini, jamais « Aucun ») · icône image · icône document — conjointement si présents.
- Sous-ligne vide autorisée si aucune info.
- Autres espaces : total sous-arbre conservé pour les contenants ; pas de nouveaux champs.

---

## 3. Mécanismes réutilisés

`InventoryInlineSheet`, `TreeRowPressDetector` / medium press, `TreeRowYAnchor`, `TreeInteractionCoordinator`, `getChildren` / cache `_children`, `AppStrings.contentCount`, `nodeHasDocuments`.

---

## 4. Preuves

| Preuve | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| Tests Actions / tree | OK |
| Build APK `+6138` | OK |
| `adb install -r` | **Success** · `versionCode=8138` · `firstInstallTime` conservé |
| Captures 4 espaces | `_v4-12/01-biens.png` … `04-actions.png` |

**Observé sur appareil (Biens / Actions) :**  
`Inventaire (2)`, `Appartement (3)`, `Chambre (3)`, `Support De Guitare (1)`, `Cuisine (1)`, `Garage (1)` — compteurs sur titres, items sans compteur.  
Réception doigt : ouverture sous-ligne (objectif / image / doc ; branches Actions), contenants `(0)`, actualisation après mutation.

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/inventory_tree_controller.dart` | `directChildCount` / `ensureDirectChildCounts` |
| `lib/app/actions/actions_tree_controller.dart` | compteurs matériels |
| `lib/app/inventory_tree_screen.dart` | compteur au titre ; info sans chemin/compteur |
| `lib/app/actions/actions_tree_screen.dart` | compteurs + info branches |
| `lib/app/inventory_inline_sheet.dart` | sans chemin/compteur ; icônes image/doc ; objectif |
| `pubspec.yaml` | `2.0.0+6138` |
| `docs/invetory-v4.md` | pointeur |

---

## 6. Acquis préservés / limites

**Préservés :** V4-11 / C1 / C2 (états, compactage, ancrage, centrage initial) ; gestes ; traits ; densités ; objectifs / création Actions inchangés ; roulettes inchangées.

**Limites :** le compteur apparaît dès que le cache enfants est disponible (bref délai possible sur un contenant jamais chargé) ; sous-ligne structurelle Actions sans total $ (pas de cache totaux côté Actions).

---

## 7. Verdict

### **COMPTEURS ET SOUS-LIGNES LIVRÉS ET INSTALLÉS — RÉCEPTION UTILISATEUR**

**Arrêt** — pas de chantier suivant.
