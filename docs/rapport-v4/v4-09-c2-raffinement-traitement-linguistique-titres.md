# V4-09-c2 — Raffinement du traitement linguistique des titres

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c2` (suite de `v4-09` / `v4-09-c1`)  
**État produit :** V4 (`2.0.0+6131`) — hors cycle V5  
**Orientation :** consolidation §7 — traitement des titres (fondation) ; **sans** refonte des règles de sélection sémantique des icônes  
**Annexes :** `docs/rapport-v4/_v4-09-c2/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour validation manuelle

---

## 1. Objectif et périmètre

Enrichir le traitement linguistique des titres pour mieux reconnaître formulations naturelles (variantes, fautes, abréviations, morphologie, composés, particularités FR/EN/ES légères), tout en préservant le titre saisi et en préparant le prochain raffinement sémantique des icônes.

**Fait**

- Examen des pipelines existants et de leurs limites.
- Introduction de `TitleLinguistics` / `TitleInterpretation` (interprétation).
- Branchement du résolveur sur la normalisation et les jetons élargis **sans** modifier la formule de score.
- Tests + sondage pour validation manuelle.
- Rapport.

**Hors mandat**

- Changement des priorités / stratégies de choix d’icône (sélection sémantique).
- Extension massive du dictionnaire lexical.
- Reconstruction de `TitleOrthography` (affichage).

---

## 2. Capacités et limites initiales

| Pipeline | Rôle | Capacités | Limites |
|---|---|---|---|
| `InventoryName.normalizeForStorage` | Persistance | Trim, longueur | Aucune interprétation |
| `TitleOrthography` + `InventoryName.display` | **Affichage** | Accents / DL-1 unique sur stems Hunspell fr/en/es ; protection marques | Ne nourrit pas le résolveur d’icônes |
| `InventoryIconResolver.normalize` + `_singularize` | **Interprétation icônes** | Accents, ponctuation, pluriel approximatif, phrases dictionnaire | **Pas** de fautes de saisie ; **pas** d’abréviations productives ; clitiques `l'`/`d'` laissés comme jetons ; morphologie limitée |

Constat d’audit (`verification-consolidation-composantes-v4.md`) : deux pipelines distincts ; fautes de saisie non gérées par le résolveur.

---

## 3. Décisions retenues

| Décision | Justification |
|---|---|
| Nouveau module `TitleLinguistics` dédié à l’interprétation | Séparer clairement affichage (`TitleOrthography`) et interprétation ; éviter de polluer la présentation |
| Réutiliser le lexique **domaine** (termes mono-mot du dictionnaire d’icônes) pour DL-1 / préfixes uniques | Généralisation sans liste d’oracles ; local ; aligné sur le vocabulaire Inventory |
| Abréviations productives **minimales** (`ordi`, `tel`, …) | Les formes trop courtes sont ambiguës pour le préfixe unique |
| Préfixe unique (≥4) seulement si une seule complétion lexicale | Généralise `rando`→`randonnee`, `ordi` déjà couvert par table courte |
| DL-1 unique seulement ; doute → jeton inchangé | Même discipline conservatrice que V3-03-C |
| Protection casse / chiffres / tirets techniques | Préserve marques et références (`DeWalt`, `USB-C`, `DCD791`) |
| Clitiques restreints (`d`, `l`, `qu`) | Évite d’avaler le `c` de `USB-C` |
| Pluriel `-s` seulement si longueur > 4 | Évite `sans`→`san` |
| Si `TitleOrthography` est prêt, sa correction alimente des variantes d’interprétation | Cohérence affichage ↔ interprétation sans écrire le titre corrigé en base |
| Scores `priority` / `preferredType` / bonus phrase **inchangés** | Respect du mandat « pas de sélection sémantique prématurée » |

---

## 4. Enrichissements réalisés

### 4.1 API

- `TitleLinguistics.normalize` — accents élargis, ponctuation, élisions FR ciblées.
- `TitleLinguistics.singularize` — morphologie FR/EN/ES légère améliorée (`eaux`, `ves`, garde-fous).
- `TitleLinguistics.interpret` → `TitleInterpretation` :
  - `original` (intact)
  - `normalized` / `expandedNormalized`
  - `surfaceTokens` / `matchingTokens`
  - `protectedTokens`

