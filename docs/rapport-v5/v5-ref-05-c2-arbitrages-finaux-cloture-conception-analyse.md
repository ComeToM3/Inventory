# V5-REF-05-C2 — Arbitrages finaux et clôture de la conception fonctionnelle d'Analyse

| | |
|---|---|
| **Mandat** | V5-REF-05-C2 |
| **Date** | 19 décembre 2026 |
| **Précédents** | [V5-REF-05](v5-ref-05-conception-fonctionnelle-cinquieme-espace.md) et [V5-REF-05-C1](v5-ref-05-c1-consolidation-analyse-parcours-documentaires.md), conservés sans modification comme traces historiques |
| **Nature** | Clôture de la conception fonctionnelle, documentaire. **[D]** marque une décision du propriétaire ; **[E]** une disposition établie (référentiel, Blueprint, code) ; **[C]** une conclusion tirée des décisions et références, sans nouvel arbitrage ; **[P]** une proposition ergonomique à qualifier ; **[R]** un arbitrage résiduel |
| **Hors périmètre respecté** | Aucune modification du produit, du modèle, du schéma ni de la sauvegarde. Aucune implémentation. Aucun moteur V5, aucune expérimentation. C22, V5-02 et V5-03 non engagés. Biens inchangé dans sa nature. Travaux 4.1 non touchés. Aucun commit, push ni fusion |

---

## 0. Synthèse

- **Appartenance automatique [D].** Associer et valider une facture sur un bien le fait apparaître dans Analyse, sans autre validation, quelle que soit la complétude des informations et que le moteur V5 soit disponible ou non. Une fiche d'acquisition saisie à la main produit le même effet.
- **Emplacement temporaire [D][C].** Un bien ajouté automatiquement sans position pertinente rejoint **« À classer » d'Analyse**. C'est le mécanisme existant de Biens (DON-05) : créé au besoin, en tête, visible seulement s'il n'est pas vide, protégé.
- **Deux files à distinguer [D].**
  - **« À traiter »** contient les documents dont l'association ou la validation reste à faire.
  - **« À classer »** contient les éléments déjà intégrés dont le classement reste à faire.
