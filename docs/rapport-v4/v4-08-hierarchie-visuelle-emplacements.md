# V4-08 — Hiérarchisation visuelle des emplacements

**Date :** 7 décembre 2026  
**Livré :** `2.0.0+6129` · APK arm64 prêt (`versionCode` ABI **8129**)  
**Install Motorola :** ADB Wi‑Fi offline au moment de la livraison — **données non touchées** ; `adb install -r` dès reconnexion  
**Données expérimentation :** **préservées** — pas de re-seed appareil  
**Seed source :** `tool/seed_v4_05_c8_demo_inventory_test.dart` (corrigé pour futures graines)

---

## 1. Corrections livrées

### 1.1 Consultation des emplacements

| Avant | Après |
|---|---|
| `(n)` collé au titre sur la ligne principale | Retiré de la ligne principale des **emplacements** |
| Total $ cumulé en sous-titre permanent | Retiré de la ligne principale des emplacements |
| — | Disponibles sur la **sous-ligne info** (appui soutenu) : chemin · `(n)` · total $ |

Réutilisation : `InventoryInlineSheet` (+ `contentCountLabel` / `subtreeTotalLabel`). Exactitude inchangée (`loadedChildCount`, `subtreeFinancialTotal`).

Les **contenants-items** conservent `(n)` / total sur la ligne principale (hors mandat « emplacements »).

Effet collatéral utile : les lignes d’emplacement redeviennent **monoposte** (plus de second texte permanent) — densification légère sans changer la géométrie du socle.

### 1.2 Cohérence du seed À acheter

Organisation matérielle existante (emplacements / contenants), sans nouvelle relation métier :

| Besoin | Contexte |
|---|---|
| Cordes de guitare | Appartement → Chambre → Support de guitare |
| Farine | Appartement → Cuisine |
| Lampe de bureau | Appartement → Bureau |
| Serviettes | Appartement → Salle de bain |

**Motorola :** inventaire C8 en cours **non remplacé** (continuité temporelle).

---

## 2. Options de compacité — arbitrage requis

Constat : dans Actions (et partout), les ancêtres emplacement/contenant occupent la même hauteur et la même chrome titre que les feuilles porteuses d’intention. Ce sont surtout un **contexte structurel**.

Pistes adaptées au socle commun (`TreeHierarchy`, `TreeRowPressDetector`, Zones B/C) — **non implémentées** :

| Option | Idée | Bénéfice | Risque / coût |
|---|---|---|---|
| **A — Hauteur réduite** | Padding vertical moindre + titre 13–14 sp **uniquement** pour `NodeType.location` (paramètre d’espace / rôle dans le row existant) | Compacité immédiate, embranchements inchangés | Différence visuelle Biens vs Actions à calibrer ; hit-target ≥ 40 dp à préserver |
| **B — Ancêtres iconographiques** | Emplacements déjà dépliés : icône seule (ou icône + initiale), titre au medium-press / info | Maximal densification Actions | Perte de scan textuel ; accessibilité (label sémantique obligatoire) ; divergence forte vs Biens si mal bornée |
| **C — Chemin compact** | Remplacer la pile d’ancêtres visibles par une seule ligne `Chambre › Support` au-dessus des actions, enfants toujours indentés sous la feuille | Moins de lignes ; contexte lisible | Changement de modèle de projection Actions ; gestes `+` / expansion à redéfinir ; plus lourd que A |

**Recommandation technique (non décision produit) :** commencer par **A** (local, réversible, socle intact). Réserver **B/C** à un mandat Actions dédié si A ne suffit pas après réception.

Préserver dans toute option : guides, indent, sessions, création inline, balayages feuilles.

---

## 3. Validations

| Preuve | Résultat |
|---|---|
| Analyze fichiers touchés | (build livraison) |
| Install `adb install -r` | En attente reconnexion ADB (appareil offline) |
| Re-seed Motorola | **Non effectué** (volontaire — continuité C8) |

---

## 4. Verdict

### **EMPLACEMENTS ALLÉGÉS — SEED À ACHETER COHÉRENT — OPTIONS COMPACITÉ SOUMISES À ARBITRAGE**

**Arrêt.** Pas d’implémentation B/C sans décision.
