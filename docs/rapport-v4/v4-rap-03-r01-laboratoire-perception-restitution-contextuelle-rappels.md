# V4-RAP-03-R01 — Laboratoire de perception et de restitution contextuelle des rappels

**Date :** 15 décembre 2026  
**Identifiant :** `v4-rap-03-r01` (mandat reçu : `V4-RAP-03-R01` + complément perception sobre)  
**Nature :** laboratoire expérimental isolé + rapport — **aucune** intégration Inventory, **aucun** changement de contrats normatifs, **aucun** engagement V4-RAP-04  
**Base :** `v4-rap-02` ; `v4-rap-03` (D1–D6) ; `v4-rap-03-c1` (Q1–Q8) ; référentiel opérationnel  
**Environnement lab :** package `io.github.cometom3.inventorylab.rap03r01` · sources `lab/rap-03-r01/` · APK debug distinct  
**Preuves émulateur :** Pixel / `sdk_gphone64_x86_64` · `emulator-5554` · traces `lab/rap-03-r01/results/` et annexes `_v4-rap-03-r01/`  
**Motorola :** APK préparé ; **installation et réglages non exécutés** (autorisation préalable requise)  
**Inventory produit :** non modifié par ce mandat (package `io.github.cometom3.inventory` non ciblé)

---

## Méthode et limites

| Zone | Usage |
|---|---|
| Conception C1 | Scénarios Q1–Q8, orchestration, transitions silencieuses |
| Lab Kotlin isolé | `AdaptivePresenter`, signaux, surfaces notif, UsageStats borné |
| Émulateur | Reproductibilité des API / dumpsys / AlarmManager / broadcasts |
| Motorola | Protocole §8 uniquement — non exécuté |

**Interdits respectés :** pas de surveillance d’autres applications (identité / contenu / historique) ; pas de profilage d’habitudes ; pas de détournement MessagingStyle ; pas de modification de l’échéance utilisateur ; pas d’activité de perception sans intention en attente.

**Convention de preuve :** **Documenté** (API/politique) · **Démontré** (lab/tests/émulateur) · **Hypothétique** (non prouvé ici) · **À qualifier physiquement** (Motorola).

---

## 1. Laboratoire livré

| Élément | Détail |
|---|---|
| Projet | `lab/rap-03-r01/` (Gradle Android indépendant) |
| Package debug | `io.github.cometom3.inventorylab.rap03r01.debug` |
| Persistance | SharedPreferences `lab_rap03r01` — intentions synthétiques |
| Canal | `lab_rap03r01_reminders` · IMPORTANCE_HIGH · vibration pattern lab |
| Groupe | `lab_rap03r01_attention` + summary + actions Vu / Reporter / Consulter |
| Logique | `AdaptivePresenter` (JVM, sans Android) + tests unitaires |
| Perception | `ContextSignals` (instantané) · receivers runtime SCREEN_* · `UsageContextProbe` (transitions grossières) |
| APK | construit `app/build/outputs/apk/debug/app-debug.apk` (copie locale hors git `/dist/`) |

**Tests unitaires :** `./gradlew testDebugUnitTest` — **BUILD SUCCESSFUL** (`results/unit-tests.txt`).

---

## 2. Recensement — capacités de restitution

