<!-- V4-REF-06-C1 enrichment blocks — merged into permanent referential -->

<!-- SECTION:META_HEADER_APPEND -->
**Consolidation :** 17 décembre 2026 · mandat **V4-REF-06-C1**  
**Traçabilité des subdivisions :** les IDs `*-nn` existants sont préservés ; les comportements indépendants ajoutés portent des IDs nouveaux (`ARB-16`…, `RAP-07`…, etc.) avec renvoi à l’entrée parente le cas échéant.
<!-- /SECTION:META_HEADER_APPEND -->

<!-- SECTION:MODALITES_ACTUALISATION -->
## Modalités d’actualisation du référentiel (pérennité)

Après chaque évolution **validée par l’utilisateur**, actualiser uniquement les entrées `ID` dont le périmètre a été explicitement modifié. Ne pas réécrire l’historique des rapports.

### Procédure

1. Identifier les `ID` concernés (matrice, Interactions, relations).
2. Mettre à jour : comportement, règles, états, exceptions, critères, références, statut.
3. Si un comportement indépendant apparaît : créer un nouvel `ID` (ne pas surcharger une entrée générique) ; noter la subdivision dans l’entrée parente.
4. Si retrait / remplacement / report : mettre à jour la section 21 (`RET`/`REP`/`OUV`).
5. Mettre à jour la matrice d’applicabilité et la cartographie des relations si l’interdépendance change.
6. Mettre à jour l’annexe A (implémentation) **sans** changer la norme pour coller au code.
7. Consigner dans le rapport de mandat la liste des `ID` actualisés.

### Exigences documentaires pour les futurs rapports

Tout rapport de développement / correction / consolidation qui affecte un acquis doit restituer :

| Champ | Contenu attendu |
|---|---|
| Besoin et objectif | Intention du mandat |
| État fonctionnel antérieur | Référence aux `ID` avant changement |
| Décisions retenues | Formulations normatives, pas seulement techniques |
| Justifications | Pourquoi cette décision (ou « non documentée historiquement ») |
| Comportements détaillés | Conditions, déclencheurs, enchaînements, résultats |
| Règles, paramètres, exceptions | Seuils, grilles, refus |
| Acquis concernés / préservés / modifiés / retirés | Liste d’`ID` |
| Interdépendances affectées | Origine → destinataire |
| Divergences et limites | Code / qualification |
| État réel implémentation | Présent / partiel / absent / divergent |
| État réel qualification | Non qualifié / testé / observé / réceptionné |
| Entrées référentiel à actualiser | Liste explicite |
| Arbitrages restants | Questions ouvertes |

Sans ces éléments, l’actualisation du référentiel reste incomplète et devra être reconstituée ultérieurement.
<!-- /SECTION:MODALITES_ACTUALISATION -->

<!-- SECTION:CONTRADICTIONS_RESOLUES -->
## Contradictions — résolution C1

