# V4-14-C5 — Consolidation de la fluidité et de la continuité du défilement des roulettes de position

**Date :** 11 décembre 2026  
**Identifiant :** `v4-14-c5`  
**Base :** V4-14-C4 `2.0.0+6149` (réception utilisateur **non conforme** — fluidité / défilement continu)  
**Livré / installé :** `2.0.0+6153` · Motorola arm64 **8153** (ADB USB `ZT322P23HJ`)  
**APK :** `dist/android/inventory-v4-14-c5-fluidite-defilement-roulettes-position-2.0.0+6153-arm64-debug.apk`  
**Données :** préservées (`firstInstallTime` 2026-11-25) — **aucune modification des données utilisateur**  
**Annexes :** `docs/rapport-v4/_v4-14-c5/`  
**Références :** V4-14…C4 ; `InventoryCompactRoulette` ; `listContainmentCandidates` ; V4-REF-01

---

## 1. Causes identifiées de l’insuffisance de fluidité

Qualification différentielle après C4 (contenu et parcours 8/8 validés, amortissement balistique utile) :

| Phase | Observation | Cause |
|---|---|---|
| Contact tactile | Le `ListWheel` avançait, mais la sélection **paraissait** sauter d’un libellé opaque à l’autre | Overlay inférieur opaque peignant en permanence la sélection par-dessus la roue, avec items de roue « vides » / non peints |
| Pendant le geste | Pas de glissement visible des lignes ; sensation de remplacement abrupt | Même cause : la roue peinte n’était pas visible sous l’overlay |
| Après relâchement | Snap correct ; fling hard n’envoyait plus Inventaire→Garage | `_DampedFixedExtentScrollPhysics` (C4) — **conservé**, n’est **pas** la cause de l’absence de fluidité pendant le contact |
| Géométrie | Tentative d’agrandir le viewport pour « montrer » le défilement | Rejetée : overflow / surface agrandie — hors mandat |

**Conclusion :** l’insuffisance perçue était surtout une **discontinuité visuelle pendant le maintien du contact**, pas une absence de candidats ni un défaut isolé de l’amortissement balistique.

---

## 2. Corrections réalisées

Fichiers principaux :

- `lib/app/inventory_parent_field.dart` — `_ParentTreeRoulette` stateful
- `lib/app/inventory_compact_roulette.dart` — `onScrollActivity` (déjà présent) ; `dampenBallistic` inchangé pour la position

Mécanisme C5 :

1. **Peindre** les lignes du `ListWheel` (`_ParentTreeRow`, sans `InkWell` — acquis C3).
2. **Masquer temporairement** l’overlay de sélection inférieur pendant l’activité de défilement (`AnimatedOpacity` 0 pendant scroll, 1 au repos) via `onScrollActivity` / `ScrollStart`–`ScrollEnd`.
3. Conserver l’overlay parental supérieur (`IgnorePointer`) et la géométrie C1 (**2 × 34**).
4. Conserver `dampenBallistic: true` (C4) — maîtrise au relâchement distincte de la fluidité pendant le geste.

Surface visuelle de la roulette **non agrandie**.

---

## 3. Mécanismes existants réutilisés ou prolongés

| Mécanisme | Rôle |
|---|---|
| `InventoryCompactRoulette` / `ListWheelScrollView` | Moteur de défilement continu déjà utilisé ailleurs |
| `onScrollActivity` | Signal start/end pour piloter l’opacité de l’overlay |
| `_DampedFixedExtentScrollPhysics` | Snap sans côte balistique disproportionnée (C4) |
| `_directParentOf` + overlay parental | Contexte 2 lignes (C1) |
| `listContainmentCandidates` | Admissibilité / ordre DFS inchangés (C4) |
| Items peints sans `InkWell` | Toucher non bloqué (C3) |

Aucune sélection parallèle ; pas de refonte générale des roulettes.

---

## 4. Preuves — défilement continu pendant le maintien du contact

**Vidéos (dynamique, non assimilables à des captures statiques) :**

- `c5-geste-lent-continu.mp4` — geste lent multi-positions
- `c5-fluidite-defilement.mp4` — enchaînement continu / inversion / fling
- `c5-6153-continu.mp4` — confirmation sur build livré **8153**

