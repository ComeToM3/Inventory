# V4-UX-03-C3 — Enrichissement de la bibliothèque d’harmonies et expressions nocturnes

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-03-c3` (mandat reçu : **V4-UX-03-C3**)  
**Base :** V4-UX-03 · C1 · C2 · V4-UX-02-C2  
**Version :** `2.0.0+6194` · APK arm64 **`versionCode=14195`**  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 20:52:28`  
**Nature :** 21 harmonies / 4 familles · convergence par harmonie · thème sombre dérivé de l’harmonie

---

## 1. Inventaire des 21 harmonies

| Famille | Harmonies | Expression |
|---|---|---|
| **Musicales** (4) | Jazz, Funk, Swing, Classique | Claire |
| **Matières** (7) | Minéral, Graphite, Pigments naturels, Encre et papier, Titane, Porcelaine, Obsidienne | Claire |
| **Nocturnes** (5) | Nocturne, Éclipse, Midnight Jazz, Forêt nocturne, Ambre | Sombre |
| **Élégance** (5) | Rose poudré, Améthyste, Pivoine, Lavande, **Velours** | Claire ×4 + **Velours sombre** |

Total : **15 claires** · **6 sombres** (5 Nocturnes + Velours).

Les cinq harmonies consolidées (Jazz, Funk, Swing, Classique, Minéral C2) sont **préservées** bit à bit sur titres, surfaces et chrome mandatés.

---

## 2. Palettes effectivement utilisées

### 2.1 Titres / icônes et surfaces

Les 21 accords titres (6 rôles) et surfaces (4 zones + convergence) sont ceux du mandat, enregistrés dans `ChromaticHarmonies` (`lib/app/appearance/chromatic_harmony.dart`).

La **convergence lumineuse** est désormais **par harmonie** (`ChromaticHarmony.lightConvergence`) — plus une constante unique `#F7F8F6` pour toutes.

Composition inchangée : densité **60 %**, fusion **11 %**, lumière **51 → 79 %**, moteur `tree_zone_surface.dart` non modifié.

### 2.2 Chrome applicatif (dominantes / accents prescrits)

| Harmonie | Dominante | Accent | Neutre (scaffold) |
|---|---|---|---|
| Jazz | `#34364D` | `#C8D0C7` | `#F7F8F6` |
| Funk | `#38492C` | `#C2CCAF` | `#F7F8F6` |
| Swing | `#533B30` | `#CEC5B2` | `#F7F8F6` |
| Classique | `#2C4C3B` | `#B7CBB9` | `#F7F8F6` |
| Minéral | `#293E52` | `#ADBFD2` | `#F7F8F6` |
| Graphite | `#30363A` | `#C5CCD0` | `#F7F8F6` |
| Pigments naturels | `#41463E` | `#AEBBAC` | `#F5F3ED` |
| Encre et papier | `#292F36` | `#D2D6CF` | `#FAF8F2` |
| Titane | `#343D49` | `#B4C0CA` | `#F5F7F8` |
| Porcelaine | `#45515D` | `#D9E1E4` | `#F7F8F6` |
| Obsidienne | `#242629` | `#ADB4BA` | `#F7F8F6` |
| Nocturne | `#151D30` | `#A0C9E3` | `#171E2B` |
| Éclipse | `#161719` | `#B2CDD0` | `#1B1D20` |
| Midnight Jazz | `#241D30` | `#C7B5E6` | `#211D2B` |
| Forêt nocturne | `#14261F` | `#9ED4B1` | `#192720` |
| Ambre | `#2A201A` | `#E3C18B` | `#241E19` |
| Rose poudré | `#805363` | `#D7B8C5` | `#F7F8F6` |
| Améthyste | `#59436F` | `#C6B5D8` | `#F7F8F6` |
| Pivoine | `#873D59` | `#DDB2C3` | `#F7F8F6` |
| Lavande | `#626183` | `#C9C5E0` | `#F7F8F6` |
| Velours | `#352332` | `#F0B9D0` | `#2D222E` |

### 2.3 Compléments chrome introduits

Pour chaque harmonie : `dominantDeep`, `selectionSoft`, `focusAccent`, `card`, `outline`, `mutedText`, `chipFill`, `selectedRow`, `navUnselected`, `onDominant`, **`bodyText`**, **`treeGuide`**, **`isDark`**.

- Harmonies historiques : chrome C1/C2 **inchangé** (+ champs `bodyText` / `treeGuide` dérivés sans altérer les rôles déjà reçus).
- Nouvelles claires : compléments calculés depuis dominante / accent / convergence.
- Nocturnes + Velours : surfaces sombres (`card` = parent structurel, `neutralSurface` = convergence), textes clairs (`bodyText`), traits d’arbre adaptés (`treeGuide`).

Aucun réglage indépendant de mode sombre : `ChromaticExpression` est porté par l’harmonie.

---

## 3. Modifications réalisées