| ID | Sujet | Résolution | Norme retenue | Reste ouvert |
|---|---|---|---|---|
| A1 | Blueprint Partie II vs V4-05-C6 (rappel Stock) | Norme produit = **C6** (pas de rappel nœud configurable). Mentions Partie II = **dette documentaire** blueprint, hors norme. | STO-02, RET-01 | Actualisation éditoriale du blueprint (hors produit) |
| A2 | « Consultation sans effet » vs RAP-04-C1 | Norme = **acquittement** Consulter/Vu (RET-08). | RAP-03, RAP-04 | Purge docs secondaires |
| A3 | Report « 1 jour » vs minutes | Norme = **minutes** RAP-04-C1 (RET-06). | RAP-02 | Marquage historique blueprint |
| A4 | Note contrat §4.6 « panneau jours non conforme » | Note d’intégration **historique** ; UI minutes = norme C1. Ne change pas la norme produit. | RAP-02 | Actualisation note contrat |
| A5 | Temporalité fiche toujours visible vs C7 | Norme **en vigueur** = champs si `reminder≠null` (C7 / §4.4). Affordance « config avant activation » = **arbitrage produit** si souhaitée. | FIC-04, RAP-06 | Affordance alternative |
| C-ARB-05 | Exclusivité compactage chemins | **Résolu :** le compactage **path** `A › B › C` est **spécifique Actions** (V4-08-C2). Biens/Stock : densité par padding ; À acheter : icon-only. Pas d’exigence de path hors Actions. | ARB-05, ARB-16 | — |
| C-ARB-06 | Icon-only = disparition ? | **Résolu :** masque le **titre** des ancêtres dépliés ; le **nœud reste**. | ARB-06, ACH-02 | — |
| C-ARB-07 | Compteurs incomplets | **Résolu :** règles V4-12 complètes dans ARB-07 / ARB-18. | ARB-07, ARB-18 | — |
| C-BIE-REL | Objectif change → delete+recreate vs in-place | **Résolu :** **V4-13** (réceptionné) remplace le libellé contrats §3.4 « retirer puis créer » pour le **changement** d’objectif → **actualisation in-place** (id/notes/rappel conservés). Objectif→Aucun = retrait. Retrait manuel action = objectif conservé sans recréation. Écart contrats §3.4 = dette doc. | BIE-03, REL-02 | Aligner texte contrats §3.4 |
| C-TAC-07 | Cycle vs roulette | **Résolu :** orthogonaux — tap cycle grille ; fiche `1..90` j + heure ; panneau balayage `ReminderDurationControl` jours/semaines. | TAC-07, FIC-05, RAP-01 | — |
| C-FIC-04 | Accessibilité temporelle | **Résolu** comme A5 / C7. | FIC-04 | A5 |
| C-OBJ-01 | Précisions individuelles | **Résolu :** V4-15-C1 — ajout/retrait/édition point par point (OBJ-01 enrichi + OBJ-03). | OBJ-01, OBJ-03 | — |
<!-- /SECTION:CONTRADICTIONS_RESOLUES -->

<!-- SECTION:NEW_ENTRIES -->
### ARB-16 — Formation, séparation et reconstruction des chaînes (Actions)

- **Finalité :** Densifier les ancêtres structuraux sans perdre la capacité de navigation locale.
- **Besoin :** Réduire la hauteur de projection tout en permettant l’inspection d’un segment.
- **Justification :** V4-08-C2 ; V4-11-C1 (compactage local, indépendance des feuilles d’action).
- **Comportement attendu :**
  1. **Éligibilité** (`_isPathEligible`) : nœud structural (location / contenant / racine) ; **sans** actions hébergées directes ; hors révélation temporaire du segment.
  2. **Stand-alone** (`_mustStandAlone`) : si déplié et affiche déjà un enfant matériel non-emplacement (item/contenant), une feuille d’action, ou plusieurs enfants au même niveau → **ligne propre** (sort de la chaîne).
  3. **Formation** : chaînes consécutives éligibles de longueur ≥ 2 → `_PathSlot` libellé `A › B › C`.
  4. **Séparation** : tap sur un segment → révélation temporaire (`_pathRevealId`) ; interaction ailleurs → recondensation.
  5. **Reconstruction** : repli de l’emplacement (plus d’enfants matériels affichés) → rééligibilité et recondensation des ancêtres admissibles.
  6. **Indépendance** : la présence/absence de feuilles d’Actions sous descendants **ne pilote plus** l’éligibilité (V4-11-C1).
- **Conditions :** Espace Actions uniquement.
- **Règles et paramètres :** `nestBoost = nodes.length - 1` pour peindre les territoires chromatiques du path ; clés Y des paths distinctes (`path-…`) ; ancrage Y sur révélation (V4-11-C2).
- **États :** condensé · segment révélé · stand-alone.
- **Exceptions :** Chaîne de longueur 1 → pas de path (branche normale).
- **Interactions :** ARB-05 (vue d’ensemble) ; ARB-17 ; CHR territoires ; TAC expand.
- **Applicabilité espaces :** Actions (**S**) — non applicable Biens/Stock/À acheter (pas d’exigence path).
- **Données / persistance :** UI only.
- **Critères de conformité observables :**
  - **Complet :** chaîne ≥2 condensée ; stand-alone si enfants matériels visibles ; tap segment révèle ; recondensation ailleurs ; ouvrir/fermer une action ne casse/ne force pas le path des emplacements.
  - **Partiel :** path sans nestBoost (territoires plats) ou révélation sans ancrage Y.
  - **Incorrect :** couplage path ↔ feuilles d’action ; disparition de nœuds (vs condensation).
  - **Inaccessible / absent :** aucune condensation alors que hiérarchie profonde éligible.
