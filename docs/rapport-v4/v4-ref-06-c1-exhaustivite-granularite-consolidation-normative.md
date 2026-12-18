# V4-REF-06-C1 — Exhaustivité documentaire, granularité fonctionnelle et consolidation normative du référentiel permanent

**Date :** 17 décembre 2026  
**Identifiant :** `v4-ref-06-c1` (mandat reçu : consolidation du référentiel permanent)  
**Nature :** documentaire et analytique — **aucune** modification applicative, test, compilation, installation ni commit  
**Référentiel actualisé :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`  
**Annexes :** `docs/rapport-v4/_v4-ref-06-c1/`  
**Sources de génération / merge :** `tool/_ref06c1_enrichments.md`, `tool/_gen_ref06c1_merge.py`, `tool/_ref06c1_reading_registry.py`

---

## 1. État initial du référentiel et insuffisances

Le livrable **V4-REF-06** (~90 entrées, ~1749 lignes) constituait déjà un catalogue opérable, mais présentait des insuffisances explicites :

| Insuffisance | Impact |
|---|---|
| Lecture V1/V2 non page-à-page (via consolidations) | Risque de décisions détaillées non remontées |
| Entrées génériques (ARB-05/07, RAP-*, BIE-03, TAC, OBJ-01) | Vérifications indépendantes difficiles |
| Contradictions A1–A5 ouvertes sans résolution normative | Norme ambigüe pour objectifs, temporalité, compactage |
| Critères souvent monolineaires | Pas de distinction complet / partiel / incorrect / absent |
| Pas de modalités d’actualisation ni d’exigences pour futurs rapports | Pérennité faible |
| Correspondance REF-05 implicite | Traçabilité acquis ↔ ID incomplète |

---

## 2. Registre des documents effectivement lus intégralement

**Méthode :** chargement du texte intégral de chaque fichier `.md` de premier niveau des familles listées (registre machine + lecture approfondie humaine/agent des rapports décisifs pour les contradictions et enrichissements).

| Famille | Fichiers lus (texte complet chargé) |
|---|---:|
| `docs/rapport-v1/` | **38** |
| `docs/rapport-v2/` | **45** |
| `docs/rapport-v3/` | **44** |
| `docs/rapport-v4/` | **125** |
| Directeurs + contrats / blueprints / testing / adb | **12** |
| **Total** | **264** |

Registre détaillé (chemin, lignes, marqueurs de décision) :  
`docs/rapport-v4/_v4-ref-06-c1/registre-lecture.md`

**Lecture approfondie ciblée (décisions intégrées ou contradictions) :** notamment `v4-contrats-actions-rappels.md`, `Inventory-v3.md`, `invetory-v4.md`, V4-08-C2, V4-11/C1/C2, V4-12 (compteurs), V4-13, V4-15-C1, V4-17, UX-04, RAP-04-C1…C8, ACT-02…07, V4-05-C6/C7, REF-05/06, Philosophy / UX Principles, et chaînes code path / objectifs / gestes / compteurs.

---

## 3. Documents non examinés et motifs

| Périmètre | Motif |
|---|---|
| Annexes `_v4-09*` (exemples comparatifs icônes, board) | Preuves / exemples de qualification iconographique ; décisions normatives portées par les rapports `v4-09*` de premier niveau et entrées ICO/LIN/MED — **non** rechargées une à une en C1 |
| Annexes `_v302/`, `_v303a/` (checklists) | Vérifications historiques, pas de nouvelle norme produit |
| Autres dossiers `_v4-*` (captures, APK notes) | Artefacts de preuve ; hors définition normative |
| Images / PNG annexes | Hors texte ; non lus comme source de décision |
| Code hors chaînes ciblées | Mandat = examen des chaînes d’implémentation des acquis, pas audit exhaustif de chaque fichier Dart |

Ces exclusions **empêchent** de déclarer une exhaustivité documentaire absolue sur **tous** les fichiers sous `docs/` (321 `.md` recensés), mais **n’excluent pas** les rapports historiques de premier niveau V1–V4.

---

## 4. Décisions historiques récupérées (synthèse)

| Domaine | Décisions réintégrées / précisées | Ancres |
|---|---|---|
| Path Actions | Éligibilité, stand-alone, formation ≥2, révélation, indépendance des feuilles | V4-08-C2, V4-11-C1 |
| Déploiement progressif | Pas d’auto-expand ancêtres au refresh | V4-11-C1 |
| Compteurs | `(N)` titre, directs, preload, hors sous-ligne, hors Actions | V4-12, UX-04 |
| Icon-only Achats | Titre masqué, nœud présent | V4-08-C2 |
| Objectifs | In-place au changement (id/notes/rappel) ; Aucun = retire ; manuel intact | **V4-13** (amende §3.4 delete+recreate) |
| Précisions | Puces individuelles add/edit/remove ; legacy = 1 point | V4-15-C1 |
| Rappels | Cycle vs fiche 1..90 vs DurationControl ; minutes ; ack ; bulle ; ancre 08:00 ; replanif | Contrats §4 ; RAP-04 ; C7 |
| Gestes | Seuils 350/850/350/180/56/44 ; swipe counts ; no drag Actions | `TreeGesturePolicy` ; ARCH |
| Icônes / lexique | Priorité manuel > auto ; abstention si trompeur ; C10 corrections | V4-09…C10 |
| Médias / docs / acquisition / abandon | Remontée V2→V3 encore en vigueur | M4-2a/b ; M2.2 ; §4.8 |
| Pérennité | Modalités d’actualisation + exigences rapports futurs | C1 §3.12 |

---

## 5. Comportements détaillés réintégrés

Principaux comportements qui n’étaient qu’esquissés en REF-06 :

- Règles `_isPathEligible` / `_mustStandAlone` / `_condenseActionsSlots` (ARB-16).
- Déploiement progressif Actions (ARB-17).
- Compteurs opérationnels (ARB-18) + contenu sous-lignes post-V4-12 (ARB-19).
- Trois surfaces de fréquence (FIC-05) orthogonalité TAC-07.
- Cycle de vie objectif in-place (BIE-03 / REL-02).
- Manipulation individuelle des précisions (OBJ-03).
- Acquittement, bulle, ancre/heure, disable, occurrences, reconcile (RAP-07…12).
- Acquisition / abandon (ACH-03/04) ; médias / documents (BIE-05/06).
- Triple clic / sœur (TAC-04 enrichi + TAC-11).
- Critères multi-niveaux (complet / partiel / incorrect / inaccessible / absent) sur les entrées consolidées.

---

## 6. Entrées enrichies, ajoutées ou subdivisées

| Action | IDs |
|---|---|
| **Enrichies** | ARB-05, ARB-06, ARB-07, TAC-01…07, BIE-03, REL-02, ACH-02, FIC-04, OBJ-01, RAP-01 (+ critères/matrices) |
| **Ajoutées (C1)** | ARB-16…19, FIC-05, OBJ-03, RAP-07…12, BIE-05/06, STO-03, ACH-03/04, TAC-11, MED-01 |
| **Préservées** | Tous les IDs REF-06 existants (pas de renommage) |
| **Sections structurelles** | Modalités d’actualisation ; Contradictions C1 ; Correspondance REF-05 ; Annexe A enrichie |

**Total nominatif après C1 :** **107** entrées `### ID` (+ CHR-01 en `##` table 21 harmonies + matrices + RET/REP/OUV).

