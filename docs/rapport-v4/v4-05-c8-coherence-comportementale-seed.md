# V4-05-C8 — Correctif de cohérence comportementale du seed

**Date :** 6 décembre 2026  
**Nature :** données uniquement — app C7 inchangée (`8125`)  
**Artefacts :** `dist/android/demo-v4-05-c8/`  
**Matrice / guide :** mis à jour (`v4-05-c8-matrice-…`, `v4-05-c8-guide-…`)

---

## 1. Incohérences relevées (seed initial C8)

| Situation | Problème |
|---|---|
| Détartrer **1 j** | Entretien mensuel forcé en harcèlement quotidien |
| Changer l’huile **10 j** | Vidange réelle = mois/années ; custom inventé pour le cycle trailing |
| Vérifier stock café **3 j** | Nag artificiel ; le niveau Stock suffit |
| Réparer / Ranger garage **3 j** | Intentions **ponctuelles** traitées comme entretien fréquent |
| Pneus **7 j** | Contrôle avant trajet, pas rituel hebdomadaire |
| Code-barres `DEMO-GUITARE` | Marqueur technique peu crédible |
| Voiture **2 500 $** | Sous-évaluation caricaturale pour une voiture utilisable |
| Contenant « Support » | Ambigu ; précisé « Support de guitare » |
| Confusion Huile Stock / huile moteur | Action renommée « Prendre rendez-vous vidange » |

---

## 2. Corrections

- **Ponctuel vs entretien** explicite dans titres, notes et cadences.
- Fréquences seed limitées à **7 / 14 / 30** jours (crédibles).
- Cloche = intentions en retard (sauvegarde oubliée, détartrage mensuel dû, projets, vidange…).
- Échéances ~J+2–3 via ancrage mensuel (pneus, nettoyage guitare) — sans cadence absurde.
- Report 2 j sur **Changer les cordes** (attente d’achat).
- **Vendre** reste Off 30 j (pause).
- **Ajuster le chevalet** sans rappel.
- Couverture naturelle conservée : 5 niveaux Stock, qty>1, 3 objectifs, action emplacement, notes, snooze, Off, multi-actions.
- Capacités **1 j / 3 j / custom 10 j** : **documentées comme non forcées** (matrice §5).

Génération : `actions=13` · `reminders=12` · `bell=5` · intervalles `{7,14,30}` · `.invbackup` **36 125** o.

---

## 3. Motorola — restauration effective (6 déc. 2026 ~19:29)

| Étape | Statut |
|---|---|
| App C7 | **8125** · `firstInstallTime` 2026-11-25 · **pas** de réinstall |
| Sauvegarde perso | `motorola-personal-before-c8.sqlite` + `…-before-c8-restore.sqlite` |
| SQLite seed appliqué | `files/inventory.sqlite` = démo C8 corrigée (163 840 o) |
| Prefs schedules | vidés puis **réconciliés** au lancement |
| Schedules OS | **11** entrées action-only · intervalles **{7,14,30}** |
| Alarmes `ACTION_FIRE` | présentes (matinées calendaires) |
| UI Biens | Support de guitare · Livres ×3 · Voiture **4 500 $** · Bureau/Chaise |
| UI Actions | Détartrer **30** · Cordes **7** · Nettoyer **30** · pas de « stock café » / « Changer l’huile » |
| Cloche app | Vidange, Détartrer, Numériser, Sauvegarder, Réparer (pas d’anciennes incohérences) |
| Ancrages | snooze cordes → ~2026-12-09 08:00 ; prochaines ~J+3… ; overdue en cloche |
| `.invbackup` Download | toujours disponible |

Preuves : `dist/android/demo-v4-05-c8/c8-restore-*.png`, `schedules-after-restore.xml`, `inventory-from-device-after-restore.sqlite`.

---

## 4. Verdict

### **SEED FONCTIONNELLEMENT REPRÉSENTATIF ET COMPORTEMENTALEMENT COHÉRENT — MOTOROLA PRÊT POUR SEPT JOURS D’UTILISATION RÉELLE**

Pas de V4-06 / V4-07 / V5. Pas de commit / push. **Arrêt.**
