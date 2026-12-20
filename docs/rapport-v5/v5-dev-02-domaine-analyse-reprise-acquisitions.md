# V5-DEV-02 — Domaine métier d'Analyse, reprise des acquisitions et cohérence informationnelle

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-DEV-02 — étape **E2** de V5-REF-07 |
| **Date** | 19 décembre 2026 |
| **Base** | Copie de travail : `main` @ `57209d2` **plus** V5-DEV-01 non commité (schéma 26, données 11) |
| **Version technique** | `pubspec` `2.0.0+6196` inchangé ; schéma **26** et données de sauvegarde **11** inchangés ; aucun `versionCode` nouveau, aucune compilation Android, aucune installation |
| **Verdict** | **E2 réalisée sous réserves techniques identifiées** (§12) |

---

## 1. Besoin et périmètre

Établir les règles métier d'Analyse sur les fondations de V5-DEV-01 :
- appartenance et projection ;
- achats multiples, lignes et états des informations ;
- documents et qualification ;
- rattachements des éléments immatériels ;
- passage à l'historique et contrôles d'intégrité ;
- reprise des acquisitions existantes ;
- agrégations financières sans double comptage ;
- continuité S-12.

Le tout sans interface : le cinquième espace n'est pas exposé (E3), les parcours utilisateurs d'E4 ne sont pas modifiés, le moteur d'interprétation n'est pas intégré, rien n'est fait pour Windows au-delà de l'isolement des règles en Dart pur.

Références appliquées :
- V5-REF-06-C1 §3 (conception fonctionnelle) ;
- V5-REF-07 :
  - §3.2 à §3.4 (états et calculs) ;
  - §4 (invariants I1 à I11) ;
  - §5 (transitions) ;
  - §7.2 et §7.3 (reprise, portée du prix) ;
  - §11 (finances) ;
- rapport V5-DEV-01 ;
- suivi `v5-suivi-consolidation.md`.

## 2. État antérieur

À l'issue d'E1, les tables existaient (`documents`, `document_links`, `acquisitions`, `acquisition_lines`, `acquisition_field_states`, `nodes.host_node_id`, retrait `ended`), sans aucune règle ni écriture hors restauration :
- aucune reprise : les achats d'À acheter et les anciens champs d'achat des biens n'étaient représentés nulle part dans Analyse ;
- la suppression d'un besoin partiellement acquis effaçait ses `purchase_events` (S-12) ;
- la suppression pour erreur d'un bien sujet d'une ligne aurait échoué sur la contrainte RESTRICT (S-45) ;
- le retrait d'un bien hôte aurait laissé un rattachement vers un bien inactif ;
- la propagation d'environnement (ENV-03) aurait traité un nœud `analysis` comme une structure à recopier dans Biens, Stock et À acheter.

## 3. Réalisations

### 3.1 Règles pures — `lib/core/domain/analysis/` (Dart sans Flutter ni base)

