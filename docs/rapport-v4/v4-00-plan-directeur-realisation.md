# V4-00 — Plan directeur de réalisation V4

**Statut documentaire :** historique. Les orientations incompatibles (Stock temporel spécialisé, dates métier, lots, états Accompli/Abandonné) sont remplacées par **V4-00-C1**. Ne pas utiliser ce rapport comme référence courante. Référence : `docs/invetory-v4.md`. Rapport : `docs/rapport-v4/v4-00-c1-recentrage-fonctionnel-plan-directeur.md`.

**Date :** 4 décembre 2026  
**Nature :** analytique, conceptuelle et documentaire — **aucune modification applicative**  
**Référence de départ :** `2.0.0+4098` / Motorola **6098** / SQLite **18** / sauvegarde format **2** · données **4** / socle +112 · ~4 skip · 0 fail  
**Blueprint actualisé :** `docs/invetory-v4.md` (Partie I orientations + Partie II réalisation)  
**Verdict :** **PLAN DIRECTEUR V4 PRÊT SOUS RÉSERVES**

---

## 1. Résumé exécutif

V4 prolonge la référence V3 par trois axes déjà orientés dans le blueprint : **Stock temporel**, **espace Actions**, **rappels / notifications transversales**, sans transformer Inventory en outil de productivité.

Le plan propose une architecture conceptuelle qui sépare intentions métier, informations temporelles, règles de rappel et planification OS ; un découpage en mandats **V4-01…V4-08** ; et une stratégie de validation adossée au socle permanent.

La faisabilité Drift / Flutter / arbre Option C est **démontrée** par V3. La faisabilité des notifications locales Android sous `targetSdk` 36 est **plausible mais non démontrée** dans le dépôt : une étude V4-01 est sur le chemin critique. Plusieurs arbitrages produit restent ouverts (lots Stock, sort des actions liées à un bien retiré, catalogue d’estimation, précision des alarmes).

Ce mandat n’autorise aucune implémentation.

---

## 2. Référentiel consulté

| Source | Usage |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Gouvernance, maturité, proportionnalité |
| `docs/Inventory-v3.md` §A–I | Référence courante V3 |
| `docs/invetory-v4.md` | Orientations fonctionnelles (Partie I conservée / enrichie) |
| `docs/testing.md` | Socle non-régression |
| Documents directeurs (Philosophy, Scientific-Foundations, UX-Principles, Onboarding) | Finalité, mémoire prospective, ergonomie — **sans inventer d’exigences** |
| `v3-final-01`, `v3-final-02` | Réception, référence, convention de noms proposée |
| `lib/core/domain/*`, `lib/core/database/`, `lib/core/backup/`, `lib/app/tree/*`, `main_navigation_screen.dart` | Fondations ciblées |
| `pubspec.yaml`, `AndroidManifest.xml`, `android/app/build.gradle.kts` | Dépendances actuelles ; `minSdk` 24, `targetSdk` 36 |
| Documentation Android (POST_NOTIFICATIONS, SCHEDULE_EXACT_ALARM) ; pub.dev `flutter_local_notifications` | Contraintes OS — **hypothèses** |

**Non entrepris :** audit général V3, renommage historique (GOV-02 abandonné), installation de dépendances.

---

## 3. Périmètre fonctionnel

### 3.1 A — Évolution temporelle du Stock

**Approuvé (blueprint) :** date d’achat/préparation, durée indicative, date limite, rappel facultatif ; champs non obligatoires ; date d’achat possible à l’acquisition depuis À acheter ; estimations locales modifiables ; pas de garantie alimentaire.

**Clarifications retenues comme lecture du blueprint (non nouvelles exigences) :**

- Distinguer date utilisateur, estimation, dérivée calculée, date fabricant saisie.
- Conserver l’identité produit (nœud Stock) ; le temporel enrichit, ne duplique pas.

**Ouvert :** acquisitions successives / lots / plusieurs dates pour un même produit — **ne pas trancher ici**.

**Existant utile :** `purchaseDate` (`yyyy-MM-dd`) existe déjà pour les **Biens** ; le Stock n’a pas encore d’attributs temporels équivalents. `acquireNeed` crée ou relie un produit Stock sans dater l’achat.

