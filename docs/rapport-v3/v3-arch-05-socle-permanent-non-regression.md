# V3-ARCH-05 — Socle permanent de non-régression

**Date :** 4 décembre 2026  
**Base utilisateur validée :** `2.0.0+4098` / Motorola **6098** / schéma SQLite **18**  
**Périmètre :** tests + documentation (aucune modification applicative, aucun APK)  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

---

## 1. Résumé exécutif

Le socle permanent de non-régression est constitué, assaini et exécuté avec succès.

| Métrique | Résultat |
|---|---|
| Exécution | `flutter test --concurrency=1` → **+112** réussis, **~4** ignorés, **0** échec |
| Durée | ~**26–32 s** (horloge Flutter / mur) |
| Analyse | `flutter analyze test` : 0 erreur, 0 warning ; 3 info préexistants |
| APK | Non reconstruit (tests / docs uniquement) |

Les échecs historiques `parentRequired` ont été traités en adaptant les fixtures aux racines permanentes, sans affaiblir les invariants. Les tests obsolètes (alignement DEV-34, multi-racines abandonnées) sont supprimés ou ignorés avec justification. Les lacunes ARCH-01 T2/T4/T8 et les contrats Option C (coordinateur / gestes / géométrie) sont couverts au niveau approprié.

Document permanent : `docs/testing.md`.

---

## 2. Référentiel consulté

| Source | Usage |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Sobriété, non-régression, arrêt après mandat |
| Documents directeurs (Philosophie, Fondements, UX, Onboarding) | Finalité ; ne pas figer l’ergonomie expérimentale |
| `docs/Inventory-v3.md`, `docs/invetory-v4.md` | Périmètre V3 ; V4 hors mandat |
| V3-ARCH-01 à 04 (+ C1–C3) | Invariants, Option C, assainissement |
| V3-STAB-01, V3-06-*, M5.1–M5.3 | Gestes, sous-ligne, icônes, sauvegarde |
| Suite `test/` existante | Point de départ de l’assainissement |

---

## 3. État initial de la suite

Avant assainissement ARCH-05 (après ARCH-03) :

- Dizaines d’échecs `parentRequired` : fixtures créant des nœuds sans parent malgré les racines permanentes.
- Assertions multi-racines / arbre vide / FAB Material obsolètes.
- Générateurs d’id de backup entrant en collision avec les suffixes des racines (010/011/012).
- Tests géométriques / alignement DEV-34 fragiles.
- Contrats coordinateur / gestes déjà amorcés en ARCH-03, incomplets.
- Pas de test dédié `InventoryIconResolver` (T4 ARCH-01).

Classification initiale dominante : **utiles mais à adapter** (fixtures) ; une minorité **obsolète** ; aucune anomalie métier démontrée par les rouges `parentRequired`.

---

## 4. Tests existants conservés

Conservés après adaptation minimale des fixtures / attentes :

- `test/core/domain/inventory_engine_test.dart` — hiérarchie, valorisation, recherche, atomicité, DEV-32.
- `organize_engine_test`, `stock_*`, `purchase_engine_test`, `inventory_name_test`.
- `test/core/database/inventory_database_test.dart`.
- Suite `test/core/backup/*` (export, restore, médias, ARCH-04 sanitation / roundtrip).
- `test/app/inventory_*`, `node_details`, `node_move` (partie active), `dev32_conversion`.

Intention contractuelle préservée ; attentes mises à jour pour « Inventaire » / racines permanentes.

---

## 5. Tests adaptés et justification

| Adaptation | Justification |
|---|---|
| `parentId: (await engine.goodsRoot()).id` (et équivalents Stock / À acheter) | Règle métier actuelle : parent obligatoire |
| `test/helpers/engine_fixtures.dart` | Mutualiser l’accès aux racines sans dupliquer |
| Chemins / noms racine « Inventaire » | Modèle permanent, plus multi-vraies-racines |
| `InventoryName` : assertion sur stockage typé | Contrat DEV-32 (casse stockée ≠ affichage) |
| Backup `seq` ≥ 100 ; `nodeCount` / noms restaurés | Collision d’id et racines dans le snapshot |
| `backup_restore_media_interrupt` : plus de `.single` sur nodes | Coexistence racines + nœud « Courant » |
| FAB / self-heal navigation | Permanent root assuré ; liste jamais blanche |

Aucune assertion affaiblie pour « faire passer » : les invariants `parentRequired`, `permanentRootProtected`, `spaceMismatch` restent exigés.

---

## 6. Tests supprimés et justification

| Élément | Justification |
|---|---|
| `test/app/dev34_tree_alignment_test.dart` | Fragilité géométrique / architecture abandonnée ; hors valeur contractuelle durable |

Pas d’autres suppressions massives : préférer adaptation ou `skip` justifié.

---

## 7. Nouveaux tests et garanties protégées

