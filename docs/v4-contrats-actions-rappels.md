# Inventory V4 — Contrats actions et rappels

**Statut :** spécification V4-02 — arbitrages objectifs §3.4 et rappels §4 **approuvés** ; Actions V4-03+C1–C5 ; rappels V4-04 + C1 + récurrence autonome C2 ; graduation Stock (fichier C2)  
**Autorité fonctionnelle :** `docs/invetory-v4.md` (V4-00-C1)  
**Contraintes OS :** `docs/rapport-v4/v4-01-faisabilite-notifications-android.md`, adaptées ci-dessous §5  
**Rapport Actions :** `docs/rapport-v4/v4-03-realisation-espace-actions.md`  
**Correctifs :** `v4-03-c1` … `v4-03-c5-selection-hierarchique-actions.md`  
**Rapport rappels :** `docs/rapport-v4/v4-04-realisation-rappels-transversaux.md`  
**Correctif C1 :** `docs/rapport-v4/v4-04-c1-livraison-planification-rappels.md`  
**Récurrence autonome C2 :** `docs/rapport-v4/v4-04-c2-recurrence-autonome-rappels.md`  
**Graduation Stock (fichier C2) :** `docs/rapport-v4/v4-04-c2-graduation-stock-cinq-niveaux.md`  
**Rapport contrats (historique) :** `docs/rapport-v4/v4-02-contrats-modele-actions-rappels.md`  
**Référence après récurrence C2 :** schéma SQLite **21** · sauvegarde format 2 / données 6 · `2.0.0+4109`  
**Référence après V4-07 :** schéma SQLite **22** · sauvegarde format 2 / données **7** · `2.0.0+6126`

Ce document est la référence des contrats et du modèle pour V4-03, V4-04, V4-05 et V4-07. Il ne remplace pas le blueprint. Les décisions encore ouvertes sont marquées **OUVERT** ; les recommandations ne sont pas des exigences tant qu’elles ne sont pas reçues.

---

## 1. Principes

- Généraliste, local, sans dates métier exposées, sans lots, sans agenda, sans tâches orphelines.
- Identité permanente des nœuds Biens = seule vérité matérielle.
- Action ≠ rappel. Récurrence = mémoire, pas accomplissement.
- Planification Android ≠ source de vérité.
- Reconstruction propre de développement conservée ; pas de schéma modifié par ce document.

---

## 2. Fondations réutilisées

| Fondation | Attitude |
|---|---|
| `nodes` + `InventorySpace` + `PermanentRoots` | Réutiliser ; Actions n’ajoute pas un 4ᵉ `space` en base |
| Identité `id`, `getPath`, rename / move | Réutiliser pour cibles et projection d’arbre |
| `InventoryEngine` | Étendre : objectifs → action, garde-fous retrait / suppression ; pas y loger la planification OS |
| `InventoryTreeController.revealNode` | Réutiliser pour navigation |
| Création rapide, triple clic, balayages, sous-ligne | Réutiliser côté UI (mandats 03–05) |
| `ItemObjective` | Déclencheur de création ; n’est pas l’action |
| Drift / backup | Étendre aux nouvelles tables métier ; exclure l’état AlarmManager |

---

## 3. Actions — contrat

### 3.1 Définition

Une **action** est une intention avec identité propre, liée obligatoirement à un nœud **Biens** actif de type emplacement, bien ou bien contenant (`location` | `item` | `item_container`, `space = goods`, `status = active`).

Plusieurs actions peuvent viser le même nœud. Une action peut exister sans rappel.

Champs métier stricts :

| Champ | Rôle |
|---|---|
| `id` | Identité stable |
| `target_node_id` | Nœud Biens cible |
| `title` | Intitulé libre |
| `origin` | Provenance (manuel / objectif) — anti-doublon ; affichage sobre (V4-05-C4) |
| `notes` | Précisions facultatives (texte libre) — fiche + sous-ligne (V4-05-C4) |
| `created_at` / `updated_at` | Techniques |

