# V4-UX-02 — Consolidation du rendu chromatique hiérarchique d'Inventory

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-02` (mandat reçu : **V4-UX-02**)  
**Base :** `v4-ux-01` · `v4-ux-01-c1` · `v4-ux-01-c2` · arborescence V4  
**Version :** `2.0.0+6180` · APK arm64 **`versionCode=12180`**  
**APK :** `dist/android/inventory-v4-ux-02-composition-chromatique-2.0.0+6180-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`  
**Install Moto :** **OK** — Wi‑Fi `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp` · `192.168.0.51:33615` · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 18:22:20`  
**Nature :** composition chromatique multi-passes (CustomPainter) — sans refonte fonctionnelle  

---

## 1. Mécanismes examinés et retenus

| Mécanisme (avant) | Limite | Retenu pour V4-UX-02 |
|---|---|---|
| `DecoratedBox` + gradient diagonal par span | Fusion parent/enfant non verticale ; pas de convergence lumineuse commune ; densité non contrôlée | Remplacé |
| `ColoredBox` maître plein viewport (C2) | Couleur plate, sans convergence horizontale | Remplacé par `ChromaticMasterFill` |
| Spans `TreeZoneLayout` + indent `leftForDepth` (C2) | Géométrie de territoires correcte | **Conservé** |
| `TreeRestingAlign` / padding / scroll / gestes | Hors périmètre rendu | **Conservés** |
| Présence / clarté utilisateur | Contredisent composition fixe | UI retirée ; clés DB conservées |

**Rendu retenu :** `CustomPainter` / `Canvas` / `RRect` / `LinearGradient` en passes indépendantes :

1. **Fond maître** — `ChromaticMasterFill` : maître → lumière (repère X commun).  
2. **Territoires** — `_TerritoryPainter` : fusion verticale parent→propre (11 % hauteur) + densité 60 % + arrondi 12 + peek gauche (indent) / droite / bas.  
3. **Convergence lumineuse** — même stops horizontaux (début 51 %, uniforme avant colonne valeurs) sur maître et territoires.  

La géométrie et les interactions d’arbre restent dissociées (peinture derrière les lignes).

---

## 2. Modifications réalisées

