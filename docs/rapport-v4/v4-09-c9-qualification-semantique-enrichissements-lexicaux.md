# V4-09-c9 — Qualification sémantique des enrichissements lexicaux

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c9`  
**État produit :** V4 (`2.0.0+6131`)  
**Annexes :** `docs/rapport-v4/_v4-09-c9/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour réception manuelle

---

## 1. Nature et étendue de la qualification

Qualification des enrichissements lexicaux de **V4-09-c8** : aucune expansion lexicale générale, aucun ajout de langue, aucune refonte linguistique, **aucun changement du catalogue graphique** (1 212 clés).

Périmètre examiné :

| Source | Portée |
|---|---:|
| Relevé c8 des nouvelles associations | **900** couples clé/terme |
| Dictionnaire avant qualification | **4 318** entrées |
| Mécanisme de normalisation | `TitleLinguistics.normalize` (accents, tirets, ponctuation) |
| Associations sémantiques / marques nues | revue ciblée + corrections justifiées |

Outil : `tool/qualify_c9_lexicon.py` (puis corrections manuelles ciblées dans `tool/gen_icon_dictionary.py` pour les instruments et `book`).

---

## 2. Associations examinées, conservées, corrigées et retirées

### Synthèse

| Action | Nombre |
|---|---:|
| Conservées (c8 encore présentes à l’identique) | **652** / 900 |
| Couvertes via forme pliée équivalente sur la même clé | **848** / 900 |
| Retraits redondance linguistique | **788** |
| Retraits sémantiques | **18** |
| Retraits marques nues | **14** |
| Corrections d’association supplémentaires | **8** |
| Relevé intégral des corrections | **828** lignes (`releve-corrections.tsv`) |

### Retraits sémantiques (incorrect / trop large / objet distinct)

| Clé | Termes retirés | Motif |
|---|---|---|
| `menu_book` | essai, roman | Genre littéraire ≠ objet livre affiché |
| `lu_award` | prix, lauriers, distinction | Trop abstrait / non matériel |
| `book` | ouvrage, tome, volume | Trop larges ; remplacés par formes matérielles |
| `instrument_violin` | alto | Alto ≠ violon |
| `lu_bot` | automate | Trop large |
| `lu_bell_ring` | sonnerie | Ambigu (alarme, téléphone…) |
| `soup_kitchen` | soupe en conserve, potage, bouillon, soupe minute | Aliment ≠ soup kitchen |
| `wash` | sécheuse, laveuse-sécheuse, combiné laveuse… | Séchoir / combo ≠ lave-linge |

### Corrections d’associations (instruments)

Le monolithe lexical `guitar` absorbait `ukulélé`, `violon`, `violin`, `drums`, `mandoline` avec un boost supérieur aux clés `instrument_*`, laissant **3 clés à zéro terme** après les retraits c9. Correction :

- `guitar` limité à guitare / basse ;
- `violon` / `violin` → `instrument_violin` ;
- `ukulélé` → `instrument_ukulele` ;
- `drums` → `instrument_drums` ;
- `mandoline` libéré pour la clé cuisine ;
- `book` : `livre broché`, `livre relié`, `livre cartonné`.

Résultat : **1 212 / 1 212** clés avec au moins un terme.

### Conservées (échantillons c8 utiles)

perceuse, cafetière, laveuse, tuque, ketchup, coupe-ongles, chargeur MagSafe, airpods max, manette xbox/playstation, sac Osprey/Deuter, composés type+marque (Perceuse Makita, Aspirateur Dyson).

---

## 3. Redondances linguistiques

**788** entrées retirées lorsque plusieurs formes brutes se réduisaient à la **même forme normalisée** (accents, tirets, apostrophes).

Règle : conserver la forme la plus naturelle (accents / tirets), supprimer le doublon ASCII ou orthographique équivalent.

Exemples :

| Retiré | Conservé | Fold |
|---|---|---|
| cafetiere | cafetière | `cafetiere` |
| a acheter | à acheter | `a acheter` |
| agrafeuse electrique | agrafeuse électrique | `agrafeuse electrique` |
| amuse bouche | amuse-bouche | `amuse bouche` |

La reconnaissance des titres sans accents demeure assurée par `TitleLinguistics.normalize` (vérifié : `cafetiere` → `coffee_maker`, `sac a dos de randonnee` → `hiking_pack`).

---

## 4. Appellations commerciales

