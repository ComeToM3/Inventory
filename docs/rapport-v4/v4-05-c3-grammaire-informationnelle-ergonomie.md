# V4-05-C3 — Analyse de la grammaire informationnelle et des possibilités ergonomiques

**Date :** 5 décembre 2026  
**Nature :** mandat analytique et propositionnel — **aucune modification applicative**  
**Base applicative :** V4-05-C2 `2.0.0+6112` / Motorola **8112**  
**Références :** `Inventory-UX-Principles.md` §1–2 bis · `invetory-v4.md` · `v4-contrats-actions-rappels.md` · rapports V4-03 à V4-05-C2  
**Périmètre :** représentation et accès aux informations dans Biens, Stock, À acheter, Actions

---

## 0. Cadre d’analyse

L’arborescence est le **centre opérationnel** et un **socle commun** (UX §2 bis) : gestes, sessions, sous-lignes et balayages sont mutualisés ; chaque espace spécialise **données, visibilité et opérations**.

Trois couches d’information sont déjà en place :

| Couche | Rôle | Déclencheur typique |
|---|---|---|
| **Ligne principale** | Identité + faits immédiatement actionnables | Affichage permanent |
| **Sous-ligne** | Consultation, édition contextuelle, création rapide | Appui moyen, balayage, triple clic, trailing |
| **Fiche** | Enrichissement complet | `+` / crayon |

Règle de lecture retenue pour les recommandations : une information mérite la ligne principale seulement si elle est **fréquente, distinctive et/ou directement manipulable** ; sinon sous-ligne ou fiche.

---

## 1. Cartographie — informations et interactions actuelles

### 1.1 Biens

| Type | Ligne principale | Sous-lignes | Fiche | Directement manipulable |
|---|---|---|---|---|
| Racine `Inventaire` | Titre pétrole · `(N)` · total $ sous-arbre | Info : chemin · crayon | Nom | Expand · info · `+` fiche (pas de swipe) |
| Emplacement | Icône · titre pétrole · `(N)` · total $ | Info chemin · rename · quick-create (nom) | Nom · position · convertir · supprimer | Expand · swipe Renommer/Supprimer · drag · info |
| Bien-contenant | Titre **bleu** · `(N)` · total $ · `+` | Info · rename · quick-create | Comme emplacement + nature contenant | Idem + enfants |
| Bien simple | Titre **gris** · `×N` · trailing $ **ou** ♥ | Info : chemin · photo · docs · objectif · crayon · **pas de rappel** | Quantité · objectif · valorisation · photo · docs · retrait | Trailing $ → roulette · swipe LTR Retirer/… · RTL objectifs · drag · info |

**Données modèle non représentées dans l’arbre :** `condition`, code-barres, date/lieu/prix d’achat (préservés, non édités — UX-CORR-03), détail unitaire lorsque qty > 1 (seul le total trailing).

### 1.2 Stock

| Type | Ligne | Sous-lignes | Fiche | Direct |
|---|---|---|---|---|
| Emplacement | Comme Biens structure (sans $) | Info chemin | Nom · position | Expand · swipe rename/delete |
| Produit | Titre · **trailing niveau** `1` / `¾` / `½` / `¼` / `0` | Info : chemin · chip `Rappel · …` · config rappel (swipe) | Niveau · quantité de référence · historique | **Tap trailing = cycle niveau** · swipe Rappel |

**Non représenté dans l’arbre :** `stockReference` / unité (conceptuel) ; historique (fiche).

### 1.3 À acheter

| Type | Ligne | Sous-lignes | Fiche | Direct |
|---|---|---|---|---|
| Emplacement | Structure | Info | Nom · position | Expand · rename/delete |
| Besoin | Titre · `×N` · trailing **prix cible** | Info : chemin · chip rappel · config rappel | Qty souhaitée/restante · prix · Acheté / Abandonner | Swipe RTL Acheté/Abandonner · Rappel |

**Non représenté :** `desiredQuantity` vs restante en ligne ; indicateur d’acquisition partielle.

### 1.4 Actions

| Type | Ligne | Sous-lignes | Fiche | Direct |
|---|---|---|---|---|
| Branche projetée (nœud Biens) | Icône Biens · couleur de type · titre · `+` | **Pas d’info medium** (décision : infos matérielles = Biens) | — | `+` / roulette · triple clic cibles |
| Feuille action | Icône **`flag_outlined`** · titre **gris item** | Info : **reprise du titre** · chip rappel · rename · config rappel | Titre · cible Biens | Swipe Éditer / Supprimer / Rappel |

**Non représenté :** `origin` (manuel vs objectif) ; chemin du bien cible sur la feuille ; valorisation / objectifs du bien projeté (volontairement absents de la branche).

