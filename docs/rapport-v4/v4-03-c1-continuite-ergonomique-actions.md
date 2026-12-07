# V4-03-C1 — Continuité ergonomique et création contextuelle des actions

**Date :** 5 décembre 2026  
**Nature :** correctif ergonomique · réutilisation des conventions arborescentes V3  
**Base :** V4-03 (`2.0.0+4099` / 6099 / SQLite 19 / sauvegarde données 5)  
**Version livrée :** `2.0.0+4100` · Motorola arm64 **6100**  
**Verdict :** **CONTINUITÉ ERGONOMIQUE RÉTABLIE — PRÊT POUR RÉCEPTION UTILISATEUR**

---

## 1. Observations utilisateur

- Apparence générale de l’arbre Actions : favorable.
- Parcours de création : à corriger.
- Attendu : retrouver les emplacements Biens dans Actions ; créer depuis l’arbre (triple clic, roulette, saisie inline) ; retrouver l’action sous son contexte ; modification selon les conventions existantes.
- Refusé : dialogues, infobulles, pages de création, grammaire parallèle.

---

## 2. Causes de la divergence ergonomique

V4-03 avait livré une projection **uniquement** pilotée par les actions persistées, et des parcours de création par **dialogues** (`action_dialogs.dart`) + état vide à boutons. Cela rompait la grammaire V3 (triple clic, création rapide inline, roulette) et rendait les emplacements inaccessibles avant la première action.

---

## 3. Composants réutilisés

| Composant | Usage |
|---|---|
| `TreeGesturePolicy` | Délais triple clic / appui moyen |
| `InventoryCompactRoulette` | Sélection de cible Biens dans le contexte |
| `InventoryNodeLeading` / icônes | Continuité visuelle |
| Conventions clavier (IME done) | Confirmation sans bouton dédié |
| Fiche Biens existante | Entrée « Ajouter une action » → bascule Actions + inline |

Non fusionné avec `InventoryTreeScreen` (source de données différente) : réutilisation ciblée plutôt que duplication d’écran.

---

## 4. Correction de la projection

`ActionsTreeController` charge désormais la **hiérarchie Biens** (racines permanentes + enfants lazy), et y superpose les feuilles d’actions.

- Emplacements / biens visibles **sans** action préalable.
- Identités et relations Biens inchangées ; pas de table parallèle.
- Retrait de la dernière action : le contexte matériel **reste** accessible.
- Rename/move Biens suivis via rechargement des nœuds.

Contrats / blueprint actualisés (§3.2 / §5.2–5.3).

---

## 5. Parcours de création effectivement réalisés

1. **Triple clic** ou **`+`** sur un nœud matériel → ligne de création rapide inline.
2. Conteneur : roulette (contexte + enfants admissibles) + saisie d’intitulé.
3. Bien simple : cible fixée, saisie seule.
4. Confirmation clavier ; action sous la cible ; expansion du chemin.
5. **Depuis fiche Biens** : bascule vers Actions + même création inline (plus de dialogue titre).
6. **Contexte manquant** : créer d’abord dans Biens ; assistant combiné dialogué **retiré**.

Consultation : appui moyen sur une action → sous-ligne + crayon (renommage inline) / retrait. Confirmation de retrait conservée (dialogue de confirmation destructif existant, pas de création).

---

## 6. Mécanismes redondants retirés

- `lib/app/actions/action_dialogs.dart` (supprimé)
- État vide à boutons « Ajouter une action » / « Créer un bien puis une action »
- Menu overflow « Ajouter une action » (parcours dialogue)
- Callbacks `onCreateFromPicker` / `onCreateOnTarget` / `onCreateMissingContext`

Conservé côté domaine : `createActionWithNewGoodsContext` (transaction) pour intégrité éventuelle ; non exposé comme parcours UI parallèle.

---

## 7. Préservation des contrats métier

Schéma 19, table `actions`, origines objectif, sync objectif, gardes withdraw/delete, sauvegarde données 5 : **inchangés**. Tests domaine / backup Actions : OK.

---

## 8. Observations sur appareil

| Preuve | Statut |
|---|---|
| Installation `adb install -r` arm64 | **Success** · `versionCode=6100` |
| SQLite appareil | `user_version=19` · `integrity_check=ok` · `actions=0` |
| Contenu matériel sans action | Nœuds observés en base : `appartement`, `chambre de Joh`, `guitar`, `support` (+ racines) — projection désormais capable de les exposer |
| UI tactile parcours A–G | **Non observée** cette session (écran verrouillé `mDreamingLockscreen=true`) |
| Test automatisé projection | OK — emplacement visible sans action ; roulette contextuelle ; conservation après retrait d’action |

---

## 9. Fichiers modifiés

- `lib/app/actions/actions_tree_controller.dart` (réécrit)
- `lib/app/actions/actions_tree_screen.dart` (réécrit)
- `lib/app/actions/action_dialogs.dart` (**supprimé**)
- `lib/app/main_navigation_screen.dart`
- `lib/app/app_strings.dart`
- `docs/v4-contrats-actions-rappels.md`, `docs/invetory-v4.md`
- `test/app/actions/actions_tree_controller_test.dart` (**créé**)
- `pubspec.yaml` → `2.0.0+4100`

---

## 10. Version installée

| Élément | Valeur |
|---|---|
| Version | `2.0.0+4100` |
| versionCode Motorola | **6100** |
| APK | `dist/android/inventory-v4-03-c1-actions-2.0.0+4100-arm64-debug.apk` |
| Schéma / sauvegarde | 19 / format 2 · données 5 (inchangés) |

---

## 11. Limites restantes

- Parcours UI A–G à confirmer au doigt après déverrouillage.
- Création de bien manquant : uniquement via Biens (pas d’assistant combiné dans Actions) — signalé et documenté.
- Confirmation de retrait d’action : dialogue de confirmation conservé (opération destructive).
- Géométrie / guides hiérarchiques Actions restent plus sobres que Biens (appréciation visuelle V4-03 conservée).

---

## 12. Verdict

**CONTINUITÉ ERGONOMIQUE RÉTABLIE — PRÊT POUR RÉCEPTION UTILISATEUR.**

La divergence (projection vide + dialogues) est corrigée ; la grammaire de création rapide V3 est rétablie dans Actions ; les contrats métier sont préservés ; l’APK 6100 est installé. La réception utilisateur sur appareil déverrouillé reste nécessaire pour valider les parcours tactiles complets.

**Fin du mandat V4-03-C1. V4-04 non démarré.**
