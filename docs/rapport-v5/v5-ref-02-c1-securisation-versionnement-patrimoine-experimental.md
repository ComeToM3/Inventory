# V5-REF-02-C1 — Sécurisation effective et versionnement du patrimoine expérimental

| | |
|---|---|
| **Mandat** | V5-REF-02-C1 |
| **Date** | 19 décembre 2026 |
| **Précédents** | [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md) (audit), [V5-REF-02](v5-ref-02-conservation-patrimoine-experimental.md) (conservation et plan) |
| **Nature** | Exécution du plan de V5-REF-02 : versionnement local, exclusions, sauvegarde chiffrée sur USB, vérification de restauration, traitement documentaire de C21 |
| **Hors périmètre respecté** | Aucune modification fonctionnelle, expérimentation, benchmark ni intervention Android. Aucun push, fusion ni réécriture d'historique. Aucun formatage, aucun écrasement. Aucun service externe |

---

## 0. Synthèse

- **Versionné.** Le laboratoire est versionné **localement** sur `experiment/v5-01` (5 commits, tête `45df5b3`). Les exclusions sont actives et vérifiées. La branche n'a jamais été poussée.
- **Sauvegardé.** Une sauvegarde **privée, chiffrée (GnuPG AES-256) et vérifiée** existe sur la clé USB Lexar 32 Go :
  - 7 108 fichiers, 11,58 Go, en 3 volumes chiffrés ;
  - y figurent les niveaux T1, T2 et T4, les modèles et moteurs de l'ensemble D, les poids MiniLM C10, tous les manifestes (y compris restreints), les rapports V5, le bundle Git et les instructions ;
  - un bundle complémentaire, non chiffré et sans contenu restreint, couvre le dernier commit documentaire.
- **Restauration prouvée** dans un dossier vide, à partir des volumes relus sur la clé :
  - 7 108 fichiers sur 7 108 conformes ;
  - branche reconstituée identique (même commit, même arbre, `git fsck --full` sans erreur) ;
  - 3 032 fichiers versionnés identiques à ceux de l'archive.
- **Documentation.** Le nom de personne de C21 est occulté (commit `610ce05`) ; il subsiste dans l'historique publié (§8).
- **Constat nouveau.** Un fichier versionné du laboratoire, `tooling/c21_annotate.py`, contient des données tirées des documents restreints, dont ce même nom. C'est un faux négatif du classement de V5-REF-02. L'historique n'étant pas réécrit, la branche est **non publiable en l'état**.

## 1. Support utilisé

