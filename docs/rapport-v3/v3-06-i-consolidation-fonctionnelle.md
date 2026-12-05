# V3-06-I — Consolidation fonctionnelle et ergonomique des trois espaces

**Date :** 30 novembre 2026  
**Base audit :** `2.0.0+4073` (AUD-02)  
**Livré / installé :** `2.0.0+4083` → Motorola `versionCode` **6083**  
**Verdict :** **VALIDÉ SOUS RÉSERVES**

## 1. Corrections réalisées

| Id | Objet | Statut |
|---|---|---|
| A | Destination d’acquisition = sélection réelle ; `+` création de position ; V3-06-E intact | Implémenté ; acquisition réelle observée sur Motorola |
| B | Champs ~48 dp (prix cible, qté référence, prix payé) ; « Abandonner » ellipsis | Implémenté ; hauteur forcée `valuationControlHeight` |
| C | Renommage rapide via balayage → champ `_QuickAddRow` en mode édition | Implémenté |
| D | `_GoodsSwipeRow` → `_TreeSwipeRow` configurable (Biens / Stock / À acheter) | Implémenté ; panneau emplacement observé |
| E | Valorisation financière rapide (tap colonne prix + roulette) | Implémenté ; cœurs restent en fiche |
| F | Emplacement → bien-contenant (fiche, même id, descendants conservés) | Implémenté (`convertLocationToItemContainer`) |

Correctif de non-régression pendant la livraison : `SizedBox.expand()` dans la colonne prix (emplacement sans montant) effondrait les lignes dans le `ScrollView` à hauteur non bornée → remplacé par `SizedBox.shrink()`. `StackFit.expand` conservé sur le `Stack` de l’arbre.

## 2. Causes confirmées et mécanismes retenus

**Acquisition (AUD-02 RF).** `InventoryCompactRoulette` ne notifie qu’au changement d’index. Affichage index 0 ≠ `_destinationParent`.  
**Mécanisme :** `InventoryParentFieldState._syncSelectionWithCandidates()` commit le premier candidat admissible (ou efface une sélection devenue inadmissible) après chargement / rafraîchissement. `showQuickAdd` réutilise la création d’emplacement des fiches.

**Dimensions (AUD-02 DH).** `isDense` sans icône → décorateur ~24 dp.  
**Mécanisme :** `SizedBox(height: valuationControlHeight)` + `InputDecoration` sans `isDense` sur les trois champs concernés. Barre d’actions : `maxLines: 1` + `ellipsis` pour « Abandonner ».

**Balayages / renommage.** Ancien `_GoodsSwipeRow` limité aux items Biens.  
**Mécanisme :** `_TreeSwipeRow` unique ; largeur = nombre d’actions × 44 dp ; aucune opération métier au seul balayage.

**Valorisation.** Tap sur la zone prix Biens (hors sentimental / niveau Stock) → roulette financière existante + validation explicite.

**Reclassification.** `InventoryEngine.convertLocationToItemContainer` : même id, `quantity=1`, `objective=none`, valorisation vide ; racine permanente refusée.

## 3. Parcours d’acquisition réellement terminés

Sur **Motorola** (`192.168.0.51:36135`), besoin réel **Friteuse** :

1. Balayage RTL → **Acheté** → écran « Confirmer l’achat ».
2. Destination **Biens** ; position déjà **Appartement** (sous-libellé Support) **sans défilement** de la roulette.
3. `+` de création de position présent.
4. Validation **Acheté** → snackbar « Achat enregistré. »
5. Friteuse absente de À acheter ; présente sous **Appartement** dans Biens.

Captures : `docs/rapport-v3/_v3-06-i/33-acq.png`, `34-apres-achat.png`, `35-biens-apres-achat.png`.

Non rejoués sur Motorola dans cette session (données personnelles) : destination Stock / produit existant ; création de position depuis l’acquisition ; cas « aucune destination ». Exercés en code et, pour le sync parent, confirmés par le parcours Biens ci-dessus.

## 4. Dimensions observées avant / après

| Champ | Avant (AUD-02) | Après (code) |
|---|---|---|
| Prix cible (À acheter) | ~24 dp (`isDense`) | `valuationControlHeight` (48) |
| Quantité de référence (Stock) | ~24 dp | idem |
| Prix payé (acquisition) | ~24 dp | idem |

Mesure pixel-perfect 48 dp non reprise au micromètre sur Motorola ; structure alignée sur les contrôles de référence (nom, stepper, boutons carrés). « Abandonner » : ellipsis une ligne dans `InventoryActionBar`.

## 5. Matrice finale des actions (balayage)

| Espace / type | Gauche → droite | Droite → gauche |
|---|---|---|
| Racine (3 espaces) | — | — |
| Emplacement Biens | Renommer, Supprimer | — |
| Bien / bien-contenant Biens | Renommer, Retirer, Supprimer | Vendre, Donner, Réparer, Aucun |
| Emplacement / produit Stock | Renommer, Supprimer | — |
| Emplacement À acheter | Renommer, Supprimer | — |
| Besoin À acheter | Renommer, Supprimer | Acheter, Abandonner |

Confirmations distinctes inchangées. Racine non supprimable. Nœud non vide non supprimable. Retirer ≠ abandon ≠ suppression.

