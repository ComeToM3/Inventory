# V4-UX-02-C1 — Correction de la composition des couches chromatiques et de la convergence lumineuse globale

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ux-02-c1` (mandat reçu : **V4-UX-02-C1**)  
**Base :** `v4-ux-02` · `TreeZoneSurfaceBody` / `ChromaticMasterFill`  
**Version :** `2.0.0+6182` · APK arm64 **`versionCode=12182`**  
**APK :** `dist/android/inventory-v4-ux-02-c1-composition-couches-2.0.0+6182-arm64-debug.apk`  
**Install Moto :** **OK** — Wi‑Fi `adb-ZT322P23HJ-3Lialt…` · `firstInstallTime=2026-11-25 23:22:32` préservé · `lastUpdateTime=2026-12-16 18:37:42`  
**Nature :** correction du contrat de composition (passes, densité globale, lumière unique)  

---

## 1. Causes techniques identifiées (V4-UX-02)

| Défaut observé | Cause dans le code V4-UX-02 |
|---|---|
| Assombrissement / « métal » / bandes grisâtres | Opacité **0,60 appliquée à chaque territoire** (`withValues(alpha: density)`) → accumulation avec l’imbrication |
| Ruptures / lavage irrégulier | Dégradé horizontal sur le **fond maître** *et* sur **chaque** territoire |
| Divergence vs contrat | Ordre des passes incorrect ; lumière non globale unique |
| Impression de relief | Double (ou N) compositing srcOver semi-transparent + lumière partielle |

Les palettes n’étaient pas en cause ; aucune retouche arbitraire de couleurs.

---

## 2. Corrections réalisées

### 2.1 Mécanisme final (5 passes)

| Passe | Implémentation |
|---|---|
| 1 Fond maître | `ChromaticMasterFill` → `ColoredBox` **uniforme** (plus de dégradé horizontal) |
| 2 Territoires | `_RenderChromaticComposition` : RRect + gradient **vertical seul** (parent@0 % → propre@11 % → propre@100 %), ordre nest croissant ; nest 0 non peint |
| 3 Densité 60 % | **Un** `canvas.saveLayer` avec `Color.fromRGBO(255,255,255,0.60)` autour de **tous** les territoires — pas d’alpha par nest |
| 4 Lumière globale | Une couche `#F7F8F6` : α=0 jusqu’à 51 %, α=1 à `min(79 %, début colonne valeurs)`, linéaire entre les deux |
| 5 Fonctionnel | Lignes d’arbre peintes **après** (hors opacité / hors lumière) |

Équivalence au contrat §3.3 : `B = lerp(M,T,0.60×A)` puis `C = lerp(B,L,t)` avec `t = clamp((x−0.51)/0.28,0,1)` (ou dénominateur jusqu’à la limite valeurs si plus tôt).

### 2.2 Fichiers

- `lib/app/appearance/tree_zone_surface.dart` — réécriture composition  
- `lib/app/appearance/chromatic_harmony.dart` — `lightTransitionFull = 0.79`  
- `test/app/appearance/chromatic_composition_contract_test.dart` — contrat mathématique  

---

## 3. Vérifications instrumentales (hors appareil)

| Vérification | Résultat | Niveau |
|---|---|---|
| `flutter analyze` (fichiers appearance) | infos style seulement | *compilé* |
| `flutter test test/app/appearance/` | 9/9 OK | *testé* |
| Contrat : pas de lumière avant 51 % | OK (lerp) | *testé* |
| Contrat : densité non cumulative | OK | *testé* |
| Contrat : `lightFullX = min(79 %, valeurs)` | OK | *testé* |
| Contrat : chemin 51→79 % = lerp(B,L,t) sans teinte étrangère | OK | *testé* |

---

## 4. Installation et données

| Étape | Résultat | Niveau |
|---|---|---|
| Build APK `--build-number=12182` | OK | *compilé* |
| Identité APK | `io.github.cometom3.inventory` · `12182` · `2.0.0` | *vérifié* |
| `adb_inventory.py install` | Success | *installé* |
| `firstInstallTime` | inchangé | *observé* |

---

## 5. Qualification visuelle Motorola — **bloquée**

Après install, le premier plan est resté hors Inventory de façon prolongée :

- `NotificationShade` puis `com.google.android.documentsui/.picker.PickActivity`  
- `am start` Inventory **ne remonte pas** tant que ce focus étranger occupe le dessus  
- Discipline §7.3 : **aucune** injection / BACK / force-stop sur une app non Inventory  

| Critère d’acceptation | Statut sur appareil |
|---|---|
| Composition territoires continue | *non observé* (blocage focus) |
| Densité 60 % globale | *implémenté* + *testé* (contrat) ; *non mesuré* sur captures 12182 |
| Fusion supérieure 11 % | *implémenté* ; *non mesuré* sur appareil |
| Démarcation inférieure | *implémenté* ; *non observé* |
| Transition horizontale unique | *implémenté* + *testé* ; *non mesuré* sur appareil |
| Assombrissement / bandes grisâtres absents | *non observé* sur 12182 |
| Zone valeurs / + uniforme | *implémenté* ; *non mesuré* |
| 4 espaces / 4 harmonies / dynamique | *non observé* |
| Éléments fonctionnels / données | install sans wipe ; données *présumées* intactes (*firstInstallTime*) — arbre *non requalifié* visuellement après 12182 |

**Avant (réf. UX-02 Minéral)** : `docs/rapport-v4/_v4-ux-02-c1/avant-biens.png` (copie de la capture UX-02).  
**Après 12182** : captures **non produites** (focus absent).

---

## 6. Critères d’acceptation — synthèse

| Critère | Code / tests | Appareil 12182 |
|---|---|---|
| Composition territoires | *implémenté* | non vérifié |
| Densité 60 % globale | *implémenté* + *testé* | non vérifié |
| Fusion supérieure | *implémenté* | non vérifié |
| Démarcation inférieure | *implémenté* | non vérifié |
| Transition horizontale unique | *implémenté* + *testé* | non vérifié |
| Assombrissement / gris artificiels | corrigés dans le mécanisme | non vérifié |
| Zone valeurs / + | *implémenté* | non vérifié |
| Éléments fonctionnels | non touchés | non requalifiés |
| 4 harmonies même contrat | *implémenté* | non vérifié |
| Dynamique | spans / layout inchangés | non vérifié |
| Données | install `-r` | firstInstall préservé |

---

## 7. Limites

1. **Obstacle focus** : DocumentsUI / NotificationShade empêchent la qualification visuelle et les profils pixel sur l’application **réellement affichée** en 12182.  
2. Conformité graphique **appareil** : **non déclarée**.  
3. Réception esthétique : **non déclarée** (utilisateur).

Dès que Inventory est seul au premier plan, les captures + profils chromatiques complets peuvent être repris **sans nouveau mandat produit** (même correctif déjà installé), ou sur demande explicite de finalisation des preuves.

---

## 8. Verdict

| Plan | Verdict |
|---|---|
| Correction technique du contrat de composition | **Réalisée** (*implémenté* / *compilé* / *testé* / *installé*) |
| Conformité graphique sur Motorola (critères §5) | **Non établie** — obstacle de premier plan documenté |
| Réception esthétique | **Non déclarée** |

Aucun chantier supplémentaire engagé.

**Arrêt** sur livraison du correctif installé (`12182`), des tests de contrat, et du présent rapport d’écart de qualification visuelle.
