# Inventory V5 — Blueprint

**Orientation : acquisition documentaire numérique, interprétation informationnelle et exploitation dans Analyse**  
**Date : 6 décembre 2026** · **Révision ciblée : 7 décembre 2026 (V5-02)** · **Ajout : 19 décembre 2026 (V5-REF-04, §12 bis ; mesure stricte V5-REF-04-C1)**  
**Statut : vision fonctionnelle validée — sélection technologique documentaire proposée (V5-02) — conception détaillée à venir**

## 1. Résumé directeur

Inventory V5 prolonge la mémoire externe active de la vie matérielle en permettant d'acquérir, de conserver et d'exploiter les informations contenues dans les documents associés aux éléments de l'inventaire.

Le **périmètre technologique actif** de V5 est recentré sur les **documents numériques contenant du texte directement exploitable** (notamment PDF texte), leur interprétation structurée et leur exploitation. La reconnaissance visuelle des biens, l'extraction depuis les images et l'OCR sont des capacités **reportées** : orientations possibles non abandonnées, mais hors sélection technologique active de V5 (voir `docs/rapport-v5/v5-02-selection-technologique.md`).

L'utilisateur peut joindre plusieurs documents à un bien, notamment des factures, reçus et fichiers numériques. Lorsque leur contenu textuel peut être interprété, Inventory propose des informations structurées que l'utilisateur vérifie, corrige et confirme. Le bien concerné entre alors dans Analyse, où il conserve son identité et sa position de Biens sans être dupliqué. Analyse accueille aussi, dans une organisation qui lui est propre, les acquisitions immatérielles : services, abonnements, licences (V5-REF-05-C1, V5-REF-06-C1). La conservation d'un justificatif reste utile même sans interprétation.

La richesse documentaire et analytique ne doit alourdir ni les arborescences existantes ni les fiches principales. V5 augmente les possibilités d'utilisation sans augmenter les obligations d'utilisation.

## 2. Origine et aboutissement de la réflexion

La réflexion part d'un besoin concret : un artiste exerçant une activité individuelle possède de nombreux équipements, outils et matériaux. Leur organisation, leur valorisation et la conservation des justificatifs peuvent représenter une charge administrative importante. Son organisation actuelle, notamment l'éventuelle utilisation d'Excel, n'est pas connue. Son intérêt spontané pour essayer Inventory constitue un signal qualitatif encourageant, mais pas une validation commerciale ni une preuve d'usage durable.

Les besoins professionnels envisagés dépassent la localisation des possessions : retrouver des factures, connaître les coûts d'acquisition, identifier les taxes payées et extraire des données pour la comptabilité. Ces besoins existent également dans la vie personnelle, notamment pour les garanties, les assurances et la connaissance du patrimoine.

L'aboutissement n'est donc pas un mode entreprise. Il consiste à bonifier les capacités universelles d'Inventory, en conservant son identité et son organisation matérielle. La photographie d'un reçu est une possibilité d'acquisition, non le centre du produit : les transactions numériques peuvent représenter une part importante des achats. Leur proportion réelle dépend du contexte et n'a pas été mesurée.

## 3. Finalité et principes directeurs

Inventory demeure une mémoire externe active de la vie matérielle. V5 étend cette mémoire aux connaissances documentaires et transactionnelles associées à cette réalité.

### 3.1 Universalité plutôt que spécialisation

Une seule application répond aux usages personnels et professionnels. Les situations particulières permettent de découvrir des besoins dont on recherche une formulation universelle. Elles ne justifient pas automatiquement une édition distincte, une extension sectorielle ou une fonctionnalité métier.

### 3.2 Liberté d'appropriation

Chaque espace présente une utilité propre. L'utilisateur n'a pas à utiliser tous les espaces, à renseigner toutes les données ou à suivre une méthode de gestion imposée. Un artiste peut privilégier Biens et Analyse ; un cuisinier Stock et À acheter ; un particulier Biens et Actions. Ces exemples ne constituent pas des profils imposés.

### 3.3 Sobriété ergonomique

La richesse des données ne doit pas se traduire par une complexité accrue de l'interface quotidienne. Les fiches principales et les arborescences existantes conservent leurs responsabilités. Les informations détaillées d'acquisition trouvent leur exposition dans Analyse.

### 3.4 Acquisition à faible effort

Le coût cognitif nécessaire pour confier une information à Inventory doit être inférieur au coût nécessaire pour continuer à la gérer mentalement. L'extraction documentaire doit réduire la saisie, sans imposer une vérification disproportionnée ni empêcher la simple conservation d'un fichier.

La reconnaissance visuelle, lorsqu'elle sera reprise, prolongerait ce principe pour la création de biens. Elle est **reportée** hors du périmètre technologique actif de V5. La technologie retenue pour les documents doit s'adapter aux informations et aux parcours existants, et non imposer de nouvelles exigences de saisie.

### 3.5 Continuité du produit

Réutiliser les mécanismes documentaires, arborescents et interactifs existants. Préserver les acquis fonctionnels et ergonomiques. Ne pas confondre une nouvelle perspective sur les données avec une nouvelle organisation des possessions.

### 3.6 Réflexe plutôt que dépendance

Inventory doit progressivement devenir un réflexe associé aux situations de la vie matérielle, plutôt qu'une application sollicitant continuellement l'attention de l'utilisateur.

Plus Inventory devient efficace, moins l'utilisateur devrait consacrer de temps à la gestion numérique de ses possessions, et plus il devrait pouvoir réfléchir à leur utilisation, leur entretien, leur réutilisation et leur valorisation en dehors du temps d'écran.

La perception, la réflexion et la décision appartiennent à l'utilisateur. Inventory facilite la formalisation et prend en charge la mémorisation. L'action se déroule dans le monde réel.

L'économie circulaire, la récupération et la réutilisation constituent des effets potentiels de cette meilleure connaissance des ressources disponibles, sans devenir des comportements imposés ni des conditions d'utilisation de l'application.

La fréquence d'utilisation et le temps passé dans Inventory ne constituent pas, à eux seuls, des indicateurs de réussite.

## 4. Les cinq espaces complémentaires

| Espace | Responsabilité |
|---|---|
| Biens | Connaître et organiser ce que l'on possède |
| Stock | Connaître les ressources disponibles |
| À acheter | Conserver les besoins d'acquisition |
| Actions | Conserver les intentions relatives à la vie matérielle |
| Analyse | Consulter et exploiter les connaissances accumulées |

Analyse n'est ni une condition d'utilisation des autres espaces ni un inventaire parallèle. Son introduction ne remet pas en question les responsabilités des quatre espaces de V4.