### 3.2 B — Espace Actions

**Approuvé :** 4ᵉ espace ; action = intention liée à un bien existant ; intitulé, échéance facultative, fréquence de rappel (défaut 7 j), état ; arbre par références de biens ; conservation des liens au renommage/déplacement ; pont possible depuis objectifs (Réparer) ; besoin À acheter optionnel ; rappel ≠ action récurrente.

**Ouvert :** sort des actions si bien retiré/supprimé ; actions elles-mêmes récurrentes ; modalités exactes objectif → action.

### 3.3 C — Rappels et notifications

**Approuvé :** rappels persistants jusqu’à accomplissement/abandon ; fréquence personnalisable ; report ponctuel ; unicité ; cloche transversale (pas 5ᵉ onglet) ; accès au contexte ; mécanisme commun Stock/Actions ; pas de pression d’engagement.

**Distinctions obligatoires :** intention ≠ échéance ≠ fréquence ≠ prochain rappel ≠ report ≠ état OS ≠ accomplissement. Fermer une notification ≠ accomplir.

### 3.4 Quatre espaces

| Espace | Responsabilité |
|---|---|
| Biens | Possessions, emplacements, valorisation, objectifs |
| Stock | Consommables + (V4) dimension temporelle |
| À acheter | Besoins et acquisitions |
| Actions | Intentions liées aux biens |
| Notifications | Attention transversale (section, non espace) |

Parcours illustratif Bien → intention → rappel → besoin → acquisition → réalisation → accomplissement : **possibilité**, non processus obligatoire.

---

## 4. Analyse ciblée des fondations V3

| Responsabilité | Composants | Attitude | Justification |
|---|---|---|---|
| Règles métier | `InventoryEngine` | **Étendre** | Source unique des transitions ; déjà Stock / acquisition / objectifs |
| Modèle nœuds | `InventoryNode`, `Nodes` schéma 18 | **Étendre** (Stock) + **compléter** (entité Actions) | Identité et hiérarchie stables ; Actions ne sont pas des nœuds d’espace classique |
| Espaces / racines | `InventorySpace`, `PermanentRoots` | **Étendre** | 4ᵉ espace UI ; racine Actions à définir (références biens ≠ 4ᵉ arbre de possessions) |
| Contrôleur arbre | `InventoryTreeController` | **Réutiliser / adapter** | Un contrôleur Actions branché sur intentions |
| Interaction arbre | `lib/app/tree/*` Option C | **Réutiliser** | Grammaire validée ; gestes Actions à spécifier sans nouveau geste non décidé |
| Navigation | `MainNavigationScreen` | **Adapter** | 4 onglets + cloche supérieure |
| Fiches | `InventoryCreationScreen`, inline sheets | **Étendre** | Champs temporels facultatifs ; fiche Action courte |
| Acquisition | `acquireNeed`, `PurchaseEvents` | **Étendre** | Date d’achat Stock à l’acquisition |
| Objectifs | `ItemObjective.repair` | **Réutiliser comme pont** | Ne pas fusionner objectif et action |
| Historique | écrans / ledgers existants | **Compléter si besoin** | Événements d’accomplissement optionnels |
| Sauvegarde | `lib/core/backup/*` données 4 | **Étendre payload** | Intentions + règles de rappel dans le snapshot |
| Notifications OS | — | **Nouvelle responsabilité** | Absente du `pubspec` et du manifeste |

**Non retenu :** reconstruction de l’arbre, refonte du moteur, cinquième espace, synchronisation, Windows dans V4.

---

## 5. Faisabilité technologique

### 5.1 Démontré dans Inventory

- Persistance Drift/SQLite, contraintes, transactions, réouverture (schéma 18).
- Dates civiles stockées en texte (`purchaseDate`).
- Identité stable sous renommage/déplacement.
- Navigation multi-espaces, arbre dense, formulaires progressifs.
- Sauvegarde versionnée et restauration avec journal interne.

### 5.2 Plausible, non démontré ici

