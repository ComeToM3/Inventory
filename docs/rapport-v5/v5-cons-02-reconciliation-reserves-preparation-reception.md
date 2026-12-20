# V5-CONS-02 — Consolidation des réserves cumulatives et préparation de la réception utilisateur

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-CONS-02 |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-01 non commités ; appareil `versionCode` 14222, non retouché |
| **Nature** | Réconciliation, inspection, préparation. Aucun code, test, compilation, installation ni geste sur l’appareil |
| **Verdict** | **Réconciliation achevée — corrections et qualifications restantes déterminées** |

## A. Synthèse

La première livraison cumulative est installée. La migration 25 → 26, la reprise et la restauration ont été qualifiées sur copie de la base réelle (V5-CONS-01). Le patrimoine de l’appareil est structurel : aucun bien, achat, document ni rappel. Les cinq espaces s’ouvrent. Analyse y est vide.

La réception utilisateur n’est pas encore pertinente pour juger Analyse. Les comportements d’acquisition, d’indicateurs, d’hôte, de montants et d’organisation n’ont été vus qu’en test. L’aide intégrée décrit encore un produit antérieur. Ces manques peuvent être traités par le développeur, sans demander au propriétaire de les découvrir.

Aucun arbitrage nouveau n’est requis avant cette consolidation. Les arbitrages déjà ouverts (`OUV-*`, `Q5`, `Q6`, `X2`, S-47, S-34) restent ouverts ; le comportement actuel demeure la norme en vigueur jusqu’à décision.

| État effectif | Nombre |
|---|---|
| Résolu et suffisamment qualifié pour le périmètre déjà prouvé | 12 |
| Résolu mais insuffisamment qualifié | 14 |
| Partiellement résolu | 3 |
| Toujours présent | 11 |
| Remplacé ou sans objet | 4 |
| Intentionnellement reporté | 9 |
| En attente d’une décision déjà identifiée | 6 |

| Catégorie | Nombre |
|---|---|
| A — Corrections déterminées | 6 |
| B — Qualifications manquantes | 16 |
| C — Arbitrages nécessaires | 6 |
| D — Réception utilisateur | 5 |
| E — Reports intentionnels | 10 |
| F — Points clôturables | 14 |

Les deux tableaux ne se partitionnent pas : un point clos pour le code peut rester en B pour l’observation physique. La catégorie retient l’action restante.

**Poursuite recommandée.** Un mandat de consolidation : aide, dettes d’analyse, contrôles de migration, puis qualification développeur sur appareil sans écrire le patrimoine Domestique. Réception ensuite. E6 seulement après.

## B. Registre consolidé

Preuves réutilisées, sans nouvelle exécution : suite V5-DEV-05, 629 réussis, 0 échec, 7 ignorés ; tests ciblés E1 à E5 ; captures de test `_v5-dev-03` à `_v5-dev-05` ; observations V5-CONS-01 sur 14222. Le code produit n’a pas changé depuis cette suite.

Priorités : **P0** avant réception ; **P1** prochaine livraison consolidée ; **P2** reportable ; **P3** étape V5 ultérieure.

### B.1 Points clôturables (F)

