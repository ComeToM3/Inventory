# Inventory — Index et notices des archives historiques

**Date :** 17 décembre 2026 · établi par **V4-REF-07**  
**Point d’entrée général :** [`INDEX.md`](INDEX.md)  
**Point d’entrée normatif courant :** [`Inventory-Referentiel-Fonctionnel-Permanent.md`](inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md)

Cet index recense les documents historiques sans les déplacer ni réécrire leur contenu original. Pour l’inventaire ligne-à-ligne des 264 rapports V1–V4 lus en consolidation, consulter le registre machine existant : [`rapport-v4/_v4-ref-06-c1/registre-lecture.md`](rapport-v4/_v4-ref-06-c1/registre-lecture.md) (source unique, non dupliquée ici).

---

## 1. Documents historiques de premier niveau

| Document | Cycle / Date | Responsabilité initiale | Statut | Connaissances encore pertinentes | Dispositions remplacées | Successeur | Emplacement |
|---|---|---|---|---|---|---|---|
| `blueprint.md` | V1 · 10 nov. 2026 | Vision et périmètre V1 | **Entièrement remplacé** | Origine du modèle local Android | Schéma, UX, plan 5 mandats | Référentiel permanent | `docs/blueprint.md` |
| `road-sheet-v1.md` | V1 · nov. 2026 | Feuille de route DEV-01…15 | **Entièrement remplacé** | Chronologie initiale | Séquence terminée | Référentiel permanent | `docs/road-sheet-v1.md` |
| `essential-doc.md` | V1 · nov. 2026 | Recommandation documentaire | **Entièrement remplacé** | Intention de sobriété doc | Structure 9 docs + sync | `docs/INDEX.md` | `docs/essential-doc.md` |
| `raodmap-v1/` (8 fichiers) | V1 · nov. 2026 | Specs détaillées V1 (PRD, SRS, archi, data, UX, sécu, backup, validation) | **Entièrement remplacé** | Invariants fondateurs (local, intégrité) | Détails schéma/UI V1 | Référentiel permanent · `testing.md` | `docs/raodmap-v1/` |
| `Inventory-v2.md` | V2 · 25 nov. 2026 | Plan directeur V2 livré (`2.0.0`, schéma 15) | **Historique pertinent** | Origine Stock, Achats, médias, icônes, backup format 2 | 4 niveaux Stock, photo 1280, mode Organiser, unités physiques | Référentiel permanent (`STO-*`, `ACH-*`, `BIE-05/06`, `SAU-*`) | `docs/Inventory-v2.md` |
| `Inventory-v3.md` | V3 · 4 déc. 2026 | Référence de clôture V3 (`2.0.0+4098`, schéma 18) | **Partiellement obsolète** | Socle arborescent, gestes, création rapide, non-abandon `INV-05`, pas de bien simple sous racine `BIE-08` | 4 niveaux Stock, compteurs sous-ligne, création rapide restreinte | Référentiel permanent | `docs/Inventory-v3.md` |
| `invetory-v4.md` | V4 · déc. 2026 | Blueprint et journal de pointeurs V4 | **Partiellement obsolète** | Chronologie des mandats V4, périmètre Actions/Rappels | Rappel Stock/nœuds, cycle fréquence, report jours, J0–J2, path Actions-only, icon-only | Référentiel permanent · `v4-contrats-actions-rappels.md` | `docs/invetory-v4.md` |
| `Inventory-resume-avancement-v1-v4.md` | V4 · déc. 2026 | Reconstruction architecture V1→V4 (`2.0.0+6131`, schéma 22) | **Historique pertinent** | Vue synthétique de l’architecture applicative | Versions schéma/backup (passées à 25 / données 10) | Référentiel permanent + rapports `v4-rap-04-c2..c8` | `docs/Inventory-resume-avancement-v1-v4.md` |
| `Maquette d’interface de Inventory.png` | V1 | Maquette initiale | **Historique pertinent** | Mémoire visuelle | UI évoluée V3/V4 | `CHR-*`, `ARB-*` | `docs/Maquette d’interface de Inventory.png` |

---

## 2. Archives par cycle de développement