| Sujet | Lecture | Source |
|---|---|---|
| Affichage notifications | Permission runtime `POST_NOTIFICATIONS` (API 33+) | Android Developers |
| Planification | `flutter_local_notifications` (candidat) ; permissions alarmes à déclarer côté app depuis v16 | pub.dev / README |
| Alarmes exactes | Sous Android 14+, `SCHEDULE_EXACT_ALARM` refusé par défaut pour la plupart des apps `targetSdk` ≥ 33 ; Inventory cible **36** | Android 14 behaviour changes |
| Repli | Alarmes inexactes / fenêtres ; dégradation gracieuse si permission refusée | Même doc Android |
| Boot / kill process | Réordonnancement au cold start + éventuel receveur | À prouver V4-01 |
| Doze / OEM | Délais possibles ; pas de SLA horloge | Limite plateforme |

**Recommandation technique (non exigence approuvée) :** traiter la précision **utile** (jour / créneau) comme contrat produit par défaut ; n’exiger les alarmes exactes que si un arbitrage utilisateur le demande, avec UX de permission et repli.

**Interdit par ce mandat :** installer une bibliothèque, modifier le manifeste, promettre une ponctualité que l’OS ne garantit pas.

### 5.3 Dates et fuseaux

Recommandation : ancrer les dates métier au **calendrier civil local** de l’utilisateur ; recalculer le prochain rappel après changement d’horloge / fuseau lorsque l’OS le signale ou au prochain lancement. Hypothèse à vérifier en V4-01.

---

## 6. Architecture conceptuelle

```text
[Données métier]
  nodes (Biens / Stock / À acheter)
  actions (intention → goodsId, titre, échéance?, état)
  temporal_stock (dates / durée / limite / origine estimation)
  reminder_rules (fréquence, snoozeUntil, nextAt, subject)

[Planificateur]
  lit reminder_rules → écrit/annule notifications OS (état technique)

[Présentation]
  Espace Actions | Fiches Stock | Cloche | Notification système
       └──────── navigation vers contexte ────────┘
```

**Invariants conceptuels :**

1. Une intention active ⇒ au plus une notification OS active (unicité).
2. Accomplissement / abandon ⇒ règle inactive + annulation OS.
3. Restauration backup ⇒ données métier d’abord, puis replanification.
4. Bien référencé par id ; pas de copie du sous-arbre Biens dans Actions.

Schéma SQLite définitif : **non produit** ici (V4-02).

---

## 7. Parcours représentatifs

1. **Ajouter une info temporelle** — fiche Stock existante ; champs optionnels ; estimation proposée puis éditable.
2. **Consulter un produit dont la date approche** — signal discret arbre/fiche ; entrée cloche.
3. **Enregistrer une intention** — depuis le bien (contexte) ou l’espace Actions ; fréquence 7 j par défaut.
4. **Retrouver l’intention** — Actions, sous le bien référencé (nom à jour).
5. **Recevoir un rappel** — notification unique ; tap → contexte.
6. **Reporter** — snooze ; fréquence inchangée.
7. **Accomplir / abandonner** — action explicite ; rappels cessent.
8. **Acquisition liée** — depuis l’intention, créer un besoin ; acquisition peut dater le Stock.

**Continuité V3 :** pas de saisie obligatoire superflue ; réutiliser densité et manipulation directe ; éviter formulaires longs.

**Décisions ergonomiques reportables :** organisation interne cloche ; matrice gestuelle Actions ; présentation des pastilles « bientôt / dépassé ».

---

## 8. Conséquences persistance et sauvegarde

| Donnée | Sauvegarde | Reconstructible |
|---|---|---|
| Intentions, états, liens bien | Oui | Non |
| Infos temporelles Stock | Oui | Calculs dérivés oui |
| Fréquence, report, prochain rappel métier | Oui | — |
| Ids / canaux notification OS | Non (ou jetables) | Oui après restore / boot |
| Journal restore interne | Non exporté (existant) | — |

**Évolution attendue :** schéma Drift > 18 ; `backupDataSchemaVersion` probablement **5** dès que le JSON change ; conserver lecture 1–4. Format framing **2** privilégié. Dev : reconstruction propre OK. Distribution : politique distincte, hors scope.

---

## 9. Découpage proposé des mandats

### V4-00 — Plan directeur (présent)

