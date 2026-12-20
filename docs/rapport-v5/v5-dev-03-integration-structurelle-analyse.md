# V5-DEV-03 — Intégration structurelle d'Analyse et représentation du patrimoine d'acquisition

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-DEV-03 — étape **E3** de V5-REF-07 |
| **Date** | 19 décembre 2026 |
| **Base** | Copie de travail : `main` @ `57209d2` **plus** V5-DEV-01 et V5-DEV-02 non commités |
| **Version technique** | `pubspec` `2.0.0+6196` inchangé ; schéma **26** et données de sauvegarde **11** inchangés ; aucun `versionCode` nouveau, aucune compilation Android, aucune installation |
| **Verdict** | **E3 réalisée sous réserves techniques identifiées** (§13) |

---

## 1. Besoin et périmètre

Faire d'Analyse le cinquième espace d'Inventory, **en lecture**, sur le socle arborescent commun. L'espace doit représenter le patrimoine d'acquisition établi par E2 :
- biens admissibles à leur position commune, avec leurs seuls ancêtres nécessaires ;
- hôtes, regroupements et éléments propres ;
- coûts propres et agrégats ;
- états de l'information ;
- consultation détaillée des acquisitions.

Analyse ne devient pas un tableau de bord financier indépendant.

Hors périmètre, non engagés :
- E4 : fiche d'acquisition, saisie, transition depuis Biens, `acquireNeed` ;
- E5 : organisation immatérielle depuis Analyse ;
- E6 : réception ;
- E7 : lecteur interne ;
- moteur d'interprétation ;
- Windows.

Références appliquées :
- V5-REF-06-C1 §3 (rôles, exemple §3.2) ;
- V5-REF-07 §3.4, §11 et la ligne E3 du plan d'étapes ;
- rapport V5-DEV-02 §11 (dépendances pour E3) ;
- `Inventory-UX-Principles.md` §2 bis et §3 ;
- `IDN-03`, `IDN-04`, `NAV-02`, `ARB-05`, `ARB-16`.

## 2. État antérieur

À l'issue d'E2 :
- le domaine calculait la projection et les agrégats (`AnalysisProjection`, `AcquisitionAggregator`), mais aucun écran ne les montrait ;
- la navigation comptait quatre destinations ;
- l'ouverture d'un document n'existait que dans la fiche Bien (`inventory_creation_screen.dart`), codée sur place.

## 3. Réalisations

### 3.1 Domaine : lecture pour l'affichage (adaptations strictement nécessaires)

| Fichier | Changement |
|---|---|
| `lib/core/domain/analysis/analysis_view.dart` (nouveau) | `AnalysisView` : projection, nœuds affichables, noms et journal de reprise lus ensemble. Il fournit :<ul><li>le rôle de chaque nœud (`root`, `member`, `host`, `ancestor`, `grouping`, `element`) ;</li><li>les enfants **ordonnés** : d'abord les nœuds de Biens selon leur ordre de fratrie, puis les nœuds propres d'Analyse ;</li><li>les acquisitions d'un nœud, datées puis sans date ;</li><li>la contribution d'un nœud à une acquisition partagée et ses autres sujets ;</li><li>les documents d'un nœud, d'une acquisition et « À traiter » (non associés) ;</li><li>les doublons possibles dans les deux sens ;</li><li>les acquisitions historiques et non affectées.</li></ul> |
| `analysis_records.dart` | `DocumentRecord` reçoit `displayName`, `mimeType` et `byteSize`, optionnels. Ils servent à afficher et ouvrir un document |
| `inventory_engine_analysis.dart` | Ajouts :<ul><li>`loadAnalysisView()` : une seule lecture des sources ; la racine permanente d'Analyse n'est écrite que si elle manque ;</li><li>`watchAnalysisSources()` : signal Drift `tableUpdates` sur `nodes`, acquisitions, lignes, états, documents, liens et préférences.</li></ul> |

Aucune règle métier d'E2 n'est modifiée. Le schéma, les données de sauvegarde et les opérations d'écriture sont inchangés.

### 3.2 Interface d'Analyse — `lib/app/analysis/`

