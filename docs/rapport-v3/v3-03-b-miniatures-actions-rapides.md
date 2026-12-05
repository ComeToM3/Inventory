# V3-03-B — Miniatures photographiques et actions rapides

**Date :** 26 novembre 2026  
**Verdict :** V3-03-B IMPLÉMENTÉ — VALIDATION UTILISATEUR NÉCESSAIRE

## 1. Résumé exécutif

Les biens Biens affichent leur photo principale dans le créneau de l’icône. Un balayage horizontal révèle les objectifs ou le retrait, sans modifier les données tant qu’une commande n’est pas choisie. Le parcours `+` / fiche complète et la création rapide de V3-03-A restent en place.

**Adaptation temporaire de validation :** Motorola indisponible. Validation technique réalisée sur l’AVD `Inventory_Moto_G24_API34` (`emulator-5554`, `x86_64`). APK debug **2.0.0+4055** installé. Émulateur laissé ouvert avec Inventory · Biens au premier plan. Validation Motorola reportée.

## 2. Périmètre réalisé

Réalisé : miniatures dans l’arbre, correction du ciblage WebP 320, actions rapides Biens (objectifs + retrait), coordination avec le balayage d’espace (bande inférieure), correction du hit-test des actions révélées, compilation / installation / vérification sur émulateur, données de démonstration (photos + objectif `sell` sur « 250 »).

Non entrepris : Windows, orthographe, balayages hors Biens, recompression des photos historiques, nouveaux tests automatisés, configuration applicative spécifique à l’émulateur, refonte des gestes V3-03-A.

## 3. Intégration des miniatures

`InventoryNodeLeading` remplace `Icon(size: 22)` dans la ligne. Même largeur, même hauteur de ligne, même indentation. Pas de bordure ajoutée. Biens simples et contenants. Sans `photoRelPath`, fichier manquant ou décodage en erreur : icône habituelle. Aucune interaction tactile propre à la miniature.

**Observé sur émulateur :** miniature rouge sur le bien « 250 » ; icônes habituelles sur les nœuds sans photo.

## 4. Gestion du décodage et du cache

Résolution via `GoodsPhotoStore.resolve`. Affichage `Image.file` avec `cacheWidth` / `cacheHeight` ≈ 22 × DPR (borné 22–88), `FilterQuality.low`, `BoxFit.cover`. Pas de second fichier ni de table. Rechargement quand `photoRelPath` change.

## 5. Dimensions photographiques réellement mesurées

Mesure native sur émulateur via sonde isolée `probe.inventory.inventory_photo_probe` (même logique `GoodsPhotoStore.optimizeToTemp`) :

| Source | Pixels source | Mesuré (direct / picked) | Contrat |
|---|---|---|---|
| Portrait | 240×480 | 160×320 | ok |
| Paysage | 640×360 | 320×180 | ok |
| Carrée | 500×500 | 320×320 | ok |
| Déjà petite | 120×80 | 120×80 | ok |

Cause identifiée dans `flutter_image_compress` (`BitmapCompressExt.calcScale`) : avec `minWidth = minHeight = 320`, l’échelle `min(w/320, h/320)` fixe le **petit** côté à 320. Correction : dimensions cibles exactes (côté long ≤ 320) passées à l’encodeur. Anciennes photos non réécrites.

Mesure Motorola : à refaire à la reconnexion (contrat déjà prouvé sur AVD).

## 6. Comportement des anciennes photographiques

Inchangées sur le disque. Si elles existent, la miniature les affiche telles quelles. Seules les **nouvelles** optimisations passent par le ciblage corrigé.

## 7. Disposition des actions rapides

Icônes compactes, styles existants, pas de bouton permanent :

- Vendre, Donner, Réparer, Aucun  
- Retirer de l’inventaire  

L’objectif courant est marqué. Une seule ligne ouverte. Refermer : balayer en sens inverse, appuyer ailleurs, ou défiler.

## 8. Répartition des directions de balayage

- **Gauche** → objectifs (amplitude 176 dp)  
- **Droite** → retrait (amplitude 72 dp)  

Soumise à validation. Emplacements : pas d’actions. Stock / À acheter : inchangés.

## 9. Réutilisation des moteurs métier

- Objectif : `InventoryTreeController.updateItemObjective` → `updateAndOptionallyMove` (champs conservés).  
- Retrait : mêmes dialogues motif + confirmation que la fiche, puis `withdrawItem`.  
- Pas de nouvel objectif, pas de suppression définitive par balayage.

