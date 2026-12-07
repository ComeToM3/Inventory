# V4-05-C6 — Recentrage des rappels sur les Actions

**Date :** 5 décembre 2026  
**Base :** V4-05-C5 `2.0.0+6115`  
**Livré / installé :** `2.0.0+6117` · Motorola arm64 **8117**  
**APK :** `dist/android/inventory-v4-05-c6-recentrage-rappels-actions-2.0.0+6117-arm64-debug.apk`  
**SQLite / sauvegarde :** schéma **22** / données **7** (inchangés)  
**Démo :** `dist/android/demo-v4-05-c6/`  
**Références :** arbitrages C3–C5 ; décision utilisateur C6 (rappels = Actions uniquement)

---

## 1. Décision appliquée

| Avant (C2–C5) | Après (C6) |
|---|---|
| Rappels configurables Stock / À acheter / Actions | **Actions uniquement** |
| Biens déjà exclus (C2) | Confirmé ; Stock et À acheter alignés |
| Aliments périssables | **Reportés** — non anticipés |

Cette décision **remplace** les arbitrages d’admissibilité antérieurs (Stock / À acheter comme cibles de rappel).

---

## 2. Implémentation

| Couche | Changement |
|---|---|
| `TreeGesturePolicy.reminderEligible` | toujours `false` (plus de balayage / trailing nœud) |
| `InventoryEngine.configureNodeReminder` | refuse toute cible nœud |
| Mutations intervalle / enable / snooze | refusées si `action_id` null (legacy) |
| Planification | nœud → `isReminderEffectivelySchedulable` = `false` ; `reconcileAll` ne replanifie que les Actions |
| Niveau Stock | effet legacy → **cancel** OS uniquement (plus de reprise de grille) |
| UI Stock / À acheter | pas de trailing `N`🔔, pas de panneau, pas de fréquence en fiche |
| UI Actions | cycle C5, balayage, fiche `ReminderDurationControl` **préservés** |
| Sous-ligne Biens/Stock/À acheter | plus de chip consultation rappel nœud |

---

## 3. Traitement des données existantes

| Règle | Application |
|---|---|
| Pas de suppression silencieuse | Lignes `node_id` **conservées** en SQLite |
| Pas de conversion auto en Actions | Aucune création d’action à partir d’un rappel nœud |
| Plus de notifications | Non schedulables ; prefs appareil : **uniquement** `target_kind=action` |
| Nettoyage possible | Acquisition / abandon À acheter peut encore retirer un rappel legacy du besoin ; `deleteReminder` reste disponible |

**Observation appareil (inventaire expérimental C5) :** 7 rappels `node` + 4 rappels `action` en SQLite ; planification active = **4 actions**.

---

## 4. Inventaire de démonstration

| Artefact | Chemin |
|---|---|
| SQLite | `dist/android/demo-v4-05-c6/inventory-demo.sqlite` |
| `.invbackup` | `dist/android/demo-v4-05-c6/inventory-v4-05-c6-demo-reference.invbackup` (29 438 o) |
| Graine | `tool/seed_v4_05_c6_demo_inventory_test.dart` |

Couverture : Biens ($ / ♥ / objectifs), Stock (niveaux dont 0), À acheter, Actions (manuel + objectif + notes), **9 rappels Actions** (cloche 4, futurs 1/2/7/30 j, un désactivé) — **aucun** rappel nœud.

---

## 5. Observations Motorola

| Parcours | Résultat |
|---|---|
| `adb install -r` `+6117` | **Success** · `versionCode=8117` · `firstInstallTime` conservé |
| Stock | Produits visibles ; **0** trailing / sémantique rappel |
| À acheter | **0** trailing rappel |
| Actions | Trailing `Parcourir la fréquence` présent (ex. Nettoyer, Sauvegarder, Numériser) |
| Prefs `inventory_reminder_schedules` | 4 entrées, toutes `target_kind=action` |
| Tests | `reminders_engine_test`, gestes, backup roundtrip, graine C6 → OK |

---

## 6. Références actualisées

- `docs/invetory-v4.md` — §6–7, décisions fermées, entrée C6  
- `docs/v4-contrats-actions-rappels.md` §4.1–4.4, §4.9, critères métier  

---

## 7. Réserves

- Lignes legacy `node_id` restent visibles uniquement via SQLite / outils — pas d’UI de purge dédiée (volontaire).  
- Restauration d’une sauvegarde antérieure contenant des rappels nœud : données réimportées, toujours non planifiées.  
- Aliments périssables : hors périmètre, non conçu.

---

## 8. Verdict

### **RAPPELS RECENTRÉS SUR LES ACTIONS — ACQUIS PRÉSERVÉS — PRÊT POUR RÉCEPTION PHYSIQUE.**

Livraison technique Motorola. Pas de réception utilisateur déclarée.

**Arrêt.** Pas de V4-06 / V4-07. Pas de commit / push.
