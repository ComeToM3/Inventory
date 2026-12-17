# V4-14-C8 — Réalisation du sélecteur hiérarchique linéaire

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c8`  
**Mandat :** réalisation option C (V4-14-C7)  
**Base :** C6 `2.0.0+6156` / **8156** (réception non conforme) ; recommandation C7  
**Build :** `2.0.0+6157` · arm64 **8157**  
**APK :** `dist/android/inventory-v4-14-c8-selecteur-hierarchique-lineaire-2.0.0+6157-arm64-debug.apk`  
**Install appareil :** **OK** (Wi‑Fi) — `versionCode=8157` · `firstInstallTime` préservé  
**Données :** non modifiées  
**Références :** V4-14-C7 ; `inventory_parent_field.dart` ; V4-REF-03  

---

## 1. Réalisation

Surface inchangée (**2 × 34** dp), chrome unique :

| Bande | Contenu | Rôle |
|---|---|---|
| Supérieure | Parent direct (`_ParentTreeRow` contexte) ou vide (racine) | Hors défilement ; stable entre frères |
| Inférieure | Viewport clip d’une ligne sur une bande linéaire | Positions admissibles, cran = `itemExtent` |

Moteur : `ListView.builder` (`itemExtent` fixe, `NeverScrollableScrollPhysics`) piloté par un `GestureDetector` vertical couvrant **les deux bandes**, hors zone `+`. Pendant le drag : `jumpTo` proportionnel au doigt et émission de sélection au passage des crans. Au relâchement : projection légère de vitesse puis `animateTo` sur l’index le plus proche.

Pas de `ListWheel` / `InventoryCompactRoulette` dans ce sélecteur. Pas d’overlay de sélection, pas de fade scroll, pas d’offset compensatoire.

---

## 2. Mécanismes réutilisés

- `listContainmentCandidates` / parcours DFS / admissibilité / `onChanged`
- `_ParentTreeRow`, icônes, couleurs, traits, compteurs
- `_directParentOf` pour le contexte parental
- Dimensions `parentTreeRouletteItemExtent` / `parentTreeRouletteHeight`
- Création rapide `+` (`TreeTrailingButton`)
- Absorption `NotificationListener<ScrollNotification>` + `touchSlop` local (`kTouchSlop`)
- Autres usages de `InventoryCompactRoulette` : **inchangés**

---

## 3. Mécanismes remplacés

| Avant (C6) | Après (C8) |
|---|---|
| `InventoryCompactRoulette` / ListWheel, viewport = 1 ligne | Bande linéaire `ListView` + geste dédié |
| Physique / ballistic wheel (dont amortissement C4 branché) | Snap linéaire court au relâchement (projection modeste) |
| Interaction limitée à la bande basse du wheel | Drag sur les deux lignes du champ (hors `+`) |

---

## 4. Vérifications

| Niveau | Résultat |
|---|---|
| Implémenté | `_ParentTreeRoulette` Stateful dans `lib/app/inventory_parent_field.dart` |
| Analysé | `flutter analyze lib/app/inventory_parent_field.dart` — aucun problème |
| Compilé | `flutter build apk --debug --split-per-abi --target-platform=android-arm64 --build-number=6157` |
| Installé | `python tool/adb_inventory.py install …` → **8157** |
| Observé visuellement | **non** (mandat : pas de captures / vidéos) |
| Réceptionné | **en attente utilisateur** |

---

## 5. Limites restantes

- Coexistence gestuelle avec le scroll de fiche : traitée par absorption + touchSlop, non prouvée sur appareil dans ce mandat.
- Sensation de côte / projection de vitesse : volontairement simple ; ajustable si la réception le demande.
- Accessibilité : sémantique Position / valeur reportée sur le viewport ; pas de qualification a11y instrumentée ici.
- Réception ergonomique finale : **appartient à l’utilisateur**.

---

## 6. Statut C7

Recommandation C7 (option C) : **réalisée** dans le présent C8 (`8157`).  
Statut C6 : inchangé — réception **non conforme** ; remplacé opérationnellement par C8.

---

## 7. Statut de réception

Réception / fonctionnement : **non conforme** — sélecteur immobile (NeverScrollable + overlay `GestureDetector` perd l’arena face au scroll de fiche).  
Correctif : **V4-14-C9** (`2.0.0+6158` / **8158**).

---

## 8. Verdict

### **NON CONFORME — CORRIGÉ DANS V4-14-C9 — ARRÊT**
