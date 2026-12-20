# V4-REF-14 — Convergence structurelle des arborescences, compactage et préservation de l'identité des branches

**Date :** 18 décembre 2026 · **Cycle :** Inventory 4.1 · **Mandat :** V4-REF-14
**Versions :** `14204` (observations sur appareil), `14205` (livrée, installée de façon cumulative) · version applicative `2.0.0`, schéma 25, sauvegarde format 2 / données 10, **inchangés**.
**Commit :** aucun (autorisation non donnée). Les modifications de V4-REF-13, V4-REF-13-C1 et V4-REF-14 sont dans l'arbre de travail.

---

## 1. État initial

- **Socle commun :** gestes, session (`TreeInteractionCoordinator`), géométrie, territoires (`TreeZoneLayout`), ancrage vertical (`TreeRowYAnchor`), ligne de saisie (`TreeQuickEntryRow`), tap dans le vide (`TreeEmptySpaceTap`) étaient partagés par les quatre espaces.
- **Compactage `A › B › C` :** réalisé dans Actions seulement, par des prédicats privés à `actions_tree_screen.dart` (`_mustStandAlone`, `_canJoinPath`, classe `_ActionsPathRow`). Biens, Stock et À acheter n'avaient aucun chemin (**D09-01**).
- **Identité des branches :** dans À acheter, `toBuyIconOnly` remplaçait le titre et le compteur d'un emplacement déplié par son icône seule (**D09-02**, disposition RET-18 remplacée).
- **Réserves de V4-REF-13-C1 (§3.1 du mandat) :**
  - un brouillon modifié devenu invisible pouvait être **fermé** par `_revealAndFocusQuickField` quand le champ n'était pas disposé à l'écran ;
  - un renommage entièrement effacé n'était pas considéré comme modifié, donc jetable ;
  - la conservation des états lors d'une actualisation structurelle n'était pas qualifiée.
- **Libellés :** le balayage Actions affichait « Modifier » pour un renommage, le balayage matériel « Supprimer la fiche », et la confirmation Actions « Retirer cette action ? » pour une suppression (**D09-14**, classé « conservé » par REF-13).
- **Appareil :** Motorola moto g24 power, `14203` installée ; données personnelles sans chaîne ≥ 2 visible dans l'état de déploiement courant.

## 2. Références

Référentiel fonctionnel permanent : **ARB-05**, **ARB-06**, **ARB-16**, **ARB-17**, **ARB-18**, **ACH-02**, **IDN-03**, **IDN-04**, **TAC-01** à **TAC-06**, **TAC-09**, **TAC-10**, **TAC-11**, **TAC-14** ; section 21 (**RET-18**, **RET-19**, **RET-20**, **OUV-05**). UX-Principles §2 bis et §2 ter. Registre `D09-nn` et matrice cumulative (`_v4-ref-09/`). Rapport V4-REF-13-C1.

## 3. Prérequis (réserves C1)

| Réserve | Constat | Traitement | Preuve |
|---|---|---|---|
| Brouillon modifié masqué | `_revealAndFocusQuickField` fermait le champ s'il n'était pas disposé après deux images, même modifié | Brouillon non modifié : fermé (jetable). Brouillon modifié : l'hôte est révélé (`revealNode` sur l'ancre ou la cible, puis `expandAndLoadChildren` du parent), puis le champ est focalisé ; jamais fermé | Test `TAC-09.4` ; mutation « fermer quand même » détectée |
| Branche hôte condensée | Le repli d'un ancêtre rendait l'hôte d'un champ rapide éligible au compactage : il passait dans un chemin, et l'appui moyen tombait sur un segment | `_quickParentId` exclu du compactage, comme l'ancre et le porteur de la ligne rapide | Même test (assertion « hôte non condensé ») |
| Renommage effacé | Un nom effacé n'était pas modifié (`text.isNotEmpty && …`) | `draftModified` = texte rogné ≠ nom d'origine rogné. Un effacement est une modification réelle ; le fermer en silence serait une destruction implicite | Test du coordinateur (il assertait l'inverse en C1) |
| Actualisations structurelles | Biens : seul `resetAfterRestore` vide les expansions ; les actualisations sont ciblées. Actions : `reload` recharge sur place (C1) | Aucun changement nécessaire | Lecture de code ; suite complète |

Le critère « renommage effacé = modifié » est une **interprétation d'ingénierie** de la règle approuvée en C1 (« distinguer un champ prérempli d'une modification réelle ; aucune destruction silencieuse »). TAC-09 §4 a été actualisé dans ce sens ; le propriétaire peut l'infirmer à la réception.

