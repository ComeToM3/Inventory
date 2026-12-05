# V3-ARCH-04-C1 — Finalisation de l’assainissement et suppression des mécanismes résiduels

**Date :** 4 décembre 2026  
**Base :** V3-ARCH-04 (`2.0.0+4092` / 6092)  
**Livré :** `2.0.0+4094` → Motorola **6094**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

---

## 1. Résumé exécutif

Les bulles descriptives de l’arborescence provenaient encore de wrappers `Tooltip` / `IconButton.tooltip` (hérité de C3 qui avait seulement remplacé le texte « Ajouter dans &lt;titre&gt; » par « Ajouter »). Ces mécanismes sont **retirés** dans les trois espaces ; les libellés passent par `Semantics` uniquement.

`unit_cost_cents` est **supprimé** (schéma Drift **18**). Une régression FK de la tentative v17 (`REFERENCES nodes_old_v16`) a été **démontrée, corrigée et réparée** (v18). Inventaire personnel : `user_version=18`, `foreign_key_check` vide, **28** nœuds, Σ Biens **5 645 $**.

Application rouverte sur Motorola (Biens visible). Réception gestuelle complète au doigt : à valider.

---

## 2. Origine exacte des bulles descriptives

| Source | Emplacement | Contenu typique |
|---|---|---|
| `Tooltip` autour de `_TrailingCircleButton` | Colonne `+` (contenants / emplacements) | « Ajouter » (depuis C3) |
| `IconButton(tooltip: …)` | Crayon sous-ligne, actions de balayage | « Modifier », « Renommer », etc. |
| `Tooltip` sur `_ValuationEditButton` | Édition valorisation inline | « Enregistrer » / « Annuler » |

Aucun `Tooltip` ne répétait plus le **titre** de la ligne après C3, mais le **mécanisme** restait : un maintien ~500 ms sur la colonne d’action (hors `Listener` du corps) affichait une bulle au lieu de ne rien faire / de laisser le geste au corps de ligne.

Stock et À acheter sont particulièrement exposés : nombreux contenants avec `+`, donc maintien fréquent sur la colonne action.

---

## 3. Persistance malgré les corrections précédentes

V3-STAB-01-C3 a **changé le message** (`addInside(displayName)` → `AppStrings.add`) sans **retirer** le `Tooltip`. ARCH-04 a retiré `show_advanced` mais n’a pas traité les infobulles d’arbre. D’où la persistance observée par l’utilisateur.

---

## 4. Mécanismes définitivement supprimés

- Wrappers `Tooltip` de `_TrailingCircleButton` (paramètre remplacé par `semanticsLabel`).
- `IconButton.tooltip` du crayon d’arbre → bouton sans Tooltip + `Semantics`.
- `Tooltip` des boutons de valorisation inline → `Semantics`.
- `IconButton.tooltip` des actions de balayage → `InkWell` + `Semantics`.
- Chaînes mortes `addInside` / `addRootLocationTooltip`.
- Colonne SQLite / modèle / engine `unit_cost_cents`.
- Fonction morte `inventorySearchValuationBadgeStock`.

---

## 5. Résidus techniques supplémentaires identifiés

| Résidu | Traitement |
|---|---|
| `Tooltip` arbre / swipe / crayon | Supprimé (ci-dessus) |
| `unit_cost_cents` toujours NULL | Supprimé (schéma 17→18) |
| `addInside` / tooltip racine | Supprimés |
| `inventorySearchValuationBadgeStock` | Supprimée (aucun appelant) |
| Export JSON `description` / `show_advanced` / catégories vides | **Conservé** (contrat données 4) — voir §7 |
| Tooltips hors arbre (Settings, fiche, navigation) | Hors constat utilisateur ; non touchés |

---

## 6. Traitement de `unit_cost_cents`, `stock_unit`, `condition`

| Élément | Constat | Décision |
|---|---|---|
| `unit_cost_cents` | 0 valeur non nulle sur inventaire perso ; engine toujours `NULL` depuis M2.1-C ; aucune UI | **Supprimé** (rebuild `nodes` + réparation FK enfants) |
| `stock_unit` | Sentinelle `'niveau'` + CHECK Stock + `stock_movements.unit` | **Conservé** — information / invariant technique Stock |
| `condition` | Affiché encore sur fiche retirée ; valeur historique possible | **Conservé** |

---

## 7. Décision concernant le contrat de sauvegarde

**Conservé : data schema 4** (forme JSON avec `description: null`, `show_advanced: false`, tableaux de catégories vides, `unit_cost_cents: null`).

Raisons :

- Contrat déjà publié ; un schéma 5 exigerait versionnement + matrice de lecture 1–5 + tests d’intégrité dédiés.
- La lecture ignore déjà les structures obsolètes à l’import.
- Complexité disproportionnée pour C1 (focus bulles + résidus démontrés).

**Réserve utilisateur :** autoriser ultérieurement un **backup data schema 5** nettoyé (sans ces clés) tout en gardant la lecture 1–4.

---

