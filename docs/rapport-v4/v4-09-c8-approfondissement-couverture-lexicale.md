# V4-09-c8 — Approfondissement de la couverture lexicale des désignations matérielles

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c8`  
**État produit :** V4 (`2.0.0+6131`)  
**Annexes :** `docs/rapport-v4/_v4-09-c8/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour réception manuelle

---

## 1. Couverture initiale et lacunes

| Indicateur | Avant c8 |
|---|---:|
| Clés catalogue | 1 212 |
| Entrées lexicales | 3 420 |
| Clés sans aucune entrée | 32 |
| Clés avec ≤ 2 termes | 714 |

Lacunes principales observées :

- Clés c6 `lu_*` souvent limitées à un libellé anglais dérivé du stem.
- 32 concepts sans lexique (ex. `hamper`, `hdmi_cable`, `scooter`, `hearing_aid`, instruments).
- Désignations FR-QC et familières absentes (laveuse, tuque, cell, corde d’extension, balado…).
- Expressions composées / techniques minces sur électro, outillage, mobilier, santé.

Le catalogue graphique (**1 212** clés, **~798** distincts techniques) n’a **pas** été modifié.

---

## 2. Méthodes et ressources

| Méthode | Usage |
|---|---|
| Inventaire systématique `catalog × dictionary` | Snapshot `tool/_c8_coverage_snapshot.tsv` |
| Enrichissement curaté multi-domaines | `tool/enrich_c8_lexicon.py` |
| Terminologie FR / FR-QC d’usage domestique, bricolage, électro | Synonymes, régionalismes, composés, termes techniques |
| Appellations commerciales courantes | Uniquement si elles désignent clairement l’objet (DeWalt, Dyson, Roomba…) |
| Contrôle anti-collision | Rejet si le terme appartient déjà à une autre clé ; prefers boost 5 pour les spécificités |
| Régénération | `tool/gen_icon_dictionary.py` (boost-max c7 conservé) |

**Aucune nouvelle langue.** EN déjà présents conservés.  
Pas d’import de corpus tiers redistribués : pas de nouvelle obligation de licence documentaire au-delà du code Inventory.

Limite méthodologique : l’enrichissement est expert/curaté, non exhaustif de tous les régionalismes francophones ni de toutes les jargons métiers.

---

## 3. Évolution quantitative

| Indicateur | Avant | Après | Δ |
|---|---:|---:|---:|
| Entrées lexicales | 3 420 | **4 318** | **+898** |
| Clés avec lexique | 1 180 | **1 212** | +32 |
| Clés à zéro terme | 32 | **0** | −32 |
| Clés ≤ 2 termes | 714 | **542** | −172 |
| Catalogue graphique | 1 212 | 1 212 | 0 |

Nouvelles associations retenues (relevé) : **~900** (voir annexe TSV).

Collisions proposées écartées lors de l’insertion : ~177 (terme déjà propriétaire d’une autre clé). Doublons mêmes clé/terme : ~263.

---

## 4. Répartition des enrichissements

### Par domaine (relevé)

| Domaine | Nouvelles associations (ordre) |
|---|---:|
| Concepts Lucide matériels | 211 |
| Électronique | 128 |
| Cuisine / électroménager | 116 |
| Divers | 80 |
| Vêtements / accessoires | 60 |
| Mobilier | 57 |
| Outillage | 56 |
| Outdoor / sport | 46 |
| Bureau | 43 |
| Santé / bébé | 39 |
| Transport | 37 |
| Entretien | 27 |

### Par nature lexicale

| Nature | Ordre |
|---|---:|
| Expressions composées | ~666 |
| Synonymes / familiers | ~206 |
| Régionalismes QC | ~17 (plus d’autres composés QC classés compound) |
| Commerciales courantes | ~11 |

---

## 5. Concepts approfondis (échantillon)

- **Zéro → couverts :** `hamper`, `hdmi_cable`, `scooter`, `hearing_aid`, `nail_clipper`, `radio_clock`, `dustpan`, instruments, nombreux `lu_*`.
- **Électro / maison :** laveuse/sécheuse, frigidaire, thermopompe (`ac_unit`), cell, multiprises/rallonges QC.
- **Outillage :** perceuse (marques), pinces, scies, marteaux via `build`, pioche/`lu_pickaxe`.
- **Outdoor / sport :** trottinette, skate, yoga, raquettes, volley.
- **Santé :** prothèse auditive, coupe-ongles, stéthoscope, médicaments.
- **Lucide FR :** balado, chariot élévateur, toque, parabole, berceuse, etc.

---

## 6. Collisions et précision

- Préservation du mécanisme **boost-max** (c7).
- Prefers c8 pour spécificités : `ketchup`, `nail_clipper`, `hearing_aid`, `hdmi_cable`, `radio_clock`, `hamper`, `scooter` / `electric_scooter`.
- `tuque` → `beanie` (plus spécifique que `cap_hat`).
- `thermopompe` → `ac_unit` (déjà ancré ; `air` reste ventilateur/purificateur).
- Ambiguïtés naturelles non forcéees (ex. hyperonymes) laissées au résolveur sémantique existant.

---

## 7. Comparatif de reconnaissance

Sondage `_v4-09-c8/sondage-couverture-lexicale.tsv` : **25/25** titres alignés sur l’attendu (dont 5 non-régressions c5–c7).

Détail : `_v4-09-c8/exemples-comparatifs.md`.

Tests `test/core/icons/` : **12/12 OK**.

---

## 8. Acquis préservés

- Catalogue graphique et overrides inchangés (hors lexique).
- Chaîne linguistique / sémantique V4-09 → c7 non refondue.
- EN et multilingue acquis conservés ; **pas de nouvelle langue**.
- Licences graphiques et fonctionnement local inchangés.

---

## 9. Limites restantes

1. **542** clés restent à couverture mince (≤ 2 termes) — surtout variantes Lucide peu « parlées » ou concepts rares.
2. Régionalismes hors QC / jargons métiers très spécialisés non exhaustifs.
3. Certaines appellations commerciales volontairement limitées (éviter le bruit).
4. La morphologie (pluriels, accords) reste du ressort des mécanismes linguistiques existants — volontairement non dupliquée.

---

## 10. Arrêt

Livraison du rapport et des annexes. **Aucun chantier suivant engagé.**

---

## Annexes

| Fichier | Contenu |
|---|---|
| `_v4-09-c8/releve-nouvelles-associations.tsv` | Relevé des nouvelles associations |
| `_v4-09-c8/sondage-couverture-lexicale.tsv` | Comparatif résolution |
| `_v4-09-c8/exemples-comparatifs.md` | Synthèse avant/après |
| `_v4-09-c8/enrichissement-stats.json` | Compteurs |
| `tool/enrich_c8_lexicon.py` | Script reproductible |
| `tool/_c8_coverage_snapshot.tsv` | Couverture initiale |
