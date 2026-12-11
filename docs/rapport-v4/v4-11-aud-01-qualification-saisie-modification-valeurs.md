# V4-11-AUD-01 — Qualification des mécanismes de saisie et de modification des valeurs

**Date :** 11 décembre 2026  
**Identifiant :** `v4-11-aud-01`  
**Nature :** audit analytique et documentaire — **aucune modification** du code, des données, des configurations ni des présentations  
**État du dépôt examiné :** working tree au **11 décembre 2026** · `pubspec.yaml` `2.0.0+6135` · HEAD publié `7158dbd` (écart V4-REF-01 : livraisons post-V4-07 présentes dans l’arbre, non toutes publiées)  
**Références :** V4-REF-01 ; V4-07 / V4-07-C1 ; V4-08 / C1 / C2 ; UX-CORR-05 ; UX-CORR-06 ; V3-06-H-C2 ; V3-STAB-01-C2 ; `Inventory-UX-Principles.md` §2 bis ; référentiel d’ingénierie

**Statut :** rapport de qualification. Il ne constitue ni un mandat de réalisation, ni une décision produit.

---

## Méthode et limites

| Zone | Contenu examiné |
|---|---|
| Code | `inventory_compact_roulette.dart`, `inventory_valuation_field.dart`, usages dans `inventory_tree_screen.dart`, `inventory_creation_screen.dart`, `inventory_parent_field.dart`, `purchase_acquire_screen.dart`, `actions_tree_screen.dart`, `action_creation_screen.dart`, `reminder_duration_control.dart`, `inventory_ui.dart` (steppers), `tree_hierarchy.dart`, `tree_gesture_policy.dart` |
| Rapports | UX-CORR-05/06 ; V3-06-H-C2 ; V3-STAB-01-C2 ; V4-07-C1 ; V4-08-C1 ; V4-REF-01 |
| Directeurs | principes UX (manipulation directe, mutualisation arborescente) |

**Limites :**

- Aucune mesure instrumentée de fling / friction sur appareil dans ce mandat. Les efforts ci-dessous sont dérivés des constantes de code (cran, `itemExtent`) et d’une estimation de course de fling ; ils ne remplacent pas une réception tactile.
- Pas de requalification des contrats métier de valorisation (cents CAD, niveaux Stock, cœurs).
- Les possibilités listées sont des **orientations de consolidation**, non des exigences ni un plan d’implémentation.

---

## 1. Mécanismes existants et mutualisation

### 1.1 Socle commun

| Composant | Rôle | Mutualisation |
|---|---|---|
| `InventoryCompactRoulette` | Roulettes verticales `ListWheelScrollView` + snap `FixedExtentScrollPhysics` | **Unique** pour montants, parents, cibles d’action, unités de durée |
| `financialStepCents` / `financialMaxStepIndex` | Cran et plage financiers (définis dans `inventory_valuation_field.dart`) | **Partagés** fiche Biens, édition inline Zone B, création rapide Biens |
| `InventoryValuationField` | Rangée `$` / ♥ + contrôle de valeur (fiche / acquisition) | Création-édition Biens ; acquisition vers Biens |
| `InventoryQuantityStepper` / `InventoryStockLevelStepper` | − / valeur / + (pas de roulette) | Fiches quantité / niveau Stock |
| Cycles de tap | Niveau Stock arbre ; ♥ sentimental arbre (V4-07-C1) | Grammaire « un tap = un cran », distincte de la roulette |

**Verdict de mutualisation :** le moteur tactile de roulette est déjà unitaire. Les divergences portent sur **contenu**, **géométrie d’hôte** (fiche vs arbre) et **chrome**, pas sur un second moteur gestuel — conforme à UX §2 bis.

### 1.2 Cartographie par contexte