| Fichier | Changement |
|---|---|
| `chromatic_harmony.dart` | Palette Minéral surfaces (#ADC5B5 / #C4CDDF) ; constantes composition ; `resolve` sans modulation présence/clarté ; `lightConvergence` |
| `tree_zone_surface.dart` | `ChromaticMasterFill` + `_TerritoryPainter` multi-passes ; `lightUniformX` avant prix+action |
| `appearance_preferences.dart` | Harmonie seule ; clés legacy lues mais non appliquées |
| `settings_screen.dart` | Curseurs présence/clarté retirés |
| `inventory_tree_screen.dart` / `actions_tree_screen.dart` | Branchement `ChromaticMasterFill` + `priceColumnWidth` |
| `appearance_scope.dart` / `inventory_ui.dart` | Appels `resolve` simplifiés |
| Tests appearance | Alignés sur composition fixe |

**Non modifié :** traits, icônes, indentations de lignes, compteurs, gestes, centrage, données métier.

---

## 3. Paramètres et palettes

### 3.1 Constantes de composition (toutes harmonies)

| Paramètre | Valeur |
|---|---:|
| Densité de matière | 60 % |
| Début transition lumière | 51 % largeur composition |
| Fusion supérieure | 11 % hauteur territoire |
| Convergence lumineuse | `#F7F8F6` |
| Rayon | 12 |
| Peek bord | 4 dp |

### 3.2 Minéral (référence V4-UX-02)

**Surfaces :** maître `#DADDDC` · parent `#E0DED5` · contexte `#ADC5B5` · contenant `#C4CDDF`  
**Titres :** inchangés vs mandat (#34463B … #28143F)

Jazz / Funk / Swing : accords inchangés ; même géométrie / densité / gradients / arrondis / lumière.

---

## 4. Preuves (application installée `12180`)

Annexes : `docs/rapport-v4/_v4-ux-02/`

### 4.1 Avant / après

| Fichier | Contenu | Niveau |
|---|---|---|
| `avant-biens-c2.png` | C2 (12179) — maître plat, pas de convergence droite | *observé* (réf. C2) |
| `apres-biens.png` | UX-02 Minéral — territoires + lumière à droite | *observé* |
| `apres-actions.png` / `apres-stock.png` / `apres-acheter.png` | Quatre espaces | *observé* |
| `apres-biens-repli.png` / `apres-biens-ouverture.png` | Continuité repli / ouverture | *observé* |
| `settings-apparence.png` | Harmonie seule (sans présence/clarté) | *observé* |
| `debug-menu2.png` | Menu + composition visible (annexe) | *observé* |

### 4.2 Mesures pixel (Biens après, y≈720)

| x | RGB | Lecture |
|---|---|---|
| 20–40 | ≈(216,219,218) | fond maître |
| 120–200 | ≈(191,203,209) | territoire imbriqué |
| 500–680 | ≈(245,246,244) ≈ `#F7F8F6` | **convergence lumineuse uniforme** derrière valeurs / `+` |

Avant C2 sur la même bande : couleurs encore saturées à droite (x=620 ≈(193,207,202)) — pas d’uniformité `#F7F8F6`.

Stock / Actions : même transition vers (245,246,244) à droite ; fond maître continu au-dessus / en dessous de l’arbre.

### 4.3 Harmonies

| Fichier | Niveau |
|---|---|
| `settings-apparence.png` — chips uniquement (sans présence/clarté) | *observé* |
| `apres-biens-mineral.png` | *observé* |
| `apres-biens-jazz.png` | *observé* |
| `apres-biens-funk.png` | *observé* |
| `apres-biens-swing.png` | *observé* |

Empreintes MD5 distinctes (4/4) ; échantillons de surface imbriquée différents par harmonie — même géométrie / densité / lumière, accords seuls changés.

### 4.4 Acquis fonctionnels *observés*

Traits, icônes, compteurs, `+`, arbre Appartement/Chambre/Support/Bureau/Stationnement/Jeep présents après install → données préservées (*observé*).

---

## 5. Compilation, installation, données

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter analyze` / tests appearance | OK | *compilé* / *testé* |
| APK `versionCode=12180` | OK | *vérifié* |
| `adb_inventory.py install` (Wi‑Fi) | Success | *installé* |
| `firstInstallTime` | `2026-11-25 23:22:32` | *observé* |
| Arbre Biens post-install | Intact | *observé* → données préservées |

---

## 6. Préservation des acquis

| Acquis | Statut |
|---|---|
| Traits / icônes / indentations / gestes / scroll | *implémenté* + *observé* (captures) |
| Quatre espaces | *observé* |
| Préférences : harmonie seule en UI ; clés legacy en base | *implémenté* + *observé* (dump sans Présence/Clarté) |

---

## 7. Limites

1. Réception esthétique **non déclarée** (mandat §7) — réservée à l’utilisateur.  
2. Fusion supérieure 11 % : *implémentée* ; appréciation qualitative sur captures (bande haute teintée parent), non instrumentée ligne à ligne.  
3. Incident transitoire DocumentsUI pendant une tentative d’harmonies — **aucune injection** hors Inventory ; reprise après retour du focus Inventory.

---

## 8. Verdict

| Plan | Verdict |
|---|---|
| Technique (code, compile, tests, install `12180`) | **Satisfaite** |
| Visuel appareil (composition, lumière, 4 espaces, repli, 4 harmonies) | **Favorable** dans le périmètre *observé* |
| Réception esthétique | **Non déclarée** — à l’utilisateur |

Aucun chantier supplémentaire engagé.

**Arrêt** après installation `12180`, preuves Motorola et mise à jour du présent rapport.