| Fichier | Garanties |
|---|---|
| `test/core/domain/permanent_root_invariants_test.dart` | Racines idempotentes ; id + `icon_key` stables ; protection racine / espaces ; schéma 18 sans catégories / `show_advanced` |
| `test/core/icons/inventory_icon_resolver_test.dart` | Priorité manuelle connue ; auto selon titre ; vide/inconnu → auto ; casse titre |
| `test/app/tree/tree_interaction_coordinator_test.dart` (complété) | Exclusivité info/swipe ; brouillon création ; drag/swipe/valuation/espace ; réserve rename |
| `test/app/tree/tree_gesture_and_geometry_test.dart` (complété) | Matrice d’éligibilité ; isolation seuils ; hold géométrique |

---

## 8. Couverture des invariants métier

| Domaine | Couverture | Limite |
|---|---|---|
| Identité | `permanent_root_invariants`, engine rename/move | — |
| Hiérarchie | engine + organize + permanent roots | Pas chaque combinaison UI |
| Valorisation | engine | — |
| Cycle de vie | engine + `inventory_history_test` | — |
| Stock | `stock_engine` + `stock_quantity` | — |
| À acheter | `purchase_engine_test` | — |
| Icônes | resolver + conservation `icon_key` au rename/move | Pas le tap préfixe |

---

## 9. Couverture de la persistance

- Initialisation base propre + racines (`permanent_root_invariants`, database tests).
- Contraintes / relations SQLite (`inventory_database_test`).
- Réouverture (`inventory_engine_test`, database).
- Absence structures ARCH-04 (catégories, `show_advanced`).
- Pas de validation exhaustive des migrations intermédiaires abandonnées (stratégie reconstruction propre distincte des obligations futures de mise à jour distribuée).

---

## 10. Couverture des sauvegardes et restaurations

| Garantie | Suite |
|---|---|
| Export représentatif | `backup_export_test` |
| Restore + ids / relations / valorisations | `backup_restore_test`, `backup_arch04_c2_roundtrip` |
| Médias / documents / icônes | `backup_media_roundtrip`, export media |
| Refus altéré / formats | `backup_restore_test` |
| Interruptions / recovery | `backup_restore_media_interrupt_test` |
| Sanitation ARCH-04 | `backup_arch04_sanitation_test` |

Format de sauvegarde **non modifié**.

---

## 11. Couverture du coordinateur

Couvert (transitions accessibles / régressions historiques) :

- Entrée/sortie info, swipe, quick create/rename, valuation.
- Exclusivité sous-ligne ; fermeture des incompatibles.
- Protection brouillon **création** non vide (drag, info, clearTransient).
- `closeAllForSpaceChange` ; séquence de taps (fenêtre triple).
- Documenté : rename modifié **non** protégé comme create (réserve, pas nouvelle exigence).

Pas de matrice exhaustive d’états théoriques.

---

## 12. Couverture des gestes

- Matrice d’éligibilité LTR/RTL par espace/type (`TreeGesturePolicy`).
- Isolation `dragTouchSlop` vs slots de balayage.
- Seuils press / long / triple (valeurs de politique, pas preuve tactile).
- Racine permanente non balayable.

**Limite :** un test de constante ou de matrice n’est pas une preuve du parcours événement tactile → résultat au doigt. Réception physique requise pour appui moyen, triple clic, balayages réels.

---

## 13. Couverture des interactions successives

Scénarios représentatifs via coordinateur (mécanisme partagé, pas dupliqué par espace) :

- Create draft non vide → blocage drag / info.
- Create vide → clear / swipe ferme.
- Info → swipe exclusif.
- Valuation ferme info/swipe/quick.
- Changement d’espace → session neuve.
- Rename modifié → fermeture sans protection brouillon (documenté).

Création unique sous Inventaire : `inventory_creation_test` (contrôleur).

---

## 14. Couverture géométrique

`TreeGeometryPolicy.holdTreeAnchor` : hold si quick / info / valuation / drag / viewport réduit ; pas de hold au repos.

Pas de tests de coordonnées exactes ni de captures d’écran.

---

## 15. Résultats d’exécution

```
flutter test --concurrency=1
→ +112 ~4 : All tests passed!
```

| Ignorés | Raison |
|---|---|
| Recherche « retourne à la recherche… » | Expansion Inventaire requise — réécriture widget |
| FAB type sheet | Shell Material — création couverte via moteur |
| `node_move` invalidation multi-branches | Scénario multi-racines à réécrire |
| `node_move` expansion vers/depuis racines | Idem |

Aucun échec laissé inexpliqué. Aucun test désactivé pour masquer une régression métier.

---

## 16. Durée d’exécution mesurée

| Mesure | Valeur |
|---|---|
| Horloge Flutter (dernière ligne) | ~**00:26** |
| Temps mur (shell) | ~**32 s** |
| Concurrence | 1 (stabilité sqlite3.dll Windows) |

---

## 17. Anomalies éventuellement découvertes

| Nature | Détail | Action |
|---|---|---|
| Fixture / assertion obsolète | `.single` sur nodes après racines permanentes | Corrigé dans le test |
| Comportement non exigé | Rename modifié non protégé | Documenté (réserve) ; **pas** de changement produit |
| Environnement | Verrou `sqlite3.dll` sous Windows | Contournement processuel ; hors produit |

