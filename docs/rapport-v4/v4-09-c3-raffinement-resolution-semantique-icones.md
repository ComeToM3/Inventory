# V4-09-c3 — Raffinement de la résolution sémantique des icônes

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c3` (suite de `v4-09` / `c1` / `c2`)  
**État produit :** V4 (`2.0.0+6131`) — hors cycle V5  
**Orientation :** consolidation §7 — résolution automatique des icônes  
**Annexes :** `docs/rapport-v4/_v4-09-c3/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour validation manuelle

---

## 1. Objectif

Améliorer la pertinence de la sélection automatique en exploitant conjointement :

- 351 représentations graphiques distinctes (`v4-09` / `c1`) ;
- 1 664 entrées lexicales ;
- `TitleLinguistics` (`v4-09-c2`) ;

afin d’identifier le **concept principal** désigné par un titre, au-delà de la somme des termes reconnus.

---

## 2. Capacités et limites initiales (après c2)

| Capacité | État |
|---|---|
| Correspondance dictionnaire + phrases | Oui |
| Priorité lexicale + `preferredType` | Oui |
| Élargissement linguistique (fautes, abrév., préfixes) | Oui (c2) |
| Distinction objet / usage / complément | **Non** — ex. `Sac de randonnée` → `hiking` |
| Abstention si ambiguïté (`A ou B`) | **Non** — premier score gagne |
| Stabilité vs Hunspell affichage | **Risque** — pont optionnel dans `interpret` |
| Conservation unités (`45 L`) | **Non** — `l` avalé comme clitique |
| Stopword EN `the` → `tea` | **Risque** ouvert |

---

## 3. Enrichissements et décisions

### 3.1 Sémantique (`InventoryIconResolver`)

- Rôles de jetons : `content` | `complement` (après `de`/`of`) | `modifier` | `secondary` (marques / modèles) | `measure` | `stop`.
- Poids : expressions multi-mot lexicalisées > tête nominale précoce > complément / modificateur / marque.
- Contexte : `NodeType` (`preferredType` +40) conservé.
- Ambiguïté : présence de `ou`/`or` et ≥2 clés content distinctes → **abstention** (`null` → glyphe générique de type).
- Stopwords FR/EN/ES légers ; unités / mesures exclues de l’élection conceptuelle.
- Pas de table d’oracles titre→icône : règles généralisables.

### 3.2 Linguistique (stabilisée pour la résolution)

- Élisions uniquement via apostrophe (`l'`, `d'`, `qu'`) — **`45 L` conserve `l`**.
- Résolveur appelle `interpret(..., includeDisplayOrthography: false)` — **indépendant de Hunspell**.
- Protection de casse affinée : `Lampe` initial = contenu ; `Yamaha` / `DeWalt` / `USB-C` = secondaires.

### 3.3 Intégrité structurelle

- Échec `permanent_root_invariants_test` : attendait `schemaVersion == 21`, code Drift à **22** — **anomalie de test obsolète**, hors icônes. Assertion alignée sur 22 (pas de migration ni chantier schéma).

---

## 4. Résultats comparatifs

Voir `_v4-09-c3/exemples-comparatifs.md` et `sondage-resolution-semantique.tsv`.

Faits marquants :

- Objet vs usage : `Sac de randonnée 45 L` → `shopping_bag` (générique pertinent) plutôt que `hiking`.
- Ambiguïté : `Telephone ou ordinateur` → abstention.
- Non-régression §7 : guitare, café, perceuse, câble, livre, ordinateur, boîte à outils, sac à dos, sac de couchage.

---

## 5. Généralisation

Mécanismes applicables à des formulations non listées :

1. Complément après `de`/`of` systématiquement relégué sauf phrase lexicalisée.
2. Longueur de phrase dictionnaire comme proxy de spécificité.
3. Position de la tête (gauche) comme proxy d’objet désigné FR/EN.
4. Mesures par forme (`\d+` + unité), pas par exemples.
5. Abstention sur coordination disjonctive.
6. Stopwords de classe fermée (dont `the`).

---

## 6. Ambiguïté

| Situation | Comportement |
|---|---|
| `A ou B` (deux concepts content) | Abstention → icône générique de `NodeType` |
| Marque seule + objet | Objet élu ; marque ignorée |
| Phrase lexicalisée vs tête générique | Phrase gagne (`sac a dos`, `sac de couchage`) |
| Aucun hit fiable | `null` / générique |

---

## 7. Acquis préservés

- Titre stocké intact ; choix manuels `icon_key`.
- Bibliothèque graphique c1 ; dictionnaire ; `TitleOrthography` d’affichage.
- Fonctionnement local.
- Acquis linguistiques c2 (DL-1 domaine, préfixes, abrév. productives) pour la résolution.

---

## 8. Vigilances héritées de c2 — conclusions

| Point | Conclusion |
|---|---|
| Lexique Hunspell | **Résolu pour la résolution** : plus de dépendance au chargement ; affichage inchangé |
| `45 L` / informations significatives | **Corrigé** : `l` conservé ; classé mesure (n’élit pas l’icône) |
| `permanent_root_invariants_test` | **Clarifié** : dérive d’assertion 21→22 préexistante ; corrigée ; hors périmètre sémantique |

---

## 9. Limites restantes

- Pas de lemmatisation profonde ni modèle neuronal.
- `shopping_bag` pour sac de randonnée est générique pertinent, pas un sac technique dédié (catalogue).
- `chargeur` reste mappé lexicalement à `battery` (approximation dictionnaire) — perfectible au lexique, hors refonte.
- Compléments lexicalisés non présents au dictionnaire restent des têtes génériques.
- Contexte arborescent (parent) non exploité au-delà de `NodeType`.
- Coordination `et` non traitée comme abstention (trop fréquente comme simple liaison).

---

## 10. Preuves

- `flutter analyze` : OK sur résolveur + linguistique.
- Tests : `inventory_icon_resolver_test`, `title_linguistics_*`, `icon_semantic_sondage_test`, `permanent_root_invariants_test` : OK.
- Annexes manuelles sous `_v4-09-c3/`.

---

## 11. Verdict

**Résolution sémantique significativement plus pertinente** dans le périmètre vérifié : objet désigné prioritaire, ambiguïtés assumées par abstention, linguistique stabilisée, vigilances c2 traitées ou clarifiées.

Prêt pour validation manuelle. **Aucun chantier de consolidation suivant engagé.**