| Contexte | Mécanisme de valeur | Contenu | Géométrie visuelle | Chrome |
|---|---|---|---|---|
| Fiche Biens — financier | Roulette | 0…100 000 $ par 5 $ (+ valeur hors cran legacy) | 48 × largeur utile | Oui (bordure / fond) |
| Fiche Biens — sentimental | 5 cœurs cliquables | 1…5 | hauteur 48 | Oui |
| Fiche — quantité / Stock | Stepper −/+ | entier ≥ 1 / quarts | boutons 48×48 | Carrés harmonisés |
| Arbre Biens — édition $ (V4-07-C1) | Roulette inline Zone B | même plage / cran financier | **34** × colonne prix **56** | Non |
| Arbre Biens — édition ♥ | Cycle tap sur indicateur | 1…5 | Zone B | Non |
| Arbre Biens — création rapide | Roulette Zone B | même plage / cran | 34 × 56 | Non |
| Arbre Stock | Cycle tap niveau | 5 crans | Zone B | Non |
| Parent (fiche, `compactRoulette`) | Roulette d’options | liste parents | 48 défaut | Oui |
| Actions — création rapide | Roulette cibles | biens / contenants | 34 / 17 | Non |
| Actions — fiche création | Roulette cibles | idem | hauteur hôte 72 (viewport défaut 48) | Oui |
| Rappels — sous-ligne durée | −/+ valeur + roulette **unité** | jours / semaines | 34 / 17 | Non |

Les roulettes non financières (parents, cibles, unités) ont des **listes courtes** : l’effort de parcours n’est pas le sujet critique de ce mandat. Le point sensible est la **roulette financière** (jusqu’à 20 001 crans).

### 1.3 Comportements communs de la roulette

- Sélection centrée dans le viewport ; bande supérieure masquée (`ShaderMask`) ; aperçu de la valeur suivante.
- Drag vertical + fling natif ; accrochage au cran (`FixedExtentScrollPhysics` + `BouncingScrollPhysics`).
- Pas de clavier sur le contrôle financier (acquis UX-CORR-05).
- Hit opaque sur tout le **viewport** du composant (`ColoredBox` transparent), y compris bandes masquées (V3-06-H-C2).
- Arbre (`showChrome: false`) : restauration locale de `touchSlop` plateforme (`kTouchSlop`) pour ne pas hériter du slop drag 56 dp de l’arbre.

### 1.4 Particularités contextuelles

| Particularité | Fiches | Arborescence |
|---|---|---|
| Hauteur / `itemExtent` | 48 / 24 | 34 / 17 |
| Largeur | `Expanded` (rangée) | colonnes fixes Zone B 56 (+ Zone C 40) |
| Persistance | via contrôleur / enregistrement fiche | brouillon session puis ✓ (financier) ; cycle immédiat (♥, Stock) |
| Hors cran 5 $ | conservé jusqu’au premier geste (`_offStepCents`) | édition inline / quick-add : indexation stricte sur crans 5 $ |
| Conflits gestuels | scroll de fiche ordinaire | scroll arbre, swipe, medium/long press, drag |

---

## 2. Progression, précision, sensibilité, accélération

### 2.1 Règles financières établies (code)

| Paramètre | Valeur | Source |
|---|---|---|
| Cran | **5 $** = 500 cents | `financialStepCents` |
| Index max | **20 000** | `financialMaxStepIndex` |
| Plafond affiché | **100 000 $** | `20000 × 500` cents |
| Précision de snap | un cran = un `itemExtent` | `FixedExtentScrollPhysics` |
| Physique | `FixedExtentScrollPhysics(parent: BouncingScrollPhysics(decelerationRate: normal))` | `inventory_compact_roulette.dart` |
| Accélération métier / progressive | **Absente** | aucun multiplicateur de cran, aucun palier selon vitesse ou magnitude |

La « sensibilité » effective est donc celle du framework :

- déplacement en **pixels** → conversion en indices via `itemExtent` (24 dp fiche, 17 dp arbre) ;
- fling → simulation de friction native, puis **repli sur le cran le plus proche** de l’arrêt naturel ;
- pas de mode « gros pas » pendant un fling rapide, pas de décélération dédiée Inventory.

### 2.2 Autres valeurs

