# V4-REF-10-C1 — Clôture des arbitrages de conservation et d’interopérabilité documentaire

**Date :** 17 décembre 2026 · **Mandat :** V4-REF-10-C1 · **Cycle :** Inventory 4.1  
**Point de départ :** `main` = `origin/main` = `b094321` (clôture V4-REF-10)  
**Nature :** intervention documentaire et de conservation. Aucune modification applicative, aucun outil exécuté, aucun test, aucune compilation, aucune intervention Android.

## Synthèse

Les deux arbitrages ouverts par V4-REF-10 (§15) sont clos :
- **`.github/copilot-instructions.md` est rétabli** comme point d’entrée minimal vers les références d’ingénierie communes. Il ne porte aucune règle propre et ne constitue donc pas un second référentiel.
- **Les cinq aides UX** sont versionnées sans modification, par une dérogation ciblée à V4-REF-04. Leurs effets et conditions d’exécution sont documentés : l’une est proscrite en l’état (`KEYCODE_HOME`), une autre réécrit du code applicatif.

La prise en compte effective du point d’entrée par Copilot n’a pas pu être observée. Le patrimoine Inventory n’est pas intégralement sécurisé : `lab/`, `proto/` et les autres aides ponctuelles restent locaux, par décision.

---

## 1. État initial du dépôt

- `main` = `origin/main` = `b094321` (0/0 après `fetch`).
- Seule modification locale : suppression non commitée de `.github/copilot-instructions.md`. Le dossier `.github/` était absent du répertoire de travail.
- Les cinq outils UX existaient en local et étaient ignorés par `tool/_qualify_*.py`, `tool/_assemble_*.py` et `tool/_gen_*.py` (V4-REF-04 §5).
- Aucune autre modification en cours ; le worktree `experiment/v5-01` n’a pas été touché.

## 2. Références examinées

- Dernière version suivie de `.github/copilot-instructions.md` (`HEAD`, 113 lignes ; dernier commit `99bf5ff`, période V2).
- `.cursor/rules/inventory-engineering.mdc`, `.cursor/rules/inventory-project.mdc`.
- `docs/INDEX.md`, `docs/testing.md`, `docs/dev-adb.md`.
- Référentiel fonctionnel (section 21 `RET-*`, FIC, TAC, ARB, §13).
- `Inventory-UX-Principles.md`.
- V4-REF-04 §5, V4-REF-10 §5 et §15.
- Rapports V4-UX-03-C3, V4-UX-03-C4 et V4-UX-04, avec leurs annexes.

## 3. Comparaison des anciennes instructions Copilot avec les références courantes

| Ancienne section | Sort | Référence courante |
|---|---|---|
| §1 Rôle et gouvernance | Couverte | Universel §1, §2, §19 ; projet §10 |
| §2 Réutilisation et évolution | Couverte | Universel §4, §7 ; projet §2, §4 |
| §3 Architecture et qualité | Couverte | Universel §7, §8, §10 |
| §4 Philosophie ergonomique | Couverte, sauf deux règles | Universel §9 ; UX-Principles §1 à §3. « Ergonomie tactile » : voir ci-dessous. « Contenu adaptatif » : voir §9 |
| §5 Règles propres à Inventory (V1/V2) | **Remplacée en grande partie** | Expansion en trois clics → RET-14 (cycle V1 remplacé). Modification par la page de création → fiches (FIC). « Supprimer en mode Modification » → retiré des fiches (balayage). Appui long → RET-17 et drag-and-drop permanent (RET-13). Types, hiérarchie, Recherche et Historique → référentiel (BIE, ARB, §13). Valorisation sans doublon → universel §9 |
| §6 Exécution et corrections | Couverte | Universel §6, §11, §17 ; projet §5 (commit et push sur mandat) |
| §7 Validation et preuves | Couverte ; une règle remplacée | Niveaux de preuve → projet §7, universel §12. « Pas de tests automatisés avant validation manuelle et accord » → **remplacée** par le socle permanent V3-ARCH-05 (`testing.md`) |
| §8 Rapport et arrêt | Couverte | Projet §8, universel §15, §19 |

**Disposition reportée :** « Ergonomie tactile : commandes accessibles au pouce et actions regroupées horizontalement ». Aucune référence courante ne l’exprime explicitement, et aucune disposition ne la contredit. Elle est ajoutée à `Inventory-UX-Principles.md` §1, qui traitait déjà de la fiabilité tactile.