---

## 7. Correspondance avec les acquis antérieurement recensés

Voir dans le référentiel la section **« Correspondance acquis V4-REF-05 ↔ entrées référentiel »**.

- Tous les domaines synthétisés dans REF-05 (§2) ont un rattachement d’IDs.
- Les retraits REF-05 restent en section 21 (RET-*).
- Médias / documents / acquisition / abandon remontés explicitement (risque de perte documentaire V2 comblé).
- **Aucun acquis REF-05 en vigueur volontairement omis** ; laboratoires non validés et V5 exclus à dessein.

---

## 8. Contradictions résolues et références

| ID | Norme retenue | Références |
|---|---|---|
| C-ARB-05 | Path = particularité Actions ; autres compactages distincts | V4-08-C2 ; UX-04 |
| C-ARB-06 | Icon-only = titre masqué, nœud présent | V4-08-C2 |
| C-ARB-07 | Règles V4-12 complètes (ARB-18) | V4-12 |
| C-BIE-REL | Changement d’objectif = **in-place** (V4-13) | V4-13 ; code `_syncObjectiveActions` |
| C-TAC-07 | Cycle ⊥ fiche 1..90 ⊥ DurationControl | §4.4 ; V4-15-C1 |
| C-FIC-04 / A5 (norme) | Champs temporels si `reminder≠null` (C7) | §4.4 C7 |
| C-OBJ-01 | Précisions individuelles | V4-15-C1 |
| A1–A4 (norme produit) | C6 / C1 / RET-06/07/08 ; blueprint/contrat = dette **éditoriale** | V4-05-C6 ; RAP-04-C1 |

