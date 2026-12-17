# V4-14-R01-C1 — Qualification du sélecteur en environnement défilant

**Date :** 12 décembre 2026  
**Identifiant :** `v4-14-r01-c1`  
**Laboratoire :** `proto/v4-14-r01-selecteur-hierarchique/`  
**Inventory :** **non modifié** · intégration **non engagée** · **pas** d’install Motorola  
**APK labo :** `dist/proto/v4-14-r01-c1-selecteur-fiche-defilante-debug.apk`  

---

## 1. Préservation de la référence R01

| Entrée hub | Rôle |
|---|---|
| **R01 — Référence (inchangée)** | Composition R01 : parent = légende **dans** chaque ligne défilante (`R01ReferenceSelector`) |
| **R01-C1 — Fiche défilante** | Évolution étudiée : parent **fixe hors scroll** + fiche fictive |

Comparaison possible à tout moment depuis le hub (`lib/main.dart`).

---

## 2. Composition C1 retenue

```
┌─────────────────────────────┐
│  Appartement                │  ← bande parent FIXE (hors ListView)
├─────────────────────────────┤
│  Chambre (2)                │  ← ListView native à crans (positions seules)
└─────────────────────────────┘
```

| Distinguer | Traitement C1 |
|---|---|
| Stabilité **informationnelle** | Parent dérivé de la sélection (`parentOf`) |
| Stabilité **visuelle** entre frères | Libellé parent **immobile** tant que `parentId` est inchangé |
| Racine | Bande parent hauteur 0 ; Inventaire centré dans le cran |
| Masquage / superposition / découpe | Pas d’overlay sur les lignes en mouvement ; parent adjacent, pas découpé |

---

## 3. Coexistence des défilements

Fiche fictive = `SingleChildScrollView` long (champs + blocs).

**Mécanisme :** `Listener` sur le sélecteur → `onPointerDown/Up/Cancel` bascule la physique de fiche entre `ClampingScrollPhysics` et `NeverScrollableScrollPhysics`.  
Notifications de scroll du sélecteur absorbées (`return true`).

Pas de recognizer eager, pas de plaques opaques, pas de clip dynamique mid-champ (mécanismes rejetés côté Inventory).

---

## 4. Vérifications — démontré vs à réceptionner

| Critère | Démontré (tests / analyze) | À réceptionner (usage) |
|---|---|---|
| Suivi continu du doigt + snap | **oui** (drag → offset sélecteur ↑) | confort tactile |
| Parcours DFS bidirectionnel | **oui** (échantillon + scroll) | fluidité perçue |
| Indépendance fiche / sélecteur | **oui** (offset fiche ≈ 0 pendant geste) | appareil réel |
| Parent visuel stable entre frères | **oui** (`Appartement` reste affiché) | jugement ergonomique |
| Transitions de branche | **oui** (header suit `parentOf`) | jugement |
| Racine centrée | **implémenté** | jugement |
| Analyze / tests | OK · **5 PASS** | — |

---

## 5. Comment éprouver (labo)

```bash
cd proto/v4-14-r01-selecteur-hierarchique
flutter run -d windows   # ou chrome / émulateur
# Hub → « R01-C1 — Fiche défilante + parent fixe »
# Comparer avec « R01 — Référence »
```

**Motorola :** non installé (mandat : autorisation explicite requise).

---

## 6. Limites restantes

- Compétition gestuelle réelle sur appareil tactile non réceptionnée ici.
- Pas d’icônes / traits Inventory (labo).
- `AnimatedSize` sur la bande parent à l’entrée/sortie de racine : transition courte, à juger.
- Intégration fiche Inventory : hors mandat.

---

## 7. Verdict

### **PISTE C1 DÉMONTRÉE EN LABO (TESTS) — EN ATTENTE DE VALIDATION PROPRIÉTAIRE — ARRÊT**