- **Besoin :** transformer les orientations en stratégie réalisable.
- **Périmètre :** documentaire uniquement.
- **Livrable :** blueprint actualisé + ce rapport.
- **Acceptation :** plan cohérent, distinctions claires, chemin critique, questions ouvertes recensées.
- **Vérification :** relecture référentiel ; pas de code.

### V4-01 — Étude notifications Android et arbitrages structurants

- **Besoin :** lever l’incertitude OS et les décisions produit bloquantes.
- **Périmètre :** spikes documentés / PoC jetable éventuel **si autorisé séparément** ; pas de feature produit.
- **Dépendances :** V4-00 validé.
- **Décisions préalables :** validation de ce plan ; éventuelle autorisation de PoC.
- **Réutilisation :** manifeste, cycle de vie app, moteur (lecture seule).
- **Livrable :** rapport go/no-go ; stratégie exact/inexact ; liste d’arbitrages tranchés ou options finalisées pour validation.
- **Acceptation :** contraintes Android écrites ; recommandation de repli ; 3–5 arbitrages structurants proposés avec options.
- **Vérification :** observation appareil pour PoC si autorisé ; sinon analyse documentaire + limites explicites.

### V4-02 — Contrats métier et modèle

- **Besoin :** source de vérité avant UI.
- **Périmètre :** modèle Actions, temporel Stock, règles de rappel ; schéma proposé ; impacts backup ; **sans** UI complète ni feature utilisateur finale.
- **Dépendances :** V4-01 (contraintes rappel) ; arbitrages indispensables (§15.1).
- **Réutilisation :** `InventoryEngine`, Drift, `backup_contract`.
- **Livrable :** spécification + migration/rebuild plan ; tests de contrat si implémentation partielle autorisée par le mandat futur.
- **Acceptation :** invariants écrits ; distinction métier/OS ; pas de 5ᵉ espace.
- **Vérification :** tests persistance ciblés lorsque le mandat l’autorise.

### V4-03 — Stock temporel utilisable

- **Besoin :** anticiper consommation / limite sans exhaustivité.
- **Périmètre :** champs facultatifs, estimation locale minimale, affichage, accroche rappel (métier) ; acquisition datée.
- **Dépendances :** V4-02.
- **Réutilisation :** fiches Stock, `acquireNeed`, arbre Stock.
- **Livrable :** capacité utilisable sur appareil.
- **Acceptation :** créer/modifier sans champs obligatoires ; estimation modifiable ; avertissement non-garantie alimentaire respecté dans les libellés.
- **Vérification :** tests métier + réception ciblée Stock.

### V4-04 — Espace Actions utilisable

- **Besoin :** mémoriser des intentions liées aux biens.
- **Périmètre :** navigation 4ᵉ espace ; CRUD ; association ; états accompli/abandonné ; conservation liens rename/move.
- **Dépendances :** V4-02.
- **Réutilisation :** Option C, contrôleurs, objectifs comme pont optionnel.
- **Livrable :** espace Actions opérationnel (rappels OS peuvent être stubs métier).
- **Acceptation :** créer/consulter/modifier/accomplir/abandonner ; bien non dupliqué ; rename conserve le lien.
- **Vérification :** tests domaine + parcours UI Motorola.

### V4-05 — Moteur de rappels et planification OS

- **Besoin :** réactiver sans planifier la vie de l’utilisateur.
- **Périmètre :** fréquences, report, unicité, arrêt, planification/replanification, permissions, repli.
- **Dépendances :** V4-01 ; V4-03 et/ou V4-04.
- **Livrable :** rappels effectifs Stock et/ou Actions.
- **Acceptation :** une notif active max par sujet ; report ≠ accomplissement ; restore replanifie.
- **Vérification :** tests déterministes règles + observation Android réelle.

### V4-06 — Cloche et accès contextuel

- **Besoin :** consultation transversale et accès au contexte.
- **Périmètre :** UI cloche ; liste ; badge ; navigation vers élément.
- **Dépendances :** V4-05.
- **Acceptation :** accessible depuis les 4 espaces ; pas d’onglet Notifications ; tap ouvre le bon contexte.
- **Vérification :** parcours utilisateur appareil.