**Disposition non reportée :** « Contenu adaptatif : contenus courts vers le bas ». Son applicabilité est incertaine (voir §9).

## 4. Point d’entrée Copilot obtenu et limites de qualification

**Contenu de `.github/copilot-instructions.md` :**
- déclaration de rôle : point d’entrée sans règle propre, avec prévalence des références ;
- les trois références à lire : universel, règles Inventory, `docs/INDEX.md` ;
- un tableau des procédures selon la nature de l’intervention : référentiel fonctionnel, contrat Actions et rappels, directeurs, `testing.md`, `dev-adb.md`, `INDEX-ARCHIVES.md` ;
- une note sur le format `.mdc` ;
- le statut historique des anciennes versions, avec l’interdiction de les réintroduire.

**Validité documentaire, vérifiée :**
- les 9 liens relatifs (depuis `.github/`) pointent vers des fichiers existants ;
- le chemin est celui des instructions de dépôt de GitHub Copilot (`.github/copilot-instructions.md`), en Markdown ;
- les deux `.mdc` sont du Markdown avec un en-tête YAML, lisibles sans traitement.

**Non vérifié :** la prise en compte effective par Copilot. Il est possible que Copilot charge le fichier sans suivre automatiquement les liens. La consultation des références dépend alors de l’outil, par exemple du mode agent avec lecture de fichiers. Ce comportement n’a pas été observé : l’environnement de l’intervention ne permet pas d’exécuter Copilot.

## 5. Statut individuel des cinq outils UX

Aucun outil n’a été exécuté ni modifié. Leur conservation ne qualifie pas leur fonctionnement actuel.

| Outil | Contribution historique | Rapports et preuves | Dépendances | Effets potentiels | Valeur de conservation | Exécution |
|---|---|---|---|---|---|---|
| `_gen_ux03_c3_palettes.py` | Génère les fragments Dart des 21 harmonies | UX-03-C3 (réserve 5) | Python seul | Écrit `tool/_gen_ux03_c3_out/` (absent) | Source des valeurs chromatiques prescrites | Sans appareil ; sans effet sur le produit sans assemblage |
| `_assemble_ux03_c3.py` | Assemble `chromatic_harmony.dart` et `harmony_chrome.dart` | UX-03-C3 ; commit `54f494d` | Sorties du générateur (non conservées) | **Réécrit `lib/app/appearance/`** | Montre comment le code des harmonies a été produit | **Autorisation de modifier le code requise.** Reproductibilité partielle : le code courant peut avoir évolué depuis l’assemblage |
| `_qualify_ux03_c3.py` | Captures et mesures chromatiques (21 harmonies) | UX-03-C3 ; `_v4-ux-03-c3/` | ADB, `adb_inventory.py`, Pillow | Gestes et captures sur l’appareil (focus contrôlé) ; réécrit l’annexe ; change l’harmonie active | Méthode des mesures Δ RGB citées par CHR | **Mandat Android requis.** Identifiant d’appareil codé en dur (déjà présent dans des rapports versionnés) |
| `_qualify_ux03_c4.py` | Continuité chromatique au démarrage à froid | UX-03-C4 ; `_v4-ux-03-c4/` | Idem | `force-stop` d’Inventory ; **`KEYCODE_HOME` envoyé (l. 256)** malgré le commentaire suivant ; réécrit l’annexe ; change l’harmonie active | Méthode de qualification du démarrage | **Proscrite en l’état** (`inventory-project.mdc` §6). Adaptation nécessaire dans un mandat dédié |
| `_qualify_ux04.py` | Captures comparatives des quatre espaces | UX-04 (tableau des annexes) ; `_v4-ux-04/` | ADB, `adb_inventory.py` | Taps contrôlés ; **captures par `adb` sans `-s`** ; réécrit l’annexe | Méthode des preuves UX-04 | **Mandat Android requis**, avec un seul appareil connecté |

**Sécurité du contenu :**
- aucun secret, chemin personnel, compte ni adresse IP ;
- l’identifiant `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp` figure déjà dans des documents versionnés (`dev-adb.md`, rapports V1 et V3-06-G) ;
- le package `io.github.cometom3.inventory` est public.

## 6. Modifications documentaires et exclusions Git

