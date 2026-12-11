# V4-12-AUD-01 — Qualification fonctionnelle et ergonomique du système de rappels

**Date :** 11 décembre 2026  
**Identifiant :** `v4-12-aud-01`  
**Nature :** audit analytique et documentaire — **aucune modification** du code, des données, des configurations ni des présentations  
**État du dépôt examiné :** working tree au **11 décembre 2026** · `pubspec.yaml` `2.0.0+6138` · schéma SQLite **22** · sauvegarde format **2** / données **7** · HEAD publié `7158dbd` (écart V4-REF-01 : livraisons post-V4-07 présentes dans l’arbre, non toutes publiées)  
**Références :** V4-REF-01 ; `docs/v4-contrats-actions-rappels.md` ; V4-01 ; V4-02 ; V4-04 / C1 / C2 ; V4-05 / C5 / C6 ; consolidation §9 (`consololidation.md`) ; audit V5 §3.8–3.9 ; référentiel d’ingénierie

**Statut :** rapport de qualification. Il ne constitue ni un mandat de réalisation, ni une décision produit.

---

## Méthode, étendue et limites

| Zone | Contenu examiné |
|---|---|
| Contrats / rapports | `v4-contrats-actions-rappels.md` §4–5, §10.1 ; V4-01 ; V4-04-C2 ; V4-05 (cloche) ; V4-05-C6 ; consolidation §8–9 ; V4-REF-01 |
| Domaine | `ReminderPolicy`, `reminder_models.dart`, `InventoryEngine` (rappels, cloche, schedulabilité) |
| Planification | `ReminderScheduler` ; Kotlin `ReminderAlarmController`, `ReminderAlarmReceiver`, `ReminderLifecycleReceiver`, `ReminderScheduleStore`, `ReminderMethodChannel` |
| Présentation | `MainNavigationScreen` (cloche), `bell_reminders_sheet.dart`, contrôles durée / trailing Actions |
| Plateforme | `AndroidManifest.xml` (permissions, receivers) ; création de canal et construction de notification |
| Appareil | Tentative `adb dumpsys notification` : **aucun appareil connecté** au moment de l’audit |

**Limites :**

- Aucune observation tactile ni rejeu de livraison de notification sur Motorola dans ce mandat.
- Les paramètres utilisateur du canal « Rappels » sur l’installation de référence n’ont pas pu être lus.
- Pas de requalification des règles de récurrence, report ou exclusivité Actions (contrats préservés).
- Les possibilités listées sont des **orientations de consolidation**, non des exigences ni un plan d’implémentation.

**Convention de lecture**

| Mention | Sens |
|---|---|
| **Démontré** | Ancré dans le code / les contrats / la documentation Android consultée |
| **Hypothèse appareil** | Compatible avec les observations rapportées ; confirmation Motorola requise |
| **Orientation** | Possibility de consolidation, sans mandat |

---

## 1. Chaîne actuelle de fonctionnement

```text
Configuration (Actions)
  → InventoryEngine (SQLite reminders)          ← vérité métier
  → ReminderPolicy (firstDue / nextDue / isBellRelevant)
  → ReminderScheduler._scheduleFromPolicy
  → MethodChannel upsert
  → ReminderScheduleStore (SharedPreferences)   ← projection technique
  → AlarmManager.setAndAllowWhileIdle
        ↓ tir
  ReminderAlarmReceiver
  → showNotification + avance grille + réarme
        ↓
  Notification Android  |  Cloche (listBellReminders)  |  Navigation payload
```

