# V4-09-c5 — Ressources graphiques complémentaires et précision lexicale

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09-c5`  
**État produit :** V4 (`2.0.0+6131`)  
**Annexes :** `docs/rapport-v4/_v4-09-c5/`  
**Verdict :** **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ** — prêt pour réception manuelle

---

## 1. Ressources explorées

| Ressource | Licence | Commercial | Décision |
|---|---|---|---|
| **Phosphor Icons** | MIT | Oui (notice) | **Conservée** (stock déjà vendored) ; réapprovisionnement `light` via GitHub raw a échoué (404) ; `regular` via jsDelivr OK mais non requis massivement ici |
| **Lucide Icons** (`lucide-static` 0.469.0) | ISC (+ MIT pour héritage Feather listé) | Oui (notice) | **Retenue** — source principale c5 |
| **Tabler Icons** outline 3.26.0 | MIT | Oui (notice) | **Retenue** — compléments ciblés |
| **Iconoir** | MIT (dépôt) | Oui en principe | **Écartée** — instabilité de chemins npm lors du sourcing ; non intégrée faute de pipeline stable |
| **Material Symbols** (pack SVG séparé) | Apache 2.0 | Oui | **Écartée** comme pack SVG — Material déjà embarqué via Flutter |
| Créations originales Inventory | licence projet | Oui | **Conservées** lorsque Lucide/Tabler absents ou peu reconnaissables |

Sources d’approvisionnement utilisées (hors exécution app) : jsDelivr npm + raw GitHub licences. Aucun téléchargement à l’exécution.

---

## 2. Compatibilité commerciale et obligations

| Famille | Droits | Obligations intégrées |
|---|---|---|
| Lucide ISC | usage, copie, modification, redistribution commerciale | `assets/icons/lucide/LICENSE` + `NOTICE.txt` |
| Tabler MIT | idem | `assets/icons/tabler/LICENSE` + `NOTICE.txt` |
| Phosphor MIT | idem | `assets/icons/phosphor/LICENSE` + `NOTICE.txt` |
| Material (Flutter) | Apache 2.0 | SDK Flutter |
| Originaux | projet | `NOTICE.txt` |

Aucune ressource à provenance ou licence insuffisamment établie n’a été intégrée.

---

## 3. Enrichissements graphiques

- Extension de `InventoryIconOrigin` : `lucide`, `tabler`.
- Overrides : **235** clés → SVG (171 Lucide, 9 Tabler, 19 Phosphor, 36 originaux).
- `pubspec.yaml` : dossiers `lucide/` et `tabler/` déclarés.
- Script reproductible : `tool/vendor_c5_icons.py` + manifeste `tool/_c5_vendor_manifest.json`.
- Planche : `_v4-09-c5/planche-complementaires.html`.

Qualité : remplacement prioritaire des originaux c4 peu distinctifs et des Material génériques lorsque Lucide/Tabler offrent un pictogramme clair à ~28 px.

---

## 4. Associations lexicales

### Corrections majeures

| Termes | Avant | Après |
|---|---|---|
| `perceuse`, `drill`, `visseuse`, … | `construction` | **`drill`** |
| `scie`, `saw`, `ponceuse`, chantier | `construction` | `construction` (générique pertinent) |
| `multiprise` | `bolt` | **`power_strip`** |
| `rallonge` | `bolt` | **`extension_cord`** |
| Synonymes outdoor / bureau / charge | partiels | renforcés sur clés c4 |

Dictionnaire régénéré : **1 804 → 1 828** termes (`tool/gen_icon_dictionary.py`).

Démarche : revue des associations génériques face aux clés spécifiques introduites c1–c4, sans refonte du résolveur sémantique.

---

## 5. Résolution automatique — comparatif

| Titre | Avant | Après |
|---|---|---|
| Perceuse sans fil DeWalt | `construction` | **`drill`** |
| percuse sans fil | `construction` | **`drill`** |
| Chargeur USB-C | `charger` | `charger` (glyphe Lucide) |
| Sac de randonnée 45 L | `hiking_pack` | `hiking_pack` (Lucide backpack) |
| Multiprise | `bolt`/`power` | **`power_strip`** |

Détail : `_v4-09-c5/exemples-associations-lexicales.md`.

---

## 6. Évolution quantitative

| Indicateur | Après c4 | Après c5 |
|---|---:|---:|
| Clés catalogue | 402 | **402** (inchangé) |
| Overrides SVG | 143 | **235** |
| Entrées lexicales | 1 804 | **1 828** |
| Familles SVG | Phosphor + original | **+ Lucide + Tabler** |

La couverture conceptuelle (clés) était déjà élargie en c4 ; c5 concentre la **qualité graphique** et l’**alignement lexical**.

---

## 7. Acquis, limites, verdict

**Préservés :** clés, choix manuels, linguistique c2, sémantique c3, local-only runtime, notices de licence.

**Limites :** certains pictogrammes restent des approximations (ex. sleeping bag → bed-single) ; Iconoir non intégré ; pas de plafond atteint sur tout Lucide (sélection ciblée) ; partage ponctuel d’un même fichier SVG entre clés proches (ex. routeur / mesh).

**Preuves :** `flutter analyze` icônes OK ; `flutter test test/core/icons/` OK.

**Verdict :** bibliothèque graphiquement enrichie sous licences commercialement compatibles, dictionnaire mieux aligné — amélioration observable (ex. perceuse → `drill`).

Chantier suivant non engagé.
