# V5 — Suivi de consolidation : réserves transférées de V4 et 4.1

**Établi le :** 19 décembre 2026, par la clôture officielle de V4 ([rapport](../rapport-v4.1/v4.1-ref-cloture-v4-reference-v5.md))  
**Rôle :** registre vivant des réserves, imperfections et qualifications ouvertes héritées de V4 et de 4.1, à suivre pendant l'implémentation V5. Les mandats V5 l'actualisent quand ils lèvent, qualifient ou reclassent une entrée.  
**Ce registre n'a pas d'autorité normative.** Le fonctionnement attendu reste défini par le [référentiel permanent](../inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md). La clôture de V4 ne résout aucune entrée : chacune conserve l'état qu'elle avait à la clôture.

**Lecture des colonnes :**

- **Bloquant :** effet sur l'implémentation V5. « Non » signifie que l'entrée ne retarde ni E1 ni les étapes suivantes. Une échéance indique l'étape qu'elle conditionne.
- **Références :** `RT1` à `RT3`, `E0` à `E8` et §13 renvoient à [V5-REF-07](v5-ref-07-conception-technique-analyse.md).


## 1. Réception et qualification sur appareil

| N° | Réserve | Provenance | État à la clôture | Conséquence observable | Bloquant |
|---|---|---|---|---|---|
| S-01 | Aucune livraison 4.1 n'a été réceptionnée par le propriétaire | Registre `INDEX.md` §6.6 (V4-REF-11 à `v4.1-ref-aud-01-c1`) | Non réceptionné | La conformité sur appareil des comportements livrés n'est pas établie au niveau « réception utilisateur » | Non. Réception possible sur toute livraison cumulative V5 |
| S-02 | Profils : choix initial, changement de profil, notifications des deux profils, Vu / Reporter / Consulter application arrêtée, sauvegarde et restauration du profil actif | `v4.1-ref-aud-01-c1` §7.1 et addendum §11 | **Partiellement observée** (V5-CONS-13) : changement Domestique ↔ Entreprise et isolation des patrimoines. Notifications des deux profils, sauvegarde et restauration du profil actif non exercées. Profil temporaire retiré | L’isolement a été vu ; les parcours de rappel et de sauvegarde restent à recevoir | Non pour E1 à E5. À qualifier avant E6 et en E8 |
| S-03 | Harmonisation des dialogues (`MSG-02`) jamais installée | Ajustement non numéroté, postérieur à 14220 | **Partiellement observée** (V5-CONS-13) : confirmations d’acquisition, de dissociation, de terminaison et de retrait vues, avec Annuler. Tous les dialogues n’ont pas été inventoriés | Écarts d’annonce consignés dans V5-CONS-13 | Non |
| S-04 | Capitalisation sélective, bulle temporaire (`LIN-01`, `MSG-01`) et Paramètres réorganisés : présence dans 14219 et 14220 **déduite** de la chronologie, non vérifiée | Corrections V4.1-REF-22 ; `v4.1-ux-aud-01-c1` | **Partiellement observée** (V5-CONS-13) : capitalisation dans les arbres ; message de profil ouvert. Consultation d’historique encore non capitalisée. Affichage « Berceuse » à confirmer au regard de LIN-01 | Réception encore requise | Non |
| S-05 | Qualification physique des livraisons 14206 à 14208 (accessibilité des chemins, fiches, rappel dans la fiche Action `FIC-04`) | V4-REF-14-C1, V4-REF-15, V4-REF-15-C1 | **Partiellement observée** (V5-CONS-13) : chemins compactés et fiches d’Analyse. Rappel dans la fiche Action non exercé, aucune action Domestique n’ayant de rappel | Réception encore requise | Non |
| S-06 | Brouillons et notifications non qualifiés physiquement ; délivrance réelle des rappels partiellement observée (D09-34, E-01 ouverts) | V4-REF-11 à V4-REF-13-C1 | Tests ; une délivrance observée (`14201`) | Fiabilité de la délivrance sous restrictions d'arrière-plan non établie | Non |

## 2. Imperfections de persistance relevées par V5-REF-07 (§13)