| Étape | Mécanisme | Responsabilité |
|---|---|---|
| Configuration | Balayage LTR / trailing `N`🔔 / fiche `ReminderDurationControl` (Actions) | Activation, intervalle, report, désactivation |
| Persistance | Table `reminders` (`action_id` XOR `node_id` legacy) | Vérité : `enabled`, `interval_days`, `anchor_at`, `snooze_until` |
| Pertinence / échéance | `ReminderPolicy` | Calcul pur ; sticky pour la cloche (`firstDue ≤ now`) |
| Schedulabilité | `_isReminderEffectivelySchedulable` | Action + bien Biens actif ; **nœuds legacy = jamais planifiés** (C6) |
| Planification OS | `ReminderScheduler` → `ReminderAlarmController` | Une alarme inexacte / rappel actif ; hors moteur métier |
| Déclenchement | `ReminderAlarmReceiver` | Affiche puis reprogramme sans Dart |
| Continuité hors app | `ReminderLifecycleReceiver` (boot, fuseau, package) | Réarme depuis la projection |
| Réconciliation | `reconcileAll` au démarrage app + après restore ; ciblée sur mutations rappel | Annule / repose depuis SQLite |
| Restitution OS | Notification canal `inventory_reminders` | Titre / corps **figés à l’upsert** |
| Restitution app | Cloche AppBar → `BellRemindersSheet` | Lit SQLite **à l’ouverture** ; titres **vivants** |
| Navigation | Payload `reminder_id` → Actions + sous-ligne | Consultation **sans** mutation métier |

**Distinction fonctionnement / présentation**

| Domaine | Nature des insuffisances observées |
|---|---|
| Planification / récurrence / C6 | Infrastructure **présente** ; qualification multi-jours appareil toujours **ouverte** (consolidation §9) — hors preuve de panne dans ce mandat |
| Contenu notification | Insuffisance de **présentation informationnelle** (**démontrée** : texte générique) |
| Visibilité bannière Android | Cause applicative **probable et documentée** (`IMPORTANCE_DEFAULT`) + facteurs système (**hypothèse appareil**) |
| Signalisation cloche | Insuffisance de **présentation** : pas d’indicateur hors ouverture de la feuille (**démontré**) |

---

## 2. Contenu informationnel des notifications

### 2.1 Contenu actuel (**démontré**)

À chaque planification, `ReminderScheduler._scheduleFromPolicy` envoie :

| Champ | Valeur |
|---|---|
| `title` | `"Inventory"` |
| `body` | `"Un rappel demande votre attention."` |
| `payload` | `reminder_id=…;target_kind=…;target_id=…` (navigation seulement) |

Le Kotlin affiche `entry.title` / `entry.body` tels que stockés dans la projection. Aucune résolution du titre d’action ni du nom du bien au moment de l’affichage.

La cloche, elle, construit déjà :

| Champ cloche | Source vivante |
|---|---|
| `title` | `action.title` |
| `subtitle` | nom du nœud Biens cible |

Donc l’identification action + contexte matériel **existe déjà** dans le domaine de présentation interne, mais **n’est pas transmise** à la notification OS.

### 2.2 Causes de compréhension limitée (**démontré**)

1. Corps et titre OS génériques, indépendants de la cible.
2. Snapshot figé dans SharedPreferences : même après enrichissement futur, le contenu OS ne suivrait un renommage que si une réconciliation réécrit l’entrée.
3. Aujourd’hui, `updateAction` / renommage du bien **ne déclenchent pas** de `ReminderScheduleRequest` — sans effet sur le texte générique actuel ; **effet latent** dès qu’on enrichirait le contenu à l’upsert.

### 2.3 Cohérence après modification de titres

| Surface | Après rename action / bien |
|---|---|
| Cloche / navigation | **À jour** (lecture SQLite à la consultation) |
| Notification déjà planifiée / déjà affichée | **Générique** aujourd’hui ; resterait **périmée** si enrichie sans reconcile sur rename |
| Notes d’action | Non utilisées dans la notification (hors périmètre : pas d’enrichissement des fiches) |

### 2.4 Possibilités sans nouveau modèle métier

Réutiliser le même couple que `_bellEntryFor` / `BellReminderEntry` au moment de `_scheduleFromPolicy` (et idéalement réécrire la projection lors des renames pertinents) :

- Titre OS = titre de l’action  
- Corps OS = identification du bien (nom ; éventuellement préfixe « Actions »)  

Pas de notes, pas de nouveau champ, pas de suivi de lecture.

---

## 3. Visibilité des notifications Android

### 3.1 Mécanismes applicatifs (**démontré**)

