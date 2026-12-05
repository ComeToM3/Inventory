# V3-06-G — Informations secondaires et swipes unifiés

**Date :** 29 novembre 2026  
**Base :** `2.0.0+4068`  
**Build produit :** `2.0.0+4069` (`versionCode` arm64 **6069**)  
**APK :** `dist/android/Inventory-v3-06g-infos-swipes-debug-arm64.apk`  
**Appareil :** Motorola Moto G24 Power Wi‑Fi (`adb-ZT322P23HJ-3Lialt (2)._adb-tls-connect._tcp` / mDNS `192.168.0.51:36845`)  
**Verdict :** INSTALLÉ SUR MOTOROLA — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Fermeture automatique des informations secondaires

### Règles finales

- Une seule sous-ligne ouverte (`_infoOpenIds` exclusif à l’ouverture).
- Fermeture automatique hors de la sous-ligne, sans empêcher l’action demandée :
  - clic / pression courte sur un élément ;
  - ouverture / fermeture de branche ;
  - ouverture des infos d’un autre élément ;
  - création rapide (`+` / triple clic) ;
  - bouton contextuel `+` ;
  - démarrage d’un déplacement ;
  - démarrage d’un balayage horizontal ;
  - défilement volontaire (`UserScrollNotification`) ;
  - changement d’espace (`clearTransientUi` depuis `MainNavigationScreen`).
- Actions **dans** la sous-ligne (crayon, photos, documents) : la sous-ligne reste ouverte pendant l’édition ; fermeture au retour via `settleAfterMutation` / `clearPhase`.
- Un balayage ouvert ne consomme plus le geste suivant : fermeture puis exécution du press.
- Saisie rapide non vide : non effacée silencieusement au changement d’espace ni au démarrage d’un swipe (seul un champ vide est refermé).
- Stabilité : `_runKeepingRowY` / `_correctRowY` réutilisés ; seuils de gestes inchangés.

## 2. Indentation — cause et mécanisme

### Cause du décalage excessif

Cumul sur la sous-ligne :

1. padding horizontal 4 (comme la ligne principale) ;
2. gouttière pleine `_hierarchyWidthForDepth` = indent + **icône 22** + **gap 8** ;
3. alors que la sous-ligne n’est pas un enfant métier et n’a pas d’icône propre.

### Mécanisme retenu

- Constante existante `_indentPerLevel` (22).
- Largeur de tête secondaire : `_secondaryLeadingWidth(depth) = max(indent + _indentPerLevel, axe de peinture)`.
- Pas de nouvelle constante arbitraire ; pas de ramification hiérarchique indépendante.
- Conservés : hauteur 34, miniatures, documents, objectifs, crayon aligné colonne action, axes ancestraux en `passThrough`.

## 3. Unification des balayages

### Mécanismes identifiés

| Direction | Avant | Après |
|---|---|---|
| Gauche (offset &lt; 0) | `_GoodsSwipeRow` — 4 boutons objectifs (`chipFill`) | inchangé |
| Droite (offset &gt; 0) | même widget mais **bande mint** + **1** bouton centré Retirer (`_swipeWithdrawExtent` 72) | **même strip** que les objectifs |

Il n’existait pas deux systèmes parallèles (pas de `Dismissible` / `Slidable`) : une seule `_GoodsSwipeRow` avec une présentation droite différente.

### Composant conservé

`_GoodsSwipeRow` + `_SwipeActionButton` (référence visuelle).

### Changements

- Droite : **Retirer** + **Supprimer** (`_swipeExitExtent` = 2 × `_swipeActionSlot` = 88).
- Fond `chipFill` des deux côtés.
- Clic explicite obligatoire ; le balayage seul révèle les boutons.
- Retirer → parcours existant motif + confirmation + historique.
- Supprimer → même dialogue / protections que la fiche (`deleteNodePermanently`, contenant non vide interdit, racine permanente protégée).
- Swipes limités aux **biens simples** de l’espace Biens (Stock / À acheter non étendus).

### Retiré / remplacé

- `_swipeWithdrawExtent` (72) et la bande mint à bouton unique.

## 4. Fichiers modifiés

| Fichier | Rôle |
|---|---|
| `lib/app/inventory_tree_screen.dart` | A/B/C + coordination états |
| `lib/app/main_navigation_screen.dart` | `clearTransientUi` au changement d’espace |
| `pubspec.yaml` | `2.0.0+4069` |

## 5. Compilation / installation

| Étape | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| `flutter build apk --debug --split-per-abi --target-platform=android-arm64` | OK |
| Copie APK | `dist/android/Inventory-v3-06g-infos-swipes-debug-arm64.apk` |
| `adb devices -l` (reprise) | `moto_g24_power` device Wi‑Fi |
| `adb mdns services` | `_adb-tls-connect` → `192.168.0.51:36845` (+ `46041`) |
| `adb install -r` | **Success** — `versionCode=6069` / `versionName=2.0.0` |

## 6. Observations physiques

Installation confirmée sur le Motorola (`lastUpdateTime=2026-11-29 21:22:12`).  
Les points 1–11 du mandat restent à valider manuellement en réception.

Garanties **déduites du code** uniquement pour l’instant : exclusivité info, strip unifié, confirmations, non-déclenchement destructif par balayage seul, non-extension des objectifs hors Biens.

## 7. Limites restantes

- Installation et réception physique en attente.
- Si une création rapide a du texte saisi, elle n’est pas fermée automatiquement au swipe / changement d’espace (préservation de saisie) — deux UI contextuelles peuvent donc coexister brièvement dans ce cas précis.
- Aucun commit / tag / push (conforme au mandat).

**STOP.**