- **Reprise initiale [D][C].** Analyse est constituée à partir des informations d'acquisition établies, sans nouvelle saisie : anciens champs d'achat des biens, acquisitions faites depuis À acheter.
- **Documents existants des biens.** Ils n'ont aujourd'hui **aucun type** : facture et manuel sont indiscernables. Ils ne sont donc **pas** assimilés à des factures [D] ; leur qualification est proposée.
- **Continuité historique [D].** Un bien retiré (vente, don, perte, bris) quitte l'arborescence active d'Analyse. Ses acquisitions et justificatifs restent répertoriés dans un **historique d'Analyse**, comme l'historique des retraits de Biens (REC-02).
- **Arbitrages.**
  - La matrice A1 à A21 est close : 13 décisions approuvées, 7 conclusions tirées des références (dont A13, qui renvoie l'homonymie à OUV-09, arbitrage déjà ouvert du référentiel), 1 proposition ergonomique (A10). Les modalités de stockage, de migration et de sauvegarde sont renvoyées à la conception technique.
  - **Deux arbitrages résiduels** sont strictement nécessaires :
    - **R1** : comment qualifier une facture ajoutée depuis la fiche Bien. Sans qualification, la décision d'appartenance automatique ne peut pas s'appliquer sans assimiler tout document à une facture.
    - **R2** : un élément immatériel terminé (abonnement résilié) doit-il pouvoir rejoindre l'historique ?
- **Verdict.** Conception fonctionnelle **prête sous réserve de R1 et R2**, puis de la clôture de 4.1.

---

## 1. Décisions intégrées

| N° | Décision [D] |
|---|---|
| C2-D1 | Biens conserve sa nature, sa fiche et ses fonctionnalités actuelles |
| C2-D2 | L'association validée d'une facture à un bien entraîne automatiquement sa représentation dans Analyse, si elle n'existe pas déjà. Aucune validation supplémentaire n'est demandée dans Analyse |
| C2-D3 | Identité commune ; document unique, consultable depuis les espaces concernés |
| C2-D4 | Les informations d'acquisition sont renseignées et exploitées exclusivement dans Analyse |
| C2-D5 | La présence dans Analyse ne dépend ni de la complétude des informations ni du moteur V5. Une facture associée suffit ; une fiche d'acquisition manuelle suffit aussi. Un bien sans facture ni information d'acquisition reste seulement dans Biens |
| C2-D6 | Transition depuis Biens : le balayage révèle une commande « Analyse », dont la sélection ouvre la fiche d'acquisition. La fiche est préremplie avec les seules informations établies ; elle permet la saisie, l'association et la correction. Si le bien est déjà présent, c'est sa fiche existante qui s'ouvre. L'ouverture ne crée rien |
| C2-D7 | Un bien déjà présent garde sa position. Une position pertinente peut être proposée à une nouvelle acquisition. La saisie manuelle choisit la position par les mécanismes existants. Un ajout automatique sans position pertinente rejoint un emplacement temporaire, selon les conventions existantes. Une acquisition immatérielle sans rattachement peut rejoindre « Services », créé au besoin. L'organisation de Biens n'est jamais reproduite |
| C2-D8 | Distinguer les documents à associer ou valider des éléments intégrés à classer, en réutilisant les conventions des regroupements temporaires |
| C2-D9 | Constitution initiale d'Analyse à partir des informations existantes, sans nouvelle saisie. Un document n'est pas automatiquement une facture. Rien n'est inventé ni interprété automatiquement, et aucune dépense n'est créée en double |
| C2-D10 | Présence active et mémoire des acquisitions sont distinctes. Les acquisitions des biens retirés sont répertoriées hors de l'arborescence active. Aucune suppression historique ne découle d'une opération structurelle |
| C2-D11 | Un document peut être associé à plusieurs acquisitions et éléments sans duplication. Stockage, références, migration et sauvegarde relèvent de la conception technique |

---

## 2. Dispositions remplacées

| Disposition antérieure | Source | Remplacée par |
|---|---|---|
| Entrée « à la validation d'une première acquisition » saisie dans Analyse ; fiche d'acquisition comme passage obligé | V5-REF-05-C1 §4.2, §6.1 (étape 3) | Entrée automatique à l'association validée d'une facture, y compris depuis la fiche Bien (C2-D2) |
| Position d'entrée par sélecteur, avec présélection « dernière position, sinon racine » (A15) | V5-REF-05-C1 §4.3 | Position conservée ; position proposée ; sinon « À classer » d'Analyse (C2-D7) |
| « Données préexistantes : pas d'entrée d'office, proposition dans la fiche » (A16) | V5-REF-05-C1 §4.4, A16 | Reprise automatique des informations établies ; documents non typés non assimilés (C2-D9) |
| Bien retiré maintenu dans l'arborescence d'Analyse avec la mention « retiré », position et enfants conservés | V5-REF-05-C1 §4.4, §10, S14 | Sortie de l'arborescence active ; historique d'Analyse (C2-D10) |
| « Sortie seulement par suppression explicite des acquisitions » (A18) | V5-REF-05-C1 §4.2 | Règles du §6 : retrait, dissociation, suppression d'acquisition, suppression pour erreur |
| Refus de sortie si le bien porte des enfants dans Analyse | V5-REF-05-C1 §4.4 | Les enfants rejoignent le parent du bien dans Analyse (§6.3) : aucune opération de Biens n'est bloquée par la structure d'Analyse, qui en est indépendante |
| A5 « document partagé » tenu pour arbitrage bloquant | V5-REF-05-C1 §13 | Comportement établi ; modalités techniques (C2-D11) |
| Blueprint §8.3 : « aucune politique de rétention nouvelle n'est arrêtée » | Blueprint | Conservation historique des acquisitions et justificatifs des biens retirés (C2-D10) |

---

## 3. Conception fonctionnelle consolidée

### 3.1 Les quatre notions, toujours distinctes [E][D]

| Notion | Porte | Où |
|---|---|---|
| **Document source** | Le fichier original, unique | Conservé une fois ; consultable depuis chaque bien, acquisition ou élément associé |
| **Informations d'acquisition** | Date, fournisseur, montants, lignes, provenance et état | Analyse exclusivement (C2-D4) |
| **Identité de l'élément** | Nom, photo, valorisation (biens) ; nom (immatériels) | Commune aux deux espaces pour un bien |
| **Positions** | Place dans une arborescence | Une dans Biens, une dans Analyse, indépendantes |

### 3.2 Arborescence d'Analyse

```text
Analyse                       (racine permanente)
├─ À traiter                  documents à associer ou à valider      (visible si non vide)
├─ À classer                  éléments intégrés, sans position       (visible si non vide)
├─ Matériel photo             regroupement de l'utilisateur
│  └─ Appareil photo          bien (identité commune avec Biens)
├─ Ordinateur                 bien
│  └─ Suite bureautique       élément immatériel
└─ Services                   regroupement ordinaire, créé au besoin
   └─ Hébergement web         élément immatériel
```

**Historique d'Analyse.** Il est accessible comme l'historique de Biens, par un écran distinct (REC-02). Il répertorie les acquisitions des biens retirés.

### 3.3 Les deux regroupements temporaires [D][C]

| | **À traiter** | **À classer** |
|---|---|---|
| Contenu | Documents reçus non associés ; propositions V5 prêtes ou en cours | Biens ou éléments **déjà intégrés** dans Analyse, sans position pertinente |
| Origine | Partage externe, importation, documents écartés d'une association, documents conservés après une suppression | Facture associée depuis la fiche Bien, reprise initiale, proposition validée sans rattachement identifiable, association directe depuis une réception |
| Action attendue | Associer, valider ou écarter | Déplacer vers une position (appui long, TAC-03) |
| Convention réutilisée | DON-05 : enfant direct de la racine, en tête, visible si non vide, créé au besoin, protégé (ni renommé, ni supprimé, ni déplacé) | DON-05, identique au « À classer » de Biens |
| Disparition | Dès qu'il est vide | Dès qu'il est vide |
| Indicateur | État de chaque entrée : non interprété, en traitement, proposition prête, échec | Indicateur de fiche non consultée sur les éléments (DON-06, poseur « bien indirect ») |

L'ordre en tête est « À traiter », puis « À classer » [P]. « Services » n'est pas un regroupement temporaire : c'est un emplacement ordinaire, créé au besoin, avec la convention des structures proposées et non confirmées (ENV-06) [C].

---

## 4. Appartenance à Analyse

### 4.1 Règles

| Situation | Biens | Analyse | Déclencheur |
|---|---|---|---|
| Bien sans facture ni information d'acquisition | Oui | Non | — |
| Bien avec facture associée et validée | Oui | **Oui, automatiquement** | Validation de l'association, depuis la fiche Bien, la fiche d'acquisition ou une réception |
| Bien avec fiche d'acquisition manuelle | Oui | Oui | Validation de la fiche |
| Bien avec informations d'acquisition héritées ou acquis depuis À acheter | Oui | Oui | Reprise initiale (§7) |
| Service ou acquisition immatérielle, documentée ou manuelle | Non | Oui | Création ou validation |

### 4.2 Association d'une facture depuis la fiche Bien

1. Dans la fiche Bien, l'utilisateur ajoute un document par la section existante « Documents justificatifs ».
2. Le document est qualifié comme **justificatif d'acquisition** (facture, reçu d'achat) selon la modalité R1.
3. Il **valide la fiche Bien**, selon la transaction existante (BIE-06, FIC-01).
4. Effets :
   - le document est conservé une fois, sans duplication (C2-D3) ;
   - si le bien n'est pas dans Analyse, il y est représenté, dans « À classer » ;
   - une acquisition sans aucune information est rattachée au bien, avec ce justificatif ;
   - aucune information n'est inventée ; la fiche d'acquisition est marquée non consultée (DON-06).
