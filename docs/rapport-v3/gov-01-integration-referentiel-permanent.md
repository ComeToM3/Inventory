# GOV-01 — Intégration du référentiel permanent

**Date :** 3 décembre 2026  
**Nature :** documentaire  
**Verdict :** **VALIDÉ**

## 1. Documents présents et consultés

Les quatre documents directeurs sont présents dans `docs/inventory-documents-directeurs/`. Ils ont été lus intégralement.

| Document | Chemin effectif |
|---|---|
| Philosophie | `docs/inventory-documents-directeurs/Inventory-Philosophy.md` |
| Fondements scientifiques | `docs/inventory-documents-directeurs/Inventory-Scientific-Foundations.md` |
| Principes UX | `docs/inventory-documents-directeurs/Inventory-UX-Principles.md` |
| Onboarding | `docs/inventory-documents-directeurs/Inventory-Onboarding.md` |

Également consultés : `docs/invetory-v4.md`, `docs/Inventory-v3.md`, `docs/rapport-v3/v3-00-plan-directeur.md`, `.cursor/rules/inventory-engineering.mdc`. Aucun `AGENTS.md` ni autre fichier de règles permanentes.

Le nom de fichier `docs/invetory-v4.md` est celui du dépôt. Il n'a pas été renommé.

## 2. Hiérarchie documentaire retenue

1. Philosophie — finalité permanente du produit.
2. Fondements scientifiques — justification conceptuelle et limites des connaissances.
3. Principes UX — exigences ergonomiques transversales.
4. Onboarding — orientation du guidage, sans implémentation mandatée.
5. Blueprints — périmètre fonctionnel de chaque version.
6. Spécifications — contrats fonctionnels et techniques.
7. Rapports — preuves, décisions et résultats des mandats exécutés.

Les documents directeurs n'autorisent aucune fonctionnalité hors blueprint, spécification et mandat actif.

## 3. Instructions Cursor complétées

Le mécanisme existant suffit : `.cursor/rules/inventory-engineering.mdc` (`alwaysApply: true`). Aucun fichier de règles supplémentaire.

Ajouts, sans reprise du contenu des documents :

- Section 13 : hiérarchie, chemins, obligation de consultation avant une décision d'évolution fonctionnelle, d'ergonomie, d'interaction, de friction, de stabilité, de guidage, de rappel ou de notification.
- Point 14 de la règle finale de décision : renvoi vers cette section.
- Orientation actuelle : stabilisation et finalisation de la V3 d'abord ; nouvelles fonctionnalités Android, guidage et V4 suspendus. Cette orientation n'ouvre pas de mandat de stabilisation.

Les instructions antérieures sont conservées, y compris l'interdiction de modifier ce fichier sans autorisation. GOV-01, section 4, constitue cette autorisation pour le présent complément.

## 4. Vérification du blueprint V4

Fichier : `docs/invetory-v4.md`.

| Principe | Constat |
|---|---|
| 1. Inventorisation sélective, sans obligation d'exhaustivité | Absent sous cette formulation. « Inventorisation progressive » ne la couvre pas. |
| 2. Possessions comme ressources offrant des possibilités d'action | Présent dans le périmètre : anticipation de l'usage (§1), actions ancrées sur un bien existant (§4.1), exclusion d'un gestionnaire de tâches (§9). |
| 3. Mémoire externe active de la vie matérielle | Présent (§1 et §10). |
| 4. Rappels jusqu'à réalisation ou abandon | Présent (§4.5 et §5.6). |
| 5. Fréquence par défaut de sept jours, modifiable | Présent (§4.5). |
| 6. Une notification active par action | Présent (§5.4). |
| 7. Report sans modifier la fréquence habituelle | Présent (§4.5 et §5.5). |
| 8. Cloche commune aux quatre espaces | Présent (§2 et §5.1). |

Le guidage utilisateur n'a pas été ajouté au périmètre V4.

## 5. Clarifications apportées

Une seule, dans la liste des principes conservés (§1 de `docs/invetory-v4.md`) :

`Inventorisation sélective et progressive, sans obligation d'exhaustivité.`

Aucun autre paragraphe du blueprint n'a été modifié. Aucune fonctionnalité n'a été ajoutée.

## 6. Contradictions éventuelles

Aucune contradiction ne requiert un arbitrage.

Le choix produit d'un rappel de sept jours (blueprint V4, §4.5) est déjà distingué, dans les fondements scientifiques (§3), d'un résultat expérimental : cet intervalle n'est pas présenté comme démontré. Les deux documents restent compatibles.

Le plan V3 (`docs/Inventory-v3.md`) conserve son périmètre, y compris le report du portage Windows. Les documents directeurs ne le modifient pas.

## 7. Fichiers modifiés

- `.cursor/rules/inventory-engineering.mdc`
- `docs/invetory-v4.md`
- `docs/rapport-v3/gov-01-integration-referentiel-permanent.md`

## 8. Absence de modification applicative

Aucun changement de code, de SQLite, de sauvegarde, de dépendance, de compilation, de test, de développement Windows, d'audit technique, de commit, de tag ou de push.

## 9. Verdict

**VALIDÉ.**

Le référentiel permanent est rattaché aux instructions Cursor et au blueprint V4. La stabilisation V3, le guidage utilisateur et la V4 ne sont pas commencés.
