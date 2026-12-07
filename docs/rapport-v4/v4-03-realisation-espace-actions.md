# V4-03 — Réalisation et intégration de l’espace Actions

**Date :** 5 décembre 2026  
**Nature :** implémentation · intégration · vérifications ciblées · installation Android  
**Spécification :** `docs/v4-contrats-actions-rappels.md`  
**Blueprint :** `docs/invetory-v4.md`  
**Version livrée :** `2.0.0+4099` · Motorola arm64 **6099** · SQLite **19** · sauvegarde format **2** / données **5**  
**Verdict :** **ESPACE ACTIONS IMPLÉMENTÉ — PRÊT POUR RÉCEPTION UTILISATEUR**

---

## 1. Résumé exécutif

L’espace **Actions** est intégré comme quatrième destination de navigation. Les intentions sont persistées dans la table `actions` (schéma 19), projetées en arbre dérivé des chemins Biens, synchronisées avec les objectifs Vendre/Donner/Réparer selon les arbitrages approuvés, protégées par intégrité domaine + SQLite `ON DELETE RESTRICT`, et incluses dans la sauvegarde (données 5).

Aucun rappel, aucune notification Android, aucune cloche. Les parcours métier durables sont couverts par des tests automatisés. L’APK arm64 a été installé sur le Motorola de référence (`adb install -r`). Observation appareil : navigation à quatre onglets, état vide Actions, sélecteur de cible. Les parcours UI complets A–I restent à confirmer par réception utilisateur.

---

## 2. Référentiel consulté

- `.cursor/rules/inventory-engineering.mdc`
- `docs/invetory-v4.md`, `docs/v4-contrats-actions-rappels.md`, `docs/Inventory-v3.md`, `docs/testing.md`
- Documents directeurs permanents
- Rapports V4-00-C1, V4-01, V4-02 (V4-00 initial = historique)
- Composants : `InventoryEngine`, Drift, backup, `MainNavigationScreen`, fiches, arbre Option C

---

## 3. Arbitrages V4-02 consolidés

Approuvés et réalisés :

| Décision | Effet |
|---|---|
| Changement / retour à Aucun | Retirer l’action d’`origin` objectif précédente ; créer la nouvelle si besoin. Pas de détachement (O1 écarté). |
| Retrait manuel d’une action d’origine objectif | Conserver l’objectif ; ne pas recréer au démarrage / refresh / écriture sans changement d’objectif. |
| Attribution identique | Pas de doublon ni de recréation. |

Spécification et blueprint mis à jour en place. Rapport V4-02 laissé historique.

---

## 4. État initial pertinent

Base V3 : trois espaces, schéma 18, sauvegarde données 4, `2.0.0+4098` / 6098. Pas d’espace Actions. Objectifs V3 présents sans actions associées.

---

## 5. Architecture retenue et responsabilités

| Couche | Rôle |
|---|---|
| `InventoryActions` (Drift) | Persistance |
| `InventoryEngine` | CRUD actions, sync objectifs, gardes sous-arbre, création combinée |
| `ActionsTreeController` | Projection hiérarchique dérivée |
| `ActionsTreeScreen` + dialogues | Présentation / création / renommage / retrait |
| Backup codec / payload / writer / reader | Schéma données 5 |
| `MainNavigationScreen` | 4ᵉ onglet + orchestration création |

Pas de 4ᵉ `InventorySpace` SQLite. Pas de bibliothèque d’état nouvelle. Pas d’abstractions rappels.

---

## 6. Composants réutilisés, adaptés et créés

**Réutilisés :** icônes de ligne, chemins `getPath`, création / objectifs Biens, messages d’erreur, backup transactionnel, navigation.

**Adaptés :** `MainNavigationScreen`, fiche Biens (`onCreateAction`), messages withdraw/delete, tests schéma / export.

**Créés :** `lib/core/domain/action_models.dart`, `lib/app/actions/*`, tests `actions_engine_test`, `backup_actions_roundtrip_test`.

---

## 7. Modèle de persistance effectivement réalisé

