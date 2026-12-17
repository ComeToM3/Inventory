# V4-RAP-04 — Consolidation et intégration des rappels contextuels dans Inventory

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04` (mandat reçu : `V4-RAP-04`)  
**Nature :** consolidation et plan d’intégration — **aucune** modification applicative, **aucun** prolongement de laboratoire, **aucun** nouveau lab  
**Base :** `v4-rap-02` ; `v4-rap-03` (D1–D6) ; `v4-rap-03-c1` ; `v4-rap-03-r01` ; `v4-rap-03-r02` (+ C1 install Motorola) ; `docs/v4-contrats-actions-rappels.md` ; référentiel opérationnel  
**Environnement cible :** Inventory (`io.github.cometom3.inventory`) — développement et qualification fonctionnelle  
**État code rappelé :** `ReminderAlarmController` (canal `inventory_reminders_v2` HIGH, `setOnlyAlertOnce`, `setAutoCancel(true)`, **sans** actions notif, **sans** ongoing/groupe/FSI/overlay) ; cloche J0–J2 ; SQLite vérité métier ; projection prefs + AlarmManager inexact  
**Statut :** plan d’intégration. Il ne remplace les contrats qu’après formalisation ultérieure. Il n’engage **pas** automatiquement chaque mandat de réalisation.

---

## Méthode et limites

| Source | Usage dans RAP-04 |
|---|---|
| RAP-02 | Diagnostic ruptures perceptibilité / dualité SQLite–prefs / absence d’actions notif |
| RAP-03 | Décisions D1–D6 + axes programmation / présentation / prise de connaissance |
| RAP-03-C1 | Présentation contextuelle adaptative ; transitions silencieuses ; arbitrages A–G |
| R01 / R02 | Preuves émulateur : socle notif, groupe, overlay lab, inférence, sobriété |
| R02-C1 | Lab installé sur Motorola ; qualification physique **utilisateur** (hors cet écrit) |
| Code Inventory | Mécanismes à préserver / réutiliser / enrichir |

**Conventions :** **Retenu pour intégration** · **Conditionnel** (preuves physiques / arbitrage) · **Écarté** · **À formaliser (contrat)** · **Hypothèse expérimentale ≠ garantie produit**.

**Interdits du mandat :** pas de code ; pas de lab ; pas d’exposition à l’utilisateur de « modes » FSI/overlay/notif comme choix de fonctionnement ; pas de surveillance permanente ; pas de relance sensorielle hors nouvelle échéance.

---

## 1. Acquis retenus (exploitables dans Inventory)

### 1.1 Décisions produit déjà validées (RAP-03)

| Id | Acquis | Portée intégration |
|---|---|---|
| **D1** | Perceptibilité à l’échéance (heads-up, son, vibration, lockscreen si OS) | Émission + accompagnement config |
| **D2** | Pas de relance parce que non consulté ; nouvelle échéance peut réalerter | Orchestration native |
| **D3** | Cloche = non consultés (au-delà de J0–J2) | Domaine + UI cloche |
| **D4** | Consulter · Reporter · Vu ; dismiss ≠ Vu | Actions notif + pont métier |
| **D5** | Diagnostic, deep-links, essai, config guidée | Paramètres |
| **D6** | Exacte = étude / option ultérieure, pas adoption obligatoire | Hors chemin critique |

### 1.2 Conception contextuelle (C1) — retenue sans modes utilisateur

Une **même intention** (rappel dû non pris en connaissance) se présente selon le contexte téléphone **observé**, sans que l’utilisateur choisisse une techno :

| Contexte | Présentation cible Inventory | Filet |
|---|---|---|
| Échéance | Alerte sensorielle **1×** si autorisée | Cloche |
| Écran éteint | Sensoriel seul à l’échéance | Notif en shade au réveil |
| Verrouillé | Notif native lockscreen **si** réglage OS | Shade / cloche |
| Interactif | Surface flottante unifiée **si** capacité OS | Ongoing + groupe + cloche |
| Transitions (ON/OFF/unlock) | Refresh **silencieux** | — |
| Multi-rappels | Ensemble unifié (groupe natif ± flottant) | Cloche |
| Dans Inventory | Cloche / pastille (D3) | — |

### 1.3 Preuves lab directement exploitables (R01/R02)

| Capacité | Niveau | Exploitation Inventory |
|---|---|---|
| Notif HIGH + son/vibration canal + `onlyAlertOnce` | **Démontré** émulateur | Socle d’émission à porter |
| Ongoing + groupe + summary + actions | **Démontré** lab | Continuité process-mort + multi-rappels |
| Sensoriel **uniquement** sur trigger d’échéance | **Démontré** (logique + émulateur) | Invariant D2 |
| Snapshot Power/Keyguard/capacités au tir | **Démontré** | Orchestrateur natif au `onAlarmFired` |
| Perception runtime SCREEN_* **si pending** | **Démontré** | Option process-vivant ; pas de polling |
| UsageStats grossier ponctuel | **Démontré** (borné) | Option de rattrapage ; jamais « Vu » |
| Overlay TYPE_APPLICATION_OVERLAY | **Démontré** lab (process vivant) | **Secondaire** produit |
| FSI hint posé | **Démontré** intent ; UX OEM **non** garantie | **Conditionnel** |
| Repli exacte → inexacte | **Démontré** | Aligné D6 |
| Sans pending → pas de perception | **Démontré** | Invariant sobriété |

### 1.4 Mécanismes Inventory à préserver / réutiliser / enrichir

| Mécanisme existant | Action |
|---|---|
| SQLite `reminders` + `ReminderPolicy` (grille, snooze, sticky) | **Préserver** ; enrichir état de prise de connaissance (D3) |
| `ReminderScheduler` / reconcile / backup (alarmes exclues) | **Préserver** |
| `ReminderAlarmController` + Receiver + LifecycleReceiver + Store prefs | **Réutiliser** comme cœur d’émission ; **enrichir** présentation / actions / attention |
| Canal `inventory_reminders_v2` | **Préserver** si HIGH+son effectifs ; vibration / éventuelle migration canal selon D1 |
| Navigation payload `reminder_id` | **Réutiliser** pour Consulter |
| Cloche / bulle / pastille | **Enrichir** membership D3 ; libellés selon arbitrage G |
| `snoozeReminder` in-app | **Réutiliser** pour Reporter (durée à figer) |
| MethodChannel permission notif / essai démo | **Enrichir** vers D5 (diagnostic + parcours guidé) |
| Laboratoires R01/R02 | **Ne pas prolonger** ; référence historique uniquement |

---

## 2. Limites restantes (ne pas garantir en produit)

| Limite | Origine | Conséquence d’intégration |
|---|---|---|
| Heads-up / son / vibration OEM | RAP-02, R02 | Affirmer l’émission, pas la perception garantie |
| Lockscreen notifs **global** souvent off (Motorola) | RAP-02 | Deep-link + cloche ; pas de forçage |
| Durée FSI / HUN prolongé | R02 (intent ≠ UX) | Intégrer FSI seulement comme **tentative silencieuse** derrière consentement ; dégradé notif |
| Overlay multi-apps / batterie OEM | R02 émulateur | Ne pas en faire le socle ; candidat **après** échec FSI + réception physique |
| Process mort | Documenté + R02 | Continuité = **notifications** ; pas d’overlay/runtime |
| Dualité SQLite ↔ prefs alarmes | RAP-02 | Pont D4 doit survivre au kill (file native + reconcile) |
| Qualification physique lab Motorola | R02-C1 préparé ; réception utilisateur hors RAP-04 | Tranches flottantes **conditionnelles** aux retours utilisateur |
| Exacte | D6 / R01 | Option ultérieure, pas prérequis |

---

## 3. Arbitrages A–G — **tranchés par V4-RAP-04-C1**

Les recommandations provisoires de ce rapport (ex. Consulter n’acquitte pas ; Reporter = 1 j) sont **remplacées** par les décisions formalisées dans `v4-rap-04-c1` et `docs/v4-contrats-actions-rappels.md` (§4.6, §4.9–§4.11, §5.2, §10.1).

| # | Décision définitive (C1) |
|---|---|
| **A** | Ouverture effective de la fiche = acquittement (pas de confirmation) |
| **B** | Report en **minutes**, journée civile courante seulement (5/10/15/30/60 + perso. sans lendemain) ; sensoriel autorisé à la reprise |
| **C/D** | Comportements de présentation formalisés **sans** priorité tech ni modes utilisateur |
| **E** | Exacte **optionnelle** + repli inexact ; hors chemin critique initial |
| **F** | Clear shade ≠ acquittement ; restitution silencieuse admissible ; pas de boucle ni sensoriel du clear |
| **G** | Cloche = dus non vus **sans** plafond J2 ; une entrée par rappel |

Tout autre choix UI/tech non listé relève des mandats d’intégration.

---

## 4. Contrats à consolider (avant / avec les premières tranches)

Document cible : `docs/v4-contrats-actions-rappels.md` (et références croisées blueprint si besoin).

| Zone | Contenu à formaliser |
|---|---|
| **Axes d’état** | Programmation ⊥ présentation OS ⊥ prise de connaissance |
| **D3** | Critère cloche = dû + enabled + hors report + **non vu** pour l’occurrence courante ; champs `attention_*` (ou équivalent) ; fin de membership au Vu / Reporter / disable / delete |
| **D2** | Interdiction relance hors nouvelle échéance ; règle cancel+notify (ou équivalent) pour réalerter une nouvelle occurrence |
| **D4** | Sémantique Consulter / Reporter / Vu ; dismiss ≠ Vu ; pont natif → SQLite avec survie kill |
| **Présentation** | Une intention, surfaces adaptatives **internes** ; pas de modes techniques exposés ; multi-rappels = ensemble unifié |
| **Dégradé** | Permission refusée, canal abaissé, DND, lockscreen off, FSI/overlay indisponibles → cloche + diagnostic |
| **Sobriété** | Pas de perception / UsageStats sans rappel en attente de prise de connaissance |
| **Hors contrat jusqu’à arbitrage E** | Exacte obligatoire |
| **J0–J2** | Ne plus être le **seul** critère de membership cloche (âge d’occurrence peut rester libellé si utile) |

Les contrats actuels (grille, Actions-only, backup, sticky consultation) restent **préservés** sauf remplacement explicite ci-dessus.

---

## 5. Architecture d’intégration cible (Inventory)

```text
Échéance AlarmManager (inexact, repli)
  → ReminderAlarmReceiver
  → Orchestrateur natif (enrichissement de ReminderAlarmController)
       · lit projection + (dès D3) état attention
       · snapshot contexte / capacités (CERTAIN)
       · plan adaptatif interne (pas de mode UI)
       · émet / met à jour ensemble notif (groupe, ongoing, onlyAlertOnce)
       · alerte sensorielle seulement si nouvelle échéance
       · optionnel : FSI hint / overlay si consentis et pertinents
  → Actions notif → file native → SQLite (Vu / Reporter / Consulter)
  → Cloche Inventory (membership non vu)
