# V4-RAP-03 — Conception fonctionnelle et technique du système de rappels et notifications

**Date :** 15 décembre 2026  
**Identifiant :** `v4-rap-03` (mandat reçu : `V4-RAP-03` + complément bannière persistante / configuration guidée)  
**Nature :** conception analytique — **aucune** implémentation, prototype, modification de contrats normatifs, de données, de permissions, de canaux ni de paramètres Android  
**Base :** `v4-rap-02` ; `v4-rap-01` (+ C1–C6) ; `v4-12` ; `v4-01` ; `docs/v4-contrats-actions-rappels.md` ; référentiel opérationnel ; principes UX ; dépôt courant (`2.0.0+6174`, schéma Drift observé **24** dans l’arbre de travail)  
**Appareil de référence (RAP-02) :** Motorola Moto G24 Power · Android 14 · `io.github.cometom3.inventory` — permission notif accordée ; canal `inventory_reminders_v2` HIGH ; lockscreen notifs **globalement off** ; vibration canal **off**  
**Statut :** proposition de conception. Elle ne remplace pas les contrats tant qu’elle n’est pas validée. Elle n’engage **aucune** réalisation.

---

## Méthode et limites

| Zone | Usage |
|---|---|
| Diagnostic RAP-02 | Ruptures 1→7, mesures Motorola, écarts critique/utile |
| Code / contrats | `ReminderPolicy`, cloche J0–J2, `snoozeReminder`, `ReminderAlarmController`, sauvegarde |
| Android (doc officielle) | Alarmes inexactes / exactes ; canaux ; heads-up ; `setOngoing` ; `setFullScreenIntent` / `USE_FULL_SCREEN_INTENT` ; overlays `SYSTEM_ALERT_WINDOW` ; politiques Play (exact alarm, full-screen intent) |
| Complément | Bannière interactive persistante multi-apps ; parcours de configuration guidée |

**Hors portée :** développement ; adoption de la programmation exacte ; plein écran forcé ; relances hors grille de récurrence ; historique de productivité ; interactions hors Inventory.

**Convention :** **Retenu (conception)** = proposé pour validation ; **À arbitrer** = décision utilisateur encore requise ; **Non garanti** = limite plateforme.

---

## Synthèse des six décisions validées

| Id | Intention | Effet principal sur le système actuel |
|---|---|---|
| **D1** | Perceptibilité : heads-up, son, vibration, lockscreen | Renforcer l’émission et l’accompagnement ; ne pas forcer l’OS |
| **D2** | Récurrence inchangée ; **pas** de relance parce que non consulté | Séparer programmation / consultation ; chaque **nouvelle échéance** peut réalerter |
| **D3** | Cloche conserve les non consultés au-delà de J0–J2 | Remplacer la fenêtre d’âge par un état de prise de connaissance |
| **D4** | Actions notif : Consulter · Reporter · Vu | Pont natif ↔ métier ; dismiss ≠ « Vu » |
| **D5** | Paramètres : diagnostic, deep-links, notif d’essai | Santé des rappels sans auto-modification Android |
| **D6** | Étude alarmes exactes | Comparaison + recommandation ; **pas d’adoption** |

Le complément (bannière persistante + configuration guidée) s’intègre surtout à **D1**, **D4** et **D5**.

---

## 1. Distinctions d’état (socle transversal)

Trois axes **orthogonaux** (à formaliser dans les contrats après validation) :

| Axe | Signification | Ne signifie pas |
|---|---|---|
| **Programmation** | Prochaine case de grille / report / `enabled` | Que l’utilisateur a vu le rappel |
| **Présentation OS** | Notification émise / affichée / remplacée / annulée | Acquittement métier ni réalisation |
| **Prise de connaissance** | « Vu » explicite (notif ou cloche) | Action réalisée ; report ; désactivation |

| Événement | Programmation | Présentation OS | Prise de connaissance |
|---|---|---|---|
| Échéance grille atteinte + tir | Avance vers prochaine case (inchangé) | Émet / remplace notif | **Non** (reste non vu) |
| Balayage / ignore shade | Inchangée | Notif peut disparaître du shade | **Non** |
| **Vu** | Inchangée | Annule notif de ce rappel | **Oui** |
| **Reporter** | `snooze_until` + réarme | Annule notif | Sortie cloche tant que report actif (comme aujourd’hui) |
| **Consulter** | Inchangée | Selon navigation | **À arbitrer** (voir §4.4) |
| Nouvelle échéance ultérieure | Nouvelle alerte possible (D2) | Nouvelle présentation | Repasse **non vu** pour la nouvelle occurrence |