---

## 9. Contradictions restant à arbitrer

| ID | Question précise |
|---|---|
| **A5 (affordance)** | Faut-il offrir une configuration temporelle **avant** activation (aujourd’hui : swipe 7 j d’abord) ? Norme actuelle = C7. |
| **A1–A4 (édition docs)** | Purger / archiver mentions obsolètes dans `invetory-v4.md` Partie II, docs secondaires « consultation sans effet », note contrat §4.6 ? **Hors produit** ; n’affecte pas la norme C1. |
| **C-BIE-REL (édition contrats)** | Aligner le **texte** §3.4 sur V4-13 (in-place) — dette documentaire contrats. |
| **OUV-01 / OUV-02** | Unicité noms emplacements ; branches Actions devenues inutiles — inchangés. |
| **Q1** | Affordance titre/`(N)` d’un ancêtre À acheter déplié (post V4-12) — options a/b/c dans `contradictions-rap.md` §6. |
| **Q2** | Ratifier in-place V4-13 vs contrats §3.4 retirer+créer (sous-option titre custom). |
| **Q3 / OUV-07** | Ratifier abandon du cycle `N🔔` au profit de la roulette 1..90 (RAP-01) + plafond 90 j. |
| **Q4 / A5** | Config temporelle fiche avant activation. |
| **Q5** | Surfaces désactiver / Reporter in-app (vs notif seule). |
| **Q6** | Dépassement 2000 car. précisions : refuser vs tronquer (T1–T4). |
| **Q7** | Mandat documentaire contrats/blueprint (dettes A1–A4, X2–X5). |
| **OUV-08** | Titre custom après changement d’objectif (lié Q2-c). |
| **OUV-09** | Association homonyme à l’acquisition. |

---

## 10. Particularités inter-espaces effectivement justifiées

| Particularité | Décision | Non-justifié ? |
|---|---|---|
| Path `A › B › C` Actions | V4-08-C2 | Non |
| Icon-only À acheter | V4-08-C2 | Non |
| Densité padding Biens/Stock | V4-08-C2 / UX-04 | Non |
| Pas de drag / pas de `+` branches Actions | ACT-02/06 ; RET-03/11 | Non |
| Rappels config Actions only | V4-05-C6 | Non |
| Compteurs matériels Actions | V4-12 ; UX-04 | Non |
| Sœur triple-clic Actions | ACT-06 | Non |

Aucune particularité d’implémentation non documentée n’a été érigée en norme.

---

## 11. Interdépendances identifiées

Cartographie du référentiel enrichie (objectif in-place). Relations critiques rappelées :

- Objectif Bien ↔ Action (`origin`) ↔ éventuellement rappel (cascade).
- Swipe rappel → trailing `N🔔` → fiche / policy / OS.
- Acquisition Achats → Biens/Stock + suppression rappel besoin legacy.
- Path / territoires CHR (`nestBoost`) ; ancrage Y ↔ expand / révélation.
- Backup restore → cancelAll + reconcile rappels.
- Composants communs : `lib/app/tree/*`, Engine, ReminderPolicy, AppearanceScope, sélecteur pas-à-pas, cloche.

---

## 12. Divergences entre fonctionnement attendu et code