**Matrice REF-13-C1 :** le suivi C1 manquait dans la matrice cumulative. Il y est inscrit a posteriori, sans preuve nouvelle. Les qualifications physiques non réalisées en C1 (brouillons, notifications) restent ouvertes.

## 4. Matrice comparative initiale

Légende : **NA** non applicable · **DJ** différence justifiée · **DI** défaut d'intégration · **AR** arbitrage nécessaire · **=** convergent.

| Interaction | Biens | Stock | À acheter | Actions | Mécanisme commun | Classement initial |
|---|---|---|---|---|---|---|
| Tap court (expansion) | contenants, différé 350 ms | idem | idem | hôtes, chemins ; feuilles sans effet | `TreeGesturePolicy`, ancrage | = |
| Triple clic | frère du même type | produit, emplacement | besoin, emplacement | action sœur ; reset sur nœud matériel | `TreeInteractionCoordinator` (séquence), `TreeQuickEntryRow` | = (DJ sur le contenu) |
| Appui moyen | sous-ligne | sous-ligne | sous-ligne | sous-ligne (feuilles et branches) | `toggleInfo`, `runKeeping` | = (deux détecteurs, dette X13) |
| Appui long | déplacement | déplacement | déplacement | aucun | `LongPressDraggable` matériel | DJ (TAC-03, RET-11) |
| Balayage LTR | Renommer, Retirer, Supprimer | Renommer, Supprimer | Renommer, Supprimer | Modifier, Supprimer, Activer le rappel | `TreeSwipeRow` | **DI** (libellés, D09-14) |
| Balayage RTL | Vendre, Donner, Réparer, Créer une action | aucun | Acheter, Abandonner | aucun | `TreeSwipeRow` | DJ (opérations métier) |
| Création rapide | triple clic, `+` | idem | idem | triple clic (sœur), bouton flottant | `TreeQuickEntryRow` | = |
| Renommage rapide | balayage → champ prérempli | idem | idem | idem | coordinateur, `TreeQuickEntryRow` | = |
| Modification rapide | valorisation Zone B | niveau Stock | — | roulette de rappel `N🔔` | session commune | DJ |
| Sous-ligne | contenu Biens | contenu Stock | contenu besoin | contenu Action | `InventoryInlineSheet` / sous-ligne Actions | DJ (contenu ARB-19) |
| Fiche (consultation, édition) | crayon de sous-ligne | idem | idem | fiche Action | écrans distincts par donnée | DJ |
| Création par fiche | `+` → écran complet | idem | idem | bouton flottant → fiche Action | — | = |
| Retrait / suppression | balayage seul (TAC-14) | idem | abandon (RTL) | balayage | dialogues de confirmation | **DI** (titre « Retirer cette action ? ») |
| Déplacement | appui long, fiche (parent) | idem | idem | non autorisé | `resolveOrganizeDrop` | DJ |
| Expansion et repli | tap | tap | tap | tap ; feuilles révélées à part (ARB-17) | contrôleurs | DJ (ARB-17) |
| Compactage et révélation | absent | absent | absent | présent (privé) | aucun | **DI** (D09-01) |
| Identité au déploiement | conforme | conforme | icône seule | conforme | — | **DI** (D09-02) |
| Validation et annulation | ✓ / × , Entrée | idem | idem | idem | `TreeQuickEntryRow` | = |

## 5. Mécanismes