| Fichier | Responsabilité |
|---|---|
| `analysis_tree_controller.dart` | État de l'espace :<ul><li>vue courante, erreur de lecture, état périmé ;</li><li>dépli : ouverture par défaut de la racine, des ancêtres et des regroupements ; nouveaux ancêtres ouverts ensuite ; dépli élagué à chaque relecture ;</li><li>lignes visibles, avec « À traiter » en tête ;</li><li>cache des agrégats de branche ;</li><li>relance de la reprise ;</li><li>réinitialisation après restauration.</li></ul> |
| `analysis_tree_screen.dart` | Rendu sur le socle commun. États vide, erreur, chargement et reprise non aboutie. Consultations de la racine, d'un nœud et d'« À traiter » |
| `acquisition_consultation.dart` | Consultation d'une acquisition, en lecture. `AcquisitionConsultationBody` est réutilisable par la fiche d'E4. Contient aussi `AnalysisDocumentTile` et `openAnalysisDocument` |
| `analysis_history_screen.dart` | Historique (menu « Historique ») : dépenses cumulées, sans date et historiques ; biens retirés et éléments terminés ; acquisitions sans élément |
| `analysis_format.dart` | Montants exacts et compacts, mots d'état, libellés d'origine, d'état et de motif, dates |

### 3.3 Mécanismes communs réutilisés, adaptés ou créés

| Mécanisme | Traitement |
|---|---|
| Navigation principale (`MainNavigationScreen`) | **Étendue** : cinquième destination, `IndexedStack`, balayage circulaire de la barre, titre « · Analyse ». Analyse est une **projection**, comme Actions : `_isProjection` remplace `_isActions` là où la règle valait pour toute projection (formulaires, création, parcage) |
| `TreeZoneLayout`, `ChromaticMasterFill`, `TreeZoneSurfaceBody`, rôles chromatiques | Réutilisés tels quels : territoires et surfaces des zones |
| `TreeHierarchyGutter`, `TreeHierarchyGuidePainter`, `TreeHierarchy` (géométrie, colonnes) | Réutilisés tels quels |
| `InventoryNodeLeading`, `inventoryTitleColorForNode`, `inventoryDisplayName`, `inventoryTitleFontStyle` | Réutilisés : icônes, couleurs et noms des biens sont **ceux de Biens** |
| `TreePathCompaction`, `TreePathRow` | Réutilisés. `TreePathRow` reçoit un paramètre `value`, optionnel, pour la zone B du nœud le plus profond. Les autres espaces ne le passent pas : leur rendu est inchangé |
| `TreeRowPressDetector`, `TreeGesturePolicy`, `TreeInteractionCoordinator`, `TreeRowYAnchor`, `TreeRestingAlign`, `TreeEmptyMessage`, `TreeEmptySpaceTap`, `TreeUnconsultedIndicator` | Réutilisés : gestes, consultation, ancrage vertical, alignement au repos, états vides |
| Ouverture des documents | **Mutualisée** dans `lib/app/document_opening.dart`, extraite de la fiche Bien, qui l'utilise désormais. Comportement de la fiche inchangé (même visionneuse externe, mêmes messages) |
| Moteur arborescent | **Aucun second moteur.** Le contrôleur d'Analyse est un contrôleur métier distinct, car sa source de données est distincte (`inventory-project.mdc` §3), à l'image d'Actions |

## 4. Adaptations de navigation et de l'arborescence

- **Cinq destinations :** Biens, Stock, À acheter, Actions, **Analyse** (icône `insights`), immédiatement à droite d'Actions.
- **Accès :** par l'onglet ou par balayage de la barre, circulaire (Actions → Analyse → Biens).
- **Ce qui est masqué dans Analyse :** la recherche et « Ajouter », qui écriraient. Il n'y a pas de création rapide, pas de commande en zone C et pas de bouton flottant.
- **Ce qui est conservé :** « Historique », « Aide » et « Paramètres ».
- **Balayage :** bloqué tant qu'une consultation d'Analyse le demande, comme pour les autres espaces.
- **Chargement :** le contrôleur est créé avec l'écran ; la première lecture a lieu au premier affichage d'Analyse.
- **Racine :** affiche le nom stocké de la racine permanente (« Inventaire »), comme les autres espaces (§10, D3).

