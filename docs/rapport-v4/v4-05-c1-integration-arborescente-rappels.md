# V4-05-C1 — Intégration arborescente des rappels

**Date :** 5 décembre 2026  
**Base :** V4-05 `2.0.0+6110` / Motorola **8110**  
**Livré / installé :** `2.0.0+6111` · Motorola arm64 **8111**  
**APK :** `dist/android/inventory-v4-05-c1-integration-arborescente-2.0.0+6111-arm64-debug.apk`  
**SQLite / sauvegarde :** **21** · format **2** / données **6** (inchangés)

---

## 1. Cause de la rupture ergonomique

Le contenu métier (`ReminderConfigPanel`) était déjà branché sous la ligne via `reminderEditing`, mais son **hébergement** rompait la grammaire arborescente :

1. **Contrôles de fiche** : `InventoryQuantityStepper` / boutons carrés `compactRouletteHeight` (48 px) — densités hors sous-ligne, overflow horizontal observé (« RIGHT OVERFLOWED »).
2. **États concurrents** : `openReminderEditor` ouvrait aussi `infoOpen` sur les nœuds → double bande (consultation + configuration).
3. **Colonnes trailing** : crayon / prix restaient réservés pendant l’édition, réduisant la largeur utile et renforçant l’effet de « panneau extérieur ».

Pas de `showDialog` / `showModalBottomSheet` pour la configuration individuelle (la cloche reste un bottom sheet transversal distinct, hors périmètre de correction).

---

## 2. Cartographie des états réutilisés

| État / mécanisme | Responsabilité | Usage rappels |
|---|---|---|
| `TreeInteractionCoordinator.reminderEditing` | Session présentation | Conservé ; exclusif vs info / swipe / valuation |
| Balayage LTR `TreeSwipeRow` | Accès contextuel | Conservé (action « Rappel ») |
| Sous-ligne guides + `InventoryInlineSheet` | Consultation | Étendu : chip rappel en lecture seule |
| `_ValuationEditButton` / `TreeTrailingButton` | Confirmations inline | Réutilisés pour ✓ / ✕ / retrait / ± |
| `InventoryCompactRoulette` 34/17 | Roulette arbre (valorisation, création rapide) | Réutilisée pour jours/semaines |
| Cloche V4-05 | Accès transversal | Inchangée ; navigation → sous-ligne consultation |

---

## 3. État retenu

**Configuration = sous-ligne d’édition** (`reminderEditing`), déclenchée par balayage — même famille que la valorisation / création rapide, pas une nouvelle grammaire.

**Consultation = sous-ligne d’info** (`infoOpen` / cloche) avec `ReminderConsultationLabel` — aucun effet métier.

Justification : le blueprint §4 / §12 et l’arbitrage V4-04 exigent les mécanismes arborescents existants ; seul l’hébergement et la densité des contrôles étaient défaillants.

---

## 4. Composants

| Élément | Traitement |
|---|---|
| `ReminderConfigPanel` | Adapté : densité sous-ligne, trailing `TreeTrailingButton` |
| `ReminderDurationControl` | Adapté : ± via `TreeTrailingButton` + roulette 34/17 (plus de stepper fiche) |
| `ReminderConsultationLabel` | Ajout léger pour la consultation |
| `InventoryInlineSheet` | Extension optionnelle `engine` → chip rappel |
| Coordinateur | `openReminderEditor` clear info ; `openDetailInfo` clear reminder |
| Biens / Stock / À acheter / Actions | Même panneau ; Actions via `_ActionsReminderStrip` (guides communs) |

Aucune nouvelle page, dialogue de configuration, ni geste.

---

## 5. Mécanismes redondants retirés / évités

- Forçage `infoOpen` à l’ouverture de l’éditeur.
- `InventoryQuantityStepper` / chrome fiche dans la sous-ligne.
- Réservation des colonnes prix / crayon pendant `reminderEditing`.

---

## 6. Observations appareil (Motorola)

| Parcours | Résultat |
|---|---|
| Install `adb install -r` `+6111` | Success · `versionCode=8111` · `firstInstallTime` conservé |
| Ancres / snooze SQLite | **Identiques** avant/après (11 rappels) |
| Alarmes OS | **9** schedules inchangés |
| Biens · balayage → Rappel | Sous-ligne sous Ordinateur ; pas de Dialog ; pas d’overflow |
| Fréquence / actif / report / ✓ ✕ / retrait | Contrôles arbre visibles |
| Consultation appui moyen | Chip `Rappel · 1 semaines · Actif` |
| Cloche | Préservée (hors refonte) |
| Actions | Même composant ; entrée balayage partagée (observation adb partielle sur settle swipe) |

---

## 7. Versionnement

| Champ | Valeur |
|---|---|
| pubspec | `2.0.0+6111` |
| versionCode arm64 (offset ABI Flutter split) | **8111** (= build number + 2000) |
| Écart 6110→8110 documenté en V4-05 | Confirmé ; pas de renumérotation destructive |

---

## 8. Réserves

- Accord grammatical du libellé de consultation (`1 semaines`) non peaufiné.
- Settle balayage Actions sous automatisation adb moins stable que Biens ; code path mutualisé.
- Pas de refonte cloche (mandat).

---

## 9. Verdict

### **RAPPELS INTÉGRÉS AU SOCLE ARBORESCENT — PRÊTS POUR EXPÉRIMENTATION.**

Correction d’hébergement uniquement ; métier / planification / cloche / données d’expérimentation préservés.

**Arrêt.** Pas de V4-06 / V4-07. Pas de commit / push.
