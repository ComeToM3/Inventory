# V4-REF-07 — Gouvernance, organisation et pérennité du patrimoine documentaire

**Date :** 17 décembre 2026  
**Identifiant :** `v4-ref-07`  
**Nature :** exclusivement documentaire et organisationnel. Aucune modification applicative, aucun test, aucune compilation, aucune installation, aucune modification de données utilisateur, aucune modification des règles d’ingénierie (`.cursor/rules/inventory-engineering.mdc`), aucun commit ni push.  
**Livrables produits / actualisés :**
- [`docs/INDEX.md`](../INDEX.md) (point d’entrée documentaire et cycle de vie)
- [`docs/INDEX-ARCHIVES.md`](../INDEX-ARCHIVES.md) (index et notices des archives historiques)
- [`docs/v4-contrats-actions-rappels.md`](../v4-contrats-actions-rappels.md) (alignement éditorial ciblé)
- [`docs/invetory-v4.md`](../invetory-v4.md) et [`docs/Inventory-v3.md`](../Inventory-v3.md) (bandeaux de statut documentaire)

---

## 1. Besoin et organisation documentaire antérieure

Avant V4-REF-07, le patrimoine sous `docs/` comptait 12 fichiers à la racine, 7 documents dans `docs/inventory-documents-directeurs/`, 5 dossiers de rapports par cycle (`rapport-v1/` à `rapport-v5/` avec 95 dossiers d’annexes/captures), `raodmap-v1/` et `projet-pilote/`.

Cette organisation présentait trois difficultés opérationnelles :
- **Absence de point d’entrée unique** : la racine `docs/` mêlait références actives (`v4-contrats-actions-rappels.md`, `testing.md`, `dev-adb.md`), blueprints partiellement obsolètes (`invetory-v4.md`, `Inventory-v3.md`), prospectives (`Inventory-V5-Blueprint.md`) et documents V1 entièrement remplacés (`blueprint.md`, `essential-doc.md`, `road-sheet-v1.md`).
- **Contradictions éditoriales persistantes (`Q7`)** : `docs/v4-contrats-actions-rappels.md` décrivait encore le delete+recreate au changement d’objectif (§3.4), le cycle rapide `1→3→7→14→30` (§4.4), l’absence de réglage d’heure (§4.5) et une note périmée sur le panneau de report en jours (§4.6).
- **Absence d’index des archives** : retrouver l’apport et le successeur d’un cycle historique exigeait de parcourir les dossiers de rapports.

## 2. Patrimoine examiné et limites de consultation

**Examiné directement :**
- Structure complète de `docs/` (volumes de fichiers et sous-dossiers sur tous les niveaux jusqu’aux annexes).
- Les 12 fichiers de premier niveau de `docs/` (en-têtes, statuts et sections critiques de `v4-contrats-actions-rappels.md`).
- Les 7 documents de `docs/inventory-documents-directeurs/`.
- `docs/projet-pilote/Inventory-Pilot-Collective-Kitchen.md` et la liste des fichiers de `docs/raodmap-v1/` et `docs/rapport-v5/`.
- Références croisées dans `.cursor/rules/inventory-engineering.mdc` (0 chemin `docs/` trouvé) et dans `tool/` (scripts pointant vers `docs/rapport-v1..v4/`, `Inventory-v3.md`, `invetory-v4.md`, `v4-contrats-actions-rappels.md`).

**Limites :**
- Les 283 rapports individuels de `rapport-v1..v5/` et leurs 95 dossiers d’annexes n’ont pas été relus un à un dans ce mandat ; l’indexation s’appuie sur la consolidation C1/C2 et renvoie au registre machine [`rapport-v4/_v4-ref-06-c1/registre-lecture.md`](_v4-ref-06-c1/registre-lecture.md).
- Les 29 rapports de `rapport-v5/` sont classés comme famille prospective/expérimentale d’après leur nommage et `Inventory-V5-Blueprint.md`, sans audit interne individuel.
- Aucune exhaustivité documentaire absolue sur les 1 948 fichiers (captures incluses) n’est déclarée.

