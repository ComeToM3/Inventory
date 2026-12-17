# V4-UX-04 — Harmonisation structurelle, graphique et ergonomique des quatre espaces arborescents

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-04` (mandat reçu : **V4-UX-04**)  
**Base :** V4-10 · V4-11 · V4-12 · V4-UX-01…03 · UX Principles §2 bis  
**Version :** `2.0.0+6196` · APK debug arm64 **`versionCode=14199`**  
**Install Moto :** **OK** — `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 21:53:25`  
**Nature :** grammaire arborescente commune · Biens = référence · particularités métier préservées

---

## 1. Matrice comparative initiale

| Dimension | Biens | Stock | À acheter | Actions |
|---|---|---|---|---|
| Écran / contrôleur | `InventoryTreeScreen` + `InventoryTreeController` (`space=goods`) | Même écran (`stock`) | Même écran (`toBuy`) | `ActionsTreeScreen` + `ActionsTreeController` (projection) |
| Socle `lib/app/tree/*` | Oui | Oui | Oui | Oui (déjà mutualisé) |
| Composition chromatique | `ChromaticMasterFill` + `TreeZoneSurfaceBody` | Idem | Idem | Idem, mais spans locaux |
| Compteurs `(n)` | `directChildCount` | Idem | Idem | `directMaterialChildCount` (même logique, nom divergent) |
| Densité ligne | Plancher 40 dp (Zone B+C) | Idem | Idem | Padding seul → lignes plus basses |
| Réserve Zone C | Toujours | Toujours | Toujours | Feuilles seulement |
| Ancrage Y (`TreeRowYAnchor`) | Clés = `node.id` | Idem | Idem | Clés préfixées → ancrage **inopérant** |
| Édition rappel / hold ancre | Via `_ix.openReminderEditor` | N/A | N/A | État local parallèle → hold **non** alimenté |
| Compactage chemin | Non | Non | Ancêtres dépliés = **icônes seules** (V4-08-C2) | `_PathSlot` condensé (V4-08 / V4-11) |
| Drag organise | Oui | Oui | Oui | Refusé (volontaire) |
| Création | `+` de ligne | `+` de ligne | `+` de ligne | FAB + sœur triple-clic |

### Classification

| Id | Divergence | Catégorie | Traitement |
|---|---|---|---|
| D1 | Clés de ligne Actions préfixées (`branch-` / `action-`) | **A** bug | Corrigé (ids nus) |
| D2 | Densité Actions ≠ Biens (pas de `minRowHeight`) | **A/B** | Corrigé (`TreeHierarchy.minRowHeight`) |
| D3 | Zone C absente sur branches / chemins Actions | **B** | Corrigé (réserve largeur + hauteur) |
| D4 | `_zoneSpansForActionsSlots` dupliqué ; `nestBoost` manquant | **B** + défaut graphique | Consolidé dans `TreeZoneLayout.computeEntries` |
| D5 | Rappel Actions hors `_ix` → hold ancre | **B** | Branche `_ix.openReminderEditor(..., isAction: true)` |
| D6 | `pressArmed` sans drag → scroll bloqué | **B** | Retiré côté Actions |
| D7 | Noms compteurs divergents | **B** | `directChildCount` / `ensureDirectChildCounts` |
| D8 | États vide / erreur / chargement divergents | **B** | `TreeEmptyMessage` partagé |
| D9 | À acheter : titres masqués si structure dépliée | **C** V4-08-C2 | **Préservé** |
| D10 | Projection, FAB, sœur, rappels, path, no-drag | **C** | **Préservés** |
| D11 | Valuation / objectifs / niveaux stock | **C** | **Préservés** |

---

## 2. Particularités fonctionnelles préservées

| Espace | Particularités |
|---|---|
| **Biens** | Valeurs, objectifs, documents, drag, `+` de ligne, totaux sous-arbre en sous-ligne |
| **Stock** | Niveaux / unités / cycle de niveau ; même grammaire visuelle que Biens |
| **À acheter** | Acquisition / abandon ; **ancêtres dépliés = icônes seules** (titre en sémantique) |
| **Actions** | Projection Biens→actions ; path condensé ; révélation ; sœur triple-clic ; rappels ; FAB ; pas de drag |

Aucune commande métier d’un espace n’a été transposée dans un autre.

---

## 3. Corrections réalisées

### 3.1 Structure / ergonomie (Actions → grammaire Biens)

- **Ancrage Y** : clés de ligne = `node.id` / `action.id` (paths restent `path-…`).
- **Densité** : `TreeHierarchy.minRowHeight = 40` appliqué aux colonnes trailing Actions (branches, paths, feuilles, sœur, sous-lignes).
- **Zone C** : réserve `actionColumnWidth` sur branches et paths (alignement titres / lumière).
- **Hold ancre rappel** : édition d’intervalle via `TreeInteractionCoordinator`.
- **Scroll** : plus d’armement `pressArmed` sans drag.
- **États** : spinner sémantique + `TreeEmptyMessage` (aligné Biens).
- **Semantics** : `expanded:` sur branches Actions.

### 3.2 Graphique

- **`TreeZoneLayout.computeEntries`** + `nestBoost` pour chemins condensés : restaure un `nestLevel` > 0 afin que les territoires ne soient plus ignorés par le peintre (`nestLevel == 0` = coque externe non peinte).
- Paramètres composition **inchangés** : densité 60 %, fusion 11 %, convergence 51–79 %.
- **Aucune palette** modifiée.

### 3.3 Consolidation commune

| Mécanisme | Avant | Après |
|---|---|---|
| Spans de zone | `compute` + `_zoneSpansForActionsSlots` | `compute` → `computeEntries` (unique) |
| Message vide/erreur | `_CenteredMessage` privé Biens | `TreeEmptyMessage` (`lib/app/tree/`) |
| Hauteur min ligne | Magique `40` Biens | `TreeHierarchy.minRowHeight` |
| API compteurs Actions | `directMaterialChildCount` | `directChildCount` |

### 3.4 Correctif build annexe (C4)

`LaunchTheme` parentait `LaunchTheme.mineral` → cycle lint `ResourceCycle` bloquant le release. Défaut Minéral **inliné** dans les quatre `styles.xml` (comportement splash inchangé).

---

## 4. Matrice comparative après intervention

| Dimension | Biens / Stock / À acheter | Actions |
|---|---|---|
| Indentation / guides / gouttière | Commun `TreeHierarchy` | Commun |
| Densité ligne | `minRowHeight` | `minRowHeight` |
| Zone C (largeur) | Oui | Oui (contenu métier seulement sur feuilles) |
| Spans / territoires | `TreeZoneLayout` | `TreeZoneLayout` + `nestBoost` paths |
| Ancrage expand / info | `TreeRowYAnchor` | `TreeRowYAnchor` (clés corrigées) |
| Hold pendant rappel | `_ix` | `_ix` |
| Compteurs API | `directChildCount` | `directChildCount` |
| États vide/erreur | `TreeEmptyMessage` | `TreeEmptyMessage` |
| Différences restantes | Métier (valeurs, swipe, icon-only toBuy) | Métier (path, FAB, rappels, no-drag) |

---

## 5. Preuves de qualification (Motorola)

Annexes : `docs/rapport-v4/_v4-ux-04/`

| Artefact | Contenu | Niveau |
|---|---|---|
| `mineral-biens.png` … `mineral-actions.png` | Quatre espaces, harmonie Minéral | *observé* |
| `nocturne-biens.png` … `nocturne-actions.png` | Quatre espaces, harmonie Nocturne | *observé* |
| `tool/_qualify_ux04.py` | Script de captures (focus gated) | outil |

### Scénarios

| Scénario | Résultat | Niveau |
|---|---|---|
| Arbre Biens multi-niveaux + compteurs + Zone B/C | Cohérent | *observé* |
| Stock minimal `Inventaire (0)` | Même chrome / densité | *observé* |
| À acheter racine dépliée icône seule | Particularité V4-08 conservée | *observé* |
| Actions hiérarchie + territoires + FAB | Aligné densités / Zone C ; path préservé | *observé* |
| Navigation successive 4 espaces | Sans rupture AppBar / nav | *observé* |
| Nocturne sur Biens + Actions | Surfaces sombres, contrastes titres, territoires | *observé* |
| Expand/collapse ancrage Y Actions | Corrigé en code ; non chronométré au doigt ici | *implémenté* |
| 21 harmonies × 4 espaces exhaustif | Non rejoué (preuve composition partagée + nocturne) | *limite* |

### Tests automatisés

| Suite | Résultat | Niveau |
|---|---|---|
| `test/app/appearance/` + `test/app/tree/` | **53/53** (dont `nestBoost` path) | *testé* |

### Données utilisateur

| Contrôle | Résultat |
|---|---|
| `firstInstallTime` | **Préservé** `2026-11-25 23:22:32` |
| Injection de données démo | **Aucune** |
| Préférences / sauvegardes | Non altérées hors choix d’harmonie de qualification (restauré Minéral) |

---

## 6. Divergences résiduelles justifiées / limites

1. **À acheter icon-only** (V4-08-C2) : divergence visuelle volontaire.  
2. **Actions path / FAB / rappels / no-drag / sœur** : particularités métier.  
3. **Press detector** : Biens conserve encore une détection pointer locale (Actions utilise `TreeRowPressDetector`) — pas d’impact utilisateur immédiat ; mutualisation possible hors mandat.  
4. Qualification **21 × 4** non exhaustive ; nocturne + Minéral + navigation 4 espaces.  
5. Ancrage Y Actions : correction *implémentée* ; réception tactile utilisateur **non déclarée**.  
6. Install qualification : **debug** arm64 (convention `docs/dev-adb.md`) — signature release ≠ appareil.

---

## 7. Verdict

| Dimension | Verdict |
|---|---|
| Conformité structurelle | **Conforme** dans le périmètre corrigé (clés, spans, Zone C, compteurs, états) |
| Conformité graphique | **Conforme** (composition partagée, nestBoost paths, paramètres 60/11/51–79 inchangés, palettes intactes) |
| Conformité ergonomique | **Conforme** sous réserve réception ancrage/rappel (hold `_ix`, scroll sans faux `pressArmed`) |
| Préservation particularités | **Conforme** |
| Préservation acquis | **Conforme** (données, 21 harmonies, moteur composition, icônes, contrats métier) |
| Réception physique utilisateur | **Non déclarée** |

Aucun mandat suivant engagé. Aucun commit.

**Arrêt** après installation `14199`, qualification comparative et livraison du présent rapport.
