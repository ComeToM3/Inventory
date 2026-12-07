# V4-05-C5 — Harmonisation de l'interaction directe des rappels

**Date :** 5 décembre 2026  
**Base :** V4-05-C4 `2.0.0+6113` / arbitrages C3 / acquis C4  
**Livré / installé :** `2.0.0+6115` · Motorola arm64 **8115**  
**APK :** `dist/android/inventory-v4-05-c5-harmonisation-interaction-directe-2.0.0+6115-arm64-debug.apk`  
**SQLite / sauvegarde :** inchangés (**22** / données **7**)  
**Références :** `docs/rapport-v4/v4-05-c3-arbitrages-fonctionnels-ergonomiques.md`, `docs/rapport-v4/v4-05-c4-enrichissement-informationnel-arborescences.md`

---

## 1. Évolutions implémentées

| Besoin | Réalisation |
|---|---|
| Tap fréquence `N`🔔 = cycle direct | **1 → 3 → 7 → 14 → 30 → 1** via `ReminderDefaults.quickCycleDays` / `nextQuickCycleDays` |
| Réutilisation Stock | Même grammaire que `cycleStockLevel` : tap trailing, sans sous-ligne |
| Moteur | `InventoryEngine.cycleReminderInterval` → `setReminderInterval` (réconciliation planning inchangée) |
| Espaces | Stock, À acheter (`inventory_tree_screen`) · Actions (`actions_tree_screen`) |
| Personnalisation | `ReminderDurationControl` sur fiches Stock / À acheter / Actions lorsque un rappel existe |
| Valeur hors grille | Conservée jusqu’au tap ; le prochain tap avance au preset strictement supérieur |
| Autres gestes | Balayage rappel → `ReminderConfigPanel` (Actif / report / retrait) préservé |

**Correctif Actions (même mandat) :** le trailing fréquence était **dans** `TreeRowPressDetector` ; le press de ligne absorbait le tap. Trailing sorti hors du détecteur, comme en Stock.

**Non modifié :** cloche pertinente, suspension Stock, états enabled/disabled, règles temporelles V4-04, conventions hors fréquence trailing.

---

## 2. Mécanismes réutilisés

- Trailing `TreeTrailingButton` / `ReminderFrequencyTrailing` (C4)
- Mutation d’intervalle existante `setReminderInterval` + émission `ReminderScheduleRequest`
- `ReminderDurationControl` (C1) branché en fiche
- Pattern d’interaction du fractionnement Stock (`onCycleStockLevel`) adapté aux rappels

Pas de second moteur gestuel ni de panneau parallèle pour le cycle rapide.

---

## 3. Observations appareil (Motorola)

| Parcours | Résultat |
|---|---|
| `adb install -r` `+6115` | **Success** · `versionCode=8115` · `firstInstallTime` conservé |
| Stock · Café | `3`→`7`→`14`→`30` ; **aucune** sous-ligne config |
| Stock · custom `2` | Tap → `3` (sans snap préalable) |
| Stock · fiche Café | `ReminderDurationControl` (**Fréquence** · jours/semaines) observé |
| À acheter | `7`→`14` ; pas de panneau |
| Actions · Nettoyer | Après correctif press : `14`→`30` observé ; pas de panneau |
| Tests | `reminder_quick_cycle_test` : presets + custom → OK |

---

## 4. Références actualisées

- `docs/invetory-v4.md` — entrée C5 + §7 interaction fréquence
- `docs/v4-contrats-actions-rappels.md` §4.4 — cycle rapide arborescent
- Test : `test/core/domain/reminder_quick_cycle_test.dart`

---

## 5. Réserves

- Parcours fiche → valeur custom hors grille → retour arborescence : contrôle observé ; enchaînement save adb non poussé (roulette d’unité).
- Accord « 1 jours » (héritage libellés) inchangé.
- Données démo : Café / Nettoyer à **30** j après observations ; custom `2` devenu `3`.

---

## 6. Verdict

### **INTERACTION DIRECTE DES RAPPELS HARMONISÉE — ACQUIS PRÉSERVÉS — PRÊT POUR RÉCEPTION PHYSIQUE.**

Livraison technique Motorola. Pas de réception utilisateur déclarée.

**Arrêt.** Pas de V4-06 / V4-07. Pas de commit / push.
