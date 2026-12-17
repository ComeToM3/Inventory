# V4-RAP-04-C1 — Consolidation des contrats de rappels contextuels

**Date :** 16 décembre 2026  
**Identifiant :** `v4-rap-04-c1` (mandat reçu : `V4-RAP-04-C1`)  
**Nature :** consolidation documentaire — **aucune** modification applicative, **aucun** laboratoire, **aucune** réalisation de tranche engagée  
**Base :** `v4-rap-04` ; `v4-rap-03` / C1 / R01 / R02 ; `docs/v4-contrats-actions-rappels.md` ; documents directeurs ; référentiel opérationnel  
**Document normatif actualisé :** `docs/v4-contrats-actions-rappels.md` (§1, §4.2, §4.5–§4.6, §4.9–§4.11, §5.2, §10, §10.1, §11–§12)  
**Statut :** contrats A–G **formalisés et approuvés** pour engager la préparation de la tranche 1 — code inchangé

---

## 1. Décisions formalisées

| Id | Décision | Ancrage contrat |
|---|---|---|
| **A** | Ouverture **effective** de la fiche concernée = acquittement de l’attention courante ; retrait des présentations ; pas de confirmation ; pas de supervision d’accomplissement | §4.9–§4.10, §10.1 |
| **B** | Report **uniquement** ponctuel, en **minutes**, **journée civile courante** ; presets 5 / 10 / 15 / 30 / 60 (+ perso. sans lendemain) ; ne change ni ancre ni récurrence ; reprise = sensoriel autorisé | §4.6 |
| **C/D** | Comportements de présentation contextuelle (perceptibilité, flottant, adaptation, continuité, regroupement, transitions silencieuses, retrait) **sans** priorité FSI/overlay ni modes utilisateur | §4.11 |
| **E** | Exacte **optionnelle** si disponible/autorisée, **repli** inexact ; hors chemin critique initial | §5.2·8 |
| **F** | Clear manuel Android ≠ acquittement ; reste en cloche ; restitution **silencieuse** admissible ; pas de boucle ni sensoriel du clear | §4.5·6, §4.9, §4.11 |
| **G** | Cloche = dus **non acquittés** sans limite d’ancienneté ; **une** entrée par rappel ; âge informatif seulement | §4.10, §10.1 |

**Transversal :** programmation ⊥ présentation ⊥ prise de connaissance ; Consulter et Vu acquittent ; Reporter diffère la présentation ; aucun des trois ne modifie la récurrence permanente. D1–D6, sobriété, config guidée et dégradé **préservés**.

---

## 2. Contrats actualisés (résumé)

| Zone | Avant (contradictoire / obsolète) | Après C1 |
|---|---|---|
| Consultation | Aucun effet métier | Fiche ouverte ⇒ acquittement (A) |
| Report | Jours/semaines, défaut 1 j, `snooze_until` = prochain matin | Minutes, jour civil, presets 5–60 ; instant absolu (B) |
| Cloche | Membership J0–J2 | Membership attention non acquittée, sans plafond d’âge (G) |
| Dismiss shade | « Aucun changement métier » (incomplet vs F) | Explicitement ≠ acquittement ; pas de re-post sensoriel (F) |
| Exacte | « Pas d’alarme exacte » (§5.2·8) | Optionnelle + repli ; hors critique (E) |
| Flottant / FSI / overlay | Priorités techniques dans RAP-03/C1/R02 | Comportements seulement ; tech = intégration (C/D) |

Les mécanismes UI de la bulle (ancrage AppBar, gestes, absence de voile) restent ceux de V4-RAP-01-C3–C6.

---

## 3. Contradictions résolues

| Contradiction | Résolution |
|---|---|
| « Consultation = aucun effet » (§10.1 ancien) vs besoin d’acquittement D3/D4 | Remplacé par A : fiche effective = acquittement ; Vu = alternative explicite |
| Report 1 j / matin vs report « aujourd’hui seulement » | §4.6 réécrit ; panneau jours/semaines **non conforme** jusqu’à intégration |
| Cloche J0–J2 vs conservation des non vus (D3 / G) | J0–J2 abrogé comme filtre de membership ; âge = libellé seulement |
| RAP-04 §3 recommandait « Consulter n’acquitte pas » / « Reporter 1 j » | RAP-04 §3 mis à jour : renvoie aux décisions C1 |
| « Pas d’alarme exacte » vs option E | §5.2·8 : exacte optionnelle + repli, hors chemin critique |
| Priorité FSI puis overlay (labs) vs mandat C/D | §4.11 : aucune priorité contractuelle entre mécanismes autorisés |

**Non résolu par le seul document (reste à la réalisation) :** matérialisation SQLite de l’état d’acquittement ; alignement exact de `isBellRelevant` sticky ; migration des reports `snooze_until` déjà posés au format « matin + N jours ».

---

## 4. Acquis préservés

- D1 perceptibilité ; D2 pas de relance pour non-consultation (sauf nouvelle échéance **ou** reprise de report explicite) ; D3 cloche des non vus ; D4 actions Consulter/Reporter/Vu ; D5 diagnostic / config guidée ; D6 exacte non obligatoire.
- Grille Actions-only, `ReminderPolicy` matinées pour la récurrence, projection prefs, AlarmManager, backup hors alarmes OS.
- Une attention / un rappel (pas de file d’occurrences).
- Sobriété : pas de perception sans attention pending.
- Dégradé OS → cloche + accompagnement, sans promesse de perceptibilité forcée.
- Pas de modes techniques exposés à l’utilisateur.

---

## 5. Limites techniques restantes (hors contrat normatif)

| Limite | Portée |
|---|---|
| OEM heads-up / son / vibration / lockscreen | Non garantis |
| Disponibilité flottant multi-apps | Selon capacités et autorisations ; choix d’implémentation en intégration |
| Dualité SQLite ↔ prefs | Pont / file native à traiter en tranches 2–3 |
| Reports legacy (jours) en base | Stratégie de migration à définir en réalisation B |
| Exacte | Optionnelle ; Play / réglages utilisateur |

---

## 6. Préparation de la tranche 1 (sans l’engager)

La tranche 1 de `v4-rap-04` (domaine D3 + cloche) est **prête côté contrats** :

1. Introduire l’état d’acquittement de l’attention courante.  
2. Remplacer le filtre J0–J2 de `listBellReminders` / pastille.  
3. Brancher Consulter (navigation fiche) et Vu sur l’acquittement.  
4. (Souvent en même temps ou juste après) aligner Reporter sur §4.6 — sinon le panneau jours reste une dette explicite post-C1.

**Hors tranche 1 :** FSI/overlay, groupe notif, exacte, config guidée complète (tranches 2+).

---

## 7. Verdict

### **CONTRATS A–G FORMALISÉS — DOCUMENT NORMATIF ACTUALISÉ — TRANCHE 1 PRÊTE À ÊTRE MANDATÉE — RÉALISATION NON ENGAGÉE**

V4-RAP-04-C1 tranche les arbitrages ouverts, aligne `docs/v4-contrats-actions-rappels.md` et lève les contradictions report / consultation / cloche / exacte. Aucun code, aucun lab. La première tranche d’intégration peut être engagée par un mandat ultérieur distinct.

**Arrêt.**