| Id | Sujet | État effectif | Preuve et limite | Clôture |
|---|---|---|---|---|
| S-10 | Conservation des originaux | Résolu | Code V5-DEV-04 ; tests moteur et écran. Non revu sur appareil | Clore. La qualification physique reste S-54 |
| S-12 | Cascade des achats d’un besoin | Résolu au moteur ; `acquireNeed` écrit l’achat | Code : reprise avant suppression ; `acquireNeed` écrit l’acquisition. Les achats perdus avant V5 restent irrécupérables | Clore le défaut. Conserver la limite historique |
| S-14 | Migration 26 sur copie réelle | Résolu pour l’installation faite | CONS-01 : interruption à l’ouverture, base restée en 25, rejeu. Les quatre étapes restent la preuve V5-DEV-01 sur fixture | Clore le préalable d’installation |
| S-35 | Conventions de rapports V5 | Résolu | `inventory-project.mdc` §8 | Déjà levé |
| S-40 | Rejeu réel, données 11, reprise | Résolu pour ce patrimoine | CONS-01. Reprise sans source à créer | Clore le préalable |
| S-45 | Suppression d’un bien lié ou hôte | Résolu | Moteur E2 ; confirmation E4/E5 ; tests | Clore |
| S-48 | Achat visible seulement à l’ouverture suivante | Résolu | `acquireNeed` écrit l’acquisition dans sa transaction | Clore. La note E3 n’est plus dans `app_strings` |
| S-49 | Anciens champs réécrits après reprise | Résolu | Fiche Bien : champs figés | Clore |
| S-50 | Suppression sans conséquences affichées | Résolu | Confirmations biens et Analyse | Clore. Observation physique : S-58 |
| S-52 | Compactage et nom de racine | Remplacé par la règle commune | Code : ARB-16 ; racine « Inventaire » comme les autres espaces. L’exemple de V5-REF-06-C1 est illustratif | Clore sans arbitrage. Le propriétaire peut le signaler en réception, sans décision préalable |
| S-56 | Commande Analyse sans indicateur | Résolu en code | Sous-ligne Biens : indicateur d’acquisition | Clore le défaut. Voir B.2 |
| S-57 | Lecture d’Analyse créant la racine | Résolu | `loadAnalysisView` n’écrit plus ; racine au premier affichage, observé sur 14222 | Clore |
| R-11 | Suggestions de sauvegarde | Sans objet | Aucune exigence de rappel de sauvegarde dans le référentiel ; aucun mécanisme de ce type dans le code | Ne pas ouvrir |
| RT2 | Atomicité et rejeu réel | Résolu pour cette base | Voir S-14 et S-40 | Clore comme préalable. RT3 reste S-13 |

### B.2 Qualifications manquantes (B)

À faire par le développeur avant de demander au propriétaire de juger Analyse. Sur l’appareil, ne pas créer, supprimer ni restaurer le patrimoine Domestique. Un profil de qualification distinct exige une autorisation, car il écrit le registre.

| Id | Sujet | État | Preuve et limite | Action | Priorité | Dépendance | Clôture |
|---|---|---|---|---|---|---|---|
| S-02 | Profils | Résolu en code, insuffisamment observé | Écran Profil vu sur 14222 ; Entreprise non créé ; changement non exercé | Qualifier changement, isolement, cloche des deux profils, sur copie ou profil autorisé | P0 pour E6 ; P1 pour la réception Domestique | Autorisation si écriture du registre | Observation des deux profils, sans perte |
| S-03 | Dialogues MSG-02 | Installé, un dialogue vu | Ajouter d’Analyse, Annuler | Ouvrir les confirmations sans valider d’écriture | P1 | Aucune | Échantillon des dialogues réels |
| S-04 | Capitalisation et bulle | Paramètres vus ; capitalisation et bulle non exercées | CONS-01 | Lire un titre composé et provoquer un message non destructif | P1 | Aucune | Observation 14222 |
| S-05 | Chemins, fiches, rappel de fiche Action | Tests seulement | Patrimoine sans bien ni action | Observer sur données de qualification, pas sur une invention dans Domestique | P1 | Jeu de qualification | Observation nommée |
| S-06 | Délivrance des rappels | État des capacités lu ; aucun rappel dans la base | CONS-01 ; D09-34 a une délivrance historique | Ne pas conclure sur ce patrimoine vide | P2 | Rappel réel | Observation d’une échéance, ou maintien ouvert |
| S-23 | 0 $ à la restauration | Testé ; non isolé sur restauration réelle | CONS-01 a restauré des copies sans montant | Contrôle ciblé sur copie, hors appareil | P2 | Aucune | Aller-retour d’un 0 $ de schéma 1, si une telle sauvegarde existe |
| S-53 | Montants en zone B | Présent | `priceColumnWidth` 56 ; `FittedBox` réduit le texte. Captures de test. Aucun montant sur l’appareil | Observer un montant étranger et un marqueur sur données de qualification | P0 | Jeu de qualification | Lecture possible, montant exact en consultation |
| S-54 | Rendu d’Analyse | Partiel | Espace vide vu sur 14222 ; consultations et fiches non vues | Parcours de consultation sur données de qualification | P0 | Jeu de qualification | Chaîne consultation → fiche → retour |
| S-58 | Organisation E5 | Partiel | Menu et dialogue d’ajout vus puis annulés | Créer, rattacher, terminer, supprimer sur données de qualification seulement | P0 | Jeu de qualification | Parcours E5 observés, annulation comprise |
| R-03 | Hôte sans acquisition propre | Conforme au code et à TAC-05 | Hôte : pas de balayage ; `+` pour créer un élément ; note « aucune acquisition propre ». Non vu sur appareil | Observer un hôte de qualification | P0 | S-58 | Commandes conformes, sans acquisition inventée |
| R-04 | Sélecteur de fichiers | Non observé | CONS-01 ne l’a pas ouvert : il sort d’Inventory | Qualification dédiée, avec règle d’appareil adaptée, ou constat d’impossibilité | P1 | Mandat d’appareil | Import puis annulation, original intact |
| R-05 | Dépôt incompatible dans Analyse | Moteur prouvé ; geste non rejoué | DEV-05 §11 | Rejouer le refus sans écriture | P1 | Jeu de qualification | Refus visible, base inchangée |
| R-06 | Triple clic et création rapide dans Analyse | Implémenté pour regroupement et élément | Code `_onTripleOrPress`. Non observé physiquement | Observer création puis annulation | P1 | S-58 | Brouillon créé puis abandonné |
| R-07 | Divergences D09 corrigées en code, non revues physiquement | Registre arrêté à V4-REF-15-C1 | D09-10 à 19, 22, 35, 36, 37 : corrigées en code selon le dernier suivi ; qualification physique ouverte | Ne pas rouvrir le registre entier. Qualifier seulement ce que la réception touchera | P2 | Appareil | Mise à jour du suivi, pas un nouvel audit |
| S-21 | Registre D09 | Documentaire, partiellement périmé | D09-18 déjà couverte plus tard ; D09-31 levée dans `dev-adb.md` ; D09-26 à 30 rédactionnels | Consolidation documentaire du registre, sans rouvrir les corrections faites | P2 | Aucune | Registre lisible, lignes closes marquées |
| S-13 | Portée du prix | Traitement en place ; ambiguïté métier conservée | Reprise : `uncertain` si quantité > 1. À acheter demande désormais la portée à la saisie | En réception, juger seulement la lisibilité de « à vérifier » | P1 | S-53 | Voir D |