| Fichier | Responsabilité |
|---|---|
| `decimal_amount.dart` | Décimal exact (`BigInt` × 10^-échelle) : somme, produit, comparaison, encodage entier à une échelle donnée **sans arrondi** (refus si la précision serait perdue ou si l'entier dépasse 64 bits) |
| `analysis_records.dart` | Modèle de lecture : origines, états de revue, états d'information, qualification, nœuds, achats, lignes, états, documents, liens ; `AnalysisSnapshot` (lu en une transaction) |
| `analysis_projection.dart` | Appartenance des biens, ancêtres structurels, hôtes, parent projeté, descendants ; biens qui sortiraient entre deux états (`goodsLeaving`) |
| `acquisition_aggregator.dart` | Coûts propres, agrégats de branche, dépenses active, historique, non affectée, cumulée, par période ; états « incomplet », « à vérifier », « calculé » ; devises séparées |
| `acquisition_reprise.dart` | Planification de la reprise : sources, paires indistinctes, portée du prix, dates invalides, sources déjà traitées |
| `analysis_integrity.dart` | Contrôle des invariants non portés par SQL (I4, I5, sujets de ligne, éléments terminés, doublons) |

### 3.2 Opérations du moteur — `lib/core/domain/inventory_engine_analysis.dart`

Fichier `part` de `inventory_engine.dart`, sous la forme d'une extension `InventoryAnalysisOperations`. Chaque opération est **une** transaction `_run` (I11) et réutilise la frontière d'écriture existante : `_run`, `_requireValidParent`, `_writeMove`, `_writeNode`, `_confirmBranch`, `_ensurePermanentRoot`, `_nextSiblingOrder`.

| Opération | Règle |
|---|---|
| `loadAnalysisSnapshot`, `loadAnalysisProjection`, `readRepriseJournal` | Lecture brute des lignes. Évite `_toNode`, qui ne connaît pas le motif `ended` |
| `runAcquisitionReprise` | §5 |
| `createAcquisition` | Devise `^[A-Z]{3}$` (normalisée en majuscules), date réelle, échelle commune = plus grande nécessaire (au moins 2, au plus 6), quantité > 0 d'échelle ≤ 6, unité seulement avec quantité, sujets actifs (bien simple ou contenant, élément d'Analyse) |
| `updateAcquisition` | Remplacement du contenu ; lignes conservées par identifiant (`existingLineId`). Une valeur modifiée issue d'une reprise, d'un document ou du moteur, ou marquée incertaine, devient `user_corrected` avec sa valeur d'origine, son état et son détail précédents ; une première correction n'est jamais écrasée. Une ligne conservée peut garder un sujet devenu historique |
| `deleteAcquisition` | Liens retirés, achat, lignes et états supprimés (CASCADE), documents conservés (I7) |
| `confirmDistinctAcquisition` | Résolution d'un doublon possible : `confirmed`, `duplicate_of_id` nul |
| `linkDocument` | Exactement une cible (bien, élément ou achat) ; association identique réutilisée |
| `unlinkDocument` | Retire le lien, jamais le document (I7) |
| `qualifyDocument` | Qualification indépendante des associations |
| `deleteDocument` | Suppression explicite : liens puis ligne ; le chemin est rendu pour effacement après validation |
| `createAnalysisGroup` | Regroupement de la structure propre, sous la racine d'Analyse par défaut |
| `createAnalysisItem` | Élément rattaché à un bien, placé dans un regroupement, ou mis dans « Services » |
| `hostAnalysisItem` | Rattachement à un bien actif uniquement |
| `moveAnalysisNode` | Déplacement par `_writeMove` ; un élément rattaché cesse de l'être |
| `endAnalysisItem` | Refus s'il a des enfants ; sinon `withdrawn` / `ended`, parent et hôte nuls, achats conservés |

### 3.3 Modifications du moteur existant — `inventory_engine.dart`

| Point | Changement |
|---|---|
| `_propagateStructure`, `_followCorrespondents` | Retour immédiat hors des `environmentSpaces` : Analyse n'est jamais propagée. Preuve par mutation : sans cette garde, le test crée 6 nœuds dans les autres espaces |
| `withdrawItem` | Éléments rattachés replacés dans « Services » dans la même transaction (I4, V5-REF-07 §5.3) |
| `deleteNodePermanently` | Dans la même transaction :<ul><li>besoin d'À acheter : reprise de ses événements avant la cascade (S-12) ;</li><li>rattachements replacés dans « Services » ;</li><li>liens documentaires du nœud traités comme en E1 ;</li><li>lignes visant le nœud supprimées ;</li><li>achats devenus sans ligne supprimés avec leurs liens, documents conservés.</li></ul> |
| `createNode` | Refuse toujours l'espace `analysis` (E1, inchangé) |
| `InventoryErrorCode` | `acquisitionNotFound`, `documentNotFound`, `invalidAcquisitionData`, `invalidAcquisitionSubject`, `invalidAnalysisHost`. Les `switch` de l'interface ont tous une branche par défaut |

