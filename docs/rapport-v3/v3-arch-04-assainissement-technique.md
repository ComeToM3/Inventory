# V3-ARCH-04 — Assainissement technique et simplification du modèle de données

**Date :** 4 décembre 2026  
**Nature :** réalisation (assainissement). Aucune évolution V4, aucune réorganisation d’interactions.  
**Base :** V3-ARCH-01, V3-ARCH-02, V3-STAB-01 / C1–C3, code `2.0.0+4091` → livré `2.0.0+4092`.  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

---

## 1. Résumé exécutif

Assainissement technique exécuté avant V3-ARCH-03.

- Mécanisme « informations avancées » retiré (UI, préférence, colonne, API).
- Tables `categories` / `node_categories` et colonnes `nodes.description` / `nodes.show_advanced` retirées du schéma courant (Drift **16**).
- Sauvegardes historiques : clés obsolètes acceptées puis ignorées ; forme JSON (`description`, `show_advanced`, tableaux de catégories vides) conservée pour compatibilité de format.
- Codes-barres, acquisitions, documents/médias, icônes, valorisations et hiérarchie **préservés**.
- Migration soustractive v15→v16 retenue (pas de reconstruction totale de base).
- Tests migration + test dédié export/restore ARCH-04 : OK. Analyse `lib` : OK. APK arm64 **6092** installé `adb install -r` sur Motorola. Base personnelle : `user_version=16`, `integrity_check=ok`, agrégat Biens **5 645 $** inchangé.

Réception tactile / parcours UI à valider par l’utilisateur.

---

## 2. Référentiel consulté

| Source | Usage |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Sobriété, préservation, arrêt après mandat |
| Documents directeurs (Philosophie, Fondements, UX, Onboarding) | Finalité ; pas de refonte UI |
| `docs/Inventory-v3.md`, `docs/invetory-v4.md` | Périmètre V3 / V4 hors mandat |
| V3-ARCH-01, V3-ARCH-02 | Cibles d’assainissement validées |
| V3-STAB-01, C1, C2, C3 | Non-régression comportementale |
| Rapports migrations SQLite / sauvegarde (V3-05-A et suite) | Conventions migration / restore |
| Code Drift, backup, settings, engine, strings | Exécution |

Aucun nouvel audit général.

---

## 3. État initial du code et du schéma

| Élément | Avant |
|---|---|
| `schemaVersion` | 15 |
| `nodes.show_advanced` | Colonne + API engine / modèles |
| `show_advanced_by_default` | Préférence + réglage Settings |
| `nodes.description` | Colonne toujours nulle depuis DEV-17 |
| `categories` / `node_categories` | Tables Drift, sans UI |
| Backup JSON données ≥ 3 | Exige `description`, `show_advanced`, tableaux catégories |
| Fiche | Déjà complète (mode avancé sans lecteur UI) |

---

## 4. Mécanismes obsolètes supprimés

| Mécanisme | Action |
|---|---|
| Option Settings « Afficher les informations avancées » | Supprimée |
| Texte explicatif associé | Supprimé |
| Préférence `show_advanced_by_default` | Non exportée ; purgée à la migration ; ignorée à l’import |
| Colonne `nodes.show_advanced` | DROP COLUMN (v16) |
| `updateShowAdvanced` / accesseurs | Retirés du domaine / UI |
| Tables catégories | DROP TABLE (v16) + retrait des tables Drift |
| Colonne `nodes.description` | DROP COLUMN (v16) |
| Chaînes / branches de rendu liées au mode avancé | Retirées |

---

## 5. Traitement des informations avancées

La fiche complète est le comportement normal. Aucune condition de rendu ne dépend plus de `show_advanced`.

Les champs métier jadis « avancés » (barcode, achat, photo, objectif, documents) **restent** dans le modèle et la fiche.

À la lecture d’une sauvegarde ancienne : `show_advanced` / `description` normalisés puis non persistés ; `show_advanced_by_default` filtré.

