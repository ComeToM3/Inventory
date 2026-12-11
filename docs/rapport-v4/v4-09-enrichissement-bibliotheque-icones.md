# V4-09 — Enrichissement de la bibliothèque d’icônes

**Date :** 11 décembre 2026  
**Identifiant :** `v4-09` (suite produit après `v4-08-c2` ; état de référence `2.0.0+6131`)  
**Orientation :** consolidation §6 (`docs/rapport-v5/consololidation.md`) — maturité du produit V4, **hors cycle V5**  
**Nature :** enrichissement graphique local — sans raffinement linguistique ni résolution sémantique  
**Référence applicative de départ :** mécanismes M5.1 (`InventoryIconCatalog` / `Dictionary` / `Resolver` / picker)  
**Annexes :** `docs/rapport-v4/_v4-09/`  
**Verdict :** **BIBLIOTHÈQUE ENRICHIE — PRÊTE POUR VALIDATION VISUELLE ET MANUELLE**

---

## 1. Objectif et périmètre

Enrichir substantiellement la bibliothèque graphique existante pour mieux représenter biens, emplacements, contenants et consommables du quotidien, en réutilisant les mécanismes locaux déjà en place.

**Fait dans ce mandat**

- Audit de la couverture initiale et des mécanismes d’intégration.
- Extension du catalogue de clés → glyphes Material.
- Extension du dictionnaire de termes (FR-QC + synonymes courants EN) via le générateur existant.
- Préservation des clés historiques et du résolveur inchangé.
- Planche de validation manuelle.
- Tests automatisés d’échantillon.

**Hors mandat (explicitement non engagé)**

- Raffinement du traitement linguistique / résolution sémantique (orientation §7).
- Nouvelle dépendance, téléchargement, cloud.
- Refonte du sélecteur ou de l’UI d’arbre.
- Mandat suivant.

---

## 2. Couverture initiale (avant)

Source : état M5.1 / code antérieur à ce mandat.

| Indicateur | Avant |
|---|---:|
| Clés catalogue distinctes | **185** |
| Glyphes Material distincts | **177** |
| Termes / expressions dictionnaire | **967** |
| Familles thématiques (ordre de grandeur) | ~21 |
| Créations originales (hors Material) | 0 |
| Dépendance icônes externe | aucune (police Material embarquée) |

Limites observées : beaucoup de concepts quotidiens (alimentaires précis, pièces de la maison, contenants spécialisés, instruments) tombaient sur des génériques ou partageaient un même glyphe peu distinctif (ex. guitare → `music_note`, pneu → `album`, frigo mélangé à la cuisine).

---

## 3. Mécanismes examinés et réutilisés

| Composant | Rôle | Décision |
|---|---|---|
| `InventoryIconCatalog` | clés stables → `IconData` | **Étendu** |
| `tool/gen_icon_dictionary.py` | source du dictionnaire | **Étendu** puis régénéré |
| `InventoryIconDictionary` | termes générés | **Régénéré** (ne pas éditer à la main) |
| `InventoryIconResolver` | normalisation + priorités | **Inchangé** |
| `InventoryIconPickerSheet` | choix manuel | **Inchangé** (consomme `selectableKeys`) |
| `nodes.icon_key` | exception manuelle | **Préservé** |

Fonctionnement toujours local : Material Icons déjà dans l’APK (`uses-material-design: true`).

---

## 4. Enrichissements réalisés

### 4.1 Catalogue

- Passage de **185 → 351** clés (+166).
- Glyphes Material distincts : **177 → 313**.
- Nouvelles familles ou renforcements notables :
  - **Lieux** : sous-sol, buanderie, cellier/garde-manger, entrée/couloir, chambres enfant/bébé, serre, école, pharmacie, WC, douche, etc.
  - **Contenants** : glacière, caisse, panier à linge, boîte à bijoux, boîte à outils dédiée, boîte à lunch, poubelle, panier, etc.
  - **Électronique** : earbuds, hub/dock, Chromecast, écran intelligent, lampe de poche, etc.
  - **Électro** : frigo, congélateur, machine à café distincte, BBQ, ventilateur/purificateur, balances.
  - **Consommables alimentaires** : café, thé, sucre, chocolat, riz, pâtes, œufs, laitages, viandes, fruits/légumes, surgelés, conserves, sauces, collations, repas…
  - **Santé / accessoire** : lunettes, parapluie, portefeuille, carte bancaire, poussette, berceau, extincteur, détecteur de fumée, propane…
  - **Transport / sports** : vélo électrique, kayak, ski/snowboard/patins séparés, sports additionnels.
  - **Musique** : clé `guitar` distincte (`library_music_outlined`), théâtre, cinéma, vidéothèque.

### 4.2 Dictionnaire

- Passage de **967 → 1664** termes (+697).
- Expressions multi-mots : ordre de **~450+** (phrases prioritaires du résolveur existant).
- `familyCount` généré : **339** familles de clés référencées dans le dictionnaire.
- Aucune clé dictionnaire orpheline (toutes présentes au catalogue).

### 4.3 Ajustements de glyphes sur clés existantes (qualité)

| Clé | Avant | Après | Motif |
|---|---|---|---|
| `balcony` | `deck_outlined` (partagé) | `balcony_outlined` | distinction visuelle |
| `tire` | `album_outlined` (trompeur) | `tire_repair` | représentation pertinente |

