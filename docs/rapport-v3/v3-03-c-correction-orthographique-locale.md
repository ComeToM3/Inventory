# V3-03-C — Correction orthographique locale et intelligente des titres

**Date :** 26 novembre 2026  
**Verdict :** CORRECTION ORTHOGRAPHIQUE IMPLÉMENTÉE — VALIDATION UTILISATEUR NÉCESSAIRE

## 1. Résumé exécutif

Un correcteur **hors ligne**, déterministe et conservateur, prolonge `InventoryName.display` / `inventoryDisplayName`. Il corrige uniquement les fautes pour lesquelles une seule graphie plausible existe (accent ou distance de Damerau-Levenshtein 1) dans le lexique combiné français / anglais / espagnol. `nodes.name` reste la source unique. Aucune colonne ajoutée, aucune migration, aucun dialogue.

Sur l’AVD `Inventory_Moto_G24_API34`, **2.0.0+4056** affiche par exemple `sac de campig MSR` → `Sac De Camping MSR`, et la recherche trouve l’élément via `Camping` comme via `campig`.

## 2. Exploitation des résultats V3-01

Repris sans refaire la recherche complète :

| Constat V3-01 | Suite V3-03-C |
|---|---|
| Hunspell `suggest` FR ~50 s, suggestions ambiguës (`randonee` → `randonne` en tête) | Hunspell runtime **non** intégré |
| Stems + unique DL-1 : rapide, peu de dénaturations | **Retenu** et porté en Dart |
| Repli de casse seul insuffisant pour F07 | Conservé comme étape finale (V3-02) |
| ~2,5 Mo de `.dic`, licences MPL / SCOWL / MPL | Stems embarqués (~570 Ko gzip) + notices |
| NO-GO d’intégration globale en V3-01 | Rouvert : règle unique-only jugée assez fiable pour activation |

## 3. Solutions évaluées

| Solution | Décision | Motif |
|---|---|---|
| Modèle neuronal / API distante | Écartée | Hors ligne, disproportionnée |
| Hunspell / spylls dans l’app | Écartée | Latence et ambiguïté (V3-01) |
| Liste manuelle de corrections « gold » | Écartée | Sur-apprentissage interdit |
| Stems fr+en+es + unique DL-1 / accent | **Retenue** | Déterministe, mesurable, proportionnée aux titres courts |
| Typographie seule (V3-02) | Conservée | Toujours appliquée après la correction |

## 4. Architecture retenue et justification

Flux unique (pas de duplication écran par écran) :

1. Lire `nodes.name`
2. Protéger majuscules, chiffres, traits d’union, mots &lt; 4 lettres
3. Si le mot est connu tel quel → le garder
4. Sinon, restauration d’accent si une seule surface pliée existe
5. Sinon, unique candidat à distance d’édition 1 sur la forme pliée
6. Appliquer `InventoryName` typographique (capitale si tout minuscule)
7. Cache mémoire LRU (256 titres), non persistant

Service : `TitleOrthography` (`lib/core/domain/title_orthography.dart`), chargé au démarrage dans `InventoryApp._boot`. Repli immédiat : typographie seule si le lexique n’est pas prêt.

## 5. Dictionnaires, licences et ressources

| Ressource | Provenance | Licence | Redistribution |
|---|---|---|---|
| Stems FR | Grammalecte / Dicollecte via wooorm/LibreOffice | MPL-2.0 | Notices dans `assets/spelling/LICENSE-fr.txt` |
| Stems EN | SCOWL / hunspell en_US | Permission SCOWL + avis | `LICENSE-en.txt` |
| Stems ES | RLA-ES / LibreOffice es_ES | GPL-3 **ou** LGPL-3 **ou** MPL-1.1 | Option MPL retenue ; `LICENSE-es.txt` |
| `preferred.txt` | Lexique court de graphies produit (iPhone, Samsung, HDMI…) | Projet | Pas un dictionnaire général |

Embarqué : `assets/spelling/stems.txt.gz` (~570 Ko), `preferred.txt`, `NOTICE.txt`. Aucun téléchargement au démarrage. Aucun service réseau.

## 6. Règles de protection linguistique

Non corrigés (jeton conservé) :

- Présence d’une majuscule (`iPhone`, `MSR`, `DeWalt`)
- Chiffre (`DCD791`, `4060`, `65W`)
- Trait d’union (`USB-C`)
- Longueur &lt; 4 (`a`, `de`, `LED` via casse / longueur selon saisie)
- Mot déjà présent dans un des trois lexiques
- Plusieurs candidats plausibles (ex. `phillps` → Philips **et** Phillips ; `baterie` → plusieurs voisins)

Marques / références : protégées par casse, chiffres, tirets ; surfaces préférées pour quelques graphies produit courantes.

## 7. Méthode de sélection des corrections

- Lexique unique fusionné fr+en+es (coexistence dans un titre)
- Jamais de traduction
- Correction seulement si **un** candidat (accent unique ou DL-1 unique)
- En cas de doute : original
- Aucun score de fréquence inventé

## 8. Résultats sur le corpus

Sonde hôte `tool/eval_title_orthography.dart` (non intégrée comme suite permanente) + contrôles AVD.

**Corrections justes (exemples) :**  
`campig`→Camping, `randonee`→Randonnée, `boite`→Boîte, `cuchilo`→Cuchillo, `recepteur`→Récepteur, `samsng`→Samsung, `flashligt`→Flashlight, `helment`→Helmet, `mecanicien`→Mécanicien, `portatil`→Portátil.