---

## 6. Code mort et chaînes inutilisées supprimés

- Settings : interrupteur + libellés avancés.
- Engine / modèles / contrôleur / création : API `showAdvanced`.
- Strings associées au mode avancé (et résidus UI barcode/achat hors parcours actifs, déjà sans référence).
- Écriture / lecture Drift des catégories.
- Validations backup candidat / restore : ne comparent plus les catégories rechargées (toujours vides après insert).

Pas de nettoyage stylistique généralisé. Pas de nouvelles abstractions.

---

## 7. Structures historiques examinées

Voir matrice § synthèse. Décisions ouvertes isolées : `condition` (affichage retiré encore utile), `unit_cost_cents` (toujours écrit `NULL`, colonne conservée).

---

## 8. Éléments conservés et justification

| Élément | Justification |
|---|---|
| `barcode_ref`, `purchase_*` | Valeur informationnelle (ARCH-02) |
| `node_documents`, médias, `photo_rel_path`, `icon_key` | Préservation documentaire / visuelle |
| `condition` | Encore exposé (fiche retirée) ; pas de perte |
| `stock_unit` | Sentinelle Stock active |
| `unit_cost_cents` | Colonne historique ; pas de UI ; conservation provisoire |
| Format backup `description`/`show_advanced`/`categories` | Contrat de lecture/écriture JSON, pas schéma live |
| Arborescence / gestes | Réservé à V3-ARCH-03 |

---

## 9. Schéma avant et après

### Avant (15) — écarts retirés

- Tables : `categories`, `node_categories`
- Colonnes `nodes` : `description`, `show_advanced`
- Préférence : `show_advanced_by_default`

### Après (16) — tables Drift

`inventories`, `nodes` (sans description/show_advanced), `local_verification_entries`, `restoration_journal_entries`, `stock_movements`, `purchase_events`, `app_preferences`, `node_documents`

Colonnes `nodes` conservées notamment : `space`, quantités/valorisations, `condition`, `stock_unit`, `unit_cost_cents`, `stock_reference`, to-buy, `sibling_order`, `barcode_ref`, `purchase_*`, `objective`, `photo_rel_path`, `icon_key`, statuts.

---

## 10. Stratégie de migration retenue

**Migration soustractive ciblée `_migrateToV16`** :

1. `ALTER TABLE nodes DROP COLUMN show_advanced` (si présent)
2. `ALTER TABLE nodes DROP COLUMN description` (si présent)
3. `DELETE` préférence `show_advanced_by_default`
4. `DROP TABLE` `node_categories`, `categories`

Chemin v1→v2 : CREATE historique de `nodes` (avec `description` + `container`) pour que les migrations intermédiaires restent valides ; v16 retire l’obsolescence en fin de chaîne.

Écarté : reconstruction totale de la base (disproportionnée ; données personnelles migrables in-place).

---

## 11. Compatibilité des sauvegardes

| Aspect | Comportement |
|---|---|
| Format / data schema | Inchangés (format 2 / données 4) |
| Export | Émet `description: null`, `show_advanced: false`, `categories`/`node_categories` vides ; n’exporte pas `show_advanced_by_default` |
| Import | Accepte catégories / drapeaux obsolètes ; ne les re-persiste pas |
| Vérif candidat / post-restore | Catégories rechargées toujours vides ; préférences hors `show_advanced_by_default` |

---

## 12. Informations préservées et transformations

Sur inventaire personnel Motorola après install + ouverture :

| Mesure | Valeur |
|---|---|
| `PRAGMA integrity_check` | `ok` |
| `PRAGMA user_version` | `16` |
| Nœuds | 28 |
| Inventaires | 1 |
| Documents | 0 |
| `show_advanced` / `description` | absents |
| `categories` / `node_categories` | absentes |
| `show_advanced_by_default` | 0 ligne |
| Colonnes achat / barcode / condition / stock / médias | présentes |
| Racines permanentes | 3 ids stables |
| Σ valorisation Biens actifs | **564 500** cents (**5 645 $**) — cohérent avec STAB-01-C3 |
| Espaces | goods 15 / stock 8 / to_buy 5 |

