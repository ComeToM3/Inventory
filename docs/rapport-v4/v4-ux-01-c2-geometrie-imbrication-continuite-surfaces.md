# V4-UX-01-C2 — Correction de la géométrie d'imbrication et de la continuité chromatique des surfaces

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-01-c2` (mandat reçu : **V4-UX-01-C2**)  
**Base :** `v4-ux-01` · `v4-ux-01-c1` · `TreeZoneSurfaceBody` / `TreeZoneLayout`  
**Version :** `2.0.0+6179` · APK arm64 **`versionCode=12179`**  
**APK :** `dist/android/inventory-v4-ux-01-c2-geometrie-surfaces-2.0.0+6179-arm64-debug.apk`  
**Install Moto :** **OK** — `ZT322P23HJ` · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 07:47:12`  
**Nature :** correction de géométrie / restitution des surfaces uniquement  

---

## 1. Causes identifiées

Trois causes cumulées après V4-UX-01-C1 :

1. **Surface maître peinte comme carte** : le span de nest 0 (Inventaire) était un `DecoratedBox` arrondi, centré dans le viewport. Les zones au-dessus / en dessous de l’arbre restaient au gris scaffold (`InventoryColors.surface` ≈ `#F7F8F8`), d’où l’aspect « carte flottante sur fond blanc ».
2. **Insets latéraux homogènes** : chaque zone enfant était uniquement insetée de `surfaceInsetPerNest` (4 dp) par niveau de nest. Les limites gauches ne suivaient pas `TreeHierarchy.indentForDepth`, ce qui produisait des bandeaux quasi pleine largeur empilés, sans territoire parental visible à gauche.
3. **Pas de profondeur dans le span Actions** : `_zoneSpansForActionsSlots` omettait `depth`, empêchant un alignement identique sur l’espace Actions.

Les traits, indentations de lignes, titres, palettes et gestes n’étaient pas en cause.

---

## 2. Corrections apportées

| Élément | Changement |
|---|---|
| `TreeZoneSpan` | Champ `depth` (profondeur du nœud définissant la zone) |
| `TreeZoneGeometry` | `leftForDepth` = pad ligne (4) + `TreeUnconsultedIndicator.slotWidth` (8) + `indentForDepth(depth)` ; peek trailing inchangé (4) |
| `TreeZoneSurfaceBody` | Nest 0 **sans** carte : les lignes maître reposent sur le fond viewport ; zones enfants peintes en `Stack` + `DecoratedBox` positionné (`left` = indent hiérarchique) |
| `InventoryTreeScreen` / `ActionsTreeScreen` | `ColoredBox(master)` enveloppe toute la zone liste (LayoutBuilder) ; centrage / `TreeRestingAlign` / padding / scroll **inchangés** |
| Actions spans | `depth: slot.depth` |
| Tests | Assertions `depth` + monotonicité de `leftForDepth` |

**Non modifié :** harmonies / palettes / titres / réglages / persistance / gradients (diag. 0→0,65→1) / rayon 12 / traits / icônes / compteurs / géométrie d’arbre / gestes / données.

---

## 3. Preuves visuelles Motorola (application installée 12179)

Annexes : `docs/rapport-v4/_v4-ux-01-c2/`

| Preuve | Fichier | Niveau |
|---|---|---|
| Avant (12178) — Biens, carte flottante sur `#F7F8F8`, bandeaux quasi pleine largeur | `avant-biens.png` | *observé* |
| Après (12179) — Biens, fond maître + imbrication indentée | `apres-biens.png` / `apres-biens-final.png` / `apres-biens-imbrique.png` | *observé* |
| Après — multi-niveaux + sœurs (Appartement / Stationnement ; Support / Bureau 1) | `apres-biens-imbrique.png` | *observé* |
| Après — repli Chambre (Support/Bureau absents ; surface Chambre réduite) | `apres-biens-repli-chambre.png` | *observé* |
| Après — réouverture Chambre | `apres-biens-ouverture-chambre.png` | *observé* |
| Après — repli Appartement | `apres-biens-repli-appartement.png` | *observé* |
| Après — Stock (fond maître plein) | `apres-stock.png` | *observé* |
| Après — À acheter (fond maître plein) | `apres-acheter.png` | *observé* |
| Après — Actions (fond maître + zones indentées) | `apres-actions.png` | *observé* |