### 4.2 Intégration résolveur

- `InventoryIconResolver.normalize` délègue à `TitleLinguistics`.
- Indexation : ensemencement du vocabulaire d’interprétation à partir du dictionnaire.
- Correspondance : phrases sur `normalized` **et** `expandedNormalized` ; jetons via `matchingTokens`.
- Formule de score : **identique**.

### 4.3 Fichiers

| Fichier | Rôle |
|---|---|
| `lib/core/domain/title_linguistics.dart` | Nouveau — interprétation |
| `lib/core/icons/inventory_icon_resolver.dart` | Branchement linguistique |
| `test/core/domain/title_linguistics_test.dart` | Unités |
| `test/core/domain/title_linguistics_sondage_test.dart` | Annexe TSV |
| `test/core/icons/inventory_icon_resolver_test.dart` | Cas linguistiques ajoutés |
| `tool/eval_title_linguistics.dart` | Sonde (préférer le test Flutter pour l’exécution) |

---

## 5. Exemples comparatifs

Voir `docs/rapport-v4/_v4-09-c2/exemples-comparatifs.md` et `sondage-interpretation.tsv`.

Synthèse :

- Abréviation : `ordi` → `ordinateur` → `computer`.
- Faute : `percuse` → `perceuse` ; `telehone` → `telephone`.
- Préfixe : `rando` → `randonnee`.
- Élision : `L'ordinateur portable` → surface sans `l`.
- Acquis §7 déjà couverts lexicalement inchangés : guitare Yamaha, café instantané, sucre, etc.

---

## 6. Capacités de généralisation

Mécanismes **non** limités à une liste d’exemples oracles :

1. **DL-1 unique** contre tout terme mono-mot du dictionnaire d’icônes.
2. **Préfixe unique** pour toute tête de mot ≥4 à complétion unique.
3. **Morphologie** par règles de terminaisons.
4. **Élisions** par classe restreinte.
5. **Protection** par propriétés de surface (casse, chiffres, tirets), pas par liste de marques.
6. **Pont optionnel** vers le lexique d’affichage Hunspell lorsqu’il est chargé.

Les abréviations productives restent le seul tableau court — justifié par l’ambiguïté statistique des formes ≤3–4 caractères.

---

## 7. Acquis préservés

- Titre stocké (`nodes.name`) intact — aucune écriture de forme « corrigée ».
- `TitleOrthography` / typographie d’affichage inchangés dans leur contrat.
- Catalogue / overrides graphiques `v4-09` et `v4-09-c1`.
- Dictionnaire d’icônes et priorités de sélection.
- Clé manuelle `icon_key`.
- Fonctionnement 100 % local.

---

## 8. Limites linguistiques restantes

- Fautes à distance > 1 ou ambiguës : non réparées (`gestiion` sans stems Hunspell prêts reste tel quel pour l’interprétation domaine).
- Abréviations très ambiguës (`tele` → téléphone vs télévision) : non forcées.
- Choix sémantique entre plusieurs concepts présents dans un titre long : **non** raffiné ici (mandat suivant).
- Qualificatifs / marques toujours présents dans la surface ; le filtrage « concept principal vs secondaire » reste à traiter au niveau sémantique.
- Morphologie ES/EN partielle ; pas de lemmatisation complète.
- Un test hors périmètre (`permanent_root_invariants_test`) a échoué dans la même rafale de suite domaine — **non attribué** à ce mandat (échec schéma / tables) ; les tests linguistiques et résolveur ciblés sont verts.

---

## 9. Preuves

- `flutter analyze` sur `title_linguistics.dart` + `inventory_icon_resolver.dart` : OK.
- `flutter test` : `title_linguistics_test`, `title_linguistics_sondage_test`, `inventory_icon_resolver_test` : OK.
- Annexe manuelle : `_v4-09-c2/sondage-interpretation.tsv` + `exemples-comparatifs.md`.

---

## 10. Verdict

**Fondation linguistique d’interprétation livrée** : diversité accrue des formulations reconnues pour l’appariement, titre utilisateur préservé, pipelines affichage / interprétation clairement distingués, règles de score icône inchangées.

Prêt pour validation manuelle. **Chantier sémantique suivant non engagé.**