## 3. Responsabilités et catégories retenues

Cinq catégories opérationnelles sont formalisées dans `docs/INDEX.md` :
1. **Principes directeurs** — finalité, philosophie, fondements scientifiques, ergonomie, pérennité, perspectives.
2. **Références normatives courantes** — référentiel fonctionnel permanent (point d’entrée) + contrat spécialisé Actions/Rappels.
3. **Ingénierie** — référentiel universel `.cursor/rules/inventory-engineering.mdc`, `testing.md`, `dev-adb.md`.
4. **Développement courant** — mandats actifs, arbitrages ouverts (`OUV-*`, `Q5`, `Q6`, `X2`, `X3`), périmètres en cours.
5. **Archives historiques** — rapports V1–V5, anciens blueprints V1–V3, `raodmap-v1/`, instantané V1→V4, annexes et captures.

## 4. Organisation obtenue et justifications

Le choix retenu est une **organisation logique par point d’entrée et index (`docs/INDEX.md` + `docs/INDEX-ARCHIVES.md`) sans déplacement physique des dossiers existants**.

**Justification (§3.2, §3.6, §3.7, §3.11) :**
- `docs/inventory-documents-directeurs/` et `docs/rapport-v1..v5/` forment déjà des regroupements pertinents.
- Plusieurs centaines de liens dans les rapports historiques et 12 scripts dans `tool/` pointent vers `docs/rapport-v1..v4/`, `docs/Inventory-v3.md`, `docs/invetory-v4.md` et `docs/v4-contrats-actions-rappels.md`.
- Préserver ces emplacements évite toute rupture de lien, toute duplication de fichiers et toute surcharge administrative, tout en résolvant le problème d’accès via un point d’entrée clair.

## 5. Conventions de classement, de statut et d’indexation

Huit statuts explicites sont définis dans `docs/INDEX.md` §3 : **Permanent**, **Actif et applicable**, **Partiellement obsolète**, **Historique pertinent**, **Entièrement remplacé**, **Transitoire**, **Expérimental ou prospectif**, **À examiner ou à arbitrer**.

La vétusté est évaluée par l’applicabilité des dispositions, jamais par la seule date. L’indexation fonctionne à deux niveaux sans duplication : `docs/INDEX.md` (premier niveau) → `docs/INDEX-ARCHIVES.md` (notices par cycle et domaine) → `registre-lecture.md` (inventaire détaillé V1–V4).

## 6. Documents conservés comme références courantes

