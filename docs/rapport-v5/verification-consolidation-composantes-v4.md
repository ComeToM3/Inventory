# Audit de vérification — Composantes de consolidation Inventory V4

**Nature :** rapport d’audit distinct (lecture seule)  
**Document source (orientations, non modifié) :** `docs/rapport-v5/consololidation.md` §§1–13  
**Date :** 9 décembre 2026  
**Référence applicative confrontée :** `pubspec.yaml` → `2.0.0+6131` · SQLite schéma **22** · sauvegarde format **2** / données **7**  
**Méthode :** inspection du dépôt (`lib/`, `android/`, `assets/`, `tool/`, `dist/android/demo-v4-05-c8/`), textes d’aide, simulation du résolveur d’icônes  
**Hors périmètre :** aucune modification de code ; **aucune modification** de `consololidation.md` ; aucune implémentation  
**Règle :** respecter strictement le document d’orientations — ne pas inventer d’anomalies non observées ; ne pas présumer de solutions là où les orientations les laissent ouvertes

---

## 0. Objet et méthode

### 0.1 Objet

Valider **chaque composante** du référentiel de consolidation souhaitée (`consololidation.md`) contre l’**état réel du code** Inventory V4, puis produire :

1. les **découvertes** (faits observés, écarts, limites de preuve) ;  
2. les **correctifs à faire** au regard strict du document (clarifications / investigations — pas d’implémentation dictée) ;  
3. des **suggestions** séparées, non validées, en fin de rapport.

### 0.2 Niveaux de verdict

| Verdict | Signification |
|---|---|
| **Conforme** | Affirmation du document cohérente avec le dépôt |
| **Orientation justifiée** | Orientation non encore « livrée », mais motivée par un écart mesurable |
| **Partiel** | Mécanisme présent, couverture incomplète face aux dimensions listées |
| **Écart constaté** | Différence observable entre intention produit et état actuel (sans présumer la solution) |
| **Ambiguïté de statut** | Formulation du document vraie sous une lecture, trompeuse sous une autre |
| **Qualification ouverte** | Investigation requise ; pas de conclusion d’anomalie |

### 0.3 Limites de cet audit

- Pas d’exercice tactile doigt-sur-Motorola dans cette session.  
- Pas de rejeu bout-en-bout SAF / caméra.  
- Les conclusions « appareil » pour les rappels restent au niveau **infrastructure code + réserves des rapports V4**, conformément au §9 (ne pas présumer de cause).

---

## 1. Synthèse exécutive

Le référentiel de consolidation est **globalement cohérent** avec Inventory V4. Les neuf chantiers du registre (§12) correspondent à des capacités ou des limites **réellement présentes**. Aucune orientation validée ne contredit l’identité locale du produit (§2). Le cadre §13 (pas de mandat global automatique) est respecté par l’état du dépôt.

**Cinq découvertes structurantes :**

1. **§3 Découvrabilité** — grammaire tactile riche (`TreeGesturePolicy` + écrans) ; `HelpScreen` (DEV-30) ne documente qu’une partie des gestes. L’écart **illustre** le besoin du §3 sans autoriser un tutoriel imposé.  
2. **§6–§7 Icônes / titres** — 185 clés catalogue, 967 termes dictionnaire ; les exemples du §7 donnent succès, partiels et échecs **mesurables**. Enrichissement **fondé**.  
3. **Deux pipelines linguistiques** — `TitleOrthography` (affichage) ≠ `InventoryIconResolver` (icônes). Le §7 les vise « conjointement » ; le code les sépare.  
4. **§8 Actions** — `notes` (plafond 2000) suffisent pour l’exemple de référence ; **restitution** limitée (sous-ligne 2 lignes ; notification générique).  
5. **§9 / §10** — rappels : infrastructure présente, qualification appareil ouverte ; corpus §10 : **textuel** dans le document d’orientations, **absent** du seed technique C8.

---

## 2. Ancrage technique de référence (code actuel)

