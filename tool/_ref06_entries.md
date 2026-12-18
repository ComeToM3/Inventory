# 1. Identité, philosophie et principes fondamentaux

### IDN-01 — Finalité — mémoire matérielle externe

- **Finalité :** Réduire la charge mentale liée aux possessions sans imposer planning ni productivité.
- **Besoin :** Se souvenir de ce que l’on possède, où, et des intentions associées.
- **Justification :** `Inventory-Philosophy.md` — raison d’être.
- **Comportement attendu :** Représente ressources, localisation, consommation, intentions et besoins ; ne prescrit pas le mode de vie.
- **Conditions :** Toujours.
- **Règles et paramètres :** Cinq principes — pertinence, progressivité, utilité, mémoire, liberté.
- **États :** N/A
- **Exceptions :** Orientations V5 / distribution hors V4 actif.
- **Interactions :** Cadre toute fonctionnalité ; utilité > effort.
- **Applicabilité espaces :** Transversal
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de gestionnaire de projets génériques ni d’agenda métier.
- **Références :** Philosophy ; GOV-01
- **Statut décision :** Retenu

### IDN-02 — Critère d’utilité des fonctionnalités

- **Finalité :** Éviter l’accumulation de mécanismes à faible valeur.
- **Besoin :** Gouverner les évolutions.
- **Justification :** Philosophy — critère directeur.
- **Comportement attendu :** Retenir une capacité seulement si utilité > effort.
- **Conditions :** Avant mandat d’implémentation.
- **Règles et paramètres :** Autonomie locale, simplicité, manipulation directe, sobriété, intégrité.
- **États :** N/A
- **Exceptions :** —
- **Interactions :** Tout mandat produit.
- **Applicabilité espaces :** Transversal
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de fonctionnalité spéculative hors mandat.
- **Références :** Philosophy ; `inventory-engineering.mdc`
- **Statut décision :** Retenu

### IDN-03 — Socle arborescent commun (principe)

- **Finalité :** Une grammaire d’interaction et de représentation partagée.
- **Besoin :** Continuité entre les quatre espaces.
- **Justification :** UX Principles §2 bis ; engineering §4.1.
- **Comportement attendu :** Mutualiser gestes, session, géométrie, création rapide, sous-lignes, balayages ; spécialiser données, visibilité, opérations métier.
- **Conditions :** Toute évolution arborescente.
- **Règles et paramètres :** Différence de contenu ≠ second moteur ; pas de monolithe forcé.
- **États :** N/A
- **Exceptions :** Particularités documentées (path Actions, icon-only À acheter).
- **Interactions :** ARB-*, TAC-*, espaces.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** N/A
- **Critères de conformité observables :** Responsabilités communes dans `lib/app/tree/`.
- **Références :** UX §2 bis ; V4-UX-04
- **Statut décision :** Retenu

---

# 2. Modèle de données, entités, hiérarchies et relations

### DON-01 — Nœuds d’inventaire (`nodes`)

- **Finalité :** Identité permanente des éléments matériels et structurels.
- **Besoin :** Emplacements, biens, contenants, stock, besoins.
- **Justification :** Référence V3 ; contrats V4 réutilisent.
- **Comportement attendu :** `id` stable, `parentId`, `space`, `type`, `name`, statut, timestamps ; propriétés selon type.
- **Conditions :** Écriture via `InventoryEngine` uniquement.
- **Règles et paramètres :** Espaces SQL `goods|stock|to_buy`. Types `location|item|item_container` (+ spécialisations).
- **États :** active / withdrawn (selon contrats).
- **Exceptions :** Racines permanentes ; « À classer ».
- **Interactions :** Actions → nœuds Biens ; rappels → actions.
- **Applicabilité espaces :** Biens/Stock/À acheter (Actions = projection)
- **Données / persistance :** Drift schéma **25** ; backup données **10**.
- **Critères de conformité observables :** CRUD préserve `id` ; pas d’écriture hors Engine.
- **Références :** `Inventory-v3.md` ; `testing.md` ; `inventory_models.dart`
- **Statut décision :** Retenu

### DON-02 — Racines permanentes

- **Finalité :** Ancrage stable par espace matériel.
- **Besoin :** Inventaire racine non destructible.
- **Justification :** V3 ; `PermanentRoots` ; testing.
- **Comportement attendu :** UUID fixes ; non renommables / supprimables / déplaçables comme nœuds ordinaires.
- **Conditions :** Bootstrap / `ensurePermanentRoot`.
- **Règles et paramètres :** Trois racines goods/stock/to_buy.
- **États :** Toujours présentes si DB valide.
- **Exceptions :** —
- **Interactions :** Parents ultimes.
- **Applicabilité espaces :** Biens, Stock, À acheter
- **Données / persistance :** IDs stables DB + backup.
- **Critères de conformité observables :** Impossible de retirer une racine.
- **Références :** `permanent_roots.dart`
- **Statut décision :** Retenu

### DON-03 — Actions

- **Finalité :** Intentions distinctes des nœuds, liées à un bien.
- **Besoin :** Mémoire d’intention sans agenda.
- **Justification :** Contrats V4 §3.
- **Comportement attendu :** `id`, `target_node_id` (Biens actif admissible), `title`, `origin`, `notes`, timestamps. Pas d’état Accompli/Abandonné ni échéance.
- **Conditions :** Cible `location|item|item_container` goods active.
- **Règles et paramètres :** Plusieurs actions / bien ; action sans rappel possible ; retrait action ≠ retrait bien.
- **États :** Existante / absente.
- **Exceptions :** Objectifs → actions `objective_*` sans rappel.
- **Interactions :** RAP-* ; projection ACT-* ; garde-fou retrait.
- **Applicabilité espaces :** Affichage Actions ; création aussi depuis Biens.
- **Données / persistance :** Table actions ; RESTRICT cible ; CASCADE rappels.
- **Critères de conformité observables :** Pas d’action orpheline admissible.
- **Références :** `v4-contrats` §3 ; ACT-02…07
- **Statut décision :** Retenu

### DON-04 — Rappels

- **Finalité :** Mémoire périodique sur action.
- **Besoin :** Réactiver l’attention sans date métier.
- **Justification :** V4-05-C6 ; RAP-04-C1.
- **Comportement attendu :** Un rappel / action. Champs `interval_days`, `enabled`, `anchor_at`, `snooze_until`, `acknowledged_occurrence_at`, heure locale.
- **Conditions :** Configurable uniquement sur action.
- **Règles et paramètres :** Lignes `node_id` legacy non planifiables / non configurables / pas de conversion auto.
- **États :** enabled/disabled ; report ; attention acquittée ou non.
- **Exceptions :** Suspension dérivée Stock legacy (§4.7) hors nouveau configurable.
- **Interactions :** Cloche, notifs, trailing Actions.
- **Applicabilité espaces :** Config Actions ; cloche 4 espaces.
- **Données / persistance :** Schéma 25 ; backup 10.
- **Critères de conformité observables :** Pas de création auto à la création d’élément.
- **Références :** contrats §4 ; V4-05-C6
- **Statut décision :** Retenu (recentré Actions)

### DON-05 — Emplacement système « À classer »

- **Finalité :** Destination technique des biens sans emplacement.
- **Besoin :** Parent admissible obligatoire.
- **Justification :** ACT-03 ; contrats §3.7.
- **Comportement attendu :** Enfant direct Inventaire, en tête, visible si non vide ; id `SystemLocations.unfiledGoodsId` ; protections structurantes.
- **Conditions :** Création indirecte bien (fiche Action, équivalents).
- **Règles et paramètres :** Indicateur fiche non consultée non applicable.
- **États :** Visible / masqué vide.
- **Exceptions :** —
- **Interactions :** Unicité ; projection.
- **Applicabilité espaces :** Biens (+ projection)
- **Données / persistance :** Id système stable.
- **Critères de conformité observables :** Engine refuse rename/delete/move/convert.
- **Références :** contrats §3.7 ; `system_locations.dart`
- **Statut décision :** Retenu

### DON-06 — Indicateur fiche non consultée

- **Finalité :** Signaler créations sans ouverture de fiche complète.
- **Besoin :** Repérer ce qui n’a pas été consulté/enrichi.
- **Justification :** ACT-02 §3.8 ; ACT-07.
- **Comportement attendu :** Point vert fixe à gauche avant traits ; pose/levée selon matrice poseurs ; disparition définitive à l’ouverture fiche complète.
- **Conditions :** Créations sans fiche (triple clic, objectif→action, acquisition nouveau, sœur, bien indirect).
- **Règles et paramètres :** Non levé par sous-ligne seule, cloche, rename rapide, expansion.
- **États :** `awaitingSheetConsultation` true/false.
- **Exceptions :** « À classer » ; racines ; fiches Créer validées.
- **Interactions :** `TreeUnconsultedIndicator`.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** Colonne + backup.
- **Critères de conformité observables :** Slot largeur constant ; pas de décalage indentation.
- **Références :** contrats §3.8 ; ACT-07
- **Statut décision :** Retenu

---

# 3. Grammaire arborescente commune

### ARB-01 — Racines et niveaux hiérarchiques