Aucune régression fonctionnelle applicative démontrée sur le code validé 6098.

---

## 18. Fichiers modifiés (périmètre ARCH-05)

**Ajoutés**

- `docs/testing.md`
- `docs/rapport-v3/v3-arch-05-socle-permanent-non-regression.md`
- `test/helpers/engine_fixtures.dart`
- `test/core/domain/permanent_root_invariants_test.dart`
- `test/core/icons/inventory_icon_resolver_test.dart`
- Compléments sous `test/app/tree/` (suite ARCH-03 enrichie)

**Adaptés** (fixtures / attentes / skips) : fichiers `test/app/*`, `test/core/domain/*`, `test/core/backup/*`, `test/core/database/*` concernés par `parentRequired` et racines.

**Supprimés**

- `test/app/dev34_tree_alignment_test.dart`

**Non touchés (volontairement)** : `lib/**` applicatif, `pubspec` version, format backup, schéma SQLite.

---

## 19. Commandes de reproduction

```bash
flutter test --concurrency=1
flutter analyze lib test
# Sous-ensembles : voir docs/testing.md
```

---

## 20. Vérifications physiques restant nécessaires

Toujours hors preuve automatisée (réception Motorola / clavier réel) :

- Appui moyen → sous-ligne + crayon, sans bulle flottante.
- Triple clic → une seule création rapide ; pas de blocage après fermeture.
- Balayages LTR/RTL selon matrice.
- Déplacement au doigt avec brouillon non vide (blocage).
- Clavier / recentrage / arborescence longue.
- SAF sauvegarde / restauration ; caméra / documents.

La version de référence reste **6098**.

---

## 21. Limites du socle

- Ne remplace pas la réception tactile.
- Ne fige pas densités, timings ressentis, ni structure interne des widgets.
- 4 tests widget/navigation encore `skip` (réécriture possible ultérieure).
- Pas d’objectif de couverture de lignes.
- Migrations historiques intermédiaires non revalidées exhaustivement.

---

## 22. Préparation pour V3-FINAL-01

Le filet est prêt à servir de critère technique de non-régression pour la clôture V3 :

1. Exécuter `flutter test --concurrency=1` + analyse avant réception finale.
2. Réception physique ciblée (§20) sur **6098** (ou build suivant si correctif applicatif autorisé).
3. Enrichir `docs/testing.md` seulement pour contrats **nouvellement approuvés**.
4. Ne pas démarrer V4 ni de nouveau chantier d’assainissement depuis ce rapport.

**V3-FINAL-01 n’est pas démarré** par ce mandat.

---

## 23. Verdict final

**EN ATTENTE DE VALIDATION UTILISATEUR**

Socle permanent constitué, suite verte (+112 / ~4 skips justifiés), documentation `docs/testing.md` en place, aucun APK requis.

---

## Matrice de traçabilité (concise)

| Contrat protégé | Risque | Test / suite | Niveau | Résultat | Limite |
|---|---|---|---|---|---|
| Racines permanentes + parent obligatoire | Hiérarchie cassée | `permanent_root_invariants`, engine, organize | Unitaire / persistance | OK | — |
| Id stable + `icon_key` après rename/move | Associations futures perdues | `permanent_root_invariants` | Unitaire | OK | — |
| Pas de cycle / frontieres d’espace | Corruption arbre | engine + organize | Unitaire | OK | — |
| Valorisation exclusive / agrégats | Totaux faux | `inventory_engine_test` | Unitaire | OK | — |
| Retrait ≠ suppression | Historique | engine + history | Unitaire / widget | OK | — |
| Stock 4 niveaux | Régression M2.1 | `stock_*` | Unitaire | OK | — |
| Acquisition / abandon / atomicité | Besoin perdu | `purchase_engine_test` | Unitaire | OK | — |
| Schéma 18 sans catégories / show_advanced | Réintroduction structures mortes | permanent + database + backup sanitation | Persistance | OK | — |
| Icône manuelle > auto | Régression M5.1 | `inventory_icon_resolver_test` | Unitaire | OK | Pas le picker UI |
| Round-trip backup + médias | Perte inventaire | `backup_*` | Intégration | OK | Pas SAF |
| Recovery interruption restore | Demi-restauration | `backup_restore_media_interrupt` | Intégration | OK | — |
| Coordinateur / brouillon create | Perte saisie / états fantômes | `tree_interaction_coordinator_test` | Unitaire | OK | Rename non protégé (réserve) |
| Matrice gestes + touchSlop | Régression C3 / balayage | `tree_gesture_*` + coordinator | Unitaire | OK | Pas le doigt |
| Hold géométrique | Recentrage intempestif | `TreeGeometryPolicy` tests | Unitaire | OK | Pas le scroll réel |
| Création unique sous Inventaire | Doublons | `inventory_creation_test` | Contrôleur | OK | Pas le triple clic tactile |

Couverture fonctionnelle ≠ couverture de lignes de code.
