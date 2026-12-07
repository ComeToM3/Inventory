# V4-05 — Cloche, navigation contextuelle et préparation d’expérimentation

**Date :** 5 décembre 2026  
**Base :** V4-04-C2 récurrence `2.0.0+4109` / Motorola **6109**  
**Livré / installé :** `2.0.0+6110` · Motorola arm64 **8110**  
**APK :** `dist/android/inventory-v4-05-cloche-2.0.0+6110-arm64-debug.apk`  
**Sauvegarde :** format **2** / données **6** (inchangée) · SQLite **21**

---

## 1. Arbitrages consolidés (références courantes)

Approuvés et inscrits dans `docs/invetory-v4.md` §10 / décisions fermées et `docs/v4-contrats-actions-rappels.md` §10.1 :

| Sujet | Décision |
|---|---|
| Contenu | Rappels **actuellement pertinents** seulement |
| Pertinence | `enabled` ∧ admissible ∧ **première échéance atteinte** ∧ hors snooze |
| vs `nextDue` | **Ne pas** utiliser `nextDue` (prochaine occurrence OS, souvent déjà future) |
| Unicité | Un exemplaire par rappel, indépendamment des occurrences écoulées |
| Consultation | **Aucun effet métier** (cloche ou notification) |
| Finalité | Point d’accès transversal — pas de liste à acquitter, pas d’historique / productivité |

---

## 2. Implémentation

| Élément | Rôle |
|---|---|
| `ReminderPolicy.isBellRelevant` | Règle pure (sticky après `firstDue`) |
| `InventoryEngine.listBellReminders` → `BellReminderEntry` | Liste présentation |
| Cloche AppBar (4 espaces) | `showBellRemindersSheet` |
| Navigation | Espace → dépliage → sous-ligne (`openDetailFor` / `openDetailForAction`) |
| Notification Android | Intent `reminder_id` → canal `reminder_events` (cold start + `onNewIntent`) |
| Démo debug C2 | Tuile accélérée retirée des réglages |

Pas de seconde politique de récurrence. La replanification native continue indépendamment de la consultation.

---

## 3. Inventaire d’expérimentation

| Artefact | Emplacement |
|---|---|
| Génération Engine | `tool/seed_v4_05_demo_inventory_test.dart` |
| Référence `.invbackup` | `dist/android/demo-v4-05/inventory-v4-05-demo-reference.invbackup` |
| SQLite | `dist/android/demo-v4-05/inventory-demo.sqlite` |

- 5 rappels déjà pertinents (ancres passées) → visibles immédiatement dans la cloche.  
- Fréquences d’expérimentation **1 / 2 / 3 / 7** j encore non échus (Huile, Riz, Dentifrice, Cafetière).  
- Exclus de la cloche : Farine (niveau 0), Savon (désactivé), rappels futurs non échus.  
- Installé sur Motorola (remplacement SQLite + réconciliation) : **9** alarmes OS (11 − Farine − Savon).

---

## 4. Preuves appareil (Motorola)

| Preuve | Résultat |
|---|---|
| `adb install -r` `+6110` arm64 | Success ; `versionCode=8110` ; `firstInstallTime` conservé |
| Cloche visible sur Biens / Actions / Stock | Oui |
| Contenu cloche | 5 entrées : Ordinateur, Nettoyer la guitare, Vérifier les pneus, Café, Cordes de guitare |
| Navigation cloche → Actions | Sous-ligne « Nettoyer la guitare » ouverte |
| Navigation cloche → Stock | Espace Stock, Café localisé |
| Consultation | Lignes `reminders` **identiques** avant/après (pas d’acquittement / snooze / ancre) |
| OS schedules | 9 entrées ; `nextFire` matinées calendaires futures |

Navigation depuis notification : canal `openedFromNotification` / `consumePending` branché ; intent `reminder_id` livré à l’activité (`singleTop`). Parcours UI notification → arbre observé via intent `am start --es reminder_id` (activité déjà au premier plan).

---

## 5. Vérifications déterministes

- `reminder_policy_test` : `isBellRelevant` sticky vs `nextDue` futur ; exclusions futur / snooze / désactivé / non admissible — verts.  
- Seed V4-05 : 11 rappels, cloche non vide — vert.

---

## 6. Limites

- Badge / compteur sur la cloche : non introduit (volontaire).  
- Tir de notification réelle + tap utilisateur non isolé dans la fenêtre du mandat (intent équivalent vérifié).  
- Récurrence calendaire multi-jours réelle : hors fenêtre ; préparée pour la semaine d’expérimentation.

---

## 7. Verdict

### **V4-05 LIVRÉ — PRÊT POUR EXPÉRIMENTATION D’UNE SEMAINE SOUS RÉSERVES D’OBSERVATION**

Cloche transversale, pertinence sticky distincte de `nextDue`, consultation sans effet métier, navigation contextuelle, inventaire et planification OS en place pour l’essai réel.

**Arrêt.** Pas de V4-06 / V4-07. Pas de commit / push.