**Retenu :** ne jamais déduire « Vu » d’un dismiss, d’un timeout heads-up, ni de la seule ouverture froide d’Inventory.

---

## 2. D1 — Perceptibilité

### 2.1 Objectifs

Lors d’une échéance normale, dans les conditions Android favorables :

1. Bannière flottante (heads-up) si le canal et le contexte le permettent.  
2. Signal sonore.  
3. Vibration.  
4. Présentation sur écran verrouillé **si** l’utilisateur l’autorise au niveau système.

### 2.2 Contrôle Inventory / utilisateur / non garanti

| Comportement | Inventory | Utilisateur / OS | Non garanti |
|---|---|---|---|
| Importance canal HIGH | Création / migration de canal | Peut abaisser | Heads-up OEM |
| Son canal | Défaut à la création | Coupe / change | Silencieux matériel |
| Vibration canal | Activer motif à la création (aujourd’hui `mVibrationEnabled=false` **observé**) | Peut désactiver | OEM |
| `PRIORITY_HIGH` / `CATEGORY_REMINDER` | Oui | — | — |
| Lockscreen | Deep-link + explication (D5) | Réglage **global** (RAP-02 : off) | Inventory ne peut pas forcer |
| DND | Détection + deep-link | Mode / exceptions | `mBypassDnd=false` aujourd’hui |
| Plein écran forcé | **Exclu** (mandat) | — | — |

### 2.3 Conception technique proposée

1. **Conserver** `inventory_reminders_v2` tant que l’importance HIGH et le son restent effectifs.  
2. **Vibration :** si le canal existant a la vibration figée à off sans champs verrouillés utilisateur, tenter `enableVibration` / motif via API canal ; si Android refuse la mutation (canal figé), **nouvelle id de canal** du même type que V4-12 (`…_v3`) — uniquement en mandat de réalisation ultérieur, avec migration `ensureChannel`.  
3. **Émission :** au tir d’une **nouvelle** échéance, alerter une fois (son/vibration/heads-up selon OS) — voir D2.  
4. **Lockscreen / DND :** hors contrôle direct → parcours D5.  
5. **Pas** de `FLAG_INSISTENT` (relances sonores continues ≠ D2).

### 2.4 Dégradé explicite

Si permission notif refusée, canal LOW/NONE, DND strict, ou lockscreen off : Inventory **émet ou non** selon l’OS, mais la **cloche (D3)** et le **diagnostic (D5)** restent le filet de vérité ; le produit n’affirme pas une perceptibilité qu’il ne contrôle pas.

---

## 3. D2 — Récurrence sans relances supplémentaires

### 3.1 Règles

- Intervalle, heure souhaitée, `anchor_at`, report, désactivation : **préservés**.  
- **Interdit :** reprogrammer une notification « parce que non consulté ».  
- **Autorisé :** à chaque **nouvelle** case de grille (ou fin de report), une nouvelle alerte perceptible **si** Android le permet.  
- Consultation / non-consultation n’avance ni ne retarde la grille.

### 3.2 Émission et remplacement

État actuel : même `notificationId` stable ; `setOnlyAlertOnce(true)` ; si une notif du même id reste dans le shade, le remplacement peut **ne plus alerter**.

**Retenu (conception) :**

| Situation | Comportement |
|---|---|
| Premier tir d’une occurrence | `notify` avec alerte sensorielle une fois |
| Mises à jour non temporelles (rename action/bien, reconcile sans nouvelle échéance) | Remplacement **sans** nouvelle alerte (`onlyAlertOnce` / équivalent) |
| Nouvelle échéance (alarme grille) alors qu’une notif du même rappel est encore présente | **Réalerter une fois** : `cancel` puis `notify`, ou post d’occurrence avec alerte autorisée — sans second tir « de relance » hors grille |
| Utilisateur a fait **Vu** avant la prochaine échéance | Pas de notif tant que la prochaine case n’est pas atteinte |

