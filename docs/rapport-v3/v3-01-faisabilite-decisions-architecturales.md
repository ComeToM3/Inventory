# V3-01 — Faisabilité et décisions architecturales

**Date :** 25 novembre 2026  
**Plan validé :** `docs/Inventory-v3.md`  
**Statut des recommandations :** proposées, non approuvées  
**Application V2 :** non modifiée

---

## 1. Résumé exécutif

Les fondations de données peuvent rester celles de V2 : schéma SQLite **15**, `.invbackup` format **2**, données **3**. Le titre saisi reste dans `nodes.name`. La forme affichée se calcule. Aucune seconde colonne.

La correction orthographique silencieuse est **à reporter**. Hunspell français met **49,7 s** pour proposer `randonee`, et sa première suggestion est `randonne`, pas `randonnée`. Une règle sans seuil inventé (une seule graphie à distance 1) est rapide, ne dénature pas ce corpus, et laisse passer une grande partie des fautes attendues. Elle ne couvre pas le besoin validé.

Le repli proposé, non approuvé : conserver le texte, mettre une majuscule initiale à chaque mot lorsque le titre est entièrement en minuscules, ne corriger aucune lettre.

Windows est **faisable sous conditions**. Le poste n’a pas Visual Studio C++, donc aucune application Windows n’a été compilée. `flutter_image_compress` 2.5.1 ne déclare pas Windows. La sauvegarde Android passe par un canal SAF à remplacer au moment du portage, pas par un nouveau format.

Les photos d’essai sont synthétiques. À 22 px, 128, 256, 320 et 1280 se confondent. À la taille d’une fiche (aperçu 240 px de large), 128 pixellise les scènes peu contrastées. Proposition : **côté long 320, WebP qualité 80**, anciens fichiers laissés tels quels. Le choix reste à l’utilisateur.

**Verdict : FAISABILITÉ V3 CONFIRMÉE SOUS RÉSERVES CIBLÉES**

## 2. Périmètre réellement étudié

Études A, B, C et D. Prototypes hors du projet, dans `%TEMP%\inventory-v301`. Aucune dépendance ajoutée à Inventory. Aucun runner `windows/` dans le dépôt. Aucune installation sur le Motorola. Aucune photo personnelle.

Les sauvegardes de développement disponibles sont deux fichiers de novembre 2026, format **1** / données **1**, sans média. Le codec actuel les lit. Un aller-retour média format 2 n’a pas été produit : le test existant `backup_media_roundtrip_test.dart`, lancé sur cette machine, échoue avant le média avec `InventoryException(parentRequired)`. Ce n’est pas une preuve contre le format.

## 3. Sources

Code : `InventoryName`, `InventoryEngine` (écritures du nom), `InventoryIconResolver`, `GoodsPhotoStore`, `GoodsDocumentStore`, `AndroidDocumentStore`, `MainActivity.kt`, codec et média de sauvegarde, `pubspec.yaml`, `pubspec.lock`.

Paquets installés : drift 2.35.4, drift_flutter 0.3.1, sqlite3 3.5.2, sqlite3_flutter_libs 0.6.0+eol, path_provider 2.1.6, file_picker 13.4.1, image_picker 1.2.4, image_picker_windows 0.2.2, flutter_image_compress 2.5.1, open_filex 5.0.0.

Outils : Flutter 3.44.2, Dart 3.12.2, ImageMagick 7.1.2. `flutter doctor` : Visual Studio absent (charge C++ non installée). Non installée pendant ce mandat.

Dictionnaires, téléchargés hors dépôt : Hunspell `fr` (Grammalecte / MPL-2.0), `en` (SCOWL), `es` (es_ES, GPL-3 ou LGPL-3 ou MPL-1.1, au choix). Moteur d’essai : spylls 0.1.7 (MPL-2.0), Python, pas un paquet Flutter.

## 4. Étude A — Correction linguistique

Solutions examinées, et seulement celles-là :

