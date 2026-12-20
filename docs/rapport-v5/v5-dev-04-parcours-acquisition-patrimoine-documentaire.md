# V5-DEV-04 — Parcours d'acquisition, continuité des biens et gestion du patrimoine documentaire

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-DEV-04 — étape **E4** de V5-REF-07 |
| **Date** | 20 décembre 2026 |
| **Base** | Copie de travail : `main` @ `57209d2` **plus** V5-DEV-01, V5-DEV-02 et V5-DEV-03 non commités |
| **Version technique** | `pubspec` `2.0.0+6196` inchangé ; schéma **26** et données de sauvegarde **11** inchangés ; aucun `versionCode` nouveau, aucune compilation Android, aucune installation |
| **Verdict** | **E4 réalisée sous réserves techniques identifiées** (§13) |

---

## 1. Besoin et périmètre

E3 avait rendu Analyse visible, en lecture seule. E4 rend le patrimoine d'acquisition **saisissable et maintenable depuis les biens** :

- fiche d'acquisition (création, modification, correction) ;
- commande « Analyse » du balayage des biens ;
- achat d'À acheter écrit directement dans Analyse ;
- qualification, association, dissociation et suppression des documents ;
- conservation des originaux ;
- conséquences affichées avant toute suppression.

**Hors périmètre, non engagé :**

- organisation dans Analyse (déplacements, regroupements, hôtes, terminaison : E5) ;
- réception et lecture des documents (E6 et suivantes) ;
- Windows ;
- installation sur l'appareil, commit et push.

**Références :**

- V5-REF-05-C2 §5 et V5-REF-06-C1, dont les règles R1 (qualification) et R2, ainsi que la transition « Analyse » ;
- V5-REF-07 §5 à §8 (invariants I6, I7 et I9 ; garanties transactionnelles ; portée du prix §7.3) et §14 (étape E4) ;
- référentiel permanent : FIC-01, BIE-06, ACH-03, TAC-06 ;
- réserves S-10, S-45, S-48, S-49 et S-50.

## 2. État antérieur

| Sujet | Avant E4 |
|---|---|
| Acquisitions | Écrites seulement par la reprise (E2) ; consultées en lecture (E3) |
| Documents d'un bien | Ajoutés sans qualification. Retirer le dernier lien depuis la fiche supprimait le document et son fichier |
| Suppression pour erreur d'un bien | Moteur conforme (E2), mais sans confirmation des conséquences. Les fichiers des documents associés à ce seul bien étaient effacés (S-10 partielle) |
| `acquireNeed` | N'écrivait pas l'acquisition ; la reprise la créait à l'ouverture suivante (S-48) |
| Anciens champs d'achat | Encore réécrits par la fiche Bien après leur reprise (S-49) |
| « À traiter » | Consultable, sans action |

## 3. Réalisations

### 3.1 Moteur (`lib/core/domain/inventory_engine_analysis.dart`, `inventory_engine.dart`)

