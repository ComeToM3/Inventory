# V4-04 — Réalisation de l’infrastructure commune de rappels

**Date :** 5 décembre 2026  
**Base :** `2.0.0+4104` · SQLite 19 · sauvegarde format 2 / données 5 · V4-03-C5  
**Livrable applicatif :** `2.0.0+4105` · SQLite **20** · sauvegarde format 2 / données **6**  
**APK :** `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` (compilé ; **non installé** — signature release ≠ debug appareil)  
**Correctif livraison / planification :** V4-04-C1 — `docs/rapport-v4/v4-04-c1-livraison-planification-rappels.md` (`2.0.0+4107`)  
**Récurrence autonome :** V4-04-C2 — `docs/rapport-v4/v4-04-c2-recurrence-autonome-rappels.md` (`2.0.0+4109`)  
**Graduation Stock (fichier C2 distinct) :** `docs/rapport-v4/v4-04-c2-graduation-stock-cinq-niveaux.md` (`2.0.0+4108` · SQLite **21**)  
**Verdict :** **RAPPELS TRANSVERSAUX RÉALISÉS SOUS RÉSERVES EXPLICITES** (voir C1 / C2 récurrence)

---

## 1. Références et décisions appliquées

- Référentiel d’ingénierie ; philosophie ; UX §2 bis ; V4-01 ; contrats V4-02 actualisés ; blueprint V4 ; V4-03 + C1–C5.
- Arbitrages utilisateur consolidés dans `docs/v4-contrats-actions-rappels.md` §4 / §10 et `docs/invetory-v4.md` §12 :
  - un rappel par cible (nœud ou action) ;
  - fréquence initiale 7 jours ; durée libre jours/semaines ;
  - matin 08:00 locale ; report libre défaut 1 jour ;
  - acquisition/abandon À acheter ⇒ suppression rappel + annulation OS ;
  - UI via mécanismes arborescents existants.

---

## 2. Architecture réalisée

| Responsabilité | Lieu |
|---|---|
| Règles de récurrence / schedulabilité | `ReminderPolicy` (pur) |
| CRUD + cycle de vie métier | `InventoryEngine` (+ hooks Stock / acquire / abandon / delete) |
| Persistance | table Drift `reminders` (schéma 20) |
| Planification Android + réconciliation | `ReminderScheduler` (hors moteur) |
| Présentation | balayage + panneau inline `ReminderConfigPanel` |

```mermaid
flowchart LR
  UI[Tree UI] --> Engine[InventoryEngine]
  Engine --> SQLite[(reminders)]
  Engine -->|ReminderScheduleRequest| Scheduler[ReminderScheduler]
  Scheduler --> Plugin[flutter_local_notifications 18.x]
  Plugin --> OS[AlarmManager inexact]
```

---

## 3. Modèle de données

`reminders` : `id`, `inventory_id`, `node_id` XOR `action_id`, `interval_days`, `enabled`, `anchor_at`, `snooze_until`, timestamps.  
FK CASCADE vers nœuds / actions. Index uniques partiels.  
Sauvegarde : schéma données **6** inclut `reminders` ; alarmes OS exclues.

---

## 4. Récurrence (règles formalisées)

1. Activation / réactivation / changement d’intervalle : nouvel `anchor_at` ; première échéance = matin après `anchor + interval`.
2. Grille sans rafale : prochaine case ≥ maintenant (ou ≥ fin de report).
3. Report : pose `snooze_until` ; ne modifie ni `interval_days` ni `anchor_at`.
4. Désactivation : `enabled=false` ; clear snooze ; cancel OS.
5. Stock niveau 0 : cancel OS ; `enabled` intact. Retour > 0 et `enabled` : nouvel ancrage.

---

## 5. Stratégie Android effectivement utilisée

- Plugin : **`flutter_local_notifications` 18.0.1** (+ `timezone`, `flutter_timezone`) — retenue pour compatibilité AGP 9.0.1 / compileSdk Flutter (23.x exige AGP ≥ 9.1 et compileSdk 37).
- Mode : `AndroidScheduleMode.inexactAllowWhileIdle`.
- 1 j → récurrence quotidienne matin ; 7 j → hebdomadaire matin ; autres N → intention initiale `periodicallyShowWithDuration` (**corrigée en C1** : horizon de one-shots sur `ReminderPolicy`).
- Permissions : `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` ; receveurs plugin déclarés.
- Desugaring Java activé (`desugar_jdk_libs`).
- Payload technique `reminder_id` / `target_kind` / `target_id` (préparation V4-05 ; pas de cloche).

**Limite (V4-04, avant C1) :** pour N ∉ {1,7}, `periodicallyShowWithDuration` pose `calledAt=now` — divergence vs `ReminderPolicy`. Voir C1.

---

## 6. Intégration ergonomique

- Balayage LTR : action « Rappel » (Biens / Stock / À acheter / Actions).
- Panneau inline commun : fréquence, actif/désactivé, report, confirmation ✓, retrait.
- Contrôle de durée mutualisé (stepper + roulette jours/semaines).
- Pas de nouvelle page, dialogue dédié ni grammaire de geste.

---

## 7. Vérifications

| Niveau | Résultat |
|---|---|
| Implémenté | Oui — domaine, Drift 20, backup 6, scheduler, UI quatre espaces |
| Compilé | Oui — APK arm64 `2.0.0+4105` |
| Testé | Oui — `reminder_policy_test`, `reminders_engine_test`, backup roundtrip, tests arbre gestes/géométrie |
| Installé | **Non** en V4-04 (release vs debug) — **corrigé en C1** (`2.0.0+4107` debug) |
| Observé sur appareil | Non en V4-04 — voir C1 |
| Reçu utilisateur | En attente |

Tests déterministes couvrent : premier avis après intervalle, pas de rafale, Stock 0/reprise, désactivation non réactivée, acquisition, cascade action, objectif sans rappel, report, unicité, backup rappels.

Non démontré sur Motorola : livraison OS réelle, récurrence J7/J14 sans ouverture, permission runtime, reboot.

---

## 8. Réserves

1. Installation Motorola bloquée par incompatibilité de signature (**levée en C1** via APK debug).
2. Plugin 18.x au lieu de 23.x (contrainte outillage) — stratégie inexacte conservée.
3. Alignement matin N∉{1,7} via `periodicallyShowWithDuration` (**écart corrigé en C1**).
4. Récurrence multi-jours réelle non observée (délais calendaires) — inchangé ; voir C1.
5. Réserves ergonomiques V4-03 non rouvertes (mandat).

---

## 9. Verdict

### **RAPPELS TRANSVERSAUX RÉALISÉS SOUS RÉSERVES EXPLICITES**

Infrastructure commune, contrats actualisés, tests métier verts, APK compilé.  
Preuve appareil et réception utilisateur restent ouvertes.

**Arrêt.** Pas de V4-05 / V4-06 / V4-07. Pas de commit.