| Solution | Écartée ou mesurée | Motif |
|---|---|---|
| Modèle neuronal, service distant | Écartée | Hors ligne, disproportionnée |
| Hunspell complet via spylls | Mesurée | Moteur réel, trois langues séparées |
| Stems des trois `.dic` + distance de Damerau-Levenshtein 1, correction seulement s’il existe une seule graphie | Mesurée | Variante légère, sans score de confiance inventé |
| Repli de casse | Mesurée | Aucune orthographe |

Un dictionnaire par langue ne mélange pas les langues. La règle testée : si le mot est valide dans **une** des trois langues, on ne le change pas ; sinon on ne remplace que s’**une seule** langue propose **une seule** graphie, ou si une seule graphie accentuée correspond exactement une fois les accents retirés.

Les mots avec une majuscule, un chiffre, un trait d’union, ou moins de 4 lettres ne sont pas corrigés. Hunspell ne fournit pas de score. Aucun seuil du type « 10 fois plus fréquent » n’a été introduit.

## 5. Résultats expérimentaux linguistiques

**Mesuré.**

| Mesure | Résultat |
|---|---|
| Chargement Hunspell | anglais 0,24 s ; espagnol 0,51 s ; français 0,75 s |
| `suggest("campig")` anglais | 0,10 s → `camping`, `cam pig`, `cam-pig`, `campaign` |
| `suggest("randonee")` français | **49,7 s** → `randonne`, `randonnée`, `andorrane` |
| Stems chargés | fr 79 994, en 48 239, es 54 834 ; 0,67 s |
| Mémoire Python des stems | pic tracemalloc **62 Mo** |
| Fichiers `.dic` + `.aff` | environ 2,5 Mo + 0,37 Mo |
| Temps stem, 26 titres | **0,13 ms** par titre |

La première suggestion française de `randonee` est `randonne`. L’appliquer changerait le sens. Les trois suggestions interdisent une correction automatique sans inventer un seuil. Cinquante secondes par mot rendent Hunspell inutilisable dans l’arbre.

Sur le correcteur de stems, corrections alignées avec l’attendu : `randonee` → `Randonnée`, `campig` → `Camping`, `cuchilo` → `Cuchillo`, `boite` → `Boîte`, `samsng` → `Samsung`, `recepteur` → `Récepteur`.

Laissées intactes, alors que l’attendu humain les voulait : `phillps`, `cosina`, `baterie`, `cle` (mot trop court), `a` dans `sac a dos`, accent de `materiel` et de `cable` (la forme sans accent existe déjà dans un dictionnaire). `knive`, `rando`, `eneloop`, `osprey` n’ont pas été dénaturés. `garmin` n’a pas été remplacé (4 graphies).

Effets non voulus : `iPhone 12 mini` devient `iPhone 12 Mini` si l’on recase chaque mot minuscule ; `iphone` devient `Iphone`, pas `iPhone`.

Le repli de casse, mesuré à part, ne change aucune lettre. `sac de randonee north face` devient `Sac De Randonee North Face`. `SSD Samsung 990 PRO` et `iPhone 12 mini` restent identiques, parce que le titre contient déjà une majuscule. Il ne réalise pas l’exemple orthographique validé.

**Conclusion A : à reporter.** NO-GO pour intégrer F07. Le repli de casse est une recommandation distincte, pas une approbation.

## 6. Licences

| Élément | Licence constatée | Redistribution gratuite |
|---|---|---|
| spylls 0.1.7 | MPL-2.0 | Le fichier couvert reste MPL. Pas un plugin Flutter. Intégration non faite. |
| Dictionnaire fr (Grammalecte, wooorm) | MPL-2.0 | Le fichier du dictionnaire reste sous MPL. N’impose pas la licence du reste de l’application. |
| Dictionnaire en (SCOWL) | Permission de copier et distribuer, avec avis de copyright dans les copies et la documentation. Parties domaine public et avis WordNet. | Compatible avec une application gratuite si les avis suivent le dictionnaire. |
| Dictionnaire es (es_ES 2.8) | Au choix : GPL-3 ou ultérieure, LGPL-3 ou ultérieure, ou MPL-1.1 ou ultérieure | Choisir MPL évite d’imposer la GPL à l’application. Les obligations du fichier restent. |
| Listes FrequencyWords (non utilisées pour les scores) | Code MIT, contenu CC-BY-SA-4.0 | Share-alike peu adapté à une application dont la licence n’est pas choisie. Non retenues. |

