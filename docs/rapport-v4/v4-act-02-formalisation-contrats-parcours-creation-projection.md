# V4-ACT-02 — Formalisation des décisions fonctionnelles et des contrats

**Date :** 14 décembre 2026  
**Identifiant de rapport :** `v4-act-02`  
**Mandat :** V4-ACT-02  
**Nature :** documentaire et conceptuel — **aucun** développement, prototype, compilation ni installation  
**Base :** décisions propriétaire formalisant `v4-act-01`  
**Références mises à jour :**  
- `docs/v4-contrats-actions-rappels.md` (§3.2–3.3 révisés ; §3.6–3.8 ajoutés)  
- `docs/invetory-v4.md` (§5.2–5.3 ; en-tête)  
- `docs/inventory-documents-directeurs/Inventory-UX-Principles.md` (§2 bis — triple clic Actions / FAB)

---

## 1. Décisions retenues (synthèse)

Les points ouverts de V4-ACT-01 sont clos comme suit (sans rejouer l’audit).

| Thème | Décision |
|---|---|
| Swipe Biens | Remplacer **Aucun** par **Créer une action** → fiche préassociée ; objectif inchangé |
| Retrait d’objectif | **Aucun** conservé sur la **fiche Bien** uniquement |
| FAB Actions | `+` flottant → fiche sans préassociation |
| Créations arborescentes Actions | Retirer `+` de ligne et roulette sur emplacement |
| Triple clic Actions | Sur une **action** → sœur (même bien) |
| Titre manuel | Ne pas préremplir avec le nom du bien |
| Emplacement depuis Actions | Interdit |
| Sélecteur fiche | V4-17 ; `+` → saisie nom ; retour sans perte ; save atomique |
| Bien créé sans lieu | Emplacement technique dédié (§ contrats 3.7) |
| Unicité noms | Biens + biens-contenants, tout l’espace Biens |
| Projection | Actions sous le parent du bien ; nom en sous-ligne |
| Indicateur | Point **vert**, gauche constant ; fiche complète lève ; backup |

---

## 2. Contrats actualisés

Référence normative : `docs/v4-contrats-actions-rappels.md`.

| Section | Contenu |
|---|---|
| **§3.2** | Projection sous le parent du bien ; sous-ligne porte le nom ; contenants préservés si requis |
| **§3.3** | FAB, swipe Biens, triple clic sœur, modes sélecteur, retraits, règle de titre |
| **§3.6** | Unicité des noms `item` / `item_container` Biens ; homonyme → présentation + association explicite ; doublons historiques non auto-corrigés |
| **§3.7** | Emplacement technique enfant d’Inventaire, en tête, visible seulement s’il a du contenu |
| **§3.8** | Indicateur transversal + matrice des poseurs |

Blueprint §5.2–5.3 et Principes UX §2 bis alignés sur ces contrats.

---

## 3. Règles fonctionnelles opérationnelles

### 3.1 Création d’actions

1. Entrées : FAB Actions ; swipe Biens « Créer une action » ; triple clic sœur ; objectifs (§3.4 inchangé sur le fond).
2. Association obligatoire par `target_node_id` avant enregistrement (sauf parcours objectif, déjà lié).
3. Pas d’emplacement d’action ; pas de création d’emplacement dans Actions.
4. Titre manuel libre, non dérivé automatiquement du nom du bien.

### 3.2 Bien depuis fiche Action

1. Mode sélection (sélecteur V4-17) ou mode nom (`+`).
2. Validation fiche = création éventuelle du bien simple + association.
3. Sans emplacement précisé → emplacement technique.
4. Homonyme → proposer l’existant (nom + lieu) pour association explicite ; sinon qualifier le nom.
5. Édition : cible figée.

### 3.3 Projection

Exemple normatif :

```text
Support de guitare
  └─ Apprendre une chanson
       └─ sous-ligne : Guitare · (origine / précisions / rappel)
```

