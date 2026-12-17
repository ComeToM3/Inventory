# V4-14-C4 — Qualification du contenu et rétablissement du parcours hiérarchique des roulettes de position

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c4`  
**Base :** V4-14-C3 `2.0.0+6148` (réception non conforme — parcours perçu Inventaire/Garage seulement)  
**Livré / installé :** `2.0.0+6149` · Motorola arm64 **8149** (ADB USB)  
**APK :** `dist/android/inventory-v4-14-c4-parcours-hierarchique-roulettes-2.0.0+6149-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25) — **aucune modification des données utilisateur**  
**Annexes :** `docs/rapport-v4/_v4-14-c4/`  
**Références :** V4-14…C3 ; `listContainmentCandidates` ; contrats `canContain`

---

## 1. Hiérarchie réellement présente (Motorola)

Arbre Biens observé (a11y) :

| Nœud | Compteur |
|---|---|
| Inventaire | (2) |
| Appartement | (3) |
| Chambre | (3) |
| Support De Guitare | (1) |
| Table Assis Debout | (3) |
| Cuisine | (1) |
| Balcon | (1) |
| Garage | (1) |
| + feuilles (Table Basee, etc.) | — |

Alignée sur la structure de référence utilisateur (Support = Support De Guitare). **Table Assis Debout** est un contenant supplémentaire sous Chambre, présent dans les données.

---

## 2. Positions admissibles vs candidats vs parcours

Mécanisme : `InventoryTreeController.listContainmentCandidates` — DFS des nœuds `type.canContain` (`location` + `itemContainer`).  
Contexte exercé : fiche **Nouveau bien** / Contenant ( `forChildType = itemContainer` ), `allowRoot: false`.

| Élément | Admissible ? | Dans la roulette ? | Accessible au défilement cran/cran ? |
|---|---|---|---|
| Inventaire | oui | oui | oui |
| Appartement | oui | oui | oui |
| Chambre | oui | oui | oui |
| Support De Guitare | oui (contenant) | oui | oui |
| Table Assis Debout | oui (contenant) | oui | oui |
| Cuisine | oui | oui | oui |
| Balcon | oui | oui | oui |
| Garage | oui | oui | oui |
| Feuilles (Table Basee, Livres, Voiture…) | **non** (`canContain: false`) | non | — exclusion **légitime** |

**Inventaire n’est pas omis** ici (contrairement au cas `forChildType == item` sur Biens, qui exclut la racine permanente — hors du contexte Contenant exercé).

Parcours **exercé** (Motorola, a11y) :

`Inventaire → Appartement → Chambre → Support De Guitare → Table Assis Debout → Cuisine → Balcon → Garage`

Inverse : même séquence complète.

---

## 3. Causes démontrées des anomalies de réception C3

| Observation utilisateur | Cause |
|---|---|
| « Seuls Inventaire et Garage » | **Pas une absence de candidats.** Un fling balistique (`BouncingScrollPhysics`) saute plusieurs crans : preuve C3 sur le même appareil, un flick Inventaire → **Garage** direct. |
| Contenu manquant | **Infirmé** : les 8 contenants/locations sont dans la roue et sélectionnables cran par cran. |

Ce n’est donc **pas** un défaut d’admissibilité ni une donnée absente.

---

## 4. Correction réalisée

- Paramètre `dampenBallistic` sur `InventoryCompactRoulette` (défaut `false` — non-régression des autres roulettes).
- Roulette de position : `dampenBallistic: true` → `_DampedFixedExtentScrollPhysics` qui annule la **côte balistique** (`createBallisticSimulation(…, 0)`), pour forcer un snap sur l’item le plus proche après le geste plutôt qu’un saut de toute la branche.
- Présentation C1/C3 inchangée (overlay parental, `+` hors ListWheel, items vides sans InkWell).

Après C4, le même geste ADB « hard fling » aboutit à **Table Assis Debout** (avance limitée par la course du drag), plus à Garage en un seul flick — le parcours cran/cran reste complet.

---

## 5. Preuves (appareil physique)

| Preuve | Résultat |
|---|---|
| Install 8149 | Success · données préservées |
| Parcours avant/avant (C3) + C4 | 8/8 positions dans les deux sens |
| Parents | `_v4-14-c4/12` Inventaire/Appartement · `13` Appartement/Chambre · `14` Chambre/Support · + Cuisine/Balcon/Garage |
| Racine | ligne haute vide (`10-c4-inventaire.png`) |
| `+` / Créer un emplacement | présent en fin de parcours |
| Fling C3 vs C4 | C3 : → Garage ; C4 : n’atteint plus la fin de liste en un flick |

---

## 6. Non-régression

- Autres roulettes : `dampenBallistic` défaut `false`.
- Données utilisateur intactes.
- V4-RAP / acquis parallèles non touchés dans ce mandat.

---

## 7. Limites

- Un **glissement long** (doigt qui parcourt plusieurs extents pendant le drag) avance toujours plusieurs crans — normal ; la correction cible la **côte** après relâchement.
- Feuilles non contenantes volontairement absentes de la roulette.
- Table Assis Debout apparaît en plus du scénario nominal utilisateur (donnée réelle).

---

## 8. Verdict

### **CONTENU COMPLET DÉMONTRÉ — PARCOURS 8/8 BIDIRECTIONNEL SUR MOTOROLA — FLING BALISTIQUE AMORTI — INSTALLÉ 8149 — RÉCEPTION UTILISATEUR NON CONFORME (FLUIDITÉ)**

Réception utilisateur : le parcours et le contenu étaient accessibles, mais le défilement pendant le maintien du contact manquait de continuité visuelle (remplacements perçus comme abrupts). Correctif de fluidité : **V4-14-C5** (`2.0.0+6153`).

**Arrêt du mandat C4** — poursuite sous C5.
