# V5-CONS-05 — Identité graphique ScoopInventoryBox

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | Refonte de l’identité graphique et animation ScoopInventoryBox |
| **Identifiant de registre** | **V5-CONS-05** (aucun numéro CONS dans le mandat ; V5-CONS-01 à V5-CONS-04 déjà attribués) |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-04 non commités ; appareil `versionCode` 14222, non retouché |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. Aucune compilation, aucune installation |
| **Verdict** | **Identité et animation implémentées — non observées sur appareil** |

## 1. Besoin

Remplacer les cadres imbriqués par un cube isométrique lumineux dans un viseur à quatre coins, avec une animation de chargement originale, sans perdre l’adaptation chromatique de CONS-04 ni retarder l’ouverture.

## 2. État antérieur

CONS-04 avait aligné splash, lanceur et chargement sur l’harmonie, en conservant la géométrie des cadres imbriqués (`assets/brand/splash_logo_frames.png` / `splash_logo_core.png`). Le chargement Flutter affichait ce logo et un indicateur circulaire.

## 3. Références

CHR-05, DEM-01, `RET-53`. Mécanismes chromatiques CONS-04 réutilisés. Nouvelle entrée CHR-07 ; `RET-54`.

## 4. Décisions

- Pose finale unique : cube rigide isométrique, quatre coins non rotatifs, cube ≈ 2/3 de la largeur du cadre.
- Traits `onDominant`, halo `selectionAccent`.
- Splash, lanceur et notification : pose finale statique.
- Animation seulement sur le chargement Flutter réel.
- Réduction système des animations → pose finale.
- Pas d’attente de fin d’animation, pas de répétition, pas de délai artificiel.
- Définition identifiable dans `scoop_inventory_box.dart`. Rasters Android régénérés par `tool/export_scoop_inventory_box_rasters.dart` à partir du même peintre.

Plan cartésien (origine = pose finale, `+X` droite, `+Y` haut), unités proportionnelles :

| Progression | X | Y |
|---|---:|---:|
| Entrée | 4 | −8 |
| Montée | 4 | 0 |
| Sommet | −3 | 4 |
| Retour | 2 | 2 |
| Stabilisation | 0 | 0 |

Spline cubique continue, vitesse `easeInOutCubic`. Rotation Y (2,35 tours amortis), tangage / roulis / turbulence amortis, coins en translation seulement. Durée 1 600 ms.

## 5. Réalisations

- `scoop_inventory_box.dart` : géométrie, mouvement, peintre.
- `InventoryLaunchMark` : pose finale ou animation.
- Chargement : animation, sans indicateur circulaire, sans conditionner `_launchDone`.
- 21 splash, lanceur adaptatif / mipmaps / monochrome régénérés.
- Anciens PNG de cadres retirés.

Préservé : miroir d’harmonie, 21 thèmes, persistance du splash, profils, travaux V5 en cours.

Réutilisé : `InventoryLaunchMark`, chrome CONS-04. Créé : peintre et spécification ScoopInventoryBox. Adapté : chargement, rasters Android.

## 6. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | 52 réussis | Testé |
| `flutter test test/app/profiles_test.dart` | 9 réussis | Testé |
| `flutter analyze` des fichiers Dart touchés | Aucun signalement | Analyse ciblée |
| Compilation, installation, cold start Motorola | Non faits (mandat) | Non observé |

Les tests établissent trajectoire, amortissement, réduction d’animations, interruption et ressources. Ils ne montrent pas le rendu sur l’appareil.

## 7. Limites

- Splash natif : pose finale. Au passage Flutter, l’animation commence en bas ; la continuité conservée est chromatique.
- Animation non observée visuellement en exécution réelle.
- Lanceur non dynamique par harmonie (CHR-05).
- Premier splash avant persistance du thème : limite CONS-04 inchangée.

## 8. Références actualisées

CHR-05, CHR-07, DEM-01, `RET-53`/`RET-54`, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`.

## 9. Arrêt

Pas de compilation, pas d’installation, pas de commit, pas de push. Qualification physique à la livraison cumulative.
