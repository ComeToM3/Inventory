# V4-REF-18-C1 — Alignement des territoires chromatiques sur les branchements de l'arborescence

Mandat : « Alignement des territoires chromatiques sur les branchements de l'arborescence » (propriétaire, 18/12/2026), intégré à la qualification et à la livraison cumulatives de V4-REF-18 (`v4-ref-18-arborescence-stock-assistee.md`).

## 1. Besoin

Le fond chromatique d'un groupe doit commencer à l'axe vertical du trait de branchement dont descend ce groupe, et non au début de son icône. La règle vaut pour tous les groupes, à toutes les profondeurs, pour toutes les natures et toutes les harmonies, dans les quatre espaces (Biens, Stock, À acheter, Actions).

## 2. État antérieur et cause

- Un seul point de calcul : `TreeZoneGeometry.leftForDepth(depth)` (`lib/app/appearance/tree_zone_surface.dart`), utilisé par `_RenderChromaticTerritories.paintTerritory` pour tous les espaces.
- Ancienne formule : `4 (padding de ligne) + 8 (slot indicateur) + indentForDepth(depth)`, soit exactement le bord gauche de l'icône de la ligne de tête.
- Le coude d'attache de cette ligne est tracé par `TreeHierarchyGuidePainter` à partir de `TreeHierarchy.guideAxisX(depth − 1)`, l'axe de guide du parent, situé 13 dp plus à gauche (`indentPerLevel` 16 − `branchFromIconLeft` 3). Le territoire laissait donc le coude et l'axe hors du groupe.

## 3. Décision et réalisation

- Nouvelle fonction de géométrie `TreeHierarchy.branchAxisXForDepth(depth)` (`lib/app/tree/tree_hierarchy.dart`), dérivée de `guideAxisX` comme le traceur des branchements :
  - profondeur ≥ 1 : `guideAxisX(depth − 1)`, l'axe où le traceur dessine le coude de la ligne ;
  - racine (profondeur 0, sans branchement) : bord de l'icône, inchangé ;
  - au-delà de `maxVisualIndent` (profondeur ≥ 6), les axes fusionnent et `guideAxisX(5)` = 83 dépasserait l'icône (80). Le résultat est plafonné au bord de l'icône (`min`), sinon l'icône déborderait de son propre territoire. Ce plafond découle de la géométrie existante, ce n'est pas un décalage arbitraire.
- `TreeZoneGeometry.leftForDepth` = `4 + 8 + branchAxisXForDepth(depth)`. L'origine 4 + 8 est celle du gutter dans toutes les lignes de tête de groupe : lignes Biens/Stock/À acheter (`inventory_tree_screen.dart`), chemins condensés (`tree_path_row.dart`), branches et feuilles Actions (`actions_tree_screen.dart`), saisie rapide (`tree_quick_entry_row.dart`). Toutes placent `TreeUnconsultedIndicator` (8) puis `TreeHierarchyGutter` dans un padding horizontal de 4.
- Conséquence géométrique : le territoire d'un enfant commence sur l'axe de descente de son parent (`guideAxisX(depth)` du parent). Les territoires restent emboîtés et strictement croissants de 16 dp par niveau jusqu'à la profondeur 5.
- Chemins condensés (Actions et autres espaces) : le span reçoit la profondeur de la ligne de chemin (`run.start` / `_PathSlot.depth`), dont le coude part du même axe. La correction s'y applique sans traitement particulier.
- Aucun mécanisme créé en parallèle. Composants réutilisés : `TreeHierarchy.guideAxisX`, `indentForDepth`, `TreeZoneGeometry`. Composant créé : la seule fonction `branchAxisXForDepth`. Composant adapté : `leftForDepth`.

## 4. Acquis préservés

Ne sont pas modifiés : le traceur des branchements (`TreeHierarchyGuidePainter`), l'indentation, la position des icônes, titres et commandes, les bords droit et bas (`edgePeek` 4 dp), les hauteurs des groupes (bornes verticales du span inchangées), le rayon 12, la fusion haute, les couleurs, l'opacité de groupe de 60 % et la lumière globale, les règles de rôle (CHR-04) et l'absence de peinture du niveau 0. Les interactions ne sont pas concernées : la peinture des territoires est indépendante du hit-test.

## 5. Vérifications et niveau de preuve