### 1.5 Rappels (transversal)

| Canal | Contenu |
|---|---|
| Cloche (AppBar) | Liste des rappels **pertinents** → navigation consultation |
| Chip sous-ligne info | `Rappel · N jours/semaines · Actif|Désactivé` — Stock / À acheter / Actions |
| Config sous-ligne | Fréquence · actif · report · retrait (`ReminderConfigPanel`) |
| Ligne principale | **Aucune** représentation de la fréquence |

États métier existants non différenciés visuellement sur la ligne : suspendu Stock 0, reporté (`snooze`), échéance future vs déjà pertinente, désactivé (chip info seulement si consultation ouverte).

---

## 2. Répartition ligne / sous-ligne / fiche

```
Ligne        = identité + faits « toujours utiles » + contrôles 1-tap
Sous-ligne   = contexte (chemin) + édition ponctuelle + consultation
Fiche        = rareté / richesse / historique / médias
```

**Forces actuelles**

- Trailing Stock (niveau) et trailing Biens ($) : bons modèles d’**information interactive**.
- Distinction visuelle Biens (pétrole / bleu / gris) déjà lisible.
- Rappels correctement hors Biens (V4-05-C2) ; configuration déjà arborescence (V4-05-C1).

**Faiblesses**

- Rappel : pertinent mais **invisible** tant que la sous-ligne n’est pas ouverte → coût de découverte élevé vs niveau Stock.
- Actions : feuille peu distincte du bien simple (même teinte de titre) ; info sous-ligne peu informative (titre répété).
- Objectif Biens : utile en info, mais aussi accessible au swipe — acceptable ; pas de signal permanent sur la ligne.
- À acheter : prix présent ; état partiel / qty souhaitée absents de la ligne (souvent acceptables si rares).

---

## 3. Évaluation des propositions utilisateur

### A. Distinction visuelle des Actions

**Constat.** Les feuilles action utilisent `flag_outlined` (pétrole) et la couleur `titleItem` (gris des biens simples). Les branches projetées reprennent exactement le leading Biens. Sur un arbre dense, le drapeau seul distingue mal l’**intention** du **matériel**, surtout quand une action et un bien proches partagent un vocabulaire de titre.

**Intérêt.** Renforcer la lecture « cet espace = intentions » sans changer la grammaire gestuelle.

**Représentation envisageable (par ordre de sobriété)**

1. **Couleur de titre dédiée** pour les feuilles action (ex. teinte mint / pétrole plus saturée, distincte de gris item et bleu contenant) — un seul signal chromatique supplémentaire, parallèle aux trois teintes Biens.
2. **Icône remplie ou variante** (`flag` vs `flag_outlined`) ou léger poids typographique — complément éventuel, pas substitut si la couleur suffit.
3. **Ne pas** colorer les branches projetées comme des actions : elles restent des **contextes Biens** ; seule la feuille intention doit se démarquer.

**Réutilisation.** `inventoryTitleColor` / `InventoryColors` ; leading déjà branché dans `actions_tree_screen.dart`.

**Faisabilité.** Faible complexité · localisée Actions · tests de contraste/accessibilité.

**Risques.** Quatrième teinte mal choisie → confusion avec mint des boutons trailing ; surcharge si l’on ajoute badge + couleur + icône simultanément.

| Verdict | **Amélioration utile** |
|---|---|
| Recommandation | Adopter **une** distinction dominante (couleur de titre feuille action), cohérente avec la trilogie Biens ; conserver `flag` ; ne pas décorer les branches projetées. Arbitrage sur la teinte exacte. |

---

### B. Cloche comme information interactive sur la ligne (`7🔔`)

**Constat.** Aujourd’hui, la fréquence n’existe que dans la sous-ligne (chip / panel) ou la cloche AppBar. Le niveau Stock prouve qu’un trailing **lisible + 1-tap** fonctionne bien. Le rappel a une densité d’usage comparable pour les produits / besoins / actions « suivis ».

**Intérêt.** Voir d’un coup d’œil qui est rappelé et à quelle cadence ; ouvrir la config sans balayage préalable.

**Représentation envisagée**

- Trailing compact : `N` + icône cloche (jours, ou semaines si N≥7 et multiple — à trancher).
- Tap → `openReminderEditor` (même sous-ligne `ReminderConfigPanel` qu’aujourd’hui).
- Espaces : **Stock, À acheter, Actions** uniquement — **pas Biens**.
- Absence de rappel : pas de placeholder cloche (évite le bruit) ; création reste au balayage « Rappel ».

**États à distinguer (minimal utile)**