5. **Moteur disponible :** une proposition d'informations peut être produite de façon asynchrone et rejoint « À traiter ». Le bien est déjà dans Analyse et y reste, quelle que soit l'issue.
6. **Moteur indisponible :** rien de plus. Le bien est dans Analyse, avec un justificatif et des informations vides.

La fiche Bien ne présente aucune information d'acquisition (C2-D4). La seule extension de la section existante est la qualification du document (R1).

### 4.3 Maintien et sortie de l'arborescence active

| Événement | Effet |
|---|---|
| Déplacement, renommage, objectif, valorisation dans Biens | Aucun effet sur Analyse |
| Retrait du bien dans Biens | Sortie de l'arborescence active ; acquisitions et justificatifs dans l'historique d'Analyse (§6) |
| Dissociation de la seule facture, sans autre information d'acquisition | Le bien ne remplit plus la condition d'appartenance : il quitte Analyse après confirmation. La facture est conservée (dans « À traiter » si elle n'a plus d'association) |
| Suppression de la dernière acquisition | Même effet, après confirmation |
| Suppression définitive du bien pour erreur | §6.2 |

---

## 5. Transition depuis Biens et fiche d'acquisition

**Geste [D].**
- La commande « Analyse » s'ajoute au panneau du balayage vers la gauche des biens (TAC-06, TAC-13), avec l'icône de la destination.
- Le balayage seul n'exécute rien ; la sélection de la commande ouvre la fiche.
- Si le bien est déjà présent dans Analyse, le slot est signalé comme « courant » (mise en évidence existante, TAC-13) [P].

**Fiche [D] :**
- **Identité :** nom et chemin dans Biens, en lecture.
- **Acquisitions existantes**, s'il y en a, avec leurs documents.
- **Préremplissage :** seulement à partir d'informations **établies** :
  - informations validées ;
  - anciens champs d'achat ;
  - prix payé enregistré depuis À acheter.

  Un champ sans information établie reste vide et apparaît comme absent [D].
- **Saisie et correction :** saisie manuelle, association d'un document (importation, « À traiter », documents du bien), correction des informations.
- **Position :**
  - un bien déjà présent garde sa position, modifiable ;
  - un bien nouveau reçoit une position choisie par le sélecteur existant, ou « À classer » si l'utilisateur n'en choisit pas [D][C].