- **Point d’entrée normatif :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`
- **Contrat spécialisé actif :** `docs/v4-contrats-actions-rappels.md` (aligné en V4-REF-07)
- **Directeurs permanents :** `Inventory-Philosophy.md`, `Inventory-UX-Principles.md`, `Inventory-Scientific-Foundations.md`, `Inventory-Technical-Sustainability.md`
- **Ingénierie active :** `.cursor/rules/inventory-engineering.mdc`, `docs/testing.md`, `docs/dev-adb.md`

## 7. Documents archivés et leur contribution

Voir [`docs/INDEX-ARCHIVES.md`](../INDEX-ARCHIVES.md) :
- **V1 (`blueprint.md`, `road-sheet-v1.md`, `essential-doc.md`, `raodmap-v1/`, `rapport-v1/`) :** origine du produit, invariants fondateurs, valorisation et conversion simple↔contenant.
- **V2 (`Inventory-v2.md`, `rapport-v2/`) :** naissance des trois espaces, médias/documents, acquisition, protocole de sauvegarde, résolveur d’icônes.
- **V3 (`Inventory-v3.md`, `rapport-v3/`) :** socle arborescent, gestes, création rapide, non-abandon `INV-05`, `BIE-08`, socle de tests.
- **V4 (`invetory-v4.md`, `rapport-v4/`) :** Actions, objectifs in-place, rappels/notifications, harmonies, icônes/linguistique, sélecteur pas-à-pas, consolidations `V4-REF-01..07`.
- **V5 (`Inventory-V5-Blueprint.md`, `rapport-v5/`) et `projet-pilote/` :** orientations prospectives et expérimentations non mandatées.

## 8. Dispositions obsolètes et références successeures

Synthétisées dans `docs/INDEX-ARCHIVES.md` et la section 21 (`RET-01..19`) du référentiel permanent, notamment :
- Rappel Stock/nœud → `STO-02`, `RET-01`
- Cycle rapide `1→3→7→14→30` → `FIC-05`, `TAC-07`
- Report en jours → `RAP-02`, `RET-06`
- Filtre cloche J0–J2 → `RAP-04`, `RET-07`
- Delete+recreate au changement d’objectif → `BIE-03`
- Compactage réservé à Actions → `ARB-05`, `ARB-16`, `RET-19`
- Icon-only À acheter → `ARB-06`, `RET-18`
- Fiche temporelle seulement après balayage → `FIC-04`

## 9. Documents partiellement obsolètes restant actifs

- `docs/invetory-v4.md` et `docs/Inventory-v3.md` : conservés à leur emplacement sans réécriture de leur corps historique, chacun muni d’un bandeau de statut explicite renvoyant au référentiel permanent et listant les dispositions remplacées.
- `docs/v4-contrats-actions-rappels.md` : reste **actif et applicable** comme contrat spécialisé après alignement de ses clauses en retard (§3.4, §4.4, §4.5, §4.6, §4.7, §10).

## 10. Déplacements et renommages réalisés

**Aucun déplacement ni renommage physique.** Aucune suppression. Les identifiants historiques (`invetory-v4.md`, `raodmap-v1/`, `rapport-v*`) sont préservés tels quels pour ne casser aucune référence.

## 11. Correspondances entre anciens et nouveaux emplacements

Sans objet : tous les emplacements existants sont inchangés. Deux nouveaux fichiers d’index ont été ajoutés à la racine de `docs/` (`docs/INDEX.md` et `docs/INDEX-ARCHIVES.md`).

## 12. Références et liens affectés

- **Liens cassés :** 0 (aucun fichier déplacé ni renommé).
- **Scripts `tool/` :** tous les chemins restent valides.
- **Note :** les liens internes historiques dans `blueprint.md` vers `road-sheet.md` (nommé `road-sheet-v1.md`) préexistaient ; ils ne sont pas réécrits dans un document V1 archivé.

## 13. Contradictions éditoriales résolues et justifications

Toutes les résolutions portent exclusivement sur des décisions déjà établies (notamment V4-REF-06-C2) :

| Document | Clause alignée | Justification normative |
|---|---|---|
| `v4-contrats-actions-rappels.md` (en-tête) | Ajout du point d’entrée normatif (référentiel permanent) | V4-REF-06-C2 §3.2 |
| `v4-contrats-actions-rappels.md` §3.4 | Changement d’objectif = actualisation en place (`BIE-03`) ; Aucun = retrait ; `OUV-08` maintenu ouvert | V4-13 / V4-REF-06-C2 |
| `v4-contrats-actions-rappels.md` §4.4 | Roulette `1..90` j, valeurs `> 90` conservées, cycle remplacé, parcours complet fiche (`FIC-04`), retrait de la citation erronée « V4-05-C7 » | V4-RAP-01 / V4-REF-06-C2 |
| `v4-contrats-actions-rappels.md` §4.5 | Heure 08:00 par défaut, réglable en fiche Action (`RAP-09`) | V4-RAP-01 / V4-REF-06-C2 |
| `v4-contrats-actions-rappels.md` §4.6 | Retrait de la note périmée sur le panneau jours ; report via notification (`RAP-02`) ; surfaces in-app = `Q5` ouvert | V4-RAP-04-C1 / V4-REF-06-C2 |
| `v4-contrats-actions-rappels.md` §4.7 | Marquage historique de la suspension Stock (`RET-01`, `STO-02`) | V4-05-C6 |
| `v4-contrats-actions-rappels.md` §10 | Tableau synthèse aligné sur les clauses ci-dessus | Cohérence interne |
| `invetory-v4.md` & `Inventory-v3.md` | Bandeaux de statut « Partiellement obsolète » + successeur | V4-REF-07 §3.8 |

La dette éditoriale **`Q7`** sur le contrat spécialisé est ainsi **résorbée** ; les blueprints V3/V4 sont signalés sans réécriture rétroactive.

## 14. Contradictions et arbitrages restant ouverts

Aucun arbitrage fonctionnel n’a été tranché dans ce mandat. Restent explicitement ouverts (référentiel permanent §21 et V4-REF-06-C2 §16) :
- `OUV-08` (titre personnalisé d’une Action d’objectif au changement)
- `Q5` (surfaces in-app de désactivation, réactivation et report des rappels)
- `Q6` (dépassement 2000 car. des précisions : refuser vs tronquer)
- `OUV-01` (unicité des noms d’emplacements)
- `OUV-02` (branches Actions devenues inutiles)
- `OUV-09` (association explicite d’un bien homonyme à l’acquisition)
- `X2` (ouverture/fermeture transitoire sous-ligne avant drag)
- `X3` (protection brouillon création rapide en Actions)
- `OUV-04`, `OUV-05`, `OUV-06` (expansion initiale, rename non protégé, politique de schéma distribué)

## 15. Connaissances et documents préservés

- Les 6 documents directeurs hors catalogue conservent leur substance, leurs raisonnements et leur autonomie (aucune fusion).
- Les 283 rapports historiques et leurs 95 dossiers d’annexes sont intégralement conservés, non modifiés.
- Les orientations prospectives (`Inventory-Distributed-Environment.md`, `Inventory-Onboarding.md`, `Inventory-V5-Blueprint.md`, `Inventory-Pilot-Collective-Kitchen.md`) restent explicitement distinctes des exigences courantes.

## 16. Fonctionnement du point d’entrée documentaire

`docs/INDEX.md` répond en trois écrans à toute question d’orientation :
1. Table « Quel document consulter ? » selon le type d’intervention.
2. Table des 5 catégories avec responsabilité, autorité, conditions de consultation et limites.
3. Cartographie de premier niveau avec statut documentaire et renvoi vers `docs/INDEX-ARCHIVES.md` pour l’historique.

## 17. Modalités du cycle de vie documentaire

Formalisées dans `docs/INDEX.md` §5 : consultation préalable du référentiel → actualisation ciblée des `ID` après décision approuvée → marquage des évolutions non réalisées → enregistrement des remplacements en `RET-*` avec successeur nommé → rapport de mandat autonome → mise à jour des index/bandeaux sans jamais réécrire ni supprimer l’historique.

## 18. Vérifications réalisées et résultats

Vérification directe de l’exploitabilité par trois recherches documentaires représentatives (§3.12) :

| Parcours de recherche | Chemin suivi depuis `docs/INDEX.md` | Résultat observé |
|---|---|---|
| **Arborescence et compactage** | `INDEX.md` §1 → `Inventory-Referentiel-Fonctionnel-Permanent.md` (`ARB-05`, `ARB-06`, `ARB-16`, `RET-18`, `RET-19`) → `INDEX-ARCHIVES.md` §3 | Norme courante (compactage transversal à réaliser hors Actions ; conservation titre/icône/compteur) immédiatement distinguée de l’historique V4-08-C2/V4-11 |
| **Rappels et cloche** | `INDEX.md` §1 → `Inventory-Referentiel-Fonctionnel-Permanent.md` (`FIC-04`, `FIC-05`, `RAP-04`, `RET-07`) + `v4-contrats-actions-rappels.md` §4.4–4.6 & §10.1 | Contrat aligné sans contradiction avec le référentiel ; chronologie J0–J2 → G lisible ; `Q5` visiblement ouvert |
| **Actions associées aux objectifs** | `INDEX.md` §1 → `Inventory-Referentiel-Fonctionnel-Permanent.md` (`BIE-03`, `REL-02`) + `v4-contrats-actions-rappels.md` §3.4 | Actualisation in-place cohérente dans les deux documents ; passage à Aucun clair ; `OUV-08` maintenu ouvert |

Vérification complémentaire : tous les fichiers cités par `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` existent à leur chemin exact ; aucun lien relatif n’a été rompu.

*Rappel :* cette vérification est purement documentaire et ne constitue aucune qualification applicative.

## 19. Obligations préparées pour V4-REF-08

Consignées dans `docs/INDEX.md` §5.2 pour intégration ultérieure dans les règles d’ingénierie :
- Consultation obligatoire de `docs/INDEX.md` et du référentiel permanent avant intervention significative.
- Actualisation ciblée des `ID` sans création de référence concurrente.
- Exigences minimales des rapports futurs (`ID` touchés, distinction décision / implémentation / qualification, dispositions remplacées).
- Interdiction de réécrire les rapports historiques et de promouvoir implicitement une orientation prospective.

## 20. Références des instructions permanentes nécessitant une actualisation ultérieure

Inspection de `.cursor/rules/inventory-engineering.mdc` : **aucun chemin `docs/` n’y est codé en dur** (document universel). Lors de V4-REF-08, si des règles spécifiques au projet Inventory sont consolidées (dans un fichier de règles projet distinct ou en complément autorisé), elles devront référencer `docs/INDEX.md`, `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` et les obligations §5.2.

## 21. Limites et réserves

- Pas de relecture individuelle des 283 rapports historiques ni des 95 dossiers d’annexes dans ce mandat.
- Les 29 rapports `rapport-v5/` sont indexés au niveau de la famille, non un par un.
- Les coquilles historiques de noms de fichiers/dossiers (`invetory-v4.md`, `raodmap-v1/`) sont volontairement conservées pour éviter des ruptures de liens.
- Les entrées du référentiel permanent non rouvertes par C2 conservent leur granularité C1.

## 22. Verdict détaillé

| Dimension | Verdict |
|---|---|
| Préservation du patrimoine documentaire | **Satisfait.** Aucune suppression, aucune réécriture de rapport historique, directeurs préservés. |
| Clarté des responsabilités | **Satisfait.** Cinq catégories, autorité et limites explicites dans `docs/INDEX.md`. |
| Identification des références normatives courantes | **Satisfait.** Point d’entrée unique (`Inventory-Referentiel-Fonctionnel-Permanent.md`) + contrat spécialisé aligné. |
| Pertinence du classement | **Satisfait.** Regroupements existants préservés ; organisation logique sans déplacement destructif. |
| Qualité de l’indexation | **Satisfait sous réserve** de l’indexation par famille (non unitaire) pour `rapport-v5/` et du renvoi au registre C1 pour V1–V4. |
| Identification de la vétusté documentaire | **Satisfait.** Grille de 8 statuts + bandeaux sur blueprints V3/V4 + successeurs nommés. |
| Conservation et accessibilité des archives | **Satisfait.** Tous les dossiers et annexes conservés et indexés par cycle et par domaine. |
| Continuité des références et des liens | **Satisfait.** Zéro lien cassé, scripts `tool/` intacts. |
| Alignement des références courantes | **Satisfait.** `v4-contrats-actions-rappels.md` aligné sur V4-13, V4-RAP-01 et V4-REF-06-C2. |
| Résolution des contradictions éditoriales | **Satisfait** pour les clauses établies du contrat (`Q7` résorbé). |
| Sobriété et maintenabilité de l’organisation | **Satisfait.** Deux fichiers d’index sans duplication massive ni arborescence profonde. |
| Exploitabilité du point d’entrée documentaire | **Satisfait.** Démontré sur trois parcours représentatifs (§18). |
| Préparation du cycle de vie documentaire | **Satisfait.** Modalités complètes dans `docs/INDEX.md` §5. |
| Préparation de V4-REF-08 | **Satisfait.** Obligations prêtes ; règles d’ingénierie non modifiées. |
| Insuffisances et arbitrages restants | **Ouverts et identifiés** (§14 et §21). |

**Conformité applicative :** non déclarée.  
**Absence de régression :** non déclarée.  
**Exhaustivité documentaire absolue :** non déclarée.

Aucun mandat V4-REF-08 ni autre n’est engagé. Aucun commit ni push.

**Arrêt.**
