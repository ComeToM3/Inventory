# V5-CONS-12 — Configuration assistée des rappels et ergonomie tactile de l’arborescence

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | Configuration assistée des rappels et ergonomie tactile de l’arborescence |
| **Identifiant de registre** | **V5-CONS-12** |
| **Date** | 20 décembre 2026 |
| **Base** | V5-CONS-11 installé en `versionCode` 14238 ; structures pédagogiques Domestique présentes |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. APK debug `versionCode` **14239** |
| **Verdict** | **Implémenté, suite complète réussie, installé et observé sur le Motorola — réception utilisateur en attente** |

## 1. Besoin

Rendre lisibles les capacités de notification et leurs conséquences, et faciliter la lecture et la manipulation des caractéristiques de la rangée principale de l’arborescence. Contrats temporels et fonctionnels des rappels inchangés.

## 2. État antérieur

Page Rappels et notifications : diagnostic groupé, réglages Android, essais. Sans aperçu métier ni conséquences concrètes de chaque état (`RET-61`). Rangée principale `minRowHeight` 40, titre 15, Zone B 56, Zone C 40, rappel 44, caractéristiques 12 dp (`RET-62`). Sous-ligne 34 dp.

## 3. Références

PAR-01, RAP-05, ARB-09, ARB-10, ICO-05, TAC-07, TAC-08. Diagnostic, accès Android et essais existants réutilisés.

## 4. Décisions

- Aperçu représentatif : titre d’action et bien associé, commandes Consulter / Reporter / Vu. Mention explicite que Android et le constructeur contrôlent l’apparence réelle.
- Conséquences affichées selon l’état lu : notifications coupées, bannière, son, vibration, horaires, arrière-plan, Ne pas déranger, écran verrouillé illisible, bannière persistante.
- Groupes Essentiel / Présentation / Contexte, avec aide de groupe. Intervention indiquée seulement si le statut n’est ni Disponible ni Non utilisée.
- Rangée principale 48 dp (+20 % par rapport à 40). Titre 16, icône 21, Zone B 64, Zone C 48, rappel 52, caractéristiques 14 dp, cœur 24. Sous-ligne 34, padding de lieu 2/0, indentation 16 inchangés.
- Surfaces des caractéristiques : toute la colonne et la hauteur de la rangée principale. Mécanismes d’édition, validation et annulation conservés.

## 5. Réalisations

`ReminderNotificationPreview` ; `RemindersSettingsPage` ; textes `AppStrings`. Géométrie : `TreeHierarchy`, `InventoryNodeLeading`, `TreeTrailingButton`, `ReminderFrequencyTrailing`, `_ValuationValuePress`, `ReminderIntervalEditTrailing`. Espaces Biens, Stock, À acheter, Actions et Analyse partagent le socle.

## 6. Acquis

Préservés : diagnostic, relecture au retour, essais immédiat et différé, cloche, roulette 1..90, cycle des cœurs, cycle Stock, indentation, rails, sous-ligne. Enrichis : aperçu, conséquences, interventions, densité et surfaces tactiles. Remplacés : `RET-61`, `RET-62`.

## 7. Vérifications

| Contrôle | Résultat | Niveau |
|---|---|---|
| Aperçu, groupes, essai | réussis | Testé |
| Densité et colonnes | réussis | Testé |
| Paramètres et socle arborescent | réussis | Testé |
| Analyse `lib test` | 14 infos préexistantes, 0 erreur nouvelle | Qualification technique |
| Suite complète | 658 réussis, 7 ignorés, 0 échec | Qualification technique |
| `install -r` 14239 | `firstInstallTime` 2026-11-25 23:22:32 inchangé ; `lastUpdateTime` 2026-12-20 14:38:27 | Installé |
| Page Rappels, Motorola 720×1612 | Aperçu « Nettoyer le réfrigérateur » / « Réfrigérateur » ; Consulter / Reporter / Vu ; disclaimer OEM ; groupes et aides ; Notifications et Horaires Disponibles ; arrière-plan Limité avec intervention ; bannière, son, vibration Disponibles ; écran verrouillé À vérifier ; bannière persistante Désactivée ; Contexte ; Essayer maintenant / dans environ 1 minute | Observé |
| Rangées d’arbre | Boutons `+` et lignes Actions 84 px = 48 dp ; fraction Stock « 1 » visible sur Lait, hauteur 84 px | Observé |

Sauvegarde privée avant installation : empreinte sqlite `c6f7d7a7…15e3f`, 48 nœuds. Après installation, même empreinte. Après qualification : 49 nœuds, racine Analyse créée au premier affichage de l’espace ; `updated_at` des racines Inventaire relu ; arbres pédagogiques, Lait au niveau plein, 0 action, 0 rappel, aucune valorisation. Cycle Stock, cœurs, montants et `N🔔` non exercés : les données actuelles n’ont ni valorisation ni rappel, et un cycle modifierait le patrimoine.

## 8. Limites

- Essai de notification non déclenché. Réglages Android non ouverts.
- Valeurs financières importantes, cœurs et intervalles de rappel absents des données ; non observés, non créés.
- Dump d’accessibilité : la fraction « 1 » occupe visuellement la Zone B ; le nœud fusionné couvre la rangée. Surface Flutter : colonne 64 × 48 dp.
- Sous-ligne informationnelle non ouverte pendant cette qualification.
- Réception utilisateur en attente.

## 9. Références actualisées

PAR-01, ARB-09, ARB-10, ICO-05, RET-61, RET-62, Annexe A, contrat Actions et rappels, `docs/testing.md`, `docs/INDEX.md` §6.8, suivi V5, README `rapport-v5`.

## 10. Arrêt

Pas de commit, pas de push.
