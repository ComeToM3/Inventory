# V5-CONS-09 — Présentation matricielle des harmonies chromatiques

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | Inventory V5 — Présentation matricielle des harmonies chromatiques |
| **Identifiant de registre** | **V5-CONS-09** |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-08 non commités ; appareil `versionCode` 14234 |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug `versionCode` **14235** |
| **Verdict** | **Grille installée sur le Motorola — réception utilisateur en attente** |

## 1. Besoin

Densifier la page Apparence pour comparer et sélectionner rapidement les 21 harmonies, avec un défilement minimal et sans perte de lisibilité.

## 2. État antérieur

Liste verticale : une tuile par harmonie (bandeau `HarmonySwatches`, nom, coche). Familles, catalogue, `setHarmony`, persistance `appearance.harmony`, application immédiate et indépendance des profils déjà en place (PAR-01, CHR-01, SAU-03).

## 3. Décisions

- Cases carrées de dimension commune ; colonnes calculées sur la largeur utile (`minTile` 64, gouttière 6, 2 à 7 colonnes).
- Chaque case : mosaïque 2×2 des quatre couleurs déjà utilisées par `HarmonySwatches` ; bandeau de nom dans le chrome de **cette** harmonie.
- Noms : `maxLines` 2, retour à la ligne naturel ; les noms simples tiennent sur une ligne à la taille de case visée.
- Sélection : bordure d’épaisseur constante, coche discrète en overlay ; aucune variation de taille.
- `HarmonySwatches` conservé pour le résumé de l’accueil Paramètres.

## 4. Réalisations

- `lib/app/settings/appearance_settings_page.dart` : `HarmonyMatrixSpec`, grille par famille, `_HarmonySquareTile`.
- Sélection toujours `appearance.setHarmony` ; persistance Drift et miroir de démarrage inchangés.
- Tests : `test/app/appearance_settings_page_test.dart`.

## 5. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Tests ciblés grille, Paramètres, catalogue | 23 réussis | Testé |
| Analyse Dart des fichiers touchés | aucun constat | Analysé |
| `install -r` 14235 | `firstInstallTime` 2026-11-25 23:22:32 inchangé ; SHA-256 APK = installé | Installé |
| Observation grille sur appareil | non demandée à l’installation | Non observé |

Suite complète non relancée. Pas de réception utilisateur.

## 6. Acquis préservés

Familles, noms, ordre et palettes ; application immédiate ; clé `appearance.harmony` ; miroir de lancement ; indépendance des profils ; résumé chromatique de l’accueil Paramètres.

## 7. Limites

- Rendu physique et comparaison au doigt non observés après installation 14235.
- Noms longs : ellipsis seulement si deux lignes ne suffisent pas à la largeur de case.

## 8. Références actualisées

PAR-01, `RET-58`, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`.

## 9. Arrêt

Pas de commit, pas de push. Installé 14235 sur demande.
