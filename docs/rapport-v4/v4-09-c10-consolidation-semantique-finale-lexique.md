# V4-09-c10 — Consolidation sémantique finale du lexique

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c10`  
**État produit :** V4 (`2.0.0+6131`)  
**Annexes :** `docs/rapport-v4/_v4-09-c10/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — clôture du chantier V4-09 sous réserve de réception utilisateur

---

## 1. Anomalies examinées — état initial effectif

Toutes les anomalies signalées étaient **encore présentes** dans le dépôt post-c9 :

| Désignation | Association initiale | Problème |
|---|---|---|
| Hache à bois, cognée, hachette | `lu_pickaxe` | Hache ≠ pioche |
| Scie égoïne | `circular_saw` | Égoïne ≠ scie circulaire |
| Télécommande universelle / tv | `tv` | Télécommande ≠ téléviseur |
| Ventilateur sur pied / de table | `ceiling_fan` | Pied/table ≠ plafond |
| Ciseaux à ongles | `nail_clipper` | Ciseaux ≠ coupe-ongles |
| Épinglette | `lu_tree_pine` | Confusion avec épinette |

Retraits c9 réexaminés (absents du dictionnaire) : roman, essai, ouvrage, tome, volume, homepod, echo dot.

Catalogue graphique : **inchangé** (1 212 clés).

---

## 2. Associations corrigées, rétablies ou non retenues

### Corrigées

| Termes | Avant → Après | Justification |
|---|---|---|
| hache, hachette, hache à bois, cognée | `lu_pickaxe` → **`hand_saw`** | Meilleure représentation disponible (`axe.svg` via override `hand_saw`) |
| scie égoïne, scie egohine | `circular_saw` → **`hand_saw`** | Concept scie à main |
| ventilateur sur pied / de table | `ceiling_fan` → **`air`** | Ventilateur portable / sur pied |
| ciseaux à ongles | `nail_clipper` → **`scissors`** | Famille ciseaux ; `coupe-ongles` reste sur `nail_clipper` |
| épinglette, epinglette | `lu_tree_pine` → **`badge`** | Bijou / pin ; `épinette` reste conifère |

### Non retenues

| Termes | Décision | Justification |
|---|---|---|
| télécommande universelle, télécommande tv | Retrait sans réassociation | Aucune clé / glyphe « remote » au catalogue ; l’association à `tv` était trompeuse |

### Rétablies (pertinence conceptuelle ≠ synonymie stricte)

| Termes | Clé | Justification |
|---|---|---|
| roman, essai | `menu_book` | Désignations naturelles d’un livre |
| ouvrage, tome, volume | `book` | Unités / formes de livre |
| homepod | `speaker` | Famille d’enceintes intelligentes (boost lexical pour le camelCase protégé) |
| echo dot | `speaker` | Idem (expression multi-mot) |

Marques généralistes nues (DeWalt, Dyson… seules) : **non rétablies** — elles n’identifient pas à elles seules le type d’objet.

### Non-régressions vérifiées

pioche → `lu_pickaxe` ; scie circulaire → `circular_saw` ; ventilateur de plafond → `ceiling_fan` ; coupe-ongles → `nail_clipper` ; épinette → `lu_tree_pine`.

Relevé : `_v4-09-c10/releve-corrections.tsv`.

---

## 3. Résultats comparatifs de reconnaissance

Annexe : `sondage-consolidation.tsv`, `exemples-comparatifs.md`.

| Titre | Résolution c10 |
|---|---|
| Hache à bois / Cognée / Scie égoïne | `hand_saw` |
| Télécommande universelle | ≠ `tv` (abstention) |
| Ventilateur sur pied | `air` |
| Ciseaux à ongles / Coupe-ongles | `scissors` / `nail_clipper` |
| Épinglette / Épinette | `badge` / `lu_tree_pine` |
| Roman / Ouvrage | `menu_book` / `book` |
| HomePod / Echo Dot | `speaker` |

**Tests :** `flutter test test/core/icons/` → **14/14** OK  
(dont `icon_c10_consolidation_sondage_test.dart`).

Dictionnaire : **3 550** entrées, **1 212** clés couvertes.

---

## 4. Acquis préservés

- Catalogue et overrides graphiques c6–c7.
- Enrichissements lexicaux c8 et qualification c9 (redondances, marques nues généralistes, corrections instruments/soup/sécheuse…).
- Titres utilisateur intacts ; fiches biens inchangées ; local-only.
- Mécanismes `TitleLinguistics` / `InventoryIconResolver` non refondus.

---

## 5. Limites résiduelles

- `hand_saw` et `hacksaw` partagent le glyphe `axe.svg` : favorable pour la hache, approximatif pour la scie égoïne (pas de glyphe scie à main distinct au catalogue).
- Pas de télécommande graphique : titres « télécommande… » n’élisent plus d’icône spécifique.
- `air` et `ceiling_fan` partagent `fan.svg` : distinction conceptuelle lexicale, similarité visuelle.
- « volume » peut rester ambigu hors contexte livre (accepté comme désignation naturelle de livre).
- Pas d’extraction commerciale dans les fiches.

---

## 6. Verdict de clôture V4-09

**Objectif c10 satisfait dans le périmètre vérifié.**

Le chantier **V4-09** (c1 → c10) est **clos sur le plan d’exécution**, sous réserve de réception utilisateur : couverture conceptuelle et lexicale consolidée, anomalies sémantiques ciblées corrigées, diversité naturelle des désignations rétablie là où elle sert la compréhension de l’objet matériel, sans expansion générale ni refonte.

**Arrêt** à la livraison du présent rapport — pas d’engagement du chantier suivant.