- **Finalité :** Représenter la profondeur.
- **Besoin :** Hiérarchie lisible.
- **Justification :** V3/V4 arbre.
- **Comportement attendu :** Indentation bornée ; profondeur visuelle clampée (`maxVisualIndent`).
- **Conditions :** Arbre.
- **Règles et paramètres :** `indentPerLevel` = `branchFromIconLeft` + `minElbowRun` + `branchToIconGap` (3+11+2).
- **États :** Profondeur 0…n.
- **Exceptions :** —
- **Interactions :** Guides, zones chromatiques.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Niveaux distincts jusqu’à profondeur visuelle 5.
- **Références :** `tree_hierarchy.dart` ; V4-10
- **Statut décision :** Retenu

### ARB-02 — Indentation et alignement

- **Finalité :** Aligner enfants sous parents.
- **Besoin :** Scan vertical.
- **Justification :** V3 Option C / V4-05-C7.
- **Comportement attendu :** Axe de guide à gauche de l’icône ; coude horizontal minimal 11 dp.
- **Conditions :** Rendu ligne.
- **Règles et paramètres :** Voir ARB-01.
- **États :** —
- **Exceptions :** —
- **Interactions :** Traits de liaison.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Axes distincts par niveau.
- **Références :** `tree_hierarchy.dart`
- **Statut décision :** Retenu

### ARB-03 — Ramifications et traits de liaison

- **Finalité :** Montrer la filiation.
- **Besoin :** Comprendre l’appartenance.
- **Justification :** V4-10 / C1.
- **Comportement attendu :** Rails coupés si branche close ; `continuesBelow` selon frères suivants.
- **Conditions :** Arbre non vide.
- **Règles et paramètres :** `strokeWidth` 1.2 ; couleur `treeGuide` d’harmonie.
- **États :** Ouvert / replié.
- **Exceptions :** Pas de rail traversant sous-arbre clos.
- **Interactions :** Gutter + peintre.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de rail orphelin injustifié.
- **Références :** V4-10 ; `TreeHierarchyGuidePainter`
- **Statut décision :** Retenu

### ARB-04 — Ouverture et repli progressifs

- **Finalité :** Contrôler la densité.
- **Besoin :** Explorer sans tout ouvrir.
- **Justification :** V3/V4.
- **Comportement attendu :** Tap court toggle expand si contenu expandable.
- **Conditions :** Nœud expandable.
- **Règles et paramètres :** État `_expanded` par contrôleur ; session par espace.
- **États :** expanded / collapsed / loading / error.
- **Exceptions :** Actions — révélation des feuilles distincte du expand matériel.
- **Interactions :** Ancrage Y.
- **Applicabilité espaces :** Commun + adaptation Actions
- **Données / persistance :** Session UI
- **Critères de conformité observables :** Branche ouverte montre enfants.
- **Références :** contrôleurs arbre
- **Statut décision :** Retenu

### ARB-05 — Compactage des chemins (Actions)

- **Finalité :** Densifier la projection (`A › B › C`).
- **Besoin :** Réduire les ancêtres sans feuilles.
- **Justification :** V4-08 / V4-11 / UX-04.
- **Comportement attendu :** Ancêtres structuraux éligibles fusionnés en `_PathSlot` ; tap segment → révélation temporaire.
- **Conditions :** Espace Actions seulement.
- **Règles et paramètres :** `nestBoost = nodes.length - 1` pour territoires.
- **États :** condensé / révélé.
- **Exceptions :** Biens/Stock : pas de path.
- **Interactions :** Territoires chromatiques.
- **Applicabilité espaces :** Actions (spécifique)
- **Données / persistance :** N/A
- **Critères de conformité observables :** Path interactif ; territoires peints (nest > 0).
- **Références :** `actions_tree_screen` ; UX-04
- **Statut décision :** Retenu (particularité)

### ARB-06 — Ancêtres iconographiques (À acheter)

- **Finalité :** Densifier Achats.
- **Besoin :** Prioriser les besoins.
- **Justification :** V4-08-C2.
- **Comportement attendu :** `toBuyIconOnly` : structural && expanded → icône seule ; titre en Semantics ; **nœud reste dans la liste**.
- **Conditions :** Espace `to_buy`.
- **Règles et paramètres :** Ne pas confondre masquage de titre et disparition du nœud.
- **États :** icon-only / titre.
- **Exceptions :** —
- **Interactions :** Guides inchangés.
- **Applicabilité espaces :** À acheter (spécifique)
- **Données / persistance :** N/A
- **Critères de conformité observables :** Icône visible ; label a11y ; enfants visibles.
- **Références :** V4-08-C2 ; UX-04
- **Statut décision :** Retenu (particularité)

### ARB-07 — Compteurs de contenu

- **Finalité :** Estimer le contenu `(n)`.
- **Besoin :** Anticiper l’ouverture.
- **Justification :** V4-12.
- **Comportement attendu :** `directChildCount` / `ensureDirectChildCounts` ; Actions : compteurs matériels indépendants de la projection.
- **Conditions :** Types `canContain`.
- **Règles et paramètres :** API unifiée UX-04.
- **États :** null si non chargé.
- **Exceptions :** —
- **Interactions :** Titres.
- **Applicabilité espaces :** Commun
- **Données / persistance :** Cache contrôleur
- **Critères de conformité observables :** `(n)` cohérent après chargement.
- **Références :** V4-12 ; UX-04
- **Statut décision :** Retenu

### ARB-08 — Sous-lignes contextuelles

- **Finalité :** Info secondaire sous la ligne.
- **Besoin :** Enrichir sans quitter l’arbre.
- **Justification :** V3 STAB ; V4.
- **Comportement attendu :** Appui moyen ouvre/ferme ; contenu selon espace (`InventoryInlineSheet` / `ActionConsultationBody`).
- **Conditions :** Ligne concernée.
- **Règles et paramètres :** Pass-through guides ; crayon selon règles.
- **États :** ouverte / fermée.
- **Exceptions :** Exclusive avec certains états `_ix`.
- **Interactions :** Session interaction.
- **Applicabilité espaces :** Commun (contenu spécialisé)
- **Données / persistance :** Lecture DB / médias / notes
- **Critères de conformité observables :** Alignement indentation+1.
- **Références :** STAB/ARCH-03
- **Statut décision :** Retenu

### ARB-09 — Zones A / B / C

- **Finalité :** Titre | valeurs | commandes.
- **Besoin :** Stabilité géométrique.
- **Justification :** V3/V4 ; UX-02.
- **Comportement attendu :** Zone B `priceColumnWidth` 56 ; Zone C `actionColumnWidth` 40 ; rappel 44. Actions : Zone C réservée même si vide sur branches.
- **Conditions :** Lignes avec trailing.
- **Règles et paramètres :** Actions sans Zone B prix.
- **États :** —
- **Exceptions :** —
- **Interactions :** Lumière de convergence.
- **Applicabilité espaces :** Commun + adaptation
- **Données / persistance :** N/A
- **Critères de conformité observables :** Titres ne chevauchent pas Zone C.
- **Références :** `TreeHierarchy` ; UX-04
- **Statut décision :** Retenu

### ARB-10 — Géométrie et densité des lignes

- **Finalité :** Hauteur tactile cohérente.
- **Besoin :** Harmoniser les quatre espaces.
- **Justification :** UX-04.
- **Comportement attendu :** `minRowHeight` 40 ; `contentVerticalPadding` 6 ; location pad 0/2.
- **Conditions :** Toutes lignes arbre.
- **Règles et paramètres :** Plancher via trailing SizedBox.
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Densité comparable Biens ↔ Actions.
- **Références :** `TreeHierarchy.minRowHeight`
- **Statut décision :** Retenu

### ARB-11 — Centrage des arborescences courtes

- **Finalité :** Confort initial.
- **Besoin :** Arbres peu peuplés.
- **Justification :** V4-11.
- **Comportement attendu :** `TreeRestingAlign` si `!holdTreeAnchor`.
- **Conditions :** Viewport > contenu.
- **Règles et paramètres :** Hold si quick/info/valuation/reminder/drag/IME.
- **États :** centré / ancré.
- **Exceptions :** Pas de recentrage pendant interaction.
- **Interactions :** `TreeGeometryPolicy`.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Pas de saut sous le doigt.
- **Références :** `tree_resting_align` ; V4-11-C2
- **Statut décision :** Retenu

### ARB-12 — Ancrage visuel (Y)

- **Finalité :** Préserver la position pendant les changements de layout.
- **Besoin :** Expand / info / path.
- **Justification :** V4-11-C2 ; UX-04.
- **Comportement attendu :** `TreeRowYAnchor.runKeeping` ; clés = id nu (paths `path-…`, sœurs `sister-…`).
- **Conditions :** Interaction layout.
- **Règles et paramètres :** Clés préfixées `branch-`/`action-` = défaut (corrigé UX-04).
- **États :** —
- **Exceptions :** —
- **Interactions :** Expand/info/path.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Y stable après correction.
- **Références :** `tree_row_y_anchor` ; UX-04
- **Statut décision :** Retenu

