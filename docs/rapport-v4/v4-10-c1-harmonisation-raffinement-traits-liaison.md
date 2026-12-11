# V4-10-C1 — Harmonisation arborescente et raffinement des traits de liaison

**Date :** 11 décembre 2026  
**Identifiant :** `v4-10-c1`  
**Base :** V4-10 `2.0.0+6132` · réception utilisateur (rails frères / sous-arbres)  
**Livré / installé :** `2.0.0+6133` · Motorola arm64 **8133** (ADB USB)  
**APK :** `dist/android/inventory-v4-10-c1-traits-liaison-2.0.0+6133-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25)  
**Annexes :** `docs/rapport-v4/_v4-10-c1/`  
**Références :** V4-10 ; V4-08-C2 ; V4-05-C7 ; UX §2 bis ; V4-REF-01

---

## 1. Divergences arborescentes identifiées

### 1.1 Tracé (commun — injustifié)

| Observation (après V4-10) | Cause | Nature |
|---|---|---|
| Rail vertical d’un parent traversant toute la sous-arborescence ouverte d’un enfant pour rejoindre un frère plus bas (ex. Inventaire → …descendants d’Appartement… → Garage) | `continuesBelow` restait vrai dès qu’un frère existait plus loin, même séparé par des descendants | Lisibilité — confusion de niveaux |
| Accumulation de verticales parallèles dans les branches ouvertes multi-niveaux | Même règle appliquée à chaque niveau d’ancêtre | Conséquence du critère « frère ultérieur » |

V4-10 avait correctement coupé les rails des branches **closes**. Il conservait encore le rail classique « frère ultérieur = continuité », rejeté par la réception pour les frères séparés par une sous-arborescence ouverte.

### 1.2 Présentation par espace (intentionnelle — préservée)

| Espace | Particularité V4-08-C2 | Divergence injustifiée de tracé ? |
|---|---|---|
| Biens / Stock | Lignes compactes titres + icônes + embranchements | Non — même `TreeHierarchy` |
| À acheter | Ancêtres dépliés = icônes seules | Non — même gouttière / peintre |
| Actions | Chemin horizontal condensé `A › B › C` | Non — slots → même `guideForDepth` |

Aucune bifurcation de moteur gestuel ni de politique géométrique entre espaces. Pas de correction de présentation C2.

---

## 2. Corrections apportées au tracé

**Règle V4-10-C1** (`TreeHierarchy.continuesBelowFor` / `adjacentSiblingContinues`) :

Un rail à l’axe d’ancêtre `L` ne continue sous la ligne courante **que si** :

1. la ligne courante est elle-même à la profondeur `L+1`, et  
2. la ligne **immédiatement** suivante est un frère à la même profondeur.

Conséquences :

- Frères **adjacents** (repliés ou feuilles collées) : T puis L — inchangé.  
- Frère au-delà d’une sous-arborescence ouverte : **pas** de rail traversant les descendants ; le frère ultérieur se lit par indentation + coude.  
- Parent ouvert : L + `drawDescentStem` vers le premier enfant — pas de T « vers le frère lointain ».  
- Acquis V4-10 (pas de rails d’ancêtres pour branches closes / `nextDepth > level` naïf) : conservés, affinés.

Indent, espacements, densité, couleurs, icônes, grammaire tactile : non modifiés.

---

## 3. Mécanismes réutilisés

- `TreeHierarchy` / `TreeHierarchyGuidePainter` / `TreeHierarchyGutter`  
- `InventoryTreeScreen` (Biens, Stock, À acheter) — following depths + quick-add  
- `ActionsTreeScreen` — same API sur slots condensés  
- Géométrie C7 (`guideAxisX`, `minElbowRun`, accents)

Pas de second système de liaison.

---

## 4. Particularités intentionnelles préservées

- Biens / Stock : densité et titres complets (C2).  
- À acheter : ancêtres icônes-only.  
- Actions : chemin condensé + révélation segment.  
- Projections / visibilité / opérations métier propres à chaque espace.  
- Corrections parallèles du dépôt (dont chaîne V4-09) : non touchées.

---

## 5. Vérifications comparatives (quatre espaces)

| Preuve | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| Tests `continuesBelow` V4-10/C1 | 4/4 OK |
| Build APK arm64 `+6133` | OK |
| `adb install -r` USB | **Success** · `versionCode=8133` · `firstInstallTime` conservé |
| Captures | `_v4-10-c1/01-biens.png` … `04-actions.png` |
| Mesures Biens (gutter) | Rails ~26/~54 absents sous Appartement ouvert ; Garage par indent + coude — `mesures-biens.txt` |
| Stock max axes gris | **2 → 1** |
| Actions max axes gris | **5 → 1** |

Cas unitaires : frères adjacents (T) ; frère au-delà d’un sous-arbre (pas de rail) ; parent ouvert (L + descente) ; dernier frère (L).

---

## 6. Fichiers

| Fichier | Action |
|---|---|
| `lib/app/tree/tree_hierarchy.dart` | Règle C1 `adjacentSiblingContinues` |
| `test/app/tree/tree_gesture_and_geometry_test.dart` | Cas C1 |
| `pubspec.yaml` | `2.0.0+6133` |
| `docs/invetory-v4.md` | Pointeur C1 |
| `docs/rapport-v4/_v4-10-c1/` | Captures + mesures |
| APK dist | `inventory-v4-10-c1-traits-liaison-2.0.0+6133-arm64-debug.apk` |

---

## 7. Réserves

- Réception visuelle tactile restante.  
- Sous Actions, coudes locaux selon profondeur des slots condensés ; plus de rail « frère lointain » au sens C1.

---

## 8. Verdict

### **HARMONISATION ET LIAISONS C1 LIVRÉES — INSTALLÉES MOTOROLA — PRÊT POUR RÉCEPTION VISUELLE**

Rails superflus à travers sous-arborescences ouvertes éliminés ; présentations V4-08-C2 préservées. **Arrêt.**