**Réutilisés sans changement :** `TreeInteractionCoordinator`, `TreeGesturePolicy`, `TreeSwipeRow`, `TreeQuickEntryRow`, `TreeEmptySpaceTap`, `TreeZoneLayout.computeEntries` (déjà doté de `nestBoost`), `TreeZoneSurfaceBody`, `TreeHierarchyGutter`, `resolveOrganizeDrop` et `_applyOrganizeDrop`.

**Extraits et mutualisés (nouveaux fichiers du socle) :**
- `lib/app/tree/tree_path_compaction.dart` : `TreePathCompaction.condense` (formation des chaînes de longueur ≥ 2) et `mustStandAlone` (ligne propre selon ARB-16.2), `TreePathRun`. Les règles sont celles des anciens prédicats Actions ; chaque espace ne fournit que l'éligibilité de ses nœuds et ce qui prolonge une chaîne.
- `lib/app/tree/tree_path_row.dart` : `TreePathRow`, rendu fidèle de l'ancien `_ActionsPathRow` (segments nommés avec compteur, séparateur `›`, gouttière de l'icône la plus profonde, Zone C réservée, `Semantics` du chemin), avec un point d'extension `wrapSegment`.

**Adaptés :**
- `TreeRowYAnchor.keyFor` : un nœud condensé conserve sa clé de ligne démontée ; l'ancrage passe alors par la clé `path-…` qui le contient.
- `ActionsTreeScreen` : utilise le socle ; anciens prédicats privés et `_ActionsPathRow` retirés. Seule évolution de règle : une consultation ouverte garde sa ligne (elle ne pouvait pas rester visible dans un chemin).
- `InventoryTreeScreen` (Biens, Stock, À acheter) : `_condenseEntries`, `_revealPathNode`, `_clearPathRevealUnless`, `_pathSegmentDropTarget`, rendu par lignes de chemin, `_followingDepthsForSlot`.

**Créé hors socle :** aucun moteur parallèle. `_pathSegmentDropTarget` est un `DragTarget` qui réutilise `_setHoverTarget` et `_applyOrganizeDrop` existants.

## 6. Causes

- **D09-01 :** mécanisme implémenté dans l'écran Actions, et non dans le socle (cause démontrée par la lecture REF-09, confirmée ici).
- **D09-02 :** branche conditionnelle `toBuyIconOnly` héritée de V4-08-C2, conservée après le remplacement RET-18.
- **Brouillon masqué fermé :** `_revealAndFocusQuickField` traitait un champ non disposé comme un champ à fermer, sans distinguer « modifié » et « jetable ».
- **D09-14 :** libellés Actions antérieurs à la consolidation de TAC-05.6 ; conservés en REF-13 par prudence contre une uniformisation artificielle.

## 7. Compactage (D09-01)

**Règles appliquées (ARB-05, ARB-16), sans règle nouvelle :**
- éligible : nœud `canContain` (emplacement, bien-contenant, racine) qui n'a pas à occuper une ligne propre ;
- ligne propre : nœud déplié dont le premier enfant affiché n'est pas un simple emplacement intermédiaire, ou qui affiche plusieurs enfants ;
- formation : chaîne consécutive de profondeurs successives, de longueur ≥ 2 ; `nestBoost = longueur − 1` ;
- révélation : un segment touché sort du chemin ; la recondensation se fait au geste suivant ailleurs (tap de ligne, tap dans le vide, `clearTransientUi`) ;
- reconstruction : un repli rend le nœud éligible.

**Exclusions d'éligibilité (états de travail visibles, TAC-09) :** segment révélé ; consultation ouverte ; balayage ouvert ; valorisation en édition ; renommage ; ancre, hôte ou porteur de la ligne rapide ; cible de l'éditeur de rappel ; source d'un déplacement ; enfants en chargement ou en erreur.

**Vérifications :**