### ARB-13 — Défilement

- **Finalité :** Parcourir les grands arbres.
- **Besoin :** Contenu > viewport.
- **Justification :** V3/V4.
- **Comportement attendu :** `ClampingScrollPhysics` ; lock si swipe (et drag Biens) ; padding bas 88.
- **Conditions :** Contenu long.
- **Règles et paramètres :** Actions : pas `pressArmed` sans drag.
- **États :** —
- **Exceptions :** —
- **Interactions :** Ferme info/swipe au scroll utilisateur.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Scroll fluide hors lock légitime.
- **Références :** écrans arbre ; UX-04
- **Statut décision :** Retenu

### ARB-14 — États vides, erreur, chargement

- **Finalité :** Feedback clair.
- **Besoin :** Éviter écran silencieux.
- **Justification :** UX-04.
- **Comportement attendu :** Spinner sémantique ; `TreeEmptyMessage` ; retry / add root selon espace.
- **Conditions :** Liste vide ou erreur.
- **Règles et paramètres :** Actions : `actionsNeedGoods` sans add root.
- **États :** loading / error / empty / ready.
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Message lisible + action de reprise si erreur.
- **Références :** `tree_empty_message.dart`
- **Statut décision :** Retenu

### ARB-15 — Composition graphique hiérarchique

- **Finalité :** Territoires imbriqués lisibles.
- **Besoin :** Continuité de surface.
- **Justification :** UX-02-C2.
- **Comportement attendu :** Master fill + territoires `saveLayer` densité 60 % + lumière 51→79 % ; fusion 11 % ; `nestLevel == 0` non peint.
- **Conditions :** Rôles de zone.
- **Règles et paramètres :** Paths Actions : `nestBoost`.
- **États :** —
- **Exceptions :** —
- **Interactions :** Harmonie.
- **Applicabilité espaces :** Commun
- **Données / persistance :** N/A
- **Critères de conformité observables :** Continuité chromatique surface de travail.
- **Références :** `tree_zone_surface` ; `AppearanceDefaults`
- **Statut décision :** Retenu

---

# 4. Grammaire tactile et interactions

### TAC-01 — Tap court

- **Finalité :** Expansion / contexte.
- **Besoin :** Sélection primaire.
- **Justification :** V3 D ; ARCH-03.
- **Comportement attendu :** Tap < 350 ms : toggle expand / sélection.
- **Conditions :** Ligne pressable.
- **Règles et paramètres :** `mediumPress=350ms` ; `longPress=850ms` ; `tripleGap=350ms`.
- **États :** —
- **Exceptions :** Si held ≥ medium → autre branche.
- **Interactions :** Séquence de taps `_ix`.
- **Applicabilité espaces :** Commun (contenu spécialisé)
- **Données / persistance :** Session UI
- **Critères de conformité observables :** Expand sans ouvrir info.
- **Références :** `TreeGesturePolicy`
- **Statut décision :** Retenu

### TAC-02 — Appui moyen

- **Finalité :** Ouvrir la sous-ligne.
- **Besoin :** Consultation sans naviguer.
- **Justification :** V3 ; C7 OEM.
- **Comportement attendu :** 350–850 ms : toggle info pendant le hold.
- **Conditions :** Ligne.
- **Règles et paramètres :** `TreeRowPressDetector` / Listener Biens.
- **États :** info open/closed
- **Exceptions :** Draft create non vide peut bloquer.
- **Interactions :** `_ix.toggleInfo` ; ancrage Y.
- **Applicabilité espaces :** Commun
- **Données / persistance :** —
- **Critères de conformité observables :** Sous-ligne apparaît/disparaît.
- **Références :** ARCH-03 ; C7
- **Statut décision :** Retenu

### TAC-03 — Appui long + déplacement

- **Finalité :** Réorganiser.
- **Besoin :** Déplacer / réordonner.
- **Justification :** V3.
- **Comportement attendu :** ≥850 ms + drag ; `dragTouchSlop` 56 isolé du swipe.
- **Conditions :** Nœuds non protégés ; **pas Actions**.
- **Règles et paramètres :** `LongPressDraggable` Biens/Stock/Achats.
- **États :** dragging / hover nest|before|after
- **Exceptions :** Racines protégées.
- **Interactions :** Organize drop → Engine.
- **Applicabilité espaces :** Biens, Stock, À acheter
- **Données / persistance :** move/reorder
- **Critères de conformité observables :** Drop valide déplace.
- **Références :** `TreeGesturePolicy.dragTouchSlop`
- **Statut décision :** Retenu

### TAC-04 — Triple clic

- **Finalité :** Création rapide.
- **Besoin :** Saisie minimale.
- **Justification :** UX §2 bis ; ACT-06.
- **Comportement attendu :** 3 taps dans `tripleGap`. Biens/Stock/Achats : sibling. Actions : sœur même `target`.
- **Conditions :** Éligibilité type.
- **Règles et paramètres :** Pas de roulette biens sur Actions.
- **États :** quick create open
- **Exceptions :** 3e tap emplacement Actions : reset sans create.
- **Interactions :** Session quick ; indicateur pose.
- **Applicabilité espaces :** Commun (contenu spécialisé)
- **Données / persistance :** Création Engine
- **Critères de conformité observables :** Ligne saisie inline.
- **Références :** ACT-06 ; contrats
- **Statut décision :** Retenu

### TAC-05 — Balayage LTR

- **Finalité :** Commandes rename / retire / delete / (rappel).
- **Besoin :** Actions contextuelles.
- **Justification :** `TreeGesturePolicy`.
- **Comportement attendu :** Slot 44 dp ; leading selon type. Actions leaves : rename/delete/activate rappel. Rappel nœud OFF.
- **Conditions :** `swipeEnabled`.
- **Règles et paramètres :** Pas swipe sur branches Actions.
- **États :** swipe offset
- **Exceptions :** —
- **Interactions :** `TreeSwipeRow`
- **Applicabilité espaces :** Matrice par espace
- **Données / persistance :** Mutations
- **Critères de conformité observables :** Slots visibles.
- **Références :** `tree_gesture_policy.dart`
- **Statut décision :** Retenu

### TAC-06 — Balayage RTL

- **Finalité :** Objectifs ou acquisition.
- **Besoin :** Intentions / besoins.
- **Justification :** V3/V4.
- **Comportement attendu :** Biens item : 4 objectifs ; need : Acheter/Abandonner.
- **Conditions :** Types concernés.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** Stock product typiquement LTR only.
- **Interactions :** Objectifs → actions.
- **Applicabilité espaces :** Biens / À acheter
- **Données / persistance :** Engine
- **Critères de conformité observables :** Commandes RTL présentes.
- **Références :** `trailingSwipeCount`
- **Statut décision :** Retenu

### TAC-07 — Tap trailing rappel `N🔔`

- **Finalité :** Cycle ou édition d’intervalle.
- **Besoin :** Ajuster la fréquence.
- **Justification :** RAP-01 ; C5/C7.
- **Comportement attendu :** Cycle 1→3→7→14→30→1 ; édition via `openReminderEditor`.
- **Conditions :** Rappel **actif** Actions.
- **Règles et paramètres :** Sans rappel actif : pas de cloche ligne (C7).
- **États :** editing / idle
- **Exceptions :** —
- **Interactions :** `setReminderInterval`
- **Applicabilité espaces :** Actions
- **Données / persistance :** reminders
- **Critères de conformité observables :** Intervalle mis à jour.
- **Références :** `ReminderDefaults.quickCycleDays`
- **Statut décision :** Retenu

### TAC-08 — Tap valorisation / niveau

- **Finalité :** Édition inline.
- **Besoin :** Ajuster valeur ou stock.
- **Justification :** V4-05-C4.
- **Comportement attendu :** Zone B éditable Biens items ; cycle niveau Stock.
- **Conditions :** `valuationEditable` / produit stock.
- **Règles et paramètres :** Roulettes compactes.
- **États :** editing
- **Exceptions :** —
- **Interactions :** Engine valuation/stock.
- **Applicabilité espaces :** Biens / Stock
- **Données / persistance :** nodes
- **Critères de conformité observables :** Valeur affichée change.
- **Références :** `valuationEditable`
- **Statut décision :** Retenu

### TAC-09 — Session d’interaction

- **Finalité :** Exclusivité des états.
- **Besoin :** Éviter conflits de gestes.
- **Justification :** ARCH-03.
- **Comportement attendu :** `TreeInteractionCoordinator` : info, swipe, quick, valuation, reminder selon règles.
- **Conditions :** Arbre.
- **Règles et paramètres :** `clearTransientUi` ; `blocksSpaceSwipe`.
- **États :** snapshot de session
- **Exceptions :** Rename toujours fermable ; create draft non vide préservé.
- **Interactions :** Géométrie hold.
- **Applicabilité espaces :** Commun
- **Données / persistance :** UI only
- **Critères de conformité observables :** Un mode dominant à la fois.
- **Références :** `tree_interaction_*`
- **Statut décision :** Retenu

### TAC-10 — Validation / annulation inline

