# V4-09-c7 — Qualification intégrale de la cohérence lexicale et graphique

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c7`  
**État produit :** V4 (`2.0.0+6131`)  
**Annexes :** `docs/rapport-v4/_v4-09-c7/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour réception manuelle

---

## 1. Nature de l’intervention

Qualification finale du chantier V4-09 → c6 : **aucune expansion quantitative**.  
Modifications limitées aux corrections justifiées (lexique, overrides trompeurs, orphelins, déduplication dictionnaire).

---

## 2. Méthodes de qualification et limites

| Méthode | Portée | Limite |
|---|---|---|
| Réconciliation structurelle catalogue / overrides / Material | Intégrale, scriptée | Ne mesure pas l’équivalence visuelle perçue |
| Hash SHA-256 des SVG référencés | Intégrale | Unicité technique ≠ unicité visuelle |
| Classification des partages de fichiers | 158 groupes | Jugement « famille justifiée » vs « générique » partiellement heuristique |
| Collisions RAW + gagnant dictionnaire | 209 termes multi-clés | Le dictionnaire n’expose qu’un gagnant ; l’ambiguïté naturelle peut rester utile au sémantique |
| Remaps graphiques ciblés | 157+ clés des dumps les plus trompeurs | Pas une relecture esthétique humaine de chaque glyphe |
| Sondage résolution + tests unitaires | 29 titres + suite `test/core/icons/` | Échantillon, pas couverture de 3 420 termes |
| Planche HTML complète | 1 212 clés | Appréciation humaine requise à ~26–28 px |

**Vérifié automatiquement** : identité 1041+171=1212, absences de fichiers SVG, tests, sondage, gagnants lexicaux ciblés.  
**À apprécier humainement** : reconnaissance naturelle des glyphes partagés (familles shirt/droplet/flame…), pertinence visuelle des remaps, densité du sélecteur manuel.

---

## 3. Réconciliation des indicateurs

### Incohérence c6 clarifiée

Le rapport c6 juxtaposait **1 212** clés, **1 045** overrides et **171** Material.  
Écart : la map d’overrides contenait **4 orphelins** absents du catalogue (`car`, `directions_bike`, `gift`, `sofa`).

| Identité | Calcul |
|---|---|
| Clés catalogue | **1 212** |
| Overrides pointant une clé catalogue | **1 041** |
| Material sans override | **171** |
| **1041 + 171** | **= 1 212** |
| Orphelins overrides (après c7) | **0** |

### État quantitatif reproductible (après c7)

| Indicateur | Valeur | Sens |
|---|---:|---|
| Clés catalogue | 1 212 | Entrées sélectionnables / résolubles |
| Concepts matériels représentés | 1 212 | Une clé = un concept catalogue (pas forcément un glyphe unique) |
| Overrides SVG (dans catalogue) | 1 041 | Lucide / Phosphor / Tabler / original |
| Ressources fichiers SVG distincts (hash) | **627** | Unicité de contenu binaire |
| Clés Material distinctes (IconData) | **171** | Aucun partage IconData entre elles |
| **Représentations distinctes (hash + Material)** | **798** | Proxie technique de diversité |
| Groupes de partage SVG | **158** | Même fichier pour ≥2 clés |
| Clés impliquées dans un partage | **572** | Dont familles justifiées + résiduels |
| Entrées lexicales dictionnaire | **3 420** | Une entrée / terme normalisé |
| Collisions RAW classifiées | **209** | Multi-clés dans le générateur ; dict = 1 gagnant |

**Ne pas assimiler** hash unique ⇔ glyphe visuellement unique : deux SVG différents peuvent se ressembler ; un même SVG partagé peut être justifié (famille « liquides », « vêtements »).

Script de référence : `tool/qualify_c7.py`, `indicateurs-reconciles.json`.

---

## 4. Qualification lexicale

### Étendue

- Revue du générateur `RAW` (1 266 lignes) et du dictionnaire généré (3 420 termes).
- **211 → 209** collisions multi-clés classifiées (`qualification-collisions-lexicales.tsv`).
- Correction du mode de déduplication : **first-wins → boost maximal** (`gen_icon_dictionary.py`, marqueur V4-09-c7).

### Traitement des collisions

| Classe | Nb | Traitement |
|---|---:|---|
| `resolved_by_boost` | 163 | Gagnant unique dans le dict via boost (dont bloc prefer c7) |
| `historic_vs_expansion` | 40 | Concurrence clé historique vs `lu_*` ; gagnant dict documenté |
| `near_synonym_keys` | 4 | Deux clés quasi synonymes (ex. bicycle / pedal_bike) — conservé |
| `natural_hypernym` | 2 | Hyperonyme (ex. meat) — ambiguïté naturelle / sémantique |