### V4-07 — Intégrations croisées et sauvegarde

- **Besoin :** cohérence des espaces et intégrité exportable.
- **Périmètre :** pont Réparer→action ; action→À acheter ; backup données N+1 ; nettoyage mécanismes temporaires.
- **Dépendances :** V4-03…06.
- **Acceptation :** cycle illustratif réalisable sans être imposé ; archive restaure intentions + replanifie.
- **Vérification :** tests backup + réception ciblée.

### V4-08 — Stabilisation et réception

- **Besoin :** confiance d’usage sur le périmètre V4 livré.
- **Périmètre :** corrections issues de l’usage ; actualisation `Inventory-v3`/`testing`/références ; pas de scope creep.
- **Dépendances :** V4-07.
- **Acceptation :** parcours critiques reçus sur Motorola sous réserves documentées.
- **Vérification :** réception physique + socle vert.

### Chemin critique

```text
V4-00 ─► V4-01 ─► V4-02 ─┬─► V4-03 ─┐
                         └─► V4-04 ─┴─► V4-05 ─► V4-06 ─► V4-07 ─► V4-08
```

Étude **indispensable** avant engagement UI notifications : **V4-01**.

---

## 10. Dépendances et risques de séquence

| Risque | Impact | Mitigation |
|---|---|---|
| Refus `POST_NOTIFICATIONS` | Pas de rappel OS | Cloche in-app + copy explicite ; pas de harcèlement permission |
| Refus alarmes exactes | Dérive horaire | Contrat « créneau / jour » ; inexact par défaut |
| Trancher les lots trop tard | Remaniement modèle Stock | Arbitrage en V4-01/02 |
| Fusionner objectif et action | Confusion métier | Pont explicite, deux concepts |
| UI notifications avant contrats | Dettes / refontes | V4-02 avant V4-05/06 |
| Anticiper Windows/sync | Complexité inutile | Hors V4 ; éviter API non portables dans le métier |

---

## 11. Stratégie de validation

Réutiliser `docs/testing.md`.

| Domaine V4 | Niveau prioritaire |
|---|---|
| Transitions intention / temporel / rappel métier | Unitaire déterministe |
| FK, atomicité, réouverture | Persistance |
| Backup intentions + règles | Intégration codec/restore |
| 4ᵉ espace, cloche, gestes | Réception Motorola |
| Notification OS, permissions, boot | Observation Android (relative) |

Nouveaux tests **seulement** après contrats approuvés. Aucun test créé dans V4-00.

---

## 12. Questions ouvertes et recommandations

### 12.1 Indispensables avant implémentation modèle (V4-02)

#### A. Lots / plusieurs dates pour un produit Stock

| Option | Conséquence |
|---|---|
| **A1** Une date (ou jeu de dates) par nœud produit | Simple ; acquisitions successives écrasent ou ignorent l’ancienne date |
| **A2** Lots enfants sous le produit | Fidèle ; plus complexe UI/arbre |
| **A3** Reporter les lots ; V4 ne gère qu’une date courante | Livrable plus tôt ; dette assumée |

**Recommandation :** **A3** pour la première livraison V4, avec mention explicite dans l’UI que la date concerne la situation courante du produit — sauf besoin utilisateur contraire. *Non approuvé.*

#### B. Actions et bien retiré / supprimé

| Option | Conséquence |
|---|---|
| **B1** Bloquer retrait/suppression tant qu’actions actives | Intégrité forte ; friction |
| **B2** Abandonner ou accomplir en cascade (avec confirmation) | Cohérent ; destructif côté intentions |
| **B3** Conserver actions orphelines consultables | Mémoire ; UI « bien absent » |

**Recommandation :** **B2** avec confirmation listant les actions actives ; historique d’abandon si utile. *Non approuvé.*

#### C. Précision des rappels OS

| Option | Conséquence |
|---|---|
| **C1** Exact + permission spéciale | UX permission lourde ; risque refus |
| **C2** Inexact / créneau par défaut | Aligné Android 14+ ; suffisant mémoire |
| **C3** Exact optionnel avancé | Complexité |

**Recommandation :** **C2** comme contrat produit ; C3 plus tard si demandé. *Non approuvé.*