| Point | Résultat | Preuve |
|---|---|---|
| Formation | chaîne `ZZ Site › ZZ Étage › ZZ Pièce` ; sur appareil `Appartement (1) › Chambre (2)`, `Inventaire (1) › Costco (4)`, `Inventaire (1) › ZZ-REF14-A (0)` | T, P |
| Terminal et branches multiples | une branche à deux enfants reste autonome (Chambre dépliée, Costco déplié, Inventaire Biens) | T, P |
| Déploiement progressif | Actions : ARB-17 inchangé ; matériel : expansion utilisateur inchangée | T |
| Révélation | segment touché → ligne autonome, ancre conservée (racine Stock restée en y = 714) | T, P |
| Recondensation | tap dans le vide → chemin reformé (À acheter) | T, P |
| Reconstitution | redéploiement de Chambre et de Costco → état initial exact | P |
| Création rapide en contexte compacté | le champ, son ancre et son hôte restent sur des lignes propres ; brouillon conservé | T |
| Commandes | sur un chemin matériel : révélation et dépôt seulement ; `+`, balayage et départ de déplacement sur le segment révélé (**OUV-10**) | I |
| Consultation et fiche | une consultation ouverte garde sa ligne | I, T |
| Déplacement | dépôt sur un segment → imbrication (`parentId` mis à jour) | T |
| Hiérarchie enregistrée | inchangée par le compactage | T |

## 8. Identité (D09-02)

`toBuyIconOnly`, ainsi que les variables `space` et `structural` qui ne servaient qu'à lui, sont retirés. Une branche déployée rend toujours la colonne titre + `(N)`, dans les quatre espaces. Icône, position, compteur, commandes (`+` de Zone C) et accès (tap, appui moyen, balayage) sont inchangés. Le padding de densité au déploiement (ARB-10) demeure.
Preuves : test `D09-02 À acheter` (« ZZ Épicerie (2) » déployée, besoin « ZZ Café » visible) ; mutation de masquage détectée ; observé sur l'appareil : « Costco (4) » déployé.

## 9. Corrections tactiles

- **Triple clic et création rapide :** aucun écart dans les quatre espaces. Le seul défaut lié se trouvait dans l'interaction avec le compactage (hôte condensé), corrigé au §3.
- **Balayages :** « Modifier » (Actions) déclenchait `_startQuickRename`, soit le sens exact de « Renommer » ; TAC-05.6 prescrit d'ailleurs « Renommer ». « Supprimer la fiche » (matériel) et « Supprimer » (Actions) désignent la même opération. La confirmation Actions « Retirer cette action ? » intitulait une suppression du verbe qui désigne, dans Biens, le retrait de l'inventaire, une opération distincte. Corrections : libellés **Renommer** et **Supprimer** dans les quatre espaces, titre **« Supprimer cette action ? »**. Le corps du message (« L'intention sera supprimée. L'élément matériel est conservé. ») est conservé, car il porte la conséquence propre à Actions. Icônes, ordre et opérations sont inchangés ; `AppStrings.deleteNode`, devenu inutilisé, est retiré.
- **Appuis moyens et soutenus :** aucun écart. L'appui long sans effet dans Actions est une différence justifiée (TAC-03, RET-11).
- **Modifications rapides :** valorisation, niveau Stock et roulette de rappel restent propres à leur espace ; aucune symétrie artificielle.
- **Seuils :** aucun seuil ni geste modifié.

## 10. Différences justifiées

Balayage RTL (objectifs, acquisition et abandon, absence dans Stock et Actions) ; absence de déplacement et de `+` de branche dans Actions ; révélation des feuilles Actions indépendante de l'expansion (ARB-17) ; contenu des sous-lignes (ARB-19) ; valorisation (Biens), niveau (Stock), rappel (Actions) ; « Activer le rappel » comme troisième cran Actions ; corps du message de suppression Actions ; prolongement d'une chaîne Actions par une branche matérielle non-bien, contre un emplacement intermédiaire dans les espaces matériels (projection différente).

## 11. Raccourcis et fiches