### Associations corrigées (exemples vérifiés)

| Terme | Avant | Après |
|---|---|---|
| bacon | meat | **bacon** |
| banane | fruit | **lu_banana** |
| bibliothèque | library_books | **bookshelf** |
| jardin d'hiver | greenhouse ∩ conservatory | **greenhouse** seul (+ orangerie pour conservatory) |
| Ancres c5–c6 | drill, coffee_maker, charger… | **conservées** |

32 termes retirés de clés non préférées ; 40 lignes prefer boost 5 ajoutées.

### Ambiguïtés résiduelles justifiées

- Hyperonymes (`meat` / coupes).
- Paires de clés historiques proches (`attic` / `attic_space`).
- Termes polysémiques (`basket` panier vs sport) : un seul gagnant dict ; le contexte titre reste du ressort du résolveur sémantique existant (**non refondu**).

---

## 5. Qualification graphique

### Constat initial

Sur 136 groupes partagés (557 clés), les dumps les plus trompeurs étaient :

- `circle.svg` (19) — ballons, outils, aliments…
- `droplet.svg` (18), `footprints.svg` (17), `shirt.svg` (16), `square.svg` / `minus.svg` (16)…

### Corrections

- **4 overrides orphelins** retirés.
- **157+ réassignations** vers stems plus spécifiques (Lucide) ou original `racket.svg`.
- `circle.svg` réduit à 3 clés rondes plausibles (cotton_pads, tortilla, induction_cooktop).
- Instruments : `drum` / `music-2..4` au lieu du dump `music.svg`.
- Distinct technique : **791 → 798**.

### Classification des partages résiduels

Voir `qualification-partages-graphiques.tsv` :

| Jugement | Signification |
|---|---|
| `shared_family_justified` | Famille conceptuelle (liquides, vêtements, câbles, lames, flammes cuisine…) |
| `shared_concept_pair_justified` | Paire volontaire (ex. deux raquettes → `racket.svg`) |
| `generic_residual_human_review` | Formes encore génériques (square/minus/slash/cylinder…) — **appréciation humaine** |
| `shared_review` | Partage à valider visuellement sur la planche |

Aucune réduction arbitraire du nombre de clés. Les clés historiques et choix manuels restent valides.

---

## 6. Comparatif avant / après

| Indicateur | Avant c7 | Après c7 |
|---|---:|---:|
| Overrides orphelins | 4 | **0** |
| Identité catalogue | 1045+171 ≠ 1212 | **1041+171 = 1212** |
| SVG uniques (hash) | 620 | **627** |
| Distinct (hash+Material) | 791 | **798** |
| Dédup dictionnaire | first-wins | **boost-max** |
| Collisions RAW classifiées | ~245 (c6, non classées) | **209 classées** |
| Sondage résolution | 29/29 | **29/29** (non-régression) |
| Tests `test/core/icons/` | OK | **11/11 OK** |

Détails : `_v4-09-c7/exemples-comparatifs.md`.

---

## 7. Acquis préservés

- Chaîne V4-09 → c6 (linguistique affichage ≠ interprétation, sémantique objet-over-usage, abstention `ou`, mesures « 45 L », licences commerciales, local-only).
- Pas de refonte des mécanismes linguistiques / sémantiques au-delà de la **génération** du dictionnaire.
- Clés historiques non renommées ; overrides manuels utiles conservés.

---

## 8. Limites restantes

1. **798 distincts techniques** ≠ certification d’unicité visuelle humaine.
2. **~158 partages** restent, majoritairement en familles ; un sous-ensemble générique demande revue manuelle sur la planche.
3. **40 collisions** historic vs `lu_*` : le dict a un gagnant, mais deux concepts catalogue coexistent (sélection manuelle).
4. Planche Material affiche le **nom IconData**, pas le glyphe Material rendu (limite HTML hors Flutter).

---

## 9. Arrêt

Livraison du rapport et des annexes. **Aucun chantier suivant engagé.**

---

## Annexes

| Fichier | Contenu |
|---|---|
| `_v4-09-c7/planche-catalogue-complet.html` | Planche **complète** 1 212 clés |
| `_v4-09-c7/qualification-collisions-lexicales.tsv` | Classification collisions |
| `_v4-09-c7/qualification-partages-graphiques.tsv` | Classification partages SVG |
| `_v4-09-c7/indicateurs-reconciles.json` | Compteurs reproductibles |
| `_v4-09-c7/sondage-resolution-automatique.tsv` | Non-régression résolution |
| `_v4-09-c7/exemples-comparatifs.md` | Avant / après |
| `_v4-09-c7/qualification-stats.json` | Journal d’exécution qualify_c7 |