- **Références :** V4-08-C2 ; V4-11-C1 ; V4-11-C2 ; UX-04 ; `actions_tree_screen.dart` `_condenseActionsSlots`
- **Statut décision :** Retenu (particularité Actions documentée)

### ARB-17 — Déploiement progressif (Actions)

- **Finalité :** Ouvrir un niveau à la fois.
- **Besoin :** Éviter le déploiement massif des ancêtres d’hôtes d’action au refresh.
- **Justification :** V4-11-C1.
- **Comportement attendu :** Refresh/reload charge la projection **sans** auto-ouvrir les ancêtres liés aux Actions ; `toggleExpanded` ouvre un nœud à la fois ; `ensureExpanded` réservé aux parcours intentionnels (création, etc.) ; descendants plus profonds restent repliés jusqu’à ouverture utilisateur.
- **Conditions :** Espace Actions.
- **Règles et paramètres :** Isolation `_expanded` matériel vs `_actionsRevealed`.
- **États :** replié / ouvert niveau N.
- **Exceptions :** Parcours création pouvant forcer expansion ciblée.
- **Interactions :** ARB-16 ; NAV-02.
- **Applicabilité espaces :** Actions (règle progressive explicitée) ; les autres espaces : expand utilisateur sans auto-expand ancêtres Actions (N/A path).
- **Données / persistance :** État UI contrôleur.
- **Critères de conformité observables :**
  - **Complet :** après reload, pas de déploiement entier Inventaire→…→hôte ; Guitare absente tant que Support non ouvert.
  - **Incorrect :** `_refresh` rouvre toute la chaîne matérielle.
- **Références :** V4-11-C1
- **Statut décision :** Retenu

### ARB-18 — Compteurs — règles opérationnelles

- **Finalité :** Afficher `(N)` sur le titre des contenants.
- **Besoin :** Anticiper le contenu sans ouvrir la sous-ligne.
- **Justification :** V4-12 (réceptionné) ; API unifiée UX-04.
- **Comportement attendu :**
  - `N` = enfants matériels **directs** (`getChildren` / cache) ; **exclut** les Actions.
  - Affichage `Nom (N)` via `AppStrings.contentCount` **sans** modifier le nom stocké.
  - Visible replié et déplié ; `(0)` si vide.
  - Préchargement sans déplier : `ensureDirectChildCounts` (Biens/Stock/À acheter) ; équivalent matériel Actions.
  - Segments de path Actions : compteurs applicables aux nœuds `canContain` de la chaîne.
  - **Retiré** de la sous-ligne info (plus de double affichage).
  - Items sans compteur.
- **Conditions :** Types `canContain`.
- **Règles et paramètres :** Actualisation au reload parent après création / déplacement / retrait.
- **États :** null (cache non chargé) → `(N)` dès disponibilité.
- **Exceptions :** Bref délai possible sur contenant jamais chargé (limite V4-12).
- **Interactions :** ARB-07 (vue) ; ARB-08 sous-ligne sans compteur.
- **Applicabilité espaces :** Les quatre (**C** / **A** Actions matériels).
- **Données / persistance :** Cache contrôleur (non DB).
- **Critères de conformité observables :**
  - **Complet :** titres `Inventaire (2)` etc. ; items sans `(n)` ; sous-ligne sans compteur ni chemin redondant.
  - **Partiel :** compteur seulement après expand historique.
  - **Incorrect :** compteur inclut des Actions ; compteur en sous-ligne uniquement.
