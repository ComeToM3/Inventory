# V4-14-C9-C3 — Harmonisation graphique du sélecteur hiérarchique

**Date :** 12 décembre 2026  
**Identifiant :** `v4-14-c9-c3`  
**Mandat :** masquage / découpe pendant défilement ; surface visuelle unique  
**Base :** C9-C2 `8161` ; première livraison C9-C3 `8162` insuffisante (retrait de `ColoredBox` seul)  
**Build :** `2.0.0+6164` · arm64 **8164**  
**APK :** `dist/android/inventory-v4-14-c9-c3-retablissement-geste-2.0.0+6164-arm64-debug.apk`  
**Install Moto :** **OK** — `versionCode=8164` · `firstInstallTime` préservé  
**Données :** non modifiées  

---

## 1. Causes

| Cause | Effet |
|---|---|
| Composition `Column` : bande parent (même vide) + `ListView` bas seulement | Plaque visuelle mid-champ : les positions sont **coupées** à mi-hauteur pendant le geste (aspect « masque blanc ») |
| `ColoredBox` locaux (racine / `+`) sur `8161` | Découpes locales redondantes (retirées dès `8162`) |

Retirer les `ColoredBox` sans changer la géométrie (`8162`) ne changeait presque rien à l’œil — d’où « c’est pareil ».

## 2. Simplifications (`8163`)

- **Liste pleine hauteur** du champ, `padding.top = 40` pour caler la sélection sur la bande basse.
- **Pendant le drag :** pas de clip mid-champ → les positions traversent toute la surface ; le parent reste une encre transparente (pas d’obstacle opaque).
- **Au repos avec parent :** clip bas uniquement → pas de superposition parent / strip.
- Chrome unique (`DecoratedBox` + `ClipRRect`) ; `+` sans plaque ; Inventaire centré conservé.
- Tactile eager + verrou fiche + commit au relâchement : inchangés.

## 3. Acquis préservés

Parcours DFS, `_directParentOf`, 80 dp, racine Inventaire, indépendance scroll fiche, autres roulettes.

## 4. Vérifications

| Niveau | Résultat |
|---|---|
| Analyze | OK |
| Tests | `parent_tree_selector_scroll_test.dart` — **2 PASS** |
| Installé | **8164** |
| Captures / vidéos | aucune |
| Réception | en attente utilisateur |

### Régression geste (8163 → 8164)

`setState` au `onStart` du drag (pour le clip) reconstruisait le `RawGestureDetector` et **annulait** le geste. Correctif : `ValueNotifier` pour le clip, sans `setState`.

## 5. Verdict

### **HARMONISATION + GESTE RÉTABLI (8164) — RÉCEPTION EN ATTENTE — ARRÊT**