| Élément | État actuel |
|---|---|
| Canal | `inventory_reminders` / libellé « Rappels » |
| Importance à la création | `NotificationManager.IMPORTANCE_DEFAULT` |
| Priorité compat | `PRIORITY_DEFAULT` |
| Création canal | `ensureChannel` : **si le canal existe déjà → return** (aucune montée d’importance possible sur place) |
| Alerte | `setOnlyAlertOnce(true)` |
| Permissions déclarées | `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE` |
| Demande runtime | Au boot via `requestPermissionIfNeeded` (API 33+) |
| Alarmes | `setAndAllowWhileIdle` (inexact) — conforme V4-01 |

Documentation Android (canaux API 26+) :

| Importance | Son / vibration typiques | Bannière heads-up |
|---|---|---|
| `IMPORTANCE_DEFAULT` | Oui (selon réglages) | **Non** |
| `IMPORTANCE_HIGH` | Oui | **Oui** (si l’utilisateur n’a pas abaissé le canal) |

### 3.2 Lecture du symptôme « vibration sans bannière »

| Cause | Statut |
|---|---|
| Canal créé en `IMPORTANCE_DEFAULT` → alerte possible **sans** heads-up | **Cause applicative établie** (code + doc Android) — **hypothèse forte** pour l’observation utilisateur |
| Utilisateur / OEM a baissé « Pop on screen » sur le canal | **Hypothèse appareil** |
| Mode Ne pas déranger / focus / écran verrouillé | **Hypothèse appareil** |
| `setOnlyAlertOnce(true)` réduit les ré-alertes pour le même id | **Démontré** (effet secondaire, pas la cause première d’absence de bannière) |
| Permission refusée | Incompatible avec une notif + vibration observées ; **peu probable** si le symptôme décrit une notif reçue |

### 3.3 Installation existante

Sur une install où `inventory_reminders` existe déjà :

- Modifier le code pour `IMPORTANCE_HIGH` **sans** changer l’id de canal **ne change pas** l’importance stockée.
- Options compatibles standards :
  1. **Nouveau id de canal** (ex. `inventory_reminders_high`) + migration des upserts ; ancien canal orphelin éventuel.
  2. Laisser l’utilisateur monter manuellement l’importance (hors mandat applicatif ; le mandat interdit de modifier les paramètres utilisateur).
- Les préférences utilisateur sur le nouveau canal restent souveraines.

### 3.4 Appareil de référence

| Vérification | Résultat |
|---|---|
| `adb devices` + `dumpsys notification` | **Non disponible** (pas d’appareil) |
| Importance réelle du canal Motorola | **Non observée** dans ce mandat |
| OEM Motorola (récents, Doze) | Réserves déjà documentées V4-01 / §9 — non rejouées |

---

## 4. Signalisation interne des rappels

### 4.1 Mécanismes actuels (**démontré**)

| Élément | Comportement |
|---|---|
| Cloche AppBar | `Icons.notifications_none_outlined` **fixe** — pas de badge, pas de variante « active » |
| Ouverture | `listBellReminders()` puis feuille ; message vide si aucun pertinent |
| Pertinence | `ReminderPolicy.isBellRelevant` (sticky après `firstDue`, hors snooze, enabled, schedulable) |
| Actualisation indicateur | **Aucune** : pas d’état UI dérivé hors ouverture ; pas d’écoute de cycle de vie pour rafraîchir un signal |
| Réconciliation OS | Au cold start / restore seulement — **pas** sur `AppLifecycleState.resumed` |
| Historique volontaire | V4-05 : « Badge / compteur sur la cloche : non introduit (**volontaire**) » |

### 4.2 Cause de l’absence de signalement perceptible (**démontré**)

Ce n’est pas l’absence de règle de pertinence : la cloche **calcule** correctement la liste à l’ouverture. C’est l’absence d’un **signal visuel dérivé** de cette liste sur l’icône transversale. L’utilisateur doit ouvrir la feuille pour savoir s’il y a des rappels pertinents.

Si la feuille est vide alors que l’utilisateur attendait des rappels, les causes possibles sont alors métier (pas encore `firstDue`, snooze actif, désactivé, cible inactive) — distinctes de l’absence d’indicateur.