Table `actions` (schéma Drift **19**) :

| Colonne | Rôle |
|---|---|
| `id` | Identité stable |
| `inventory_id` | Inventaire |
| `target_node_id` | Cible Biens (FK composite `ON DELETE RESTRICT`) |
| `title` | Intitulé |
| `origin` | `manual` \| `objective_sell` \| `objective_donate` \| `objective_repair` |
| `created_at` / `updated_at` | Techniques (audit / backup) |

Pas de date métier, échéance, priorité, statut. Table `reminders` **non** introduite.

Upgrade développement : reconstruction propre (politique V3-ARCH-04-C2). Documentée : base Motorola recréée en schéma 19 au premier lancement post-install.

---

## 8. Projection hiérarchique

`ActionsTreeController` charge les actions, résout `getPath` par cible, fusionne les ancêtres, ignore la racine permanente lorsqu’un contexte plus profond existe. Branches sans action absentes. Rename/move Biens suivis sans seconde hiérarchie.

---

## 9. Parcours de création et de modification

| Parcours | Réalisation |
|---|---|
| Actions, contexte connu | `+` / appui long sur branche → saisie titre |
| Actions, contexte inconnu | Sélecteur Biens + titre |
| Actions vide | CTA « Ajouter une action » / « Créer un bien puis une action » |
| Depuis fiche Biens | Bouton « Ajouter une action » |
| Contexte manquant | Dialogue combiné (transaction `createActionWithNewGoodsContext`) |
| Consultation / rename | Édition inline feuille |
| Retrait | Confirmation + delete intention |

---

## 10. Intégration des objectifs

Portée moteur : `createNode` (objectif initial) et `updateAndOptionallyMove` / `updateItemObjective` (fiche + balayage RTL). Sync uniquement si la valeur d’objectif change. Anti-doublon par `origin`. Actions manuelles indépendantes même à titre identique. Renommage d’une action objectif conserve `origin`.

**Anciennes sauvegardes / objectifs V3 :** pas de création rétroactive massive au démarrage. Une restauration peut légitimement présenter un objectif sans action correspondante (ex. après retrait manuel). Aucun chantier de migration disproportionné.

---

## 11. Protections d’intégrité

Avant `withdrawItem` / `deleteNodePermanently` : `_requireNoActionsInSubtree`. Message UI : `nodeHasActionsError`. Pas de retrait automatique des intentions pour contourner.

---

## 12. Sauvegarde et restauration

`backupDataSchemaVersion = 5` (+ liste `actions`). Validation des associations avant remplacement. Projection non sauvegardée. Round-trip testé (objectif sans action d’origine + action manuelle conservés).

---

## 13. Continuité avec V3

Quatre destinations ; pas de cinquième. Interactions Biens/Stock/À acheter préservées dans le périmètre modifié. Analyse ciblée sans erreur. Pas de preuve exhaustive de non-régression UI tactile hors observation partielle.

---

## 14. Tests et vérifications techniques

| Suite | Résultat |
|---|---|
| `test/core/domain/actions_engine_test.dart` | OK (association, objectifs, gardes, création combinée) |
| `test/core/backup/backup_actions_roundtrip_test.dart` | OK |
| `test/core/backup/backup_export_test.dart` | OK (clé `actions`) |
| `test/core/database/inventory_database_test.dart` | OK (schéma 19 + table `actions`) |
| `test/core/domain/inventory_engine_test.dart` | OK (échantillon régression) |
| `flutter analyze` (périmètre Actions) | Aucun problème |

---

## 15. Parcours réellement observés