Pas d’état Accompli / Abandonné, pas d’échéance, pas d’historique spécialisé, pas de gestion de tâches.

**Retirer** l’action : suppression de l’intention et de son rappel éventuel ; le nœud Biens reste.

### 3.2 Arbre Actions — représentation dérivée (retenue)

**Projection retenue (V4-03-C2) :** projection dérivée — **pas** une copie intégrale de Biens.

| Notion | Règle |
|---|---|
| Visibilité projection | Emplacements (même sans action) ; biens / contenants **avec** action ; ancêtres nécessaires aux chemins visibles ; feuilles d’actions |
| Hors projection | Biens / contenants **sans** action (restent disponibles en roulette) |
| Roulette | Enfants matériels réels (bien / bien contenant) de l’emplacement, indépendamment de la projection |
| Création rapide | Triple clic sur emplacement → **roulette seule** (pas de champ texte, pas de clavier) ; confirmation ⇒ action créée immédiatement |
| Titre initial | Nom du bien sélectionné (référence de présentation) ; enrichissement ultérieur via fiche / crayon |
| Retrait dernière action | Le bien disparaît de la projection s’il n’est plus requis ; l’emplacement reste ; le bien reste dans Biens et dans la roulette |

Pas de seconde table d’emplacements / biens. Renommage / déplacement Biens suivis via l’identité. Plusieurs actions par nœud possibles.

Écarté : copie intégrale Biens ; dialogues / pages de création ; saisie d’intitulé pendant la création rapide.

### 3.3 Création

| Parcours | Contrat |
|---|---|
| Triple clic sur emplacement | Création rapide : roulette hiérarchique (biens et contenants, descendants inclus) ; confirmation ⇒ une seule action sur la cible choisie ; titre initial = nom du bien |
| Bouton `+` sur emplacement / contenant | Création complète : fiche avec la même sélection hiérarchique (contenant = cible possible **et** accès aux descendants) |
| Bouton `+` sur bien simple | Cible fixe = ce bien ; intention éditable |
| Depuis Biens (fiche) | Identité connue ; création immédiate (titre = nom) ; bascule Actions |
| Enrichissement | Appui moyen / sous-ligne / crayon / fiche — après création, sans bloquer la création rapide |
| Contexte absent | Créer le nœud dans Biens d’abord |

UI : roulette compacte + confirmation / annulation existantes. Pas de champ texte ni clavier en création rapide Actions.

### 3.4 Objectifs → actions

À l’attribution de `sell` / `donate` / `repair` :

1. Si une action d’`origin` correspondant (`objective_sell` | `objective_donate` | `objective_repair`) existe déjà pour ce nœud ⇒ **ne pas** en créer une seconde.
2. Sinon créer titre « Vendre » / « Donner » / « Réparer », `origin` associé, **sans rappel**.

L’identité de l’action n’est pas le titre. Une action manuelle « Réparer » n’empêche pas l’action d’origine objectif (et inversement) ; seul `origin` objectif sert à l’anti-doublon automatique.

#### Devenir si l’objectif change ou repasse à Aucun — **APPROUVÉ**

Lorsqu’un objectif change ou revient à **Aucun**, **retirer** l’action issue de l’ancien objectif (`origin` `objective_*` correspondant), si elle existe. Le rappel lié à cette action disparaît avec elle (cascade). Le nœud Biens et l’éventuel nouvel objectif restent.

Si le nouvel objectif est `sell` / `donate` / `repair`, appliquer ensuite les règles de création §3.4 (anti-doublon, sans rappel).

Écarté : O1 (détacher / conserver l’ancienne intention) et O3 (ne rien faire).

#### Retrait manuel d’une action issue d’un objectif — **APPROUVÉ**

