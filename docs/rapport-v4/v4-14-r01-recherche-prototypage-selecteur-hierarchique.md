# V4-14-R01 — Recherche et prototypage indépendant du sélecteur hiérarchique

**Date :** 12 décembre 2026  
**Identifiant :** `v4-14-r01`  
**Nature :** recherche + prototype isolé — **aucune** modification du sélecteur Inventory intégré, des données ni des contrats métier  
**Prototype :** `proto/v4-14-r01-selecteur-hierarchique/`  
**APK (réception indépendante) :** `dist/proto/v4-14-r01-selecteur-hierarchique-debug.apk`  
**Package :** `io.github.cometom3.inventory.proto.hierarchy_selector_r01` (distinct d’Inventory)  

---

## 1. Acquis et difficultés retenus (synthèse)

| Attendu | Difficulté observée (V4-14…C9-C3) |
|---|---|
| Défilement continu suivi du doigt | ListWheel inadapté ; puis ListView dans une fiche scrollable (arena / rebuilds) |
| Parent stable entre frères, à jour hors branche | Bandes / overlays / plaques opaques → masquage et découpes |
| Racine Inventaire lisible | Bande parent vide poussant le libellé |
| Pas de masquage / duplication | Couches compensatoires accumulées |

**Décision R01 :** suspendre l’incrémental sur le composant intégré ; prototyper une composition **autre**.

---

## 2. Besoin (indépendamment de l’implémentation actuelle)

Choisir une position dans une hiérarchie DFS, avec :

- parcours complet et bidirectionnel ;
- suivi naturel du doigt + snap au relâchement ;
- parent direct lisible et **stable entre frères** ;
- transitions de branche compréhensibles ;
- racine sans « ligne parent vide » ;
- une seule surface visuelle, sans double peinture.

---

## 3. Principe du prototype

**Un seul `ListView` natif à `itemExtent` fixe + physique de snap.**

Le contexte parental n’est **pas** une bande / overlay séparée : c’est une **légende dans la même ligne** que la position.

```
┌─────────────────────────────┐
│  Appartement                │  ← parent (caption)
│  Chambre (2)                │  ← position
└─────────────────────────────┘
```

- **Frères** (Chambre / Cuisine / Balcon) : même caption « Appartement » → stabilité.
- **Changement de branche** : la caption change avec l’item.
- **Racine Inventaire** : une seule ligne centrée, sans caption parent.
- Pas de ListWheel, pas d’overlay, pas de clip dynamique, pas de recognizer eager.

---

## 4. Choix techniques

| Choix | Motif |
|---|---|
| Projet Flutter **isolé** sous `proto/` | Zéro couplage au sélecteur Inventory |
| `ListView` + `_SnapExtentScrollPhysics` | Mécanisme natif, un seul scrollable |
| Parent = texte secondaire dans la cellule | Évite bandes / overlays / plaques |
| Viewport = 1 cran (56 dp) | Surface simple à éprouver |
| Package APK distinct | Réception sans écraser Inventory |

---

## 5. Résultats fonctionnels

| Critère | Statut prototype |
|---|---|
| Défilement vertical continu / bidirectionnel | **OK** (ListView natif) |
| Suivi du doigt + snap | **OK** (physique à crans) |
| Parcours DFS complet (échantillon mandat) | **OK** |
| Parent lisible / stable entre frères | **OK** (caption identique) |
| Transitions de branche | **OK** (caption suit l’item) |
| Racine centrée sans ligne parent vide | **OK** |
| Pas d’overlay / duplication de couches | **OK** |
| Tests | `flutter test` — **3 PASS** |
| Analyze | OK |
| APK debug | produit |

---

## 6. Comment réceptionner (indépendant)

```bash
cd proto/v4-14-r01-selecteur-hierarchique
flutter run -d <windows|chrome|emulator>
# ou installer l’APK proto (package distinct) — ne remplace pas Inventory
```

APK : `dist/proto/v4-14-r01-selecteur-hierarchique-debug.apk`

**Non installé sur le Moto Inventory** (référentiel : ne pas substituer / ouvrir une autre app à la place d’Inventory dans la qualification courante). La réception se fait en lançant le prototype séparément.

---

## 7. Limites restantes

- Pas encore de greffe dans la fiche Inventory (compétition avec `InventoryThumbBody` non éprouvée ici — volontaire).
- Pas d’icônes / traits arbre Inventory (sobriété du proto).
- Viewport d’un cran : pendant le geste, peeks partiels normaux (pas de fade).
- Indentation indicative seulement.

---

## 8. Suite

Poursuite laboratoire : **V4-14-R01-C1** (fiche défilante + parent fixe) — la présente référence R01 reste accessible dans le hub du proto.

---

## 9. Verdict

### **PROTOTYPE R01 RÉFÉRENCE CONSERVÉE — SUITE C1 — INTÉGRATION NON ENGAGÉE — ARRÊT**
