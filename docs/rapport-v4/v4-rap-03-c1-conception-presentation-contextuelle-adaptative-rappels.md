# V4-RAP-03-C1 — Conception de la présentation contextuelle adaptative des rappels

**Date :** 15 décembre 2026  
**Identifiant :** `v4-rap-03-c1` (mandat reçu : `V4-RAP-03-C1`)  
**Nature :** conception analytique — **aucune** implémentation, prototype, modification de contrats normatifs, de données, de permissions ni de paramètres Android  
**Base :** `v4-rap-03` ; `v4-rap-02` ; décisions D1–D6 ; `docs/v4-contrats-actions-rappels.md` ; référentiel opérationnel ; dépôt courant (`2.0.0+6174`)  
**Appareil de référence :** Motorola Moto G24 Power · Android 14 (constats RAP-02)  
**Statut :** prolongement de conception. Ne remplace pas les contrats. N’engage **ni** V4-RAP-04 **ni** aucune réalisation.

---

## Méthode et limites

| Zone | Usage |
|---|---|
| V4-RAP-03 | Acquis D1–D6, bannière, configuration guidée, alarmes exactes |
| Android (doc) | Notifications / groups ; heads-up ; FSI ; overlays ; FGS `specialUse` ; broadcasts écran ; alarmes exactes ; politiques Play |
| Existant Inventory | `ReminderAlarmController`, cloche, projection prefs, `SettingsScreen` |

**Interdits du mandat :** surveillance des apps utilisées ; analyse d’habitudes ; IA ; relances hors grille ; détournement de mécanismes destinés à d’autres usages (ex. `MessagingStyle` conversationnel comme faux « chat ») ; contournement des surfaces protégées ; engagement de réalisation.

**Convention :** **Documenté** = API / politique officielle ; **Hypothèse** = plausible non prouvée sur Motorola ; **À qualifier** = nécessite expérience isolée ; **Retenu (conception C1)** = proposition pour validation.

---

## 1. Intention et principe

Un rappel est une **intention unique** confiée à Inventory. Entre l’échéance et l’intervention explicite (Vu / Reporter / désactivation / suppression), cette intention peut être **présentée** sous plusieurs formes selon le contexte du téléphone. Ces formes ne sont pas des rappels distincts.

Axes orthogonaux (préservés de RAP-03) :

| Axe | Rôle |
|---|---|
| Programmation (grille / report) | Indépendante de la présentation et du « Vu » |
| Présentation contextuelle | Adaptative ; **sans** relance sonore/vibratoire aux transitions de contexte |
| Prise de connaissance | Explicite seulement |

---

## 2. Continuité contextuelle — comportement cible

| Situation | Comportement cible | Nature de la surface |
|---|---|---|
| Téléphone en cours d’utilisation (déverrouillé, interactif) | Bannière / surface flottante **persistante** tant que non traité | Flottante |
| Téléphone verrouillé | Notification native sur écran verrouillé (si autorisé système) | Native lockscreen |
| Écran éteint | À l’**échéance** : son + vibration (si autorisés) ; pas d’UI visible | Sensoriel seul |
| Déverrouillage | Présentation du / des rappel(s) **non consulté(s)** sans nouvelle alerte sensorielle | Flottante et/ou shade |
| Changement d’application | Maintien de la surface flottante | Flottante |
| Nouveau verrouillage | Conservation de l’état d’intention (non vu) ; surface adaptée au verrouillage | Native / état métier |
| Plusieurs rappels en attente | **Une** surface flottante unifiée, identités et commandes individuelles | Flottante unifiée |
| Ouverture d’Inventory | Récupération via la **cloche** (D3) ; surfaces OS peuvent se retirer ou rester selon intervention | Cloche |

**Retenu :** les transitions (éteint → allumé, verrouillé → déverrouillé, app A → app B) **ne** déclenchent **pas** de second son/vibration. Seule l’**échéance de programmation** (ou une nouvelle case de grille, D2) autorise l’alerte sensorielle.

---

## 3. Orchestration contextuelle

### 3.1 Responsabilité proposée

Introduire (conception) un **orchestrateur de présentation** côté natif Android — prolongement de `ReminderAlarmController` / store, **hors** moteur métier Dart :