- **Finalité :** Contrôler la saisie (`✓` / `×`).
- **Besoin :** Commit ou abandon.
- **Justification :** V3/V4.
- **Comportement attendu :** Confirm → Engine ; cancel → restore UI.
- **Conditions :** Quick / valuation / reminder edit.
- **Règles et paramètres :** Géométrie `✓` hors Zone B.
- **États :** saving
- **Exceptions :** `InventoryException` → messages.
- **Interactions :** —
- **Applicabilité espaces :** Commun
- **Données / persistance :** DB
- **Critères de conformité observables :** Données cohérentes après commit.
- **Références :** écrans arbre
- **Statut décision :** Retenu

---

# 5–8. Espaces Biens, Stock, À acheter, Actions

### BIE-01 — Responsabilité Biens

- **Finalité :** Possessions et structure.
- **Besoin :** Mémoire matérielle.
- **Justification :** V3 B.
- **Comportement attendu :** Emplacements, biens, contenants, valeurs, objectifs, docs/photos, historique de retrait.
- **Conditions :** `space=goods`.
- **Règles et paramètres :** Unicité noms item/container.
- **États :** —
- **Exceptions :** —
- **Interactions :** Actions ; rappels via actions.
- **Applicabilité espaces :** Biens
- **Données / persistance :** nodes + médias
- **Critères de conformité observables :** Parcours CRUD.
- **Références :** `Inventory-v3.md` ; ACT-03
- **Statut décision :** Retenu

### BIE-02 — Valorisation

- **Finalité :** Prix ou cœurs.
- **Besoin :** Estimer patrimoine / attachement.
- **Justification :** V3.
- **Comportement attendu :** Financière ou sentimentale exclusive ; totaux sous-arbre en sous-ligne.
- **Conditions :** Items Biens.
- **Règles et paramètres :** Édition inline Zone B.
- **États :** —
- **Exceptions :** —
- **Interactions :** Recherche.
- **Applicabilité espaces :** Biens
- **Données / persistance :** valuation
- **Critères de conformité observables :** Affichage `$` ou cœurs.
- **Références :** V3 ; V4-05-C4
- **Statut décision :** Retenu

### BIE-03 — Objectifs bien

- **Finalité :** Intentions structurelles Vendre/Donner/Réparer.
- **Besoin :** Lier possession et action.
- **Justification :** Contrats §3.4.
- **Comportement attendu :** Attribution crée action `objective_*` sans rappel ; changement retire l’ancienne ; retrait manuel action : objectif conservé sans recréation.
- **Conditions :** Item Biens.
- **Règles et paramètres :** Anti-doublon sur `origin`.
- **États :** Aucun / Vendre / Donner / Réparer
- **Exceptions :** —
- **Interactions :** ACT création.
- **Applicabilité espaces :** Biens
- **Données / persistance :** nodes + actions
- **Critères de conformité observables :** Action objective cohérente.
- **Références :** contrats §3.4
- **Statut décision :** Retenu

### BIE-04 — Création Biens

- **Finalité :** Ajouter des éléments.
- **Besoin :** Progressivité.
- **Justification :** V3.
- **Comportement attendu :** Triple clic rapide ; `+` ligne → fiche ; sélecteur position.
- **Conditions :** —
- **Règles et paramètres :** Indicateur selon matrice poseurs.
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Biens
- **Données / persistance :** nodes
- **Critères de conformité observables :** Nœud visible.
- **Références :** V3 ; ACT-02 poseurs
- **Statut décision :** Retenu

### STO-01 — Responsabilité Stock

- **Finalité :** Consommables et niveaux.
- **Besoin :** Disponibilité.
- **Justification :** V3 ; V4-04-C2 graduation.
- **Comportement attendu :** Niveaux **1 / ¾ / ½ / ¼ / 0** ; cycle tap.
- **Conditions :** `space=stock`.
- **Règles et paramètres :** Cinq niveaux.
- **États :** 5 niveaux
- **Exceptions :** —
- **Interactions :** Acquisition depuis Achats.
- **Applicabilité espaces :** Stock
- **Données / persistance :** quantity/level
- **Critères de conformité observables :** Niveau visible et cyclable.
- **Références :** `v4-04-c2` graduation
- **Statut décision :** Retenu

### STO-02 — Pas de rappel Stock configurable

- **Finalité :** Éviter une double grammaire.
- **Besoin :** Intentions → Actions.
- **Justification :** V4-05-C6.
- **Comportement attendu :** `reminderEligible=false` ; pas de config nœud.
- **Conditions :** Toujours.
- **Règles et paramètres :** Legacy `node_id` non planifiable.
- **États :** —
- **Exceptions :** Mentions blueprint Partie II = dette documentaire (A1).
- **Interactions :** RAP Actions.
- **Applicabilité espaces :** Stock (et nœuds matériels)
- **Données / persistance :** legacy possible
- **Critères de conformité observables :** Aucune UI rappel nœud.
- **Références :** V4-05-C6
- **Statut décision :** Retenu (retrait rappel nœud)

### ACH-01 — Responsabilité À acheter

- **Finalité :** Besoins d’achat.
- **Besoin :** Suivre les manques.
- **Justification :** V3.
- **Comportement attendu :** Besoins, quantités, acquisition Biens/Stock, abandon ; RTL Acheter/Abandonner.
- **Conditions :** `space=to_buy`.
- **Règles et paramètres :** Acquisition/abandon : rappel besoin legacy supprimé si présent.
- **États :** —
- **Exceptions :** —
- **Interactions :** Purchase flow.
- **Applicabilité espaces :** À acheter
- **Données / persistance :** nodes + events
- **Critères de conformité observables :** Acquisition crée/lie destination.
- **Références :** V3 ; contrats §4.8
- **Statut décision :** Retenu

### ACH-02 — Présentation icon-only

- **Finalité :** Densité Achats (voir ARB-06).
- **Besoin :** Prioriser besoins.
- **Justification :** V4-08-C2.
- **Comportement attendu :** Identique ARB-06.
- **Conditions :** À acheter.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** ARB-06
- **Applicabilité espaces :** À acheter
- **Données / persistance :** N/A
- **Critères de conformité observables :** Voir ARB-06.
- **Références :** V4-08-C2
- **Statut décision :** Retenu (particularité)

### ACT-01 — Projection dérivée

- **Finalité :** Montrer les intentions dans le contexte matériel.
- **Besoin :** Sans 4ᵉ `space` SQL.
- **Justification :** ACT-02.
- **Comportement attendu :** Feuilles sous parent du bien ; emplacements visibles ; biens hors rôle masqués.
- **Conditions :** Onglet Actions.
- **Règles et paramètres :** Pas de copie intégrale Biens ; « À classer » vide masqué.
- **États :** —
- **Exceptions :** —
- **Interactions :** DON-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** Lecture Biens+actions
- **Critères de conformité observables :** Projection cohérente après mutations Biens.
- **Références :** contrats §3.2
- **Statut décision :** Retenu

### ACT-02 — FAB création complète

- **Finalité :** Créer une action sans préassociation.
- **Besoin :** Parcours principal.
- **Justification :** ACT-06.
- **Comportement attendu :** FAB `+` ouvre fiche ; association obligatoire à l’enregistrement ; pas de `+` ligne branches.
- **Conditions :** Actions.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Fiche ; sélecteur.
- **Applicabilité espaces :** Actions
- **Données / persistance :** actions (+ bien éventuel)
- **Critères de conformité observables :** Action créée.
- **Références :** ACT-06
- **Statut décision :** Retenu

### ACT-03 — Balayage Biens → Créer une action

- **Finalité :** Créer depuis une possession.
- **Besoin :** Raccourci.
- **Justification :** ACT-06.
- **Comportement attendu :** Cran LTR préassocie le bien ; ne change pas l’objectif.
- **Conditions :** Item/container Biens.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Fiche Action.
- **Applicabilité espaces :** Biens → Actions
- **Données / persistance :** actions
- **Critères de conformité observables :** Fiche préremplie cible.
- **Références :** contrats §3.3
- **Statut décision :** Retenu

### ACT-04 — Sœur triple clic

- **Finalité :** Ajouter une intention sur le même bien.
- **Besoin :** Rapidité.
- **Justification :** ACT-06.
- **Comportement attendu :** Inline titre ; hérite `target` ; pose indicateur.
- **Conditions :** Action leaf.
- **Règles et paramètres :** Sans roulette.
- **États :** —
- **Exceptions :** —
- **Interactions :** Quick create.
- **Applicabilité espaces :** Actions
- **Données / persistance :** actions
- **Critères de conformité observables :** Nouvelle feuille.
- **Références :** ACT-06
- **Statut décision :** Retenu

### ACT-05 — Pas de drag Actions

- **Finalité :** Éviter le conflit avec la consultation.
- **Besoin :** Stabilité.
- **Justification :** UX-04 / C7.
- **Comportement attendu :** Pas de `LongPressDraggable` ; pas de `pressArmed`.
- **Conditions :** Actions.
- **Règles et paramètres :** Organisation via Biens.
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Actions
- **Données / persistance :** N/A
- **Critères de conformité observables :** Scroll libre ; medium info fiable.
- **Références :** UX-04
- **Statut décision :** Retenu (retrait drag)