## 5. Règles de représentation

### 5.1 Projection sélective (mandat §3.3)

| Nœud | Présence | Apparence |
|---|---|---|
| Bien admissible (membre) | Oui, à sa position Biens | Icône, nom et couleur de Biens |
| Ancêtre structurel | Seulement s'il mène à un membre ou à un hôte | Titre en gras, comme une branche. **Aucun coût propre** en consultation, avec la note « sans acquisition propre » |
| Hôte (bien sans acquisition portant un élément) | Oui | Comme un ancêtre ; la consultation l'explique |
| Regroupement, élément propre | Oui, après les nœuds de Biens du même parent | Icône et nom propres |
| Bien sans acquisition et sans rôle structurel | **Non** | — |
| Bien retiré, élément terminé | **Non** dans l'arbre | Dans l'historique |

- Chaque bien apparaît une fois, avec l'identifiant, le nom et l'icône de Biens.
- Analyse n'écrit aucun nœud, hormis sa propre racine permanente si elle manque.
- La propagation d'environnement est exclue par E2 et n'est pas sollicitée.

### 5.2 Valeurs (mandat §3.4)

- **Zone B, sur chaque ligne :** l'**agrégat de branche**, arrondi à l'unité, conformément à l'exemple de V5-REF-06-C1 §3.2. C'est le coût propre plus celui des descendants **visibles et actifs**. La ligne historique d'une acquisition mixte n'y entre jamais.
- **Ce que montre la zone B :** la première devise ayant un montant connu, CAD d'abord. Trois marqueurs portent sur **toutes** les devises :
  - `+` : incomplet ;
  - `?` : à vérifier ;
  - `…` : autres devises.
- **Montant inconnu :** `—`, jamais `0`.
- **Couleur :** alerte si `?` ; atténuée si `—`.
- **Lecture d'écran :** la sémantique énonce le montant exact et ses états.
- **Consultation d'un nœud :**
  - coût propre et branche, exacts et avec leurs états ;
  - note « coût d'acquisition payé, distinct de la valeur actuelle » ;
  - acquisitions, avec pour une acquisition partagée la mention « partagée » et la **part de cet élément** ;
  - documents.
- **Consultation de la racine**, chaque grandeur sur sa propre ligne :
  - éléments actifs ;
  - lignes historiques des acquisitions actives ;
  - lignes non attribuées ;
  - non ventilé ;
  - total des acquisitions actives ;
  - non affecté ;
  - historique ;
  - cumul ;
  - sans date.
- **Devises :** séparées partout, sans conversion ni addition.

### 5.3 États de l'information (mandat §3.5)

| État | Arbre | Consultation |
|---|---|---|
| Établi | Montant | Montant |
| Calculé | Montant | « (calculé) » |
| Incertain | `?` et couleur d'alerte | « (à vérifier) » plus motif (portée du prix inconnue, date d'origine invalide) |
| Absent | `—` | « Non renseigné » ou « montant inconnu », jamais 0 |
| Corrigé | Montant | « corrigé ». La valeur d'origine est conservée par E2 (`detail.original`) mais n'est pas affichée : son affichage relève de la fiche d'E4 |
| Agrégat incomplet | `+` | « (incomplet) » |

### 5.4 Ordre

- Enfants de Biens : ordre de fratrie de Biens. Un réordonnancement dans Biens se reflète dans Analyse.
- Puis les nœuds propres d'Analyse.
- « À traiter » est en tête sous la racine, s'il n'est pas vide.
- Acquisitions d'un nœud : par date, celles sans date en dernier.

## 6. Parcours de consultation

| Geste | Effet |
|---|---|
| Tap court sur une ligne dépliable | Replie ou déplie (`TreeRowYAnchor`) |
| Tap court sur une feuille | Ouvre ou ferme sa consultation, comme dans Biens |
| Pression moyenne | Ouvre ou ferme la consultation **sans** replier |
| Tap sur un segment compacté | Révèle le segment (règle commune) |
| Défilement par l'utilisateur | Ferme la consultation |
| Tap sur une acquisition (consultation) | Ouvre la consultation d'acquisition, centrée sur le nœud |
| Tap sur un doublon | Ouvre l'autre acquisition |
| Tap sur un document | L'ouvre avec la visionneuse externe partagée ; message si le fichier manque ou ne s'ouvre pas |
| Menu « Historique » | Historique d'Analyse |