| Résultat | Raccourci | Parcours complet | Écart |
|---|---|---|---|
| Créer | triple clic, `+` | écran de création complet (`+`), fiche Action (bouton flottant) | — |
| Renommer | balayage → champ | fiche (nom) | — |
| Déplacer | appui long | fiche (champ parent, `updateStockProduct` / `updateToBuyNeed` / `saveEditedNode`) | Actions : non autorisé (DJ) |
| Valoriser | Zone B | fiche Bien | — |
| Retirer, supprimer, abandonner | balayage | aucun, par décision (TAC-14 : exclusivement au balayage) | conforme à la norme ; consigné |
| Activer un rappel | balayage (7 jours) | fiche Action : **absent** pour l'activation initiale | **D09-03 / FIC-04**, inchangé, hors périmètre |
| Consulter | appui moyen (sous-ligne) | fiche | — |

Les deux parcours écrivent par les mêmes méthodes du contrôleur. Aucune refonte de fiche n'a été engagée.

## 12. Constitution progressive

Constats (aucune implémentation) :
1. **Coût d'un chemin :** pour déplier un nœud condensé, il faut deux taps (révélation, puis expansion). C'est conforme à ARB-16, qui hérite du comportement d'Actions.
2. **Racine condensée :** dans un espace à un seul emplacement replié (« Inventaire › Costco »), le `+` de la racine disparaît jusqu'à la révélation. Tant que l'utilisateur ne sait pas qu'il faut toucher le segment, la création d'un second emplacement de premier niveau est moins découvrable (**OUV-10**).
3. **Chemin dès la création :** un premier emplacement créé sous une racine vide apparaît aussitôt condensé (« Inventaire (1) › ZZ-REF14-A (0) ») ; son nom reste visible.
4. **Cible de touche d'un segment :** elle se limite au texte du segment (héritage de `_ActionsPathRow`). Sur l'appareil, deux taps juste à côté du texte n'ont rien fait.

**Améliorations demandant une décision (non implémentées) :** porter un `+` sur la ligne d'un chemin matériel, ou exclure la racine du compactage (OUV-10) ; élargir la cible de touche des segments à la hauteur de ligne.

## 13. Graphisme et géométrie

Inchangés : rails et coudes (`TreeHierarchyGutter`), indentation, densité ARB-10, Zones A/B/C (Zone C réservée vide sur un chemin), compteurs, couleurs, palettes, territoires (`nestBoost` appliqué au dernier nœud du chemin, comme dans Actions), centrage des arbres courts, défilement. Ancrage : clés `path-…` résolues par `TreeRowYAnchor`. Sur l'appareil, aucune ligne déplacée lors d'une révélation (racine Stock en y = 714 avant et après), et Chambre est revenue à la même hauteur (y ≈ 644) au rétablissement.

## 14. Sessions

Brouillons de création et de renommage, valorisations, consultations, ✓ / ×, balayages, éditeur de rappel, déplacements : tout nœud porteur d'un de ces états garde sa ligne (exclusions du §7). Révéler un segment ferme le balayage et réinitialise la séquence de taps ; c'est refusé pendant un déplacement. Expansions : seul le geste utilisateur les change. Formulaires et notifications : non touchés (préservés par REF-13-C1, tests verts). Projection Actions : `reload` non destructif inchangé.

## 15. Tests et pouvoir de détection

Nouveau fichier `test/app/tree_path_convergence_test.dart` :
- 4 tests unitaires `TreePathCompaction` (formation, seuil, ligne propre, prolongement) ;
- D09-01 Biens : chemin, révélation, recondensation par tap dans le vide, hiérarchie inchangée ;
- création rapide en contexte compacté (brouillon et hôte visibles) ;
- dépôt sur un segment condensé ;
- TAC-09.4 : brouillon modifié masqué par un repli, révélé à l'appui moyen ;
- D09-02 À acheter : titre et compteur d'une branche déployée.

Ajouts ailleurs : `tree_interaction_coordinator_test.dart` (renommage effacé = modifié, protégé) ; `interaction_convergence_test.dart` (libellés du balayage Biens et Actions).

**Mutations temporaires (retirées, vérifié par recherche des marqueurs) :**