| Mécanisme | Rôle recherché (C1) | Statut lab | Pertinence Inventory |
|---|---|---|---|
| Notification HIGH + son/vibration canal | Alerte sensorielle à l’échéance | **Démontré** (posts + canal dumpsys) | **Retenu** socle |
| `setOngoing` + `setOnlyAlertOnce` | Continuité sans relance sensorielle | **Démontré** (plan `alert=false` sur CONTEXT_CHANGE ; flags ongoing) | **Retenu** |
| Groupe natif + summary | Ensemble multi-intentions | **Démontré** (Lab A/B/C + summary id 9001) | **Retenu** |
| Actions Vu / Reporter / Consulter | Prise de connaissance explicite | **Implémenté** lab (receiver) ; parcours UI physique **À qualifier** | **Retenu** (D4) |
| Heads-up (HUN) | Flottant bref interactif | **Documenté** ; durée OEM **À qualifier** Motorola | Socle / dégradé |
| `setFullScreenIntent` (+ `USE_FULL_SCREEN_INTENT`) | Candidat flottant prolongé | Capacité `canUseFullScreenIntent=true` **Démontrée** émulateur ; UX FSI **non** validée physiquement | **Prometteur — à qualifier** |
| Overlay `SYSTEM_ALERT_WINDOW` | Alternative flottante multi-apps | `canDrawOverlays=true` **Démontré** émulateur ; overlay UI custom **non** expérimenté | **Secondaire — à qualifier** si FSI insuffisant |
| Activity forcée plein écran | Contournement | **Écarté** (hors usage autorisé / intention C1) | Non |
| MessagingStyle conversationnel | Contournement | **Écarté** | Non |

---

## 3. Recensement — signaux contextuels

| Signal | API / source | Process mort | Fiabilité lab | Coût | Observation vs inférence |
|---|---|---|---|---|---|
| Échéance | `AlarmManager` → `LabAlarmReceiver` | **Oui** (réveil) | **Démontré** cold start + schedule | Faible (événementiel) | Certain (tir) |
| Interactif | `PowerManager.isInteractive()` | Au réveil alarme : oui | **Démontré** | Négligeable | Certain |
| Keyguard | `KeyguardManager.isKeyguardLocked()` | Au réveil : oui | **Démontré** (mapping unit + snapshot) | Négligeable | Certain |
| SCREEN_ON/OFF / USER_PRESENT | `registerReceiver` runtime | **Non** (process vivant requis) | **Démontré** si armé + pending | Faible si conditionné | Certain (événement) |
| Notifs / filtre interruption / ringer | `NotificationManager` / `AudioManager` | À la demande | **Démontré** snapshot | Négligeable | Certain |
| Exact alarm autorisée | `AlarmManager.canScheduleExactAlarms()` | À la demande | **Démontré** (`false` sur émulateur → repli) | — | Certain |
| FSI / overlay / ignore battery | APIs Settings / NM / PM | À la demande | **Démontré** snapshot | — | Certain |
| UsageStats SCREEN_*/KEYGUARD_* | `UsageStatsManager.queryEvents` | Consultation ponctuelle si accès | **Démontré** (9 transitions ; identités apps non retenues) | Moyen si abus ; sobre si ponctuel | Certain sur types d’événements ; **pas** d’intention utilisateur |
| Package au premier plan / historique apps | UsageEvents autres types | — | **Non expérimenté volontairement** | — | **Écarté** |

### Perception sobre (complément)

Comparaison des approches :

| Approche | Résultat lab | Recommandation |
|---|---|---|
| Réaction aux événements système | SCREEN_* / USER_PRESENT → refresh **silencieux** tant que process vivant et pending | **Retenir** pour continuité runtime |
| Consultation ponctuelle | Snapshot Power/Keyguard/NM au tir alarme et au refresh | **Retenir** (cœur) |
| Interrogation périodique | Non imposée ; non nécessaire si alarme + notif persistante | **Ne pas imposer** avant besoin démontré |
| Combinaison événementielle + ponctuelle | Armement runtime **seulement** s’il existe des intentions non acquittées | **Retenir** |
| UsageStats | Accès Settings ; utile pour transitions passées si process a manqué un event | **Optionnel** ; pas de polling imposé ; pas de conservation d’identité d’apps |

**Invariant :** sans rappel en attente de prise de connaissance, pas d’armement de perception runtime ni de sondage UsageStats.

---

## 4. Logique adaptative expérimentale

Entrées : intentions non acquittées · `PhoneContext` · capacités · `PresentationTrigger`.

Règles vérifiées (unit + émulateur) :

