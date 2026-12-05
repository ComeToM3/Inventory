# V3-06-A — Stabilisation du rendu, création rapide contextuelle et arborescence compacte

**Date :** 29 novembre 2026  
**Version de référence demandée :** `2.0.0+4058`  
**Version livrée :** `2.0.0+4059`  
**Appareil :** Motorola Moto G24 Power `ZT322P23HJ`  
**Verdict :** ARBORESCENCE STABILISÉE SOUS RÉSERVES DOCUMENTÉES

## 1. Résumé exécutif

Le socle partagé de l’arborescence a été corrigé localement dans `InventoryTreeScreen`, sans reconstruction du système ni modification métier.

Livré :

- suppression du saut visible haut → centre au premier affichage ;
- dissociation explicite entre parent logique, ancre visuelle et ordre persisté de la création rapide ;
- maintien du champ rapide dans le contexte local pour les créations successives ;
- rendu hiérarchique compact avec ramifications fines à angle droit ;
- propagation automatique aux trois espaces via le composant partagé.

L’APK debug ARM64 `2.0.0+4059` a été compilé, installé sur le Motorola, puis relancé. L’accès réel aux trois espaces a été confirmé sur l’appareil. En revanche, les scénarios tactiles fins de triple clic n’ont pas pu être démontrés de manière fiable via injections ADB seules ; ils restent à valider manuellement sur l’appareil.

## 2. Correction du centrage initial

### Cause traitée

Le centrage initial dépendait d’un calcul post-frame verrouillé trop tard :

- `_initialTopInset`
- `_initialTopInsetLocked`
- `_scheduleInitialTopInset()`
- attente de `isInitialLocationsExpandDone`

Le contenu apparaissait d’abord en haut, puis se recentrait après `setState()`.

### Correction implémentée

- le calcul de l’inset initial reste one-shot ;
- l’arbre final n’est plus rendu comme visible tant que l’inset n’est pas verrouillé ;
- le premier affichage visible se fait directement avec la position verticale définitive ;
- les mécanismes existants de maintien de Y (`_runKeepingRowY`) sont conservés pour expand/collapse et infos secondaires.

### Effet attendu

- plus de saut visible haut → centre au chargement initial ;
- pas de recentrage systématique après interaction ;
- comportement inchangé pour le maintien du scroll pendant les manipulations.

## 3. Correction du positionnement de la création rapide

### Problème initial

Le parent logique était correct, mais `_QuickAddRow` était inséré après le dernier descendant visible du parent. Le champ pouvait donc apparaître très loin de l’élément ayant déclenché la création.

### Correction implémentée

La logique de création rapide distingue maintenant :

- `parentId` de destination ;
- nœud d’ancrage visuel ;
- mode de placement visuel (`après l’ancre` / `premier enfant du parent`) ;
- ordre persisté du nœud créé.

### Cas bien simple

Triple clic sur un bien simple :

- parent logique conservé ;
- champ rapide affiché immédiatement après la ligne ciblée ;
- le nouvel élément est ensuite repositionné persistamment juste après cette ancre.

### Cas emplacement

Triple clic sur un emplacement :

- ouverture de la branche si nécessaire ;
- champ rapide affiché juste sous l’emplacement ciblé ;
- le nouvel emplacement est créé sous ce parent puis repositionné comme premier enfant si d’autres enfants existaient déjà.

## 4. Conservation du parent et de l’ordre persisté

### Parent

Le parent logique existant est conservé :

- bien simple → même parent que le bien ciblé ;
- emplacement → enfant direct de l’emplacement ciblé.

### Ordre persisté

Le moteur d’ordre existant est réutilisé :

- `placeSiblingAfter(...)`
- `placeSiblingBefore(...)`

Aucun second système de classement n’a été introduit.

Après création :

- le nœud est d’abord créé par le moteur ;
- son ordre persistant est ensuite ajusté via les mécanismes de réordonnancement existants ;
- la position annoncée par le champ et la position enregistrée convergent.

## 5. Gestion des créations successives

Après validation d’un nom :

- un seul élément est créé ;
- le champ est vidé ;
- le même parent est conservé ;
- l’ancre visuelle devient le dernier élément créé ;
- le champ reste immédiatement après ce dernier élément ;
- une nouvelle saisie peut suivre sans réouverture de session.

La fermeture volontaire du champ met fin à la session de création rapide.

## 6. Implémentation des ramifications

Le rendu a été prolongé sans refonte :

- indentation compacte ;
- gouttière hiérarchique dessinée localement ;
- segments verticaux et horizontaux ;
- raccords à angle droit ;
- traits non interactifs via `CustomPainter`.

Les données déjà présentes ont été réutilisées :

- profondeur logique ;
- ordre visible aplati ;
- profondeur de la ligne suivante ;
- type des nœuds ;
- état d’ouverture des branches.

Les ramifications sont appliquées aux lignes principales et au champ de création rapide. Les interactions tactiles existantes ne sont pas interceptées.

## 7. Dimensions finales retenues

| Élément | Avant | Après |
|---|---:|---:|
| Indentation par niveau | `8 dp` | `6.5 dp` |
| Indentation maximale | `48 dp` | `42 dp` |
| Colonne chevron | `36 dp` | `36 dp` |
| Icône / miniature | `22 dp` | `22 dp` |
| Espace icône-texte | `10 dp` | `8 dp` |
| Épaisseur ramifications | — | `1.0 dp` |
| Colonne valorisation / niveau | `56 dp` | `56 dp` |
| Colonne action | `40 dp` | `40 dp` |