Les **clés** restent stables : les `icon_key` manuels déjà stockés continuent de résoudre.

### 4.4 Créations originales

**Aucune icône bitmap / CustomPainter originale** n’a été ajoutée.

Justification : Material Icons fournit des glyphes suffisamment distincts pour les concepts ciblés, sans changer le contrat `IconData` ni la taille APK de façon disproportionnée. La création originale reste possible plus tard si un concept critique n’a toujours pas de glyphe satisfaisant (ex. silhouette de guitare dédiée).

### 4.5 Ressources et licences

| Ressource | Licence / statut |
|---|---|
| Material Icons (Flutter `Icons`) | Inclus via Flutter / Material Design Icons — usage local déjà autorisé par le projet |
| Dictionnaire de termes | Contenu rédactionnel du projet (FR-QC / synonymes) |
| Dépendances pub nouvelles | **Aucune** |

---

## 5. Résultats quantitatifs

| Indicateur | Avant | Après | Δ |
|---|---:|---:|---:|
| Clés catalogue | 185 | **351** | +166 |
| Glyphes distincts | 177 | **313** | +136 |
| Termes dictionnaire | 967 | **1664** | +697 |
| Analyse `lib/core/icons` + picker | — | **0 issue** | — |
| Tests `inventory_icon_resolver_test` | 4 | **5** (échantillon enrichi) | OK |

Échantillon automatisé vérifié : `Guitare acoustique Yamaha` → `guitar` ; `Sous-sol` → `basement` ; `Sucre` → `sugar` ; `Café instantané noisette` → `local_cafe` ; `Boîte à outils` → `toolbox`.

---

## 6. Résultats qualitatifs

- Meilleure **distinction** entre concepts proches (café boisson vs machine ; frigo vs congélateur ; guitare vs musique générique ; ski vs snowboard vs skate).
- Meilleure **couverture alimentaire** pour Stock / À acheter.
- Meilleure **couverture habitat** (pièces et rangements).
- Cohérence graphique : style outlined Material dominant, aligné sur l’existant.
- Lisibilité : mêmes `IconData` Material déjà utilisés dans l’arbre aux tailles Inventory.
- Intégration naturelle : le picker manuel affiche automatiquement toutes les nouvelles clés via `selectableKeys`.

---

## 7. Acquis préservés

- Contrat manuel `icon_key` + priorité de résolution (manuel → phrases → jetons → générique type).
- Résolveur non modifié (mandat §7 non engagé).
- Aucune migration SQLite.
- Aucune nouvelle permission / réseau.
- Clés historiques conservées (aucune suppression).
- Tests historiques du résolveur toujours verts.

---

## 8. Limites restantes

| ID | Limite | Portée |
|---|---|---|
| L1 | Pas de glyphe Material « guitare » réaliste : proxy `library_music_outlined` | Visuel |
| L2 | Certains concepts partagent encore un glyphe (ex. `fruit`/`eco`, farine→`bakery`) | Distinction |
| L3 | Couverture large mais non exhaustive (objets rares → générique) | Attendu |
| L4 | Qualité de résolution automatique limitée par le résolveur actuel (pluriels, fautes, marques) | Hors mandat §7 |
| L5 | Validation visuelle systématique de chaque famille : à faire par réception manuelle | Processus |
| L6 | Planche markdown générée : aide à la revue, ne remplace pas l’observation dans l’app | Preuve |

---

## 9. Préparation à la validation visuelle et manuelle

1. Installer / lancer l’application sur émulateur ou Motorola.
2. Ouvrir une fiche Bien / Stock / À acheter → préfixe d’icône → sélecteur manuel.
3. Parcourir les nouvelles familles (planche : `docs/rapport-v4/_v4-09/icon-validation-board.md`).
4. Créer quelques éléments sans `icon_key` et vérifier l’auto-résolution :
   - Guitare acoustique
   - Sous-sol
   - Sucre / Café instantané noisette / Choco liquide
   - Buanderie / Glacière / Boîte à outils
5. Confirmer qu’une icône choisie manuellement reste prioritaire après renommage du titre.

**Arrêt :** aucune autre orientation de consolidation n’est engagée ici.

---

## 10. Fichiers touchés

| Fichier | Action |
|---|---|
| `lib/core/icons/inventory_icon_catalog.dart` | Enrichi |
| `tool/gen_icon_dictionary.py` | Enrichi |
| `lib/core/icons/inventory_icon_dictionary.dart` | Régénéré |
| `test/core/icons/inventory_icon_resolver_test.dart` | Échantillon ajouté |
| `docs/rapport-v4/_v4-09/icon-validation-board.md` | Planche de validation (annexe) |
| `docs/rapport-v4/v4-09-enrichissement-bibliotheque-icones.md` | Ce rapport |

---

## 11. Verdict

### **OBJECTIF SATISFAIT DANS LE PÉRIMÈTRE — EN ATTENTE DE RÉCEPTION VISUELLE**

Bibliothèque locale substantiellement enrichie, cohérente avec Material, intégrée aux mécanismes existants, sans altérer le résolveur ni les associations manuelles stockées.

**STOP.**