- **Références :** V4-12 ; UX-04 D7 ; `directChildCount`
- **Statut décision :** Retenu

### ARB-19 — Sous-ligne — contenu par espace (post V4-12)

- **Finalité :** Informations secondaires pertinentes.
- **Besoin :** Enrichir sans quitter l’arbre.
- **Justification :** V4-12 ; V3 STAB ; V4-05-C4 (branches Actions).
- **Comportement attendu :**
  - **Biens :** objectif (si ≠ Aucun) · icône image · icône document — conjointement ; **pas** de chemin ; **pas** de compteur.
  - **Stock / Achats :** total sous-arbre pour contenants le cas échéant ; pas de nouveaux champs imposés V4-12.
  - **Actions feuilles :** origine, notes/précisions, rappel (consultation).
  - **Actions branches :** sous-ligne matériau via `InventoryInlineSheet` (geste medium) — autorisée V4-12 (levant le refus V4-05-C4 pour branches).
  - Sous-ligne vide autorisée.
- **Conditions :** Appui moyen (ARB-08 / TAC).
- **Règles et paramètres :** Alignement indentation+1 ; pass-through guides.
- **États :** ouverte / fermée / vide.
- **Exceptions :** —
- **Interactions :** OBJ-01 ; ICO ; médias.
- **Applicabilité espaces :** Commun adapté (**A**).
- **Données / persistance :** Lecture.
- **Critères de conformité observables :** Contenu conforme à l’espace ; absence de chemin/compteur en sous-ligne Biens.
- **Références :** V4-12
- **Statut décision :** Retenu (enrichit ARB-08)

### FIC-05 — Sélecteurs de fréquence — surfaces distinctes

