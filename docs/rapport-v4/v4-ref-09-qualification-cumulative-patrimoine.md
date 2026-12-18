# V4-REF-09 — Qualification cumulative du patrimoine fonctionnel, structurel, graphique et ergonomique

**Mandat :** V4-REF-09 (qualification exclusivement) · **Cycle :** Inventory 4.1 · **Date :** 17 décembre 2026  
**Livrables :** [matrice](_v4-ref-09/matrice-qualification.md) · [registre des divergences](_v4-ref-09/registre-divergences.md) · [préparation de V4-REF-10](_v4-ref-09/synthese-preparation-v4-ref-10.md) · [inspections détaillées A–E](_v4-ref-09/inspections/) · [analyse statique](_v4-ref-09/flutter-analyze.txt) · [synthèse des tests](_v4-ref-09/flutter-test-synthese.txt)

**Résultat en une phrase :** les 123 identifiants normatifs ont été examinés dans le code. 87 sont conformes à ce niveau, 25 partiellement, et 3 restent non qualifiés. Aucune régression n’est démontrée. On relève quatre divergences majeures confirmées par lecture, une majeure potentielle non qualifiée et un arbitrage majeur. **Aucune qualification physique n’a pu être faite**, faute d’appareil connecté.

---

## 1. État initial

| Élément | Constat | Moyen |
|---|---|---|
| Version | `2.0.0+6196` (`pubspec.yaml:4`) | Lecture |
| Git | HEAD `5379791`. `lib/`, `android/`, `test/` et `pubspec.yaml` sans modification locale et identiques à `c01d7b1`. Documentation et règles de V4-REF-05 à V4-REF-08 **non commitées** (dont le référentiel fonctionnel, `INDEX.md`, `inventory-project.mdc`), ainsi que des fichiers de travail `tool/_ref06*` | `git status`, `git log` |
| Schéma | 25 (`inventory_database.dart:585`) | Lecture |
| Sauvegarde | Format 2 (minimum 1), données 10 (minimum 1), plafond 512 Mio (`backup_contract.dart`) | Lecture |
| Appareil | **Aucun appareil** : `adb devices -l` vide à deux reprises, aucun service mDNS. `versionCode` installé inconnu | `adb` du SDK |
| Sources ↔ appareil | **Non établie.** Dernière installation connue d’après l’historique : série `14xxx` (14199). La correspondance avec `+6196` n’est pas vérifiable | — |
| Références | Référentiel fonctionnel permanent (123 identifiants, section 21, annexe A) ; contrat Actions et rappels (clauses non remplacées) ; `INDEX.md` | Lecture |
| Évolutions restant à réaliser | ARB-05/ARB-16 (compactage hors Actions), ARB-06/ACH-02 (RET-18), FIC-04/FIC-05 (activation par la fiche) | Annexe A, confirmée par le code |
| Arbitrages ouverts | OUV-01, 02, 04, 05, 06, 08, 09 ; Q5, Q6 ; X2, X3 | Section 21 |
| Prise en compte des instructions | Règles permanentes appliquées. Ce constat porte sur ce mandat seulement ; il n’établit pas leur application dans les mandats antérieurs | — |

## 2. Références et périmètre

- **Périmètre :** les 123 identifiants des sections 1 à 20 et C1. Les dispositions remplacées (RET-01 à RET-19) servent de filtre, et ne sont jamais traitées comme des exigences.
- **Hors périmètre :** les orientations prospectives (environnement distribué, V5, guidage) et toute correction.

## 3. Méthode

