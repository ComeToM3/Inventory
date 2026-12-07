# V4-03-C4 — Continuité fonctionnelle intégrale du socle arborescent

**Date :** 5 décembre 2026  
**Nature :** correctif de continuité fonctionnelle (socle arborescent Actions)  
**Base :** V4-03-C3 (`2.0.0+4102` / 6102)  
**Version livrée :** `2.0.0+4103` · Motorola arm64 **6103** · SQLite **19** · sauvegarde données **5**  
**Verdict :** **CONTINUITÉ FONCTIONNELLE ARBORESCENTE RÉTABLIE — PRÊTE POUR RÉCEPTION UTILISATEUR**

---

## 1. Causes démontrées

| Anomalie observée | Cause |
|---|---|
| Pas de centrage initial | `ListView` plat sans `TreeRestingAlign` / viewport de repos |
| `+` → roulette | `onAddAction` branchait sur `_openLocationRoulette` (C2 avait fusionné `+` et triple) |
| Balayages inopérants | Shell scroll non verrouillé ; pas de clés de ligne ; pas de physique Biens ; swipe limité aux feuilles mais sans lock scroll |
| Appui soutenu inopérant | Aucun `LongPressDraggable` ; holds ≥ medium traités comme info/ignore sans infrastructure longue |

C3 avait mutualisé des **composants** (guides, trailing, swipe row) sans porter le **contrat d’écran** (centrage, `+`≠triple, lock scroll, long-press).

---

## 2. Cartographie du contrat arborescent

| Capacité | Comportement de référence | Mécanisme commun | Spécialisation Actions | Preuve observable | Statut |
|---|---|---|---|---|---|
| Présentation / guides | Indent 22, connexions | `TreeHierarchy*` | Icône drapeau sur feuilles | Code partagé | OK |
| Centrage arbre court | Centre au repos, ancre stable | `TreeRestingAlign` + viewport | Même shell | Installé 6103 | À recevoir |
| Défilement / ancre | Scroll volontaire ; hold si interaction | `TreeGeometryPolicy` + lock | Idem | Code | À recevoir |
| Expansion | Tap simple (délai triple) | Session `_ix` + timer | Sur branches projetées | Code | OK C2 |
| Triple clic | Création rapide inline | `_ix` + openQuickCreate | Roulette (C2) | Code | OK |
| Bouton `+` | Fiche complète | `onOpenFullCreate` → Navigator | `ActionCreationScreen` | Code | À recevoir |
| Appui moyen | Sous-ligne | `_ix.toggleInfo` | Feuilles action seulement | Code | OK |
| Appui soutenu | Mécanique long-press | `LongPressDraggable` delay | `maxSimultaneousDrags: 0` — pas de move métier | Code | Infra OK ; métier ouvert |
| Balayage LTR | Panneaux rename/delete | `TreeSwipeRow` + `_ix` | Rename + delete action | Code | À recevoir |
| Création rapide | Inline, confirm/cancel | Session quick | Roulette | Code C2 | OK |
| Création complète | Fiche | Navigator Actions | Cible + intention | Code | À recevoir |
| Sous-ligne / crayon | Info + edit | Strip + trailing | Crayon → fiche | Code | À recevoir |
| Clavier | Sur rename / fiche | Focus rename ; fiche title | Pas de clavier en roulette | Code | OK |
| Coordination | Session unique | `TreeInteractionCoordinator` | Pas de drag métier | Code | OK |

---

## 3. Capacités manquantes (avant C4)

- Shell géométrique commun (centrage / hold).
- Distinction `+` / triple clic.
- Navigator + fiche Actions.
- Lock scroll pendant swipe / press arm.
- Infrastructure long-press.

---

## 4. Corrections réalisées

1. Extraction `TreeRestingAlign` ; Biens et Actions l’utilisent.
2. Shell Actions aligné Biens : `LayoutBuilder` + `SingleChildScrollView` + `ConstrainedBox` + `TreeRestingAlign` + lock scroll.
3. `+` → `ActionCreationScreen` (cible + intention) via Navigator dédié Actions.
4. Triple clic conserve la roulette C2.
5. Swipe : clés de ligne, lock scroll, seuil settle `/2`, touchSlop non gonflé autour du swipe.
6. `LongPressDraggable` présent (haptic) ; déplacement métier **non autorisé** (arbitrage ouvert).
7. Crayon sous-ligne → fiche d’édition ; swipe rename reste rapide.

---

## 5. Composants

| Action | Élément |
|---|---|
| Extrait | `lib/app/tree/tree_resting_align.dart` |
| Nouveau | `lib/app/actions/action_creation_screen.dart` |
| Adapté | `actions_tree_screen.dart`, `main_navigation_screen.dart`, `actions_tree_controller.dart` (`title` optionnel) |
| Docs | UX §2 bis ; blueprint ; contrats ; ce rapport |

---

## 6. Duplications retirées

- Layout ListView parallèle Actions.
- Branchement `+` → roulette.
- Classes privées `_RestingTreeAlign` Biens (remplacées par le module partagé).

---

## 7. Spécialisations métier justifiées

- Contenu création rapide = roulette.
- Swipe Actions = rename + delete (pas objectifs / achat).
- Pas d’info sheet Biens sur les branches projetées.
- Pas de drag-and-drop matériel ni de reparentage d’action.

---

## 8. Décisions métier ouvertes

1. **Conséquence d’un appui soutenu réussi dans Actions** (réordonner des actions ? déplacer une action vers un autre bien ?) — infrastructure présente, exécution métier non autorisée.
2. Champs supplémentaires de fiche au-delà de cible + intention — non définis ; non inventés.

---

## 9. Vérifications

| Vérification | Résultat |
|---|---|
| `flutter analyze` (périmètre) | OK (info mineure style éventuelle) |
| Tests Actions / tree / engine | OK |
| APK arm64 | Compilé |
| `adb install -r` | Success |
| versionCode | **6103** |
| SQLite user_version | **19** |
| Activity resumed | Oui |
| Parcours tactiles 1–12 | **Non rejoués au doigt** — réception utilisateur |

---

## 10. Régressions recherchées

- Projection C2 (emplacements / biens sans action / roulette).
- Biens centrage via même `TreeRestingAlign`.
- Schéma / données préservés (`install -r`).

---

## 11. Version

| Élément | Valeur |
|---|---|
| `pubspec` | `2.0.0+4103` |
| APK | `dist/android/inventory-v4-03-c4-continuite-arborescence-2.0.0+4103-arm64-debug.apk` |
| Motorola | **6103** |

---

## 12. Limites

- Validation tactile des 12 parcours : réception utilisateur.
- Conséquence métier du long-press Actions : ouverte (§8).
- Listener press inline Biens non migré vers `TreeRowPressDetector` (risque hors anomalie Actions) — Actions utilise le détecteur partagé.

---

## 13. Verdict

**CONTINUITÉ FONCTIONNELLE ARBORESCENTE RÉTABLIE — PRÊTE POUR RÉCEPTION UTILISATEUR.**

Implémenté · compilé · testé · installé · non observé tactilement · réception en attente.

Arrêt. Pas de commit. Pas de V4-04.