La licence n’est pas le motif du NO-GO. Le motif est la fiabilité et le temps. Aucune de ces ressources n’a été ajoutée au projet.

## 7. Contrat du titre — hypothèse A

**Recommandation : hypothèse A.** L’hypothèse B n’est pas nécessaire. Rien de mesuré n’exige de persister la forme affichée. Le correcteur fiable n’existe pas, et le repli de casse se calcule.

Constat V2 : `InventoryName.normalizeForStorage` enregistre le résultat de `display()`. `display()` ne met en capitale que la première lettre, et seulement si le texte stocké n’a aucune majuscule. Cette écriture passe par `createNode`, `updateDetails`, `updateToBuyNeed`, `updateStockProduct`, `updateAndOptionallyMove` et `_writeItemDetails`. Une seule fonction. La longueur maximale (80) et le refus du nom vide restent des validations, distinctes de l’affichage.

Contrat proposé :

- `nodes.name` = texte saisi, après trim, vide refusé, longueur inchangée.
- Ne plus appeler `display()` à l’enregistrement.
- L’affichage passe par `inventoryDisplayName`, déjà utilisé dans les trois espaces. L’étendre ne crée pas un parcours Stock.
- Les noms déjà enregistrés par V2, parfois recasés sur la première lettre, restent l’original disponible. On ne les réécrit pas.
- La recherche actuelle, `moor_contains(n.name, ?, 0)`, interroge le texte stocké. Elle suffit si l’on ne change pas les lettres. Pas de second moteur. Le repli de casse ne demande pas d’index nouveau.
- Les icônes plient déjà les accents dans `InventoryIconResolver.normalize`. Elles continuent de lire `name`.
- Sauvegarde : la clé `name` ne change pas.

SQLite : pas de migration. Sauvegarde : pas de champ nouveau.

## 8. Étude B — Portage Windows

**Faisable sous conditions. Non compilé.**

`flutter devices` voit Windows. `flutter doctor` indique que Visual Studio et la charge « Développement Desktop en C++ » ne sont pas installés. Aucun outil n’a été installé. Aucun dossier `windows/` n’a été créé dans Inventory.

Adaptations minimales, au moment de V3-04, pas avant :

- Les contrôleurs d’export et de restauration appellent `AndroidDocumentStore` (canal `io.github.cometom3.inventory/documents`, `MainActivity.kt`). Sur Windows, choisir le fichier avec `file_picker`, déjà dépendant du projet et déjà déclaré pour Windows. Pas de couche d’abstraction au-delà de ce branchement.
- La caméra n’est pas exigée. `image_picker` 1.2.4 déclare Windows ; le code de `image_picker_windows` ouvre un sélecteur pour la galerie et lève une erreur pour `ImageSource.camera` sans délégué. Non exécuté dans une fenêtre.
- `flutter_image_compress` 2.5.1 ne déclare ni Windows ni Linux. L’encodage WebP des nouvelles photos devra avoir un chemin Windows. Les octets WebP, eux, sont portables. ImageMagick a servi uniquement aux essais.
- `open_filex` 5.0.0 ne déclare que Android et iOS dans son pubspec, mais son Dart lance `cmd /c start` sous Windows. Non exécuté.
- `path_provider` 2.1.6 embarque `path_provider_windows`. `drift` / `sqlite3` 3.5.2 déclarent Windows. `drift_flutter` 0.3.1 ouvre SQLite via ce paquet et `getApplicationSupportDirectory`. Non exécuté dans une application Windows.
- Gestes : l’appui long et le balayage d’espace ne sont pas un modèle souris. À concevoir en V3-04 (menu ou clavier), sans nouvelle interface dans cette étude. Aucun `Platform.isWindows` n’existe dans `lib/`. Le redimensionnement n’a pas de traitement particulier ; il reste à voir dans une vraie fenêtre.

