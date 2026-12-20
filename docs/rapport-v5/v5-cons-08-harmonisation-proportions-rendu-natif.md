# V5-CONS-08 — Harmonisation des proportions et du rendu natif

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | ScoopInventoryBox — Harmonisation des proportions et du rendu natif |
| **Identifiant de registre** | **V5-CONS-08** |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-07 non commités ; appareil `versionCode` 14230 avant cette livraison |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug `versionCode` **14234** |
| **Verdict** | **Proportions livrées et installées — cold start 14234 non observé : appareil en veille, premier plan Inventory non rétabli** |

## 1. Besoin

Aligner splash Android, chargement Flutter et icône de lanceur : coins du viseur et halo non tronqués, taille plus sobre, barres chromatiques, lanceur moins saturé. Démarrage statique continu, sans animation ni délai.

## 2. État antérieur

CONS-07 : pose finale dès le splash, canevas 288 dp, marge raster 16 %. Le viseur dépassait le cercle utile 192 dp du splash Android 12+ ; coins arrondis. Entre splash et Flutter, la fenêtre était repeinte en dominante seule.

## 3. Décisions

- Canevas de démarrage 288 dp conservé. Marge 29,2 % : identité ≈ 120 dp, coins et halo dans le cercle 192 dp. Raster splash **288 px non qualifié par densité** : les PNG `drawable-*dpi` n’étaient pas dessinés par le splash système sur le Motorola.
- Fenêtre Activity : `launch_background_<id>` (dominante + logo), plus un aplat sans logo.
- Barres : statut `dominantDeep`, navigation dominante.
- Lanceur : occupation réduite d’environ 20 % (`launcherPad` 0,276, `mipmapPad` 0,196). Géométrie interne, adaptive et monochrome conservés.

## 4. Réalisations

- `ScoopInventoryBoxSpec.launchCanvasPad` ; rasters `tool/export_scoop_inventory_box_rasters.dart`.
- `MainActivity.applyCachedLaunchChrome` ; `HarmonyLaunchCache.launchBackgroundRes`.
- 21 `splash_<id>_deep` ; thèmes statut deep.
- Flutter : même canevas et même marge ; centrage écran physique inchangé.

## 5. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Tests ressources, marque, géométrie, cache | 13 réussis (passe finale ciblée : 10) | Testé |
| Analyse Dart touchée | aucun constat | Analysé |
| `install -r` 14234 | `firstInstallTime` 2026-11-25 23:22:32 inchangé | Installé |
| Cold start 14231 (raster 576 px non qualifié, marge 29,2 %) | Splash : logo 198×198 px, centre 359,5 / 805,5, coins en L intacts ; puis frames sans logo ; Flutter même taille et centre | Observé, livraison intermédiaire |
| Chargement Flutter 14233 | Logo 198×198, centre 360 / 805, coins intacts, statut deep | Observé |
| Cold start 14234 | Non capturé : après installation, appareil `Dozing`, focus `NotificationShade` ; `ensure` n’a pas rétabli Inventory | Bloqué |
| Lanceur | Mesure raster : foreground ≈ 47 % du canevas 432 px ; mipmap ≈ 62,5 %. Écran d’accueil non ouvert (`KEYCODE_HOME` interdit) | Raster seulement |

Suite complète non relancée. Pas de réception utilisateur.

## 6. Limites

- Continuité splash → Flutter de **14234** non observée.
- Raster splash 288 px : netteté inférieure à un jeu densités, retenu pour l’affichage réel du splash sur l’appareil de référence.
- Premier démarrage avant persistance du thème : repli Minéral.
- Lanceur non vu sur l’accueil.

## 7. Références actualisées

CHR-05, CHR-07, DEM-01, `RET-57`, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`.

## 8. Arrêt

Pas de commit, pas de push. Reprendre la qualification 14234 dès qu’Inventory peut être ramené au premier plan sans manipuler une autre surface.