| Domaine | Progression | Précision |
|---|---|---|
| Sentimentale fiche | sélection directe 1…5 | cran = 1 |
| Sentimentale / Stock arbre | cycle unitaire au tap | cran = 1 niveau |
| Quantité fiche | ±1 par appui | entier |
| Unité rappel | roulette 2 valeurs | discrète |

---

## 3. Effort de manipulation — grandes valeurs

### 3.1 Cause structurelle

Avec un cran fixe de 5 $, le nombre de crans à parcourir depuis 0 $ est **linéaire** : `valeur / 5`.  
La course tactile minimale (drag sans fling) est ≈ `crans × itemExtent`.

Il n’existe **aucun** mécanisme Inventory qui raccourcisse ce parcours pour les montants élevés. Le fling natif est la seule accélération disponible ; il reste borné par la friction / vélocité Flutter et par la précision du snap au cran 5 $.

### 3.2 Amplitudes représentatives (dérivation code)

Hypothèses : départ à **0 $** ; course drag = `crans × itemExtent` ; « flings approx. » = course / **800 dp** (ordre de grandeur d’une longue balistique, **non mesurée** sur Motorola).

| Cible | Crans | Drag fiche (24 dp) | Drag arbre (17 dp) | Fling approx. fiche | Fling approx. arbre |
|---|---:|---:|---:|---:|---:|
| 25 $ | 5 | 120 | 85 | ≪ 1 | ≪ 1 |
| 100 $ | 20 | 480 | 340 | ~0,6 | ~0,4 |
| 500 $ | 100 | 2 400 | 1 700 | ~3 | ~2 |
| 1 000 $ | 200 | 4 800 | 3 400 | ~6 | ~4 |
| 5 000 $ | 1 000 | 24 000 | 17 000 | ~30 | ~21 |
| 10 000 $ | 2 000 | 48 000 | 34 000 | ~60 | ~43 |
| 50 000 $ | 10 000 | 240 000 | 170 000 | ~300 | ~213 |
| 100 000 $ | 20 000 | 480 000 | 340 000 | ~600 | ~425 |

**Lecture :**

- Faibles montants (≤ ~100–250 $) : effort compatible avec drag + quelques flings — cohérent avec l’intention UX-CORR-05.
- Montants moyens (500–2 500 $) : effort déjà notable ; dépend fortement de la qualité du fling au doigt.
- Montants importants (≥ ~5 000 $) : effort **disproportionné** pour une saisie courante ; la précision fine du cran 5 $ devient un frein de progression, pas seulement un atout d’ajustement.

### 3.3 Déjà présent vs intervention nécessaire

| Capacité | Statut |
|---|---|
| Fling + snap au cran 5 $ | **Présente** |
| Parcours builder (pas de liste préallouée) jusqu’à 100 000 $ | **Présente** |
| Conservation d’une valeur hors cran jusqu’au geste (fiche) | **Présente** |
| Accélération proportionnelle à la vitesse ou à la magnitude | **Absente** — nécessiterait une adaptation |
| Cran variable / mapping non linéaire | **Absent** — nécessiterait une adaptation (et un arbitrage précision) |
| Saisie clavier des grands montants | **Retirée** volontairement (UX-CORR-05) — la réintroduire serait une dénaturation, hors consolidation minimale |

---

## 4. Surfaces visuelles et interactives

### 4.1 Constantes

| Surface | Visuel | Interactif actuel (wheel) |
|---|---|---|
| Roulette fiche | 48 dp haut × largeur `Expanded` ; coins 12 ; bordure | = viewport (hit opaque du composant) |
| Roulette arbre (édition / quick-add) | 34 dp haut × 56 dp large (colonne prix) | = viewport 34×56 centré dans la cellule Zone B |
| Cellule Zone B (ligne) | largeur 56 ; hauteur = hauteur de ligne (padding titre ±6, densités emplacements V4-08) | **marges verticales hors 34 dp** : hors hit du `ListWheel` (enfant centré) |
| Zone C adjacente | 40 dp | boutons trailing distincts |

