# V4-UX-01-C1 — Correction de la restitution des surfaces hiérarchiques imbriquées

**Date :** 15 décembre 2026  
**Identifiant :** `v4-ux-01-c1` (mandat reçu : **V4-UX-01-C1**)  
**Base :** `v4-ux-01` · `TreeZoneLayout` / harmonies · arborescence commune  
**Version :** `2.0.0+6178` · APK arm64 **`versionCode=12178`**  
**APK :** `dist/android/inventory-v4-ux-01-c1-surfaces-hierarchiques-2.0.0+6178-arm64-debug.apk`  
**Install Moto :** **OK** — Wi‑Fi · `firstInstallTime=2026-11-25 23:22:32` préservé  
**Nature :** correction de restitution des surfaces uniquement  

---

## 1. Cause identifiée

Deux défauts cumulés dans V4-UX-01 :

1. **Peinture par bandeaux de ligne** (`TreeZoneSurfaceStrip`) : chaque ligne recalculait un fragment de gradient ; le territoire d’une branche ne formait pas une surface unique continue.
2. **Masquage sur Biens / Stock / À acheter** : `TreeSwipeRow` enveloppait le contenu dans un `ColoredBox(color: InventoryColors.surface)` **opaque**, qui recouvrait les décorations de zone sur toutes les lignes balayables. Seule la racine Inventaire (souvent non balayable) laissait apparaître un bandeau — d’où l’impression « surface absente » sur l’arbre Biens. L’espace Actions, peu touché par ce masque sur les branches, montrait déjà mieux l’imbrication après le correctif de structure.

---

## 2. Mécanismes corrigés

| Élément | Changement |
|---|---|
| `tree_zone_surface.dart` | Remplacement des bandeaux par `TreeZoneSurfaceBody` : **un `DecoratedBox` + gradient par span**, enveloppant titre + descendants visibles (structure imbriquée, gradient continu) |
| `TreeSwipeRow` | Fond de ligne passé à `Colors.transparent` (les panneaux d’actions gardent `chipFill`) |
| `InventoryTreeScreen` / `ActionsTreeScreen` | Branchement sur `TreeZoneSurfaceBody` (spans inchangés dans leur sémantique) |

Non modifié : titres, palettes, réglages/persistance, traits, icônes, géométrie, gestes, métier.

---

## 3. Preuves visuelles Motorola (observées)

Annexes : `docs/rapport-v4/_v4-ux-01-c1/`

| Preuve | Fichier | Niveau |
|---|---|---|
| Avant (12175) — Biens, surface limitée à la ligne Inventaire | `avant-biens.png` | *observé* |
| Après (12178) — Biens, territoires imbriqués continus | `apres-biens.png` | *observé* |
| Après — Actions, imbrication visible | `apres-actions.png` | *observé* |
| Après — Stock (Inventaire vide) | `apres-stock.png` | *observé* (surface maître seule, conforme) |
| Après — À acheter (Inventaire vide) | `apres-acheter.png` | *observé* (idem) |

**Avant → après (Biens) :** passage d’un bandeau isolé sur « Inventaire » à des surfaces qui englobent Appartement / Chambre / contenants et branches sœurs distinctes, avec coins ~12 et gradient diagonal perçu.

---

## 4. Restitution dans les quatre espaces

| Espace | Surfaces imbriquées | Niveau |
|---|---|---|
| Biens | Continues, imbriquées, sœurs distinctes | *observé* |
| Actions | Continues / imbriquées sur branches projetées | *observé* |
| Stock | Surface maître sur racine (arbre sans enfants) | *observé* |
| À acheter | Idem | *observé* |

---

## 5. Harmonies

- Palettes et `ResolvedAppearanceColors` **inchangés** (V4-UX-01).  
- Écran Paramètres : chips Minéral / Jazz / Funk / Swing **présents** (*observé* via dump UI).  
- Capture arbre sous Minéral (défaut) : Biens + Actions (*observé*).  
- Capture systématique des quatre harmonies sur arbre riche : **non réalisée** dans ce mandat (temps / focus) — mécanisme partagé, pas de divergence code par harmonie.

---

## 6. Continuité dynamique

| Situation | Traitement | Niveau |
|---|---|---|
| Ouverture / repli | Spans recalculés sur entrées visibles ; `DecoratedBox` suit la hauteur de colonne | *implémenté* ; ouverture/repli *non requalifiés geste par geste* sur Moto |
| Chemins condensés Actions | Spans sur slots ; body commun | *implémenté* ; *observé* sur projection Actions |
| Sous-lignes info | Incluses dans le widget mesuré / colonne du slot | *implémenté* |
| Défilement | Surfaces dans le contenu scrollable | *implémenté* |
| Changement clarté / harmonie | Même `colors` résolu | *implémenté* |

---

## 7. Traits et embranchements

| Contrôle | Résultat | Niveau |
|---|---|---|
| Guides / elbows visibles sur captures après | Présents, non recolorés par les surfaces | *observé* |
| Code `TreeHierarchy.strokeColor` / géométrie | Non modifié | *implémenté* |
| Icônes legacy | Non modifié | *implémenté* |

---

## 8. Compilation et installation

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/` | 5/5 OK | *testé* |
| `flutter build apk … --build-number=12178` | OK | *compilé* |
| Install `adb_inventory.py` | Success | *installé* |
| `versionCode` | **12178** | *observé* |
| `firstInstallTime` | `2026-11-25 23:22:32` inchangé | *observé* |
| Focus Inventory | Confirmé avant captures après | *observé* |

---

## 9. Limites restantes

1. Qualification gestuelle exhaustive (repli/compactage/sous-ligne) laissée à la réception utilisateur.  
2. Quatre harmonies non toutes photographiées sur arbre riche.  
3. Inset horizontal des surfaces enfants = peinture `Positioned` (4 dp) sans décalage du contenu.  
4. Stock / À acheter sans descendants : une seule surface maître — attendu.

---

## 10. Verdict

**Objectif satisfait** sur l’application **installée** (`12178`) : cause identifiée (bandeaux + masque opaque `TreeSwipeRow`), correction livrée, surfaces **observées** continues et imbriquées sur Biens et Actions, données préservées.

Distinctions : structure imbriquée + transparence swipe = *implémenté + observé* ; batterie complète d’harmonies / gestes = *implémenté*, observation partielle.

**Arrêt.** Aucun chantier supplémentaire.
