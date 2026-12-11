# V4-09-c4 — Expansion de la couverture conceptuelle et graphique

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c4`  
**État produit :** V4 (`2.0.0+6131`)  
**Orientations :** consolidation §6 et §7 (couverture), sans refonte linguistique ni sémantique  
**Planche :** `docs/rapport-v4/_v4-09-c4/planche-expansion.html`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour réception manuelle

---

## 1. Couverture initiale et potentiel

| Indicateur | Avant c4 |
|---|---:|
| Clés catalogue | 351 |
| Représentations distinctes | 351 |
| Entrées lexicales | 1 664 |
| Overrides SVG | 92 (Phosphor + 23 originaux) |

Potentiel observé : familles encore génériques (sacs outdoor, petit électro, outillage fin, bureau, entretien) et quelques associations lexicales trompeuses (chargeur → batterie, sac de couchage → tente, sac de randonnée → sac générique, cafetière → grain de café). Les dépôts Phosphor distants utilisés auparavant n’ont pas répondu (404) : l’expansion graphique nouvelle est donc **originale locale**, le stock Phosphor déjà vendored est conservé.

---

## 2. Domaines et familles enrichis

+51 concepts, notamment :

- **Outdoor / bagagerie :** sac de randonnée, sac de couchage, lampe frontale, boussole, thermos, hamac, casque, sac isotherme, sardines
- **Électro / énergie :** chargeur, bouilloire, grille-pain, ampoule, rallonge, multiprise
- **Outillage :** perceuse-visseuse, pelle, pinces, mètre, niveau, arrosoir
- **Cuisine :** planche à découper, miel, confiture, céréales
- **Soin / bébé :** premiers soins, brosse à dents, biberon
- **Bureau / média :** ciseaux, stylo, agrafeuse, cahier, enveloppe, micro, trépied, jumelles, webcam, SSD externe, mesh
- **Maison :** miroir, réveil, vélo, machine à coudre, lessive, éponge, sacs poubelle, porte-clés

---

## 3. Ressources graphiques

| Source | Rôle dans c4 |
|---|---|
| Material (repli catalogue) | Clés sélectionnables ; affichage réel via override |
| Phosphor Light déjà vendored (MIT) | Conservé pour les remplacements c1 |
| SVG originaux Inventory | **52** fichiers (dont refonte cafetière) — `tool/write_c4_original_icons.py` |

Chaque nouvelle clé a un SVG **propre**. `coffee-bean.svg` (plus référencé) a été retiré.

---

## 4. Évolution quantitative

| Indicateur | Avant | Après | Δ |
|---|---:|---:|---:|
| Clés catalogue | 351 | **402** | +51 |
| Représentations distinctes | 351 | **402** | +51 |
| Entrées lexicales | 1 664 | **1 804** | +140 |
| Overrides SVG | 92 | **143** | +51 |

Groupes Material partagés parmi les clés **sans** override : 0 (inchangé).

---

## 5. Corrections ponctuelles

| Problème | Avant | Après |
|---|---|---|
| Cafetière | glyphe grain de café | `coffee_maker.svg` (machine) ; clé inchangée |
| Chargeur | terme sur `battery` | clé `charger` |
| Sac de randonnée | `shopping_bag` | `hiking_pack` (expression lexicalisée) |
| Sac de couchage | `camping` (tente) | `sleeping_bag` |

`perceuse` reste `construction` (acquis c3). Grille-pain retiré du générique `restaurant` au profit de `toaster`.

---

## 6. Résolution automatique (échantillon)

| Titre | Clé |
|---|---|
| Sac de randonnée 45 L | `hiking_pack` |
| Sac de couchage | `sleeping_bag` |
| Chargeur USB-C | `charger` |
| Cafetière | `coffee_maker` |
| Bouilloire / vélo / boussole | clés dédiées via le dictionnaire régénéré |

Mécanismes c2/c3 non refondus : nouvelles expressions multi-mots profitent du bonus de phrase existant.

---

## 7. Acquis, limites, verdict

**Préservés :** clés historiques, choix manuels, linguistique, scores sémantiques, Phosphor MIT local, titre stocké.

**Limites :** glyphes originaux volontairement simples (lisibles ~28 px, pas un jeu d’icônes commercial) ; Phosphor complémentaire non ré-approvisionné (404) ; certains concepts restent des approximations (ex. perceuse générique chantier) ; pas de contexte parent au-delà de `NodeType`.

**Preuves :** `flutter analyze` catalogue OK ; `flutter test test/core/icons/` OK.

**Verdict :** couverture élargie de façon substantielle et exploitable par le sélecteur et le résolveur. Réception manuelle via la planche HTML.

Chantier suivant non engagé.