### 3.4 Déclenchement de la reprise

- `ProfileSession.repriseAcquisitions()` est appelée à l'ouverture de chaque profil et après chaque restauration (`InventoryApp._onInventoryRestored`).
- Elle n'est pas bloquante : un échec ne change rien, est journalisé en debug et la reprise est retentée à l'ouverture suivante. C'est le même modèle que `reviseEnvironmentStructure`.

## 4. Règles implémentées

### 4.1 Appartenance et projection (V5-REF-06-C1 §3.1, §3.4 ; V5-REF-07 §3.4)

- **Membre :** bien actif (simple ou contenant) ayant une ligne dans un achat non proposé, **ou** associé directement à un document `purchase_proof`.
- **Hôte :** bien actif portant un élément actif. Il est affiché sans être membre ; un bien sans achat qui porte un service est un ancêtre, pas un membre.
- **Ancêtres :** chaîne Biens sous la racine permanente, sans coût propre.
- **Parent projeté :** parent Biens pour les biens ; l'hôte pour un élément rattaché ; le parent propre sinon ; la racine d'Analyse au sommet.
- Rien n'est stocké : renommage, déplacement, retrait ou changement de lien se reflètent au calcul suivant.

### 4.2 États des informations (V5-REF-07 §3.2 ; mandat §3.3)

| État | Représentation | Effet dans les agrégats |
|---|---|---|
| Établie | Valeur sans ligne d'état | Comptée |
| Calculée | Quantité × prix unitaire, ou somme des lignes faute de total | `computed` |
| Incertaine | État `uncertain` (ou `proposed`) | Comptée et signalée « à vérifier » (`uncertain`), jusqu'à la racine |
| Absente | `NULL` | **Jamais 0** : partie connue conservée et résultat `incomplete` ; rien de connu donne une valeur nulle |
| Corrigée | État `user_corrected`, valeur d'origine dans `detail` | Comptée comme établie |

### 4.3 Calculs (V5-REF-07 §3.4, §11 ; mandat §3.5)

- **Coût de ligne :** montant de ligne, sinon quantité × prix unitaire (exact, calculé), sinon absent ; taxe de ligne ajoutée si présente.
- **Total d'achat :**
  - total déclaré, sinon ;
  - sous-total + taxe + frais (calculé ; incomplet si taxe ou frais absents), sinon ;
  - somme des lignes (calculée), sinon ;
  - absent.
- **Non ventilé** = total déclaré − somme de toutes les lignes, quand les deux sont connus ; incomplet si une ligne est absente ; non applicable sans total déclaré. Il est affiché à l'achat et à la racine et **jamais réparti**.
- **Coût propre** d'un élément : ses lignes. **Agrégat de branche** : coût propre plus celui des descendants visibles. Chaque ligne a un seul sujet, donc un achat multi-éléments n'est jamais compté deux fois.
- **Classement des achats :**
  - **actif** : au moins une ligne sur un élément actif ;
  - **historique** : lignes seulement sur des biens retirés ou des éléments terminés ;
  - **non affecté** : aucune ligne attribuée.
- **Achat mixte :** compté une fois dans l'actif. Ses lignes actives, historiques, non attribuées et son non-ventilé sont distingués.
- **Dépense cumulée :** tous les achats comptés.
- **Par période :** bornes inclusives sur `acquired_on`, les achats sans date étant rendus à part.
- **Devises :** totaux séparés, CAD en tête, **aucune conversion** (I8).
- **Montants négatifs** (remboursements, remises) : conservés.
- **Valeur courante :** jamais lue (I2).
- **Exclusions :**
  - achats `proposed` ;
  - achat `to_review` dont le `duplicate_of_id` désigne un achat existant et non proposé : la paire est comptée une fois, sur l'achat désigné ;
  - si l'achat désigné disparaît (`SET NULL`), l'achat restant est compté.

