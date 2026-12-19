# V5-REF-04-C1 — Requalification métrique des résultats historiques et sécurisation des acquis

| | |
|---|---|
| **Mandat** | V5-REF-04-C1 |
| **Date** | 19 décembre 2026 |
| **Précédents** | [V5-REF-01](v5-ref-01-audit-retrospectif-experimentations-resultats-v5.md), [V5-REF-02](v5-ref-02-conservation-patrimoine-experimental.md), [V5-REF-02-C1](v5-ref-02-c1-securisation-versionnement-patrimoine-experimental.md), [V5-REF-03](v5-ref-03-qualification-materielle-windows.md), [V5-REF-04](v5-ref-04-consolidation-vision-computationnelle-informationnelle.md) |
| **Nature** | Requalification des méthodes de notation historiques ; renotation stricte des prédictions gelées ; protocole d'acceptabilité ; versionnement local et complément de sauvegarde des acquis V5-REF-03, V5-REF-04 et V5-REF-04-C1 |
| **Hors périmètre respecté** | Aucune inférence de modèle. Aucune interprétation documentaire nouvelle : la seule réexécution est celle du résolveur déterministe gelé de C16, sur sorties conservées (§3.3). Prédictions, corpus, oracles, prompts et résultats historiques intacts (§9.1). Aucun téléchargement ni entraînement. Produit Inventory et travaux 4.1 non modifiés. Aucune intervention Linux, ChromeOS, Android ; aucun paramètre Windows modifié ; aucun essai ROCm. Aucun seuil d'acceptabilité. Aucun push, transfert externe, fusion ni réécriture d'historique |

---

## 0. Synthèse

- **La tolérance historique n'a modifié aucun classement.** Sur 10 292 notations évaluables (C2, C4 à C21, V5-REF-03), il n'existe aucun écart compris entre 0 et 0,20 $, aucun écart sous le centime, aucun artefact de représentation flottante. Les 2 113 écarts observés dépassent tous 0,20 $. Les montants de lignes renotés donnent le même résultat. Les exactitudes historiques sur les totaux sont donc, **sur ce patrimoine**, des exactitudes strictes au cent près. Cela corrige l'interprétation de V5-REF-04 (§2.4) : la méthode était tolérante, mais son effet observé est nul.
- **Les écarts entre notations historique et stricte tiennent aux statuts, pas aux montants.**
  - 778 notations historiquement « silencieuses » (C5 à C10) sont des erreurs émises avec un statut `lowConfidence` : en notation stricte, ce sont des écarts signalés.
  - 19 totaux historiquement faux (C11 à C13) sont strictement exacts : émis en chaîne, ils étaient rejetés par une règle exigeant un nombre.
  - 958 valeurs justes ont été émises avec un statut d'incertitude : incertitudes signalées à tort.
- **Indicateurs clés inchangés.** C16 indépendant résolu : 95 sur 96 exacts, 1 erreur silencieuse stricte. C19 : 6 sur 8, 1 silencieuse. V5-REF-03 CPU : 24 sur 24 ; GPU Vulkan complet : 95 sur 96. Réexécution du résolveur gelé : 450 classements sur 450 identiques aux classements enregistrés.
- **Borne d'erreur silencieuse de C16.** La valeur historique de 4,5 % est une borne de Wilson unilatérale. La borne binomiale exacte (Clopper-Pearson unilatérale à 95 %) vaut **4,85 %**.
- **Erreur silencieuse stricte et détection.** L'unique erreur résiduelle de C16 et du GPU complet (document t0398, −155,61 $, sous-total retenu) était **détectée en interne mais non communiquée**. Celle de C19 relève d'une détection indéterminée : aucune trace ne permet de conclure.
- **Acceptabilité.** Le protocole d'étude est défini (sept critères, trois classes, aucun seuil). Le patrimoine ne contient aucune donnée dans la fenêtre 0,01 à 0,20 $. Il ne permet donc pas d'étudier l'acceptabilité pratique.
- **Reproductibilité.** Outil indépendant, 15 tests de cas limites réussis, empreintes de toutes les entrées.
- **Sécurisation.** Deux commits locaux sur `experiment/v5-01` (`17ae00a`, `082794e`) et un commit V5 sur `main` (`6071c55`), sans travail 4.1 ni fichier restreint. Le complément de sauvegarde USB chiffré a été écrit, déchiffré et restauré : 986 fichiers sur 986 conformes. La sauvegarde antérieure est intacte.

