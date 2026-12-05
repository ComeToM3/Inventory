# V3-05-A-C1 — Conservation des objectifs et neutralisation du correctif historique

**Date :** 27 novembre 2026  
**Verdict :** CONSERVATION DES OBJECTIFS VALIDÉE — CORRECTIF UX-ARB-02 RETIRÉ

## 1. Cause exacte

Le mécanisme `repairAccidentalSellObjectivesOnce` (UX-ARB-02, nov. 2026) réinitialisait **tous** les biens `goods` avec `objective = 'sell'` vers `'none'`.

| Élément | Détail |
|---|---|
| Origine | UX-ARB-02 : défaut « Aucun », correction ponctuelle de `sell` accidentels (taps qty confondus avec objectif) |
| Déclenchement | Appelé depuis `_ensurePermanentRoot(InventorySpace.goods)` à chaque accès à la racine Biens |
| Mémorisation | Préférence `app_preferences.ux_arb_02_objective_none_repair = '1'` après la première exécution |
| Effet | `UPDATE nodes SET objective='none' WHERE space='goods' AND objective='sell'` puis pose du drapeau |

Ce n’est **pas** un défaut du codec ni de la restauration. Le seed SQL de V3-05-A avait bien des `sell` ; le premier démarrage de l’app les a effacés **avant** l’export, d’où une sauvegarde de référence sans `sell`.

## 2. Conditions de reproduction

Reproductible lorsque la préférence n’est pas encore à `'1'` et que des `sell` existent :

1. Base sans la clé (install vierge, seed SQL, ou archive ancienne sans cette préférence).
2. Premier parcours Biens → `_ensurePermanentRoot(goods)` → réparation.
3. Tous les `sell` légitimes deviennent `none`.

Non reproductible (avant correction) si la préférence était déjà `'1'` : les `sell` choisis ensuite via l’UI restaient stables sur le même appareil.

## 3. Risques pour les objectifs légitimes

| Scénario | Risque avant correction |
|---|---|
| Utilisateur pose Vendre après le one-shot | Faible (drapeau déjà posé) |
| Seed / import SQL avec `sell` | **Élevé** — effacé au premier démarrage |
| Restauration d’une archive contenant `sell` **sans** la préférence | **Élevé** — effacé au prochain accès Biens |
| Install vierge + restauration d’une archive avec `sell` + préférence `'1'` | Conservé (préférence restaurée) |

Le correctif historique pouvait donc encore détruire des objectifs Vendre volontaires après restauration d’archives anciennes ou de données préparées hors UI. Utilité UX-ARB-02 : **terminée**.

## 4. Correction

Retrait propre, sans migration ni reset massif :

- Suppression de `repairAccidentalSellObjectivesOnce` et de `objectiveNoneRepairKey` dans `inventory_database.dart`.
- Suppression de l’appel dans `inventory_engine.dart` (`_ensurePermanentRoot`).
- Aucun changement de schéma SQLite, de format `.invbackup`, ni d’objectifs existants.
- La clé orpheline éventuellement présente dans `app_preferences` est laissée telle quelle (inoffensive).

## 5. Conservation observée des quatre objectifs

Biens créés via l’UI (`Ajouter dans Inventaire`), objectifs fixés par balayage latéral (mécanisme normal V3-03-B) :

| Bien | Objectif UI | Valeur stockée |
|---|---|---|
| `Obj-Aucun` | Aucun | `none` |
| `Obj-Vendre` | Vendre | `sell` |
| `Obj-Donner` | Donner | `donate` |
| `Obj-Repar` | Réparer | `repair` |

## 6. Redémarrages et restaurations

Build **2.0.0+4057** sur AVD `Inventory_Moto_G24_API34`.

| Étape | Résultat |
|---|---|
| Fermeture / réouverture | Les 4 objectifs inchangés ; `sell` reste `sell` |
| `force-stop` + redémarrage | Idem |
| Export SAF réel | `inventory-v305a-c1-objectives.invbackup` (distinct de la référence V3-05-A) |
| Mutation `Obj-Vendre` → Aucun puis restauration-remplacement | `sell` rétabli |
| Désinstall / réinstall vierge + restauration | Les 4 objectifs OK |
| `force-stop` après restauration vierge | `sell` toujours présent |

Sauvegarde V3-05-A **non écrasée** (`reference-inventory.invbackup`, SHA `ffa6180e…238c`, 30041 o).

## 7. Fichiers modifiés

- `lib/core/database/inventory_database.dart`
- `lib/core/domain/inventory_engine.dart`
- `pubspec.yaml` → `2.0.0+4057`
- Artefact : `dist/android/Inventory-v3-05a-c1-debug-x64.apk`
- Preuves : `dist/android/v3-05a-c1/`

## 8. Version installée

| | |
|---|---|
| `versionName` | 2.0.0 |
| `versionCode` | **4057** |
| APK | `dist/android/Inventory-v3-05a-c1-debug-x64.apk` |
| Export C1 | `/sdcard/Download/inventory-v305a-c1-objectives.invbackup` |
| Taille / SHA-256 | 33163 o / `e149116bb56526d1c30df87d0d8d7fec1fdd72b91ac6cb700406894feae7dc52` |
| Format / données | 2 / 4 |

## 9. Réserves restantes

- Réception physique Motorola non faite (hors mandat).
- La clé `ux_arb_02_objective_none_repair` peut encore figurer dans d’anciennes bases/sauvegardes ; elle n’a plus d’effet.
- Validations ergonomiques V3-03 toujours en attente (hors mandat).

## 10. Verdict

**CONSERVATION DES OBJECTIFS VALIDÉE — CORRECTIF UX-ARB-02 RETIRÉ**

Inventory **2.0.0+4057** ouvert sur l’émulateur avec l’inventaire restauré (objectifs Aucun / Vendre / Donner / Réparer conservés).