Lorsqu’une action d’`origin` objectif est **retirée manuellement**, **conserver** l’objectif sur le nœud Biens et **ne pas** recréer automatiquement l’action. Une nouvelle action d’origine objectif ne pourra apparaître que si l’utilisateur réattribue un objectif déclenchant (nouvelle attribution ou changement vers un autre objectif admissible), selon les règles de création ci-dessus.

### 3.5 Intégrité

**Invariant A.** Aucune action dont la cible n’est pas un nœud Biens actif admissible.

**Invariant B.** Interdit de retirer (`withdrawItem`) ou de supprimer définitivement un nœud (ou un ancêtre dont le sous-arbre contient une cible) tant qu’une action pointe vers une cible de ce sous-arbre. L’utilisateur retire d’abord les actions.

**Invariant C.** Pas de suppression / accomplissement automatique d’actions pour « débloquer » un retrait.

Appliquer la garde dans le domaine ; renforcer en SQLite par `ON DELETE RESTRICT` sur `target_node_id`. Les rappels liés à l’action : `ON DELETE CASCADE` depuis l’action.

Restauration : réimporter actions après nœuds ; refuser ou réparer si cible manquante (archive invalide).

---

## 4. Rappels — contrat

### 4.1 Définition

Un **rappel** est une configuration de mémoire périodique, identité propre, cible :

- une **action** (`action_id`) — **seul** ciblage configurable et planifiable (V4-05-C6).

**V4-05-C6 :** pas de rappel direct sur un nœud Biens, Stock ou À acheter. Les intentions s’expriment dans Actions. Les lignes historiques `node_id` (tout espace), si présentes, restent en SQLite : non planifiables, non configurables, sans conversion auto en Actions ni suppression silencieuse. La cloche reste consultable depuis les quatre espaces.

### 4.2 Champs persistants

| Champ | Rôle |
|---|---|
| `id` | Identité |
| `target_kind` + `target_id` | Cible |
| `interval_days` | Fréquence en jours entiers ≥ 1 |
| `enabled` | Activation volontaire |
| `anchor_at` | Instant / date-heure locale interne du **début de cycle** courant (non exposé) |
| `snooze_until` | Report ponctuel interne, nullable |
| `created_at` / `updated_at` | Techniques |

**Non persisté comme vérité :** « suspendu Stock » (dérivé du niveau), identifiants AlarmManager, id de notification OS (dérivable de `id` de façon stable, ex. hash → int 32 bits).

`next_due` affiché ou planifié se **calcule** : à partir de `anchor_at`, `interval_days`, `snooze_until`, règle du matin, et état dérivé. On peut matérialiser un cache `next_due_at` recalculé à chaque mutation ; s’il existe, il doit être réécrit à chaque changement de règle (pas une seconde politique).

### 4.3 Cardinalité — **APPROUVÉ**

Au plus **un** rappel par **action** (`UNIQUE` sur `action_id`). Les `UNIQUE` historiques sur `node_id` restent en schéma pour les lignes legacy.

La multiplicité d’intentions sur un même bien est portée par la multiplicité des actions ; chaque action peut avoir son propre rappel.

### 4.4 Fréquence — **APPROUVÉ**

- Unité interne : jours entiers ≥ 1.
- Valeur initiale à la configuration volontaire : **7 jours**.
- Durée libre via les contrôles numériques et roulettes existants ; unités de présentation **jours** et **semaines** (1 semaine = 7 jours).
- **Activation arborescente (V4-05-C7) :** balayage LTR → slot rappel **active** un rappel **7 jours** (pas de dialogue ni panneau dédié). Sans rappel **actif**, aucune fréquence ni cloche sur la ligne.
- **Cycle rapide arborescent (V4-05-C5 / C6 / C7) :** tap sur trailing `N`🔔 **Actions** (rappel actif uniquement) parcourt **1 → 3 → 7 → 14 → 30 → 1**. Valeur hors grille conservée jusqu’au tap suivant. Personnalisation / retrait : fiche de l’action (`ReminderDurationControl` + retirer).
- Pas de calendrier. Les presets du cycle rapide ne remplacent pas la durée libre en fiche.
- Aucun rappel n’est créé ni activé automatiquement à la création d’un élément ou d’une action.

