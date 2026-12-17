# V4-UX-02-C2 — Transposition fidèle de la composition graphique SVG

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-02-c2` (mandat reçu : **V4-UX-02-C2** — transposition SVG)  
**Base :** `v4-ux-02-c1` · continuité viewport antérieure · référence SVG normative du mandat  
**Version :** `2.0.0+6186` · APK arm64 **`versionCode=14186`** (`--build-number=12186` + décalage split-per-abi +2000, cf. `docs/dev-adb.md`)  
**APK :** `dist/android/inventory-v4-ux-02-c2-transposition-svg-2.0.0+6186-arm64-debug.apk`  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 19:06:42`  
**Nature :** équivalence des opérations SVG → Flutter + harmonisation icône/titre  

---

## 1. Causes techniques des divergences précédentes

| Divergence vs SVG | Cause |
|---|---|
| Lumière sous les territoires | `ChromaticMasterFill` empilait `master → light → child` ; les territoires peints dans le child restaient **au-dessus** de la lumière |
| Zone des valeurs non uniforme | Contours de territoires encore visibles à droite (matière peinte après la lumière) |
| Panneau / rectangle de contenu | Première C2 avait déjà sorti maître+lumière du viewport, mais l’ordre SVG n’était pas respecté |
| Icônes ≠ titres | `InventoryNodeLeading` utilisait `inventoryLegacyTitleColorForNode` alors que les titres suivaient l’harmonie |

Les palettes Minéral / Jazz / Funk / Swing n’étaient pas en cause.

---

## 2. Mécanisme final — transposition SVG → Flutter

Ordre de peinture **viewport** (`_RenderChromaticWorkSurface`) :

| Étape SVG | Flutter |
|---|---|
| 1. Fond maître plein cadre | `canvas.drawRect(bounds, master)` |
| 2. Groupe territoires | Collecte des `_RenderTerritoryScope` (géométrie réelle) ; peinture opaque nest croissant ; nest 0 (zone master Inventaire) non peint |
| 3. Opacité globale 60 % | **Un** `Canvas.saveLayer` + `Color.fromRGBO(255,255,255,0.60)` puis `restore` — pas d’alpha par nest |
| 4. Lumière globale | `LinearGradient` horizontal `#F7F8F6`, α=0→0@51 % →1@`lightFullX`→1 ; shader sur le **viewport entier** |
| 5. Fonctionnel | `context.paintChild` (lignes, titres, icônes, traits, valeurs, `+`) |

Ressources API effectivement utilisées : `Canvas.saveLayer` / `restore`, `CustomPainter` / `RenderProxyBox`, `LinearGradient.createShader`, composition `srcOver` via saveLayer alpha, `NotificationListener<ScrollNotification>` + `markNeedsPaint` pour garder territoires et lumière synchronisés au défilement.

Paramètres conservés : densité 60 %, fusion 11 %, lumière 51 %→79 % (ou avant colonne valeurs), `#F7F8F6`.

Fichiers : `lib/app/appearance/tree_zone_surface.dart`, `inventory_node_leading.dart`, branchements titres/icônes dans `inventory_tree_screen.dart`, `actions_tree_screen.dart`, `inventory_hierarchy_step_selector.dart`.

---

## 3. Harmonisation titres / icônes

- `InventoryNodeLeading` résout la couleur via `inventoryTitleColorForNode` / `AppearanceScope` (même mécanisme que le titre).
- Les lignes passent `color: titleColor` (et `directChildren` lorsque connu).
- Actions / création sœur : icônes sur `appearance.title(ChromaticRole.action)`.
- **Non modifié :** traits de liaison (`treeGuideAccentForTitle` + legacy), boutons `+`, indicateurs de rappel.

Minéral vérifié instrumentalement sur glyphes (ex. Inventaire / Appartement Δ RGB icône–titre = 0 ; pixels glyph Jeep ≈ `#23416D`).

---

## 4. Référence SVG rendue

| Artefact | Emplacement |
|---|---|
| SVG normatif | `docs/rapport-v4/_v4-ux-02-c2/reference-composition.svg` |
| Rendu raster Minéral | `docs/rapport-v4/_v4-ux-02-c2/svg-reference-mineral.png` (360×370) |

Échantillons réf. : gauche ≈ `#DADDDC` ; droite pleine lumière ≈ `#F7F8F6` ; territoires intermédiaires après densité 60 %.

---

## 5. Preuves Motorola (`14186`)

Annexes : `docs/rapport-v4/_v4-ux-02-c2/`

