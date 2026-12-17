# V4-14-R01-C2 — Finalisation fonctionnelle et ergonomique du sélecteur hiérarchique

**Date :** 12 décembre 2026  
**Identifiant :** `v4-14-r01-c2`  
**Mandat :** Finalisation laboratoire R01  
**Laboratoire :** `proto/v4-14-r01-selecteur-hierarchique/`  
**Inventory :** **non modifié** · intégration **non engagée** · **pas** d’install Motorola  
**APK labo :** `dist/proto/v4-14-r01-c2-selecteur-hierarchique-debug.apk`  

---

## 1. Références préservées

| Entrée hub | Rôle |
|---|---|
| **R01-C2 — Solution retenue (fiche)** | Candidat final réceptionnable |
| **R01 — Référence** | Composition initiale (parent dans chaque ligne) |
| **R01-C1 — Piste comparative** | Parent fixe + fiche défilante (étape C1) |

Sources R01 / R01-C1 inchangées ; C2 ajouté à côté.

---

## 2. Solution retenue (C2)

```
┌─────────────────────────────┐  84 dp
│  Appartement                │  ← parent FIXE (IgnorePointer, 36 dp)
├─────────────────────────────┤
│  Chambre (2)                │  ← cran de sélection (48 dp)
└─────────────────────────────┘
```

| Objectif | Traitement C2 |
|---|---|
| Défilement natif continu / bidirectionnel | `ListView` + `SnapExtentScrollPhysics` |
| Suivi du doigt sans interruption | Mise à jour index / clip / lock via `ValueNotifier` — **pas** de `setState` qui reconstruit le `ListView` |
| Parcours DFS complet | Une ligne = une position admissible ; padding haut constant |
| Parent stable entre frères / actualisé hors branche | Bande hors scroll, dérivée de `parentOf(sélection)` |
| Pas de masquage / superposition / découpe gênante | Au repos : clip sur le cran ; pendant le geste : clip levé ; parent hors liste |
| Indépendance fiche / sélecteur | `Listener` → `ValueNotifier` → `NeverScrollableScrollPhysics` sur la fiche **sans** rebuild du sélecteur |
| Racine Inventaire centrée | Liste opacity 0 + libellé centré pleine surface (pas de plaque opaque) |
| Snap au relâchement | Physique à crans + `animateTo` en fin de scroll |
| Surface confortable | **84 dp** (36 + 48) ; zone tactile = carte entière |

Fichiers principaux : `lib/r01_c2_selector.dart`, `lib/r01_c2_form_page.dart`, hub `lib/main.dart`.

---

## 3. Résultats

| Niveau | Résultat |
|---|---|
| Analyse | `flutter analyze` — aucun problème |
| Tests labo | `flutter test` — 8/8 OK (hub, R01, C1, indépendance fiche, parent frères, branche, racine, échantillon) |
| APK | `dist/proto/v4-14-r01-c2-selecteur-hierarchique-debug.apk` (debug, package labo) |
| Install Motorola | **non effectuée** (autorisation non donnée) |
| Observation visuelle appareil | **non réalisée** dans ce mandat |

---

## 4. Limites résiduelles

- Réception ergonomique physique Motorola **en attente** du propriétaire (APK prêt, non installé ici).
- Intégration Inventory **hors périmètre** ; le labo démontre le mécanisme, pas le câblage produit.
- Échantillon hiérarchique réduit (8 nœuds) — suffisant pour qualifier le geste, pas une arborescence réelle Inventory.
- Le clip au repos masque volontairement les lignes hors cran ; pendant le drag elles restent visibles pour le suivi du geste.

---

## 5. Verdict

**Objectif labo satisfait dans le périmètre vérifié (implémenté · analysé · testé · APK produit).**  
Réception utilisateur Motorola et décision d’intégration : hors mandat, à la charge du propriétaire.