```

**Principes :**

1. La **notification système** est le filet process-mort.  
2. Le flottant est un **renforcement** conditionnel, jamais le seul porteur d’intention.  
3. Aucun réglage utilisateur du type « Choisir overlay / FSI / notif ».  
4. Hypothèses lab non confirmées sur Motorola = chemins **dégradables**, pas d’exigences absolues.

---

## 6. Plan d’intégration progressif

Chaque tranche est un **mandat de réalisation distinct**, qualifiable dans Inventory en usage normal (appareil utilisateur). Ordre imposé par les dépendances métier.

### Tranche 0 — Formalisation et arbitrages

| | |
|---|---|
| **Objet** | Valider A–G ; mettre à jour les contrats §4 ; figer le vocabulaire (non vu / ensemble d’attention) |
| **Livrable** | Contrats à jour + décisions tracées |
| **Qualification** | Relecture propriétaire |
| **Ne fait pas** | Code produit |

### Tranche 1 — Domaine D3 (prise de connaissance) + cloche

| | |
|---|---|
| **Objet** | État « non vu » en SQLite ; membership cloche ; pastille ; fin d’attention (Vu in-app, Reporter, disable, delete) ; migration / backup |
| **Réutilise** | `ReminderPolicy`, cloche, `InventoryEngine` |
| **Qualification** | Créer rappel dû → apparaît cloche au-delà de J2 si non vu ; Vu → disparaît ; récurrence avance sans vider l’attention de l’occurrence courante selon contrat |
| **Dépend** | Tranche 0 (A, G a minima) |

### Tranche 2 — Émission perceptible D1/D2 (socle notif)

| | |
|---|---|
| **Objet** | Vibration canal (ou migration canal si figé) ; `ongoing` ; alerte 1× à nouvelle échéance (cancel+notify si besoin) ; pas de relance hors grille ; `onlyAlertOnce` sur refresh |
| **Réutilise** | `ReminderAlarmController`, canal v2 |
| **Qualification** | Tir réel : son/vibration/heads-up si OS le permet ; second refresh silencieux ; nouvelle échéance réalerte |
| **Dépend** | Tranche 1 recommandée (pour lier présentation à « non vu ») ; possible en parallèle technique stricte si attention déjà définie |

### Tranche 3 — Actions D4 + pont natif

| | |
|---|---|
| **Objet** | Actions Consulter / Reporter / Vu sur notif ; file native survivant au kill ; sync SQLite ; dismiss ≠ Vu |
| **Réutilise** | Payload navigation ; `snoozeReminder` |
| **Qualification** | Depuis shade : Consulter ouvre la bonne action sans auto-Vu (si A) ; Vu retire notif + cloche ; Reporter 1 j |
| **Dépend** | Tranches 1–2 ; arbitrages A–B |

### Tranche 4 — Ensemble multi-rappels (groupe)

| | |
|---|---|
| **Objet** | Groupe natif + summary pour l’ensemble d’attention ; actions par item ; une présentation cohérente |
| **Réutilise** | Preuve R01/R02 |
| **Qualification** | 2–3 rappels dus : perception d’ensemble, pas N HUN chaotiques |
| **Dépend** | Tranche 3 |

### Tranche 5 — Adaptation contextuelle (interne) + flottant conditionnel

| | |
|---|---|
| **Objet** | Snapshot contexte au tir ; refresh silencieux si process vivant et pending ; tentative FSI **sans** UI mode ; overlay **seulement** si arbitrage D et réception défavorable FSI |
| **Réutilise** | Logique AdaptivePresenter / R02 (portage, pas lab) |
| **Qualification** | Unlock sans second bip ; écran éteint à l’échéance ; autre app : maintien ou dégradé documenté |
| **Dépend** | Tranche 4 ; retours physiques utilisateur (lab déjà installé R02-C1 ou parcours Inventory) ; arbitrages C/D/F |

### Tranche 6 — D5 Paramètres et configuration guidée

| | |
|---|---|
| **Objet** | Diagnostic capacités (notif, canal, DND, lockscreen, FSI, overlay, exacte) ; deep-links ; notif d’essai non métier ; parcours guidé **sans** auto-grant |
| **Réutilise** | MethodChannel permission / démo |
| **Qualification** | Utilisateur comprend pourquoi un rappel est silencieux et comment corriger |
| **Dépend** | Tranches 2–3 ; utile en parallèle de 5 |

### Tranche 7 — Options tardives (non bloquantes)

| | |
|---|---|
| **Objet** | Exacte consentie avec repli (E) ; UsageStats ponctuel borné pour occasions PROBABLE |
| **Condition** | Socle 1–6 stable ; besoin réel démontré |
| **Écarte** | Polling ; surveillance d’apps ; exacte obligatoire |

---

## 7. Matrice objectif mandat → tranche

| Objectif V4-RAP-04 | Tranche |
|---|---|
| Perceptibilité à l’échéance | 2 (+ 6) |
| Présentation flottante persistante | 5 (conditionnel) ; filet 2–4 |
| Adaptation au contexte Android | 5 |
| Continuité jusqu’à intervention | 2–4 (notif) ; 1 (cloche) ; 5 (flottant) |
| Regroupement des rappels en attente | 4 |
| Consulter / Reporter / Vu | 3 |
| Conservation non consultés (cloche) | 1 |
| Accompagnement autorisations | 6 |
| Sobriété et dégradé | transversal 1–6 ; invariant « pas de perception sans pending » |

---

## 8. Qualification dans Inventory (conditions normales)

Remplace la logique « modes lab » par des **parcours utilisateur** :

1. Configurer un rappel Actions ; attendre ou avancer une échéance réelle.  
2. Observer perceptibilité (si permissions OK) et présence cloche.  
3. Utiliser actions notif puis vérifier cohérence cloche / fiche.  
4. Plusieurs rappels dus → ensemble.  
5. Éteindre / verrouiller / changer d’app → pas de second bip ; continuité shade/cloche.  
6. Paramètres : diagnostic et deep-links si un maillon OS bloque.

Le lab Motorola peut servir de **référence comparative** pendant la tranche 5, sans être prolongé ni présenté comme produit.

---

## 9. Risques et garde-fous

| Risque | Garde-fou |
|---|---|
| Surpromettre FSI/overlay | Contrats en « meilleur effort » + dégradé cloche |
| Double vérité prefs / SQLite | File d’ops native + reconcile ; tests kill immédiat après Vu/Reporter |
| Relances involontaires | Interdit hors nouvelle échéance ; tests onlyAlertOnce |
| Modes techniques exposés | Aucune UI « Choisir FSI/Overlay » |
| Périmètre lab qui fuit | Pas de nouveau lab ; pas d’intégration du package `inventorylab` |
| Exacte prématurée | Tranche 7 seulement |

---

## 10. Verdict

### **PLAN D’INTÉGRATION ÉTABLI — SOCLE NOTIF + D3/D4 PRIORITAIRES — FLOTTANT CONDITIONNEL — RÉALISATION PAR TRANCHES — CODE NON MODIFIÉ**

V4-RAP-04 recentre le chantier sur Inventory. Les acquis D1–D6 et les preuves lab de **notification persistante groupée, alerte à l’échéance seule, sobriété sans pending** sont retenus comme socle d’intégration. FSI et overlay restent des renforcements **conditionnels**, non exposés comme modes. La séquence 0→7 permet une qualification progressive en usage normal. Les laboratoires ne sont plus prolongés. Aucune modification applicative dans ce mandat.

**Prochaine étape attendue (hors engagement automatique) :** tranche 0 (arbitrages A–G + contrats), puis tranche 1.

**Arrêt.**
