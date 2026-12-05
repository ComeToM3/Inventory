# V3-06 — Ajustement ciblé des ramifications et de la densité visuelle

**Date :** 29 novembre 2026  
**Base :** `2.0.0+4060` (V3-06-B)  
**Version installée :** `2.0.0+4063` (`versionCode` 6063)  
**Appareil :** Motorola Moto G24 Power `ZT322P23HJ`  
**Verdict :** AJUSTEMENT LIVRÉ — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Acquis historiques consultés et sources

| Acquis | Source | Conséquence pour ce mandat |
|---|---|---|
| Racine permanente `Inventaire` | UX-ARB-01 ; V3-06-B | Conservée, non modifiée |
| Ouverture / fermeture par appui simple | V3-03-A-C2 | Conservée après suppression des chevrons |
| Création rapide / triple appui | V3-03-A-C2 ; V3-05-A-C2 ; V3-06-A | Inchangée |
| Boutons `+` contextuels | UX-ARB-01 | Conservés |
| Indentation plafonnée | DEV-33 / arbre V2 ; V3-06-A | Plafond conservé, valeur adaptée à l’axe icône |
| Densité de ligne historique | padding `vertical: 6` + icône 22 | Restaurée en retirant la hauteur forcée 40 |
| Non-régression V3-06-B | rapport V3-06-B | Arbre visible, pas de masquage Opacity |

## 2. Modifications effectuées

Fichier unique : `lib/app/inventory_tree_screen.dart`

1. **Ramifications icône → icône**
   - axe vertical aligné sur le centre de l’icône parente (`_iconCenterX`) ;
   - coude horizontal arrêté avant le bord de l’icône enfant (`_branchToIconGap`) ;
   - tige descendante depuis le **bas** de l’icône du parent ouvert vers les enfants visibles ;
   - interruption au dernier enfant via `continuesBelow`.

2. **Densité verticale**
   - retrait de la hauteur forcée `40` introduite avec la gouttière V3-06-A/B ;
   - la zone leading reprend la hauteur naturelle de la ligne ;
   - padding historique `vertical: 6` conservé.

3. **Suppression des chevrons**
   - retrait de la colonne `IconButton` / `36 dp` ;
   - largeur récupérée dans `_hierarchyWidthForDepth` ;
   - ouverture / fermeture toujours via l’appui simple de ligne (V3-03-A-C2).

`pubspec.yaml` → `2.0.0+4063`.

## 3. Origine de l’espacement supplémentaire

Cause confirmée par comparaison de code avec la version antérieure :

- V3-06-A/B avait imposé `SizedBox(..., height: 40)` sur la gouttière hiérarchique pour loger le chevron ;
- toutes les lignes, y compris sans chevron utile, prenaient donc au minimum ~40 dp de leading ;
- avant cela, la hauteur suivait surtout l’icône 22 + le padding 6.

Correction : suppression de cette hauteur forcée.

## 4. Dimensions avant / après

| Élément | Avant (4060) | Après (4063) |
|---|---:|---:|
| Colonne chevron | `36 dp` | `0` (supprimée) |
| Indentation / niveau | `6.5 dp` | `18 dp` (nécessaire à l’axe icône) |
| Indentation max | `42 dp` | `54 dp` |
| Gap icône → texte | `8 dp` | `8 dp` |
| Hauteur forcée leading | `40 dp` | aucune |
| Icône | `22 dp` | `22 dp` |
| Padding ligne vertical | `6 dp` | `6 dp` |
| Épaisseur traits | `1 dp` | `1 dp` |
| Gap trait → icône | n/a | `2 dp` |

Gain horizontal net côté chevron : **+36 dp** récupérés.  
L’indentation par niveau augmente pour permettre un coude réel icône → icône après retrait du chevron.

## 5. Captures comparatives disponibles

- Avant (chevrons encore présents) : `dist/android/v3-06c-before.png`
- Après : `dist/android/v3-06c-after.png`
- Stock : `dist/android/v3-06c-stock.png`

## 6. Vérifications de non-régression effectuées

| Vérification | Résultat |
|---|---|
| Installation `adb install -r` sans wipe | OK |
| Version `2.0.0` / `6063` | OK |
| Racine `Inventaire` visible | OK |
| Données existantes (`Hghjk`, `HDD`, `ChaletV306B`, etc.) | OK |
| Boutons `Ajouter dans …` présents | OK |
| Aucun nœud d’accessibilité « Masquer/Afficher le contenu » (chevron) | OK |
| Appui simple ouvre / ferme la branche Inventaire | OK |
| Espace Stock accessible | OK |

## 7. Comportements restant à valider manuellement

- Perception visuelle fine des traits icône → icône.
- Densité verticale ressentie vs attente utilisateur.
- Triple appui / création rapide au doigt.
- Drag & drop et infos secondaires.
- Création depuis inventaire vide (non rejouée ici pour préserver les données).

## 8. Version effectivement installée

| Champ | Valeur |
|---|---|
| versionName | `2.0.0` |
| buildNumber | `4063` |
| versionCode arm64 | `6063` |
| APK | `dist/android/Inventory-v3-06c-debug-arm64.apk` |
| Application | laissée ouverte sur le Motorola |

## 9. Verdict

**AJUSTEMENT LIVRÉ — RÉCEPTION UTILISATEUR ATTENDUE**

Les trois demandes sont implémentées sur le socle partagé, sans modification métier ni perte de données observée. La validation visuelle et tactile fine reste à la charge de l’utilisateur.