**Décisions du propriétaire (V5-REF-05-C1).** Les décisions suivantes sont validées ; elles remplacent la projection d'Analyse sur la structure de Biens :
- Analyse possède sa propre arborescence, avec ses regroupements et ses emplacements.
- Un bien représenté dans Biens et dans Analyse garde une identité commune, sans duplication.
- Ses deux positions sont indépendantes ; un déplacement dans un espace n'en provoque aucun dans l'autre. *(Remplacé par V5-REF-06-C1 : position commune.)*
- Les acquisitions immatérielles peuvent n'exister que dans Analyse.
- Un bien entre dans Analyse lorsqu'une facture lui est associée ou qu'une fiche d'acquisition est renseignée, y compris manuellement.
- Deux points d'entrée principaux : la réception documentaire (y compris par partage Android) et la transition depuis Biens par balayage.

**Décisions du propriétaire (V5-REF-05-C2).** Les décisions suivantes sont également validées :
- L'association validée d'une facture à un bien, y compris depuis la fiche Bien, le fait apparaître automatiquement dans Analyse, sans autre validation, quelle que soit la complétude des informations et indépendamment du moteur V5.
- Les informations d'acquisition sont renseignées et exploitées exclusivement dans Analyse ; Biens garde sa nature et sa fiche.
- Un ajout automatique sans position pertinente rejoint l'emplacement temporaire « À classer » d'Analyse *(remplacé par V5-REF-06-C1, ci-dessous)*. Les documents à associer ou à valider attendent dans « À traiter ».
- Analyse est constituée initialement à partir des informations d'acquisition établies, sans nouvelle saisie ; un document n'est pas assimilé d'office à une facture.
- Les acquisitions des biens retirés sont conservées dans un historique distinct de l'arborescence active.

**Décisions du propriétaire (V5-REF-06-C1).** Elles remplacent l'indépendance des positions (C1) et l'« À classer » propre à Analyse (C2) :
- **Identité et position communes.** Un bien a une identité et une position communes à Biens et à Analyse. Son renommage et son déplacement, quelle qu'en soit l'origine, se répercutent dans les deux espaces, selon les règles de Biens.
- **Représentation sélective.** Analyse représente les biens admissibles et les ancêtres nécessaires. Les branches sans acquisition ne sont pas affichées, et les ancêtres ne deviennent pas des acquisitions.
- **Éléments immatériels.** Ils n'existent que dans Analyse. Ils se rangent sous des regroupements propres, dont « Services » créé au besoin, ou sous un bien commun, sans modifier Biens.
- **Classement temporaire.** Un bien nouveau sans position utilise l'« À classer » de Biens. Un élément immatériel sans rattachement rejoint « Services ». « À traiter » ne reçoit que les documents.
- **Qualification documentaire (R1 clos).** À l'ajout d'un document, l'utilisateur choisit « Facture ou reçu d'achat » ou « Autre document ». Une facture validée fait entrer le bien ; les documents antérieurs restent qualifiables.
- **Terminaison (R2 clos).** « Terminer » fait passer un élément immatériel dans l'historique d'Analyse, avec ses acquisitions et justificatifs.
- **Reprise.** Les acquisitions établies sont reprises séparément, avec leur provenance, sans fusion présumée ni double comptage.

La conception fonctionnelle est close par [`rapport-v5/v5-ref-06-c1-harmonisation-structurelle-analyse-publication.md`](rapport-v5/v5-ref-06-c1-harmonisation-structurelle-analyse-publication.md), sans arbitrage résiduel. La conception technique est établie par [`rapport-v5/v5-ref-07-conception-technique-analyse.md`](rapport-v5/v5-ref-07-conception-technique-analyse.md) ; l'implémentation reste soumise à mandat. Les conceptions antérieures sont conservées comme traces :
- [V5-REF-05](rapport-v5/v5-ref-05-conception-fonctionnelle-cinquieme-espace.md) ;
- [V5-REF-05-C1](rapport-v5/v5-ref-05-c1-consolidation-analyse-parcours-documentaires.md) ;
- [V5-REF-05-C2](rapport-v5/v5-ref-05-c2-arbitrages-finaux-cloture-conception-analyse.md).

## 5. Acquisition documentaire

### 5.1 Prolonger le bouton Documents

Le point d'entrée retenu est le mécanisme Documents déjà présent dans Inventory. Il doit pouvoir accueillir plusieurs fichiers associés à un élément et une diversité de formats. La liste technique des formats, les limites de taille et les modalités d'importation seront définies après examen du produit réel.

| Source | Traitement — périmètre actif V5 | Statut |
|---|---|---|
| PDF avec texte natif | Extraction directe du texte (PdfBox-Android, sélection V5-02) | **Actif** |
| Facture ou confirmation numérique (fichier texte/PDF texte) | Importation + extraction/interprétation lorsque possible | **Actif** |
| Document bureautique ou fichier structuré | Lecture adaptée au format | À concevoir selon besoin |
| Autre fichier | Conservation même si l'interprétation est indisponible | **Actif** (conservation) |
| Reçu papier photographié | OCR | **Reporté** |
| Image ou capture d'écran | OCR | **Reporté** |
| PDF numérisé (image) | OCR des pages pertinentes | **Reporté** |

Accepter un document et comprendre son contenu sont deux capacités distinctes. L'impossibilité d'extraire des données ne doit pas rendre inutile la conservation du justificatif.

La réception de documents depuis les applications externes est une capacité retenue (V5-REF-05-C1). Sous Android, Inventory figure parmi les destinataires du partage natif. Une facture peut être transmise sans ouvrir Inventory au préalable, sans créer de bien et sans choisir d'emplacement ; elle est conservée avant tout classement. La réception de plusieurs documents est également retenue. Les modalités sont à concevoir. La photographie directe reste une piste à étudier. Aucune connexion bancaire, messagerie ou plateforme marchande n'est exigée.

### 5.2 Extraction et interprétation

L'extraction du texte fournit une matière première. L'interprétation, distincte de l'extraction, identifie les informations pertinentes : commerçant, date, références, produits, quantités, prix, rabais, taxes et totaux lorsqu'ils sont disponibles. Cette ambition d'interprétation approfondie est **conservée** ; le périmètre fonctionnel livré sera fixé en conception.

**Sélection technologique active (V5-02, sous validation propriétaire) :**

- Extraction PDF texte : `com.tom-roush:pdfbox-android` **2.0.27.0** (local, Apache-2.0).
- Interprétation : **moteur propre à Inventory** (orientation) ; l'implémentation expérimentale n'est pas figée.
- Traitement local, sans dépendance obligatoire à un service distant.

L'OCR sur image fixe demeure une piste réaliste pour une reprise ultérieure. Les chaînes expérimentées (notamment Tesseract4Android) et les exclusions antérieures (ML Kit, LiteRT 2.x + Play delivery, etc.) sont documentées dans les rapports V5-00-C1/C2 et V5-01 ; elles ne font pas partie de la sélection active.

### 5.3 Confirmation humaine

Les résultats de reconnaissance sont des propositions, non des faits automatiquement validés. L'utilisateur peut vérifier, corriger et confirmer les données. Une information absente ou ambiguë ne doit pas être inventée. Les montants incohérents doivent pouvoir être corrigés avant confirmation.

La confirmation porte sur les informations pertinentes et leur association au bien. Elle ne doit pas imposer la saisie de tous les champs possibles. Le document original conserve sa valeur de justificatif indépendamment de la qualité de l'extraction.

