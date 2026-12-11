# V4-11-C1 — Compactage local et déploiement progressif de l’arborescence Actions

**Date :** 11 décembre 2026  
**Identifiant :** `v4-11-c1`  
**Base :** V4-11 `2.0.0+6135`  
**Livré / installé :** `2.0.0+6136` · Motorola arm64 **8136** (ADB USB)  
**APK :** `dist/android/inventory-v4-11-c1-compactage-progressif-2.0.0+6136-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-11-c1/`  
**Références :** V4-11 ; V4-08-C2 ; UX §2 bis

---

## 1. Comportements constatés (après V4-11)

| Exigence | Constat |
|---|---|
| Compactage | Sortie de chaîne pilotée par la présence de **feuilles d’Actions** (`_subtreeHasVisibleActionLeaves`) — couplage indésirable |
| Déploiement | `_refreshActionsAndProjection` ouvrait encore les **ancêtres** des hôtes d’action → chemin matériel entier déployé |
| Indépendance Actions | Ouvrir/fermer des intentions modifiait le compactage des emplacements |

---

## 2. Corrections

### 2.1 Compactage local (matériel uniquement)

- Éligibilité chemin : structurel, sans action directe, hors révélation de segment.  
- **Stand-alone** : emplacement/contenant **déplié** qui affiche déjà un enfant matériel non-emplacement (item / contenant) ou plusieurs enfants → ligne propre.  
- Les ancêtres encore admissibles restent condensables (`Inventaire › Appartement` + `Chambre` seule avec ses enfants).  
- Chaîne reconstituée quand l’emplacement est replié (plus d’enfants matériels affichés sous lui).  
- **Aucune** dépendance aux `ActionsLeafRow`.

### 2.2 Déploiement progressif

- Refresh / reload : charge la projection **sans** ouvrir les ancêtres liés aux Actions.  
- Ouverture utilisateur : un seul nœud à la fois (`toggleExpanded`) — pas d’ouverture automatique des descendants.  
- Contenant (Support) visible sous Chambre ouverte ; Guitare seulement après ouverture de Support.  
- `ensureExpanded` réservé aux parcours intentionnels (création, etc.).

### 2.3 Indépendance des Actions

- `_actionsRevealed` inchangé pour le repli initial et la révélation.  
- Compactage et `_expanded` matériels indépendants de la révélation des intentions.

---

## 3. Mécanismes réutilisés

`ActionsTreeController`, `_condenseActionsSlots` / `_PathSlot`, `_actionsRevealed`, `_expandLocationLayers`, `TreeRestingAlign`, isolation des états par espace.

---

## 4. Vérifications

| Preuve | Résultat |
|---|---|
| `flutter analyze` | OK |
| Tests controller (progressif + préservation) | OK |
| Build / `adb install -r` | **Success** · `versionCode=8136` |
| Dump Actions défaut | Inventaire, Appartement, Chambre, Support… ; **pas** Guitare ; **pas** de feuilles d’intention |
| Captures 4 espaces | `_v4-11-c1/01`…`05` |

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/actions/actions_tree_controller.dart` | Plus d’auto-expand des ancêtres Actions |
| `lib/app/actions/actions_tree_screen.dart` | Compactage local `_mustStandAlone` / `_canJoinPath` |
| `test/app/actions/actions_tree_controller_test.dart` | Cas C1 |
| `pubspec.yaml` | `2.0.0+6136` |
| `docs/invetory-v4.md` | Pointeur |

---

## 6. Acquis préservés / limites

**Préservés :** V4-11 (états, Actions repliées, centrage) ; V4-10-C1 traits ; gestes ; densités ; association Actions ; rappels.

**Limites :** réception tactile du compactage lorsque plusieurs pièces sont ouvertes sous Appartement (parent multi-enfants = lignes séparées, conforme à la règle).

---

## 7. Verdict

### **COMPACTAGE LOCAL ET DÉPLOIEMENT PROGRESSIF LIVRÉS — INSTALLÉS — PRÊT POUR RÉCEPTION**

**Arrêt.**