| Élément | Preuve |
|---|---|
| Version | `pubspec.yaml` : `2.0.0+6131` |
| Package / SDK | `io.github.cometom3.inventory` · `minSdk 24` · `targetSdk 36` |
| Schéma | `InventoryDatabase.schemaVersion => 22` |
| Backup | `backupFormatVersion = 2` · `backupDataSchemaVersion = 7` |
| Navigation 4 espaces | `lib/app/main_navigation_screen.dart` — `NavigationBar` 4 destinations |
| Espaces données | `InventorySpace` : `goods` / `stock` / `to_buy` seulement |
| Actions | table Drift `actions` · `InventoryAction.targetNodeId` |
| Rappels | table `reminders` · `ReminderScheduler` · Kotlin AlarmManager |
| Arbre / gestes | `lib/app/tree/*` · `TreeGesturePolicy` |
| Icônes | `lib/core/icons/*` · `tool/gen_icon_dictionary.py` |
| Orthographe affichage | `TitleOrthography` · `assets/spelling/` |
| Aide | `lib/app/help_screen.dart` · `AppStrings.help*` |
| Local / hors cloud | pas de client HTTP applicatif ; `allowBackup="false"` |

---

## 3. Vérification composante par composante

### 3.1 §1 — Contexte

**Orientation / contenu vérifié :** quatre espaces ; maturation ; détails reportés ; référence V4 `2.0.0+6131`.

| Affirmation | Observation code | Verdict |
|---|---|---|
| Biens / Stock / À acheter / Actions | 4 destinations UI ; corps = 3× `InventoryTreeScreen` + `ActionsTreeScreen` | **Conforme** |
| Mémoires possessions / consommation / besoins / intentions | Cohérent avec modèles et libellés | **Conforme** |
| Référence `2.0.0+6131` | `pubspec.yaml` | **Conforme** |
| Détails laissés de côté pendant les fonctions structurantes | Cohérent avec l’historique des rapports V1–V4 | **Conforme** (lecture historique) |

**Découverte :** côté persistance, `InventorySpace` n’a que **trois** valeurs. Actions = espace de **navigation** + table `actions`, pas une 4ᵉ valeur SQL `space`. Le document produit reste juste ; une lecture technique ultérieure doit garder cette distinction.

---

### 3.2 §2 — Principes de consolidation

| Affirmation | Observation | Verdict |
|---|---|---|
| Natures corrective / qualitative / enrichissante | Cadre d’orientation (pas d’objet code) | **Conforme** |
| Pas de gel ; enrichissement si capacité existante | Aligné §§6–8 | **Conforme** |
| Préservation cumulative des acquis | Socle arbre mutualisé, moteur unique, backup versionné | **Conforme** |
| Android local, sans compte ni cloud obligatoire | Drift local ; manifeste sans INTERNET applicatif ; `allowBackup=false` | **Conforme** |

---

### 3.3 §3 — Découvrabilité des interactions

**Orientation validée :** améliorer la découvrabilité **sans** imposer tutoriel, mécanisme d’assistance ou changement de geste particulier.

| Affirmation | Observation | Verdict |
|---|---|---|
| Grammaire riche (clics, appuis, triple clic, balayages, zones) | `TreeGesturePolicy` : medium **350 ms**, long **850 ms**, `tripleGap` **350 ms**, swipes, `valuationEditable` ; écrans arbre / Actions | **Conforme** |
| Ne pas imposer de mécanisme à ce stade | Aucun onboarding forcé dans le code | **Conforme** |
| Accessibilité pour un utilisateur hors développement | `HelpScreen` | **Écart constaté** |

**Découverte — contenu réel de l’aide (`AppStrings.help*`) :**

| Documenté | Non documenté (pourtant dans le code) |
|---|---|
| Types emplacement / bien / bien-contenant | Appui moyen → sous-ligne d’information |
| Chevron / toucher ligne | Triple clic → création rapide |
| Appui long + glisser-déposer | Balayages L→R / R→L (retirer, objectifs, acheter/abandonner, rappel Actions) |
| Ajout `+`, modification, retrait | Cycle / roulette Stock |
| Sauvegarde `.invbackup` | Valorisation inline |
| | Espace Actions, cloche, fréquences de rappel |

L’intro d’aide mentionne encore une validation « sur émulateur » — formulation datée face aux réceptions Motorola V3/V4.

**Lecture stricte du §3 :** cet écart **motive** l’orientation ; il **n’autorise pas** à imposer un tutoriel.

---

### 3.4 §4 — Cohérence et finition UX

**Orientation validée :** examiner et raffiner détails ergonomiques / visuels / comportementaux ; dimensions = **observation**, pas liste d’anomalies déjà démontrées ; proportionnalité.

