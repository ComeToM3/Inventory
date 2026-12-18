# V4-REF-13-C1 — Achèvement et qualification de la convergence interactionnelle

**Date :** 18 décembre 2026
**Mandat :** V4-REF-13-C1 (« Achèvement et qualification de la convergence interactionnelle »)
**Version livrée :** `versionCode 14203` (debug, `sha256 327f3421…e67f`), installée cumulativement (`install -r`) ; `firstInstallTime` inchangé (`2026-11-25 23:22:32`).
**Commits :** aucun. Aucun push. Les modifications REF-13 et REF-13-C1 restent non commitées.

## Verdict global

Le **code** et la **qualification automatisée** sont terminés. La **qualification physique** est **partielle** : seules quelques observations ont pu être faites sur l'appareil. Les parcours centraux (saisie rapide, brouillons, notification) **ne sont pas qualifiés physiquement** et ne sont **pas reçus**. Le mandat n'est donc pas clos sur le plan physique. Aucune divergence n'est déclarée résolue sur la seule base du code.

## 1. État initial

- REF-13 (`14202`) : corrections D09-10, 12, 13, 15, 19, 35 et réserve REF-12 en code ; réception physique en attente.
- Les correctifs REF-13 ne sont pas commités.
- Divergences à traiter en C1 : D09-11 (ligne de saisie parallèle), D09-16 (repli masquant un brouillon), D09-17 (appui moyen refusé pendant un renommage), D09-18 (tap dans le vide sans fermeture).
- Le mécanisme « non vide = brouillon » assimilait à tort un renommage prérempli à une saisie modifiée.

## 2. Références

- Référentiel : TAC-09 (session, protection des brouillons, matrice), TAC-10 (validation / annulation), ARB-08 (sous-ligne unique), OUV-05, NAV-02, IDN-04.
- Registre et matrice : `docs/rapport-v4/_v4-ref-09/registre-divergences.md`, `matrice-qualification.md`.
- Rapport REF-13 : `v4-ref-13-consolidation-sessions-interaction-brouillons.md`.

## 3. Observations historiques (REF-09-C1)

D09-15, D09-16, D09-18 et D09-19 avaient été observés sur l'appareil avant REF-13 (`registre-divergences.md`). Ces observations ont servi de base de reproduction. Aucune preuve historique n'a été réécrite.

## 4. Causes

- **D09-17 / OUV-05 / prérempli :** la règle « non vide » ne distinguait pas un champ prérempli d'une modification réelle. Cause structurelle : un seul booléen `draftNonEmpty` pour deux intentions (création, renommage).
- **D09-16 :** le repli d'un ancêtre ne tenait pas compte d'un brouillon modifié.
- **D09-18 :** le tap dans le vide n'appelait pas la fermeture transitoire commune.
- **D09-11 :** la ligne de saisie d'Actions était écrite séparément de la ligne commune.

## 5. Correctifs

