# V4-09-c6 — Expansion massive du catalogue et alignement lexical intégral

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c6`  
**État produit :** V4 (`2.0.0+6131`)  
**Annexes :** `docs/rapport-v4/_v4-09-c6/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour réception manuelle

---

## 1. Évolution quantitative

| Indicateur | Référence mandat (c5) | Après c6 | Δ |
|---|---:|---:|---:|
| Clés catalogue | 402 | **1 212** | +810 |
| Overrides SVG | 235 | **1 045** | +810 |
| Entrées lexicales (dictionnaire) | 1 828 | **3 419** | +1 591 |
| SVG uniques (hash contenu) | — | **620** | — |
| Clés Material sans override | — | **171** | — |
| **Représentations réellement distinctes** | ~402 | **791** | **~+389** |

**Distinct** = contenus SVG uniques référencés + icônes Material restantes (clés sans override).  
Fourchette visée 750–1 000 : **atteinte (791)**, sans gonflement artificiel par copies de fichiers.

Scripts reproductibles : `tool/expand_c6_catalog.py`, `tool/finalize_c6_quality.py`, `tool/expand_c6_free_lucide.py`, `tool/expand_c6_more_material.py`, `tool/audit_c6_lexical.py`, `tool/disambiguate_c6_lexicon.py`, `tool/gen_icon_dictionary.py`, `tool/gen_c6_deliverables.py`.

---

## 2. Nouveaux concepts par domaine matériel

Répartition indicative des clés `lu_*` / `ta_*` et repères c4–c6 (voir `repartition-domaines.txt`) :

| Domaine | Ordre de grandeur | Exemples |
|---|---:|---|
| Bureau / documents | 62 | carnet, tampon, trombone, calculatrice, bibliothèque |
| Électronique | 47 | routeur, HDMI, microchip, manette, projecteur, webcam |
| Sport / outdoor | 24 | tente, skateboard, haltères, palmier, yoga_mat |
| Cuisine / alimentaire | 23 | frigo, micro-ondes, chef, popcorn, amphore |
| Transport | 15 | bus, train, tracteur, ferry, ambulance |
| Mobilier / habitat | 12 | lampadaire, rocking-chair, stores, porte |
| Outillage | 8 | perceuse, marteau, clé, enclume, bombe aerosol |
| Vêtements / accessoires | 4 | bagage, chemise, lunettes |
| Santé / bébé | 2 | stéthoscope, fauteuil roulant |
| Divers (autres objets Lucide retenus) | 123 | instruments, signalétique, animaux, etc. |

L’expansion privilégie de **nouveaux concepts** (clés `lu_*` 1:1) plutôt que le seul remplacement d’anciennes représentations. Les clés historiques et les choix manuels restent stables.

---

## 3. Ressources graphiques et conformité commerciale

| Ressource | Licence | Commercial | Usage c6 |
|---|---|---|---|
| **Lucide** (`lucide-static` 0.469.0) | ISC | Oui | Source principale (~933 SVG vendored) |
| **Tabler Icons** | MIT | Oui | Compléments (12 SVG, dont bottle/bowl/outlet) |
| **Phosphor** | MIT | Oui | Conservé (stock c1/c5) |
| **Originaux Inventory** | projet | Oui | Conservés + `yoga_mat.svg` ; `sleeping_bag` restauré |
| Material (Flutter) | Apache 2.0 | Oui | Repli catalogue (171 clés) |

Obligations : `assets/icons/*/LICENSE` + `assets/icons/NOTICE.txt`. Aucune ressource à provenance ou licence insuffisante. Approvisionnement hors exécution (jsDelivr) ; fonctionnement applicatif **entièrement local**.

---

## 4. Alignement lexical — étendue