La récurrence native (`ReminderAlarmReceiver` → avance → réarme) reste le cœur ; D2 ne change pas `ReminderPolicy`.

---

## 4. D3 — Cloche : conservation des non consultés

### 4.1 Remplacement de J0–J2

La fenêtre calendaire J0–J2 (V4-RAP-01-C3) **ne suffit plus** comme seul critère de membership.

**Retenu :** la cloche liste les rappels **effectivement dus** (dernière occurrence calculée ≤ now, hors report, enabled, cible admissible) **et non pris en connaissance** pour l’occurrence courante.

Ce n’est **pas** un historique d’occurrences ni un compteur de manqués OS.

### 4.2 État de prise de connaissance

Réutiliser la table `reminders` (éviter une table d’historique).

**Proposition de champs** (noms indicatifs — formalisation contrat ultérieure) :

| Champ | Rôle |
|---|---|
| `attention_occurrence_at` | Instant de la dernière occurrence pour laquelle une attention est due (typiquement `latestDueOccurrenceAt` au moment où elle devient ≤ now), nullable |
| `acknowledged_occurrence_at` | Instant d’occurrence pour laquelle l’utilisateur a confirmé « Vu » (ou équivalent), nullable |

**Règle d’appartenance cloche (pure, testable) :**

```text
eligible =
  enabled
  && effectivelySchedulable
  && (snooze_until == null || now >= snooze_until)
  && latestDueOccurrenceAt(...) != null
  && acknowledged_occurrence_at != latestDueOccurrenceAt
     (comparaison sur l’instant d’occurrence retenu)
```

Alternative équivalente : booléen dérivé `needsAttention` recalculé à chaque mutation / ouverture — la source de vérité reste les timestamps d’occurrence.

### 4.3 Transitions

| Événement | Effet cloche / pastille |
|---|---|
| Première (ou nouvelle) occurrence due | Entre / reste ; pastille compte +1 si nouveau |
| **Vu** (notif ou cloche) | Sort ; `acknowledged_occurrence_at` = occurrence courante |
| **Reporter** | Sort tant que report actif ; clear attention courante selon règle snooze actuelle |
| Désactivation / suppression rappel ou action | Sort ; cancel OS |
| Nouvelle échéance alors que précédent **Vu** | Repasse non vu ; entre à nouveau |
| Nouvelle échéance alors que précédent **non Vu** | **Une** entrée (pas de duplication) ; `occurrenceDue` / libellés mis à jour ; pastille inchangée (toujours 1 pour ce rappel) |
| Dismiss shade sans Vu | **Reste** en cloche |
| Redémarrage / restore | Recalcul depuis SQLite ; alarmes OS non sérialisées (inchangé) |

### 4.4 Présentation cloche

- **Préserver :** bulle ancrée, toggle, édition intervalle explicite, navigation fiche, absence de voile/×, regroupements utiles.  
- **Évolution libellés :** âge J0/J1/J2 peut rester un **indicateur textuel** pour les récents, mais **ne plus** être le critère d’éviction. Pour les plus anciens : libellé sobre du type « Échéance · … » / décompte vers prochain — sans file d’historique.  
- **Pastille :** nombre d’entrées cloche (= non consultés dus), comme C3 (compteur), plus la fenêtre J0–J2.  
- **Sticky `isBellRelevant` (consultation Actions) :** distinct ; peut rester pour le libellé fiche ; à harmoniser rédactionnellement pour éviter la confusion C5 (Pertinent ≠ cloche).

### 4.5 Persistance et sauvegarde

- Champs d’acquittement dans SQLite + export `.invbackup` (nouveau schéma données).  
- Imports anciens : `acknowledged_occurrence_at` absent ⇒ traiter comme non acquitté si `latestDue` existe (filet large, cohérent D3).  
- Projection SharedPreferences : peut porter un miroir `acknowledged` pour actions notif hors process ; **réconciliation** au cold start depuis SQLite.

### 4.6 Mécanismes réutilisés

`listBellReminders`, `BellReminderEntry`, pastille / timer `nextBellRelevanceTransitionAt` (à recalculer sur transitions d’acquittement + prochaines dues), `ReminderPolicy.latestDueOccurrenceAt` (garder ; retirer le filtre `isDrawerOccurrenceVisible` du membership, le conserver éventuellement pour l’étiquetage).