---

## 1. Besoin et références

V5-REF-04 avait constaté que les scripts d'évaluation tolèrent un écart de 0,06 $ ou 0,08 $ sur les montants, sans que les rapports l'énoncent. Le propriétaire demande de requalifier les méthodes, de renoter strictement les prédictions gelées, de qualifier les erreurs silencieuses, de définir un protocole d'acceptabilité sans seuil, puis de sécuriser les acquis.

Références : Blueprint V5 §12 bis.3 et §12 bis.9 ; conservation V5-REF-02 et V5-REF-02-C1 (niveaux T0 à T5, méthode de chiffrement) ; rapports des campagnes C2 à C21 et V5-REF-03.

---

## 2. Méthodes historiques requalifiées

### 2.1 Méthode d'examen

Les fonctions de classement des scripts d'évaluation ont été lues, pas seulement leurs constantes. Chaque règle a ensuite été **réappliquée** aux prédictions gelées, avec l'arithmétique flottante d'origine, et comparée au classement conservé. Concordance : 216 séries sur 217 où un classement est conservé. L'écart résiduel (C2, 2 documents sur 48) s'explique par un statut de référence ambigu non conservé dans les lignes.

### 2.2 Règles effectivement exécutées

| Campagne | Règle de classement d'un total | Tolérance |
|---|---|---|
| C2 | Valeur juste : correct. Valeur fausse avec statut `ambiguous` : partiel. Sinon silencieux. Référence incertaine exclue | 0,06 $ |
| C3 | Verdicts par champ seuls | Non renotable |
| C4, C5, C7 | `ambiguous` ou `missing` : abstention. `lowConfidence` et valeur juste : correct à faible confiance. Valeur fausse, y compris `lowConfidence` : silencieux | 0,06 $ |
| C6 | Comme C4. La constante `TOL = 0,08` ne sert qu'au filtrage des candidats ; le classement utilise 0,06 | 0,06 $ |
| C8, C9, C10 | Comme C4 | 0,08 $ |
| C11 à C13 | Règle native : correct si le total est un **nombre** proche de la référence, sinon silencieux ; drapeau d'abstention : abstention. Le vérificateur C11 réclasse ensuite. C12 ajoute un contrôle de présence du total dans le texte | 0,08 $ |
| C14 | Conversion numérique, puis `lowConfidence` et valeur juste comptés **corrects** | 0,08 $ |
| C15, C16, V5-REF-03 | Conversion numérique (`coerce_num`), puis classement par catégorie, avant et après résolveur | 0,08 $ |
| C17, C18 | Chaîne C16 | 0,08 $ |
| C19 à C21 | `field_match` (C20 l'importe de C19) ; C21 contre ses annotations | 0,08 $ |

**Correction de V5-REF-04.** Le §2.4 de V5-REF-04 et le Blueprint §12 bis.3 rattachaient C6 à 0,08 $ et omettaient C8 et C9. Les règles exécutées sont celles du tableau. Le Blueprint est corrigé ; le rapport V5-REF-04 n'est pas réécrit.

### 2.3 Divergences entre méthodes et résultats rapportés

1. Les tolérances ne figurent dans aucun rapport.
2. **Borne de tolérance non fiable.** Le calcul flottant rend la borne nominale incertaine : 10,08 − 10,00 = 0,08000000000000007, qui dépasse 0,08. Un écart d'exactement 0,08 $ peut donc être rejeté, selon les montants. Sans effet ici, faute d'écart dans cette zone.
3. Le terme « silencieux » des campagnes C4 à C10 inclut des erreurs émises avec un statut de faible confiance.
4. C14 compte comme correctes des valeurs justes signalées incertaines ; C4 à C10 les comptent à part.
5. La borne de C16 (4,5 %) est une borne de Wilson, alors que le rapport V5-REF-01 parle de borne binomiale sans préciser la méthode.

Les taux principaux rapportés sont exactement retrouvés : C5 59,1 % juste et 37,1 % silencieux ; C15 indépendant 23 sur 24 ; C16 95 sur 96 ; C19 6 sur 8 ; V5-REF-03 24 sur 24 (CPU) et 95 sur 96 (GPU).

### 2.4 Éléments non renotables

| Élément | Raison |
|---|---|
| C3, verdicts par champ | Aucune valeur prédite ni de référence conservée |
| C12-R, sortie Android Phi-3.5 en mode approfondi | Structure sans valeur prédite exploitable |
| C18, application sur C16 hors ligne | Classements seuls |
| C19, référence déterministe ATI | Classements seuls |
| V5-REF-03, séries serveur avec cache, sans cache et répétitions | Sorties brutes non conservées ; classements seuls |

Les preuves manquantes n'ont pas été reconstruites.

---

## 3. Renotation stricte

### 3.1 Règles

- Comparaison décimale exacte de la représentation conservée. Pas d'arrondi. Les chaînes sont converties lorsqu'elles sont non ambiguës (séparateurs, symboles monétaires, parenthèses négatives).
- Un écart inférieur à 10⁻⁶ est un artefact de représentation : compté exact, et signalé. Aucun n'a été observé.
- Classes strictes : exact ; exact signalé incertain ; écart signalé ; écart non signalé (erreur silencieuse stricte) ; abstention ; mal formé ; référence absente ; valeur sans référence ; référence incertaine.
- Étapes distinguées : brut (sortie du modèle), normalisé (après conversion numérique), résolu (après résolveur déterministe), consolidé (C14, combinaison de modes).
- Effectifs, partitions (développement, validation), configurations et niveaux d'indépendance conservés série par série (`STRICT_SUMMARY.json`).

### 3.2 Comparaison par campagne

Effectifs de notations, toutes séries et étapes de la campagne confondues (`TRANSITIONS_BY_CAMPAIGN.tsv`).

| Campagne | Notations | Correct → exact | Silencieux → silencieux strict | Silencieux → écart signalé | Silencieux → exact | Correct faible confiance → exact signalé incertain | Toléré mais inexact |
|---|---:|---:|---:|---:|---:|---:|---:|
| C2 | 72 | 20 (+7 signalés) | 15 | — | — | — | 0 |
| C4 | 82 | 40 | 15 | — | — | 1 | 0 |
| C5 | 391 | 231 | 117 | 28 | — | — | 0 |
| C6 | 1 955 | 624 | 413 | 99 | — | 194 | 0 |
| C7 | 391 | 231 | 117 | 28 | — | — | 0 |
| C8 | 2 346 | 826 | 196 | 314 | — | 450 | 0 |
| C9 | 120 | 58 | 9 | 15 | — | 1 | 0 |
| C10 | 2 640 | 590 | 170 | 294 | — | 300 | 0 |
| C11 | 72 | 20 | 20 | — | 1 | — | 0 |
| C12 | 136 | 36 | 28 | — | 4 | — | 0 |
| C12-R | 72 | 53 | 3 | — | 1 | — | 0 |
| C13 | 93 | 17 | 10 | — | 13 | — | 0 |
| C14 | 168 | 114 (+5 signalés) | 10 | — | — | — | 0 |
| C15 | 96 | 91 | 5 | — | — | — | 0 |
| C16 | 216 | 202 | 14 | — | — | — | 0 |
| C17 | 46 | 42 | 2 | — | — | — | 0 |
| C18 | 44 | 31 | 3 | — | — | — | 0 |
| C19 | 8 | 6 | 1 | — | — | — | 0 |
| C20 | 24 | 12 | 1 | — | — | — | 0 |
| C21 | 24 | 10 | 3 | — | — | — | 0 |
| V5-REF-03 | 1 350 | 745 | 90 | — | — | — | 0 |

Compléments :
- Abstentions conservées à l'identique, sauf 4 abstentions accompagnées d'une valeur (C13 et V5-REF-03), notées écarts signalés.
- C2 : 4 « partiels » sont des écarts signalés ; 2 « partiels » (u069, u140) sont strictement exacts.
- 7 totaux silencieux de C12 et C13 sont mal formés.
- L'étape brute de V5-REF-03 (450 notations) n'a pas de classement historique ; elle est renotée strictement.

### 3.3 Séries d'attention

| Série | Étape | Évaluables | Exact strict | Silencieux strict | Borne sup. 95 % (exacte) |
|---|---|---:|---:|---:|---:|
| C16 indépendant | normalisé | 96 | 83 | 13 | 20,7 % |
| C16 indépendant | résolu | 96 | 95 | 1 | 4,85 % |
| C19 indépendant | résolu | 8 | 6 | 1 (+1 abstention) | 47,1 % |
| V5-REF-03 CPU, 6 threads | brut | 24 | 19 | 5 | 38,9 % |
| V5-REF-03 CPU, 6 threads | résolu | 24 | 24 | 0 | 11,7 % |
| V5-REF-03 GPU Vulkan complet | brut | 96 | 82 | 14 | 21,9 % |
| V5-REF-03 GPU Vulkan complet | résolu | 96 | 95 | 1 | 4,85 % |
| V5-REF-03 serveur Vulkan | résolu | 24 | 24 | 0 | 11,7 % |

- **Résolveur réexécuté.** Les valeurs résolues de V5-REF-03 n'ont pas été conservées. L'outil réexécute le résolveur déterministe gelé de C16 sur les sorties brutes conservées. Ses classements concordent avec les 450 classements enregistrés. C'est une réexécution de code gelé, sans modèle ni interprétation nouvelle, mais c'est la seule exception à la lecture pure (§13).
- **CPU et GPU.** La sortie brute diffère entre configurations (5 sur 24 contre 14 sur 96 erreurs), mais après résolution, l'exactitude stricte est identique sur le sous-ensemble commun. L'unique erreur résiduelle du GPU porte sur le document t0398, comme celle de C16 sur CPU.
- **Résolu ne veut pas dire capable.** Les petits modèles atteignent l'exactitude résolue complète (Llama 3.2 1B sur GPU : 24 sur 24) alors qu'en sortie brute ils s'abstiennent presque toujours (22 sur 24). Le résolveur déterministe fournit alors la valeur. Une exactitude résolue ne mesure pas la capacité du modèle.

### 3.4 Conséquences pour l'interprétation des performances historiques

- Les exactitudes historiques sur les totaux restent valides, et elles sont strictes au cent près.
- Les taux silencieux historiques de C4 à C10 surestiment l'erreur silencieuse au sens strict. Par exemple, pour C5 : 37,1 % historiquement, contre 29,9 % strictement non signalés et 7,2 % signalés.
- Les taux de C11 à C13 sous-estiment légèrement l'exactitude réelle (totaux en chaîne).
- Aucune amélioration de capacité n'en découle : seule la mesure est plus précise.

---

## 4. Distribution des écarts

| Classe | Notations |
|---|---:|
| Exact | 5 280, dont 958 émis avec un statut d'incertitude |
| Sous le centime | 0 |
| 0,01 à 0,02 $ | 0 |
| 0,03 à 0,06 $ | 0 |
| 0,07 à 0,08 $ | 0 |
| 0,09 à 0,20 $ | 0 |
| Plus de 0,20 $ | 2 113 |

Statistiques des écarts supérieurs à 0,20 $ (séries T1 ; les montants des séries restreintes sont dans `restricted/`) :

| Série | Écarts | Médiane | Max | Écart relatif médian | Cumul absolu | Cumul signé | Sur / sous |
|---|---:|---:|---:|---:|---:|---:|---|
| C16 indépendant, normalisé | 13 | 120,64 $ | 1 000,00 $ | 17 % | 3 011,95 $ | −2 879,57 $ | 3 / 10 |
| C16 indépendant, résolu | 1 | 155,61 $ | 155,61 $ | 12,9 % | 155,61 $ | −155,61 $ | 0 / 1 |
| V5-REF-03 GPU complet, brut | 14 | 123,63 $ | 1 000,00 $ | 20,7 % | 4 011,95 $ | −3 879,57 $ | 3 / 11 |
| V5-REF-03 CPU, brut | 5 | 120,64 $ | 1 000,00 $ | 37,8 % | 1 808,83 $ | −1 744,19 $ | 1 / 4 |

- **Nature.** Sur C16 normalisé, 11 des 13 écarts égalent exactement un autre montant du document : sous-total (8), dépôt (3), prix de ligne. Cela établit une sélection du mauvais montant, pas une imprécision de lecture. Pour les autres écarts, aucune cause n'est attribuée.
- **Concentration.** Sur C15, C16 et V5-REF-03, 196 notations erronées portent sur 27 documents ; trois documents en cumulent 44 %. Après résolution, il reste quatre documents (t0398, t0370, t0328, t0332), selon la configuration.
- **Champs.** Les notations portent sur le total du document. Les montants de lignes et prix unitaires (C15, C16, V5-REF-03) ne montrent aucune différence entre l'appariement strict et l'appariement à 0,08 $. Les sous-totaux et taxes n'ont pas été renotés (§12).

Aucune imprécision mineure n'existe ; tous les écarts relèvent d'erreurs de sélection ou d'interprétation de grande amplitude.

---

## 5. Erreurs silencieuses et incertitudes

### 5.1 Catégories

| Catégorie | Notations | Remarque |
|---|---:|---|
| Exact strict | 4 322 | |
| Exact signalé incertain (incertitude à tort) | 958 | Surtout C6, C8, C10 |
| Écart signalé (incertitude à raison) | 788 | 778 étaient comptés silencieux |
| Erreur silencieuse stricte, détection indéterminée | 1 198 | Aucune trace conservée ne permet de conclure |
| Erreur silencieuse stricte, détectée non communiquée | 80 | C7 (72, hypothèses concurrentes comptées) ; toutes les erreurs résolues résiduelles de V5-REF-03 (7) ; C16 résolu (1, t0398) |
| Erreur silencieuse stricte, non détectée | 47 | C7 (45) ; C15 et C17 résolus (1 chacun) |
| Abstentions | 2 891 | Justesse non évaluable |
| Mal formé ; référence absente ; valeur sans référence ; référence incertaine | 8 ; 48 ; 5 ; 1 | |

La catégorie « identifié rétrospectivement seulement » correspond à toute erreur silencieuse stricte : elle n'est connue que par la référence. Le statut de détection reste indéterminé lorsque les sorties ne l'établissent pas.

### 5.2 Vérificateur C11, signaux aval

Sur les séries où le vérificateur C11 a été appliqué : 40 signalements à raison, 147 à tort, 112 erreurs non signalées, 30 signalements sans valeur amont. Pour C16 normalisé, il signale 7 des 13 erreurs, mais aussi 49 valeurs justes.

### 5.3 Mesure stricte distincte

La mesure stricte (`silencieux_strict`, `ecart_non_signale`) est conservée à côté de la mesure historique (`hist_silent`), sans la remplacer. Sur les séries indépendantes après résolution, les deux coïncident ; elles diffèrent sur les cycles synthétiques C5 à C10.

---

## 6. Protocole d'acceptabilité pratique

Document : `results_ref04c1/PROTOCOLE_ACCEPTABILITE.md` (laboratoire).

- **Domaine** : montants financiers seulement. La plage 0,01 à 0,20 $ est un domaine d'étude, pas un seuil.
- **Sept critères** : amplitude absolue, importance relative, effet cumulé, nature et fonction du montant, récupérabilité depuis la source, capacité à identifier et communiquer l'incertitude, conséquences pratiques.
- **Trois classes** : strictement exact ; potentiellement acceptable sous conditions ; intervention nécessaire. Un écart non signalé ne peut jamais être « potentiellement acceptable ».
- **Exclusions** : quantités, dates, références et identités.
- **Données** : aucune dans le domaine. L'étude exigera des documents produisant de petites imprécisions (documents réels numérisés, montants calculés).

---

## 7. Reproductibilité

| Élément | Preuve |
|---|---|
| Outil | `experiments/v5_01_lab/tooling/ref04c1_strict_rescore.py` ; bibliothèque standard et modules gelés du laboratoire |
| Commande | Depuis `experiments/v5_01_lab` : `python tooling/ref04c1_strict_rescore.py` → `series=254 records=10346 (T1 4971, T2 5375) inputs=763` |
| Tests | `python -m unittest tooling/ref04c1_strict_rescore_test.py` : **15 tests réussis** (égalité, 1 centime, bornes 0,06 et 0,08 en flottant, signe, zéro, négatifs, absent, mal formé, chaînes à séparateurs, abstentions, statuts, artefacts de représentation, classes d'écart, borne exacte) |
| Entrées | 763 fichiers hachés à chaque exécution (`INPUT_SHA256.tsv` pour 710 fichiers T1 ; `restricted/INPUT_SHA256_T2.tsv` pour 53) |
| Reconstitution | 216 séries sur 217 concordantes avec les classements enregistrés ; résolveur réexécuté 450 sur 450 |
| Séparation | Colonnes ou fichiers distincts pour : historique enregistré, historique reconstitué, strict, distribution, sous-classe rétrospective, hypothèses d'acceptabilité |

Documentation : `results_ref04c1/README.md` (laboratoire) ; Blueprint V5 §12 bis.3 et §12 bis.9 ; `docs/rapport-v5/README.md`.

---

## 8. Fichiers créés ou mis à jour

**Laboratoire (`Inventory-v5-01`, `experiment/v5-01`)**
- Créés : `tooling/ref04c1_strict_rescore.py`, `tooling/ref04c1_strict_rescore_test.py` ; `results_ref04c1/` (9 fichiers T1, 4 fichiers T2 sous `restricted/`) ; `_conservation/MANIFEST_SHA256_REF04C1.tsv` (11 fichiers T1), `_conservation/restricted/MANIFEST_SHA256_RESTRICTED_REF04C1.tsv` (4 fichiers T2), `_conservation/pathspec-versionnement-ref04c1.txt`.
- Mis à jour : `experiments/.gitignore` (exclusion de `results_ref04c1/restricted/`), `_conservation/README.md`, `_conservation/CYCLE_EVIDENCE.tsv`, `_conservation/verify_integrity.py` (lit aussi les compléments restreints).

**Dépôt principal (`main`)**
- Créé : ce rapport.
- Mis à jour : Blueprint V5 §12 bis.3 et §12 bis.9 ; `docs/rapport-v5/README.md` ; segments V5 de `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md`.

---

## 9. Conservation et versionnement

### 9.1 Intégrité des données historiques

`python experiments/_conservation/verify_integrity.py --restricted`, avant les commits : 8 215 fichiers conformes, 0 modifié, 0 manquant. Aucun fichier historique, prédiction, corpus, oracle ou prompt n'a été modifié.

### 9.2 Classement

- Les notations des séries dont une source est T2 sont dans `restricted/`, exclu de Git (règle vérifiée par `git check-ignore`).
- Les fichiers T1 ne contiennent ni valeur par document issue d'une source T2, ni chemin de fichier T2 ; les statistiques en dollars des séries restreintes y sont masquées.
- Recherche dans les fichiers T1 des marqueurs ATI, FCC, Wikimedia, Hugging Face et des chemins d'annotations : seules subsistent des descriptions génériques (« 2 FCC réels »).
- La réserve de publication de `experiment/v5-01` (`c21_annotate.py`, V5-REF-02-C1) est maintenue : la branche n'est pas publiable en l'état.

---

## 10. Commits et sauvegarde

### 10.1 Commits

**Laboratoire, `experiment/v5-01` (base `45df5b3`)**

| Commit | Périmètre | Contrôles |
|---|---|---|
| `17ae00a` | Résultats et outils V5-REF-03, manifeste `MANIFEST_SHA256_REF03.tsv` et notes de conservation préparées par V5-REF-04 : 914 chemins | Index identique à `pathspec-versionnement-ref03.txt` ; aucun fichier T2, T3, V5-REF-04-C1 ni `docs/`. La modification V5-REF-04-C1 de `verify_integrity.py` a été retirée avant ce commit puis réappliquée, pour ne pas mêler les périmètres |
| `082794e` | Outil de renotation, tests, résultats T1, manifeste `MANIFEST_SHA256_REF04C1.tsv`, règle d'exclusion de `results_ref04c1/restricted/`, notes de conservation : 17 chemins | Index identique à `pathspec-versionnement-ref04c1.txt` ; aucun fichier `restricted/` suivi (`git ls-files`) ; exclusion vérifiée par `git check-ignore` |

Contrôles avant et après : intégrité 8 230 fichiers conformes, 0 modifié, 0 manquant. Les fichiers non suivis préexistants du worktree (sa copie modifiée du Blueprint, son dossier `docs/rapport-v5/`) sont restés hors des commits et intacts. Fichiers suivis sous `experiments/` : 3 032, puis 3 955.

**Dépôt principal, `main` (base `84b23b7`)**

Commit `6071c55`, documentation V5 :
- rapports V5-REF-03, V5-REF-04 et V5-REF-04-C1 ;
- Blueprint V5 (§12 bis de V5-REF-04 et sa mise à jour V5-REF-04-C1) ;
- une phrase de renvoi dans `Inventory-Technical-Sustainability.md` et une dans `Inventory-Distributed-Environment.md` (V5-REF-04) ;
- `docs/rapport-v5/README.md` ;
- les seuls segments V5 de `docs/INDEX.md` (lignes du Blueprint et de `rapport-v5/`) et de `docs/INDEX-ARCHIVES.md` (ligne `rapport-v5/`), indexés partiellement à partir de la version commitée.

Les modifications 4.1 en cours dans ces deux index, le référentiel fonctionnel, les règles, le code et les autres documents ne sont pas indexés. Contrôle après commit : le contenu commité des deux index diffère de `84b23b7` par les seuls segments V5, et l'écart restant avec la copie de travail correspond aux seules modifications 4.1. Aucune réécriture, fusion ni publication.

Un second commit sur `main` ajoute à ce rapport les preuves de sauvegarde et met à jour la ligne « Sauvegarde » de `docs/rapport-v5/README.md`. Même contrôle de périmètre.

### 10.2 Complément de sauvegarde USB

**Support.** Clé Lexar JumpDrive, numéro de série `AADDIRG02LN1XSA5`, volume FAT32 « DEBIAN 13_6 », dossier existant `Inventory-V5-sauvegarde-20261219/`. Avant écriture, l'espace libre valait 19 455 279 104 octets, identique à la fin de V5-REF-02-C1 : rien n'avait été écrit depuis. Les empreintes des fichiers existants ont été relevées.

**Mécanisme.** Identique à V5-REF-02-C1 :
- `tar` → GnuPG symétrique (AES-256, S2K SHA-512 itéré, sans compression, `--no-symkey-cache`, `no-allow-external-cache`, dossier GnuPG temporaire dédié) → découpage en volumes de 3 900 Mio ;
- empreinte du flux chiffré calculée au passage ;
- phrase secrète saisie par le propriétaire dans la fenêtre pinentry, la même que pour V5-REF-02-C1. Elle n'apparaît dans aucune commande, aucun journal ni aucun fichier.

Le script refuse d'écrire si un fichier du complément existe déjà.

**Contenu.** 986 fichiers, 372 008 000 octets :
- T1 : 919 fichiers (V5-REF-03, V5-REF-04-C1) ;
- T2 : 4 fichiers (`results_ref04c1/restricted/`) ;
- T3 : 4 fichiers, soit les archives llama.cpp `b13083` Vulkan et ROCm et leur provenance, sans les extractions ;
- le dossier `_conservation/` complet (17 fichiers, dont les manifestes restreints) et `experiments/.gitignore` ;
- 39 documents V5 du dépôt principal ;
- la notice de restauration ;
- deux bundles incrémentaux : laboratoire `45df5b3..082794e`, et `main` `406a64e..6071c55`, dont la base est `origin/main` sur le dépôt public ;
- le manifeste `BACKUP_MANIFEST_COMPLEMENT_2.tsv`.

Avant écriture, les empreintes des sources correspondaient à leurs manifestes : 0 écart. Essai à blanc de `tar` : 987 entrées, sans erreur.

**Fichiers ajoutés sur la clé** (aucun autre modifié) :

| Fichier | Taille | SHA-256 |
|---|---:|---|
| `inventory-v5-complement-2.tar.gpg.part00` | 374 181 027 | `a94b568354c529850a5d87a0d1347ecccdaf8ab79a152266e4b004e918a643b5` (égale à celle du flux chiffré) |
| `SHA256SUMS-complement-2.txt` | 222 | — |
| `00_RESTAURATION-complement-2.md` | 3 125 | Notice en clair, identique à la copie archivée |

**Preuves de restauration** (déchiffrement depuis la clé, extraction dans un dossier vide) :

| Contrôle | Résultat |
|---|---|
| Volume relu depuis la clé | Conforme à `SHA256SUMS-complement-2.txt` |
| Déchiffrement | Réussi ; phrase saisie une fois par le propriétaire, sans cache ; « AES256.CFB encrypted data » |
| Empreintes des fichiers restaurés | **986 sur 986 conformes** ; manifeste identique à la source |
| Bundle laboratoire | Appliqué sur un dépôt ramené à `45df5b3`, sans aucun objet postérieur : `git bundle verify` valide, avance rapide jusqu'à `082794e`, arbre `8e811f4` identique à la branche, `git fsck --full` sans erreur |
| Fichiers versionnés comparés aux fichiers restaurés (mêmes filtres Git) | 928 comparés, 0 écart |
| Bundle `main` | Appliqué sur un clone ramené à `406a64e` sans objet postérieur : `6071c55`, arbre `3a576a8` identique, `git fsck --full` sans erreur |
| Manifestes des compléments sur l'arbre restauré | 927 fichiers conformes, 0 écart |
| Sauvegarde antérieure | Les trois volumes de l'archive principale sont conformes à `SHA256SUMS-volumes.txt`. Le complément 1 et les notices sont conformes à leurs empreintes d'avant écriture |
| Reste de la clé | Racine inchangée (27 entrées, installation Debian comprise). Seuls les trois fichiers ci-dessus ont été ajoutés. Espace libre ensuite : 19 081 052 160 octets |

**Continuité.** La chaîne complète est vérifiée : archive principale, complément 1, puis complément 2. La restauration de l'archive principale jusqu'à `45df5b3` a été prouvée par V5-REF-02-C1 ; elle n'a pas été rejouée. Le complément 2 a été vérifié sur un dépôt réduit exactement à cet état.

**Copies déchiffrées.** Dossiers de restauration, clones de test et dossier GnuPG temporaire supprimés après vérification ; agent GnuPG arrêté. Aucun fichier T2 en clair ne subsiste dans le dossier temporaire. Les scripts et journaux, qui ne contiennent aucun secret, sont conservés dans `%TEMP%\v5ref04c1\`.

---

## 11. Identifiants et documents

- Blueprint V5 §12 bis.3 (exactitude stricte et acceptabilité) et §12 bis.9 (cadre d'évaluation) actualisés.
- Le référentiel fonctionnel n'est pas concerné : V5 y reste une orientation prospective (`REP-04`).
- `docs/INDEX.md` §6.6 n'est pas concerné : il enregistre les livraisons du cycle 4.1.

---

## 12. Limites

- Seuls les totaux de document sont renotés par notation ; les montants de lignes le sont par appariement agrégé. Sous-totaux, taxes et autres champs financiers ne sont pas renotés.
- Le statut de détection des erreurs silencieuses reste indéterminé lorsqu'aucune trace n'est conservée, ce qui est le cas de la majorité.
- Le corpus synthétique produit peu d'imprécisions fines : l'absence d'écart entre 0,01 et 0,20 $ ne prouve pas qu'un corpus réel n'en produirait pas.
- Les échantillons indépendants restent petits (C19 : 8 documents ; borne supérieure 47 %).
- À l'extraction depuis Git, la conversion des fins de ligne (`core.autocrlf=true`) peut modifier les octets des fichiers texte. Les empreintes font foi sur les copies chiffrées de la sauvegarde.

---

## 13. Questions ouvertes

1. **Réexécution du résolveur gelé.** Elle était nécessaire pour noter les valeurs résolues de V5-REF-03, non conservées. Elle a été jugée compatible avec « aucune nouvelle interprétation documentaire » : code gelé, déterministe, sur sorties conservées, contrôlé à 450 sur 450. Le propriétaire peut en décider autrement ; l'étape résolue de V5-REF-03 serait alors non renotable.
2. **Seuil d'acceptabilité.** Aucun ; aucune donnée ne permet d'en proposer.
3. **Publication.** La réserve sur `experiment/v5-01` demeure.

---

## 14. Verdicts

| Objet | Verdict |
|---|---|
| Requalification des méthodes | **Satisfaite.** Règles exécutées identifiées et reconstituées (216 séries sur 217), divergences consignées, 5 éléments non renotables |
| Exactitude stricte observée | **Établie** sur les totaux renotés : identique aux exactitudes historiques. Aucune amélioration de capacité |
| Nature des écarts résiduels | **Qualifiée.** Aucun écart de 0 à 0,20 $ ; tous les écarts dépassent 0,20 $ et relèvent, lorsque c'est démontrable, de la sélection d'un autre montant |
| Erreurs silencieuses | **Qualifiées partiellement.** Mesure stricte distincte ; détection le plus souvent indéterminée faute de trace |
| Reproductibilité | **Satisfaite** (qualification technique : outil, 15 tests, empreintes d'entrées) |
| Protocole d'acceptabilité | **Prêt comme protocole d'étude** ; inapplicable aux données actuelles ; aucun seuil |
| Conservation et versionnement | **Satisfaits.** Deux commits locaux sur `experiment/v5-01` et un sur `main`, périmètres vérifiés avant et après ; restrictions préservées ; réserve de publication maintenue |
| Sauvegarde | **Vérifiée.** Complément chiffré écrit à côté de la sauvegarde existante, déchiffré et restauré : 986 fichiers sur 986 conformes, bundles appliqués et `fsck` sans erreur. Sauvegarde antérieure intacte ; aucune copie déchiffrée résiduelle |
| Conditions avant C22 | Inchangées depuis V5-REF-04 §8, en premier lieu un corpus documentaire indépendant. S'y ajoutent : notation stricte avec cet outil ; conservation des traces de détection ; conservation des valeurs résolues ; documents produisant de petites imprécisions si l'acceptabilité doit être étudiée |

V5 n'est pas fonctionnellement qualifiée. C22, V5-02, V5-03 et la conception d'Inventory Windows ne sont pas engagés.
