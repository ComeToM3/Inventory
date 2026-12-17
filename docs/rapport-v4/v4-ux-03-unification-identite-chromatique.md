# V4-UX-03 — Unification de l’identité chromatique d’Inventory

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-03` (mandat reçu : **V4-UX-03**)  
**Base :** V4-UX-02-C2 (composition arborescente) · `AppearancePreferences` · `AppTheme`  
**Version :** `2.0.0+6190` · APK arm64 **`versionCode=14190`** (`--build-number=12190` + décalage split +2000)  
**APK :** `dist/android/inventory-v4-ux-03-unification-identite-chromatique-2.0.0+6190-arm64-debug.apk`  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 19:52:19`  
**Nature :** chrome applicatif piloté par l’harmonie — sans modification du moteur V4-UX-02-C2  

---

## 1. État initial

| Domaine | Avant V4-UX-03 |
|---|---|
| Arborescences | Harmonies Minéral/Jazz/Funk/Swing (titres + territoires + lumière) — V4-UX-02-C2 |
| Thème Material | `AppTheme.light` figé sur verts historiques (`#0B3D3A`, mint `#76ADA4`, …) |
| `InventoryColors` | Constantes d’identité vert pétrole / mint utilisées dans ~15 modules UI |
| Sélecteur | Harmonie seule en réglages — n’actualisait pas AppBar / nav / fiches |

### Dépendances esthétiques historiques identifiées

- `InventoryColors.petroleum` / `petroleumDark` / `mint` / `mintSoft` / `mintDeep` / `surface` / `chipFill`
- `ColorScheme.fromSeed` + `AppBarTheme` / boutons / chips / inputs / FAB
- Usages directs dans fiches, rappels, recherche, historique, roulettes, sélecteur hiérarchique, swipe rows

**Préservés (sémantiques / hors identité) :** `sentimentalHeart`, titres legacy pour accents de guides, erreurs Material, composition arborescente.

---

## 2. Mécanisme unifié

1. **`HarmonyChromePalette`** (`lib/app/appearance/harmony_chrome.dart`) — dominante, profondeur système, accent de sélection, surfaces neutres, textes secondaires, outlines, nav non sélectionnée.  
2. **`ResolvedAppearanceColors.chrome`** — résolu avec titres/surfaces arbre (inchangés).  
3. **`AppTheme.forHarmony`** — `ThemeData` + `ColorScheme` + `ThemeExtension<InventoryChrome>` + `NavigationBarTheme` + overlays système.  
4. **`InventoryColors.applyChrome`** — alias d’identité synchronisés pour les widgets personnalisés existants.  
5. **`ListenableBuilder` sur `AppearancePreferences`** dans `InventoryApp` — thème reconstruit immédiatement au changement d’harmonie.  
6. Persistance inchangée : clé `appearance.harmony` (SQLite / backup).

Aucun système de thème parallèle ; pas de nouveau réglage utilisateur.

---

## 3. Palettes applicatives

| Rôle | Minéral | Jazz | Funk | Swing |
|---|---|---|---|---|
| Dominante (AppBar, boutons) | `#23463B` | `#34364D` | `#38492C` | `#533B30` |
| Profonde (barre système) | `#18332C` | `#252636` | `#28341F` | `#3C2A22` |
| Accent sélection | `#ADC5B5` | `#C8D0C7` | `#C2CCAF` | `#CEC5B2` |
| Surface neutre | `#F7F8F6` | `#F7F8F6` | `#F7F8F6` | `#F7F8F6` |
| Focus / contrôles | `#6F9586` | `#7E8783` | `#7A8A62` | `#8A7B6A` |
| Texte secondaire | `#5A6863` | `#5C5E68` | `#5E6656` | `#6A625A` |

Titres / surfaces arbre : **inchangés** (registre `ChromaticHarmonies`).

### Correspondance rôles → composants

| Composant | Source |
|---|---|
| AppBar | `chrome.dominant` |
| Barre système | `SystemUiOverlayStyle` ← `dominantDeep` |
| Navigation inférieure | fond `neutralSurface` ; indicateur `selectionAccent` ; non sélectionné `navUnselected` |
| Boutons filled / outlined / text | `ColorScheme` / thèmes boutons |
| Fiches / cards / dialogs / sheets | `card` + outline |
| Champs | `inputDecorationTheme` (focus = `focusAccent`) |
| Chips / sélecteurs | chipTheme + alias `InventoryColors` |
| Roulettes / listes / rappels UI | alias identité synchronisés |
| Arborescences | V4-UX-02-C2 (non modifié) |

