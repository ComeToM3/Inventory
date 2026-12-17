# V4-RAP-04-C6 — Présentation contextuelle adaptative des rappels

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c6` (mandat reçu : `V4-RAP-04-C6`)  
**Nature :** orchestrateur contextuel + bannière flottante conditionnelle dans Inventory  
**Base :** `v4-rap-04` ; C1–C5 ; lab R01/R02 (portage, non prolongé) ; `docs/v4-contrats-actions-rappels.md` §4.10–§4.11  
**Livré :** `2.0.0+6188` · Motorola arm64 **`versionCode=14188`**  
**APK :** `dist/android/inventory-v4-rap-04-c6-presentation-contextuelle-2.0.0+6188-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`

---

## 1. Comportements effectivement réalisés (*implémenté*)

| Contexte | Mécanisme retenu | Effet |
|---|---|---|
| Échéance (écran allumé / interactif) | Notif HIGH + sensoriel 1× · FSI hint si autorisé | Bannière / heads-up selon OEM |
| Écran éteint à l’échéance | Sensoriel canal (son/vibration) · pas d’overlay | Shade au réveil |
| Verrouillé | Notif native lockscreen si réglage OS | Pas d’overlay |
| Déverrouillage / SCREEN_ON | Refresh **silencieux** · restore shade si effacé · overlay si SAW | Pas de second bip |
| Changement d’app | Overlay maintenu si SAW + attention | Inventory FG → overlay masqué (cloche) |
| Multi-rappels | Groupe C5 + **une** bannière overlay listant l’ensemble | Pas d’accumulation de surfaces flottantes |
| Ouverture Inventory | Overlay retiré · cloche / parcours inchangés | Continuité métier |

**Invariant :** présentation favorable ≠ prise de connaissance. Clear shade ≠ Vu. Pas de boucle immédiate après clear ; restitution silencieuse au changement de contexte admissible.

---

## 2. Mécanismes retenus et réutilisés

| Composant | Rôle |
|---|---|
| `ReminderAdaptivePresenter` | Décision pure (écran / verrou / interactif) — portage lab sans modes force |
| `ReminderContextSignals` | Snapshot Power/Keyguard/notif/DND/SAW/FSI |
| `ReminderPresentationOrchestrator` | Sync surfaces · membership attention · sobriété |
| `ReminderOverlayBanner` | `TYPE_APPLICATION_OVERLAY` unique en haut d’écran |
| `ReminderContextWatch` | `SCREEN_ON` / `OFF` / `USER_PRESENT` **runtime**, seulement si attention |
| Notifs C3–C5 + actions C4 | Filet process-mort · groupe · Consulter/Reporter/Vu |
| Paramètres Inventory | Activation volontaire SAW / FSI (pas la config guidée D5 complète) |

**Non engagés :** UsageStats, surveillance d’apps, programmation exacte, config guidée complète, lab.

---

## 3. Conditions de présentation et restitution

- Membership native = entrées schedule avec `attentionOccurrenceEpochMillis` (posé à l’échéance / restore silencieux ; retiré au Vu / Reporter).
- Overlay seulement si : attention non vide · interactif · `canDrawOverlays` · Inventory **pas** au premier plan.
- FSI hint seulement à `PresentationTrigger.DUE` si capacité.
- Transitions de contexte : `alertSensory = false` toujours.
- Après clear shade : pas de re-post immédiat ; restore silencieux au `CONTEXT_CHANGE` si membership toujours active.

---

## 4. Autorisations et dégradé

| Capacité | Déclaration | Sur appareil (post-install) | Dégradé |
|---|---|---|---|
| Notifications | `POST_NOTIFICATIONS` | **granted=true** | Cloche |
| Overlay (bannière) | `SYSTEM_ALERT_WINDOW` | **granted=false** | Groupe + ongoing + cloche |
| FSI hint | `USE_FULL_SCREEN_INTENT` | **granted=true** | Heads-up / shade |

Activation volontaire : Paramètres → « Rappels à l’écran » → deep-links réglages système. Aucun contournement.

---

## 5. Sobriété énergétique

- Pas de perception / watch sans attention pending.
- `ReminderContextWatch` désinscrit quand l’ensemble est vide.
- Pas de polling, pas de UsageStats, pas de service permanent.
- Overlay détaché à l’écran éteint et dans Inventory.

---

## 6. Vérifications

### Automatisées (*testé*)

| Suite | Résultat |
|---|---|
| `reminders_engine_test` | OK (18) |
| `ReminderAdaptivePresenterTest` (JVM) | OK (BUILD SUCCESSFUL) |

### Build / installation (*compilé* / *installé*)

| Étape | Preuve |
|---|---|
| Build arm64 debug `--build-number=14188` | **Compilé** |
| `adb_inventory.py install` | **Success** |
| Post-install | `versionCode=14188` · `lastUpdateTime=2026-12-16 19:40:55` |

### Observé (*observé*)

| Observation | Niveau |
|---|---|
| Permissions APK + package (SAW/FSI/notif) | *observé* dumpsys |
| SAW non accordé → bannière absente (dégradé attendu) | *observé* `granted=false` |
| Groupe `inventory_attention` toujours présent | *observé* dumpsys notification |
| Focus post-install | `NotificationShade` (utilisateur) — cold-start Inventory non re-qualifié visuellement |

### Non observé / conditionnel (*non réceptionné*)

- Bannière overlay réelle après grant SAW.
- FSI heads-up prolongé OEM à l’échéance.
- Unlock sans second bip (parcours physique utilisateur).
- Maintien overlay pendant navigation multi-apps.

Annexes : `docs/rapport-v4/_v4-rap-04-c6/`.

---

## 7. Non-régressions visées

- C2 cloche / acquittement / report minutes.
- C3 canal v3 · ongoing · sensoriel à l’échéance seulement.
- C4 interventions + file durable.
- C5 groupe + summary · actions par enfant.

---

## 8. Limitations Android restantes

- Overlay dépend du consentement SAW (actuellement refusé sur l’appareil de qualification).
- FSI / heads-up / lockscreen : comportement OEM non garanti.
- Watch écran = process vivant ; process mort → filet notifications + cloche.
- Config guidée diagnostic complète = tranche suivante (non engagée).

---

## 9. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE VÉRIFIÉ — EN ATTENTE DE RÉCEPTION UTILISATEUR**

Présentation contextuelle branchée dans Inventory avec filet notif/groupe et bannière conditionnelle. Sur l’appareil courant, la bannière reste en dégradé tant que SAW n’est pas accordé volontairement. Qualification physique (overlay, unlock, multi-apps) restante.

**Arrêt** — mandat suivant non engagé.
