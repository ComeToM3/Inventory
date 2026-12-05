# V4-02 — Contrats, modèle actions et rappels

**Date :** 5 décembre 2026  
**Nature :** conception et spécification — aucune implémentation  
**Spécification durable :** `docs/v4-contrats-actions-rappels.md`  
**Verdict :** **CONTRATS ET MODÈLE ÉTABLIS SOUS RÉSERVES**

---

## 1. Résumé exécutif

Les actions sont des intentions liées aux nœuds Biens ; leur arbre est une **projection dérivée**, sans copie matérielle. Les rappels sont transversaux, distincts des actions, avec fréquence en jours et activation volontaire. La suspension Stock se **dérive** du niveau nul.

La réserve V4-01 sur la récurrence sans ouverture d’app est levée au plan documentaire : le receveur natif de `flutter_local_notifications` rappelle `scheduleNextNotification` sans Dart. Stratégie adaptée : récurrence inexacte du plugin (quotidien / hebdomadaire / durée en jours), réconciliée depuis SQLite — pas une alarme ponctuelle unique.

Les détails UX (presets, heure du matin, report) et quelques arbitrages produit restent ouverts sans bloquer V4-03.

---

## 2. Référentiel consulté

C1, V4-01, `invetory-v4.md`, `Inventory-v3.md`, `testing.md`, schéma Drift 18, `InventoryEngine` (objectifs, withdraw, delete), `revealNode`, documents directeurs. Sources plugin : `ScheduledNotificationReceiver` / `scheduleNextNotification` (flutter_local_notifications). Rapport V4-00 : historique seulement.

---

## 3. Fondations

Réutiliser nœuds, chemins, moteur (gardes + crochet objectifs), arbre Option C, backup. Ajouter tables `actions` / `reminders`, projection Actions, `ReminderPolicy`, `ReminderScheduler`. Ne pas fourrer la planification OS dans le moteur.

---

## 4. Contrats des actions

Association obligatoire ; multi-actions par nœud ; sans rappel possible ; retrait = delete intention + rappel ; pas d’états Accompli/Abandonné. Champs minimaux : id, cible, titre, origin, timestamps. Détail : spécification §3.

---

## 5. Hiérarchie recommandée

**Projection dérivée** retenue. Rename/move gratuits ; branches vides absentes ; pas de seconde vérité. Écarté : hiérarchie persistante dupliquée.

---

## 6. Objectifs

Création immédiate Vendre/Donner/Réparer, sans rappel, anti-doublon par `origin`. **OUVERT** : sort si objectif retiré — recommandation **détacher** (O1), non destructif.

---

## 7. Intégrité

RESTRICT sur cibles d’actions ; refus withdraw/delete sur sous-arbre porteur d’actions ; pas de cascade destructive des intentions. Rappels d’action en CASCADE avec l’action.

---

## 8. Contrats des rappels

Cible nœud ou action ; `interval_days` ; `enabled` ; `anchor_at` / `snooze_until` internes. Un rappel par produit Stock. Recommandation : un rappel par cible partout. Acquisition/abandon À acheter : supprimer le rappel du besoin (recommandation).

---

## 9. Récurrence et report

Premier avis après un intervalle complet, au matin local. Grille sans rafale. Report = `snooze_until`, cases sautées si besoin. Changement de fréquence = nouvelle ancre. Détail : spécification §§4.5–4.6.

---

## 10. Continuité sans ouverture

Adaptation ciblée de V4-01 (pas de nouvelle étude globale) : enchaînement natif du plugin après chaque tir. Cas 7 jours → récurrence hebdomadaire matin. Autres N → `periodicallyShowWithDuration`. Mutations métier → réconciliation. Boot/restore → rebuild depuis SQLite.

---

## 11. Stock

Niveau 0 ⇒ non planifiable, `enabled` intact. Retour > 0 et `enabled` ⇒ nouvel intervalle complet. Pas de colonne suspension parallèle.

---

## 12. Modèle relationnel

Voir spécification §6 : `actions` + `reminders` avec `node_id` XOR `action_id`. Non appliqué au SQLite courant.

---

## 13. Architecture

`ReminderPolicy` (domaine pur) · persistance Drift · `ReminderScheduler` (infra) · projection arbre · UI cloche/navigation plus tard. Un mécanisme de rappel pour les quatre espaces.

---

## 14. Réconciliation

Ciblée au quotidien ; globale après boot/restore/fuseau. Domaine prioritaire si l’OS échoue.

---

## 15. Persistance et sauvegarde

`actions` et `reminders` dans le payload dès leur introduction (données backup probablement 5). États OS exclus. V4-07 = réception, pas découverte du contrat.

---

## 16. Décisions ouvertes

Spécification §10. Aucune n’impose de geler V4-03 si O1 et la projection dérivée sont acceptés. V4-04 nécessite défaut de fréquence et forme de report pour l’UI.

---

## 17. Mandats suivants

V4-03 actions · V4-04 rappels+OS · V4-05 cloche · V4-07 backup. Plan inchangé. V4-06 hors chemin critique.

---

## 18. Critères d’acceptation

Spécification §12 — invariants métier, preuve de reprogrammation native, parcours Motorola.

---

## 19. Documents modifiés

| Fichier | Action |
|---|---|
| `docs/v4-contrats-actions-rappels.md` | Créé — spécification durable |
| `docs/rapport-v4/v4-02-contrats-modele-actions-rappels.md` | Créé |
| `docs/invetory-v4.md` | Pointeur / état V4-02 |

---

## 20. Limites

Pas d’implémentation ni d’essai appareil. La continuité hors process repose sur le comportement **documenté dans le code source du plugin**, à confirmer en V4-04 sur Motorola. L’alignement « matin » pour des intervalles autres que 1 et 7 jours passe par la grille `calledAt` du plugin — acceptable sous le contrat inexact.

---

## 21. Verdict

### **CONTRATS ET MODÈLE ÉTABLIS SOUS RÉSERVES**

Les contrats sont suffisamment précis pour valider la conception et ouvrir ensuite V4-03. Les réserves sont des OUVERT produit/UX et la preuve appareil de la chaîne native — non une incertitude technologique bloquante de conception.

**Arrêt.** Pas de V4-03 sans réception et autorisation.
