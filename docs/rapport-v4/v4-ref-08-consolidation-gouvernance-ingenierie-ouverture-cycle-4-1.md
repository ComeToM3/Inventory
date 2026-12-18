# V4-REF-08 — Consolidation de la gouvernance d’ingénierie et ouverture du cycle Inventory 4.1

**Date :** 17 décembre 2026  
**Identifiant :** `v4-ref-08`  
**Nature :** exclusivement documentaire et organisationnelle. Aucune modification applicative ; aucun test ajouté, lancé ou modifié ; aucune compilation ni installation ; aucune modification de données utilisateur ; version inchangée (`2.0.0+6196`) ; aucun commit ni push.  
**Livrables :**
- [`.cursor/rules/inventory-engineering.mdc`](../../.cursor/rules/inventory-engineering.mdc) — référentiel universel, correction formelle.
- [`.cursor/rules/inventory-project.mdc`](../../.cursor/rules/inventory-project.mdc) — **nouveau**, règles propres à Inventory.
- [`docs/INDEX.md`](../INDEX.md) — ingénierie à trois niveaux, §5.2 intégré, §6 cycle 4.1 et préparation de V4-REF-09, §7 correspondance des anciennes sections.
- Renvois actualisés : [`docs/dev-adb.md`](../dev-adb.md), [`docs/testing.md`](../testing.md), [`Inventory-Referentiel-Fonctionnel-Permanent.md`](../inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md) (tableau des responsabilités, `IDN-03`).

---

## 1. Organisation antérieure des instructions

Un seul fichier d’instructions Cursor existe : `.cursor/rules/inventory-engineering.mdc`. Aucun `AGENTS.md`, `CLAUDE.md` ni `.cursorrules`.

Deux états de ce fichier coexistaient :

| État | Contenu | Problème |
|---|---|---|
| Version versionnée (`HEAD`, 262 lignes) | Principes universels **mêlés** à des règles Inventory : §4.1 socle arborescent, §7.1 nommage des rapports, §7.2 chantiers parallèles et niveaux de preuve, §7.3 discipline Android, §14 références produit, « Continuité fonctionnelle et réutilisation effective » | Référentiel non réutilisable hors d’Inventory |
| Arbre de travail (non versionné, 592 lignes) | Référentiel universel en 20 sections, indépendant du produit | Deux blocs de métadonnées successifs ; **toutes les règles Inventory avaient disparu des instructions appliquées** |

Les obligations spécifiques n’étaient donc plus portées que par des procédures non chargées automatiquement (`dev-adb.md`, `testing.md`), par les Principes UX et par `docs/INDEX.md` §5.2 (obligations préparées par V4-REF-07). Plusieurs documents actifs renvoyaient à des numéros de sections inexistants dans la version courante (« référentiel §7.3 », « engineering §4.1 », « référentiel permanent §8 »).

## 2. Références examinées

- `.cursor/rules/inventory-engineering.mdc`, intégralement, dans ses deux états (`git show HEAD:` et arbre de travail).
- `docs/dev-adb.md` (intégral), `docs/testing.md`, `docs/INDEX.md` (intégral), `docs/INDEX-ARCHIVES.md`.
- Référentiel fonctionnel permanent : en-tête, responsabilités, modalités d’actualisation, section 21, Annexe A.
- Principes UX (titres de sections), rapports V4-REF-04 (commits) et V4-REF-07.
- Recherche des renvois vers les règles d’ingénierie dans `docs/` et `tool/`.

Non examinés : le code applicatif, hormis une recherche ponctuelle confirmant la présence de `toBuyIconOnly`, et l’intégralité des rapports historiques.

## 3. Insuffisances et redondances identifiées

| Constat | Nature | Traitement |
|---|---|---|
| Double bloc de métadonnées dans `inventory-engineering.mdc` : le second était lu comme du texte | Anomalie formelle démontrée | Un seul bloc conservé (description la plus récente, `alwaysApply: true`) |
| Garanties Inventory absentes des instructions appliquées | Perte de garanties (cf. §1) | Rétablies dans `inventory-project.mdc` |
| §16 universel : « Consolider les instructions redondantes… » et « Ne pas transformer chaque difficulté particulière en règle universelle » répètent §20 (« Privilégier la consolidation… », « Ne pas intégrer… des particularités temporaires… ») et §11 | Redondance démontrée | Les deux puces de §16 sont retirées ; la substance demeure en §20 et §11 |
| Renvois à des numéros de sections périmés dans des documents actifs | Incohérence de références | Actualisés (cf. §5) ; table de correspondance par sujet pour l’historique (`INDEX.md` §7) |
| Obligations V4-REF-07 (§5.2) non intégrées | Préparation en attente | Intégrées (`inventory-project.mdc` §1, §7 à §9) |