| Affirmation | Observation | Verdict |
|---|---|---|
| Périmètre d’observation (marges, densité, icônes, libellés, animations, clavier, scroll, formulaires, états vides, 4 espaces) | Liste ouverte, aucun backlog d’anomalies dans le document | **Conforme** |
| Interventions proportionnées aux problèmes observés | Aligné gouvernance | **Conforme** |

**Découverte :** une base de cohérence existe déjà (`lib/app/tree/`, `TreeHierarchy` : zones B/C, indent, densités). Les présentations différenciées par espace (travaux V4-08) sont des **choix volontaires**. Le §4 désigne un **raffinement restant**, non l’absence de système.

---

### 3.5 §5 — Fluidité des parcours

**Orientation validée :** évaluer / améliorer parcours complets à partir d’usages authentiques ; ne pas supprimer protections métier.

Mécanismes favorables déjà présents : création rapide, sous-ligne, cloche, formulaires partagés, navigation 4 espaces.

**Verdict :** **Conforme** comme chantier d’**évaluation**. La fluidité en enchaînements réels n’est **pas** démontrable par le seul code.

---

### 3.6 §6 — Enrichissement de la bibliothèque d’icônes

**Orientation validée :** enrichir substantiellement le catalogue existant ; pas de quota ; réutiliser les mécanismes ; création manuelle d’icônes acceptée si besoin.

| Affirmation | Observation | Verdict |
|---|---|---|
| Bibliothèque locale = première fondation | `InventoryIconCatalog` + `InventoryIconDictionary` (généré) + `InventoryIconResolver` | **Conforme** |
| Couverture insuffisante pour un produit abouti | **185** clés catalogue ; **967** entrées dictionnaire ; **173** `iconKey` distincts | **Orientation justifiée** |
| Réutiliser mécanismes ; pertinence > volume | `tool/gen_icon_dictionary.py` ; override `icon_key` | **Conforme** |

**Découverte — rejeu des exemples §7** (simulation de `InventoryIconResolver.resolveKey`, `NodeType.item`) :

| Titre saisi (§7) | Clé résolue | Concept attendu | Écart |
|---|---|---|---|
| Guitare acoustique Yamaha | `music_note` (token guitare) | Guitare | **Partiel** — concept trouvé, glyphe musique générique |
| Café instantané noisette | *aucune* → générique de type | Café | **Échec** — dictionnaire : cafetière / machine à café ; **pas** « café » / « cafe » produit |
| Perceuse sans fil DeWalt | `construction` | Perceuse | **Partiel** — glyphe chantier générique |
| Sac de randonnée 45 L | `shopping_bag` (token sac) | Sac de randonnée | **Écart** — `hiking`/`randonnee` existe mais ne l’emporte pas |
| Câble de recharge USB-C | `cable` | Câble | **Conforme** |
| Livre de gestion | `menu_book` | Livre | **Conforme** |
| Ordinateur | `computer` | Ordinateur | **Conforme** |

**Conclusion §6 :** l’orientation d’enrichissement est **fondée par des oracles mesurables**, pas par une impression qualitative seule.

---

### 3.7 §7 — Raffinement du traitement sémantique des titres

**Orientation validée :** améliorer conjointement traitement des titres, couverture lexicale et résolution automatique ; local ; titre préservé ; pas de choix injustifié si ambigu ; méthodes fondées sur examen du système actuel et résultats mesurables.

| Affirmation | Observation | Verdict |
|---|---|---|
| Système de sélection automatique existant | Normalisation accents, tokens, singulier approx., phrases multi-mots, priorités, `preferredType`, clé manuelle | **Conforme** |
| Dimensions (synonymes, composés, accents, pluriels, fautes, marques, ambiguïtés…) | Couverture **partielle** ; **fautes de saisie** non gérées par le résolveur d’icônes | **Partiel** |
| Local ; titre stocké inchangé | Dictionnaire embarqué ; résolution d’icône seulement | **Conforme** |
| Exemples = résultats attendus, pas algo | Respecté par le document source | **Conforme** |

**Découverte structurante — deux pipelines distincts :**

| Pipeline | Emplacement | Rôle |
|---|---|---|
| Orthographe d’**affichage** | `TitleOrthography` · `assets/spelling/` | Présentation du titre |
| Résolution d’**icône** | `InventoryIconResolver` · dictionnaire / catalogue | Choix graphique |