**Frames extraites pendant le geste** (`preuve-frame-pendant-a/b/c.png`, bande roulette) : transitions visibles Inventaire → Appartement → Chambre / Support, avec lignes qui glissent (pas un simple remplacement de texte).

**ADB (8153) :** un seul swipe `Inventaire → Cuisine` ; inversion sans rechargement de fiche `Cuisine → Chambre`.

---

## 5. Preuves — parcours, arrêt, inversion, relâchement

| Critère | Résultat | Preuve |
|---|---|---|
| Défilement continu, contact maintenu | oui | vidéos + frames pendant geste |
| Plusieurs positions / un geste | oui | Inventaire→Support (8151) ; Inventaire→Cuisine (8153) |
| Arrêt / vitesse maîtrisée | oui (geste lent ≈ vitesse nulle en fin de course) | `c5-geste-lent-continu.mp4` |
| Inversion sans relâcher le parcours | oui (geste inverse immédiatement après) | Cuisine→Chambre (8153) ; Support→Chambre (session 8151) |
| Continuity visuelle | oui | frames mid-scroll peintes |
| Stabilisation au relâchement | oui | snap fixed-extent + dampen |
| Hard fling depuis Inventaire | **Table Assis Debout** (8153) / **Balcon** (session antérieure) — **pas Garage** | C4 préservé ; avance = course du drag, pas côte libre |
| Parcours 8/8 cran/cran | oui | `path2-1`…`path2-7` : Inventaire→…→Garage |

Ordre qualifié (identique C4) :

`Inventaire → Appartement → Chambre → Support De Guitare → Table Assis Debout → Cuisine → Balcon → Garage`

---

## 6. Contexte parental et parcours complet

- Ligne supérieure = parent direct ; vide à la racine Inventaire.
- Ex. observé : **Appartement** / **Chambre** (`91-6153-qualify.png`, `92-parent-chambre-8153.png`).
- Parent stable sur frères ; se met à jour aux changements de branche.
- Icônes, couleurs, traits, compteurs, `+` / création d’emplacement : préservés.
- Compteurs a11y peuvent varier selon l’état réel des données (ex. Chambre) — hors mandat C5.

---

## 7. Non-régression

| Zone | Statut |
|---|---|
| Autres roulettes | `dampenBallistic` défaut `false` — inchangé |
| Contrats sélection / admissibilité | inchangés |
| Données utilisateur | `install -r` ; `firstInstallTime` 2026-11-25 |
| V4-RAP / chantiers parallèles | non engagés dans ce mandat |
| Coexistence défilement de fiche | swipes sur roulette sans quitter la fiche Nouveau bien |

---

## 8. Limites de qualification

- Les injections ADB ne reproduisent pas un doigt humain qui **maintient** le contact avec plateau / reverse sans « lift » physique ; les enchaînements swipe lent + swipe inverse + vidéo mid-geste en sont le substitut instrumenté.
- Une succession de captures au repos **n’est pas** présentée comme preuve de fluidité ; la preuve dynamique repose sur les **vidéos** et frames **pendant** le geste.
- Observation visuelle utilisateur au doigt : **réception en attente**.
- Builds intermédiaires 6151/6152 : artefacts ; livrable = **6153 / 8153**.

---

## 9. Statut V4-14-C4

Réception utilisateur de C4 (`2.0.0+6149`) : **non conforme** sur la fluidité du défilement continu (parcours / contenu / amortissement balistique utiles mais expérience cran-par-cran / remplacements abrupts). Correctif : **le présent C5**.

---

## 10. Verdict

### **DÉFILEMENT CONTINU RÉTABLI PENDANT LE CONTACT — PARCOURS 8/8 ET CONTEXTE PARENTAL PRÉSERVÉS — FLING BALISTIQUE TOUJOURS AMORTI — INSTALLÉ 8153 — RÉCEPTION UTILISATEUR NON CONFORME (LAG / DOUBLE AFFICHAGE)**

Réception utilisateur : fluidité insuffisante (lag) et sensation de double affichage liée à l’overlay de sélection + fade au scroll. Correctif : **V4-14-C6** (`2.0.0+6155`).

**Arrêt du mandat C5** — poursuite sous C6.