1. **Inspection de code par lot.** Cinq lots ont été examinés en parallèle, disposition par disposition : A structure, B interactions, C métier, D rappels, E graphique, icônes et données. Chaque disposition cite le fichier, la ligne et les appelants.
2. **Revérification directe** des constats déterminants par l’auteur du rapport :
   - ✓ de valorisation (`inventory_tree_screen.dart:2536-2556`) ;
   - `toBuyIconOnly` (`:2208-2209`) ;
   - compactage privé (`actions_tree_screen.dart:905-983`) ;
   - chaîne de la notification (`main_navigation_screen.dart:314-420`, `actions_tree_screen.dart:323-350`) ;
   - absence d’émission dans `_syncObjectiveActions` (`inventory_engine.dart:2323-2374`), comparée à `deleteAction` (`:2241-2255`) ;
   - condition de la fiche Action (`action_creation_screen.dart:622`) ;
   - prémisses de la trampoline (`build.gradle.kts`, `ReminderActionReceiver.kt:37`, `ReminderAlarmController.kt:451, 578`).

   L’historique a été consulté par `git log -S` pour statuer sur la qualification de régression.
3. **Qualification technique** : `flutter analyze` et `flutter test`, sans modification des tests. Elle complète l’inspection sans s’y substituer.
4. **Classification** selon la grille du mandat (§3.12). Les divergences antérieures (X1, X2, X3, X12, X13, Q5, Q6, OUV-09, annexe A) ont été réexaminées individuellement (§3.13).

## 4. Correspondance sources / appareil

**Non établie.** L’appareil de référence n’était pas connecté. Aucune compilation ni installation n’a eu lieu, car elles n’étaient pas indispensables sans appareil. Toutes les conclusions portent sur le commit `5379791`. Le comportement de la version installée, quelle qu’elle soit, n’est pas qualifié.

## 5. Couverture normative

| Mesure | Valeur |
|---|---|
| Identifiants examinés dans le code | **123 / 123** |
| Dispositions détaillées (lots A à E) | Environ 370 |
| Identifiants avec un test existant exécuté, parmi les conformes | 48 / 87 |
| Identifiants observés physiquement | **0 / 123** |

## 6. Résultats par domaine

Dénominateur : 123 identifiants.

| Domaine | Ident. | Conforme (I) | Partiel | EA | CD | NQ |
|---|---:|---:|---:|---:|---:|---:|
| IDN | 4 | 1 | 2 | 0 | 0 | 1 |
| DON | 6 | 5 | 1 | 0 | 0 | 0 |
| ARB | 19 | 14 | 0 | 4 | 0 | 1 |
| TAC | 15 | 7 | 8 | 0 | 0 | 0 |
| BIE, STO, ACH, ACT | 22 | 16 | 5 | 1 | 0 | 0 |
| REL | 5 | 4 | 1 | 0 | 0 | 0 |
| FIC | 5 | 3 | 0 | 2 | 0 | 0 |
| OBJ | 3 | 3 | 0 | 0 | 0 | 0 |
| RAP | 12 | 5 | 6 | 0 | 0 | 1 |
| REC, ICO, LIN, MED | 12 | 11 | 0 | 0 | 1 | 0 |
| CHR, NAV, SAU, PAR, DEM | 14 | 12 | 2 | 0 | 0 | 0 |
| INV, MSG | 6 | 6 | 0 | 0 | 0 | 0 |
| **Total** | **123** | **87** | **25** | **7** | **1** | **3** |

Observations par domaine :
- **TAC** concentre les écarts d’interaction. RAP concentre les écarts de chaîne avec Android.
- **ICO, LIN, CHR, SAU et INV** sont conformes à l’inspection. Leur rendu et leurs effets réels ne sont pas observés.

## 7. Résultats par espace

| Espace | Constat principal | Divergences |
|---|---|---|
| Biens | Métier conforme ; ✓ de valorisation inerte ; compactage absent (EA) ; objectifs non réalignés côté Android | D09-15, D09-01, D09-04 à D09-06, D09-21 |
| Stock | Conforme, hors ✓ de valorisation et compactage | D09-15, D09-01 |
| À acheter | Icon-only (EA) ; compactage absent (EA) ; acquisitions partielles successives vers Biens bloquées (arbitrage) | D09-02, D09-01, D09-23 |
| Actions | Compactage et révélation conformes. Brouillon non protégé, champ parallèle, notification qui n’ouvre pas la fiche, activation impossible depuis la fiche | D09-07, D09-10 à D09-14, D09-03, D09-20, D09-22 |

## 8. Mécanismes partagés