| Zone | Constat C1 | Traitement |
|---|---|---|
| Path / stand-alone / nestBoost | Présents et alignés ARB-16 | Conforme |
| `_syncObjectiveActions` in-place | Aligné V4-13 / BIE-03 | Conforme ; **texte contrats §3.4** en retard |
| Compteurs `directChildCount` | Aligné ARB-18 | Conforme |
| `reminderEligible => false` | Aligné STO-02 / RET-01 | Conforme |
| Temporalité fiche si reminder | Aligné FIC-04 / C7 | Conforme norme ; A5 = préférence alternative |
| Note contrat §4.6 « panneau jours » | Texte historique vs UI minutes | Dette doc A4 — **pas** divergence de norme produit |
| Blueprint Partie II Stock rappel | Dette doc A1 | Idem |
| Affordance activation rappel | Présente (swipe) mais découvrabilité non qualifiée ici | Incertitude d’usage, pas absence |
| Trailing `N🔔` (Q3) | Roulette RAP-01 ; cycle sans UI | Usage conforme RAP-01 ; ratification Q3 |
| In-place objectifs (Q2) | Code in-place vs contrat §3.4 | Pratique = in-place ; ratification ouverte |
| Titre après objectif (OUV-08) | Écrasement `_titleForObjective` | Lié Q2-c |
| Reporter / désactiver in-app (Q5) | Surfaces absentes | Concepts contractuels inatteignables |
| Homonyme acquisition (OUV-09) | Refus sans assoc UI | Partiel UX |
| Pastille cloche (E9) | Badge numérique | Aligné §10.1 |
| Bulle Reporter (X7) | Absent | Entrées RAP-04/REL-05 corrigées |

**Aucune** absence d’implémentation n’a été convertie en nouvelle norme.

---

## 13. Chaînes d’implémentation examinées

| Chaîne | Parcours lu |
|---|---|
| Path Actions | `actions_tree_screen` `_condenseActionsSlots` → `_PathSlot` → `TreeZoneLayout.nestBoost` |
| Objectifs | Fiche/balayage → Engine `updateItemObjective` / `_syncObjectiveActions` → actions DB |
| Compteurs | `ensureDirectChildCounts` → `directChildCount` → titre `contentCount` |
| Gestes | `TreeGesturePolicy` → press detector / swipe / draggable → `_ix` |
| Rappels UI | swipe leaf → `configureActionReminder` ; trailing cycle ; fiche sélecteurs ; cloche / notifs (réf. contrats + modules `reminders/*`) |
| Icon-only | `inventory_tree_screen` `toBuyIconOnly` |
| Précisions | `ActionNotes` / fiche Action / `ActionConsultationBody` |

---

## 14. Mécanismes à accessibilité / fonctionnement encore incertains

| Mécanisme | Nature de l’incertitude |
|---|---|
| Découvrabilité activation rappel (swipe) | Intégré ; non qualifié physiquement dans ce mandat |
| OEM splash = dominante | Best-effort (UX-03-C4) |
| Parcours SAF backup réel | Moteur présent ; appareil hors mandat |
| Lexique iconographique exhaustif (exemples `_v4-09*`) | Règles ICO/LIN/MED présentes ; exemples annexes non relus un à un |
| Unicité emplacements / branches inutiles | OUV-01/02 |
| Déclencheur cycle vs éditeur trailing | OUV-07 |
| Titre custom après changement d’objectif | OUV-08 |
| Association homonyme à l’acquisition | OUV-09 |
| Granularité fine de **chaque** rapport V1 (34 dev) | Texte chargé + signaux ; certains détails V1 peuvent rester sous-spécifiés si remplacés sans ancre claire |

---

## 15. Modalités retenues pour l’actualisation future

Section **« Modalités d’actualisation du référentiel (pérennité) »** dans le référentiel permanent :

1. Actualiser seulement les `ID` du périmètre décidé.  
2. Subdiviser plutôt que surcharger.  
3. Mettre à jour §21, matrice, relations, annexe A sans fausser la norme.  
4. Lister les `ID` touchés dans chaque rapport futur.

---

## 16. Exigences documentaires proposées pour les futurs rapports

Tableau dans le référentiel (même section) : besoin, état antérieur, décisions, justifications, comportements détaillés, règles, acquis concernés/préservés/modifiés, interdépendances, divergences, états implémentation/qualification, `ID` à actualiser, arbitrages.

**Non modifié :** `.cursor/rules/inventory-engineering.mdc` (contrainte mandat).

---

