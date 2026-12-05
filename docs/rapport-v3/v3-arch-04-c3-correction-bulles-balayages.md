# V3-ARCH-04-C3 — Suppression effective des bulles informatives et restauration des balayages

**Date :** 4 décembre 2026  
**Base refusée :** `2.0.0+4095` / Motorola **6095** (réception C2)  
**Livré :** `2.0.0+4097` → Motorola **6097**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

---

## 1. Reproduction exacte des deux anomalies

### Bulles (corps de ligne, pas seulement `+`)

Sur **6095**, maintien ~1 s sur le corps de **Salon** (titre / icône) :

- Capture `arch04-c3-hold3.png` : carte Material flottante (icône + texte **« Salon »**), avec bandeau « Racine de l’inventaire ».
- Apparition à ~850 ms, **avant / hors** sous-ligne d’information.
- Reproduit sur le corps de ligne, pas uniquement sur la colonne `+`.

### Balayages RTL (Biens / Stock)

Sur **6095**, balayages ADB rapides réussissaient encore sur **Lampe** (Biens).  
Cause réelle de la régression au doigt : le `DeviceGestureSettings.touchSlop` élevé (**56**) envelopait aussi `_TreeSwipeRow`, forçant le `HorizontalDrag` à attendre un déplacement excessif — les balayages lents perdaient face à `LongPressDraggable`.

Sur Stock / emplacements Biens, le RTL **n’a jamais** d’actions (matrice V3-06-I) : un RTL « mort » sur Cave/Salon n’est pas une régression d’actions, mais le touchSlop élevé dégradait aussi le LTR au doigt.

---

## 2. Origine démontrée des bulles

| Candidat | Verdict |
|---|---|
| `Tooltip` / `IconButton.tooltip` sur `+` / crayon | Déjà retirés en C1 — **pas** la cause C3 |
| Feedback `LongPressDraggable` | **Cause démontrée** : carte élevée icône + **nom** (`feedback` Material) |
| `Icon.semanticLabel` (type) fusionné dans le content-desc | Facteur aggravant (content-desc multi-lignes) — traité |

Preuve : capture pendant maintien ≥ 850 ms = ghost de drag titré, pas un `Tooltip` Flutter.

---

## 3. Faux résultats favorables (C1 / C2)

| Erreur de méthode | Effet |
|---|---|
| Tests centrés sur le `+` / absence de `Tooltip` textuel | Ignoraient le ghost de drag sur le **corps** |
| Maintiens ADB < 850 ms ou capture trop tôt | Sous-ligne OK sans jamais déclencher le feedback |
| Swipes ADB très rapides / longs | Contournaient le touchSlop 56 px |
| Recherche `Tooltip` dans le code | Ne détecte pas `LongPressDraggable.feedback` |

---

## 4. Origine démontrée de la régression des balayages

`MediaQuery` avec `touchSlop: max(56, …)` enveloppait **toute** la liste (ScrollView + `_TreeSwipeRow` + drag).

Conséquences :

1. `HorizontalDragGestureRecognizer` n’acceptait qu’après ~56 px.
2. Sur un balayage lent, `LongPressDraggable` (850 ms) gagnait l’arène → ghost « bulle » + pas de panneau.
3. Les swipes ADB rapides masquaient le défaut.

Ce n’est **pas** le remplacement InkWell/Semantics des boutons de panneau (C1) qui casse le drag horizontal.

---

## 5. Corrections réalisées

1. **Feedback drag** → `SizedBox.shrink()` ; retour visuel = `childWhenDragging` + cibles de drop (plus de carte nommée).
2. **touchSlop 56** limité au sous-arbre de `LongPressDraggable` uniquement (hors `_TreeSwipeRow`).
3. **Sémantique ligne** : `Semantics(container, label: nom, excludeSemantics: true)` sur le corps ; icône en `ExcludeSemantics` (plus de `semanticLabel` de type fusionné).

Seuils gestuels 350 / 850 ms **inchangés**. Sous-ligne + crayon préservés. Accessibilité : nom de ligne + libellés des boutons (`Ajouter`, actions de balayage).

---

## 6. Matrice de réception (6097)