- **Socle `lib/app/tree/` :** géométrie, hiérarchie, ancrage Y, centrage, politique gestuelle, panneau de balayage, surfaces et indicateur. Ils sont effectivement partagés par les deux écrans, et conformes à l’inspection.
- **Écarts de convergence :**
  - compactage privé à Actions (EA) ;
  - champ de saisie, synchronisation du brouillon, détecteur de tap et accrochage du balayage dupliqués dans l’hôte Actions (groupe D) ;
  - réconciliation des rappels non systématique dans le moteur (groupe B).

## 9. Observations physiques

**Aucune.** Conditions nécessaires pour les réaliser :
- appareil connecté et visible par `adb devices -l` ;
- relevé du `versionCode` ;
- si différent de `6196`, installation cumulative `install -r` autorisée ;
- Inventory au premier plan (`ensure`).

Observations prioritaires : D09-08 (logcat), D09-15, D09-16, D09-04, réserves P de la matrice.

## 10. Acquis conformes (niveau inspection)

87 identifiants. Principaux ensembles :
- modèle de données et invariants ;
- grammaire arborescente partagée (ARB-01 à 04, 07 à 15, 17) ;
- triple clic, balayage et retrait dans Biens, Stock et À acheter ;
- valorisation (cycles), Stock, abandon, recherche ;
- objectifs et précisions ;
- politique de rappel : décision G, roulette 1..90, report en minutes, réconciliation au démarrage, à la restauration et au boot, alarme exacte avec repli ;
- iconographie et linguistique ;
- 21 harmonies et continuité de démarrage ;
- sauvegarde et restauration ;
- application locale, sans réseau.

## 11. Divergences confirmées et infirmées

- **Confirmées :** 33 divergences, D09-01 à D09-33, dont :
  - 3 évolutions approuvées ;
  - 22 défauts produit, parmi lesquels une hypothèse (D09-16) et une divergence non qualifiée (D09-08) ;
  - 1 arbitrage majeur (D09-23) ;
  - 7 contradictions documentaires (D09-19 et D09-26 à D09-31) ;
  - 2 défauts de test.
- **Réserves :** 6 (R-01 à R-06).
- **Infirmées ou levées :**
  - X1 : norme = code ;
  - la mention de dette du contrat Actions est périmée (D09-30) ;
  - aucune régression sur la cloche (décision G appliquée, RET-07 respecté).

## 12. Régressions démontrées

**Aucune.** Aucune divergence ne s’accompagne d’un état antérieur conforme établi. D09-07 contredit les rapports V4-RAP-04-C2 et C4, mais le code ne montre pas de mise en œuvre antérieure conforme : `_navigateToBellEntry` est utilisé depuis `069d6f1`. Ce constat n’établit pas l’**absence** de régression : les comportements non observés physiquement restent non qualifiés.

## 13. Évolutions restant à réaliser

D09-01 (ARB-05, ARB-16), D09-02 (ARB-06, ARB-18, ACH-02) et D09-03 (FIC-04, FIC-05, RAP-06 « pas la seule porte », IDN-04).

## 14. Causes et interdépendances

Trois causes communes sont démontrées par lecture :

1. **Groupe B.** Des écritures de rappel contournent les API de planification. Concerne D09-04 à D09-06.
2. **Groupe C.** La notification réutilise la localisation dans l’arbre au lieu d’ouvrir la fiche. Concerne D09-07 ; D09-08 en est voisine, mais reste une hypothèse.
3. **Groupe D.** L’hôte Actions est partiellement intégré à la session commune. Concerne D09-10 à D09-14.

Les interdépendances sont détaillées dans le registre et dans la préparation, §3.

## 15. Arbitrages ouverts

- **Inchangés :** OUV-01, 02, 04, 05, 06, 08, 09 ; Q5, Q6 ; X2.
- **Nouveaux points à arbitrer :**
  - D09-19 (valorisation et brouillon) ;
  - D09-23 (conséquence d’OUV-09) ;
  - D09-26, D09-28 et D09-29 (textes en tension) ;
  - D09-31 (convention `versionCode`).

