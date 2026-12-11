# V4-08-C1 — Densité arborescente par espace

**Date :** 7 décembre 2026  
**Livré / installé :** `2.0.0+6130` · Motorola arm64 **8130** (Wi‑Fi ADB)  
**Données / rappels :** préservés (`firstInstallTime` 2026-11-25 ; pas de re-seed)  
**Seed source :** `tool/seed_v4_05_c8_demo_inventory_test.dart` (contexte matériel À acheter déjà corrigé)

---

## 1. Transformations par espace

### Commun (Biens, Stock, À acheter)

| Sujet | Réalisation |
|---|---|
| `(n)` et total $ sur contenants / emplacements | Hors ligne principale → **sous-ligne info** (appui soutenu) |
| Exactitude | `loadedChildCount` + `subtreeFinancialTotal` inchangés |

### Biens

| Sujet | Réalisation |
|---|---|
| Hauteur emplacement replié | Padding 3 / titre 13,5 |
| Hauteur emplacement **déplié** | Padding 1 / titre 12,5 — parents cèdent la place aux enfants |
| Titres, icônes, guides | Conservés |

### Stock / À acheter

Même réduction d’hauteur des **emplacements** que Biens (même `InventoryTreeScreen`).  
Pas de condensation chemin / icônes-only (réservée à Actions).  
Priorité visuelle : niveaux Stock et besoins d’achat.

### Actions

| Sujet | Réalisation |
|---|---|
| Ancêtres structurels dépliés (≥ 2) | **Une ligne chemin** : `Inventaire › Appartement › Chambre › Support` |
| Interaction | Tap / `+` sur le chemin = nœud le plus profond (repli / création) |
| Bien + Actions | Restent des lignes pleines (ex. Guitare, intentions) — visuellement dominants |
| Emplacement isolé | Hauteur compacte (pas le chemin si chaîne &lt; 2) |

Choix retenu vs icônes-only : le **chemin** réduit le nombre de lignes (encombrement réel) tout en gardant le socle (`TreeHierarchyGutter`, `TreeRowPressDetector`, Zone C).

### Seed

Cordes sous `Chambre › Support de guitare` ; Farine → Cuisine ; Lampe → Bureau ; Serviettes → Salle de bain.  
**Pas appliqué sur Motorola** (continuité expérimentale).

---

## 2. Socle

Paramètres de densité dans `TreeHierarchy` ; pas de second moteur arborescent.

---

## 3. Validations

| Preuve | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| Build APK arm64 `+6130` | OK |
| Install Motorola `adb install -r` | **Success** · `versionCode=8130` · `firstInstallTime` conservé |
| Dépliage / repliage multi-niveaux | À réception tactile |

---

## 4. Verdict

### **DENSITÉ PAR ESPACE LIVRÉE — ACTIONS CONDENSÉES EN CHEMIN — ACQUIS PRÉSERVÉS**

**Arrêt.**
