# V3-03-A-C2 — Harmonisation des interactions tactiles et stabilisation de la création rapide

**Date :** 25 novembre 2026  
**Verdict :** INTERACTIONS TACTILES HARMONISÉES — VALIDATION UTILISATEUR ATTENDUE

## 1. Résumé exécutif

Les gestes de l’arborescence sont répartis par intention : navigation, consultation, création rapide, organisation. Le `+` de V2 est inchangé. La création successive est verrouillée pour qu’une validation produise un seul élément.

La fluidité tactile reste à confirmer sur l’appareil par l’utilisateur.

## 2. Cause identifiée du comportement de recréation

Deux causes cumulées, observées dans le code de C1 :

1. **Course sur `_quickSaving`.** Le garde était appliqué seulement via `setState`. Un second `onSubmitted` pouvait passer avant le rebuild et rappeler `createNodeAt` avec le même nom.
2. **`TextInputAction.next` et le focus par défaut.** Sans `onEditingComplete` explicite, Flutter appelle `FocusScope.nextFocus()` en plus de `onSubmitted`. Après la première création, le focus quittait le champ puis y revenait, ce qui donnait l’impression d’une boucle de resaisie ou de revalidation.

Ce n’était pas une réouverture involontaire du champ par le triple appui, ni une création automatique sans validation.

## 3. Correction apportée

- Verrou synchrone `_quickSaving = true` avant toute opération asynchrone.
- Capture du nom, vidage immédiat du champ, puis une seule création.
- `onEditingComplete: () {}` pour empêcher le `nextFocus` par défaut.
- La croix remet à zéro le champ, le focus, le contexte et le compteur d’appuis.

## 4. Répartition finale des gestes

| Geste | Emplacement | Bien simple | Bien contenant |
|---|---|---|---|
| Appui simple | Développer / replier (Biens : différé de 350 ms si un triple est possible) | Aucune action | Développer / replier |
| Appui moyennement prolongé (≥ 350 ms, au relâchement) | Ignoré | Afficher / masquer les détails | Afficher / masquer les détails |
| Appui très prolongé (≥ 850 ms) | Organisation existante | Organisation existante | Organisation existante |
| Triple appui (Biens seulement) | Création rapide d’un sous-emplacement | Création rapide d’un bien frère | Non arbitré — inchangé |
| `+` | Formulaire complet V2 | — | Formulaire complet V2 |
| Chevron / crayon | Inchangés | Inchangés | Inchangés |

## 5. Seuils effectivement utilisés

Regroupés en tête de `inventory_tree_screen.dart` :

- `_gestureMediumPress` = 350 ms
- `_gestureLongPress` = 850 ms (délai de `LongPressDraggable`)
- `_gestureTripleGap` = 350 ms

Pas de réglage utilisateur. `_scrollArmDelay` (180 ms) et `_dragTouchSlop` restent pour stabiliser le drag dans le défilement.

## 6. Coordination des détecteurs

- Le corps de ligne mesure la durée entre `onTapDown` et `onTapUp`.
- Un déplacement qui annule le tap (`onTapCancel`) annule aussi l’appui moyen.
- `LongPressDraggable` démarre à 850 ms : l’appui moyen ne peut plus ouvrir les détails une fois le drag engagé.
- Le Listener d’armement du scroll (180 ms) est conservé.
- Chevron, `+` et crayon restent hors du détecteur de ligne.
- Le compteur de triple appui et le timer de navigation différée sont annulés au changement de ligne, à la fermeture du champ, au début d’un drag et au dispose.

## 7. Gestion des conflits entre gestes

- Une séquence produit une seule intention métier.
- Sur un emplacement Biens, le premier appui ne bascule plus la branche immédiatement : l’expansion attend 350 ms sans second appui. Cela évite le repli-réouverture de C1.
- Sur un bien simple, l’appui simple ne touche plus les détails : le triple appui n’a plus d’annulation visible à corriger.
- Un appui ≥ 350 ms sur un bien ouvre les détails et casse la séquence de triple.
- Un appui ≥ 850 ms lance l’organisation sans ouvrir les détails au préalable.

## 8. Comportement de la création successive

1. Saisie d’un nom  
2. Suivant  
3. Un élément créé  
4. Apparition dans l’arbre  
5. Champ vidé  
6. Clavier conservé (refocus)  
7. Attente d’une nouvelle saisie  

Champ vide : aucune création. Croix : fin de session, nouveau déclenchement volontaire requis.

## 9. Comportement des trois espaces

- **Biens :** répartition ci-dessus, création rapide par triple appui.
- **Stock / À acheter :** même navigation et mêmes seuils de consultation / organisation. Pas de création rapide. Le `+` et les formulaires métier restent ceux de V2.

## 10. Composants réutilisés

`_QuickAddRow`, `createNodeAt`, `LongPressDraggable`, `_toggleChildren`, `_toggleInfo`, `_runKeepingRowY`, sélecteur de type + `InventoryCreationScreen` via `onAddChild`.

Aucun nouveau système de saisie. Aucune dépendance ajoutée. Schéma SQLite 15, `.invbackup` 2 et schéma de données 4 inchangés.

## 11. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` (`2.0.0+4052`)
- `docs/Inventory-v3.md`

## 12. Compilation et installation

- Artefact : `dist/android/Inventory-v3-03a-c2-debug-arm64.apk` (91 621 670 octets)
- Appareil : Motorola Moto G24 Power `ZT322P23HJ`
- Installation : `adb install -r` (signatures compatibles, pas de désinstallation)
- `versionName` 2.0.0, `versionCode` **4052**
- `lastUpdateTime` 2026-11-25 23:42:21
- Processus pid 2588, `MainActivity` au premier plan
- Aucun `FATAL` au démarrage

## 13. Scénarios réellement démontrés

- Démarrage de la build 4052 sur le Motorola.
- Affichage de l’écran Biens après mise à jour.

## 14. Comportements non démontrés

Les scénarios A à G (navigation, consultation, organisation, créations successives, coexistence, persistance) n’ont pas été exercés fidèlement au doigt sur l’appareil dans ce mandat. Les injections ADB ne reproduisent pas la fluidité tactile réelle.

La cause de recréation et sa correction sont établies par inspection du code et des contrats de focus / soumission, pas par une série de créations manuelles filmées.

## 15. Compromis ergonomiques

Sur un **emplacement Biens**, l’appui simple de navigation est différé de 350 ms pour permettre le triple appui sans bascule intermédiaire. C’est le compromis retenu pour éviter les annulations visibles de C1.

Alternative minimale si ce délai gêne : un déclencheur distinct du clic (à arbitrer), sans ajouter automatiquement un bouton.

Le bien contenant n’a toujours pas de destination de création rapide.

## 16. Risques bloquants et réserves

- Aucun risque bloquant technique identifié pour livrer l’essai.
- Réserve : acceptabilité du délai de 350 ms sur les emplacements, et des seuils 350 / 850 ms, après usage réel.
- Réserve : destination du triple appui sur un bien contenant.

## 17. Verdict

**INTERACTIONS TACTILES HARMONISÉES — VALIDATION UTILISATEUR ATTENDUE**

Aucun commit. V3-03-B non commencé.
