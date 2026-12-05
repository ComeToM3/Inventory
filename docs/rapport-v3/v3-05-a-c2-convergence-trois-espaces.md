# V3-05-A-C2 — Convergence fonctionnelle et ergonomique des trois espaces

**Date :** 27 novembre 2026  
**Verdict :** CONVERGENCE DES TROIS ESPACES VALIDÉE — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Résumé exécutif

Les trois espaces partagent déjà le même arbre (`InventoryTreeScreen`), le même contrôleur et la même fiche (`InventoryCreationScreen`). Les divergences restantes étaient surtout des branches historiques ou métier. Quatre corrections proportionnées ont été livrées en **2.0.0+4058** et installées sur le Motorola `ZT322P23HJ` : création rapide étendue à Stock / À acheter, orthographe d’affichage des chemins de position, parseur monétaire unique à l’acquisition, niveau de stock différé jusqu’à Enregistrer. Les différences métier (objectifs, médias, niveaux, prix cible, acquisition) sont conservées. La validation manuelle utilisateur reste à faire.

## 2. Matrice comparative initiale

| Dimension | Biens | Stock | À acheter | Classe |
|---|---|---|---|---|
| Widget d’arbre | `InventoryTreeScreen` | même | même | CE |
| Indentation / chevrons / racines | communs | communs | communs | CE |
| Miniatures photo | oui | non | non | DJ |
| Balayage objectifs / retrait | oui | non | non | DJ |
| Création rapide (triple-tap) | oui | **non** | **non** | **DH** |
| Bouton `+` / menu Ajouter | oui | oui | oui | CE |
| Drag / réordonnancement | oui | oui | oui | CE |
| Fiche création/édition | même écran | champs stock | champs besoin | DJ (champs) |
| Roulette position | oui | oui | oui | CE |
| Orthographe affichage arbre | oui | oui | oui | CE |
| Orthographe chemin désambiguïsation | **brut** | **brut** | **brut** | **DH** |
| Parseur prix acquisition | — | — | `_parseCents` parallèle | **DH** |
| Niveau stock à l’édition | — | persisté immédiat | — | **DH** |
| Objectifs Vendre/Donner/Réparer | oui | non | non | DJ |
| Documents / photo | oui | non | non | DJ |

CE = convergence existante · DJ = divergence justifiée · DH = divergence historique injustifiée

## 3. Composants et mécanismes partagés existants

- `MainNavigationScreen` → un `InventoryTreeScreen` par espace.
- `InventoryTreeController(engine, space:)`.
- `InventoryCreationScreen`, `InventoryParentField`, `InventoryCompactRoulette`.
- `InventoryNodeLeading`, `inventoryDisplayName` / `InventoryName` / `TitleOrthography`.
- `InventoryActionBar`, `InventoryThumbBody`, styles `inventoryGoodsOutlinedStyle`.
- Recherche, historiques (écrans distincts mais `inventoryDisplayName` à l’affichage).

## 4. Divergences historiques identifiées

1. Création rapide limitée à Biens (`_quickEligible`).
2. `pathLabel` du sélecteur de position construit avec `node.name` brut.
3. `_parseCents` (double/round) parallèle à `parseCadCents` dans `PurchaseAcquireScreen`.
4. Niveau stock écrit immédiatement via `setStockLevel` hors Enregistrer/Annuler.

## 5. Différences métier volontairement conservées

- Biens : objectifs, photo, documents, valorisation $, quantité entière, retrait.
- Stock : niveaux 1/½/¼/0, quantité de référence, pas de valorisation financière, pastille de niveau dans l’arbre.
- À acheter : quantité restante, prix cible, parcours Acheter / Abandonner, `PurchaseAcquireScreen`.
- Pas de transposition des objectifs ni des médias hors Biens.

## 6. Corrections et propagations réalisées