1. **DUE** : seule source d’`alertSensory` (si notifs OK et DND non suppressif).
2. **CONTEXT_CHANGE / SURFACE_LOST** : `alertSensory=false` toujours.
3. **SCREEN_OFF** : surface `SENSORY_ONLY` (pas d’UI visible attendue).
4. **LOCKED** : `LOCKSCREEN_OR_SHADE` si notifs.
5. **INTERACTIVE** : `FLOATING_UNIFIED` ; préférence FSI puis overlay puis HUN+groupe.
6. **Aucun pending** : `NONE` / clear.

**Preuve émulateur (extrait `experiment.log`) :**

- `present trigger=DUE ctx=INTERACTIVE alert=true interactive_fsi_candidate`
- `present trigger=CONTEXT_CHANGE … alert=false` (y compris après SCREEN_OFF / SCREEN_ON / USER_PRESENT)
- `alarm_due` après `force-stop` (receiver froid)
- `schedule inexact` puis `alarm_due` ; exact demandé → `fallback_inexact` car `canScheduleExactAlarms=false`

---

## 5. Scénarios Q1–Q8 — bilan

| ID | Attendu C1 | Résultat R01 | Niveau |
|---|---|---|---|
| **Q1** Échéance écran éteint | Son/vibration | Receiver + plan SCREEN_OFF unitaires OK ; event SCREEN_OFF **Démontré** ; perception sensorielle humaine et OEM **À qualifier** Motorola | Partiel émulateur |
| **Q2** Verrouillé + lockscreen ON | Notif lockscreen | Mapping LOCKED + posts notif **Démontrés** ; visibilité lockscreen OEM **À qualifier** | Partiel |
| **Q3** Lockscreen OFF | Dégradé shade | Non forcé sur émulateur (état RAP-02 Motorola) | **À qualifier** Motorola |
| **Q4** Unlock sans nouveau bip | Refresh silencieux | **Démontré** : USER_PRESENT / SCREEN_ON → `alert=false` + `onlyAlertOnce` | Fort (logique) ; confirmation auditive Motorola restante |
| **Q5** HUN/FSI autre app | Maintien / durée | Capacité FSI **Démontrée** ; maintien multi-apps / durée HUN **À qualifier** | Hypothétique UX |
| **Q6** Groupe N=2–3 | Summary + actions | **Démontré** Lab A/B/C + summary dumpsys | Fort |
| **Q7** Overlay | Maintien / lock / batterie | Permission présente ; UI overlay **non** construite dans ce lab | Restant |
| **Q8** Inexact vs exact | Écart démarrage | Inexact **Démontré** ; exact **repli** sans permission ; comparaison précise Motorola **À qualifier** si exact accordé | Partiel |

---

## 6. Combinaisons prometteuses (pas une techno unique)

| Rang | Combinaison | Pourquoi |
|---|---|---|
| **1** | Alarme (inexact + repli) + notif HIGH ongoing groupée + `onlyAlertOnce` + snapshot contexte au tir | Continuity process-mort ; alerte 1× à l’échéance ; socle D1/D2 |
| **2** | + receivers runtime SCREEN_*/USER_PRESENT **armés seulement si pending** | Transitions silencieuses tant que process vivant |
| **3** | + FSI hint si `canUseFullScreenIntent` | Candidat flottant interactif sans Activity métier forcée |
| **4** | + UsageStats **ponctuel** (transitions grossières) si accès et pending | Rattrapage d’occasions manquées sans profilage apps |
| **5** | Overlay | Seulement si (3) insuffisant après qualification physique |

**Écartés pour Inventory :** surveillance apps ; polling permanent ; FGS « fake call » ; MessagingStyle abusif ; exacte obligatoire.

---

## 7. Recommandation de conception (fondée sur R01)