### 4.5 Récurrence métier

Soit `morning` = **08:00 heure locale** (constante produit ; livraison Android inexacte acceptée ; aucun réglage utilisateur de l’heure à ce stade).

1. À l’activation (création avec rappel actif, ou réactivation manuelle) : `anchor_at = maintenant` (ou date civile du jour) ; **première** échéance = premier `morning` strictement après `anchor_at + interval_days` (intervalle complet avant le premier avis).
2. Tant que `enabled` et non suspendu dérivé : les échéances suivent la grille `échéance₀ + k × interval_days` au `morning`, sauf report.
3. Modification de `interval_days` : nouvel `anchor_at = maintenant` ; recalcul comme une activation ; annuler l’ancienne planification.
4. Désactivation volontaire : `enabled = false` ; clear `snooze_until` ; annuler OS.
5. Réactivation manuelle (actions et autres) : comme une nouvelle activation (nouvel intervalle complet).
6. Fermer / ignorer la notification : **aucun** changement métier ; la chaîne OS doit déjà avoir programmé la suivante (§8).
7. Pas de rattrapage en rafale : une seule notification courante ; si plusieurs échéances sont « passées » sans livraison, la prochaine planifiée est la **prochaine** case de la grille ≥ maintenant (ou ≥ fin de report), pas une file.

Les retards Android ne modifient pas `interval_days` ni la grille métier. À la réconciliation (ouverture app), recalculer la prochaine case sans écrire une fréquence nouvelle.

### 4.6 Report ponctuel — **APPROUVÉ**

- Ne change pas `interval_days` ni l’ancrage de récurrence (`anchor_at`).
- Durée libre ; valeur initiale **1 jour** ; même mécanisme de sélection des durées que la fréquence (jours / semaines).
- Pose `snooze_until` = premier `morning` strictement après `now + durée`.
- Tant que `now < snooze_until`, pas de notification.
- Si le report dépasse une case de la grille, cette case est **sautée** (pas de double avis / pas de rafale).
- Après livraison ou à l’échéance de report atteinte et traitée : clear `snooze_until` ; la grille normale reprend (prochaine case ≥ maintenant).
- Distinct de la désactivation (`enabled = false`) et d’un changement de fréquence.

### 4.7 Suspension Stock (dérivée)

Pour une cible nœud Stock :

`effectively_schedulable = enabled && stockLevel > 0 && cible active`

Quand le niveau passe à 0 : annuler OS ; **ne pas** toucher `enabled`. Quand le niveau redevient > 0 : si `enabled`, **nouvelle activation** (nouvel `anchor_at`, nouvel intervalle complet). Si `!enabled`, aucun reprise.

Pas de colonne `suspended` concurrente du niveau.

### 4.8 Disparition de la cible

| Événement | Rappel |
|---|---|
| Retrait d’action | Cascade suppression rappel d’action |
| Retrait / suppression nœud (après levée des actions) | Cascade suppression rappels `node` |
| Acquisition ou abandon À acheter | **APPROUVÉ** : supprimer le rappel du besoin et annuler sa planification Android ; aucun transfert vers le bien/produit acquis |
| Suppression produit Stock | Cascade |

Pas de transfert automatique vers un autre espace.

---

## 5. Continuité sans ouverture d’Inventory (adaptation V4-01)

### 5.1 Fait documenté (plugin)

Le receveur natif `ScheduledNotificationReceiver` (flutter_local_notifications) après affichage appelle `scheduleNextNotification` **dans le process natif**, sans exécuter Dart :

- `matchDateTimeComponents` / fréquence Daily|Weekly → prochaine occurrence calendaire ;
- `repeatInterval` / `periodicallyShowWithDuration` → prochaine occurrence selon `calledAt + k × interval`.

Source : code plugin `ScheduledNotificationReceiver.onReceive` → `scheduleNextNotification` (consulté pour V4-02).