| Politique | Application |
|---|---|
| Marque **nue** (sans type d’objet) | Retirée (dewalt, makita, milwaukee, dyson, roomba, hoover, galaxy, pixel, fitbit, sorel, maglite, bic, homepod, echo dot) |
| Composé **type + marque / modèle** | Conservé (chargeur magsafe, manette xbox/playstation, sac Osprey/Deuter, airpods max) |
| Titre utilisateur | **Non modifié** — seule la résolution d’icône est affectée |
| Fiche du bien | **Hors périmètre** — aucune extraction / structuration de marque |

Une marque complémentaire ne supplante pas un concept matériel explicite (`Perceuse Makita` → `drill` via « perceuse »).

---

## 5. Indicateurs quantitatifs (avant / après normalisation)

| Indicateur | Avant c9 | Après c9 | Δ |
|---|---:|---:|---:|
| Entrées lexicales brutes | 4 318 | **3 543** | −775 |
| Formes normalisées distinctes | 3 611 | **3 534** | −77 |
| Clés catalogue | 1 212 | 1 212 | 0 |
| Clés avec lexique | 1 212 | **1 212** | 0 |
| Clés à zéro terme | 0 | **0** | 0 |
| Nouvelles associations c8 (relevé) | 900 | — | — |
| c8 encore exactes dans le dictionnaire | — | **652** | — |
| c8 encore couvertes (fold, même clé) | — | **848** | — |
| Capacités effectives nouvelles (folds c8 distincts après) | ~702 | **~652** formes exactes restantes + couverture fold 848 | redondances retirées sans perte nette de reconnaissance |

Lecture : la baisse brute (−775) est principalement des **doublons de fold** (−788 listés), pas une contraction du vocabulaire utile. L’écart formes normalisées (−77) rapproche le dictionnaire stocké de l’espace réellement discriminé par le normaliseur.

---

## 6. Résultats comparatifs de reconnaissance

Annexe : `sondage-qualification.tsv` + `exemples-comparatifs.md`.

| Titre | Résolution | Attendu |
|---|---|---|
| Perceuse sans fil DeWalt | drill | non-régression |
| Cafetière / cafetiere | coffee_maker | accent / ASCII |
| Chargeur MagSafe | charger | composé commercial |
| Laveuse | wash | non-régression |
| Soupe en conserve | ≠ soup_kitchen | anomalie corrigée |
| Alto | ≠ instrument_violin | anomalie corrigée |
| DeWalt / Dyson seuls | ≠ drill / ≠ vacuum | marque nue |
| Violon | instrument_violin | désabsorption guitar |

**Tests :** `flutter test test/core/icons/` → **13/13** OK  
(incl. `icon_c8_lexical_sondage_test`, `icon_c9_qualification_sondage_test`, `inventory_icon_resolver_test`).

---

## 7. Acquis préservés, limites, verdict

### Acquis préservés

- Catalogue graphique c6/c7 (1 212 clés, overrides, distincts techniques).
- Enrichissements c8 utiles (FR-QC, composés, techniques) hors redondances et erreurs identifiées.
- Titres utilisateur intacts ; fiches biens inchangées ; fonctionnement local.
- Moteur de normalisation et politique boost-max du générateur.

### Limites restantes

- Qualification sémantique **expert/ciblée**, non une relecture humaine des 3 543 termes.
- Ambiguïtés naturelles résiduelles (homonymes, titres très courts).
- « Alto » peut encore résoudre vers une autre clé non violon selon le contexte lexical global.
- Pas d’extraction commerciale dans les fiches (hors mandat).
- Pas de nouvelle expansion ni de nouvelles langues.

### Verdict

**Objectif satisfait dans le périmètre vérifié** : enrichissement c8 consolidé, redondances linguistiques démontrées éliminées, associations incorrectes identifiées corrigées ou retirées, marques nues neutralisées, couverture effective de reconnaissance préservée, catalogue graphique inchangé.

**Arrêt** à la livraison du présent rapport — pas d’engagement du chantier suivant.

---

## Annexes

| Fichier | Contenu |
|---|---|
| `_v4-09-c9/releve-corrections.tsv` | Relevé intégral des corrections |
| `_v4-09-c9/qualification-stats.json` | Indicateurs reproductibles |
| `_v4-09-c9/sondage-qualification.tsv` | Sondage résolution c9 |
| `_v4-09-c9/exemples-comparatifs.md` | Tableau avant/après |
| `tool/qualify_c9_lexicon.py` | Script de qualification |
| `test/core/icons/icon_c9_qualification_sondage_test.dart` | Non-régression automatisée |
