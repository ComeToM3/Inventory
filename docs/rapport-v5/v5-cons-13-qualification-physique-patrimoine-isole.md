# V5-CONS-13 — Qualification physique sur patrimoine isolé

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat reçu** | V5-CONS-04 — Qualification physique sur patrimoine isolé |
| **Identifiant de registre** | **V5-CONS-13**. L’identifiant V5-CONS-04 est déjà celui de la continuité chromatique du démarrage ; ce rapport ne le réemploie pas |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus travaux V5 non commités ; appareil déjà en `versionCode` **14239** (V5-CONS-12), pas en 14222 |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. Aucune recompilation, aucune réinstallation |
| **Verdict** | **Qualification physique réalisée sous réserves identifiées — corrections ou arbitrages nécessaires** |

La réception utilisateur n’est pas acquise. E6 n’est pas engagée.

## 1. Besoin

Observer sur le Motorola les comportements V5 que V5-CONS-01 n’avait pas pu voir, sur un patrimoine isolé, sans écrire le patrimoine Domestique. Livrer cumulativement le code déjà présent depuis V5-CONS-03. Préparer la réception, sans la déclarer.

## 2. État initial et conservation

Au début du mandat, l’appareil portait déjà 14239, `versionName` 2.0.0, `firstInstallTime` 2026-11-25 23:22:32, `lastUpdateTime` 2026-12-20 14:38:27. L’APK installé et l’APK debug local ont la même SHA-256 `05a4602d67595aadaf1c3955aaa02a1bcce88e7fc35a859187be886e3b72de71`. Ce binaire contient V5-CONS-03 et les livraisons suivantes jusqu’à V5-CONS-12. Aucune installation n’a été refaite.

Le patrimoine Domestique n’est plus le patrimoine structurel de V5-CONS-01. V5-CONS-11 a autorisé une réinitialisation ; le Domestique actuel est l’inventaire pédagogique postérieur à V5-CONS-11 et V5-CONS-12. Il a été préservé tel quel, sans restauration vers l’état CONS-01.

Registre initial : `{"version":1,"active":"domestic","created":["domestic"]}`. Entreprise n’existait pas. Base Domestique : schéma 26, intégrité `ok`, 49 nœuds, 0 acquisition, 0 document, 0 action, 0 rappel. SHA-256 initiale `3117c77777ca4388d84075d5c501f1b34d7e5e4a46347d062e3b57447144f981`, 278528 octets.

`inventory.pre-v26.sqlite` est absent de l’appareil depuis la réinitialisation de V5-CONS-11. Les copies privées de V5-CONS-01 sont toujours présentes et intègres : `inventory.pre-v26.sqlite` `360b95b25d0f75f4097d546abf92bbb65ab2257ab8b4c69d89b965cae350d1e2` ; `brut/inventory.sqlite` `7413db7d30e02c60e0c7a939599593d2af1a8790fa10619ae8877cb004e81921`. Elles n’ont pas été supprimées. La migration 26 n’a pas été rejouée.

Sauvegarde privée du mandat : `Inventory-prive-v5-cons-13/avant/donnees-privees.tar`, hors dépôt. Les preuves contenant des données d’appareil restent dans ce dossier privé. Aucune donnée personnelle n’est reproduite ici.

## 3. Isolation

Mécanisme existant : création du profil Entreprise à sa première ouverture. Aucun type de profil ni mode de qualification n’a été ajouté.

Après ouverture, le titre affichait « Profil Entreprise ». L’empreinte Domestique restait `3117c777…44f981`. Les écritures de qualification ont eu lieu uniquement dans `files/profiles/business/`.

Deux PDF de qualification, sans contenu personnel, ont été déposés seulement dans `/sdcard/Download/InventoryQualifCons/`.

## 4. Patrimoine de qualification

Jeu limité, sur Entreprise seulement, réutilisant l’arbre pédagogique du profil :

