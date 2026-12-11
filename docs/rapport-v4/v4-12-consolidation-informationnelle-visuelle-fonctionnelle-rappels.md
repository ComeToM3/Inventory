# V4-12 — Consolidation informationnelle, visuelle et fonctionnelle des rappels

**Date :** 11 décembre 2026  
**Identifiant :** `v4-12` (consolidation rappels ; distinct de V4-12 compteurs)  
**Base :** V4-12-AUD-01 ; working tree post-compteurs / V4-13  
**Livré / installé :** `2.0.0+6141` · Motorola arm64 **8141** (ADB USB `ZT322P23HJ`)  
**APK :** `dist/android/inventory-v4-12-consolidation-rappels-2.0.0+6141-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-12-rappels/`  
**Références :** V4-12-AUD-01 ; V4-REF-01 ; V4-01 ; contrats Actions/rappels ; V4-04-C2 ; V4-05 / C6

---

## 1. Corrections informationnelles

| Avant | Après |
|---|---|
| Titre OS `"Inventory"` · corps générique | Titre = **titre de l’action** · corps = **nom du bien** (même source que la cloche) |
| Rename action / bien sans effet OS | `updateAction(title:)` et `renameNode` → `reconcileIds` du rappel actif (réécrit la projection sans toucher `anchor_at` / `interval_days`) |

Mécanismes réutilisés : `_bellEntryFor` / `BellReminderEntry` → `reminderNotificationPresentation` ; `ReminderScheduler._scheduleFromPolicy` ; réconciliation existante.

---

## 2. Canal Android et transition install existante

| Élément | Détail |
|---|---|
| Ancien canal | `inventory_reminders` · `IMPORTANCE_DEFAULT` (3) — **supprimé** à `ensureChannel` |
| Nouveau canal | `inventory_reminders_v2` · `IMPORTANCE_HIGH` (4) · libellé « Rappels » |
| Notification | `PRIORITY_HIGH` · `CATEGORY_REMINDER` |
| Préférences utilisateur | Non modifiées ; l’utilisateur peut toujours abaisser l’importance du nouveau canal |
| Planification | Une alarme / rappel inchangée ; pas de second mécanisme |

**Observé Motorola (`dumpsys notification`) :** `inventory_reminders_v2` `mImportance=4` ; legacy `mDeleted=true`.

---

## 3. Pastille cloche et actualisation

| Règle | Implémentation |
|---|---|
| Apparition | `listBellReminders().isNotEmpty` → pastille `Badge` (8 px, `titleAction`) |
| Pas de compteur | `isLabelVisible` sans label numérique |
| Consultation | Ouverture feuille / notif **ne retire pas** la pastille tant qu’il reste des pertinents |
| Actualisation | Démarrage ; `AppLifecycleState.resumed` ; `onReminderSurfaceChanged` après mutations schedule ; timer jusqu’à `nextBellRelevanceTransitionAt` (snooze / firstDue) |
| Disparition | Plus aucun `isBellRelevant` |

---

## 4. Vérifications de cohérence

| Surface | Contenu / signal | Preuve |
|---|---|---|
| Projection OS | Ex. `Détartrer` / `Cafetière` ; `Prendre Rendez-vous Vidange` / `Voiture` | Prefs + `dumpsys` **observés** |
| Cloche feuille | Mêmes titres + `Actions · bien` | Capture **observée** |
| Pastille | Présente si feuille non vide | Capture **observée** |
| Pertinence ≠ nextDue | Sticky `isBellRelevant` inchangé | Tests + contrat |
| Rename | reconcile sans mutation d’ancrage | Tests domaine |

---

## 5. Preuves appareil

| Vérification | Résultat | Niveau |
|---|---|---|
| `adb install -r` `+6141` | Success · `versionCode=8141` · `firstInstallTime` conservé | **Observé** |
| Contenu notif shade | « Détartrer » / « Cafetière » sur canal v2 | **Observé** (capture) |
| Importance canal | HIGH (4) | **Observé** (`dumpsys`) |
| Vibration à l’affichage | `mVibrateNotificationKey` présent | **Observé** (`dumpsys`) |
| Bannière heads-up photo | Tir via intent debug pendant lancement : **non photographiée** de façon nette (course app / shade) | **Technique** (canal HIGH) — réserve OEM |
| Pastille + feuille | 7 rappels pertinents listés ; pastille visible | **Observé** |
| Tests domaine | `reminders_engine_test` + policy | **Testé** (vert) |

Aide debug APK (FLAG_DEBUGGABLE) : extra `debug_fire_notification_id` sur `MainActivity` pour qualification — n’écrit pas SQLite métier.

---

## 6. Fichiers

| Fichier | Action |
|---|---|
| `lib/core/reminders/reminder_scheduler.dart` | Contenu OS + canal `v2` |
| `lib/core/domain/reminder_models.dart` | `ReminderNotificationPresentation` |
| `lib/core/domain/inventory_engine.dart` | Présentation ; rename/reconcile ; surface ; next transition |
| `lib/app/main_navigation_screen.dart` | Pastille + lifecycle |
| `android/.../ReminderAlarmController.kt` | Canal HIGH + migration |
| `android/.../ReminderScheduleEntry.kt` | Legacy channel → v2 |
| `android/.../MainActivity.kt` | Tir debug qualification |
| `lib/app/inventory_tree_controller.dart` / `inventory_parent_field.dart` | Correctif type `childCount` (blocage build parallèle V4-12) |
| `test/core/domain/reminders_engine_test.dart` | Présentation + rename + transition |
| `pubspec.yaml` | `2.0.0+6141` |

---

## 7. Acquis préservés / limites

**Préservés :** rappels = Actions seulement ; pertinence sticky ; récurrence / report ; consultation sans mutation ; navigation payload ; local-only ; AlarmManager inexact ; données utilisateur.

**Limites Android :** importance du canal souveraine côté utilisateur ; livraison inexacte / Doze ; bannière heads-up dépend aussi de l’OEM et du contexte (écran verrouillé, DND). Capture photographique de la bannière heads-up non obtenue dans ce mandat — capacité canal HIGH démontrée.

---

## 8. Annexes

| Fichier | Contenu |
|---|---|
| `_v4-12-rappels/v4-12-notification-shade.png` | Notification « Détartrer » / « Cafetière » |
| `_v4-12-rappels/v4-12-cloche-pastille.png` | Pastille sur la cloche AppBar |
| `_v4-12-rappels/v4-12-cloche-feuille.png` | Feuille Rappels + pastille |

---

## 9. Verdict

### **CONSOLIDATION RAPPELS LIVRÉE ET INSTALLÉE — RÉCEPTION UTILISATEUR**

Contenu OS aligné sur la cloche, canal HIGH migré sur install existante, pastille dérivée de la pertinence métier. Qualification multi-jours / heads-up OEM reste une réserve d’observation, non un défaut de contenu.

**Arrêt.** Pas de chantier suivant.