### 3.4 Indicateur (point vert)

- Posé si création sans présentation de la fiche complète de **cet** élément.
- Levé à la première ouverture de cette fiche, définitivement.
- Non posé sur emplacements techniques ni sur liaisons / modifications d’existants.
- Matrice détaillée : contrats §3.8.

---

## 4. Découpage définitif des mandats de développement

Ordre imposé par les dépendances ; mutualisation du socle domaine avant les surfaces UI.

| Mandat | Objet | Prérequis | Mutualisation |
|---|---|---|---|
| **V4-ACT-03** | Domaine Biens : unicité des noms (§3.6) ; emplacement technique (§3.7 : création, ordre, visibilité conditionnelle) ; tests moteur | Contrats ACT-02 ; **libellé / protections OUVERT** si non tranchés | Socle pour création indirecte et acquisition |
| **V4-ACT-04** | Projection Actions (§3.2) + sous-ligne nom du bien ; condensation / expansion ; tests contrôleur | ACT-02 (règle projection) — **parallélisable** avec ACT-03 | Indépendant de l’unicité |
| **V4-ACT-05** | Domaine Actions : save avec cible existante **ou** bien à créer (transaction) ; persistance indicateur (§3.8) + backup / migration | ACT-03 | Flag réutilisé par tous les poseurs |
| **V4-ACT-06** | Fiche Action (modes sélecteur / saisie, validation, homonymes) + FAB + swipe Biens + retrait `+`/roulette + triple clic sœur | ACT-04, ACT-05 ; **titre sœur OUVERT** si non tranché | Une livraison UI des entrées |
| **V4-ACT-07** | Peinture point vert (gutter) + branchement poseurs/leveurs sur **tous** les parcours de la matrice §3.8 | ACT-05 (schéma) ; ACT-06 (nouveaux parcours) ; ACT-03 pour créations Biens déjà couvertes | Un seul peintre pour quatre espaces |

**Hors découpage :** réécriture de l’historique V4-03-C2 / V4-13 ; nouveaux parcours non listés ; changement de bien en édition.

Regroupement éventuel (si le propriétaire veut moins de livraisons) : ACT-03+05 (domaine élargi) ou ACT-06 seul comme « surfaces de création » après 03–05.

---

## 5. Arbitrages R1–R5 — clos en V4-ACT-03

| Id | Décision définitive |
|---|---|
| **R1** | Libellé **À classer** |
| **R2** | Emplacement système protégé (rename / delete / move / conversion interdits) |
| **R3** | Triple clic sœur : saisie inline du titre puis validation, héritage du bien ; **dev = ACT-06** |
| **R4** | Unicité limitée aux biens et biens-contenants (pas les emplacements) |
| **R5** | Comparaison normalisée (`TitleLinguistics.normalize` / `InventoryName.uniquenessKey`), sans sémantique |

Détail d’implémentation : `docs/rapport-v4/v4-act-03-unicite-biens-emplacement-a-classer.md`.

---

## 6. Écarts documentaires corrigés

| Ancien écart (ACT-01) | Traitement ACT-02 |
|---|---|
| « Depuis Biens (fiche) » / bascule Actions | Remplacé par swipe « Créer une action » + fiche ; V4-13 conservé |
| Roulette emplacement + titre = nom du bien | Retiré des contrats et du blueprint |
| Projection sous le bien cible | Révisée §3.2 / blueprint §5.2 |
| Point jaune (hypothèse audit) | **Vert** retenu |

---

## 7. Verdict et arrêt

**Objectif V4-ACT-02 satisfait** : décisions formalisées, contrats et références directrices actualisés, découpage définitif ACT-03…ACT-07, contradictions résiduelles signalées (R1–R5).

**Aucune modification applicative.**  
Intervention **arrêtée** — en attente d’arbitrage R1–R5 (si nécessaire avant ACT-03 / ACT-06) puis ouverture des mandats de développement.