- Biens imbriqués : Entreprise, Bureau, Atelier, Ordinateur, Perceuse, Documents, Étau, Chariot.
- Acquisition d’Ordinateur : 12 850,00 EUR, sans date, fournisseur et référence de qualification, facture PDF.
- Acquisition manuelle de Perceuse, sans document original, montant corrigé de 4,50 à 5,25 USD.
- Élément Maintenance Annuelle : deux acquisitions, 120,00 EUR et 80,00 USD dont le coût de ligne est resté inconnu.
- Regroupement Parc Machines ; Support Constructeur déplacé dans ce regroupement.
- Licence Racine créée sous la racine d’Analyse.
- Étau, membre par preuve d’achat, hôte de Notice Étau, puis hôte sans acquisition propre après dissociation.
- Chariot : acquisition en CAD, consultation « 0,00 $ », distincte de « Aucun montant ».
- Documents : appartenance temporaire à Analyse après requalification de la note en facture, puis sortie après requalification en autre document.
- Besoin « cable qualif » dans À acheter ; Stock pédagogique, quantité visible sur Stylos.
- Action « verifier perceuse qualif » associée à Ordinateur, sans rappel.
- Maintenance terminée ; Chariot retiré pour Perte ; Étau retiré pour Don ; Notice Étau ensuite dans Services.

Composition finale lue hors interface, avant retrait : 58 nœuds, 5 acquisitions, 2 documents, 2 liens, 1 action, 0 rappel, 0 état de champ d’acquisition.

## 5. Parcours exécutés

Navigation entre les cinq espaces. Arbres Biens, Stock, À acheter, Actions et Analyse. Chemins compactés, capitalisation, sous-lignes, `+`, création rapide, triple clic puis annulation, balayages, fiches, consultations, dialogues, annulations.

Analyse chargé : projection des membres et ancêtres, regroupement, élément, déplacement, hôte, Services après retrait de l’hôte, montants, marqueurs, historique.

Documents : sélecteur Android, qualification facture et autre, association simple et multiple, À traiter, dissociation sans suppression de l’original, requalification, consultation externe de la facture de qualification. Retour dans Inventory vérifié avant toute nouvelle injection. `ensure` n’a pas quitté le lecteur externe ; le retour a été fait par remise au premier plan de `MainActivity`, sans `HOME` et sans arrêt d’une autre application.

Profils : passage Domestique → Entreprise → Domestique. Aide ouverte, défilée, relue. Cloche ouverte sans modifier les réglages du propriétaire.

Non exercé : délivrance réelle d’une notification ; message de refus d’un dépôt incompatible ; changement de quantité Stock ; restauration ; E6.

## 6. Résultats observés

| Sujet | Attendu | Observé | Niveau |
|---|---|---|---|
| Cinq espaces | Navigation et arbres accessibles | Titres d’espace et arbres vus sur Entreprise, puis Domestique | Observé |
| Capitalisation | Affichage LIN-01, stockage intact | « Parc Machines », « Support Constructeur », « Poste de Travail » | Observé |
| Analyse chargé | Projection et montants | Racine, membres, regroupement, éléments, zone B et consultations | Observé |
| Montant exact | Consultation | 12 850,00 EUR ; totaux 12 970,00 EUR et 85,25 USD ; 5,25 USD | Observé |
| Zone B | Lisible, marqueurs | « 12 850 EUR », « 12 970 EUR+… », « 120 EUR+… », « 5 USD », « 0 $ » | Observé |
| Absence / zéro | Distinction | « Aucun montant » sur preuve seule ; « 0,00 $ » sur Chariot | Observé |
| Indicateurs Biens | Document et acquisition | Les deux sur Ordinateur ; aucun des deux sur l’hôte Étau sans acquisition propre | Observé |
| Hôte | Commandes distinctes, `+`, pas de balayage | Note « Porte des éléments d’Analyse ; aucune acquisition propre » | Observé |
| Annulation | Aucune écriture | Acquisition, dissociation, terminaison et retrait annulés sans écriture | Observé |
| Documents | Original conservé, À traiter | Dissociation ; À traiter (1) ; requalification et sortie d’Analyse | Observé |
| Profils | Isolation | Recherche « Qualif » et « Licence Racine » sans résultat dans Domestique ; Analyse Domestique réduit à la racine ; Actions Domestique sans l’action de qualification | Observé |
| Aide | Cinq espaces, usages disponibles | Sections lues, dont Analyse ; écart de formulation au §8 | Observé |
| Rappels | Sans modifier les réglages | Cloche : « Aucun rappel ne demande actuellement votre attention. » Délivrance non observée | Partiel |