Prérequis avant V3-04 : installer la charge C++ de Visual Studio, puis compiler un runner. Pas avant V3-02.

## 9. Matrice de compatibilité

| Composant | Windows déclaré | Preuve | Adaptation | Android | Bloquant |
|---|---|---|---|---|---|
| Flutter Windows | Oui, si VS C++ | Doctor : VS absent | Installer la charge, plus tard | Aucun | Bloquant pour V3-04 seulement |
| Drift 2.35.4 / sqlite3 3.5.2 | sqlite3 déclare windows | Non exécuté en application | Aucune si le runner ouvre la base | Aucun | Non, jusqu’à la compilation |
| drift_flutter 0.3.1 | Via sqlite3 et path_provider | Non exécuté | Vérifier le répertoire privé au premier lancement | Aucun | Non |
| path_provider 2.1.6 | `path_provider_windows` présent | Non exécuté | Aucune anticipée | Aucun | Non |
| file_picker 13.4.1 | `windows_file_picker` | Non exécuté | S’en servir à la place du SAF | Aucun si le canal Android reste | Non |
| Canal SAF | Non | Code Kotlin seulement | Ne pas l’appeler sous Windows | Inchangé | Bloquant pour sauver un fichier, pas pour le format |
| image_picker 1.2.4 | Galerie déclarée ; caméra refusée sans délégué | Lecture du code, pas d’une fenêtre | Sélection de fichier. Pas de caméra | Aucun | Non |
| flutter_image_compress 2.5.1 | Non (android, ios, macos, web, ohos) | pubspec du paquet | Autre encodeur WebP sous Windows seulement | Garder le paquet actuel | Bloquant pour compresser une photo Windows, pas pour Android |
| open_filex 5.0.0 | Code `cmd /c start`, plateforme non déclarée | Non exécuté | Vérifier à V3-04 | Aucun | Non |
| Gestes / fenêtre | Flutter les dessine | Non vu | Équivalent clavier plus tard | Aucun | Non |

## 10. Étude C — Portabilité des sauvegardes

**Le format actuel se conserve.**

Constat de code, confirmé là où un essai a tourné :

