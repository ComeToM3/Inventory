# V5-REF-05-C1 — Consolidation fonctionnelle d'Analyse et continuité des parcours documentaires

| | |
|---|---|
| **Mandat** | V5-REF-05-C1 |
| **Date** | 19 décembre 2026 |
| **Précédent** | [V5-REF-05](v5-ref-05-conception-fonctionnelle-cinquieme-espace.md), conservé sans modification comme trace de la conception initiale |
| **Nature** | Consolidation fonctionnelle, documentaire. Elle intègre les décisions du propriétaire exprimées dans le mandat. Le reste est **proposé** et signalé comme tel |
| **Hors périmètre respecté** | Aucune modification du produit, du modèle de données, du schéma ni de la sauvegarde. Aucune implémentation Android ou Windows. Aucune intégration du moteur V5, aucune expérimentation, patrimoine expérimental intact. C22, V5-02 et V5-03 non engagés. Aucun module de services. Travaux 4.1 non touchés. Aucun commit, push ni fusion |

**Convention.** Dans ce rapport, **[D]** marque une décision approuvée par le propriétaire (mandat V5-REF-05-C1). **[P]** marque une proposition à arbitrer. **[E]** marque une disposition déjà établie, issue du référentiel, du Blueprint ou du code.

---

## 0. Synthèse

- **Ce qu'est Analyse.** Analyse [D] est le cinquième espace d'Inventory. Elle a sa **propre arborescence** et accueille :
  - les **biens** qui ont des informations d'acquisition, avec la même identité que dans Biens ;
  - les **acquisitions immatérielles** (services, abonnements, licences), qui n'existent que dans Analyse.
- **Autonomie de l'arborescence.** Un bien a une position dans Biens et une position dans Analyse, indépendantes. Déplacer l'un ne déplace pas l'autre [D].
- **Ce qui est remplacé.** La « projection » d'Analyse sur la structure de Biens, prévue par le Blueprint et par V5-REF-05, est remplacée (§2).
- **Appartenance [D].** Un bien entre dans Analyse s'il a au moins une facture associée ou une fiche d'acquisition renseignée. La saisie manuelle suffit : ni document ni moteur V5 ne sont nécessaires.
- **Deux points d'entrée [D].**
  - **La réception documentaire** : partage Android depuis une autre application, ou importation. Le document est conservé avant tout classement.
  - **La transition depuis Biens** : un balayage ouvre la fiche d'acquisition du bien. Rien n'est écrit avant validation.
- **Forme du geste [P].** La forme recommandée est une commande supplémentaire dans le panneau de balayage existant. Elle respecte la règle commune selon laquelle un balayage seul n'exécute rien (A17).
- **Autonomie.** Tout fonctionne sans moteur V5 et sans autre appareil. Le moteur ne fait que proposer.
- **Exploitation [P].** Analyse additionne des **dépenses** : par acquisition, par élément, par regroupement, par période. Aucune n'est comptée deux fois. La valeur actuelle reste propre à Biens [D].
- **Arbitrages.** Trois des arbitrages A1 à A14 sont approuvés, quatre le sont en partie. Sept nouveaux arbitrages (A15 à A21) apparaissent. **Six arbitrages ouverts conditionnent la conception technique** (§13).

---

## 1. Références examinées

| Référence | Apport pour ce mandat |
|---|---|
| V5-REF-05 | Conception initiale : trois couches documentaires, acquisitions récurrentes, doublons, états de l'information, scénarios |
| Blueprint V5 | Analyse (§4, §7), acquisition documentaire (§5), parcours (§6.1), factures à plusieurs biens (§8.2), statuts (§11), principes computationnels (§12 bis) |
| Référentiel fonctionnel (copie de travail 4.1, non modifiée) | Balayages TAC-05, TAC-06, TAC-13, TAC-14 ; balayage d'espace TAC-15 ; ACT-03 « Créer une action » depuis Biens ; NAV-01, NAV-02 ; DON-02, DON-05, DON-06 ; FIC-01 ; BIE-06 ; LIN-02 ; ENV-03, ENV-04, ENV-06 ; INV-05 ; ACH-03 |
| Documents directeurs | Philosophie (liberté, progressivité) ; UX (socle commun, parcours complémentaires, stabilité) ; environnement distribué (§5-10) |
| V5-REF-01 à V5-REF-04-C1 | Asynchronisme, fidélité, incertitudes communiquées, intervention humaine sélective ; nature des erreurs résiduelles |
| Code | Documents d'un bien : une copie par bien, effacée à la suppression définitive. Données d'achat héritées non exposées. Journal d'acquisition d'À acheter. **Manifeste Android : aucune réception par partage déclarée** (seulement `MAIN` et `PROCESS_TEXT`). Constat de niveau « implémentation présente » |

---

## 2. Décisions intégrées et dispositions remplacées

### 2.1 Décisions approuvées

| N° | Décision [D] |
|---|---|
| D1 | Le cinquième espace s'appelle **Analyse** |
| D2 | Analyse a une arborescence entièrement indépendante de celle de Biens |
| D3 | Un bien représenté dans les deux espaces a une identité commune ; il n'est pas dupliqué |
| D4 | Sa position dans Analyse est indépendante de sa position dans Biens. Un déplacement dans un espace n'en provoque aucun dans l'autre |
| D5 | Analyse a ses propres regroupements, emplacements et relations arborescentes |
| D6 | Les acquisitions immatérielles peuvent n'exister que dans Analyse |
| D7 | Conditions d'appartenance (tableau du §4.1). La saisie manuelle est un parcours à part entière, indépendant du document et du moteur V5 |
| D8 | « Services » est un emplacement ordinaire, proposé au besoin, ni obligatoire ni créé à l'initialisation. Les acquisitions ultérieures respectent l'organisation de l'utilisateur |
| D9 | La réception de documents depuis les applications externes est une capacité d'Inventory. Sous Android, Inventory doit apparaître parmi les destinataires du partage natif. Une facture peut être transmise sans ouvrir Inventory au préalable, sans créer de bien et sans choisir d'emplacement |
| D10 | Le document est conservé indépendamment de son interprétation, de son classement et de la disponibilité d'un autre appareil. L'utilisateur peut reprendre ses activités sans remplir de fiche |
| D11 | Deux points d'entrée principaux : la réception documentaire, et la transition depuis Biens par balayage. Celle-ci ouvre la fiche d'acquisition du bien ; elle ne déplace rien, ne duplique rien et ne crée rien avant validation. L'annulation ne modifie rien. Un bien déjà présent ouvre sa fiche existante |
| D12 | La valeur actuelle des biens reste propre à Biens |
| D13 | Aucune suppression implicite ne résulte d'une opération structurelle |
| D14 | Les parcours manuels et assistés produisent des informations soumises aux mêmes règles. Analyse ne dépend pas du moteur V5 |
| D15 | La conception doit permettre une intégration Android après validation du propriétaire et clôture de 4.1 (énoncé dès V5-REF-05) |