| État | Signal suggéré |
|---|---|
| Actif, schedulable | `N` + cloche pleine / pétrole |
| Désactivé | `N` + cloche barrée ou opacifiée |
| Suspendu (Stock 0) | Même traitement « non effectif » que désactivé, ou libellé `0` déjà présent qui explique la suspension |
| Reporté | Optionnel : petit indicateur ; sinon rester dans le panel |

Échéance « déjà pertinente » : plutôt **cloche AppBar** (déjà le contrat) que micro-badge sur chaque ligne — éviter double alarme visuelle.

**Réutilisation.** Zone trailing B (`tree_trailing_controls`) · `TreeInteractionCoordinator.openReminderEditor` · `ReminderConfigPanel` · lecture `getReminderForNode` / `ForAction` (comme le chip).

**Faisabilité.** Moyenne : projection rappel → ligne (stream / cache local), coexistence trailing (Stock : niveau **et** rappel ; À acheter : prix **et** rappel ; Actions : zone aujourd’hui vide). Ordre de priorité visuelle à définir (ex. Stock : niveau d’abord, cloche à gauche du niveau ou colonne dédiée étroite).

**Risques**

- Surcharge trailing Stock (niveau + cloche + `+` emplacements).
- Confusion cloche ligne ≠ cloche AppBar (pertinence vs configuration).
- Fréquence en jours seuls vs « 1 sem » : lisibilité (`7` vs `1s`).
- Tap accidentel vs expand / info.

| Verdict | **Amélioration importante** (sous conditions de densité) |
|---|---|
| Recommandation | Retenir le principe « fréquence + cloche = trailing interactif » calqué sur le fractionnement Stock ; **prototyper la coexistence trailing** avant généralisation ; conserver le balayage comme filet (création / découverte) ; ne pas afficher de cloche vide. |

---

## 4. Suggestions complémentaires (examen du dépôt)

### C. Info Actions : remplacer le titre répété

**Constat.** La sous-ligne action réaffiche le titre ; le chemin / nom du bien cible serait plus utile (miroir du `pathLabel` Biens).  
**Intérêt.** Orienter sans quitter Actions.  
**Mécanisme.** `InventoryInlineSheet` / label cible déjà connus du contrôleur Actions.  
**Complexité.** Faible.  
**Risque.** Faible.  
| **Amélioration utile** | Afficher le **chemin ou libellé du bien cible** (+ chip rappel) à la place du titre dupliqué.

### D. Objectif Biens — signal discret permanent ?

**Constat.** Objectif seulement en info / swipe RTL.  
**Intérêt.** Repérer vite Vendre / Donner / Réparer.  
**Options.** Mini pastille ou initiale près du titre ; ou rester en sous-ligne.  
**Risque.** Bruit sur inventaires denses ; objectifs déjà projetés dans Actions.  
| **Possibilité facultative** | Priorité basse tant que l’espace Actions porte les intentions ; si retenu, un signal **très** compact, pas une quatrième colonne.

### E. Trailing prix À acheter interactif

**Constat.** Prix affiché mais non éditable au tap (contrairement à $ Biens).  
**Intérêt.** Ajuster un prix cible sans fiche.  
**Réutilisation.** Roulette valorisation / trailing B.  
**Risque.** Confusion avec acquisition.  
| **Amélioration utile** si l’usage réel le confirme ; sinon laisser fiche / creation.

### F. Acquisition partielle À acheter

**Constat.** Modèle `desiredQuantity` / partielle existant, non exposé.  
**Intérêt.** Comprendre un besoin « 1 sur 3 ».  
**Capacité.** Données déjà là → **meilleure exploitation**, pas nouvelle capacité.  
| **Possibilité facultative** — libellé `1/3` en ligne ou info seulement si le parcours d’achat partiel est réellement utilisé.

### G. Valorisation sentimentale au trailing

**Constat.** ♥ visible, édition fiche seulement (volontaire : non roulette).  
**Risque.** Complexifier un signal volontairement simple.  
| **Déconseillé** pour l’instant — préserver la distinction $ éditable vs ♥ consultatif.

### H. Branches Actions : medium-press info

**Constat.** Pas d’info sur les nœuds projetés.  
**Intérêt.** Limité (matériel = Biens).  
| **Déconseillé** de dupliquer l’info Biens ; plutôt navigation croisée déjà fournie par la cloche / crayon.

### I. Capacité absente : prochaine échéance calendaire en clair

**Constat.** L’utilisateur voit intervalle, pas « mardi 8 h ».  
**Nature.** **Nouvelle capacité de présentation** (calcul déjà dans `ReminderPolicy`).  
**Intérêt.** Expérimentation hebdomadaire.  
| **Possibilité facultative** en sous-ligne config / consultation — pas sur la ligne principale si `N🔔` est retenu.