## 17. Limites réelles du travail effectué

- Pas de tests, compilation, installation, device (contrainte).  
- Annexes `_v4-*` / checklists non intégralement relues.  
- Lecture V1 : texte intégral chargé pour les 38 rapports ; profondeur d’interprétation variable selon pertinence résiduelle après V3/V4.  
- CHR-01 conserve la table des 21 harmonies ; hex complémentaires hors dominante/accent/convergence restent renvoyés aux sources UX-03-C3 / code.  
- Ne déclare **ni** conformité applicative **ni** absence de régression.  
- Agents parallèles de lecture étaient encore en cours en fin de mandat ; le registre machine + lectures ciblées couvrent le périmètre rapporté ici.

---

## 18. Verdict détaillé

| Dimension | Verdict |
|---|---|
| Exhaustivité de la lecture historique | **Favorable sous réserves** — 264 rapports/directeurs de premier niveau lus (texte complet) ; annexes `_` et artefacts non exhaustifs |
| Conservation cumulative des acquis | **Favorable** — IDs REF-06 préservés ; REF-05 rattaché ; retraits explicites ; pas de perte volontaire d’acquis en vigueur |
| Granularité des définitions | **Favorable** — +17 entrées ; enrichissements ARB/TAC/RAP/BIE/OBJ/FIC ; subdivisions traçables |
| Précision fonctionnelle et ergonomique | **Favorable** — seuils gestuels, règles path/compteurs, surfaces rappel, critères multi-niveaux sur entrées consolidées |
| Cohérence normative | **Favorable sous réserves** — contradictions C-* résolues ; A5 affordance et dettes éditoriales A1–A4 / §3.4 ouvertes |
| Couverture des interdépendances | **Favorable** — matrices + relations + composants communs |
| Traçabilité | **Favorable** — registre lecture, refs par entrée, correspondance REF-05, RET/REP |
| Exploitabilité future | **Favorable** — modalités + exigences rapports |
| Incertitudes restantes | **Q1–Q7** ; **X2/X3** (gestes) ; OUV-01/02/08/09 ; qualification physique hors mandat |

**Conformité applicative / non-régression :** **non déclarées**.

**Exhaustivité documentaire absolue (tous fichiers `docs/`) :** **non déclarée** (annexes `_` inexaminées exhaustivement).

Aucun mandat V4-REF-07 ni autre engagé. Aucun commit.

**Arrêt** après livraison du référentiel consolidé et du présent rapport.

---

## Annexe F — Follow-up extractions V1 / V2 (post-livraison agents)

Agents [Extract V1](bf20941c-1147-4f83-850b-0e2eaf41384d) et [Extract V2](897851e7-f6e1-449c-a332-e0858b1d0a04) : lecture intégrale 38+45 rapports ; annexes `docs/rapport-v4/_v4-ref-06-c1/extract-v1.md` et `extract-v2.md`.

### Intégrations effectuées au référentiel

| Source | Intégré | Entrées |
|---|---|---|
| V1 | `aucune` ≠ `0 $` ; totaux propres vs sous-arbre | BIE-02 |
| V1 | Conversion simple ↔ contenant | BIE-07 |
| V1 | Seuils DnD 450/650 et cycle 4 clics | RET-14, RET-17 (remplacés, non normatifs) |
| V2 | Photo 1280/WebP q80 ; docs 15 Mo | BIE-05/06 |
| V2 | Acquisition partiel/complet ; D03/D06 | ACH-03 |
| V2 | 4 niveaux → 5 (¾) | STO-01 ; RET-12 |
| V2 | `stock_reference` sans unités | STO-03 |
| V2 | Protocole pending/db_ready/committed | SAU-02 |
| V2 | Priorités résolveur icônes ; sélecteur fiche | ICO-01 |
| V2 | Mode Organiser retiré ; infos avancées UI | RET-13, RET-15 ; OUV-03 |
| V2 | Expansion initiale ambiguë | OUV-04 |

### Points signalés par les extractions, non érigés en norme

- Fichier vide `ux-01-c-formulaires-clavier.md` (renvois seulement).
- Rapports V1 absents `dev-27` / `dev-33` (cités uniquement).
- Contradictions internes V1 (capitalisation, preuves restore) et V2 (C1–C15) : tranchées seulement lorsqu’une décision V3/V4 ultérieure existe ; sinon OUV / RET.
- Statuts « EN ATTENTE » UX V2 : ne créent pas de norme nouvelle.