**Aucun n’a été tranché.**

## 16. Limites

- **Physique :** aucune observation, faute d’appareil. Aucun rendu visuel, aucune temporisation tactile, aucune notification réelle et aucune harmonie n’a été vue.
- **Inspection :** ARB-19 (corps de `inventory_inline_sheet.dart`) n’a pas été relu. ACH-03 g, ACT-01 c, BIE-05 d et FIC-03 c ne sont pas qualifiés. Les conflits d’armement C2, C3 et C9 ne sont pas observés.
- **Tests :** 248 réussis, 4 ignorés, 3 échecs. Les échecs sont des tests périmés (D09-32), et non des défauts du produit. La suite ne couvre pas la planification Android des cas du groupe B.
- **Incident d’exécution :** `flutter test` a réécrit l’annexe historique `docs/rapport-v4/_v4-09-c2/sondage-interpretation.tsv`. Le fichier a été restauré à l’identique par `git checkout`. Les annexes C7 à C10 ont été réécrites sans changement de contenu (D09-33).
- **Documentation non commitée :** les références sur lesquelles repose la qualification (V4-REF-05 à 08) ne sont pas versionnées. Une perte du répertoire de travail les ferait disparaître.

## 17. Préparation de V4-REF-10

Voir la [synthèse](_v4-ref-09/synthese-preparation-v4-ref-10.md). Ordre proposé :
0. qualification physique ;
1. groupe B (planification) ;
2. groupe C (notification) ;
3. session commune (✓ de valorisation, puis hôte Actions) ;
4. évolutions approuvées (icon-only, puis compactage, puis activation par la fiche) ;
5. corrections mineures ;
6. actualisation normative ;
7. dette de tests, éventuellement en tête.

Le tout est subordonné aux décisions préalables listées dans la synthèse, §1. **Ce n’est pas une autorisation.**

## 18. Actualisations documentaires

- **Réalisées :** la ligne V4-REF-09 dans `docs/INDEX.md` et un renvoi au registre dans l’annexe A du référentiel. Aucune exigence n’a été modifiée.
- **Nécessaires après décision :** D09-26 à D09-31.

## 19. Verdicts

| Axe | Verdict |
|---|---|
| Couverture normative | **Complète au niveau inspection** (123/123). Nulle au niveau physique |
| Conformité fonctionnelle | **Partiellement satisfaite** : 87/123 conformes (I), 25 partiels, 7 EA, 1 CD, 3 NQ |
| Cohérence structurelle | **Satisfaite pour le socle**, avec un écart approuvé (compactage, icon-only) |
| Cohérence interactionnelle | **Partiellement satisfaite** : Biens, Stock et À acheter cohérents ; Actions divergent (groupe D) ; ✓ de valorisation inerte |
| Cohérence graphique et ergonomique | **Conforme à l’inspection ; non qualifiée visuellement** |
| Convergence des quatre espaces | **Partielle** : socle partagé ; hôte Actions et compactage non convergés |
| Actions et objectifs | **Partiellement satisfaite** : métier conforme ; brouillon, fiche avec Biens vide, atomicité |
| Rappels et notifications | **Non satisfaite pour la notification** (D09-07, majeure ; D09-08 NQ) et **partielle pour la planification** (groupe B). Politique et cloche conformes |
| Iconographie et linguistique | **Conforme à l’inspection** ; 1 contradiction documentaire |
| Intégrité informationnelle | **Satisfaite pour SQLite et la sauvegarde ; partielle pour l’état Android** (D09-04) |
| Qualification physique | **Bloquée** (aucun appareil) |
| Préservation cumulative | **Aucune régression démontrée** ; absence de régression **non établie** au niveau physique |
| Préparation de la restauration | **Prête pour arbitrage** : causes regroupées, ordre justifié, décisions préalables identifiées |

**Verdict global :** l’objectif de qualification est **partiellement satisfait**. La qualification par inspection est complète et documentée. La qualification physique est bloquée par l’absence d’appareil. Le mandat s’arrête ici ; V4-REF-10 n’est pas engagé.