| Mesure | Valeur |
|---|---:|
| Clés catalogue couvertes par le lexique | **1 212 / 1 212** |
| Associations examinées (termes RAW / entrées générées) | **3 419** entrées dictionnaire |
| Revue | Intégrale (générateur + audit collisions + remaps préférentiels) |
| Corrections / désambiguïsations ciblées | Remaps PREFER + retrait de concurrentes injustifiées (ex. cafetière, chargeur, perceuse, extincteur) |
| Ajouts | Enrichissements c6/c6d/c6e/c6f + bloc « lexical realign » |
| Collisions résiduelles (même terme → plusieurs clés) | ~245 (souvent synonymes proches ou familles ; non toutes injustifiées) |

Corrections graphiques associées à la revue :

- `sleeping_bag` → original (au lieu de `bed-single` trompeur)
- `yoga_mat` → original dédié (au lieu de `square`)
- `wheelchair` → Lucide `accessibility` (reconnaissable)
- Ancres c4/c5 conservées : `drill`, `coffee_maker`, `charger`, `hiking_pack`

---

## 5. Résolution automatique — comparatif

Sondage : `_v4-09-c6/sondage-resolution-automatique.tsv` (29 titres).

| Titre | Résultat | Attendu |
|---|---|---|
| Perceuse sans fil DeWalt | `drill` | OK |
| Cafetière | `coffee_maker` | OK |
| Chargeur USB-C | `charger` | OK |
| Sac de randonnée 45 L | `hiking_pack` | OK (mesure « L » préservée) |
| Sac de couchage | `sleeping_bag` | OK |
| Tapis de yoga | `yoga_mat` | OK |
| Fauteuil roulant | `wheelchair` | OK |
| Frigo | `fridge` | OK |
| Machine à laver | `wash` | OK |
| Micro-ondes | `microwave` | OK |
| Extincteur | `fire_extinguisher` | OK |
| Telephone ou ordinateur | _(vide)_ | abstention OK |
| The box | `box` | pas tea OK |

Tests automatisés `test/core/icons/` : **11/11 OK**.

---

## 6. Doublons et approximations résiduels

- **Partage volontaire de glyphes** entre synonymes proches (plusieurs clés → même stem Lucide) : réduit le compte « distinct » par rapport au nombre de clés, mais évite les fausses icônes.
- **Collisions lexicales** restantes (~245) : souvent légitimes (ex. `bacon`/`meat`) ; un sous-ensemble pourrait encore être affiné sans refonte du résolveur.
- **Concepts Lucide absents du CDN** pour certains intitulés souhaités (bathtub, dishwasher, frying-pan, iron, ladder, etc. sous ces noms exacts) : non intégrés plutôt que approximés.
- **Potentiel d’expansion restant** : ~400 stems Lucide encore libres sur disque (surtout chrome UI, écartés) ; packs Tabler/Phosphor plus larges ; créations originales ciblées pour lacunes (lave-vaisselle déjà original, etc.).

---

## 7. Acquis préservés

- Chaîne V4-09 → c5 : orthographe affichage ≠ linguistique d’interprétation ; résolution sémantique objet-over-usage ; abstention `ou`/`or` ; stabilité Hunspell / « 45 L » / USB-C.
- Clés historiques et overrides manuels non renommés.
- Mécanismes linguistiques / sémantiques **non refondus**.
- Licences commerciales et notices.

---

## 8. Limites et arrêt

- Distinct **791** (dans la fourchette) : la marge vers 1 000 existe (UI Lucide écartée à dessein, fetch de noms absents échoués).
- Planche HTML = **échantillon** de validation (103 cellules), pas les 1 212 clés.
- Réception manuelle requise pour juger la reconnaissance naturelle à ~28 px.

**Arrêt** à la livraison du présent rapport : aucun chantier suivant engagé.

---

## Annexes

| Fichier | Contenu |
|---|---|
| `_v4-09-c6/planche-expansion-massive.html` | Planche graphique locale |
| `_v4-09-c6/releve-associations-lexicales.tsv` | Relevé intégral icon_key ↔ terme |
| `_v4-09-c6/sondage-resolution-automatique.tsv` | Comparatif résolution |
| `_v4-09-c6/exemples-comparatifs.md` | Synthèse exemples |
| `_v4-09-c6/repartition-domaines.txt` | Comptages domaines / distinct |