Aucun nouveau mandat engagé. Aucun commit.

---

## Annexe G — Follow-up extraction V3

Agent [Extract V3](2b58a3f7-1dd9-4edb-a598-59b21a5549d7) : 44 rapports + 2 `verifications.md` ; annexe `extract-v3.md`.

| Intégré | Entrées |
|---|---|
| Racine : rename fiche, pas swipe/drag/quick | DON-02 |
| Sous-ligne exclusive + fermetures + sans Tooltip | ARB-08 |
| Création rapide : frère, cycle unique, brouillon | TAC-11 |
| Session / rename non protégé | TAC-09 ; OUV-05 |
| Pas de bien simple sous racine Biens | BIE-08 |
| Photo long side **320** (corrige 1280 V2) | BIE-05 |
| SnackBar flottant / pas succès ordinaires | MSG-01 |
| Données UI retirées non abandonnées | INV-05 |
| Compteurs titre ≠ décision V3 | C-V3-01 |
| `Inventory-v3.md` §B/§D dettes | C-V3-02/05 |

**Points §4.3 extract (à confirmer hors C1 si besoin) :** cœurs inline V4-05-C4 ; centralisation retrait V4-15-C2 ; `+` position post-sélecteur ; balayage 4 onglets ; coexistence SnackBar/cloche — traités pour l’essentiel dans Annexe H (extract V4).

---

## Annexe H — Follow-up extraction V4 (détails)

Agent [Extract V4 details](61d7b0ae-1442-498f-b690-1eda0101b962) : lecture intégrale ciblée des rapports V4 listés dans `docs/rapport-v4/_v4-ref-06-c1/extract-v4-details.md` (arbres, Actions, rappels, Stock, sélecteurs, objectifs, valorisation, UX-04, REF-05, contrats).

### Intégrations / corrections au référentiel

| # extract | Traitement | Entrées |
|---|---|---|
| E1 | Retrait « feuille d’action » des conditions stand-alone | ARB-16 |
| E2 | RTL Biens = Vendre·Donner·Réparer·**Créer une action** (pas Aucun) | TAC-06 |
| E3 / E3b | In-place V4-13 ; cascade Aucun ; titre `_titleForObjective` | BIE-03, REL-02 ; **OUV-08** |
| E4 / E5 | `+` cible Action = mode nom ; roulette biens Actions retirée | FIC-02, ACT-02 ; RET-04 |
| E6 | $ = medium Zone B ; ♥ = tap cycle + medium brouillon | TAC-08, BIE-02 |
| E7 | Libellés Stock `1`·`3/4`·`2/4`·`1/4`·`0` | STO-01 |
| E9 | Pastille = **nombre** (Badge) ; V4-12 sans compteur supersédé | RAP-04, REL-05 |
| E11 | Critère déploiement reformulé (hôtes/feuilles) | ARB-17 |
| E12 | Police 15 ; pad location 2→0 | ARB-10 |
| E14 | Refus homonyme acquisition + UX assoc absente | ACH-03, LIN-02 ; **OUV-09** |
| E15 | Cycle vs roulette | **Corrigé Annexe I** : roulette RAP-01 = usage ; Q3 ratification |
| D-ACT-* | FAB/modes/sœur titre vide ; projection hôtes | ACT-02, ACT-04 |
| D-FIC-01 | Matrice `+` position vs cible | FIC-02 |

### Non érigés en norme (orientations / dettes)

- E18 hook debug notification (transitoire) ; E19 press detector Biens local (dette mutualisation) ; E20 formules `versionCode` historiques ; E22 P1–P7 roulettes (ORIENT) ; §3.2 contrats « sœur sans saisie » (dette vs R3).

### Chaînes code reconfirmées (lecture, hors tests)

- `_syncObjectiveActions` / `_titleForObjective` · `Badge` `_bellVisibleCount` · `TreeHierarchy.titleFontSize` / `locationVerticalPadding` · `duplicateGoodsName` acquisition · trailing → `_startReminderIntervalEdit`.