Commentaire code quick-add (état courant) : une tentative de stretch plein-cellule (V3-06-H-C2) a été **ramenée à une hauteur fixe 34** pour éviter un blocage de layout `IntrinsicHeight` + `ListWheel` (V3-STAB-01-C2). Le hit plein-cellule n’est donc plus l’état effectif.

### 4.2 Possibilités d’élargissement **sans** changer le visuel

Compatible avec la contrainte « ne pas modifier dimensions visuelles, contenants, espacements, densité » :

1. **Réclamer la cellule Zone B entière** (largeur 56 × hauteur de ligne) comme cible de hit, tout en gardant le rendu 34 dp centré — même intention que V3-06-H-C2, avec une construction **layout-safe** (éviter `ListWheel` sous `IntrinsicHeight` stretch).
2. **Hit-slop vertical/horizontal invisible** autour du viewport (padding de hit / `Listener` opaque / `HitTestBehavior.opaque` sur un hôte plus grand que le paint) — la roulette peinte reste 34/48.
3. **Fiches :** le gain potentiel est faible (le contrôle occupe déjà la hauteur 48 et la largeur utile) ; un élargissement n’a de sens que si un hôte voisin laisse une marge morte non conflictuelle.

Ces options n’accélèrent **pas** les grands montants ; elles améliorent l’**engagement** du geste et réduisent la perte du pointeur au profit du scroll d’arbre.

### 4.3 Conflits gestuels

| Conflit | Nature | État |
|---|---|---|
| Scroll vertical de l’arbre vs roulette | compétition d’arène | `NotificationListener` absorbe les notifications de scroll du wheel ; insuffisant si le hit démarre hors viewport |
| `touchSlop` drag 56 dp | retarde l’engagement du wheel | **mitigé** sur roulettes `!showChrome` (slop plateforme local) |
| Swipe de ligne | horizontal | reconnaisseurs séparés ; risque surtout si le hit déborde hors Zone B |
| Medium press Zone B (ouvrir édition) vs drag roulette | temporalité | édition ouverte : la roulette doit gagner le vertical ; hors édition : medium press ouvre |
| Zone C (✓ / × / +) | voisinage immédiat | élargir le hit **au-delà** de 56 dp vers la droite entrerait en conflit avec Zone C |
| Création rapide + clavier | focus titre | roulette financière sans clavier ; ne pas réintroduire de champ montant |

**Frontière sûre d’élargissement :** interior de Zone B (56 × hauteur de ligne), sans empiéter Zone A (titre / balayage) ni Zone C.

---

## 5. Possibilités d’amélioration comparées

Légende d’incidence : **faible** = reste dans les mécanismes existants ; **moyenne** = adaptation paramétrique du socle ; **élevée** = nouveau comportement ou grammaire.

| Id | Piste | Portée | Efficacité grands montants | Précision fine | Cohérence ergonomique | Incidence acquis |
|---|---|---|---|---|---|---|
| **P1** | Hit Zone B plein-cellule (layout-safe) | **Contextuelle arbre** | Nulle sur la course | Inchangée | Améliore engagement ; aligne V3-06-H-C2 | Faible — déjà validée en intention ; vigilance V3-STAB-01-C2 |
| **P2** | Hit-slop invisible autour viewport | Commune possible ; utile surtout arbre | Nulle | Inchangée | Discrète | Faible |
| **P3** | Physique de fling plus « longue » (friction / `decelerationRate` / plafonds) sur `InventoryCompactRoulette` | **Commune** | Modérée | Risque de dépassement puis snap — à calibrer | Reste dans la grammaire roulette | Moyenne — un seul réglage pour tous les usages |
| **P4** | Multiplicateur de cran selon vélocité (gros pas en fling, cran 5 $ au drag lent) | Commune (paramétrable) | **Forte** | Préservable si le mode lent reste au cran 5 $ | Toujours une roulette ; pas de nouvel écran | Moyenne à élevée — nouveau contrat de progression |
| **P5** | Mapping non linéaire (log / paliers de magnitude) | Commune financière | Forte | Dégrade la densité de crans aux hautes valeurs | Peut surprendre vs « toujours 5 $ » | Élevée — change la lecture du contrôle |
| **P6** | Retour clavier / champ pour grands montants | Fiches (± arbre) | Forte | Haute | **Dénature** UX-CORR-05 / manipulation directe | Élevée — hors consolidation minimale |
| **P7** | Stepper −/+ additionnel sur montants | Fiches / arbre | Faible à moyenne | Haute pour ±5 $ | Duplique quantité ; coûteux pour 10 000 $ | Moyenne — surface UI nouvelle ou densifiée |

