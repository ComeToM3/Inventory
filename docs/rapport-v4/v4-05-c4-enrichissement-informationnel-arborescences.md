# V4-05-C4 — Enrichissement informationnel et ergonomique des arborescences

**Date :** 5 décembre 2026  
**Base :** V4-05-C2 `2.0.0+6112` / arbitrages C3  
**Livré / installé :** `2.0.0+6113` · Motorola arm64 **8113**  
**APK :** `dist/android/inventory-v4-05-c4-enrichissement-informationnel-2.0.0+6113-arm64-debug.apk`  
**SQLite :** **22** · sauvegarde format **2** / données **7**  
**Démo :** `dist/android/demo-v4-05-c4/`  
**Référence décisionnelle :** `docs/rapport-v4/v4-05-c3-arbitrages-fonctionnels-ergonomiques.md`

---

## 1. Évolutions implémentées

| # | Décision C3 | Réalisation |
|---|---|---|
| 2.1 | Identité visuelle Actions | Couleur `InventoryColors.titleAction` (terracotta) + drapeau plein si origine objectif, contour si manuel — **feuilles seulement** |
| 2.2 | Rappel interactif | Trailing `N` + cloche (`ReminderFrequencyTrailing`) → `openReminderEditor` ; Stock / À acheter / Actions ; muet si non effectif |
| 2.3 | ♥ interactif | Même zone trailing + roulette 1–5 + ✓/✕ (session `valuationIsSentimental`) |
| 2.4 | Origine Actions | Libellé sobre en sous-ligne (`Manuel` / `Objectif · …`) + drapeau plein/contour |
| 2.5 | Précisions | Colonne `notes` (schema 22) ; fiche ; sous-ligne si non vide ; backup données **7** |

**Maintenus :** pas d’info sur branches Actions ; pas d’échéance calendaire explicite.  
**Non intégrés (reportés C3) :** prix À acheter au tap, qty réf. Stock, partiel, objectif permanent Biens.

---

## 2. Mécanismes réutilisés

- `TreeTrailingButton` / Zone B–C (`TreeHierarchy`)
- `TreeInteractionCoordinator.openReminderEditor` / `openValuation` + `ReminderConfigPanel`
- `InventoryCompactRoulette` (fréquence déjà C1 ; étendue à la note sentimentale 1–5)
- `ActionOrigin` existant (affichage uniquement)
- Drift `addColumn` + `BackupExporter` / codec (clé `notes` optionnelle à l’import)

---

## 3. Persistance précisions

| Couche | Détail |
|---|---|
| Modèle | `InventoryAction.notes` nullable |
| SQLite | `actions.notes` · migration `from < 22` |
| API | `createAction(..., notes?)` · `updateAction` (title/notes/clearNotes) |
| Backup | schéma données **7** ; import 1–6 sans `notes` OK |

---

## 4. Observations appareil (Motorola)

| Parcours | Résultat |
|---|---|
| `adb install -r` `+6113` | Success · `versionCode=8113` · `firstInstallTime` conservé |
| SQLite démo C4 + schedules | OK · alarmes réconciliées |
| Stock · trailing `3`🔔 Café | Tap → panneau config (Actif / jours / semaines / Reporter / Retirer) **observé** |
| Stock · Farine / Savon | Fréquence visible, état non effectif (désactivé / suspendu) |
| Actions · titre terracotta + rappels `14`/`7` | Visibles en a11y / captures |
| Actions · appui moyen Nettoyer | `Manuel` + notes « Attendre un week-end… » + chip rappel **observé** |
| Biens · cœurs Guitare / Album | Affichés ; édition inline via `TreeTrailingButton` (même chrome que niveau Stock) — **ouverture roulette sous adb non confirmée** (bounds a11y pleine largeur ; réception physique requise) |
| Branches Actions | Pas de sous-ligne info (maintenu) |

---

## 5. Inventaire de démonstration

| Artefact | Chemin |
|---|---|
| SQLite | `dist/android/demo-v4-05-c4/inventory-demo.sqlite` |
| `.invbackup` | `dist/android/demo-v4-05-c4/inventory-v4-05-c4-demo-reference.invbackup` (29 776 o) |
| Graine | `tool/seed_v4_05_c4_demo_inventory_test.dart` |

Couverture : valorisations $ et ♥, objectifs → actions d’origine, notes sur plusieurs actions, rappels multi-états (cloche 5, futurs 1/2/3/7 j), pas de rappel nœud Biens.

---

## 6. Références actualisées

- `docs/invetory-v4.md` (entrée C3/C4, schema 22 / données 7)
- `docs/v4-contrats-actions-rappels.md` §3.1 (`notes`, affichage `origin`)
- Tests matrice : sentimental **éditable** inline

---

## 7. Réserves

- Réception physique de l’édition ♥ et de la densité trailing Stock (niveau + cloche) en manipulation réelle.
- Accord grammatical « 1 jours » dans sémantique trailing (héritage libellés).
- Possibilités C3 reportées non livrées (volontaire).

---

## 8. Verdict

### **ÉVOLUTIONS INFORMATIONNELLES ET ERGONOMIQUES LIVRÉES — ACQUIS PRÉSERVÉS — PRÊT POUR RÉCEPTION PHYSIQUE AVANT EXPÉRIMENTATION.**

Livraison technique Motorola. Pas de réception utilisateur déclarée.

**Arrêt.** Pas de V4-06 / V4-07. Pas de commit / push.