Donc l’hypothèse « une alarme ponctuelle morte après le premier tir » est **insuffisante** pour J7…J28 sans ouverture. Il faut une planification **récurrente côté plugin**, toujours en mode **inexact**.

### 5.2 Stratégie retenue (actualisée V4-04-C2 récurrence)

1. Vérité métier = SQLite rappel (`enabled`, `interval_days`, `anchor_at`, `snooze_until`).
2. Contrat temporel unique = `ReminderPolicy` (Dart) / `ReminderPolicyClock` (Kotlin) — matinées calendaires, pas `24h×N`.
3. Planification OS = **une alarme inexacte par rappel actif** (`AlarmManager.setAndAllowWhileIdle`), armée et annulée depuis Dart via le canal natif `io.github.cometom3.inventory/reminders`.
4. Récurrence autonome = `ReminderAlarmReceiver` affiche la notification puis calcule et arme la **prochaine** occurrence (même chemin pour tous les `interval_days`). **Aucun horizon fini** d’occurrences préplanifiées.
5. Projection technique = `SharedPreferences` `inventory_reminder_schedules` (liste JSON). Reconstructible ; invalidée à chaque réconciliation / cancel ; **pas** une seconde vérité métier.
6. Mutations métier ⇒ réconciliation ciblée (cancel + upsert ou cancel seul). Boot / `TIME_SET` / `TIMEZONE_CHANGED` / `MY_PACKAGE_REPLACED` ⇒ `ReminderLifecycleReceiver` réarme depuis la projection (sans Flutter). Ouverture / restore ⇒ `reconcileAll` depuis SQLite.
7. `flutter_local_notifications` n’est plus la source de récurrence métier (conservé pour nettoyage des schedules pré-C2). **Ne pas** utiliser `periodicallyShowWithDuration` ni des récurrences `matchDateTimeComponents` distinctes selon N.
8. Pas d’alarme exacte ; pas de service permanent ; pas de demande d’exemption batterie.

Limites plateforme inchangées (Doze, permission, arrêt forcé, livraison inexacte). La mémoire métier survit ; la cloche aussi.

---

## 6. Modèle relationnel proposé

Schéma retenu pour Drift (V4-04 : `schemaVersion` 20 ; V4-04-C2 : **21** — CHECK Stock `quantity IN (0,1,2,3,4)`).

### 6.1 `actions`

- `id` TEXT PK  
- `inventory_id` TEXT NOT NULL → inventories  
- `target_node_id` TEXT NOT NULL  
- `title` TEXT NOT NULL CHECK length > 0  
- `origin` TEXT NOT NULL CHECK IN (`manual`, `objective_sell`, `objective_donate`, `objective_repair`)  
- `created_at` / `updated_at` TEXT NOT NULL  
- FK `(inventory_id, target_node_id)` → `nodes(inventory_id, id)` **ON DELETE RESTRICT**  
- Index `(inventory_id, target_node_id)`  
- Unique partiel recommandé : une seule ligne par `(target_node_id, origin)` lorsque `origin ≠ manual` (anti-doublon objectif)

Contrôle domaine : cible `space = goods`, `status = active`, type admissible.

### 6.2 `reminders`

- `id` TEXT PK  
- `inventory_id` TEXT NOT NULL  
- `target_kind` TEXT NOT NULL CHECK IN (`node`, `action`)  
- `target_id` TEXT NOT NULL  
- `interval_days` INTEGER NOT NULL CHECK ≥ 1  
- `enabled` INTEGER NOT NULL  
- `anchor_at` TEXT NOT NULL  
- `snooze_until` TEXT NULL  
- `created_at` / `updated_at` TEXT NOT NULL  
- **UNIQUE** `(inventory_id, target_kind, target_id)` (selon recommandation §4.3)  
- Index `(inventory_id, enabled)`

Intégrité cible :

