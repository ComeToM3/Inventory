# V5-CONS-04 — Continuité chromatique au démarrage

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | CONS-01 — Continuité chromatique au démarrage |
| **Identifiant de registre** | **V5-CONS-04** (V5-CONS-01 à V5-CONS-03 déjà attribués) |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-03 non commités ; appareil `versionCode` 14222, non retouché |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. Aucune compilation, aucune installation |
| **Verdict** | **Continuité chromatique implémentée sous limites Android identifiées — non observée sur appareil** |

## 1. Besoin

Aligner le splash, le logo et le chargement sur l’harmonie du dernier profil actif, retirer l’identité pétrole résiduelle, et conserver la continuité jusqu’à l’interface principale, sans reconstruire le démarrage ni changer la géométrie du logo.

## 2. État antérieur

Le mécanisme UX-03-C4 peignait déjà le fond de splash et la fenêtre avec la dominante miroir. Trois ruptures demeuraient :

1. `splash_icon.png` était un carré opaque pétrole `#0B3D3A`, cadres `#D8EBE6`, cœur menthe `#76ADA4`. Le fond d’harmonie entourait encore l’ancienne identité.
2. Sur Android 12+, le splash système est dessiné **avant** `Activity.onCreate` à partir du thème du manifeste (`LaunchTheme` = Minéral). `setTheme` en `onCreate` arrive trop tard pour ce premier overlay.
3. `NormalTheme` réimposait le fond et les barres Minéral après le splash. Le chargement Flutter n’affichait pas le logo.

Le miroir `HarmonyLaunchCache` et les 21 `LaunchTheme` existaient. Le changement de profil synchronisait déjà le miroir via `AppearancePreferences.makeActive`.

## 3. Causes

| Incohérence | Cause |
|---|---|
| Logo hors harmonie | Raster unique, couleurs historiques, fond opaque |
| Fond de splash parfois Minéral | Splash système ancré au thème de lancement, non au `setTheme` tardif |
| Flash Minéral après le splash | `NormalTheme` fixé sur `splash_background` |
| Changement d’harmonie au lancement suivant | Miroir écrit, mais thème splash système non persisté |

## 4. Décisions

Réutiliser le miroir, les 21 thèmes et `MainActivity`. Recolorier le logo sans en changer la géométrie. Persister le thème splash Android 12+ pour le lancement suivant (`setSplashScreenTheme`). Faire porter au chargement Flutter le même logo.

Cadres = `onDominant` (blanc, ≥ 5,90 sur les 21 dominantes). Cœur = `selectionAccent` (≥ 3,46, seuil graphique 3,0). Lanceur : chrome Minéral fixe, plus de pétrole ; non dynamique par harmonie.

## 5. Réalisations

- 21 `splash_icon_<id>.png` + fonds `launch_background_<id>` ; thèmes v31 pointant chaque icône.
- Miroir enrichi (`dominantDeep`, déjà `onDominant` / `selectionAccent`).
- `MainActivity` : peinture fenêtre, persistance du thème splash, canal `…/launch`.
- `NormalTheme` transparent.
- Chargement Flutter : `InventoryLaunchMark` + indicateur `onDominant`.
- Lanceur adaptatif et mipmaps recolorés en Minéral.

Préservé : 21 palettes, géométrie du logo, miroir Drift → prefs, profils, travaux V5 en cours, rapidité (aucune temporisation).

## 6. Contraintes Android

| Adaptation | Faisable |
|---|---|
| Fond et logo d’harmonie dans les ressources de thème | Oui |
| Fenêtre Activity et phase Flutter | Oui |
| Thème splash du **prochain** cold start | Oui, API 31+ `setSplashScreenTheme` |
| Recolorier le splash système déjà affiché | Non |
| Icône de lanceur dynamique par harmonie | Non (CHR-05) |
| Premier cold start avant toute persistance | Repli manifeste Minéral |

`setTheme` en `onCreate` reste utile pour la fenêtre de **ce** lancement ; il ne remplace pas la persistance pour le splash système suivant.

## 7. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | 42 réussis | Testé |
| `flutter test test/app/profiles_test.dart` | 9 réussis | Testé |
| `flutter analyze` des fichiers Dart touchés | Aucun signalement | Analyse ciblée |
| Ressources 21 splash, absence pétrole/menthe, contrastes | Inclus dans appearance | Testé |
| Compilation, installation, cold start Motorola | Non faits (mandat) | Non observé |

## 8. Références actualisées

CHR-05, DEM-01, `RET-53`, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`.

## 9. Limites

Pas d’observation appareil. Premier lancement après installation de ce code : splash manifeste Minéral jusqu’à persistance. Variation OEM possible. Refonte graphique du logo : hors périmètre.

## 10. Arrêt

Pas de compilation, pas d’installation, pas de commit, pas de push. Qualification physique à la livraison cumulative.