Captures privées conservées hors dépôt, non publiées : indicateurs, consultation, montants, marqueurs, fiche d’acquisition.

## 7. Montants et marqueurs

La colonne compacte arrondit à l’unité : 5,25 USD s’affiche « 5 USD ». Le montant exact est dans la consultation, comme l’aide l’indique. « 12 850 EUR » et « 12 970 EUR+… » restent lisibles dans la colonne de 64 dp. Le marqueur `+` accompagne un total incomplet ; `…` une autre devise. La réception devra juger si l’arrondi compact est acceptable. Ce n’est pas, à lui seul, une perte du montant exact.

La correction manuelle 4,50 → 5,25 n’a pas été présentée comme valeur corrigée ni avec une valeur d’origine. La table `acquisition_field_states` est restée vide. Le moteur ne marque `user_corrected` une saisie manuelle dont l’état initial est absent. Écart de présentation à consolider, pas une réécriture du montant stocké.

Dans la consultation et l’historique, « maintenance annuelle » est resté en forme stockée, alors que l’arbre affiche « Maintenance Annuelle ».

## 8. Écarts

| Écart | Nature | Suite |
|---|---|---|
| Zone B arrondit 5,25 en « 5 USD » ; le détail exact est en consultation | Limitation de présentation, déjà S-53 | Réception. Pas de correction dans ce mandat |
| Correction manuelle non présentée comme corrigée | Incohérence avec la présentation des corrections, sous la règle actuelle du moteur pour une origine manuelle | Consolidation ultérieure |
| Dépôt incompatible : le sélecteur filtre les destinations ; le message de refus n’a pas été vu. Un glisser a ouvert la consultation | Observation incomplète de R-05 | Rejouer le refus visible, sans écriture Domestique |
| L’aide dit que « Services » reçoit un élément créé sans autre place. Le menu Ajouter sous la racine a placé « licence racine » sous la racine. Services n’est apparu qu’au retrait de l’hôte | Écart aide / comportement. DEV-05 distingue la création sous la racine et l’élément sans position | Corriger la phrase d’aide, ou le placement, sur décision de consolidation |
| Consultation et historique : libellé non capitalisé | Défaut ergonomique d’affichage, stockage intact | Consolidation |
| Titre stocké « perceuse » affiché « Berceuse » dans l’action | Écart possible à LIN-01 : corriger seulement une graphie unique plausible, sinon conserver | À confirmer ; ne pas réécrire le titre stocké |
| Dissociation : la confirmation a annoncé que Étau quitterait Analyse ; Étau est resté comme hôte | Annonce de conséquence inexacte | Correction circonscrite à examiner |
| Retrait de l’hôte Étau : la confirmation n’a pas annoncé le passage de Notice Étau dans Services, alors que ce replacement a eu lieu | Conséquence non annoncée avant confirmation | Correction circonscrite à examiner |
| Suppression définitive d’un élément de qualification | Non exécutée | Reste à observer si la réception l’exige |
| Délivrance d’un rappel | Non observée ; réglages du propriétaire inchangés | S-06 maintenue |

Aucune de ces constatations n’empêchait de poursuivre la qualification. Aucune correction de code n’a été faite : elles ne sont pas toutes tranchées, et une correction aurait exigé compilation et installation.

## 9. Aide