### B.3 Corrections déterminées (A)

| Id | Sujet | État | Preuve | Action | Priorité | Clôture |
|---|---|---|---|---|---|---|
| S-30 / R-01 | Aide | Toujours présente, plus large que S-30 | `helpIntro` parle de gestes « validés sur émulateur ». L’aide ne décrit que Biens, ignore Stock, À acheter, Actions, Analyse, la cloche. Sauvegarde et profils sont à jour | Réécrire l’aide sur le comportement approuvé, cinq espaces compris. Pas une nouvelle fonction | P0 | Aide relue, sans geste inventé |
| S-43 | Préalables de migration | Toujours absent du code | Aucun contrôle explicite de journal, d’espace ou de lecture seule. CONS-01 : préconditions satisfaites, migration réussie | Ajouter les contrôles de journal vide et d’espace avant la copie. Le mode lecture seule différé peut suivre si le parcours d’échec actuel reste sûr | P1 | Échec simulé laisse la base en 25, message distinct |
| S-42 | Analyse hors `lib/` | Présent | `integration_test/dev17_android_smoke_test.dart` ; artefact `build/ref11` | Corriger ou retirer l’appel mort ; ne pas analyser l’artefact non suivi | P2 | `flutter analyze` sans ces erreurs |
| S-31 | Avertissements d’analyse | Présent, mineur | `unnecessary_cast` déplacé ; informations de tests | Hygiène, sans changer le contrat | P2 | Constat d’analyse à jour |
| S-32 | Nettoyage intermittent `profiles_test` | Présent | Dernière suite 629 sans cet échec ; intermittence antérieure non levée | Rendre le nettoyage tolérant, sans affaiblir l’assertion | P1 | Exécutions isolées stables |
| R-02 | Annexe A et NAV-01 en retard | Documentaire | NAV-01 dit encore quatre destinations. Annexe A décrit E1 à E5 comme non installés et, pour E2, `acquireNeed` sans écriture | Actualiser les mentions de qualification. NAV-01 : cinq destinations, le code et TAC-15/TAC-05 Analyse le portent déjà | P1 | Annexe et NAV-01 alignés sur 14222, sans changer le comportement |

