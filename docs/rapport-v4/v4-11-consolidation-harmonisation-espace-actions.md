# V4-11 — Consolidation fonctionnelle et harmonisation arborescente de l’espace Actions

**Date :** 11 décembre 2026  
**Identifiant :** `v4-11`  
**Base :** V4-10-C1 `2.0.0+6133`  
**Livré / installé :** `2.0.0+6135` · Motorola arm64 **8135** (ADB USB)  
**APK :** `dist/android/inventory-v4-11-actions-arborescence-2.0.0+6135-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-11/`  
**Références :** consolidation V4 ; V4-08-C2 ; V4-03-C3 ; UX §2 bis ; V4-REF-01

---

## 1. Comportements initiaux constatés

| Exigence | Constat |
|---|---|
| États de consultation | Controllers séparés (IndexedStack) OK pour Biens/Stock/À acheter ; **Actions** rappelait `reload()` à chaque entrée d’onglet, ce qui ré-ouvrait tous les chemins d’actions |
| Affichage initial Actions | `_refreshActionsAndProjection` ajoutait **tous** les hôtes d’action à `_expanded` → intentions dépliées d’emblée |
| Compactage | `_canCondense` ignorait les feuilles d’action sous un descendant → `Chambre` restait dans `Inventaire › … › Support` alors que des Actions étaient visibles sous Guitare |
| Centrage vertical | `TreeRestingAlign` figeait le top après le premier layout → pas d’expansion centrée vers les deux extrémités |

---

## 2. Corrections réalisées

### 2.1 Conservation des états (quatre espaces)

- Biens / Stock / À acheter : inchangé (controllers distincts, pas de reset à la navigation).  
- Actions : entrée d’onglet → `reloadActionsOnly()` (données) **sans** réinitialiser `_expanded`.  
- `reload()` après le premier chargement **préserve** l’ensemble d’expansion utilisateur.

### 2.2 Affichage initial Actions

- Défaut : emplacements ouverts (parcours matériel) ; intentions **masquées** via `_actionsRevealed` (distinct de `_expanded`).  
- Un emplacement ouvert pour la navigation ne déplie pas ses Actions ; premier tap sur un nœud déjà ouvert qui porte des Actions → révélation ; tap suivant → repli.  
- Création d’action : `ensureExpanded` révèle le chemin.  
- Distinction défaut / consultation : `_defaultsApplied` + conservation de `_expanded` / `_actionsRevealed`.

### 2.3 Compactage dynamique

- `_canCondense` : faux si le sous-arbre visible contient des `ActionsLeafRow`.  
- Ouvrir des Actions sous un descendant sort les ancêtres structurels de la chaîne condensée (ex. Chambre).  
- Fermer les Actions permet la recondensation selon les règles C2.

### 2.4 Centrage vertical

- `TreeRestingAlign` : si `allowRecenter`, recentrage à chaque layout tant que le contenu < viewport.  
- Si interaction / IME (`allowRecenter` faux) : ancre top conservée.  
- Commun aux quatre espaces (même widget).

---

## 3. Mécanismes réutilisés

| Mécanisme | Usage |
|---|---|
| `ActionsTreeController` / `visibleRows` | Projection et expansion |
| `_condenseActionsSlots` (V4-08) | Compactage chemin |
| `TreeRestingAlign` / `TreeGeometryPolicy` | Centrage / ancre |
| `IndexedStack` + controllers par espace | Isolation des états |
| `InventoryTreeController._expandLocationsInitial` | Parallèle conceptuel (emplacements ouverts) |

Pas de second moteur arborescent. Association Actions↔biens, rappels, fiches : non modifiés.

---

## 4. Vérifications

| Preuve | Résultat |
|---|---|
| Tests `actions_tree_controller` (+ cas V4-11) | OK |
| Build APK arm64 `+6135` | OK |
| `adb install -r` USB | **Success** · `versionCode=8135` · `firstInstallTime` conservé |
| Capture Actions défaut | Biens porteurs visibles ; **aucune** feuille d’intention — `_v4-11/01-actions-defaut.png` |
| Captures Biens / Stock / À acheter / retour Actions | `02`…`05` |

Dump Actions défaut : chemin `Inventaire › Appartement › Chambre › Support De Guitare` ; Guitare…Voiture sans Accorder/Ranger/…

---

## 5. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/actions/actions_tree_controller.dart` | Défaut replié, préservation expansion |
| `lib/app/main_navigation_screen.dart` | `reloadActionsOnly` à l’entrée Actions |
| `lib/app/actions/actions_tree_screen.dart` | Compactage si sous-arbre a des Actions |
| `lib/app/tree/tree_resting_align.dart` | Recentrage dynamique |
| `test/app/actions/actions_tree_controller_test.dart` | Cas V4-11 |
| `pubspec.yaml` | `2.0.0+6135` |
| `docs/invetory-v4.md` | Pointeur |

---

## 6. Acquis préservés / limites

**Préservés :** présentations V4-08-C2 ; géométrie V4-10-C1 ; gestes ; rappels ; association Actions ; densités.

**Limites :** réception tactile (révélation Actions, compactage à l’ouverture, centrage sur arbre court).

---

## 7. Verdict

### **V4-11 LIVRÉ ET INSTALLÉ — ACTIONS REPLIÉES PAR DÉFAUT — PRÊT POUR RÉCEPTION VISUELLE**

**Arrêt.**