| Correction | Avant | Après |
|---|---|---|
| Création rapide | Biens seulement | Triple-tap emplacement/item dans les **trois** espaces, paramètres adaptés (pas de valorisation hors Biens ; stock démarre plein côté moteur ; à acheter qty 1) |
| Chemins de position | Noms bruts si homonymes | `InventoryName.display` dans `listContainmentCandidates` |
| Prix payé acquisition | `_parseCents` float | `parseCadCents` unique |
| Niveau stock fiche | Persisté au tap | État local ; persistance à Enregistrer ; Annuler restaure |

## 7. Vérification transversale orthographique

- Affichage arbre, historiques, recherche, acquisition, dialogues : déjà via `inventoryDisplayName`.
- Champs de saisie : `node.name` original conservé.
- SQLite / sauvegarde : `normalizeForStorage` (trim uniquement).
- Recherche : `moor_contains` + `matchesQuery` (forme originale et corrigée) pour chaque espace.
- **Corrigé :** libellés de désambiguïsation du sélecteur de parent.

## 8. Harmonisation des arborescences

- Même rendu, mêmes gestes de base.
- Création rapide et délai de tap sur emplacements désormais communs.
- Balayage objectifs/retrait : non propagé (métier Biens).

## 9. Harmonisation des fiches

- Composants communs déjà partagés.
- Stock : sémantique Enregistrer/Annuler alignée pour le niveau.
- Prix cible À acheter reste en saisie texte (arbitrage roulette non tranché).

## 10. Anciennes implémentations retirées

- `_parseCents` supprimé de `purchase_acquire_screen.dart`.
- Pas de nettoyage général du code mort du contrôleur (hors périmètre).

## 11. Matrice comparative finale

| Dimension | Statut |
|---|---|
| Arbre / indentation / chevrons | CE |
| Création rapide | **convergé** |
| Orthographe consultation | **convergé** (y compris chemins) |
| Parseur monétaire acquisition | **convergé** |
| Niveau stock vs Enregistrer | **convergé** |
| Objectifs / médias / niveaux / prix cible | DJ conservées |
| Balayage Stock / À acheter | non étendu (ENA / arbitrage) |
| Roulette prix cible | non (arbitrage) |

## 12. Extensions non réalisées

| Sujet | Motif |
|---|---|
| Balayage acquisition / abandon sur À acheter | Décision produit ; pas d’invention de geste |
| `InventoryValuationField` pour prix cible / payé | Arbitrage ergonomique (roulette vs texte) |
| Photos / documents hors Biens | Non autorisé sans extension explicite |
| Objectifs hors Biens | Hors responsabilité métier |
| Nettoyage large du code mort | Hors mandat |

## 13. Fichiers modifiés

- `lib/app/inventory_tree_controller.dart`
- `lib/app/inventory_tree_screen.dart`
- `lib/app/inventory_creation_screen.dart`
- `lib/app/purchase_acquire_screen.dart`
- `pubspec.yaml` → `2.0.0+4058`
- Artefact : `dist/android/Inventory-v3-05a-c2-debug-arm64.apk`

## 14. Compilation et installation Motorola

| | |
|---|---|
| Appareil | `ZT322P23HJ` (moto g24 power) |
| Commande | `adb -s ZT322P23HJ install -r …arm64.apk` |
| versionName / versionCode | 2.0.0 / **4058** |
| Démarrage | OK, `MainActivity` au premier plan |

## 15. Comportements réellement démontrés

- Accès Biens / Stock / À acheter sur le Motorola (onglets).
- Installation et lancement de 4058.
- Preuves code des quatre corrections (analyse statique + compile propre).

Non substitué à la validation manuelle : triple-tap Stock/À acheter, Annuler après changement de niveau, chemins homonymes corrigés, saisie prix payé.

## 16. Réserves restantes

- Validation manuelle utilisateur sur Motorola.
- Validations UI V3-03 encore ouvertes.
- Réception physique complète de l’intégrité sauvegarde (V3-05-A) encore attendue pour données personnelles.
- Arbitrages documentés §12.

## 17. Verdict

**CONVERGENCE DES TROIS ESPACES VALIDÉE — RÉCEPTION UTILISATEUR ATTENDUE**

Inventory **2.0.0+4058** est installé et ouvert sur le Motorola pour validation manuelle.