Transformations appliquées = uniquement suppressions approuvées (drapeaux / description / catégories).

---

## 13. Preuves d’intégrité des données

1. Tests `inventory_database_test` : v1→16, v6→16, schéma 16, v15→16.
2. Test `backup_arch04_sanitation_test` : export/restore avec drapeaux et catégories legacy ; barcode/achat conservés.
3. Extraction `adb exec-out run-as … cat files/inventory.sqlite` post-install : contrôles §12.

---

## 14. Tests existants exécutés

| Suite | Résultat |
|---|---|
| `test/core/database/inventory_database_test.dart` | **7/7 OK** |
| `test/core/backup/backup_arch04_sanitation_test.dart` | **OK** |
| Autres backup/export/restore / organize | Échecs préexistants `parentRequired` (créations sans racine permanente) — **hors régression ARCH-04** ; non « réparés » artificiellement |

---

## 15. Vérifications spécifiques à la migration

- v15 fixture avec `show_advanced`, `description`, catégories, préférence → absents après ouverture.
- v1 minimal → version 16, colonnes métier attendues présentes.
- Backup legacy avec `show_advanced: true` + catégorie → restore OK, colonnes absentes, achat/barcode OK.

---

## 16. Résultats fonctionnels observés

| Critère | Statut | Note |
|---|---|---|
| Ouverture application | Observé | `pid` actif après launch ; pas de FATAL dans le filtre logcat |
| Migration live → 16 | Observé | SQLite personnel |
| Agrégats / racines | Observé | 5 645 $ ; racines permanentes |
| Absence option avancées | Implémenté | Settings sans match |
| Trois espaces / arbre / fiche / crayon / export | Non rejoués au doigt | **À valider utilisateur** |
| Installation destructive | Non | `install -r` uniquement |

---

## 17. Fichiers modifiés (périmètre ARCH-04)

**Persistance / backup**

- `lib/core/database/inventory_database.dart` (+ `.g.dart`)
- `lib/core/backup/backup_data_writer.dart`
- `lib/core/backup/backup_snapshot_reader.dart`
- `lib/core/backup/backup_candidate.dart`
- `lib/core/backup/backup_restorer.dart`
- `lib/core/backup/backup_contract.dart` (commentaires / listes)

**Domaine / UI**

- `lib/core/domain/inventory_engine.dart`, `inventory_models.dart`
- `lib/app/settings_screen.dart`, `inventory_creation_screen.dart`, `inventory_tree_controller.dart`
- `lib/app/app_strings.dart` (et messages liés au mode avancé)

**Tests / version**

- `test/core/database/inventory_database_test.dart`
- `test/core/backup/backup_arch04_sanitation_test.dart` (nouveau)
- Ajustements mineurs fingerprints backup existants
- `pubspec.yaml` → `2.0.0+4092`

**Livrable**

- `docs/rapport-v3/v3-arch-04-assainissement-technique.md`
- `dist/android/Inventory-v3-arch-04-debug-arm64.apk`

---

## 18. Version compilée et installée

| Étape | Résultat |
|---|---|
| `flutter analyze lib` | No issues |
| `flutter build apk --debug --split-per-abi --target-platform=android-arm64` | OK |
| Artefact | `dist/android/Inventory-v3-arch-04-debug-arm64.apk` |
| `versionName` / `versionCode` | 2.0.0 / **6092** |
| Appareil | `moto_g24_power` (`192.168.0.51:36111`) |
| Avant | 6091 |
| `adb install -r` | **Success** |
| Après | **6092**, `lastUpdateTime=2026-12-04 14:13:41` |
| Signature | Debug inchangée (remplacement accepté) |
| Désinstall / wipe | Aucun |

---

## 19. Décisions utilisateur encore nécessaires

