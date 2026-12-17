# V4-16 — Ajustements fonctionnels et visuels ciblés

**Date :** 14 décembre 2026  
**Identifiant :** `v4-16` (mandat ajustements ; distinct de la préparation validation physique homonyme)  
**Build :** `2.0.0+6171` · arm64 **12171**  
**APK :** `dist/android/inventory-v4-16-ajustements-coeur-rappels-2.0.0+6171-arm64-debug.apk`  
**Install Moto :** **bloquée** au moment du rapport — appareil ADB absent après build (réessayer `install`)  
**Données :** non modifiées  
**V4-15-C2 :** déjà réalisé — **non repris**

---

## 1. Cœur sentimental gradué

| Élément | Détail |
|---|---|
| Composant | `SentimentalHeartIndicator` (`inventory_ui.dart`) |
| Couleur unique | `InventoryColors.sentimentalHeart` — contour, remplissage, graduations |
| Remplissage | Bas → haut, fraction `rating / 5` |
| Graduations | 4 traits sur la **paroi gauche** (niveaux 2–5) ; absents pour le niveau 1 ; masqués dans la zone remplie (pas de trait blanc) |
| Niveau 5 | Cœur entièrement rouge uniforme |

**Usages mutualisés :** arborescence Biens (affichage + édition inline) ; fiche création/modification (`InventoryValuationField` — mode + sélecteur 1–5).

---

## 2. Modification d’intervalle de rappel (arbre Actions)

| Cause | Effet |
|---|---|
| ✓ positionné en `left: -actionW` **hors** des bornes hit-test du `SizedBox` | Le tap ✓ atteignait le corps de ligne → **annulation** sans `setReminderInterval` |

**Correctif :** `ReminderIntervalEditTrailing` — largeur ✓ + roulette + × entièrement dans la zone tactile ; commit inchangé (`setReminderInterval` + `reloadActionsOnly`). Persistance / planification / contrats moteur préservés.

---

## 3. Retrait / suppression (V4-15)

Déjà livré en `v4-15-c2` — aucune reprise.

---

## 4. Vérifications

| Niveau | Résultat |
|---|---|
| Analyze | OK |
| Tests | `sentimental_cycle_test` · `reminders_engine_test` — PASS |
| Compilé | APK **12171** produit |
| Installé | **en attente** reconnexion Motorola |
| Réception | en attente propriétaire |

---

## 5. Verdict

**Implémenté · compilé · testé.** Installation et réception dès reconnexion ADB — arrêt après install si l’appareil revient dans la foulée, sinon en attente utilisateur.
