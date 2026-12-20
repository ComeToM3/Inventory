# V5-CONS-07 — Simplification du démarrage

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | ScoopInventoryBox — Simplification du démarrage |
| **Identifiant de registre** | **V5-CONS-07** |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-06 non commités ; appareil `versionCode` 14224 avant cette livraison |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug `versionCode` **14230** |
| **Verdict** | **Démarrage statique livré — pose finale dès le splash natif, sans animation** |

## 1. Besoin

Abandonner l’animation ScoopInventoryBox au démarrage. Afficher la pose finale dès le splash natif, en continuité avec le chargement Flutter.

## 2. État antérieur

CONS-06 : splash natif sans logo ; Flutter animait ScoopInventoryBox. Deux présentations successives, dont une animée.

## 3. Décision

Pose finale statique sur splash natif, fenêtre Activity et chargement Flutter. Lanceur inchangé. Trajectoire cartésienne et mouvement conservés ici comme référence, non exécutés.

Référence de mouvement (non normative au démarrage) : origine = pose finale ; `+X` droite ; `+Y` haut. Points `(4, −8)`, `(4, 0)`, `(−3, 4)`, `(2, 2)`, `(0, 0)`. Durée de référence 1 600 ms.

## 4. Réalisations

- Splash : 21 `splash_icon_<id>` rétablis ; `launch_background*` centrés, canevas 288 dp ; icône système = même raster. `splash_icon_blank` retiré.
- Flutter : `InventoryLaunchMark` statique, canevas 288 dp, marge 16 %. Alignement vertical sur l’écran physique.
- Retirés : contrôleur d’animation, `ScoopInventoryBoxMotion`, trajectoire runtime, indicateur de démarrage.
- Conservés : peintre de pose finale, rasters lanceur, adaptation chromatique.

## 5. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Tests ressources, marque, géométrie, cache | 12 réussis | Testé |
| Analyse des fichiers Dart touchés | aucun constat | Analysé |
| `install -r` 14230 | `firstInstallTime` 2026-11-25 23:22:32 inchangé | Installé |
| Cold start Motorola | Splash : logo centré. Chargement Flutter : même centre (805 / 805,5 px), taille 319 / 324 px. Puis Biens | Observé |

Suite complète non relancée. Pas de réception utilisateur.

## 6. Limites

- Le splash Android 12+ masque l’icône : coins du viseur plus arrondis que le rendu Flutter.
- Premier démarrage avant persistance du thème : repli Minéral.
- Indicateur de chargement de l’arbre Biens après apparition de l’interface : hors splash.

## 7. Références actualisées

CHR-05, CHR-07, DEM-01, `RET-55`/`RET-56`, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`.

## 8. Arrêt

Pas de commit, pas de push.