Aucune autre redondance n’a été jugée démontrée. Les recoupements entre sections du référentiel universel relèvent de contextes distincts : sobriété, diagnostic, hygiène. Ils ont été conservés.

## 4. Responsabilités retenues et justifications

| Niveau | Support | Responsabilité | Application |
|---|---|---|---|
| 1. Référentiel universel | `inventory-engineering.mdc` | Principes de jugement, de conception, d’ingénierie, d’évolution et de qualification, indépendants du produit | `alwaysApply: true` |
| 2. Règles Inventory | `inventory-project.mdc` | Obligations opérationnelles propres au produit, qui orientent vers les références sans recopier la norme fonctionnelle | `alwaysApply: true` |
| 3. Procédures spécialisées | `docs/dev-adb.md`, `docs/testing.md`, `tool/adb_inventory.py` | Modalités d’exécution (ADB, installation, `versionCode`, tests) | Référencées par le niveau 2 |

**Justifications :**
- Un seul fichier ajouté, conformément à la consigne de ne pas multiplier les fichiers. Le nom du fichier universel est conservé pour préserver les liens existants.
- Le niveau 2 est toujours appliqué : une disposition déplacée hors du référentiel universel reste ainsi effectivement applicable sans dépendre d’une consultation volontaire.
- Les interdits Android essentiels sont rappelés au niveau 2. `dev-adb.md` n’étant pas chargé automatiquement, les supprimer des instructions aurait affaibli la garantie.
- Aucune procédure de sauvegarde distincte n’existe ; les garanties de sauvegarde sont normatives (`SAU-*`) et rappelées au niveau 2 (§5).

## 5. Modifications documentaires réalisées

| Fichier | Modification |
|---|---|
| `inventory-engineering.mdc` | Métadonnées dédoublonnées ; deux puces redondantes de §16 retirées. Aucune autre modification de substance |
| `inventory-project.mdc` | Créé : 11 sections (références, préservation cumulative, socle arborescent, continuité et réutilisation, données et chantiers parallèles, Android, niveaux de preuve, rapports, actualisation, arbitrage et arrêt, cycle courant) |
| `docs/INDEX.md` | En-tête ; table « Quel document consulter ? » ; catégorie Ingénierie ; §4.3 à trois niveaux ; §5.2 marqué intégré ; §6 cycle 4.1 et préparation de V4-REF-09 ; §7 correspondance des anciennes sections |
| `docs/dev-adb.md` | Deux renvois « référentiel §7.3 » remplacés par `inventory-project.mdc` §6 |
| `docs/testing.md` | Renvoi « référentiel permanent §8 » remplacé par universel §12 et `inventory-project.mdc` §7 |
| Référentiel fonctionnel | Ligne « Règles d’ingénierie spécifiques » du tableau des responsabilités ; justification de `IDN-03` (« engineering §4.1 » remplacé par `inventory-project.mdc` §3) |

Documents non modifiés, par choix : `invetory-v4.md` (partiellement obsolète, cite « §7.3 » et « §4.1 ») et tous les rapports historiques. La table `INDEX.md` §7 résout leurs renvois sans réécriture rétroactive.

## 6. Dispositions conservées, déplacées ou consolidées

| Disposition (version `HEAD`) | Sort | Emplacement courant |
|---|---|---|
| Principes généraux (§1 à §6, §8 à §13 de `HEAD`) | Conservés et enrichis par le référentiel universel de l’arbre de travail | Universel §1 à §19 |
| §4.1 Arborescence, socle commun | Déplacé, enrichi (compactage des chemins, vérification des quatre espaces) | Projet §3 |
| §7 Organisation documentaire | Conservé | Universel §14, §16 ; projet §9 |
| §7.1 Nommage des rapports | Déplacé à l’identique | Projet §8 |
| §7.2 Chantiers parallèles, contradictions, preuves, transitoires | Déplacé ; niveaux de preuve alignés sur le mandat | Projet §5, §7 ; universel §3.6 |
| §7.3 Discipline Android et sobriété | Déplacé intégralement (vérification élément par élément, cf. §9) | Projet §6 ; détail `dev-adb.md` |
| §14 Application et références produit | Consolidé | Universel §20 ; projet §1 |
| Continuité fonctionnelle et réutilisation effective | Déplacé | Projet §4 ; universel §4, §7 |
| Commits par domaine (V4-REF-04, pratique non inscrite dans les règles) | Consolidé comme organisation de référence | Projet §5 |
| Obligations V4-REF-07 (`INDEX.md` §5.2) | Intégrées | Projet §1, §7 à §9 |