Le §7 les traite « conjointement » comme objectif produit. L’état code impose d’**examiner les deux sans les confondre** (autorisé par « fondé sur l’examen du système actuel »).

**Rejeu corpus §10 (extraits) :**

| Formulation | Résolution icône (approx.) |
|---|---|
| Livre gestiion sorir… | Accroche encore `livre` → `menu_book` |
| Cafe insta noisette… | **Échec** (comme café §7) |
| Stock choco liquide | **Échec** |
| Sucre | **Échec** |

Ces formulations valident l’usage du corpus pour éprouver §§6–7.

---

### 3.8 §8 — Enrichissement informationnel des Actions

**Orientation validée :** approfondir représentation / restitution des intentions ; notes déjà présentes ; examiner si la limite est stockage, saisie, consultation, présentation ou accessibilité ; **aucun** nouveau champ / sous-tâches / calendrier / rupture Action↔bien validé.

| Affirmation | Observation | Verdict |
|---|---|---|
| Notes facultatives V4 | Colonne `actions.notes` (schéma 22) ; backup données **7** ; `_normalizeActionNotes` → plafond **2000** car. | **Conforme** |
| Saisie | `ActionCreationScreen` : précisions jusqu’à **6** lignes | **Conforme** |
| Consultation dans l’arbre | Sous-ligne Actions : notes **maxLines: 2** + ellipsis | **Limite de restitution** / **Écart constaté** (restitution dense) |
| Lien obligatoire Action → bien Biens | `_requireAdmissibleActionTarget` refuse hors `goods` | **Conforme** |
| Pas de sous-tâches / calendrier / nouveau champ | Aucune telle structure dans le modèle | **Conforme** |

**Découvertes :**

1. Pour l’exemple « Modifier les disponibilités au travail » + plusieurs précisions, le **stockage** n’apparaît pas comme goulot.  
2. La **notification** planifiée utilise un corps fixe : *« Un rappel demande votre attention. »* (`ReminderScheduler`) — **sans** titre d’action ni notes. Cela touche directement « restitution … ou reçoit un rappel », **sans** prouver qu’il faille un nouveau champ.  
3. La cloche navigue vers le contexte ; elle ne reconstitue pas le texte des précisions dans la notification système.

**Lecture stricte :** l’orientation « examiner où est la limite » est **justifiée** ; la réponse probable (restitution / accessibilité) reste une **hypothèse d’examen**, pas une décision d’implémentation.

---

### 3.9 §9 — Qualification et consolidation des rappels

**Orientation validée :** qualifier le fonctionnement réel sur Android physique ; corriger les anomalies **effectivement démontrées** ; ne **pas** présumer de cause ; validation appareil obligatoire.

| Affirmation | Observation | Verdict |
|---|---|---|
| Aucune notif ~3 j Motorola ; échéances non établies | Observation propriétaire — non réfutée ici | **Qualification ouverte** / **Conforme** |
| Ne pas présumer de cause | Respecté par cet audit | **Conforme** |
| Dimensions (config, calcul, OS, permissions, Doze, app fermée, reboot, ouverture, cohérence) | Chaîne : `ReminderPolicy` → `InventoryEngine` → `ReminderScheduler` → MethodChannel → `ReminderAlarmController` / AlarmManager / receivers boot ; permissions `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED` | **Infrastructure présente** |
| Registre : « Qualification à réaliser » | Distinct des autres « Orientation validée » | **Conforme** et pertinent |

**Découverte :** le système n’est pas « à construire ». Il est **implémenté sous réserve d’observation réelle**. Les rapports V4 documentent déjà des réserves multi-jours / reboot. Le §9 est correctement formulé comme **qualification** avant consolidation corrective.

---

### 3.10 §10 — Corpus de seeds réalistes

**Orientation validée :** constituer un corpus à partir de situations authentiques ; formulations originales conservées ; pas dans les données publiques par défaut ; évolutif.

| Affirmation | Observation | Verdict |
|---|---|---|
| Seeds agents ≠ complexité réelle | Seed C8 = scénario technique V4 (`tool/seed_v4_05_c8_…`, `dist/android/demo-v4-05-c8/`) | **Conforme** |
| Corpus initial listé | Présent dans `consololidation.md` | **Conforme** (constitution **documentaire**) |
| Interprétation confirmée (Action ordinateur / disponibilités) | Un seul regroupement explicitement tranché | **Conforme** |
| Pas dans données publiques par défaut | Aucune occurrence printful / AEC / cumbia / choco liquide dans le seed C8 | **Conforme** (à maintenir) |
| Registre : « Corpus initial constitué » | Textuel **oui** ; artefact seed/fixture chargeable dédié **non** | **Ambiguïté de statut** |

