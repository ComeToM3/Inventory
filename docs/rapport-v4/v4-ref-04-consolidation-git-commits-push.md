# V4-REF-04 — Consolidation Git, commits et push

**Date :** 16 décembre 2026  
**Identifiant :** `v4-ref-04` (mandat reçu : consolidation Git commits + push)  
**Branche :** `main` → `origin/main`  
**Nature :** consolidation de versionnement — **aucun** développement fonctionnel

---

## 1. État initial

| Élément | Valeur |
|---|---|
| Branche | `main` alignée sur `origin/main` (`f9236ef`) |
| Ahead/behind | 0 / 0 |
| Working tree | ~269 entrées modifiées ou non suivies (chantiers parallèles) |
| HEAD initial | `f9236ef` — docs(gov) referential |

---

## 2. Chantiers identifiés

| Chantier | Contenu principal |
|---|---|
| **RAP-04 C1–C8** | Rappels contextuels, notifs Android, diagnostic, exacte |
| **UX-01…UX-04 / UX-03** | Harmonies chromatiques, surfaces, démarrage |
| **ACT-01…07** | Parcours Actions, notes, unicité, indicateur |
| **ARB / V4-14…17** | Sélecteur hiérarchique, roulettes, consolidation |
| **REF** | Discipline ADB / référentiel opérationnel |
| **Docs historiques** | Rapports et annexes `_v4-*` |

Fichiers partagés (shell) : `MainActivity`, `AndroidManifest`, `settings_screen`, `app_strings`, `pubspec` — regroupés dans un commit d’intégration pour préserver la cohérence du dépôt.

---

## 3. Organisation des commits

Séparation par domaine, avec un commit d’intégration pour les surfaces communes et un commit d’hygiène `.gitignore`.

| # | SHA | Message | Périmètre |
|---|---|---|---|
| 1 | `06528f6` | `docs(v4): archive ACT, RAP, UX and selector reports with annexes` | Rapports + annexes + contrats / UX principles / blueprint / adb doc |
| 2 | `fc007a2` | `feat(rap): deliver contextual reminders C2–C8 on Android` | Kotlin reminders, scheduler, policy, UI rappels, tests |
| 3 | `54f494d` | `feat(ux): unify chromatic harmonies and launch continuity` | `appearance/`, launch backgrounds, HarmonyLaunchCache, theme |
| 4 | `73e49e4` | `feat(act-arb): consolidate Actions paths and hierarchy selectors` | Actions, selector, engine/backup/db, tests associés |
| 5 | `c01d7b1` | `chore(v4): wire shared shell for RAP, UX and Actions consolidations` | Shell partagé + `tool/adb_inventory.py` + pubspec |
| 6 | `7fa34f2` | `chore(git): ignore lab, proto and temporary qualification helpers` | `.gitignore` |
| 7 | `4df7e2a` | `docs(v4): record Git consolidation commits and push (REF-04)` | Rapport de consolidation |
| 8 | `a2a45b3` | `docs(v4): finalize REF-04 sync details after push` | Précisions plages push / sync |

---

## 4. Vérifications

| Vérification | Résultat |
|---|---|
| `flutter test` reminders_engine + reminder_policy | OK (35) |
| Branche / tracking | `main` → `origin/main` |
| Secrets / APK / sqlite | Non inclus (`*.apk`, `dist/`, `*.sqlite` déjà ignorés) |
| Réception utilisateur | **Non affirmée** — RAP/UX restent en attente de réception où indiqué dans leurs rapports |

---

## 5. Fichiers exclus (volontairement)

| Exclusion | Justification |
|---|---|
| `lab/` | Laboratoires expérimentaux hors produit |
| `proto/` | Corpus local volumineux (~2 Go) |
| `tmp_parse_fails.py` | Script temporaire |
| `tool/_assemble_*.py`, `_gen_*.py`, `_qualify_*.py` | Aides ponctuelles de qualification UX |
| `dist/` | Déjà ignoré (APK de livraison) |

---

## 6. Push

| Élément | Valeur |
|---|---|
| Distant | `https://github.com/ComeToM3/Inventory.git` |
| Branche | `main` → `origin/main` |
| Plages poussées | `f9236ef..7fa34f2` (livraisons) ; puis commits docs REF-04 jusqu’à synchronisation |
| Résultat | **Succès** (`main -> main`) |

---

## 7. État final

| Élément | Valeur |
|---|---|
| Branche | `main` = `origin/main` |
| Ahead/behind | 0 / 0 |
| Working tree produit | propre |

Le rapport REF-04 est introduit en `4df7e2a` (précisions en `a2a45b3` et commits docs suivants si besoin). HEAD local et distant sont alignés après le dernier push de consolidation.

---

## 8. Réserves

- Les livraisons RAP-04-C2…C8 et UX-03 restent **en attente de réception utilisateur** là où leurs rapports le mentionnent.
- Le commit d’intégration mélange volontairement des surfaces partagées ; la traçabilité fine reste dans les commits de domaine 2–4.

**Arrêt** — aucun mandat suivant engagé.