**Consultation d'acquisition :**
- **En-tête :**
  - date, fournisseur ou lieu, référence, devise ;
  - provenance et état de revue ;
  - pour chaque champ, son état et son motif.
- **Lignes :**
  - sujet, avec les étiquettes « retiré » et « terminé » ;
  - quantité et unité, prix unitaire, montant, taxe, coût calculé ;
  - la ligne du nœud consulté est encadrée, pour distinguer ce qui lui appartient de ce qui appartient à l'acquisition partagée.
- **Dépenses :** sous-total, taxes, frais, total, non ventilé.
- **Documents.**

Plusieurs acquisitions d'un même élément restent des entrées distinctes ; leurs informations ne se mélangent pas.

## 7. Actualisation et profils (mandat §3.7, §3.9)

### 7.1 Actualisation

- **Signal :** `watchAnalysisSources()`, notifié par Drift à toute écriture sur les tables sources. Il couvre le renommage, le déplacement, le retrait, la suppression, les liens documentaires, les acquisitions, les rattachements, la reprise et la restauration.
- **Analyse affiché :** relecture immédiate. Une relecture en cours met la suivante en file ; il n'y a pas de relectures parallèles.
- **Analyse masqué :** l'état est seulement marqué périmé. La relecture a lieu à l'affichage suivant, ou à l'ouverture de l'historique, ce qui évite les relectures inutiles.
- **Restauration :** `resetAfterRestore` vide l'état et relit.

### 7.2 Profils

`InventoryApp` reconstruit `MaterialApp` avec une clé par profil. L'écran de navigation et le contrôleur d'Analyse sont donc recréés à chaque changement de profil : aucun état ne survit d'un profil à l'autre.

### 7.3 Limitation E2 rendue visible

La reprise n'a lieu qu'à l'ouverture du profil ou après une restauration (S-48). La consultation de la racine le dit : « Les achats faits depuis À acheter apparaissent ici à la prochaine ouverture du profil. »

## 8. États vides, incomplets et indisponibles (mandat §3.8)

| Situation | Rendu |
|---|---|
| Aucune acquisition, reprise faite, aucun document à traiter | « Aucune acquisition enregistrée dans ce profil. » Aucune donnée fictive, aucun parcours d'accueil |
| Reprise non aboutie (journal absent) | Bandeau d'avertissement avec « Relancer la reprise ». En cas d'échec, message ; l'arbre n'est jamais présenté comme exhaustif |
| Reprise partielle (événements sans bien) | Note dans la consultation de la racine |
| Erreur de lecture | Message d'erreur et « Réessayer ». Aucun arbre ni total affiché |
| Montants absents, incomplets, incertains, devises multiples | §5.2 et §5.3 |

## 9. Preuves

### 9.1 Tests ciblés (niveau « qualification technique »)

**`test/app/analysis/analysis_fixture.dart`** construit un patrimoine de référence couvrant :
- ancêtres sur deux niveaux ;
- bien sans acquisition masqué, emplacement entier masqué ;
- acquisition mixte avec bien retiré ;
- acquisition en USD ;
- élément rattaché sans montant ;
- hôte sans acquisition ;
- regroupement propre ;
- ancien prix repris avec quantité 2 (incertain) ;
- document associé ;
- document « À traiter ».