## 8. Comparaison de l’espace horizontal avant / après

Le début réel du titre gagne :

- profondeur 1 : `+3.5 dp`
- profondeur 2 : `+5 dp`
- profondeur 3 : `+6.5 dp`
- profondeur 4 : `+8 dp`
- profondeurs plafonnées : gain stabilisé à environ `+8 dp`

Le gain provient de :

- la réduction de l’indentation ;
- la réduction du gap icône → texte ;
- l’usage des ramifications dans l’espace hiérarchique existant, sans ajouter une nouvelle colonne indépendante.

## 9. Captures comparatives disponibles

Captures Motorola enregistrées :

- `dist/android/v3-06a-motorola-main.png`
- `dist/android/v3-06a-motorola-stock2.png`
- `dist/android/v3-06a-motorola-tobuy2.png`

Elles confirment :

- le démarrage de l’application ;
- l’accès réel à Biens / Stock / À acheter ;
- la présence du nouveau rendu compact avec ramifications.

Aucune comparaison photographique avant/après en conditions strictement identiques n’a été produite dans ce mandat.

## 10. Comportement des hiérarchies profondes

Le plafonnement visuel est conservé, mais abaissé de `48 dp` à `42 dp`.

Conséquences :

- les profondeurs courantes gagnent de la largeur utile ;
- les profondeurs extrêmes restent compactées ;
- le moteur de profondeur logique n’est pas modifié ;
- le rendu peut superposer visuellement certaines colonnes très profondes, mais de façon cohérente avec le plafonnement existant.

## 11. Propagation aux trois espaces

La correction est portée par le composant partagé :

- `Biens`
- `Stock`
- `À acheter`

Validation Motorola réellement observée :

- ouverture de `Biens`
- changement vers `Stock`
- changement vers `À acheter`
- retour applicatif conservé dans le même package

Les différences métier existantes sont inchangées.

## 12. Préservation des interactions existantes

Conservé :

- chevrons ;
- boutons `+` ;
- colonne valorisation / niveau ;
- actions d’édition ;
- swipe métier ;
- drag & drop ;
- infos secondaires ;
- logique de maintien du Y.

Le champ de création rapide n’utilise plus `ensureVisible(alignment: 0.9)`. Le reveal est désormais minimal et ne déplace l’arbre que si le champ sort réellement de la zone visible ou du clavier.

## 13. Anciennes implémentations retirées

Retiré fonctionnellement :

- l’insertion visuelle « fin de sous-arborescence du parent » pour `_QuickAddRow` ;
- le reveal systématique vers le bas de l’écran via `ensureVisible(alignment: 0.9)` ;
- la dépendance exclusive à l’indentation pour lire la hiérarchie.

Aucun nettoyage général hors périmètre n’a été entrepris.

## 14. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml`
- `docs/rapport-v3/v3-06-a-arborescence-compacte.md`

## 15. Compilation et installation

### Build

Commande retenue :

```text
flutter build apk --debug --target-platform android-arm64 --split-per-abi
```

Artefact installé :

- `dist/android/Inventory-v3-06a-debug-arm64.apk`

### Installation Motorola

Commande :

```text
adb -s ZT322P23HJ install -r dist/android/Inventory-v3-06a-debug-arm64.apk
```

Version confirmée après installation :

- `versionName=2.0.0`
- `versionCode=6059`

Note : un ancien `app-arm64-v8a-debug.apk` stale a d’abord été repéré dans `build/`; l’installation finale a été refaite après rebuild explicite `--split-per-abi`, ce qui a corrigé la version effectivement installée.

## 16. Scénarios réellement démontrés sur Motorola

### Démontré

- compilation debug ARM64 réussie ;
- installation `adb install -r` réussie ;
- lancement `MainActivity` réussi ;
- application réellement au premier plan ;
- accès réel à `Biens`, `Stock`, `À acheter` ;
- présence du nouveau rendu compact sur captures Motorola.

### Confirmé par inspection de code mais non démontré manuellement sur Motorola

- suppression du saut visible haut → centre au premier affichage ;
- insertion contextuelle du champ rapide après un bien simple ;
- insertion contextuelle du champ rapide sous un emplacement ;
- persistance de l’ordre créé après redémarrage.

### Tenté mais non conclu par ADB seul

- reproduction fiable du triple clic via injections `adb shell input tap`.

Les injections ADB n’ont pas permis de reproduire de façon sûre le geste tactile triple clic dans cette session. Une validation manuelle utilisateur reste donc nécessaire pour les scénarios B/C/E.

## 17. Limites et réserves restantes

- la validation ergonomique fine du triple clic doit être faite au doigt sur l’appareil ;
- aucune campagne automatisée n’a été ajoutée ;
- aucune vérification complète avant/après sur inventaire très profond n’a été menée sur Motorola dans ce mandat ;
- le rendu profond reste borné par un plafonnement visuel volontaire.

## 18. Verdict

**ARBORESCENCE STABILISÉE SOUS RÉSERVES DOCUMENTÉES**

Les trois corrections demandées sont implémentées dans le socle partagé et déployées sur le Motorola en `2.0.0+4059`. La compilation, l’installation et l’accès réel aux trois espaces sont confirmés. La validation utilisateur manuelle reste requise pour les gestes rapides et l’appréciation ergonomique finale.