Aucune disposition n’a été retirée.

## 7. Continuité des garanties antérieures

- **Appareil physique :**
  - Inventory seule application autorisée ; package exclusif ; interdiction des applications étrangères et du `force-stop` étranger ;
  - résolution de l’appareil ; focus vérifié avant chaque injection, annulation et requalification ; arrêt si le périmètre n’est pas garanti ;
  - interdiction de `HOME` ; `BACK` encadré ; `ensure` plutôt que `restart`, `am start -W` plutôt que `monkey` ; état d’interface vérifié ; garde-fou non absolu ;
  - sobriété des preuves ; aucune vidéo sans autorisation.

  Ces garanties sont toutes présentes au projet §6. `flutter install` reste interdit (déjà dans `dev-adb.md`, désormais rappelé).
- **Données utilisateur :** `install -r` cumulatif ; ni désinstallation, ni réinitialisation, ni suppression, ni transformation sans autorisation (projet §5, cohérent avec universel §10).
- **Versions, schéma, sauvegarde :** inchangés hors mandat ; convention `versionCode` dans `dev-adb.md` (projet §5).
- **Socle arborescent, grammaire des interactions, mécanismes partagés, réutilisation, stabilité ergonomique :** projet §3 et §4, renvoyant aux Principes UX §2 bis, §2 ter et §3.

## 8. Obligations opérationnelles, qualification et rapports

- **Avant intervention :** passer par `INDEX.md`, le référentiel fonctionnel, le contrat spécialisé et le statut des références ; consulter les archives seulement en cas de besoin (projet §1).
- **Interdits documentaires :** pas de réintroduction d’une disposition `RET-*` ; pas de promotion d’une orientation prospective ; le code n’est pas une norme ; pas d’arbitrage ouvert tranché sans le propriétaire (projet §1).
- **Préservation cumulative :** étapes avant et après modification, conformes au mandat §3.4 (projet §2).
- **Niveaux de preuve :** les huit niveaux du mandat §3.5 (projet §7), articulés avec universel §12.2.
- **Rapports :** les 16 rubriques du mandat §3.6, avec nommage et proportionnalité (projet §8). Le tableau « Exigences documentaires pour les futurs rapports » du référentiel fonctionnel reste la déclinaison normative des rapports touchant la norme.
- **Actualisation :** cycle de vie V4-REF-07 rendu ordinaire (projet §9, `INDEX.md` §5).
- **Arbitrage et arrêt :** projet §10, avec renvoi à universel §2 et §19.

## 9. Vérifications effectuées et résultats

| Vérification | Méthode | Résultat |
|---|---|---|
| Validité formelle | Lecture de l’en-tête des deux fichiers `.mdc` | Un seul bloc YAML par fichier (`description`, `alwaysApply: true`). Comportement de chargement par Cursor **non observé** |
| Séparation des responsabilités | Relecture | Aucun chemin, package ni identifiant Inventory dans le référentiel universel ; aucune exigence fonctionnelle recopiée au niveau 2, seulement des identifiants et des renvois |
| Conservation des garanties | Comparaison élément par élément entre `HEAD` et les nouveaux fichiers | Trois éléments du §7.3 (garde-fou non absolu, `monkey`, état d’interface) étaient d’abord omis ; ils ont été rétablis. Aucun autre manque identifié |
| Accessibilité des procédures | Renvois du niveau 2 vers `dev-adb.md`, `testing.md` et `tool/adb_inventory.py` | Chemins existants |
| Cohérence des références | Recherche de `inventory-engineering`, `inventory-project` et des numéros de sections hors rapports | Renvois actifs corrigés ; renvois historiques couverts par `INDEX.md` §7 |
| Contradictions introduites | Relecture croisée entre projet, `INDEX.md` et référentiel fonctionnel | Aucune identifiée. Le niveau 2 n’introduit aucune décision produit et ne tranche aucun arbitrage |
| Exploitabilité | Parcours simulé : « intervenir sur le compactage dans Stock » | Le niveau 2 oriente vers `INDEX.md`, puis le référentiel (`ARB-05`, `ARB-16`, Annexe A), puis le socle (projet §3), la préservation (§2), la preuve (§7) et le rapport (§8), sans reconstruction de l’historique |