| Fichier | Tests | Couvre (mandat §3.10) |
|---|---|---|
| `test/app/analysis/analysis_tree_controller_test.dart` | 16 | <ul><li>Projection exacte (lignes et profondeurs) ; rôles ; identité commune (nom, icône, espace) ; biens et emplacements sans rôle absents ; réordonnancement Biens reflété ; aucune duplication, lecture sans écriture.</li><li>Coût propre et branche ; ancêtres et hôtes sans coût propre ; acquisition mixte (50 $ de la ligne historique hors branche, non ventilé 10 $) ; devises séparées.</li><li>Marqueurs `—`, `+`, `?`, `…` et sémantique ; formats exacts et arrondis ; doublon signalé dans les deux sens et compté une fois.</li><li>Vide réel, reprise non aboutie puis relancée, erreur de lecture.</li><li>Actualisation affichée : renommage, déplacement, suppression d'acquisition, association de document, retrait.</li><li>Actualisation masquée (périmé, aucune relecture, puis relecture) ; nouvel ancêtre ouvert ; restauration.</li><li>**Indépendance de deux profils.**</li></ul> |
| `test/app/analysis/analysis_space_test.dart` | 6 + 1 preuve visuelle | <ul><li>**Cinq destinations dans l'ordre**, et les quatre espaces existants atteignables.</li><li>Balayage Actions → Analyse → Biens.</li><li>Ni recherche, ni « Ajouter », ni création rapide, ni case à cocher ; « Historique » ouvre l'historique d'Analyse.</li><li>Arbre projeté : titres, valeurs `130 $`, `30 $?`, `720 $+?…` ; absents masqués.</li><li>Tap sur une feuille : coût propre exact, acquisitions (2), document. Tap sur l'acquisition mixte : consultation, « Lignes (2) », ligne du vase retiré lisible.</li><li>Pression moyenne sur la racine : consultation sans repli.</li><li>Aucune écriture.</li><li>Vide sans « 0,00 ».</li><li>Renommage dans Biens reflété à l'affichage d'Analyse.</li></ul> |

Résultats :
- contrôleur : 16/16 ;
- espace : 6/6, plus la preuve visuelle, réussie quand elle est demandée.

### 9.2 Non-régression et analyse

- **Tests ciblés de non-régression** du socle et de la navigation, avec le domaine E2 : 73/73.
  - Socle et navigation : `interaction_convergence_test`, `tree_path_convergence_test`, `to_buy_acquisition_swipe_test`.
  - Domaine E2 : `analysis_domain_test`, `analysis_engine_test`.
- **Suite complète `flutter test --concurrency=1`**, exécutée une fois à la clôture : **590 réussis, 5 ignorés, 0 échec**.
  - Les 5 ignorés : les 4 ignorés historiques, plus la preuve visuelle, qui n'est exécutée que sur demande.
  - L'échec intermittent S-32 ne s'est pas produit lors de cette exécution.
  - La suite comprend les tests ci-dessus.
- **Analyse statique** (`flutter analyze`) : aucun signalement dans les fichiers créés ou modifiés. Les 29 signalements restants sont antérieurs, dans des fichiers non touchés :
  - `tool/` ;
  - certains tests (S-31) ;
  - `prefer_initializing_formals` ;
  - `backup_payload.dart`.

### 9.3 Rendu (niveau « comportement observé », environnement de test)

Captures produites par le test « preuve visuelle », avec les vraies polices Roboto et Material Icons du SDK. Le rendu est celui du moteur Flutter de test, sur un écran logique de 720 × 1560 (1080 × 2340 à 1,5), pas sur l'appareil.

**Commande :**

```
FLUTTER_ROOT=<sdk> INVENTORY_VISUAL_PROOF=<dossier> flutter test test/app/analysis/analysis_space_test.dart
```

**Fichiers :** `_v5-dev-03/`.

| Capture | Constat |
|---|---|
| `analyse-arbre.png` | <ul><li>Cinquième destination sélectionnée ; titre « Inventory · Analyse » ; ni recherche ni bouton flottant.</li><li>Arbre : racine `720 $+?…`, « À traiter (1) », Maison › Salon (Lampe `130 $`, Tapis `30 $?`), Bureau › Ordinateur `1 200 USD+…`, Cuisine › Table `20 $`, Logiciels › Suite `540 $`.</li><li>Chaise, Vase, Garage et Pelle absents.</li><li>Surfaces chromatiques et guides identiques à ceux de Biens.</li><li>Arbre court centré au repos : comportement commun `TreeRestingAlign`.</li></ul> |
| `analyse-consultation-noeud.png` | Lampe : coût propre 130,00 $, note de coût, deux acquisitions dont la seconde « partagée · part de cet élément : 30,00 $ », document « facture-lampe.pdf » |
| `analyse-consultation-racine.png` | Totaux séparés : actifs 720,00 $ (incomplet, à vérifier) ; 1 200,00 USD ; lignes historiques 50,00 $ ; non ventilé 10,00 $ ; cumul ; sans date ; note S-48 |
| `analyse-acquisition-mixte.png` | Date, fournisseur, devise, provenance, état ; lignes « Vase · retiré » 50,00 $ et « Lampe » 30,00 $ (encadrée) ; total 90,00 $ ; non ventilé 10,00 $ (calculé) ; champs absents « Non renseigné » |