| Fichier | Changement |
|---|---|
| `chromatic_harmony.dart` | 21 ids · familles · expression · convergence par harmonie · registre ordonné |
| `harmony_chrome.dart` | 21 chromes · `bodyText` / `treeGuide` / `isDark` |
| `app_theme.dart` | `Brightness` selon expression · textes/listes/chips sur `bodyText` · AppBar sans surface tint M3 · nav C2 préservée |
| `tree_hierarchy.dart` | `strokeColor` → `InventoryColors.treeGuide` |
| `settings_screen.dart` | Sélecteur par familles + aperçus chromatiques live |
| `app_strings.dart` | Libellés 21 + 4 familles |
| `inventory_ui.dart` / `inventory_glyph.dart` | Contrastes nocturnes (body / onSurface) |
| Tests `test/app/appearance/` | Contrats 21 · 6 sombres · préservation des 5 |

**Non modifié :** moteur V4-UX-02-C2 (`tree_zone_surface.dart`), gestes arbre, sémantique erreurs/rappels/cœur.

---

## 4. Preuves Motorola (`14195`)

Annexes : `docs/rapport-v4/_v4-ux-03-c3/`

| Artefact | Contenu | Niveau |
|---|---|---|
| `settings-selector-top/mid/bottom.png` | Sélecteur 4 familles, défilable | *observé* |
| `settings-<harmonie>.png` × 21 | Tuile sélectionnée | *observé* |
| `<harmonie>-biens.png` × 21 | Plein écran Biens | *observé* / *mesuré* |
| `planche-21-harmonies.png` | Planche comparative 21 captures | *observé* |
| `nocturne-search.png` / `nocturne-bell.png` | Recherche + bulle rappels (sombre) | *observé* |
| `mineral-apres-restart.png` | Persistance Minéral après cold start | *mesuré* |

### 4.1 AppBar ↔ navigation (Δ RGB vs dominante)

Échantillons après correction `surfaceTintColor: transparent` sur AppBar :

| Harmonie | AppBar Δ | Nav Δ | Maître Δ |
|---|---:|---:|---:|
| 20 / 21 (hors Graphite spot) | **0** | **0** | **0** |
| Graphite | **0** (x=80–120 ; x=200 touche badge notif) | **0** | **0** |

Correspondance AppBar / nav : **identique** sur les 21 (mesure nav solide ; AppBar Graphite contaminée localement par pastille notification à x≈200).

### 4.2 Expressions nocturnes

| Contrôle | Résultat | Niveau |
|---|---|---|
| Brightness Material sombre | OK (tests + observation) | *testé* / *observé* |
| Scaffold / cartes non blancs | OK | *mesuré* |
| Maître / convergence sombres | Δ **0** | *mesuré* |
| Recherche / cloche Nocturne | Surfaces sombres cohérentes | *observé* |
| Traits de liaison | Couleur adaptée, géométrie inchangée | *observé* |

### 4.3 Contrastes (WCAG AA — *mesuré* sur valeurs prescrites)

| Paire | Exemples | Ratio |
|---|---|---:|
| Blanc / dominante AppBar | 21 harmonies | **5,90 → 17,94** (tous ≥ 4,5) |
| Titre Inventaire / maître | Nocturne 8,18 · Minéral 6,89 · Lavande 5,45 | ≥ 4,5 |
| Accent / dominante (composant) | Nocturne 9,56 · Minéral 5,86 · Lavande 3,53 | ≥ 3,0 |

Aucune palette prescrite altérée pour le contraste.

### 4.4 Préservation des cinq harmonies + composition

| Critère | Preuve |
|---|---|
| Jazz / Funk / Swing / Classique / Minéral | Dominantes et maîtres Δ **0** sur appareil |
| Densité / fusion / lumière | Tests composition 4/4 |
| Titres = icônes | Contrat rôles inchangé |

### 4.5 Persistance / données

| Contrôle | Résultat |
|---|---|
| Cold restart → Minéral | AppBar/nav `#293E52` |
| `firstInstallTime` | Inchangé |
| Clé `appearance.harmony` | Compatibilité parse + fallback `mineral` |

---

## 5. Compilation / tests

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | **20/20** OK | *testé* |
| Build / install | `14195` Success | *compilé* / *installé* |

---

## 6. Limites et divergences

1. **Réception esthétique non déclarée.**  
2. Compléments chrome (deep / soft / outline…) des **16 nouvelles** harmonies sont **dérivés** des dominantes/accents/convergences prescrits — non listés exhaustivement dans le mandat.  
3. Échantillon AppBar à x=200 peut croiser la pastille de notification (cas Graphite) ; la barre utile et la nav restent à la dominante.  
4. Qualification composants nocturnes ciblée (Biens, recherche, cloche, paramètres) — pas un parcours exhaustif de chaque fiche de chaque harmonie sombre.  
5. Scripts one-shot de génération palette : `tool/_gen_ux03_c3_palettes.py` / `_assemble_ux03_c3.py` (non exécutés à l’usage courant).

---

## 7. Verdict

| Dimension | Verdict |
|---|---|
| Conformité des palettes prescrites | **Conforme** (*testé* / *mesuré*) |
| Intégration applicative (chrome unifié, sélecteur, brightness) | **Conforme** |
| Qualification expressions nocturnes | **Conforme sous réserves** (périmètre composants observés) |
| Préservation des acquis (5 harmonies + V4-UX-02-C2 + C2 nav) | **Conforme** |
| Réception esthétique | **Non déclarée** |

Aucun mandat V4-UX-04 engagé. Aucun commit.

**Arrêt** après installation `14195` et livraison du présent rapport.