| Propriété | Valeur |
|---|---|
| Matériel | Lexar JumpDrive, USB, disque n° 3, partitionnement MBR, 32 078 036 992 octets |
| Volume | `G:`, **FAT32**, libellé « DEBIAN 13_6 », 32 060 194 816 octets |
| Contenu préexistant | Clé d'installation Debian 13.6 « Trixie » netinst amorçable, environ 963 Mo. **Non modifiée** : aucun fichier existant écrit, déplacé ou supprimé |
| Espace libre | 31 051 022 336 octets avant ; 19 455 279 104 octets après |
| Destination | `G:\Inventory-V5-sauvegarde-20261219\`, nouveau dossier, **confirmée par le propriétaire** avant écriture |
| Adaptation au système de fichiers | Limite FAT32 de 4 Go par fichier : archive découpée en volumes de 3 900 Mio, sans formatage |

## 2. Ensembles sauvegardés

Contenu de l'archive chiffrée. Le détail fichier par fichier figure dans `BACKUP_MANIFEST.tsv` à l'intérieur de l'archive (chemin, taille, SHA-256, niveau).

| Ensemble | Fichiers | Octets | Contenu |
|---|---:|---:|---|
| T1 versionnable | 3 023 | 26 068 190 | Sources, scripts, corpus synthétiques, protocoles, résultats admissibles |
| T2 restreint | 3 992 | 882 701 445 | Documents ATI, FCC et tiers, leurs dérivés par document |
| T3 retenu | 26 | 10 231 015 121 | Ensemble D : 7 GGUF et 2 archives llama.cpp `b13083`. S'y ajoutent les métadonnées de téléchargement Hugging Face, tessdata, EfficientNet, l'AAR LiteRT et les classes Tesseract |
| T4 | 20 | 368 548 088 | Poids MiniLM entraînés en C10 |
| Manifestes de conservation | 12 | 3 468 721 | `experiments/_conservation/` en entier, y compris `restricted/` ; `experiments/.gitignore` |
| Documentation V5 | 33 | 508 635 | `docs/rapport-v5/` (C21 occulté) et Blueprint V5, instantané de `main` |
| Restauration | 2 | 64 465 705 | `inventory-experiment-v5-01.bundle` (64 461 866 octets, historique complet, tête `7185121`) ; `00_RESTAURATION.md` |
| **Total** | **7 108** | **11 576 775 905** | Plus `BACKUP_MANIFEST.tsv` |

**Ajout justifié à l'ensemble D.** Environ 33 Mo de ressources T3 hors D sont inclus : tessdata, EfficientNet, AAR LiteRT, classes Tesseract, métadonnées de téléchargement. Leur provenance n'est pas consignée (V5-REF-02 §7), donc leur réacquisition à l'identique n'est pas assurée.

**Exclus, conformément au mandat :**

- le cache Hugging Face (révisions consignées) ;
- les artefacts régénérables T5 : `build/`, `.dart_tool/`, caches, soit 6 329 fichiers et 3,38 Go ;
- les répertoires `extract/` de llama.cpp (95 fichiers), régénérables depuis les archives sauvegardées.

**Fichiers sur la clé :**

| Fichier | Octets | SHA-256 |
|---|---:|---|
| `inventory-v5-patrimoine.tar.gpg.part00` | 4 089 446 400 | `1d375e6011a87098dadd37b5259765e52f2b2ced3466847123921278565ed511` |
| `inventory-v5-patrimoine.tar.gpg.part01` | 4 089 446 400 | `b3ea4313ceb92f42dcc8b21bbd0c8bc3cb9fe4121f838faad893a4325d1718d7` |
| `inventory-v5-patrimoine.tar.gpg.part02` | 3 416 742 102 | `67ea90efc256c73663a42012efe3fb5487ccda4353ab60092a556fecbce2cbe0` |
| Flux chiffré complet (concaténation) | 11 595 634 902 | `d2fa168ecbc0123cb8bd8f19c44db4138bc162bbe6f0410694a97ae0cc8a69fc` |
| `inventory-experiment-v5-01-complement-1.bundle` (en clair, `7185121..45df5b3`) | 1 684 | `03d7ba9083023b22c7caaa740b73d8469e8997632ec77a8de75ba2cc861815fe` |
| `00_RESTAURATION-complement-1.md` | 1 224 | `1aa418457f04ece2ac57cc9327ee4bf89d24302a7714d45000b7b74d1fa5e58e` |
| `00_RESTAURATION.md`, `SHA256SUMS-volumes.txt`, `SHA256SUMS-complement-1.txt` | — | Instructions et empreintes, en clair, sans contenu restreint |

## 3. Mécanisme de chiffrement

Mécanisme **validé par le propriétaire** avant usage.

- **Outil :** GnuPG 2.4.9 (environnement Git Bash), en chiffrement symétrique OpenPGP.
- **Paramètres :**
  - algorithme AES-256 (`gpg` rapporte « AES256.CFB encrypted data ») ;
  - dérivation de la clé S2K itérée et salée, SHA-512, 65 011 712 itérations ;
  - contrôle d'intégrité OpenPGP intégré ; aucun avertissement d'intégrité au déchiffrement ;
  - aucune compression.
- **Chaîne d'exécution :** `tar` (format POSIX), puis `gpg --symmetric`, puis `split` en volumes de 3 900 Mio. Une empreinte du flux chiffré est calculée au passage.
- **Phrase secrète :**
  - saisie **par le propriétaire uniquement**, dans la fenêtre graphique GnuPG (`pinentry-w32`) : deux fois au chiffrement, une fois au déchiffrement ;
  - mise en cache désactivée (`--no-symkey-cache`, `no-allow-external-cache`) ;
  - répertoire GnuPG dédié et temporaire, la configuration de l'utilisateur n'étant pas touchée ;
  - la phrase ne figure dans aucune commande, aucun script, aucun journal, aucun rapport ni aucun dépôt.
- **Conséquence :** sans cette phrase secrète, l'archive est irrécupérable. Sa conservation relève du propriétaire.

## 4. Preuves d'intégrité et de restauration

| Contrôle | Résultat |
|---|---|
| Sources contre manifestes V5-REF-02, avant la sauvegarde | 0 écart sur les fichiers sauvegardés : empreintes recalculées pour l'archive, identiques |
| Test à blanc de `tar` (sortie `/dev/null`) | 7 109 entrées, exactement la liste attendue |
| Volumes relus sur la clé (`sha256sum -c`) | 3 sur 3 conformes, à deux reprises (après l'écriture, puis après l'ajout du complément) |
| Flux concaténé relu sur la clé | Identique à l'empreinte calculée pendant le chiffrement |
| Déchiffrement depuis la clé | Réussi, phrase secrète retapée (pas de cache) ; état de sortie 0 pour `cat`, `gpg` et `tar` |
| Extraction dans un dossier **vide et séparé** (`%TEMP%\v5ref02c1\restore`) | 7 109 fichiers |
| Empreintes des fichiers restaurés | **7 108 sur 7 108 conformes** à `BACKUP_MANIFEST.tsv` ; ce manifeste est identique à la source |
| `verify_integrity.py --restricted` sur l'arbre restauré | 7 061 conformes, 0 modifié. 6 424 absents, soit exactement les fichiers exclus (6 329 T5 et 95 `extract/`) |
| `git bundle verify`, puis clone depuis le bundle restauré | Historique complet ; tête `7185121`, arbre `819fa00` identiques à la branche ; `git fsck --full` sans erreur |
| Fichiers versionnés du clone comparés aux fichiers restaurés (mêmes filtres Git) | 3 032 comparés, 0 écart |
| Bundle complémentaire appliqué sur ce clone | `git bundle verify` valide, avance rapide jusqu'à `45df5b3`, `git fsck --full` sans erreur |
| Laboratoire d'origine après l'opération | `verify_integrity.py --restricted` : 7 194 conformes, 0 modifié, 0 absent. Aucun écrasement |

Les copies déchiffrées du test, qui contenaient des données restreintes en clair, ont été **supprimées** à l'issue de la vérification. Elles étaient des artefacts du test, pas le patrimoine d'origine.

## 5. Commits réalisés

**Laboratoire : branche locale `experiment/v5-01`, worktree `Inventory-v5-01`, jamais poussée.**

| Commit | Objet | Fichiers |
|---|---|---:|
| `1beec01` | Sources et outillage du laboratoire (`git add -f` pour les 2 classes `PdfBoxSpatialExtract*.class`) | 121 |
| `d0a53c5` | Corpus synthétiques et preuves admissibles (`git add -f` pour `results_c18/_profile/server.log`) | 2 902 |
| `67d055f` | Manifestes de conservation publics (sans `restricted/`) | 8 |
| `7185121` | Activation des exclusions (`experiments/.gitignore`) et mise à jour du README de conservation | 2 |
| `45df5b3` | Réserve de publication sur `c21_annotate.py` (README et manifeste) | 2 |

Avant chaque commit, l'index a été comparé à la liste attendue (égalité stricte), et l'absence de tout fichier du manifeste restreint a été contrôlée.

**Dépôt principal : branche `main`, non poussée.**

| Commit | Objet |
|---|---|
| `610ce05` | Occultation du nom de personne dans C21 (seul fichier du commit) |
| `9573df1` | Commit documentaire proposé par V5-REF-02 : V5-REF-01, V5-REF-02, V5-REF-02-C1 et `README.md` du patrimoine. Lignes `rapport-v5/` de `INDEX.md` (indexation partielle du seul segment `rapport-v5/`, à partir de la version commitée) et de `INDEX-ARCHIVES.md` |
| `47a9260` | Correction : `9573df1` avait embarqué par erreur une modification 4.1 non commitée, la ligne `rapport-v4/` de `INDEX-ARCHIVES.md`, apparue après V5-REF-02 et non recontrôlée avant l'indexation. La ligne commitée reprend son texte de `406a64e` ; la modification 4.1 reste intacte, non commitée, dans la copie de travail. Aucune réécriture |
| Commit suivant | Finalisation de ce rapport (§5, §9, §10) |

Effet cumulé des commits V5 par rapport à `origin/main` : uniquement les rapports V5, le point d'entrée, C21 et les deux lignes `rapport-v5/` des index.

## 6. Exclusions appliquées

`experiments/.gitignore` est dérivé de `_conservation/gitignore.proposed`, avec des chemins relatifs à `experiments/`. Il comporte 188 règles et exclut :

- les fichiers T2 ;
- les fichiers T3 ;
- les poids T4 ;
- les artefacts T5 ;
- `_conservation/restricted/`.

| Vérification | Résultat |
|---|---|
| Fichiers de la liste blanche exclus par les nouvelles règles | 0. Seuls 3 témoins étaient exclus par les règles préexistantes du laboratoire ; ils ont été ajoutés explicitement |
| Fichiers non retenus du laboratoire **non** exclus | 0. 10 462 fichiers non retenus, tous exclus |
| Fichiers non suivis sous `experiments/` après les commits | 0 |
| `_conservation/restricted/` | Exclu (vérifié par `git check-ignore`) |

L'exclusion Git n'est pas une conservation. Les éléments exclus sont protégés par la sauvegarde chiffrée, pas par Git.

## 7. Constat nouveau : faux négatif du classement de confidentialité

En recherchant si le nom occulté dans C21 subsistait dans les historiques, j'ai trouvé `experiments/v5_01_lab/tooling/c21_annotate.py`, versionné dans `1beec01`. Ce script contient en dur des annotations manuelles C21 tirées de documents ATI :

- le nom d'une personne physique ;
- des libellés et montants de documents.

Le classement de V5-REF-02 l'avait retenu en T1. La règle par contenu de V5-REF-02 n'était appliquée aux scripts que pour les longues séquences de mots, ce qui explique l'oubli.

Traitement, dans le périmètre autorisé :

- **Aucune réécriture d'historique** : interdite par le mandat.
- **Fichier du laboratoire non modifié** : aucune modification du laboratoire.
- **Reclassement en T2** dans le manifeste public, et réserve consignée dans `_conservation/README.md` (commit `45df5b3`).
- **Conséquence :** `experiment/v5-01` et ses bundles **ne sont pas publiables en l'état**. Ils restent locaux ou dans la sauvegarde privée chiffrée.
- **Recontrôle** des fichiers versionnés : recherche des noms de famille figurant dans les noms de fichiers ATI, et des mentions de signataire (« Fait par », « Prepared by »…). Aucune autre occurrence n'a été trouvée ; les correspondances dans les binaires sont des chaînes techniques « signature ».

**Ce constat corrige V5-REF-02 §2** : ses contrôles de confidentialité sur T1 n'étaient pas exhaustifs. Le classement demeure une aide conservatrice, pas une certification.

## 8. Traitement documentaire de C21

| Élément | Traitement |
|---|---|
| Version courante de `v5-01-c21-consolidation-relationnelle-qualification-autonome.md` | Deux occurrences du nom remplacées par « [personne nommée — occulté¹] » (§2 et §4 du rapport C21) ; note d'occultation datée ajoutée en fin de rapport. Aucun autre mot, résultat, chiffre ni conclusion modifié (contrôlé par `git diff --word-diff`). Commit `610ce05` |
| Historique publié (`origin/main`, dépôt **public**) | Le nom **subsiste** dans `b6934d3` (11 décembre 2026, visible sur `origin/main`) et dans toute révision ultérieure de `origin/main` jusqu'à un push du commit d'occultation. L'occultation ne sera visible publiquement qu'après un push, soumis à autorisation distincte. Même alors, l'ancien texte restera accessible dans l'historique publié. Aucune réécriture n'a été faite ; seule une décision du propriétaire pourrait l'autoriser |
| Historique local du laboratoire | Le nom figure dans `c21_annotate.py` (`1beec01`), branche locale non publiée (§7) |
| Copie locale non suivie | `Inventory-v5-01/docs/rapport-v5/` contient une copie T0 de C21 non occultée. Elle est locale, hors Git, et n'a pas été modifiée |
| Sauvegarde | L'instantané documentaire sauvegardé contient la version occultée. Les données restreintes, noms compris, y sont chiffrées |

**Conservation des corpus ATI et FCC.** Ils sont conservés exclusivement à titre privé : sur le poste et dans la sauvegarde chiffrée. Ils ne sont dans aucun dépôt et n'ont été transmis à aucun service externe, dans les limites des conditions d'usage consignées (évaluation locale, ni redistribution, ni entraînement).

## 9. État final des branches et worktrees

| Élément | État |
|---|---|
| `main` (`C:\Users\ComeToM3\Dev\Inventory`) | 4 commits V5 locaux au-dessus de `406a64e` (= `origin/main`) : `610ce05`, `9573df1`, `47a9260` et la finalisation de ce rapport. **Non poussés.** Les travaux 4.1 non commités sont intacts ; leur effet cumulé est hors des commits V5 |
| `experiment/v5-01` (`C:\Users\ComeToM3\Dev\Inventory-v5-01`) | `45df5b3`, 5 commits au-dessus de `7158dbd`, **local uniquement**, aucune fusion. Modifications non suivies préexistantes inchangées : copie du Blueprint et copies `docs/` |
| Remote | `origin` public, branche `main` seulement, inchangé |
| Worktrees | 2, inchangés. Aucun stash |

## 10. Préservation d'Inventory 4.1

- Aucun fichier source, test ni rapport 4.1 n'a été modifié. Le chantier parallèle a poursuivi ses travaux pendant le mandat : `docs/rapport-v4.1/` et diverses modifications.
- Dans `docs/INDEX.md`, seul le segment `rapport-v5/` a été commité. La même ligne porte aussi une modification 4.1 (décompte `rapport-v4/`), restée hors commit. Le commit a été construit à partir de la version commitée du fichier ; les modifications 4.1 restent en l'état dans la copie de travail.
- Dans `docs/INDEX-ARCHIVES.md`, une ligne 4.1 a été embarquée par erreur dans `9573df1`, puis retirée de l'effet commité par `47a9260`. La copie de travail 4.1 est restée identique tout du long (vérifié par comparaison octet par octet).
- Le commit `610ce05` touche un rapport V5 (C21) que le chantier 4.1 ne modifie pas.

## 11. Limites et risques résiduels

| Risque | Portée |
|---|---|
| **Une seule copie indépendante**, sur une clé qui est aussi une clé d'installation Debian | Si la clé est reflashée, perdue ou défaillante, la sauvegarde disparaît. Une seconde copie, sur un autre support et dans un autre lieu, réduirait ce risque |
| Phrase secrète | Point unique de défaillance ; détenue par le propriétaire seul |
| FAT32 | Pas de journalisation : un retrait brutal pendant une écriture peut corrompre des fichiers. La revérification `sha256sum -c` est possible à tout moment |
| Instantané daté du 2026-12-19 | Toute évolution ultérieure du laboratoire n'est pas couverte, hors bundle complémentaire |
| Bundle complémentaire en clair | Contient uniquement deux fichiers documentaires sans contenu restreint |
| Branche non publiable (§7) ; nom C21 dans l'historique publié (§8) | Décisions du propriétaire si une publication ou un nettoyage est envisagé |
| Cache Hugging Face non sauvegardé | Récupérable par révision tant que les dépôts amont existent |
| Fichiers de travail dans `%TEMP%\v5ref02` et `%TEMP%\v5ref02c1` | Listes de fichiers citant des noms de fichiers ATI, bundles et scripts, sans données documentaires en clair. Suppression recommandée par le propriétaire |
| Classement de confidentialité | Un faux négatif avéré (§7) ; d'autres extraits très courts ne peuvent être exclus |

## 12. Niveau de preuve

- **Décision approuvée :** destination et mécanisme de chiffrement validés par le propriétaire.
- **Implémentation présente :** commits, exclusions, sauvegarde.
- **Qualification technique :** empreintes, test à blanc de `tar`, déchiffrement réel, extraction, `git bundle verify`, clone, `git fsck --full`, comparaison des fichiers versionnés.
- **Restauration effective** observée dans un dossier vide.
- **Pas de réception par l'utilisateur.**

## 13. Verdict

| Question | Verdict |
|---|---|
| **Sécurisé ?** | **Oui, avec une réserve.** Les éléments irremplaçables (T1, T2, T4) et les ressources retenues existent désormais dans une copie indépendante, privée, chiffrée et vérifiée. Réserve : copie unique, sur un support à usage mixte (§11) |
| **Versionné ?** | **Oui, localement.** 3 032 fichiers suivis sur `experiment/v5-01`, exclusions actives et vérifiées. Branche non publiable en l'état (§7) |
| **Restaurable ?** | **Oui, vérifié.** Déchiffrement, 7 108 sur 7 108 fichiers conformes, branche reconstituée identique |
| **Disponible pour la reprise des recherches ?** | **Oui, sous les conditions de reprise** du point d'entrée [`README.md`](README.md) §6 : décision du propriétaire, environnement à reconstituer, jar PdfBox à réacquérir |
| **Inventory 4.1 inchangé ?** | **Oui** |

Le mandat s'arrête ici. V5-REF-03 et toute nouvelle expérimentation ne sont pas engagés.