### 4.3 Indicateur envisageable (sans nouveau contrat métier)

| Aspect | Orientation |
|---|---|
| Apparition | `listBellReminders().isNotEmpty` (ou compteur `length`) — même règle que la feuille |
| Disparition | Plus aucun rappel `isBellRelevant` (snooze, disable, delete, intervalle réancré, cible inactive) |
| Actualisation | Au démarrage ; au retour premier plan ; après mutations rappel / action concernées ; éventuellement après navigation depuis notification |
| Forme | Point / pastille simple **préférable** à un compteur (V4-00 §12.4 laissait le choix ouvert ; C3 déconseillait la double alarme ligne + cloche) |
| États nouveaux | **Non nécessaires** : dérivation pure de SQLite + `ReminderPolicy` |
| Hors périmètre | État lu/non lu, historique, file de consultation OS |

**Limite :** un rappel qui devient pertinent **pendant** une session longue sans mutation ni reprise de cycle de vie ne mettrait à jour l’indicateur que si un rafraîchissement périodique ou un événement déclencheur existe. Aujourd’hui, même la cloche n’est pas « live ». Un rafraîchissement au resume + après mutations couvre l’essentiel des parcours réels.

---

## 5. Cohérence globale

| Dimension | Constat |
|---|---|
| Pertinence métier ↔ cloche | Alignés par contrat (`isBellRelevant` ≠ `nextDue`) — **démontré** |
| Pertinence métier ↔ notification OS | L’OS tire selon `nextDue` planifié ; après tir, la cloche **reste** pertinente (sticky) alors que la prochaine alarme est future — **divergence intentionnelle** |
| Contenu OS ↔ contenu cloche | **Divergence de richesse** : générique vs titre action + bien |
| Consultation (cloche / notif) | Aucun effet métier — **conforme** |
| Report / disable / delete | Réconciliation ciblée ; cloche et OS se mettent à jour via SQLite / cancel — **conforme** au contrat |
| Accomplissement | Pas d’état « accompli » ; retrait d’action = cascade rappel — **conforme** |
| Rename action / bien | Cloche à jour ; OS non concerné tant que texte générique |
| Rappels nœud legacy | Persistance sans planification ni UI config — **conforme C6** |

Pas de duplication de vérité métier. La projection SharedPreferences est technique ; le risque de contenu OS périmé n’apparaît qu’avec un enrichissement textuel sans reconcile sur rename.

---

## 6. Orientations de consolidation

### 6.1 Comparaison

| Possibility | Type | Fiabilité | Info | Visibilité | Cohérence | Incidence acquis |
|---|---|---|---|---|---|---|
| A — Titre action + nom bien dans upsert OS | Amélioration informationnelle | Élevée (réutilise `_bellEntryFor`) | Forte | Neutre | Aligne OS ↔ cloche | Faible ; prévoir reconcile sur rename |
| B — Canal `IMPORTANCE_HIGH` + **nouvel id** pour installs existantes | Correction / amélioration visibilité | Élevée côté app ; reste limitée par préférences utilisateur | Neutre | Forte (heads-up si autorisé) | Préserve inexact / local | Moyen (canal orphelin possible) |
| C — Indicateur dérivé sur la cloche | Amélioration ergonomique | Élevée | Neutre | Interne forte | Même pertinence que la feuille | Faible ; comble le « volontairement omis » V4-05 |
| D — Rafraîchir indicateur au resume (+ mutations) | Correction de présentation | Élevée | Neutre | Maintien du signal | Meilleure cohérence session | Faible |
| E — Modifier importance **sans** nouvel id | Inefficace sur installs existantes | Nulle pour le Motorola déjà canalisé | — | — | — | À écarter seul |
| F — Suivi consultation / états lus | Évolution contrat | — | — | — | Contredit consultation sans mutation | **Écarté** (contrainte mandat) |
| G — Enrichir fiches Actions / notes dans notif | Hors mandat | — | — | — | — | **Écarté** |
| H — Exact alarms / exemption batterie | Contredit V4-01 | — | — | Marginal | — | **Écarté** |

### 6.2 Classification