L'examen du rendu a conduit à une correction. Avant, la zone B affichait `—+…` pour une branche dont seul le CAD était inconnu, alors qu'un montant USD était connu. Elle affiche désormais le premier montant connu, et les marqueurs couvrent toutes les devises (§5.2).

### 9.4 Non fait

Non exigé par le mandat ou interdit :
- compilation Android, installation, observation sur l'appareil de référence ;
- qualification sur copie de la base réelle ;
- réception par le propriétaire.

## 10. Écarts, décisions d'interprétation et limitations

| N° | Sujet | Choix | Justification |
|---|---|---|---|
| D1 | Compactage : l'exemple de V5-REF-06-C1 §3.2 montre « Atelier › Armoire » compacté alors que l'armoire a des enfants | Règle commune ARB-16 appliquée : un nœud qui a du contenu visible reste seul ; seuls les ancêtres et regroupements à enfant unique sans contenu sont compactés ; la racine ne l'est jamais | Pas de seconde politique géométrique (`inventory-project.mdc` §3). L'exemple est illustratif. **Arbitrage du propriétaire possible** s'il souhaite la forme de l'exemple dans tous les espaces |
| D2 | Zone B : agrégat de branche sur toutes les lignes, y compris les feuilles et la racine | Conforme à l'exemple §3.2 | Le coût propre reste en consultation |
| D3 | Nom de la racine : l'exemple affiche « Analyse » | Nom stocké de la racine permanente (« Inventaire »), comme Stock, À acheter et Actions ; le titre d'application porte « · Analyse » | Identité commune des racines permanentes ; renommer relèverait d'une décision |
| D4 | Tap court sur une ligne | Effet immédiat, sans fenêtre de double ou triple tap | Aucune création en lecture : rien à distinguer |
| D5 | Signal d'actualisation sur `app_preferences` | Toute écriture de préférence marque Analyse comme périmé | Nécessaire pour le journal de reprise ; coût limité à une relecture si Analyse est affiché |

| Limitation transitoire | Condition de retrait |
|---|---|
| Achats faits depuis À acheter : visibles seulement à l'ouverture suivante du profil (S-48, affiché en consultation) | E4 : `acquireNeed` écrit l'achat |
| Valeur de zone B en devise étrangère réduite par `FittedBox` dans la colonne commune de 56 px (`1 200 USD+…` peu lisible) ; le montant exact est en consultation | Réserve S-53 : choix d'affichage à confirmer à la réception |
| Ouverture des documents par la visionneuse externe | E7 : lecteur interne |
| Aucune commande d'écriture : fiche, association, qualification, organisation | E4, E5 |
| Valeur d'origine d'un champ corrigé non affichée (état « corrigé » seul) | E4 : fiche d'acquisition |

## 11. Acquis préservés

- **Biens, Stock, À acheter, Actions :** parcours, gestes, menus, recherche et création inchangés.
  - Seule modification commune : `TreePathRow.value`, optionnel et absent ailleurs.
  - Suite complète et tests de convergence réussis.
- **Fiche Bien :** l'ouverture de document passe par la fonction mutualisée, avec le même comportement.
- **Domaine E2, schéma 26, données 11 :**
  - E2 inchangé, sauf les trois champs d'affichage du document et la lecture combinée ;
  - aucune migration, aucun format modifié.
- **Isolement des profils et restauration :** inchangés ; Analyse s'y inscrit (§7).
- **Non touchés :** référentiel universel, patrimoine expérimental, laboratoire, appareil et données réelles.

## 12. Réserves