- **Finalité :** Clarifier les trois UI de durée/fréquence.
- **Besoin :** Éviter la confusion cycle / fiche / panneau.
- **Justification :** Contrats §4.4 ; V4-15-C1 ; V4-RAP-01.
- **Comportement attendu :**
  1. **Tap trailing** `N🔔` : cycle **1→3→7→14→30→1** (grille) — TAC-07.
  2. **Fiche Action** (rappel existant) : `InventoryCompactRoulette` **1..90** j (+ legacy >90) + roulettes heure/minute — FIC-04.
  3. **Panneau / éditeur balayage** : `ReminderDurationControl` jours/**semaines** (présentation) — distinct de la fiche.
  Les presets du cycle **ne remplacent pas** la durée libre en fiche.
- **Conditions :** Rappel actif pour (1)(2) ; ouverture éditeur pour (3).
- **Règles et paramètres :** Valeur hors grille conservée jusqu’au prochain tap de cycle.
- **États :** —
- **Exceptions :** —
- **Interactions :** TAC-07 ; RAP-01 ; FIC-04.
- **Applicabilité espaces :** Actions.
- **Données / persistance :** `interval_days`.
- **Critères de conformité observables :**
  - **Complet :** les trois surfaces coexistent avec rôles distincts.
  - **Incorrect :** une seule UI qui écrase les autres ; cycle qui empêche 1..90 en fiche.
- **Références :** §4.4 ; V4-15-C1
- **Statut décision :** Retenu

### OBJ-03 — Manipulation individuelle des précisions

- **Finalité :** Ajouter, modifier, retirer chaque point indépendamment.
- **Besoin :** Structurer l’intention sans sous-tâches.
- **Justification :** V4-15-C1.
- **Comportement attendu :** Liste à puces éditables ; ajout (`TreeStrokePlusIcon`) ; retrait (`Icons.close` / `TreeTrailingButton`) ; édition individuelle ; ordre conservé ; Action enregistrable **sans** précision ; pas de cases à cocher ni échéances par point ; plafond notes 2000.
- **Conditions :** Fiche Action (édition).
- **Règles et paramètres :** Sérialisation newline `ActionNotes` ; legacy monobloc → 1 point au chargement.
- **États :** 0..n points.
- **Exceptions :** —
- **Interactions :** OBJ-01 ; restitution sous-ligne / bulle (`ActionConsultationBody`).
- **Applicabilité espaces :** Actions.
- **Données / persistance :** `actions.notes` (pas de nouvelle colonne).
- **Critères de conformité observables :**
  - **Complet :** ajout 2ᵉ point, modif, retrait, restitution multi-puces sous-ligne et bulle.
  - **Partiel :** saisie multi mais restitution monobloc.
  - **Incorrect :** sous-tâches / checkboxes.
- **Références :** V4-15-C1
- **Statut décision :** Retenu (subdivision OBJ-01)

### RAP-07 — Acquittement de l’attention courante

- **Finalité :** Clore la présentation d’une occurrence due.
- **Besoin :** Distinguer prise de connaissance et programmation.
- **Justification :** RAP-04-C1 §4.9–4.10.
- **Comportement attendu :** **Consulter** = ouverture effective fiche action → acquitte + retire surfaces ; **Vu** = acquittement explicite sans fiche ; pose `acknowledged_occurrence_at` ; **ne** désactive **pas** le rappel ; nouvelle case de grille ultérieure = nouvelle attention.
- **Conditions :** Attention courante (due, enabled, hors snooze, non acquittée).
- **Règles et paramètres :** Une entrée d’attention / rappel ; dismiss shade ≠ acquittement ; cold start app ≠ acquittement.
- **États :** non acquitté / acquitté (occurrence).
- **Exceptions :** —
- **Interactions :** RAP-03 ; RAP-04 ; RAP-05 ; NAV-03.
- **Applicabilité espaces :** Surfaces cloche (4) + notifs.
- **Données / persistance :** `acknowledged_occurrence_at`.
- **Critères de conformité observables :**
  - **Complet :** Consulter/Vu retire cloche+notif ; programmation inchangée ; prochaine échéance peut réalerter.
  - **Incorrect :** dismiss = ack ; ouverture app seule = ack.
- **Références :** contrats §4.9–4.10 ; RAP-04-C1/C2
- **Statut décision :** Retenu

### RAP-08 — Bulle de rappel — composition et interactions

- **Finalité :** Restituer le contexte d’attention.
- **Besoin :** Comprendre quoi / pourquoi sans perdre le fil.
- **Justification :** RAP-01-C4 ; RAP-04-C6…C8 ; V4-15-C1.
- **Comportement attendu :** Ancrage cloche ; dimensionnement adaptatif ; contenu action (titre, précisions puces, décomptes temporels selon C6) ; actions Consulter / Vu / Reporter selon surface ; continuité restitution contextuelle (C8).
- **Conditions :** Ensemble d’attention non vide ou ouverture cloche.
- **Règles et paramètres :** Une entrée / rappel ; pas de plafond d’âge J2.
- **États :** —
- **Exceptions :** Limites OEM.
- **Interactions :** RAP-04 ; OBJ-01 ; RAP-02.
- **Applicabilité espaces :** AppBar transversal.
- **Données / persistance :** Lecture attention.
- **Critères de conformité observables :** Bulle lisible ; multi-puces si précisions ; report minutes accessible.
- **Références :** RAP-01-C4 ; RAP-04-C6–C8 ; V4-15-C1
- **Statut décision :** Retenu

### RAP-09 — Heure souhaitée et ancrage

- **Finalité :** Ancrer la grille au matin local (personnalisable en fiche).
- **Besoin :** Prévisibilité de l’avis.
- **Justification :** Contrats §4.5 ; V4-RAP-01 ; V4-15-C1.
- **Comportement attendu :** Défaut produit **08:00** locale ; fiche : roulettes h/min ; activation → `anchor_at` ; première échéance = premier matin strictement après `anchor_at + interval_days` ; modification intervalle = nouvel `anchor_at` ; pas de rattrapage en rafale.
- **Conditions :** Rappel enabled.
- **Règles et paramètres :** `morning` calculé ; snooze orthogonal.
- **États :** —
- **Exceptions :** Inexactitude AlarmManager acceptée (contrats).
- **Interactions :** RAP-01 ; FIC-04.
- **Applicabilité espaces :** Actions.
- **Données / persistance :** `anchor_at` ; heure désirée selon schéma courant.
- **Critères de conformité observables :** Changement fréquence recalcule ; pas de file d’occurrences.
- **Références :** §4.5 ; ReminderDesiredTimeSelector
- **Statut décision :** Retenu

### RAP-10 — Désactivation et retrait de rappel

- **Finalité :** Arrêter volontairement la mémoire périodique.
- **Besoin :** Contrôle utilisateur.
- **Justification :** §4.5 ; C7.
- **Comportement attendu :** `enabled=false` ; clear snooze ; clear attention ; annuler OS ; retrait explicite depuis fiche (`ReminderDurationControl` / retirer) ; cascade si action retirée.
- **Conditions :** Rappel existant.
- **Règles et paramètres :** Disable ≠ delete action ; réactivation = nouvelle activation (intervalle complet).
- **États :** enabled / disabled / absent.
- **Exceptions :** —
- **Interactions :** RAP-06 ; DON-04.
- **Applicabilité espaces :** Actions.
- **Données / persistance :** reminders + OS.
- **Critères de conformité observables :** Plus de N🔔 ni planification après disable/delete.
- **Références :** contrats §4.4–4.5
- **Statut décision :** Retenu

### RAP-11 — Occurrences et décomptes affichés

- **Finalité :** Informer sur le temps relatif à l’attention.
- **Besoin :** Lisibilité temporelle sans agenda.
- **Justification :** RAP-01-C6 ; C6 restitution.
- **Comportement attendu :** Libellés de décompte / pertinence selon règles C6 ; pas de date d’échéance métier exposée comme planning ; une attention courante à la fois.
- **Conditions :** Surfaces bulle / consultation.
- **Règles et paramètres :** Pas d’accumulation d’occurrences UI.
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP-08 ; INV-01.
- **Applicabilité espaces :** Surfaces rappel.
- **Données / persistance :** Calculé.
- **Critères de conformité observables :** Libellés cohérents ; pas de calendrier.
- **Références :** RAP-01-C6
- **Statut décision :** Retenu

### RAP-12 — Replanification et réconciliation

- **Finalité :** Maintenir la planification OS alignée sur la DB.
- **Besoin :** Fiabilité après restore / ouverture.
- **Justification :** Contrats §5/§8 ; SAU-02 ; RAP-04.
- **Comportement attendu :** Toute mutation rappel → recalcul prochaine case ; post-restore `cancelAll` + `reconcile` ; ouverture app recalcule sans écrire une fréquence nouvelle ; retards OS ne modifient pas `interval_days`.
- **Conditions :** Mutations / restore / cold start.
- **Règles et paramètres :** File durable + pont SQLite.
- **États :** —
- **Exceptions :** Limites OEM exact alarm.
- **Interactions :** SAU-02 ; RAP-05.
- **Applicabilité espaces :** Système.
- **Données / persistance :** DB + AlarmManager.
- **Critères de conformité observables :** Après restore, pas d’alarmes orphelines incohérentes ; dues réapparaissent selon policy.
- **Références :** backup_contract ; ReminderPolicy
- **Statut décision :** Retenu

### BIE-05 — Médias (photo principale)

- **Finalité :** Attacher une image au bien.
- **Besoin :** Reconnaissance visuelle.
- **Justification :** V2 M4-2a ; acquis V3 conservés.
- **Comportement attendu :** Photo principale sur fiche Bien ; indicateur en sous-ligne (icône image) si présent ; ne lève pas seul l’indicateur fiche non consultée.
- **Conditions :** Item Biens.
- **Règles et paramètres :** Stockage média selon contrats backup.
- **États :** absente / présente.
- **Exceptions :** —
- **Interactions :** ARB-19 ; SAU-02.
- **Applicabilité espaces :** Biens.
- **Données / persistance :** Fichiers médias + DB.
- **Critères de conformité observables :** Photo visible fiche ; icône sous-ligne.
- **Références :** V2 M4-2a ; Inventory-v3
- **Statut décision :** Retenu

### BIE-06 — Documents justificatifs

- **Finalité :** Attacher des documents au bien.
- **Besoin :** Preuves / manuels.
- **Justification :** V2 M4-2b ; V3.
- **Comportement attendu :** Documents sur fiche ; icône document en sous-ligne si `nodeHasDocuments`.
- **Conditions :** Item Biens.
- **Règles et paramètres :** Backup médias selon contrat.
- **États :** —
- **Exceptions :** —
- **Interactions :** ARB-19 ; SAU-02.
- **Applicabilité espaces :** Biens.
- **Données / persistance :** Fichiers + DB.
- **Critères de conformité observables :** Doc accessible ; icône sous-ligne.
- **Références :** V2 M4-2b
- **Statut décision :** Retenu

### STO-03 — Quantités et unités Stock

- **Finalité :** Compléter le niveau par quantité/unité lorsque pertinent.
- **Besoin :** Suivre les consommables.
- **Justification :** V2 M2.1 / simplification ; V3 ; graduation V4-04-C2 pour **niveaux**.
- **Comportement attendu :** Niveaux 1/¾/½/¼/0 restent le pilotage principal (STO-01) ; champs quantité/unité selon modèle V3 encore en vigueur pour les produits qui les portent ; cycle tap sur niveau.
- **Conditions :** `space=stock`.
- **Règles et paramètres :** Cinq niveaux retenus V4-04-C2.
- **États :** —
- **Exceptions :** Justification historique fine V1 parfois non explicite entrée par entrée.
- **Interactions :** ACH acquisition.
- **Applicabilité espaces :** Stock.
- **Données / persistance :** nodes.
- **Critères de conformité observables :** Niveau cyclable ; données quantité non perdues silencieusement si présentes.
- **Références :** V4-04-C2 ; Inventory-v3
- **Statut décision :** Retenu

### ACH-03 — Parcours d’acquisition

- **Finalité :** Transformer un besoin en bien ou stock.
- **Besoin :** Combler un manque.
- **Justification :** V2 M2.2 ; V3 ; contrats §4.8.
- **Comportement attendu :** RTL Acheter → parcours destination (Biens ou Stock) ; options créer/lier ; validation Engine ; **supprime** rappel besoin legacy s’il existe ; retire le besoin acquis.
- **Conditions :** Need À acheter.
- **Règles et paramètres :** Pas de transfert auto du rappel vers la destination.
- **États :** —
- **Exceptions :** —
- **Interactions :** REL-04 ; STO ; BIE.
- **Applicabilité espaces :** À acheter → Biens/Stock.
- **Données / persistance :** nodes + events.
- **Critères de conformité observables :** Besoin disparu ; destination créée/liée ; pas de rappel nœud nouveau.
- **Références :** §4.8 ; V3
- **Statut décision :** Retenu

### ACH-04 — Abandon de besoin

- **Finalité :** Renoncer à un besoin.
- **Besoin :** Nettoyer la liste.
- **Justification :** V3 ; §4.8.
- **Comportement attendu :** RTL Abandonner ; retire le besoin ; supprime rappel besoin legacy si présent.
- **Conditions :** Need.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** ACH-01.
- **Applicabilité espaces :** À acheter.
- **Données / persistance :** DB.
- **Critères de conformité observables :** Besoin absent après abandon.
- **Références :** §4.8
- **Statut décision :** Retenu

### TAC-11 — Création rapide inline (triple clic)

- **Finalité :** Créer sans fiche complète.
- **Besoin :** Progressivité.
- **Justification :** V3-06-H ; ACT-02 poseurs ; Actions = sœur.
- **Comportement attendu :** Triple clic selon politique gestes → ligne de saisie inline ; confirm/cancel ; pose indicateur non consulté selon matrice ; **Actions** : création **sœur** d’action (pas roulette biens sur emplacement — RET-04).
- **Conditions :** Types autorisés par espace.
- **Règles et paramètres :** Seuils `TreeGesturePolicy` ; session exclusive TAC-09.
- **États :** draft / saving.
- **Exceptions :** Racines / protections.
- **Interactions :** DON-06 ; BIE-04 ; ACT-06.
- **Applicabilité espaces :** A / S Actions.
- **Données / persistance :** Engine create.
- **Critères de conformité observables :** Nœud/action créé ; indicateur selon matrice.
- **Références :** V3-06-H ; ACT-02/06 ; UX-04
- **Statut décision :** Retenu

### MED-01 — Correspondance titre ↔ icône

- **Finalité :** Icône automatique stable.
- **Besoin :** Reconnaissance rapide.
- **Justification :** V2 M5-1 ; ICO lexique V4.
- **Comportement attendu :** Résolution par règles de priorité documentées (lexique / tokens) ; protections et abstention si ambigu ; pas d’invention silencieuse hors règles.
- **Conditions :** Affichage ligne / fiche.
- **Règles et paramètres :** Voir ICO-01 / LIN-* enrichis.
- **États :** résolue / abstention / défaut.
- **Exceptions :** Forçage manuel si existant.
- **Interactions :** ICO-01 ; LIN-01.
- **Applicabilité espaces :** Les quatre (projection Actions via nœuds).
- **Données / persistance :** Selon modèle icône.
- **Critères de conformité observables :** Même titre → même icône stable ; abstention documentée si applicable.
- **Références :** M5-1 ; rapports ICO V4
- **Statut décision :** Retenu
<!-- /SECTION:NEW_ENTRIES -->

<!-- SECTION:CORRESPONDANCE_REF05 -->
## Correspondance acquis V4-REF-05 ↔ entrées référentiel

| Acquis REF-05 (domaine) | Entrées REF-06 / C1 | Notes |
|---|---|---|
| Socle arborescent ×4 / `lib/app/tree/*` | IDN-03, ARB-01…19, TAC-01…11 | UX-04 ; particularités S documentées |
| Chromatique 21 / 60·11·51–79 / AppBar=nav / launch | CHR-01…05, DEM-01 | |
| Actions projection / FAB / sœur / indicateur / notes | ACT-01…07, DON-06, OBJ-01/03, TAC-11 | |
| Rappels Actions / minutes / cloche / notifs | RAP-01…12, FIC-04/05, TAC-07, REL-05 | |
| Valorisation / Stock 5 niveaux / Achats | BIE-02, STO-01/03, ACH-01/03/04 | |
| Sélecteur pas-à-pas | FIC-02, RET-09 | |
| Backup format2 / data10 / schema25 | SAU-01/02 | |
| Navigation 4 onglets / cloche / session | NAV-01…03, REL-05 | |
| Retrait rappel nœud | RET-01, STO-02 | |
| Retrait bien niveau Actions | RET-02, ACT-01 | |
| Retrait + branches / roulette biens Actions | RET-03/04 | |
| Retrait report jours / J0–J2 / consult sans effet | RET-06/07/08 | |
| Médias / documents | BIE-05/06 | Remontés C1 depuis V2 |
| Path / icon-only | ARB-05/06/16, ACH-02 | |
| Compteurs titre | ARB-07/18 | |
| Objectifs in-place V4-13 | BIE-03, REL-02 | Norme C1 |

**Exclusions volontaires (non des pertes) :** laboratoires RAP-03 R01/R02 non validés ; orientations V5 ; Stock temporel V4-00 (RET-10).

**Regroupements :** ACH-02 renvoie ARB-06 ; ARB-18 détaille ARB-07 ; OBJ-03 subdivise OBJ-01 ; FIC-05 clarifie TAC-07/FIC-04.

**Aucun acquis REF-05 en vigueur n’est volontairement omis** ; les détails V1/V2 additionnels sont intégrés lorsqu’une décision encore applicable a été retrouvée (médias, documents, acquisition, abandon, icônes).
<!-- /SECTION:CORRESPONDANCE_REF05 -->
