# V4-RAP-01-C1 — Harmonisation ergonomique et restitution des Actions dans les rappels

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01-c1` (mandat reçu : `V4-RAP-01-C1`)  
**Base :** V4-RAP-01 (`2.0.0+6143`, SQLite 23, backup 8) ; observations de réception utilisateur  
**Livré / installé :** `2.0.0+6145` · Motorola arm64 **8145** (`ZT322P23HJ`)  
**APK :** `dist/android/inventory-v4-rap-01-c1-harmonisation-actions-rappels-2.0.0+6145-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-rap-01-c1/`  
**Références :** V4-RAP-01 ; V4-RAP-01-AUD-01 ; V4-12 ; V4-REF-01 ; contrats Actions/rappels ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Harmonisation des contrôles ✓ / roulette / ×

Disposition alignée sur la valorisation Biens (Zone B / Zone C) :

| Contrôle | Emplacement |
|---|---|
| **✓** (validation) | À **gauche** de la colonne rappel (`actionColumnWidth` en overlay) |
| **Roulette 1–90 j** | Colonne rappel (slot de la cloche `N🔔`) |
| **×** (annulation) | À **droite**, Zone C |

Mécanisme partagé : `ReminderIntervalEditTrailing` (réutilisé arbre Actions + feuille cloche). Brouillon uniquement ; validation explicite ; × / abandon ne modifie ni SQLite ni la planification OS. Domaine 1–90 j et valeurs historiques `> 90` j préservés (V4-RAP-01).

---

## 2. Liste transversale = projection des Actions

La feuille « Rappels » (cloche AppBar) n’est plus une `ListTile` générique. Chaque entrée Action reprend :

- icône drapeau (`actionLeadingIcon` : plein si objectif, contour si manuel) ;
- couleur `InventoryColors.titleAction` ;
- titre Action + **(nom du bien)** ;
- `ReminderFrequencyTrailing` (`N🔔`) — signification du chiffre inchangée.

Pas de hiérarchie de biens parents. Entrées legacy nœud (non Actions) restent affichables sans cette grammaire.

---

## 3. Sous-lignes et mécanismes réutilisés

| Élément | Réutilisation |
|---|---|
| Corps informationnel | `ActionConsultationBody` (origine, précisions, `ReminderConsultationLabel`) — même composition que `_ActionsInfoStrip` |
| Gestes | `TreeRowPressDetector` (appui moyen → sous-ligne) |
| Roulette / ✓ / × | `ReminderIntervalEditTrailing` |
| Fiche Action | `ActionCreationScreen` existante via `_startActionEdit` (onglet Actions, sans parcours arborescent manuel) |

`BellReminderEntry` enrichi : `actionOrigin`, `actionNotes` (présentation uniquement).

---

## 4. Interactions depuis la liste cloche

| Interaction | Effet |
|---|---|
| Appui moyen sur la ligne | Ouvre/ferme la sous-ligne (décompte V4-RAP-01, notes, origine) |
| Tap `N🔔` | Édite l’intervalle inline (✓ / roulette / ×) |
| ✓ | `setReminderInterval` → replanification OS + rafraîchissement liste / pastille / arbre Actions |
| × | Annule le brouillon (aucune mutation) |
| Crayon sous-ligne | Ferme la feuille et ouvre la fiche Action existante |
| × en-tête feuille | Ferme sans navigation |

La feuille est `isDismissible: false` pour éviter la fermeture accidentelle lorsque le contrôle sous le pointeur est remplacé au moment du tap (rebuild inline). Fermeture : poignée, × en-tête, ou retour système.

---

## 5. Vérifications et niveaux de preuve (§7.2)

| Vérification | Résultat | Niveau |
|---|---|---|
| Tests domaine + sauvegarde (régression V4-RAP-01) | 29/29 + 22/22 verts | **Testé** |
| `flutter analyze` fichiers C1 | Pas de nouvel avertissement introduit | **Analysé** |
| Build APK arm64 `8145` | OK | **Compilé** |
| `adb install -r` Motorola | `Success` · `versionCode=8145` · `firstInstallTime` 2026-11-25 | **Installé** |
| Feuille cloche : Action + (bien) + drapeau + `N🔔` | Observé | **Observé visuellement** |
| Sous-ligne (origine · notes · décompte) + crayon | Observé (« Manuel · … · Pertinent · prochain dans … ») | **Observé visuellement** |
| ✓ / roulette / × dans la feuille | Observé (ex. 30 → 31 visible, ✓ à gauche, × à droite) | **Observé visuellement** |
| ✓ / roulette / × dans l’arbre Actions | Observé (`Enregistrer` bounds à gauche de la roulette, `Annuler` à droite) ; × sans mutation | **Observé visuellement** |
| Cohérence après × (arbre + feuille) | Intervalle inchangé après abandon | **Observé** |
| Enregistrement ✓ sur données réelles / ouverture fiche depuis crayon | Non exercés volontairement sur rappels utilisateur (écriture couverte par tests domaine ; navigation fiche câblée) | — |

Captures : `_v4-rap-01-c1/v4-rap-01-c1-feuille-rappels-actions.png`, `…-feuille-sous-ligne.png`, `…-feuille-roulette.png` (+ zoom), `…-actions-arbre.png`, `…-actions-roulette.png` (+ zoom).

---

## 6. Fichiers principaux

| Fichier | Rôle |
|---|---|
| `lib/app/reminders/reminder_interval_edit_trailing.dart` | Contrôles ✓ / roulette / × partagés |
| `lib/app/actions/action_consultation_body.dart` | Corps de consultation Action partagé |
| `lib/app/actions/actions_tree_screen.dart` | Branchement géométrie valorisation + `ActionConsultationBody` |
| `lib/app/reminders/bell_reminders_sheet.dart` | Projection Actions, sous-ligne, édition, accès fiche |
| `lib/app/main_navigation_screen.dart` | Ouverture fiche depuis la cloche ; refresh après mutation |
| `lib/core/domain/reminder_models.dart` + `inventory_engine.dart` | `actionOrigin` / `actionNotes` sur `BellReminderEntry` |
| `pubspec.yaml`, `docs/invetory-v4.md` | `2.0.0+6145` |

---

## 7. Acquis préservés, réserves, verdict

**Préservés :** rappels = Actions uniquement ; D1–D4 V4-RAP-01 ; contenu OS / canal HIGH / pastille V4-12 ; consultation sans mutation ; chiffre `N🔔` = intervalle ; AlarmManager inexact ; local-only. Chantier parallèle V4-14-C1 (`8144`, `inventory_parent_field`) non écrasé — build C1 porté à **8145**.

**Réserves :**
- Enregistrement ✓ et ouverture fiche depuis le crayon **non observés** sur appareil dans cette session (volontaire / flakiness ADB) ; câblage et tests domaine couvrent l’écriture.
- Feuille non dismissible par tap extérieur (fermeture explicite) — compromis pour stabilité de l’édition inline.
- Lisibilité partielle de la valeur voisine de la roulette compacte (héritée V4-RAP-01).

### Verdict

### **FAVORABLE SOUS RÉSERVES — IMPLÉMENTÉ, TESTÉ, COMPILÉ, INSTALLÉ ET OBSERVÉ SUR MOTOROLA — EN ATTENTE DE RÉCEPTION UTILISATEUR**

**Arrêt.** Aucun chantier suivant engagé. Pas de commit / push sans autorisation.
