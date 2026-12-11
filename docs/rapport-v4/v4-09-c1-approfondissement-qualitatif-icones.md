# V4-09-c1 — Approfondissement qualitatif de la bibliothèque d’icônes

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c1` (correction / approfondissement de `v4-09`)  
**État produit :** V4 (`2.0.0+6131`) — hors cycle V5  
**Orientation :** consolidation §6 — diversité et pertinence des représentations graphiques  
**Nature :** hybride Material + Phosphor Light vendored (MIT) + SVG originaux Inventory  
**Prédécesseur :** `docs/rapport-v4/v4-09-enrichissement-bibliotheque-icones.md`  
**Annexes :** `docs/rapport-v4/_v4-09-c1/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour validation visuelle manuelle

---

## 1. Objectif et périmètre

Enrichir qualitativement les représentations graphiques du catalogue existant, en privilégiant la diversité des glyphes et la reconnaissance des objets, plutôt que de nouvelles clés catalogue.

**Fait**

- Audit des glyphes Material partagés (31 groupes) après `v4-09`.
- Hybride local : conservation Material satisfaisante ; Phosphor Light vendored ; originaux Inventory.
- Remplacements à clés stables (`icon_key` / dictionnaire inchangés côté contrat).
- Harmonisation visuelle (traits outline, teinte applicative `#1F4E4A`, taille arbre ~18–28 dp).
- Planche de validation + tests d’unicité des assets.
- Rapport de réalisation.

**Hors mandat (non engagé)**

- Raffinement linguistique / résolution sémantique (§7).
- Nouvelles clés catalogue ou extension dictionnaire.
- Chantier consolidation suivant.

---

## 2. État de départ (après v4-09, avant c1)

| Indicateur | Valeur |
|---|---:|
| Clés catalogue | **351** |
| Glyphes Material distincts | **313** |
| Groupes de clés partageant le même `IconData` | **31** |
| Représentations hors Material | 0 (à ce stade du livrable Material-only de v4-09) |

Limite principale : plusieurs concepts quotidiens restaient collés au même glyphe (ex. frigo / four / garde-manger → `kitchen_outlined` ; viande / fruits de mer / repas → `set_meal_outlined` ; guitare → glyphe musical générique).

---

## 3. Approche hybride retenue

| Source | Licence | Rôle |
|---|---|---|
| Material Icons (Flutter) | SDK Flutter | Conservée lorsque le glyphe est déjà distinctif et lisible |
| Phosphor Icons Light | MIT, vendored `assets/icons/phosphor/` | Complément pour objets mal représentés |
| SVG originaux Inventory | projet | Création quand aucune ressource adéquate |

Mécanismes réutilisés : `InventoryIconCatalog.specFor` → `InventoryIconOverrides` → `InventoryGlyph` (`flutter_svg`). Aucun appel réseau à l’exécution. `NOTICE.txt` + `LICENSE` Phosphor présents.

---

## 4. Bilan des représentations

### 4.1 Conservées (Material)

**259** clés conservent leur glyphe Material : représentation jugée satisfaisante, ou déjà distinctive après `v4-09` (ex. `breakfast`, `lunch_dining`, `fastfood`, `ramen`, majorité des lieux / électronique / sports).

### 4.2 Remplacées (clés stables, glyphe changé)

**92** clés : le contrat textuel reste le même ; seule la représentation change via `InventoryIconOverrides`.

| Origine du remplacement | Nombre |
|---|---:|
| Phosphor Light | **69** |
| Original Inventory | **23** |
| **Total remplacé** | **92** |

Chaque clé remplacée pointe vers un fichier SVG **distinct** (aucun partage d’asset injustifié entre overrides).

### 4.3 Ajoutées (bibliothèque complémentaire)

**69** représentations Phosphor Light vendored localement, associées 1:1 aux clés remplacées correspondantes. Exemples : `guitar`, `tire`, `coffee_maker` → `coffee-bean`, `pets` → `paw-print`, `wash` → `washing-machine`, `flatware` → `fork-knife`.

### 4.4 Créées (originaux Inventory)

**23** SVG outline conçus pour des objets sans équivalent satisfaisant :

`fridge`, `freezer`, `cooler`, `oven`, `dishwasher`, `vacuum`, `laundry_basket`, `pantry`, `attic`, `hallway`, `greenhouse`, `crate`, `jewelry_box`, `sugar`, `oil`, `chocolate`, `pasta`, `meat`, `seafood`, `spice`, `dairy`, `sauce`, `canned_food`.

---

## 5. Évolution du nombre de représentations graphiques distinctes

| Indicateur | Après v4-09 | Après v4-09-c1 | Δ |
|---|---:|---:|---:|
| Clés catalogue | 351 | **351** | 0 |
| Groupes Material partagés | 31 | **0** (parmi les clés restantes Material) | −31 |
| Représentations graphiques réellement distinctes | **313** | **351** | **+38** |
| Dont Material restants distincts | 313 | 259 | — |
| Dont Phosphor distincts | 0 | 69 | +69 |
| Dont originaux distincts | 0 | 23 | +23 |

Lecture : chaque clé du catalogue dispose désormais d’une représentation visuelle unique. L’enrichissement porte sur la **qualité / distinction**, pas sur la multiplication des clés.

Comptage reproductible : `tool/gen_icon_planche_c1.py` → `docs/rapport-v4/_v4-09-c1/comptage-representations.txt`.

---

## 6. Fichiers touchés (principaux)

| Fichier | Rôle |
|---|---|
| `lib/core/icons/inventory_icon_overrides.dart` | Carte des 92 remplacements |
| `lib/core/icons/inventory_icon_spec.dart` | Spec Material / SVG + origines |
| `lib/core/icons/inventory_icon_catalog.dart` | `specFor` priorise les overrides |
| `lib/app/inventory_glyph.dart` | Rendu unifié police / SVG |
| `assets/icons/phosphor/*` | 69 SVG + LICENSE MIT |
| `assets/icons/original/*` | 23 SVG originaux |
| `assets/icons/NOTICE.txt` | Provenance / licences |
| `pubspec.yaml` | `flutter_svg` + déclaration assets |
| `test/core/icons/icon_board_render_test.dart` | Unicité assets + présence planche |
| `tool/gen_icon_planche_c1.py` | Génération planche HTML |

Acquis préservés : clés catalogue, dictionnaire, résolveur sémantique (non modifié pour §7), picker, `nodes.icon_key`.

---

## 7. Preuves

- `flutter analyze` sur les modules icônes / glyphe / picker / leading / historique : **aucun problème**.
- `flutter test test/core/icons/` : **7 tests OK** (résolveur + unicité SVG + planche présente).
- Planche visuelle : `docs/rapport-v4/_v4-09-c1/planche-glyphes-remplaces.html` (ouvrir localement dans un navigateur ; SVG inline, teinte Inventory, libellés de clés, badges P/O). Ne pas utiliser d’éventuel `.png` vide dans le même dossier.

---

## 8. Limites et réserves

- La planche HTML couvre les **92 remplacements** ; les 259 Material conservés ne sont pas re-plancheés ici (déjà couverts conceptuellement par `v4-09`).
- Certains choix Phosphor restent des approximations raisonnables (ex. `nutrition` → cœur ; `grill` → flamme) — meilleurs que le partage Material antérieur, perfectibles ultérieurement.
- Pas de validation utilisateur visuelle formalisée dans ce rapport : la planche est fournie pour cette réception.
- §7 (linguistique / sémantique) non engagé.

---

## 9. Arrêt

Mandat `v4-09-c1` clos à la livraison du présent rapport et de la planche. Aucun chantier suivant engagé.