### ACT-06 — Révélation et compactage

- **Finalité :** Densité de projection.
- **Besoin :** Arbres d’intentions lisibles.
- **Justification :** V4-11.
- **Comportement attendu :** Feuilles repliées par défaut ; path condensé ; révélation progressive.
- **Conditions :** Actions.
- **Règles et paramètres :** Voir ARB-05.
- **États :** —
- **Exceptions :** —
- **Interactions :** ARB-05
- **Applicabilité espaces :** Actions
- **Données / persistance :** UI
- **Critères de conformité observables :** Path / révélation.
- **Références :** V4-11
- **Statut décision :** Retenu

### ACT-07 — Commandes de ligne Actions

- **Finalité :** Agir sur les intentions.
- **Besoin :** Rename / delete / rappel sur feuilles.
- **Justification :** ACT / RAP.
- **Comportement attendu :** Swipe leaves ; **pas** `+` branches ; **pas** swipe branches ; info branch sans crayon (`showEditButton: false`) ; Zone C réserve vide sur branches.
- **Conditions :** Leaves vs branches.
- **Règles et paramètres :** `+` branch volontairement retiré (RET-03).
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP activate.
- **Applicabilité espaces :** Actions
- **Données / persistance :** —
- **Critères de conformité observables :** Leaves swipeables ; branches sans `+`.
- **Références :** ACT-02 retraits ; UX-04
- **Statut décision :** Retenu

---

# 9. Relations et communications entre espaces

### REL-01 — Biens → Actions (création)

- **Finalité :** Ouvrir une intention depuis un bien.
- **Besoin :** Continuité.
- **Justification :** ACT-06.
- **Comportement attendu :** Balayage « Créer une action ».
- **Conditions :** Item Biens.
- **Règles et paramètres :** Préassociation `target_node_id`.
- **États :** —
- **Exceptions :** —
- **Interactions :** ACT-03
- **Applicabilité espaces :** Biens → Actions
- **Données / persistance :** —
- **Critères de conformité observables :** Fiche ouverte.
- **Références :** contrats §3.3
- **Statut décision :** Retenu

### REL-02 — Objectifs → Actions

- **Finalité :** Matérialiser l’intention.
- **Besoin :** Mémoire.
- **Justification :** §3.4.
- **Comportement attendu :** Création auto anti-doublon `origin` ; sans rappel.
- **Conditions :** Changement d’objectif.
- **Règles et paramètres :** Retrait manuel sans recréation.
- **États :** —
- **Exceptions :** —
- **Interactions :** BIE-03
- **Applicabilité espaces :** Biens / Actions
- **Données / persistance :** actions
- **Critères de conformité observables :** Action objective existe.
- **Références :** contrats
- **Statut décision :** Retenu

### REL-03 — Actions → Biens (identité)

- **Finalité :** Suivre renommage / déplacement.
- **Besoin :** Cohérence.
- **Justification :** §3.2.
- **Comportement attendu :** Projection via `target_node_id` ; pas de lien par homonymie.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** DON-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** —
- **Critères de conformité observables :** Sous-ligne nom à jour.
- **Références :** contrats
- **Statut décision :** Retenu

### REL-04 — À acheter → Biens / Stock

- **Finalité :** Acquérir.
- **Besoin :** Combler un besoin.
- **Justification :** V3.
- **Comportement attendu :** Parcours acquisition ; options de destination.
- **Conditions :** Need.
- **Règles et paramètres :** Supprime rappel besoin legacy.
- **États :** —
- **Exceptions :** —
- **Interactions :** ACH-01
- **Applicabilité espaces :** Achats → Biens/Stock
- **Données / persistance :** nodes
- **Critères de conformité observables :** Besoin retiré ; destination créée ou liée.
- **Références :** V3 ; §4.8
- **Statut décision :** Retenu

### REL-05 — Cloche transversale

- **Finalité :** Attention multi-espaces.
- **Besoin :** Consulter les dus.
- **Justification :** RAP-04.
- **Comportement attendu :** AppBar 4 espaces ; Consulter / Vu / Reporter ; sans plafond d’âge.
- **Conditions :** Ensemble d’attention.
- **Règles et paramètres :** Pastille = effectif.
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP-*
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** `acknowledged_occurrence_at`
- **Critères de conformité observables :** Entrées = ensemble d’attention.
- **Références :** contrats §10.1
- **Statut décision :** Retenu

---

# 10. Fiches, formulaires, sélecteurs et roulettes

### FIC-01 — Fiches création / édition

- **Finalité :** Saisie complète.
- **Besoin :** Enrichissement.
- **Justification :** V3/V4.
- **Comportement attendu :** Formulaires par type ; validation Engine ; progressivité des champs.
- **Conditions :** Via `+` / FAB / menu.
- **Règles et paramètres :** Indicateur non posé si fiche présentée.
- **États :** —
- **Exceptions :** —
- **Interactions :** Poseurs DON-06
- **Applicabilité espaces :** Selon espace
- **Données / persistance :** DB
- **Critères de conformité observables :** Enregistrement OK / erreur.
- **Références :** V3 ; ACT
- **Statut décision :** Retenu

### FIC-02 — Sélecteur hiérarchique pas-à-pas

- **Finalité :** Choisir parent / cible.
- **Besoin :** Remplacer le dropdown.
- **Justification :** V4-17.
- **Comportement attendu :** `InventoryHierarchyStepSelector` ; ~80 dp ; commandes `+` · ↓ · ↑ ; pas de scroll interne de roulette position.
- **Conditions :** Fiches position / cible.
- **Règles et paramètres :** Dropdown legacy retiré.
- **États :** —
- **Exceptions :** —
- **Interactions :** Parent field.
- **Applicabilité espaces :** Biens/Stock/Achats/Actions (cible)
- **Données / persistance :** N/A
- **Critères de conformité observables :** Navigation de niveaux.
- **Références :** V4-17
- **Statut décision :** Retenu

### FIC-03 — Roulettes métier

- **Finalité :** Valeurs numériques.
- **Besoin :** Saisie dense.
- **Justification :** V3/V4.
- **Comportement attendu :** Finance, stock, durée rappel 1–90 j, snooze minutes.
- **Conditions :** Édition inline / fiche.
- **Règles et paramètres :** `InventoryCompactRoulette`.
- **États :** —
- **Exceptions :** —
- **Interactions :** TAC-08
- **Applicabilité espaces :** Selon champ
- **Données / persistance :** DB
- **Critères de conformité observables :** Valeur commitée.
- **Références :** V4-RAP-01 ; V4-17
- **Statut décision :** Retenu

### FIC-04 — Fiche Action — temporalité rappel

- **Finalité :** Configurer un rappel existant (fréquence / heure).
- **Besoin :** Personnaliser après activation.
- **Justification :** RAP-01 ; C4 ; §4.4 C7.
- **Comportement attendu :** Sélecteurs intervalle + heure **si** `reminder != null` en édition. Activation initiale = swipe 7 j puis fiche / trailing.
- **Conditions :** Édition action avec rappel.
- **Règles et paramètres :** Pas de dates d’échéance.
- **États :** —
- **Exceptions :** Absents en création / sans rappel — parcours voulu C7, pas disparition de capacité.
- **Interactions :** RAP-*
- **Applicabilité espaces :** Actions
- **Données / persistance :** reminders
- **Critères de conformité observables :** Champs visibles si rappel.
- **Références :** `action_creation_screen` ; contrats §4.4
- **Statut décision :** Retenu

---

# 11. Objectifs, intentions et précisions

### OBJ-01 — Précisions d’action (notes)

- **Finalité :** Détails libres.
- **Besoin :** Clarifier l’intention.
- **Justification :** V4-15-C1.
- **Comportement attendu :** Points newline ; UI puces ; legacy monobloc = 1 point.
- **Conditions :** Actions.
- **Règles et paramètres :** `ActionNotes`.
- **États :** —
- **Exceptions :** —
- **Interactions :** Sous-ligne / fiche.
- **Applicabilité espaces :** Actions
- **Données / persistance :** `actions.notes`
- **Critères de conformité observables :** Points listés.
- **Références :** `ActionNotes`
- **Statut décision :** Retenu

### OBJ-02 — Origine d’action

- **Finalité :** Traçabilité de création.
- **Besoin :** Anti-doublon objectifs.
- **Justification :** §3.1 / §3.4.
- **Comportement attendu :** `origin` manuel vs `objective_*` ; affichage sobre.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** §3.4
- **Applicabilité espaces :** Actions
- **Données / persistance :** `actions.origin`
- **Critères de conformité observables :** Origin persisté.
- **Références :** contrats
- **Statut décision :** Retenu

---

# 12. Rappels, temporalité et notifications

### RAP-01 — Récurrence en jours