---

## 5. D4 — Interactions depuis les notifications

### 5.1 Trois commandes

| Commande | Effet | Mutation métier |
|---|---|---|
| **Consulter** | Ouvre Inventory et navigue vers l’action (mécanismes existants : payload `reminder_id`, reveal / fiche) | Navigation ; **pas** réalisation de l’action |
| **Reporter** | Applique `snoozeReminder` (durée : défaut produit 1 j, **ou** durée fixe depuis notif — §5.4) ; annule notif ; réarme OS | Oui (`snooze_until`) |
| **Vu** | Enregistre prise de connaissance de l’occurrence courante ; annule notif ; **ne** change pas grille / intervalle / enabled | Oui (acquittement seulement) |

Dismiss / ignore / timeout heads-up : **aucun** acquittement.

### 5.2 Exécution application fermée

Le tir et les actions notif s’exécutent dans le process natif (`BroadcastReceiver` / `PendingIntent`), **sans** Dart.

| Besoin | Stratégie retenue (conception) |
|---|---|
| Annuler la notif | Natif immédiat (`NotificationManager`) |
| Réarmer après report | Natif : même `ReminderPolicyClock` + `ReminderScheduleStore` (déjà capables de snooze) |
| Persister report / Vu dans SQLite | **File d’opérations pendantes** native (prefs JSON) **+** écriture SQLite native minimale **ou** application au prochain `reconcile` Flutter — **À arbitrer techniquement en réalisation** ; exigence : après « Reporter » / « Vu », l’état survit à un kill immédiat |
| Consulter | `Activity` + extra (chemin actuel) |

**Cohérence :** SQLite = vérité ; projection = planification ; file pendante = pont court. Au `reconcileAll` / resume : appliquer le pont, puis reconstruire les alarmes depuis SQLite.

**Risque :** double écriture native/Dart — imposer idempotence (ops horodatées par `reminderId` + type).

### 5.3 Acquittement et cloche

- **Vu** ⇒ sort de la cloche (D3).  
- **Reporter** ⇒ sort via règle snooze.  
- **Consulter** ⇒ **À arbitrer** :
  - **A (recommandé pour sobriété d’attention) :** Consulter n’acquitte pas ; l’utilisateur confirme **Vu** dans la notif, la cloche, ou un contrôle explicite sur la fiche.  
  - **B :** Consulter acquitte automatiquement (prise de connaissance = ouverture contextuelle).  
  - **C :** Consulter ouvre ; soft-prompt « Marquer comme vu ? ».

### 5.4 Report depuis la notif — modalités

| Option | Avantage | Inconvénient |
|---|---|---|
| Report 1 j fixe (défaut métier) | Simple, aligné `ReminderDefaults.initialSnoozeDays` | Moins flexible |
| Deep-link vers panneau durée | Réutilise UX existante | Exige ouverture app |
| Menu de durées dans l’action notif | Puissant | Complexité OEM / place UI |

**Recommandation conception :** action **Reporter** = report **1 jour** (règles `snoozeUntilFromDuration` existantes) ; personnalisation longue reste in-app. **À valider.**

### 5.5 Plusieurs rappels

Une notification (tag/id) **par rappel** — déjà le modèle. Pas de résumé unique obligatoire. Groupement Android optionnel plus tard (facultatif). Bannière persistante : voir §8.

---

## 6. D5 — Diagnostic et accompagnement Android

### 6.1 Emplacement

Section **Rappels** dans `SettingsScreen` (écran déjà présent : sauvegarde, aide, à propos) — pas de nouvelle grammaire d’interaction arborescente.

### 6.2 États vérifiables vs manuels

| Élément | Détectable par Inventory | Action UI |
|---|---|---|
| `POST_NOTIFICATIONS` / `areNotificationsEnabled` | Oui | Deep-link réglages app |
| Importance canal « Rappels » | Oui (`NotificationChannel`) | Deep-link canal |
| Son / vibration canal | Partiel (lecture canal) | Deep-link canal |
| `canScheduleExactAlarms` | Oui (si un jour déclaré) — hors adoption D6 | Info seulement |
| Optimisation batterie (ignore) | Partiel (`isIgnoringBatteryOptimizations`) | Deep-link ; **ne pas** forcer l’exemption |
| Standby bucket | Limité / OEM | Indication prudente |
| DND actif | Partiel (`currentInterruptionFilter`) | Expliquer ; deep-link DND |
| Lockscreen show notifications | **Souvent non** via API publique stable | **Vérification manuelle** guidée + notif d’essai écran verrouillé |
| Force-stop / OEM DuraSpeed | Non fiable | Texte d’aide Motorola |
| Alarmes armées (projection) | Oui (`listScheduled` / store) | Afficher prochaine échéance technique |