Observé Motorola : panneau Renommer / Supprimer sur emplacement **Jeep Patriot 2011** (`36-swipe-emplacement.png`).

## 6. Renommage rapide

1. Balayage → Renommer.  
2. `_QuickAddRow(rename: true)` remplace la ligne ; nom brut prérempli ; clavier.  
3. Validation → `InventoryTreeController.renameNode` → `InventoryEngine.renameNode` (pas de delete/recreate).  
4. Id, parent, ordre, type, descendants, quantité, valorisation, médias, historique inchangés.  
5. Affichage via `inventoryDisplayName` ; stockage = nom brut.  
Racine : fiche uniquement.

## 7. Valorisation rapide

Tap colonne prix (Biens, item/container, mode non sentimental) → roulette `InventoryCompactRoulette` (pas financiers existants) → coche / croix. Ouverture sans mutation silencieuse. Équivalence « aucune » / 0 $ conservée.  
**Limite :** cœurs sentimentaux restent en fiche (compacité arbre).

## 8. Reclassification et intégrité

- Entrée fiche Biens emplacement : « Transformer en bien-contenant ».  
- Conserve id, nom, parent, ordre, descendants, médias, historique.  
- Initialise quantité 1 et objectif Aucun ; valorisation à renseigner ensuite.  
- Refus : racine permanente ; hors Biens ; type ≠ location.  
- Pas de transition inverse nouvelle ni de migration schéma.  
- Pas de conversion auto des descendants.

Exercice UI conversion sur Motorola : non abouti dans la session (navigation fiche interrompue). Code moteur + bouton fiche en place.

## 9. Composants réutilisés

`InventoryTreeScreen`, `InventoryTreeController`, `_TreeSwipeRow` (ex-`_GoodsSwipeRow`), `_QuickAddRow`, `InventoryCreationScreen`, `InventoryInlineSheet`, `InventoryParentField`, `InventoryCompactRoulette`, `InventoryQuantityStepper`, `InventoryActionBar`, `PurchaseAcquireScreen`, `InventoryEngine`.

## 10. Implémentations redondantes retirées

- Ancien balayage Biens-only remplacé (pas de second composant parallèle).  
- Pas de second système de création / sélection de position.  
- Pas de second champ de saisie rapide pour le renommage.

## 11. Fichiers modifiés (périmètre V3-06-I)

Principaux :

- `lib/app/inventory_parent_field.dart` — sync sélection / `showQuickAdd`
- `lib/app/purchase_acquire_screen.dart` — parent sync, `+`, prix payé 48 dp
- `lib/app/inventory_creation_screen.dart` — champs 48 dp, conversion emplacement
- `lib/app/inventory_action_bar.dart` — ellipsis libellés
- `lib/app/inventory_tree_screen.dart` — swipes, rename, valorisation, shrink prix
- `lib/app/inventory_tree_controller.dart` — `renameNode`, `updateItemValuation`, `convertLocationToItemContainer`
- `lib/core/domain/inventory_engine.dart` — `renameNode`, `convertLocationToItemContainer`
- `lib/app/app_strings.dart` — libellés conversion / rename
- `pubspec.yaml` — `2.0.0+4083`

## 12. Version compilée et installée

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4083` |
| APK | `app-arm64-v8a-debug.apk` |
| Appareil | Motorola `moto_g24_power` — `192.168.0.51:36135` (ADB Wi‑Fi) |
| `versionCode` installé | **6083** |
| Installation | `adb -s 192.168.0.51:36135 install -r` (pas `flutter install`) |

L’émulateur n’est **pas** la cible de validation lorsque le Motorola est joignable en Wi‑Fi (consigne utilisateur).

## 13. Captures de l’application réelle (Motorola)

Sous `docs/rapport-v3/_v3-06-i/` :

| Fichier | Contenu |
|---|---|
| `20-moto-biens.png` | Arbre Biens après install 6083 |
| `21-moto-stock.png` | Stock |
| `22-moto-acheter.png` | À acheter (avant achat) |
| `33-acq.png` | Acquisition Friteuse, position Appartement pré-sélectionnée |
| `34-apres-achat.png` | Snackbar succès ; besoin retiré |
| `35-biens-apres-achat.png` | Friteuse sous Appartement |
| `36-swipe-emplacement.png` | Renommer / Supprimer sur emplacement |

## 14. Limites et arbitrages

- Valorisation sentimentale : fiche seulement.  
- Conversion emplacement → contenant : non rejouée bout-en-bout sur Motorola dans cette session.  
- Hauteurs 48 dp : vérification structurelle + captures formulaire ; pas de mesure instrumentation.  
- Gestes ADB ≠ réception tactile physique fine (triple clic, seuils).  
- Données Motorola réelles utilisées ; pas de wipe.

## 15. Verdict

**VALIDÉ SOUS RÉSERVES**

Implémenté : A–F. Observé sur Motorola : arbre trois espaces, acquisition sans défilement préalable + enregistrement réel, balayage emplacement (renommer/supprimer), non-régression d’affichage après correctif colonne prix.  
Reste à valider manuellement au doigt : renommage rapide complet, roulette valorisation + persistance totaux, conversion fiche emplacement→contenant, cas Stock / création de position depuis acquisition, triple clic.