**Découverte :** « constitué » est vrai pour le référentiel d’orientations ; **faux** si on attend une graine Inventory chargeable. Le seed C8 et le corpus §10 ont des **rôles distincts**.

---

### 3.11 §11 — Dette technique résiduelle

**Orientation validée :** traiter la dette seulement si impact réel ; gros fichiers ≠ dette ; pas de refactorisation sans bénéfice.

| Affirmation | Observation | Verdict |
|---|---|---|
| Gros fichiers ≠ dette automatique | `inventory_engine.dart` ~3110 L ; `inventory_tree_screen.dart` ~3140 L | **Conforme** |
| Traiter seulement si qualité / fiabilité / maintenabilité / évolution affectées | Aligné référentiel permanent | **Conforme** |

Aucune dette bloquante n’est affirmée par le document ; cet audit n’en invente aucune.

---

### 3.12 §12 — Registre des orientations

| Chantier | État dans le document | Cohérence avec l’audit |
|---|---|---|
| Découvrabilité | Orientation validée | Oui — écart aide/gestes |
| Cohérence et finition | Orientation validée | Oui — observation ouverte |
| Fluidité | Orientation validée | Oui — évaluation parcours |
| Bibliothèque d’icônes | Orientation validée | Oui — manques mesurables |
| Traitement des titres | Orientation validée | Oui — partiel + 2 pipelines |
| Actions | Orientation validée | Oui — restitution à examiner |
| Rappels | **Qualification à réaliser** | Oui — infra ≠ qualification |
| Seeds réalistes | Corpus initial constitué | Ambiguïté documentaire vs artefact |
| Dette technique | Orientation validée | Oui — prudence confirmée |

**Verdict registre :** **Conforme**, avec précision utile sur le statut du corpus.

---

### 3.13 §13 — Cadre d’exploitation

Interdit le mandat global automatique ; exige examen du dépôt et décisions spécifiques ; pas d’échéance / séquence imposée.

**Verdict :** **Conforme**. Aucune orientation n’autorise à implémenter automatiquement tout le périmètre.

---

## 4. Correctifs à faire (au regard strict du document d’orientations)

Ces points **ne modifient pas** les orientations validées et **ne constituent pas** une autorisation d’implémentation. Ils clarifient le référentiel ou cadrent des investigations à ouvrir **par décision propriétaire**.

### 4.1 Correctifs documentaires (sur le référentiel d’orientations, si le propriétaire le décide)

1. **§10 / registre — préciser « Corpus initial constitué »**  
   Distinguer : *formulations de référence dans le document* vs *artefact seed / fixture chargeable* (à produire seulement sur décision ultérieure). Évite la confusion avec le seed C8.

2. **§7 — note d’examen**  
   Consigne : orthographe d’affichage et résolution d’icônes sont **aujourd’hui séparées**. Tout mandat futur doit examiner le bon mécanisme (ou les deux, si décidé).

3. **Nom de fichier**  
   `consololidation.md` : double lettre `olo`. Renommage éventuel en `consolidation.md` avec mise à jour des références — hors code applicatif.

4. **§3**  
   Ne pas traiter l’aide actuelle comme preuve de découvrabilité V4. Si mandat ouvert, partir de l’écart gestes ↔ `HelpScreen`.

### 4.2 Investigations (sans présumer la solution)

5. **§9 Rappels — qualification appareil**  
   Pour chaque rappel concerné : `interval_days`, `anchor_at`, `enabled`, `snooze_until`, prochaine échéance (`ReminderPolicy`), entrée store natif, permission notifications, comportement app tuée / écran éteint / reboot. Classer ensuite : configuration / restriction OS / anomalie logicielle. **Aucune cause présumée avant.**

6. **§6–§7 — banc d’essais avant enrichissement massif**  
   Mesurer succès / partiel / échec / ambiguïté sur les titres §7 **et** les formulations §10. Oracles déjà utiles : café, sac de randonnée, glyphes trop génériques (`music_note`, `construction`).