| N° | Imperfection | Provenance | État | Conséquence observable | Bloquant |
|---|---|---|---|---|---|
| S-10 | `deleteNodePermanently` efface les fichiers des documents du bien supprimé | V5-REF-07 §13 (code 4.1) | **Levée** ([V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md)). Clôture documentaire V5-CONS-03, conformément à V5-CONS-02. La qualification physique reste S-54 | Aucune perte de facture par suppression pour erreur (tests moteur et écran) | Non |
| S-11 | Aucun balayage des fichiers promus devenus orphelins (seuls les temporaires sont balayés) | V5-REF-07 §13 | Comportement présent | Espace disque occupé par des fichiers sans référence | Non |
| S-12 | Suppression d'un besoin partiellement acquis : `purchase_events` supprimés en cascade | V5-REF-07 §13 | **Levée** (V5-DEV-02, puis V5-DEV-04) : reprise avant la cascade ; `acquireNeed` écrit l'acquisition. Réconciliation V5-CONS-02 : le membre de phrase « reste à faire en E4 » était périmé | Les achats déjà perdus avant V5 ne sont pas récupérables | Non |
| S-13 | Portée du prix payé (unitaire ou total) non spécifiée (RT3) | V5-REF-07 §13 et §15.1 | Ambiguïté ouverte. **Traitement réalisé** (V5-DEV-02) : valeur conservée, état `uncertain` motif `paid_price_scope_unknown`, agrégats « à vérifier » ; même traitement pour un ancien prix d'un bien de quantité supérieure à 1 | Montants repris marqués incertains pour les quantités supérieures à 1 ; correction par l'utilisateur (`user_corrected`) | Non |
| S-14 | Atomicité de la migration au schéma 26 et rejeu sur copie de la base réelle (RT2) | V5-REF-07 §15.1 | **Levée** ([V5-CONS-01](v5-cons-01-securisation-donnees-premiere-livraison-android.md)) : interruption injectée à l'ouverture de la migration sur la copie réelle, base restée en 25, puis rejeu réussi. Les quatre étapes restent prouvées par V5-DEV-01 sur fixture | Le patrimoine réel de cette base est structurel, sans bien ni document | Non |

## 3. Arbitrages et divergences restant ouverts

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-20 | Arbitrages `OUV-01`, `OUV-02`, `OUV-04`, `OUV-06`, `OUV-08`, `OUV-09`, `Q5`, `Q6`, `X2` | Référentiel, section 21 | **Ouverts**, non tranchés. V5-CONS-02 retire `X3` : levé en code par V4-REF-13-C1. Aucun de ces arbitrages ne conditionne la qualification préalable à la réception | Comportements correspondants gardés en l'état ; décision du propriétaire requise seulement s'il rouvre le sujet | Non |
| S-21 | Divergences `D09-nn` non closes : D09-16 et D09-17 (lié à `OUV-05`), D09-26 à D09-31 (rédactionnelles ou arbitrages), D09-34 et E-01 ; entrées « NQ » en attente de qualification physique | [`registre-divergences.md`](../rapport-v4.1/_v4-ref-09/registre-divergences.md) | Dernier suivi du registre : V4-REF-15-C1. Certaines lignes antérieures sont dépassées par des corrections ultérieures, par exemple D09-18 couverte par V4-REF-13-C1 | Registre à consolider avant de s'y fier ligne à ligne | Non |
| S-22 | Annexe A du référentiel : confrontation code / norme | Référentiel, Annexe A | **Partiellement levée** (V5-CONS-03) : NAV-01, TAC-15, lignes E1 à E5 et mention d’installation 14222 actualisés. Les divergences 4.1 encore ouvertes restent celles déjà consignées | Les lignes V5 ne décrivent plus un produit non installé | Non |
| S-23 | Normalisation de 0 $ à la restauration : correction réalisée par V4.1-REF-22 ; mandat distinct annoncé par V4-REF-21 | V4-REF-21, V4.1-REF-22 | Réalisée et testée ; non observée sur une restauration réelle | — | Non |