Accessible par le menu. Sections lisibles : vocation et cinq espaces, gestes communs, Biens, Stock, À acheter, Actions et rappels, Analyse, historique, profils, sauvegarde. Pas de mention d’interprétation automatique ni de Windows. Écart relevé : la phrase sur Services, §8. L’aide indique correctement que le détail exact du montant est dans la consultation, et que la dissociation conserve l’original.

## 10. Profils, rappels, retrait

S-02 : changement de profil et isolation observés. Notifications des deux profils, sauvegarde et restauration du profil actif : non exercées.

À la fin, Domestique a été rouvert. Le profil Entreprise créé par ce mandat a été retiré hors interface, l’application étant arrêtée : l’interface ne supprime pas un profil (ENV-01). Seuls `files/profiles/business/`, les deux PDF de qualification, le résidu vide du sélecteur et la clé de rappel de sauvegarde Entreprise ont été retirés. Registre rétabli : `{"version":1,"active":"domestic","created":["domestic"]}`. La page Profil affiche Domestique ouvert et Entreprise « Créé à sa première ouverture ».

Comparaison Domestique après retrait : 49 nœuds, schéma 26, intégrité `ok`, 0 acquisition, 0 document, 0 action, 0 rappel, aucun nom de qualification. Toutes les tables sont identiques à l’état initial, sauf `updated_at` des quatre racines Inventaire, relu à l’ouverture des espaces. L’empreinte a donc changé. Contenu métier inchangé. Apparence Minéral conservée. Réglages de rappels inchangés.

Une copie privée de l’état immédiatement antérieur au retrait est conservée hors dépôt. Les copies CONS-01 restent en place.

## 11. Vérifications

Suite complète non relancée : aucun code modifié. Preuves réutilisées : V5-DEV-05, 629 réussis, 0 échec, 7 ignorés ; qualifications E1 à E5 ; migration et restauration V5-CONS-01 ; réconciliation V5-CONS-02 ; contrôles V5-CONS-03 ; suite V5-CONS-12, 658 / 7 / 0, déjà installée en 14239.

| Vérification | Résultat | Niveau |
|---|---|---|
| Version et empreinte APK | 14239, empreinte identique à l’APK local | Observé |
| Intégrité et contenu Domestique | Comparaison table par table | Observé |
| Isolation et retrait | Registre, fichiers, interface Profil | Observé |
| Parcours appareil | Voir §§5 à 9 | Observé, dans les limites du §8 |

Durées d’observation non chronométrées séparément.

## 12. Réserves

Levées pour l’observation développeur, réception encore requise : S-30 relecture de l’aide sur 14239 ; S-53 montants importants et marqueurs vus ; S-54 Analyse chargé vu ; S-58 création, indicateur, terminaison et retrait vus.

Partielles : S-02, S-03, S-04, S-05. S-06 maintenue. S-43 : contrôles présents dans 14239, non rejoués, base déjà en 26 ; lecture seule toujours absente. S-46 : fichier `pre-v26` absent de l’appareil, copies privées conservées. S-55 non engagée. R-03 et R-04 observées. R-06 observée. R-05 incomplète. R-11 et R-12 non rouvertes.

## 13. Avant réception

1. Traiter les annonces de conséquences inexactes ou incomplètes.
2. Aligner l’aide, ou le placement, sur Services et la création sous la racine.
3. Décider de l’arrondi compact et de la présentation d’une correction manuelle.
4. Rejouer le refus de déplacement incompatible.
5. Confirmer l’affichage « Berceuse » au regard de LIN-01.
6. Réception utilisateur, distincte de cette qualification.

## 14. Identifiants

NAV-01, PAR-01, ENV-01, LIN-01, MSG-01, MSG-02. Annexe A : niveaux d’observation E1 à E5 actualisés, sans changement de norme. INDEX §6.8. Suivi de consolidation.

## 15. Arrêt

Pas de commit, pas de push. Pas de réception, pas de nouvelle consolidation, pas d’E6.