Les principes qui gouvernent la fidélité, les écarts, les incertitudes et la place de l'intervention humaine sont précisés au §12 bis.

## 6. Parcours fonctionnel de référence

### 6.1 Acquisition documentaire

*Parcours actualisé par V5-REF-05-C1, V5-REF-05-C2 et V5-REF-06-C1.*

1. L'utilisateur associe une facture à un bien depuis sa fiche Bien, en choisissant « Facture ou reçu d'achat » à l'ajout, ou la transmet à Inventory par partage ou importation. Il peut aussi ouvrir, depuis un bien de Biens, sa fiche d'acquisition par balayage.
2. Inventory conserve le document, indépendamment de son interprétation et de son classement. Un document non associé attend dans « À traiter » d'Analyse.
3. Dès que l'association d'une facture à un bien est validée, le bien est représenté dans Analyse à sa position commune avec Biens, avec les ancêtres nécessaires. Il n'y a ni copie, ni classement supplémentaire, et aucune information n'est exigée. Un bien nouveau créé sans position rejoint l'« À classer » de Biens.
4. Lorsque c'est possible, Inventory propose de façon asynchrone les informations reconnues. L'utilisateur peut aussi les saisir manuellement dans la fiche d'acquisition.
5. L'utilisateur vérifie, corrige et confirme les informations qu'il souhaite conserver.
6. L'utilisateur classe, organise et exploite les informations dans Analyse selon ses besoins.

Aucune création d'un second bien, aucun déplacement dans Biens et aucune double saisie ne sont nécessaires. Un bien sans information d'acquisition reste pleinement utilisable dans Biens et n'apparaît pas dans Analyse.

### 6.2 Création assistée des biens par reconnaissance visuelle

**Statut V5-02 : orientation fonctionnelle préservée — capacité technologique reportée hors périmètre actif.**  
Les sous-sections ci-dessous décrivent l'intention conservée pour une reprise ultérieure ; elles n'autorisent pas l'intégration vision dans V5 tant que le report n'est pas levé.

#### Finalité

Réduire l'effort cognitif et les manipulations nécessaires à l'enregistrement d'un bien physique, en prolongeant le parcours de création existant.

#### Point d'entrée

Le bouton d'ajout (+) présent dans l'arborescence de Biens conserve ses possibilités actuelles et accueille deux possibilités supplémentaires :

- Emplacement ;
- Bien ;
- Prendre une photo ;
- Ajouter une photo.

La création manuelle demeure disponible sans modification de son fonctionnement.

#### Parcours fonctionnel

1. L'utilisateur sélectionne le bouton d'ajout à l'emplacement souhaité.
2. Il prend une photographie ou sélectionne une image existante.
3. Inventory analyse localement l'image et propose le nom générique du bien reconnu.
4. La fiche de création existante est présentée avec le nom proposé, la photographie associée et l'emplacement issu du contexte de création.
5. L'utilisateur vérifie, corrige ou complète les informations selon ses besoins.
6. La confirmation entraîne la création du bien selon les mécanismes existants.

La photographie est conservée dans le patrimoine photographique du bien par les mécanismes existants de gestion des images.

#### Périmètre de la reconnaissance

La reconnaissance vise uniquement à identifier la nature générique du bien : guitare, perceuse, cafetière, ordinateur, chaise, marteau, etc.

L'identification précise de la marque, du modèle, du fabricant, de la valeur marchande ou des caractéristiques techniques ne constitue pas une exigence.

La fiche actuelle de Biens demeure la référence. Aucun nouveau champ métier n'est introduit pour répondre aux possibilités du moteur de reconnaissance.

Les autres informations conservent leurs comportements et valeurs par défaut. L'identification proposée reste modifiable avant confirmation.

En cas de reconnaissance insuffisante ou impossible, l'utilisateur conserve la possibilité de compléter manuellement la fiche sans perdre la photographie sélectionnée.

#### Orientation technique

La reconnaissance doit privilégier des modèles préentraînés légers, exécutés localement sur Android et utilisables hors ligne.

Les modèles de classification d'images existants, notamment ceux accessibles par ML Kit, MediaPipe ou LiteRT, constituent des candidats à évaluer.

Aucune banque externe d'images, infrastructure serveur, intelligence artificielle générative ou base commerciale de produits n'est exigée.

Le choix technologique dépendra de la pertinence des résultats, des performances réelles, des licences de distribution commerciale et de la compatibilité avec les fondations existantes d'Inventory.

#### Frontière fonctionnelle

La photographie d'un bien et la reconnaissance d'un document répondent à deux finalités distinctes.

La première facilite la création du bien. La seconde facilite l'acquisition des connaissances documentaires et transactionnelles qui lui sont associées.

Une photographie utilisée pour créer un bien ne constitue pas, à elle seule, une donnée d'acquisition documentaire justifiant son entrée dans Analyse.

La reconnaissance visuelle doit enrichir Inventory sans introduire de nouvel espace, de fiche spécialisée ou de parcours parallèle.

## 7. Analyse — espace informationnel autonome

### 7.1 Structure validée (V5-REF-06-C1)

**Biens communs.** Un bien a une identité et une position communes dans Biens et Analyse, sans duplication. Analyse représente les biens admissibles et les ancêtres de Biens nécessaires à leur représentation ; les branches sans acquisition ne sont pas affichées. Les ancêtres sont structurels : ce ne sont pas des acquisitions.

**Renommage et déplacement.** Ils se répercutent dans les deux espaces, quelle que soit leur origine, selon les règles de Biens. Un bien ne peut pas être placé sous un regroupement propre à Analyse.

**Éléments immatériels.** Services, abonnements et licences n'existent que dans Analyse. Ils se rangent sous des regroupements propres (dont « Services », créé au besoin) ou sous un bien commun, sans modifier Biens.

*Remplace l'arborescence à positions indépendantes (V5-REF-05-C1). Pour les biens, rétablit le principe de la projection à l'emplacement d'origine, en y ajoutant l'organisation propre des éléments immatériels.*

Exemple fictif :

```text
BIENS                                    ANALYSE
Inventaire              5 450 $          Analyse                          7 940 $
├─ Atelier              4 000 $          ├─ À traiter (2)
│  └─ Armoire           4 000 $          ├─ Atelier › Armoire             5 000 $
│     ├─ Appareil       2 500 $          │  ├─ Appareil                   3 200 $
│     ├─ Objectif       1 500 $          │  └─ Objectif                   1 800 $
│     └─ Trépied           — $           ├─ Bureau                        2 740 $
├─ Bureau               1 450 $          │  └─ Ordinateur                 2 740 $
│  ├─ Ordinateur        1 450 $          │     └─ Suite bureautique         540 $
│  └─ Lampe                — $           └─ Services                        200 $
└─ Cuisine                 — $              └─ Hébergement web              200 $
Valeur actuelle                          Dépense d'acquisition (coût total payé)
```