1. Validation physique des parcours §13 du mandat (espaces, sous-lignes, crayon, fiches, Stock, À acheter, export/restore manuel).
2. Conservation durable de `condition` et `unit_cost_cents` (provisoire ici) — arbitrage ultérieur possible sans bloquer ARCH-03.
3. Autorisation éventuelle de nettoyer les tests `parentRequired` préexistants (hors ARCH-04).

---

## 20. Limites et réserves

- Pas de campagne UI complète sur appareil (réception utilisateur).
- Tests backup historiques massifs encore rouge pour cause racine permanente — non introduit par ce mandat.
- Une ligne `to_buy` « friteuse » avec `parent_id` NULL préexistait ; non traitée ici.
- Documents personnels : 0 ligne `node_documents` sur cet inventaire ; colonnes/mécanismes préservés.

---

## 21. État de préparation pour V3-ARCH-03

Prêt côté modèle : schéma 16 sans mécanismes avancés/catégories, backups compatibles, données personnelles migrées.

V3-ARCH-03 peut démarrer la consolidation Option C (coordinateur d’interaction) **sans** dépendre de `show_advanced` ni des tables catégories.

Non entrepris ici : coordinateur, états d’arbre, gestes, pistes P1–P7.

---

## 22. Verdict final

**Implémenté** · **Compilé** · **Testé** (migration + backup ARCH-04) · **Installé** (6092) · **Observé** (ouverture + intégrité SQLite) · **Validé utilisateur** : non

### EN ATTENTE DE VALIDATION UTILISATEUR

---

## Matrice de synthèse

| Élément | Raison historique | Utilisation actuelle | Décision | Transformation | Données | Preuve |
|---|---|---|---|---|---|---|
| `show_advanced` / préférence / Settings | M4.1 section avancée | Aucun lecteur UI | **Supprimé** | DROP + purge code | Drapeaux perdus (sans info métier) | v15→16 ; Settings ; DB live |
| `description` | Ancien texte libre | Toujours null depuis DEV-17 | **Supprimé** | DROP COLUMN | Aucune perte utile | v15→16 ; PRAGMA live |
| `categories` / `node_categories` | Taxonomie abandonnée | Tables vides, pas d’UI | **Supprimé** | DROP TABLE | Associations vides | v15→16 ; sqlite_master |
| Backup champs obsolètes | Format publié | Compat lecture | **Transformé** (ignorés) | Filter insert / export false/null | N/A | `backup_arch04_sanitation_test` |
| `barcode_ref` / `purchase_*` | Fiche avancée / achat | Colonnes + éventuelle saisie | **Conservé** | Aucune | Préservées | Schéma live + test restore |
| Documents / médias / `icon_key` | M4.2 / M5.1 | Actifs | **Conservé** | Aucune | Préservés | Colonnes live ; 1 photo_ref |
| `condition` | Ancien détail | Affichage retiré | **Conservé** (provisoire) | Aucune | Préservée | Colonne + UI retirée |
| `stock_unit` | Unité Stock | Sentinelle | **Conservé** | Aucune | Préservée | Engine + schéma |
| `unit_cost_cents` | Coût unitaire | Toujours NULL en écriture | **Conservé** (provisoire) | Aucune | Préservée | Schéma |
| Arborescence / gestes | UX V3 | Actifs | **Reporté** ARCH-03 | Aucune | — | Hors périmètre |
| Tests `parentRequired` | Racine permanente | Fixtures obsolètes | **Reporté** | Aucune | — | Préexistant |

### Statuts

| Statut | Couverture |
|---|---|
| Implémenté | Assainissement code + schéma 16 |
| Compilé | APK arm64 6092 |
| Testé | Migrations DB + backup ARCH-04 ; analyze lib |
| Installé | Motorola `install -r` 6091→6092 |
| Observé | Processus vivant ; SQLite 16 / 5 645 $ |
| Validé utilisateur | **Non** |