| Mutation | Tests en échec |
|---|---|
| compactage désactivé (`canJoin` faux) | D09-01 chemin, création en contexte compacté, dépôt sur segment |
| brouillon masqué fermé quand même | TAC-09.4 |
| titre masqué sur une branche À acheter déployée | D09-02 |
| exclusion de l'hôte du champ rapide retirée | TAC-09.4 (constaté avant correction) |
| libellé Actions « Modifier » rétabli | balayage Actions |
| renommage effacé non modifié (ancien code) | test du coordinateur (assertion inverse de C1) |

## 16. Suite

`flutter test` : **288 réussis, 4 ignorés, 0 échec**. `flutter analyze lib test` : aucune erreur ni avertissement introduit. Erreurs préexistantes hors périmètre : `build/ref11/shellprobe_test.dart`, `integration_test/dev17_android_smoke_test.dart` ; avertissement préexistant `backup_payload.dart:315`.

## 17. Build et installation

- `14204` : `flutter build apk --debug --build-number=14204`, installée par `tool/adb_inventory.py install` (14203 → 14204).
- `14205` : même procédure après l'harmonisation du titre de suppression Actions. Installée (14204 → 14205), `firstInstallTime` inchangé (2026-11-25), sha256 `d8639414d1b02972…`. Données personnelles intactes au redémarrage (dump Biens).

## 18. Observations physiques

Motorola moto g24 power, version `14204`, lecture par `uiautomator dump`, une seule capture ciblée (position des segments). Aucune vidéo. Toutes les injections sont passées par les commandes vérifiant le premier plan.

| Espace | Observation |
|---|---|
| Biens | Chemin absent dans l'état initial (conforme). Repli de Chambre → `Appartement (1) › Chambre (2)`. Tap sur le segment → Chambre et Appartement en lignes autonomes. Tap sur Chambre → état initial exact |
| À acheter | « Costco (4) » déployé : titre et compteur visibles (D09-02). Repli → `Inventaire (1) › Costco (4)` ; révélation ; tap dans le vide → recondensation ; rétablissement de l'état initial |
| Stock | Création de `ZZ-REF14-A` → `Inventaire (1) › ZZ-REF14-A (0)` ; révélation, racine fixe ; balayage → « Renommer · Supprimer » ; suppression confirmée → `Inventaire (0)` |
| Actions | Aucune chaîne ≥ 2 sur les données réelles (Appartement seul, comme dans Biens) ; aucune manipulation : Support porte le rappel personnel |

