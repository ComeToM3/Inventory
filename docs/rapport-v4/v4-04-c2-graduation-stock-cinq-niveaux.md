# V4-04-C2 — Graduation Stock à cinq niveaux

**Date :** 5 décembre 2026  
**Base :** V4-04-C1 `2.0.0+4107` · SQLite **20** · sauvegarde format **2** / données **6**  
**Livré :** `2.0.0+4108` · SQLite **21** · sauvegarde format **2** / données **6** (inchangé)  
**Mandat :** ajustement fonctionnel ciblé intégré à V4-04 (pas de mandat correctif indépendant ; pas de refonte Stock)

---

## 1. Objectif

Remplacer les quatre niveaux Stock `1 / ½ / ¼ / 0` par cinq niveaux régulièrement espacés, représentés de façon homogène par quarts :

| Affichage | Proportion | Stockage (`nodes.quantity`) |
|---|---|---|
| 1 | 1 | 4 |
| 3/4 | 0,75 | 3 |
| 2/4 | 0,50 | 2 |
| 1/4 | 0,25 | 1 |
| 0 | 0 | 0 |

---

## 2. Changements

| Zone | Mesure |
|---|---|
| Domaine | `StockLevel` : ajout `threeQuarters` ; labels `3/4`, `2/4`, `1/4` ; cycle et stepper mis à jour |
| Persistance | CHECK Stock `quantity IN (0,1,2,3,4)` ; `schemaVersion` **21** |
| Migration 20→21 | `alterTable(nodes)` — **données préservées** ; schémas `< 20` : reconstruction vide (politique inchangée) |
| UI | Réemploi de `InventoryStockLevelStepper` et pastille arbre ; ergonomie / dimensions / gestes inchangés |
| Rappels | Suspension / reprise inchangées : seul le niveau **0** suspend ; `enabled` conservé |
| Autres espaces | Quantités Biens / À acheter non touchées |
| Démo | Seed `tool/v305a_seed_inventory.py` : un produit par niveau |
| Compat. labels | `parseLabel` accepte encore `½` et `¼` |

Signification des soldes existants `0/1/2/4` inchangée ; la valeur `3` devient admissible et distincte (`3/4`).

---

## 3. Références documentaires actualisées

- `docs/Inventory-v3.md` — niveaux Stock
- `docs/invetory-v4.md` — en-tête + §8 Stock
- `docs/v4-contrats-actions-rappels.md` — en-tête + schéma 21
- `docs/testing.md` — garantie Stock 5 niveaux
- `docs/rapport-v4/v4-04-realisation-rappels-transversaux.md` — lien C2

---

## 4. Vérifications

| Niveau | Résultat |
|---|---|
| Implémenté | Oui |
| Compilé / testé | `stock_quantity_test`, `stock_engine_test`, rappels Stock 0/>0 (suite ciblée) |
| Installé / observé appareil | Non exigé pour cet ajustement documenté ici |
| Reçu utilisateur | En attente |

---

## 5. Verdict

### **GRADUATION STOCK CINQ NIVEAUX LIVRÉE**

Arrêt. Pas de V4-05. Pas de commit automatique.