S-22 est le cadre de R-02 : les divergences d’Annexe A antérieures à V5 restent celles déjà consignées ; seules les lignes V5 et NAV-01 sont devenues inexactes après CONS-01.

### B.4 Arbitrages déjà ouverts (C)

Aucun n’empêche la qualification développeur ni la correction de l’aide. Voir section C.

| Id | Sujet | État | Action | Priorité |
|---|---|---|---|---|
| S-20 | `OUV-01`, `OUV-02`, `OUV-04`, `OUV-06`, `OUV-08`, `OUV-09` | Ouverts ; comportement actuel = norme en vigueur | Ne pas trancher dans la consolidation. Rappeler seulement si la réception les rencontre | P2 |
| Q5 | Désactiver, réactiver, reporter dans l’application | Ouvert ; surfaces absentes, conforme à l’attente actuelle | Idem | P2 |
| Q6 | Troncature des précisions au-delà de 2000 caractères | Ouvert | Idem | P2 |
| X2 | Sous-ligne ouverte à 350 ms puis refermée si le drag démarre | Non arbitré ; code = comportement retenu provisoirement | Idem. OUV-04-bis (acceptabilité des 350 ms) reste sans avis du propriétaire | P2 |
| S-47 | Modification du référentiel universel sans autorisation consignée | Toujours en attente | Décision : confirmer ou retirer. Hors produit | P2 |
| S-34 | Nom de personne dans l’historique publié | Réécriture interdite | Décision du propriétaire seulement | P2 |

X3 est levé en code depuis V4-REF-13-C1. S-20 le cite encore : le retirer de la liste des arbitrages ouverts.

### B.5 Réception (D)

| Id | Sujet | Pourquoi le propriétaire | Priorité |
|---|---|---|---|
| S-01 | Réception de la livraison cumulative | Seul le propriétaire réceptionne | Après P0 |
| S-53 | Acceptabilité de la réduction des montants | Après observation développeur, le jugement de lisibilité lui revient | Réception |
| R-12 | Structure initiale et exemples proposés | Les pièces proposées sont visibles sur 14222 ; leur représentativité est un jugement d’usage | Réception |
| S-13 | Correction d’un montant repris « à vérifier » | Le traitement est fixé ; l’usage de la correction appartient à l’utilisateur | Réception, si un tel montant existe |
| R-13 | Confort des cinq espaces, dont Analyse chargé | Après qualification développeur, pas avant | Réception |

### B.6 Reports (E)

| Id | Sujet | État | Report |
|---|---|---|---|
| S-11 / S-55 | Fichiers promus orphelins ; quarantaine `documents_quarantine/` absente | Toujours présent. Temporaires seuls balayés. Aucune perte | Mandat distinct. V5-REF-07 la plaçait en E4 ; le mandat E4 ne l’a pas demandée |
| S-41 | Montée depuis les schémas 20 à 24 | Non corrigé ; bases concernées absentes de l’appareil | Hors réception. Continuité officielle : restauration |
| S-44 | Empreinte des documents migrés | Non calculée | Avant le signal de doublon, E6 |
| S-46 | Copie `inventory.pre-v26.sqlite` | Présente sur l’appareil | Retrait après réception et clôture de qualification V5 |
| S-51 | Doublon d’achat général | Seule la paire de reprise est signalée | E6 |
| E6 | Réception documentaire externe | Non engagée | Après réception de cette livraison, sur mandat |
| E7 | Lecteur interne | Non engagé ; ouverture externe en place | Mandat |
| E8 | Qualification cumulative finale et normes | Partiellement anticipée par CONS-01 ; E6 et E7 manquent | Après E6 et E7 |
| S-33 | Limites de profils assumées en 4.1 | Toujours le comportement décrit | Ne pas rouvrir sans constat nouveau. La limite 3 (consultation bloquant le changement) se vérifie avec S-02 |
| REP-01 / Windows | Hors mandat | Non engagé | Évolution distincte |

## C. Arbitrages

Aucun arbitrage nouveau n’est nécessaire avant la consolidation ou la réception.

Décisions déjà attendues, sans urgence pour cette livraison :