### 2.2 Dispositions remplacées

| Disposition | Source | Remplacée par | Justification |
|---|---|---|---|
| Analyse, « projection arborescente respectant l'emplacement et la hiérarchie d'origine » | Blueprint §1, §7.1, §11 (« Projection Analyse à l'emplacement d'origine : Validé ») | Arborescence propre (D2 à D5) | Décision du propriétaire. Une projection ne peut accueillir ni les éléments immatériels ni une organisation propre à l'analyse |
| « Le bien apparaît automatiquement dans Analyse, à son emplacement d'origine, avec ses ancêtres » | Blueprint §6.1, étape 6 | Entrée à une position propre à Analyse (§4.3, A15) | D4 |
| « Apparaît dans Analyse selon sa hiérarchie matérielle » | Blueprint §8.2 | Position choisie dans Analyse | D4 |
| « Apparaît dans Analyse au même emplacement » | Blueprint §13 | « Représenté dans Analyse sans duplication » | D3, D4 |
| Mesure « valeur actuelle » parmi les mesures possibles d'Analyse | Blueprint §7.2 | Exclue | D12 |
| Partage Android et importation multiple comme « pistes à étudier » | Blueprint §5.1 | Capacités retenues (D9) ; modalités à concevoir | D9 |
| Espace « hybride » : biens projetés, structure de Biens utile reprise | V5-REF-05 §0, §3.1, §4.1, §11 | Arborescence indépendante | D2 |
| Biens « déplaçables depuis Biens seulement », comme en Actions | V5-REF-05 §3.3, §9 | Biens déplaçables dans Analyse, sans effet dans Biens | D4 |
| Nom recommandé « Acquisitions » | V5-REF-05 A2 | « Analyse » | D1 |
| Scénarios S1 (« sous ses ancêtres ») et S4 (« ordinateur projeté ») | V5-REF-05 §15 | Scénarios du §12 | D2, D4 |

V5-REF-05 n'est pas réécrit. Ses autres dispositions (trois couches, récurrences, doublons, états de l'information, limites) sont **reprises et consolidées** ici.

---

## 3. Conception consolidée d'Analyse

### 3.1 Nature et finalité

Analyse conserve et rend exploitable la connaissance des **acquisitions** : ce qui a été acquis, matériel ou non, quand, auprès de qui, à quel coût, et sur la foi de quels documents. Elle répond à la responsabilité que lui donne le Blueprint, « consulter et exploiter les connaissances accumulées » (§4).

Elle se distingue des autres espaces :

| Espace | Mémoire de… |
|---|---|
| Biens | ce que l'on possède, où, et ce que cela vaut aujourd'hui |
| Stock | ce dont on dispose en ressources consommables |
| À acheter | ce dont on a besoin |
| Actions | ce que l'on veut faire |
| **Analyse** | **ce que l'on a acquis et ce que cela a coûté**, justificatifs compris |

Limites inchangées depuis V5-REF-05 §2.4 :
- ni comptabilité, ni gestion budgétaire ;
- ni gestion administrative ou contractuelle ;
- ni module de services, ni mode entreprise.

### 3.2 Ce que contient l'arborescence d'Analyse