### 3.1 Mesures pixel (preuve instrumentale, même captures)

Échantillons RGB centre / bande contenu (720×1612) :

| État | Fond hors arbre | Ratio quasi-blanc (`>245`) contenu |
|---|---|---|
| Avant Biens | `(247, 248, 248)` scaffold | **0,609** |
| Après Biens | `(218, 221, 220)` ≈ master Minéral clarifié | **0,018** |
| Après Stock / À acheter / Actions | `(218, 221, 220)` continu | **0,000** |

Alignement latéral Biens après (premier changement significatif depuis x=8) :

- Lignes « Inventaire » / ancres : transition ≈ **x=39**
- Branches profondeur 1 (Appartement, Stationnement) : ≈ **x=63**
- Niveaux plus profonds : transitions supplémentaires vers la droite (ex. ≈67–73)

Avant : transition unique ≈ **x=14** (padding) puis bandeaux partageant la même limite gauche.

Écarts de hauteur utile (proxy non-master @ x=200, bande 450–1100) :

| Capture | Lignes non-master | Lecture |
|---|---|---|
| Ouverture Chambre | 413 | branche ouverte |
| Repli Chambre | 273 | descendants masqués, surface raccourcie |
| Repli Appartement | 203 | sous-arbre Appartement replié |

---

## 4. Restitution attendue — contrôle

| Critère | Résultat | Niveau |
|---|---|---|
| Fond intégral = couleur maître | Oui (4 espaces) | *observé* |
| Limites latérales = indentation réelle | Oui (mesures x croissantes avec profondeur) | *observé* |
| Parent visible à gauche des enfants | Oui (bande master / parent entre insets) | *observé* |
| Branches sœurs distinctes | Oui (Appartement ≠ Stationnement ; Support ≠ Bureau 1) | *observé* |
| Gradients continus + arrondis de territoire | Conservés (même décoration, bornes géométriques seules changées) | *implémenté* + *observé* |
| Ouverture / repli actualisent les surfaces | Oui (captures + proxy hauteur) | *observé* |
| Géométrie arbre / traits / icônes | Inchangés (aucune modif. `TreeHierarchy` paint / leading) | *implémenté* ; traits *observés* sur captures |
| Centrage / ancrage / défilement | Préservés (`TreeRestingAlign`, padding, physics) | *implémenté* |

---

## 5. Compilation, installation, données

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter analyze` (fichiers touchés) | No issues | *compilé* |
| `flutter test test/app/appearance/tree_zone_layout_test.dart` | OK | *testé* |
| `flutter build apk --debug --target-platform android-arm64 --build-number=12179` | OK | *compilé* |
| Identité APK | `io.github.cometom3.inventory` · `versionCode=12179` · `versionName=2.0.0` | *vérifié* |
| `adb_inventory.py install` | Success | *installé* |
| `firstInstallTime` | `2026-11-25 23:22:32` (inchangé) | *observé* |
| Arbre Biens post-install (Appartement / Chambre / Support / Bureau / Stationnement / Jeep) | Présent | *observé* → données préservées |

---

## 6. Limites

- La capture `apres-biens.png` initiale comporte une **notification système** (« Travail ») en haut d’écran ; les captures suivantes (`apres-biens-final`, repli, espaces) sont nettes. Les mesures de fond portent sur la zone contenu sous la barre d’app.
- Les dumps `uiautomator` n’exposent pas les textes de lignes d’arbre (accessibilité) ; les gestes de repli ont été faits par coordonnées estimées puis confirmés par différence de captures.
- Harmonies autres que Minéral : non re-capturées systématiquement ; mécanisme partagé, palettes inchangées.
- Le peek trailing reste 4 dp (parent visible surtout à gauche, conformément au mandat).

---

## 7. Verdict

**Objectif satisfait** sur l’application **installée** (`12179`) dans le périmètre vérifié :

- Causes de géométrie (carte maître + insets de nest) **identifiées et corrigées**.
- Fond maître **observé** sur les quatre espaces.
- Imbrication latérale alignée sur l’indentation **observée** (mesures + captures multi-niveaux / sœurs).
- Continuité à l’ouverture / repli **observée**.
- Traits, géométrie d’arbre, données et contrats chromatiques **préservés** (*implémenté* + *observé* pour les éléments visibles).

Aucun chantier supplémentaire engagé.

**Arrêt** après installation et livraison du présent rapport.