### 4.4 Doublons possibles (mandat §3.4)

- Aucune fusion automatique.
- Une paire est signalée seulement si **rien ne distingue** les deux sources : montants égaux ou l'un absent, **et** dates égales ou l'une absente.
- Deux valeurs connues différentes signifient deux achats distincts, tous deux confirmés.
- La résolution passe par `confirmDistinctAcquisition` ou par la suppression explicite de l'un d'eux.

### 4.5 Rattachements et transitions (V5-REF-07 §5.3)

- **« Services » :** regroupement ordinaire d'Analyse, d'identifiant fixe `…000000000030`, créé au premier besoin. Il est renommable et n'est ni une racine ni un emplacement système.
- **Élément créé sans hôte ni parent :** placé dans « Services ».
- **Retrait d'un bien :** ses éléments rattachés sont replacés dans « Services », et ses achats passent dans l'historique par calcul.
- **Terminaison d'un élément :** l'élément passe dans l'historique et ses achats sont conservés. Les lecteurs existants des biens retirés l'ignorent, car ils filtrent l'espace.
- **Suppression pour erreur :** voir §3.3.

## 5. Reprise des acquisitions

| Source | Règle appliquée |
|---|---|
| Événement `acquire` vers Biens, bien existant (actif **ou retiré**) | Achat `to_buy` :<ul><li>`source_ref` = identifiant de l'événement ;</li><li>`acquired_on` = date locale de `created_at` ;</li><li>CAD, échelle 2, total nul ;</li><li>une ligne (bien, quantité entière, montant = prix payé ou nul).</li></ul> |
| Quantité > 1 avec prix payé (RT3, S-13) | Valeur conservée telle quelle ; état `uncertain` sur `line_amount`, motif `paid_price_scope_unknown` ; ni unitaire ni total supposé |
| Événement vers un bien disparu | Non repris ; compté (`events_without_good`) |
| Événement vers Stock ; événement `abandon` | Non repris ; les achats vers Stock sont comptés (`stock_events`), hors Analyse |
| Bien ayant au moins un ancien champ d'achat (actif ou retiré) | Achat `legacy_fields` :<ul><li>`source_ref` = bien ;</li><li>date si valide, sinon nulle avec état `uncertain` et valeur d'origine ;</li><li>`supplier` ← lieu ;</li><li>ligne de quantité nulle et montant = ancien prix ;</li><li>incertain si la quantité du bien dépasse 1.</li></ul> |
| Les deux sources pour un même bien, indistinctes (§4.4) | Achat `legacy_fields` en `to_review`, `duplicate_of_id` vers l'achat `to_buy`. Paire détectée aussi contre un achat `to_buy` repris plus tôt, dont l'événement a disparu |
| Documents | Aucun achat ; restent `unqualified` |

Propriétés :
- **Transactionnelle :** une transaction `_run` contient les achats, les lignes, les états et le journal. Un échec injecté (trigger SQLite) ne laisse ni achat, ni ligne, ni journal ; la reprise suivante est complète.
- **Idempotente :**
  - garantie par l'index unique `(origin, source_ref)` (I10) ;
  - le journal `analysis.reprise.v1` conserve la liste des sources traitées, le premier et le dernier compte rendu ;
  - un achat repris puis supprimé par l'utilisateur **n'est jamais recréé**.
- **Non destructive :** `purchase_events` et les anciens champs (`purchase_date`, `purchase_price_cents`, `purchase_place`, `financial_value_cents`) sont identiques avant et après (I9, test).
- **Traçable :** l'origine, la référence de source, la provenance des états et le compte rendu sont conservés.
- **Par profil :** chaque base a son journal et ses achats (test à deux bases).
- **Restauration :**
  - données 11 : achats et journal rétablis, rien n'est repris en double ni ressuscité ;
  - données 1 à 10 : pas de journal, donc reprise complète à l'ouverture suivante (test sur données 10).