1. **Socle de restitution** = notifications système persistantes (groupe, ongoing, actions D4), pas un process Inventory permanent.
2. **Orchestrateur** (conception C1 confirmée expérimentalement) : au tir d’échéance, snapshot Power/Keyguard/capacités → plan adaptatif ; alerte sensorielle **uniquement** sur trigger d’échéance.
3. **Continuité** : mises à jour silencieuses sur occasions (unlock, screen on) si process vivant ; sinon la notif ongoing porte l’intention jusqu’à intervention.
4. **Flottant unifié** : traiter FSI comme candidat principal à qualifier sur Motorola ; overlay en secours expérimentable séparément.
5. **Perception sobre** : événementiel conditionné aux pending + consultation ponctuelle ; UsageStats optionnel et borné ; pas de fréquence imposée.
6. **Exacte** : conserver la posture D6 — utile pour démarrage de cycle, avec repli inexact ; ne pas en faire un prérequis de présentation.
7. **Ne pas** figer les contrats de présentation contextuelle ni ouvrir V4-RAP-04 avant qualification physique Q1–Q5/Q7 pertinentes.

---

## 8. Protocole de qualification physique (Motorola)

**Préalable obligatoire :** autorisation explicite pour (a) installer l’APK lab, (b) accorder/retirer permissions, (c) modifier réglages (lockscreen notifs, exact alarm, usage access, overlay, batterie).

| Étape | Action | Preuve |
|---|---|---|
| P0 | `adb devices -l` ; confirmer appareil ; **ne pas** toucher Inventory sauf lecture focus si nécessaire | Serial |
| P1 | Installer uniquement `inventorylab.rap03r01` ; grant `POST_NOTIFICATIONS` | `pm path` |
| P2 | Canal HIGH + vibration ; tester DUE écran allumé | Observation + dumpsys |
| P3 | Q1 : écran éteint à l’échéance (alarme lab) | Perception son/vibreur |
| P4 | Q2/Q3 : lockscreen ON puis OFF (réglage système) | Photo/observation autorisée seulement si demandée |
| P5 | Q4 : unlock après alerte | Confirmer **absence** de second bip |
| P6 | Q5 : autre app au premier plan + FSI on/off | Durée / maintien |
| P7 | Q6 : 3 intentions | Groupe / actions |
| P8 | Q7 : overlay on/off (si P6 insuffisant) | Maintien / retrait au lock |
| P9 | Q8 : exacte accordée vs refusée | Horodatage tir vs échéance |
| P10 | Usage access on/off ; vérifier qu’aucune identité d’app n’est loguée | `experiment.log` |
| P11 | Désinstaller le lab ; restaurer réglages modifiés | État final |

Garantir le périmètre ADB Inventory pour le **produit** ; le lab est un package distinct — ne pas utiliser le lab comme prétexte pour injecter dans d’autres apps.

---

## 9. Fichiers et annexes

| Chemin | Rôle |
|---|---|
| `lab/rap-03-r01/` | Sources lab |
| `lab/rap-03-r01/results/` | Traces brutes émulateur |
| `docs/rapport-v4/_v4-rap-03-r01/` | Annexes sélectionnées |
| `docs/rapport-v4/v4-rap-03-r01-laboratoire-perception-restitution-contextuelle-rappels.md` | Ce rapport |

---

## 10. Verdict expérimental

### **LABORATOIRE LIVRÉ — SOCLE NOTIFICATION + LOGIQUE ADAPTATIVE DÉMONTRÉS SUR ÉMULATEUR — CANDIDATS FSI/OVERLAY ET Q1–Q8 PHYSIQUES EN ATTENTE — INTÉGRATION NON ENGAGÉE**

Le lab isolé montre qu’une combinaison **alarme + notifications groupées ongoing + alerte sensorielle réservée à l’échéance + refresh silencieux sur transitions d’écran** satisfait le cœur comportemental de C1 sans surveillance d’applications. UsageStats peut enrichir une perception **ponctuelle et bornée**, conditionnée aux intentions en attente. FSI et overlay restent des candidats de surface flottante à trancher sur Motorola. Aucune intégration Inventory, aucun contrat normatif modifié, V4-RAP-04 non engagé.

**Arrêt** après livraison du laboratoire et du présent rapport.
