# Inventory V4 — Contrats actions et rappels

**Statut :** spécification de conception V4-02 — arbitrages objectifs §3.4 **approuvés** (GOV-GIT-01) ; **non implémentée**  
**Autorité fonctionnelle :** `docs/invetory-v4.md` (V4-00-C1)  
**Contraintes OS :** `docs/rapport-v4/v4-01-faisabilite-notifications-android.md`, adaptées ci-dessous §8  
**Rapport :** `docs/rapport-v4/v4-02-contrats-modele-actions-rappels.md` (historique ; §3.4 ci-dessous prévaut sur la recommandation O1 du rapport)  
**Base applicative :** schéma SQLite 18 · sauvegarde format 2 / données 4 · `2.0.0+4098`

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
| `origin` | Provenance (manuel / objectif) — anti-doublon, pas d’affichage obligatoire |
| `created_at` / `updated_at` | Techniques |

Pas d’état Accompli / Abandonné, pas d’échéance, pas d’historique spécialisé.

**Retirer** l’action : suppression de l’intention et de son rappel éventuel ; le nœud Biens reste.

### 3.2 Arbre Actions — représentation dérivée (retenue)

**Recommandation retenue pour la réalisation :** l’arbre Actions est une **projection** calculée à partir des actions persistées et des chemins Biens (`getPath` / relations parent).

- Pas de seconde table d’emplacements / biens.
- Renommage ou déplacement Biens ⇒ l’arbre Actions suit sans migration.
- Plusieurs actions sur le même nœud ⇒ feuilles sous le même nœud projeté.
- Ancêtres communs ⇒ une seule branche projetée.
- Nouvelle action ⇒ union du chemin de sa cible.
- Retrait de la dernière action d’un sous-chemin ⇒ la branche projetée disparaît (elle n’existait pas comme donnée matérielle).
- Ne jamais supprimer un nœud Biens parce qu’une action disparaît.

Compatibilité UI : le contrôleur Actions expose des entrées qui référencent soit un `target_node_id` (branche), soit un `action_id` (feuille). Les politiques gestuelles se limitent aux opérations qui ont un sens (pas de valorisation Stock, etc.).

Écarté : copie persistante de la hiérarchie (double vérité, dette rename/move).

### 3.3 Création

| Parcours | Contrat |
|---|---|
| Depuis Actions, contexte connu | Créer l’action sur `target_node_id` du contexte ; pas de seconde sélection |
| Depuis Actions, contexte inconnu | Sélectionner un nœud Biens existant, puis créer |
| Depuis Biens | Créer sur l’identité courante ; projection immédiate |
| Contexte absent | Dans **une transaction** : créer le nœud Biens, puis l’action liée. Aucune action persistée sans cible valide |

Pas d’UI détaillée ici.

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

Un **rappel** est une configuration de mémoire périodique, identité propre, cible parmi :

- un nœud Biens, Stock ou À acheter (`target_kind = node`) ;
- une action (`target_kind = action`).

Pas besoin d’action pour rappeler un nœud. Mécanisme **commun** aux quatre espaces.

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

### 4.3 Cardinalité — **OUVERT** hors Stock

**Approuvé :** au plus **un** rappel par produit Stock.

**Recommandation V4 :** au plus **un** rappel par cible (`UNIQUE(target_kind, target_id)`). Suffit aux usages ; évite la cloche saturée. La multiplicité hors Stock reste **OUVERTE** ; si refusée plus tard, relâcher l’unicité hors Stock seulement.

### 4.4 Fréquence — **OUVERT** détails UX

**Recommandation :** unité = jour ; défaut = **7** ; presets plausibles 1 / 3 / 7 / 14 / 30. Pas de calendrier. Ne bloque pas le modèle.

### 4.5 Récurrence métier

Soit `morning` l’heure locale privilégiée de début de journée (constante produit, ex. 08:00 locale — détail V4-04).

1. À l’activation (création avec rappel actif, ou réactivation manuelle) : `anchor_at = maintenant` (ou date civile du jour) ; **première** échéance = premier `morning` strictement après `anchor_at + interval_days` (intervalle complet avant le premier avis).
2. Tant que `enabled` et non suspendu dérivé : les échéances suivent la grille `échéance₀ + k × interval_days` au `morning`, sauf report.
3. Modification de `interval_days` : nouvel `anchor_at = maintenant` ; recalcul comme une activation ; annuler l’ancienne planification.
4. Désactivation volontaire : `enabled = false` ; clear `snooze_until` ; annuler OS.
5. Réactivation manuelle (actions et autres) : comme une nouvelle activation (nouvel intervalle complet).
6. Fermer / ignorer la notification : **aucun** changement métier ; la chaîne OS doit déjà avoir programmé la suivante (§8).
7. Pas de rattrapage en rafale : une seule notification courante ; si plusieurs échéances sont « passées » sans livraison, la prochaine planifiée est la **prochaine** case de la grille ≥ maintenant (ou ≥ fin de report), pas une file.

