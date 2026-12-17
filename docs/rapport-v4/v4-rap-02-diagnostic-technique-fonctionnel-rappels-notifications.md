# V4-RAP-02 — Diagnostic technique et fonctionnel du système actuel de rappels et notifications

**Date :** 15 décembre 2026  
**Identifiant :** `v4-rap-02` (mandat reçu : `V4-RAP-02`)  
**Nature :** diagnostic analytique — **aucune** modification de code, de données, de configuration Android ni de paramètres utilisateur  
**État examiné :** working tree Inventory au 15 décembre 2026 · `pubspec.yaml` `2.0.0+6174` · appareil Motorola `ZT322P23HJ` (Moto G24 Power) · package installé `io.github.cometom3.inventory` `versionCode=12174` / `versionName=2.0.0` · `firstInstallTime=2026-11-25` · `lastUpdateTime=2026-12-15 16:27:07`  
**Références :** référentiel opérationnel ; `docs/v4-contrats-actions-rappels.md` ; V4-01 ; V4-04 / C1 / C2 ; V4-05 / C5–C7 ; V4-12 / AUD-01 ; V4-RAP-01 / C1–C6 ; V4-REF-01 / REF-02 / REF-03  
**Statut :** rapport de diagnostic. Il ne constitue ni un mandat de réalisation, ni une décision produit, ni l’engagement de V4-RAP-03.

---

## Méthode, étendue et limites

| Zone | Contenu examiné |
|---|---|
| Contrats / rapports | Contrats Actions/rappels §4–5, §8–10.1 ; V4-01 ; V4-04-C2 ; V4-12 ; V4-RAP-01 et C1–C6 ; V4-12-AUD-01 |
| Domaine | `ReminderPolicy`, `reminder_models.dart`, `InventoryEngine` (CRUD, cloche, snooze, présentation OS) |
| Planification | `ReminderScheduler` ; Kotlin `ReminderAlarmController`, `ReminderAlarmReceiver`, `ReminderLifecycleReceiver`, `ReminderScheduleStore`, `ReminderMethodChannel` |
| Présentation | Cloche / bulle (`main_navigation_screen.dart`, `bell_reminders_sheet.dart`) ; fiche / trailing Actions ; panneau report |
| Plateforme | `AndroidManifest.xml` ; construction notification ; canal `inventory_reminders_v2` |
| Sauvegarde | Export/import rappels ; exclusion des alarmes OS ; `reconcileAll` au démarrage |
| Appareil | Diagnostics **lecture seule** ADB (permissions, canal, alarmes, DND, verrouillage, projection prefs) — **aucun** changement de paramètre, **aucune** capture, **aucune** injection métier, **aucune** autre application manipulée |

**Convention de lecture**

| Mention | Sens |
|---|---|
| **Établi** | Ancré dans le code, les contrats ou une observation appareil reproductible de ce mandat |
| **Hypothèse** | Compatible avec les faits ; non démontré dans ce mandat |
| **Inconnu** | Non observé / non déductible sans observation supplémentaire |
| **Orientation** | Possibilité d’évolution — pas une exigence ni une solution retenue |

**Limites :**

- Aucune observation visuelle d’une bannière heads-up ni d’un son/vibration au moment d’un tir réel pendant ce mandat.
- Aucune modification de données utilisateur ; la base SQLite n’a pas été exportée.
- Les paramètres globaux Android lus concernent uniquement leur effet sur Inventory ; aucune autre application n’a été ouverte ni reconfigurée.
- V4-RAP-03 n’est pas engagé.

---

## 1. Cartographie du système actuel

### 1.1 Chaîne de responsabilités