### 6.3 Notification d’essai

| Propriété | Règle |
|---|---|
| Création Action / rappel / entrée cloche | **Non** |
| Canal | Même canal Rappels (ou canal technique « Essai » HIGH — **À arbitrer** : même canal = test réaliste) |
| Contenu | Libellé explicite « Essai Inventory » |
| Actions Consulter/Reporter/Vu | Absentes ou no-op clairement non métier |
| Objectif | Évaluer heads-up / son / vibration / shade / lockscreen |
| Programmation native | Essai **immédiat** ; option séparée « Essai alarme dans ~1–2 min » (réutilise chemin `ReminderAlarmReceiver` / démo accélérée **sans** UUID métier) pour qualifier le pipeline AlarmManager |

Aucun réglage Android modifié automatiquement.

### 6.4 Configuration guidée (complément)

Parcours unique « Configurer les rappels » :

1. État synthétique (OK / attention / bloqué).  
2. Étapes actionnables : permission notif → importance canal → son/vibration → (optionnel) batterie → **consigne manuelle lockscreen** → DND.  
3. À chaque retour `resumed`, re-mesurer le détectable.  
4. Bouton **Notification d’essai** + checklist perceptibilité (l’utilisateur confirme ce qu’il a vu/entendu).  
5. Révocation ultérieure : au resume / avant upsert, si permission ou canal dégradé → pastille sobre dans Paramètres (et éventuellement hint discret une fois — sans spam).

Inventory configure directement : canal (à la création), demande `POST_NOTIFICATIONS`, contenu notif.  
Inventory demande / deep-link : permission notif, page app, page canal, batterie, alarmes exactes (si un jour), overlays (si un jour).  
Manuel : lockscreen global, exceptions DND, gestes OEM.

---

## 7. D6 — Programmation exacte (étude, sans adoption)

