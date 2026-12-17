# V4-RAP-01 — Consolidation temporelle et ergonomique des rappels

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01` (mandat reçu : `V4-RAP-01`)  
**Base :** `v4-rap-01-aud-01` ; `HEAD` `f9236ef` (`2.0.0+6142`, SQLite 22, backup 7)  
**Livré (APK) :** `2.0.0+6143` · arm64 **8143** — `dist/android/inventory-v4-rap-01-rappels-temporel-2.0.0+6143-arm64-debug.apk`  
**Installé :** Motorola `ZT322P23HJ` (Moto G24 Power) — `versionCode` 8142 → **8143** (`adb install -r`, `Success`) ; `firstInstallTime` 2026-11-25 conservée  
**SQLite / sauvegarde :** schéma **23** (migration non destructive) · sauvegarde format **2** / données **8** (imports 1–8)  
**Annexes :** `docs/rapport-v4/_v4-rap-01-rappels/`  
**Références :** `v4-rap-01-aud-01` ; V4-12 ; V4-REF-01 ; `docs/v4-contrats-actions-rappels.md` ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Évolutions réalisées (conformité D1–D4)

| Volet | Implémentation |
|---|---|
| **Sous-ligne info (`ReminderConsultationLabel`)** | Remplace la répétition de l’intervalle par le **délai restant avant `nextDue`** (`Prochain dans X j / X h`, `Pertinent · prochain …`, `Reporté · …`, `Rappel désactivé`). Rafraîchissement à l’ouverture et à la minute lorsque `< 24 h` (annulé au `dispose`). |
| **Roulette d’intervalle 1–90 j (arbre Actions)** | Tap sur `N🔔` ouvre `InventoryCompactRoulette` inline en Zone B (`1..90` j, `showChrome: false`, hauteur 34, `itemExtent: 17`, `kTouchSlop` restauré) avec validation **✓ en Zone C** (identique à `valuationEditing` Biens). Valeurs historiques `> 90` j préservées sans réduction silencieuse. |
| **Fiche Action (`ActionCreationScreen`)** | Intervalle aligné sur `1..90` j via `InventoryCompactRoulette` (+ conservation des valeurs `> 90` j). Ajout de **Heure souhaitée** (heures `00..23` + minutes `00..59` via deux `InventoryCompactRoulette` côte à côte, défaut `08:00`). |
| **Conservation d’ancrage (D4)** | Modifier uniquement l’heure/minute dans `configureActionReminder` **conserve `anchor_at`** sans réinitialiser le cycle ; l’échéance et le report (`snoozeReminder`) utilisent `(reminderHour, reminderMinute)`. |

---

## 2. Mécanismes réutilisés / prolongés

- `InventoryCompactRoulette` (moteur unique Biens / positions / rappels).
- `TreeTrailingButton`, `TreeHierarchy.reminderColumnWidth`, `TreeHierarchy.actionColumnWidth` (géométrie et densité inchangées).
- `ReminderPolicy` (Dart) et `ReminderPolicyClock` / `ReminderScheduleEntry` (Kotlin) : les paramètres `(hour, minute)` déjà présents sont désormais alimentés par le rappel métier.
- `onReminderSurfaceChanged` et pastille cloche (V4-12) : intégralement préservés.

---

## 3. Persistance, migration et sauvegarde

| Couche | Évolution | Continuité |
|---|---|---|
| **SQLite (`Reminders`)** | Schéma **22 → 23** : `reminder_hour INTEGER NOT NULL DEFAULT 8 CHECK (0..23)` et `reminder_minute INTEGER NOT NULL DEFAULT 0 CHECK (0..59)` | Migration `ADD COLUMN` non destructive ; tous les rappels existants conservent `08:00`, leurs intervalles, ancrages et reports |
| **Sauvegarde (`.invbackup`)** | `backupDataSchemaVersion` **7 → 8** : exporte `reminder_hour` et `reminder_minute` ; import **1–8** avec défaut `08:00` si absents | Compatibilité ascendante complète |
| **Planification OS** | `ReminderScheduler._scheduleFromPolicy` transmet `reminderHour` / `reminderMinute` | Projection alignée sur la vérité SQLite ; alarmes inexactes inchangées |

---

## 4. Vérifications et niveaux de preuve (§7.2)

| Vérification | Résultat | Niveau de preuve |
|---|---|---|
| Tests domaine (`reminders_engine_test` + `reminder_policy_test`) | **29/29 verts**, re-exécutés pour cette clôture (incluant heure personnalisée 19:45, conservation `anchor_at`, intervalle 90 j) | **Testé** |
| Tests sauvegarde (`test/core/backup/`, incluant `backup_v4_roundtrip_test` schéma 8) | **22/22 verts**, re-exécutés pour cette clôture | **Testé** |
| Analyse statique des fichiers modifiés (`flutter analyze`) | 4 avertissements **préexistants** (non introduits par V4-RAP-01) : `unnecessary_cast` `backup_payload.dart:308`, `prefer_initializing_formals` `inventory_engine.dart:48`, 2 `unused_import` dans `reminders_engine_test.dart`. Non corrigés, hors périmètre. | **Analysé** |
| Build APK arm64 (`--build-number=8143`) | `dist/android/inventory-v4-rap-01-rappels-temporel-2.0.0+6143-arm64-debug.apk` | **Compilé** |
| Installation Motorola (`adb -s ZT322P23HJ install -r`) | `Success` ; `versionCode=8143` (précédemment 8142) ; `firstInstallTime` 2026-11-25 conservée ; données présentes | **Installé** |
| Migration SQLite 23 sur l’appareil | Copie de la base lue en lecture seule : `PRAGMA user_version = 23` ; colonnes `reminder_hour` / `reminder_minute` présentes ; 12 rappels, tous à `08:00` | **Observé (données)** |
| Planification OS | `inventory_reminder_schedules.xml` : 11 entrées actives, chacune `morningHour=8`, `morningMinute=0`, canal `inventory_reminders_v2` | **Observé (données)** |
| Sous-ligne décompte (`ReminderConsultationLabel`) | `Détartrer` : « Prochain dans 1 j 12 h » (échéance 13 déc. à 08:00, fuseau de l’appareil `America/Toronto`) — cohérent avec l’horloge de l’appareil | **Observé visuellement** |
| Roulette 1–90 j inline (Zone B + ✓ Zone C) | Ouverture depuis `1 🔔` ; défilement 1 → 4 ; annulation par tap sur la ligne : rappel inchangé (`1 🔔`, planification XML inchangée) | **Observé visuellement** |
| Fiche Action — « Heure souhaitée » | Roulettes `08 h` / `00 min` ; défilement 08 → 09 h en brouillon ; « Annuler » déclenche la garde « Abandonner les modifications ? » ; abandon : aucune persistance | **Observé visuellement** |
| Pastille cloche et feuille Rappels | Pastille présente sur la cloche AppBar ; feuille « Rappels » liste les rappels avec « Actions · Bien » | **Observé visuellement** |
| Enregistrement effectif d’un nouvel intervalle ou d’une nouvelle heure (✓ / Enregistrer) | **Non exercé** : volontairement, pour ne pas modifier les rappels réels de l’utilisateur. Couvert par les tests domaine uniquement. | — |
| Notification déclenchée à l’heure configurée / heads-up | **Non observé** : aucune échéance n’a été atteinte pendant l’intervention | — |

Captures : `docs/rapport-v4/_v4-rap-01-rappels/` (`v4-rap-01-sous-ligne-decompte.png`, `v4-rap-01-roulette-intervalle-zone-b.png`, `v4-rap-01-roulette-intervalle-brouillon.png`, `v4-rap-01-fiche-action-heure-souhaitee.png`, `v4-rap-01-fiche-action-heure-brouillon.png`, `v4-rap-01-garde-abandon-modifications.png`, `v4-rap-01-actions-compteurs-cloche.png`, `v4-rap-01-feuille-rappels-cloche.png`).

---

## 5. Fichiers modifiés

| Fichier | Rôle |
|---|---|
| `lib/core/database/inventory_database.dart` + `.g.dart` | Schéma 23 (`reminderHour`, `reminderMinute`) + migration |
| `lib/core/domain/reminder_models.dart` | Champs `reminderHour`/`reminderMinute`, bornes `1..90` |
| `lib/core/domain/inventory_engine.dart` | Câblage heure/minute sur `ReminderPolicy`, conservation `anchor_at` |
| `lib/core/reminders/reminder_scheduler.dart` | Transmission heure/minute à l’upsert Android |
| `lib/core/backup/backup_{contract,codec,payload,snapshot_reader,data_writer}.dart` | Sauvegarde schéma 8 (import 1–8) |
| `lib/app/app_strings.dart` | `reminderDesiredTime`, `reminderCountdownLabel`, `reminderIntervalDaysLabel` |
| `lib/app/reminders/reminder_config_panel.dart` | `ReminderConsultationLabel` = décompte avant `nextDue` |
| `lib/app/actions/actions_tree_screen.dart` | Roulette inline `1..90` j + validation ✓ Zone C |
| `lib/app/actions/action_creation_screen.dart` | Roulette `1..90` j + sélecteur heure/minute |
| `test/core/domain/reminders_engine_test.dart`, `test/core/backup/backup_v4_roundtrip_test.dart` | Couverture heure, ancrage, schéma 8 |
| `pubspec.yaml`, `docs/v4-contrats-actions-rappels.md`, `docs/invetory-v4.md` | Version `2.0.0+6143` + contrats |

---

## 6. Acquis préservés, limites et verdict

**Préservés :** rappels = Actions uniquement ; contenu OS V4-12 (action + bien), canal `inventory_reminders_v2` HIGH, pastille cloche ; consultation sans mutation ; AlarmManager inexact ; local-only.

**Limites / réserves :**
- L’heure configurée reste une **heure souhaitée** (livraison Android inexacte, soumise à Doze/OEM).
- **Enregistrement effectif non exercé sur les données réelles** : les interactions de roulette ont été vérifiées jusqu’au brouillon, puis annulées ; l’écriture (✓ / Enregistrer) n’a pas été déclenchée afin de préserver les rappels existants. Le comportement d’écriture repose sur les tests domaine.
- **Lisibilité de la roulette compacte** : la valeur sélectionnée est nette, mais la valeur voisine n’est visible que partiellement (`InventoryCompactRoulette`, `viewportHeight` 34 dp, `itemExtent` 17 dp). Point à évaluer à l’usage ; aucune modification proposée dans ce chantier.
- **Heads-up et déclenchement à l’heure** : non observés (réserve héritée de V4-12).
- Les 4 avertissements `flutter analyze` sont préexistants et hors périmètre ; non corrigés.
- Aucune réception utilisateur n’est acquise à ce stade.

### Verdict

### **FAVORABLE SOUS RÉSERVES — IMPLÉMENTÉ, TESTÉ, COMPILÉ, INSTALLÉ ET OBSERVÉ SUR MOTOROLA — EN ATTENTE DE RÉCEPTION UTILISATEUR**

**Arrêt.** Le périmètre D1–D4 est livré et vérifié dans les limites indiquées ci-dessus. Aucun chantier suivant engagé. Pas de commit / push sans autorisation.