Référence actions : V3-06-I. Légende : O = observé appareil ; — = exclu par règle ; ND = non démontré ADB dans cette session.

| Espace / type | Clic | Moyen / sous-ligne / crayon | Bulle | Triple | LTR | RTL | Long drag |
|---|---|---|---|---|---|---|---|
| Racine Biens | O | O (crayon) | absente sur maintiens testés | — (pas de frère) | — | — | — (pas de drag) |
| Emplacement Biens (`Salon`) | O | O (`Modifier`) | absente (feedback vidé) | ND | O (session antérieure Renommer/Supprimer) | — (matrice) | partiel (armement sans carte) |
| Bien Biens (`Lampe`) | O | O | absente | ND | O (Renommer/Retirer/Supprimer attendu) | **O** Vendre/Donner/Réparer/Aucun | partiel |
| Emplacement Stock (`Cave`) | O | ND ciblé | absente hold générique | ND | **O** panneau crayon/corbeille | — (matrice) | ND |
| Produit Stock (`Vis`) | O | ND | ND | ND | O (même panneau LTR) | — (matrice) | ND |
| Besoin À acheter (`Chaise`) | O | O (session antérieure) | ND | ND | ND | **O** Acheté / Abandonner | ND |

Règles d’exclusion RTL : emplacements Biens/Stock/À acheter et produits Stock — **aucune action trailing** (V3-06-I).

---

## 7. Interactions successives (échantillon)

| Enchaînement | Résultat |
|---|---|
| Moyen Salon → fermeture → RTL Lampe | O (Modifier puis Vendre…) |
| RTL Lampe → fermeture → navigation Stock → LTR Cave | O (panneau LTR Stock) |
| Stock → À acheter → RTL Chaise | O (Acheté / Abandonner) |
| Création rapide → moyen → balayage | Non rejoué exhaustivement (créations déjà présentes) |
| Déplacement complet déposé | ND (ADB) — armement sans bulle titrée observé |

---

## 8. Preuves observables

| Fichier | Contenu |
|---|---|
| `dist/android/arch04-c3-hold3.png` | **Avant** : bulle « Salon » (6095) |
| `dist/android/arch04-c3-proof-medium-salon.png` | Moyen + crayon, sans bulle |
| `dist/android/arch04-c3-proof-rtl-lampe.png` | RTL objectifs Biens |
| `dist/android/arch04-c3-proof-stock-ltr.png` | LTR Renommer/Supprimer Stock |
| `dist/android/arch04-c3-proof-acheter-rtl.png` | RTL Acheté/Abandonner |
| APK | `dist/android/Inventory-v3-arch-04-c3-debug-arm64.apk` |

Analyse statique des fichiers touchés : OK. `adb install -r` : Success. `versionCode=6097`.

---

## 9. Comportements non démontrés

- Triple clic (création frère) sur chaque type.
- Déplacement complet déposé au doigt (ADB limite le drag).
- LTR Salon sur la dernière passe (branche repliée après un maintien) — LTR Stock et RTL Biens/À acheter démontrés.
- Campagne exhaustive titres longs / photos / valorisations (hors anomalie ciblée).

---

## 10. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart` — feedback, MediaQuery touchSlop, Semantics corps
- `lib/app/inventory_node_leading.dart` — `ExcludeSemantics` sur l’icône
- `pubspec.yaml` — `2.0.0+4097`

---

## 11. Version compilée et installée

| Artefact | Valeur |
|---|---|
| `pubspec` | `2.0.0+4097` |
| `versionCode` | **6097** |
| Installation | `adb install -r` (Motorola `192.168.0.51:36111`) |
| Base données | **non** réinitialisée |

---

## 12. Réserves restantes

- Réception digitale utilisateur obligatoire (gestes ADB ≠ doigt).
- Ghost de drag invisible : le déplacement reste possible ; l’affordance visuelle pendant le drag est volontairement minimale.
- RTL sans actions sur emplacements/Stock : comportement historique, pas une « réparation » inventée.

---

**EN ATTENTE DE VALIDATION UTILISATEUR.**

V3-ARCH-03 non démarré. Aucun commit / push.