**Non observé physiquement :** triple clic et brouillons (l'outil met 1 à 2 s par tap, au-delà de la fenêtre de 350 ms) ; dépôt sur un segment ; chemin Actions ; « Supprimer cette action ? » (`14205`).

**Séquence proposée au propriétaire (triple clic, sur `14205`) :**
1. Biens : triple-taper « Jeep Patriot » → un champ apparaît sous la ligne ; saisir « ZZ test » sans valider.
2. Taper Stationnement (repli refusé, champ conservé), puis appuyer environ une demi-seconde sur Chambre : le champ doit rester visible et focalisé, sans sous-ligne.
3. Toucher la croix × : le champ se ferme sans rien créer.
4. Balayer « Support » vers la droite, toucher Renommer, effacer tout le nom, puis appuyer sur une autre ligne : le champ vide doit rester ouvert. Toucher × : le nom « Support » est intact.
5. À acheter : replier Costco, toucher « Costco » dans le chemin, puis le déplier.

## 19. Matrice finale

| Interaction | Classement final | Commentaire |
|---|---|---|
| Compactage et révélation | **=** (socle commun, quatre espaces) | commandes sur un chemin matériel : AR (OUV-10) |
| Identité au déploiement | **=** | D09-02 levée |
| Balayage LTR | **=** pour Renommer et Supprimer ; DJ pour Retirer (Biens) et Activer le rappel (Actions) | D09-14 levée |
| Retrait / suppression | **=** sur les libellés ; DJ sur les conséquences | — |
| Triple clic, création, renommage rapide, appui moyen, validation | **=** | inchangé ; hôte non condensé |
| Appui long, déplacement, RTL, expansion, modifications rapides, sous-ligne, fiche | DJ | inchangé |

## 20. Données temporaires

- Tests automatisés : données `ZZ …` en base de test isolée.
- Appareil : `ZZ-REF14-A` (emplacement Stock) créé puis supprimé définitivement par le balayage ; Stock revenu à `Inventaire (0)`. Expansions de Chambre (Biens) et de Costco (À acheter) repliées puis rétablies. Aucune donnée personnelle modifiée ; rappel `ad6b783a` non touché.
- Script temporaire de dump (`%LOCALAPPDATA%\Temp\ref14dump.sh`) hors dépôt ; aucun mécanisme transitoire dans le code.

## 21. Normatif

Référentiel actualisé : **ARB-05** (applicabilité, implémentation, qualification), **ARB-06**, **ACH-02**, **ARB-16**, **ARB-18** (déploiement), **TAC-09 §4** et statut (renommage effacé, brouillon masqué), matrice d'applicabilité, tableau de couverture, **annexe A** (chemin hors Actions, `toBuyIconOnly`, formation, libellés du balayage), section 21 (**OUV-10**). Suivis : matrice cumulative (C1 et REF-14), registre (D09-01, D09-02, D09-14, réserves C1), `docs/INDEX.md` (§6.2 et ligne « Livré »). Aucun rapport historique réécrit ; les inspections REF-09 restent en l'état.

## 22. Limites et arbitrages

- **OUV-10 (nouveau) :** commandes portées par un chemin matériel ; visibilité du `+` d'une racine condensée.
- **Renommage effacé = modifié :** interprétation à confirmer par le propriétaire.
- **D09-14 :** sa levée révise le classement « conservé » de REF-13 ; elle repose sur la norme TAC-05.6 et sur le §3.5 du mandat.
- Inchangés et hors périmètre : D09-03 / FIC-04, X2, X3, X12, X13 (deux détecteurs d'appui), OUV-04 (expansion initiale).
- Cible de touche des segments limitée au texte (§12).
- Qualification physique incomplète (§18) ; réception utilisateur non réalisée.

## 23. Préparation de la suite

Sans l'engager : réception par le propriétaire de la séquence du §18 ; décision sur OUV-10 ; confirmation du critère « renommage effacé » ; autorisation de commit (organisation V4-REF-04 : socle arborescent et écrans, tests, documentation) ; D09-03 / FIC-04 demeure la dernière évolution approuvée du §6.2 de l'INDEX.

---

## Verdicts

| Objet | Verdict |
|---|---|
| D09-01 | **Satisfait** (code, tests, observation dans trois espaces) ; réserve OUV-10 |
| D09-02 | **Satisfait** (code, test, observation) |
| Convergence structurelle | **Satisfaite** : un socle, quatre spécialisations (éligibilité et prolongement seulement) |
| Convergence du compactage | **Satisfaite** ; chemin Actions non observé sur l'appareil (aucune chaîne réelle) |
| Identité des branches | **Satisfaite** |
| Grammaire tactile | **Satisfaite** pour les libellés ; gestes et seuils inchangés |
| Parcours rapides | **Préservés** (tests) ; triple clic non qualifié physiquement |
| Fiches | **Inchangées** ; insuffisance FIC-04 consignée |
| Pertinence par espace | **Différences justifiées préservées** (§10) |
| Constitution progressive | **Évaluée** ; améliorations soumises à décision (§12) |
| Stabilité graphique | **Préservée** (observée pour l'ancrage et le rétablissement) |
| Sessions | **Préservées et renforcées** (§3, §14) |
| Préservation cumulative | **Préservée** dans la couverture des tests (288 / 4 / 0) et des observations |
| Couverture automatisée | **Renforcée**, pouvoir de détection démontré par mutations |
| Qualification physique | **Partielle** (compactage et identité observés ; triple clic, brouillons, chemin Actions non observés) |
| Intégrité des données | **Préservée** (installation cumulative, données temporaires retirées, aucune donnée personnelle modifiée) |

**Niveau réel :** qualification technique complète dans sa couverture ; qualification sur appareil partielle ; réception utilisateur en attente. Intervention arrêtée à la livraison.