**Préservés correctement :**  
`iPhone 12 mini` (casse iPhone), `USB-C 65W`, `DeWalt DCD791`, `RTX 4060 Ti`, `tente MSR Hubba Hubba`, `lampe de poche`, `tienda de camping`, `gazole`, `knive`.

**AVD (données démo, originaux inchangés en base) :**

| Stocké | Affiché |
|---|---|
| `sac de campig MSR` | `Sac De Camping MSR` |
| `cuchilo de cocina` | `Cuchillo De Cocina` |
| `recepteur bluetooth` | `Récepteur Bluetooth` |
| `samsng monitor` | `Samsung Monitor` |
| `flashligt LED` | `Flashlight LED` |
| `iPhone 12 mini` | `iPhone 12 Mini` |

## 9. Corrections erronées et cas non corrigés

**Corrections erronées sur le corpus d’évaluation :** aucune détectée (priorité fiabilité).

**Fautes volontairement non corrigées (ambiguïté ou mot déjà « valide ») :**  
`baterie`, `cosina`, `phillps`, `couteu`, `materiel` (forme sans accent déjà lexicale), `cle` / `a` (trop courts).

**Hold-out :** `flashligt`, `helment`, `ordenador portatil`, `marteau de mecanicien` corrigés ; `bidon deau` laissé (ambigu).

## 10. Performances mesurées

| Mesure | Résultat |
|---|---|
| Chargement lexique (hôte) | ~350 ms |
| Chargement lexique (AVD, log) | **1487 ms** au boot |
| Titre isolé (hôte) | médiane ~10 µs ; max ~4,7 ms (premier froid) |
| Lot 200 titres (hôte) | ~100 µs / titre en moyenne |
| Boot UI | Lexique attendu dans `_boot` avant l’arbre ; repli typographique si échec |

Le chargement allonge le splash/boot d’environ 1,5 s sur l’émulateur. Pas de recalcul à chaque frame grâce au cache LRU.

## 11. Consommation mémoire

Sur AVD après démarrage : PSS total observé ~350 Mo, dont une part « Unknown » Dart élevée (~160 Mo) attribuable surtout aux structures de stems (~175 k entrées + map pliée). Acceptable pour un inventaire personnel hors ligne, mais **réserve** : coût mémoire non négligeable. Pas de cache disque additionnel.

## 12. Impact sur la taille de l’application

| Artefact | Taille |
|---|---|
| `stems.txt.gz` | ~570 Ko |
| APK debug x64 4055 (réf. V3-03-B) | 77 617 176 o |
| APK debug x64 4056 | 78 221 777 o |
| Delta | **+~590 Ko** |

## 13. Intégration dans les trois espaces

Toujours via `inventoryDisplayName` → Biens, Stock, À acheter, recherche, historiques, sélecteurs d’emplacement, messages. Pas de branche spécifique émulateur. Saisie / fiche : titre **original**.

## 14. Conservation du titre original

Vérifié en SQLite après affichage corrigé : `sac de campig MSR`, `cuchilo de cocina`, etc. inchangés. Pas de seconde colonne. Pas de réécriture de masse.

## 15. Comportement de la recherche

- SQL `moor_contains` sur `n.name` (original) conservé  
- Complément : parcours des noms actifs de l’espace et match sur forme corrigée (`TitleOrthography.matchesQuery`)  
- AVD : requête `Camping` et `campig` → `Sac De Camping MSR`  
- Schéma SQLite inchangé  
- Résolveur d’icônes : toujours sur le nom stocké

Compromis : le complément lit les noms actifs de l’espace (proportionné à un inventaire personnel ; pas un index full-text nouveau).

## 16. Fichiers modifiés / ajoutés

- `lib/core/domain/title_orthography.dart` (nouveau)  
- `lib/core/domain/inventory_name.dart`  
- `lib/core/domain/inventory_engine.dart`  
- `lib/app/inventory_app.dart`  
- `pubspec.yaml` (`2.0.0+4056` + assets)  
- `assets/spelling/*`  
- `tool/eval_title_orthography.dart` (sonde, non suite permanente)  
- `docs/Inventory-v3.md`  
- `docs/rapport-v3/v3-03-c-correction-orthographique-locale.md`

## 17. Compilation et installation

- AVD : `Inventory_Moto_G24_API34` (`x86_64`, `emulator-5554`)  
- Artefact : `dist/android/Inventory-v3-03c-debug-x64.apk`  
- `versionName` 2.0.0, `versionCode` **4056**  
- `adb install -r` : succès  
- Émulateur laissé avec Inventory au premier plan (Biens)  
- Motorola : non requis pour ce mandat (reporté)

## 18. Comportements démontrés

- Correction automatique de fautes uniques FR/EN/ES  
- Titres mixtes (`sac de campig MSR`)  
- Préservation marques / modèles  
- Original intact en base  
- Recherche original + forme affichée  
- Hors ligne, assets locaux  
- Pas de régression évidente sur l’arbre / navigation après install

## 19. Limitations et réserves

- Couverture volontairement incomplète : beaucoup de fautes ambiguës restent  
- `iPhone 12 mini` → `… Mini` : effet de la typographie V3-02 sur le mot minuscule `mini`, pas d’une correction orthographique  
- Coût mémoire et ~1,5 s de chargement lexique au démarrage  
- Affixes Hunspell non expansés (stems seulement) : certaines formes fléchies manquent  
- Validation manuelle utilisateur et Motorola encore à faire  
- Pas de nouveaux tests automatisés permanents

## 20. Verdict

**CORRECTION ORTHOGRAPHIQUE IMPLÉMENTÉE — VALIDATION UTILISATEUR NÉCESSAIRE**

Aucun commit. Portage Windows non commencé.