```text
Intention (Action + rappel configuré)
  → SQLite `reminders`                         ← vérité métier
  → ReminderPolicy (firstDue / nextDue / grille / J0–J2 / sticky)
  → ReminderScheduler (réconciliation Dart)
  → MethodChannel upsert / cancel
  → ReminderScheduleStore (SharedPreferences)  ← projection technique
  → AlarmManager.setAndAllowWhileIdle (inexact)
        ↓ tir
  ReminderAlarmReceiver
  → showNotification + avance grille + réarme  (sans Dart)
        ↓
  Présentation Android (canal, shade, éventuel heads-up)
  + Cloche / pastille / bulle (si l’utilisateur ouvre Inventory)
  + Navigation payload (tap notification → Actions)
```

| Couche | Composants | Responsabilité |
|---|---|---|
| Intention / configuration | Actions (balayage LTR, trailing `N`🔔, fiche, roulettes intervalle / heure) | Création, intervalle, heure souhaitée, activation / désactivation, report |
| Métier | `InventoryEngine` + table `reminders` | Persistance ; une alarme OS n’est jamais source de vérité |
| Contrat temporel | `ReminderPolicy` (Dart) / `ReminderPolicyClock` (Kotlin) | Matinées calendaires, snooze, grille, J0–J2, sticky |
| Planification OS | `ReminderScheduler` → `ReminderAlarmController` | Une alarme inexacte / rappel actif ; hors moteur métier |
| Récurrence hors app | `ReminderAlarmReceiver` | Affiche puis reprogramme sans Flutter |
| Continuité cycle de vie | `ReminderLifecycleReceiver` | Boot, fuseau, `TIME_SET`, `MY_PACKAGE_REPLACED` → réarme depuis la projection |
| Présentation OS | Canal `inventory_reminders_v2`, `NotificationCompat` | Titre = action ; corps = bien (V4-12) |
| Présentation interne | Cloche, pastille numérique, bulle J0–J2 | Consultation sans mutation métier |
| Sauvegarde | `.invbackup` schéma données ≥ 6 (heure ≥ 8) | Inclut rappels ; **exclut** AlarmManager ; restore ⇒ purge + `reconcileAll` |

### 1.2 Surfaces de configuration et de traitement

| Surface | Capacités | Mutation métier |
|---|---|---|
| Arbre Actions | Activer (LTR), cycle rapide intervalle, roulette 1–90 j | Oui |
| Fiche Action | Intervalle, heure souhaitée, désactivation / retrait | Oui |
| Panneau rappel / report | `snoozeReminder` (durée libre, défaut 1 j) | Oui |
| Notification Android | Tap → ouverture + navigation `reminder_id` | **Non** (consultation) |
| Bulle cloche | Liste J0–J2, édition intervalle explicite, navigation fiche | Consultation ; édition seulement si l’utilisateur valide |
| Dismiss shade / ignore notif | Aucun | **Non** — récurrence OS continue |

**Établi :** aucune action de notification (Report / Traiter / Ouvrir dédié) n’est déclarée dans `ReminderAlarmController.showNotification`. Le report n’existe que dans l’application.

### 1.3 États métier pertinents

| État | Effet |
|---|---|
| `enabled=false` | Annulation OS ; hors cloche |
| Report `snooze_until > now` | Pas de notification ; hors cloche ; reprise après report |
| Legacy `node_id` (Stock / À acheter) | Conservé en base ; **non planifiable**, non configurable (V4-05-C6) |
| Cible Action / bien inactive | Non schedulable |
| Après première échéance | Sticky `isBellRelevant` (libellé consultation Actions) **distinct** de la bulle J0–J2 |

---

## 2. Cycle de vie effectif (étapes 1 → 7)

