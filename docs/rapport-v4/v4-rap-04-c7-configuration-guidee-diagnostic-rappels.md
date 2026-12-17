# V4-RAP-04-C7 — Configuration guidée et diagnostic des rappels

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c7` (mandat reçu : `V4-RAP-04-C7`)  
**Nature :** diagnostic des capacités + parcours guidé + essai non métier dans Paramètres  
**Base :** `v4-rap-04` tranche 6 (D5) ; C1–C6 ; `docs/v4-contrats-actions-rappels.md`  
**Livré :** `2.0.0+6189` · Motorola arm64 **`versionCode=14189`**  
**APK :** `dist/android/inventory-v4-rap-04-c7-configuration-guidee-diagnostic-2.0.0+6189-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Capacités diagnostiquées (*implémenté*)

Section **Paramètres → Rappels** enrichie. Chaque capacité affiche un état et un bénéfice fonctionnel.

| Capacité | Détection | États possibles |
|---|---|---|
| Notifications | `areNotificationsEnabled` | disponible / désactivé |
| Bannière native | importance canal `inventory_reminders_v3` | disponible / limité / désactivé / inconnu |
| Son | son du canal + DND | disponible / limité / désactivé / inconnu |
| Vibration | vibration du canal + DND | idem |
| Écran verrouillé | **non lisible** de façon fiable | **à vérifier** (guide manuel) |
| Bannière persistante | `canDrawOverlays` | disponible / désactivé |
| Arrière-plan | optimisation batterie (partiel) | disponible / limité / inconnu |
| Ne pas déranger | `interruptionFilter` | disponible / limité |
| Alerte système prolongée (FSI) | `canUseFullScreenIntent` | limité / désactivé / inconnu — **optionnelle**, non présentée comme nécessaire |

Avertissement UI : configuration favorable ≠ garantie de perception.

Actualisation automatique au retour des réglages (`AppLifecycleState.resumed`).

---

## 2. Parcours de configuration (*implémenté*)

Deep-links volontaires (aucune modification automatique Android) :

- Réglages notifications de l’app  
- Canal « Rappels » (son / vibration / importance)  
- Bannière persistante (SAW)  
- Batterie / arrière-plan  
- Ne pas déranger  
- Alerte système prolongée (si API 34+)  
- Guide manuel écran verrouillé  

FSI : libellé non technique (« alerte système prolongée ») ; texte clarifiant qu’elle est optionnelle et variable OEM, sans remplacer notifications / bannière persistante / cloche.

---

## 3. Rappel d’essai (*implémenté*)

| Propriété | Comportement |
|---|---|
| Identifiant | `settings-presentation-trial` (hors SQLite métier) |
| Présentation | Même canal, groupe, orchestrateur C6, actions Consulter / Reporter / Vu |
| Métier | Aucun bien / action / rappel / entrée cloche |
| Actions | Retirent l’essai (pas d’acquittement SQLite) ; Consulter ouvre Inventory |
| Retrait | Bouton « Retirer l’essai » ou action notif |

---

## 4. Mécanismes réutilisés

| Existant | Usage C7 |
|---|---|
| Section Paramètres C6 | Enrichie en diagnostic guidé |
| `ReminderContextSignals` / canal v3 | Lecture d’état |
| `ReminderAlarmController.showNotification` + orchestrateur | Essai représentatif |
| Deep-links overlay / FSI C6 | Conservés + étendus (notif, canal, DND, batterie) |

**Nouveau :** `ReminderDiagnostics.kt` · trial `startPresentationTrial` / `cancelPresentationTrial`.

**Non engagés :** programmation exacte, UsageStats, lab, auto-grant.

---

## 5. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `reminders_engine_test` | OK (18) |
| `ReminderAdaptivePresenterTest` | OK |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| Build arm64 `--build-number=14189` | **Compilé** |
| `adb_inventory.py install` | **Success** |
| Post-install | `versionCode=14189` · `lastUpdateTime=2026-12-16 19:46:48` |

### Observé / non observé

| Élément | Niveau |
|---|---|
| Installation + package | *observé* |
| Capacités via dumpsys permissions (SAW/FSI/notif) | *observé* (annexe) |
| UI Paramètres / essai shade | *non réceptionné* (focus `NotificationShade` ; pas d’injection UI) |

Annexes : `docs/rapport-v4/_v4-rap-04-c7/`.

---

## 6. Non-régressions

C2–C6 préservés : cloche, canal v3, actions natives, groupe, orchestrateur, sobriété (pas de watch sans attention). Essai hors cloche / SQLite métier.

---

## 7. Limitations Android restantes

- Lockscreen : vérification manuelle uniquement.  
- Perception réelle OEM non garantie.  
- Batterie / standby : détection partielle.  
- Exacte / inférence UsageStats : hors mandat.

---

## 8. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Diagnostic et configuration guidée livrés avec essai non métier. Qualification visuelle Paramètres / essai restante.

**Arrêt** — mandat suivant non engagé.
