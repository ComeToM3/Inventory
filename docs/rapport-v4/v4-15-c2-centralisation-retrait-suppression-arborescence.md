# V4-15-C2 — Centralisation des actions de retrait et de suppression

**Date :** 13 décembre 2026  
**Identifiant :** `v4-15-c2` (mandat reçu : `V4-15`)  
**Build :** `2.0.0+6170` · arm64 **12170**  
**APK :** `dist/android/inventory-v4-15-c2-centralisation-retrait-suppression-2.0.0+6170-arm64-debug.apk`  
**Install Moto :** **OK** — `versionCode=12170` · `firstInstallTime` préservé  
**Données :** non modifiées  

---

## 1. Options retirées des fiches de modification

| Espace / type | Retiré de la fiche | Conservé sur la fiche |
|---|---|---|
| Biens — bien / bien-contenant | **Retirer de l’inventaire**, **Supprimer** | (aucune barre secondaire) |
| Biens — emplacement | **Supprimer** | Transformer en contenant |
| Stock — produit | **Supprimer** | Mouvements de stock |
| À acheter — besoin | **Supprimer** | Acheter, Abandonner |

Mécanismes d’exécution et dialogues de confirmation retirés de `InventoryCreationScreen` (plus d’appel fiche).  
Aide « Gestion » : pointe vers le balayage vers la droite.

---

## 2. Actions LTR (swipe droite) par arborescence

Mécanismes existants réutilisés (`TreeGesturePolicy`, `TreeSwipeRow`, confirmations arbre). Aucune action inapplicable ajoutée.

| Arborescence | Élément | LTR (→) |
|---|---|---|
| **Biens** | Emplacement (non racine) | Renommer · **Supprimer** |
| **Biens** | Bien / bien-contenant | Renommer · **Retirer** · **Supprimer** |
| **Stock** | Produit | Renommer · **Supprimer** |
| **À acheter** | Besoin | Renommer · **Supprimer** |
| Racines permanentes | — | pas de swipe |

RTL (←) inchangé : objectifs (biens), Acheter / Abandonner (besoins).  
**Actions** : retrait d’action déjà via swipe dédié — hors périmètre des fiches nœud Biens/Stock/À acheter.

Règles métier, protections (enfants, actions liées, racines), motifs de retrait et historique : **inchangés** (chemins arbre uniquement).

---

## 3. Vérifications

| Niveau | Résultat |
|---|---|
| Analyze | OK (`inventory_creation_screen`, `app_strings`) |
| Tests | `tree_gesture_and_geometry_test` · `tree_interaction_coordinator_test` |
| Compilé / installé | **12170** · Inventory au premier plan |
| Réception | en attente propriétaire |

---

## 4. Verdict

**Objectif satisfait dans le périmètre vérifié.** Réception propriétaire en attente — arrêt.