| Réserve | État après E3 |
|---|---|
| S-40 | **Inchangée, bloquante pour l'installation** : rejeu de la migration et de la reprise sur une copie de la base réelle. Le rendu d'Analyse sur ces données reste à observer |
| S-14 | Inchangée (préalable d'installation) |
| S-48 | Inchangée ; limitation désormais **visible** dans Analyse |
| S-32 | Non reproduite pendant cette exécution de la suite ; non levée |
| **S-52** (nouvelle) | Compactage commun ARB-16 contre l'exemple « Atelier › Armoire » de V5-REF-06-C1 §3.2 (D1) ; nom de la racine (D3). Décision du propriétaire possible ; non bloquant |
| **S-53** (nouvelle) | Lisibilité de la zone B en devise étrangère ou avec plusieurs marqueurs dans la colonne de 56 px ; à juger sur l'appareil, à la réception |
| **S-54** (nouvelle) | Rendu d'Analyse observé seulement dans l'environnement de test (polices réelles, moteur de test). Aucune observation sur le Motorola de référence ; à faire avec l'installation conditionnée par S-40 |

## 13. Verdict

**E3 réalisée sous réserves techniques identifiées.**

- Analyse est la cinquième destination, en lecture. Elle est construite sur le socle arborescent commun, sans second moteur et sans commande d'écriture inopérante.
- La projection est fidèle aux positions, à l'ordre, aux ancêtres et aux hôtes de Biens.
- Les coûts propres et les agrégats sont distincts ; les devises sont séparées ; les états sont rendus perceptibles ; les acquisitions multiples, partagées et mixtes sont distinguées.
- L'actualisation se fait sans redémarrage, les profils sont isolés et les états vides ou en échec sont distingués.
- **Niveaux atteints :**
  - qualification technique : 22 tests ciblés, non-régression, suite complète, analyse ;
  - comportement observé dans l'environnement de test : 4 captures.
- **Non atteints :** qualification sur appareil et réception.
- Les réserves S-52 à S-54 ne bloquent pas E4.
- L'installation reste conditionnée par S-40 (migration et reprise rejouées sur une copie de la base réelle) et par S-14.
- Non commité.

**Dépendances restantes pour E4 :**
- fiche d'acquisition (saisie et correction) : elle peut réutiliser `AcquisitionConsultationBody` en lecture et les formats de `analysis_format.dart` ;
- transition « Analyse » depuis Biens ;
- qualification et association des documents depuis « À traiter » ;
- écriture de l'achat par `acquireNeed`, qui lèvera la limitation S-48 visible en consultation ;
- confirmation des conséquences d'une suppression (S-50).

Arrêt après livraison du rapport et des preuves. E4 n'est pas engagée.

## 14. Actualisations documentaires

- `docs/INDEX.md` §6.8 : ligne V5-DEV-03.
- `docs/rapport-v5/README.md` : entrée V5-DEV-03.
- `docs/Inventory-V5-Blueprint.md` §11 : ligne E3.
- `docs/rapport-v5/v5-suivi-consolidation.md` : S-48 et S-32 actualisées ; §7 avec S-52 à S-54.
- Référentiel fonctionnel, annexe A : ligne « Espace Analyse en lecture (V5-DEV-03) ». Aucune exigence normative modifiée : intervention d'implémentation.
- `docs/testing.md` : tests d'Analyse et preuve visuelle sur demande.

## 15. Fichiers

**Créés :**
- `lib/core/domain/analysis/analysis_view.dart` ;
- `lib/app/document_opening.dart` ;
- `lib/app/analysis/` : `analysis_tree_controller.dart`, `analysis_tree_screen.dart`, `acquisition_consultation.dart`, `analysis_history_screen.dart`, `analysis_format.dart` ;
- `test/app/analysis/` : `analysis_fixture.dart`, `analysis_tree_controller_test.dart`, `analysis_space_test.dart` ;
- `docs/rapport-v5/_v5-dev-03/` : 4 captures.

**Modifiés :**
- `lib/core/domain/analysis/analysis_records.dart` ;
- `lib/core/domain/inventory_engine.dart` (import) ;
- `lib/core/domain/inventory_engine_analysis.dart` ;
- `lib/app/main_navigation_screen.dart` ;
- `lib/app/tree/tree_path_row.dart` ;
- `lib/app/inventory_creation_screen.dart` ;
- `lib/app/app_strings.dart`.