**Validation et annulation [E][D].**
- La validation enregistre en une seule transaction (FIC-01).
- La validation sans modification n'écrit rien.
- L'annulation ne modifie rien.
- L'ouverture ne crée aucune acquisition.
- Un bien qui a déjà une facture associée est dans Analyse indépendamment de l'ouverture de cette fiche [D].

**Après validation.** L'utilisateur reste dans Biens, à sa position de lecture (NAV-02) [E].

---

## 6. Continuité historique

### 6.1 Principe [D]

La possession actuelle relève de l'arborescence active, la mémoire des acquisitions de l'historique. Vendre, donner, perdre, casser ou égarer un bien ne rend pas son acquisition fausse : la dépense a eu lieu, le justificatif reste valable.

**Mécanisme réutilisé [C].** L'historique des retraits de Biens (REC-02, écran distinct de l'inventaire actif, fiche historique) sert de modèle à un **historique d'Analyse**. Pour chaque bien retiré, il présente :
- l'identité du bien, le motif et la date du retrait (repris de Biens) ;
- ses acquisitions et leurs justificatifs, consultables.

Les dépenses passées restent exploitables : totaux cumulés et par période, filtres [C]. Une agrégation de regroupement dans l'arborescence active ne compte que les éléments actifs [C].

### 6.2 Quatre opérations distinctes

| Opération | Point d'entrée | Effet sur le bien | Acquisitions | Documents |
|---|---|---|---|---|
| **Retrait** (vente, don, perte, bris) | Balayage dans Biens (TAC-05, TAC-14), inchangé | Historique de Biens (inchangé) ; sortie de l'arborescence active d'Analyse | **Conservées**, dans l'historique d'Analyse | **Conservés** |
| **Dissociation documentaire** | Fiche d'acquisition ou d'élément | Inchangé, sauf perte d'appartenance (§4.3) | Conservées | Document conservé ; « À traiter » s'il n'a plus aucune association |
| **Suppression d'une acquisition** | Fiche d'acquisition, avec confirmation | Inchangé, sauf perte d'appartenance | Seule celle-ci est supprimée | Conservés sauf choix explicite de les supprimer |
| **Suppression définitive pour erreur** (bien créé par erreur) | Balayage dans Biens, inchangé (`deleteNodePermanently`) | Supprimé des deux espaces | Supprimées : elles se rapportaient à un bien inexistant. Avertissement préalable si elles existent | **Conservés** dans « À traiter », jamais effacés implicitement |

### 6.3 Opérations structurelles [D][C]

- Déplacer, réorganiser, renommer ou vider un regroupement ne supprime ni acquisition ni document.
- Un regroupement non vide ne se supprime pas (règle existante).
- Quand un bien quitte l'arborescence active d'Analyse (retrait, perte d'appartenance), ses **enfants dans Analyse** (par exemple un abonnement rangé sous un ordinateur vendu) **rejoignent le parent du bien dans Analyse**. C'est la position pertinente la plus proche : rien n'est supprimé, et l'opération de Biens n'est pas bloquée par la structure d'Analyse, qui en est indépendante (D2 de C1).
- Une bulle d'information (MSG-01) signale ce déplacement [P].

### 6.4 Éléments immatériels

- Supprimer un élément immatériel reste une opération explicite d'Analyse (TAC-14), avec confirmation. Ses documents sont conservés dans « À traiter » sauf choix explicite.
- Un abonnement **résilié** est le pendant du bien vendu : sa mémoire mérite la même conservation. Le faire passer dans l'historique est une capacité nouvelle : **arbitrage R2**.

---

## 7. Reprise des informations préexistantes

| Source existante | Nature | Traitement [D][C] |
|---|---|---|
| **Anciens champs d'achat des biens** (`purchase_date`, `purchase_price_cents` en cents canadiens, `purchase_place`) : conservés, sauvegardés, non exposés (INV-05) | Information d'acquisition **établie**, saisie par l'utilisateur dans une version antérieure | Pour chaque bien actif dont au moins un de ces champs est renseigné : une acquisition reprenant ces valeurs, de provenance « reprise », dans « À classer ». Aucun champ vide n'est complété |
| **Acquisitions depuis À acheter** vers Biens (`purchase_events` de type « acquérir », destination Biens, prix payé facultatif) | Acquisition **établie** : date d'enregistrement, quantité, prix payé si saisi | Pour chaque événement dont le bien de destination est actif : une acquisition (date, quantité, prix payé ou absent), dans « À classer ». Si le bien est retiré : directement dans l'historique d'Analyse |
| **Acquisitions depuis À acheter vers Stock** | Hors Analyse | Non reprises (A7, §9) |
| **Abandons** (`purchase_events` de type « abandonner ») | Pas une acquisition | Non repris |
| **Documents des biens** (section « Documents justificatifs », bouton « Reçus ») : **aucun type** dans le modèle actuel | Ni facture établie ni information d'acquisition | **Pas d'entrée automatique.** Ils restent documents du bien. Leur qualification comme justificatif d'acquisition est proposée là où ils sont vus (fiche Bien, fiche d'acquisition), en un geste, sans obligation ; elle déclenche alors C2-D2 |