**Adaptations communes vs contextuelles :**

- **Communes (socle `InventoryCompactRoulette` / règles financières) :** P3, P4 (et éventuellement P5) — profitent fiche + arbre + quick-add.
- **Contextuelles arbre :** P1, P2 — là où la cellule 56×ligne dépasse le paint 34 dp et où les gestes adjacents sont denses.
- **Fiches :** peu à gagner en hit ; le levier utile pour les grands montants est **commun** (P3/P4), pas un second contrôle fiche.

---

## 6. Recommandation argumentée (sans réalisation)

### Recommandation

Pour un **mandat de consolidation ciblé** ultérieur, prioriser dans cet ordre :

1. **P1 (arbre)** — rétablir une zone interactive = cellule Zone B, sans agrandir le paint 34 dp ni les colonnes, avec une construction qui évite la régression de layout V3-STAB-01-C2.  
2. **P3 puis, si insuffisant en réception, P4 (socle commun)** — d’abord exploiter la physique de fling existante ; n’introduire un multiplicateur de cran lié à la vélocité que si l’effort mesuré sur Motorola reste excessif pour les cibles représentatives (≥ ~1 000–5 000 $), **en conservant** le cran 5 $ pour les gestes lents / ajustements fins.  
3. **Écarter en première intention** P5 (non-linéaire), P6 (clavier) et P7 (stepper monétaire) : ils dénaturent ou densifient sans nécessité tant que P1+P3/P4 n’ont pas été éprouvés.

### Justification

- La mutualisation est déjà bonne : intervenir sur le **socle** et sur l’**hôte Zone B**, pas créer une roulette parallèle.
- Le frein des grands montants est la **linéarité cran fixe × absence d’accélération métier**, pas l’absence de plafond ni de composant.
- L’élargissement de hit traite une cause **déjà documentée** (perte du geste au profit du scroll) sans toucher densité V4-08 ni grammaire V4-07.
- Toute accélération doit rester compatible avec l’ajustement de faible amplitude (acquis de précision 5 $).

### Ce qu’un mandat suivant devrait trancher

- Cibles d’effort acceptables (ex. 100 $, 1 000 $, 10 000 $) et critère de réception tactile.
- P3 seul vs P3+P4.
- Portée : arbre seul (P1) ou socle commun inclus (P3/P4).
- Conservation stricte du plafond 100 000 $ et du cran 5 $ en mode fin.

---

## 7. Limites de l’analyse et verdict

### Limites

- Pas de traces de vélocité / distance de fling sur appareil dans ce mandat.
- Hauteurs de ligne variables (densité emplacements V4-08) : le gain vertical exact de P1 dépend de la ligne concrète.
- Réception utilisateur V4-07-C1 (medium press Zone B) encore signalée en attente dans son rapport — à ne pas confondre avec le présent audit.

### Verdict

### **QUALIFICATION COMPLÈTE — MÉCANISMES MUTUALISÉS IDENTIFIÉS — FREIN GRANDS MONTANTS = CRAN LINÉAIRE SANS ACCÉLÉRATION MÉTIER — HIT ARBRE RÉDUCTIBLE À LA CELLULE SANS CHANGER LE VISUEL — RECOMMANDATION P1 → P3/P4 — AUCUNE MODIFICATION ENGAGÉE**

**Arrêt.** Mandat satisfait par la livraison du présent rapport. Aucun chantier de consolidation engagé.