Les opérations de V5-DEV-02 ont été **réutilisées** : `createAcquisition`, `updateAcquisition` (correction avec valeur d'origine), `linkDocument`, `unlinkDocument`, `qualifyDocument`, `deleteDocument`, `deleteAcquisition`, `confirmDistinctAcquisition` et la reprise.

Ajouts, chacun dans une seule transaction (`_run`) :

| Opération | Rôle |
|---|---|
| `saveAcquisition({acquisitionId, draft, documents})` | Validation d'une fiche d'acquisition, en une transaction : contenu, lignes, puis ensemble complet de ses documents. Le nouvel original est déjà promu ; l'existant est désigné par son identifiant, y compris depuis « À traiter ». Une association omise est seulement retirée, l'original reste |
| `addDocument(spec, {nodeId, acquisitionId})` | Nouvel original associé à une seule cible |
| `readDeletionImpact(nodeId)` → `NodeDeletionImpact` | Lecture seule des conséquences d'une suppression pour erreur : acquisitions supprimées, acquisitions partagées réduites, documents conservés, documents passant dans « À traiter », éléments replacés |
| `acquireNeed(..., paidPriceScope:)` | Écrit l'acquisition et la clé du journal de reprise dans la transaction de l'achat (`PaidPriceScope.unit` ou `.total`) |
| `updateAndOptionallyMove` | N'écrit plus les anciens champs d'achat (gel, I9) |
| `deleteNodePermanently` | N'efface plus aucun fichier de document (I7) |
| `syncNodeDocuments` | Retire les associations sans supprimer les originaux (I7) |

La règle pure `goodsLeavingWith` (`analysis_projection.dart`) calcule, sans écrire, les biens qui **sortiraient** d'Analyse après une modification envisagée :

- requalification ;
- dissociation ;
- suppression d'une acquisition ou d'un document ;
- nouvelle preuve d'achat.

Elle alimente toutes les confirmations de sortie. `DecimalAmount.tryParse` analyse les montants saisis.

### 3.2 Interface — `lib/app/analysis/`

**Fichiers créés :**

| Fichier | Rôle |
|---|---|
| `analysis_live_view.dart` | Vue d'Analyse vivante (`watchAnalysisSources`), partagée par les écrans d'E4 |
| `analysis_subject_screen.dart` | Consultation d'Analyse d'un bien ou d'un élément. Elle montre la position en lecture seule (« Inventaire › Maison… »), le coût propre ou l'absence d'appartenance, les acquisitions, les documents et leurs actions, « Nouvelle acquisition », l'ajout d'un document, l'association d'un document d'« À traiter » et « Fiche du bien » |
| `acquisition_editor_screen.dart` | Fiche d'acquisition (FIC-01), décrite au §5.1 |
| `analysis_document_actions.dart` | Actions sur un document, ajout qualifié, association d'un document en attente |
| `analysis_subject_picker.dart` | Choix d'un bien ou d'un élément sur le sélecteur hiérarchique commun |

**Fichiers étendus :**

- `acquisition_consultation.dart`. La consultation d'acquisition devient vivante et porte deux commandes, « Supprimer » et « Modifier l'acquisition ». Une valeur corrigée affiche sa valeur d'origine et sa provenance. Un doublon se résout par « Ce ne sont pas des doublons » ou « Garder l'autre, supprimer celle-ci ». Les documents ont un menu d'actions.
- `analysis_tree_screen.dart`. Depuis Analyse, la consultation d'un nœud propose « Consulter dans Analyse » et « Nouvelle acquisition ». La consultation d'« À traiter » ouvre les actions de document.

### 3.3 Biens, À acheter, fiche Bien

- **Balayage RTL des biens** (`inventory_tree_screen.dart`, `tree_gesture_policy.dart`). Cinquième emplacement « Analyse » (icône `insights_outlined`), après « Créer une action ». `main_navigation_screen.dart` ouvre `AnalysisSubjectScreen` sur le navigateur racine ; « Fiche du bien » y ouvre la fiche Bien existante par-dessus.
- **Suppression pour erreur d'un bien** au balayage. Le texte de confirmation ajoute les conséquences lues par `readDeletionImpact` (`AppStrings.deletionImpact`).
- **Achat** (`purchase_acquire_screen.dart`). La ligne « Le prix payé couvre » propose « Une unité » ou « Toute la quantité ». Elle apparaît quand la destination est Biens, la quantité supérieure à 1 et un prix saisi. Sans choix, la validation est refusée (`paidPriceScopeRequired`).
- **Fiche Bien** (`inventory_creation_screen.dart`) :
  - l'ajout de document demande « Facture ou reçu d'achat » ou « Autre document » ;
  - la liste permet la requalification ;
  - « Dissocier » remplace la suppression ;
  - la confirmation annonce une éventuelle sortie d'Analyse ;
  - aucune donnée financière n'est affichée.

### 3.4 Mécanismes communs réutilisés, adaptés ou créés

| Mécanisme | Statut |
|---|---|
| `_run`, `_confirmBranch`, promotion par copie (`GoodsDocumentStore.promote`), effacements après validation | Réutilisés tels quels |
| `InventoryHierarchyStepSelector` (choix du sujet d'une ligne, de la cible d'un document) | Réutilisé |
| `confirmInventoryAction`, `confirmDiscardChanges`, `InventoryDialog`, `showInventoryMessage`, `InventoryActionBar` | Réutilisés |
| `document_opening.dart` (ouverture d'un document) | Réutilisé |
| `TreeSwipeAction` et panneau RTL commun | Réutilisé, emplacement ajouté |
| `AcquisitionConsultationBody`, `AnalysisDocumentTile` (E3) | Étendus : actions, valeur d'origine |
| `_AcquisitionTile` de l'arbre d'Analyse | Extrait en `AnalysisAcquisitionTile`, partagé |
| Helpers de preuve visuelle des tests d'E3 | Extraits en `test/app/analysis/visual_proof.dart` |
| Fiche d'acquisition, consultation du sujet, actions de document | Créés : aucun écran existant ne portait une acquisition multiligne ni un document hors d'un bien |

## 4. Règles de conservation (S-10, I7)

1. **Un original n'est supprimé que par sa suppression explicite.** Commande « Supprimer définitivement » d'un document, dans Analyse, après une confirmation qui liste ses associations et les biens qui sortiraient d'Analyse. Le fichier est effacé **après** la validation de la transaction.
2. **Dissociation** depuis la fiche Bien, la fiche ou la consultation d'acquisition, ou les actions de document : l'association est retirée, l'original reste.
3. **Suppression d'une acquisition** : ses lignes et associations sont retirées, ses documents sont conservés.
4. **Suppression pour erreur d'un bien** : ses associations directes et ses lignes sont retirées ; une acquisition qui n'a plus de ligne est supprimée ; tous les documents sont conservés.
5. **Un document sans association** passe dans « À traiter ». C'est l'espace de traitement : ouvrir, qualifier, associer à un bien, un élément ou une acquisition, préparer une acquisition, supprimer définitivement.
6. **Aucune duplication** : associer réutilise l'original (`document_links`), sans copie de fichier.

## 5. Parcours

### 5.1 Fiche d'acquisition

**Champs :**

- date (sélecteur, effaçable) ;
- fournisseur ou lieu ;
- référence ;
- devise (code ISO à trois lettres) ;
- lignes ;
- sous-total, taxes, frais et total, calculés quand ils ne sont pas saisis ;
- documents.

**Chaque ligne** porte un sujet facultatif (bien ou élément, choisi sur le sélecteur hiérarchique ou retiré), une description, une référence, une quantité et une unité, un prix unitaire, un montant et une taxe.

**Règles :**

- Toute information peut être absente.
- Plusieurs lignes peuvent viser des biens différents (acquisition partagée), et un bien peut avoir plusieurs acquisitions.
- Les erreurs de saisie sont affichées sans rien écrire : montant illisible, devise invalide, quantité nulle ou négative, unité sans quantité.
- Annuler, ou revenir avec des modifications, passe par la confirmation commune d'abandon ; rien n'est écrit.
- Si la validation ferait sortir un bien d'Analyse (une ligne retirée qui était sa seule appartenance), une confirmation explicite le nomme.
- La validation promeut les nouveaux documents, appelle `saveAcquisition` (une transaction), puis libère les temporaires. En cas d'échec, les copies promues sont retirées, la saisie est conservée et aucune écriture partielle ne subsiste.
- Une valeur issue de la reprise, d'un document ou du moteur qui est modifiée devient `user_corrected` ; sa première valeur d'origine est conservée et affichée (« corrigé, à l'origine … »).

### 5.2 « Analyse » depuis Biens

**Ouverture :**

- Balayage RTL d'un bien, puis « Analyse ».
- La consultation montre la position du bien en lecture seule, ses acquisitions et ses documents, ou l'absence d'appartenance.
- L'ouverture n'écrit rien, sauf la création unique de la racine permanente d'Analyse à la toute première lecture d'un profil (S-57).

**Depuis cette consultation :**

- « Nouvelle acquisition » ouvre la fiche, préremplie d'une ligne visant ce bien et décrite par son nom. Après validation, la consultation de l'acquisition s'ouvre et la consultation du bien est actualisée.
- Consulter ou modifier une acquisition existante.
- Ajouter un document qualifié.
- Associer un document d'« À traiter ».
- Ouvrir la fiche Bien. Renommer ou déplacer y reste possible, et se reflète aussitôt dans Analyse (§8).

**Retour :** il rend Biens dans son contexte (position, déploiement).

### 5.3 À acheter

- `acquireNeed` écrit l'achat (`purchase_events`), le bien ou le stock, **et** l'acquisition d'Analyse dans la même transaction, avec la clé `source_ref` du journal. Les achats faits ainsi ne sont jamais repris de nouveau.
- La reprise reste idempotente pour les achats antérieurs : pas de doublon, pas de résurrection d'une acquisition supprimée.
- **Portée du prix (V5-REF-07 §7.3).**
  - Quantité supérieure à 1 vers Biens : choix explicite entre « Une unité » (le montant de la ligne est le prix multiplié par la quantité) et « Toute la quantité » (le montant est le prix).
  - Quantité 1 : le prix est le montant de la ligne.
  - Sans choix quand il est exigé, refus sans écriture.
- **Stock n'entre pas dans Analyse.** Un achat vers Stock ne crée pas d'acquisition d'Analyse.
- Achat partiel : chaque achat vers Biens crée son acquisition ; le reste suit le parcours V4 (vers Stock, complet).

### 5.4 Qualification

- L'ajout propose deux choix : « Facture ou reçu d'achat » ou « Autre document ».
- Un document historique reste « Non qualifié » ; rien n'est inféré.
- **Appartenance immédiate.** Une preuve d'achat associée directement à un bien le fait entrer dans Analyse, sans autre saisie.
- La requalification est permise partout où le document est affiché.
- Si elle retire à un bien sa dernière appartenance, une confirmation explicite le nomme.

### 5.5 Suppressions distinguées (S-50)

| Suppression | Effet | Confirmation |
|---|---|---|
| Dissociation d'un document | Association retirée, original conservé | Biens qui sortiraient d'Analyse |
| Suppression d'une acquisition | Acquisition, lignes et associations retirées ; documents conservés (« À traiter » s'ils n'ont plus de lien) | Éléments concernés, documents conservés, biens qui sortiraient d'Analyse |
| Suppression définitive d'un document | Associations, ligne et fichier | Associations retirées, biens qui sortiraient d'Analyse |
| Suppression pour erreur d'un bien (balayage de Biens) | Parcours V4, plus les conséquences d'Analyse | Acquisitions supprimées, acquisitions partagées réduites aux lignes des autres biens, documents conservés, éléments replacés |
| Doublon « Garder l'autre » | Suppression de cette acquisition | Comme la suppression d'une acquisition |

Le **retrait** d'un bien (vente, don : parcours V4) est inchangé. Les acquisitions restent dans l'historique d'Analyse.

## 6. Garanties transactionnelles

- Toute validation est une seule transaction : fiche d'acquisition, achat d'À acheter, qualification, association, dissociation, suppressions.
- Un échec n'écrit rien. Il est prouvé pour :
  - sujet invalide (`saveAcquisition` : rollback, aucune ligne ni acquisition) ;
  - portée du prix manquante (`acquireNeed` : ni achat, ni bien, ni acquisition) ;
  - montant illisible (fiche : aucune écriture).
- **Fichiers :**
  - promotion avant la transaction ;
  - effacement des fichiers supprimés **après** la validation ;
  - retrait des copies promues en cas d'échec ;
  - temporaires toujours libérés.
- **Ouverture et consultation** n'écrivent rien (prouvé par compte de nœuds, acquisitions et documents avant et après), sauf la réserve S-57.
- **Profils.** Les opérations agissent sur la base du profil actif ; aucun document ni acquisition n'est visible depuis l'autre profil (test).

## 7. Traçabilité (S-49)

- Chaque champ d'acquisition garde son état, sa provenance (saisie manuelle, reprise, champs V4…) et, après correction, sa valeur d'origine (`acquisition_field_states.detail.original`).
- **Les anciens champs d'achat du bien sont figés.** La fiche ne les écrit plus ; ils ne servent que de source à la reprise. Toute saisie financière se fait sur l'acquisition.
- Les doublons signalés par la reprise sont résolus **explicitement**, jamais automatiquement.

## 8. Continuité Biens ↔ Analyse

- Renommer ou déplacer un bien, depuis Biens ou depuis « Fiche du bien » ouverte par Analyse, se reflète **aussitôt** dans Analyse (`watchAnalysisSources`).
- Une acquisition validée dans Analyse se reflète dans la consultation du bien.
- Aucune organisation propre à Analyse n'est ajoutée (E5).
- La fiche Bien n'affiche toujours aucune donnée financière.

## 9. Preuves

### 9.1 Tests ciblés (niveau « qualification technique »)

**`test/core/domain/analysis/analysis_e4_engine_test.dart` — 18 tests :**

- **Conservation I7.** Les originaux sont conservés lors d'une dissociation, d'un document à plusieurs liens, d'une suppression pour erreur d'un bien et d'une suppression d'acquisition. La suppression explicite retire associations et ligne.
- **À acheter :**
  - portée unitaire et totale ;
  - quantité 1 traitée comme montant de ligne ;
  - portée manquante refusée sans aucune écriture ;
  - achat partiel vers Biens, reste vers Stock, puis achat complet ;
  - reprise ultérieure sans doublon ni résurrection.
- **Gel des anciens champs** (`updateAndOptionallyMove`).
- **Qualification et appartenance**, dont les cas de `goodsLeavingWith`.
- **`saveAcquisition`** : création, modification, dissociation ; rollback sur sujet invalide ; valeur d'origine conservée après correction.
- **`readDeletionImpact`** : décompte des conséquences.
- **Isolement des profils.**

**`test/app/analysis/analysis_e4_screens_test.dart` — 7 tests, plus 1 preuve visuelle hors suite :**

- « Analyse » au balayage d'un bien ouvre sa consultation sans rien écrire ; le retour rend Biens.
- Un bien sans acquisition affiche l'absence d'appartenance.
- La fiche d'acquisition est préremplie ; l'annulation n'écrit rien ; la validation ouvre la consultation (montant 1 250) et actualise la consultation du bien.
- Un montant illisible affiche une erreur sans rien écrire.
- Suppression d'une acquisition : les conséquences sont affichées, l'annulation est possible ; après confirmation, le document est conservé dans « À traiter ».
- La suppression d'un bien au balayage annonce « Son acquisition sera supprimée. ».
- L'écran d'achat propose la portée du prix après saisie d'un prix.

**Tests existants adaptés au nouveau contrat** (sans affaiblir d'invariant) :

- `fiche_validation_integrity_test.dart` : un document dissocié est désormais conservé (I7) ; ajout qualifié.
- `schema26_migration_test.dart` : le retrait du dernier lien conserve le document.
- `tree_gesture_and_geometry_test.dart` et `tree_interaction_coordinator_test.dart` : cinq emplacements RTL pour un bien.

### 9.2 Non-régression et analyse

- **Suite complète** `flutter test --concurrency=1` : **615 réussis, 0 échec, 6 ignorés**. Les 5 tests ignorés antérieurs sont inchangés ; le sixième est la preuve visuelle d'E4, exécutée seulement sur demande.
- **Tests de sauvegarde des données 11.** Ils traversent désormais `acquireNeed` d'E4 : une acquisition `to_buy` est restaurée, et un document sans lien est exporté et restauré.
- **`flutter analyze`** : uniquement les constats antérieurs (`prefer_initializing_formals`, `unnecessary_cast` de `backup_payload`, `depend_on_referenced_packages` dans les tests, avertissements de `tool/`). Aucun constat nouveau.
- **Effacements de fichiers de documents dans `lib`.** Ils sont examinés. Il ne reste que :
  - le retrait des copies promues non validées (fiche Bien, fiche d'acquisition, ajout d'un document) ;
  - la suppression explicite d'un document ;
  - le remplacement global des médias d'un profil lors d'une restauration.

### 9.3 Rendu (niveau « comportement observé », environnement de test)

**Commande :**

```
FLUTTER_ROOT=<sdk> INVENTORY_VISUAL_PROOF=docs/rapport-v5/_v5-dev-04 flutter test test/app/analysis/analysis_e4_screens_test.dart --plain-name "preuve visuelle E4"
```

**Captures** dans `_v5-dev-04/`, avec les polices réelles du SDK, au format du téléphone, régénérées après le dernier changement de mise en page et examinées :

| Fichier | Contenu |
|---|---|
| `e4-bien-analyse.png` | Consultation d'Analyse d'un bien depuis Biens : position, coût, acquisition, document |
| `e4-actions-document.png` | Actions d'un document : qualifier, dissocier, associer, préparer, supprimer |
| `e4-fiche-acquisition.png` | Fiche d'acquisition préremplie |
| `e4-acquisition-consultation.png` | Consultation d'acquisition avec « Supprimer » et « Modifier l'acquisition » |

### 9.4 Non fait

- Compilation Android, installation et observation sur le Motorola de référence : interdites par le mandat (S-14, S-40, S-54).
- Sélecteur de fichiers Android réel : remplacé en test par l'injection du choix.
- Réception utilisateur.

## 10. Niveaux atteints

| Capacité | Implémentée | Qualifiée techniquement | Observée en test | À qualifier sur appareil |
|---|---|---|---|---|
| Fiche d'acquisition (création, modification, correction) | Oui | Oui | Oui (capture) | Oui |
| « Analyse » au balayage des biens | Oui | Oui | Oui (capture) | Oui |
| Achat d'À acheter écrit dans Analyse, portée du prix | Oui | Oui | Oui (widget) | Oui |
| Qualification, requalification, appartenance immédiate | Oui | Oui | Oui | Oui |
| Association, dissociation, « À traiter » | Oui | Oui | Oui (capture) | Oui |
| Conservation des originaux (I7) | Oui | Oui | Oui | Oui |
| Suppressions avec conséquences | Oui | Oui | Oui | Oui |
| Continuité Biens ↔ Analyse | Oui | Oui | Oui | Oui |
| Quarantaine des orphelins | **Non** (S-55) | — | — | — |

## 11. Écarts, décisions d'interprétation et acquis préservés

**Décisions d'interprétation (choix d'ingénierie) :**

- « Analyse » est placée en cinquième emplacement, après « Créer une action ». L'ordre n'était pas fixé.
- Les documents associés seulement à une acquisition sont affichés dans la consultation de cette acquisition, pas dans la liste des documents du bien.
- « Préparer une acquisition » depuis un document ouvre la fiche avec ce document déjà associé.
- La correction d'une valeur d'origine est affichée comme « corrigé, à l'origine … », avec sa provenance.

**Acquis préservés :**

- Biens : nature, fiche, gestes, objectifs et historique inchangés. Le panneau RTL garde ses quatre commandes, dans leur ordre.
- La fiche Bien n'affiche aucune donnée financière.
- À acheter : V4-ACT-03 (refus d'un second bien du même nom), destinations explicites, parcours partiel et complet, Stock (niveau 1 ou conservé).
- Analyse d'E3 : projection, agrégats, états, consultation, historique, actualisation.
- E1 et E2 : schéma 26, données 11, reprise idempotente, S-12.
- Sauvegarde et restauration (données 1 à 11) ; profils (ENV-01).
- Intégrité des fiches (D09-37, V4-REF-15-C1) ; dialogues MSG-02 ; messages MSG-01.

**Disposition remplacée :** le retrait du dernier lien supprimait le document et son fichier. Il est remplacé par la conservation de l'original (I7), inscrite **RET-52**.

## 12. Réserves

**Levées ou reclassées** (détail : [`v5-suivi-consolidation.md`](v5-suivi-consolidation.md)) :

| Réserve | État après E4 |
|---|---|
| S-10 | **Levée** : aucun original supprimé hors suppression explicite |
| S-45 | Partie interface traitée : conséquences listées avant la suppression d'un bien |
| S-48 | **Levée** : `acquireNeed` écrit l'acquisition ; la reprise ne traite plus que les achats antérieurs |
| S-49 | **Levée** : anciens champs figés, saisie sur l'acquisition |
| S-50 | **Levée pour les biens** ; éléments propres à Analyse en E5 |
| S-54 | Élargie aux écrans d'E4 et au sélecteur de fichiers Android |

**Ouvertes par E4 :**

| N° | Objet | Bloquant |
|---|---|---|
| S-55 | **Quarantaine** des fichiers promus orphelins (`documents_quarantine/`) non réalisée. V5-REF-07 la place en E4 (§14), mais le mandat ne la demandait pas. Le comportement V4 est conservé : un fichier non validé ou non effacé reste dans `documents/`, sans référence. Encombrement possible, aucune perte | Non. Sur mandat |
| S-56 | La commande « Analyse » du balayage n'indique pas si le bien appartient déjà à Analyse ; la consultation l'indique à l'ouverture | Non. À juger à la réception |
| S-57 | La toute première lecture d'Analyse d'un profil crée la racine permanente (comportement d'E3), une seule fois. Aucune donnée de l'utilisateur n'est écrite | Non |

**Préalables à toute installation, maintenus :** S-14, S-40, S-54.

## 13. Verdict

**E4 réalisée sous réserves techniques identifiées.**

- **Prêt :** les parcours d'acquisition et de patrimoine documentaire sont implémentés, intégrés et qualifiés techniquement. L'achat d'À acheter alimente Analyse sans délai, et les originaux sont conservés.
- **Réserves :** la quarantaine reste à réaliser (S-55). Aucune observation n'a été faite sur l'appareil (S-54). Les préalables d'installation restent S-14 et S-40.

**Dépendances pour E5 :**

- organisation dans Analyse : regroupements, éléments, hôtes, déplacements, terminaison. Les opérations du moteur existent depuis E2, sans parcours ;
- suppression des éléments propres à Analyse, avec conséquences (reste de S-50) ;
- les écrans d'E4 restent les points d'entrée des acquisitions : la consultation du sujet, la fiche et la consultation d'acquisition, et les actions de document.

Arrêt après livraison du rapport et des preuves. E5 n'est pas engagée.

## 14. Actualisations documentaires

**Référentiel permanent :**

- BIE-06 : ajout qualifié, dissociation conservant l'original, sortie d'Analyse confirmée ;
- ACH-03 : portée du prix, acquisition dans la même transaction, Stock hors d'Analyse ;
- TAC-06 : cinq emplacements, commande « Analyse » ;
- RET-52 ;
- Annexe A : ligne E4, ligne « Documents et photo d'un Bien ».

**Autres documents :**

- [`v5-suivi-consolidation.md`](v5-suivi-consolidation.md) : S-10, S-45, S-48, S-49, S-50, S-54, ainsi que la section 8 (S-55 à S-57) ;
- `docs/INDEX.md` §6.8 (registre) ;
- `docs/rapport-v5/README.md` ;
- `docs/Inventory-V5-Blueprint.md` §11 ;
- `docs/testing.md`.

## 15. Fichiers

**Créés :**

- `lib/app/analysis/acquisition_editor_screen.dart`
- `lib/app/analysis/analysis_document_actions.dart`
- `lib/app/analysis/analysis_live_view.dart`
- `lib/app/analysis/analysis_subject_picker.dart`
- `lib/app/analysis/analysis_subject_screen.dart`
- `test/app/analysis/analysis_e4_screens_test.dart`
- `test/app/analysis/visual_proof.dart`
- `test/core/domain/analysis/analysis_e4_engine_test.dart`
- `docs/rapport-v5/_v5-dev-04/` (4 captures)

**Modifiés :**

- **Moteur :** `lib/core/domain/inventory_engine.dart`, `inventory_engine_analysis.dart`, `inventory_models.dart`, `purchase_models.dart`, `analysis/analysis_projection.dart`, `analysis/decimal_amount.dart`.
- **Interface :**
  - `lib/app/analysis/acquisition_consultation.dart`, `analysis_format.dart`, `analysis_tree_screen.dart`, `analysis_history_screen.dart` ;
  - `lib/app/inventory_tree_screen.dart`, `inventory_tree_controller.dart`, `main_navigation_screen.dart`, `purchase_acquire_screen.dart`, `inventory_creation_screen.dart`, `goods_documents_field.dart`, `app_strings.dart` ;
  - `lib/app/tree/tree_gesture_policy.dart`.
- **Tests :** `test/app/analysis/analysis_space_test.dart`, `test/app/fiche_validation_integrity_test.dart`, `test/app/tree/tree_gesture_and_geometry_test.dart`, `test/app/tree/tree_interaction_coordinator_test.dart`, `test/core/database/schema26_migration_test.dart`.
- **Documents :** voir §14.

Aucun commit, aucun push, aucune installation.
