# V4-RAP-01-C3 — Tiroir supérieur et gestion temporelle des occurrences de rappel

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01-c3` (mandat reçu : `V4-RAP-01-C3`)  
**Base :** V4-RAP-01-C2 (`2.0.0+6147`) ; observations de réception C2 ; chantiers parallèles V4-14-C*  
**Livré / installé :** `2.0.0+6150` · Motorola arm64 **8150** (`ZT322P23HJ`)  
**APK :** `dist/android/inventory-v4-rap-01-c3-tiroir-temporel-2.0.0+6150-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-rap-01-c3/`  
**Références :** V4-RAP-01 ; C1 ; C2 ; `docs/v4-contrats-actions-rappels.md` §10.1 ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Comportements initiaux (après C2)

| Aspect | Constat |
|---|---|
| Présentation | `showGeneralDialog` modal — ouverture haut, **×** de fermeture, AppBar masquée par la route |
| Contenu liste | Sticky `isBellRelevant` (après 1ʳᵉ échéance, jusqu’à report / disable / etc.) |
| Futurs | Absents de la sticky, mais sticky **conservait** les occurrences anciennes hors fenêtre courte |
| Pastille | Point discret booléen (`isLabelVisible`) ≠ effectif de la liste filtrée C3 |
| Fermeture | × uniquement (`barrierDismissible: false`) — pas de toggle cloche / extérieur |

---

## 2. Mécanismes temporels existants (qualification)

| Notion | Source existante | Rôle C3 |
|---|---|---|
| Action | `inventory_actions` / `InventoryEngine` | Cible métier inchangée |
| Config rappel récurrent | `reminders` (`anchor_at`, `interval_days`, heure, enabled, snooze) | Préservée ; pas de suppression pour nettoyer le tiroir |
| Échéances successives | Grille matin `ReminderPolicy` (`firstDueAfterActivation`, `nextDueOnGrid`) | Calcul des slots |
| Dernière échéance ≤ now | **Nouveau helper** `latestDueOccurrenceAt` (grille pure) | Identifie l’occurrence à afficher |
| Visibilité tiroir J0–J2 | **Nouveaux helpers** `drawerOccurrenceAgeDays` / `isDrawerOccurrenceVisible` | Filtre calendaire 3 jours (J0 inclus → expire au début de J3) |
| Sticky consultation | `isBellRelevant` (inchangé) | Libellés sous-ligne / fiche Actions — **distinct** du tiroir |
| `nextDue` | Prochain slot OS (souvent futur après tir) | **Non** utilisé pour peupler le tiroir |

**Limite documentée :** `latestDueOccurrenceAt` est une **échéance calculée**, pas une preuve de livraison OS d’une notification Android. Aucun journal de notifications OS n’existe dans le dépôt ; le mandat n’autorise pas d’historique parallèle.

**Capacité :** les exigences J0–J2, anti-duplication (une ligne = dernière occurrence visible), réapparition à la prochaine échéance et pastille = `listBellReminders().length` sont satisfaites **sans** migration SQLite ni destruction de données.

---

## 3. Corrections réalisées

### 3.1 Tiroir intégré sous l’AppBar

- Remplacement du dialogue modal par `BellRemindersDrawer` dans un `Stack` du `Scaffold.body` (`main_navigation_screen.dart`).
- Toggle cloche ; second clic cloche / tap scrim / retour système → fermeture.
- AppBar toujours visible ; **×** de dialogue retiré.
- Hauteur `maxHeight = 50 %` écran ; `ListView` interne si dépassement.
- Sous-lignes déployées à l’ouverture (`_collapsedActionIds` vide).
- Fermeture appelle `cancelPendingEdit()` — **aucune** validation involontaire d’intervalle.
- ✓ / roulette / ×, crayon fiche, projection Actions : réutilisés (C1/C2).

### 3.2 Filtrage temporel et regroupements

- `listBellReminders()` : occurrence `latestDueOccurrenceAt` + filtre J0–J2 ; tri Aujourd’hui puis précédents.
- Sections UI : `AppStrings.bellSectionToday` / `bellSectionPrevious`.
- Futurs exclus ; configuration toujours dans Actions.

### 3.3 Expiration / récurrence / anti-duplication

- À J3+, l’entrée disparaît du tiroir **sans** toucher Action, config, ancre, intervalle ni planification.
- Nouvelle échéance → réapparition (même `reminder_id`) ; une seule ligne via « dernière occurrence ».
- Wake pastille : `nextBellRelevanceTransitionAt` considère entrée/sortie J0–J2, prochaine due, fin de snooze.

### 3.4 Pastille

- Compteur numérique = `entries.length` (Badge `label`).
- Rafraîchi à mutation surface, reprise app, wake timer, ouverture/fermeture tiroir.

### 3.5 Modèle de données

- **Aucune** migration SQLite / backup.
- `BellReminderEntry.occurrenceDue` : champ de **présentation** (slot calculé), justifié pour le regroupement et l’âge calendaire.

---

## 4. Mécanismes réutilisés

| Mécanisme | Usage |
|---|---|
| `ActionConsultationBody` | Sous-lignes (C1/C2) |
| `ReminderIntervalEditTrailing` | ✓ / roulette / × |
| `ReminderFrequencyTrailing` | `N🔔` |
| `TreeRowPressDetector` | Appui moyen repli |
| `ReminderPolicy` + clock engine | Grille / sticky / nouveau filtre occurrence |
| `onReminderSurfaceChanged` / lifecycle resume | Cohérence pastille |

---

## 5. Vérifications et niveaux de preuve (§7.2)

| Vérification | Résultat | Niveau |
|---|---|---|
| `reminder_policy_test` + `reminders_engine_test` (dont J0–J2, J3, réapparition, une ligne, futur exclu) | 31/31 verts | **Testé** |
| `flutter analyze` fichiers C3 | OK (info préexistante hors périmètre) | **Analysé** |
| Build APK arm64 `--build-number=8150` | OK | **Compilé** |
| `adb install -r` Motorola | `Success` · `versionCode=8150` · `firstInstallTime` 2026-11-25 | **Installé** |
| Ouverture tiroir sous AppBar, pas de × | Observé | **Observé visuellement** |
| Fermeture extérieur + 2ᵉ clic cloche | Observé | **Observé visuellement** |
| Hauteur ~½ écran + défilement | Observé (4 entrées, 4ᵉ coupe, scroll) | **Observé visuellement** |
| Sous-lignes déployées | Observé (origine, précisions, décompte, crayon) | **Observé visuellement** |
| Groupes Aujourd’hui / Rappels précédents | Observé (1 + 3) | **Observé visuellement** |
| Pastille = 4 = effectif tiroir | Observé (badge « 4 ») | **Observé visuellement** |
| Futurs exclus du tiroir | Observé (pas d’échéances futures listées ; sticky anciennes hors fenêtre absentes) + tests | **Observé** / **Testé** |
| Visibilité J0 / J1–J2 sur appareil | Groupes présents sur données réelles | **Observé visuellement** (âge exact non instrumenté à l’écran) |
| Expiration J3 + réapparition sans duplication | Horloge de test déterministe | **Testé** (non forcé visuellement sur appareil) |
| Préservation Action / config / récurrence | Tests + pastille Actions inchangée ; configs non détruites | **Testé** / **Installé** (données conservées) |

Captures : `_v4-rap-01-c3/01-appbar-ferme.png` … `08-tiroir-depuis-actions.png`.

---

## 6. Acquis préservés, limites, verdict

**Préservés :** V4-RAP-01 (D1–D4) ; C1 (projection Actions, ✓/×, fiche) ; C2 (sous-lignes ouvertes) ; sticky consultation Actions ; notifications / planification ; V4-14-C* (working tree parallèle, build **8150** > 8149).

**Limites :**
- Visibilité = grille calculée ≠ preuve OS.
- Preuves J3 / réapparition : **tests** déterministes, pas de voyage temporel sur Motorola.
- Âge exact J1 vs J2 d’une ligne « Rappels précédents » non affiché à l’utilisateur (regroupement volontairement binaire).

### Verdict

### **FAVORABLE SOUS RÉSERVES — IMPLÉMENTÉ, TESTÉ, COMPILÉ, INSTALLÉ ET OBSERVÉ SUR MOTOROLA — EN ATTENTE DE RÉCEPTION UTILISATEUR**

**Arrêt.** Aucun chantier suivant engagé. Pas de commit / push sans autorisation.