| # | Étape | Mécanisme actuel | Preuve |
|---|---|---|---|
| 1 | Intention enregistrée | Action + rappel SQLite (`anchor_at`, `interval_days`, heure/minute, `enabled`) | Code + contrats |
| 2 | Rappel programmé | Upsert projection + `AlarmManagerCompat.setAndAllowWhileIdle` | Code + dumpsys alarm **observé** |
| 3 | Échéance atteinte | Alarme RTC_WAKEUP inexacte (fenêtre documentée jusqu’à ~1 h ; plus sous Doze) | Alarm `window=+1h` **observée** sur Motorola |
| 4 | Notification émise | `NotificationManagerCompat.notify` dans le receveur | Code ; contenu action/bien **établi** (V4-12) |
| 5 | Présentation perceptible | Dépend du canal, des réglages utilisateur, DND, OEM, contexte écran | Partiellement **observé** (canal HIGH) ; heads-up **non observé** ici |
| 6 | Prise de connaissance | Tap notif, shade, ou ouverture volontaire + cloche | Pas de preuve d’attention réelle dans ce mandat |
| 7 | Traitement / report | Dans l’app uniquement (fiche, panneau, trailing) | Code |

### Ruptures possibles entre étapes

| Transition | Rupture | Nature |
|---|---|---|
| 1 → 2 | Permission refusée / process *force-stopped* / échec upsert | OS ne livre pas ; métier intact |
| 2 → 3 | Doze / économie d’énergie / délai inexact | Livraison retardée ; grille métier inchangée |
| 3 → 4 | Absence d’entrée projection ; permission retirée | Pas d’émission |
| 4 → 5 | Importance abaissée, DND, écran verrouillé sans notifs, OEM sans heads-up | Émission sans interruption perceptible |
| 5 → 6 | Utilisateur n’ouvre pas le shade / ignore la bannière | Intention non reçue consciemment |
| 6 → 7 | Pas d’action depuis la notif ; report seulement in-app | Friction après prise de connaissance |
| Fenêtre J0–J2 → après | Disparition bulle / pastille sans « manqué » explicite | Récupération dépend d’une ouverture volontaire + sticky Actions |

**Établi :** fermer / ignorer la notification ne mute pas le métier et ne pose pas de report (contrat §4.5 point 6).  
**Établi :** la bulle n’est **pas** une preuve de livraison OS (contrat §10.1 ; C5).

---

## 3. Diagnostic technique Android

### 3.1 Ce qu’Inventory contrôle directement

| Élément | État actuel |
|---|---|
| Permissions déclarées | `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` |
| Demande runtime | `requestPermissionIfNeeded` au démarrage (`inventory_app.dart`) — dialogue système une fois ; pas de suivi UX durable dans Paramètres |
| Canal | `inventory_reminders_v2`, libellé « Rappels », `IMPORTANCE_HIGH` (4) ; legacy `inventory_reminders` supprimé à `ensureChannel` |
| Priorité notification | `PRIORITY_HIGH`, `CATEGORY_REMINDER`, `setAutoCancel(true)`, `setOnlyAlertOnce(true)` |
| Contenu | Titre = titre d’action ; corps = nom du bien (figé à l’upsert / réconciliation) |
| Planification | Une alarme inexacte allow-while-idle / rappel ; réarmement natif après tir |
| Boot / fuseau | `ReminderLifecycleReceiver` réarme depuis SharedPreferences |
| Exact alarm / exemption batterie | **Non** demandés (stratégie V4-01) |

### 3.2 Ce qu’Inventory peut détecter ou vérifier (capacités code actuelles)

| Capacité | Présente ? |
|---|---|
| Demander `POST_NOTIFICATIONS` | Oui |
| Lire si les notifications app sont encore autorisées après coup | **Non** exposé dans l’UI / le domaine |
| Lire l’importance effective du canal (utilisateur) | **Non** |
| Détecter DND / interruption filter | **Non** |
| Détecter optimisation batterie / standby bucket | **Non** |
| Lister les alarmes natives (debug) | Oui (`listScheduled`) — hors parcours utilisateur |
| Savoir si une notification a été vue / swipée | **Non** |

### 3.3 Ce qui dépend d’Android et de l’utilisateur

