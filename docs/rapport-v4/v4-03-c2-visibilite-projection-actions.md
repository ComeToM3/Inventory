# V4-03-C2 — Projection et création rapide des actions

**Date :** 5 décembre 2026  
**Nature :** correctif de conformité fonctionnelle (visibilité + création rapide)  
**Base :** V4-03-C1 (`2.0.0+4100` / 6100)  
**Version livrée :** `2.0.0+4101` · Motorola arm64 **6101** · SQLite **19** · sauvegarde données **5**  
**Verdict :** **PROJECTION ET CRÉATION RAPIDE ACTIONS CONFORMES — PRÊTES POUR RÉCEPTION UTILISATEUR**

---

## 1. Causes

V4-03-C1 affichait **tous** les biens dans Actions et exigeait une **saisie d’intitulé** lors de la création rapide. Cela contredisait le parcours demandé : emplacements comme points d’entrée ; biens sans action hors projection mais disponibles en roulette ; triple clic = roulette seule ; confirmation = action immédiate.

---

## 2. Corrections

### Projection

- Emplacements toujours projetables.
- Biens / contenants projetés seulement s’ils portent une action (ou sont ancêtres d’un chemin d’action).
- Roulette : enfants matériels réels (`item` / `item_container`) via `getChildren`, hors filtre de projection.

### Création rapide

- Triple clic / `+` sur emplacement → ligne **roulette uniquement** (pas de TextField, pas de focus clavier).
- Confirmation (`✓`) / annulation (`×`) : conventions existantes.
- Action créée avec `title` = nom stocké du bien (référence de présentation minimale).
- Enrichissement ultérieur : appui moyen → sous-ligne → crayon (renommage).

### Retrait

- Dernière action retirée ⇒ le bien quitte la projection ; l’emplacement reste ; le bien reste dans Biens et dans la roulette.

---

## 3. Composants réutilisés

`InventoryCompactRoulette`, `TreeGesturePolicy` (triple / medium), icônes de ligne, messages d’erreur, confirmation destructive de retrait. Pas de nouvelle grammaire.

---

## 4. Mécanismes retirés

- Champ de saisie d’intitulé en création rapide Actions.
- Demande de focus clavier à l’ouverture de la création.
- Affichage systématique des biens sans action dans la projection.
- Inclusion de l’emplacement lui-même dans la roulette de création.

---

## 5. Contrats métier

Schéma 19, sauvegarde 5, objectifs, intégrité, multiplicité : **inchangés**. Titre initial = nom du bien ; identité d’action distincte préservée.

---

## 6. Vérifications

| Vérification | Résultat |
|---|---|
| `test/app/actions/actions_tree_controller_test.dart` | OK — emplacements visibles ; Guitare/Support/Manteau absents sans action ; roulette les propose ; création titre=`Guitare` ; retrait retire de la projection |
| `test/core/domain/actions_engine_test.dart` | OK |
| `flutter analyze` (Actions) | OK |
| Base appareil post-install | Schéma 19 intact ; nœuds `appartement` / `chambre de Joh` / `guitar` / `support` ; 0 action — prêts pour parcours 1–12 |
| Observation UI tactile | Non rejouée cette session — réception utilisateur requise |

---

## 7. Version installée

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4101` |
| APK | `dist/android/inventory-v4-03-c2-actions-2.0.0+4101-arm64-debug.apk` |
| Install | `adb install -r` → Success |
| `versionCode` | **6101** |
| Schéma appareil | 19 (inchangé) — données préservées |

---

## 8. Fichiers modifiés

- `lib/app/actions/actions_tree_controller.dart`
- `lib/app/actions/actions_tree_screen.dart`
- `test/app/actions/actions_tree_controller_test.dart`
- `docs/v4-contrats-actions-rappels.md`, `docs/invetory-v4.md`
- `pubspec.yaml`
- le présent rapport

---

## 9. Réserves

- Parcours tactiles 1–12 à confirmer au doigt sur Motorola.
- Plusieurs actions sur le même bien : titre initial identique au nom ; précision via crayon.
- `+` sur un bien déjà projeté recrée une action au nom du bien (multiplicité).

---

## 10. Verdict

**PROJECTION ET CRÉATION RAPIDE ACTIONS CONFORMES — PRÊTES POUR RÉCEPTION UTILISATEUR.**

**Fin V4-03-C2. V4-04 non démarré.**