7. **§8 Actions — restitution avant stockage**  
   Rejouer l’exemple de référence : saisie notes → sous-ligne (2 lignes) → fiche → cloche / notification générique. Décider ensuite présentation / accessibilité / autre — **sans** nouveau champ, sous-tâche ou calendrier non validés.

8. **§3 / §4 / §5**  
   Fonder toute intervention sur observation réelle (y compris corpus §10), pas sur inventaire spéculatif de micro-défauts.

### 4.3 Hors correctif (à ne pas faire au titre du document d’orientations)

- Introduire sous-tâches, dates d’échéance utilisateur, 5ᵉ espace, cloud, ou nouvelle grammaire gestuelle « pour la découvrabilité ».  
- Remplacer le seed C8 technique par le corpus personnel dans une distribution publique.  
- Refactoriser `InventoryEngine` / `InventoryTreeScreen` au seul motif de leur taille.  
- Déclarer les rappels « cassés » sans qualification §9.  
- Transformer automatiquement toutes les orientations validées en implémentations.

---

## 5. Verdict global

| Chantier (§12) | Adéquation orientations ↔ dépôt | Maturité pour une décision d’intervention |
|---|---|---|
| Découvrabilité | Orientation juste ; écart aide ↔ gestes démontré | Prêt à cadrer observation / raffinement |
| Cohérence et finition | Orientation juste ; pas de backlog d’anomalies dans le doc | Dépend d’observations |
| Fluidité | Orientation juste | Dépend de parcours authentiques |
| Bibliothèque d’icônes | Orientation **fondée** par manques mesurables | Prêt pour banc d’essais puis enrichissement |
| Traitement des titres | Orientation juste ; deux pipelines à ne pas confondre | Prêt pour examen mesurable |
| Actions | Notes OK ; limite probable = restitution | Prêt pour examen UX ciblé |
| Rappels | Qualification ouverte ; infrastructure présente | **Préalable logique** avant consolidation corrective |
| Seeds réalistes | Corpus textuel OK ; artefact seed dédié absent | Clarifier statut puis matérialiser si décidé |
| Dette technique | Prudence du document confirmée | Aucune dette forcée par cet audit |

**Conclusion d’audit :** `consololidation.md` peut servir de référentiel d’orientations pour une période de maturation. Les composantes souhaitées sont **ancrées dans le produit réel**. Risques d’interprétation à éviter :

- (a) corpus documentaire ≠ seed chargeable ;  
- (b) orthographe d’affichage ≠ résolution d’icônes ;  
- (c) absence de notification observée ≠ défaillance prouvée avant qualification §9.

---

## 6. Suggestions (hors orientations validées)

**Non validées. N’autorisent aucune implémentation.** Le propriétaire peut les accepter, les amender ou les rejeter.

1. **Annexe corpus machine-lisible** (fichier dédié sous `docs/` ou `tool/`, hors données publiques) reprenant les formulations §10 et l’interprétation confirmée, pour éviter la dérive entre document et futurs mandats.

2. **Matrice oracle icônes** (titre → clé attendue / acceptable / interdite) dérivée des tableaux §7 et du corpus §10, réutilisable pour mesurer tout enrichissement §6/§7 avant d’élargir le catalogue.

3. **Mandat découvrabilité** : envisager en premier l’alignement de `HelpScreen` / textes d’aide sur la grammaire V3–V4 **ou** un mécanisme inline non intrusif — sans préjuger lequel, conformément au §3.

4. **Sonde minimale rappels (§9)** : une Action avec rappel à **1 jour**, permission connue, lecture de `anchor_at` / prochaine échéance, appareil au repos puis éventuellement reboot — plus petit protocole capable de trancher l’observation des ~3 jours.

5. **Lors de l’examen §8**, inclure explicitement le contenu de la notification système (aujourd’hui générique) dans la grille « restitution au moment du rappel », sans préjuger qu’il faille y injecter les notes.

6. **Renommer** `consololidation.md` → `consolidation.md` lorsque le coût de mise à jour des liens sera accepté.

7. **Conserver deux rôles de seeds** : C8 = seed *technique* V4 ; corpus §10 = seed *sémantique / réel* — ne pas les fusionner dans une distribution publique.

---

*Fin de l’audit — 9 décembre 2026 — document distinct. `consololidation.md` non modifié par ce livrable. Aucune modification de code.*