---

## 4. Fichiers modifiés (principaux)

- `lib/app/appearance/harmony_chrome.dart` *(nouveau)*  
- `lib/app/appearance/chromatic_harmony.dart` — champ `chrome`  
- `lib/app/appearance/appearance_preferences.dart` — `applyChrome`  
- `lib/app/app_theme.dart` — thème dynamique  
- `lib/app/inventory_app.dart` — `ListenableBuilder`  
- Retrait de `const` là où les couleurs d’identité ne sont plus compile-time constants  
- Tests : `chromatic_harmony_test.dart`, `harmony_chrome_theme_test.dart`

**Non modifié :** `tree_zone_surface.dart` (moteur de composition).

---

## 5. Preuves hors appareil

| Vérification | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | **12/12** OK | *testé* |
| Contraste AppBar (blanc / dominante) | Minéral 10,4 · Jazz 11,8 · Funk 9,7 · Swing 10,3 | *mesuré* |
| Contraste texte secondaire / neutre | ≥ 5,4 (4 harmonies) | *mesuré* |
| Contraste profonde / accent sélection | ≥ 7,3 | *mesuré* |
| Surfaces arbre Minéral inchangées | assert tests | *testé* |
| `sentimentalHeart` / `titleAction` inchangés | assert tests | *testé* |

---

## 6. Installation Motorola

| Étape | Résultat | Niveau |
|---|---|---|
| Build arm64 debug | OK | *compilé* |
| Install | Success · `versionCode=14190` | *installé* |
| Données | `firstInstallTime` préservé | *observé* |

### Obstacle de qualification visuelle

Après install, l’appareil est resté sur **`NotificationShade` + `mDreamingLockscreen=true`** (écran verrouillé / panneau système). Les `screencap` reviennent noirs (`FLAG_SECURE` / keyguard).  

Discipline §7.3 : pas d’injection sur apps étrangères, pas de `KEYCODE_HOME`, pas de saisie de code de verrouillage.  
`ensure` / `restart` / `statusbar collapse` / wake : **focus Inventory non rétabli** pendant la fenêtre d’intervention.

→ Captures plein écran des quatre harmonies / fiches / menus **non obtenues sur appareil** dans ce cycle.  
L’unification technique et les contrastes sont démontrés par code + tests ; la réception visuelle Motorola reste **en attente** d’un déverrouillage utilisateur.

Annexes partielles : `docs/rapport-v4/_v4-ux-03/` (diagnostics focus).

---

## 7. Préservation V4-UX-02-C2

| Exigence | Statut |
|---|---|
| Fond maître viewport + lumière après territoires | **Non modifié** (*implémenté* antérieur) |
| Densité 60 % / fusion 11 % / 51→79 % | **Conservé** (*testé*) |
| Palettes titres / surfaces arbre | **Conservées** (*testé*) |
| Traits de liaison | **Inchangés** (accents legacy) |

---

## 8. Critères / verdict

| Dimension | Verdict |
|---|---|
| Unification technique du système chromatique | **Satisfaite** (*implémenté* / *testé*) |
| Couverture composants Material + alias UI | **Satisfaite** pour le thème et les usages `InventoryColors` d’identité (*implémenté*) |
| Cohérence des 4 harmonies (dominantes mandatées) | **Satisfaite** (*testé* / *mesuré* contrastes) |
| Lisibilité (contrastes calculés) | **Favorable** (*mesuré* ; observation appareil bloquée) |
| Préservation acquis arbre / sémantique / données | **Satisfaite** |
| Observation Motorola des 4 harmonies | **Non réalisée** (keyguard / shade) |
| Réception esthétique utilisateur | **Non déclarée** |

**Verdict global :** unification **techniquement conforme** ; qualification visuelle appareil **incomplète** pour cause d’obstacle documenté — pas de verdict esthétique favorable injustifié.

Aucun chantier V4-UX-04 ni mandat supplémentaire engagé.

**Arrêt** après installation `14190` et livraison du présent rapport.
