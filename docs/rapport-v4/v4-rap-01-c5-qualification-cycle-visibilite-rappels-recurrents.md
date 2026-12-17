# V4-RAP-01-C5 — Qualification et correction du cycle de visibilité des rappels récurrents

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01-c5` (mandat reçu : `V4-RAP-01-C5`)  
**Base :** V4-RAP-01-C3 (règles J0–J2) ; C4 (bulle) ; observations de réception C4  
**Correction applicative :** **aucune** (mécanismes déjà conformes)  
**Tests ajoutés :** matrice d’intervalles C5 dans `reminder_policy_test.dart`  
**Install Android :** non requise (pas de changement produit)  
**Références :** V4-RAP-01 ; C1–C4 ; `docs/v4-contrats-actions-rappels.md` §10.1 ; données réelles Motorola (lecture seule, non archivées)

---

## 1. Mécanismes temporels constatés

| Notion | Mécanisme | Rôle |
|---|---|---|
| Première échéance | `ReminderPolicy.firstDueAfterActivation` | Matin après `anchor + intervalle` |
| Dernière échéance ≤ now | `latestDueOccurrenceAt` | Dernier slot grille ≤ maintenant |
| Prochaine échéance | `nextDue` / `nextDueOnGrid` | Prochain slot ≥ now (souvent **futur**) |
| Ancienneté occurrence | `drawerOccurrenceAgeDays` | Jours calendaires depuis le jour du slot |
| Visibilité bulle | `isDrawerOccurrenceVisible` → âge ∈ {0,1,2} | J0–J2 uniquement |
| Liste / pastille | `listBellReminders()` | Une entrée / rappel ; pastille = `length` |
| Sticky consultation | `isBellRelevant` | Libellé « Pertinent · prochain… » — **distinct** de la bulle |
| Wake pastille | `nextBellRelevanceTransitionAt` | Entrée/sortie J0–J2, prochaine due, snooze |

**Échéance calculée ≠ livraison OS.** Aucun journal de notification Android n’est consulté.

Consultation / ouverture / fermeture de la bulle : **aucun** effet sur l’âge ni sur la période (pas d’état « lu »).

---

## 2. Explication des observations utilisateur (après C4)

Qualification sur la base SQLite réelle (11 rappels actifs, `now` ≈ 2026-12-11 21:50 locale), croisée avec les captures C4 (pastille **4**).

### 2.1 Contenu attendu de la bulle (= observé)

| Action | Intervalle | Dernière échéance | Âge | Groupe |
|---|---|---|---|---|
| Sauvegarder les fichiers | 7 j | 2026-12-11 | **0** | Aujourd’hui |
| Vérifier la pression des pneus | 30 j | 2026-12-10 | **1** | Rappels précédents |
| Nettoyer la guitare | 30 j | 2026-12-09 | **2** | Rappels précédents |
| Ranger le garage | 14 j | 2026-12-09 | **2** | Rappels précédents |

Pastille attendue : **4** — conforme aux captures C4.

### 2.2 Rappels absents de la bulle mais encore « Pertinent » (sticky)

| Action | Intervalle | Âge dernière | Prochain | Motif exclusion bulle |
|---|---|---|---|---|
| Changer les cordes | 7 j | 4 (J3+) | 2026-12-14 | Fenêtre expirée |
| Réparer (Cafetière) | 7 j | 6 | 2026-12-12 | Fenêtre expirée |
| Numériser l’album | 14 j | 8 | 2026-12-17 | Fenêtre expirée |
| Prendre rendez-vous vidange | 30 j | 14 | 2026-12-27 | Fenêtre expirée |

Ces Actions restent **pertinentes** pour le libellé de consultation (`isBellRelevant`) et affichent « Pertinent · prochain dans N j », ce qui peut suggérer à tort qu’elles devraient encore figurer dans la bulle. **Ce n’est pas une anomalie de filtrage** : la bulle suit l’ancienneté de la dernière occurrence ; le libellé suit le sticky + le délai jusqu’à `nextDue`.

### 2.3 Futurs (avant première échéance)

| Action | Intervalle | Première échéance | Bulle |
|---|---|---|---|
| Donner | 14 j | 2026-12-21 | Non |
| Détartrer | 1 j | 2026-12-13 | Non |
| Trier les livres à garder | 14 j | 2026-12-13 | Non |

Conforme : pas d’entrée avant la première échéance.

### 2.4 Lecture de « prochain dans 11 j » (Ranger, 14 j)

Dernière échéance 9 déc. (J2 le 11 déc.) ; prochaine = 23 déc. ≈ **11 j**. La présence dans « Rappels précédents » est **correcte** jusqu’à minuit du 11→12 déc. (passage à J3), puis disparition jusqu’au 23 déc.

---

## 3. Divergences identifiées

**Aucune divergence fonctionnelle** entre les règles C3, `ReminderPolicy` / `listBellReminders`, et les données réelles.

Divergence **cognitive** documentée (sans correction UI — hors mandat C5 / préservation C4) :

- Libellé sticky « Pertinent · prochain… » ≠ membership bulle J0–J2.

---

## 4. Corrections réalisées

| Nature | Détail |
|---|---|
| Code produit | **Aucun** |
| Tests | Ajout `matrice C5 : continuité ≤3j / trou >3j / J0–J3 / une occurrence` |
| Données utilisateur | **Intactes** (lecture seule pour qualification) |

---

## 5. Matrice de qualification des intervalles

Preuve : test déterministe `reminder_policy_test` (firstDue = 2026-03-04 08:00).

| Intervalle | Après 1ʳᵉ échéance | Jours visibles | Jours absents avant prochaine | Verdict |
|---|---|---|---|---|
| 1 j | Continue | permanent | 0 | **Conforme** |
| 2 j | Continue | permanent | 0 | **Conforme** |
| 3 j | Continue | permanent | 0 | **Conforme** |
| 4 j | 3 j visibles, 1 j absent | J0–J2 | 1 | **Conforme** |
| 7 j | 3 j / 4 j | J0–J2 | 4 | **Conforme** |
| 14 j | 3 j / 11 j | J0–J2 | 11 | **Conforme** |
| 30 j | 3 j / 27 j | J0–J2 | 27 | **Conforme** |
| 90 j | 3 j / 87 j | J0–J2 | 87 | **Conforme** |

Transitions **J0 → J1 → J2 → J3** (intervalle 7) et **réapparition** à la due suivante : couvertes par le même test + test moteur C3 existant.

---

## 6. Cohérence regroupements / pastille

| Règle | Preuve |
|---|---|
| Aujourd’hui = âge 0 seulement | Données réelles (1 entrée) + tri `listBellReminders` |
| Précédents = âges 1–2 | Données réelles (3 entrées) |
| Futurs / J3+ exclus | 7 rappels exclus correctement |
| Une Action / un groupe | Une `latestDueOccurrenceAt` par rappel |
| Pastille = effectif | 4 = 4 (C4 observé + recalcul C5) |
| Pas de renouvellement par consultation | Pas d’état persisté de visibilité |

---

## 7. Niveaux de preuve (§7.2)

| Vérification | Niveau |
|---|---|
| Analyse code `ReminderPolicy` / `listBellReminders` | **Analysé** |
| Recalcul sur dump SQLite appareil (lecture seule) | **Observé** (données) |
| Concordance pastille / groupes vs captures C4 | **Observé visuellement** (C4) + **recalculé** |
| Matrice 1…90 j + J0–J3 + réapparition | **Testé** (32 tests rappels verts) |
| Préservation configs / Actions | **Observé** (aucune mutation) |
| Installation nouvelle APK | **Non applicable** (pas de correction produit) |

---

## 8. Acquis préservés, limites, verdict

**Préservés :** C3 (filtre J0–J2, anti-duplication, pastille) ; C4 (bulle) ; sticky consultation Actions ; planification OS ; données réelles.

**Limites :**
- Qualification « continue » 1–3 j : **testée** sur grille déterministe, non rejouée jour par jour sur Motorola.
- Le libellé « Pertinent · prochain… » peut encore prêter à confusion ; évolution éventuelle = mandat UI distinct.

### Verdict

### **CONFORME — AUCUNE CORRECTION APPLICATIVE REQUISE — QUALIFIÉ SUR CODE, TESTS ET DONNÉES RÉELLES — EN ATTENTE DE RÉCEPTION UTILISATEUR DE LA QUALIFICATION**

**Arrêt.** Aucun chantier suivant engagé. Pas de commit / push sans autorisation.