### 12.2 Reportables à un mandat ultérieur

- Catalogue précis des durées d’estimation (partir d’un jeu minimal en V4-03).
- Liste fermée des intervalles de rappel et durées de report.
- Layout détaillé de la section Notifications.
- Actions intrinsèquement récurrentes (hors scope rappel).
- Modalités fines objectif Réparer → action (proposer vs créer).
- Onboarding coach marks Actions/Notifications (document Onboarding : non mandaté).

### 12.3 Hypothèses techniques à vérifier (V4-01)

- Comportement boot + Doze sur Motorola de référence.
- Coût et licence du plugin retenu.
- Stratégie timezone / DST.
- Deep link depuis notification vers route Flutter.

### 12.4 Améliorations utiles / facultatives

- Badge numérique vs indicateur simple sur la cloche.
- Filtrage cloche par espace.
- Suggestions d’intitulés d’action selon objectif.
- Pilotes cuisine collective : **évaluation seulement**, pas de features spécialisées.

### 12.5 Décisions techniques ordinaires (pas d’arbitrage utilisateur)

Organisation des fichiers, détails Drift, choix d’API calendrier Dart, libellés de code, structure exacte des tests — traités professionnellement dans les mandats, sous les contraintes ci-dessus.

---

## 13. Risques et limites

- Notifications OS non garanties (OEM, économie d’énergie, permissions).
- Estimation de conservation ≠ sécurité alimentaire (risque juridique/UX si mal libellé).
- Charge cognitive si trop de rappels — unicité et fréquences sont des garde-fous, pas une preuve d’efficacité (fondements scientifiques : hypothèses, non résultats Inventory).
- Réserves V3 (SAF UI, politique de màJ distribuée) restent ouvertes et peuvent affecter une future distribution V4.
- Typo `invetory-v4.md` et convention de noms FINAL-02 non appliquée : bruit documentaire mineur.
- Ce plan ne certifie ni le calendrier ni l’absence d’anomalies futures.

---

## 14. Convention prospective de nommage

**Proposition pour `docs/rapport-v4/` :**

```text
v4-<mandat>[-cN]-<objet-kebab>.md
```

Fichier présent : `v4-00-plan-directeur-realisation.md`.

Séquence `NNNN-` optionnelle ultérieure (proposition FINAL-02) — **soumise à validation**, non appliquée rétroactivement. Historique `rapport-v3/` inchangé.

---

## 15. Frontières respectées

- Pas de 5ᵉ espace Notifications.
- Pas de gestionnaire de tâches généraliste.
- Pas de Windows / sync dans V4.
- Pas de dérive « cuisine collective ».
- Pas d’implémentation, schéma, dépendance, test, APK, commit dans ce mandat.

---

## 16. Fichiers modifiés

| Fichier | Action |
|---|---|
| `docs/invetory-v4.md` | Actualisé : bandeau, clarifications Partie I, Partie II plan de réalisation |
| `docs/rapport-v4/v4-00-plan-directeur-realisation.md` | Créé |
| `docs/Inventory-v3.md` §I + annexe arrêt | Pointeur vers V4-00 en attente de validation |

Aucun fichier `lib/`, test, Android, `pubspec`, référentiel permanent.

---

## 17. Verdict

### **PLAN DIRECTEUR V4 PRÊT SOUS RÉSERVES**

| Dimension | État |
|---|---|
| Cohérence du plan avec orientations Partie I | Satisfaisante |
| Faisabilité cœur métier Flutter/Drift/arbre | Démontrée (héritage V3) |
| Faisabilité notifications Android | Plausible, **non démontrée** — V4-01 |
| Décisions produit structurantes | **Encore ouvertes** (lots, sort des actions, précision rappel) — n’empêchent pas de valider la stratégie si l’utilisateur accepte de les trancher en V4-01/02 |
| Autorisation d’implémentation | **Non** |

Les réserves ne portent pas sur l’absence de stratégie, mais sur des arbitrages et une preuve OS encore nécessaires avant le premier mandat de réalisation applicative.

**Arrêt :** livrables produits. Pas de V4-01 ni d’implémentation sans validation utilisateur.