| Parcours | Statut | Preuve |
|---|---|---|
| A — Première action (UI bout-en-bout) | **Partiel** | État vide + sélecteur observés ; création complète non rejouée au doigt |
| B — Plusieurs intentions | **Testé** (domaine) | Non observé UI |
| C — Continuité rename/move | **Testé** (contrat projection / chemins) | Non observé UI |
| D — Création depuis Biens | **Implémenté** | Non observé UI |
| E — Contexte absent | **Testé** (transaction) | Non observé UI |
| F — Objectifs | **Testé** (domaine) | Non observé UI |
| G — Protection | **Testé** (domaine) | Non observé UI |
| H — Persistance / sauvegarde | **Testé** + DB appareil schéma 19 | Round-trip isolé ; redémarrage app non rejoué après création |
| I — Continuité ergonomique | **Partiel** | 4 onglets + Biens vides observés |

Captures : `dist/android/v4-03-screen1.png`, `v4-03-screen-actions.png`, `v4-03-screen-picker.png`.

---

## 16. Compilation, version et installation

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4099` |
| Build | `flutter build apk --debug --split-per-abi` |
| APK | `dist/android/inventory-v4-03-actions-2.0.0+4099-arm64-debug.apk` |
| Appareil | Motorola moto g24 power `192.168.0.51:36111` |
| Install | `adb install -r` → **Success** |
| `dumpsys` | `versionCode=6099` · `versionName=2.0.0` |
| Base appareil | `user_version=19`, table `actions`, `integrity_check=ok`, 3 racines permanentes, 0 actions (reconstruction propre) |

Note : l’APK « fat » sans split échoue en downgrade face à 6098 ; l’install Motorola exige l’APK **arm64** (offset ABI +2000).

---

## 17. Fichiers modifiés

**Nouveaux :** `lib/core/domain/action_models.dart`, `lib/app/actions/action_dialogs.dart`, `actions_tree_controller.dart`, `actions_tree_screen.dart`, `test/core/domain/actions_engine_test.dart`, `test/core/backup/backup_actions_roundtrip_test.dart`, le présent rapport.

**Modifiés (principaux) :** `inventory_database.dart` (+ `.g.dart`), `inventory_engine.dart`, `inventory_exception.dart`, backup (`contract`, `codec`, `payload`, `writer`, `reader`, `candidate`, `restorer`), `main_navigation_screen.dart`, `inventory_creation_screen.dart`, `inventory_tree_screen.dart`, `app_strings.dart`, `pubspec.yaml`, `docs/v4-contrats-actions-rappels.md`, `docs/invetory-v4.md`, `docs/testing.md`, tests schéma / export.

---

## 18. Limites et anomalies éventuelles

- Reconstruction propre schéma 18 → 19 : données locales Inventory réinitialisées sur l’appareil de développement (politique déjà autorisée).
- UI Actions volontairement plus sobre que l’arbre Option C complet (pas de balayages valorisation / déplacement d’action).
- Parcours UI A–I non tous démontrés au doigt dans cette session.
- `promptNewGoodsAndAction` : si la cible choisie est une feuille, le parent contenant est dérivé ; annulation avant confirmation ne persiste rien.

---

## 19. Réserves transmises à V4-04

Conservées sans traitement :

- Accessibilité réelle de l’ancrage `calledAt` depuis l’API publique du plugin
- Alignement des fréquences personnalisées sur le premier intervalle complet
- Continuité des reports ponctuels hors application
- Correspondance stable et sans collision entre identifiants métier et Android
- Multiplicité des rappels hors Stock
- Fréquences par défaut et présélections
- Modalités du report
- Heure privilégiée du matin
- Traitement du rappel d’un besoin acquis ou abandonné
- Preuve de livraison et de récurrence sur appareil réel

`flutter_local_notifications` non installé. Manifeste notifications non modifié. Pas de planificateur provisoire.

---

## 20. Verdict

**ESPACE ACTIONS IMPLÉMENTÉ — PRÊT POUR RÉCEPTION UTILISATEUR.**

Justification : contrats V4-02 (objectifs consolidés) implémentés ; persistance 19 ; navigation Actions ; projection ; sauvegarde 5 ; tests métier et backup verts ; APK 4099/6099 compilé et installé ; observation partielle cohérente sur appareil. La réception utilisateur sur l’application réelle reste nécessaire pour valider les parcours UI complets.

**Fin du mandat V4-03. V4-04 non démarré.**