- Accorder / retirer `POST_NOTIFICATIONS`.
- Abaisser ou bloquer le canal « Rappels » (importance, son, vibration, pastille lanceur).
- Mode Ne pas déranger et règles automatiques (Sommeil, etc.).
- Affichage des notifications sur écran verrouillé (réglage global).
- Restrictions OEM d’arrière-plan (Motorola / DuraSpeed, etc.).
- Arrêt forcé de l’application (état *stopped* : plus d’alarmes / broadcasts tant que l’utilisateur ne relance pas).

### 3.4 Ce qui ne peut pas être garanti techniquement

- Instant exact de livraison (inexact + Doze).
- Apparition systématique d’une bannière heads-up.
- Perception humaine (regard, attention, silence téléphone).
- Survie des alarmes après *force-stop*.
- Contournement d’un refus utilisateur de notification ou d’un DND strict.
- Que la pastille cloche soit vue sans ouverture d’Inventory.

### 3.5 Résultats appareil (Motorola Moto G24 Power) — lecture seule

| Observation | Résultat | Niveau |
|---|---|---|
| Appareil | `moto g24 power` · Android **14** (SDK **34**) · manufacturer motorola · serial `ZT322P23HJ` | **Observé** |
| Package | `io.github.cometom3.inventory` · `versionCode=12174` · `stopped=false` | **Observé** |
| `POST_NOTIFICATIONS` | `granted=true` (`USER_SET`) | **Observé** |
| `RECEIVE_BOOT_COMPLETED` / `VIBRATE` | `granted=true` | **Observé** |
| App notification importance | `importance=DEFAULT` · `userSet=true` | **Observé** |
| Canal `inventory_reminders_v2` | `mImportance=4` (HIGH) · `mBypassDnd=false` · `mSound` = son système · `mVibrationEnabled=false` · `mShowBadge=true` · `mUserLockedFields=0` · non supprimé | **Observé** |
| Canal legacy | Absent de l’AppSettings Inventory (migration V4-12 effective) | **Observé** |
| DND | `zen_mode=0` · `mZenMode=ZEN_MODE_OFF` · `mInterruptionFilter=1` | **Observé** |
| Notifications écran verrouillé (global) | `lock_screen_show_notifications=0` · `lock_screen_allow_private_notifications=0` | **Observé** |
| Alarme Inventory | 1× `RTC_WAKEUP` `ACTION_FIRE` · `origWhen=2026-12-16 08:00:00` · `window=+1h0m0s0ms` | **Observé** |
| Projection prefs | 1 entrée : titre « Apprendre So Easy » / corps « Guitare » · `intervalDays=1` · `morningHour=8` · `nextFire=2026-12-16 08:00` · canal v2 | **Observé** |
| DeviceIdle au moment du dump | `mState=ACTIVE` (pas en Doze profond) | **Observé** |
| Whitelist batterie Inventory | Non listé dans le whitelist deviceidle examiné | **Observé** |
| Heads-up / son / vibration d’un tir | Non exercés dans ce mandat | **Inconnu** (ici) |
| Focus Inventory pendant dumps | Confirmé au premier plan pour la dernière requête `focus` uniquement | **Observé** |

**Lecture :** sur cet appareil, Inventory a les permissions et un canal HIGH intact. En revanche, l’affichage des notifications sur écran verrouillé est **globalement désactivé** — facteur système hors Inventory, mais directement destructeur de perceptibilité lorsque le téléphone est verrouillé. La vibration du canal est désactivée (`mVibrationEnabled=false`) ; le son système reste associé au canal.

---

## 4. Diagnostic fonctionnel — intention → connaissance

### 4.1 Réussite technique vs efficacité fonctionnelle