| Dossier | Volume | Période | Apport principal | Statut | Annexes / preuves | Successeur normatif |
|---|---|---|---|---|---|---|
| `docs/rapport-v1/` | 38 rapports · 13 dossiers captures | Nov. 2026 | Construction initiale Android, valorisation (`aucune ≠ 0 $`), conversion simple↔contenant (`BIE-07`) | **Historique pertinent** | `_dev*_shots`, `captures-dev-*` | Référentiel permanent (`BIE-02/07`, `RET-14/17`) |
| `docs/rapport-v2/` | 45 rapports · 14 dossiers captures | Nov. 2026 | Trois espaces, médias/docs (`BIE-05/06`), acquisition (`ACH-03`), protocole backup (`SAU-02`), résolveur icônes (`ICO-01`) | **Historique pertinent** | `_m*`, `_ux*` | Référentiel permanent (`RET-12/13/15/16`) |
| `docs/rapport-v3/` | 44 rapports · 10 dossiers annexes | Nov.–déc. 2026 | Stabilisation arbre, gestes, sous-lignes (`ARB-08`), création rapide (`TAC-11`), photo 320 (`BIE-05`), `BIE-08`, `MSG-01`, `INV-05`, socle tests | **Historique pertinent** | `_v3-*` | Référentiel permanent · `testing.md` |
| `docs/rapport-v4/` | 127 rapports · 58 dossiers annexes au 17/12/2026 (cycle V4). Les rapports du cycle 4.1 (V4-REF-08 à V4-REF-21-C1 et l’annexe `_v4-ref-09/`), d’abord rangés ici, ont été regroupés le 18/12/2026 dans `docs/rapport-v4.1/` par V4.1-REF-22, sans renommage ; table d’équivalence dans [`INDEX.md`](INDEX.md) §6.6. Les rapports historiques qui citent leurs anciens chemins en texte ne sont pas réécrits | Déc. 2026 | Actions, objectifs in-place (`V4-13`), rappels & notifications (`V4-RAP-01..04`), harmonies (`V4-UX-01..04`), icônes/linguistique (`V4-09*`), sélecteur pas-à-pas (`V4-14/17`), consolidations `V4-REF-01..07` | **Historique pertinent** (cycle V4, clos le 19/12/2026) | `_v4-*` | Référentiel permanent · `v4-contrats-actions-rappels.md` |
| `docs/rapport-v4.1/` | Rapports du cycle 4.1 : V4-REF-08 à V4-REF-21-C1, V4.1-REF-22 et ses corrections, documents hors série (`v4-ref-13-audit`, `v4.1-ux-aud-01`, `v4.1-ref-aud-01`), annexe `_v4-ref-09/`, rapport de clôture `v4.1-ref-cloture-v4-reference-v5.md` | 17–19 déc. 2026 | Gouvernance d’ingénierie, qualification cumulative, rappels, convergence interactionnelle, compactage, fiches, constitution de l’environnement, valorisations, typographie, messages et dialogues, Paramètres, profils Domestique et Entreprise | **Historique pertinent** (cycle 4.1 clos le 19/12/2026, `INDEX.md` §6.7) | `_v4-ref-09/` | Référentiel permanent ; réserves suivies dans `rapport-v5/v5-suivi-consolidation.md` |
| `docs/rapport-v5/` | 28 rapports V5 + V5-REF-01, V5-REF-02, V5-REF-02-C1, V5-REF-03, V5-REF-04, V5-REF-04-C1, V5-REF-05, V5-REF-05-C1, V5-REF-05-C2, V5-REF-06, V5-REF-06-C1, V5-REF-07, registre `v5-suivi-consolidation.md` (réserves transférées de V4) + 1 rapport V4 (`verification-consolidation-composantes-v4.md`) | Déc. 2026 | Audits faisabilité, qualifications juridiques, expérimentations intelligence documentaire et sélection technologique V5 ; audit rétrospectif, conservation et sécurisation (sauvegarde chiffrée) du patrimoine expérimental ; qualification matérielle Windows ; consolidation de la vision computationnelle et informationnelle ; requalification métrique stricte des résultats ; conception fonctionnelle du cinquième espace, Analyse, puis sa consolidation. Point d’entrée : [`rapport-v5/README.md`](rapport-v5/README.md) | **Expérimental ou prospectif** | — | `Inventory-V5-Blueprint.md` (non mandaté pour la livraison courante) |

---

## 3. Notices thématiques clés (accès rapide par domaine)

| Domaine | Rapports charnières (emplacement `docs/rapport-v4/` sauf mention) | Ce qui reste pertinent | Ce qui est remplacé | Successeur |
|---|---|---|---|---|
| **Arborescence, compactage, densité** | `v4-08-c2-*`, `v4-10*`, `v4-11*`, `v4-12-*`, `v4-ux-04-*` | Règles de formation/révélation de chaînes, déploiement progressif, compteurs titre `(N)`, police 15 / padding 2-0 | Exclusivité Actions du path (`RET-19`), icon-only À acheter (`RET-18`) | `ARB-05`, `ARB-06`, `ARB-10`, `ARB-16`, `ARB-17`, `ARB-18` |
| **Actions et objectifs** | `v4-act-01..07-*`, `v4-13-*`, `v4-15-c1/c2-*`, `v4-17-*` | Projection dérivée, FAB, sœur triple clic, indicateur vert, actualisation in-place des objectifs, précisions puces, sélecteur pas-à-pas | Delete+recreate au changement d’objectif, `+` branches (`RET-03`), roulette biens Actions (`RET-04`), bouton Ajouter action (`RET-05`) | `ACT-*`, `BIE-03`, `REL-02`, `OBJ-01/03`, `FIC-02` |
| **Rappels, cloche et notifications** | `v4-05-c6-*`, `v4-rap-01*` (C1–C6), `v4-rap-02-*`, `v4-rap-03*` (labs), `v4-rap-04*` (C1–C8) | Actions-only, roulette 1..90 + heure 08:00, géométrie bulle C4, libellés d’âge C6, décision G sans plafond, report minutes, notifs Android | Rappel nœud (`RET-01`), cycle `1→3→7→14→30`, report jours (`RET-06`), filtre J0–J2 (`RET-07`), consultation sans effet (`RET-08`), fiche seulement après swipe | `RAP-01..12`, `FIC-04`, `FIC-05`, `TAC-07`, `v4-contrats-actions-rappels.md` |
| **Chromatique et icônes** | `v4-ux-01..03*`, `v4-09*` (C1–C10) | 21 harmonies, composition surfaces, launch continuity, résolveur et lexique iconographique | Ancien nom « Pastels » (→ Élégance) | `CHR-01..05`, `ICO-01..05`, `LIN-01..04`, `MED-01` |
| **Gouvernance et consolidation** | `v4-ref-01..07-*` + `_v4-ref-06-c1/` | Méthode opérationnelle Android, non-régression cumulative, constitution et consolidation normative, gouvernance documentaire | Conclusions C1 tranchées par C2 (`Q1–Q4`, `path = S`) | Référentiel permanent · `docs/INDEX.md` |

**Incertitudes connues (non inventées) :** rapports V1 `dev-27` et `dev-33` absents du dépôt (cités seulement) ; fichier `ux-01-c-formulaires-clavier.md` vide ; annexes `_v4-09*` et checklists `_v302/`/`_v303a/` non relues une à une.