## 4. Dettes documentaires et techniques mineures

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-30 | Aide : actualisation A7 reportée (seule la partie profils est faite) | `v4.1-ux-aud-01-c1`, `v4.1-ref-aud-01-c1` §7.9 | **Relue sur l’appareil** (V5-CONS-13, 14239) : cinq espaces et usages disponibles. Écart : la phrase sur « Services » ne décrit pas la création sous la racine d’Analyse | Réception encore requise ; correction de formulation à consolider | Non |
| S-31 | Analyse statique : 1 avertissement (`unnecessary_cast`, `backup_payload.dart:326`) et 12 informations | Clôture V4 | **Levée pour l’avertissement** (V5-CONS-03) : cast retiré. Informations restantes, sans conséquence fonctionnelle : `prefer_initializing_formals`, dépendances transitives de tests, `avoid_print` d’outils | Hygiène résiduelle, non bloquante | Non |
| S-32 | Test `profiles_test` « base disparue » : échec intermittent au nettoyage (`Directory.delete`, errno 145) sous la charge de la suite complète sur Windows | Clôture V4 (1 occurrence sur 2 suites, 0 sur 3 exécutions isolées) | **Cause corrigée** (V5-CONS-03) : `ProfileController.dispose` fermait les bases sans attendre ; le test supprimait le dossier trop tôt. Le test attend désormais `close()`. Trois exécutions isolées réussies. Suite complète non relancée | L’assertion métier est inchangée | Non |
| S-33 | Profils : limites 3 à 8 de `v4.1-ref-aud-01-c1` §7 (fiche de consultation bloquant le changement, libellés après création des deux profils, file native d'un profil non ouvert, avertissement d'orientation à la restauration, agrégation horodatée de la cloche non testée) | `v4.1-ref-aud-01-c1` §7 | Limites assumées | Voir le rapport | Non |
| S-34 | Nom de personne subsistant dans l'historique publié de C21 | V5-REF-06 | Réécriture d'historique interdite | Donnée personnelle dans l'historique public | Non (décision du propriétaire) |
| S-35 | Mise à jour de `.cursor/rules/inventory-project.mdc` §11 au cycle V5 (règles de nommage `rapport-v5/` des mandats d'implémentation, identifiants) | Clôture V4 | **Levée** (V5-DEV-01) : familles `V5-REF`, `V5-DEV`, `V5-CONS`, suffixes `-Cn`, rapports dans `docs/rapport-v5/`, nomenclature expérimentale conservée (§8) | — | Non |

## 5. Réserves ouvertes par V5-DEV-01 (étape E1)

Détail : [rapport V5-DEV-01](v5-dev-01-fondations-informationnelles-documents-migration.md) §9.

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-40 | Rejeu de la migration 26 sur une copie de la base réelle, puis export et restauration de données 11 depuis cette copie | Mandat V5-DEV-01 §3.7 ; RT2 | **Levée** ([V5-CONS-01](v5-cons-01-securisation-donnees-premiere-livraison-android.md)) : migration, reprise sans source, export données 11 et restauration concordante sur la copie réelle ; import de la sauvegarde données 10 d'avant migration également vérifié | La reprise n'avait aucune acquisition à créer sur ce patrimoine | Non |
| S-41 | Montée depuis les schémas 20 à 24 : l'étape `from < 21` reconstruit `nodes` avec la définition courante, colonnes ultérieures comprises ; chemin probablement cassé depuis le schéma 24, antérieur à V5 | Inspection V5-DEV-01 | Non corrigé (hors mandat) ; seules des bases 25 existent sur l'appareil et dans les sauvegardes | Une base de développement 20–24 ne monterait pas ; continuité officielle par restauration de sauvegarde | Non |
| S-42 | `integration_test/dev17_android_smoke_test.dart` appelle `AppStrings.addInside`, inexistant ; `build/ref11/shellprobe_test.dart` (artefact non suivi) produit aussi des erreurs d'analyse | Analyse cumulée V5-DEV-01 | **Levée** (V5-CONS-03) : le test historique vise le `+` actuel ; `build/` est exclu de l’analyse, sans supprimer l’artefact | `flutter analyze` ne signale plus d’erreur | Non |
| S-43 | Préalables de la migration de V5-REF-07 §7.4 non implémentés comme contrôles explicites (journal de restauration vide, espace disque, ouverture en lecture seule en cas de migration différée) | V5-DEV-01 (écart à V5-REF-07) | **Partiellement levée** (V5-CONS-03) : contrôles présents dans 14239 (V5-CONS-13). Non rejoués, bases déjà en 26. Écart maintenu : pas d’ouverture en lecture seule ; un journal `db_ready` sur une base encore en 25 empêche aussi l’écran de récupération | Les limitations de récupération non résolues restent ouvertes | Non |
| S-44 | Empreinte SHA-256 des documents migrés non calculée (nulle) ; seuls les documents nouveaux et restaurés la portent | V5-DEV-01 ; V5-REF-07 §6 (calcul différé) | Calcul en arrière-plan non implémenté | Signal de doublon incomplet tant que le calcul n'est pas fait | Non. À réaliser avant le signal de doublon (E6) |
| S-45 | Aucune interface ne supprime un bien sujet d'une ligne d'acquisition ou hôte d'un élément : la contrainte RESTRICT remonterait comme `InventoryException(constraintViolation)` | V5-DEV-01 | **Levée au niveau du moteur** (V5-DEV-02) : la suppression pour erreur replace les rattachements dans « Services », retire les lignes visant le bien et les achats devenus sans ligne (documents de ces achats conservés) ; le retrait replace les rattachements | Conséquences désormais listées dans la confirmation de suppression des biens ([V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md), S-50) | Non |
| S-46 | Copie de sûreté `inventory.pre-v26.sqlite` (mécanisme transitoire) | V5-REF-07 §7.1 ; V5-DEV-01 | Présente à côté de chaque base migrée | Espace disque occupé | Non. Retrait par le mandat qui clôt la qualification V5 sur l'appareil, après réception |
| S-47 | Modification de `.cursor/rules/inventory-engineering.mdc` (commit `9e4b504`, efficacité du processus) dont l'autorisation n'est pas établie | Clôture V4 ; V5-DEV-01 §3.1 | Contenu exposé dans le rapport V5-DEV-01 §10 ; référentiel non modifié par V5-DEV-01 | Principes appliqués sans décision du propriétaire consignée | Non. **Décision du propriétaire requise** (confirmer ou retirer) |

## 6. Réserves ouvertes par V5-DEV-02 (étape E2)

Détail : [rapport V5-DEV-02](v5-dev-02-domaine-analyse-reprise-acquisitions.md) §6, §9 et §10.

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-48 | Reprise **incrémentale** à chaque ouverture du profil et après restauration, au lieu d'un déclenchement unique (écart à V5-REF-07 §7.2) | V5-DEV-02 §6 | **Levée** ([V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md)) : `acquireNeed` écrit l'acquisition et la clé du journal dans sa transaction ; la reprise incrémentale ne traite plus que les achats antérieurs et reste idempotente (aucun doublon, aucune résurrection) | L'achat apparaît immédiatement dans Analyse | Non |
| S-49 | Ancien champ d'achat modifié dans la fiche Bien après sa reprise : non repris de nouveau | V5-DEV-02 §9 | **Levée** ([V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md)) : la fiche Bien n'écrit plus les anciens champs d'achat, figés à leur valeur reprise ; la saisie financière se fait sur l'acquisition, valeur d'origine conservée | Aucune divergence possible entre ancien champ et acquisition | Non |
| S-50 | Suppression pour erreur d'un bien (parcours V4) : lignes et achats devenus sans ligne retirés sans confirmation listant ces conséquences | V5-DEV-02 §9 ; V5-REF-07 §5.3 | **Levée** ([V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md) pour les biens ; [V5-DEV-05](v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md) pour les regroupements et éléments d'Analyse) : la confirmation liste les acquisitions retirées et les documents conservés | Aucune suppression de ce parcours sans conséquences affichées | Non |
| S-51 | Signal général d'achat probable en double (même document, ou même fournisseur, date, total et devise) non implémenté | V5-DEV-02 §4.4 ; V5-REF-07 §6 | Seule la paire de reprise est signalée | Doublons de saisie non signalés | Non. E6 |