| Critère | Capacité actuelle |
|---|---|
| Enregistrer une intention de se souvenir | **Oui** (Action + rappel) |
| Programmer une échéance locale sans cloud | **Oui** |
| Émettre une notification à échéance (conditions OS favorables) | **Oui** (infrastructure présente ; qualification multi-jours / heads-up encore partielle historiquement) |
| Interrompre l’attention de façon fiable | **Non garanti** — dépend d’Android, OEM, DND, verrouillage, attention utilisateur |
| Faire découvrir un rappel **sans** ouverture volontaire d’Inventory | Seulement si l’étape 5 réussit ; sinon **échec fonctionnel** malgré succès technique possible |
| Récupérer un rappel manqué sans ouvrir l’app | **Non** |
| Récupérer un rappel manqué en ouvrant l’app | Partiel : bulle J0–J2 + sticky consultation Actions ; pas de file « manqués » ni compteur d’échecs OS |

### 4.2 Situations « émis mais non perceptible »

**Établies comme possibles par construction :**

1. Notification postée dans le shade uniquement (pas de heads-up) — utilisateur ne consulte pas le panneau.
2. Canal HIGH rétrogradé par l’utilisateur après création.
3. DND actif (`mBypassDnd=false` sur le canal Inventory).
4. Écran verrouillé avec notifications verrouillées désactivées (**observé** sur l’appareil de référence).
5. `setOnlyAlertOnce(true)` : un remplacement de la même notif n’alerte plus.
6. Livraison pendant que l’utilisateur ne regarde pas / téléphone en silencieux matériel.

**Hypothèse Motorola :** même avec HIGH, la bannière heads-up reste conditionnelle (réserve déjà documentée V4-12 / V4-RAP-01).

### 4.3 Situations « rappel manqué sans prise de connaissance »

| Scénario | Effet métier | Signal utilisateur |
|---|---|---|
| Notif émise, ignorée, shade nettoyé | Récurrence continue | Aucun tant que l’app n’est pas ouverte |
| Notif jamais émise (permission / force-stop) | Intention intacte | Aucun signal OS ; cloche seulement si J0–J2 à l’ouverture |
| Occurrence sortie de J0–J2 | Récurrence intacte | Plus de pastille/bulle ; reste le sticky « Pertinent · … » en Actions |
| Report volontaire | Silence jusqu’à `snooze_until` | Cohérent |
| Intervalle 1 j : case suivante le lendemain | Une seule notif courante ; pas de rafale | Conforme contrat ; peut masquer qu’une occurrence a été « ratée » |

**Établi (C5 + code) :** la disparition J3+ de la bulle n’efface ni l’Action ni le rappel ; elle retire seulement le signal transversal immédiat.

---

## 5. Écarts par rapport au besoin fondamental

> Inventory doit permettre de déléguer le soin de se souvenir d’une action, **sans** devoir consulter volontairement l’application pour découvrir qu’un rappel était arrivé à échéance. L’interruption d’attention est une fonction essentielle, dans le respect des autorisations et choix système.

| Écart | Importance | Commentaire |
|---|---|---|
| L’interruption perceptible n’est pas un invariant produit : elle est conditionnelle à Android / OEM / utilisateur | **Critique** | Le système réussit souvent l’émission ; il ne peut pas promettre la prise de connaissance |
| Sur l’appareil de référence, les notifications écran verrouillé sont globalement off | **Critique** (contexte appareil) | Facteur externe ; Inventory ne le détecte ni ne le signale aujourd’hui |
| Après émission ignorée, aucun filet qui **interrompt** à nouveau hors ouverture d’app (hors prochaine case de grille) | **Critique** | La délégation échoue silencieusement entre deux occurrences |
| Fenêtre cloche J0–J2 : au-delà, découverte d’un « manqué » exige une consultation Actions / sticky | **Critique** (fonctionnel) | Cohérent avec le contrat actuel de la bulle, mais en tension avec le besoin de non-consultation |
| Pas d’accompagnement durable si permission / canal / batterie dégradés | **Utile** | `requestPermission` au boot seulement ; pas d’écran de santé des rappels |
| Pas d’actions de traitement / report depuis la notification | **Utile** | Allonge le chemin 6 → 7 |
| Vibration canal désactivée sur l’install observée | **Utile** | Réduit un canal sensoriel ; son encore présent au niveau canal |
| Contenu OS déjà aligné action/bien (V4-12) | Acquis | Réduit l’écart de compréhension immédiate |
| Bulle / pastille / heure souhaitée / récurrence autonome | Acquis | Forts pour usage **in-app** ; ne remplacent pas l’interruption OS |
| Qualification heads-up multi-jours / reboot sous charge réelle | **Utile** (preuve) | Réserves historiques toujours ouvertes |
| Full-screen intent / alarme exacte / exemption batterie | **Facultatif** | Hors stratégie V4-01 ; coûts plateforme et magasin élevés |
| Historique d’occurrences manquées type productivité | **Facultatif** | Écarté par contrat cloche (§10.1) tant qu’une décision contraire n’existe pas |