### Verdict partiel Annexe H

Extract V4 **intégré** pour les écarts E1–E7, E9, E11–E12, E14 et ACT/FIC. E15 **réinterprété** par Annexe I (roulette RAP-01). Arbitrages : **Q1–Q7**, OUV-08/09. Aucune conformité applicative déclarée.

---

## Annexe I — Follow-up analyse contradictions / RAP

Agent [Contradictions RAP](9a73a51f-aa51-4173-8a5a-6824ac6454c8) : analyse normative + lecture code statique ; livrable annexé `docs/rapport-v4/_v4-ref-06-c1/contradictions-rap.md` (copie du magasin agent).

### Corrections appliquées au référentiel

| Sujet | Correction |
|---|---|
| TAC-07 / FIC-05 | Roulette 1..90 = usage RAP-01 ; cycle abandonné de fait ; Q3 |
| RAP-04 / REL-05 / RAP-08 | Bulle = Vu/Consulter **sans** Reporter (X7) |
| RAP-02 / RAP-10 | Report = notif ; désactivation sans surface → Q5 |
| FIC-04 | Source C7 corrigée ; Q4/Q5 |
| ARB-06 / ACH-02 | Q1 affordance titre post V4-12 |
| ARB-18 | E8 icon-only + sélecteur + Actions |
| BIE-03 | In-place livré ; **pas** « réceptionné » ; Q2 |
| OBJ-01/03 | T1–T4 + Q6 |
| Table contradictions | Q1–Q7, X2–X7, A1 étendu |

### Extraction RAP (§5 du livrable)

Fréquence, roulettes, ancre, décomptes, bulle, occurrences, acquittement, report, notifications, persistance — intégrés aux entrées RAP/TAC/FIC concernées ; détail exhaustif reste dans l’annexe.

### Limites de l’agent (reprises)

Non lus par cet agent : `v4-rap-03*`, `v4-12-aud-01`, `v4-14-*`, `v4-17`, majorité V1–V3. Hypothèses non reproduites : AN7, T1–T4. Décision D1–D4 absente du dépôt.

### Verdict partiel Annexe I

Corrections critiques (TAC-07, Reporter, Q1–Q6) **intégrées**. Arbitrages **soumis** (§6 de `contradictions-rap.md`) — **non tranchés**. Aucun développement, test, commit, ni REF-07.

---

## Annexe J — Follow-up patch TAC · CHR · ICO · LIN

Agent [TAC-CHR patch](fcc6d2b3-137c-4cf8-ab4b-c33728b03bbc) : proposition de textes (~1 150 lignes) annexée `docs/rapport-v4/_v4-ref-06-c1/tac-chr-patch.md` ; fusion manuelle dans le référentiel permanent.

### Intégré

| Lot | Contenu |
|---|---|
| Table gestuelle | `TreeGesturePolicy` + drop/auto-scroll/espace (avant TAC-01) |
| TAC-01…06, 09, 10 | Remplacements granulaires (X1 medium pendant maintien ; X2 transitoire) |
| TAC-12…15 | Seuils ; panneau swipe ; retrait/suppression au balayage ; balayage d’espace |
| ICO-01…05 | Résolveur ; catalogue/licences ; lexique ; `icon_key` ; leading |
| LIN-01…04 | Orthographe ; unicité (+ OUV-09) ; linguistics ; élection concept |
| CHR-01…05 | 21 harmonies complètes (Élégance, chrome, contrastes [Calc]) ; territoires ; AppBar=nav C2 ; rôles ; launch |
| MED-01 | Aligné ICO |

### Arbitrages non tranchés (patch §1)

| ID | Question |
|---|---|
| **X2** | Conserver l’ouverture puis fermeture de sous-ligne avant drag, ou la supprimer ? |
| **X3** | Protéger le brouillon en Actions (corriger code) ou limiter la norme à Biens/Stock/À acheter ? |

X1/X4…X20 traités comme corrections documentaires ou réserves factuelles (contrastes prescrits, etc.).

### Verdict partiel Annexe J

Patch **fusionné**. TAC-07/08 (rappels/valorisation) **préservés** hors patch. Pas de conformité applicative. Pas de REF-07 ni commit.
