# V5-CONS-03 — Consolidation technique et documentaire

| | |
|---|---|
| **Cycle** | Inventory V5 |
| **Mandat** | V5-CONS-03 |
| **Date** | 20 décembre 2026 |
| **Base** | `main` @ `57209d2` plus V5-DEV-01 à V5-CONS-02 non commités ; appareil `versionCode` 14222, non retouché |
| **Version technique** | `pubspec` `2.0.0+6196` ; schéma 26 ; sauvegarde format 2, données 11. Aucune compilation, aucune installation |
| **Verdict** | **Consolidation réalisée sous réserves identifiées — prête pour V5-CONS-04** |

## 1. Synthèse

L’aide décrit les cinq espaces et les usages disponibles. Le référentiel porte cinq destinations et distingue, pour E1 à E5, l’implémentation, le test, l’observation sur 14222 et la réception encore absente. La migration vers le schéma 26 refuse de commencer si la base, le journal, l’écriture, l’espace mesuré ou la copie de sûreté ne le permettent pas. Les dettes S-31, S-32 et S-42 sont traitées dans leur périmètre.

L’appareil n’a pas reçu ce code. La qualification physique reste V5-CONS-04.

Réserves maintenues : pas d’ouverture en lecture seule si la migration est différée ; un journal `db_ready` sur une base encore en schéma 25 bloque l’ouverture, donc aussi l’écran de récupération ; aide et contrôles non installés ; informations d’analyse restantes, sans erreur.

## 2. Aide

Mécanisme conservé : `HelpScreen`, liste de sections, accès Paramètres et menu.

Organisation : vocation et cinq espaces ; gestes communs ; particularités de Biens, Stock, À acheter, Actions et rappels, Analyse ; historique ; profils ; sauvegarde.

Retiré : la mention des gestes validés sur émulateur, et l’aide limitée à Biens. Non documenté : réception documentaire externe, interprétation automatique, Windows.

Test widget : titres et corps présents, aucune de ces mentions. Rendu sur l’appareil non observé.

## 3. Référentiel

Actualisé, sans changer une décision fonctionnelle :

- NAV-01 : cinq destinations. NAV-02 et TAC-15 alignés, conséquence directe.
- Annexe A : lignes E1 à E5 ; `acquireNeed` écrit l’achat ; S-52 clos ; installation 14222 distinguée de l’observation et de la réception.
- PAR-01 : A7 réalisée dans le code, non installée.
- Cartographie : schéma 26, données 11, cinq onglets.

Les nombreuses mentions historiques « quatre espaces » du socle arborescent ne sont pas réécrites : elles décrivent le socle commun, qu’Analyse spécialise. S-22 reste partiellement ouverte pour les divergences 4.1 déjà consignées.

## 4. Migration

Avant la copie et avant tout changement de schéma, si la version est inférieure à 26 :

- `integrity_check` et `foreign_key_check` ;
- journal `db_ready` refusé ; `pending` et `committed` admis, pour ne pas empêcher la récupération d’une restauration non appliquée ou déjà terminée ;
- écriture d’un fichier témoin, aussitôt retiré ;
- espace libre mesuré, lorsqu’il peut l’être, comparé à deux fois la base plus une marge ;
- copie `inventory.pre-v26.sqlite` présente et intègre.

Un refus lève `SchemaMigrationException` avant la copie. La base reste en 25. L’écran d’ouverture affiche la cause. Les transactions, interruptions et la copie existante sont inchangées.

Limites : si la mesure d’espace échoue, la migration n’est pas bloquée pour ce seul motif ; l’échec de copie conserve alors la base. Pas de mode lecture seule. Ces contrôles ne sont pas dans 14222. Le patrimoine Domestique est déjà en 26 : la prochaine ouverture de cette base ne les rejoue pas.

## 5. Dettes

| Point | Traitement |
|---|---|
| S-32 | Cause : fermeture non attendue des bases, puis suppression du dossier. Le test attend `close()`. Assertions inchangées |
| S-42 | Appel mort remplacé par le `+` actuel. `build/` exclu de l’analyse. Artefact historique conservé |
| S-31 | Cast inutile retiré. Restent des informations de style, de dépendances transitives de tests et d’outils |

## 6. Vérifications

| Vérification | Résultat | Durée |
|---|---|---|
| `flutter analyze` du projet | 0 erreur, 0 avertissement, 15 informations | 12,9 s |
| `schema26_migration_test.dart` | 20 réussis, dont 3 nouveaux | 16,4 s |
| `help_screen_test.dart` | 1 réussi | moins de 1 s |
| `profiles_test.dart`, trois exécutions | 9 réussis à chaque fois | environ 3 s chacune |

Suite complète non relancée : les modifications sont locales à l’aide, à l’ouverture d’une base encore antérieure à 26, au nettoyage d’un test et à l’analyse. La preuve V5-DEV-05 (629 réussis, 0 échec, 7 ignorés) reste la dernière suite. Elle ne couvre pas ce code nouveau.

Preuves réutilisées : tests E1 à E5, migration et restauration V5-CONS-01, inspection V5-CONS-02.

## 7. Registre

Clôtures documentaires de V5-CONS-02 appliquées, dont S-10 et S-52. X3 hors arbitrages ouverts dans l’index courant ; les sections historiques de clôture V4 ne sont pas réécrites.

R-11 et R-12 reclassées comme améliorations, non implémentées, non déclarées sans objet.

S-20, Q5, Q6, X2, S-34, S-47 inchangés.

## 8. Préparation de V5-CONS-04

À observer, après installation cumulative `install -r` et sauvegarde : aide ; cinq espaces ; dialogues sans écriture Domestique ; Analyse chargé, montants, hôte, indicateur, création annulée, terminaison et suppression annulée.

Le patrimoine réel n’a ni bien, ni montant, ni document. Ces observations exigent un jeu de qualification isolé. Créer un profil ou écrire ce jeu modifie le registre ou une base : autorisation requise. Ne pas saisir ce jeu dans Domestique. Ne pas désinstaller. Conserver `inventory.pre-v26.sqlite` et les copies de CONS-01.

Retrait du jeu : seulement s’il a été créé dans un profil ou une base distincts, et sur autorisation. Domestique n’est pas le support de ce nettoyage.

Mutualiser : une compilation, une installation, puis les observations. La suite complète peut être jointe à cette livraison, le code ayant changé depuis V5-DEV-05.

Sélecteur de fichiers : seulement si le mandat autorise la sortie d’Inventory.

## 9. Verdict

**Consolidation réalisée sous réserves identifiées — prête pour V5-CONS-04.**

Arrêt. Pas de compilation, pas d’installation, pas d’appareil, pas de V5-CONS-04.