---

## 6. Capacités d’évolution (sans décision)

Orientations seulement — **aucune** règle métier retenue.

| Objectif | Mécanismes / options techniques | Limites / dépendances |
|---|---|---|
| Perceptibilité | Maintenir HIGH ; vibration canal explicite ; revue `setOnlyAlertOnce` ; sons ; éventuellement importance MAX / catégorie alarme (coût UX et politiques magasin) | Utilisateur peut toujours rétrograder ; OEM heads-up non garanti |
| Compréhension immédiate | Déjà titre action + bien ; enrichir corps (notes, âge) ; BigText | Figé à l’upsert tant que la projection n’est pas rafraîchie |
| Interactions depuis la notif | `addAction` Report / Ouvrir fiche ; PendingIntent vers receveur | Exige contrat métier clair (report sans ouvrir l’UI ?) ; pas de Dart au tir |
| Récupération des manqués | Élargir fenêtre cloche ; signal « non consulté depuis échéance » ; notif sticky jusqu’à ouverture ; re-alerte J+1 | Tension avec sobriété cloche actuelle ; sticky OS peut irriter |
| Persistance des intentions non traitées | Déjà : Action + rappel survivent ; sticky consultation | Manque un signal **proactif** hors app |
| Détection restrictions | APIs `areNotificationsEnabled`, importance canal, `UsageStats`/standby, battery optimization intent | Détection ≠ correction ; OEM Motorola parfois opaque |
| Accompagnement configuration | Parcours Paramètres Inventory → deep-link réglages app / canal / batterie / écran verrouillé | Ne peut pas forcer ; doit rester honnête sur les limites |
| Fiabilité temporelle | Conserver inexact ; documenter tolérance ; tests reboot / force-stop / Doze sur Motorola | Exact alarm écarté volontairement ; force-stop irrémédiable sans relance |
| Preuves | Qualification ciblée heads-up / lockscreen / DND **avec** autorisation utilisateur | Hors ce mandat |

---

## 7. Causes établies, hypothèses, inconnues

### Établies

1. Architecture duale vérité métier (SQLite) / projection OS (prefs + AlarmManager) est en place et cohérente avec V4-04-C2.
2. Contenu notification = action + bien ; canal HIGH `inventory_reminders_v2`.
3. Consultation notification / cloche ≠ acquittement métier.
4. Sur Motorola de référence : permission notif accordée ; canal HIGH intact ; 1 alarme armée au 16 déc. 08:00 ±1 h ; DND off ; **notifications lockscreen globales désactivées** ; vibration canal off.
5. La cloche J0–J2 et le sticky Actions sont des filets **in-app**, pas des interrupteurs d’attention externes.
6. Inventory ne surveille pas durablement l’état des autorisations / restrictions après le dialogue initial.

### Hypothèses

1. Une part significative des « rappels non remarqués » vient de l’étape 4→5 (présentation) plutôt que d’un défaut de planification.
2. Le réglage lockscreen=0 de l’appareil de référence explique une classe concrète d’échecs matinaux (téléphone posé, écran verrouillé).
3. Sans heads-up effectif, le shade seul est insuffisant pour le besoin de délégation.

