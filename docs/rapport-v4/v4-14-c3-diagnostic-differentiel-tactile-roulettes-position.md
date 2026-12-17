# V4-14-C3 — Diagnostic différentiel et rétablissement effectif des interactions tactiles de position

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c3`  
**Base :** V4-14-C2 `2.0.0+6146` (2ᵉ réception tactile non conforme)  
**Livré :** `2.0.0+6148`  
**Installé (émulateur) :** x86_64 · `versionCode=10148` · AVD `Inventory_Moto_G24_API34`  
**APK arm64 (Motorola) :** `dist/android/inventory-v4-14-c3-tactile-effectif-roulettes-position-2.0.0+6148-arm64-debug.apk`  
**APK x86_64 :** `dist/android/inventory-v4-14-c3-tactile-effectif-roulettes-position-2.0.0+6148-x86_64-debug.apk`  
**Annexes :** `docs/rapport-v4/_v4-14-c3/`  
**Références :** V4-14 ; V4-14-C1 ; V4-14-C2 ; V4-REF-01

---

## 1. Réévaluation du diagnostic C2

La cause « géométrie viewport = 1 × itemExtent » de C2 était **insuffisante** : après restauration d’un ListWheel surdimensionné (C2), la réception utilisateur restait non conforme.

| État | Scrollable | Contenu des items ListWheel | Présentation |
|---|---|---|---|
| **V4-14** (tactile OK) | 68×34, `showChrome: true` | Lignes arbre + **`TreeTrailingButton`/`InkWell` seulement sur l’item sélectionné** ; peeks voisin **sans** InkWell | Peek voisin |
| **C1** | 34×34 | InkWell `+` sur la **seule** ligne visible | Parent hors roue |
| **C2** | 102 clipped → 68 | InkWell `+` toujours **dans** l’item sélectionné visible | Overlay parental |
| **Autres roulettes OK** | 2 × extent | Texte / valeur **sans** InkWell dans les children | — |

---

## 2. Cause démontrée (pas une hypothèse seule)

**Cause :** `InkWell` (`TreeTrailingButton`) placé **dans** les children du `ListWheelScrollView` monopolise l’arène gestuelle verticale lorsque cette ligne est la seule surface utile (C1/C2). En V4-14, les bandes de peek sans InkWell permettaient encore d’engager le défilement.

**Preuve différentielle (instrumentation temporaire, retirée) :**

| Montage | Drag vertical `Offset(0, -40)` | `selected` |
|---|---|---|
| Items vides + overlay `IgnorePointer` | OK | augmente |
| `InkWell(onTap: …)` dans `itemBuilder` | **bloqué** | reste `0` |

Ces tests widget ont été exécutés puis **supprimés** avant livraison (pas de suite permanente).

---

## 3. Correction

1. **Réutiliser le chemin ListWheel V4-14** : `viewportHeight = 68`, `itemExtent = 34`, `showChrome: true`.
2. **Items ListWheel vides** (`SizedBox.expand`) — aucun InkWell dans la roue.
3. **Présentation C1 en overlay** `IgnorePointer` : parent (haut, vide si racine) + sélection (bas).
4. **`+` hors ListWheel** (`Positioned` bas-droite) — seul contrôle absorbant les taps.
5. Abandon de l’architecture C2 (viewport 102 + `maskTopPeek: false` obligatoire pour ce cas).

Pas de sélecteur parallèle : une seule `InventoryCompactRoulette` porte la sélection.

---

## 4. Preuves effectives de défilement / sélection

Environnement : émulateur `Inventory_Moto_G24_API34` (appareil physique absent au moment de l’install).

| Étape | Observation | Niveau |
|---|---|---|
| Ouverture fiche | `Inventaire (2), Position` + `Créer un emplacement` | observé a11y |
| Swipe haut | → `Garage (0), Position` ; parent `Inventaire (2)` | **exercé** |
| Capture | `_v4-14-c3/04-garage-sous-inventaire.png` — Inventaire / Garage / `+` | observé |
| Swipe inverse | → `Inventaire (2)` ; ligne haute vide | **exercé** |
| Capture | `_v4-14-c3/05-apres-swipe-inverse.png` | observé |
| Nouveau swipe | → `Garage (0)` à nouveau | **exercé** |
| `+` / Créer emplacement | toujours présent après swipes | observé a11y |

Motorola physique : APK arm64 prêt ; **non installé ici** (aucun device USB au moment du livrable).

---

## 5. Préservation visuelle / fonctionnelle

Surface 2 lignes ; parent stable ; racine vide en haut ; pas de peek voisin ; icônes / traits / compteurs / `+` ; admissibilité et création d’emplacement inchangées.

---

## 6. Non-régression autres roulettes

`InventoryCompactRoulette` : seul ajout antérieur `maskTopPeek` (défaut `true`) — call sites valorisation / rappels / heures non modifiés dans C3. Analyze ciblé OK. Pas de rejeu appareil des roulettes non positionnelles dans ce mandat.

---

## 7. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/inventory_parent_field.dart` | ListWheel V4-14 + overlays C1 ; `+` hors roue |
| `pubspec.yaml` | `2.0.0+6148` |
| `docs/rapport-v4/v4-14-c2-….md` | Statut 2ᵉ réception non conforme |
| `docs/invetory-v4.md` | Pointeur |

---

## 8. Limites

- Qualification tactile **exercée sur émulateur**, pas encore rejouée sur Motorola USB.
- Parcours frères profonds (Chambre/Cuisine/Balcon) non rejoué sur le jeu de données émulateur (Inventaire / Appartement / Garage seulement).
- Coexistence fiche : swipes effectués avec clavier ouvert sans quitter la fiche — favorable, non exhaustif.

---

## 9. Verdict

### **INSTALLÉ 6148/8148 — RÉCEPTION UTILISATEUR NON CONFORME**

Le toucher était rétabli, mais le parcours perçu se limitait à Inventaire/Garage (fling balistique sautant les crans intermédiaires). Qualification contenu + correctif fling : **V4-14-C4** (`2.0.0+6149`).

**Arrêt du mandat C3** — poursuite sous C4.
