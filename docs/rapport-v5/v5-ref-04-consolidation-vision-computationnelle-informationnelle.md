# V5-REF-04 — Consolidation de la vision computationnelle et informationnelle de V5

| | |
|---|---|
| **Mandat** | V5-REF-04 |
| **Date** | 19 décembre 2026 |
| **Précédents** | [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md), [V5-REF-02](v5-ref-02-conservation-patrimoine-experimental.md), [V5-REF-02-C1](v5-ref-02-c1-securisation-versionnement-patrimoine-experimental.md), [V5-REF-03](v5-ref-03-qualification-materielle-windows.md), rapports V5-01 à C21 |
| **Nature** | Mandat documentaire et de conservation : formalisation des principes directeurs computationnels et informationnels de V5 ; préparation de la conservation des résultats V5-REF-03 |
| **Hors périmètre respecté** | Aucune modification du produit Inventory. Aucune inférence, aucune interprétation documentaire, aucun rescorage. Corpus, oracles, prompts gelés et résultats historiques intacts (vérification d'intégrité). Aucune sélection de modèle, moteur ou architecture. Aucune intervention Linux, ChromeOS ou Android ; aucun paramètre système modifié. V5-02 et V5-03 non rouverts. Travaux 4.1 non touchés hors trois segments de lignes propres à V5 (§9). Sauvegarde USB intacte. Aucun commit, push, transfert externe ni fusion |

---

## 0. Synthèse

- **Vision formalisée.** Les principes demandés (organisation des traitements, délégation des ressources, fidélité, tolérance contrôlée, autonomie proportionnée, asynchronisme, sobriété, intervention humaine sélective, cadre d'évaluation) forment le nouveau **§12 bis du Blueprint V5**. Chaque énoncé est marqué comme principe, acquis expérimental ou hypothèse. Deux phrases de renvoi relient le §12 bis aux documents directeurs de pérennité et d'environnement distribué, qui conservent leur statut. Le référentiel fonctionnel n'est pas modifié : V5 y reste une orientation prospective (`REP-04`).
- **Constat nouveau, significatif pour la comparabilité.** Les scripts d'évaluation historiques comptent un montant comme « correct » lorsque l'écart absolu atteint au plus **0,06 $** (C2, C4, C5, C7) ou **0,08 $** (C6, C10, C11, C15, C19 à C21, donc aussi C16 et V5-REF-03). Aucun rapport ne l'énonce. Les exactitudes historiques ne sont donc pas des exactitudes strictes au cent près. Elles restent la référence historique ; aucune n'a été recalculée.
- **Conservation V5-REF-03 préparée.**
  - Un manifeste complémentaire recense 1 021 fichiers : 908 versionnables (T1, 8,4 Mio) et 113 externes téléchargeables (T3, 1,83 Gio).
  - S'y ajoutent les configurations de référence, la provenance des moteurs et une liste blanche de 914 chemins, vérifiée par simulation `git add --dry-run`.
  - Rien n'est commité et la sauvegarde USB n'est pas modifiée. Elle ne contient donc pas ces résultats.
- **C22 non engagé.** Sa condition première, un corpus documentaire indépendant, n'est pas réunie. Les autres conditions sont recensées au §8.

---

## 1. Besoin et finalité

Le propriétaire demande de formaliser, à partir des résultats expérimentaux, des capacités matérielles mesurées et de la vision d'Inventory, les principes qui guideront la suite de V5 :
- fidélité aux documents ;
- autonomie computationnelle ;
- sobriété des ressources ;
- réduction de l'intervention humaine sans dissimulation de l'incertitude.

Le mandat demande aussi de consolider la conservation des résultats V5-REF-03, produits après la sauvegarde de V5-REF-02-C1.

## 2. Références examinées

| Référence | Statut (`docs/INDEX.md`) | Apport retenu |
|---|---|---|
| `Inventory-Philosophy.md` | Directeur | Mémoire externe active ; une orientation n'autorise pas une implémentation |
| `Inventory-Scientific-Foundations.md` | Directeur | Délestage cognitif : la confiance dans la mémoire externe conditionne son usage, d'où la fidélité et la réduction du temps humain |
| `Inventory-Technical-Sustainability.md` | Directeur | §2.1 sobriété plutôt que puissance ; §2.5 autonomie locale ; §4 chargement à la demande, libération, réutilisation, démonstration expérimentale préalable |
| `Inventory-Distributed-Environment.md` | Prospectif | §7 mutualisation du calcul entre appareils ; §16 sobriété ; aucune architecture fixée |
| `Inventory-Referentiel-Fonctionnel-Permanent.md` | Normatif | V5 = orientation prospective (`REP-04` reporté ; catalogue, orientations non exigées). Aucune entrée à actualiser |
| `Inventory-V5-Blueprint.md` | Prospectif | §5.3 confirmation humaine (« ne doit pas être inventée ») ; §11 statuts ; §13 critères prospectifs |
| Rapports V5-01 à C21 | Historiques | Acquis cités au Blueprint §12 bis.1 et §12 bis.2 |
| V5-REF-01 | Audit | Seuils C4 jamais démontrés ; erreurs silencieuses sur documents réels comprises entre 5,9 % et 12,5 % ; mécanismes d'abstention efficaces mais coûteux ; orchestration adaptative de portée limitée |
| V5-REF-02 / V5-REF-02-C1 | Conservation | Niveaux T0 à T5 ; manifestes ; liste blanche ; sauvegarde chiffrée |
| V5-REF-03 | Qualification matérielle | Mesures CPU, GPU et résidence ; dépendance des sorties à la configuration ; blocages du contrôle intelligent des applications |
| Scripts de notation (`tooling/c*_*.py`) | Preuves primaires, lecture seule | Tolérances implicites (§5.3) |

## 3. Documents créés ou actualisés

| Document | Dépôt | Modification |
|---|---|---|
| `docs/Inventory-V5-Blueprint.md` | principal | Nouveau §12 bis (9 sous-sections) ; date d'ajout dans l'en-tête ; renvoi au §5.3 ; 4 lignes au tableau §11 ; 1 critère au §13. Aucun énoncé existant n'est modifié ni retiré |
| `docs/inventory-documents-directeurs/Inventory-Technical-Sustainability.md` | principal | Une phrase de renvoi à la fin du §4 |
| `docs/inventory-documents-directeurs/Inventory-Distributed-Environment.md` | principal | Une phrase de renvoi à la fin du §7, statut prospectif rappelé |
| `docs/rapport-v5/README.md` | principal | Liens V5-REF-04 ; état de conservation V5-REF-03 ; configurations V5-REF-03 ; constat de tolérance ; condition de reprise n° 5 (C22) |
| `docs/INDEX.md` (lignes 101 et 113) | principal | Segments V5 seulement (§9) |
| `docs/INDEX-ARCHIVES.md` (ligne 35) | principal | Segment `rapport-v5/` seulement |
| Ce rapport | principal | Créé |
| `experiments/_conservation/MANIFEST_SHA256_REF03.tsv` | laboratoire | Créé (1 021 lignes de données) |
| `experiments/_conservation/pathspec-versionnement-ref03.txt` | laboratoire | Créé (914 chemins) |
| `experiments/_conservation/EXTERNAL_RESOURCES.md` | laboratoire | §2 bis : builds Vulkan et ROCm (URL, octets, SHA-256, licences, état), environnement REF-03 |
| `experiments/_conservation/CYCLE_EVIDENCE.tsv` | laboratoire | Ligne `V5-REF-03` ajoutée |
| `experiments/_conservation/README.md` | laboratoire | Fichiers ajoutés au tableau ; section « Complément V5-REF-03 » |
| `experiments/_conservation/verify_integrity.py` | laboratoire | Lit aussi les compléments `MANIFEST_SHA256_*.tsv` (lecture seule inchangée) |
| `results_ref03/REFERENCE_CONFIGS.md` | laboratoire | Créé : configurations d'exécution mesurées et règles de comparabilité |

Choix d'intégration : la vision porte sur V5 et sur l'interprétation documentaire, que le Blueprint V5 décrit déjà. L'y intégrer évite un document concurrent, conformément au mandat. Les documents directeurs permanents ne reçoivent que des renvois, car ces principes relèvent de la recherche V5 et non du fonctionnement général d'Inventory.

## 4. Principes consolidés et articulation avec les résultats

Le texte normatif de la vision est au Blueprint V5 §12 bis ; il n'est pas recopié ici. Le tableau suivant en donne la correspondance avec le mandat et la base de preuve.

| Mandat | Blueprint | Nature | Base de preuve ou justification |
|---|---|---|---|
| §3.1 Organisation intelligente | §12 bis.1 | Principe | Acquis : plafond des règles seules (C5) ; apport des résolveurs déterministes (C15, C16, reproduit par REF-03) ; erreur GPU t0413 rattrapée ; orchestration adaptative limitée aux totaux (C18, C19) ; pertes relationnelles (C20) |
| §3.2 Délégation adaptative | §12 bis.5 | Principe + acquis REF-03 + liste du non-démontré | Mesures REF-03 sur un poste Windows et un modèle ; aucune règle de décision automatique démontrée |
| §3.3 Fidélité | §12 bis.2 | Principe ; quatre états d'information | Seuils C4 jamais démontrés ; 5,9 % à 12,5 % d'erreurs silencieuses sur documents réels ; vérification contre la source déjà présente partiellement (présence du total dans le texte, C12) |
| §3.4 Tolérance contrôlée | §12 bis.3 | Principe + **hypothèse** 0,01 $ à 0,20 $ + **fait établi** de tolérance historique | Aucune donnée n'a qualifié une tolérance ; la tolérance historique de 0,06 $ ou 0,08 $ est implicite (§5.3) |
| §3.5 Autonomie proportionnée | §12 bis.4 | Principe | Coût et efficacité des abstentions (C13, C14, C21) ; passes équivalentes sans gain (composite par vote, C14) |
| §3.6 Asynchronisme | §12 bis.7 | Principe ; trois durées distinguées | Aucun mécanisme expérimenté ; premier jeton en 0,35 à 0,40 s en résidence (REF-03), sans valeur de conception |
| §3.7 Sobriété adaptative | §12 bis.6 | Principe | Cache de prompts : 11,4 Go contre 3,05 Go (REF-03), un exemple de résidence sans bénéfice proportionné |
| §3.8 Intervention sélective | §12 bis.8 | Principe ; prolonge le §5.3 | — |
| §3.9 Cadre d'évaluation | §12 bis.9 | Principe ; dimensions et méthodes | §6 ci-dessous |

## 5. Distinctions établies

### 5.1 Exigences, orientations, hypothèses

| Nature | Contenu | Autorité |
|---|---|---|
| Exigence fonctionnelle approuvée | **Aucune nouvelle.** V5 reste hors du catalogue normatif | Référentiel fonctionnel inchangé |
| Principe directeur V5 | §12 bis.1 à §12 bis.9 | Instruction du propriétaire (mandat V5-REF-04) ; oriente la recherche et une conception future ; n'autorise aucun développement |
| Acquis expérimental | Résultats cités, dans leurs conditions (synthétique, petits échantillons réels, un poste Windows) | Rapports et preuves primaires |
| Hypothèse | Tolérance de 0,01 $ à 0,20 $ ; bénéfices de l'asynchronisme ; règles de délégation automatique ; comportement hors Windows | À qualifier |
| Orientation prospective | Mutualisation entre appareils, environnement distribué | Inchangée |

### 5.2 Exactitude stricte et acceptabilité pratique

Ce sont deux mesures indépendantes. Une valeur est **strictement exacte** si elle est identique à la valeur du document, au cent près. Elle peut être **acceptable** si l'écart est connu, qualifié et sous un seuil validé, ce qui n'existe pas encore. Une approximation acceptable n'est jamais comptée comme exacte. La tolérance éventuelle ne concerne que les montants financiers, jamais les quantités, dates, références ou identités.

### 5.3 Constat : tolérance implicite des évaluations historiques

**Fait établi (lecture des scripts, sans exécution).** Les comparaisons de montants utilisent une tolérance absolue codée en dur :

| Tolérance | Scripts |
|---|---|
| 0,06 $ | `c2_score_eval.py`, `c4_score.py`, `c5_qualify_dev_oracles.py`, `c5_score_independent.py`, `c7_pipeline_diagnosis.py` |
| 0,08 $ | `c6_prototypes.py`, `c10_controlled_experiments.py`, `c11_generative_eval.py` (`approx`, réutilisé par C12 à C16 et V5-REF-03), `c15_resolve_eval.py`, `c19_integral_eval.py`, `c20_eval.py`, `c21_eval.py` |

`c4_score.py` et `c5_score_independent.py` comportent aussi une comparaison à 0,01. `c6_prototypes.py` contient à la fois 0,06 et 0,08 ; leur usage respectif n'a pas été analysé.

**Conséquences.**
- Les taux historiques, dont 99,0 % (C16) et 95/96 (C16 et V5-REF-03), sont des exactitudes **à tolérance**.
- Le nombre de cas compris entre 0,01 $ et la tolérance n'est **pas connu**. Le mesurer exigerait un rescorage des prédictions gelées, hors mandat.
- La comparabilité historique reste assurée entre cycles de même tolérance. Elle ne l'est pas strictement entre la famille 0,06 $ (C2 à C7) et la famille 0,08 $.
- Aucun rapport, script ni résultat historique n'est modifié. Le constat est inscrit au Blueprint §12 bis.3 et au point d'entrée `rapport-v5/README.md`.

## 6. Cadre d'évaluation

Le Blueprint §12 bis.9 liste onze dimensions et leur méthode. Synthèse des besoins de méthode :

| Statut de la méthode | Dimensions |
|---|---|
| Existante et réutilisable | Erreurs silencieuses (taux, borne unilatérale) ; durée de traitement ; ressources sous Windows |
| Partielle, à généraliser | Couverture ; informations inventées ; incertitudes signalées à raison ou à tort ; résolution autonome |
| À créer | Exactitude stricte au cent près (notation distincte de la notation historique) ; acceptabilité pratique et seuils ; écarts résiduels détectés ou non détectés ; nombre, nature et durée des interventions humaines |

Règles retenues :
- notation stricte **ajoutée** à côté de la notation historique, jamais substituée ;
- références et oracles non modifiés rétroactivement ;
- référence gelée par configuration d'exécution ;
- généralisation revendiquée seulement sur un corpus indépendant.

Aucune de ces méthodes n'est implémentée.

## 7. Conservation des résultats V5-REF-03

| Élément | État |
|---|---|
| Inventaire | `MANIFEST_SHA256_REF03.tsv` : 1 021 fichiers, mêmes colonnes que le manifeste V5-REF-02, qui reste inchangé |
| T1 versionnable | 908 fichiers, 8,4 Mio : 2 scripts, 19 synthèses de phase, 450 sorties brutes, 436 journaux et échantillons, `REFERENCE_CONFIGS.md` |
| Justification T1 | Dérivés exclusivement des prompts C16 (classés T1) et, pour le contexte long, de textes synthétiques C10 (fonction `long_fixture`). Aucun courriel, jeton ni marqueur ATI ; la seule correspondance (« JSON_NATIVE ») est technique |
| T3 externe | 113 fichiers, 1,83 Gio : builds Vulkan et ROCm, avec archive, extraction et `PROVENANCE.txt`. Provenance versionnable recopiée dans `EXTERNAL_RESOURCES.md` §2 bis, car les répertoires sont ignorés par Git |
| Restreint (T2) | Aucun fichier V5-REF-03 |
| Configurations de référence | `results_ref03/REFERENCE_CONFIGS.md` : 5 configurations nommées, paramètres exacts, règles de comparabilité |
| Correspondance cycle-preuves | Ligne `V5-REF-03` dans `CYCLE_EVIDENCE.tsv` : 2 scripts, 905 fichiers de résultats, 27 artefacts cités par le rapport et présents, aucun manquant. Le dernier script est antérieur aux derniers résultats |
| Exclusions Git | `results_ref03/` et les scripts ne sont pas ignorés (`git check-ignore` : 0 sur 907) ; les moteurs le sont (règle `/v5_01_lab/assets/models_c12/`) |
| Versionnement local préparé | `pathspec-versionnement-ref03.txt` (914 chemins : T1 et fichiers de conservation modifiés). Simulation `git add --dry-run` : 914 ajouts acceptés, aucun refus, index resté vide |
| Commit | **Non effectué** (interdit par le mandat). Commande prévue : `git add --pathspec-from-file=experiments/_conservation/pathspec-versionnement-ref03.txt` sur `experiment/v5-01` |
| Sauvegarde USB | **Non modifiée** (dernière écriture : 2026-12-19 09:07, V5-REF-02-C1). Elle ne contient pas les acquis REF-03 ; leur ajout relève d'une décision du propriétaire |

## 8. Conditions de reprise de V5-01-C22

C22 n'est pas engagé. Conditions identifiées, par ordre de dépendance :

1. **Corpus documentaire indépendant (bloquant).** Les documents réels doivent :
   - ne pas avoir servi à concevoir les mécanismes (les 8 ATI et 2 FCC sont contaminés par C19 à C21) ;
   - représenter les usages visés (commerce de détail, documents du propriétaire ou de l'utilisateur pilote) ;
   - être autorisés pour un usage local ;
   - être en nombre suffisant pour une borne statistique utile. À titre indicatif, 0 erreur sur environ 300 documents est nécessaire pour borner l'erreur silencieuse sous 1 % à 95 %.
2. **Oracle indépendant.** Une annotation humaine selon un protocole écrit, sans recours aux heuristiques du laboratoire (circularité reconnue en C21).
3. **Notations ajoutées** au cadre d'évaluation (§6) : exactitude stricte, écarts détectés ou non, incertitudes signalées, temps d'intervention humaine. Elles sont définies avant l'exécution, la notation historique étant conservée en parallèle.
4. **Référence gelée par configuration d'exécution.** Choix d'une configuration de qualification (CPU historique ou GPU) et gel de sa référence sur le corpus synthétique C16 avant toute comparaison.
5. **Décision sur le contrôle intelligent des applications Windows.** Il conditionne les exécutables disponibles et la reproductibilité. Modifier ce paramètre système exige une autorisation.
6. **Conservation V5-REF-03 commitée et sauvegardée**, sur autorisation, afin que C22 parte d'un patrimoine sécurisé.
7. **Décision explicite du propriétaire** autorisant C22, son corpus et son périmètre de plateformes. Android reste soumis aux règles d'appareil.

## 9. Preuves de préservation

| Vérification | Méthode | Résultat | Niveau |
|---|---|---|---|
| Résultats, corpus, oracles, prompts historiques intacts | `python experiments/_conservation/verify_integrity.py` (manifeste V5-REF-02 et complément) | `ok=4223 changed=0 missing=0` (6 291 caches présents, non hachés par construction) | Qualification technique |
| Référentiel fonctionnel non modifié | SHA-256 avant et après | Identique (`3b1aa413…3f05393`) | Qualification technique |
| Travaux 4.1 dans `INDEX.md` et `INDEX-ARCHIVES.md` préservés | Copie avant édition, puis `diff` | Seules les lignes 101 et 113 d'`INDEX.md` et la ligne 35 d'`INDEX-ARCHIVES.md` diffèrent, sur leurs segments V5 | Qualification technique |
| Énoncés existants du Blueprint et des documents directeurs préservés | `git diff` (lignes retirées) | Une seule ligne retirée : l'en-tête de date du Blueprint, remplacé par la même ligne complétée | Qualification technique |
| Laboratoire : aucune modification indue | `git status` du worktree | Modifiés : 4 fichiers `_conservation/` ; non suivis ajoutés : 2 fichiers `_conservation/`, `REFERENCE_CONFIGS.md`, plus les acquis REF-03 préexistants. `docs/Inventory-V5-Blueprint.md` du worktree était déjà modifié avant ce mandat, sans intervention de ma part | Constat |
| Aucun commit | `git log -1` dans les deux dépôts | `main` @ `84b23b7`, `experiment/v5-01` @ `45df5b3`, index vide | Constat |
| Sauvegarde USB intacte | Liste en lecture seule des dates | Dernière écriture à 09:07, antérieure à REF-03 | Constat |

## 10. Limites

- La vision est une formalisation documentaire. Aucun principe n'est implémenté ni qualifié expérimentalement par ce mandat.
- La conformité des documents aux principes directeurs d'Inventory repose sur une lecture croisée, non sur une revue du propriétaire.
- Le constat de tolérance repose sur la lecture des constantes et des appels principaux. L'usage exact de chaque comparaison n'a pas été tracé dans tous les scripts.
- Le classement T1 des résultats V5-REF-03 est conservateur mais pas certifié. Il reprend la méthode de V5-REF-02, sans recoupement statistique de séquences de mots ; ce recoupement est superflu, les sources étant exclusivement synthétiques.
- Les volumes du rapport V5-REF-03 (« 905 fichiers, 11 Mo ») sont des tailles sur disque. Le manifeste donne les octets exacts, soit 8,4 Mio pour l'ensemble T1.

## 11. Identifiants et actualisations documentaires

- **Identifiants normatifs concernés :** `REP-04` (reporté, inchangé). Aucune entrée `RET`, `OUV` ni annexe A n'est actualisée, puisque aucune décision ne modifie le fonctionnement attendu d'Inventory.
- **Actualisations réalisées :** voir §3.
- **Actualisations nécessaires, hors mandat :** commit local des fichiers V5-REF-03 et des fichiers de conservation ; complément de sauvegarde ; commit dans `main` du Blueprint, des renvois, des index et de ce rapport, séparé des travaux 4.1, en ne prélevant que les segments V5 des index partagés.

## 12. Arbitrages ouverts pour le propriétaire

1. **Tolérance historique.** Faut-il mandater un rescorage strict, en lecture seule et ajouté, des prédictions gelées, pour mesurer l'écart entre exactitude à tolérance et exactitude stricte ?
2. **Seuils de tolérance financière.** Un protocole de qualification est-il à prévoir ? Il porterait sur les importances absolue, relative et cumulée, dans la plage 0,01 $ à 0,20 $.
3. **Corpus indépendant pour C22.** Sources, droits, volume et responsable de l'annotation.
4. **Contrôle intelligent des applications Windows.** Le maintenir, ce qui limite à `llama-completion` et `llama-server`, ou autoriser une modification ?
5. **Build ROCm (1,7 Go, inutilisable).** Le conserver ou le retirer ?
6. **Autorisation des commits et du complément de sauvegarde** préparés au §7.

## 13. Verdicts

| Axe | Verdict | Niveau de preuve |
|---|---|---|
| Vision computationnelle | **Formalisée** (Blueprint §12 bis.1, .4, .5, .6, .7) ; acquis REF-03 séparés du non-démontré | Documentation ; acquis cités au niveau de leurs rapports |
| Vision informationnelle | **Formalisée** (§12 bis.2, .3, .8) ; quatre états d'information ; exactitude stricte et acceptabilité indépendantes ; tolérance financière limitée au statut d'hypothèse | Documentation |
| Cohérence avec les documents directeurs | **Cohérente** par lecture croisée (Philosophie, Fondements, Pérennité, Environnement distribué, référentiel) ; aucune exigence nouvelle ; statuts prospectifs conservés | Inspection documentaire ; réception du propriétaire non obtenue |
| Préparation de la conservation REF-03 | **Préparée**, non exécutée : inventaire, provenance, configurations, liste blanche vérifiée à blanc. Commit et sauvegarde en attente d'autorisation | Qualification technique (`verify_integrity`, `git add --dry-run`) |
| Préparation méthodologique de C22 | **Partielle** : conditions et méthodes manquantes identifiées (§6, §8) ; aucune méthode implémentée | Analyse |
| Dépendances avant reprise expérimentale | **Non levées** : corpus indépendant (bloquant), oracle, notations ajoutées, référence par configuration, contrôle intelligent des applications, commit et sauvegarde, décision du propriétaire | — |

V5 n'est pas fonctionnellement qualifiée. C22 n'est pas engagé. Fin du mandat V5-REF-04 à la livraison de ce rapport.
