# V4-RAP-01-C4 — Bulle de rappels ancrée à la cloche et dimensionnement adaptatif

**Date :** 11 décembre 2026  
**Identifiant :** `v4-rap-01-c4` (mandat reçu : `V4-RAP-01-C4`)  
**Base :** V4-RAP-01-C3 (`2.0.0+6150`) ; observations de réception C3 ; parallèle V4-14-C5 (`+6153`)  
**Livré / installé :** `2.0.0+6154` · Motorola arm64 **8154** (`ZT322P23HJ`)  
**APK :** `dist/android/inventory-v4-rap-01-c4-bulle-ancrage-2.0.0+6154-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-rap-01-c4/`  
**Références :** V4-RAP-01 ; C1–C3 ; `docs/v4-contrats-actions-rappels.md` §10.1 ; `.cursor/rules/inventory-engineering.mdc`

---

## 1. Comportements initiaux (après C3)

| Aspect | Constat |
|---|---|
| Présentation | Panneau plein largeur sous AppBar, coins droits, elevation plate |
| Ouverture / fermeture | Apparition / disparition instantanées (pas d’allongement / rétraction) |
| Fond | Scrim semi-opaque `0x33000000` sur l’arborescence |
| Hauteur | `maxHeight = 50 %` écran comme plafond de layout, souvent atteint avec sous-lignes |
| Coupure | Dernière Action parfois tronquée en bas du panneau à l’ouverture |

---

## 2. Corrections réalisées

### 2.1 Ancrage graphique et animation

- Carte `InventoryColors.card` + bordure `outline` + coins 14 + ombre légère.
- Caret triangulaire aligné sur le centre X de la cloche (`GlobalKey` AppBar → coords body).
- Allongement : `AnimationController` + `Align(heightFactor)` depuis le haut (cloche → bas).
- Rétraction : `closeAnimated()` / `reverse()` avant démontage ; fermeture sans commit d’édition.

### 2.2 Visibilité de l’environnement

- Scrim / assombrissement / flou **retirés** ; hit-target transparent pour clic extérieur.
- AppBar inchangée et accessible ; arbre non déplacé (overlay `Stack` uniquement).
- Toggle cloche / extérieur / retour système préservés.

### 2.3 Dimensionnement adaptatif + Actions complètes

- Mesure post-layout des blocs (en-tête de section + Action + sous-ligne = unité).
- Hauteur = chrome + somme du plus grand nombre d’unités **entières** ≤ budget (½ écran − caret).
- Pas de `ConstrainedBox` compressif qui recoupait la dernière unité.
- Si une seule Action dépasse le budget : hauteur max + défilement interne.
- Contenu restant accessible par `SingleChildScrollView` ; remesure sur changement de taille.

### 2.4 Interactions préservées

Sous-lignes ouvertes ; repli ; ✓ / roulette / × ; annulation à la fermeture ; fiches ; groupes J0–J2 ; pastille inchangée.

**Fichiers :** `lib/app/reminders/bell_reminders_sheet.dart`, `lib/app/main_navigation_screen.dart` ; pointeurs `docs/invetory-v4.md`, `docs/v4-contrats-actions-rappels.md`.

---

## 3. Mécanismes réutilisés

| Mécanisme | Usage |
|---|---|
| `listBellReminders` / filtre J0–J2 | Contenu inchangé (C3) |
| `ActionConsultationBody` / `ReminderIntervalEditTrailing` | Consultation et édition (C1) |
| `InventoryColors.card` / `outline` | Identité graphique |
| `Stack` body sous AppBar | Hosting C3, sans scrim |

Aucune modification du modèle SQLite, de la récurrence ni du calcul de pastille.

---

## 4. Vérifications et niveaux de preuve (§7.2)

| Vérification | Résultat | Niveau |
|---|---|---|
| `flutter analyze` fichiers C4 | Aucun problème | **Analysé** |
| Build APK arm64 `8154` | OK | **Compilé** |
| `adb install -r` Motorola | `Success` · `versionCode=8154` · `firstInstallTime` 2026-11-25 | **Installé** |
| Caret sous la cloche | Observé | **Observé visuellement** |
| Allongement à l’ouverture | Cadre intermédiaire (titre / section, arbre visible) | **Observé visuellement** |
| Rétraction à la fermeture | Cadre quasi rétracté (caret résiduel) puis fermé | **Observé visuellement** |
| Pas de voile / arbre lisible | Observé sous et autour de la bulle | **Observé visuellement** |
| Hauteur < ½ écran pour 3 Actions complètes | Observé (4ᵉ hors viewport initial) | **Observé visuellement** |
| Pas de coupure d’Action à l’ouverture | 3 unités complètes ; 4ᵉ via scroll | **Observé visuellement** |
| Défilement interne | 4ᵉ Action (« Ranger Le Garage ») atteinte | **Observé visuellement** |
| Fermeture extérieur / cloche | Observé | **Observé visuellement** |
| Filtrage / pastille / récurrence | Non retouchés | **Préservés** (C3) |

Captures : `_v4-rap-01-c4/01-ferme-arbre-visible.png` … `08-ferme-clic-exterieur.png`.

---

## 5. Acquis préservés, limites, verdict

**Préservés :** V4-RAP-01 à C3 (filtre J0–J2, pastille compte, ✓/×, sous-lignes, fiches) ; V4-14-C5 non écrasé (build **8154** > 8153).

**Limites :**
- Preuves d’animation = cadres ADB (260 ms) ; fluidité perçue à confirmer en réception.
- Pendant le défilement, une Action peut être partiellement visible (autorisé) ; l’exigence « complète » porte sur l’**ouverture**.
- Après scroll, le libellé de décompte de l’occurrence du jour peut apparaître sous le titre tant que le viewport traverse l’unité — sans mutation métier.

### Verdict

### **FAVORABLE SOUS RÉSERVES — IMPLÉMENTÉ, COMPILÉ, INSTALLÉ ET OBSERVÉ SUR MOTOROLA — EN ATTENTE DE RÉCEPTION UTILISATEUR**

**Arrêt.** Aucun chantier suivant engagé. Pas de commit / push sans autorisation.