Le trépied, la lampe et la cuisine n'ont pas d'acquisition : ils n'apparaissent pas dans Analyse. La suite bureautique est rattachée à l'ordinateur ; l'hébergement est rangé dans « Services ». Ni l'une ni l'autre n'existent dans Biens. Les montants illustrent deux perspectives distinctes : la valeur actuelle reste propre à Biens.

### 7.2 Exposition propre à Analyse

Le socle arborescent commun doit être réutilisé : hiérarchie, identité visuelle, dépliage et mécanismes de consultation pertinents. Les informations exposées et les interactions autorisées dépendent de la finalité analytique. La reproduction mécanique de toutes les actions de Biens n'est pas requise.

Une possibilité est de sélectionner la mesure affichée à droite des lignes, avec agrégation correspondante des branches : coût d'acquisition hors taxes, taxes payées ou coût total. La valeur actuelle reste propre à Biens et n'est pas une mesure d'Analyse (V5-REF-05-C1). Les règles proposées contre la double comptabilisation sont au §9 du rapport V5-REF-05-C1. Des informations telles que la date, le commerçant et les justificatifs peuvent être consultées dans cet espace. Le détail de la présentation, des contrôles et des sous-lignes reste ouvert.

### 7.3 Filtrage et extraction

Analyse doit permettre l'exploitation des données accumulées. Les filtres temporels, par commerçant, emplacement ou présence de justificatif sont des exemples de critères envisageables. Les formats d'exportation (CSV, Excel, rapport documentaire) et le degré de personnalisation restent à définir.

Une extraction doit conserver le sens des montants et permettre d'identifier les éléments et justificatifs concernés. Elle ne doit pas modifier l'inventaire. Les graphiques ne sont pas nécessaires à la vision validée ; l'arborescence demeure la représentation principale.

## 8. Sémantique des données et intégrité

### 8.1 Valeur actuelle et acquisition

La valeur financière actuelle d'un bien et son prix d'acquisition sont deux informations distinctes. Un appareil acheté 2 000 $ peut aujourd'hui valoir 800 $. L'extraction d'une facture ne doit pas écraser automatiquement la valorisation actuelle.

| Information | Signification |
|---|---|
| Valeur actuelle | Estimation patrimoniale existante |
| Prix d'acquisition | Coût historique du bien |
| Date et commerçant | Contexte de l'acquisition |
| Quantité et rabais | Informations de la ligne d'achat |
| Taxes | Montants facturés ou attribuables selon les données disponibles |
| Justificatif | Document original associé |

Cette liste décrit les informations possibles, non un formulaire obligatoire ni un schéma de base de données arrêté.

### 8.2 Factures concernant plusieurs biens

Une facture peut couvrir plusieurs produits, plusieurs quantités et des dépenses non représentées dans l'inventaire. Son importation depuis la fiche d'un bien constitue également un point d'entrée pour la création assistée et l'enrichissement des autres biens concernés.

Inventory détecte les articles de la facture et propose leur traitement successif, un article à la fois, dans l'ordre du document. Pour chaque article, il recherche les correspondances possibles dans Biens et soumet à l'utilisateur les informations extraites. L'utilisateur confirme l'association à un bien existant ou la création d'un nouveau bien, après vérification et correction des informations. Pour une création, le parent proposé par défaut est celui du bien depuis lequel la facture a été importée ; cette proposition reste modifiable. Aucune correspondance ni création ne doit être imposée automatiquement. Les articles non pertinents pour l'inventaire peuvent rester sans association.

Tous les biens associés à cette facture partagent le même justificatif original, accessible intégralement depuis le bouton Documents de chacun. Chaque bien conserve les informations d'acquisition qui lui sont propres et figure dans Analyse à sa position commune avec Biens (V5-REF-06-C1). La facture ne doit pas être dupliquée ni son montant total attribué à chacun des biens.

Cette orientation fonctionnelle précise le parcours attendu sans arrêter le modèle de stockage, les règles de rapprochement, le traitement des quantités ou les modalités de ventilation des montants communs.

Exemple : une facture contient deux biens de 100 $ et 200 $, ainsi que 44,93 $ de taxes totales. Associer la facture aux deux biens ne doit pas produire 600 $ d'achats ni 89,86 $ de taxes. L'attribution des taxes à chaque ligne doit reposer sur les informations disponibles et des règles explicites ; une ventilation inconnue ne doit pas être présentée comme certaine.

### 8.3 Cycle de vie et conservation

Le modèle devra distinguer les documents, les informations extraites, les données confirmées et les associations aux éléments. Il devra traiter les corrections, remplacements, doublons, déplacements et suppressions, ainsi que la sauvegarde et la restauration. La conservation des justificatifs après la sortie d'un bien est une question importante pour l'usage administratif. *Décision V5-REF-05-C2 :* le retrait d'un bien (vente, don, perte, bris) ne supprime ni ses acquisitions ni ses justificatifs ; ils sont répertoriés dans un historique d'Analyse, distinct de l'arborescence active. Seule une suppression explicite efface des informations d'acquisition. Les justificatifs d'un bien supprimé pour erreur sont conservés.

Les données absentes doivent rester distinctes des montants réellement nuls. Les agrégations doivent éviter les doubles comptes et rendre compréhensible leur périmètre. La conception détaillée devra examiner les devises, arrondis, rabais, retours et taxes non uniformes selon leur pertinence réelle.

## 9. Potentiel professionnel et comptable

Le marché envisagé comprend notamment les travailleurs autonomes, artistes, artisans et petites entreprises individuelles dont le patrimoine matériel est significatif mais dont les besoins ne justifient pas nécessairement un système de gestion d'entreprise complet.

Inventory pourrait faciliter la préparation de documents pour un comptable, la recherche des justificatifs, la connaissance des acquisitions et des taxes payées, ainsi que la constitution d'états patrimoniaux. Les mêmes capacités peuvent servir à un particulier pour une garantie ou une assurance.

Inventory n'est pas destiné, dans cette vision, à devenir un logiciel de comptabilité générale. Les écritures comptables, la paie, les déclarations fiscales, les amortissements réglementaires et la détermination automatique de la déductibilité ne font pas partie de l'orientation validée. Une taxe payée n'est pas nécessairement récupérable ; un coût d'acquisition n'est pas nécessairement une dépense déductible.

La conformité fiscale et la valeur probante des documents ne sont pas garanties par la seule présence d'un fichier dans Inventory. Les exigences applicables devront être étudiées avant toute promesse commerciale en ce sens.

## 10. Expérimentation et validation du besoin

L'ami artiste constitue un utilisateur pilote potentiel. L'expérimentation doit partir de ses pratiques réelles et non d'une hypothèse selon laquelle il utilise Excel ou souhaite remplacer sa comptabilité.

Observer les documents reçus, les formats dominants, les informations effectivement recherchées, les difficultés de classement et le temps consacré aux opérations. Évaluer ensuite si l'acquisition documentaire et Analyse réduisent réellement l'effort, si les données restent fiables et si l'utilisateur revient spontanément à Inventory.

