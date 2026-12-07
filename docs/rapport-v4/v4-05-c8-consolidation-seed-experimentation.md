# V4-05-C8 — Consolidation du seed et préparation à l’expérimentation réelle

**Date :** 6 décembre 2026  
**Nature :** données d’expérimentation — **aucun** changement de comportement applicatif  
**App conservée :** V4-05-C7 `2.0.0+6125` · Motorola arm64 **8125** (référence réceptionnée)  
**Graine :** `tool/seed_v4_05_c8_demo_inventory_test.dart`  
**Artefacts :** `dist/android/demo-v4-05-c8/`  
**Matrice :** `docs/rapport-v4/v4-05-c8-matrice-couverture-experimentation.md`  
**Guide 7 j :** `docs/rapport-v4/v4-05-c8-guide-experimentation-sept-jours.md`  
**Correctif cohérence :** `docs/rapport-v4/v4-05-c8-coherence-comportementale-seed.md`

---

## 1. Lacunes du seed antérieur (C6)

| Lacune | Impact expérimentation |
|---|---|
| Objectif **Donner** absent | Parcours objectif incomplet |
| Niveau Stock **3/4** absent | Graduation C2 incomplète |
| Pas de quantité Biens > 1 | Total $ / quantité peu exercés |
| Pas d’action sur **emplacement** | Capacité V4-03 non ancrée |
| Pas d’action **sans** rappel | Activation LTR peu naturelle |
| Pas de **snooze** préparé | Report difficile à observer en J0–J2 |
| Pas d’intervalle **custom** | Cycle trailing depuis hors-grille non préparé |
| Farine à 0 sans besoin À acheter homonyme | Parcours Stock ↔ À acheter faible |
| Médias absents | Acceptable (volontaire) ; inchangé |

C6 restait utile ; C8 densifie sans multiplier les micro-exemples isolés.

---

## 2. Modifications apportées

- Nouvelle graine Engine-only (pas d’INSERT SQL ad hoc) → SQLite + `.invbackup`.
- Récit unique **Appartement** : Biens / Stock / À acheter / Actions reliés.
- Rappels **uniquement** sur Actions (contrat C6).
- Ancrages temporels via `clock` de seed **uniquement à la génération** — pas d’accélération runtime pendant la semaine.
- Documents matrice + guide 7 jours.
- `docs/invetory-v4.md` : pointeur C8.

**Non modifié :** code produit, `pubspec`, APK, contrats runtime.

---

## 3. Contenu consolidé (synthèse)

| Espace | Contenu |
|---|---|
| Biens | Appartement → Chambre (Support/Guitare, Ordinateur Vendre, Album ♥, Livres ×3), Cuisine (Cafetière Réparer), Bureau (Chaise Donner), Garage (Voiture) |
| Stock | Garde-manger : Riz 1, Pâtes 3/4, Café 2/4, Huile 1/4, Farine 0 ; Salle de bain : Savon 2/4, Dentifrice 1/4 |
| À acheter | Cordes, Farine, Lampe, Serviettes ×2 (+ prix) |
| Actions | 14 (manuelles + Vendre/Réparer/Donner ; notes ; action Garage ; 1 sans rappel) |
| Rappels | 13 action-only : cloche, report 2 j, 1/3/7/10/14/30, un Off |

Génération observée : `actions=14` · `reminders=13` · `bell=3` · `.invbackup` **36 635** o.

---

## 4. Capacités couvertes / limites

Voir matrice. **Hors seed naturel :** photo/document binaire, caméra/SAF bout-en-bout, Doze OEM, possessions personnelles réelles, V4-06/V4-07.

---

## 5. Motorola et données personnelles

| Étape | Statut |
|---|---|
| Préserver APK C7 | **Oui** — `versionCode=8125` · `firstInstallTime` 2026-11-25 · pas de réinstall |
| Artefacts seed prêts | **Oui** — `dist/android/demo-v4-05-c8/` |
| Copie de sauvegarde appareil | **Oui** — `motorola-personal-before-c8.sqlite` (pull `files/inventory.sqlite` via `run-as`) |
| `.invbackup` C8 sur appareil | **Oui** — `/sdcard/Download/Inventory-C8/inventory-v4-05-c8-experimentation-reference.invbackup` |
| Restauration graine appliquée | **Non** — volontaire ; l’utilisateur restaure quand il démarre la semaine |

**Démarrage de la semaine (utilisateur) :**

1. (Recommandé) Exporter aussi une sauvegarde `.invbackup` depuis le menu app.
2. Restaurer le fichier Download `Inventory-C8/…-reference.invbackup` via le parcours restauration existant.
3. Laisser la réconciliation des alarmes OS s’exécuter après restauration.
4. Ne pas `adb uninstall`.

---

## 6. Preuves

| Preuve | Résultat |
|---|---|
| `flutter test tool/seed_v4_05_c8_demo_inventory_test.dart` | **OK** |
| Fichiers | `inventory-demo.sqlite` + `…-reference.invbackup` (36 635 o) + `motorola-personal-before-c8.sqlite` |
| Assertions seed | actions≥12 ; donate ; snooze ; custom 10 j ; 5 niveaux ; qty>1 ; action sans rappel ; action emplacement ; rappels action-only |
| Motorola | C7 **8125** intact ; graine en Download ; **pas** de restauration forcée |
| App | Inchangée (C7) |

---

## 7. Verdict

### **SEED CONSOLIDÉ — puis corrigé pour cohérence (voir `v4-05-c8-coherence-comportementale-seed.md`).**

Verdict courant : **SEED FONCTIONNELLEMENT REPRÉSENTATIF ET COMPORTEMENTALEMENT COHÉRENT — PRÊT POUR SEPT JOURS D’UTILISATION RÉELLE.**