S-48 après V5-DEV-03 : limitation désormais signalée dans la consultation de la racine d'Analyse. S-32 : non reproduite pendant la suite complète de V5-DEV-03 (une exécution) ; non levée.

## 10. Réconciliation V5-CONS-02 (20 décembre 2026)

Rapport : [`v5-cons-02-reconciliation-reserves-preparation-reception.md`](v5-cons-02-reconciliation-reserves-preparation-reception.md). Les lignes ci-dessus restent l'historique. État opérationnel avant réception :

- **Avant réception, développeur :** réécrire l'aide (S-30) ; qualifier sur appareil, avec un jeu autorisé et sans écrire le patrimoine Domestique, Analyse chargé, indicateurs, hôte, montants et organisation (S-53, S-54, S-58).
- **Prochaine livraison, si le code change :** contrôles de migration S-43 ; S-32 ; Annexe A et NAV-01.
- **Réception ensuite :** S-01. Ne pas y transférer la découverte de ces manques.
- **Reportés :** S-11, S-41, S-44, S-46, S-51, S-55, E6, E7, E8, Windows.
- **Décisions déjà ouvertes, non requises pour cette réception :** S-20, S-34, S-47, Q5, Q6, X2.
- **Clôturables sur preuves existantes :** S-10, S-12, S-14, S-40, S-45, S-48, S-49, S-50, S-52, S-56, S-57. Clôtures documentaires appliquées par V5-CONS-03.