## 10. Gestion des conflits tactiles

- `blocksSpaceSwipe` bloque le changement d’espace pendant balayage de ligne ou panneau ouvert.  
- Le balayage d’espace est porté par la **barre de navigation inférieure** (et non le corps de l’arbre), pour laisser l’arbre disposer des gestes horizontaux de ligne.  
- Début de drag d’organisation ferme le panneau.  
- Défilement vertical ferme le panneau.  
- Un appui sur une ligne avec panneau ouvert le referme sans autre action.  
- Chevron, `+`, crayon restent indépendants.  
- **Correction 4055 :** `HitTestBehavior.deferToChild` sur la ligne glissée — `opaque` interceptait les taps sur la bande d’actions révélée.  
- Gestes V3-03-A (triple appui, seuils 350/850) non rouverts.

## 11. Gestion du retrait et de ses confirmations

Le balayage n’exécute pas le retrait. La commande ouvre le choix de motif, puis la confirmation, puis le moteur. Contenant avec enfants : message métier existant. Objectif Donner ≠ motif don ≠ suppression.

**Observé sur émulateur :** balayage droit → « Retirer de l’inventaire » → dialogue « Motif du retrait » (Perte / Don / Bris / Vente, Continuer désactivé tant qu’aucun motif). Annulé sans exécuter le retrait.

## 12. Fichiers modifiés

- `lib/app/inventory_node_leading.dart` (nouveau)  
- `lib/app/inventory_tree_screen.dart`  
- `lib/app/inventory_tree_controller.dart`  
- `lib/app/main_navigation_screen.dart`  
- `lib/core/media/goods_photo_store.dart`  
- `pubspec.yaml` (`2.0.0+4055`)  
- `docs/Inventory-v3.md`

## 13. Compilation et installation

- Artefact émulateur : `dist/android/Inventory-v3-03b-debug-x64.apk`  
- `versionName` 2.0.0, `versionCode` **4055**  
- AVD : `Inventory_Moto_G24_API34` (`x86_64`), `emulator-5554`  
- Installation : réussie (`adb install -r`)  
- Clé de production non utilisée  
- Motorola `ZT322P23HJ` : non reconnecté — validation appareil reportée  
- Aucune configuration applicative propre à l’émulateur

## 14. Comportements réellement observés

- Miniature sur « 250 » (photo démo) dans Inventory · Biens  
- Encodage WebP mesuré (tableau §5)  
- Balayage gauche : Vendre / Donner / Réparer / Aucun visibles, reste sur Biens  
- Tap Vendre → objectif persisté `sell` en base pour « 250 » (lu après arrêt forcé)  
- Balayage droit → Retirer → dialogue motif  
- Application relancée au premier plan après les lectures SQLite

## 15. Comportements non démontrés

- Validation manuelle utilisateur (ergonomie, fluidité, directions)  
- Installation et parcours sur Motorola  
- Remplacement / suppression de photo depuis la fiche dans ce mandat  
- Confirmation finale du retrait (volontairement non exécutée sur les données démo)  
- Coexistence exhaustive création rapide / déplacement / changement d’espace en usage long

## 16. Risques bloquants et réserves

- **Pas de bloqueur technique** pour la validation manuelle sur émulateur.  
- Réserve : fluidité réelle du balayage vs défilement (à juger à l’usage).  
- Réserve : directions gauche/droite et largeurs 176 / 72 dp.  
- Réserve : balayage d’espace uniquement depuis la barre inférieure — compromis tactile assumé.  
- Les imperfections de création rapide déjà acceptées ne sont pas retraitées ici.

## 17. Décisions ergonomiques soumises à validation

1. Direction gauche = objectifs, droite = retrait  
2. Icônes seules, sans libellés dans le panneau  
3. Amplitudes 176 / 72 dp  
4. Refermer le panneau par un appui simple sur la ligne  
5. Changement d’espace par balayage sur la barre de navigation uniquement

## 18. État de préparation pour l’inventaire personnel

Le périmètre fonctionnel V3-03-B est **implémenté et exercé sur émulateur**. Il attend votre validation visuelle. Windows et l’orthographe restent hors chemin critique. Données démo sur l’AVD : photos sur « 250 » et « Monitor » ; objectif « 250 » = `sell`.

## 19. Verdict

**V3-03-B IMPLÉMENTÉ — VALIDATION UTILISATEUR NÉCESSAIRE**

Aucun commit. Portage Windows non commencé. Émulateur ouvert, Inventory · Biens au premier plan (2.0.0+4055).
