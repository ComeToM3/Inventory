# V4-RAP-01-C6 — Clarification de la restitution temporelle des occurrences de rappel

**Date :** 12 décembre 2026  
**Identifiant :** `v4-rap-01-c6` (mandat reçu : `V4-RAP-01-C6`)  
**Base :** V4-RAP-01-C3 (visibilité J0–J2) ; C4 (bulle) ; C5 (qualification cycle, sans correction produit)  
**Livré :** `2.0.0+6162` · artefact `dist/android/inventory-v4-rap-01-c6-clarification-temporelle-2.0.0+6162-arm64-debug.apk`  
**Installé / observé :** Motorola arm64 **8162** puis environnement à **8163** (chantier parallèle ; pas de rétrogradation) — restitution C6 confirmée sur appareil  
**Données :** préservées (`firstInstallTime` 2026-11-25) ; restauration après fixture temporaire J0 (voir §4)  
**Annexes :** `docs/rapport-v4/_v4-rap-01-c6/`  
**Références :** V4-RAP-01 ; C1–C5 ; `docs/v4-contrats-actions-rappels.md` §10.1 ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Comportement initial constaté

| Aspect | Constat (après C5) |
|---|---|
| Sous-ligne bulle | « **Pertinent** · prochain … » (sticky `isBellRelevant`) |
| Sous-ligne Actions / fiche | Même formulation « Pertinent · prochain … » |
| Visibilité / regroupement | J0–J2 et sections « Aujourd’hui » / « Rappels précédents » conformes (C3–C5) |
| Ambiguïté | « Pertinent » ne dit pas **quand** l’occurrence affichée est arrivée ; le décompte « prochain » porte sur la **prochaine** échéance, pas sur l’ancienneté |

---

## 2. Modification réalisée

Intervention **exclusivement informationnelle** dans la bulle.

| Élément | Choix |
|---|---|
| Nouveau libellé bulle | `AppStrings.reminderDrawerOccurrenceLabel` — âge calendaire + décompte existant |
| Âges | J0 → `Aujourd’hui` ; J1 → `Hier` ; J2 → `Avant-hier` |
| Forme | `{âge} · prochain {délai}` (report : `{âge} · reporté · {délai}`) |
| Source d’âge | `ReminderPolicy.drawerOccurrenceAgeDays(occurrenceDue: entry.occurrenceDue, …)` — **même** occurrence que l’admissibilité / le regroupement |
| Passage du due | `ActionConsultationBody.drawerOccurrenceDue` optionnel ; la bulle passe `entry.occurrenceDue` |
| Actions / fiches | **Sans** `drawerOccurrenceDue` → conserve `reminderCountdownLabel` (« Pertinent · … ») |
| Hors périmètre | Visibilité J0–J2, pastille, modèle, échéances, récurrence, notifications, planification |

**Fichiers :** `lib/app/app_strings.dart`, `lib/app/actions/action_consultation_body.dart`, `lib/app/reminders/reminder_config_panel.dart`, `lib/app/reminders/bell_reminders_sheet.dart` ; pointeurs `docs/invetory-v4.md`, `docs/v4-contrats-actions-rappels.md`.

**Réutilisé :** `_formatRemainingDelay`, tick d’actualisation existant de `ReminderConsultationLabel`, `BellReminderEntry.occurrenceDue`, helpers C3 `drawerOccurrenceAgeDays`.

---

## 3. Preuves visuelles (Android Motorola)

| Capture | Contenu | Niveau |
|---|---|---|
| `01-avant-ouverture.png` | Arbre Biens, pastille **2**, bulle fermée | Observé |
| `02-bulle-j0-j1-j2.png` | **Aujourd’hui** · prochain… (Détartrer) ; **Hier** · … (Sauvegarder) ; **Avant-hier** · … (Vérifier) ; sections cohérentes ; pastille **3** | Observé |
| `03-bulle-j1-j2-donnees-reelles.png` | Données utilisateur seules : Hier + Avant-hier ; pastille **2** ; pas de « Pertinent » | Observé |
| `04-ferme.png` | Fermeture / arbre visible | Observé |
| `05-actions-pertinent-preserve.png` | Sous-ligne Actions : « **Pertinent · prochain dans 28 j** » | Observé |

Extraits sémantiques (uiautomator) bulle matrice :  
`Aujourd’hui · prochain dans 23h02` · `Hier · prochain dans 6 j` · `Avant-hier · prochain dans 28 j` — **aucun** « Pertinent » dans la bulle.

---

## 4. Cohérence libellés / occurrences / regroupements

| Entrée (preuve 02) | Âge affiché | Section | Alignement |
|---|---|---|---|
| Détartrer | Aujourd’hui (J0) | Aujourd’hui | Oui |
| Sauvegarder les fichiers | Hier (J1) | Rappels précédents | Oui |
| Vérifier la pression des pneus | Avant-hier (J2) | Rappels précédents | Oui |

Le décompte « prochain … » reste celui de `nextDue` (mécanisme inchangé).

**Fixture J0 (temporaire, retirée) :** le 12 déc. 2026 matin, aucune occurrence J0 n’était présente dans la base réelle (pastille 2 = J1+J2). Pour la capture matrice, ancrage/heure de « Détartrer » ont été ajustés le temps d’une ouverture, puis la base **pristine** a été restaurée (pastille redevenue **2**, ancrage Détartrer d’origine). Aucune modification permanente des données utilisateur.

---

## 5. Préservation des acquis

| Acquis | Statut |
|---|---|
| Regroupements Aujourd’hui / Rappels précédents | Préservés |
| Typo / ligne informationnelle unique | Préservés (pas de ligne ni commande ajoutées) |
| Dimensionnement adaptatif / Actions complètes (C4) | Préservés (observation visuelle) |
| Consultation / crayon / interactions | Non modifiés |
| Libellé Actions « Pertinent · … » | Préservé (preuve 05) |
| Règles J0–J2 / pastille / modèle / planification | Non modifiés |

---

## 6. Niveaux de preuve

| Critère | Niveau |
|---|---|
| Libellé âge + décompte (code) | **Implémenté** |
| Build APK C6 `+6162` | **Compilé** (artefact dist) |
| Installation / cold start Motorola | **Installé** / **observé** |
| Restitutions J0, J1, J2 à l’écran | **Observé visuellement** (J0 via fixture temporaire documentée) |
| J1+J2 sur données réelles seules | **Observé** |
| Préservation « Pertinent » Actions | **Observé** |
| Réception utilisateur | **En attente** |

---

## 7. Limites restantes

- Aucune occurrence J0 « naturelle » au moment de la qualification matin du 12 déc. ; J0 prouvé par fixture SQLite temporaire puis restauration.
- L’artefact nommé C6 est `+6162` ; l’appareil a ensuite porté `versionCode` **8163** (parallèle) — la restitution C6 y reste effective ; rétrogradation `8162` refusée par Android.
- Pas de commit (non demandé).

---

## 8. Verdict

**Objectif satisfait dans le périmètre vérifié**, en attente de réception utilisateur.

Chaque rappel de la bulle expose l’ancienneté de l’occurrence affichée (pourquoi elle reste visible J0–J2) et le temps restant avant la prochaine échéance, sans changer les règles métier ni la présentation hors bulle.
