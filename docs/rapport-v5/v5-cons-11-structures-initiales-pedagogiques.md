# V5-CONS-11 — Structures initiales pédagogiques

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | Simplification et enrichissement pédagogique des structures initiales |
| **Identifiant de registre** | **V5-CONS-11** |
| **Date** | 20 décembre 2026 |
| **Base** | V5-CONS-10 (code non commité ; appareil non requalifié par ce mandat) |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. Non compilé, non installé |
| **Verdict** | **Implémenté, suite complète réussie — non compilé, non installé, réception utilisateur en attente** |

## 1. Besoin

Remplacer les structures initiales par des arborescences minimales, distinctes et représentatives de Biens et de Stock, pour faire comprendre les trois niveaux, la création rapide et l’exploitation du patrimoine.

## 2. État antérieur

ENV-02 (V4-REF-20/21) : pièces et quelques contenants, sans éléments simples. Biens domestiques = six pièces. Entreprise = Accueil, Administration, Entrepôt, etc. À acheter = union des structures. Constitution unique, confirmation ENV-06, propagation ENV-03.

## 3. Références

ENV-01, ENV-02, ENV-03, ENV-04, ENV-06, DON-06, LIN-02. R-12. Inventaires existants : `constituteIfBlank` seulement si vierge ; `reviseEnvironmentStructure` sans création d’un lieu jamais lié.

## 4. Décisions

- Profil vierge : orientation parent + 3 emplacements + 5 contenants + 5 éléments simples, dans Biens et dans Stock, arbres distincts.
- Natures respectées. Noms stockés selon `InventoryName` ; affichage capitalisé.
- À acheter : structures de Biens et Stock, sans élément simple ni besoin fictif.
- Actions et Analyse : aucun patrimoine initial. Pas d’action, rappel, valorisation ni quantité comptée.
- Éléments proposés non confirmés (ENV-06). Appropriation par renommage ou fiche inchangée.
- Inventaires déjà constitués : inchangés. Lieux des référentiels antérieurs conservés au catalogue pour identité.
- Révision d’orientation : rattache encore un lieu déjà lié même s’il n’est plus dans le référentiel courant ; ne crée rien de nouveau.
- Pas de système pédagogique indépendant. Schéma, format, `pubspec` inchangés.

## 5. Comportements attendus

Domestique — Biens : Chambre principale › Bureau › Ordinateur ; Salon › Étui à guitare › Guitare, Bibliothèque › Livre ; Garage › Support de musculation › Haltères, Coffre à outils › Perceuse. Stock : Cuisine › Réfrigérateur › Lait, Garde-manger › Riz, Congélateur › Légumes surgelés ; Salle de bain › Armoire › Dentifrice ; Buanderie › Étagère › Savon à lessive.

Entreprise — Biens : Bureau › Poste de travail › Ordinateur, Classeur › Documents ; Atelier › Coffre à outils › Perceuse, Établi › Étau ; Entrepôt › Zone de manutention › Chariot. Stock : Réserve › Étagère › Matières premières, Bac de rangement › Emballages ; Espace administratif › Armoire › Papier, Tiroir › Stylos ; Espace d’entretien › Armoire › Désinfectant.

Stock : produit constitué au niveau plein ordinaire, `stockReference` nul. Biens : quantité 1, sans valorisation.

## 6. Réalisations

`EnvironmentCatalog` : arbres pédagogiques ; anciens lieux sans drapeaux de base. `isBaseOf(toBuy)` exclut les éléments simples. `_insertBaseNode` : défauts Stock/Biens des éléments simples. Aide `profileStructureHelp`. Révision : lieux déjà liés hors référentiel courant encore rattachables.

Réutilisés : constitution unique, confirmation, résolution d’icônes, correspondance et propagation structurelles.

## 7. Acquis

Préservés : constitution unique, confirmation, propagation des structures seulement, non-recréation, profils, LIN-02. Enrichis : trois niveaux immédiatement lisibles. Remplacé : référentiels initiaux V4-REF-20/21 (`RET-60`).

## 8. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Catalogue, constitution, confirmation, correspondances, assistance, préférences | 113 réussis | Testé |
| Inventaire déjà constitué : révision sans nouveau référentiel | réussi | Testé |
| Inventaire commencé : `constituteIfBlank` sans effet | réussi | Testé |
| Analyse des fichiers touchés | 0 erreur (1 info préexistante) | Qualification technique |
| `profiles_test` après relance du nettoyage Windows | 9 réussis, 3 exécutions | Testé |
| Suite complète | 654 réussis, 7 ignorés, 0 échec | Qualification technique |
| Installation / appareil | non faite | — |

## 9. Limites

Non observé sur le Motorola. Un profil déjà créé avant ce mandat conserve son arbre. Réception en attente.

Le nettoyage Windows de `profiles_test` restait en course avec la création asynchrone de `photos/` et `documents/` ; le test réessaie la suppression. Assertions métier inchangées.

## 10. Suite complète

Première exécution : 653 réussis, 7 ignorés, 1 échec de nettoyage `profiles_test` (errno 145). Relance après correction du nettoyage : **654 réussis, 7 ignorés, 0 échec**.

## 11. Identifiants

ENV-02, ENV-03, ENV-06, DON-06, RET-60. INDEX §6.8. R-12.

## 12. Verdict

Objectif satisfait au niveau de l’implémentation et de la suite complète. Pas de compilation, d’installation ni de réception.