| Vérification | Résultat | Niveau |
|---|---|---|
| Analyse statique des trois fichiers modifiés | Aucune nouvelle remarque ; 6 remarques `prefer_initializing_formals` préexistantes | Qualification technique |
| `test/app/appearance/tree_zone_layout_test.dart` : nouveau test « territory left edge sits on the branch axis of its group » (profondeurs 0 à 8 : égalité avec `guideAxisX(depth − 1)` de 1 à 5, bord strictement à gauche de l'icône, monotonie, plafond au-delà de 5) | Réussi | Qualification technique |
| Tests `test/app/appearance`, `test/app/tree`, `tree_path_convergence_test.dart` | 84 réussis | Qualification technique |
| Suite complète | 391 réussis, 4 ignorés, 4 échecs de chargement, tous extérieurs à cette correction (voir §6) | Qualification technique partielle |
| Chaîne geste → peinture | Examinée : `computeEntries` → `_TerritoryScope` → `collectTerritories` → `paintTerritory` → `leftForDepth`, quatre espaces | Fonctionnalité intégrée (examen) |
| Observation sur le Motorola de référence (`ZT322P23HJ`, `versionCode` 14214, harmonie active de l'appareil) | Conforme dans les quatre espaces (§5 bis) | Qualification sur appareil réel |

## 5 bis. Livraison et observation sur appareil (reprise sur décision du propriétaire)

- Le propriétaire a demandé de livrer sans attendre la stabilisation du chantier parallèle. Un APK 14213 a été construit, mais pendant son transfert sans fil (172 Mo) le chantier parallèle a installé le **14214** (21:03:58), construit à 21:03:40 à partir de l'arbre de travail. Ma correction y est présente depuis 20:05:46. Le 14213, de numéro inférieur, aurait été refusé ; son installation a été interrompue. `firstInstallTime` est inchangé (2026-11-25 23:22:32) : l'installation est cumulative.
- Observation, Inventory au premier plan vérifié avant chaque geste, navigation par les onglets d'Inventory uniquement, une capture par espace :
  - **Biens**, profondeurs 1 à 3 : Appartement et Stationnement commencent sur l'axe vertical de l'Inventaire, Chambre sur l'axe d'Appartement, Support et Bureau 1 sur l'axe de Chambre. Les coudes sont inclus dans les fonds ; icônes, titres, montants et `+` sont inchangés.
  - **Stock**, profondeur 1 : les cinq emplacements commencent sur l'axe racine.
  - **À acheter**, profondeurs 1 et 2 : Costco commence sur l'axe racine et ses quatre besoins s'y emboîtent.
  - **Actions**, profondeurs 1 à 3 : même alignement que Biens.
- Non observé : les autres harmonies (changer l'harmonie modifierait une préférence de l'utilisateur), les profondeurs 4 et plus et les chemins condensés. Ces cas sont couverts par le test de contrat et par l'examen de la chaîne, qui repose sur une formule unique indépendante de l'harmonie et de la nature.

## 6. Limites et contexte de la livraison

- Un chantier parallèle non consolidé modifiait activement `lib/` et `test/` au moment de l'intervention (18/12/2026, de 20:00 à 20:08) : catalogue d'environnement (`lib/core/environment/`, `lib/app/environment/`), `inventory_engine.dart`, `inventory_models.dart`, `inventory_tree_screen.dart`, plus le rapport `docs/rapport-v5/v5-ref-01-…`. Ses tests ne compilaient pas : paramètre `virtual`, getters `place` et `node` dans `environment_catalog_test.dart`, `environment_assistance_test.dart`, `environment_preferences_test.dart` et `inventory_creation_test.dart`. Le test `stock_suggested_tree_test.dart` avait été supprimé ou renommé.
- La livraison a d'abord été suspendue pour ce motif, puis reprise sur décision du propriétaire (§5 bis). Le 14214 installé contient aussi le travail du chantier parallèle (V4-REF-19), qui relève de son propre rapport.

## 7. Actualisations documentaires

- Référentiel fonctionnel : CHR-02, puce « Géométrie des territoires », actualisée ; RET-27 inscrit en section 21 (disposition remplacée et son successeur).
- Rapports historiques (`v4-ux-01-c2`, `v4-ux-02`, `_v4-ref-06-c1/tac-chr-patch.md` X7, `_v4-ref-09/inspections/E-…`) : non réécrits ; ils décrivent l'état antérieur, désormais remplacé par RET-27.

## 8. Identifiants concernés

CHR-02 ; RET-27 ; ARB-01 (axes et `maxVisualIndent`) ; IDN-03 (socle arborescent commun).

## 9. Verdict

Correction implémentée à la source, couverte par les tests ciblés, livrée dans le 14214 et observée conforme sur le Motorola de référence dans les quatre espaces (profondeurs 1 à 3, harmonie active). Niveau réel : qualification sur appareil réel, dans ces limites. Réception utilisateur en attente. Pas de commit.
