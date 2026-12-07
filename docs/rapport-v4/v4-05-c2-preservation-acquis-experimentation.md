# V4-05-C2 — Préservation des acquis et préparation de l'expérimentation

**Date :** 5 décembre 2026  
**Base :** V4-05-C1 `2.0.0+6111` / Motorola **8111**  
**Livré / installé :** `2.0.0+6112` · Motorola arm64 **8112**  
**APK :** `dist/android/inventory-v4-05-c2-preservation-experimentation-2.0.0+6112-arm64-debug.apk`  
**SQLite / sauvegarde :** **21** · format **2** / données **6** (inchangés)  
**Démo / référence :** `dist/android/demo-v4-05-c2/`

---

## 1. Causes identifiées

| Observation | Cause réelle |
|---|---|
| Appui soutenu / sous-ligne d’info « vide » | `InventoryInlineSheet` recevait encore `pathLabel`, mais ne l’affichait plus : les indicateurs se limitaient à photo / docs / objectif / rappel. Sans ces éléments, la sous-ligne paraissait absente. |
| Rappels directs Biens peu utiles | Les intentions possessions relèvent d’Actions ; le balayage « Rappel » sur Biens ajoutait une voie parallèle redondante. |
| Inventaire de démo insuffisant | La graine précédente ne couvrait pas clairement valorisations financières **et** sentimentales, ni un jeu de rappels multi-états pour une semaine d’observation. |

Pas de régression du moteur gestuel ni du coordinateur de session : la consultation (`infoOpen`) fonctionnait ; c’est le **contenu** de la sous-ligne qui manquait d’ancre stable.

---

## 2. Corrections

### 2.1 Consultation arborescente

- Rétablissement de `pathLabel` comme ancre permanente de `InventoryInlineSheet` (chemin parent visible même sans photo/docs/objectif).
- Chip rappel de consultation limité à Stock / À acheter (plus Biens).
- Tests de matrice de balayage mis à jour (Biens : −1 slot LTR, sans Rappel).

### 2.2 Recentrage des rappels

| Couche | Changement |
|---|---|
| `TreeGesturePolicy.reminderEligible` | `goods => false` |
| `InventoryEngine` (planification) | nœud Biens non schedulable ; lignes historiques conservées, non converties |
| UI balayage / consultation | plus d’entrée « Rappel » ni chip rappel sur Biens |
| Stock / À acheter / Actions | infrastructure et balayage rappel **préservés** |
| Cloche | inchangée (pertinence `firstDue`) ; cibles Stock / À acheter / Actions uniquement dans la démo |

**Arbitrage non requis :** aucune suppression silencieuse ni conversion auto en actions ; pas de lignes Biens dans la démo C2.

### 2.3 Inventaire de démonstration

Graine `tool/seed_v4_05_c2_demo_inventory_test.dart` → :

- `dist/android/demo-v4-05-c2/inventory-demo.sqlite`
- `dist/android/demo-v4-05-c2/inventory-v4-05-c2-demo-reference.invbackup` (29 511 octets)

Couverture observée : Biens (emplacements, contenant, items, objectifs Vendre/Réparer, valorisations $ et ♥), Stock (niveaux 1·½·¼·0), À acheter (prix cibles), Actions (manuelles + issues d’objectifs), 11 rappels / cloche 5 / 9 alarmes OS.

---

## 3. Mécanismes réutilisés

- `TreeInteractionCoordinator` / `infoOpen` / balayages LTR-RTL
- `InventoryInlineSheet` + `ReminderConsultationLabel` (lecture seule)
- `ReminderConfigPanel` sous-ligne (C1) pour Stock / À acheter / Actions
- `ReminderPolicy` + canal natif (planification, suspension Stock 0)
- `BackupExporter` / `InventoryEngine` pour la graine

Aucun second moteur arborescent, dialogue de configuration, ni page dédiée.

---

## 4. Acquis préservés

- Socle arborescent V4-03 (quatre espaces)
- Intégration rappels sous-ligne V4-05-C1 (hors Biens)
- Cloche V4-05 et navigation contextuelle
- Récurrence / planification V4-04-C2
- `firstInstallTime` appareil conservé (`2026-11-25`)
- Ancres d’expérimentation : échéances futures 1 / 2 / 3 / 7 jours non réinitialisées après install