**Règles contre les doubles et les inventions :**
1. Un bien ayant à la fois d'anciens champs d'achat et un événement d'acquisition ne reçoit qu'**une** acquisition. Les sources se complètent (par exemple le lieu des anciens champs, le prix de l'événement). Si les montants diffèrent, l'acquisition porte un montant **incertain**, avec les deux candidats (état existant de V5-REF-05 §8.2). Ce cas est improbable : depuis V4, l'acquisition vers Biens ne renseigne pas les anciens champs.
2. Aucun document existant n'est interprété automatiquement.
3. Un montant absent reste absent, jamais 0 $.
4. La reprise ne modifie ni Biens, ni À acheter, ni les données sources. Elle est **idempotente** : une seconde exécution ne crée rien en double.

---

## 8. Parcours documentaires (rappel consolidé)

Les parcours de V5-REF-05-C1 §6 et §8 restent valables, avec les ajustements suivants :
- **Réception externe ou importation sans association** : le document rejoint « À traiter ».
- **Réception avec association directe à un bien** : vaut association validée. Le bien entre dans Analyse s'il n'y est pas, dans « À classer », sauf si une position est choisie dans l'écran de réception.
- **Proposition V5 validée** : les éléments nouveaux sans rattachement identifiable rejoignent « À classer » (biens) ou « Services » (immatériels). Ceux qui ont un rattachement identifiable reçoivent une position proposée.
- **Document partagé** : une facture qui couvre un ordinateur et une licence est un document unique. Il est consultable depuis l'ordinateur dans Biens, depuis l'ordinateur dans Analyse et depuis la licence. Dissocier l'un ne le retire pas aux autres.

---

## 9. Matrice finale des arbitrages

Catégories : **D** décision approuvée · **C** conclusion tirée des références · **T** modalité de conception technique · **P** proposition ergonomique à qualifier · **R** décision encore nécessaire.

| N° | Objet | Statut final | Disposition remplacée | Suite |
|---|---|---|---|---|
| A1 | Nature d'Analyse | **D** (C1) : espace autonome à arborescence propre | Projection ; hybride | — |
| A2 | Nom | **D** (C1) : Analyse | « Acquisitions » | — |
| A3 | Regroupements, déplacements | **D** (C1) | Biens non déplaçables | — |
| A4 | « Services » | **D** (C1, C2) : ordinaire, au besoin. **C** : convention ENV-06 (non confirmé), constitution unique sans recréation silencieuse (ENV-02) | — | — |
| A5 | Document partagé | **D** (C2-D11) | Arbitrage bloquant | **T** : stockage, références, migration de la copie par bien, sauvegarde |
| A6 | Conservation historique | **D** (C2-D10) ; détails au §6 | Bien retiré maintenu dans l'arborescence active | **T** : présentation de l'historique |
| A7 | Lignes concernant Stock | **C** : les produits de Stock ne sont pas des éléments d'Analyse (tableau d'appartenance ; Blueprint « parcours Biens retenu »). Une ligne de consommable reste une ligne **non représentée** de l'acquisition, comptée dans son total, sans effet sur Stock | « Hors périmètre au départ » | — |
| A8 | Consultation interne | **D** : besoin de consulter le source sans perdre la saisie (C1 §3.6). Le moyen est **P** : lecteur interne en lecture, partout dans Analyse ; « Ouvrir avec » conservé. BIE-06 inchangé pour Biens tant qu'une décision ne l'étend pas | — | **T** : rendu natif (`PdfRenderer`) |
| A9 | Dates de renouvellement ; actions sur les services | **C** : pas d'agenda (INV-01 ; pas de module spécialisé). Les dates restent des informations du document. Pas d'extension de DON-03 | — | — |
| A10 | Navigation, notifications | **P** : cinquième destination à droite ; notification Android sur un canal distinct des rappels, menant à « À traiter » | — | Qualification ergonomique |
| A11 | Doublons | **C** : signaler, jamais fusionner (aucune fusion silencieuse, ACH-03 ; aucune dépense double, C2-D9) | — | **T** : méthode de détection |
| A12 | Taxes et frais | **C** : non ventilés sauf ventilation par le document (Blueprint §8.2) ; montrés à part dans les agrégations de regroupement | — | — |
| A13 | Récurrences ; achats répétés | **C** : récurrence par identité, sans fusion silencieuse (C1 §6). Biens identiques d'une même facture : un bien avec une quantité, ou des biens distincts, selon les règles existantes de Biens. L'homonymie relève d'**OUV-09**, arbitrage déjà ouvert du référentiel, non tranché ici | — | OUV-09 (référentiel) |
| A14 | Calendrier | **D** | — | — |
| A15 | Position d'entrée | **D** (C2-D7) : position conservée, proposée, choisie, sinon « À classer » | Sélecteur avec présélection | — |
| A16 | Données préexistantes | **D** (C2-D9) ; règles au §7 | « Pas d'entrée d'office » | **T** : procédure de reprise idempotente |
| A17 | Geste de transition | **D** (C2-D6) : commande « Analyse » du balayage | — | **P** : ordre des slots, mise en évidence |
| A18 | Sortie d'Analyse | **D** et **C** : §4.3 et §6.2 | Suppression explicite seule ; refus si enfants | — |
| A19 | Imbrication | **C** : libre (D5 de C1 ; liberté d'organisation). Tout élément peut avoir des enfants ; pas de transposition de BIE-08, propre à la localisation physique ; cycles interdits | — | — |
| A20 | Devise | **C** : Inventory compte en dollars canadiens (`purchase_price_cents`). Un montant en devise étrangère est conservé avec sa devise, jamais converti automatiquement (rien n'est inventé), et exclu des totaux, signalés « incomplets », sauf si l'utilisateur saisit l'équivalent | — | — |
| A21 | Réception externe | **D** (C1-D9) ; **P** : écran minimal (« Associer » ou « Plus tard »), retour à l'application d'origine ; pas d'« Ouvrir avec » pour Inventory | — | **T** : filtres de partage, copie atomique |
| **R1** | Qualification d'un document ajouté depuis la fiche Bien | **R** | — | §10 |
| **R2** | Historique pour les éléments immatériels terminés | **R** | — | §10 |

---

## 10. Arbitrages résiduels strictement nécessaires

### R1 — Qualifier une facture ajoutée depuis la fiche Bien

**Pourquoi c'est nécessaire.** C2-D2 rend l'entrée dans Analyse automatique à l'association d'une **facture** depuis la fiche Bien. Or la section « Documents justificatifs » accueille indistinctement factures, manuels et garanties (BIE-06 : « preuves, manuels, reçus »), et aucun type n'existe. C2-D9 interdit d'assimiler tout document à une facture. Sans moyen de qualifier le document, les deux décisions ne peuvent pas s'appliquer ensemble.

| Option | Effet | Rapport à C2-D1 (Biens inchangé) |
|---|---|---|
| **a. Choix explicite à l'ajout** : « Facture ou reçu d'achat » ou « Autre document », un geste | Qualification sûre ; entrée automatique conforme | Extension minimale de la section existante, sans information d'acquisition dans la fiche Bien |
| b. Tout document ajouté par « Reçus » vaut facture, requalifiable ensuite | Aucun geste de plus | Contredit l'esprit de C2-D9 : les manuels et garanties entreraient dans Analyse |
| c. Aucune qualification dans Biens ; seules les associations faites dans Analyse ou à la réception comptent | Biens strictement inchangé | Contredit C2-D2 (« ajout d'une facture depuis une fiche Bien ») |

**Recommandation : a.** C'est la seule option compatible avec C2-D2 et C2-D9. La qualification peut aussi être changée plus tard, depuis le document (correction d'association, §6.2).

### R2 — Historique des éléments immatériels terminés

**Pourquoi c'est nécessaire.** C2-D10 vise les biens : vente, don, perte, bris. Un abonnement résilié ou une licence expirée pose la même question de mémoire. Aujourd'hui, seule la suppression le retire de l'arborescence active, et elle efface ses acquisitions.

**Recommandation.** Une commande « Terminer » sur les éléments immatériels, dans le panneau de balayage d'Analyse. Elle déplace l'élément et ses acquisitions dans l'historique d'Analyse, avec sa date, sur le modèle du retrait de Biens. « Retirer » reste le libellé réservé au retrait de Biens (TAC-05 §4). Sans cette capacité, les dépenses passées d'un service terminé ne peuvent être conservées qu'en le laissant dans l'arborescence active.

---

## 11. Scénarios fonctionnels actualisés

| N° | Scénario | Comportement attendu | Préservé | Biens | Analyse | Décision restante |
|---|---|---|---|---|---|---|
| F1 | **Facture ajoutée depuis la fiche Bien** | Ajout dans « Documents justificatifs », qualification « Facture ou reçu », validation de la fiche Bien | Fiche Bien inchangée ; document unique | Document visible sur le bien | Bien représenté automatiquement dans « À classer », avec une acquisition et son justificatif | R1 |
| F2 | **Apparition sans information extraite** | Moteur absent ou échec : le bien est dans Analyse, avec des informations vides et marquées absentes | Aucun montant inventé ; absent ≠ 0 $ | — | Présent, informations vides | — |
| F3 | **Ajout automatique sans position** | F1 ou reprise : « À classer » d'Analyse apparaît en tête, créé au besoin | Positions des autres éléments | — | Nouvel élément dans « À classer » | — |
| F4 | **Classement ultérieur** | Appui long, puis dépôt sous « Matériel photo ». « À classer » disparaît s'il est vide | Acquisitions, documents | Aucun effet | Nouvelle position | — |
| F5 | **Transition vers une fiche préremplie** | Balayage vers la gauche, commande « Analyse ». La fiche montre le prix payé repris d'À acheter ; la date et le fournisseur sont absents. Saisie du fournisseur, choix d'une position, validation | Valeur actuelle intacte | L'utilisateur reste à sa position de lecture | Bien présent à la position choisie | — |
| F6 | **Transition vers une fiche existante** | Le slot « Analyse » est mis en évidence ; sa sélection ouvre la fiche existante ; on peut ajouter une acquisition ; aucun doublon | Acquisitions existantes | — | Inchangé, ou acquisition ajoutée | — |
| F7 | **Reprise initiale** | Biens avec d'anciens champs d'achat et biens acquis depuis À acheter : une acquisition chacun, dans « À classer ». Les documents non typés ne sont pas repris d'office | Données sources ; aucune double dépense ; idempotence | Aucun effet | « À classer » peuplé | — |
| F8 | **Réception sans association immédiate** | Partage d'une facture, puis « Plus tard » | Document conservé avant tout classement | — | « À traiter » +1 | — |
| F9 | **Document à traiter et élément à classer** | Une facture partagée attend dans « À traiter » (pas d'élément). Associée à un bien absent d'Analyse, elle fait entrer le bien dans « À classer ». Elle quitte « À traiter » | Document unique | — | Deux regroupements temporaires, deux sens distincts | — |
| F10 | **Conservation historique après retrait** | L'ordinateur est vendu (retrait dans Biens). Il quitte l'arborescence active d'Analyse ; ses acquisitions et factures sont dans l'historique d'Analyse. L'abonnement rangé sous lui rejoint le parent de l'ordinateur dans Analyse | Dépenses passées, justificatifs, abonnement | Historique de Biens | Historique d'Analyse ; abonnement replacé | — |
| F11 | **Document partagé entre plusieurs éléments** | Une facture couvre un ordinateur et une licence ; on dissocie la licence | Document toujours lié à l'ordinateur ; aucune copie | Document visible sur l'ordinateur | Document visible sur l'ordinateur ; plus sur la licence | — |
| F12 | **Positions totalement indépendantes** | Appareil sous « Bureau › Armoire » dans Biens, sous « Matériel photo » dans Analyse. Déplacé dans Biens, il ne bouge pas dans Analyse, et inversement | Identité, acquisitions | Seule sa position dans Biens change | Seule sa position dans Analyse change | — |
| F13 | **Service seulement dans Analyse, puis nouvelle facture** | Créé dans « Services » au besoin, puis déplacé sous l'ordinateur. La facture suivante le retrouve par identité sous l'ordinateur | Historique des factures | Aucun effet | Une seule ligne d'élément | — |
| F14 | **Facture de plusieurs biens et services** | Ligne par ligne : biens associés (entrée automatique), licence sous l'ordinateur, frais au niveau de l'acquisition, consommables en lignes non représentées | Total compté une fois | Biens créés au besoin par le parcours existant | Éléments et acquisitions | — |
| F15 | **Proposition reçue puis validée plus tard** | Notification ; proposition conservée dans « À traiter » ; validation partielle ; source consulté sans quitter la saisie | Valeurs corrigées prioritaires | Selon les lignes | Selon les lignes | — |
| F16 | **Suppression pour erreur d'un bien avec acquisitions** | Avertissement ; le bien et ses acquisitions sont supprimés ; ses justificatifs rejoignent « À traiter » | Documents | Bien supprimé | Bien supprimé ; documents dans « À traiter » | — |
| F17 | **Abonnement résilié** | Avec R2 : « Terminer », l'abonnement passe dans l'historique d'Analyse. Sans R2 : il reste dans l'arborescence active, ou sa suppression efface ses acquisitions | Selon R2 | — | — | R2 |

**Cohérence avec les autres espaces.**
- Biens : fiche, gestes, retrait, suppression et historique inchangés, sauf la qualification R1 et la commande « Analyse » du balayage.
- Stock et À acheter : inchangés ; À acheter n'est lu que par la reprise.
- Actions : inchangé.

Aucun parcours ne crée de bien en double, ni ne déplace ou supprime quoi que ce soit dans un autre espace, hormis la suppression pour erreur, qui est explicite.

---

## 12. Mécanismes existants réutilisables

| Mécanisme | Réf. | Usage |
|---|---|---|
| « À classer » créé au besoin, en tête, visible si non vide, protégé | DON-05, `_ensureUnfiledGoodsLocation` | « À classer » et « À traiter » d'Analyse |
| Indicateur de fiche non consultée | DON-06 | Éléments intégrés automatiquement |
| Structures proposées non confirmées ; constitution unique | ENV-06, ENV-02 | « Services » |
| Historique distinct de l'inventaire actif, fiche historique | REC-02, BIE-01 | Historique d'Analyse |
| Panneau de balayage, slot mis en évidence, icônes de destination | TAC-06, TAC-13 | Commande « Analyse » |
| Fiche préassociée sans écriture avant validation | ACT-03, FIC-01 | Fiche d'acquisition |
| Transaction de validation des documents | BIE-06 (D09-37) | Association depuis la fiche Bien |
| Anciens champs d'achat ; journal d'acquisition | INV-05, ACH-03 | Reprise initiale |
| « Aucune » ≠ 0 $ ; prix payé ≠ valeur | BIE-02, ACH-03 D06 | Absents ; dépenses |
| Déplacement par appui long ; sélecteur de position | TAC-03, ENV-04 | Classement |
| Conservation du contexte ; bulle d'information | NAV-02, MSG-01 | Retours ; signalements |

---

## 13. Modalités reportées à la conception technique

1. Représentation d'un bien à deux positions et des éléments immatériels ; contrôleur métier d'Analyse sur le socle commun (IDN-03).
2. Acquisitions, lignes, provenance et état de chaque information.
3. Document partagé : stockage unique, références, migration depuis la copie par bien, sauvegarde et restauration (SAU-*), sans transformation silencieuse.
4. Qualification des documents (selon R1) et type « justificatif d'acquisition ».
5. Procédure de reprise initiale idempotente (§7).
6. Historique d'Analyse.
7. Réception Android : filtres de partage, copie atomique, écran de réception.
8. Consultation interne des documents.
9. Détection des doublons.
10. Notifications des propositions ; cinquième destination.
11. Actualisations normatives au moment de l'implémentation :
    - le passage de quatre à cinq espaces ;
    - NAV-01, TAC-06, TAC-15 ;
    - BIE-06 ;
    - REP-04.

---

## 14. Risques et limites

- **Reprise volumineuse.** Si de nombreux biens portent d'anciens champs d'achat, « À classer » d'Analyse peut être long au premier usage. C'est le comportement voulu (C2-D7), à observer.
- **Bien à deux positions.** Notion nouvelle pour l'utilisateur ; le chemin de Biens figure en lecture sur la fiche d'Analyse. Observation d'usage nécessaire.
- **Enfants replacés au retrait.** Le replacement automatique vers le parent est une opération structurelle induite : signalée, non destructive, mais à observer.
- **Limites.**
  - Conception non observée en usage.
  - Le nombre réel de biens concernés par la reprise n'est pas mesuré : l'appareil n'a pas été consulté, conformément au mandat.
  - Les constats sur le code sont de niveau « implémentation présente ».

---

## 15. Actualisations documentaires

| Document | Actualisation |
|---|---|
| Blueprint V5 | §4 (note), §6.1, §8.3 et §11 : décisions C2 intégrées comme validées ; arbitrages remplacés par R1 et R2 |
| `docs/rapport-v5/README.md` | Lien vers ce rapport |
| `docs/INDEX.md`, `docs/INDEX-ARCHIVES.md` | Segments V5 seulement |
| V5-REF-05, V5-REF-05-C1, V5-REF-06 | Non modifiés (traces historiques). V5-REF-06 constatait l'absence de C2 à sa date : ce constat était exact |
| Référentiel, documents directeurs | Non modifiés |

Rien n'est commité.

---

## 16. Verdict

**Conception fonctionnelle prête sous réserve d'arbitrages résiduels explicitement identifiés : R1 (qualification d'une facture ajoutée depuis la fiche Bien) et R2 (historique des éléments immatériels terminés).**

- Aucune contradiction ne subsiste entre les décisions approuvées et les parcours documentés, **à la condition de R1**. Sans R1, C2-D2 et C2-D9 ne peuvent pas s'appliquer ensemble.
- R2 n'empêche pas la conception technique du socle. Il en conditionne seulement l'historique des immatériels.

Une fois R1 et R2 rendus et le cycle 4.1 clos, la conception technique peut être mandatée sur la base de V5-REF-05-C2 et des modalités du §13.

Aucune conception technique ni implémentation n'est engagée. Fin du mandat V5-REF-05-C2 à la livraison de ce rapport.
