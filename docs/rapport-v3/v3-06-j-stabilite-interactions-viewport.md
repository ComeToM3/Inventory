# V3-06-J — Stabilisation des interactions et de la géométrie de l'arborescence

**Date :** 2 décembre 2026  
**Base :** V3-06-I (`2.0.0+4083` / Motorola 6083)  
**Livré :** `2.0.0+4085` → Motorola **6085** (`192.168.0.51:44637`)  
**Verdict :** **VALIDÉ SOUS RÉSERVES**

## 1. Reproduction des trois défauts

| Défaut | Observation utilisateur | Reproduction session |
|---|---|---|
| A — Triple clic Biens | OK Stock / À acheter ; défaillant Biens | Cause structurelle identifiée (rebuilds + TapGestureRecognizer). Non démontrable de façon fiable via `adb input tap` (constat V3-06-H). |
| B — Oscillations création rapide Stock | 2–3 déplacements avant état final | Chaîne : insertion champ → recentrage Center → IME → `_revealQuickAdd` (double comptage insets). |
| C — Remontée injustifiée au renommage | Champ déjà centré, arbre remonte avec le clavier | Vidéo avant correctif : `content_top` 614 → 411 à l’ouverture IME. |

## 2. Causes réellement identifiées

### A — Triple clic Biens

1. **Rebuilds plus fréquents dans Biens** : `ensureSubtreeTotals` charge et notifie pour les totaux financiers des contenants. Stock / À acheter n’ont pas ce flux.
2. **`GestureDetector` onTapDown/Up** : un `notifyListeners` mid-geste annule le `TapGestureRecognizer` → `onTapCancel` → le tap n’atteint pas `_onRowPress` → la séquence triple est amputée.
3. Hypothèses écartées comme causes principales : seuils temporels, `_quickEligible` (reste une restriction légitime sous Inventaire pour les biens simples), `_TreeSwipeRow` seul (présent aussi en Stock après V3-06-I).

### B / C — Géométrie et clavier

1. **`Center` + `minHeight: constraints.maxHeight`** : quand le `Scaffold` (`resizeToAvoidBottomInset: true`) réduit le corps, `maxHeight` baisse → le `Center` recentre le bloc → saut vertical global.
2. Sur Android, l’inset IME est souvent **consommé par le resize** : `viewInsets.bottom == 0` alors que la hauteur utile a déjà diminué. `maxHeight + viewInsets` ne suffit donc pas.
3. **`_revealQuickAdd`** soustrayait encore `viewInsets` alors que `listBox` était déjà réduit → défilement superflu pour un champ déjà visible (Cas 1).

## 3. Mécanismes de positionnement existants

| Mécanisme | Rôle |
|---|---|
| `ConstrainedBox` + `Center` (V3-06-H) | Centrage initial des arbres courts |
| `_runKeepingRowY` / `_correctRowY` | Maintien Y d’une ligne après expand/collapse / info |
| `_revealQuickAdd` (ancien) | `animateTo` si hors viewport (avec double insets) |
| `InventoryThumbBody` (fiches) | `stableViewport = maxHeight + viewInsets` (UX-02) |
| `resizeToAvoidBottomInset: true` | Corps réduit sous le clavier |

## 4. Conflits entre mécanismes

- Centrage adaptatif (**recalcul à chaque `maxHeight`**) vs ancre d’interaction pendant l’IME.
- `_revealQuickAdd` (scroll « sécurité ») vs Cas 1 (ne pas bouger si déjà visible).
- Notifications de totaux Biens vs reconnaissance de tap basée sur l’arena de gestes.

## 5. Corrections réalisées

1. **Press ligne via `Listener`** (pas `TapGestureRecognizer`) : résiste aux rebuilds ; ignore les strokes > 18 px et les appuis ≥ long-press (drag).
2. **Notification des totaux différée** (`SchedulerBinding.addPostFrameCallback`) pour limiter les rebuilds mid-tap.
3. **Viewport au repos `_restingTreeViewport`** : conserve la hauteur clavier fermé même si `viewInsets == 0` pendant le resize ; alimente le `minHeight` du `Center`.
4. **`_ensureQuickFieldVisible`** (remplace `_revealQuickAdd`) : viewport = hauteur réelle de `listBox` (sans re-soustraire les insets) ; `jumpTo` minimal uniquement si le champ est hors zone utile ; à l’ouverture IME seulement (pas à la fermeture).
5. **`_runKeepingRowY`** autour de l’ouverture / fermeture création et renommage rapides.

## 6. Composants réutilisés

`InventoryTreeScreen`, `InventoryTreeController`, `_QuickAddRow`, `_runKeepingRowY`, règle UX-02 de `InventoryThumbBody` (adaptée au cas resize-consumed).

## 7. Compensations retirées / simplifiées

- `_revealQuickAdd` + `animateTo` 180 ms + double soustraction `viewInsets` → retiré.
- Pas de délai artificiel, pas d’écran de chargement, pas d’espace vide permanent.

## 8. Comparaison avant / après

| Scénario | Avant | Après |
|---|---|---|
| Renommage centré + IME (Stock) | `content_top` 614 → 411 | Vidéo `06-rename-center.mp4` : `content_top` **614 constant** pendant IME (frames c1_01…c1_12) |
| Triple clic Biens | Fragile sous rebuilds totaux | Listener + defer notify (à confirmer au doigt) |
| Création rapide | Recentages Center + reveal | Viewport repos + keep Y + ensure minimal |

## 9. Preuves visuelles

Sous `docs/rapport-v3/_v3-06-j/` :

| Fichier | Contenu |
|---|---|
| `01-biens.png` / `02-stock.png` | Baselines |
| `03-rename-keyboard.mp4` | Avant correctif resting (saut visible) |
| `06-rename-center.mp4` | Après 4085 — Cas 1 stable |
| `frames2/c1_*.png` | Mesures `content_top` stables à 614 |

Les injections ADB ne valident pas le triple clic tactile.

## 10. Non-régressions observées

- Arbre Biens / Stock affichés après install 6085.
- Swipe renommer ouvre le champ.
- Fermeture clavier (retour) sans cascade de recentrage observée sur Cas 1.
- Non exercés ici : valorisation rapide, acquisition, déplacement long-press (hors périmètre de preuve de ce mandat).

## 11. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart` — Listener press, viewport repos, ensure visible, keep Y
- `lib/app/inventory_tree_controller.dart` — defer notify totaux
- `pubspec.yaml` — `2.0.0+4085`

## 12. Version compilée et installée

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4085` |
| APK | `app-arm64-v8a-debug.apk` |
| Cible | Motorola `moto_g24_power` `192.168.0.51:44637` |
| `versionCode` | **6085** |
| Install | `adb -s 192.168.0.51:44637 install -r` |

## 13. Limites restantes

- Triple clic Biens : correction causale livrée ; **réception tactile manuelle** encore requise.
- Cas 2 (champ bas masqué) : logique minimale en place ; enregistrement ADB du scénario bas non concluant (navigation hors app).
- Création rapide successive Stock : à confirmer au doigt sur plusieurs cycles.
- Le centrage initial des arbres courts reste actif hors interaction IME.

## 14. Verdict

**VALIDÉ SOUS RÉSERVES**

Implémenté et observé (Cas 1 clavier / renommage centré) : stabilité géométrique IME.  
Causes A/B/C identifiées et corrigées dans le code.  
Reste à valider manuellement au doigt : triple clic Biens (3 types), séries de créations Stock, Cas 2 champ bas.