- **Finalité :** Mémoire périodique sans agenda.
- **Besoin :** Réactivation.
- **Justification :** §4.4–4.5.
- **Comportement attendu :** `interval_days ≥ 1` ; défaut activation 7 ; premier avis après intervalle complet ; matin 08:00 (heure personnalisable).
- **Conditions :** Rappel enabled.
- **Règles et paramètres :** Modification intervalle = nouvel `anchor_at` ; pas de rattrapage en rafale.
- **États :** enabled / disabled
- **Exceptions :** —
- **Interactions :** Policy.
- **Applicabilité espaces :** Actions
- **Données / persistance :** reminders
- **Critères de conformité observables :** Prochaine échéance cohérente.
- **Références :** contrats §4
- **Statut décision :** Retenu

### RAP-02 — Report en minutes

- **Finalité :** Différer la présentation le jour même.
- **Besoin :** Intervention ponctuelle.
- **Justification :** RAP-04-C1 §4.6.
- **Comportement attendu :** Presets 5/10/15/30/60 ; refuse le lendemain ; ne change pas interval/anchor.
- **Conditions :** Attention courante.
- **Règles et paramètres :** Legacy snooze jours conservé jusqu’échéance.
- **États :** snoozed
- **Exceptions :** —
- **Interactions :** Notifs / cloche.
- **Applicabilité espaces :** Surfaces d’attention
- **Données / persistance :** `snooze_until`
- **Critères de conformité observables :** Reprise sensorielle autorisée à échéance report.
- **Références :** `ReminderDefaults.snoozePresetMinutes`
- **Statut décision :** Retenu

### RAP-03 — Axes orthogonaux

- **Finalité :** Séparer programmation / présentation / prise de connaissance.
- **Besoin :** Clarté métier.
- **Justification :** §4.9.
- **Comportement attendu :** Dismiss ≠ acquittement ; Consulter/Vu acquittent ; Reporter diffère.
- **Conditions :** Toujours.
- **Règles et paramètres :** Matrice événements §4.9.
- **États :** —
- **Exceptions :** —
- **Interactions :** Consulter / Vu / Reporter.
- **Applicabilité espaces :** —
- **Données / persistance :** `acknowledged_*`
- **Critères de conformité observables :** Matrice respectée.
- **Références :** RAP-04-C1
- **Statut décision :** Retenu

### RAP-04 — Cloche

- **Finalité :** Filet d’attention in-app.
- **Besoin :** Consulter hors notification.
- **Justification :** §10.1.
- **Comportement attendu :** Dus non acquittés sans plafond d’âge ; une entrée / rappel ; Consulter/Vu/Reporter.
- **Conditions :** AppBar 4 espaces.
- **Règles et paramètres :** Pastille = effectif ; ancien J0–J2 retiré.
- **États :** —
- **Exceptions :** —
- **Interactions :** Navigation fiche.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** DB attention
- **Critères de conformité observables :** Liste = ensemble d’attention.
- **Références :** RAP-04-C1/C2
- **Statut décision :** Retenu

### RAP-05 — Notifications Android

- **Finalité :** Présenter hors application.
- **Besoin :** Perceptibilité.
- **Justification :** RAP-04-C3…C8.
- **Comportement attendu :** Canal `inventory_reminders_v3` HIGH ; ongoing ; groupe attention ; actions Consulter/Reporter/Vu ; alarme exacte + repli ; overlay conditionnel ; FSI non retenue.
- **Conditions :** Autorisations OS.
- **Règles et paramètres :** File durable + pont SQLite ; limites OEM.
- **États :** —
- **Exceptions :** —
- **Interactions :** Scheduler natif.
- **Applicabilité espaces :** Système
- **Données / persistance :** OS + DB
- **Critères de conformité observables :** Notif cohérente avec attention.
- **Références :** RAP-04-C3–C8
- **Statut décision :** Retenu

### RAP-06 — Activation arborescente

- **Finalité :** Créer un rappel rapidement.
- **Besoin :** Sans dialogue.
- **Justification :** §4.4 C7.
- **Comportement attendu :** Swipe LTR rappel → 7 j enabled ; puis `N🔔`.
- **Conditions :** Action leaf.
- **Règles et paramètres :** Pas d’auto à la création d’action.
- **États :** —
- **Exceptions :** —
- **Interactions :** `configureActionReminder`
- **Applicabilité espaces :** Actions
- **Données / persistance :** reminders
- **Critères de conformité observables :** Trailing apparaît après activation.
- **Références :** contrats §4.4
- **Statut décision :** Retenu

---

# 13. Recherche et historique

### REC-01 — Recherche

- **Finalité :** Retrouver des nœuds.
- **Besoin :** Accès direct.
- **Justification :** V3.
- **Comportement attendu :** Filtres Engine ; UI recherche ; AppBar masquée sur Actions.
- **Conditions :** AppBar Biens/Stock/Achats.
- **Règles et paramètres :** Espaces isolés selon filtre.
- **États :** —
- **Exceptions :** —
- **Interactions :** Reveal node.
- **Applicabilité espaces :** Biens/Stock/Achats
- **Données / persistance :** Lecture
- **Critères de conformité observables :** Résultats pertinents.
- **Références :** `Inventory-v3.md` ; engine search
- **Statut décision :** Retenu

### REC-02 — Historique

- **Finalité :** Retraits / événements.
- **Besoin :** Mémoire passée.
- **Justification :** V3.
- **Comportement attendu :** Écrans historique distincts de l’inventaire actif.
- **Conditions :** Menu.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** Selon espace
- **Données / persistance :** DB historique
- **Critères de conformité observables :** Entrées listées.
- **Références :** V3
- **Statut décision :** Retenu

---

# 14. Bibliothèque d’icônes et traitement linguistique

### ICO-01 — Catalogue et résolveur

- **Finalité :** Glyphs locaux.
- **Besoin :** Reconnaissance visuelle.
- **Justification :** V4-09.
- **Comportement attendu :** `icon_key` manuel > auto dictionnaire ; Material + originaux ; pas de cloud requis.
- **Conditions :** Nœuds.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Leading.
- **Applicabilité espaces :** Matériels
- **Données / persistance :** `icon_key`
- **Critères de conformité observables :** Icône stable.
- **Références :** V4-09 ; testing.md
- **Statut décision :** Retenu

### LIN-01 — Orthographe d’affichage

- **Finalité :** Lisibilité des titres.
- **Besoin :** Confort.
- **Justification :** V3-03-C.
- **Comportement attendu :** `TitleOrthography` affiche ; stockage intact ; pipelines Orthography ≠ Linguistics.
- **Conditions :** Affichage.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Unicité.
- **Applicabilité espaces :** Tous
- **Données / persistance :** name raw
- **Critères de conformité observables :** Titre DB inchangé.
- **Références :** testing.md
- **Statut décision :** Retenu

### LIN-02 — Unicité des noms Biens

- **Finalité :** Éviter les doublons.
- **Besoin :** Clarté.
- **Justification :** ACT-03.
- **Comportement attendu :** `uniquenessKey` ; refuse création/renommage conflit ; historiques tolérés ; pas de similarité sémantique.
- **Conditions :** item/container goods.
- **Règles et paramètres :** Emplacements non soumis (**OUVERT**).
- **États :** —
- **Exceptions :** —
- **Interactions :** Fiche Action association.
- **Applicabilité espaces :** Biens
- **Données / persistance :** —
- **Critères de conformité observables :** Refus doublon nouveau.
- **Références :** contrats §3.6
- **Statut décision :** Retenu

---

# 15. Identité graphique et harmonies chromatiques

## CHR-01 — Bibliothèque des 21 harmonies

| Harmonie | Famille | Dominante | Accent | Convergence | Expression |
|---|---|---|---|---|---|
| Jazz | Musicales | `#34364D` | `#C8D0C7` | `#F7F8F6` | claire |
| Funk | Musicales | `#38492C` | `#C2CCAF` | `#F7F8F6` | claire |
| Swing | Musicales | `#533B30` | `#CEC5B2` | `#F7F8F6` | claire |
| Classique | Musicales | `#2C4C3B` | `#B7CBB9` | `#F7F8F6` | claire |
| Minéral | Matières | `#293E52` | `#ADBFD2` | `#F7F8F6` | claire |
| Graphite | Matières | `#30363A` | `#C5CCD0` | `#F7F8F6` | claire |
| Pigments naturels | Matières | `#41463E` | `#AEBBAC` | `#F5F3ED` | claire |
| Encre et papier | Matières | `#292F36` | `#D2D6CF` | `#FAF8F2` | claire |
| Titane | Matières | `#343D49` | `#B4C0CA` | `#F5F7F8` | claire |
| Porcelaine | Matières | `#45515D` | `#D9E1E4` | `#F7F8F6` | claire |
| Obsidienne | Matières | `#242629` | `#ADB4BA` | `#F7F8F6` | claire |
| Nocturne | Nocturnes | `#151D30` | `#A0C9E3` | `#171E2B` | nocturne |
| Éclipse | Nocturnes | `#161719` | `#B2CDD0` | `#1B1D20` | nocturne |
| Midnight Jazz | Nocturnes | `#241D30` | `#C7B5E6` | `#211D2B` | nocturne |
| Forêt nocturne | Nocturnes | `#14261F` | `#9ED4B1` | `#192720` | nocturne |
| Ambre | Nocturnes | `#2A201A` | `#E3C18B` | `#241E19` | nocturne |
| Rose poudré | Pastels | `#805363` | `#D7B8C5` | `#F7F8F6` | claire |
| Améthyste | Pastels | `#59436F` | `#C6B5D8` | `#F7F8F6` | claire |
| Pivoine | Pastels | `#873D59` | `#DDB2C3` | `#F7F8F6` | claire |
| Lavande | Pastels | `#626183` | `#C9C5E0` | `#F7F8F6` | claire |
| Velours | Pastels | `#352332` | `#F0B9D0` | `#2D222E` | nocturne |