## 11. Consolidation V5-CONS-03 (20 décembre 2026)

Rapport : `v5-cons-03-consolidation-technique-documentaire.md`. Les lignes ci-dessus restent l’historique.

- **Levées ou corrigées dans le code, non installées :** S-30, S-31 (avertissement), S-32, S-42 ; S-43 pour les contrôles, hors lecture seule.
- **Reclassées, non implémentées :** R-11 présentation et pertinence des sauvegardes, amélioration différée ; R-12 structure initiale et exemples, amélioration à examiner. Ni l’une ni l’autre n’est sans objet.
- **Toujours avant réception, après installation :** relecture de l’aide sur l’appareil ; qualification développeur d’Analyse chargé (S-53, S-54, S-58), sans écrire le patrimoine Domestique.
- **Inchangés :** reports S-11, S-41, S-44, S-46, S-51, S-55, E6, E7, E8 ; décisions S-20 sans X3, S-34, S-47, Q5, Q6, X2.

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| R-11 | Présentation de la dernière sauvegarde, et pertinence d’une suggestion lorsque l’écart avec le patrimoine devient significatif | V5-CONS-02, reclassée par V5-CONS-03 | Amélioration fonctionnelle différée. Aucun mécanisme de rappel de sauvegarde. Non implémentée | L’utilisateur ne voit pas clairement la dernière sauvegarde ni un écart devenu significatif | Non |
| R-12 | Structure initiale : moins d’emplacements proposés, biens plus représentatifs, contenants et enfants, découverte de la création rapide et du triple clic | V5-CONS-02, reclassée par V5-CONS-03 | **Traitée** par V5-CONS-11 : arbres pédagogiques distincts, éléments simples, non confirmés. Installée en 14238 après réinitialisation autorisée ; arbres Domestique observés. Réception en attente | L’utilisateur d’un profil vierge voit les trois niveaux ; un inventaire déjà constitué reste inchangé | Non |

## 12. Continuité chromatique V5-CONS-04 (20 décembre 2026)

Rapport : `v5-cons-04-continuite-chromatique-demarrage.md`. Mandat reçu sous le titre CONS-01 ; identifiant de registre V5-CONS-04 (CONS-01 à CONS-03 déjà attribués).

- Splash, logo et chargement suivent l’harmonie du dernier profil actif, dans le code. Non compilé, non installé, non observé sur l’appareil.
- Limites Android maintenues : icône de lanceur non dynamique ; premier splash avant persistance du thème ; `setSplashScreenTheme` n’agit qu’au lancement suivant.
- Qualification physique du démarrage à joindre à la prochaine livraison cumulative. La qualification d’Analyse préparée par V5-CONS-03 reste distincte.

## 13. Identité ScoopInventoryBox V5-CONS-05 (20 décembre 2026)

Rapport : `v5-cons-05-identite-scoopinventorybox.md`. Mandat reçu sans numéro CONS ; identifiant de registre V5-CONS-05.

- Cadres imbriqués remplacés par le cube isométrique et le viseur. Animation de chargement dans le code. Non compilé, non installé, non observé sur l’appareil.
- Splash natif : pose finale seulement. Continuité native → Flutter : chromatique, pas la trajectoire.
- Qualification physique de l’identité et de l’animation à joindre à la prochaine livraison cumulative.

## 14. Continuité visuelle du démarrage V5-CONS-06 (20 décembre 2026)

