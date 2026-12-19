# V5-REF-05 — Conception fonctionnelle du cinquième espace et continuité documentaire

| | |
|---|---|
| **Mandat** | V5-REF-05 |
| **Date** | 19 décembre 2026 |
| **Précédents** | Blueprint V5 ; [V5-00](v5-00-audit-faisabilite-cadrage-technique.md) ; [V5-02](v5-02-selection-technologique.md) ; [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md) à [V5-REF-04-C1](v5-ref-04-c1-requalification-metrique-securisation.md) |
| **Nature** | Conception fonctionnelle, documentaire. **Proposition soumise au propriétaire** : aucune disposition de ce rapport n'est approuvée du seul fait de sa rédaction |
| **Hors périmètre respecté** | Aucune modification du produit, du modèle de données, du schéma ni de la sauvegarde. Aucune implémentation, aucune intégration du moteur V5, aucune expérimentation. Corpus et résultats intacts. C22, V5-02 et V5-03 non engagés. Aucun module spécialisé de services ; aucun emplacement Services obligatoire. Travaux 4.1 non touchés. Aucun commit, push ni fusion |

---

## 0. Synthèse

- **Ce que représente le cinquième espace.** Les **acquisitions documentées** : ce que l'utilisateur a acquis — biens, services, abonnements, licences, autres droits —, avec les documents qui les justifient et les informations qu'ils contiennent. C'est la mémoire de **ce qui a été acquis et à quel coût**, complémentaire de Biens, qui est la mémoire de **ce que l'on possède et où**.
- **Ce qui le distinguerait des quatre autres.** Il serait le seul à représenter des éléments **sans existence matérielle** (un abonnement, une licence) et le seul à exposer la **dépense d'acquisition**, distincte de la valeur actuelle des biens (BIE-02, ACH-03 D06).
- **Forme proposée : un espace hybride.**
  - Les biens documentés y apparaissent par **projection**, comme dans Actions : même identité, aucune copie, organisation conduite depuis Biens.
  - Les acquisitions immatérielles y ont leur **identité propre**. Elles se rattachent soit à un élément de Biens (un logiciel sous l'ordinateur), soit à un regroupement propre à l'espace (par exemple « Services »), créé au besoin, jamais imposé.
- **Contradiction principale.** Le Blueprint V5 valide un cinquième espace « Analyse », défini comme **projection** des biens (§4, §7, §11). Les acquisitions immatérielles exigent une identité propre que la projection ne peut pas porter. Retenir la forme hybride remplace donc une disposition validée du Blueprint : c'est l'arbitrage A1.
- **Documents.** Le document source, les informations qu'il contient et les éléments représentés restent trois choses distinctes. Le mécanisme actuel ne permet ni le partage d'un document entre plusieurs acquisitions, ni des documents rattachés à des éléments immatériels. Le prolonger exige une décision de modèle (A5), non tranchée ici.
- **Autonomie.** Toutes les capacités essentielles — recevoir, conserver, consulter, organiser, renseigner — sont définies sans moteur d'interprétation. Le moteur V5 ne fait que **proposer**, et toute proposition attend une validation.
- **Android et Windows.** Mêmes informations, mêmes règles, même autonomie sur chaque appareil. Aucun mécanisme de synchronisation n'est présumé.
- **Avant toute intégration**, 14 arbitrages sont nécessaires (§14), dont 5 bloquants.

---

## 1. Références examinées et acquis applicables

| Référence | Statut | Apport |
|---|---|---|
| `Inventory-Philosophy.md` | Directeur | Mémoire externe active ; pertinence, progressivité, liberté ; quatre espaces autonomes et imbriqués ; pas de gestionnaire généraliste |
| `Inventory-UX-Principles.md` | Directeur | Saisie minimale et enrichissement ultérieur ; socle arborescent commun (§2 bis) ; parcours rapides et complets (§2 ter) ; stabilité géométrique |
| `Inventory-Distributed-Environment.md` | Prospectif | Téléphone comme point d'acquisition, ordinateur comme ressource (§5-6) ; distinction information / ressource documentaire (§9) ; continuité malgré l'indisponibilité d'un appareil (§10) |
| Référentiel fonctionnel permanent (copie de travail, travaux 4.1 en cours) | Normatif | IDN-01 à 04, DON-01 à 06, BIE-01 à 08, ACT-01, REL-01 à 05, ACH-03, ENV-02 à 06, INV-01 à 05, SAU-02, NAV-01/02, MSG-01, REC-02 ; V5 = orientation prospective (REP-04) |
| Blueprint V5 | Prospectif ; vision validée | §3 principes, §4 cinq espaces, §5 acquisition documentaire, §6 parcours, §7 Analyse, §8 sémantique des données, §9 limite comptable, §11 statuts, §12 bis principes computationnels et informationnels |
| V5-00 | Rapport | Socle réutilisable : documents multiples, champs d'acquisition hérités, agrégation de sous-arbre ; besoin d'un document partagé entre plusieurs biens |
| V5-01-C19 à C21 | Rapports | Les pertes portent surtout sur les **relations** : rôle plateforme ou vendeur, date de commande ou de facturation, association libellé–montant, ligne–transaction |
| V5-REF-04, V5-REF-04-C1 | Rapports | Asynchronisme, conservation et notification, intervention humaine sélective ; erreurs résiduelles de grande amplitude, par sélection d'un autre montant, parfois détectées en interne sans être communiquées |
| Code du produit | Implémentation | Voir §1.1 |

### 1.1 État réel des mécanismes documentaires et d'acquisition

Constats établis par lecture du code (niveau : implémentation présente) :

| Mécanisme | État |
|---|---|
| Documents d'un bien (`node_documents`, BIE-06) | Rattachés à **un** bien de Biens. Plusieurs par bien. PDF, JPEG, PNG, WebP, 15 Mo au plus. **Une copie privée par document et par bien.** Ouverture en lecture seule par une application externe. Enregistrement transactionnel ; balayage des copies temporaires au démarrage |
| Retrait d'un bien (perte, don, bris, vente) | Le bien passe en historique avec motif et date. Ses documents sont **conservés** |
| Suppression définitive | Réservée à un élément créé par erreur, sans enfant ni action. Elle **efface** les documents et leurs fichiers |
| Données d'achat d'un bien (`purchase_date`, `purchase_price_cents`, `purchase_place`) | Conservées, sauvegardées, **non exposées** (INV-05, RET-15) |
| Journal d'acquisition d'À acheter (`purchase_events`) | Quantité, prix visé, **prix payé**, destination. Le prix payé n'est jamais recopié dans la valeur (ACH-03 D06). Consultable dans un écran d'historique |
| Valorisation (BIE-02) | Estimation actuelle ; « aucune » distincte de 0 $ |
| Projection (Actions, ACT-01, REL-03) | Éléments affichés sous le parent du bien, par identité ; organisation conduite depuis Biens |

### 1.2 Dispositions déjà établies, à préserver

- **Blueprint, validé :**
  - une seule application ; usage facultatif des espaces ;
  - association au bien existant ; documents multiples ;
  - extraction, correction et confirmation ;
  - conservation du document même sans interprétation ;
  - valeur actuelle distincte du prix d'acquisition ;
  - facture multi-articles traitée article par article, sans dupliquer le document ni attribuer le total à chaque bien ;
  - pas de comptabilité générale.
- **Référentiel :**
  - fiche Bien préservée (FIC-01 §3) ;
  - unicité des noms de biens (LIN-02) ;
  - pas de bien simple sous la racine (BIE-08) ;
  - actions rattachées aux seuls biens (DON-03) ;
  - pas de date métier exposée (INV-01) ;
  - local et hors ligne (INV-04) ;
  - écriture par le moteur (INV-02) ;
  - socle arborescent commun (IDN-03).

---

## 2. Nature et finalité du cinquième espace

### 2.1 Raison d'être

**Proposition.** Le cinquième espace conserve la mémoire des **acquisitions** :
- ce qui a été acquis ;
- quand, auprès de qui et à quel coût ;
- sur la foi de quels documents.

Il répond aux besoins identifiés par le Blueprint :
- retrouver un justificatif ;
- connaître les coûts et les taxes ;
- préparer des informations pour une garantie, une assurance ou un comptable.

Il ne crée aucune obligation : un utilisateur qui ne s'en sert pas perd seulement ce qu'il apporte (Blueprint §3.2).

### 2.2 Périmètre

| Nature | Représentation proposée | Identité |
|---|---|---|
| **Bien associé à un document d'acquisition** | Projection du bien de Biens, avec ses acquisitions et documents | Celle du bien (Biens) |
| **Service ponctuel** (réparation, installation, livraison facturée seule) | Élément immatériel, ou simple acquisition rattachée à un bien existant (« Réparation de l'ordinateur ») | Propre au cinquième espace, ou acquisition sans élément |
| **Abonnement** (logiciel, hébergement, télécommunications) | Élément immatériel durable qui reçoit des acquisitions successives | Propre |
| **Licence, droit d'utilisation** | Élément immatériel, rattachable au bien qui l'utilise | Propre |
| **Autre acquisition immatérielle** (formation, billet, adhésion) | Élément immatériel ou acquisition seule | Propre |
| **Frais accessoires** (livraison, frais de service, consigne, taxes) | Lignes de l'acquisition, sans élément propre | Aucune |
| **Document couvrant plusieurs acquisitions de natures différentes** | Un seul document, plusieurs lignes, chacune associée selon sa nature | Le document reste unique |

### 2.3 Documents ne correspondant pas directement à une acquisition

- **Manuel, garantie, contrat, attestation.** Ils s'associent à l'élément qu'ils concernent (bien ou élément immatériel) comme **documents associés**, distincts des justificatifs d'acquisition. Pour un bien, c'est le prolongement direct de BIE-06.
- **Document reçu sans association.** Il attend dans une **zone de réception** transitoire (§5.1) jusqu'à ce que l'utilisateur l'associe ou l'écarte. Cette zone n'est pas une bibliothèque permanente.
- **Exclusions.** Inventory ne devient pas un gestionnaire de documents. Un document sans rapport avec la vie matérielle ou les acquisitions n'a pas vocation à y être conservé.

### 2.4 Limites

- **Pas de comptabilité.** Pas d'écritures, de déclarations, d'amortissements ni de déductibilité (Blueprint §9). Une taxe payée n'est pas présumée récupérable.
- **Pas de gestion administrative spécialisée.** Pas d'échéancier de paiements, de suivi de contrats ni de rapprochement bancaire. Pas de module « services ».
- **Pas de mode entreprise.** Les capacités sont universelles.

---

## 3. Relations avec les quatre espaces existants

### 3.1 Principes

| Principe | Règle proposée |
|---|---|
| Identité unique d'un bien | Le bien reste défini dans Biens. Le cinquième espace le **projette** par identité, comme Actions (ACT-01, REL-03). Renommer ou déplacer le bien dans Biens se répercute ; aucune copie |
| Pas d'assimilation d'un service à un bien | Un service, un abonnement ou une licence n'est jamais un bien de Biens ; aucun élément fictif n'y est créé |
| Rattachement sans dénaturation | Un élément immatériel peut être **rattaché** à un élément de Biens (logiciel sous l'ordinateur, internet sous « Maison ou appartement »). Ce rattachement n'apparaît **que** dans le cinquième espace : Biens n'en est pas modifié |
| Réutilisation | Socle arborescent, sélecteur de position, indicateurs, messages et sauvegarde sont réutilisés (§11) |

### 3.2 Par espace

| Espace | Relation proposée |
|---|---|
| **Biens** | Un document d'acquisition associé à un bien le fait apparaître dans le cinquième espace. Les documents existants des biens (BIE-06) en sont la continuité : ils y restent visibles sans changer. Un bien acquis peut être créé depuis une acquisition, par le parcours de création existant (Blueprint §8.2) |
| **Stock** | Une ligne de facture peut concerner un produit de Stock (épicerie, fournitures). Proposition : association **informative**, sans modifier le niveau, qui reste sous le contrôle de l'utilisateur (STO-01). L'éligibilité est à arbitrer (A7 ; Blueprint §11 « à arbitrer ») |
| **À acheter** | Une acquisition faite depuis À acheter (ACH-03) enregistre déjà le prix payé (`purchase_events`). Elle constituerait une acquisition du cinquième espace, sans document au départ, à laquelle un justificatif peut s'ajouter. Le besoin ne dépend pas du cinquième espace |
| **Actions** | Inchangé. Les actions restent rattachées aux biens (DON-03). Une action portant sur un service (« Résilier l'abonnement ») n'est pas proposée : ce serait une extension de DON-03, à décider séparément (A9) |

### 3.3 Conséquences

| Domaine | Conséquence proposée |
|---|---|
| **Fiches** | La fiche Bien reste identique (FIC-01 §3). Une fiche propre aux éléments immatériels et aux acquisitions est nécessaire. Elle reprend la grammaire des fiches existantes : champs facultatifs, validation sans modification sans écriture, validation en une transaction |
| **Agrégations financières** | Le cinquième espace agrège la **dépense d'acquisition** : montant payé, taxes si connues. Biens continue d'agréger la **valeur actuelle**. Aucune mesure n'alimente l'autre. Un montant absent n'est jamais compté comme 0 $. Le total d'une facture n'est jamais attribué à chacune de ses lignes |
| **Déplacements** | Biens projetés : déplacés depuis Biens seulement, comme en Actions (ACT-05). Éléments immatériels et regroupements propres : déplaçables dans le cinquième espace, y compris pour les rattacher à un bien projeté |
| **Suppressions** | Supprimer un document, dissocier un document, supprimer une acquisition et supprimer un élément sont quatre opérations distinctes. Supprimer un élément ne supprime pas un document partagé avec d'autres acquisitions (§5.6, A6) |
| **Retrait d'un bien** | Ses acquisitions et documents restent consultables : la dépense a eu lieu. La présentation des biens retirés dans le cinquième espace est à arbitrer (A6) |

---

## 4. Organisation progressive

### 4.1 Arborescence

L'arborescence du cinquième espace réunirait :
- **la structure de Biens utile** : les biens documentés et leurs ancêtres, projetés ;
- **des regroupements propres**, de nature non matérielle, créés par l'utilisateur ou proposés au besoin ;
- **les éléments immatériels**, sous un élément de Biens projeté ou sous un regroupement propre.

Les ancêtres purement structurels de Biens n'apparaissent que s'ils portent une acquisition, comme les emplacements dans Actions.

### 4.2 Emplacement « Services » proposé au besoin

- **Quand il apparaît.** Lors de la **première** acquisition immatérielle sans rattachement pertinent, Inventory propose de la ranger dans un regroupement « Services », créé pour l'occasion.
- **Ce qu'il n'est pas.** Il n'existe pas à l'initialisation. Il n'est pas obligatoire. Ce n'est pas une catégorie permanente : c'est un regroupement ordinaire.
- **Statut.** Il est **réel mais non confirmé**, avec le titre en italique, selon le mécanisme existant de confirmation progressive (ENV-06). Il est confirmé par une intervention effective de l'utilisateur.
- **Liberté de l'utilisateur.** Il peut conserver « Services », le renommer, le déplacer ou le supprimer. Il peut créer plusieurs regroupements (« Logiciels », « Maison », « Atelier »). Il peut rattacher un service à un bien existant.
- **Après suppression.** Si l'utilisateur a supprimé « Services », Inventory ne le recrée pas silencieusement. L'acquisition suivante sans rattachement propose une position, que l'utilisateur choisit. C'est la même règle que la constitution unique d'ENV-02 ; à confirmer (A4).

### 4.3 Respect de l'organisation existante

- **Rattachement par identité.** Une acquisition ultérieure cherche l'élément concerné **par identité**, où qu'il soit dans l'arborescence : un abonnement déplacé sous l'ordinateur est retrouvé sous l'ordinateur. C'est la logique d'identité d'ENV-03, pas la position.
- **Aucune réorganisation automatique.** Aucune taxonomie imposée.
- **Présélection de position.** Pour un élément nouveau, elle suit ENV-04 : elle propose et ne remplace jamais un choix.

---

## 5. Cycle de vie documentaire

### 5.1 Trois couches distinctes

| Couche | Contenu | Règle |
|---|---|---|
| **Document source** | Fichier reçu, conservé à l'identique | Il ne dépend jamais de son interprétation. Il n'est jamais modifié |
| **Informations du document** | Valeurs lues, proposées ou saisies (commerçant, date, lignes, montants, taxes), chacune avec sa provenance et son état (§8.2) | Elles sont révisables sans toucher au document |
| **Éléments d'Inventory** | Biens, éléments immatériels, acquisitions | Ils sont créés ou enrichis seulement par validation de l'utilisateur |

### 5.2 Étapes

| Étape | Comportement proposé |
|---|---|
| **Réception** | Le document arrive : depuis un élément (prolongement du bouton Documents), dans la zone de réception de l'espace, ou par partage Android, piste du Blueprint §5.1 non arrêtée. Il est conservé aussitôt |
| **Conservation** | Copie fidèle, indépendante de toute interprétation (BIE-06). Un document non interprétable reste un justificatif valable |
| **Consultation** | Toujours possible, y compris pendant la validation d'une proposition (§8.4) |
| **Association** | À une acquisition existante ou nouvelle. Une facture peut concerner **plusieurs** acquisitions ou lignes. Le document reste unique et accessible depuis chaque élément concerné (Blueprint §8.2) |
| **Enrichissement progressif** | Les informations se complètent dans le temps : saisie manuelle maintenant, proposition V5 plus tard, correction ensuite. Une information saisie par l'utilisateur n'est jamais écrasée par une interprétation ultérieure |
| **Correction des associations** | Dissocier une ligne d'un élément pour l'associer à un autre, sans perdre ni le document ni les informations de la ligne |
| **Retrait, suppression, réorganisation** | Voir §5.6 |

### 5.3 Document à plusieurs biens, services et frais

**Exemple :** une facture contient un ordinateur, une licence logicielle, une installation, des frais de livraison et des taxes. Elle est traitée **ligne par ligne**, dans l'ordre du document (Blueprint §8.2) :
- **l'ordinateur** : association à un bien existant, ou création d'un bien par le parcours existant ;
- **la licence** : élément immatériel, proposé sous l'ordinateur s'il vient d'être associé ;
- **l'installation** : acquisition de service rattachée à l'ordinateur, sans élément durable ;
- **la livraison et les taxes** : lignes de l'acquisition, non ventilées sauf si le document les ventile explicitement ;
- **une ligne non pertinente** : elle reste sans association.

Le total de la facture reste celui de la facture. Il n'est jamais additionné une fois par élément.

### 5.4 Documents récurrents

Voir §6.

### 5.5 Doublons

| Cas | Comportement proposé |
|---|---|
| Même fichier, octet pour octet, reçu deux fois | Signalé ; le document existant est proposé ; aucune seconde copie sans choix explicite |
| Même facture sous une autre forme (PDF du commerçant et impression d'un courriel) | **Doublon probable** si commerçant, date, total et numéro de facture coïncident. Il est signalé et jamais fusionné automatiquement. L'utilisateur choisit : rattacher à la même acquisition comme second document, ou écarter |
| Deux factures réellement distinctes et semblables (deux mois d'abonnement) | Ce ne sont pas des doublons : ce sont deux acquisitions successives du même élément (§6) |

La V2 a abandonné la déduplication des photos (BIE-05). La détection proposée ici ne concerne que les documents. C'est un besoin nouveau (A11).

### 5.6 Retrait, suppression et réorganisation

| Opération | Comportement proposé |
|---|---|
| **Retrait d'un bien** (vente, don, perte, bris) | Le bien passe en historique, comme aujourd'hui. Ses acquisitions et documents restent consultables |
| **Suppression définitive d'un bien** (créé par erreur) | Aujourd'hui, elle efface ses documents. Demain, un document partagé avec d'autres acquisitions **ne doit pas** être effacé. Les lignes associées deviennent non associées ; le document est conservé. Avertissement explicite (A6) |
| **Suppression d'un élément immatériel** | Même règle : les acquisitions et documents sont conservés ou supprimés explicitement, jamais par effet de bord |
| **Dissociation d'un document** | Le document reste conservé tant qu'une autre association ou la zone de réception le référence |
| **Suppression d'un document** | Elle est explicite et confirmée. Les informations qui en proviennent restent, avec la mention que leur source n'est plus disponible ; leur suppression est à arbitrer |
| **Déplacement ou renommage** | Aucun effet sur les documents ni sur les acquisitions. Les associations portent sur l'identité |

---

## 6. Acquisitions récurrentes

### 6.1 Représentation

Un **élément** (abonnement, service d'hébergement, ligne téléphonique) a une identité durable. Il reçoit des **acquisitions successives**, chacune avec :
- son document ;
- sa date et sa période si elle est indiquée ;
- son montant et ses lignes.

Cela préserve :
- l'identité de l'élément : une seule ligne dans l'arborescence ;
- l'historique documentaire : chaque facture reste consultable ;
- les informations propres à chaque acquisition et les différences entre elles (hausse de prix, changement de forfait) ;
- la liberté d'organisation : l'élément reste où l'utilisateur l'a placé.

Une nouvelle facture ne crée donc pas un nouvel élément identique.

### 6.2 Enrichir ou créer

| Situation | Proposition par défaut |
|---|---|
| Même fournisseur, même service, même compte ou contrat | **Enrichir** l'élément existant |
| Même fournisseur, contrat ou compte différent (deuxième ligne mobile, licence d'un autre poste) | **Créer** un élément distinct |
| Changement de forfait chez le même fournisseur | Enrichir. Le changement apparaît dans les acquisitions successives |
| Achat répété d'un bien identique | Nouvelle acquisition. Le bien est un bien distinct ou une quantité supplémentaire, selon le choix de l'utilisateur. LIN-02 interdit deux biens actifs homonymes : interaction avec OUV-09, à arbitrer (A13) |
| Incertitude | L'élément le plus probable est proposé, avec une alternative « créer un élément distinct ». **Aucune fusion silencieuse** (ACH-03) |

---

## 7. Fonctionnement autonome, sans interprétation automatisée

Toutes les capacités suivantes sont définies **sans** moteur V5 :

| Capacité | Mécanisme |
|---|---|
| Recevoir, conserver un document | Prolongement de BIE-06 ; zone de réception |
| Consulter | Lecteur externe actuel ; aperçu interne à arbitrer (A8) |
| Créer une acquisition, un élément immatériel | Fiche, création rapide par triple clic, sélecteur de position |
| Renseigner commerçant, date, montant, lignes | Saisie manuelle facultative ; seuls les champs utiles sont demandés |
| Associer, corriger, dissocier | Fiche de l'acquisition ; parcours complet et raccourcis (IDN-04) |
| Organiser | Socle arborescent ; regroupements propres ; déplacements |
| Consulter les dépenses agrégées | Mesure de la zone B de l'arbre, agrégée par branche |

- **Principe.** L'automatisation **enrichit** ces parcours sans les conditionner (Blueprint §3.4). Une proposition V5 remplit la même fiche que la saisie manuelle.
- **Continuité.** Les données saisies à la main et celles proposées par V5 puis validées sont les mêmes données, soumises aux mêmes règles. Seule leur provenance diffère (§8.2).

---

## 8. Réception des résultats d'interprétation V5

### 8.1 Cycle d'une proposition

| État | Comportement |
|---|---|
| **En traitement** | L'utilisateur continue d'utiliser Inventory. Le document est déjà conservé et consultable |
| **Prête** | Une notification signale qu'un résultat est disponible. La proposition est conservée jusqu'à sa consultation, même si l'application est fermée |
| **Consultée, en validation** | La proposition est présentée ligne par ligne, avec le document source accessible |
| **Validée, entièrement ou partiellement** | Seules les lignes validées deviennent des données d'Inventory. Les autres restent en attente ou sont écartées |
| **Écartée** | Le document reste conservé ; aucune donnée n'est intégrée |
| **Échec ou abandon du traitement** | Le document reste conservé. Le parcours manuel reste disponible, sans perte |

**Emplacement proposé.** Les propositions en attente sont signalées en tête du cinquième espace, par une entrée visible seulement si elle n'est pas vide. Ce modèle est celui de l'emplacement « À classer » (DON-05). La cloche des rappels n'est pas utilisée : son ensemble d'attention est défini par RAP-04 et ne doit pas recevoir une seconde règle. Le canal de notification exact est à arbitrer (A10).

### 8.2 États d'une information

| État | Définition | Présentation |
|---|---|---|
| **Établie** | Lue dans le document, sans conflit détecté | Valeur affichée normalement ; la source (passage du document) est consultable |
| **Calculée** | Déduite d'autres valeurs (sous-total recalculé, taxe par différence) | Marquée comme calculée, avec la règle utilisée ; jamais présentée comme lue |
| **Incertaine** | Plusieurs candidates, conflit interne, rôle ambigu, faible confiance | Marquée ; les candidates sont montrées avec leur rôle (total, sous-total, dépôt) et leur passage source. Un conflit détecté est **toujours** communiqué |
| **Absente** | Non trouvée dans le document | Champ vide, signalé comme absent. Jamais 0 $ (BIE-02) |
| **Corrigée ou saisie par l'utilisateur** | Valeur fournie par l'utilisateur | Elle prime. Elle n'est pas remplacée par une réinterprétation ultérieure |

**Justification par les résultats V5.** V5-REF-04-C1 montre que les erreurs résiduelles consistent à retenir un autre montant du document (sous-total, dépôt), et que l'une d'elles était détectée en interne sans être communiquée. La présentation du rôle et de la source vise précisément ces cas : la vérification ne doit pas exiger de relire tout le document.

### 8.3 Situations particulières

- **Résultat partiel.** Les informations établies sont présentées, les absentes sont signalées. L'utilisateur peut valider ce qui est établi, compléter ce qui manque ou laisser en attente. **L'intervention est demandée seulement pour ce qui manque et qui est nécessaire** : le commerçant ou la date peuvent rester absents ; le rattachement d'une ligne exige une décision.
- **Plusieurs acquisitions.** Les lignes sont proposées une à une (§5.3). Chaque ligne affiche le rattachement suggéré : bien ou élément existant trouvé par identité, ou création. Rien n'est imposé.
- **Rattachement à un élément existant.** Il est proposé avec son chemin (« Bureau › Ordinateur »). L'utilisateur confirme, choisit un autre élément ou crée un élément distinct.

### 8.4 Consultation du source pendant la validation

Le document doit rester consultable pendant la validation, sans perdre la saisie en cours. Le lecteur externe actuel fait sortir de l'application. Un aperçu interne, ou au moins l'extrait du passage concerné, serait nécessaire. Cela contredit la disposition « pas de lecteur interne » de BIE-06 : arbitrage A8.

### 8.5 Hors périmètre

Le moteur, ses modèles, ses algorithmes et son lieu d'exécution ne sont pas définis ici.

---

## 9. Continuité ergonomique

| Aspect | Proposition |
|---|---|
| **Navigation arborescente** | Socle commun : indentation, ouverture, compactage des chemins, compteurs, identité au déploiement. Aucun second moteur (IDN-03) |
| **Densité** | Une ligne par élément. Zone B : dépense agrégée. Sous-ligne : dernière acquisition (date, commerçant), icône document |
| **Fiches** | Fiche Bien inchangée. Fiche d'élément immatériel et fiche d'acquisition dans la même grammaire. Champs facultatifs |
| **Consultation des documents** | Depuis la sous-ligne et la fiche, comme BIE-06 |
| **Création, modification** | Triple clic pour un élément frère, `+` pour la fiche complète, crayon de la sous-ligne (TAC-11, IDN-04) |
| **Déplacements, rattachements** | Appui long sur les éléments propres ; biens projetés non déplaçables mais pouvant recevoir un élément déposé. Comportement nouveau par rapport à Actions, qui n'a aucun déplacement (A3) |
| **Propositions en attente** | Entrée de tête visible si elle n'est pas vide (§8.1). L'élément créé par validation sans ouverture de sa fiche porte l'indicateur de fiche non consultée (DON-06) |
| **Consultation, modification, validation** | Trois modes distincts. La validation d'une proposition est un parcours explicite, jamais un effet de la consultation |

**Besoins spécifiques justifiés par la nature documentaire :**
- la zone de réception et la liste des propositions ;
- la provenance et l'état de chaque information ;
- l'aperçu du document pendant la validation ;
- les acquisitions successives d'un même élément.

**Navigation entre espaces.** NAV-01 prévoit quatre destinations. Une cinquième modifie la barre de navigation, la portée du pouce et le balayage d'espace (TAC-15) : arbitrage A10.

---

## 10. Continuité Android–Windows

**Dispositions communes proposées :**
1. Les mêmes informations : documents, acquisitions, éléments, associations, états des informations et propositions.
2. Les mêmes règles : identité unique des biens, pas d'élément fictif dans Biens, « absent » distinct de 0 $, dépense distincte de la valeur, validation avant intégration, aucune fusion silencieuse.
3. L'autonomie de chaque appareil : tout le fonctionnement essentiel (§7) est disponible sans moteur V5 et sans autre appareil.
4. L'indépendance entre la connaissance et le document original. Les informations validées restent utiles si l'original n'est pas disponible sur cet appareil (Distributed-Environment §9-10). L'indisponibilité est signalée comme telle, jamais confondue avec une disparition.
5. Des identités stables et indépendantes de l'appareil. Une proposition V5 est une proposition, quel que soit l'appareil qui l'a calculée.

- **Android** est le premier environnement d'intégration envisagé. Le téléphone reste le point d'acquisition naturel : photo, partage, réception au moment de l'achat.
- **Windows** pourrait accueillir les mêmes capacités, avec une ergonomie adaptée (grand écran, consultation côte à côte du document et de la proposition) et une puissance de calcul complémentaire (V5-REF-03).
- **Non présumé :** synchronisation, protocole, serveur, architecture distribuée (REP-01, REP-02 restent reportés).

---

## 11. Mécanismes existants réutilisables

| Mécanisme | Référence | Usage proposé |
|---|---|---|
| Socle arborescent, gestes, session, compactage | IDN-03, ARB-*, TAC-* | Arborescence du cinquième espace |
| Projection par identité | ACT-01, REL-03 | Biens documentés |
| Groupe système visible s'il n'est pas vide, en tête | DON-05 | Propositions en attente, zone de réception |
| Élément réel non confirmé, titre en italique | ENV-06 | « Services » proposé au besoin |
| Fiche non consultée | DON-06 | Éléments créés par validation |
| Identité plutôt que position | ENV-03 | Rattachement des acquisitions ultérieures |
| Présélection de position | ENV-04 | Position d'un élément nouveau |
| Stockage fidèle et transactionnel des documents | BIE-06, D09-37 | Conservation des documents |
| « Aucune » distincte de 0 $ | BIE-02 | Information absente |
| Prix payé distinct de la valeur ; journal d'acquisition | ACH-03 D06, `purchase_events` | Dépense d'acquisition ; continuité avec À acheter |
| Données d'achat héritées des biens | INV-05 | À reprendre sans perte comme acquisition simple |
| Validation sans modification, validation en une transaction | FIC-01 §1-2 | Fiches nouvelles |
| Bulle d'information | MSG-01 | Erreurs et succès spéciaux |
| Historique des retraits | REC-02 | Biens retirés et leurs acquisitions |
| Sauvegarde des médias | SAU-02 | Documents et informations |
| Parcours rapides et complets | IDN-04 | Toutes les capacités nouvelles |

---

## 12. Besoins fonctionnels nouveaux

1. Les notions d'**acquisition**, de **ligne d'acquisition** et d'**élément immatériel**.
2. Le **document partagé** entre plusieurs acquisitions et éléments, et le document associé à un élément immatériel.
3. La **zone de réception** des documents non associés, et la liste des **propositions** en attente.
4. La **provenance et l'état** de chaque information (§8.2).
5. Les **regroupements propres** au cinquième espace.
6. Les **acquisitions successives** d'un même élément, avec leurs critères d'enrichissement.
7. La **détection des doublons** de documents.
8. L'**aperçu** du document pendant la validation.
9. La **mesure de dépense** agrégée par branche, et plus tard par période.
10. La **notification** d'un résultat prêt, distincte des rappels.
11. La **réception par partage** et l'**importation multiple**, pistes du Blueprint à confirmer.

Chacun exige une conception technique et, pour les points 1, 2 et 4, une évolution du schéma et de la sauvegarde, sous mandat.

---

## 13. Contradictions, limites et risques

### 13.1 Contradictions avec des dispositions existantes

| Disposition | Contradiction | Traitement |
|---|---|---|
| Blueprint §4, §7, §11 : cinquième espace « Analyse », **projection** des biens, « ni un inventaire parallèle » ; statut **validé** | Les éléments immatériels ont une identité propre, que la projection ne peut pas porter | A1. Ce n'est pas un inventaire parallèle des biens, mais ce n'est plus une projection pure |
| Philosophy, référentiel (NAV-01, matrice, IDN-03) : **quatre** espaces | Un cinquième espace exigera, à l'implémentation, une actualisation normative | Hors de ce mandat ; consigné |
| BIE-06 : documents réservés aux biens ; une copie par bien ; suppression avec le bien ; pas de lecteur interne | Documents partagés, documents d'éléments immatériels, conservation après suppression, aperçu | A5, A6, A8 |
| LIN-02, OUV-09 : unicité des noms de biens, pas d'association à un homonyme | Achats répétés de biens identiques depuis une facture | A13 |
| INV-01 : pas de date métier | Les dates d'acquisition sont informatives (ce ne sont pas des échéances). Des dates de renouvellement ou d'expiration s'en approcheraient | A9 |
| DON-03 : actions sur les seuls biens | Pas d'action sur un service | A9, sans extension proposée |

### 13.2 Limites

- **Conception non qualifiée.** Aucune observation d'usage réel : l'utilisateur pilote du Blueprint §10 n'a pas été observé.
- **Interprétation non qualifiée sur documents indépendants.** Les résultats V5 sur documents réels restent sur de petits échantillons contaminés (V5-REF-04 §8). La réception des propositions est conçue pour des résultats imparfaits.
- **Abonnements et télécommunications non expérimentés.** Les campagnes V5 portent sur des reçus et factures d'achat.

### 13.3 Risques

- **Dérive vers la gestion administrative** : échéanciers, contrats, budgets. Garde-fou : §2.4.
- **Alourdissement de la fiche Bien ou de Biens.** Garde-fou : tout se passe dans le cinquième espace (Blueprint §3.3).
- **Second moteur arborescent** pour l'espace hybride. Garde-fou : IDN-03 ; une source de données distincte justifie un contrôleur, pas un moteur.
- **Confiance excessive dans les propositions.** Garde-fou : états des informations, validation obligatoire.
- **Croissance du stockage sur le téléphone.** Distributed-Environment §8 ; sans mécanisme présumé.

---

## 14. Arbitrages nécessaires avant toute implémentation

| N° | Question | Recommandation | Bloquant |
|---|---|---|---|
| **A1** | Retenir un cinquième espace **hybride** (biens projetés et éléments immatériels propres), en remplacement de la projection pure du Blueprint | Oui | **Oui** |
| **A2** | Nom de l'espace : « Analyse » (Blueprint), « Acquisitions » ou autre | « Acquisitions ». L'exploitation (filtres, extractions) devient une fonction de l'espace | **Oui** |
| **A3** | Regroupements propres et déplacement des éléments immatériels dans l'espace, y compris le dépôt sous un bien projeté | Oui ; biens projetés non déplaçables | **Oui** |
| **A4** | « Services » proposé au besoin, non confirmé, jamais recréé après suppression | Oui | Non |
| **A5** | Document **partagé** entre acquisitions et éléments, au lieu d'une copie par bien ; documents d'éléments immatériels | Oui, sous mandat de conception technique (schéma et sauvegarde) | **Oui** |
| **A6** | Conservation des documents et acquisitions après retrait ou suppression d'un élément ; présentation des biens retirés | Conserver ; supprimer seulement explicitement | **Oui** |
| **A7** | Lignes concernant Stock : association informative sans effet sur le niveau, ou hors périmètre | Hors périmètre au départ ; association informative plus tard | Non |
| **A8** | Aperçu interne du document pendant la validation, en dérogation à BIE-06 | Aperçu limité à la validation | Non, pour le fonctionnement autonome |
| **A9** | Dates de renouvellement ou d'expiration ; actions sur les services | Pas d'agenda. Dates conservées comme informations du document. Pas d'extension de DON-03 sans nouvelle décision | Non |
| **A10** | Cinquième destination de la barre de navigation ; canal de notification des propositions | À concevoir avec une maquette ; notification Android distincte des rappels | Non |
| **A11** | Détection des doublons de documents | Signaler, jamais fusionner | Non |
| **A12** | Taxes et frais : non ventilés sauf ventilation explicite du document | Oui (Blueprint §8.2) | Non |
| **A13** | Achats répétés de biens identiques face à LIN-02 et OUV-09 | Proposer quantité ou bien distinct au nom différencié ; traiter OUV-09 dans le même arbitrage | Non |
| **A14** | Calendrier : intégration Android après clôture de 4.1 et validation de cette conception, puis conception technique (V5-03 ou mandat dédié) | Oui | — |

---

## 15. Scénarios fonctionnels

| N° | Scénario | Comportement attendu | Informations préservées | Relations entre espaces | Décisions restantes |
|---|---|---|---|---|---|
| S1 | **Bien existant, facture associée** | Depuis le bien (Documents) ou depuis la zone de réception, la facture est associée au bien. Une acquisition est créée (date, commerçant, prix payé si renseigné ou validé). Le bien apparaît dans le cinquième espace sous ses ancêtres | Valeur actuelle intacte ; fiche Bien inchangée ; document conservé à l'identique | Biens → cinquième espace par projection | A5 |
| S2 | **Nouvelle acquisition d'un bien** | Depuis une facture, la ligne propose de créer un bien. La fiche de création existante est préremplie (nom), avec la position présélectionnée (ENV-04). L'acquisition est liée au nouveau bien | Prix payé distinct de la valeur (« aucune » par défaut) ; LIN-02 respectée | Cinquième espace → Biens (création par le parcours existant) | A13 |
| S3 | **Première facture de service, sans emplacement** | La ligne est reconnue comme service, ou indiquée comme telle par l'utilisateur. Inventory propose un élément immatériel dans « Services », créé non confirmé. L'utilisateur peut choisir une autre position | Aucun élément dans Biens ; « Services » librement modifiable | Aucune | A1, A3, A4 |
| S4 | **Service déplacé sous un ordinateur** | Appui long, puis dépôt sur l'ordinateur projeté. Le service se rattache à l'ordinateur. « Services » est confirmé ou supprimé au choix de l'utilisateur | Identité du service ; ses acquisitions et documents | Rattachement visible dans le cinquième espace seulement ; Biens inchangé | A3 |
| S5 | **Nouvelle facture du même service** | L'élément est retrouvé par identité **sous l'ordinateur** et proposé ; l'utilisateur confirme. Une acquisition s'ajoute | Une seule ligne d'élément ; historique des deux factures ; différences de montant visibles | Aucune | Critères d'identité (§6.2) |
| S6 | **Facture de plusieurs biens et services** | Traitement ligne par ligne (§5.3) : biens associés ou créés, licence sous l'ordinateur, installation rattachée, frais et taxes au niveau de la facture | Document unique, accessible depuis chaque élément ; total non dupliqué ; taxes non ventilées sans base | Biens, cinquième espace, et Stock si A7 | A5, A12, A7 |
| S7 | **Facture reçue sans interprétation** | Le document est conservé dans la zone de réception ou sur l'élément. L'utilisateur crée l'acquisition à la main, avec les champs qu'il juge utiles, ou la laisse non renseignée | Document justificatif ; aucune information inventée | Selon l'association | Aucune |
| S8 | **Proposition contenant des informations incertaines** | Notification, puis validation. Le total incertain est montré avec ses candidates (total ou sous-total) et leur passage source ; l'utilisateur choisit ou corrige | Provenance « corrigée par l'utilisateur » ; document intact | Selon les lignes | A8 |
| S9 | **Proposition partielle nécessitant une intervention** | Les valeurs établies sont validées. La valeur manquante nécessaire (rattachement d'une ligne) est demandée ; les absentes non nécessaires restent absentes. Le reste peut attendre | Proposition conservée jusqu'à validation ; « absent » distinct de 0 $ | Selon les lignes | — |
| S10 | **Document reçu plusieurs fois** | Fichier identique : le document existant est signalé et proposé. Même facture sous une autre forme : doublon probable signalé ; choix entre second document de la même acquisition ou abandon | Aucune acquisition ni dépense en double | — | A11 |
| S11 | **Suppression ou réorganisation d'un élément associé à des documents** | Déplacement ou renommage : aucun effet sur les documents. Retrait d'un bien : acquisitions et documents conservés. Suppression définitive : documents partagés conservés, lignes dissociées, avertissement explicite | Documents et dépenses passées | Biens → cinquième espace | A6 |

---

## 16. Actualisations documentaires

| Document | Actualisation | Statut |
|---|---|---|
| Blueprint V5 | Note au §4 et lignes au §11 : conception du cinquième espace proposée par V5-REF-05, **non approuvée** ; projection pure à réexaminer (A1) | Réalisée, sans changer le statut des dispositions validées |
| `docs/rapport-v5/README.md` | Lien vers ce rapport | Réalisée |
| `docs/INDEX.md`, `docs/INDEX-ARCHIVES.md` | Segments V5 seulement (inventaire des rapports) | Réalisée ; non commitée, comme tout le mandat |
| Référentiel fonctionnel | Aucune : V5 y reste une orientation prospective (REP-04). L'actualisation normative viendra avec une décision approuvée et un mandat d'implémentation | Non requise |
| Documents directeurs | Aucune | Non requise |

---

## 17. Verdicts

| Objet | Verdict |
|---|---|
| Cohérence avec l'identité d'Inventory | **Cohérente sous conditions.** Mémoire externe des acquisitions, sans obligation, sans comptabilité ni gestion administrative. Conditions : A1 et le garde-fou du §2.4 |
| Continuité avec les quatre espaces | **Assurée dans la conception.** Projection des biens sans duplication, aucun élément fictif dans Biens, fiche Bien et espaces existants inchangés. La relation avec Stock reste à arbitrer (A7) |
| Représentation des acquisitions immatérielles | **Définie** (éléments propres, rattachement libre, « Services » au besoin). Dépend d'A1 et d'A3 |
| Continuité documentaire | **Définie fonctionnellement** (trois couches, cycle complet, doublons, suppressions). Exige un modèle de document partagé (A5) et une politique de conservation (A6) |
| Autonomie sans moteur d'interprétation | **Complète dans la conception** : toutes les capacités essentielles sont définies sans V5 |
| Préparation à la réception des résultats V5 | **Préparée** : cycle des propositions, cinq états de l'information, résultats partiels, lignes multiples, consultation du source. L'aperçu reste à arbitrer (A8) |
| Continuité Android–Windows | **Principes établis**, sans mécanisme présumé |
| Préparation d'une intégration Android | **Non prête tant que les arbitrages bloquants ne sont pas rendus** (A1, A2, A3, A5, A6). Ensuite, une conception technique sera nécessaire (modèle, schéma, sauvegarde, interface), après la clôture de 4.1 |

Cette conception est une proposition. Aucune conception technique ni implémentation n'est engagée. Fin du mandat V5-REF-05 à la livraison de ce rapport.