- Si `action` : FK vers `actions(id)` **ON DELETE CASCADE** (colonne dédiée nullable `action_id` **ou** contrainte validée en transaction domaine + trigger / check applicatif).  
  **Retenu :** colonnes `action_id` NULL et `node_id` NULL avec CHECK exactement une non null, plutôt qu’un polymorphe nu :
  - `action_id` → actions ON DELETE CASCADE  
  - `node_id` → nodes ON DELETE CASCADE  
  - CHECK ( (action_id IS NOT NULL) ≠ (node_id IS NOT NULL) ) — un seul côté  
  - `target_kind` redondant évitable : dérivable ; **ou** le garder pour clarté de requête. **Retenu :** `node_id` XOR `action_id` sans `target_kind` séparé.

Forme finale retenue :

```text
reminders (
  id, inventory_id,
  node_id NULL,      -- Stock | À acheter (plus Biens en configuration courante)
  action_id NULL,    -- action
  interval_days, enabled, anchor_at, snooze_until,
  created_at, updated_at,
  CHECK ( (node_id IS NULL) != (action_id IS NULL) ),
  UNIQUE (inventory_id, node_id) WHERE node_id IS NOT NULL,  -- si SQLite partial index
  UNIQUE (inventory_id, action_id) WHERE action_id IS NOT NULL
)
```

Si les index partiels Drift sont pénibles : unicité assurée par le domaine + index non unique, en attendant. L’unicité Stock reste obligatoire métier.

### 6.3 Dérivé / technique

| Élément | Nature |
|---|---|
| Branches arbre Actions | Dérivées |
| Suspension Stock | Dérivée du niveau |
| Notification / alarm id | Technique reconstructible |
| Cache plugin | Technique ; purge à la restore |

---

## 7. Responsabilités

| Responsabilité | Lieu proposé |
|---|---|
| CRUD actions, origines objectif, garde-fous retrait | Domaine (extension `InventoryEngine` ou collaborateur `ActionRepository` appelé par le moteur sur les points d’intégrité) |
| Projection arbre Actions | Couche app / requête domaine dédiée — pas une copie SQL de Biens |
| Règles récurrence, report, schedulable | Module domaine `ReminderPolicy` (pur, testable) |
| Persistance rappels | DAO Drift |
| Planification Android + réconciliation | `ReminderScheduler` (infra) — **hors** moteur métier |
| Notification affichée / cloche | Présentation ; lit le domaine |
| Navigation payload → espace + `revealNode` + sous-ligne | App (V4-05) |

Un seul `ReminderScheduler` pour les quatre espaces.

---

## 8. Réconciliation

| Situation | Mode |
|---|---|
| Create / update / snooze / enable / disable d’un rappel | Ciblé : cancel id + schedule si `effectively_schedulable` |
| Niveau Stock 0 ↔ >0 | Ciblé sur ce produit |
| Retrait cible | Cancel |
| Boot, restore, changement fuseau détecté, cold start | Global idempotent : pour chaque rappel schedulable, cancel+schedule ; cancel les orphelins techniques |
| Échec OS après succès SQLite | Domaine reste vrai ; retry à la prochaine réconciliation ; pas de transaction distribuée |

---

## 9. Sauvegarde

Dès V4-03 / V4-04, toute sauvegarde « complète » inclut `actions` et `reminders`. Schéma de données backup : **5** = actions ; **6** = + reminders ; **7** = + `notes` optionnelles sur actions (V4-05-C4). Imports acceptés : **1–7**.

Après restore : purge planification locale ; réconciliation (`cancelAll` puis rebuild). `snooze_until` et `anchor_at` restaurés ; si `next` déjà passé, la réconciliation avance sur la grille sans rafale. Les alarmes OS ne sont pas sérialisées.

V4-07 : consolidation livrée (`docs/rapport-v4/v4-07-sauvegarde-consolidation.md`) ; réception utilisateur distincte.

---

## 10. Décisions (synthèse)

