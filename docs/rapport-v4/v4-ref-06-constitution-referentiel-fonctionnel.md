# V4-REF-06 — Constitution exhaustive du référentiel fonctionnel, structurel, graphique et ergonomique

**Date :** 17 décembre 2026  
**Identifiant :** `v4-ref-06` (mandat reçu : constitution du référentiel permanent)  
**Nature :** documentaire et analytique — **aucune** modification applicative, test, compilation, installation ni commit  
**Référentiel livré :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md`

---

## 1. Documents effectivement examinés

| Famille | Périmètre examiné |
|---|---|
| Directeurs | Philosophy, UX Principles (§2 bis), Scientific Foundations, Onboarding, Technical Sustainability, Distributed Environment |
| Ingénierie | `.cursor/rules/inventory-engineering.mdc` |
| Versions / contrats | `Inventory-v3.md`, `invetory-v4.md`, `v4-contrats-actions-rappels.md`, `testing.md`, `dev-adb.md` |
| Synthèses | `Inventory-resume-avancement-v1-v4.md`, `v4-ref-01`, `v4-ref-05` |
| V4 ciblés | UX-01…04, ACT-01…07, RAP-04-C1…C8, V4-05-C6, V4-08-C2, V4-10/11/12, V4-17, V4-09, GOV-01 |
| Cartographie | Inventaire des ~306 `.md` sous `docs/` (V1 38 · V2 45 · V3 44 · V4 124 + directeurs) — lecture intégrale page à page de **tous** les rapports historiques non réalisée (limite §11) |

Les rapports V1/V2/V3 ont été **cartographiés** et croisés via les références V3 courantes / resume / REF-01/05 ; les contrats et blueprints courants ont été lus pour la norme.

---

## 2. Domaines du code effectivement examinés

| Domaine | Chemins |
|---|---|
| Socle arbre | `lib/app/tree/*` |
| Biens/Stock/Achats UI | `inventory_tree_screen.dart`, `inventory_tree_controller.dart` |
| Actions UI | `actions/actions_tree_screen.dart`, `actions_tree_controller.dart`, `action_creation_screen.dart` |
| Shell | `main_navigation_screen.dart`, `app_theme.dart` |
| Chromatique | `appearance/*`, `harmony_chrome.dart` |
| Rappels UI | `reminders/*` |
| Métier | `inventory_engine.dart`, `reminder_policy.dart`, `reminder_models.dart`, `action_models.dart`, `system_locations.dart`, `permanent_roots.dart` |
| Persistance | `inventory_database.dart` (schemaVersion), `backup_contract.dart` |
| Android splash | `res/values*/styles.xml`, `HarmonyLaunchCache.kt`, `MainActivity.kt` (présence / cycle LaunchTheme) |
| Gestes | `tree_gesture_policy.dart` (seuils exacts) |

Chaînes suivies pour les anomalies §3.9 : UI → contrôleur → Engine / prefs / OS (lecture statique).

---

## 3. Méthode de reconstitution

1. Hiérarchie d’autorité (décision utilisateur > contrats > blueprint/référence version > directeurs > rapport applicable > code non normatif).  
2. Succession chronologique : une décision ultérieure ne remplace que son **périmètre explicite**.  
3. Distinction systématique : retenu / enrichi / remplacé / retiré / reporté / non validé / ouvert.  
4. Absence code ≠ retrait volontaire.  
5. Particularités d’espace uniquement si décision documentée (sinon divergence d’implémentation).  
6. Norme et implémentation séparées (corps vs annexe A du référentiel).

---

## 4. Nombre d’entrées recensées par domaine

| Domaine | Entrées `### ID` | Notes |
|---|---:|---|
| 1 Identité | 3 | IDN |
| 2 Données | 6 | DON |
| 3 Arborescence | 15 | ARB |
| 4 Tactile | 10 | TAC |
| 5 Biens | 4 | BIE |
| 6 Stock | 2 | STO |
| 7 À acheter | 2 | ACH |
| 8 Actions | 7 | ACT |
| 9 Relations | 5 | REL |
| 10 Fiches / sélecteurs | 4 | FIC |
| 11 Objectifs / précisions | 2 | OBJ |
| 12 Rappels | 6 | RAP |
| 13 Recherche / historique | 2 | REC |
| 14 Icônes / linguistique | 3 | ICO+LIN |
| 15 Chromatique | 5 + table 21 | CHR-01 table |
| 16 Navigation | 3 | NAV |
| 17 Persistance | 3 | SAU |
| 18 Paramètres | 1 | PAR |
| 19 Démarrage | 2 | DEM |
| 20 Invariants | 4 | INV |
| 21 Retraits/reports | 18 lignes | RET/REP/OUV |
| **Total nominatif** | **~90** | + 21 harmonies + matrices |

Générateur : `tool/_gen_ref06_referentiel.py` + `tool/_ref06_entries.md` (reproductibilité documentaire).

---

## 5. Décisions remplacées, retirées, reportées

Voir référentiel §21 (RET-01…11, REP-01…05, OUV-01…02). Synthèse : recentrage rappels Actions ; projection ACT-02 ; report minutes ; cloche sans J0–J2 ; sélecteur V4-17 ; abandon Stock temporel V4-00 ; reports Windows/sync/onboarding/OCR/V4-06.

