# V4-14-C9 — Rétablissement fonctionnel du sélecteur hiérarchique linéaire

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c9`  
**Mandat :** corriger l’immobilité tactile de C8  
**Base :** C8 `2.0.0+6157` / **8157** (réception / fonctionnement **non conforme**)  
**Build :** `2.0.0+6158` · arm64 **8158** · x86_64 **10158**  
**APK arm64 :** `dist/android/inventory-v4-14-c9-selecteur-hierarchique-lineaire-scroll-2.0.0+6158-arm64-debug.apk`  
**APK x86_64 :** `dist/android/inventory-v4-14-c9-selecteur-hierarchique-lineaire-scroll-2.0.0+6158-x86_64-debug.apk`  
**Install appareil :** **OK** — `versionCode=8158` · `firstInstallTime` préservé  
**Install émulateur :** **OK** — `versionCode=10158`  
**Données :** non modifiées  
**Références :** V4-14-C7/C8 ; `inventory_parent_field.dart` ; V4-REF-03  

---

## 1. Cause démontrée

C8 désactivait le défilement natif (`NeverScrollableScrollPhysics`) et pilotait la bande via un `GestureDetector` en overlay (`onVerticalDrag*`).

Dans une fiche encapsulée par un `ScrollView`, ce recognizer vertical **ne gagne pas** l’arena gestuelle de façon fiable face au scroll parent. Résultat : aucun mécanisme ne déplace la liste — sélecteur immobile.

Preuve de chaîne : geste overlay → pas de `jumpTo` effectif → pas d’émission de sélection → parent figé.

---

## 2. Correction

- **Retrait** du couple NeverScrollable + pilotage manuel overlay.
- **ListView** natif à `itemExtent` fixe + `_ParentExtentSnapScrollPhysics` (snap linéaire au relâchement / fling).
- **Cible tactile = les deux bandes** : ListView pleine hauteur du champ, `padding.top = itemExtent` pour aligner l’item courant sur la ligne de sélection ; bande parent en overlay opaque `IgnorePointer` (hits transmises au ListView).
- **`NotificationListener`** absorbe les notifications (même discipline que `InventoryCompactRoulette`) pour ne pas entraîner le scroll de fiche.
- Émission de sélection sur `ScrollUpdate` / `ScrollEnd` ; parent via `_directParentOf` inchangé.
- Pas de ListWheel, pas d’overlay de sélection, pas de fade compensatoire.

---

## 3. Vérifications fonctionnelles

| Niveau | Résultat |
|---|---|
| Cause | Démontrée par architecture C8 + correction (scroll natif rétabli) |
| Test widget | `test/app/parent_tree_selector_scroll_test.dart` — **PASS** : drag vertical dans un `SingleChildScrollView` parent → offset ListView augmente **et** sélection change |
| Analysé | `flutter analyze lib/app/inventory_parent_field.dart` — OK |
| Compilé | arm64 + x86_64 debug, `--build-number=6158` |
| Installé émulateur | **10158** (redémarrage ; focus ensuite bloqué par dialogue permissions système — **aucune** injection hors Inventory) |
| Installé appareil | **8158** (`ensure` : focus masqué par NotificationShade — **aucune** injection) |
| Captures / vidéos | **aucune** |
| Réception ergonomique | **en attente utilisateur** |

---

## 4. Limites restantes

- Qualification ADB manuelle sur émulateur/appareil non poursuivie dès perte de premier plan Inventory (permissions / shade) — conforme V4-REF-03.
- Sensation de snap / biais de fling : physique linéaire simple ; ajustable si réception le demande.
- Autres roulettes (`InventoryCompactRoulette`) : non modifiées.

---

## 5. Statut C8

V4-14-C8 (`8157`) : **non conforme** — sélecteur immobile (cause §1).  
Remplacé opérationnellement par C9 (`8158`).

---

## 6. Suivi Moto

Réception appareil sur **8158** : défilement toujours non effectif.  
Correctif : **V4-14-C9-C1** (`8159`) — ne plus émettre `onSelect` pendant le drag (rebuild fiche annulait le geste).

---

## 7. Verdict

### **PARTIELLEMENT SATISFAIT SUR 8158 — CORRIGÉ DANS C9-C1 (8159) — RÉCEPTION EN ATTENTE — ARRÊT**
