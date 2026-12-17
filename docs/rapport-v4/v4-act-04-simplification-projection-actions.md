# V4-ACT-04 — Simplification de la projection Actions

**Date :** 14 décembre 2026  
**Identifiant :** `v4-act-04`  
**Mandat :** V4-ACT-04  
**Base :** V4-ACT-02 §3.2 · V4-ACT-03 (« À classer »)  
**Version :** `2.0.0+6174`  
**Nature :** projection Actions + sous-ligne — sans FAB / fiche / swipe / indicateur  

---

## 1. Mécanismes réutilisés

| Mécanisme | Rôle |
|---|---|
| `ActionsTreeController` | Projection dérivée, expansion / révélation duale (V4-11) |
| `ActionsLeafRow.target` | Association métier inchangée (`target_node_id`) |
| Sous-ligne `_ActionsInfoStrip` + `ActionConsultationBody` | Consultation existante enrichie |
| Condensation `_condenseActionsSlots` / `_mustStandAlone` | Adaptée au host |
| `getChildren` (ACT-03) | Visibilité « À classer » vide |
| Rappels / drapeau / swipe feuille | Inchangés |

---

## 2. Adaptations effectuées

### 2.1 Accueil des feuilles

- Index `_hostedByParent` : chaque action est accrochée sous `parentId` du bien cible (ou le nœud lui-même si racine).
- `_projectedIds` : emplacements + **hosts** + ancêtres — **plus** le bien uniquement pour porter ses actions.
- `visibleRows` / `toggleExpanded` / `hasExpandableContent` / `createActionForGoods` basés sur les actions **hébergées**.

### 2.2 Sous-ligne

- `ActionConsultationBody.associatedGoodsName` : nom du bien **en tête**, puis origine / précisions / rappel.
- Affiché uniquement dans l’arbre Actions (bulle cloche inchangée).
- Titre d’action non modifié ; pas de sous-ligne supplémentaire ni d’ouverture forcée.
- Rename / move du bien : `target` rafraîchi via `reloadActionsOnly` / `getPath`.

### 2.3 Condensation

- `_isPathEligible` refuse les nœuds qui **hébergent** des feuilles (plus `actionsFor` sur la cible).

---

## 3. Règles de projection obtenues

| Cas | Résultat |
|---|---|
| Bien sous contenant / emplacement | Feuille sous le **parent** ; bien absent s’il n’est pas host / ancêtre |
| Plusieurs actions / même bien | Plusieurs feuilles sous le même host ; sous-ligne = même nom |
| Plusieurs biens / même parent | Feuilles sous ce parent, ordre ≈ sibling order des cibles |
| Contenant avec actions + descendants | Contenant = host des descendants ; ses propres actions sous **son** parent |
| Action sur emplacement | Hébergée sous le parent de l’emplacement |
| « À classer » | Host possible ; masqué si vide (ACT-03) |

Exemple :

```text
Support de guitare
  └─ Apprendre une chanson
       └─ sous-ligne : Guitare · …
```

---

## 4. Incidences

| Zone | Effet |
|---|---|
| Création rapide / `+` ligne | Conservés (évolution ACT-06) ; `createActionForGoods` révèle le **host** |
| Objectifs / rappels / gestes feuille | Préservés |
| Géométrie / gutter | Inchangés |
| Roulette | Toujours l’arbre Biens réel |

---

## 5. Qualification

| Vérification | Résultat |
|---|---|
| `actions_tree_controller_test` (4 scénarios ACT-04) | **PASS** |
| `goods_name_uniqueness_and_unfiled_test` (non-régression ACT-03) | **PASS** |
| `dart analyze` (fichiers Actions) | OK |
| Build APK `2.0.0+6174` | **OK** |
| Install appareil | **Non réalisé** — aucun appareil ADB |

Niveaux : **implémenté** · **compilé** · **testé** (contrôleur) · **non installé**.

---

## 6. Livraison

| Élément | État |
|---|---|
| Code / tests / rapport | Working tree |
| APK | `build/app/outputs/flutter-apk/app-debug.apk` · `2.0.0+6174` |
| Install / observation visuelle | Différée (pas d’appareil) |

---

## 7. Limites

- Pas de FAB, fiche Action, swipe Biens, triple clic sœur, indicateur vert (ACT-05…07).
- Titre initial création rapide encore = nom du bien (contrat ACT-02 / ACT-06).
- Observation visuelle appareil non garantie sans ADB.

---

## 8. Verdict

**Objectif V4-ACT-04 satisfait** dans le périmètre vérifié (projection + sous-ligne + tests domaine/contrôleur).

**Arrêt** — V4-ACT-05 non engagé.