### J. Capacité absente : médias / docs hors Biens

Déjà hors arbre Stock/À acheter/Actions — cohérent avec les responsabilités d’espace.  
| **Pas d’action** — satisfaisant.

---

## 5. Proposition de grammaire informationnelle cohérente

### 5.1 Principes

1. **Ligne = identité + faits opérables** ; pas de catalogue de propriétés.
2. **Un trailing interactif = une responsabilité** (montant, niveau, prix, rappel) ; si deux faits coexistent, hiérarchiser (ex. Stock : niveau > rappel).
3. **Sous-ligne = contexte + édition** ; le chemin reste l’ancre de consultation (acquis C2).
4. **Fiche = enrichissement rare**.
5. **Même mécanique, contenu spécialisé** (UX §2 bis) : trailing tap → éditeur déjà connu (`cycleStockLevel`, `openValuation`, `openReminderEditor`).
6. **Distinction de nature par la typographie/couleur de titre + icône**, pas par une multiplication de badges.
7. **Rappels** : visibles et éditables là où ils sont admissibles ; jamais sur Biens nœud.

### 5.2 Matrice cible (si arbitrages favorables)

| Espace / élément | Trailing principal | Trailing secondaire | Sous-ligne info |
|---|---|---|---|
| Biens item | $ / ♥ | — | Chemin · photo · docs · objectif |
| Biens contenant / lieu | total $ · `+` | — | Chemin |
| Stock produit | **Niveau** (cycle) | **`N`🔔** si rappel | Chemin · (chip détaillé optionnel) |
| Besoin | Prix cible (évent. editable) | **`N`🔔** si rappel | Chemin |
| Action | **`N`🔔** si rappel | — | **Cible / chemin** · chip états riches |
| Branches Actions | `+` | — | (aucune — renvoi Biens) |

### 5.3 Identité Actions

- Feuille : couleur de titre **propre** + `flag` conservé.
- Branche : inchangée (grammaire Biens).

---

## 6. Synthèse priorisée

| Priorité | Proposition | Classe | Nature |
|---|---|---|---|
| 1 | **B** — Trailing `N`🔔 interactif (Stock / À acheter / Actions) | Amélioration **importante** | Exploitation + léger UI |
| 2 | **A** — Couleur de titre distincte des feuilles Action | Amélioration **utile** | UI locale |
| 3 | **C** — Info action = cible / chemin (pas titre dupliqué) | Amélioration **utile** | Exploitation |
| 4 | **E** — Prix À acheter éditable au trailing | Amélioration **utile** | Alignement Biens |
| 5 | **F** / **I** — Partiel À acheter · échéance en clair | **Facultatif** | Exploitation présentation |
| 6 | **D** — Badge objectif sur ligne Biens | **Facultatif** | Signal permanent |
| — | **G** / **H** — ♥ éditable · info branches Actions | **Déconseillé** | — |

Ordre d’implémentation suggéré **si** mandat futur : **C** (rapide, peu risqué) → **A** → **B** (le plus sensible à la densité trailing) → **E** selon retour d’expérimentation.

---

## 7. Arbitrages utilisateur

**Référence décisionnelle :** `docs/rapport-v4/v4-05-c3-arbitrages-fonctionnels-ergonomiques.md` (5 décembre 2026).

| Sujet | Décision |
|---|---|
| Identité visuelle Actions (feuilles) | **Approuvé** |
| Trailing rappel `N` + cloche (Stock / À acheter / Actions) | **Approuvé** (jours ; états métier respectés ; pas = pertinence/échéance) |
| Valorisation sentimentale interactive | **Approuvé** (révise la recommandation « déconseillé » du §6) |
| Distinction origine action (manuel / objectif) | **Approuvé** |
| Précisions texte libre sur action (fiche + sous-ligne) | **Approuvé** — **nouvelle capacité** (persistance / sauvegarde) |
| Consultation branches Actions | **Maintenu** : pas de sous-ligne info |
| Prochaine échéance explicite | **Non retenu** / reporté |
| Prix À acheter au tap · qty réf. Stock · partiel · objectif permanent Biens | **Reporté** |

Ce rapport d’analyse demeure historique ; les arbitrages ci-dessus font foi pour le mandat d’implémentation suivant.

---

## 8. Verdict

### **POSSIBILITÉS INFORMATIONNELLES ET ERGONOMIQUES IDENTIFIÉES — ARBITRAGES CONSOLIDÉS.**

Analyse close. Pas d’implémentation dans ce mandat.

**Arrêt.** Pas de commit / push.