**Nécessaires au fonctionnement attendu (présentation / perception, pas panne de grille démontrée ici)**

- Signalisation cloche perceptible (C + D) si l’attente produit est « constater sans ouvrir ».
- Visibilité heads-up : B, sous réserve de confirmation appareil que le canal est bien à DEFAULT / sans pop-on-screen.

**Améliorations informationnelles / ergonomiques**

- A (contenu OS).
- Forme sobre de l’indicateur (pastille plutôt que compteur).

**Limitations Android**

- Importance figée après création de canal ; préférences utilisateur ; Doze / livraison inexacte ; arrêt forcé.

**Décisions complémentaires éventuelles**

- Nouvel id de canal vs guidance utilisateur (cette dernière hors modification automatique des réglages).
- Pastille vs compteur numérique.
- Faut-il réécrire la projection OS à chaque rename d’action / bien (recommandé si A est retenu).

### 6.3 Recommandation argumentée

Retenir un **mandat de consolidation ciblé** en trois volets ordonnés, sans refonte :

1. **Contenu OS (A)** — réutiliser les libellés déjà produits pour la cloche ; reconcile sur rename d’action et du bien cible lorsqu’un rappel action est actif.  
2. **Visibilité canal (B)** — créer un canal à `IMPORTANCE_HIGH` sous **nouvel identifiant**, y basculer les upserts, conserver les mécanismes AlarmManager existants ; documenter que l’utilisateur peut toujours réduire l’importance. Confirmer sur Motorola (dumpsys + tir accéléré debug) avant de clore.  
3. **Indicateur cloche (C+D)** — pastille (ou icône active) dérivée de `listBellReminders` / `isNotEmpty`, rafraîchie au démarrage, au resume et après mutations rappel/action pertinentes. Pas d’état métier nouveau.

Ne pas engager de second système de notifications, ni d’acquittement, ni d’élargissement hors Actions.

---

## 7. Vérifications et niveaux de preuve

| Vérification | Méthode | Niveau |
|---|---|---|
| Texte générique OS | Lecture `reminder_scheduler.dart` | **Démontré** |
| Titres cloche vivants | Lecture `inventory_engine._bellEntryFor` | **Démontré** |
| Rename sans reconcile OS | Lecture `updateAction` | **Démontré** |
| `IMPORTANCE_DEFAULT` + early-return canal | Lecture `ReminderAlarmController.ensureChannel` | **Démontré** |
| Doc Android DEFAULT sans heads-up | Documentation développeur Android | **Démontré** (plateforme) |
| Vibration sans bannière sur Motorola | Observation utilisateur antérieure + alignement code | **Hypothèse forte** — confirmation appareil manquante |
| Importance réelle du canal installé | `adb dumpsys` | **Non réalisée** (pas d’appareil) |
| Indicateur cloche absent | Lecture `MainNavigationScreen` + rapport V4-05 | **Démontré** |
| Sticky cloche ≠ nextDue | Contrat §10.1 + `ReminderPolicy.isBellRelevant` | **Démontré** |
| Chaîne récurrence autonome | Rapports V4-04-C2 + code Kotlin | **Implémenté** ; qualification multi-jours §9 toujours **ouverte** |

---

## 8. Verdict

### **QUALIFICATION ÉTABLIE SOUS RÉSERVES APPAREIL — CONSOLIDATION CIBLÉE RECOMMANDÉE**

Les insuffisances principales de **compréhension** (notification générique), de **signalisation interne** (cloche sans indicateur) et la cause applicative la plus plausible de **visibilité heads-up** (`IMPORTANCE_DEFAULT` + canal non remontable) sont ancrées dans le code et les contrats. Elles relèvent surtout de la **présentation et du pont OS**, non d’une rupture démontrée des règles de pertinence, de récurrence ou du recentrage Actions.

Les réserves restantes sont la confirmation Motorola (importance effective du canal, comportement OEM) et la qualification multi-jours déjà ouverte au §9 de consolidation — distinctes du présent diagnostic informationnel / ergonomique.

**Arrêt.** Aucune modification engagée. Aucun mandat de réalisation ouvert.
