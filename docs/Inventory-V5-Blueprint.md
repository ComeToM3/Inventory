# Inventory V5 — Blueprint

**Orientation : acquisition documentaire numérique, interprétation informationnelle et exploitation dans Analyse**  
**Date : 6 décembre 2026** · **Révision ciblée : 7 décembre 2026 (V5-02)**  
**Statut : vision fonctionnelle validée — sélection technologique documentaire proposée (V5-02) — conception détaillée à venir**

## 1. Résumé directeur

Inventory V5 prolonge la mémoire externe active de la vie matérielle en permettant d'acquérir, de conserver et d'exploiter les informations contenues dans les documents associés aux éléments de l'inventaire.

Le **périmètre technologique actif** de V5 est recentré sur les **documents numériques contenant du texte directement exploitable** (notamment PDF texte), leur interprétation structurée et leur exploitation. La reconnaissance visuelle des biens, l'extraction depuis les images et l'OCR sont des capacités **reportées** : orientations possibles non abandonnées, mais hors sélection technologique active de V5 (voir `docs/rapport-v5/v5-02-selection-technologique.md`).

L'utilisateur peut joindre plusieurs documents à un bien, notamment des factures, reçus et fichiers numériques. Lorsque leur contenu textuel peut être interprété, Inventory propose des informations structurées que l'utilisateur vérifie, corrige et confirme. Le bien concerné apparaît alors dans Analyse, une projection arborescente respectant son emplacement et sa hiérarchie d'origine. La conservation d'un justificatif reste utile même sans interprétation.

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

Le partage Android vers Inventory, l'importation de plusieurs fichiers en une opération et la photographie directe sont des pistes ergonomiques à étudier, non des parcours supplémentaires déjà arrêtés. Aucune connexion bancaire, messagerie ou plateforme marchande n'est exigée.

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

## 6. Parcours fonctionnel de référence

### 6.1 Acquisition documentaire

1. L'utilisateur crée ou consulte un bien dans son emplacement habituel.
2. Il utilise Documents pour joindre un ou plusieurs fichiers.
3. Inventory conserve les documents et propose, lorsque possible, les informations reconnues.
4. L'utilisateur vérifie, corrige et confirme les informations qu'il souhaite conserver.
5. Les données confirmées sont associées au bien existant.
6. Le bien apparaît automatiquement dans Analyse, à son emplacement d'origine, avec les ancêtres nécessaires à sa représentation.
7. L'utilisateur consulte et exploite les informations dans Analyse selon ses besoins.

Aucune création manuelle d'un second bien, aucun déplacement et aucune double saisie ne sont nécessaires. Un bien sans données documentaires confirmées reste pleinement utilisable dans Biens. Le comportement exact des documents non interprétés dans Analyse reste à définir.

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

Une photographie utilisée pour créer un bien ne constitue pas, à elle seule, une donnée d'acquisition documentaire justifiant sa projection dans Analyse.

La reconnaissance visuelle doit enrichir Inventory sans introduire de nouvel espace, de fiche spécialisée ou de parcours parallèle.

## 7. Analyse — projection informationnelle

### 7.1 Structure validée

Analyse reprend la logique de projection déjà employée dans Actions : les éléments concernés sont représentés selon une finalité distincte sans duplication de leur identité matérielle. L'organisation spatiale et les relations d'origine sont conservées.

Exemple fictif :

```text
BIENS                                  ANALYSE
Inventaire             5 450 $         Inventaire             7 200 $
└─ Atelier             5 450 $         └─ Atelier             7 200 $
   ├─ Matériel photo   4 000 $            ├─ Matériel photo   5 000 $
   │  ├─ Appareil      2 500 $            │  ├─ Appareil      3 200 $
   │  └─ Objectif      1 500 $            │  └─ Objectif      1 800 $
   └─ Ordinateur       1 450 $            └─ Ordinateur       2 200 $
Valeur actuelle                        Coût historique hors taxes
```

Les montants illustrent deux perspectives distinctes sur les mêmes biens. Les regroupements par année ou commerçant ne remplacent pas la hiérarchie matérielle retenue. Ils peuvent constituer des critères de sélection ou d'analyse, si leur utilité est confirmée.

### 7.2 Exposition propre à Analyse