---

## 6. Contradictions documentaires

| ID | Contradiction | Arbitrage demandé |
|---|---|---|
| A1 | `invetory-v4.md` Partie II vs V4-05-C6 (rappel Stock) | Purger / archiver Partie II obsolète |
| A2 | Anciennes formulations « consultation sans effet » vs RAP-04-C1 | Aligner docs secondaires sur acquittement |
| A3 | Report « 1 jour » historique vs minutes C1 | Marquer historique uniquement |
| A4 | Contrat §4.6 note encore « panneau jours non conforme » alors que le code est en minutes | Actualiser la note du contrat (hors ce mandat) |
| A5 | Attente possible « paramètres temporels toujours visibles en fiche Action » vs norme C7 (activation swipe d’abord) | Trancher affordance / ordre de config |

---

## 7. Lacunes documentaires

| Lacune | Impact |
|---|---|
| Justifications historiques V1 non toujours explicitables entrée par entrée | Champ Justification parfois via référence V3 consolidée |
| Unicité noms emplacements | **OUVERT** (OUV-01) |
| Lecture page à page des 38+45 rapports V1/V2 | Couverture via références consolidées ; risque de détail V1 non remonté |
| Hex chrome complémentaires (hors dominante/accent/convergence) | Renvoi code + UX-03-C3 plutôt que recopie exhaustive de tous les rôles |
| Qualification physique | Hors mandat ; non rejouée |

---

## 8. Divergences constatées dans le code

Aucune divergence **élevant une absence d’implémentation au rang de nouvelle norme**.

| Zone | Nature | Traitement dans le référentiel |
|---|---|---|
| `+` / swipe / crayon branches Actions | Absent | Conforme RET-03 / ACT-02 — norme = absence |
| Temporalité fiche Action | Conditionnelle au rappel | Norme FIC-04 / RAP-06 ; signalée comme affordance possible (A5) |
| Compactage / icon-only | Différences inter-espaces | Matrice S documentée |
| Mentions blueprint Stock | Dette doc | A1 — pas modification de norme produit |

---

## 9. Analyse individualisée des anomalies signalées

| Anomalie | Analyse | Statut vs norme |
|---|---|---|
| Disparition commandes arbre Actions | `+` et swipe absents sur **branches** par décision ; présents sur **feuilles** | Conforme retraits |
| Disparition cloche Actions | N🔔 si rappel actif ; AppBar cloche toujours | Conforme C7 |
| Disparition paramètres temporels fiche | Présents si rappel ; absents avant activation | Conforme C7 ; arbitrage A5 si autre ordre voulu |
| Impossibilité configurer rappel | Mécanismes présents (swipe → trailing → fiche) | Non absents |
| Incohérences compactage | Path Actions / icon-only Achats / plein Biens | Particularités documentées |
| Disparition emplacements À acheter | Icon-only masque **titres**, pas les nœuds | Conforme V4-08-C2 |

---

## 10. Acquis à implémentation incertaine / partielle

| Acquis | Note |
|---|---|
| Découvrabilité activation rappel (swipe) | Intégré mais affordance non qualifiée ici |
| OEM splash = dominante | Best-effort (UX-03-C4) |
| Parcours SAF backup réel | Moteur présent ; qualification appareil hors mandat |
| Branches Actions « devenues inutiles » | OUV-02 |
| Unicité emplacements | OUV-01 |

---

## 11. Limites réelles du recensement

- Pas de tests, compilation, installation (contrainte mandat).  
- Pas de lecture exhaustive mot à mot de tous les rapports V1/V2.  
- Référentiel **opérable et structuré**, non une anthologie de 306 fichiers.  
- Ne déclare **ni** conformité applicative **ni** absence de régression.  
- Actualisation future : entrée par entrée après décision utilisateur.

---

## 12. Emplacement du référentiel permanent

```
docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md
```

Cohérent avec GOV-01 (documents directeurs permanents). Sources de génération : `tool/_ref06_entries.md`, `tool/_gen_ref06_referentiel.py`.

---

## 13. Verdict

| Dimension | Verdict |
|---|---|
| Exhaustivité documentaire | **Favorable sous réserves** — domaines mandatés couverts ; V1/V2 via consolidation, non page-à-page |
| Précision des définitions | **Favorable** — IDs stables, champs requis, seuils tactiles, paramètres composition |
| Couverture mécanismes transversaux | **Favorable** — arbre, tactile, chrome, rappels, backup, navigation |
| Couverture interdépendances | **Favorable** — matrice + table relations |
| Traçabilité des décisions | **Favorable** — refs + §21 RET/REP |
| Divergences d’implémentation | **Recensées** (annexe A) — sans régularisation normative |
| Incertitudes restantes | A1–A5 ; OUV-01/02 ; limites §11 |

**Conformité applicative / non-régression :** **non déclarées** (hors périmètre).

Aucun mandat V4-REF-07 ni autre engagé. Aucun commit.

**Arrêt** après livraison du référentiel permanent et du présent rapport.
