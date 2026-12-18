# V4-REF-06-C2 — Consolidation normative du référentiel fonctionnel permanent

**Date :** 17 décembre 2026  
**Identifiant :** `v4-ref-06-c2`  
**Nature :** documentaire et analytique. Aucune modification applicative, aucun test, aucune compilation, aucune installation, aucune modification de données, aucun commit.  
**Référentiel actualisé :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`  
**Documents directeurs retouchés :** Principes ergonomiques, Philosophie, Fondements scientifiques, Guidage progressif.  
**Non modifiés :** Environnement distribué, Pérennité technologique, règles d’ingénierie, contrats, blueprints, rapports historiques.

---

## 1. Besoin et état documentaire antérieur

Le référentiel constitué en V4-REF-06 et enrichi en V4-REF-06-C1 décrivait déjà le fonctionnement attendu par entrées identifiées. Il mélangeait encore, dans le corps des entrées, la norme, les noms de classes et les constats de code. Plusieurs arbitrages ouverts de C1 portaient en réalité sur des décisions déjà prises ou sur des généralisations que le présent mandat tranche.

État utile avant C2 :

| Sujet | État C1 |
|---|---|
| Compactage `A › B › C` | Particularité Actions (ARB-05, ARB-16). Son absence ailleurs était conforme. |
| Ancêtres À acheter ouverts | Icône seule. Titre et compteur réservés à l’accessibilité. Q1 ouvert. |
| Parcours rapide et fiche | Distingués pour la création. Non posés comme principe général. La fiche Action ne configurait le rappel qu’après un balayage. Q4 ouvert. |
| Fréquence | Roulette 1..90 d’usage. Ratification du cycle encore ouverte (Q3). |
| Cloche | Entrée RAP-04 déjà rédigée « sans plafond d’âge », sans la chronologie qui justifie le remplacement de J0–J2. |
| Objectif d’un bien | Actualisation en place décrite, mais Q2 laissait le contrat §3.4 comme norme concurrente possible. |
| Autorité | Contrats classés au-dessus du référentiel. Les directeurs et le catalogue n’avaient pas de statut explicite d’orientation, d’exigence ou de perspective. |

Le besoin de C2 est une référence autonome : comprendre le comportement attendu sans reconstruire tout l’historique, tout en laissant aux documents directeurs leur responsabilité propre.

## 2. Références examinées et limites

| Référence | Examen |
|---|---|
| Sept documents de `docs/inventory-documents-directeurs/` | Philosophie, Principes UX, Fondements, Guidage : texte courant lu et, pour les quatre, dispositions directement concernées actualisées. Environnement distribué et Pérennité : finalité, portée et structure des sections. Ces deux textes disent déjà qu’ils n’autorisent pas une implémentation. Ils n’ont pas été réécrits. |
| Référentiel permanent | Entrées et sections touchées par le mandat, en-tête, modalités, section 21, matrice, relations, contradictions, annexe A. Les tables chromatiques CHR-01 n’ont pas été réauditées ligne à ligne. |
| V4-REF-06-C1 et son rapport | Lus comme état de départ. L’annexe `contradictions-rap.md` a été utilisée pour les questions Q1–Q6, non relue intégralement phrase à phrase. |
| V4-REF-05 | Via la table de correspondance du référentiel. Pas de relecture intégrale du rapport. |
| V4-RAP-01-C3 | Décision et qualification de la fenêtre J0–J2. |
| V4-RAP-01-C5 et C6 | Portée : qualification du cycle, puis libellés d’âge sans changement de membership. |
| V4-RAP-04-C1 et C2 | Décision G et réalisation de la visibilité sans plafond. C2 lu pour le périmètre réalisé et l’absence de réception ergonomique. |
| `docs/v4-contrats-actions-rappels.md` | §4 (extraits), §10, §10.1. Le fichier n’a pas été réécrit. |
| V4-13 | Décision d’actualisation en place, preuves citées, limites. |
| `test/core/domain/actions_engine_test.dart` | Extrait du changement d’objectif, pour distinguer la décision de ce que le test affirme. |
| Code de compactage, d’icon-only et de fiche rappel | Non relu dans C2. Les écarts d’implémentation repris de la lecture C1 sont signalés comme tels. |

**Limite :** C2 ne reprend pas la lecture des 264 rapports de premier niveau faite en C1. Une décision détaillée absente de C1, des contrats et des rapports relus ici peut manquer. Cette limite interdit de déclarer une exhaustivité documentaire nouvelle.

## 3. Responsabilités documentaires

Le référentiel ouvre désormais par une table des responsabilités. Point d’entrée du fonctionnement attendu : le référentiel. Détail spécialisé encore en vigueur : le contrat, lorsqu’une entrée y renvoie et que la clause n’est pas marquée remplacée. Finalité et orientations : documents directeurs. Traçabilité : rapports. Implémentation : code. Preuves : qualification.

Conséquence pratique : un lecteur qui trouve « supprimer puis recréer l’action » dans le contrat §3.4, ou « J0–J2 » dans la ligne d’en-tête historique du contrat, doit suivre l’entrée du référentiel et la section 21. Ces phrases restent dans le contrat, volontairement non réécrites. Leur statut est une dette éditoriale (Q7), non une seconde norme de produit.

## 4. Décisions intégrées

| Décision | Origine | Effet |
|---|---|---|
| Compactage de chemins transversal à Biens, Stock, À acheter et Actions | Mandat C2, en conservant les règles de V4-08-C2 et V4-11-C1 | RET-19. Évolution approuvée. Réalisation actuelle connue : Actions seulement |
| Au déploiement, titre, icône et compteur restent | Mandat C2, qui remplace l’icon-only de V4-08-C2 | RET-18. Q1 résolu. Le code C1 masque encore le titre dans À acheter |
| Parcours rapide et parcours complet | Mandat C2, prolongeant la distinction création rapide / fiche | IDN-04 et Principes UX §2 ter |
| La fiche Action active et configure le rappel sans balayage préalable | Mandat C2, sur les paramètres déjà décidés (1..90, 08:00, validation / annulation, grille) | FIC-04. Q4 résolu. Réalisation non établie |
| La roulette 1..90 reste la norme ; le cycle prédéfini ne revient pas | V4-RAP-01, confirmé par le mandat C2 | Q3 résolu |
| Visibilité de la cloche sans plafond d’âge jusqu’à acquittement | V4-RAP-04-C1, décision G explicite, réalisée en C2 des rappels | RET-07 déjà posé. Chronologie écrite dans RAP-04. Pas d’arbitrage : le remplacement est nommé |
| Changement d’objectif = actualisation de l’action existante | V4-13, consolidée comme norme par C2 | Q2 résolu sur le fond. OUV-08 (titre personnalisé) ouvert |
| Fenêtre J0–J2 comme filtre de membership | Remplacée par G, non rétablie | Le mandat demandait de la conserver seulement en l’absence de remplacement explicite. Le remplacement existe |

Aucune de ces lignes n’a été déduite du seul état du code.

## 5. Comportements attendus et conditions

**Compactage.** Une chaîne d’ancêtres structuraux éligibles, de longueur au moins 2, s’affiche `A › B › C` dans les quatre espaces. L’éligibilité dépend de la structure, de la visibilité et du déploiement. Toucher un segment le révèle ; une autre interaction recondense ; le repli peut rendre le nœud éligible. `nestBoost` suit la longueur de la chaîne. Actions conserve l’interdiction de `+`, de balayage et de déplacement sur un chemin, et l’indépendance entre feuilles d’intention et compactage des emplacements. À acheter conserve des besoins en lignes complètes. Le padding de densité (ARB-10) continue partout.

**Identité.** Ouvrir une branche ne retire pas son titre, son icône ni son compteur. Une chaîne compactée nomme chaque segment. Le padding à 0 au déploiement raccourcit la ligne sans effacer ces informations.

**Rappel dans la fiche.** À la création et à la modification, l’utilisateur peut activer un rappel et choisir la fréquence (1..90), l’heure et la minute, puis valider ou annuler. Défauts si rien d’autre n’est choisi : 7 jours et 08:00. L’enregistrement d’une action sans cette activation ne crée pas de rappel. Le balayage à 7 jours reste possible et écrit le même enregistrement. Une valeur historique supérieure à 90 jours reste lisible jusqu’à une validation dans la plage. Le retrait explicite du rappel supprime la planification. Désactiver sans supprimer, réactiver autrement que par une nouvelle activation, et reporter depuis l’application ne sont pas spécifiés (Q5).

**Cloche.** Voir la section 14. La norme successeur est la décision G.

**Objectif.** Voir BIE-03. Le changement met à jour la même action. Le passage à Aucun la retire, rappel compris. Une action manuelle n’est pas touchée.

## 6. Entrées modifiées et interdépendances

| Entrée | Changement |
|---|---|
| En-tête, responsabilités, statuts, séparation, autorité, modalités | Cadre de lecture et d’actualisation |
| IDN-03 | Exceptions d’espace du path et de l’icon-only retirées |
| IDN-04 | Nouvelle. Parcours complémentaires et renvois |
| ARB-05, ARB-16, ACT-06 | Compactage transversal ; règles de chaîne conservées ; Actions = particularités, non exclusivité |
| ARB-06, ACH-02, ARB-10, ARB-18 | Identité au déploiement ; padding et compteurs alignés |
| FIC-04, FIC-05, TAC-07, RAP-01, RAP-06 | Fiche = parcours complet ; roulette confirmée ; cycle non réintroduit |
| RAP-04, REL-05 | Chronologie et norme unique de visibilité |
| BIE-03, REL-02 | V4-13 consolidé ; titre personnalisé laissé ouvert |
| Section 21 | RET-18, RET-19 ; Q1–Q4 résolus ; Q5, Q6, OUV-08, OUV-09, OUV-01, OUV-02 maintenus |
| Matrice, relations, contradictions, annexe A, index | Portée et écarts de réalisation |

Interdépendances tenues ensemble : le chemin (ARB-05) utilise les règles (ARB-16), l’identité (ARB-06), les compteurs (ARB-18), l’ancrage et les territoires. Le rappel de fiche (FIC-04) utilise la récurrence (RAP-01), l’heure (RAP-09), le geste (RAP-06), la ligne (TAC-07), la cloche (RAP-04) et la réconciliation (RAP-12). L’objectif (BIE-03) conserve le rappel que FIC-04 configure, sauf passage à Aucun.

## 7. Acquis préservés

Identifiants existants. Grammaire tactile et seuils. Compteurs V4-12. Déploiement progressif des Actions. Projection, FAB, sœur, absence de déplacement en Actions. Roulettes de valorisation et niveaux de Stock. Médias, documents, acquisition, abandon. Harmonies. Sauvegarde. Une occurrence pertinente par rappel. Pastille égale au nombre d’entrées réellement visibles. Géométrie de bulle de C4. Libellés d’âge de C6, désormais informatifs. Défauts 7 jours et 08:00. Conservation des valeurs hors plage et des reports anciens jusqu’à échéance. Création d’action d’objectif sans rappel. Anti-doublon. Retrait manuel sans recréation. Actions manuelles intactes. Annulation de fiche sans écriture.

## 8. Dispositions remplacées ou retirées

| Ancienne disposition | Successeur |
|---|---|
| RET-18 — icône seule à l’ouverture dans À acheter | ARB-06 |
| RET-19 — chemin réservé à Actions | ARB-05, ARB-16 |
| Filtre de cloche J0–J2 (RET-07) | RAP-04, décision G |
| Cycle 1→3→7→14→30 comme usage | FIC-05, TAC-07 |
| Fiche temporelle seulement après balayage | FIC-04 |
| Suppression puis création de l’action au changement d’objectif | BIE-03 |

Le passage à Aucun continue de supprimer l’action d’origine. Cette partie de l’ancien contrat reste valide. Seul le changement d’un objectif vers un autre est passé à l’actualisation.

## 9. Évolutions approuvées restant à réaliser

| Évolution | Constat d’implémentation utilisé | Preuve |
|---|---|---|
| Compactage dans Biens, Stock et À acheter | Absent à la lecture C1, non relue en C2 | Annexe A, marquée divergence. Pas une qualification nouvelle |
| Titre, icône et compteur visibles sur un ancêtre À acheter déplié | `toBuyIconOnly` masque le titre (lecture C1) | Même réserve |
| Activer et configurer le rappel dans la fiche de création, et avant tout balayage en modification | Sélecteurs présents seulement si un rappel existe déjà (lecture C1) | FIC-04. Le balayage, lui, est le parcours rapide déjà là |

Ces trois écarts sont des travaux futurs. Ils ne sont pas des défauts « régularisés » en abaissant la norme.

## 10. Orientations prospectives préservées

| Orientation | Statut |
|---|---|
| Environnement informationnel distribué, mutualisation entre appareils, reconnaissance visuelle et documentaire | Vision. Le document de portée dit qu’il ne fixe ni protocole ni répartition obligatoire. Aucune entrée du catalogue ne les transforme en fonction |
| Guidage progressif | Orientation. REP-03. Le tableau qui cite « Actions et Notifications (V4) » est un exemple de contenu, non une spécification |
| Fondements scientifiques | Hypothèses. L’intervalle 1..90 et le défaut de 7 jours sont renvoyés au référentiel fonctionnel. Ils ne sont pas un résultat expérimental |
| Laboratoires RAP-03 R01/R02, pistes V5 | Inchangés : non normatifs |
| Pérennité technologique | Orientation de conception. Non modifiée |

La Philosophie ne dit plus que Actions et notifications sont « prévus en V4 ». Ils prolongent la logique du produit. La phrase ajoutée sépare cette logique des orientations prospectives.

## 11. Séparation norme, implémentation, qualification

Le préambule classe les champs. Les entrées reprises par C2 portent en outre, lorsque le risque de confusion était réel, un bloc **Implémentation** et un bloc **Qualification**.

Exemples tenus distincts :

- La norme du chemin vaut pour quatre espaces. L’écran Actions est la réalisation partielle.
- La norme d’identité au déploiement vaut maintenant. L’icon-only est l’ancienne réalisation, encore présente.
- La norme de fiche vaut pour l’activation. La fiche actuelle ne couvre que le rappel déjà créé.
- V4-13 est la décision. Le test cité prouve l’identifiant, les notes, la réécriture du titre, l’action manuelle et l’absence de recréation. Il ne contient pas d’assertion sur les champs du rappel. La conservation du rappel est la finalité de ne pas supprimer la ligne, non une preuve nommée dans ce test.
- La décision G est normative. Sa réception au doigt n’est pas établie par le rapport V4-RAP-04-C2.

Les seuils, la roulette, l’heure et la pastille numérique restent dans la norme : ils sont nécessaires pour reconnaître le comportement. Les noms de méthodes restent des traces.

## 12. Informations techniques conservées

Conservées et identifiées comme techniques : `nestBoost`, ancrage des chaînes, padding 2/0 et police 15, borne 1..90, défauts 7 et 08:00, préservation des valeurs > 90, schéma d’acquittement cité par RAP-04-C2 (colonne et version, dans les rapports — non réérigées en obligation de nommage). Le référentiel ne fait pas d’un nom de classe une obligation permanente.

Contraintes qui restent des contrats, déjà portées par les entrées existantes et non réouvertes : intégrité d’une action par rappel, cascade à la suppression, réconciliation après restauration, compatibilité des sauvegardes dans les versions que les entrées SAU citent. C2 ne les a pas réécrites.

## 13. Divergences applicatives connues

Reprises de la lecture C1, non revérifiées par une nouvelle lecture de code :

| Zone | Norme C2 | Code décrit en C1 |
|---|---|---|
| Chemin hors Actions | Attendu | Absent |
| À acheter déplié | Titre, icône, compteur | Icône seule |
| Fiche de création | Activation du rappel possible | Absente |
| Fiche d’édition | Configuration sans activation préalable | Champs si un rappel existe |
| Cycle | Non réintroduit | Code sans appelant d’interface |
| Titre après objectif | Réécrit au libellé | Conforme à V4-13 |
| Titre personnalisé | Non tranché | Écrasé avec le libellé |
| Désactivation / report in-app | Non tranché | Surfaces absentes ou inatteignables |
| Homonyme à l’acquisition | Non tranché | Refus sans parcours d’association |
| Cloche sans plafond | Norme G | Réalisée selon RAP-04-C2 ; non relue ici |

Aucune de ces lignes n’est une conformité applicative déclarée par C2.

## 14. Chronologie des décisions temporelles de la cloche

1. **V4-RAP-01-C3** (11 décembre 2026). Décision réalisée. Visible à J0, J1 et J2. Disparition au début de J3. Configuration conservée. Réapparition à la prochaine échéance, même rappel. Une seule occurrence, la dernière due. Pastille = nombre d’entrées visibles. Futurs exclus. Qualification : tests, installation, observation partielle (l’expiration J3 a été testée, non forcée visuellement sur l’appareil).
2. **C4.** Forme de la bulle. Membership inchangée.
3. **C5.** Qualification du cycle de visibilité. Pas de correction de produit.
4. **C6.** Libellés Aujourd’hui / Hier / Avant-hier. Le rapport exclut la visibilité de son périmètre. Les libellés ne remplacent pas le filtre.
5. **V4-RAP-03 et V4-RAP-04.** Conception d’une cloche fondée sur la prise de connaissance, au-delà de J2. Proposition jusqu’à la décision contractuelle.
6. **V4-RAP-04-C1** (16 décembre 2026). Décision **G** explicite : dus non acquittés, sans limite d’ancienneté. J0–J2 abrogé comme filtre. Âge = libellé. Une entrée par rappel. Contrats approuvés pour la tranche 1. Code alors non modifié. C’est le remplacement explicite que le mandat demandait d’identifier. Il porte sur le filtre d’âge, non sur l’unicité de l’occurrence, la pastille, la conservation de la configuration, ni la séparation avec l’acquittement, le report, la récurrence et la notification.
7. **V4-RAP-04-C2.** Réalisation. Pas de réception ergonomique utilisateur dans ce rapport.

**Norme retenue :** RAP-04, successeur G. **Non retenu comme norme actuelle :** le filtre J0–J2. Il reste l’historique de RET-07 et la source des libellés d’âge récent.

Les règles ne se déduisent pas l’une de l’autre. La visibilité dit qui est dans la liste. L’acquittement retire l’attention sans changer l’intervalle. Le report masque jusqu’à son échéance. La récurrence calcule les échéances. La notification présente hors de l’application ; l’effacer n’acquitte pas. Le décompte informe.

Il n’y a pas de contradiction ouverte entre C3 et G : G nomme C3 comme remplacé pour le filtre. S’il fallait un arbitrage, ce serait seulement si une décision postérieure à G avait rétabli J0–J2. Aucune n’a été trouvée dans les textes lus.

## 15. Contradictions résolues

| Identifiant | Résolution | Référence |
|---|---|---|
| Q1 / C-ARB-06 | Titre, icône et compteur visibles | Mandat C2 ; ARB-06 ; RET-18 |
| C-ARB-05 | Portée du chemin étendue ; règles de chaîne gardées | Mandat C2 ; RET-19 |
| Q3 | Roulette ; cycle non réintroduit | V4-RAP-01 confirmé par C2 |
| Q4 / A5 | Fiche autonome pour activer et configurer | Mandat C2 ; FIC-04 |
| Q2 | Actualisation en place | V4-13, consolidée par C2 |
| Filtre J0–J2 contre visibilité jusqu’à acquittement | G remplace le filtre | V4-RAP-04-C1 |

La citation historique « V4-05-C7 » comme source du balayage de rappel reste fausse : ce rapport porte sur la palette et les guides. C1 l’avait déjà signalé. C2 ne s’en sert pas.

## 16. Arbitrages ouverts

| ID | Besoin | Historique | Décisions établies | État connu | Insuffisance | Options | Conséquences | Décision nécessaire |
|---|---|---|---|---|---|---|---|---|
| **OUV-08** | Titre d’une action liée à un objectif | V4-13 réécrit le titre au libellé | Actualisation en place, précisions et rappel conservés, titre = libellé | Le code réécrit le titre | Un titre saisi par l’utilisateur est-il une information à protéger ? | Le réécrire à chaque changement, ou le garder s’il diffère du libellé | Lisibilité de l’objectif contre conservation d’une formulation personnelle | Trancher explicitement. Ce n’est pas tranché |
| **Q5** | Désactiver, réactiver, reporter sans quitter les surfaces prévues | Contrats : `enabled`, report en minutes | Report depuis la notification. Retrait = suppression. Balayage = nouvelle activation à 7 jours | Pas de surface d’application atteinte pour désactiver sans supprimer, ni pour Reporter dans la bulle | Les concepts existent ; les parcours non | Les ajouter à la fiche ou à la bulle, ou assumer que seules la notification et le retrait existent | Découvrabilité contre multiplication de commandes | Dire quelles surfaces sont voulues. C2 ne les crée pas |
| **Q6** | Précisions trop longues ou caractères de puce | V4-15-C1, plafond 2000 | Puces individuelles | Lecture C1 : troncature et pertes de caractères possibles (T1–T4) | Refus ou troncature non décidé | Refuser l’enregistrement, ou tronquer en le signalant | Intégrité du texte saisi | Choisir le comportement de dépassement |
| **OUV-01** | Noms d’emplacements | Laissé ouvert depuis ACT-02 | Unicité des noms de biens, pas celle des emplacements | Non re-spécifié en C2 | Faut-il l’unicité ? | L’exiger, ou l’autoriser | Ambiguïté à la recherche et au déplacement | Trancher |
| **OUV-02** | Branches Actions devenues inutiles | Blueprint | La projection masque certains vides ; pas de règle de retrait automatique consolidée | Inchangé | Que faire d’une branche sans intention visible ? | La laisser, la masquer, la retirer | Continuité de l’arbre contre bruit | Trancher |
| **OUV-09** | Homonyme à l’acquisition | Acquisition vers Biens | Refus si un bien actif porte le même nom | Pas de parcours pour lier l’existant | Le refus est spécifié ; l’association ne l’est pas | Rester au refus, ou offrir l’association | Blocage contre fusion silencieuse, qui resterait incorrecte | Dire si un parcours d’association est voulu |
| **X2** | Sous-ligne qui s’ouvre puis se ferme avant un déplacement | Documenté en C1 | Appui moyen pendant le maintien | Comportement de code décrit, non arbitré | Gêne possible, cause non rouverte ici | Garder ou supprimer l’ouverture transitoire | Fiabilité du geste | Trancher si le défaut se reproduit |
| **X3** | Brouillon de création rapide en Actions | Protection dans les espaces matériels | TAC-09 | Le code Actions ne reprend pas la même protection (lecture C1) | Norme commune contre écart de code | Aligner le code, ou limiter la norme | Perte de saisie | Trancher. C2 ne change pas TAC-09 |
| **Q7** | Textes de contrat et de blueprint en retard | Plusieurs clauses | La norme est le référentiel pour les points de la section 15 | Fichiers non réécrits | Lecture concurrente possible | Les aligner dans un mandat éditorial | Aucune sur le produit tant que le référentiel est le point d’entrée | Mandat documentaire distinct, si souhaité |
| **OUV-04, OUV-05, OUV-06** | Expansion initiale, renommage, politique de schéma distribué | Inchangés depuis C1 | — | — | Insuffisance ancienne | — | — | Hors du présent mandat |

Aucune option de ce tableau n’est adoptée.

## 17. Documents dont l’autorité évolue

Aucun fichier historique n’a été déplacé, renommé ni supprimé.

| Document | Responsabilité initiale | Apport | Pertinence actuelle | Encore applicable | Remplacé | Successeur | À préserver | Incertitude | Statut recommandé |
|---|---|---|---|---|---|---|---|---|---|
| Référentiel fonctionnel permanent | Catalogue opérable depuis REF-06 | Exigences identifiées | Point d’entrée du fonctionnement attendu | Entrées non reprises par C2, dans leur statut | Portées citées en section 8 | Les mêmes ID, texte C2 | Identifiants, paramètres, retraits | Entrées non rouvertes peuvent rester moins granulaires | Référence normative courante |
| Philosophie, UX, Fondements, Guidage | Directeurs | Finalité, ergonomie, hypothèses, orientation | Inchangée dans son rôle | Le reste du texte | « Actions prévus en V4 » ; silence sur les parcours complémentaires | Phrases C2 et IDN-04 | Raisonnements non retouchés | — | Documents directeurs permanents |
| Environnement distribué, Pérennité | Directeurs prospectifs | Vision et critères de durée | Orientations, non des fonctions | Portée « pas une autorisation d’implémentation » | Rien en C2 | — | Distinctions conceptuelles | Relecture non exhaustive de chaque paragraphe | Directeurs permanents, prospectifs |
| Contrats actions et rappels | Contrat spécialisé | Grille, acquittement, sauvegarde | Détail auquel RAP renvoie, lorsque la clause a été révisée (G, report en minutes) | §10.1 révisé, §4.9–4.10 | Filtre J0–J2 ; changement d’objectif par suppression-création ; cycle et « pas de réglage d’heure » là où le texte le dit encore | RAP-04, BIE-03, FIC-04, FIC-05 | Le détail de grille non contredit | Alignement éditorial non fait | Référence spécialisée partiellement en retard |
| `invetory-v4.md`, `Inventory-v3.md` | Blueprints | Périmètre de version | Historique et dettes déjà notées en C1 | Acquis non remplacés | Clauses déjà marquées A1 et dettes V3 | Entrées du référentiel | — | Non relus intégralement en C2 | Références partiellement obsolètes |
| Rapports V4-RAP-01-C3 à C6 | Décisions et preuves de la fenêtre J0–J2 | Chronologie et qualification | Preuve historique ; libellés C6 encore utiles | Géométrie C4 ; libellés comme information | Filtre de membership | RAP-04 | Ne pas les réécrire | — | Rapports historiques utiles |
| V4-RAP-04-C1 et C2 | Décision G et réalisation | Successeur de la visibilité | Source de RAP-04 | G, acquittement, report minutes | — | RAP-04 pour l’usage courant | Preuves et absence de réception | Réception utilisateur de G non faite dans C2 | Rapports historiques ; la norme courante est l’entrée |
| V4-13 | Actualisation en place | Décision et preuves | Source de BIE-03 | Règles reprises | Suppression-création au changement | BIE-03 | Le rapport tel quel | Assertion rappel absente du test cité | Rapport historique utile |
| V4-08-C2, V4-11 | Origine du chemin et de l’icon-only | Règles de chaîne ; icon-only alors voulu | Origine, non la portée actuelle | Règles de formation reprises | Exclusivité Actions ; icon-only | ARB-05, ARB-06 | — | — | Rapports historiques |
| V4-REF-06 et C1 | Constitutions précédentes | Méthode et granularité | Contexte. Le référentiel C2 les succède pour les points modifiés | Modalités, entrées non reprises | Conclusions « path = S », « Q1–Q4 ouverts » | Le présent rapport et le référentiel | Ne pas réécrire C1 | — | Rapports historiques |

## 18. Apport, pertinence, successeurs

Le tableau de la section 17 tient lieu de cette restitution. Règle de lecture : un rapport explique pourquoi et prouve ce qui a été vu alors. L’entrée du référentiel dit ce qui est attendu maintenant. Quand les deux divergent, l’entrée et RET/OUV indiquent lequel a succédé.

## 19. Préparation de la gouvernance documentaire

Pour un classement ultérieur, sans le faire dans ce mandat :

- Directeurs permanents : les sept fichiers du dossier, avec le référentiel comme catalogue normatif et les six autres comme finalité ou orientation.
- Référence spécialisée à aligner : le contrat d’actions et de rappels, seulement sur les clauses marquées en retard. Pas une fusion avec le référentiel.
- Blueprints : à indexer comme partiellement obsolètes, après un mandat qui les comparerait entrée par entrée. C2 ne l’a pas fait.
- Rapports : restent en place. L’index utile est la section 21 du référentiel plus les colonnes « successeur » ci-dessus.
- Ne pas déduire l’obsolescence de l’ancienneté. C3 des rappels est plus ancien que G et reste la preuve de l’ancienne fenêtre ; G est le successeur du filtre seulement.

## 20. Exigences pour les rapports futurs et l’actualisation

La section « Modalités d’actualisation » du référentiel demande déjà, et C2 y ajoute : distinguer la décision, la réalisation et la qualification ; nommer les dispositions remplacées et leur successeur ; dire les acquis complémentaires préservés ; marquer une évolution approuvée non réalisée ; ne pas ajuster la norme au code ; ne pas réécrire l’historique.

Ces exigences sont prêtes à être reprises, plus tard, dans les règles d’ingénierie. Le fichier `.cursor/rules/inventory-engineering.mdc` n’a pas été modifié.

Un rapport futur qui ne donne pas les identifiants touchés, l’état antérieur et le niveau de preuve oblige à reconstruire la décision. C’est le défaut que le référentiel cherche à éviter.

## 21. Limites, insuffisances, qualifications encore nécessaires

- Pas de nouvelle lecture du code, pas de test, pas d’appareil. Les divergences de la section 13 sont des écarts documentés à partir de C1, non une qualification C2.
- Les entrées non ouvertes par ce mandat gardent la granularité C1. Certaines restent courtes (recherche, états vides). Ce n’est pas une insuffisance qui empêchait de consolider les décisions du mandat. Ce peut être un mandat ultérieur.
- CHR-01 n’a pas été revérifié. Les paramètres de couleur restent ceux de C1.
- Le contrat et les blueprints n’ont pas été alignés (Q7).
- La réception utilisateur de la cloche sans plafond d’âge n’existe pas dans RAP-04-C2. Elle reste à faire si l’on qualifie le produit, non pour établir la norme.
- La généralisation du chemin et la fiche d’activation ne peuvent pas être qualifiées : elles ne sont pas réalisées.
- OUV-08, Q5, Q6, OUV-01, OUV-02, OUV-09, X2, X3 restent ouverts.
- Exhaustivité sur tous les fichiers `docs/` : non déclarée.

Aucune de ces limites n’empêche d’utiliser le référentiel comme norme des points tranchés. Elles empêchent de le présenter comme un audit complet du produit ou de l’archive.

## 22. Verdict détaillé

| Dimension | Verdict |
|---|---|
| Préservation du patrimoine directeur | **Satisfait.** Six directeurs hors catalogue gardent leur rôle. Quatre reçus de courtes actualisations liées au mandat. Environnement distribué et Pérennité non réécrits. Aucune fusion. |
| Clarté des responsabilités | **Satisfait** pour l’usage du référentiel comme point d’entrée, avec renvoi au contrat et dette Q7 identifiée. L’alignement physique des contrats n’est pas fait. |
| Cohérence normative | **Satisfait sous réserve** des arbitrages de la section 16 et de Q7. Les définitions concurrentes traitées ont un successeur nommé. |
| Séparation norme, implémentation, qualification | **Satisfait** sur le cadre et sur les entrées C2. Non étendu mécaniquement à chaque entrée historique. |
| Orientations, exigences, perspectives | **Satisfait.** Le catalogue distingue exigence, évolution à réaliser, orientation et décision ouverte. |
| Continuité des acquis | **Satisfait.** Identifiants gardés. Règles de chaîne, compteurs, gestes, défauts temporels et objectifs manuels conservés. |
| Intégration des décisions nouvelles | **Satisfait** pour le compactage transversal, l’identité au déploiement, les parcours, la fiche de rappel, la confirmation de la roulette, la chronologie de cloche et V4-13. |
| Cohérence inter-espaces | **Satisfait** dans la matrice : le chemin et l’identité sont communs ; les opérations interdites et les données restent propres à l’espace. |
| Interdépendances | **Satisfait** pour les chaînes rappel, objectif et compactage citées en section 6. Pas une carte nouvelle de tout le produit. |
| Autonomie et granularité | **Satisfait** pour les comportements du mandat. **Réserve** sur les entrées non rouvertes. |
| Traçabilité historique | **Satisfait** pour la cloche, le chemin, l’icon-only et les objectifs, avec la limite de lecture de la section 2. |
| Résolution des contradictions | **Satisfait** pour Q1, Q2, Q3, Q4 et le filtre J0–J2. Les autres restent ouverts, exprès. |
| Gouvernance documentaire | **Préparée**, non exécutée. Aucun déplacement de fichier. |
| Actualisation continue | **Préparée** dans le référentiel. Règles d’ingénierie non modifiées. |
| Arbitrages et insuffisances | **Ouverts** : section 16 et section 21. Ils ne bloquent pas la consolidation des points décidés. |

**Conformité applicative :** non déclarée.  
**Absence de régression :** non déclarée.  
**Exhaustivité documentaire :** non déclarée.

Les évolutions de la section 9 sont des exigences en attente de réalisation. Les qualifier ou les implémenter est un autre mandat.

Aucun V4-REF-07 ni autre mandat engagé. Aucun commit.

**Arrêt** après le référentiel consolidé, les actualisations directrices listées et le présent rapport.