Sources : [Schedule alarms](https://developer.android.com/develop/background-work/services/alarms) ; [Exact alarms denied by default (Android 14)](https://developer.android.com/about/versions/14/changes/schedule-exact-alarms) ; politique Play `USE_EXACT_ALARM` / full-screen intent.

### 7.1 Comparaison

| Critère | Inexact actuel (`setAndAllowWhileIdle`) | Exact (`setExactAndAllowWhileIdle` / `setAlarmClock`) |
|---|---|---|
| Précision | Fenêtre typique jusqu’à ~1 h (observé `window=+1h` Motorola) ; plus sous Doze | Instant nominal ; `setAlarmClock` le plus prioritaire |
| Permissions | Aucune exacte | `SCHEDULE_EXACT_ALARM` (refusée par défaut API 33+ installs) ou `USE_EXACT_ALARM` (install-time, **restreint**) |
| Versions | minSdk 24 OK | Exact permission model API 31+ ; durci API 34 |
| Doze / batterie | Allow-while-idle avec quotas | Exact plus coûteux ; `setAlarmClock` sort des modes basse conso |
| Boot / fuseau | Déjà `ReminderLifecycleReceiver` | Même besoin de réarmement |
| Révocation | N/A | `canScheduleExactAlarms()` + broadcast d’état ; repli obligatoire |
| Distribution | Conforme stratégie V4-01 | `USE_EXACT_ALARM` : Play limite aux apps **alarme/timer** ou **calendrier** — Inventory **ne qualifie pas** clairement ; `SCHEDULE_EXACT_ALARM` : déclaration + consentement utilisateur |
| Adéquation produit | Heure **souhaitée**, pas réveil à la seconde | Sur-qualité vs contrat « tolérance » |

### 7.2 Options

| Option | Description | Verdict conception |
|---|---|---|
| **O1** | Rester inexact (statut quo stratégique) | **Recommandé** |
| **O2** | `SCHEDULE_EXACT_ALARM` optionnel + repli inexact | Possible plus tard si l’utilisateur exige la précision ; coût UX / support |
| **O3** | `USE_EXACT_ALARM` | **Non recommandé** — risque politique Play ; Inventory n’est pas une app alarme/calendrier |
| **O4** | `setAlarmClock` | Trop visible / disruptif ; hors sobriété |

### 7.3 Recommandation

**Ne pas adopter** la programmation exacte dans la trajectoire issue de V4-RAP-03. Conserver les alarmes inexactes allow-while-idle. Investir le budget de complexité dans **D1–D5** (perceptibilité, acquittement, actions notif, diagnostic) qui adressent l’écart fonctionnel critique de RAP-02 mieux qu’un gain de précision à la minute.

Fonctionnement dégradé si exacte était un jour tentée : `canScheduleExactAlarms() == false` ⇒ inexact sans perte de métier.

---

## 8. Complément — Bannière persistante multi-applications

### 8.1 Comportement cible

À chaque échéance normale : bannière interactive en haut d’écran, hors Inventory ; maintien au-delà du heads-up habituel ; continuité entre apps ; survie verrouillage/déverrouillage ; actions Consulter / Reporter / Vu ; disparition après traitement explicite ; **pas** de relances sonores/vibratoires répétées ; reste de l’écran utilisable ; multi-rappels sans empilement excessif.

### 8.2 Étude comparative des technologies

| Technologie | Persistance visuelle flottante | Actions | Lockscreen | Permissions / Play | Énergie | Multi-rappels | Fit Inventory |
|---|---|---|---|---|---|---|---|
| **Heads-up classique** (HIGH) | Courte (système) puis shade | Oui | Si réglages OK | Déjà en place | Faible | 1 notif / rappel | Base **nécessaire** ; insuffisante seule pour « maintenir la bannière » |
| **Notification ongoing / `NO_CLEAR`** | **Shade** persistant, pas la bannière flottante | Oui | Selon réglages | Standard | Faible | Empilement shade | **Filet** excellent jusqu’à Vu/Report |
| **`setFullScreenIntent` + `USE_FULL_SCREEN_INTENT`** | Doc API 33+ : HUN **persistant** jusqu’à dismiss/snooze/cancel **si** permission ; sinon ~60 s ; peut lancer UI plein écran | Oui (actions emphase) | Meilleur potentiel | Permission spéciale ; auto-grant Play surtout **alarme / appels** ; sinon consentement + déclaration ; mandat **interdit** l’ouverture forcée plein écran | Moyen | Sensible | **Candidat** pour HUN durable **sans** lancer d’Activity (intent non ouvrant) — à valider OEM/Motorola et politique distribution |
| **Overlay `TYPE_APPLICATION_OVERLAY`** | Oui, sur autres apps | UI custom | Partiel / fragile | `SYSTEM_ALERT_WINDOW` + souvent **service de premier plan** | Élevé | Contrôle total mais lourd | **Non retenu** comme primaire : coût, Play, batterie, éloigné de la sobriété |
| **Bubbles** | Autre paradigme | Limité | Non | Conversation-oriented | Moyen | Non adapté | Écarté |
| **Service FGS permanent** | Support overlay/notif | — | — | Types FGS restreints API 34+ | Élevé | — | Écarté hors besoin strict |

### 8.3 Comportements impossibles à garantir

- Heads-up flottant **infini** sans permission spéciale / coopération OEM.  
- Affichage lockscreen si l’utilisateur l’a globalement désactivé (cas Motorola RAP-02).  
- Contournement DND.  
- Persistance après *force-stop*.  
- Identité parfaite « bannière comme une app de rappel dédiée » sans se rapprocher d’une app alarme (tensions Play).

### 8.4 Recommandation technique argumentée

**Architecture en couches (dégradé explicite) :**

1. **Socle (toujours) :** notification HIGH + son + vibration (D1) + actions D4 + **ongoing jusqu’à traitement explicite** (Vu / Reporter / désactivation) — persistance dans le **panneau** et réapparition après déverrouillage via le shade, sans relance sensorielle (D2).  
2. **Amélioration heads-up initial :** émission à l’échéance avec alerte unique.  
3. **Persistance flottante (optionnelle, derrière consentement) :** tenter le chemin documenté `fullScreenIntent` **sans** lancer d’UI plein écran (PendingIntent inerte / non Activity), uniquement si `USE_FULL_SCREEN_INTENT` accordé — objectif : HUN prolongé. Si refusé ou inefficace sur Motorola → **dégradé transparent** : socle (1) + message D5 « bannière prolongée indisponible ».  
4. **Overlays :** non retenus pour V4.

**Multi-rappels :** une notif ongoing par rappel ; si N élevé, s’appuyer sur le shade (et la cloche) plutôt que N HUN simultanés — Android séquence déjà les heads-up. Pas de bannière unique agrégée (perte d’identité action/bien) en première intention.

**Cohérence D2 :** ongoing ≠ relance ; `FLAG_INSISTENT` exclu ; nouvelle échéance = une alerte puis silence jusqu’à la suivante.

---

## 9. Contrats fonctionnels cibles (après validation)

À intégrer dans `docs/v4-contrats-actions-rappels.md` **seulement après** validation de cette conception :

1. Remplacer membership cloche J0–J2 par **non consulté + dû** (D3).  
2. Définir **Vu** ≠ réalisation d’action ≠ report.  
3. Actions notification Consulter / Reporter / Vu (D4).  
4. Interdiction des relances hors grille (D2).  
5. Paramètres : santé rappels + essai non métier (D5).  
6. Stratégie présentation : socle ongoing + heads-up ; FSI optionnel ; pas d’overlay primaire.  
7. Alarmes : inexact conservé (D6).  
8. Harmoniser §4.5 « 08:00 constante » avec heure souhaitée (dette RAP-02).

---

## 10. Composants : conserver / prolonger / ajouter

| Composant | Attitude |
|---|---|
| `ReminderPolicy` / `ReminderPolicyClock` | Conserver ; ajouter prédicats cloche « needsAttention » |
| `InventoryEngine` (rappels, snooze) | Prolongement : acknowledge ; listBell sans filtre J0–J2 membership |
| `ReminderScheduler` / MethodChannel | Prolongement : ack, essai, lecture santé |
| `ReminderAlarmController` / Receiver | Prolongement : actions notif, alerte d’occurrence, ongoing, option FSI |
| `ReminderScheduleStore` | Prolongement : miroir ack / file pendante |
| Cloche UI | Préserver interaction ; changer règle de peuplement / libellés âge |
| `SettingsScreen` | Ajouter section Rappels (D5 + guidage) |
| Backup | Nouveau schéma données pour champs d’acquittement |
| Exact alarms | **Ne pas** ajouter |

---

## 11. Cycles de vie consolidés

```text
Échéance grille
  → alarme inexacte
  → show (alerte 1×) + ongoing + actions
  → avance + réarme prochaine case
  → marque occurrence « attention due » (métier / pont)

Utilisateur:
  Vu        → ack SQLite → cancel notif → sort cloche
  Reporter  → snooze métier + OS → cancel notif → hors cloche
  Consulter → navigation (ack selon arbitrage §5.3)
  Ignore    → notif peut quitter le shade ; cloche / ongoing selon politique ongoing

Prochaine échéance:
  → nouvelle alerte 1× (même sans « Vu » antérieur)  [D2]
  → entrée cloche réaffirmée / mise à jour  [D3]
```

---

## 12. Risques de régression

| Risque | Mitigation conception |
|---|---|
| Cloche trop peuplée (anciens non vus) | Une entrée / rappel ; pastille = effectif ; pas d’historique |
| Confusion sticky « Pertinent » vs cloche | Harmoniser libellés (héritage C5) |
| Pont natif / SQLite désynchronisé | File idempotente + reconcile au resume |
| Ongoing agressif | Annulation stricte sur Vu/Report ; pas d’INSISTent |
| FSI / Play | Option derrière consentement ; dégradé sans FSI ; pas d’auto-grant présumé |
| Migration canal vibration | Même discipline que V4-12 (nouvel id si gel) |
| Tests domaine J0–J2 | Remplacer assertions membership ; garder tests d’âge présentation si utiles |

---

## 13. Décisions complémentaires à valider

1. **Consulter acquitte-t-il ?** (A/B/C §5.3) — recommandation A.  
2. **Durée du Reporter notif :** 1 j fixe vs menu.  
3. **Ongoing jusqu’à Vu** même si l’utilisateur clear le shade manuellement (ré-poster ? **Non** recommandé — respect choix ; cloche suffit).  
4. **Activer le chemin FSI** (bannière flottante prolongée) ou se limiter au socle shade ongoing + heads-up initial.  
5. **Canal d’essai** = canal Rappels vs canal « Essai » dédié.  
6. **Exemption batterie :** mentionner seulement vs deep-link `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (coût Play / confiance).  
7. **Libellés cloche** pour occurrences anciennes (>2 j).

---

## 14. Découpage recommandé des futurs mandats (réalisation — non engagés)

| Mandat | Contenu | Dépendances |
|---|---|---|
| **V4-RAP-04** (ex.) | Contrats normatifs D1–D5 + champs ack + sauvegarde | Validation RAP-03 |
| **V4-RAP-04-C1** | D3 domaine + cloche + tests policy | Contrats |
| **V4-RAP-04-C2** | D1/D2 émission (vibration/canal, alerte d’occurrence, ongoing) | — |
| **V4-RAP-04-C3** | D4 actions notif + pont natif Reporter/Vu | C1+C2 |
| **V4-RAP-04-C4** | D5 Paramètres + essai + configuration guidée | C2 |
| **V4-RAP-04-C5** | Bannière prolongée optionnelle (FSI) + dégradé | Arbitrage §13.4 ; C3 |
| **Hors série** | Exact alarms | Non recommandé ; seulement si arbitrage contraire à D6 |

Aucun de ces mandats n’est lancé par le présent rapport.

---

## 15. Critères de qualification

### 15.1 Technique (tests / analyse)

- Policy : membership cloche needsAttention ; Vu ; report ; nouvelle échéance réouvre attention.  
- Backup round-trip champs ack.  
- Pas de schedule OS dans backup.  
- Idempotence file pendante.

### 15.2 Physique Motorola (après réalisation ; autorisation utilisateur)

| Scénario | Attendu |
|---|---|
| Échéance, DND off, notif on | Heads-up et/ou shade ; son ; vibration (si canal OK) |
| Lockscreen off (état actuel) | Dégradé documenté ; essai D5 le montre |
| Lockscreen on (après réglage manuel) | Présentation verrouillée si OS le permet |
| Ignore notif | Cloche conserve ; pas de « Vu » |
| Vu depuis notif (app tuée) | Notif disparaît ; cloche sans l’entrée ; grille intacte |
| Reporter depuis notif | Silence jusqu’au matin de report ; OS réarmé |
| Nouvelle échéance sans Vu | Nouvelle alerte 1× ; toujours 1 ligne cloche |
| Notif d’essai | Aucune Action/rappel/cloche métier |
| Reboot | Réarmement ; ack SQLite conservé |
| FSI refusé / absent | Socle ongoing + message D5 |

Pas de capture/vidéo dans les mandats analytiques ; les mandats de réalisation fixeront le protocole ADB §7.3.

---

## 16. Verdict de conception

### **CONCEPTION ÉTABLIE SOUS VALIDATIONS COMPLÉMENTAIRES — RÉALISATION NON ENGAGÉE**

V4-RAP-03 propose une trajectoire cohérente avec RAP-02 et les décisions D1–D6 :

- **Perceptibilité** renforcée dans le cadre Android (canal, son, vibration, heads-up) + accompagnement honnête des réglages non contrôlables (lockscreen, DND).  
- **Récurrence** préservée sans relances de non-consultation ; chaque nouvelle échéance peut réalerter.  
- **Cloche** centrée sur la **prise de connaissance**, au-delà de J0–J2, sans devenir un historique.  
- **Notifications** actionnables (Consulter / Reporter / Vu) avec pont natif ↔ métier.  
- **Paramètres** : diagnostic, deep-links, essai non métier, configuration guidée.  
- **Alarmes exactes :** étudiées et **non retenues** pour l’adoption.  
- **Bannière persistante :** socle notification ongoing + heads-up ; persistance flottante via FSI **optionnelle et consentie** ; overlays écartés ; dégradés explicites.

Les arbitrages §13 restent nécessaires avant figeage contractuel et avant tout mandat de réalisation.

**Arrêt.** Aucun développement, aucun changement de configuration, aucun engagement de réalisation.