Rapport : `v5-cons-06-continuite-visuelle-demarrage.md`.

- Le splash natif n’affiche plus la pose finale. Flutter porte la première apparition de ScoopInventoryBox.
- Installé en `versionCode` 14224. Cold start observé sur le Motorola : fond d’harmonie sans logo, puis chargement Flutter.
- Limite Android maintenue : le splash système ne peut pas jouer l’animation ; l’icône transparente évite le repli sur le lanceur. Disposition de démarrage ensuite remplacée par V5-CONS-07.

## 15. Simplification du démarrage V5-CONS-07 (20 décembre 2026)

Rapport : `v5-cons-07-simplification-demarrage.md`.

- Animation de démarrage abandonnée. Pose finale dès le splash natif ; chargement Flutter aligné.
- Trajectoire cartésienne et mouvement conservés en documentation seulement.
- Installé en `versionCode` 14230. Cold start observé sur le Motorola : logo centré dès le splash, sans animation.
- Réserve OEM : le masque du splash Android 12+ arrondit légèrement les coins du viseur par rapport au rendu Flutter. Disposition de proportions ensuite actualisée par V5-CONS-08.

## 16. Harmonisation des proportions V5-CONS-08 (20 décembre 2026)

Rapport : `v5-cons-08-harmonisation-proportions-rendu-natif.md`.

- Marge de démarrage 29,2 % ; raster splash 288 px ; fenêtre Activity conserve le logo ; lanceur moins occupant.
- Installé en `versionCode` 14234. Cold start 14234 non observé : appareil en veille, premier plan Inventory non rétabli.
- Observation intermédiaire 14231 : splash et Flutter même taille et centre, coins du viseur intacts.

## 17. Présentation matricielle des harmonies V5-CONS-09 (20 décembre 2026)

Rapport : `v5-cons-09-presentation-matricielle-harmonies.md`.

- Page Apparence : grille de cases carrées, colonnes adaptées, sélection inchangée dans ses effets.
- Installé en `versionCode` 14235. `firstInstallTime` conservé. Grille non observée sur l’appareil.

## 18. Correction graphique des cases V5-CONS-09-C1 (20 décembre 2026)

Rapport : `v5-cons-09-c1-correction-graphique-harmonies.md`.

- Fond dominant, trois cercles de surfaces, nom `onDominant`, quatre colonnes sur l’appareil de référence.
- Installé en `versionCode` 14236. Grille observée sur le Motorola. Réception utilisateur en attente.

## 19. Gestion assistée des sauvegardes V5-CONS-10 (20 décembre 2026)

Rapport : `v5-cons-10-gestion-assistee-sauvegardes.md`.

- État de protection, dossier dédié et sauvegarde multi-profils implémentés. Format 2 / données 11 inchangés.
- APK debug compilé, non installé. Appareil toujours en 14236. Observation et réception en attente.

## 20. Structures initiales pédagogiques V5-CONS-11 (20 décembre 2026)

Rapport : `v5-cons-11-structures-initiales-pedagogiques.md`.

- Référentiels initiaux remplacés pour les profils vierges seulement. R-12 traitée, installée en 14238 après réinitialisation autorisée ; arbres Domestique observés.
- Inventaires déjà constitués : pas de réécriture, pas de recréation. Réception en attente.

## 21. Configuration assistée des rappels et ergonomie tactile V5-CONS-12 (20 décembre 2026)

Rapport : `v5-cons-12-rappels-ergonomie-tactile.md`.

- Aperçu représentatif, conséquences et interventions des capacités de notification. Diagnostic, réglages Android et essais conservés. Contrats temporels inchangés.
- Rangée principale 48 dp ; surfaces des caractéristiques élargies ; sous-ligne 34 dp inchangée.
- Installé en `versionCode` 14239. Aperçu, groupes et hauteur de rangée observés sur le Motorola. Valeurs financières, cœurs et intervalles de rappel absents des données actuelles, non exercés. Réception en attente.

## 22. Qualification physique V5-CONS-13 (20 décembre 2026)

Rapport : `v5-cons-13-qualification-physique-patrimoine-isole.md`. Mandat reçu sous le titre V5-CONS-04, déjà attribué à la continuité chromatique.

