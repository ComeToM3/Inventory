# V4-REF-05 — Vérification cumulative des acquis et qualification de non-régression

**Date :** 17 décembre 2026  
**Identifiant :** `v4-ref-05` (mandat reçu : vérification cumulative / non-régression)  
**Base produit examinée :** working tree post **V4-UX-04** · `pubspec` `2.0.0+6196` · dernière install connue Motorola **`versionCode=14199`** (2026-12-16)  
**Nature :** audit indépendant — **aucun** nouveau développement fonctionnel  

---

## 1. Références historiques exploitées

| Famille | Documents |
|---|---|
| Directeurs | `Inventory-Philosophy.md`, `Inventory-UX-Principles.md` (§2 bis), fondements, onboarding |
| Version / contrats | `docs/invetory-v4.md`, `docs/Inventory-v3.md`, `docs/v4-contrats-actions-rappels.md`, `docs/testing.md` |
| Dernier développement | `v4-ux-04-harmonisation-espaces-arborescents.md` (+ annexes `_v4-ux-04/`) |
| Chaîne chromatique | `v4-ux-01`…`v4-ux-03-c4` |
| Actions | `v4-act-02`…`v4-act-07`, `v4-11*`, `v4-12*` |
| Rappels | `v4-rap-04-c1`…`c8`, `v4-05-c6` |
| Sélecteurs | `v4-14*`, `v4-17` |
| Gouvernance | `v4-ref-01`…`v4-ref-04`, `.cursor/rules/inventory-engineering.mdc` |
| Preuves UX-04 antérieures | captures Minéral / Nocturne quatre espaces (16 déc. 2026) |

La reconstitution privilégie la **dernière validation explicite** d’un acquis ; un rapport plus ancien n’est pas traité comme exigence encore en vigueur s’il a été remplacé.

---

## 2. Acquis en vigueur identifiés (synthèse)

Inventaire détaillé ~138 items (reconstitution documentaire). Synthèse par domaine :

| Domaine | Acquis attendus (extrait) | Dernière ancre |
|---|---|---|
| Socle arborescent × 4 espaces | `lib/app/tree/*` mutualisé ; Biens référence ; particularités Stock / À acheter / Actions | UX Principles §2 bis, **UX-04** |
| Chromatique | 21 harmonies ; densité 60 % · fusion 11 % · convergence 51–79 % ; AppBar = nav = dominante ; miroir launch | UX-02, UX-03, UX-03-C4 |
| Actions | Projection sous parent ; FAB ; sœur triple-clic ; indicateur vert fiche ; notes | ACT-02…07 |
| Rappels | Actions uniquement ; report **minutes** même jour ; cloche sans plafond J2 ; notifs Android C3–C8 | RAP-04, C6 |
| Valorisation / Stock / Achats | Valeurs Biens ; 5 niveaux Stock ; acquisition/abandon | V3/V4 contrats |
| Sélecteurs | `InventoryHierarchyStepSelector` ; dropdown legacy retiré | V4-17 |
| Backup | Format 2 / données **10** ; SQLite **25** | RAP-04-C2 |
| Navigation | 4 onglets ; cloche AppBar ; session par espace | UX-04, RAP-01 |

### Retraits / remplacements volontaires (ne pas réintroduire)

| Retiré | Remplacé / motif | Ancre |
|---|---|---|
| Bien comme niveau Actions | Projection sous parent | ACT-02 |
| `+` ligne / roulette biens sur Actions | FAB + sœur | ACT-06 |
| Rappel direct nœud | Actions seulement | V4-05-C6 |
| Report jours/semaines | Minutes intra-journée | RAP-04-C1 |
| Cloche J0–J2 | Dus non acquittés sans plafond d’âge | RAP-04-C1 |
| Dropdown position | Sélecteur pas-à-pas | V4-17 |

### Contradictions documentaires → arbitrage utilisateur

| # | Contradiction | État code actuel | Décision demandée |
|---|---|---|---|
| A1 | `invetory-v4.md` conserve des mentions « suspension Stock / un rappel Stock » alors que **V4-05-C6** recentre les rappels sur Actions (le même blueprint dit aussi « remplacées par C6 ») | `reminderEligible` → **false** pour tout nœud ; moteur refuse cible nœud configurable | Mettre à jour / archiver les passages Partie II obsolètes du blueprint ? |
| A2 | Anciennes formulations « consultation sans effet métier » vs **RAP-04-C1** (fiche ouverte = acquittement) | Code aligné C1 | Purger les formulations résiduelles dans docs secondaires ? |
| A3 | Blueprint historique « report défaut 1 jour » vs C1 minutes | UI/moteur : presets **5/10/15/30/60** min | Confirmer doc blueprint comme historique uniquement |

Ces points sont des **dettes documentaires**, pas des régressions code démontrées.

---

## 3. Vérifications réalisées

### 3.1 Documentaire

- Reconstitution chronologique des acquis / retraits / remplacements (ci-dessus).  
- Croisement avec le dernier rapport **UX-04** et les contrats rappels/actions.

### 3.2 Statique (code)

Audit ciblé post-UX-04 + acquis critiques — **tous PRÉSENTS** (échantillon) :