| Entrées | Sorties |
|---|---|
| Ensemble des rappels « attention due » (non vu + dû) | Choix de surface(s) actives |
| Instant d’échéance / dernière alerte sensorielle | Post / update / cancel notification(s) |
| Contexte téléphone **observable** au moment du traitement | Afficher / masquer overlay (si chemin retenu) |
| Capacités : notif, canal, FSI, overlay, keyguard | Mode dégradé explicite |
| Actions utilisateur (Consulter / Reporter / Vu / clear) | Propagation multi-surfaces + pont métier |

**Ne pas** observer : package au premier plan, historique d’usage, contenu d’autres apps.

### 3.2 Contextes observables (sans surveillance d’apps)

| Signal | API typique | Disponibilité si Inventory est mort |
|---|---|---|
| Échéance | `AlarmManager` → `ReminderAlarmReceiver` | **Oui** (chemin actuel) |
| Écran interactif | `PowerManager.isInteractive()` | Au réveil par alarme : **oui** dans le receiver |
| Verrouillage | `KeyguardManager.isKeyguardLocked()` | Au réveil par alarme : **oui** |
| `ACTION_SCREEN_ON` / `OFF` / `USER_PRESENT` | Receivers **runtime** (`registerReceiver`) | **Non** fiable via manifeste (limites API 26+) ; si process cached, différé (API 14) — **Documenté** |
| Capacités notif / canal / FSI / overlay | `NotificationManager`, `Settings.canDrawOverlays`, etc. | Oui à la demande |

**Conclusion d’orchestration :** la continuité lorsque le process est mort doit s’appuyer prioritairement sur des **surfaces système persistantes** (notifications), pas sur une écoute continue écran/verrouillage. Les transitions déverrouillage → bannière flottante custom exigent soit que le process soit déjà vivant, soit un mécanisme qui le réveille **sans** détourner un usage étranger.

### 3.3 Machine d’états de présentation (par intention)

Pour chaque rappel `needsAttention` :

```text
                    ┌─────────────────────────┐
   échéance + alerte│  ALERTÉ (sensoriel 1×)  │
 ──────────────────►│  + présentation selon   │
                    │  contexte courant       │
                    └───────────┬─────────────┘
                                │ transitions contexte
                                │ (silencieuses)
                    ┌───────────▼─────────────┐
                    │  EN ATTENTE VISIBLE     │
                    │  (surface adaptée)      │
                    └───────────┬─────────────┘
              Vu / Reporter / désactivation / suppression
                                │
                    ┌───────────▼─────────────┐
                    │  RETIRÉ DES SURFACES OS │
                    │  (cloche selon D3)      │
                    └─────────────────────────┘
```

États de **contexte téléphone** (orthogonal) : `INTERACTIF` | `VERROUILLÉ` | `ÉTEINT`.  
Mapping cible :

| Contexte | Présentation préférée | Dégradé |
|---|---|---|
| `ÉTEINT` à l’échéance | Son + vibration | Silencieux matériel / DND |
| `VERROUILLÉ` | Notif lockscreen | Lockscreen global off (RAP-02) → shade seulement au déverrouillage |
| `INTERACTIF` | Surface flottante unifiée persistante | Heads-up bref + ongoing shade ; ou FSI ; ou overlay si autorisé |

### 3.4 Mécanismes Inventory réutilisables

| Existant | Rôle dans C1 |
|---|---|
| `ReminderScheduleStore` + alarmes | Déclenchement ; liste des intentions actives OS |
| `ReminderAlarmReceiver` | Point d’entrée échéance ; calcul contexte au tir |
| Contenu action/bien (V4-12) | Identité dans toutes les surfaces |
| Cloche / pastille / D3 (RAP-03) | Filet in-app ; ouverture Inventory |
| Actions D4 | Mêmes commandes sur surface unifiée et enfants |
| D5 Paramètres | Capacités + essais par situation |

---

## 4. Étude comparative des technologies (réexamen RAP-03)

### 4.1 Matrice situation × mécanisme

Légende : **●** satisfait bien · **◐** partiel / conditionnel · **○** insuffisant · **✗** inadapté / interdit par mandat