| Élément | Identité | Existe aussi dans |
|---|---|---|
| **Racine d'Analyse** | Permanente, comme les racines des autres espaces (DON-02) [P] | — |
| **Regroupement** (emplacement d'Analyse : « Services », « Logiciels », « Atelier ») | Propre à Analyse | — |
| **Bien** | **Commune** avec Biens (nom, photo, valorisation, documents de bien) | Biens |
| **Élément immatériel** (service, abonnement, licence, autre) | Propre à Analyse | — |

Chaque bien et chaque élément immatériel porte **ses acquisitions** : date, fournisseur, montants, lignes, documents. Les acquisitions sont des informations rattachées à l'élément, pas des lignes de l'arborescence [P].

### 3.3 Identité, informations d'acquisition, positions

Pour un bien, trois choses distinctes :

| Notion | Où elle vit | Effet d'une modification |
|---|---|---|
| **Identité commune** (nom, photo, valorisation, objectif, documents de bien) | Une seule fois | Visible dans les deux espaces. Renommer dans Analyse renomme le bien. LIN-02 s'applique à l'identité |
| **Informations d'acquisition** | Propres à Analyse | Aucun effet dans Biens. La fiche Bien est inchangée (FIC-01 §3) |
| **Position dans Biens** | Arborescence de Biens | Aucun effet dans Analyse |
| **Position dans Analyse** | Arborescence d'Analyse | Aucun effet dans Biens |

Conséquences :
- Les enfants d'un bien dans Biens ne le suivent pas dans Analyse, et inversement. Un abonnement placé sous l'ordinateur dans Analyse n'apparaît pas sous l'ordinateur dans Biens.
- La valorisation du bien n'est pas agrégée dans Analyse (D12). Elle reste consultable dans Biens.

---

## 4. Appartenance à Analyse

### 4.1 Règles approuvées

| Situation | Biens | Analyse |
|---|---|---|
| Bien sans facture ni fiche d'acquisition renseignée | Oui | Non |
| Bien avec facture associée | Oui | Oui |
| Bien avec fiche d'acquisition renseignée manuellement | Oui | Oui |
| Service ou acquisition immatérielle documentée | Non | Oui |
| Service ou acquisition immatérielle renseignée manuellement | Non | Oui |

### 4.2 Entrée, maintien, sortie

| Phase | Bien | Élément immatériel |
|---|---|---|
| **Entrée** | À la **validation** d'une première acquisition : document associé comme justificatif, ou au moins une information d'acquisition renseignée (date, fournisseur ou montant [P]). Jamais au geste, jamais à l'ouverture d'une fiche | À sa création dans Analyse : création rapide, fiche, réception ou proposition validée. Un nom suffit (progressivité) [P] |
| **Maintien** | Tant qu'il a au moins une acquisition ou un justificatif d'acquisition. Les déplacements, renommages, objectifs et la valorisation dans Biens n'ont aucun effet | Tant qu'il n'est pas supprimé |
| **Sortie** | Seulement par la suppression **explicite** de toutes ses informations d'acquisition. Une confirmation annonce la sortie. Le bien est intact dans Biens (A18) | Suppression explicite (balayage, TAC-14). Les documents sont conservés sauf choix contraire (A6) |

### 4.3 Position d'entrée

À l'entrée d'un bien, la fiche d'acquisition propose une **position dans Analyse** par le sélecteur existant. La présélection suit ENV-04 : dernière position utilisée dans Analyse, sinon la racine [P].

Les ancêtres de Biens ne sont **jamais** recopiés automatiquement dans Analyse. Ce serait une duplication de structure contraire à D2 (A15).

### 4.4 Situations limites

| Situation | Proposition |
|---|---|
| Suppression de la seule facture d'un bien sans autre information d'acquisition | Confirmation explicite annonçant la sortie d'Analyse. Le document peut être conservé dans « À traiter » (A6, A18) |
| Suppression des informations d'acquisition saisies, alors qu'une facture reste associée | Le bien reste dans Analyse : la facture suffit |
| Bien sortant d'Analyse alors qu'il y porte des enfants (abonnement sous l'ordinateur) | Refus avec message (MSG-01), comme pour la suppression d'un nœud non vide. L'utilisateur déplace d'abord les enfants (A18) |
| Bien retiré dans Biens (vente, don, perte, bris) | Il reste dans Analyse : la dépense a eu lieu. Il y garde sa position et ses enfants, avec la mention « retiré » (A6) |
| Suppression définitive dans Biens d'un bien qui a des acquisitions | Avertissement détaillé. Les acquisitions du bien sont supprimées. Ses justificatifs sont conservés dans « À traiter », jamais effacés implicitement (A6, D13) |
| Documents existants des biens (BIE-06, bouton « Reçus ») et données d'achat héritées (INV-05, `purchase_events`) | Ils ne font **pas** entrer un bien d'office. La fiche d'acquisition les propose (A16) |

---

## 5. Organisation progressive et indépendante

| Capacité | Mécanisme réutilisé |
|---|---|
| Créer un regroupement ou un élément immatériel | Triple clic pour un élément frère, `+` pour la fiche (TAC-11, TAC-04, IDN-04) |
| Renommer | Balayage, commande Renommer (TAC-05). Pour un bien, c'est l'identité commune qui est renommée |
| Déplacer | Appui long puis déplacement (TAC-03), pour **tous** les éléments d'Analyse, biens compris, sans effet dans Biens (D4). Contrairement à Actions (ACT-05), Analyse permet le déplacement |
| Supprimer | Balayage (TAC-14). Pour un bien, la suppression n'est pas proposée dans Analyse : elle supprimerait une identité commune ; la sortie passe par §4.2 [P] |
| Consulter | Appui court, fiche (TAC-01) ; sous-ligne en appui moyen (TAC-02) |

**Emplacement « Services » [D]/[P].** Il est créé au besoin, à la première acquisition immatérielle qui n'a pas de rattachement pertinent. C'est un emplacement ordinaire, que l'utilisateur peut conserver, renommer, déplacer ou supprimer [D]. Il est proposé non confirmé (italique, ENV-06) et n'est pas recréé silencieusement après suppression [P] (A4).

**Respect de l'organisation [D].** Une acquisition ultérieure retrouve l'élément concerné **par identité**, où que l'utilisateur l'ait placé (ENV-03). Aucune réorganisation n'est automatique.

**Imbrication [P].**
- Tout élément d'Analyse peut contenir des enfants : regroupement, bien ou élément immatériel. Un abonnement peut se placer sous l'ordinateur, un objectif sous l'appareil photo.
- La règle de Biens qui interdit un bien simple sous la racine (BIE-08) n'est pas transposée (A19).

---

## 6. Points d'entrée et parcours documentaires

### 6.1 Transition depuis Biens [D], forme du geste [P]

**Forme recommandée.** Une **cinquième commande « Analyse »** dans le panneau de balayage vers la gauche des biens (TAC-06). Elle s'ajoute à Vendre, Donner, Réparer et Créer une action, avec l'icône de la destination Analyse. C'est la convention déjà employée dans À acheter, où le balayage montre les icônes de destination.

**Comportement :**
1. Le balayage révèle le panneau. Le toucher de la commande ouvre la **fiche d'acquisition** du bien, par-dessus Biens. Le précédent est « Créer une action » (ACT-03), qui ouvre une fiche préassociée sans rien écrire.
2. La fiche comporte :
   - l'identité du bien en lecture : nom et chemin dans Biens ;
   - la position dans Analyse (§4.3) ;
   - les informations d'acquisition, toutes facultatives ;
   - les documents : importer, choisir dans « À traiter », ou associer un document existant du bien (A16).
3. **Valider** enregistre en une seule transaction l'acquisition, l'entrée dans Analyse et la position (FIC-01). Une validation sans information ni document n'écrit rien : le bien n'entre pas.
4. **Annuler** ne modifie rien.
5. **Bien déjà présent dans Analyse** : la commande ouvre sa fiche existante, avec ses acquisitions et un ajout possible, sans doublon. La commande est signalée comme « courante », par la mise en évidence existante des slots (TAC-13).
6. **Après validation**, l'utilisateur reste dans Biens, à sa position de lecture (NAV-02). Aucun indicateur n'est ajouté aux lignes de Biens [P].

**Alternative écartée.** Un balayage qui ouvrirait la fiche par le geste seul contredirait la règle commune selon laquelle le balayage n'exécute rien (TAC-05 §3, TAC-13). Il exigerait une seconde grammaire gestuelle (A17).

### 6.2 Réception depuis une application externe [D]

**Parcours d'un document unique :**
1. Dans une application externe (courriel, navigateur, gestionnaire de fichiers, application marchande), l'utilisateur partage une facture. Inventory figure parmi les destinataires.
2. Inventory s'ouvre sur un **écran de réception léger** [P]. Le document est copié dans le stockage privé.
3. « Conservé » n'est affiché qu'une fois la copie effectivement terminée.
4. Deux choix sont proposés, sans obligation :
   - **Associer** à un élément existant : recherche dans Analyse ou dans Biens, ou nouvelle acquisition ;
   - **Plus tard** : le document reste dans « À traiter » d'Analyse.
5. L'utilisateur revient à l'application d'origine. Il n'a créé aucun bien, choisi aucun emplacement ni rempli aucune fiche.
6. Si une saisie était en cours dans Inventory, elle est préservée (NAV-02).

**Plusieurs documents.**
- Tous sont conservés et listés.
- Chacun rejoint « À traiter » ou est associé. Le choix est fait pour l'ensemble ou document par document.
- Par défaut, chaque document est indépendant. L'utilisateur peut ensuite en réunir plusieurs dans une même acquisition (facture et bon de livraison) [P].

**Réceptions successives dans la journée.**
- Chaque réception s'ajoute à « À traiter ».
- Aucune notification n'est émise par document reçu : l'utilisateur vient de le partager lui-même.
- Le nombre de documents en attente est visible en tête d'Analyse [P].

**Réception sans moteur V5 ni ordinateur.**
- Le parcours est identique : conservation locale sur le téléphone, puis « À traiter ».
- Le document reste éligible à une interprétation ultérieure si un moteur devient disponible, sans que ce soit une obligation (D10).

### 6.3 Importation depuis Inventory

- **Où importer :**
  - dans « À traiter » ou par le `+` d'Analyse (« Importer des documents ») ;
  - depuis une fiche d'acquisition ;
  - depuis la fiche d'un élément immatériel.
- **Sélection** par le sélecteur de fichiers natif, avec sélection multiple [P].
- **Limites** : les mêmes que BIE-06 (formats PDF, JPEG, PNG, WebP ; 15 Mo par document) jusqu'à décision contraire.

### 6.4 Possibilités et limites du partage natif Android (constat, sans implémentation)

| Aspect | Constat |
|---|---|
| Apparition dans la feuille de partage | Elle exige la déclaration de filtres pour `ACTION_SEND` et `ACTION_SEND_MULTIPLE`, avec les types PDF et image. **Absente aujourd'hui.** L'ordre d'apparition dépend du système et des habitudes de l'utilisateur |
| Ouverture | Le partage lance une activité d'Inventory, éventuellement à froid. Une réception entièrement invisible n'est pas le comportement natif ; un écran de réception minimal est le comportement attendu (A21) |
| Accès au fichier | Le fichier arrive par une référence `content://` avec une permission de lecture **temporaire**. Il doit être copié immédiatement, avant toute confirmation |
| Type déclaré | Il est parfois imprécis (`application/octet-stream`). La nature réelle du fichier doit être vérifiée. Un fichier refusé l'est avec explication et sans conservation partielle |
| Sources sans fichier | Certaines applications partagent un lien ou du texte (facture en ligne, corps de courriel). Ce n'est pas un document : hors périmètre initial |
| Restrictions de la source | Certaines applications interdisent le partage ou la capture. Tous les justificatifs ne seront pas transmissibles |
| Interruption | Le processus peut être interrompu : la copie doit être atomique (copie temporaire puis validation, comme les documents de bien). Si le stockage est plein, une erreur explicite est affichée, sans faux succès |
| « Ouvrir avec » (`ACTION_VIEW`) | Inventory pourrait aussi être proposé à l'ouverture d'un PDF. Ce n'est pas recommandé : Inventory deviendrait un lecteur PDF généraliste (A21) |
| Raccourcis de partage direct vers un élément | Possibles plus tard ; non nécessaires |

### 6.5 Continuité sous Windows

- **Même résultat fonctionnel** : document conservé, « À traiter », association libre.
- **Moyens propres au système**, sans reproduction des mécanismes Android : glisser-déposer, sélecteur de fichiers, partage Windows, éventuellement un dossier surveillé.
- **Aucune dépendance** d'un appareil envers l'autre.

---

## 7. Continuité des documents et des acquisitions

| Disposition (V5-REF-05) | Consolidation | Effet de l'indépendance arborescente |
|---|---|---|
| **Trois couches** : document source, informations, éléments | Maintenue [P] | Les documents et les informations sont rattachés à des **identités**, jamais à des positions. Une réorganisation ne touche ni les uns ni les autres (D13) |
| **Un document, plusieurs acquisitions ou éléments** | Principe établi pour les biens (Blueprint §8.2, validé) et étendu aux éléments immatériels, qui peuvent être « documentés » (D7). Le modèle de stockage reste à concevoir (A5) | Un même document peut concerner des éléments situés dans des branches différentes d'Analyse, ou un élément d'Analyse et un bien de Biens. Il reste unique |
| **Conservation des originaux** | Copie fidèle, indépendante de l'interprétation et du classement (D10) | — |
| **Acquisitions récurrentes** | Un élément durable, des acquisitions successives ; enrichir ou créer selon V5-REF-05 §6.2 [P] | Recherche par identité, quelle que soit la position (D8) |
| **Doublons** | Fichier identique signalé ; même facture sous une autre forme signalée ; jamais de fusion automatique [P] (A11) | — |
| **Correction des associations** | Dissocier puis réassocier une ligne, sans perte du document ni des informations | Une correction n'est pas un déplacement |
| **Retrait, dissociation, suppression** | Quatre opérations distinctes : supprimer un document, dissocier, supprimer une acquisition, supprimer un élément. Aucune ne découle implicitement d'une autre | Déplacer, réorganiser ou supprimer un regroupement vide ne supprime jamais un document (D13). Un regroupement non vide ne peut pas être supprimé (règle existante) |
| **Consultation du source** | Toujours possible ; consultation interne recommandée (§9.3, A8) | — |

**Zone « À traiter » [P].** Elle réunit en tête d'Analyse, visible seulement si elle n'est pas vide (modèle DON-05) :
- les documents reçus non associés ;
- les propositions prêtes ou en cours.

Chaque entrée indique son état : non interprété, en traitement, proposition prête, échec. Une zone unique est préférée à deux groupes, par sobriété.

---

## 8. Parcours manuels et assistés

| Parcours | Déroulement | Règles communes |
|---|---|---|
| **Création manuelle d'une acquisition** | Depuis la fiche d'un élément d'Analyse : « Ajouter une acquisition ». Champs facultatifs, documents facultatifs | Même fiche, mêmes champs et mêmes validations, quelle que soit la provenance (D14) |
| **Enrichissement d'un bien existant** | Transition depuis Biens (§6.1) ou fiche du bien dans Analyse | Identité commune ; fiche Bien inchangée |
| **Création d'une acquisition immatérielle** | Triple clic dans Analyse (nom seul), ou `+` et fiche ; ou depuis une ligne de facture | Rangée où l'utilisateur la crée ; « Services » proposé seulement sans rattachement pertinent |
| **Facture reçue sans interprétation** | « À traiter », puis association manuelle quand l'utilisateur le décide | Aucune information inventée |
| **Proposition V5** | En traitement, prête (notification), consultée, validée entièrement ou en partie, ou écartée (V5-REF-05 §8.1) | Asynchronisme ; proposition conservée jusqu'à consultation ; usage libre pendant le traitement (Blueprint §12 bis.7) |
| **Validation complète ou partielle** | Ligne par ligne. Seules les lignes validées deviennent des données | Intervention demandée seulement pour ce qui manque et qui est nécessaire (§12 bis.8) |
| **Correction** | Toute valeur proposée est modifiable avant validation. La valeur corrigée prend l'état « corrigée par l'utilisateur » et prime sur toute réinterprétation | Cinq états : établie, calculée, incertaine, absente, corrigée (V5-REF-05 §8.2) |
| **Consultation pendant la validation** | Aperçu du document, avec le passage concerné quand il est connu, sans quitter la saisie | Fidélité ; incertitudes et conflits toujours communiqués |

**Équivalence des provenances.** Une acquisition saisie à la main et une acquisition validée depuis une proposition sont les mêmes données. Seule la provenance de chaque information diffère, et elle reste consultable.

---

## 9. Exploitation des informations [P]

### 9.1 Notions distinctes

| Notion | Définition proposée |
|---|---|
| **Coût d'une acquisition** | Total payé de cette acquisition, tel que documenté ou saisi |
| **Coût attribué à un élément** | Somme des montants des **lignes** associées à cet élément, sur toutes ses acquisitions |
| **Dépenses cumulées** | Somme des acquisitions distinctes, chacune comptée une fois |
| **Dépenses d'un regroupement** | Agrégation de sous-arbre **dans l'arborescence d'Analyse** (indépendante de Biens) : lignes associées aux éléments du sous-arbre |
| **Par période** | Filtre sur la date d'acquisition, appliqué aux mesures ci-dessus |
| **Taxes et frais documentés** | Montants de l'acquisition. Ils ne sont ventilés sur les lignes que si le document les ventile |
| **Valeur actuelle** | Propre à Biens (D12) ; ni affichée en mesure ni agrégée dans Analyse |

### 9.2 Règles contre la double comptabilisation

1. Le total d'un document ou d'une acquisition est compté **une seule fois** dans les dépenses cumulées, quel que soit le nombre d'éléments associés.
2. Le coût d'un élément ne se calcule qu'à partir des montants de **ses lignes**, jamais à partir du total de la facture.
3. Les taxes et frais non ventilés figurent dans les dépenses cumulées et par période. Dans l'agrégation d'un regroupement, ils sont montrés **à part** (« frais non ventilés »), pas répartis (A20).
4. Plusieurs acquisitions successives d'un même élément s'additionnent. Un second document d'une **même** acquisition (facture et bon de livraison) ne crée pas de seconde dépense.
5. Un montant absent n'est jamais compté comme 0 $. Un total qui l'omet est signalé « incomplet » avec le nombre d'acquisitions sans montant.
6. Une acquisition faite depuis À acheter et la facture qui la documente sont **une seule** acquisition, si l'utilisateur les associe.

### 9.3 Présentation

- **Mesure de la zone B** choisie parmi : coût total payé, coût hors taxes, taxes.
- **Agrégation** par branche, selon le socle existant.
- **Filtres et extractions** selon le Blueprint §7.3 (période, fournisseur, présence de justificatif), sans graphiques obligatoires.
- **Exclusions** : budget, prévisions, catégories comptables, échéancier.
- **Devise.** Une seule devise est présumée ; les factures en devise étrangère sont une limite à arbitrer (A20).

---

## 10. Continuité ergonomique

| Aspect | Proposition |
|---|---|
| **Arborescence indépendante** | Socle commun : géométrie, session, compactage, compteurs, identité au déploiement. Un contrôleur métier propre à Analyse (source de données distincte), **aucun second moteur** (IDN-03) |
| **Interactions** | Grammaire existante complète (§5), déplacement compris |
| **Fiches** | Fiche d'élément immatériel et fiche d'acquisition dans la grammaire des fiches (FIC-01). La fiche d'un bien dans Analyse montre son identité en lecture et ses acquisitions ; l'identité se modifie dans Biens [P] |
| **Densité** | Une ligne par élément. Zone B : dépense. Sous-ligne : dernière acquisition (date, fournisseur), icône document, mention « retiré » si c'est le cas |
| **Consultation documentaire** | Consultation **interne** en lecture, depuis toute fiche et toute sous-ligne, pas seulement en validation. « Ouvrir avec une autre application » reste disponible en complément. Lecture des PDF par la capacité native d'Android (`PdfRenderer`), sans dépendance nouvelle (A8) |
| **Documents en attente, propositions** | Zone « À traiter » (§7) |
| **Cinquième destination** | Barre de navigation à cinq destinations (le composant natif en admet jusqu'à cinq). Le balayage d'espace parcourt les cinq. Position recommandée : à droite, après Actions (A10) |
| **Notification d'un résultat** | Notification Android sur un canal **distinct** des rappels. Elle mène à « À traiter ». La cloche des rappels n'est pas utilisée (RAP-04) (A10) |

**Intérêt d'une consultation interne, hors validation :**
- elle préserve le contexte (NAV-02) ;
- elle ne dépend pas de la présence d'un lecteur PDF sur l'appareil ;
- elle s'aligne avec Windows.

Elle remplace la disposition « pas de lecteur interne » de BIE-06 pour Analyse, et peut-être pour Biens. Cette décision revient au propriétaire.

---

## 11. Mécanismes réutilisables et besoins nouveaux

### 11.1 Réutilisables

| Mécanisme | Réf. | Usage |
|---|---|---|
| Socle arborescent, gestes, session | IDN-03, TAC-* | Arborescence d'Analyse |
| Panneau de balayage, slot mis en évidence | TAC-06, TAC-13 | Commande « Analyse » depuis Biens |
| Fiche préassociée sans écriture avant validation | ACT-03, FIC-01 | Fiche d'acquisition depuis Biens |
| Icônes de destination dans le panneau | TAC-06 §4 | Commande « Analyse » |
| Déplacement par appui long | TAC-03 | Organisation d'Analyse |
| Racine permanente | DON-02 | Racine d'Analyse |
| Groupe visible s'il n'est pas vide | DON-05 | « À traiter » |
| Élément non confirmé (italique) | ENV-06 | « Services » |
| Identité plutôt que position ; présélection | ENV-03, ENV-04 | Récurrences ; position d'entrée |
| Fiche non consultée | DON-06 | Éléments créés par validation |
| Stockage fidèle, transactionnel, avec copies temporaires | BIE-06 | Réception et importation |
| Prix payé distinct de la valeur ; journal d'acquisition | ACH-03, `purchase_events` | Dépenses ; reprise proposée |
| Données d'achat héritées | INV-05 | Reprise proposée |
| Conservation du contexte | NAV-02 | Retour après réception et après fiche |
| Bulle d'information | MSG-01 | Refus et succès |
| Sélecteur de position | ENV-04, fiches | Position dans Analyse |

### 11.2 Besoins nouveaux

1. **Un bien à deux positions.** Une identité commune avec une position dans Biens et une position dans Analyse. C'est la principale nouveauté structurelle.
2. Les notions d'acquisition, de ligne et d'élément immatériel.
3. Le document partagé entre plusieurs acquisitions et éléments.
4. La réception par partage Android et l'écran de réception.
5. La zone « À traiter ».
6. La provenance et l'état de chaque information.
7. La consultation interne des documents.
8. Les mesures de dépense et le filtre par période.
9. Le canal de notification des propositions.
10. La cinquième destination et la cinquième commande du balayage des biens.

---

## 12. Scénarios fonctionnels actualisés

Pour chaque scénario : comportement attendu, informations préservées, conséquences dans Biens et dans Analyse, et décisions encore nécessaires.

| N° | Scénario | Comportement attendu | Préservé | Biens | Analyse | Décisions |
|---|---|---|---|---|---|---|
| S1 | **Bien organisé différemment** : appareil photo dans « Bureau › Armoire » (Biens), dans « Matériel photo » (Analyse) | Deux positions indépendantes ; une seule identité | Nom, photo, valeur, documents | Sous Armoire | Sous Matériel photo | — |
| S2 | **Déplacement indépendant** | Déplacé dans Biens, il ne bouge pas dans Analyse. Déplacé dans Analyse, il ne bouge pas dans Biens | Positions, enfants respectifs | Seule la position de Biens change | Seule la position d'Analyse change | — |
| S3 | **Bien sans information d'acquisition** | Absent d'Analyse. La commande « Analyse » de son balayage est disponible | Tout | Inchangé | Absent | — |
| S4 | **Entrée par saisie manuelle** | Balayage vers la gauche, commande « Analyse » ; la fiche s'ouvre ; l'utilisateur saisit date et prix payé, choisit une position ; il valide | Valeur actuelle intacte (prix payé ≠ valeur) | Inchangé ; l'utilisateur reste à sa position de lecture | Le bien apparaît à la position choisie | A15, A17 |
| S5 | **Entrée par association documentaire** | Depuis « À traiter », depuis la fiche ouverte par la transition, ou par un partage associé directement, une facture est associée au bien | Document fidèle | Inchangé | Entrée à la position choisie | A5, A15, A16 |
| S6 | **Service organisé seulement dans Analyse** | Créé par triple clic dans « Logiciels », ou depuis une facture | — | Aucun élément | Élément immatériel | — |
| S7 | **Service déplacé sous un bien dans Analyse** | Appui long puis dépôt sur l'ordinateur dans Analyse | Acquisitions et documents du service | Aucun effet ; l'ordinateur n'a pas d'enfant nouveau dans Biens | Le service est sous l'ordinateur | A19 |
| S8 | **Nouvelle facture du service** | Reçue par partage, elle est rapprochée par identité de l'élément situé sous l'ordinateur. L'utilisateur confirme ; une acquisition s'ajoute | Historique des factures ; une seule ligne d'élément | — | Inchangé structurellement | A13 (identité) |
| S9 | **Facture transmise depuis une application externe** | Partage, puis écran de réception ; « Conservé » après la copie ; « Plus tard » ; retour à l'application d'origine | Document ; saisie en cours dans Inventory | — | « À traiter » +1 | A21 |
| S10 | **Plusieurs factures successives, sans classement** | Chaque partage s'ajoute à « À traiter » ; aucune obligation ni notification par document | Tous les documents | — | Compteur de « À traiter » | — |
| S11 | **Réception sans moteur V5 ni ordinateur** | Identique à S9. Le document est conservé sur le téléphone ; association manuelle possible | Document ; possibilité d'interprétation ultérieure | — | « À traiter » | — |
| S12 | **Facture de plusieurs biens et services** | Traitement ligne par ligne : biens associés ou créés (création dans Biens par le parcours existant, entrée dans Analyse à la position choisie), licence sous l'ordinateur dans Analyse, installation rattachée, frais et taxes au niveau de l'acquisition | Document unique ; total compté une fois ; frais non ventilés | Biens créés le cas échéant | Éléments et acquisitions | A5, A12, A20 |
| S13 | **Proposition reçue puis validée plus tard** | Traitement asynchrone, puis notification. La proposition est conservée dans « À traiter ». Validation partielle le lendemain : le total incertain est montré avec ses montants candidats ; consultation interne du document | Proposition jusqu'à validation ; valeurs corrigées | Selon les lignes | Selon les lignes | A8, A10 |
| S14 | **Retrait ou suppression d'un élément avec acquisitions** | Bien retiré dans Biens : il reste dans Analyse, avec la mention « retiré ». Bien supprimé dans Biens : avertissement, documents conservés dans « À traiter ». Élément immatériel supprimé : documents conservés sauf choix explicite. Déplacement ou réorganisation : aucun effet sur les documents | Documents ; dépenses passées | Selon l'opération | Selon l'opération | A6, A18 |
| S15 | **Transition pour un bien déjà présent dans Analyse** | La commande « Analyse », mise en évidence, ouvre sa fiche existante ; ajout d'une acquisition possible ; aucun doublon | Acquisitions existantes | Inchangé | Inchangé, ou acquisition ajoutée | — |
| S16 | **Transition annulée** | Fiche ouverte, champs saisis, puis Annuler | Tout | Inchangé | Aucun effet | — |
| S17 | **Document reçu deux fois** | Fichier identique : le document existant est signalé ; aucune seconde copie sans choix explicite | Aucune dépense en double | — | — | A11 |

---

## 13. Matrice actualisée des arbitrages

| N° | Objet | Statut après V5-REF-05-C1 | Disposition remplacée | Recommandation pour ce qui reste ouvert | Conditionne la conception technique |
|---|---|---|---|---|---|
| A1 | Nature du cinquième espace | **Approuvé, sous une autre forme** : espace autonome, à arborescence propre (D2 à D6) | Hybride de V5-REF-05 ; projection du Blueprint | — | Oui (approuvé) |
| A2 | Nom | **Approuvé** : Analyse (D1) | « Acquisitions » recommandé | — | Non |
| A3 | Regroupements propres et déplacements | **Approuvé et étendu** : biens compris (D4, D5) | « Biens non déplaçables » | — | Oui (approuvé) |
| A4 | « Services » | **Approuvé en partie** : ordinaire, au besoin, non obligatoire (D8) | — | **Ouvert** : statut non confirmé (italique) et non-recréation après suppression. Recommandé : oui | Non |
| A5 | Document partagé | **Principe établi** (Blueprint §8.2 ; D7) | Une copie par bien (état du code) | **Ouvert** : modèle de stockage, comptage des références, sauvegarde | **Oui** |
| A6 | Conservation après retrait ou suppression | **Approuvé en partie** : aucune suppression implicite par une opération structurelle (D13) | — | **Ouvert** : biens retirés maintenus dans Analyse avec mention ; documents conservés dans « À traiter » lors d'une suppression | **Oui** |
| A7 | Lignes concernant Stock | **Ouvert** | — | Hors périmètre au départ ; le tableau d'appartenance ne couvre pas Stock | Non |
| A8 | Consultation interne | **Ouvert, recommandation renforcée** | BIE-06 « pas de lecteur interne » (si approuvé) | Lecteur interne en lecture, partout, plus « Ouvrir avec » | Non (oui pour l'interface) |
| A9 | Dates de renouvellement ; actions sur les services | **Ouvert, inchangé** | — | Pas d'agenda ; pas d'extension de DON-03 | Non |
| A10 | Cinquième destination ; notification | **En partie implicite** : un espace autonome suppose un accès. Forme ouverte | NAV-01 (quatre destinations) à actualiser à l'implémentation | Cinq destinations, Analyse à droite ; canal de notification distinct | Non (oui pour l'interface) |
| A11 | Doublons | **Ouvert** | — | Signaler, jamais fusionner | Non |
| A12 | Taxes et frais | **Ouvert, précisé** | — | Non ventilés sauf ventilation par le document | Non |
| A13 | Achats répétés ; LIN-02 ; OUV-09 | **Ouvert** | — | Quantité ou bien distinct au nom différencié | Non |
| A14 | Calendrier | **Approuvé** (D15) | — | — | — |
| **A15** | Position d'entrée d'un bien dans Analyse | **Nouveau, ouvert** | — | Sélecteur de position avec présélection (dernière position d'Analyse, sinon racine) ; jamais de recopie de la structure de Biens | **Oui** |
| **A16** | Données préexistantes : documents de bien (« Reçus »), données d'achat héritées, prix payés d'À acheter | **Nouveau, ouvert** | — | Pas d'entrée d'office ; proposition dans la fiche d'acquisition. Évite qu'Analyse se remplisse sans l'avoir demandé | **Oui** |
| **A17** | Forme du geste de transition | **Nouveau, ouvert** (le principe est approuvé, D11) | TAC-06 : quatre commandes pour un bien (à actualiser) | Cinquième commande « Analyse » du balayage vers la gauche ; ouverture au toucher du slot | Non (oui pour l'interface) |
| **A18** | Sortie d'Analyse | **Nouveau, ouvert** | — | Seulement par suppression explicite des acquisitions, avec confirmation ; refus si le bien a des enfants dans Analyse ; pas de suppression d'un bien depuis Analyse | **Oui** |
| **A19** | Imbrication libre ; pas d'équivalent de BIE-08 | **Nouveau, ouvert** | — | Tout élément peut contenir des enfants ; un bien est admis sous la racine d'Analyse | Oui |
| **A20** | Frais non ventilés dans les agrégations ; devise | **Nouveau, ouvert** | — | Montrés à part, non répartis ; une seule devise présumée | Non |
| **A21** | Écran de réception ; « Ouvrir avec » | **Nouveau, ouvert** | — | Écran minimal (Associer · Plus tard), retour à la source ; pas d'« Ouvrir avec » | Non (oui pour l'interface) |

**Bloquants pour la conception technique : A5, A6, A15, A16, A18, A19.** A1 et A3 sont approuvés.

---

## 14. Contradictions, risques et limites

### 14.1 Dispositions normatives à actualiser lors d'une future implémentation, hors de ce mandat

- **Référentiel** :
  - « quatre espaces » (IDN-03, matrice d'applicabilité), NAV-01 et la rotation de TAC-15 ;
  - le nombre de commandes de TAC-06 pour les biens ;
  - BIE-06 (documents réservés aux biens, copie par bien, suppression avec le bien, pas de lecteur interne) ;
  - REP-04 (V5 reportée).
- **Philosophie** : « quatre espaces autonomes et imbriqués ».

Ces actualisations exigent une décision et un mandat. Le référentiel n'est pas modifié ici (V5 y reste prospective).

### 14.2 Risques

- **Bien à deux positions.** C'est une notion nouvelle pour l'utilisateur : la confusion est possible (« je l'ai déplacé, pourquoi n'a-t-il pas bougé ? »). Garde-fou : le chemin de Biens figure en lecture sur la fiche d'Analyse. L'observation d'usage est nécessaire.
- **Second moteur arborescent.** Garde-fou : IDN-03 ; un contrôleur métier, pas un moteur.
- **Remplissage non souhaité d'Analyse** par les données préexistantes. Garde-fou : A16.
- **Suppressions en cascade** entre identité, acquisitions et documents. Garde-fou : D13 et les quatre opérations distinctes.
- **Dérive vers la gestion budgétaire.** Garde-fou : §9.3.
- **Réception par partage peu fiable** : URI temporaires, types imprécis. Garde-fou : copie immédiate et atomique, succès affiché seulement après la copie.

### 14.3 Limites

- Conception non observée en usage. Interprétation V5 non qualifiée sur documents indépendants (V5-REF-04 §8).
- Les constats Android du §6.4 reposent sur la connaissance de la plateforme. Ils ne sont pas vérifiés sur l'appareil, ce qui est conforme au mandat.

---

## 15. Conditions préalables à la conception technique

1. Arbitrages A5, A6, A15, A16, A18 et A19 rendus.
2. Clôture du cycle 4.1 (D15).
3. Mandat de conception technique, V5-03 ou mandat dédié, autorisant l'étude :
   - du modèle (positions multiples, acquisitions, lignes, documents partagés, provenance) ;
   - du schéma et de la migration ;
   - de la sauvegarde, avec compatibilité des imports antérieurs (SAU-*) ;
   - de la réception Android.
4. Décision sur la consultation interne (A8) et sur la navigation (A10, A17) avant la conception de l'interface.
5. L'intégration du moteur V5 reste distincte. Elle suppose la reprise de C22 selon V5-REF-04 §8 et n'est pas une condition de l'espace Analyse lui-même (D14).

---

## 16. Actualisations documentaires

| Document | Actualisation |
|---|---|
| Blueprint V5 | §1, §4 (note), §5.1, §6.1, §6.2 (frontière), §7 (titre, §7.1, §7.2), §8.2, §11, §13 : décisions D1 à D12 intégrées comme **validées** ; dispositions de projection marquées remplacées ; propositions renvoyées aux arbitrages ouverts |
| `docs/rapport-v5/README.md` | Lien vers ce rapport ; V5-REF-05 qualifié de trace de la conception initiale |
| `docs/INDEX.md`, `docs/INDEX-ARCHIVES.md` | Segments V5 seulement |
| V5-REF-05 | Non modifié (trace historique) |
| Référentiel fonctionnel, documents directeurs | Non modifiés (§14.1) |

Rien n'est commité.

---

## 17. Verdicts

| Objet | Verdict |
|---|---|
| Autonomie fonctionnelle et structurelle d'Analyse | **Établie** : arborescence, regroupements, éléments propres et déplacements indépendants (D2 à D6). Elle dépend du socle commun sans dépendre de la structure de Biens |
| Cohérence des identités entre espaces | **Établie** : identité commune, informations d'acquisition et positions distinguées (§3.3). La notion de bien à deux positions reste à observer en usage |
| Conditions d'appartenance | **Établies** pour l'entrée et le maintien (D7, §4.2). La sortie et les situations limites sont proposées (A18, A6, A16) |
| Continuité documentaire | **Consolidée** : trois couches, aucune suppression implicite, conservation indépendante de l'organisation. Le modèle de document partagé est ouvert (A5) |
| Réception depuis les applications externes | **Définie** (D9, D10) : document unique, plusieurs documents, réceptions successives, sans moteur. Possibilités et limites d'Android identifiées. Capacité absente du produit aujourd'hui |
| Autonomie sans moteur V5 | **Complète** dans la conception : saisie manuelle, réception, organisation, exploitation (D14) |
| Continuité Android–Windows | **Principes établis** : même résultat fonctionnel, moyens propres à chaque système, aucune dépendance entre appareils |
| Préparation à la conception technique | **Non prête** : six arbitrages bloquants (A5, A6, A15, A16, A18, A19) et la clôture de 4.1. Une fois ces conditions levées, la conception fonctionnelle suffit à cadrer un mandat technique |

Aucune conception technique ni implémentation n'est engagée. Fin du mandat V5-REF-05-C1 à la livraison de ce rapport.