| Sujet | Statut |
|---|---|
| Objectif retiré / changé | **Approuvé** : retirer l’action d’origine ; retrait manuel ⇒ garder l’objectif, pas de recréation auto |
| Branches vides | Disparition naturelle |
| Multiplicité rappels | **Approuvé** : un par cible (nœud ou action) |
| Fréquence | **Approuvé** : défaut 7 j ; durée libre jours/semaines |
| Report ponctuel | **Approuvé** : durée libre, défaut 1 j ; sans changer fréquence ni ancre |
| Besoin acquis/abandonné | **Approuvé** : supprimer rappel + annuler OS |
| Heure du matin | **Approuvé** : 08:00 locale |
| Intégration UI | **Approuvé** : mécanismes arborescents existants ; pas de page/dialogue/grammaire nouveaux |
| Contenu cloche / navigation | **Approuvé V4-05** — voir §10.1 |

### 10.1 Cloche (V4-05)

Finalité : point d’accès transversal aux intentions **actuellement pertinentes**, pas une liste de tâches à acquitter. Pas d’historique, compteur d’occurrences manquées, classement complexe ni mécanisme de productivité.

**Pertinence (un seul exemplaire par rappel) :**

- `enabled` et effectivement admissible (action dont la cible Biens est active) ;
- première échéance atteinte (`ReminderPolicy.firstDueAfterActivation` ≤ maintenant) ;
- hors report ponctuel actif (`now < snooze_until` ⇒ masqué).

Exclure : futurs non échus, suspendus, désactivés, cible absente.

**Ne pas** définir la pertinence par `nextDue` / `ReminderPolicy.nextDue` : après un tir OS, `nextDue` est déjà la **prochaine** occurrence future ; la replanification native ne retire pas le rappel de la cloche. La pertinence reste sticky jusqu’à report, réinitialisation d’intervalle, désactivation, suppression ou perte d’admissibilité. Contrat temporel unique : `ReminderPolicy` / `ReminderPolicyClock`.

**Consultation** (cloche ou notification Android) : aucun effet métier — pas d’acquittement, pas d’état lu/non lu, pas de report auto, pas de désactivation, pas de modification d’ancrage/fréquence. La récurrence OS continue indépendamment.

**Navigation :** payload = `reminder_id` (+ cible dérivée) → espace approprié, dépliage, localisation, sous-ligne consultable — sans ouverture systématique de fiche.

API domaine : `InventoryEngine.listBellReminders()` → `BellReminderEntry` ; règle pure `ReminderPolicy.isBellRelevant`.

---

## 11. Mandats suivants

| Mandat | S’appuie sur |
|---|---|
| V4-03 | §§3, 6.1, projection, objectifs, intégrité |
| V4-04 | §§4–5, 6.2, scheduler, Stock dérivé |
| V4-05 | §10.1 ; payload `reminder_id` ; navigation contextuelle |
| V4-07 | §9 |
| V4-06 | Hors contrats ; suggestions de `interval_days` seulement |

Plan directeur : inchangé dans sa structure.

---

## 12. Critères d’acceptation (futurs)

**Métier (tests déterministes).** Action toujours liée ; projection suit rename/move ; pas de second nœud Biens ; objectif crée sans rappel et sans doublon d’origine ; changement / retrait d’objectif retire l’action d’origine si elle existe ; retrait manuel d’une action d’origine objectif conserve l’objectif sans recréation auto ; withdraw/delete refusés si actions dans le sous-arbre ; action sans rappel possible ; disable ≠ delete ; rappels nœud (legacy) non configurables ni planifiables (V4-05-C6) ; unicité rappel par action.

**Technique planification.** Après fire simulé / doc plugin : une récurrence 7 j reprogramme sans Dart ; cancel après disable ; restore purge+rebuild.

**Appareil (V4-04 / 07).** Permission ; livraison approximative matin ; J7 puis J14 sans ouverture (dans limites OS) ; navigation vers sous-ligne ; survie après reboot.