Le socle arborescent commun doit être réutilisé : hiérarchie, identité visuelle, dépliage et mécanismes de consultation pertinents. Les informations exposées et les interactions autorisées dépendent de la finalité analytique. La reproduction mécanique de toutes les actions de Biens n'est pas requise.

Une possibilité est de sélectionner la mesure affichée à droite des lignes, avec agrégation correspondante des branches : coût d'acquisition hors taxes, taxes payées, coût total ou valeur actuelle. Des informations telles que la date, le commerçant et les justificatifs peuvent être consultées dans cet espace. Le détail de la présentation, des contrôles et des sous-lignes reste ouvert.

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

Tous les biens associés à cette facture partagent le même justificatif original, accessible intégralement depuis le bouton Documents de chacun. Chaque bien conserve les informations d'acquisition qui lui sont propres et apparaît dans Analyse selon sa hiérarchie matérielle. La facture ne doit pas être dupliquée ni son montant total attribué à chacun des biens.

Cette orientation fonctionnelle précise le parcours attendu sans arrêter le modèle de stockage, les règles de rapprochement, le traitement des quantités ou les modalités de ventilation des montants communs.

Exemple : une facture contient deux biens de 100 $ et 200 $, ainsi que 44,93 $ de taxes totales. Associer la facture aux deux biens ne doit pas produire 600 $ d'achats ni 89,86 $ de taxes. L'attribution des taxes à chaque ligne doit reposer sur les informations disponibles et des règles explicites ; une ventilation inconnue ne doit pas être présentée comme certaine.

### 8.3 Cycle de vie et conservation

Le modèle devra distinguer les documents, les informations extraites, les données confirmées et les associations aux éléments. Il devra traiter les corrections, remplacements, doublons, déplacements et suppressions, ainsi que la sauvegarde et la restauration. La conservation des justificatifs après la sortie d'un bien est une question importante pour l'usage administratif ; aucune politique de rétention nouvelle n'est arrêtée à ce stade.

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
| Projection Analyse à l'emplacement d'origine | Validé |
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

## 12. Préparation de la conception V5

La conception détaillée commencera à partir de l'état réel d'Inventory après consolidation de V4. Elle devra examiner les mécanismes documentaires, les modèles de données, les projections arborescentes, la sauvegarde et les conventions ergonomiques en vigueur. Le présent document ne présume pas leur implémentation exacte.

Les travaux préparatoires documentaires (V5-00 à V5-02) ont établi une **sélection technologique proposée** pour la chaîne PDF texte + interprétation propre. La conception (V5-03, si autorisée) devra résoudre l'intégrité documentaire (dont multi-biens), définir le parcours de confirmation et préciser Analyse **sans** réouvrir inutilement la qualification PdfBox, et **sans** réintroduire vision/OCR sans nouvelle décision.

Les choix d'implémentation resteront proportionnés aux besoins validés. Aucune séquence de mandats de développement n'est autorisée par ce Blueprint seul ni par V5-02 seul.

La reconnaissance visuelle a fait l'objet d'expérimentations (V5-01). Son utilité réelle pour Inventory n'a pas justifié une rétention technologique immédiate ; toute reprise exigera une nouvelle démonstration d'utilité et une décision explicite.

La sélection documentaire active (PdfBox + orientation moteur propre) reste **soumise à validation propriétaire** (rapport V5-02). Elle ne constitue pas une autorisation d'intégration produit.

## 13. Critères de réussite prospectifs

- L'utilisateur peut continuer à utiliser les quatre espaces existants sans utiliser Analyse.
- Plusieurs documents peuvent être associés à un bien sans alourdir sa fiche principale.
- Les informations reconnues peuvent être corrigées et confirmées ; les erreurs ne deviennent pas silencieusement des faits.
- Le bien concerné apparaît dans Analyse au même emplacement, sans duplication.
- Les informations analytiques sont consultables et exploitables sans modifier la structure matérielle.
- Les agrégations et extractions respectent le sens des données et évitent les doubles comptes.
- Les documents et associations restent cohérents au cours des opérations prises en charge et des sauvegardes/restaurations.
- Le parcours réel réduit l'effort de saisie et préserve la simplicité quotidienne.
- L'utilisateur conserve la maîtrise des informations documentaires avant confirmation.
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
