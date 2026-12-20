# V5-CONS-09-C1 — Correction graphique des cases d’harmonie

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | Présentation matricielle des harmonies — Correction graphique |
| **Identifiant de registre** | **V5-CONS-09-C1** |
| **Date** | 20 décembre 2026 |
| **Base** | V5-CONS-09 installé en `versionCode` 14235 |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug `versionCode` **14236** |
| **Verdict** | **Composition corrigée, installée et observée sur le Motorola — réception utilisateur en attente** |

## 1. Besoin

Remplacer la mosaïque 2×2 et le bandeau de nom par une case homogène : fond dominant, trois cercles, nom contrasté, sélection discrète. Quatre colonnes sur l’appareil de référence. Noms simples sur une ligne ; noms composés jusqu’à deux lignes complètes, sans mot coupé ni troncature.

## 2. État antérieur

CONS-09 : cases carrées, mosaïque des quatre couleurs de `HarmonySwatches`, bandeau `neutralSurface`, `minTile` 64 (jusqu’à cinq colonnes sur le Motorola), ellipsis possible.

## 3. Décisions

- Fond = `HarmonyChromePalettes.dominant` ; nom = `onDominant`.
- Cercles = surfaces catalogue `master`, `materialContext`, `materialContainer`, avec un liseré `onDominant` pour rester visibles sur les dominantes sombres.
- `minTile` 76, gouttière 8 : quatre colonnes sur la largeur utile de référence (~363 dp).
- Graisse du nom constante ; sélection = bordure + coche en overlay.
- `HarmonySwatches` du résumé Paramètres inchangé. `setHarmony` inchangé.

## 4. Réalisations

`lib/app/settings/appearance_settings_page.dart` ; tests `test/app/appearance_settings_page_test.dart`.

## 5. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Tests ciblés grille | 7 réussis | Testé |
| Analyse Dart | aucun constat | Analysé |
| `install -r` 14236 | `firstInstallTime` 2026-11-25 23:22:32 inchangé | Installé |
| Grille Apparence, Motorola 720×1612 | 4 colonnes ; 21 noms complets ; cases ≈ 149×148 px ; Nocturne sélectionnée, coche et bordure sans décalage ; Pigments naturels / Encre et papier / Forêt nocturne sur deux lignes entières ; Midnight Jazz et Rose poudré tiennent sur une ligne | Observé |

Harmonie active inchangée (Nocturne). Suite complète non relancée. Pas de réception utilisateur.

## 6. Observation chromatique

Les fonds dominants distinguent nettement les 21 harmonies. Les trois cercles des harmonies claires reprennent des surfaces claires du catalogue, donc proches entre elles ; ceux des nocturnes sont plus sombres, le liseré les détache du fond.

## 7. Limites

- Velours demande un léger défilement pour être entièrement visible.
- Réception esthétique non déclarée.

## 8. Références actualisées

PAR-01, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`. CONS-09 non réécrit.

## 9. Arrêt

Pas de commit, pas de push.
