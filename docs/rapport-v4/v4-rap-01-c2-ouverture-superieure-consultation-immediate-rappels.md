# V4-RAP-01-C2 — Ouverture supérieure et consultation immédiate des informations de rappel

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01-c2` (mandat reçu : `V4-RAP-01-C2`)  
**Base :** V4-RAP-01-C1 (`2.0.0+6145`) ; observations de réception utilisateur  
**Livré / installé :** `2.0.0+6147` · Motorola arm64 **8147** (`ZT322P23HJ`)  
**APK :** `dist/android/inventory-v4-rap-01-c2-ouverture-superieure-rappels-2.0.0+6147-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-rap-01-c2/`  
**Références :** V4-RAP-01 ; V4-RAP-01-C1 ; V4-REF-01 ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Comportements initiaux (après C1)

| Aspect | Constat |
|---|---|
| Présentation | `showModalBottomSheet` — ouverture **depuis le bas** |
| Sous-lignes | Une seule ouverte à la fois, **fermée** par défaut (`_infoActionId`) |
| Consultation | Appui moyen requis avant de lire origine / précisions / décompte |
| Continuité cloche | Décalage spatial : cloche en haut, feuille en bas |

---

## 2. Corrections réalisées

### 2.1 Déploiement initial des sous-lignes (liste cloche uniquement)

- État : ensemble `_collapsedActionIds` (vide à l’ouverture ⇒ **toutes** les sous-lignes Actions déployées).
- Contenu immédiat : origine, précisions, décompte (`ActionConsultationBody` / `ReminderConsultationLabel`), crayon fiche.
- Appui moyen : bascule individuelle repli / redéploiement (inchangé dans son principe).
- Édition d’intervalle : replie la sous-ligne de la ligne concernée (aligné arbre Actions) ; les autres restent ouvertes.
- **Hors périmètre :** sous-lignes des arborescences principales non modifiées.

### 2.2 Ouverture supérieure

- Remplacement de `showModalBottomSheet` par `showGeneralDialog` + `SlideTransition` (`Offset(0,-1)` → `0`).
- Ancrage `Alignment.topCenter` sous la zone sûre (continuité avec la cloche AppBar).
- Hauteur adaptée au contenu, plafonnée à la surface disponible ; `ListView` scrollable au-delà.
- Fermeture : × d’en-tête (conservée) ; `barrierDismissible: false` (acquis C1 contre dismiss involontaire pendant ✓/roulette/×).

### 2.3 Interactions préservées

Consultation sans mutation ; ✓ / roulette / × ; validation / annulation ; accès fiche Action ; rafraîchissement liste / pastille / arbre ; signification de `N🔔` inchangée ; moteur / notifications / planification non touchés.

---

## 3. Mécanismes réutilisés

| Mécanisme | Usage |
|---|---|
| `ActionConsultationBody` | Corps de sous-ligne (C1) |
| `ReminderIntervalEditTrailing` | ✓ / roulette / × (C1) |
| `ReminderFrequencyTrailing` | Affichage / entrée d’édition `N🔔` |
| `TreeRowPressDetector` | Appui moyen |
| `showGeneralDialog` + `SlideTransition` | Présentation native Flutter, sans nouveau kit de dialogue |

Fichier principal : `lib/app/reminders/bell_reminders_sheet.dart`.

---

## 4. Vérifications et niveaux de preuve (§7.2)

| Vérification | Résultat | Niveau |
|---|---|---|
| Tests domaine rappels | 29/29 verts | **Testé** |
| `flutter analyze` `bell_reminders_sheet.dart` | Aucun problème | **Analysé** |
| Build APK arm64 `8147` | OK | **Compilé** |
| `adb install -r` Motorola | `Success` · `versionCode=8147` · `firstInstallTime` 2026-11-25 | **Installé** |
| Ouverture depuis le haut + × | Observé (titre « Rappels » sous la barre d’état) | **Observé visuellement** |
| Sous-lignes toutes déployées à l’ouverture | Observé (origine, précisions, « Pertinent · prochain… », crayon) | **Observé visuellement** |
| Défilement vertical | Observé (contenu dépassant la surface) | **Observé visuellement** |
| Édition intervalle ✓ / roulette / × | Observé dans le dialogue haut | **Observé visuellement** |
| Repli individuel | Observé après édition puis × (ligne 1 repliée, ligne 2 toujours déployée) ; bascule appui moyen = même état `_collapsedActionIds` | **Observé visuellement** (repli) / **implémenté** (toggle medium) |
| Sous-lignes arborescences | Non modifiées (hors périmètre) | — |

Captures : `_v4-rap-01-c2/v4-rap-01-c2-ouverture-haut-sous-lignes.png`, `…-defilement.png`, `…-edition-intervalle.png` (+ zoom), `…-repli-individuel.png`.

---

## 5. Acquis préservés, limites, verdict

**Préservés :** V4-RAP-01 (D1–D4) ; V4-RAP-01-C1 (projection Actions, ✓/×) ; pastille / canal / contenu OS V4-12 ; V4-14-C1 / C2 non écrasés (build C2 = **8147** distinct de 8146).

**Limites :**
- Le dialogue n’est pas dismissible par tap extérieur (fermeture explicite ×) — acquis C1.
- L’appui moyen via ADB n’a pas été isolé aussi nettement que le repli post-édition ; le mécanisme de bascule reste celui de C1 sur `_collapsedActionIds`.

### Verdict

### **FAVORABLE SOUS RÉSERVES — IMPLÉMENTÉ, TESTÉ, COMPILÉ, INSTALLÉ ET OBSERVÉ SUR MOTOROLA — EN ATTENTE DE RÉCEPTION UTILISATEUR**

**Arrêt.** Aucun chantier suivant engagé. Pas de commit / push sans autorisation.