Le contexte de cuisine collective constitue un autre terrain d'observation possible, distinct de l'activité artistique. Aucun de ces usages ne doit dicter à lui seul la direction du produit. Les besoins sectoriels doivent être distingués des capacités universelles.

## 11. Périmètre et statut des décisions

| Sujet | Statut |
|---|---|
| Bonification d'une seule application | Validé |
| Usage indépendant et facultatif des espaces | Validé |
| Documents multiples et diversité des formats | Orientation validée ; formats précis ouverts |
| Extraction, correction et confirmation | Validé dans son principe |
| Association au bien existant | Validé |
| Projection Analyse à l'emplacement d'origine | **Remplacé** (V5-REF-05-C1) par l'arborescence propre d'Analyse ; principe rétabli pour les biens (V5-REF-06-C1) |
| Nom « Analyse » ; identité commune des biens sans duplication | Validé (V5-REF-05-C1) |
| Positions indépendantes des biens entre Biens et Analyse | **Remplacé** (V5-REF-06-C1) par la position commune |
| Identité et position communes des biens ; renommage et déplacement répercutés selon les règles de Biens ; représentation des biens admissibles et des seuls ancêtres nécessaires | Validé (V5-REF-06-C1) |
| Organisation propre des éléments immatériels : regroupements propres, « Services », rattachement à un bien commun, sans effet sur Biens | Validé (V5-REF-06-C1) |
| Acquisitions immatérielles représentées seulement dans Analyse | Validé (V5-REF-05-C1) |
| Conditions d'appartenance : facture associée ou fiche d'acquisition renseignée, y compris manuellement | Validé (V5-REF-05-C1) |
| Appartenance automatique à l'association validée d'une facture, y compris depuis la fiche Bien, sans autre validation | Validé (V5-REF-05-C2) ; qualification « Facture ou reçu d'achat » / « Autre document » à l'ajout, documents antérieurs qualifiables (V5-REF-06-C1, R1 clos) |
| « À classer » propre à Analyse | **Remplacé** (V5-REF-06-C1) : « À classer » de Biens pour un bien nouveau sans position ; « Services » pour un élément immatériel |
| « À traiter » d'Analyse, réservé aux documents (réception, association, validation) | Validé (V5-REF-05-C2, V5-REF-06-C1) |
| Reprise initiale des informations d'acquisition établies, acquisitions distinctes, provenance, sans fusion présumée ni double comptage ; documents non qualifiés non assimilés | Validé (V5-REF-05-C2, V5-REF-06-C1) |
| Historique d'Analyse : acquisitions des biens retirés et des éléments immatériels terminés (« Terminer ») | Validé (V5-REF-05-C2, V5-REF-06-C1, R2 clos) |
| Réception de documents depuis les applications externes (partage Android) | Validé (V5-REF-05-C1) comme capacité ; modalités techniques à concevoir |
| Transition depuis Biens : commande « Analyse » du balayage, fiche d'acquisition préremplie des seules informations établies | Validé (V5-REF-05-C2) |
| Emplacement « Services » ordinaire, au besoin, non obligatoire | Validé (V5-REF-05-C1) ; convention des structures non confirmées (V5-REF-05-C2) |
| Aucune suppression implicite par une opération structurelle ; valeur actuelle propre à Biens | Validé (V5-REF-05-C1) |
| Réutilisation du socle arborescent | Validé |
| Préservation des fiches et arborescences existantes | Validé |
| Consultation, agrégation, filtrage et extraction | Orientation validée ; modalités ouvertes |
| Mesures affichées, contrôles et navigation | À concevoir |
| Extraction PDF texte (PdfBox-Android 2.0.27.0) | Sélection proposée V5-02 — sous validation propriétaire |
| Interprétation documentaire propre Inventory | Orientation retenue V5-02 — implémentation non figée |
| OCR et extraction depuis images | Reporté (V5-02) ; connaissances expérimentales préservées |
| Bibliothèques OCR (reprise ultérieure) | Reporté ; candidats déjà qualifiés/expérimentés hors actif |
| Modèle transactionnel et associations multiples | À concevoir |
| Éligibilité des produits Stock et autres types | À arbitrer ; parcours Biens explicitement retenu |
| Importation d'inventaires Excel existants | Piste non validée comme exigence V5 |
| Rapprochement bancaire et intégrations externes | Pistes ultérieures non engagées |
| Comptabilité complète, édition entreprise distincte | Hors orientation retenue |
| Création assistée par photographie | Orientation validée — **technologie reportée** (V5-02) |
| Intégration au bouton d'ajout existant | Validé (lorsque la capacité sera reprise) |
| Reconnaissance générique du nom du bien | Validé dans le principe — **reporté** pour V5 actif |
| Préservation de la structure actuelle de la fiche | Validé |
| Conservation de la photographie associée | Validé (mécanismes images existants) |
| Reconnaissance locale et hors ligne sur Android | Orientation conservée ; reprise ultérieure |
| Modèles de reconnaissance visuelle | Expérimentés (V5-01) ; **non retenus** pour V5 actif |
| Identification précise des marques et modèles | Hors périmètre retenu |
| Banque externe d'images et infrastructure serveur | Non exigées |
| Principes computationnels et informationnels (§12 bis) | Principes directeurs V5 formalisés (V5-REF-04) ; ni exigence fonctionnelle, ni autorisation de développement |
| Tolérance sur les écarts financiers mineurs | Hypothèse expérimentale (0,01 $ à 0,20 $) ; aucun seuil retenu avant qualification |
| Répartition CPU, GPU et mémoire ; moteur, modèle, architecture | Non fixés ; capacités mesurées sous Windows seulement (V5-REF-03) |
| Traitement asynchrone et notification | Principe directeur ; mécanismes non définis |
| Conception fonctionnelle d'Analyse | **Close** par V5-REF-06-C1, sans arbitrage résiduel. Consultation interne, navigation, notifications et écran de réception : propositions ergonomiques à qualifier |
| Conception technique d'Analyse | **Établie** par V5-REF-07, prête sous réserves techniques identifiées (RT1 à RT3). Elle couvre l'espace SQL `analysis` dans `nodes`, les biens projetés par calcul, les tables d'acquisition, le patrimoine documentaire partagé, la migration (schéma 26), la reprise, la sauvegarde (données 11), la réception Android et les étapes E0 à E8. V4 et 4.1 sont officiellement clos (19 décembre 2026) : la référence technique de départ est l'étiquette Git `v5-base`, RT1 est levée et E0 est satisfaite pour le versionnement. L'autorisation du schéma 26, des données de sauvegarde 11 et des `versionCode` relève du mandat E1 ; RT2 et RT3 restent ouvertes. Réserves héritées : [`rapport-v5/v5-suivi-consolidation.md`](rapport-v5/v5-suivi-consolidation.md). Aucune implémentation sans mandat |
| Modèle transactionnel et associations multiples ; fondations d'Analyse (étape E1) | **Implémentées** par V5-DEV-01 ([rapport](rapport-v5/v5-dev-01-fondations-informationnelles-documents-migration.md)) : schéma 26, documents partagés et associations multiples, acquisitions à quantités fractionnaires et montants en devise d'origine, migration transactionnelle, sauvegarde données 11. Qualification technique (tests, analyse, compilation) ; aucun parcours exposé ; non installé ; RT2 partiellement levée (rejeu sur copie de la base réelle à faire) |
| Domaine métier d'Analyse et reprise (étape E2) | **Implémentés** par V5-DEV-02 ([rapport](rapport-v5/v5-dev-02-domaine-analyse-reprise-acquisitions.md)) : règles en Dart pur (appartenance, projection, agrégation par devise sans double comptage, doublons, intégrité), opérations transactionnelles du moteur, reprise journalisée et incrémentale des achats d'À acheter et des anciens champs, continuité S-12. Qualification technique (tests, analyse) ; aucun parcours exposé ; non installé |
| Espace Analyse en lecture (étape E3) | **Implémenté** par V5-DEV-03 ([rapport](rapport-v5/v5-dev-03-integration-structurelle-analyse.md)) : cinquième destination à droite d'Actions, sur le socle arborescent commun ; projection sélective (biens admissibles, ancêtres, hôtes, regroupements, éléments) ; agrégats de branche par devise avec états perceptibles ; consultation des nœuds, de la racine et des acquisitions ; historique ; actualisation sans redémarrage. Aucune commande d'écriture (E4, E5). Qualification technique et rendu en environnement de test ; non installé |
| Parcours d'acquisition et patrimoine documentaire (étape E4) | **Implémentés** par V5-DEV-04 ([rapport](rapport-v5/v5-dev-04-parcours-acquisition-patrimoine-documentaire.md)) : commande « Analyse » du balayage des biens ; fiche d'acquisition (saisie, modification, correction avec valeur d'origine, acquisitions multiples et partagées) validée en une transaction ; qualification R1 et requalification ; association, dissociation et « À traiter » ; conservation des originaux (I7) ; achat d'À acheter écrit dans Analyse avec portée du prix ; conséquences affichées avant suppression. Organisation dans Analyse (E5) non engagée. Qualification technique et rendu en environnement de test ; non installé |
| Organisation d'Analyse et patrimoine immatériel (étape E5) | **Implémentée** par V5-DEV-05 ([rapport](rapport-v5/v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md)) : regroupements et éléments propres, « Services » au premier besoin, rattachement à un bien, renommage et déplacement des biens membres, indicateur d'acquisition dans la sous-ligne de Biens, terminaison distincte de la suppression, documents conservés. Qualification technique et rendu en environnement de test ; non installé |
| Première livraison cumulative Android | **Installée** par V5-CONS-01 ([rapport](rapport-v5/v5-cons-01-securisation-donnees-premiere-livraison-android.md)), `versionCode` 14222, `install -r`. Migration 25 → 26 et reprise qualifiées sur copie de la base réelle ; S-14 et S-40 levées pour ce rejeu. Cinq espaces observés. Réception utilisateur en attente. E6 non engagée |
| Réconciliation avant réception | **Établie** par V5-CONS-02 ([rapport](rapport-v5/v5-cons-02-reconciliation-reserves-preparation-reception.md)). La conservation des données est acquise. La réception d’Analyse chargé attend la réécriture de l’aide et une qualification développeur. Aucune correction engagée |
| Consolidation technique et documentaire | **Réalisée** par V5-CONS-03 ([rapport](rapport-v5/v5-cons-03-consolidation-technique-documentaire.md)). Aide, référentiel et contrôles de migration dans le code de travail. Appareil encore en 14222. Qualification physique non engagée |

## 12. Préparation de la conception V5

La conception détaillée commencera à partir de l'état réel d'Inventory après consolidation de V4. Elle devra examiner les mécanismes documentaires, les modèles de données, les projections arborescentes, la sauvegarde et les conventions ergonomiques en vigueur. Le présent document ne présume pas leur implémentation exacte.

Les travaux préparatoires documentaires (V5-00 à V5-02) ont établi une **sélection technologique proposée** pour la chaîne PDF texte + interprétation propre. La conception (V5-03, si autorisée) devra résoudre l'intégrité documentaire (dont multi-biens), définir le parcours de confirmation et préciser Analyse **sans** réouvrir inutilement la qualification PdfBox, et **sans** réintroduire vision/OCR sans nouvelle décision.

Les choix d'implémentation resteront proportionnés aux besoins validés. Aucune séquence de mandats de développement n'est autorisée par ce Blueprint seul ni par V5-02 seul.

La reconnaissance visuelle a fait l'objet d'expérimentations (V5-01). Son utilité réelle pour Inventory n'a pas justifié une rétention technologique immédiate ; toute reprise exigera une nouvelle démonstration d'utilité et une décision explicite.

La sélection documentaire active (PdfBox + orientation moteur propre) reste **soumise à validation propriétaire** (rapport V5-02). Elle ne constitue pas une autorisation d'intégration produit.

## 12 bis. Vision computationnelle et informationnelle

**Statut : principes directeurs de la recherche et de la conception V5, formalisés par V5-REF-04 (19 décembre 2026) sur instruction du propriétaire.** Ils orientent les expérimentations, leur évaluation et une conception future. Ils ne sont **pas** des exigences du référentiel fonctionnel (où V5 reste une orientation prospective, `REP-04`), n'autorisent aucun développement et ne sélectionnent aucun moteur, modèle ni architecture. Rapport : `docs/rapport-v5/v5-ref-04-consolidation-vision-computationnelle-informationnelle.md`.

Chaque énoncé ci-dessous relève d'une des natures suivantes :
- **principe** : orientation directrice retenue ;
- **acquis expérimental** : résultat démontré dans des conditions nommées, non généralisable au-delà ;
- **hypothèse** : piste à qualifier.

Ces principes prolongent ceux d'Inventory : mémoire externe fiable (`Inventory-Philosophy.md`), délestage cognitif (`Inventory-Scientific-Foundations.md`), sobriété, autonomie locale et réutilisation des résultats (`Inventory-Technical-Sustainability.md` §2 et §4), mutualisation du calcul entre appareils (`Inventory-Distributed-Environment.md` §7 et §16, prospectif).

### 12 bis.1 Organisation intelligente des traitements

**Principe.** Le système détermine d'abord la nature du problème posé par un document, puis choisit les traitements pertinents.
- Il emploie un mécanisme **déterministe** lorsqu'il suffit : extraction directe du texte, lecture structurelle, contrôles arithmétiques, rapprochement avec le texte source.
- Il emploie un mécanisme **probabiliste** lorsqu'il apporte une capacité que le déterministe n'a pas : interprétation des rôles et des relations.
- Il organise leur complémentarité. Le déterministe peut préparer, contraindre, vérifier ou corriger le probabiliste.
- Le recours à un modèle génératif n'est **jamais une étape systématique**.
- Le système reconnaît les limites de ses propres traitements et les rend visibles.

**Acquis expérimentaux (corpus synthétiques sauf mention).**
- Sans modèle génératif, les règles plafonnent sur documents réels : 59 % d'exactitude et 37 % d'erreurs silencieuses (C5).
- Les résolveurs déterministes, appliqués après génération, coûtent quelques millisecondes. Ils portent les totaux C16 de 83/96 à 95/96, résultat reproduit en GPU par V5-REF-03.
- Le résolveur rattrape aussi une erreur de chiffre introduite par l'exécution GPU (t0413 : « 1 782,81 » lu « 782.81 »).
- L'orchestration adaptative évite la génération quand un total fort est unique : −67 % de temps sur 6 documents, pour les totaux seulement. Elle ne s'applique pas à l'interprétation intégrale (C18, C19).
- Les pertes résiduelles viennent des relations et des rôles, pas d'un manque de texte (C20).

### 12 bis.2 Fidélité informationnelle, exigence centrale

**Principe.** La fidélité aux documents prime.
- **Visée :** exactitude stricte de 100 % et couverture maximale des informations utiles.
- **Interdits :** toute information inventée, toute erreur silencieuse et toute rupture des relations (produit, quantité, prix, document, bien).

Chaque information proposée porte un **état** explicite :

| État | Sens |
|---|---|
| Établie | Lue et vérifiée contre le document source |
| Ambiguë | Plusieurs lectures plausibles subsistent ; elles sont signalées |
| Non reconnue | Présente dans le document, mais non interprétée par le système |
| Absente | Le document ne la contient pas ; elle n'est pas inventée |

La vérification se fait **contre les sources**. Ni la cohérence interne d'une proposition, ni la convergence de plusieurs sorties probabilistes ne prouvent l'exactitude. Ce principe précise le §5.3.

**Acquis expérimentaux.**
- Le seuil de travail de C4 (≥ 90 % d'exactitude, ≤ 1 % d'erreurs silencieuses) n'a jamais été démontré.
- Sur documents réels, l'erreur silencieuse sur le total reste comprise entre 5,9 % et 12,5 % (8 à 17 documents ; C19 : 75 % d'exactitude, 12,5 % de silencieux sur 8 documents).
- Sur synthétique, la meilleure chaîne laisse 1 erreur silencieuse sur 96, avec une borne supérieure unilatérale à 95 % de 4,5 %.
- Les mécanismes d'abstention convertissent des erreurs silencieuses en abstentions, au prix de l'autonomie (C13 : 0 % de silencieux, 37,5 % d'abstention).

### 12 bis.3 Exactitude stricte et acceptabilité pratique

**Principe.** L'exactitude stricte et l'acceptabilité pratique sont deux notions **distinctes**, mesurées séparément.
- Le système recherche d'abord la valeur exacte. Il ne remplace jamais une valeur exacte établie par une approximation.
- Tout écart résiduel est identifié, quantifié et communiqué.
- Un **écart mesurable** (montant connu) se distingue d'une **incertitude d'amplitude inconnue**.
- Une approximation n'est jamais comptée comme exacte.

**Hypothèse expérimentale (non qualifiée).** Des écarts financiers de 0,01 $ à 0,20 $ peuvent constituer une tolérance pratique, appréciée selon trois importances :
- absolue (montant de l'écart) ;
- relative (rapport au montant concerné) ;
- cumulée (somme des écarts d'un document ou d'un ensemble).

Un écart mineur ainsi qualifié pourrait faire l'objet d'une **validation non bloquante**. Une intervention humaine est demandée lorsque les conséquences sont significatives. Aucun seuil n'est retenu avant qualification.

Cette tolérance ne s'étend **pas** aux quantités, aux dates, aux références ni aux identités (commerçant, produit, bien), dont l'exactitude reste stricte.

**Fait établi, comparabilité historique.** Les scripts d'évaluation V5-01 comptent un total comme correct lorsque l'écart absolu, calculé en flottant, est au plus de **0,06 $** (C2, C4 à C7) ou de **0,08 $** (C8 à C21, et donc C16 et V5-REF-03, qui réutilisent la chaîne C15). Les rapports ne l'énoncent pas.

**Requalification stricte (V5-REF-04-C1).** Les prédictions gelées ont été renotées au cent près, sans tolérance : 10 292 notations évaluables de C2, C4 à C21 et V5-REF-03, en 254 séries.
- Aucun écart n'est compris entre 0 et 0,20 $ ; aucun n'est inférieur au centime. Les 2 113 écarts observés dépassent tous 0,20 $. Les montants de lignes renotés (C15, C16, V5-REF-03) donnent le même résultat.
- La tolérance n'a donc modifié **aucun** classement : sur ce patrimoine, les exactitudes historiques sur les totaux sont aussi des exactitudes strictes. La méthode demeure tolérante ; la conclusion ne vaut que pour les données renotées.
- Les écarts entre les deux notations tiennent aux **statuts**. Des erreurs émises avec un statut de faible confiance étaient comptées silencieuses (778 notations sur les cycles synthétiques C5 à C10). Des totaux émis en chaîne de caractères étaient comptés faux (19 notations, C11 à C13).
- Les classements historiques restent la référence de comparaison et ne sont pas corrigés. La mesure stricte est conservée séparément : laboratoire, `results_ref04c1/`.
- L'absence d'écart dans la fenêtre 0,01 à 0,20 $ ne fournit aucune donnée pour qualifier une acceptabilité pratique. Un protocole d'étude est défini (`results_ref04c1/PROTOCOLE_ACCEPTABILITE.md`), sans seuil.

### 12 bis.4 Autonomie de résolution proportionnée

**Principe.** Le système cherche à résoudre lui-même les incertitudes, mais chaque traitement supplémentaire doit se justifier par sa **contribution attendue**. Il évite trois écueils :
- les passes répétitives équivalentes ;
- la consommation de ressources disproportionnée au gain ;
- l'abandon prématuré d'un problème encore soluble.

L'acceptabilité d'un résultat ne vaut pas renoncement à son exactitude : une valeur acceptable mais non exacte reste signalée comme telle.

### 12 bis.5 Délégation adaptative des ressources de calcul

**Principe.** La répartition des traitements entre processeur, processeur graphique, mémoire vive et mémoire graphique est décidée à l'exécution, selon :
- la nature de la tâche ;
- les capacités accessibles ;
- les performances et la fiabilité **démontrées** ;
- la disponibilité instantanée et les autres activités de l'utilisateur ;
- le coût de chargement, de maintien et de libération ;
- le bénéfice réel.

Il n'existe **ni répartition universelle, ni architecture définitive**.

**Acquis expérimentaux (V5-REF-03, Windows, un poste, Qwen3-4B Q4_K_M, documents synthétiques C16 de taille ordinaire).**

| Constat | Mesure |
|---|---|
| GPU Vulkan, toutes couches déléguées, à froid | 8,35 s par document contre 42,1 s en CPU (×5,0) ; 3,08 Go de VRAM ; 2,5 Go de RAM |
| GPU avec modèle résident | 5,8 s par document (×7,2) ; premier jeton en 0,35 à 0,40 s |
| Coût d'un cache de prompts mal dimensionné | 11,4 Go de mémoire privée avec le réglage par défaut, contre 3,05 Go sans cache RAM |
| CPU, nombre de threads | La génération plafonne à 4 threads ; le traitement du prompt progresse jusqu'à 10 à 12 |
| Contexte long sur GPU | Débit du prompt effondré (40 jetons/s à 15 000 jetons) ; désactiver Flash Attention aide à partir d'environ 2 000 jetons |
| Dépendance des sorties à la configuration | Sorties déterministes pour une configuration, mais différentes entre configurations (CPU, GPU partiel, GPU complet) |
| Petits modèles (moins de 1,5 milliard de paramètres) | Inaptes à la tâche, même accélérés |
| Politique système | Le contrôle intelligent des applications Windows bloque certains exécutables et le build HIP |

**Non démontré :**
- comportement sous charge concurrente réelle de l'utilisateur ;
- Linux, ChromeOS, Android avec accélération ;
- température et énergie ;
- documents réels longs ;
- règles de décision automatiques entre CPU et GPU.

### 12 bis.6 Sobriété computationnelle adaptative

**Principe.** Le système peut adapter, différer, suspendre ou reprendre un traitement selon l'activité de l'utilisateur et l'état des ressources.
- La **performance appropriée** prévaut sur la performance maximale.
- La résidence d'un modèle en mémoire et la conservation de données intermédiaires doivent présenter un bénéfice identifiable ; sinon, les ressources sont libérées (`Inventory-Technical-Sustainability.md` §2.1 et §4).

### 12 bis.7 Traitement asynchrone et liberté de l'utilisateur

**Principe.** L'utilisateur soumet ses documents, puis poursuit librement son activité. Il est informé lorsque le résultat est prêt. La proposition structurée est conservée jusqu'à sa validation.

Trois durées sont distinguées :
- le **temps de calcul** ;
- le **temps d'attente imposé** à l'utilisateur ;
- le **temps d'intervention humaine effectif**.

Réduire ce dernier est un objectif à part entière, distinct de l'accélération du calcul. Aucun mécanisme technique (file, service, notification) n'est défini à ce stade.

### 12 bis.8 Intervention humaine sélective

**Principe.** L'utilisateur intervient pour :
- fournir une information manquante ;
- lever une ambiguïté significative ;
- arbitrer une incertitude résiduelle aux conséquences notables ;
- valider avant intégration à l'inventaire (§5.3).

L'intervention humaine n'est jamais réduite en dissimulant l'incertitude. Elle l'est en résolvant davantage de cas de façon fiable et en présentant précisément ceux qui restent.

### 12 bis.9 Cadre d'évaluation

Les évaluations futures mesurent séparément les dimensions suivantes. Celles marquées « à créer » n'ont pas encore de méthode de qualification.

| Dimension | Méthode existante |
|---|---|
| Exactitude stricte (au cent près, valeur exacte) | Existante pour les totaux et montants de lignes : renotation stricte reproductible (V5-REF-04-C1, §12 bis.3) |
| Acceptabilité pratique (écart qualifié admissible) | Protocole d'étude défini (V5-REF-04-C1) ; aucun seuil ; aucune donnée observée dans la fenêtre 0,01 à 0,20 $ |
| Couverture (informations utiles proposées) | Partielle (métriques par catégorie et par ligne, C16 à C21) |
| Erreurs silencieuses | Existante (taux et borne supérieure unilatérale) ; mesure stricte distincte, excluant les erreurs émises avec un statut d'incertitude (V5-REF-04-C1) |
| Informations inventées | Partielle (présence dans le texte du total, C12) |
| Écarts résiduels détectés et non détectés | À créer |
| Incertitudes signalées à raison et à tort | Partielle (abstentions, faux rejets du vérificateur C11) ; à généraliser |
| Capacité de résolution autonome | Partielle (autonomie par document, C21) |
| Nombre et nature des interventions humaines ; temps humain | À créer |
| Durée de traitement | Existante (par document, par étape, à froid et en résidence) |
| Ressources consommées | Existante sous Windows (RAM, VRAM, cœurs, V5-REF-03) ; énergie non mesurable |

**Règles d'évaluation :**
- préserver la comparabilité historique ;
- ne modifier rétroactivement ni les références, ni les oracles, ni les résultats ;
- ne jamais assimiler une approximation à une exactitude stricte ;
- disposer d'une référence gelée **par configuration d'exécution** ;
- ne revendiquer une généralisation qu'à partir d'un corpus indépendant de la conception.

## 13. Critères de réussite prospectifs

- L'utilisateur peut continuer à utiliser les quatre espaces existants sans utiliser Analyse.
- Plusieurs documents peuvent être associés à un bien sans alourdir sa fiche principale.
- Les informations reconnues peuvent être corrigées et confirmées ; les erreurs ne deviennent pas silencieusement des faits.
- Le bien concerné est représenté dans Analyse sans duplication, à sa position commune avec Biens (V5-REF-06-C1).
- Les informations analytiques sont consultables et exploitables sans modifier la structure matérielle.
- Les agrégations et extractions respectent le sens des données et évitent les doubles comptes.
- Les documents et associations restent cohérents au cours des opérations prises en charge et des sauvegardes/restaurations.
- Le parcours réel réduit l'effort de saisie et préserve la simplicité quotidienne.
- L'utilisateur conserve la maîtrise des informations documentaires avant confirmation.
- Les écarts et incertitudes résiduels sont identifiés, quantifiés lorsque c'est possible et présentés comme tels ; aucune approximation n'est présentée comme exacte (§12 bis).
- Les nouvelles capacités documentaires favorisent une utilisation réflexe d'Inventory sans augmenter inutilement le temps passé devant l'écran.
- *(Reportés — critères prospectifs si reprise de la vision)* création assistée par photo ; nom générique pertinent ; fonctionnement local hors ligne ; gain d'effort net vs création manuelle.

Ces critères sont des objectifs de réception future, non des résultats déjà démontrés. La validation devra privilégier les parcours observables dans l'application réelle.

## 14. Conclusion

V5 fait évoluer Inventory vers une acquisition simplifiée des connaissances matérielles, leur enrichissement documentaire et leur exploitation analytique. Elle ne change pas la nature de l'application : l'organisation matérielle reste la structure permanente, tandis que chaque espace expose la dimension informationnelle pertinente à sa finalité.

**Plus de capacités, sans plus d'obligations.**

### Vision consolidée de la V5

| Capacité | Finalité | Direction |
|---|---|---|
| Reconnaissance visuelle | Faciliter la création des biens. | Monde physique → Inventory |
| Reconnaissance documentaire | Faciliter l'acquisition des connaissances associées aux biens. | Documents → Inventory |
| Analyse | Faciliter l'exploitation des connaissances accumulées. | Inventory → Utilisateur |

La vision est validée dans son principe. La conception technique, les arbitrages détaillés et la réalisation restent à venir. V4 conserve son périmètre actuel.