| Contrôle | Preuve |
|---|---|
| Clés Y Actions nues | `actions_tree_screen.dart` `_rowKeyFor(node.id)` / `action.id` |
| `minRowHeight` / Zone C Actions | usages `TreeHierarchy.minRowHeight` |
| `TreeZoneLayout.computeEntries` + `nestBoost` | `tree_zone_surface.dart` + appel Actions |
| `TreeEmptyMessage` Biens + Actions | écrans arbre |
| Rappel via `_ix.openReminderEditor(..., isAction: true)` | Actions |
| Pas d’armement `pressArmed` Actions | commentaire + absence d’appel |
| `LaunchTheme` sans cycle mineral | `styles.xml` × 4 |
| 4 onglets + FAB Actions | `main_navigation_screen.dart` |
| Sœur triple-clic | chemin `_confirmSisterCreate` |
| Indicateur non consulté | `TreeUnconsultedIndicator` + `awaitingSheetConsultation` |
| Sélecteur position | `InventoryParentField` → `InventoryHierarchyStepSelector` |
| Report minutes 5/10/15/30/60 | `ReminderDefaults.snoozePresetMinutes` |
| Rappels nœud non éligibles UI | `TreeGesturePolicy.reminderEligible => false` |
| Backup données 10 / schéma 25 | `backup_contract.dart`, `inventory_database.dart` |
| 21 harmonies | `ChromaticHarmonyId` + `ChromaticHarmony.all` |
| Composition 0.60 / 0.11 / 0.51–0.79 | `AppearanceDefaults` |
| AppBar = NavigationBar = dominante | `app_theme.dart` |
| Miroir launch Dart+Kotlin | `HarmonyLaunchCache` |
| `toBuyIconOnly` | préservé |
| Cloche AppBar | `BellRemindersDrawer` |

### 3.3 Automatisée

| Suite | Résultat | Niveau |
|---|---|---|
| `test/app/tree/` + `test/app/appearance/` + actions + rappels + backup + ACT-05/06/07 + unicité | **123/123** | *testé* |
| engine + purchase + permanent roots + sélecteur parent | **31/31** | *testé* |
| **Total session** | **154/154** | *testé* |

### 3.4 Physique (Motorola)

| Tentative | Résultat |
|---|---|
| `adb devices` (17 déc. 2026, session actuelle) | **Aucun appareil connecté** |
| Requalification live des 4 espaces / gestes / cloche / backup UI | **Non réalisée** |
| Preuves UX-04 du 16 déc. (Minéral + Nocturne, 4 espaces, `14199`, `firstInstallTime` préservé) | Conservées en annexe — **historiques**, non rejouées aujourd’hui |

---

## 4. Régressions constatées

**Aucune régression fonctionnelle non autorisée démontrée** entre l’état attendu reconstitué et le code / les tests de cette session.

Écarts restants classés :

| Nature | Traitement |
|---|---|
| Particularités métier (icon-only À acheter, path/FAB/no-drag Actions…) | Attendues — non régressions |
| Contradictions blueprint / contrats (A1–A3) | **Arbitrage documentaire** — pas de correction code |
| Acquis non rejoués sur appareil aujourd’hui | Limite de qualification — pas une preuve d’absence |

---

## 5. Corrections effectuées

**Aucune.** Aucune divergence code avérée n’a justifié un rétablissement dans ce mandat.

Dernier développement conforme (**UX-04**) **préservé**.

---

## 6. Preuves de rétablissement

Sans objet (pas de correction).

---

## 7. Acquis non vérifiés / limites

| Limite | Impact |
|---|---|
| Appareil Motorola **absent** | Pas de preuve *observé* / *installé* du jour |
| Gestes (expand ancré, balayages, triple-clic, drag Biens, roulettes) | Non rejoués physiquement |
| Cycle rappel complet (notif Android, Consulter/Reporter/Vu, alarme exacte) | Couvert *testé* moteur/policy ; pas *observé* OS |
| Sauvegarde / restauration bout-en-bout UI | Roundtrip *testé* ; pas *observé* fichier réel utilisateur |
| 21 harmonies × 4 espaces | Non exhaustif (preuve composition + tests chrome) |
| Données utilisateur live | Non inspectées (appareil offline) |

Une compilation ou une suite verte **ne prouve pas** à elle seule la conformité ergonomique cumulative.

---

## 8. Arbitrages nécessaires

1. **A1** — Harmoniser `docs/invetory-v4.md` (mentions Stock / cloche J0–J2 / report 1 jour) avec les contrats **C6 / RAP-04-C1** (ou marquer explicitement ces passages comme historiques).  
2. **A2** — Confirmer que toutes les références « consultation sans effet » peuvent être retirées au profit de l’acquittement C1.  
3. **Requalification physique** dès reconnexion Motorola : 4 espaces, ancrage Actions, cloche, une nocturne, un parcours rappel notif — pour lever les limites §7.

---

## 9. Verdict de non-régression

| Dimension | Verdict |
|---|---|
| Cohérence documentaire → code (échantillon critique + post-UX-04) | **Favorable** |
| Non-régression automatisée (154 tests ciblés) | **Favorable** |
| Régressions avérées non résolues | **Aucune** |
| Conformité cumulative **complète** (tous acquis *observés*) | **Non déclarée** — appareil indisponible ; nombreux acquis hors preuve physique du jour |
| Données / dernier développement | **Préservés** (pas de modification destructive ; UX-04 intact) |

**Verdict global :** non-régression **favorable sous réserves** — favorable sur le périmètre documentaire + statique + automatisé ; **insuffisant** pour une conformité cumulative complète faute de qualification physique contemporaine.

Aucun commit. Aucun nouveau développement engagé.

**Arrêt** après livraison du présent rapport.