- **Rien n'est reconstruit :** aucune date, aucun fournisseur, aucun prix, aucune qualification inventés.

## 6. Écarts à V5-REF-07, justifiés

| Disposition | Écart | Justification |
|---|---|---|
| §7.2 « Déclencheur : la préférence `analysis.reprise.v1` est absente » | La reprise est **incrémentale** : elle s'exécute à chaque ouverture et ne crée que les sources non encore traitées | Jusqu'à E4, `acquireNeed` n'écrit pas d'achat ; un déclenchement unique laisserait sans représentation tout achat postérieur. Le journal des sources traitées conserve les garanties de V5-REF-07 (une fois par source, aucune résurrection) |
| §5.3 « Acquisition depuis À acheter : `acquireNeed` plus un achat `to_buy` dans la même transaction » | Non réalisé : l'achat est créé à l'ouverture suivante ou à la suppression du besoin | Mandat §3.6 : ne pas modifier les parcours d'E4. L'opération nécessaire est en place (`_reprise(onlyNeedId:)`), prête à être appelée dans `acquireNeed` |
| §5.3 « Suppression pour erreur : documents conservés » | Les documents du nœud lui-même suivent encore la règle E1 : supprimés s'ils n'ont pas d'autre association. Les documents des achats supprimés sont, eux, conservés | La conservation complète (I7) et la confirmation listant les conséquences relèvent de la fiche (E4, S-10) |
| §3.4 « Total » (non détaillé) | Choix d'interprétation documenté au §4.3 : sous-total incomplet si taxe ou frais absents ; somme des lignes « calculée » faute de total | Ne jamais convertir un absent en 0 tout en restant lisible ; le non-ventilé n'est calculé que contre un total déclaré |
| « Services » « créé ou confirmé au besoin » | Regroupement ordinaire d'identifiant fixe, créé confirmé | Un élément y est replacé dès sa création : selon ENV-06, une branche qui reçoit un élément est confirmée |

## 7. Preuves

### 7.1 Tests ciblés (niveau « qualification technique »)

| Fichier | Tests | Couvre (mandat §3.8) |
|---|---|---|
| `test/core/domain/analysis/analysis_domain_test.dart` (nouveau) | 25 | Précision décimale ; multi-éléments ; achat mixte ; historique ; devises séparées ; absent, incertain, calculé ; taxe et sous-total ; remboursements ; doublon compté une fois ; proposé exclu ; périodes et achats sans date ; non affecté ; appartenance, ancêtres, hôtes ; sortie d'un bien ; planification (paires, distinction, portée du prix, date invalide, sources traitées, paire contre achat déjà repris) ; intégrité |
| `test/core/domain/analysis/analysis_engine_test.dart` (nouveau) | 18 | Reprise À acheter et anciens champs ; sources intactes ; idempotence ; bien retiré → historique ; paire puis résolution ; portée incertaine ; non-résurrection ; incrémental ; **atomicité et récupération** après échec injecté ; **indépendance des profils** ; **S-12** (achat survivant, puis échec injecté qui annule la suppression du besoin) ; achat manuel USD à 3 décimales, quantité 2,5 m, ligne non attribuée, non-ventilé 0 ; corrections tracées ; refus (devise, date, précision, quantité, sujet) ; rattachement, retrait et « Services » avec intégrité vide ; **hors propagation** (environnement constitué, preuve par mutation) ; terminaison ; suppression pour erreur ; documents (dissocier, qualifier, supprimer explicitement) |
| `test/core/backup/backup_data11_test.dart` (étendu) | +2 (10 au total) | Restauration de données 10 suivie de la reprise (sources identiques) ; restauration de données 11 : journal rétabli, ni reprise en double ni résurrection |
| `test/core/database/schema26_migration_test.dart` (adapté) | 17 | Le test d'E1 attendait que la contrainte RESTRICT fasse échouer `deleteNodePermanently` ; il prouve désormais la même contrainte par une suppression SQL directe. Le comportement du moteur est couvert par les tests d'Analyse (évolution approuvée V5-REF-07 §5.3 ; garantie inchangée) |

