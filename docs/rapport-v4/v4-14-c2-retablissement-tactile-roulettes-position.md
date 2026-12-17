# V4-14-C2 — Rétablissement du fonctionnement tactile des roulettes de position

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c2`  
**Base :** V4-14-C1 `2.0.0+6144` (réception tactile non conforme)  
**Livré / installé :** `2.0.0+6146` · Motorola arm64 **8146** (ADB USB)  
**APK :** `dist/android/inventory-v4-14-c2-tactile-roulettes-position-2.0.0+6146-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-14-c2/`  
**Références :** V4-14 ; V4-14-C1 ; V4-REF-01 ; roulettes compactes existantes

---

## 1. Cause démontrée de la régression

| Élément | V4-14 (tactile OK) | V4-14-C1 (régression) |
|---|---|---|
| Surface visuelle | 2 × 34 dp | 2 × 34 dp |
| Zone **scrollable** ListWheel | **68 dp** (`viewportHeight = 2 × itemExtent`) | **34 dp** (`viewportHeight = itemExtent`) |
| Ligne haute | Peek précédent (même roue) | Parent contextuel **hors** ListWheel (`Column`) |

**Cause réelle :** C1 a séparé le contexte parental en ligne statique et réduit le `ListWheel` à une seule ligne. Or toutes les roulettes compactes fonctionnelles d’Inventory conservent un viewport ≈ **2 × `itemExtent`** (fiche 48/24, quick-add arbre 34/17, rappels 34/17, V4-14 position 68/34). La moitié supérieure de la carte absorbait les gestes sans défiler ; la cible tactile restante (34 dp) perdait la compétition gestuelle face au `ScrollView` de fiche.

Les échecs d’injection ADB constatés dans C1 étaient un **symptôme** de cette géométrie, non une explication autonome du dysfonctionnement physique.

---

## 2. Correction réalisée

1. **Rétablir la géométrie ListWheel 2×** : viewport calculé pour placer le centre de sélection sur la **ligne basse** (`selectedCenterY = surface − extent/2`, `wheelViewport = 2 × selectedCenterY`), tout en conservant la surface visible à **68 dp**.
2. **Overlay parental** (`IgnorePointer` + fond carte) sur la ligne haute : contexte stable C1, sans second sélecteur ; masque la bande de l’élément précédent.
3. **`maskTopPeek: false`** sur cette roulette uniquement : le `ShaderMask` historique (peek) ne doit pas masquer la moitié supérieure de la sélection une fois le centre aligné en bas.
4. Surface de sélection **non agrandie** ; pas de mécanisme de sélection parallèle.

---

## 3. Mécanismes réutilisés / prolongés

- `InventoryCompactRoulette` (physique `FixedExtentScrollPhysics`, `NotificationListener` local, restauration `touchSlop` si `showChrome: false`) — même moteur que valorisation, rappels, quick-add.
- Nouveau paramètre optionnel `maskTopPeek` (**défaut `true`**) : non-régression des autres usages.
- `_directParentOf` + `KeyedSubtree(ctx-…)` : inchangés (stabilité parentale C1).
- `TreeTrailingButton` / traits / compteurs / `+` : inchangés.

---

## 4. Preuves

| Preuve | Niveau | Résultat |
|---|---|---|
| `flutter analyze` (roulette + parent + valuation + durée rappel) | compilé / analysé | OK |
| `adb install -r` | installé | **Success** · `versionCode=8146` |
| a11y fiche (ouverture) | observé | `ScrollView` Position **`[42,497]–[678,616]`** ≈ **2 lignes** (contre ≈ 1 ligne en C1 : `[557]–[616]`) |
| Visuel racine | observé | `_v4-14-c2/01-racine.png` — ligne haute vide, Inventaire + `+`, pas de peek |
| Défilement / sélection au doigt | — | **Réception physique restante** (injections ADB non concluantes sur ListWheel imbriqué) |
| Autres roulettes | déduit + analyze | API inchangée (`maskTopPeek` défaut) ; pas de modification des call sites financiers / sentimentaux / rappels |

### Exercé vs déduit

| Comportement | Statut |
|---|---|
| Présentation 2 lignes / racine vide | **Exercé** (capture + a11y) |
| Extension de la zone scrollable a11y à 2 lignes | **Exercé** |
| Défilement bidirectionnel, frères, branches, parent stable | **À réceptionner** au doigt |
| `+` création d’emplacement | Préservé dans le code ; **à reconfirmer** au doigt |
| Roulettes non positionnelles | **Non rejouées** sur appareil dans ce mandat — non-régression par défaut API |

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/inventory_parent_field.dart` | Stack : ListWheel pleine géométrie + overlay parental |
| `lib/app/inventory_compact_roulette.dart` | Paramètre `maskTopPeek` |
| `pubspec.yaml` | `2.0.0+6146` |
| `docs/rapport-v4/v4-14-c1-….md` | Statut réception mis à jour |
| `docs/invetory-v4.md` | Pointeur |

---

## 6. Acquis / limites

**Préservés :** orientations visuelles C1 ; graphisme V4-14 ; V4-RAP-01 / C1 (code parallèle) ; roulettes non positionnelles non modifiées.

**Limites :** le fonctionnement tactile **effectif** au doigt n’est pas démontré par ADB dans ce livrable ; la correction cible la cause géométrique démontrée. Réception utilisateur requise pour clôturer le parcours frères / branches / fiche.

---

## 7. Verdict

### **INSTALLÉ 8146 — RÉCEPTION TACTILE NON CONFORME (2ᵉ)**

La correction géométrique C2 n’a pas rétabli le toucher en réception utilisateur. Cause réelle et correctif : **V4-14-C3** (`2.0.0+6148`) — InkWell/`TreeTrailingButton` dans les children du ListWheel.

**Arrêt du mandat C2** — poursuite sous C3.