- Appareil déjà en 14239 ; aucune réinstallation. Analyse chargé, documents, aide et isolation observés sur un profil Entreprise temporaire, ensuite retiré.
- Domestique pédagogique conservé. Seuls les `updated_at` des racines ont changé à l’ouverture des espaces.
- Réserves maintenues : annonces de conséquences, phrase d’aide sur Services, arrondi compact, correction manuelle, refus de déplacement non vu, délivrance des rappels. Réception non acquise.

## 7. Réserves ouvertes par V5-DEV-03 (étape E3)

Détail : [rapport V5-DEV-03](v5-dev-03-integration-structurelle-analyse.md) §10 et §12.

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-52 | Compactage : règle commune ARB-16 appliquée (un nœud à contenu visible reste seul), alors que l'exemple de V5-REF-06-C1 §3.2 compacte « Atelier › Armoire » malgré ses enfants. Racine nommée « Inventaire » (nom stocké) et non « Analyse » comme dans l'exemple | V5-DEV-03 §10 (D1, D3) | **Levée** (V5-CONS-03, sur preuves V5-CONS-02) : l'implémentation suit ARB-16 et l'identité commune des racines ; l'exemple est illustratif. Le propriétaire peut le signaler en réception | Présentation différente de l'exemple seulement | Non |
| S-53 | Valeur de zone B en devise étrangère ou à plusieurs marqueurs réduite dans la colonne commune (`1 200 USD+…`) | V5-DEV-03 §9.3 | **Observée** (V5-CONS-13) : « 12 850 EUR », « 12 970 EUR+… », « 5 USD » pour 5,25 ; montant exact en consultation | Arrondi compact à juger en réception | Non. À juger à la réception sur l'appareil |
| S-54 | Rendu d'Analyse observé seulement en environnement de test (polices réelles) ; aucune observation sur le Motorola de référence | V5-DEV-03 §9.3 et §9.4 | **Observée pour la qualification développeur** (V5-CONS-13) : Analyse chargé, consultations, fiches et montants sur profil temporaire. Réception utilisateur encore requise | Écarts de présentation consignés dans le rapport | Non |

## 8. Réserves ouvertes par V5-DEV-04 (étape E4)

Détail : [V5-DEV-04](v5-dev-04-parcours-acquisition-patrimoine-documentaire.md) §12.

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-55 | Quarantaine des fichiers promus orphelins (`documents_quarantine/`, V5-REF-07 §6, prévue en E4 par §14) non réalisée : le mandat V5-DEV-04 ne la demandait pas | V5-DEV-04 §12 ; V5-REF-07 §6, §13 et §14 | Comportement V4 conservé : un fichier promu dont la validation ou l'effacement n'aboutit pas reste dans `documents/`, sans référence ni signal | Encombrement possible, aucune perte | Non. Sur mandat |
| S-56 | La commande « Analyse » du balayage des biens n'indique pas si le bien appartient déjà à Analyse | V5-DEV-04 §12 | **Levée** ([V5-DEV-05](v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md)) : la sous-ligne de Biens montre l'indicateur d'acquisition, distinct de l'indicateur documentaire, y compris pour une saisie sans document | L'appartenance est perceptible dans Biens | Non |
| S-57 | La toute première lecture d'Analyse d'un profil crée la racine permanente d'Analyse (comportement d'E3) : l'ouverture par le balayage peut donc écrire ce seul nœud structurel, une fois | V5-DEV-04 §12 | **Levée** ([V5-DEV-05](v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md)) : `loadAnalysisView` n'écrit plus ; l'espace assure sa racine à son premier affichage | La consultation par balayage n'écrit pas | Non |

## 9. Réserves ouvertes par V5-DEV-05 (étape E5)

Détail : [V5-DEV-05](v5-dev-05-organisation-structurelle-analyse-patrimoine-immateriel.md) §10.

| N° | Objet | Provenance | État | Conséquence | Bloquant |
|---|---|---|---|---|---|
| S-58 | Organisation d'Analyse, indicateur d'acquisition, terminaison et suppression observés seulement en environnement de test | V5-DEV-05 §6 et §10 | **Partiellement observée** (V5-CONS-13) : création, indicateur, hôte, terminaison et retrait sur profil temporaire. Suppression définitive non exécutée. Annonces de conséquences incomplètes | Corrections d’annonce à consolider avant réception | Non |