Résultats :
- 25/25 ;
- 18/18 ;
- 10/10 ;
- 17/17.

### 7.2 Suite de référence et analyse

- **Suite `flutter test --concurrency=1`** (exécutée une fois, avant l'adaptation du test de schéma 26) : 566 réussis, 4 ignorés, 2 échecs.
  - Test de schéma 26 : corrigé, 17/17 en exécution isolée.
  - `profiles_test` « base disparue » : échec de nettoyage `Directory.delete` errno 145 (S-32). Reproduit 1 fois sur 3 en exécution isolée ; même symptôme et même fréquence qu'avant E2 (2 sur 6 sur le code V5-DEV-01) ; non aggravé de façon démontrée.
  - La suite n'a pas été relancée après l'adaptation : le seul changement porte sur ce fichier de test, vérifié seul.
- **Analyse statique** (`lib/core/domain`, profils, `inventory_app.dart`, tests ajoutés ou modifiés) : aucune erreur ni avertissement. Deux informations, antérieures : `prefer_initializing_formals` sur le constructeur du moteur ; `depend_on_referenced_packages` dans `backup_data11_test.dart` (S-31).
- **Non fait, non exigé par le mandat :** compilation Android, installation, qualification sur appareil, qualification cumulative.

## 8. Acquis préservés

- **Biens, Stock, À acheter, Actions :** parcours inchangés. Les seules différences observables du moteur :
  - le retrait et la suppression pour erreur traitent en plus des rattachements et des lignes d'acquisition, inatteignables par l'interface hors restauration de données 11 ;
  - la suppression d'un besoin partiellement acquis crée en plus ses achats.
- **Propagation d'environnement (ENV-03, ENV-06) :** inchangée pour les trois espaces ; Analyse exclue.
- **Schéma 26 et données 11 :** inchangés. Le journal de reprise voyage avec les préférences ; la validation de sauvegarde accepte toute clé de préférence.
- **Fiche Bien et documents (E1) :** inchangés.
- **Sources de la reprise :** jamais modifiées (I9).
- Le patrimoine expérimental, le référentiel universel et les données de l'appareil n'ont pas été touchés.

## 9. Limitations transitoires

| Limitation | Condition de retrait |
|---|---|
| Un achat fait depuis À acheter après l'ouverture du profil n'est représenté qu'à l'ouverture suivante, ou à la suppression du besoin | E4 : `acquireNeed` écrit l'achat dans sa transaction |
| Un ancien champ d'achat modifié dans la fiche Bien après sa reprise n'est pas repris de nouveau (journal) : l'achat garde la valeur reprise | E4 : la fiche écrit sur l'acquisition |
| La suppression pour erreur d'un bien (parcours V4) retire désormais ses lignes et ses achats devenus sans ligne, sans message de confirmation dédié. L'information perdue se limite à ce que V4 perdait déjà (anciens champs du nœud) ; l'événement source reste dans `purchase_events` | E4 / E5 : confirmation listant les conséquences (V5-REF-07 §5.3) |
| Signal général d'achat probable en double (même document, ou même fournisseur, date, total et devise) non implémenté ; seule la paire de reprise est signalée | E6 |
| Les achats perdus avant V5 par la cascade S-12 ne sont pas récupérables | Aucune ; limite acquise |

## 10. Réserves

| Réserve | Avant E2 | Après E2 |
|---|---|---|
| S-10 | Partiellement levée | **Inchangée** : la conservation des documents du nœud supprimé reste à E4 ; les documents des achats supprimés sont conservés |
| S-12 | Ouverte | **Levée au niveau du moteur** : la suppression d'un besoin reprend d'abord ses événements, dans la même transaction. L'intégration dans `acquireNeed` reste en E4 |
| S-13 (RT3) | Ouverte | **Traitée comme prévu** : valeur conservée, état `uncertain`, agrégats « à vérifier ». L'ambiguïté métier demeure, sans incidence de calcul |
| S-45 | Ouverte | **Levée au niveau du moteur** : la suppression pour erreur libère les lignes et replace les rattachements. Le message dédié relève de l'interface (E4 / E5) |
| S-40 | Bloquante pour l'installation | **Élargie** : le rejeu sur une copie de la base réelle doit inclure la reprise (comptes rendus et contrôle d'intégrité) |
| **S-48** (nouvelle) | — | Reprise incrémentale au lieu d'unique (écart au §6) ; à confirmer ou retirer en E4 quand `acquireNeed` écrira l'achat |
| **S-49** (nouvelle) | — | Anciens champs modifiés après reprise, non repris (§9) — E4 |
| **S-50** (nouvelle) | — | Suppression pour erreur sans confirmation des conséquences sur les achats (§9) — E4 / E5 |
| **S-51** (nouvelle) | — | Signal général de doublon d'achat — E6 |
| S-32 | Ouverte | Inchangée (1 sur 3 en exécution isolée) |

