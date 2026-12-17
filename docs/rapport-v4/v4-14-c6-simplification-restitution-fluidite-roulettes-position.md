# V4-14-C6 — Sélecteur hiérarchique à défilement continu

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c6`  
**Base :** V4-14-C5 `2.0.0+6155` (réception non conforme — lag / double affichage ; composition overlay défectueuse)  
**Build :** `2.0.0+6156` · arm64 **8156**  
**APK :** `dist/android/inventory-v4-14-c6-selecteur-hierarchique-defilement-continu-2.0.0+6156-arm64-debug.apk`  
**Install appareil :** **OK** (Wi‑Fi `192.168.0.51:43553`) — `versionCode=8156` · `lastUpdateTime` 2026-12-11 22:15 — `firstInstallTime` préservé. *(À la première livraison le device était absent ; seule **8155** était alors sur l’appareil.)*  
**Données :** non modifiées  
**Références :** V4-14…C5 ; `listContainmentCandidates` ; `InventoryCompactRoulette` ; V4-REF-03  

---

## 1. Composition retenue

Surface inchangée (**2 × 34** dp), chrome unique :

| Bande | Contenu | Rôle |
|---|---|---|
| Supérieure | Parent direct (`_ParentTreeRow` contexte) ou vide (racine) | Information **contextuelle** — hors défilement |
| Inférieure | `InventoryCompactRoulette` avec `viewportHeight = itemExtent` | Parcours continu des positions admissibles |

Le parent n’est plus un élément du wheel ni un overlay compensatoire sur une sélection centrée à cheval sur deux lignes. Il se met à jour via `_directParentOf` lorsque la sélection change de branche ; il reste stable entre frères.

Parcours = ordre DFS existant de `listContainmentCandidates` (ex. Inventaire→Appartement→Chambre→…→Garage), présenté mentalement comme parent / position.

---

## 2. Mécanismes réutilisés

| Mécanisme | Usage |
|---|---|
| `InventoryCompactRoulette` / `ListWheel` | Défilement vertical continu, snap, fling |
| `_DampedFixedExtentScrollPhysics` (`dampenBallistic: true`) | Maîtrise au relâchement (C4) |
| Items peints sans `InkWell` | Toucher non bloqué (C3) |
| `_directParentOf` + `KeyedSubtree` | Contexte parental (C1) |
| `TreeTrailingButton` / `+` | Création d’emplacement |
| Icônes, couleurs, traits, compteurs | `_ParentTreeRow` inchangé |

Autres roulettes Inventory : non modifiées (`dampenBallistic` défaut `false`).

---

## 3. Simplifications

**Retiré :** overlay de sélection, `AnimatedOpacity`, `setState` sur activité de scroll, stack dual-paint sur viewport 2 lignes, tentatives d’offset géométrique du wheel.

**Évitée :** toute couche destinée uniquement à masquer une discontinuité.

---

## 4. Acquis préservés

Positions admissibles et contrats de sélection ; dimensions du champ ; hiérarchie visuelle ; amortissement balistique ; création d’emplacement ; données utilisateur ; chantiers parallèles non touchés dans ce mandat.

---

## 5. Vérifications

| Niveau | État |
|---|---|
| Implémenté | oui — `lib/app/inventory_parent_field.dart` |
| Analysé | `flutter analyze` OK |
| Compilé | APK arm64 debug `+6156` / build-number **8156** |
| Installé | **oui** — Motorola arm64 **8156** (Wi‑Fi) |
| Observé / réception ergonomique | à l’utilisateur |

---

## 6. Statut V4-14-C5

Réception C5 : **non conforme** (lag / double affichage). Correctif de composition : **C6** (sélecteur hiérarchique ci-dessus).

---

## 7. Verdict

### **COMPOSITION PARENT CONTEXTUEL + WHEEL UNE LIGNE — INSTALLÉ 8156 — RÉCEPTION UTILISATEUR NON CONFORME**

Réception utilisateur : le sélecteur reste non satisfaisant (mécanisme ListWheel / roulette compacte inadapté au besoin hiérarchique). Reconception : **V4-14-C7** (analytique — en attente de validation avant réalisation).

**Arrêt du mandat C6.**