Compléments chrome par harmonie : `dominantDeep`, `selectionSoft`, `focusAccent`, `card`, `outline`, `mutedText`, `chipFill`, `selectedBag`, `navUnselected`, `onDominant`, `bodyText`, `treeGuide`, `isDark` — registre `harmony_chrome.dart` / planches `v4-ux-03-c3`. Défaut produit : **Minéral**.

### CHR-02 — Composition territoriale

- **Finalité :** Hiérarchie visuelle.
- **Besoin :** Lisibilité.
- **Justification :** UX-02-C2.
- **Comportement attendu :** Densité 60 % ; fusion 11 % ; lumière 51→79 % ; corner 12 ; inset nest 4.
- **Conditions :** Surface de travail.
- **Règles et paramètres :** `AppearanceDefaults` fixes.
- **États :** —
- **Exceptions :** presence/clarity legacy ignorés pour la composition.
- **Interactions :** ARB-15
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** Préférence harmonie
- **Critères de conformité observables :** Mesures de composition.
- **Références :** `AppearanceDefaults`
- **Statut décision :** Retenu

### CHR-03 — AppBar = Navigation = dominante

- **Finalité :** Cadre unifié.
- **Besoin :** Identité applicative.
- **Justification :** UX-03.
- **Comportement attendu :** `chrome.dominant` AppBar + NavigationBar ; `surfaceTintColor` transparent.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Harmonie.
- **Applicabilité espaces :** Shell
- **Données / persistance :** Préférence
- **Critères de conformité observables :** Δ RGB 0 vs dominante.
- **Références :** `app_theme` ; UX-03
- **Statut décision :** Retenu

### CHR-04 — Rôles titres / icônes

- **Finalité :** Couleur selon nature informationnelle.
- **Besoin :** Discrimination.
- **Justification :** UX-01.
- **Comportement attendu :** `chromaticRoleFor(node)` ; titre = icône ; pas selon profondeur seule.
- **Conditions :** Lignes.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Territoires.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** —
- **Critères de conformité observables :** Titre et icône même rôle.
- **Références :** `chromatic_harmony.dart`
- **Statut décision :** Retenu

### CHR-05 — Continuité de démarrage

- **Finalité :** Éviter le flash.
- **Besoin :** Confort cold start.
- **Justification :** UX-03-C4.
- **Comportement attendu :** Miroir SharedPreferences ; `LaunchTheme.*` ; `setTheme` avant splash ; repli Minéral ; OEM splash best-effort.
- **Conditions :** Android.
- **Règles et paramètres :** Icône launcher fond Minéral fixe.
- **États :** —
- **Exceptions :** —
- **Interactions :** `HarmonyLaunchCache`
- **Applicabilité espaces :** App
- **Données / persistance :** miroirs prefs
- **Critères de conformité observables :** Fenêtre / Flutter = dominante.
- **Références :** UX-03-C4
- **Statut décision :** Retenu

---

# 16. Navigation et conservation des contextes

### NAV-01 — Barre à quatre destinations

- **Finalité :** Changer d’espace.
- **Besoin :** Accès.
- **Justification :** V3/V4.
- **Comportement attendu :** Biens / Stock / À acheter / Actions ; `IndexedStack`.
- **Conditions :** Shell.
- **Règles et paramètres :** Session contrôleur par espace.
- **États :** index
- **Exceptions :** —
- **Interactions :** clearTransient selon règles.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** UI
- **Critères de conformité observables :** Onglet actif clair.
- **Références :** `main_navigation_screen.dart`
- **Statut décision :** Retenu

### NAV-02 — Conservation de contexte

- **Finalité :** Ne pas perdre scroll / expand.
- **Besoin :** Continuité.
- **Justification :** V4-11.
- **Comportement attendu :** État par espace conservé à la navigation.
- **Conditions :** Changement d’onglet.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Contrôleurs.
- **Applicabilité espaces :** Les quatre
- **Données / persistance :** UI
- **Critères de conformité observables :** Retour au même endroit.
- **Références :** V4-11
- **Statut décision :** Retenu

### NAV-03 — Navigation rappel → fiche

- **Finalité :** Depuis notif / cloche.
- **Besoin :** Prise de connaissance.
- **Justification :** §10.1.
- **Comportement attendu :** Ouvre fiche action ; acquitte si Consulter.
- **Conditions :** `reminder_id`.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP-03
- **Applicabilité espaces :** Actions
- **Données / persistance :** ack
- **Critères de conformité observables :** Fiche visible.
- **Références :** contrats
- **Statut décision :** Retenu

---

# 17. Persistance, sauvegarde et restauration

### SAU-01 — SQLite Drift

- **Finalité :** Vérité locale.
- **Besoin :** Offline.
- **Justification :** V3/V4.
- **Comportement attendu :** `schemaVersion` 25 ; Engine only writes ; `from < 20` recreate.
- **Conditions :** App.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** Backup.
- **Applicabilité espaces :** —
- **Données / persistance :** DB file
- **Critères de conformité observables :** Intégrité CHECK.
- **Références :** `inventory_database` ; testing
- **Statut décision :** Retenu

### SAU-02 — Backup `.invbackup`

- **Finalité :** Export / import.
- **Besoin :** Portabilité.
- **Justification :** V3-05 ; V4-07 ; RAP.
- **Comportement attendu :** Format 2 ; data schema 10 ; imports 1–10 ; alarmes OS exclues reconstruites ; post-restore `cancelAll` + `reconcile`.
- **Conditions :** Paramètres.
- **Règles et paramètres :** Médias selon contrat.
- **États :** —
- **Exceptions :** —
- **Interactions :** Scheduler.
- **Applicabilité espaces :** —
- **Données / persistance :** Fichier
- **Critères de conformité observables :** Roundtrip métier.
- **Références :** `backup_contract`
- **Statut décision :** Retenu

### SAU-03 — Préférences d’apparence

- **Finalité :** Harmonie choisie.
- **Besoin :** Personnalisation.
- **Justification :** UX-03.
- **Comportement attendu :** Drift appearance + miroir launch.
- **Conditions :** Paramètres.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** CHR-05
- **Applicabilité espaces :** —
- **Données / persistance :** DB + SharedPreferences
- **Critères de conformité observables :** Persiste après restart.
- **Références :** `appearance_preferences`
- **Statut décision :** Retenu

---

# 18. Paramètres et préférences

### PAR-01 — Écran Paramètres

- **Finalité :** Réglages.
- **Besoin :** Contrôle utilisateur.
- **Justification :** V3/V4.
- **Comportement attendu :** Apparence 21 harmonies ; Rappels (capacités / essai) ; sauvegarde / restauration.
- **Conditions :** Menu.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** CHR ; RAP-05
- **Applicabilité espaces :** —
- **Données / persistance :** Préférences
- **Critères de conformité observables :** Sections accessibles.
- **Références :** `settings_screen` ; RAP-04-C7
- **Statut décision :** Retenu

---

# 19. Démarrage et cycle de vie applicatif

### DEM-01 — Cold start chromatique

- **Finalité :** Continuité visuelle.
- **Besoin :** Confort.
- **Justification :** UX-03-C4.
- **Comportement attendu :** Voir CHR-05.
- **Conditions :** Launch.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** OEM splash variable.
- **Interactions :** CHR-05
- **Applicabilité espaces :** App
- **Données / persistance :** prefs
- **Critères de conformité observables :** Pas de flash clair injustifié Flutter.
- **Références :** UX-03-C4
- **Statut décision :** Retenu

### DEM-02 — Package et backup Android

- **Finalité :** Identité applicative.
- **Besoin :** Sécurité / qualification.
- **Justification :** REF.
- **Comportement attendu :** Package `io.github.cometom3.inventory` ; `allowBackup=false`.
- **Conditions :** AndroidManifest.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** App
- **Données / persistance :** —
- **Critères de conformité observables :** Package exact.
- **Références :** v4-ref ; manifest
- **Statut décision :** Retenu

---

# 20. Règles transversales et invariants

### INV-01 — Pas de dates métier V4

- **Finalité :** Liberté (mémoire ≠ planification).
- **Besoin :** Philosophy / blueprint.
- **Justification :** Blueprint V4.
- **Comportement attendu :** Pas d’échéance d’action exposée ; récurrence interne OK.
- **Conditions :** V4.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** RAP
- **Applicabilité espaces :** —
- **Données / persistance :** —
- **Critères de conformité observables :** Pas de date due UI métier.
- **Références :** `invetory-v4.md`
- **Statut décision :** Retenu

### INV-02 — Écriture métier via Engine