---

## 5. Recentrage — synthèse fonctionnelle

- **Biens** : mémoire des possessions (valorisations, objectifs, médias) — intentions → Actions.
- **Stock / À acheter / Actions** : rappels directs ou d’action selon le contrat V4-05-C2.
- Références actualisées : `docs/invetory-v4.md`, `docs/v4-contrats-actions-rappels.md` §4.1.

---

## 6. Couverture inventaire démo

| Domaine | Représentation |
|---|---|
| Arborescence Biens | Appartement → Chambre / Cuisine / Garage ; Support (contenant) |
| Valorisation financière | Ordinateur 450 $, Cafetière 89 $, Voiture 2 500 $ (+ totaux sous-arbre) |
| Valorisation sentimentale | Guitare 4/5, Album photos 5/5 (cœur) |
| Objectifs | Vendre (Ordinateur), Réparer (Cafetière) → actions dérivées |
| Stock | Garde-manger / Salle de bain ; Café½ Farine0 Riz1 Huile¼ Savon½ Dentifrice¼ |
| À acheter | Cordes, Lampe, Serviettes (+ prix cibles) |
| Actions | 9 (manuelles + objectifs) |
| Rappels | 11 : actifs pertinents (cloche), suspendu Farine (0), désactivé Savon, futurs Huile/Riz/Dentifrice/Numériser |
| Médias | non forcés dans la graine (capacité existante ; pas de fixture photo obligatoire) |

---

## 7. Observations appareil (Motorola)

| Parcours | Résultat |
|---|---|
| `adb install -r` `+6112` | Success · `versionCode=8112` · `firstInstallTime` conservé |
| Remplacement SQLite démo C2 + clear schedules | OK ; réconciliation → **9** alarmes OS |
| Biens · valorisations | $ et cœurs visibles ; totaux agrégés |
| Biens · appui moyen (Guitare) | Sous-ligne chemin `Inventaire → Appartement → Chambre → Support` + crayon |
| Biens · balayage LTR (Ordinateur) | Renommer / Retirer / Supprimer — **pas** Rappel |
| Stock · appui moyen (Café) | Chemin + `Rappel · 3 jours · Actif` |
| Stock · balayage | Renommer / Supprimer / **Rappel** |
| Cloche | 5 entrées : 3 Actions + Café + Cordes (aucun nœud Biens) |
| Actions | Projection + objectifs Vendre/Réparer visibles |

---

## 8. Sauvegarde de référence

| Artefact | Chemin |
|---|---|
| SQLite démo | `dist/android/demo-v4-05-c2/inventory-demo.sqlite` |
| `.invbackup` | `dist/android/demo-v4-05-c2/inventory-v4-05-c2-demo-reference.invbackup` |
| Captures / dumps | `dist/android/demo-v4-05-c2/c2-*.png` / `c2-*.xml` |
| Schedules post-réconciliation | `dist/android/demo-v4-05-c2/schedules.xml` |

---

## 9. Limites et réserves

- Réception physique utilisateur (semaine d’expérimentation) **non** assimilée à cette livraison.
- Médias / documents absents de la graine (volontaire ; capacité déjà livrée ailleurs).
- Libellés de consultation rappel (`N semaines`) non peaufinés (réserve C1).
- Lignes historiques rappel Biens : non présentes en démo ; si une base utilisateur en contient, elles restent en SQLite sans planification ni UI — devenir ultérieur hors mandat.

---

## 10. Versionnement

| Champ | Valeur |
|---|---|
| pubspec | `2.0.0+6112` |
| versionCode arm64 | **8112** (= build number + 2000) |

---

## 11. Verdict

### **ACQUIS FONCTIONNELS RÉTABLIS — INVENTAIRE REPRÉSENTATIF — PRÊT POUR RÉCEPTION PHYSIQUE AVANT EXPÉRIMENTATION.**

Livraison technique et observations adb sur Motorola. Pas de réception utilisateur déclarée.

**Arrêt.** Pas de V4-06 / V4-07. Pas de commit / push.