- Format 2, données 3, lecture acceptée des formats 1–2 et des données 1–3 (`backup_codec.dart`).
- Intégrité : longueur du payload et SHA-256 dans l’en-tête. `decodeAndVerify` a accepté les deux fichiers de développement.
- Ces fichiers sont en réalité format **1** / données **1** (1 353 et 5 634 octets, 2 et 11 nœuds, aucun `space`, aucun objectif, aucun média). Le codec V2 les lit. Après normalisation, un nœud bien reçoit `objective=donate`, `encodeFile` réécrit, `decodeBytes` relit `donate`. Le validateur traite `objective` comme une chaîne, sans liste fermée.
- `ItemObjective.parse('donate')` lève `invalidStoredData`. `sell` et la chaîne vide (`none`) passent. Mesuré par le test du prototype.
- Les chemins média doivent être relatifs, avec `/`. `BackupMedia.isSafeRelPath` refuse `\`, un chemin absolu et `..`. Mesuré. Le séparateur Windows du fichier temporaire (`backup_exporter.dart`) ne va pas dans l’archive.
- Le journal `pending` / `db_ready` / `committed` est dans la base locale, pas dans le fichier. Il ne voyage pas. Constat de code.
- Une sauvegarde V2 qui contient `donate` n’est pas une obligation de lecture pour le binaire 2.0.0. Effet réel : V2 peut accepter le fichier, écrire la chaîne, puis échouer en relisant le nœud. Ce n’est pas un motif pour passer aux données 4. V3 continue de lire `none`, `sell`, `repair` et les fichiers V2. Pas de migration SQLite : la colonne `objective` n’a pas de CHECK sur les valeurs.

Médias : la règle de chemin est démontrée. Le round-trip d’un fichier format 2 contenant une photo et un document **n’est pas démontré** ici. À faire sur une copie lors de V3-04, pas un nouveau codec.

## 11. Étude D — Optimisation photographique

Paramètres réels de `GoodsPhotoStore` : WebP, côté long max **1280**, qualité **80**, EXIF retiré, un fichier `photos/<uuid>.webp`. `GoodsDocumentStore` copie les justificatifs sans recompression, ailleurs (`documents/`). La séparation tient.

Aucun cliché personnel ni photo d’objet du dépôt n’a été utilisé. Cinq scènes synthétiques 1600×1200 : disque rouge, petit objet, texture, faible contraste, faible lumière. Encodage ImageMagick (libwebp), pas `flutter_image_compress`. Les tailles ne sont pas bit à bit celles du téléphone.

## 12. Résultats et planches

Qualité 80, côté long réel, octets, temps d’encodage ImageMagick.

| Scène | 1280 | 320 | 256 | 128 |
|---|---:|---:|---:|---:|
| simple | 6 752 o, 1280×960, 408 ms | 1 348 o, 320×240, 182 ms | 1 090 o | 600 o |
| small | 2 506 o | 304 o | 256 o | 146 o |
| texture | 68 904 o | 8 588 o | 6 086 o | 2 048 o |
| lowcontrast | 2 424 o | 244 o | 202 o | 116 o |
| lowlight | 2 696 o | 358 o | 266 o | 148 o |

Texture à 320 en qualité 60 : 5 058 octets. Pas de planche séparée pour cette qualité. Elle n’est pas recommandée.

Planches, à ouvrir à l’échelle 100 %. Ce n’est pas une mesure sur l’écran du Motorola. 22 px n’est pas 22 dp physique si l’échelle Windows n’est pas 100 %.

- Fiche, images ramenées à **240 px** de large (la fiche réelle est plus large : `AspectRatio` 4/3, `cacheWidth: 640`) : `docs/rapport-v3/_v301/planche-fiche-240.png`
- Icône **22×22** : `docs/rapport-v3/_v301/planche-icone-22.png`
- Les mêmes 22 px agrandis ×2 au plus proche, pour les voir : `docs/rapport-v3/_v301/planche-icone-22-echelle-200.png`. Ce n’est pas la taille de l’icône.

Colonnes, de gauche à droite : 1280, 320, 256, 128.

Observation : à 22 px, les quatre colonnes se reconnaissent de la même façon. À 240 px, 128 devient bloc sur le faible contraste et la faible lumière ; 256 et 320 restent lisses sur ces scènes. Le petit objet reste un point dans tous les cas.

**Proposition, à trancher :** côté long **320**, qualité **80**. C’est le plus petit palier qui ne casse pas l’aperçu de fiche sur ces scènes, tout en restant inutilement grand pour la seule icône. 128 suffirait à l’icône et non à la fiche telle qu’elle est dessinée. Les photos déjà en 1280 coexistent. Pas de recompression dans ce mandat, ni comme migration obligatoire. Les documents ne suivent pas ce palier.

L’encodeur Windows n’est pas `flutter_image_compress`. Les fichiers WebP produits restent lisibles des deux côtés une fois le chemin Windows choisi.

## 13. Synthèse architecturale

| Sujet | Contrat V2 | Contrat V3 proposé | Justification |
|---|---|---|---|
| Nom original | `name`, parfois recasé à l’écriture | Texte saisi, trim, sans `display()` | Hypothèse A suffisante |
| Titre affiché | Première lettre si tout est en minuscules | Calculé. Repli de casse seulement si l’utilisateur l’accepte. Pas d’orthographe. | F07 non fiable |
| SQLite | 15 | **15** | Aucune colonne nouvelle |
| Format sauvegarde | 2 | **2** | Aucune incompatibilité de structure |
| Données sauvegarde | 3 | **3** | `donate` tient dans la chaîne actuelle |
| Photo | WebP 1280 / q80 | **320 / q80** si l’utilisateur confirme | Planches synthétiques |
| Documents | Copie fidèle | Inchangé | Déjà un autre stockage |
| Android | Livré | Conservé | Aucun changement de plateforme |
| Windows | Absent | Même application, après VS C++, SAF et encodeur photo | Étude B |

Une version majeure n’impose pas un nouveau schéma.

## 14. Impacts sur SQLite et les sauvegardes

Aucun changement de schéma ni de format pour appliquer A, Donner, ou le palier photo des **nouveaux** fichiers. Les anciennes photos restent des WebP valides à 1280. Une recompression ultérieure changerait les octets d’une sauvegarde faite après, pas le contrat.

`donate` dans une sauvegarde relue par V2 peut rendre un nœud illisible après un import qui a réussi. Documenté. Non bloquant pour V3, qui doit lire les sauvegardes V2, pas l’inverse.

## 15. Risques réellement bloquants

- Aucun pour figer SQLite 15 et le format 2 / données 3.
- F07, si on l’imposait quand même : corrections fausses (`randonne`, `campaign`) ou latence (50 s). C’est un blocage de **cette** fonction, pas de V3.
- Windows : pas de compilation tant que Visual Studio C++ n’est pas là. Bloquant pour V3-04, pas pour V3-02.
- Photo Windows : le plugin actuel ne compile pas pour cette cible. Bloquant pour la prise de photo sur Windows, pas pour Android ni pour le modèle.

Risques ordinaires : le test média existant ne passe pas (`parentRequired`) ; le round-trip format 2 avec fichiers reste à rejouer sur une copie. Le journal de restauration n’a pas été rejoué.

## 16. Décisions utilisateur indispensables

1. **F07.** Accepter le NO-GO. Dire si le repli est retenu : majuscules initiales, aucune lettre corrigée, texte original intact. Sans réponse, on n’ajoute pas de correcteur, et on ne change pas l’affichage au-delà du contrat d’écriture.
2. **Photo.** Confirmer 320 / q80, ou choisir 256 ou 1280 en regardant les planches. Sans réponse, l’encodeur reste à 1280 / q80.

Le contrat A (ne plus enregistrer la casse d’affichage) découle de F08, déjà dans le plan validé. Il ne demande pas un second arbitrage si F07 est écarté.

## 17. Éléments facultatifs ou reportables

- Recompression des photos déjà stockées.
- Caméra Windows.
- Orthographe, y compris un moteur « accents seulement ».
- Évolution du format de sauvegarde pour rejeter proprement `donate` sous V2.
- Menu souris des actions rapides : conception de V3-04, pas une fondation.

## 18. Recommandation pour V3-02

Après validation de ces conclusions, V3-02 peut se limiter au contrat d’écriture du nom : `normalizeForStorage` trim et valide, il n’applique plus `display()`. Pas de migration. Pas de format nouveau. Pas de portage. Pas de changement photo tant que le palier n’est pas confirmé. Pas de correcteur.

L’inventaire personnel peut attendre cette écriture stable, puis commencer sur Android sans Windows et sans F07. Les nouvelles photos resteront en 1280 / q80 tant que le palier n’est pas choisi ; ce n’est pas destructif.

## 19. Absence de modification applicative

Aucun fichier sous `lib/`, `test/`, `android/`, `pubspec.yaml` ou `pubspec.lock` n’a été modifié. `git status` : seuls des fichiers non suivis déjà présents (`dist/`, rapports) et les documents de ce mandat. Aucun commit, branche, runner Windows, ni installation sur le Motorola.

Le test Flutter lancé dans le dépôt a seulement exécuté un test existant. Il a échoué. Il n’a pas été modifié.

Preuves visuelles : `docs/rapport-v3/_v301/`. Prototypes laissés dans le répertoire temporaire, hors des sources.

## 20. Verdict

**FAISABILITÉ V3 CONFIRMÉE SOUS RÉSERVES CIBLÉES**

Réserves : NO-GO F07 à confirmer, palier photo à confirmer, Windows non compilé, round-trip média format 2 non redémontré de bout en bout.

V3-02 n’est pas commencé.
