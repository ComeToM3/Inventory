# V4-14-C7 — Reconception du mécanisme de défilement hiérarchique

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c7`  
**Nature :** analyse conceptuelle uniquement — **aucune** modification applicative, build, install, ADB ni multimédia  
**Base :** état C6 (`2.0.0+6156` / **8156**) ; consolidations V4-14 C1–C6 ; mécanismes de scroll Inventory  
**Statut C6 :** réception utilisateur **non conforme** (voir §6)

---

## 1. Limites structurelles de l’approche actuelle

C6 a correctement **séparé** le parent (bande haute hors scroll) du parcours (bande basse). Le moteur reste toutefois `InventoryCompactRoulette` → `ListWheelScrollView`.

| Limite | Conséquence |
|---|---|
| Modèle cylindrique / sélection toujours au **centre** du viewport | Pour coller « une ligne de sélection », il faut `viewportHeight = itemExtent` : fenêtre étroite, sensation de roulette « trouée », peeks et gestes peu naturels dans une fiche scrollable |
| Compétition gestuelle avec le `ScrollView` de fiche | Déjà documentée (C1–C5) ; ListWheel n’est pas le même contrat que les listes linéaires des arbres |
| Physique / snap propres au wheel | Amortissement C4, overlays C5, offset échoué : chaîne de **correctifs locaux** autour d’un mauvais modèle pour ce besoin |
| `InventoryCompactRoulette` optimisé pour d’autres usages | Valorisation, rappels, Actions — besoins de **roulette compacte**, pas de sélecteur hiérarchique contextuel |

**Conclusion :** le besoin n’est pas « une roulette », c’est un **sélecteur hiérarchique à défilement vertical continu** avec contexte parental. Persister sur ListWheel prolonge les consolidations sans résoudre la cause.

---

## 2. Solutions techniques envisageables

### A — Poursuivre ListWheel / `InventoryCompactRoulette`

- **Avantage :** code déjà branché ; tactile partiellement acquis.  
- **Limites :** modèle inadapté ; risque de nouvelles compensations.  
- **Complexité :** faible à court terme, **élevée** en dette.  
- **Verdict :** non recommandée pour C7+.

### B — `PageView` vertical (une page = une position)

- **Avantage :** API simple, snap natif.  
- **Limites :** plutôt **page par page** ; suivi doigt continu moins fluide entre indices ; moins idiomatique pour une bande 34 dp.  
- **Complexité :** faible.  
- **Verdict :** possible mais secondaire.

### C — Bande linéaire à crans fixes (`ListView` / scrollable 1D)

Viewport d’**une** hauteur d’item pour la sélection ; liste d’items à hauteur fixe ; physique de snap au relâchement (éventuellement amortie comme C4) ; parent en widget **séparé** au-dessus.

- **Avantage :** même famille que les listes Inventory (arbres) ; déplacement proportionnel au doigt ; pas de centre cylindrique ; pas d’overlay de sélection.  
- **Limites :** il faut un snap « fixed extent » linéaire (pas fourni tel quel par ListWheel) ; soigner la coexistence avec le scroll de fiche (`NotificationListener` / arena).  
- **Complexité :** **moyenne**, localisée au sélecteur Position.  
- **Verdict :** **recommandée**.

### D — Moteur gestuel propriétaire (`GestureDetector` + translation)

- **Avantage :** contrôle total.  
- **Limites :** réinvente fling, snap, accessibilité ; coût élevé.  
- **Complexité :** haute.  
- **Verdict :** seulement si C insuffisant après essai ciblé.

### E — Composant type `CupertinoPicker`

- **Limite :** basé sur ListWheel — mêmes contraintes structurelles.  
- **Verdict :** écarté.

---

## 3. Solution recommandée (principe)

**Sélecteur hiérarchique linéaire à une ligne de sélection + contexte parental fixe.**

```
┌─────────────────────────────┐
│  Parent direct (ou vide)    │  ← hors scroll, mis à jour via _directParentOf
├─────────────────────────────┤
│  Position courante (cran)   │  ← viewport clip = 1 × itemExtent
│  (bande défilante dessous)  │     liste linéaire des candidats DFS
└─────────────────────────────┘
```

**Fonctionnement :**

1. **Parcours** : conserver `listContainmentCandidates` (ordre DFS, admissibilité).  
2. **Défilement** : scroll vertical linéaire des lignes `_ParentTreeRow` (sélection) ; le doigt déplace la bande ; au relâchement, snap sur l’item le plus proche (physique dédiée, éventuellement plafond de côte façon C4).  
3. **Parent** : bande supérieure non scrollable ; stable entre frères ; change à la sélection d’une autre branche.  
4. **Restitution** : une peinture par rôle — pas de second overlay de sélection, pas de fade compensatoire.  
5. **`+` / création** : inchangé sur la bande de sélection.

Aucun changement requis aux autres usages de `InventoryCompactRoulette`.

---

## 4. Conservé / remplacé / supprimé (si réalisation ultérieure)

| Élément | Sort |
|---|---|
| `listContainmentCandidates`, `onChanged`, admissibilité | **Conservés** |
| `_ParentTreeRow`, icônes, couleurs, traits, compteurs | **Conservés** |
| `_directParentOf`, surface 2×34, chrome, `+` | **Conservés** |
| Contexte parental hors scroll (intention C6) | **Conservé** (principe) |
| Moteur ListWheel dans le sélecteur Position | **Remplacé** par scroll linéaire à crans |
| `InventoryCompactRoulette` (ailleurs) | **Conservé** tel quel |
| Overlays de sélection, fades scroll, offsets wheel | **Supprimés** (déjà en voie ; ne pas réintroduire) |
| Physique amortie type C4 | **Réinterprétée** sur le scroll linéaire si besoin |

---

## 5. Complexité et risques résiduels

- Risque principal : **arena gestuelle** fiche ↔ sélecteur (déjà connu) — à traiter avec la même discipline que les arbres (`NotificationListener`, touchSlop local).  
- Accessibilité : sémantique Position / valeur courante à reporter sur le nouveau scrollable.  
- Pas de preuve tactile dans ce mandat — la validation reste au propriétaire après éventuelle réalisation.

---

## 6. Statut de réception V4-14-C6

Réception utilisateur de C6 (`8156`) : **non conforme**.  
Cause retenue pour la suite : mécanisme ListWheel / roulette compacte **structurellement inadapté** au sélecteur hiérarchique contextuel, malgré la séparation parent / position.

Correctif conceptuel : **le présent C7**. Réalisation : **V4-14-C8** (`2.0.0+6157` / **8157**).

---

## 7. Verdict

### **RECOMMANDATION VALIDÉE PAR LE PROPRIÉTAIRE — RÉALISÉE DANS V4-14-C8 — ARRÊT**