1. **S-47.** Confirmer ou retirer l’ajout de 2026-12-19 au référentiel universel. Recommandation : confirmer si le propriétaire reconnaît ce texte ; sinon le retirer par une décision explicite. Le produit n’en dépend pas.
2. **S-34.** Le nom reste dans l’historique publié. Aucune réécriture sans décision.
3. **S-20, Q5, Q6, X2.** Conserver le comportement actuel. Ne pas les soumettre comme condition de réception.

S-52 n’est pas un arbitrage : l’implémentation suit ARB-16, déjà approuvé.

## D. Plan de consolidation

Ne pas engager ces interventions dans ce mandat.

**Lot 1 — avant réception, sans appareil.** Aide (S-30). Annexe A et NAV-01 (R-02). Nettoyage de `profiles_test` (S-32). Contrôles de migration journal et espace (S-43), si le mandat suivant autorise le code. Analyse ciblée des fichiers touchés. Suite complète une seule fois, en clôture de ce lot, parce que le code aura changé.

**Lot 2 — qualification développeur sur appareil, mandat distinct.** Même `versionCode` si le lot 1 n’est pas encore installé ; sinon `install -r` après sauvegarde. Observer, sans écrire Domestique : dialogues, aide, cinq espaces. Pour Analyse chargé, indicateurs, hôte, montants, organisation : uniquement un jeu de qualification autorisé, jamais une saisie improvisée dans le patrimoine réel. Sélecteur de fichiers : seulement si le mandat autorise cette sortie d’Inventory.

**Lot 3 — réception.** Le propriétaire juge l’usage. Pas la découverte de l’aide périmée, ni des commandes d’hôte, ni de la lisibilité déjà mesurée.

**Plus tard.** Quarantaine (S-55), E6, E7, E8, retrait de la copie de sûreté (S-46).

Mutualiser : une compilation, une installation, une suite complète, pour le lot 1. Le lot 2 ne recompile que si le lot 1 a modifié le code.

## E. Conditions de réception

La réception est pertinente lorsque :

1. l’aide ne décrit plus un produit antérieur ;
2. le développeur a observé sur l’appareil, avec un jeu autorisé, les parcours d’Analyse que le patrimoine réel ne contient pas : consultation, acquisition, indicateurs, hôte, montants, ajout, terminaison, suppression annulée ;
3. les données Domestique restent celles conservées par CONS-01, hors usage normal du propriétaire ;
4. les copies de CONS-01 et `inventory.pre-v26.sqlite` sont toujours disponibles.

Restent au propriétaire : l’utilité d’Analyse, la lisibilité après mesure, la structure proposée, les arbitrages anciens s’il souhaite les rouvrir, et la réception elle-même.

Ne pas lui demander de vérifier la migration, la reprise, la conservation des 31 nœuds, ni l’absence de quarantaine.

## F. Traçabilité

Sources : `v5-suivi-consolidation.md` ; rapports V5-DEV-01 à 05 et V5-CONS-01 ; V5-REF-07 §6, §7, §13, §15 ; clôture V4 ; `v4.1-ref-aud-01-c1` §7 ; audit Paramètres et A7 ; registre D09 jusqu’à V4-REF-15-C1 ; référentiel, section 21, NAV-01, TAC-05, Annexe A ; aide et arbre d’Analyse dans le code actuel.

Contradictions relevées, sans effet sur le comportement installé :

- Annexe A et le registre S-12 parlent encore d’un `acquireNeed` qui n’écrirait pas l’achat. Le code l’écrit.
- NAV-01 dit quatre destinations. L’appareil en montre cinq.
- CONS-01 déclare la livraison prête pour réception. C’est vrai pour la conservation des données. Ce ne l’est pas encore pour juger Analyse chargé.
- S-20 maintient X3 parmi les arbitrages ouverts. X3 est levé en code.

Limites : pas de nouvel essai, pas d’appareil, registre D09 non relu ligne à ligne au-delà des suivis déjà écrits. Les points non mentionnés dans ces sources et non visibles dans les mécanismes examinés ne sont pas inventés.

## Verdict

**Réconciliation achevée — corrections et qualifications restantes déterminées.**

Arrêt. Aucune correction, aucune livraison, aucune étape E6.