### Inconnues

1. Fréquence réelle des heads-up Inventory sur Moto G24 Power en usage quotidien.
2. Comportement exact sous DuraSpeed / économies Motorola non listées dans les dumps ciblés.
3. Proportion des rappels « manqués » due à force-stop vs inattention vs lockscreen.
4. Nombre actuel de rappels SQLite vs la seule entrée de projection (1) — non lu en base dans ce mandat (préservation données ; pas d’export).

**Note documentaire (non bloquante) :** le contrat §4.5 cite encore « 08:00 constante » alors que V4-RAP-01 a introduit l’heure souhaitée persistée — l’implémentation et la projection appareil utilisent bien `morningHour`/`morningMinute`. À harmoniser lors d’une mise à jour contractuelle ultérieure, hors mandat.

---

## 8. Décisions nécessitant une validation utilisateur

Avant toute conception V4-RAP-03, arbitrer notamment :

1. **Niveau d’interruption acceptable** : shade + son, heads-up, ou mécanismes plus agressifs (et leurs coûts plateforme).
2. **Politique des rappels manqués** : élargir la cloche, signal sticky OS, re-alerte, ou accepter J0–J2 + sticky Actions comme seul filet.
3. **Actions depuis la notification** : report / ouvrir / aucun (statut quo).
4. **Accompagnement Android** : deep-links et diagnostics in-app vs silence tant que l’OS autorise l’émission.
5. **Lockscreen / DND / batterie** : jusqu’où Inventory doit-il expliquer les réglages système sans les modifier ?
6. **Preuves Motorola souhaitées** pour clôturer les inconnues heads-up / reboot (avec protocole et autorisations explicites).

---

## 9. Éléments nécessaires à la conception de V4-RAP-03

V4-RAP-03 n’est **pas** engagé. Pour le préparer, ce diagnostic fournit :

1. Cartographie et cycle de vie 1→7 avec ruptures nommées.
2. Distinction nette contrôle Inventory / détection / choix utilisateur / non-garantissable.
3. Mesures appareil de référence (permission, canal, alarme, DND, lockscreen).
4. Classification des écarts (critique / utile / facultatif) ancrée sur le besoin de délégation.
5. Catalogue d’options d’évolution avec limites, sans solution imposée.
6. Liste d’arbitrages utilisateur ci-dessus.
7. Réserves de preuve encore ouvertes (heads-up, force-stop, multi-jours sous Doze).

Entrées utiles à conserver pour V4-RAP-03 : contrats §4–5 et §10.1 ; V4-01 ; ce rapport ; observations C5 sur J0–J2 vs sticky.

---

## 10. Verdict du diagnostic

### **DIAGNOSTIC ÉTABLI — ÉCART FONCTIONNEL CRITIQUE SUR LA DÉLÉGATION D’ATTENTION**

Le système actuel est **techniquement capable** d’enregistrer une intention, de programmer une échéance locale, d’émettre une notification et de maintenir une récurrence hors processus Flutter, avec une cloche interne solide pour la consultation volontaire.

Il **ne garantit pas** que l’utilisateur prenne connaissance d’un rappel à échéance **sans** ouvrir Inventory. L’efficacité fonctionnelle de la délégation dépend de conditions Android et d’attention que le produit ne maîtrise ni ne diagnostique durablement. Sur l’appareil de référence, un facteur critique externe est déjà mesuré : notifications d’écran verrouillé globalement désactivées.

**Niveaux de preuve de ce mandat :** code et contrats **analysés** ; diagnostics appareil **observés** (lecture seule) ; heads-up / perception réelle **non observés** ici.

**Arrêt.** Aucun développement, aucun changement de configuration, aucun engagement de V4-RAP-03.