| Capture | Contenu | Niveau |
|---|---|---|
| `apres-svg-biens.png` | Biens ouvert, composition SVG | *observé* |
| `apres-svg-stock.png` / `acheter` / `actions` | 4 espaces | *observé* |
| `apres-svg-biens-{mineral,jazz,funk,swing}.png` | 4 harmonies, MD5 distincts | *observé* |
| `apres-svg-biens-repli.png` / `ouverture.png` | Dynamique repli / réouverture | *observé* |
| `avant-biens.png` | Réf. antérieure (ordre lumière incorrect) | *observé* (réf.) |

### 5.1 Viewport / lumière

Dimensions captures : **720×1612**. Surface de travail ≈ y∈[175,1430] entre barres.

| Mesure (Biens) | Résultat | Niveau |
|---|---|---|
| Continuité verticale zones libres (6 abscisses) | max Δ ≤ 1 | *mesuré* |
| Colonne x≈90 % hauteur utile | 31/31 ≈ `#F7F8F6` (Δ≤2) | *mesuré* |
| Même x lumière : haut / bande arbre / bas | Δ = 0 entre bandes (échantillons hors glyphes) | *mesuré* |
| Stock (Inventaire seul) | Fond maître+lumière pleine hauteur, sans panneau | *observé* + *mesuré* |

### 5.2 Harmonies

| Harmonie | Master libre (x=30,y=250) | Lumière droite |
|---|---|---|
| Minéral | (218,221,220) = `#DADDDC` | ≈ `#F7F8F6` |
| Jazz | (214,208,197) = `#D6D0C5` | idem |
| Funk | (212,206,185) = `#D4CEB9` | idem |
| Swing | (214,206,194) = `#D6CEC2` | idem |

### 5.3 Dynamique / non-régression

| Config | Résultat | Niveau |
|---|---|---|
| 4 espaces | Composition globale stable | *observé* |
| Repli / ouverture | Fond viewport inchangé ; territoires suivent le contenu | *observé* |
| Traits / `+` / scroll / centrage | Préservés | *implémenté* + *observé* |
| Données | `firstInstallTime` inchangé | *observé* |

---

## 6. Compilation / install

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | 9/9 OK | *testé* |
| `flutter analyze` (appearance) | infos style seulement | *compilé* |
| Build arm64 debug `+6186` / `12186` | OK → `versionCode` installé **14186** | *compilé* |
| Install Wi‑Fi | Success | *installé* |

---

## 7. Critères d’acceptation

| Critère | Verdict |
|---|---|
| Fond maître = viewport | **Satisfait** (*observé* / *mesuré*) |
| Composition ≡ opérations SVG | **Satisfait** (ordre + saveLayer 60 %) |
| Densité groupe 60 % | **Satisfait** (*implémenté* + contrat test) |
| Fusion supérieure 11 % | **Satisfait** (*implémenté*) |
| Limite inférieure naturelle | **Satisfait** (*observé*) |
| Lumière unique globale | **Satisfait** (*mesuré* continuité) |
| Territoires dissous à droite | **Satisfait** (*mesuré* bande lumière) |
| Zone valeurs / `+` uniforme | **Satisfait** (*mesuré*) |
| Pas d’assombrissement artificiel | **Satisfait** (*observé*) |
| Pas de rectangle de peinture perceptible | **Satisfait** (*observé* / *mesuré*) |
| Icônes = titres | **Satisfait** (*implémenté* + *mesuré* sur glyphes) |
| 4 harmonies, même mécanique | **Satisfait** (*observé*) |
| Dynamique | **Satisfait** (*observé*) |
| Données / fonctionnalités | **Intactes** (*observé*) |

---

## 8. Limites / obstacles

1. Réception esthétique **non déclarée** (utilisateur).  
2. Pendant l’install, `NotificationShade` / HUN rappel Inventory ont retardé le focus ; qualification reprise après `statusbar collapse` + `ensure` (sans injection sur app étrangère). Un passage ChatGPT a annulé un tap (règle focus) ; récupération OK.  
3. Échantillons pixel sur traits de liaison (legacy) ≠ couleur de titre — **attendu** (hors mandat de recoloration).  
4. `versionCode` arm64 split = build-number + 2000.

---

## 9. Verdict

| Plan | Verdict |
|---|---|
| Transposition SVG (ordre + densité groupe + lumière après) | **Conforme** dans le périmètre vérifié |
| Surface de travail intégrale | **Conforme** |
| Icônes / titres | **Conforme** |
| 4 espaces / 4 harmonies | **Conforme** |
| Réception esthétique | **Non déclarée** |

Aucun chantier supplémentaire engagé.

**Arrêt** après installation `14186` et livraison du présent rapport.
