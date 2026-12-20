# V5-CONS-06 — Continuité visuelle du démarrage

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | ScoopInventoryBox — Continuité visuelle du démarrage |
| **Identifiant de registre** | **V5-CONS-06** |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-05 non commités ; appareil `versionCode` 14223 avant cette livraison |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug `versionCode` **14224** |
| **Verdict** | **Rupture corrigée sur appareil — splash natif sans logo final, première apparition Flutter** |

## 1. Besoin

La réception de 14223 montrait le logo final sur le splash, puis sa disparition et la reprise de ScoopInventoryBox depuis le bas. Obtenir une seule séquence, sans délai artificiel.

## 2. Séquence antérieure

1. Splash Android 12+ / `launch_background` : pose finale centrée.
2. Premier frame Flutter : animation à `(4, −8)`.

Cause : le splash natif ne peut pas jouer ScoopInventoryBox ; y placer la pose finale crée un second splash.

## 3. Décision

Réutiliser les thèmes, fonds d’harmonie et `InventoryLaunchMark`. Retirer le logo du splash natif. Conserver la pose finale sur le lanceur. Flutter reste le seul porteur du logo au démarrage, dès le début de trajectoire.

Android 12+ exige une icône de splash : raster transparent `splash_icon_blank`, fond d’icône = dominante, pour éviter le repli sur l’icône de lanceur.

Préservé : identité, trajectoire, rotation amortie, continuité chromatique, 1 600 ms, ouverture dès la fin du chargement réel.

## 4. Réalisations

- 44 `launch_background*.xml` : couleur seule.
- `values-v31` et `values-night-v31` : `@drawable/splash_icon_blank`.
- Tests de ressources actualisés.

## 5. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Tests ressources, marque, trajectoire | 14 réussis | Testé |
| `install -r` 14224 | `firstInstallTime` inchangé | Installé |
| Cold start Motorola | Splash sans logo ; chargement Flutter avec ScoopInventoryBox ; puis interface | Observé |

Séquence observée : fond d’harmonie vide → logo Flutter → Biens. Pas de pose finale native.

## 6. Limites Android

- Le splash système ne joue pas l’animation.
- Il reste affiché jusqu’au premier frame Flutter ; le fond d’harmonie peut donc précéder le logo.
- Premier démarrage avant persistance du thème : fond Minéral, toujours sans logo.
- Capture ADB trop lente pour figer chaque étape de la trajectoire ; le début hors centre n’a pas été isolé image par image.

## 7. Références actualisées

CHR-05, CHR-07, DEM-01, `RET-54`/`RET-55`, Annexe A, `docs/INDEX.md` §6.8, `docs/testing.md`, suivi V5, README `rapport-v5`.

## 8. Arrêt

Pas de commit, pas de push.