| Situation cible | Notif HIGH + ongoing | Groupe de notifs + summary | FSI (HUN prolongé, sans Activity forcée) | Overlay `TYPE_APPLICATION_OVERLAY` (+ FGS si besoin) |
|---|---|---|---|---|
| Utilisation → bannière persistante | ◐ (HUN court puis shade) | ◐ (summary flottant variable OEM) | ●/**À qualifier** | ● si permission + process |
| Verrouillé → notif lockscreen | ● si réglage OS | ● | ◐ | ○ / fragile |
| Écran éteint → son/vibration | ● à l’échéance | ● | ● | ✗ (pas nécessaire) |
| Déverrouillage → présenter non consultés | ◐ shade déjà là ; pas de « re-show » flottant auto | ◐ | ◐/**À qualifier** | ● **si** process écoute `USER_PRESENT` |
| Changement d’app → maintien flottant | ○ HUN disparaît | ○ | ●/**À qualifier** | ● |
| Re-verrouillage → conserver état | ● état notif + métier | ● | ● | ◐ (overlay souvent masqué) |
| Plusieurs rappels → une surface | ○ (N notifs) | ● groupe / summary | ◐ | ● liste custom |
| Inventory ouvert → cloche | ● (indépendant) | ● | ● | ● (retirer overlay) |
| Process Inventory tué | ● OS conserve notifs | ● | ● | ○ sans FGS / réveil |
| Énergie | Faible | Faible | Moyen | Élevé |
| Play / permissions | Standard | Standard | `USE_FULL_SCREEN_INTENT` spécial | `SYSTEM_ALERT_WINDOW` + FGS `specialUse` + déclarations |
| Détournement d’usage | Non | Non | Risque si FSI = faux appel/alarme | Risque « draw over apps » permanent |

### 4.2 Capacités documentées vs hypothèses vs qualification

| Sujet | Documenté | Hypothèse Motorola | À qualifier expérimentalement |
|---|---|---|---|
| HUN durée courte puis shade | Oui | Comme AOSP | Timing réel Moto G24 |
| Ongoing visible après unlock | Oui | Oui si notif non clear | Confirmé |
| Lockscreen off = pas de notif verrouillée | Observé RAP-02 | — | Essai après activation manuelle |
| FSI → HUN persistant si permission | API 33+ | OEM peut différer | **Prioritaire** |
| `SCREEN_*` / `USER_PRESENT` sans process vivant | Non fiable (manifeste + cached) | — | Confirmer inutilisable pour orchestration morte |
| Overlay multi-apps | Oui avec SAW | Gestuelle / coupure OEM | Stabilité + batterie + unlock |
| Groupe notifs = « une surface » | Shade groupé oui ; flottant unique **non garanti** | Summary peut heads-up | Perception « une bannière » |
| Exact alarm démarre le cycle à l’heure | Oui avec permission | Fenêtre ±0 vs ±1 h | Comparer démarrage du cycle présentation |

### 4.3 Révision des conclusions techniques RAP-03

| Conclusion RAP-03 | Statut C1 |
|---|---|
| Socle notif HIGH + ongoing + alerte à l’échéance | **Préservé** — socle non négociable |
| Pas de `FLAG_INSISTENT` / pas de relance hors grille | **Préservé** |
| Overlays « non retenus comme primaire » | **Révisé** : écartés comme *seul* socle, mais **réévalués** comme candidat pour la bannière flottante multi-apps + multi-rappels — pertinence fonctionnelle réelle ; coût permissions/FGS/Play **élevé** ; décision après qualification |
| FSI optionnel pour HUN prolongé | **Préservé et renforcé** comme candidat natif prioritaire pour « flottant pendant navigation » **sans** overlay |
| Une notif / rappel, pas d’agrégat | **Révisé** : le besoin C1 impose une **surface unifiée** multi-rappels → groupe natif (+ enfants identitaires) et/ou panneau overlay unique |
| Exact alarms non adoptées | **Complété** : voir §7 — exacte **utilisateur** avec repli inexact devient option stratégique du *démarrage* du cycle ; toujours **sans adoption** ici |

**Ne pas écarter l’overlay pour seule complexité :** il est le mécanisme le plus aligné sur « une bannière flottante maintenue entre apps + liste multi-rappels ». Il est en tension avec sobriété, énergie, FGS `specialUse` (déclaration Play + vidéo), restrictions Android 15 (SAW n’exempte plus librement le démarrage FGS sans fenêtre overlay déjà visible), et lockscreen. **Verdict C1 :** candidat **secondaire**, admissible seulement si FSI + groupes notifs échouent la qualification fonctionnelle de la bannière persistante.

**Ne pas détourner :** `MessagingStyle` (conversations), `setAlarmClock` UI système comme faux réveil, accessibilité abusive, notification listener pour espionner d’autres apps.

---

## 5. Présentation unifiée

### 5.1 Surfaces et cohérence

| Surface | Contenu | Commandes | Retrait |
|---|---|---|---|
| Sensoriel (échéance) | — | — | Unique à l’échéance |
| Lockscreen / shade | Action + bien ; évent. résumé N | Consulter / Reporter / Vu (par item) | Vu / Report / désactivation |
| Bannière flottante unifiée | Liste des non consultés | Par ligne : Consulter / Reporter / Vu | Idem ; vide ⇒ disparaît |
| Cloche Inventory | Même ensemble `needsAttention` (D3) | Existantes + Vu | Idem |

**Invariant :** une intervention (ex. Vu sur l’item X) met à jour **toutes** les surfaces : cancel/update notif enfant, refresh summary / overlay, refresh cloche au prochain peuplement.

**Préservé :** Vu ≠ réalisation de l’action ; dismiss shade ≠ Vu (RAP-03).

### 5.2 Surface flottante multi-rappels — options

| Option | Description | Fit « une surface » | Identité + actions | Retenu C1 |
|---|---|---|---|---|
| **G1** Groupe notifs + summary ongoing | Enfants = 1 rappel ; summary = « N rappels » | ◐ (groupe shade ; flottant OEM) | ● | **Socle unifié natif** |
| **G2** Une seule notif InboxStyle / custom | Liste dans un post | ● shade / HUN unique | ◐ actions par ligne limitées | Complément si actions custom insuffisantes |
| **G3** Overlay unique liste | Panneau Inventory | ● flottant vrai | ● | **Candidat** si G1/FSI insuffisants |
| **G4** N HUN indépendants | RAP-03 initial | ✗ | ● | **Écarté** pour le cible C1 multi |

**Retenu (conception) :**

1. Toujours maintenir la vérité « ensemble des non consultés » dans le store de présentation.  
2. **Présentation native unifiée :** groupe `inventory_attention` + summary ongoing ; enfants avec Consulter / Reporter / Vu ; `GROUP_ALERT_*` réglé pour qu’une **nouvelle** échéance alerte une fois sans réalerter le groupe entier à chaque refresh silencieux.  
3. **Flottant pendant navigation :** tenter FSI sur le **summary** (ou l’item le plus récent) sans lancer d’Activity — **À qualifier**.  
4. Si échec fonctionnel : overlay liste (G3) derrière consentement SAW (+ FGS minimal strictement lié à la fenêtre visible).  
5. Ouverture Inventory : retirer overlay ; cloche = même ensemble.

### 5.3 Transitions sans relance

| Transition | Action orchestrateur |
|---|---|
| `ÉTEINT` → `VERROUILLÉ` (allumage) | Aucune alerte ; laisser notif lockscreen / shade |
| `VERROUILLÉ` → `INTERACTIF` | Refresh silencieux : promouvoir surface flottante si capacité ; **pas** de son/vibration |
| App switch | Aucun post sensoriel |
| Re-verrouillage | Masquer overlay ; conserver notifs / état `needsAttention` |
| Nouvelle échéance d’un rappel | Alerte 1× + update enfant + summary |

---

## 6. Configuration guidée (prolongement D5)

### 6.1 Conditions par capacité

| Capacité | Inventory peut établir | Consentement / deep-link | Manuel | Essai |
|---|---|---|---|---|
| Permission notif | Demande runtime | Réglages app | — | Notif d’essai |
| Canal HIGH + son + vibration | Création / migration canal | Page canal | — | Essai perceptibilité |
| Lockscreen | — | Aide | Réglage global | Essai écran verrouillé |
| DND | Détection partielle | Réglages DND | Exceptions | Essai sous DND |
| FSI | Détection `canUseFullScreenIntent` | Page accès spécial | — | Essai HUN prolongé |
| Overlay | — | « Afficher par-dessus » | — | Essai bannière multi-apps |
| Exact alarm (si un jour) | — | Alarmes & rappels | — | Comparer heure tir |
| Batterie / OEM | Détection partielle | Deep-links sobres | Gestes Motorola | Texte + essai alarme différée |

### 6.2 Parcours guidé étendu

1. Synthèse : « Présentation des rappels » — OK / partiel / bloqué.  
2. Socle perceptibilité (D5 RAP-03).  
3. Lockscreen (manuel + essai).  
4. Bannière pendant l’usage : FSI puis, si retenu produit, overlay.  
5. Essais **par situation** (sans créer d’Action/rappel/cloche métier) :
   - immédiat (son/vibration/HUN) ;
   - écran verrouillé ;
   - déverrouillage (pas de second bip) ;
   - autre app au premier plan (maintien flottant) ;
   - multi (2 essais simultanés → une surface).  
6. Re-mesure au `resumed` ; révocation → mode dégradé annoncé.

### 6.3 Fonctionnements dégradés (explicites)

| Manque | Comportement |
|---|---|
| Pas de notif | Cloche seulement ; diagnostic rouge |
| Pas de lockscreen | Shade + flottant après unlock ; consigne manuelle |
| Pas de FSI / HUN long | Ongoing + HUN court ; message |
| Pas d’overlay | Groupe notifs uniquement |
| Pas d’exacte | Inexact ; cycle démarre dans la fenêtre OS |
| Force-stop | Jusqu’à relance utilisateur ; métier intact |

---

## 7. Précision temporelle — complément D6

L’échéance est le **point de départ** du cycle de présentation contextuelle. Un retard d’alarme retarde tout le scénario (son, lockscreen, bannière).

### 7.1 Approfondissement

| Approche | Effet sur le cycle C1 | Coût |
|---|---|---|
| Inexact actuel | Démarrage ≈ heure souhaitée ± fenêtre (souvent ≤1 h ; plus en Doze) | Aucun ; déjà en place |
| `SCHEDULE_EXACT_ALARM` **consenti** + `setExactAndAllowWhileIdle` | Démarrage proche de l’heure ; repli inexact si révoqué | Permission spéciale ; UX ; batterie |
| `USE_EXACT_ALARM` | Précision + grant install | **Non pertinent** Play pour Inventory |
| `setAlarmClock` | Priorité max | UI système intrusive ; hors sobriété |

### 7.2 Recommandation C1 (sans adoption)

1. **Court terme conception / réalisation future du socle :** conserver l’inexact (aligné V4-01 / RAP-03).  
2. **Option produit ultérieure :** proposer à l’utilisateur « Heure plus précise » → deep-link `SCHEDULE_EXACT_ALARM` ; si accordé, armer en exact ; si refusé/révoqué, **repli inexact silencieux** (métier inchangé).  
3. Ne pas coupler exactitude et overlay/FSI : ce sont des axes séparés (démarrage vs forme de présentation).  
4. Toute adoption exacte reste **hors** ce mandat et **après** arbitrage + éventuellement qualification du gain réel perçu (08:00 vs 08:20).

---

## 8. Consolidation RAP-03 — préservé / révisé / dépendances

### 8.1 Préservé

- D1 perceptibilité canal/son/vibration ; pas de plein écran forcé.  
- D2 pas de relance pour non-consultation ; alerte à chaque **nouvelle** échéance.  
- D3 cloche = non consultés (au-delà de J0–J2).  
- D4 Consulter / Reporter / Vu ; dismiss ≠ Vu.  
- D5 diagnostic + essais non métier.  
- Pont natif ↔ SQLite ; ongoing jusqu’à traitement explicite.  
- `USE_EXACT_ALARM` / `setAlarmClock` écartés.

### 8.2 Révisé ou complété par C1

- Présentation **contextuelle adaptative** formalisée (états + transitions silencieuses).  
- **Surface unifiée multi-rappels** (groupe natif ; overlay candidat).  
- Overlay : de « non retenu » à **candidat secondaire** sous qualification.  
- Exacte : de « ne pas adopter » à « **option consentie avec repli** », toujours sans adoption technique ici.  
- Découpage réalisation : intercaler une **qualification expérimentale isolée** avant contrats définitifs / RAP-04.

### 8.3 Arbitrages utilisateur encore nécessaires

| # | Question | Impact |
|---|---|---|
| A | Consulter acquitte-t-il ? (RAP-03 A/B/C) | D4 / cloche |
| B | Reporter notif = 1 j fixe ? | D4 |
| C | Autoriser la demande FSI pour HUN prolongé ? | Bannière interactive |
| D | Autoriser la demande overlay (+ FGS) **si** FSI insuffisant ? | Continuité multi-apps |
| E | Proposer plus tard « heure plus précise » (exacte consentie) ? | Démarrage du cycle |
| F | Clear manuel du shade : ne pas re-poster (RAP-03) vs restaurer à l’unlock ? | C1 déverrouillage |
| G | Libellés cloche anciens | D3 |

**Recommandations C1 :** A = pas d’auto-ack ; B = 1 j ; C = oui à qualifier ; D = seulement si C échoue ; E = option ultérieure, pas bloquante ; F = ne pas re-poster après clear explicite (respect) — la cloche reste ; à l’unlock, promouvoir flottant **seulement** si notif/ensemble encore présents.

---

## 9. Qualification expérimentale isolée (recommandée)

### 9.1 Nécessité

Plusieurs comportements cibles C1 reposent sur des **À qualifier** OEM (HUN prolongé FSI, « une » bannière de groupe, overlay post-unlock, gain exacte). Formaliser les contrats définitifs et engager RAP-04 **avant** ces preuves exposerait à des engagements irréalistes.

**Retenu :** une qualification expérimentale **isolée**, hors produit, **avant** figeage contractuel complet de la présentation contextuelle.

### 9.2 Périmètre proposé (futur mandat analytique/lab — non engagé)

| ID | Scénario Motorola | Critère de réussite |
|---|---|---|
| Q1 | Échéance écran éteint | Son et/ou vibration perçus (canal OK) |
| Q2 | Échéance verrouillé, lockscreen ON | Notif visible sur lockscreen |
| Q3 | Lockscreen OFF (état actuel) | Pas de notif lockscreen ; dégradé attendu |
| Q4 | Déverrouillage après Q2 | Ensemble visible sans **nouveau** bip |
| Q5 | HUN / FSI pendant autre app | Flottant maintenu ou durée mesurée ; sans Activity forcée |
| Q6 | Groupe N=2–3 | Perception d’une surface / summary ; actions par item |
| Q7 | Overlay (si autorisé lab) | Maintien multi-apps ; retrait au lock ; batterie qualitative |
| Q8 | Inexact vs exact (si permission lab) | Écart de démarrage du cycle |

Contraintes lab : package Inventory seulement ; pas de modification permanente des préférences sans accord ; pas de capture/vidéo sans autorisation ; pas d’intégration produit.

### 9.3 Sortie attendue

Rapport de qualification → **valider / invalider / dégrader** les candidats FSI et overlay → alors seulement figer la stratégie de présentation dans les contrats et découper RAP-04.

---

## 10. Découpage recommandé de la suite (non engagé)

| Étape | Objet | Condition |
|---|---|---|
| Arbitrages §8.3 | Décisions utilisateur | Immédiat |
| **Lab C1** (ex. `v4-rap-03-aud-01`) | Qualification Q1–Q8 | Après arbitrages C/D/E minimaux |
| Mise à jour conception / contrats | Fusion RAP-03 + C1 + résultats lab | Après lab |
| V4-RAP-04… | Réalisation par tranches (domaine D3, émission, actions, settings, présentation contextuelle) | Après contrats |
| Exacte optionnelle | Mandat séparé si E = oui | Après socle |

**V4-RAP-04 n’est pas engagé** par ce rapport.

---

## 11. Verdict de conception

### **CONCEPTION CONTEXTUELLE ÉTABLIE — CANDIDATS TECHNIQUES SOUS QUALIFICATION — RÉALISATION NON ENGAGÉE**

V4-RAP-03-C1 prolonge RAP-03 en définissant une **présentation contextuelle adaptative** d’une même intention : sensoriel à l’échéance, native au verrouillage, flottante unifiée en usage, cloche dans Inventory — avec transitions **silencieuses** et récurrence indépendante.

L’orchestration s’appuie sur l’état d’attention métier, les capacités accordées et le contexte téléphone **observable au tir / au réveil**, sans surveillance d’applications. La continuité process-mort passe d’abord par les **notifications système** ; la bannière flottante durable multi-apps relève de **FSI (prioritaire à qualifier)** puis éventuellement **overlay (secondaire)**. Les multi-rappels convergent vers une **surface unifiée** (groupe natif ± overlay liste).

La programmation exacte consentie avec repli inexact est une **option de démarrage de cycle**, non une adoption immédiate.

Une **qualification expérimentale isolée sur Motorola** est recommandée avant formalisation contractuelle définitive et avant tout mandat de réalisation.

**Arrêt.** Aucun développement, aucun changement de configuration, V4-RAP-04 non engagé.
