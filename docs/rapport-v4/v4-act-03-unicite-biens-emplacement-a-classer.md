# V4-ACT-03 — Unicité des biens et emplacement système « À classer »

**Date :** 14 décembre 2026  
**Identifiant :** `v4-act-03`  
**Mandat :** V4-ACT-03  
**Base :** V4-ACT-02 · contrats §3.6–§3.7  
**Version :** `2.0.0+6173`  
**Nature :** développement domaine + adaptations UI/tests strictement nécessaires  

---

## 1. Références actualisées

| Document | Mise à jour |
|---|---|
| `docs/v4-contrats-actions-rappels.md` | R1–R5 clos ; libellé **À classer** ; protections ; clé de comparaison |
| `docs/rapport-v4/v4-act-02-…md` | §5 R1–R5 marqués clos |
| `docs/invetory-v4.md` | Mention « À classer » vide hors projection / arbre |
| `Inventory-UX-Principles.md` | inchangé (déjà aligné ACT-02) |

**R3** (triple clic sœur inline) : formalisé uniquement — **développement = V4-ACT-06**.

---

## 2. Mécanismes réutilisés

| Mécanisme | Usage |
|---|---|
| `TitleLinguistics.normalize` | Clé d’unicité (casse / accents / espaces) |
| `InventoryName.normalizeForStorage` | Forme enregistrée intacte |
| `PermanentRoots` / ids UUID stables | Modèle pour `SystemLocations` |
| `getChildren` / `reorderSiblings` / garde-fous racines | Étendus à « À classer » |
| Messages d’erreur fiche / swipe / acquisition | Codes `duplicateGoodsName` / `systemLocationProtected` |

---

## 3. Développements effectués

### 3.1 Unicité des noms (Biens)

- `InventoryName.uniquenessKey` → `TitleLinguistics.normalize` (**sans** sémantique / synonymes / fuzzy).
- `_requireUniqueGoodsName` / `findGoodsNameConflict` dans `InventoryEngine`.
- Appliqué à : `createNode`, `renameNode`, `_writeItemDetails`, `_createGoodsContextNode`, acquisition Biens, conversion location→contenant / changement de kind.
- Portée : `item` + `item_container` dans `space = goods` uniquement.
- Exception `duplicateGoodsName` avec `conflictNode` + `conflictLocationLabel` pour présentation future (ACT-05).

### 3.2 Emplacement système « À classer »

- `lib/core/domain/system_locations.dart` — id `…000020`, nom fixe.
- `ensureUnfiledGoodsLocation` / `resolveAutomaticGoodsParentId` (préparation ACT-05).
- Visibilité : filtré dans `getChildren` et recherche s’il est vide.
- Ordre : `siblingOrder = 0` ; pin lors de `reorderSiblings` sous Inventaire.
- Protections : rename / move / delete / convert → `systemLocationProtected`.
- UI : swipe / drag / triple-clic sibling désactivés ; fiche nom/position verrouillés.

### 3.3 Hors périmètre (non développés)

Projection Actions, fiche Action, FAB, swipe « Créer une action », indicateur vert, parcours ACT-05/06.

---

## 4. Règle exacte de comparaison (R5)

```text
uniquenessKey(name) = TitleLinguistics.normalize(name)
```

- Minuscules, repli d’accents, compression d’espaces (et assouplissement ponctuation déjà présent dans `normalize`).
- **Pas** d’`interpret` / jetons élargis / abréviations productives / orthographe approximative.
- Le titre stocké reste le texte saisi (après `normalizeForStorage` : trim + longueur).

---

## 5. Doublons historiques

- Aucune fusion, suppression ni renommage automatique.
- Un nœud **déjà** `item` / `item_container` peut réenregistrer le **même** clé d’unicité (tolerate coexistence).
- Toute **création** ou **renommage vers** une clé déjà prise par un autre id actif est refusée.
- Entrer dans le domaine d’unicité (ex. emplacement → contenant) vérifie toujours la collision.

---

## 6. Parcours couverts par l’unicité

| Parcours | Couvert |
|---|---|
| Fiche Biens créer / enregistrer | Oui |
| Création rapide arbre (triple clic) | Oui (via `createNode`) |
| Renommage rapide arbre | Oui |
| Acquisition → nouveau bien Biens | Oui |
| `createActionWithNewGoodsContext` (domaine) | Oui |
| Conversion kind / location→contenant | Oui |
| Stock / À acheter / emplacements / titres d’actions | Non |

---

## 7. Propriétés « À classer »

| Propriété | Statut |
|---|---|
| Enfant d’Inventaire | Oui |
| Id stable unique | `SystemLocations.unfiledGoodsId` |
| Première position si visible | Oui |
| Invisible si vide | Oui |
| Réapparition si contenu | Oui |
| Protégé rename/delete/move/convert | Oui |
| Pas d’indicateur non-consulté | N/A (indicateur = ACT-07) ; emplacement exclu par contrat |
| Contenu : comportements ordinaires | Oui (déplacement hors / consultation) |

---

## 8. Incidences sur l’existant

| Zone | Adaptation |
|---|---|
| Sélecteur de position | Hérite de `getChildren` (masque « À classer » vide) |
| Comptage / arbre | Idem |
| Recherche | Masque « À classer » vide |
| Sauvegarde / restauration | Nœud normal à id stable ; pas de migration schéma ; ensure réaffirme invariants |
| Tests purchase / search | Homonymes Biens retirés ou scénarios adaptés à l’unicité |

---

## 9. Qualification

| Vérification | Résultat |
|---|---|
| `goods_name_uniqueness_and_unfiled_test.dart` | **PASS** |
| `inventory_engine_test` / `purchase_engine_test` (adaptés) | **PASS** |
| `tree_gesture_and_geometry_test` | **PASS** |
| `dart analyze` (fichiers touchés) | OK (warning import corrigé) |
| Build APK debug `2.0.0+6173` | **OK** — `build/app/outputs/flutter-apk/app-debug.apk` |
| Install appareil | **Non réalisé** — aucun appareil ADB (`adb_inventory.py devices` → none) |

Niveaux : **implémenté** · **compilé** · **testé** (domaine) · **non installé** (pas d’appareil).

---

## 10. Livraison

| Élément | État |
|---|---|
| Code / tests / docs | Livrés dans le working tree |
| APK | `2.0.0+6173` debug build local |
| Schéma SQLite | **23** inchangé (pas de nouvelle colonne) |
| Backup format | Inchangé (nœud système = ligne `nodes`) |
| Install / observation visuelle | Différée — pas d’appareil connecté |

---

## 11. Limites

- L’UI d’association explicite d’un homonyme (hors message d’erreur) relève d’**ACT-05**.
- Acquisitions Biens successives du même libellé de besoin sont **refusées** tant qu’un bien homonyme existe (comportement conforme §3.6 ; parcours d’association explicite ultérieur).
- R3 non implémenté (ACT-06).

---

## 12. Verdict

**Objectif V4-ACT-03 satisfait** dans le périmètre : unicité Biens, emplacement système « À classer », API `resolveAutomaticGoodsParentId`, références R1–R5 actualisées, tests domaine verts.

**Arrêt** — V4-ACT-04 non engagé.
