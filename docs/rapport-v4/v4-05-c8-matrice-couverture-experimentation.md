# V4-05-C8 — Matrice de couverture fonctionnelle (cohérence comportementale)

**Graine :** `dist/android/demo-v4-05-c8/inventory-v4-05-c8-experimentation-reference.invbackup`  
**App :** V4-05-C7 `2.0.0+6125` / **8125**  
**Usage :** guide **facultatif**.

Légende rappels : **Cloche** · **Actif** · **Off** · **Report** · **∅** · **Ponctuel** · **Entretien**

---

## 1. Biens

| Capacité | Élément(s) | Observable |
|---|---|---|
| Emplacements / profondeur | Appartement → Chambre / Cuisine / Bureau / Garage | Hiérarchie |
| Contenant | Support de guitare | Contenant bleu |
| Bien + ♥ | Guitare 4/5, Album 5/5 | Trailing sentimental |
| Bien + $ | Ordinateur 450 $, Cafetière 89 $, Voiture 4 500 $, Chaise 45 $, Livres 12 $ | Totaux |
| Quantité > 1 | Livres ×3 | Quantité + total |
| Objectifs Vendre / Réparer / Donner | Ordinateur, Cafetière, Chaise | Actions dérivées |
| Lieu d’achat | Guitare | Fiche |
| Consultation / balayages / move | Tout nœud non racine | Au doigt |
| Photo / documents | — | **Hors seed** |

## 2. Stock

| Niveau | Produit | Lien |
|---|---|---|
| 1 | Riz | — |
| 3/4 | Pâtes | — |
| 2/4 | Café, Savon | Café visible sans nag artificiel |
| 1/4 | Huile (cuisine), Dentifrice | — |
| 0 | Farine | ↔ À acheter Farine |
| Pas de rappel nœud | Tous | Contrat C6 |

## 3. À acheter

| Besoin | Lien naturel |
|---|---|
| Cordes de guitare 15 $ | ↔ action Changer les cordes |
| Farine 4 $ | ↔ Stock Farine 0 |
| Lampe de bureau 35 $ | Bureau |
| Serviettes ×2 · 7,50 $ | Linge |

## 4. Actions & rappels (intentions)

| Action | Nature | Rappel | Semaine |
|---|---|---|---|
| Changer les cordes | Ponctuel | 7 j · **Report** 2 j | Attend l’achat |
| Nettoyer la guitare | Entretien | **30 j** · échéance ~J+2–3 | Mensuel |
| Ajuster le chevalet | Ponctuel | **∅** | Activer si besoin |
| Détartrer | Entretien | **30 j** · **Cloche** | Mensuel en retard |
| Sauvegarder les fichiers | Entretien | **7 j** · **Cloche** | Hebdo oublié |
| Numériser l’album | Ponctuel | **14 j** · **Cloche** | Projet |
| Vérifier pression pneus | Ponctuel | **30 j** · ~J+3 | Avant trajet |
| Prendre RDV vidange | Ponctuel | **30 j** · **Cloche** | Pas une récurrence courte |
| Ranger le garage | Ponctuel | **14 j** · **Cloche** | Projet emplacement |
| Trier les livres | Ponctuel | **14 j** · **Cloche** | Declutter |
| Réparer (objectif) | Ponctuel | **7 j** · **Cloche** | Panne |
| Donner (objectif) | Ponctuel | **14 j** · Actif | Pas urgent |
| Vendre (objectif) | Ponctuel | **30 j** · **Off** | Pause |

## 5. Non couvert **naturellement** en 7 jours (documenté, non forcé)

| Capacité | Pourquoi absente du seed |
|---|---|
| Fréquence **1 jour** | Aucun entretien ménager crédible au quotidien dans cet inventaire |
| Fréquence **3 jours** | Pas d’intention ordinaire à ce rythme ; observable via cycle trailing |
| Intervalle **custom 10 j** | Aucune tâche crédible à 10 j ; cycle trailing depuis un preset suffit |
| Photo / document binaire | Capture réelle pendant la semaine |
| Rappels nœud Stock/À acheter/Biens | Retirés (C6) |
| V4-06 / V4-07 | Hors périmètre |