- **Finalité :** Intégrité.
- **Besoin :** Une source de vérité.
- **Justification :** Engineering / testing.
- **Comportement attendu :** UI → Engine → DB.
- **Conditions :** Toujours.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** —
- **Données / persistance :** DB
- **Critères de conformité observables :** Pas d’écriture Drift directe depuis UI.
- **Références :** testing.md
- **Statut décision :** Retenu

### INV-03 — Garde-fou retrait sous actions

- **Finalité :** Protection.
- **Besoin :** §3.5.
- **Justification :** Contrats.
- **Comportement attendu :** Refuse withdraw/delete si actions dans le sous-arbre ; retirer les actions d’abord.
- **Conditions :** Nœuds Biens.
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** ACT
- **Applicabilité espaces :** Biens
- **Données / persistance :** —
- **Critères de conformité observables :** Exception métier.
- **Références :** contrats §3.5
- **Statut décision :** Retenu

### INV-04 — Local / offline

- **Finalité :** Autonomie.
- **Besoin :** Philosophy.
- **Justification :** Philosophy.
- **Comportement attendu :** Pas de compte cloud requis en V4.
- **Conditions :** —
- **Règles et paramètres :** —
- **États :** —
- **Exceptions :** —
- **Interactions :** —
- **Applicabilité espaces :** —
- **Données / persistance :** Local
- **Critères de conformité observables :** Fonctionne offline.
- **Références :** Philosophy
- **Statut décision :** Retenu

---

# 21. Décisions de retrait, remplacement et report

| ID | Décision | Statut | Remplacé par / note | Réf. |
|---|---|---|---|---|
| RET-01 | Rappel direct nœud Biens/Stock/Achats | **Retiré** | Rappels Actions only | V4-05-C6 |
| RET-02 | Bien comme niveau intermédiaire Actions | **Remplacé** | Projection sous parent | ACT-02 |
| RET-03 | `+` création branches Actions | **Retiré** | FAB + sœur | ACT-02/06 |
| RET-04 | Triple clic emplacement → roulette biens (Actions) | **Retiré** | Sœur sur action | ACT-02 |
| RET-05 | Bouton Ajouter action fiche Biens | **Retiré** | Balayage Créer action | V4-13 |
| RET-06 | Report jours/semaines défaut 1 j | **Remplacé** | Minutes intra-journée | RAP-04-C1 |
| RET-07 | Cloche J0–J2 | **Remplacé** | Sans plafond d’âge | RAP-04-C1 |
| RET-08 | Consultation sans effet métier | **Remplacé** | Consulter/Vu = acquittement | RAP-04-C1 |
| RET-09 | Dropdown position | **Remplacé** | HierarchyStepSelector | V4-17 |
| RET-10 | Stock temporel spécialisé (plan V4-00) | **Abandonné** | Stock V3 | V4-00-C1 |
| RET-11 | Drag organise Actions | **Retiré** | Organisation via Biens | UX-04/C7 |
| REP-01 | Windows autonome | **Reporté** | — | V3 |
| REP-02 | Sync multi-appareils | **Reporté** | — | V3/V4 |
| REP-03 | Onboarding guidé | **Reporté** | Orientation Onboarding.md | GOV |
| REP-04 | OCR / photo assist V5 | **Reporté** | V5 blueprint | V5 |
| REP-05 | Assistance durées V4-06 | **Reporté** | Non engagé | invetory-v4 §9 |
| OUV-01 | Unicité noms emplacements | **Ouvert** | — | ACT-02 |
| OUV-02 | Branches Actions devenues inutiles | **Ouvert** | — | invetory-v4 §12 |

### Propositions non validées

Orientations V5 non mandatées ; laboratoires RAP-03 R01/R02 ; options iconographiques non retenues hors Achats/Actions documentés.

---

# Matrice d’applicabilité

Légende : **C** commun obligatoire · **A** commun adapté · **S** spécifique · **N** non applicable · **?** insuffisamment défini

| Mécanisme | Biens | Stock | À acheter | Actions |
|---|---|---|---|---|
| Indentation / guides | C | C | C | C |
| Expand / repli | C | C | C | A (révélation) |
| Compteurs | C | C | C | A (matériels) |
| Sous-ligne | A | A | A | A |
| Zone B valeurs | A | A | A | N |
| Zone C commandes | C (+) | C (+) | C (+) | A (réserve ; + absent branches) |
| Path `A › B › C` | N | N | N | S |
| Icon-only ancêtres | N | N | S | N |
| Medium info | C | C | C | C |
| Triple create | A | A | A | S (sœur) |
| Long drag | C | C | C | N |
| Swipe LTR | A | A | A | S (leaves) |
| Swipe RTL objectifs | S | N | N | N |
| Swipe RTL achat | N | N | S | N |
| RAP config | N | N | N | S |
| Cloche AppBar | C | C | C | C |
| FAB + | N | N | N | S |
| Valorisation | S | N | N | N |
| Niveaux stock | N | S | N | N |
| Indicateur vert | C | C | C | C |
| Sélecteur position | C | C | C | A (cible) |
| Recherche AppBar | C | C | C | N |

Justifications des **S** : V4-08-C2, V4-11, ACT-02/06, V4-05-C6, UX-04 — pas de divergence d’implémentation non documentée érigée en particularité.

---

# Cartographie des relations

| Origine | Destinataire | Déclencheur | Données | Effet | Persistance |
|---|---|---|---|---|---|
| Biens balayage | Fiche Action | Cran Créer | target | Ouvre fiche préassociée | — |
| Objectif bien | Action | set objective | origin | Crée/retire | DB actions |
| Action | Projection | reload | path | Recalcule rows | UI |
| Swipe rappel | Reminder | activate | 7 j | enabled+planif | reminders+OS |
| Reminder due | Notif/Cloche | échéance | attention | Présentation | OS+DB |
| Consulter | Reminder | fiche | ack | Retire surfaces | acknowledged_* |
| Acquisition | Biens/Stock | validate | mapping | Crée/lie | DB |
| setHarmony | Launch cache | set | harmony | Miroir | SharedPreferences |
| Backup restore | Engine+Scheduler | restore | snapshot | Recharge+reconcile | DB+OS |

**Composants communs critiques :** `lib/app/tree/*`, `TreeZoneLayout`, `AppearanceScope`, `InventoryEngine`, `ReminderPolicy`, `InventoryHierarchyStepSelector`, `BellRemindersDrawer`.

---

# Annexe A — Confrontation code (17 déc. 2026)

*Norme = corps du référentiel. Ci-dessous : lecture de code uniquement (pas tests, pas device).*

| Attendu | Code | Statut |
|---|---|---|
| Clés Y nues Actions | `_rowKeyFor(node/action.id)` | Intégré |
| nestBoost paths | `computeEntries` | Intégré |
| minRowHeight / Zone C réserve | présent | Intégré |
| reminder via `_ix` | `openReminderEditor isAction` | Intégré |
| + branches Actions | absent | Absent — conforme RET-03 |
| Swipe branches Actions | absent | Absent — conforme ACT |
| Edit info branch Actions | `showEditButton: false` | Absent — documenté |
| N🔔 si rappel actif | présent | Intégré |
| Temporalité fiche Action | si reminder≠null | Partiel vs attente « toujours » — conforme C7 |
| Config rappel | swipe+trailing+fiche | Intégré |
| Path vs Biens | divergence volontaire | Conforme matrice |
| toBuyIconOnly | titres masqués, nœuds présents | Conforme ARB-06 |
| Report minutes UI | presets | Intégré |
| reminderEligible nœuds | `false` | Intégré |

### Anomalies signalées — analyse

| Signalement | Verdict |
|---|---|
| Disparition commandes arbre Actions | Non régression non autorisée pour `+`/swipe branches : **retraits volontaires**. Leaves conservent swipe. |
| Disparition cloche Actions | N🔔 présent si rappel **actif** ; absence sans rappel = **C7**. Cloche AppBar présente. |
| Disparition paramètres temporels fiche | Présents si rappel existe. Absents avant activation = parcours C7. **Arbitrage** si config avant activation souhaitée. |
| Impossibilité configurer rappel | Faux au sens code (swipe → 7 j → trailing/fiche). Affordance éventuelle ≠ absence. |
| Incohérences compactage | Différences **documentées** (matrice). |
| Disparition emplacements À acheter | Titres masqués ; **emplacements restent**. |

---

# Annexe B — Index

IDN-01…03 · DON-01…06 · ARB-01…15 · TAC-01…10 · BIE-01…04 · STO-01…02 · ACH-01…02 · ACT-01…07 · REL-01…05 · FIC-01…04 · OBJ-01…02 · RAP-01…06 · REC-01…02 · ICO-01 · LIN-01…02 · CHR-01…05 · NAV-01…03 · SAU-01…03 · PAR-01 · DEM-01…02 · INV-01…04 · RET/REP/OUV (§21).

**Total :** 90+ entrées nominatives · 21 harmonies · matrices applicabilité + relations.

---

*Fin du référentiel permanent. Actualisation uniquement après décision utilisateur explicite couvrant le périmètre modifié.*