Les retards Android ne modifient pas `interval_days` ni la grille métier. À la réconciliation (ouverture app), recalculer la prochaine case sans écrire une fréquence nouvelle.

### 4.6 Report ponctuel

- Ne change pas `interval_days`.
- Pose `snooze_until = morning` suivant la durée de report choisie (presets V4-04).
- Tant que `now < snooze_until`, pas de notification.
- Si le report dépasse une case de la grille, cette case est **sautée** (pas de double avis).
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
| Acquisition ou abandon À acheter | Supprimer le rappel du besoin (le besoin n’est plus une cible active) — **recommandation** ; **OUVERT** si l’on préférisait migrer (non retenu) |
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

### 5.2 Stratégie retenue

1. Vérité = SQLite rappel (`enabled`, `interval_days`, `anchor_at`, `snooze_until`).
2. Le planificateur Flutter **réconcilie** : annule l’entrée plugin de cet `id`, repose une récurrence inexacte alignée sur la prochaine échéance métier.
3. Chaîne hors app : le receveur plugin affiche (même id ⇒ remplacement) puis programme la suivante.
4. Fréquences :
   - `interval_days == 1` → récurrence quotidienne à l’heure `morning` (`matchDateTimeComponents.time` ou équivalent Daily) ;
   - `interval_days == 7` → récurrence hebdomadaire même jour/`morning` (cas de référence J7…J28) ;
   - autres N → `periodicallyShowWithDuration(Duration(days: N))` en `inexactAllowWhileIdle`, avec `calledAt` calé sur la première échéance matin afin que la grille reste ancrée (comportement `calculateNextNotificationTrigger` du plugin).
5. Toute mutation métier (fréquence, report, disable, retrait, suspension dérivée) ⇒ réconciliation ciblée de **ce** rappel (cancel + reschedule ou cancel seul).
6. Boot / restore / cold start ⇒ réconciliation des rappels `effectively_schedulable` ; ignorer le cache plugin d’une autre installation après restore.
7. Toujours `inexactAllowWhileIdle` ; pas d’alarme exacte ; pas de service permanent.

Limites plateforme inchangées (Doze, permission, arrêt forcé). La mémoire métier survit ; la cloche aussi.

---

## 6. Modèle relationnel proposé

Schéma **indicatif** pour un futur Drift > 18. Non appliqué ici.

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
  node_id NULL,      -- Biens | Stock | À acheter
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

Dès V4-03 / V4-04, toute sauvegarde « complète » inclut `actions` et `reminders` (bump schéma de données backup, probablement 5).

Après restore : purge planification locale ; réconciliation. `snooze_until` et `anchor_at` restaurés ; si `next` déjà passé, la réconciliation avance sur la grille sans rafale.

V4-07 = réception globale ; ne pas découvrir le payload à ce moment-là.

---

## 10. Décisions ouvertes (synthèse)

| Sujet | Bloque V4-03 ? | Bloque V4-04 ? | Statut |
|---|---|---|---|
| Objectif retiré / changé | Non | Non | **Approuvé** : retirer l’action d’origine ; retrait manuel ⇒ garder l’objectif, pas de recréation auto |
| Branches vides | Non (dérivé) | Non | Disparition naturelle |
| Multiplicité rappels hors Stock | Non | Souhaitable | Un par cible |
| Défaut / presets fréquence | Non | Oui pour UI | 7 jours ; presets 1/3/7/14/30 |
| Forme exacte du report UI | Non | Oui | Report vers un matin +N |
| Rappel sur besoin acquis/abandonné | Non | Oui | Supprimer le rappel |
| Heure exacte du « matin » | Non | Oui | Constante locale produit |

---

## 11. Mandats suivants

| Mandat | S’appuie sur |
|---|---|
| V4-03 | §§3, 6.1, projection, objectifs, intégrité |
| V4-04 | §§4–5, 6.2, scheduler, Stock dérivé |
| V4-05 | Payload = `reminder_id` + cible ; `revealNode` |
| V4-07 | §9 |
| V4-06 | Hors contrats ; suggestions de `interval_days` seulement |

Plan directeur : inchangé dans sa structure.

---

## 12. Critères d’acceptation (futurs)

**Métier (tests déterministes).** Action toujours liée ; projection suit rename/move ; pas de second nœud Biens ; objectif crée sans rappel et sans doublon d’origine ; changement / retrait d’objectif retire l’action d’origine si elle existe ; retrait manuel d’une action d’origine objectif conserve l’objectif sans recréation auto ; withdraw/delete refusés si actions dans le sous-arbre ; action sans rappel possible ; disable ≠ delete ; Stock 0 non schedulable ; reprise ⇒ nouvel intervalle si enabled ; unicité rappel Stock.

**Technique planification.** Après fire simulé / doc plugin : une récurrence 7 j reprogramme sans Dart ; cancel après disable ; restore purge+rebuild.

**Appareil (V4-04 / 07).** Permission ; livraison approximative matin ; J7 puis J14 sans ouverture (dans limites OS) ; navigation vers sous-ligne ; survie après reboot.
