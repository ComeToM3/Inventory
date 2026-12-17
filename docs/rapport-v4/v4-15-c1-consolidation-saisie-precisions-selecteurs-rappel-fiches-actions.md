# V4-15-C1 — Consolidation de la saisie structurée des précisions et harmonisation des sélecteurs de rappel dans les fiches Actions

**Date :** 12 décembre 2026  
**Identifiant :** `v4-15-c1` (mandat reçu : `V4-15-C1`)  
**Base :** orientation V4-15 (enrichissement informationnel Actions) ; V4-RAP-01 (roulettes fréquence / heure) ; C6 (restitution temporelle bulle)  
**Livré :** `2.0.0+6165` · artefact `dist/android/inventory-v4-15-c1-precisions-selecteurs-2.0.0+6165-arm64-debug.apk`  
**Installé :** Motorola · `versionCode` observé **10165** (`versionName` 2.0.0) · `firstInstallTime` 2026-11-25 conservée  
**Données :** préservées ; fixture multi-puces temporaire sur « Vérifier… » restaurée après captures  
**Annexes :** `docs/rapport-v4/_v4-15-c1/`  
**Références :** consolidation §8 ; `docs/v4-contrats-actions-rappels.md` ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Modifications réalisées

| Volet | Réalisation |
|---|---|
| Intention | **Inchangée** (champ titre / libellé / fonctionnement) |
| Précisions — saisie | Liste à puces éditables : ajout (`TreeStrokePlusIcon`), retrait (`Icons.close` via `TreeTrailingButton`), édition individuelle, ordre conservé, Action enregistrable sans précision |
| Précisions — persistance | Toujours la colonne `notes` (texte) ; points sérialisés en lignes (`ActionNotes`) — **pas** de nouveau champ SQLite |
| Précisions — restitution | `ActionNotesList` / `ActionConsultationBody` : puces dans fiche (édition), sous-ligne Actions et bulle des rappels |
| Fréquence fiche | `ReminderIntervalDaysSelector` → `InventoryCompactRoulette` `1..90` j (+ legacy `>90`) |
| Heure souhaitée | `ReminderDesiredTimeSelector` → deux `InventoryCompactRoulette` (h / min) |

---

## 2. Composants existants réutilisés

| Composant | Usage |
|---|---|
| `InventoryCompactRoulette` | Fréquence et heure (déjà retenus V4-RAP-01 pour la fiche) |
| `TreeTrailingButton` / `TreeStrokePlusIcon` | Ajout / retrait de points |
| `ActionConsultationBody` | Surface unique sous-ligne + bulle |
| `ReminderDurationControl` | **Examiné** ; conservé pour le panneau balayage (jours/semaines) — distinct de la fiche `1..90` j |
| Colonne `actions.notes` + `_normalizeActionNotes` | Stockage inchangé (plafond 2000) |

---

## 3. Préservation des précisions existantes

- Neuf Actions utilisateur avec notes mono-bloc : chacune devient **un** point au chargement.
- Exemple : « Avant le prochain long trajet. » → une puce, contenu intact.
- Aucune migration destructive ; sérialisation / parse couverts par tests unitaires.

---

## 4. Preuves (Motorola)

| Capture | Objet | Niveau |
|---|---|---|
| `02-sous-ligne-puces.png` | Sous-ligne : puce legacy + décompte | Observé |
| `03-fiche-initiale.png` | Fiche : Intention + 1 point + sélecteurs | Observé |
| `04-fiche-ajout-point.png` | Ajout d’un 2ᵉ point | Observé |
| `05-fiche-modif-point.png` / `06-fiche-retrait-point.png` | Modification / retrait individuel | Observé |
| `08-fiche-selecteurs.png` | Fréquence `30 j` + heure `08 h` / `00 min` | Observé |
| `10-sous-ligne-multi-puces.png` | 3 puces ordonnées en sous-ligne | Observé |
| `11-bulle-multi-puces.png` | 3 puces dans la bulle (Vérifier…) | Observé |
| `13-fiche-trois-points.png` | Fiche avec 3 points éditables | Observé |

Éditions de démonstration **abandonnées** (garde Annuler / Abandonner) ; fixture multi-puces **restaurée** (notes d’origine).

---

## 5. Acquis préservés

- Règles métier Actions / rappels, pastille, visibilité J0–J2, libellés C6 en bulle.
- « Pertinent · … » conservé en arborescence Actions.
- Sélecteurs fiche alignés sur les roulettes Inventory (pas de second moteur).
- Pas de sous-tâches, cases à cocher ni échéances par point.

---

## 6. Niveaux de preuve

| Critère | Niveau |
|---|---|
| Code saisie / restitution / sélecteurs | **Implémenté** |
| `action_notes_test` (6) | **Testé** |
| `flutter analyze` fichiers touchés | **Analysé** (0 issue) |
| APK arm64 debug | **Compilé** |
| Installation Motorola | **Installé** |
| Preuves visuelles listées §4 | **Observé visuellement** |
| Réception utilisateur | **En attente** |

---

## 7. Limites

- Fixture multi-puces temporaire pour preuves 10 / 11 / 13 ; données utilisateur restaurées ensuite.
- `ReminderDurationControl` (balayage) reste en jours/semaines — hors harmonisation fiche du présent mandat.
- `versionCode` appareil **10165** après install de l’artefact `+6165` (écart de numérotation à clarifier si besoin ; app fonctionnelle).
- Pas de commit.

---

## 8. Verdict

**Objectif satisfait dans le périmètre vérifié**, en attente de réception utilisateur.

La fiche Action saisit une intention et une liste facultative de précisions éditables ; celles-ci s’affichent en puces sur les surfaces de consultation ; fréquence et heure souhaitée passent par les roulettes Inventory déjà retenues pour la fiche.