## 8. Anomalies historiques

| Situation | Qualification |
|---|---|
| Tests `parentRequired` | **Fixtures obsolètes** : créent des emplacements sans `ensurePermanentRoot` / `parentId`. Invariant métier actuel = parent obligatoire hors racines permanentes. Pas une régression ARCH-04/C1. Socle tests → V3-ARCH-05. |
| « friteuse » `parent_id` NULL | **Comportement intentionnel** : besoin `to_buy` en statut `acquired` (CHECK : `parent_id IS NULL`). Existe aussi un bien `goods` « Friteuse » actif sous Appartement. Pas une violation. |

---

## 9. Modifications du schéma

| Version | Changement |
|---|---|
| 17 | Rebuild `nodes` sans `unit_cost_cents` |
| 18 | Rebuild `stock_movements` / `purchase_events` / `node_documents` pour retargeter les FK vers `nodes` (SQLite retargete vers `nodes_old_v16` après `ALTER RENAME`) |

Incident : l’install **6093** a appliqué v17 seule → `foreign_key_check` non vide → écran « inventaire non vérifié ». **6094** + migration v18 (et réparation contrôlée de la copie locale) rétablissent l’intégrité.

---

## 10. Informations préservées

Identifiants, hiérarchie, valorisations (5 645 $), quantités / niveaux Stock, objectifs, historiques / `stock_movements` (15), acquisitions, icônes, médias/docs, barcode / achat, `condition`, `stock_unit`.

---

## 11. Vérifications techniques

| Preuve | Résultat |
|---|---|
| `flutter analyze lib` | No issues |
| `inventory_database_test` (schéma 18, v15→18, v17→18 FK) | OK |
| `backup_arch04_sanitation_test` | OK |
| Grep arbre : plus de `Tooltip(` actif | OK (reste le nom de paramètre sémantique `tooltip:` sur `_ValuationEditButton`) |
| Base perso après réparation | `user_version=18`, FK 0, integrity ok, 28 nœuds |

---

## 12. Résultats fonctionnels observés

| Parcours | Preuve | Résultat |
|---|---|---|
| Ouverture Biens | Capture `arch04-c1-tree.png` | Arbre visible, total 5 645 $ |
| Maintien zone `+` | Capture après hold ADB | **Aucune** bulle « Ajouter » / « Ajouter dans … » |
| Stock / À acheter | Navigation ADB | Ouverture des onglets |
| Appui moyen / crayon / balayage / drag | — | **Non validés au doigt** (réception utilisateur) |
| Code vs bulle | Analyse widgets | Mécanisme Tooltip retiré de l’arbre |

---

## 13. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`, `inventory_inline_sheet.dart`, `app_strings.dart`, `inventory_ui.dart`
- `lib/core/database/inventory_database.dart` (+ `.g.dart`)
- `lib/core/domain/inventory_engine.dart`, `inventory_models.dart`
- `lib/core/backup/backup_data_writer.dart`, `backup_snapshot_reader.dart`
- `test/core/database/inventory_database_test.dart`
- `pubspec.yaml` → `2.0.0+4094`
- `docs/rapport-v3/v3-arch-04-c1-finalisation-assainissement.md`
- APK : `dist/android/Inventory-v3-arch-04-c1-debug-arm64.apk`

---

## 14. Version compilée et installée

| Étape | Résultat |
|---|---|
| Build | `flutter build apk --debug --split-per-abi --target-platform=android-arm64` |
| versionName / versionCode | 2.0.0 / **6094** |
| Appareil | `moto_g24_power` `192.168.0.51:36111` |
| `adb install -r` | Success (6093 → 6094) |
| Désinstall / wipe | Aucun |
| Réparation données | Migration v18 appliquée sur copie isolée de la base perso, puis remplacement `files/inventory.sqlite` via `run-as` (même transform que l’app) après blocage FK v17 |

---

## 15. Éléments encore conservés et justification

| Élément | Raison d’être actuelle |
|---|---|
| `stock_unit` | Invariant Stock + ledger |
| `condition` | Info historique / fiche retirée |
| Forme backup schéma 4 | Compatibilité formats publiés |
| Tooltips hors arbre (fiche, nav) | Hors constat ; non abandonnés globalement |
| Architecture d’interaction arbre | Destinée à V3-ARCH-03 |

---

## 16. Réserves nécessitant une décision utilisateur

1. Validation physique complète (appui moyen, crayon, balayages, créations) dans les **trois** espaces.
2. Éventuel **backup data schema 5** sans clés obsolètes.
3. Portée des tooltips hors arbre (fiche création, barre d’actions) si le même principe doit s’y appliquer.

---

## 17. Verdict de préparation pour V3-ARCH-03

Assainissement des bulles d’arbre et de `unit_cost_cents` **terminé côté code**. Base perso **saine (18)**. L’architecture d’interaction peut être consolidée (Option C) sans dépendre de Tooltip / `show_advanced` / `unit_cost_cents`.

### EN ATTENTE DE VALIDATION UTILISATEUR