Ces vérifications sont des **inspections documentaires**. Aucune ne qualifie l’application.

## 10. Formalisation du cycle Inventory 4.1

Elle est établie dans `docs/INDEX.md` §6 et signalée au projet §11 :
- finalité ;
- périmètre : consolidation, convergence, cohérence, restauration, qualification, intégration des évolutions approuvées (`ARB-05`/`ARB-16` hors Actions, `ARB-06`, `FIC-04`) et pérennisation ;
- exclusions : aucune fonctionnalité nouvelle, arbitrages non tranchés par le cycle, V5 hors périmètre ; version, schéma et formats inchangés par l’ouverture ;
- distinction entre ouverture, livraisons de mandat, clôture proposée et réception par le propriétaire.

Les conditions de clôture sont proposées comme critères ; seule la réception du propriétaire clôt le cycle. Les identifiants historiques (`v4-*`) sont conservés ; le cycle 4.1 ne renumérote rien.

## 11. Conditions préparées pour V4-REF-09

Voir `docs/INDEX.md` §6.5 : normes à mobiliser, obligations (projet §2 à §9), niveaux de preuve (projet §7), divergences connues (Annexe A : `ARB-05` hors Actions, `ARB-06`, `FIC-04`, `Q5`, `OUV-09`, `X3`), évolutions à réaliser, arbitrages ouverts et réserves. V4-REF-09 n’est pas engagé.

## 12. Limites, réserves et arbitrages restants

- La prise en compte effective des deux fichiers `alwaysApply` par Cursor n’a pas été observée ; seule leur forme a été vérifiée.
- Le référentiel universel de l’arbre de travail reste **non versionné**, comme le nouveau fichier projet (aucun commit, conformément au mandat). Tant qu’ils ne sont pas versionnés, `HEAD` contient l’ancienne organisation mixte.
- L’Annexe A repose sur une lecture de code du 17 décembre 2026, sans test ni observation sur appareil postérieurs.
- Arbitrages ouverts inchangés : `OUV-01`, `OUV-02`, `OUV-04`, `OUV-05`, `OUV-06`, `OUV-08`, `OUV-09`, `Q5`, `Q6`, `X2`, `X3`.
- La pratique de commits de V4-REF-04 est consignée comme organisation de référence ; une convention plus formelle relèverait d’une décision du propriétaire.

## 13. Verdicts

| Dimension | Verdict |
|---|---|
| Préservation du référentiel universel | **Satisfait.** Substance intacte ; une anomalie formelle et une redondance démontrée corrigées ; indépendance vis-à-vis d’Inventory maintenue |
| Séparation des responsabilités | **Satisfait.** Trois niveaux explicites, un seul fichier ajouté |
| Conservation des garanties spécifiques | **Satisfait dans le périmètre comparé** (`HEAD` versus nouveaux fichiers, élément par élément) ; garanties appareil et données rétablies dans les instructions appliquées |
| Application de la gouvernance documentaire | **Satisfait.** Obligations V4-REF-07 intégrées (projet §1, §9) ; renvois actifs actualisés ; historique non réécrit |
| Préservation cumulative | **Satisfait.** Obligation permanente, étapes avant et après (projet §2) |
| Représentativité des exigences de qualification | **Satisfait.** Huit niveaux distincts ; tests présentés comme complémentaires (projet §7) |
| Transmission des connaissances | **Satisfait.** 16 rubriques proportionnées ; correspondance des anciennes sections |
| Validité et exploitabilité des instructions | **Favorable sous réserve.** Forme valide et parcours d’usage démontré ; chargement Cursor non observé |
| Sobriété et maintenabilité | **Satisfait.** Environ 145 lignes au niveau 2, sans recopie de la norme ; procédures inchangées |
| Ouverture du cycle Inventory 4.1 | **Ouvert, non réceptionné.** Finalité, périmètre, exclusions et clôture identifiés sans présumer de la réalisation |
| Préparation de V4-REF-09 | **Satisfait** pour les conditions documentaires ; aucune qualification applicative engagée |

Aucune conformité applicative ni absence de régression n’est déclarée. Le mandat s’arrête à cette livraison ; V4-REF-09 n’est pas engagé.