Distinction demandée par le mandat :
- **Réserves touchant le développement :** aucune ne bloque E3. S-48 à S-51 orientent E4 à E6.
- **Réserves touchant seulement la qualification cumulative ou l'installation :** S-40 (rejeu sur copie réelle, reprise comprise), S-14, S-43, S-32.

## 11. Dépendances restantes pour E3

E3 (projection et lecture du cinquième espace) peut s'appuyer sur :
- `loadAnalysisProjection()` (appartenance, parent projeté, enfants, descendants) ;
- `AcquisitionAggregator` (coûts, agrégats, dépenses et leurs états) ;
- `checkAnalysisIntegrity` ;
- `InventoryAnalysisOperations.servicesGroupId`.

Reste à faire en E3 :
- le contrôleur de projection sur le socle arborescent (`IDN-03`) ;
- l'ordre d'affichage des enfants : la projection rend des identifiants non ordonnés, et l'ordre de fratrie Biens et Analyse est à appliquer ;
- un cache invalidé par `onStructureChanged` et par les écritures d'Analyse. Les opérations d'Analyse signalent `InventorySpace.analysis` quand elles déplacent des éléments vers « Services », mais pas à chaque création ou modification d'achat : E3 doit relire après ses propres écritures ;
- la présentation des états « incomplet », « à vérifier », « calculé » et des devises multiples.

## 12. Verdict

**E2 réalisée sous réserves techniques identifiées.**

- Domaine métier établi et prouvé par 45 tests ciblés et la suite de référence, avec l'échec intermittent S-32 connu.
- Reprise idempotente, atomique, non destructive, traçable, par profil, compatible avec les restaurations anciennes et récentes.
- Agrégations sans double comptage, sans conversion, sans absent lu comme 0.
- Aucune réserve ne bloque E3.
- L'installation reste conditionnée par S-40 (élargie à la reprise) et S-14.
- **Niveau atteint :** qualification technique (tests et analyse). Pas de qualification sur appareil ni de réception, exclues par le mandat.
- Non commité.

## 13. Actualisations documentaires

- `docs/INDEX.md` §6.8 : ligne V5-DEV-02.
- `docs/rapport-v5/README.md` : entrée V5-DEV-02.
- `docs/Inventory-V5-Blueprint.md` §11 : ligne E2.
- `docs/rapport-v5/v5-suivi-consolidation.md` : S-12, S-13, S-40, S-45 actualisées ; §6 avec S-48 à S-51.
- Référentiel fonctionnel, Annexe A : ligne « Domaine Analyse (V5-DEV-02) ». Aucune exigence normative modifiée : intervention d'implémentation.
- `docs/testing.md` : fichiers de test d'Analyse.