| Fichier | Modification |
|---|---|
| `.github/copilot-instructions.md` | Rétabli comme point d’entrée (§4) |
| `Inventory-UX-Principles.md` §1 | Une phrase : ergonomie tactile reportée |
| `docs/INDEX.md` §4.3 | Autorité commune et rôle du point d’entrée ; tableau des outils conservés (contribution, effets, conditions) ; dérogation ciblée |
| `docs/INDEX.md` §6.5 | Ligne « Livré (V4-REF-10-C1) » |
| `docs/testing.md` §7 | Les aides UX ne sont pas isolées ; renvoi à `INDEX.md` §4.3 |
| `.gitignore` | 5 exceptions nominatives, placées après `tool/_qualify_*.py`. Vérifié par `git check-ignore` : les motifs généraux, `/lab/` et `/proto/` s’appliquent toujours aux autres fichiers |

Le rapport V4-REF-10 n’a pas été réécrit ; sa section 15 est close par le présent rapport.

## 7. Preuves de préservation du code applicatif

- `git diff --stat b094321 origin/main -- lib android pubspec.yaml pubspec.lock` : vide (vérifié après publication, §8).
- Les fichiers commités se trouvent tous dans `.github/`, `docs/`, `tool/` (5 outils inchangés, ajoutés tels quels) et `.gitignore`.
- Aucune exécution d’outil, de test, de compilation ni de commande ADB.

## 8. Commits, périmètres et publication

| Commit | Périmètre |
|---|---|
| Interopérabilité | `.github/copilot-instructions.md`, `Inventory-UX-Principles.md` |
| Conservation | 5 outils UX, `.gitignore`, `docs/testing.md` |
| Clôture | Ce rapport, `docs/INDEX.md` |

Les identifiants des commits et la vérification de leur présence distante figurent dans la restitution du mandat, le rapport ne pouvant contenir l’identifiant de son propre commit. La publication se fait en avance rapide sur `origin/main`, sans push forcé.

## 9. Limites et réserves restantes

- **Prise en compte par Copilot non observée** (§4).
- **« Contenu adaptatif » (ancien §4) non reporté.** Son applicabilité actuelle est incertaine. UX-Principles §3 fixe un centrage initial de l’arbre court, ce qui peut contredire « contenus courts vers le bas » si la règle visait l’arbre. Si elle visait les fiches ou les panneaux, elle pourrait rester valide. Une décision du propriétaire est nécessaire pour la reprendre ou la déclarer remplacée.
- **Reproductibilité des outils UX :**
  - fragments du générateur non conservés ;
  - code d’apparence possiblement modifié depuis ;
  - identifiant d’appareil codé en dur ;
  - sorties non isolées (elles réécriraient les annexes) ;
  - `_qualify_ux03_c4` proscrit en l’état.
- **Patrimoine non intégralement sécurisé :** `lab/`, `proto/`, les autres aides ponctuelles exclues par V4-REF-04 et les données utilisateur restent locaux, hors périmètre.
- **Restent ouverts sans changement :** l’intervention sur l’intégrité des rappels (non engagée), les qualifications physiques, D09-34, la condition E-01 et les arbitrages fonctionnels.

## 10. Statut final des deux arbitrages de V4-REF-10

| Arbitrage (V4-REF-10 §15) | Décision du propriétaire (mandat C1) | Statut |
|---|---|---|
| 1. `.github/copilot-instructions.md` | Rétablir comme point d’entrée minimal, sans référentiel concurrent | **Clos** : fichier rétabli et versionné ; dispositions applicables reprises ou reportées, sauf « contenu adaptatif » (§9) |
| 2. Aides UX citées par des rapports | Versionner par dérogation ciblée à V4-REF-04 | **Clos** : 5 outils versionnés sans modification, conditions documentées |

---

## Verdicts

| Domaine | Verdict |
|---|---|
| Interopérabilité documentaire | **Satisfait sur le plan documentaire.** Point d’entrée valide, liens vérifiés, aucune règle concurrente. Prise en compte par Copilot **non vérifiée** |
| Conservation des outils UX | **Satisfait.** 5 outils versionnés tels quels, effets et conditions documentés. Fonctionnement actuel non qualifié ; un outil proscrit en l’état |
| Cohérence des références | **Satisfait.** `INDEX.md` §4.3 porte l’autorité commune et le statut des outils ; `testing.md` y renvoie ; une réserve (« contenu adaptatif ») est soumise au propriétaire |
| Préservation du patrimoine applicatif | **Satisfait.** Aucun diff dans `lib/`, `android/` ni `pubspec` |
| Consolidation Git | **Satisfait sous réserve de la vérification distante** consignée dans la restitution du mandat |
| Clôture des arbitrages de V4-REF-10 | **Satisfait.** Les deux arbitrages sont clos |