- `draftModified` remplace `draftNonEmpty` ; `quickRenameOriginal` mémorise le nom d'origine rogné.
- Renommage modifié = texte rogné non vide et différent de l'original rogné ; création modifiée = texte rogné non vide.
- Un brouillon modifié refuse le geste concurrent et est **révélé et focalisé** (au lieu d'un refus silencieux). Un champ non modifié se ferme et le geste s'exécute.
- `TreeEmptySpaceTap` : un tap dans le vide ferme sous-lignes et panneaux, sans toucher aux brouillons modifiés. Les taps dans la bande verticale des lignes sont ignorés (triple tap V3-06-H préservé).
- `ActionsTreeController.reload()` en mode préservation (pas de vidage des niveaux chargés).
- Notification : `keepOpenForms` empile la fiche sans dépiler les formulaires (réserve REF-12).
- ✓ de valorisation (D09-15) placé dans les bornes de la `Row`, Zone B et C à largeur fixe.

## 6. Composants réutilisés, adaptés ou créés

- **Créé :** `lib/app/tree/tree_quick_entry_row.dart` (`TreeQuickEntryRow`), extrait de la ligne rapide Biens ; utilisé par Biens (`_QuickAddRow`) et Actions (`_ActionsQuickEntryRow`, `_ActionsSisterCreateRow`).
- **Créé :** `lib/app/tree/tree_empty_space_tap.dart` (`TreeEmptySpaceTap`), utilisé par les deux écrans d'arbre.
- **Adapté :** `TreeInteractionSession`, `TreeInteractionCoordinator` (`syncDraftFromText`, `clearTransientUi`, `beginSwipe`, `onDragStarted`, `openQuickRename`), `ActionsTreeController.reload`, `MainNavigationScreen._startActionEdit`.
- **Particularités métier conservées :** libellés Actions (D09-14), message « nom requis » en Actions (X12, non tranché).

## 7. Comportements de session obtenus

- Session unique : `TreeInteractionCoordinator` partagé par Biens et Actions ; aucune seconde session ajoutée.
- Protection : brouillon modifié intact, visible et focalisé après un geste concurrent ; champ non modifié fermé.
- Aucune validation implicite, aucune annulation implicite, aucune persistance après fermeture de l'application.

## 8. Acquis REF-13 préservés

Les corrections REF-11, REF-12 et REF-13 sont conservées dans le diff (contrôle par lecture des blocs et par la suite complète). Le ✓ de valorisation (D09-15), le rechargement d'Actions (D09-35), le panneau de balayage (D09-13) et la fiche de notification (REF-12) restent présents.

## 9. Tests

- `test/app/tree/tree_interaction_coordinator_test.dart` : contrats de renommage prérempli, protection du renommage modifié, refus valorisation et rappel, retours de balayage et de glissement.
- `test/app/actions/actions_tree_controller_test.dart` : `reload` en place (échantillonnage des lignes visibles pendant le rechargement), repli refusé avec brouillon.
- `test/app/interaction_convergence_test.dart` (nouveau) : 10 scénarios via `MainNavigationScreen` (Biens et Actions, notification, onglets).
- Résultats ciblés : 36 / 36 réussis.

## 10. Couverture et détection

Mutations manuelles (`build/ref13c1/mutation_check.sh`, copies temporaires, retirées ensuite). Les 10 défauts introduits ont fait échouer le test ciblé :

| Défaut introduit | Détecté |
|---|---|
| Prérempli = modifié | oui |
| Renommage modifié non protégé | oui |
| Repli d'un ancêtre non protégé (Biens) | oui |
| Tap dans le vide inopérant | oui |
| Valorisation détruit le brouillon | oui |
| Garde Actions : brouillon détruit | oui |
| Repli de l'hôte Actions non protégé | oui |
| Formulaire REF-12 dépilé | oui |
| `reload` destructif (D09-35) | oui |
| Onglet sans rechargement des niveaux | oui |

**Limite :** la détection mesure l'échec du test, non l'absence de défauts. Les tests ne couvrent pas le toucher réel du ✓ ni le geste de notification sur l'appareil.

## 11. Suite complète

`flutter test` : **278 réussis, 4 ignorés, 0 échec** (les 4 ignorés préexistent). Le total passe de 262 à 278 par les nouveaux tests.

## 12. Build et installation

- `flutter build apk --debug --build-number=14203` : compilé.
- Installation : `tool/adb_inventory.py -s <série> install` (package vérifié, `install -r`). Résultat : `Success`.
- `versionCode 14203`, `firstInstallTime` inchangé : installation cumulative confirmée.
- Empreinte installée (`base.apk`) : `327f3421…e67f`, identique à l'APK local.
- Premier plan : Inventory a repris au démarrage à froid (`LaunchState: COLD`), dû à l'installation, et non à un `force-stop` de ma part. Les alarmes n'ont pas été touchées.

## 13. Observations physiques par espace et interaction

Qualification agent sur l'appareil, sans capture ni vidéo, sans écriture de données.

| # | Espace | État initial | Interaction | Attendu | Observé | Saisie conservée | Navigation / géométrie | Niveau de preuve |
|---|---|---|---|---|---|---|---|---|
| 1 | Biens | Sous-ligne `Chambre` ouverte (Modifier, 1 835 $) | Tap dans le vide (300, 1250) | Sous-ligne fermée | Sous-ligne fermée | Sans objet (aucun brouillon) | Arbre stable, pas de recentrage | **Comportement observé** (D09-18, Biens) |
| 2 | Biens | Valorisation de `Support` ouverte (15 $) | Mesure du ✓ (`Enregistrer`) sans appui | ✓ dans les bornes de la ligne | ✓ en `[468,698][538,768]`, à l'intérieur de la ligne `[14,706]` | Sans objet | Pas de saut de Zone B | **Géométrie observée** ; réponse au toucher **non observée** (écrirait `Support`) |
| 3 | Biens | Valorisation ouverte | `Annuler` (671, 733) | Fermeture sans écriture | Fermée, `Enregistrer` absent | Sans objet | Pas de changement | **Comportement observé** |
| 4 | Actions | Arbre replié/déplié | Tap sur `Chambre` (repli puis rétablissement) | Expansion réversible | Expansion restaurée | Sans objet | Arbre identique à l'état initial | **Comportement observé** |
| 5 | Stock | Onglet ouvert | Ouverture | Arbre affiché | `Inventaire (0)` affiché | Sans objet | Onglet 2 actif | **Affichage observé** |
| 6 | À acheter | Onglet ouvert | Ouverture | Arbre affiché | `Inventaire (1)`, `Costco (4)` affichés | Sans objet | Onglet 3 actif | **Affichage observé** |

**Non observés physiquement** (voir §14 et §15) : D09-10, D09-11, D09-12, D09-13 (Actions), D09-16, D09-17, D09-19, D09-35, réserve REF-12 (notification). Ils sont **couverts par les tests** uniquement.

**Pourquoi :** la création d'une ligne de saisie rapide demande un triple tap (3 appuis en 350 ms). L'outil d'injection ne peut pas produire ce rythme : chaque commande prend 1 à 2 s. Sans ligne rapide, les brouillons modifiés ne peuvent pas être créés physiquement, ce qui bloque D09-16, D09-17, D09-19 et la protection des brouillons. Les gestes de notification sont réservés au propriétaire.

## 14. Projection Actions

Onglet Actions ouvert et arbre visible. Les parcours de création et de renommage sur Actions n'ont pas pu être réalisés physiquement (même contrainte de triple tap ; aucune action de test créée). Couverts par les tests de convergence uniquement.

## 15. Continuité des notifications

Non qualifiée physiquement. Le parcours (cloche, notification, formulaire Actions et brouillon Biens qui survivent) relève du propriétaire, car le volet de notifications est une interface système. Couvert par `interaction_convergence_test.dart` (scénario REF-12, 2 `ActionCreationScreen`, pas de doublon, retour système).

## 16. Données temporaires et données utilisateur

- **Aucune donnée temporaire `ZZ-REF13C1…` créée** : les seules créations tentées ont été annulées avant tout enregistrement (écran de création ouvert puis quitté par `Retour`).
- Données personnelles non modifiées ; aucune valorisation écrite ; rappel `ad6b783a` non touché.
- Expansions de l'arbre modifiées pendant les tests puis rétablies (Biens : `Appartement`, Actions : `Chambre`).
- Fichier parallèle non suivi `v4-ref-13-audit-retrospectif-patrimoine-logiciel.md` non touché.

## 17. Actualisation normative

Réalisée dans `Inventory-Referentiel-Fonctionnel-Permanent.md` (identifiants conservés) :

- **TAC-09 §4 :** critère « modifié », révélation et focus, champ non modifié jetable.
- **TAC-09 matrice :** lignes Info, Triple clic, Renommage, Repli d'une branche (nouvelle), Balayage, Drag, Valorisation, Éditeur de rappel, `clearTransientUi`.
- **TAC-09 États / Règles :** `draftModified`, `quickRenameOriginal`, `quickDisposable`.
- **TAC-09 statut :** divergence Actions (X3) levée en code ; niveau de qualification : présent rapport (§18).
- **TAC-10 §1, §6, §7 :** ligne commune aux quatre espaces ; renommage modifié protégé ; ✓ dans les bornes de la ligne.
- **OUV-05 :** résolu, limité à la protection du renommage modifié.
- **RET-20 (section 21) :** disposition remplacée (`draftNonEmpty` / renommage non protégé) et son successeur.
- **Annexe A :** X3 levé en code ; ligne « Brouillon sœur Actions » mise à jour.

**Restant à faire :** `docs/INDEX.md` (entrée V4-REF-13-C1), registre et matrice (classification physique : voir §18).

## 18. Classement des divergences (implémenté / testé / observé / reçu / ouvert)

| ID | Implémenté | Protégé par test | Observé physiquement | Reçu | Ouvert |
|---|---|---|---|---|---|
| D09-10 | oui | oui | non | non | réception |
| D09-11 | oui (`TreeQuickEntryRow`) | oui | non | non | réception |
| D09-12 | oui | oui | non | non | réception |
| D09-13 | oui | oui | non (Actions) | non | réception |
| D09-15 | oui | oui (sans toucher ✓ réel) | géométrie seule | non | toucher réel à qualifier |
| D09-16 | oui | oui | non | non | qualification physique |
| D09-17 | oui | oui | non | non | qualification physique |
| D09-18 | oui | oui | **oui (Biens)** ; Actions non | non | Actions à qualifier |
| D09-19 | oui | oui | non | non | qualification physique |
| D09-35 | oui | oui | non | non | qualification physique |
| Réserve REF-12 | oui | oui | non | non | propriétaire |
| X3 / OUV-05 | oui | oui | partiel | non | aucun |

## 19. Verdicts

Un verdict par divergence (résumé) :

- **D09-10 / D09-11 / D09-12 :** corrigées en code et testées. Non observées sur l'appareil. Non reçues.
- **D09-13 :** corrigée en code et testée. Non observée sur Actions (aucune action de test). Non reçue.
- **D09-15 :** corrigée en code (géométrie dans les bornes) ; géométrie observée ; réponse au toucher non observée. Non reçue.
- **D09-16 :** corrigée en code et testée. Non observée. Non reçue.
- **D09-17 :** corrigée en code et testée (y compris critère « prérempli »). Non observée. Non reçue.
- **D09-18 :** corrigée en code et testée ; **observée physiquement dans Biens**. Non observée dans Actions. Non reçue.
- **D09-19 :** corrigée en code et testée. Non observée. Non reçue.
- **D09-35 :** corrigée en code et testée. Non observée. Non reçue.
- **Réserve REF-12 :** corrigée en code et testée. Notification non observée ; propriétaire.

Verdicts par thème :

- **Convergence des saisies :** implémentée (composant commun) et testée ; non qualifiée physiquement. *Partiel.*
- **Protection des brouillons :** implémentée et testée ; non observée physiquement (ligne rapide inaccessible à l'outil). *Non qualifiée physiquement.*
- **Coordination des états d'interaction :** implémentée et testée ; observée pour le tap dans le vide et la valorisation dans Biens. *Partiel.*
- **Accessibilité tactile :** géométrie du ✓ observée ; réponse au toucher non observée. *Partiel.*
- **Continuité dans les 4 espaces :** Biens et Actions (arbre) ; Stock et À acheter affichés. Parcours d'édition non observés hors Biens. *Partiel.*
- **Parcours de notification :** implémenté et testé ; non observé ; propriétaire. *Non qualifié.*
- **Couverture automatisée :** 36 ciblés, 278 complets, 10 mutations détectées. *Qualifiée techniquement.*
- **Qualification physique :** 6 observations (Biens et onglets). *Partielle.*
- **Préservation cumulative :** REF-11, REF-12, REF-13 présents dans le diff ; contrôle par lecture et suite complète. *Qualifiée techniquement.*
- **Intégrité des données utilisateur :** aucune écriture, aucune donnée temporaire restante, expansions rétablies. *Qualifiée.*
- **Préparation à la convergence structurelle :** voir §20. *Préparée.*

## 20. Préparation de la convergence structurelle

Interdépendances d'interaction seulement (aucun engagement) :

- `TreeInteractionCoordinator` ↔ `ActionsTreeScreen` / `InventoryTreeScreen` : règles de fermeture (`clearTransientUi`, `beginSwipe`, `onDragStarted`, `openQuickRename`).
- `TreeQuickEntryRow` ↔ les lignes de création et de renommage des deux écrans.
- `TreeEmptySpaceTap` ↔ `TreeZoneSurfaceBody` (clé `_rowsKey`).
- `ActionsTreeController.reload` ↔ `MainNavigationScreen` (changement d'onglet, notifications).

## 21. Réserves

- Qualification physique incomplète (voir §13 et §18).
- Stock et À acheter : affichage seulement.
- X12 (message « nom requis » en Actions) : non tranché.
- `_revealAndFocusQuickField` ferme encore un champ invisible hors repli (cas non couvert).
- `clearAllForSpaceChange` : code mort.
- `openDetailInfo` peut coexister avec un brouillon protégé.
- Règles temporelles, gestes et seuils tactiles : aucune modification.

## 22. Arbitrages ouverts

- X12 : message « nom requis » en Biens (silencieux) et en Actions (message).
- Réception propriétaire des qualifications physiques restantes, et parcours de notification sur l'appareil (volet système : le propriétaire tape).

## 23. Suite proposée

Pour clore la qualification physique, selon la disponibilité du propriétaire :

1. Propriétaire : un triple tap sur une ligne Biens et une création rapide, puis la protection d'un brouillon modifié (D09-16, D09-17, D09-19).
2. Propriétaire : la notification et la cloche avec un brouillon Actions ouvert (réserve REF-12).

Aucune nouvelle fonctionnalité. V4-REF-14 et le compactage ne sont pas engagés.
