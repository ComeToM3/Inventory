# V4-REF-14-C1 — Accessibilité tactile et fonctionnelle des chemins compactés

**Date :** 18 décembre 2026 · **Cycle :** Inventory 4.1 · **Mandat :** V4-REF-14-C1
**Version :** `14206` compilée (`sha256 316c02f522f28dc0…`), **non installée** : l'appareil a quitté adb pendant l'intervention. Version applicative `2.0.0`, schéma 25, sauvegarde format 2 / données 10, inchangés.
**Commits :** consolidation préalable publiée (§2). Modifications C1 **non commitées**, conformément au mandat.

---

## 1. État initial

- **Dépôt :** `main` = `origin/main` = `8df12b9` (REF-12). Non commités : code, tests et documents de V4-REF-13, V4-REF-13-C1 et V4-REF-14. Non suivi et étranger au périmètre : `docs/rapport-v4/v4-ref-13-audit-retrospectif-patrimoine-logiciel.md`.
- **Appareil :** Motorola moto g24 power, `14205` installée (fin de REF-14), données personnelles intactes.
- **Comportement :** la racine entrait dans un chemin quand elle n'avait qu'un emplacement replié (« Inventaire › Costco ») et perdait alors son `+` jusqu'à la révélation (**OUV-10**). La cible d'un segment se limitait à son texte : sur l'appareil, deux taps juste à côté du texte n'avaient rien fait (REF-14 §12).

## 2. Consolidation Git préalable

Quatre commits par ensemble cohérent, en avance rapide sur `origin/main` (`8df12b9..406a64e`), sans réécriture ni forçage :

| Commit | Contenu |
|---|---|
| `736e1ea` | `fix(tree)` : code applicatif REF-13, REF-13-C1, REF-14 (socle arborescent, écrans, coordinateur, libellés) |
| `b97680f` | `test(tree)` : tests de convergence des sessions, du compactage et de l'identité |
| `2186b33` | `docs(rapport-v4)` : rapports REF-13, REF-13-C1, REF-14 |
| `406a64e` | `docs(ref)` : référentiel, matrice, registre, INDEX |

Exclus : le rapport d'audit parallèle (non suivi, laissé en l'état), les artefacts `build/` et les scripts temporaires. Les réserves de qualification restent ouvertes dans les rapports et les suivis publiés.

## 3. Résolution d'OUV-10

Décision du mandat, inscrite au référentiel :
- la racine n'est jamais condensée (**ARB-05.7**, **ARB-16.1** ; l'éligibilité antérieure devient **RET-21**) ;
- un chemin ne porte aucune commande individuelle ; on révèle d'abord le segment (**ARB-05.8**) ;
- le dépôt sur un segment est conservé ;
- les surfaces tactiles sont étendues (**ARB-05.9**).

OUV-10 est marqué **Résolu V4-REF-14-C1**.

## 4. Identité et commandes de la racine

`TreePathCompaction.condense` n'admet plus aucune ligne de profondeur 0. Dans les deux contrôleurs, les racines sont émises à la profondeur 0 (`InventoryTreeController.visibleEntries`, `ActionsTreeController.visibleRows`). La règle vaut donc pour les quatre espaces sans prédicat propre à un espace. La racine garde titre, icône, compteur et commandes :
- dans Biens, Stock et À acheter, son `+` reste sur sa ligne et ouvre l'écran de création ;
- dans Actions, rien n'est ajouté : pas de `+` de branche, projection inchangée.

Les niveaux descendants se condensent comme avant (« ZZ Site › ZZ Étage › ZZ Aile »).

## 5. Mécanismes communs réutilisés

Réutilisés : `TreePathCompaction` (une condition ajoutée), `TreePathRow` (rendu adapté), `_revealPathNode` et `_clearPathRevealUnless`, `_pathSegmentDropTarget` (via `wrapSegment`, inchangé), `TreeRowYAnchor` (clés `path-…`), `TreeZoneLayout` (`nestBoost`). Aucun mécanisme créé, aucune règle propre à un espace.

## 6. Surfaces tactiles obtenues

Dans `TreePathRow`, commun aux quatre espaces :
- **Hauteur :** chaque segment occupe toute la hauteur de la ligne. La marge verticale (`contextVerticalPadding`) passe à l'intérieur de la cible ; le texte reste centré à gauche.
- **Séparateurs :** chaque `›` est superposé à deux moitiés tactiles, la gauche pour le segment précédent, la droite pour le suivant. Il n'y a ni recouvrement ni zone morte entre deux segments.
- **Espace final :** l'espace libre après le dernier segment, jusqu'à la Zone C, revient au nœud le plus profond, dont la gouttière porte déjà l'icône.
- **Exclus :** la gouttière et la Zone C (réservée) ne sont pas des cibles de segment.
- **Défilement et déplacement :** seuls des `onTap` sont ajoutés, donc le défilement vertical et le défilement horizontal du chemin sont inchangés. Le dépôt reste sur le segment, désormais sur toute la hauteur de la ligne ; les moitiés de séparateur et l'espace final ne sont pas des cibles de dépôt.
- **Invisible :** mesure avant et après dans le même test, sur la même chaîne : hauteur de ligne 40 et texte de « ZZ Site » au même rectangle (60, 677.5)–(227.8, 698.5).

## 7. Parcours après révélation

Un segment révélé redevient une ligne ordinaire de son espace. Testés après révélation :
- appui moyen → sous-ligne ;
- balayage → « Renommer · Supprimer » ;
- triple clic → création rapide, brouillon et hôte visibles (REF-14) ;
- expansion par tap.

Les autres commandes (fiche par le crayon de la sous-ligne, modification rapide, déplacement) relèvent de la même ligne ordinaire et ne sont pas retestées une à une. Aucune commande n'est attachée à un chemin.

## 8. Sessions et cibles de dépôt

Confirmés sans reprise de code :
- un renommage effacé est modifié et protégé ;
- un titre vide reste inadmissible (TAC-10, test existant) ;
- un brouillon masqué est révélé, jamais fermé ;
- l'ancre, l'hôte et le porteur d'une saisie active gardent leur ligne ;
- les libellés Renommer / Supprimer sont communs et « Retirer » reste propre à Biens (TAC-05.4 actualisé).

Le dépôt sur un segment reste couvert par son test REF-14 : imbrication sous « ZZ Site ».

## 9. Graphisme et géométrie

- **Mesurés en test :** hauteur, position du texte, rails (gouttière inchangée), Zone C réservée.
- **Effets de l'exclusion de la racine :** sa ligne s'ajoute là où elle était condensée ; c'est la ligne ordinaire existante, sans géométrie nouvelle. Le `nestBoost` d'un chemin descendant suit sa longueur réelle.
- **Inchangés :** compteurs, territoires, palettes, densité, centrage, défilement.
- **Ancrage :** révélation et recondensation passent par les clés `path-…` (REF-14).
- **Non mesuré :** l'effet visuel sur l'appareil (§13).

## 10. Tests ciblés et pouvoir de détection

`test/app/tree_path_convergence_test.dart` passe de 9 à 13 tests :
- unitaire **OUV-10** : racine seule, descendants condensés ; les tests unitaires existants sont décalés d'un niveau ;
- **OUV-10** widget : racine hors chemin, compteur, `+` actif sur sa ligne, racine à un seul enfant replié jamais condensée, `+` qui ouvre la création ;
- **surfaces tactiles** : tap au-dessus du texte dans la bande du segment, moitié gauche et moitié droite du séparateur, espace final, avec recondensation entre deux essais ;
- **segment révélé** : appui moyen et balayage ;
- **D09-01** actualisé : après révélation d'un segment, le segment restant ne forme plus de chemin avec la racine.

| Mutation temporaire (retirée, sources comparées) | Résultat |
|---|---|
| ancienne règle de compactage (racine admise) | 2 tests OUV-10 en échec |
| ancien `TreePathRow` (cible = texte) | test des surfaces en échec |
| moitié gauche du séparateur attribuée au segment suivant | test des surfaces en échec |
| espace final attribué au premier segment | test des surfaces en échec |

Actions n'a pas de test widget propre à la racine. La règle étant dans `condense`, elle est couverte par le test unitaire du socle.

## 11. Filet cumulatif

`flutter test` : **292 réussis, 4 ignorés, 0 échec**. `flutter analyze lib test` : rien sur les fichiers modifiés. Signalements préexistants seulement : informations `tree_zone_surface.dart`, avertissement `backup_payload.dart`.

## 12. Compilation et installation

`flutter build apk --debug --build-number=14206` : réussi. **Installation non réalisée :** `tool/adb_inventory.py` a répondu « device not connected — available: (none) » ; `adb devices -l` est resté vide et la recherche mDNS n'a rien trouvé, à deux reprises. Aucun réglage Android n'a été modifié pour rétablir la connexion. L'appareil reste en `14205`.

## 13. Observations physiques

**Aucune pour C1 (blocage).** Les observations REF-14 sur `14204` restent valables pour ce qu'elles couvrent : formation, révélation et recondensation dans Biens, Stock et À acheter.

Séquence prévue, à exécuter quand l'appareil sera reconnecté :
1. Installer `14206` (`tool/adb_inventory.py install`).
2. **À acheter :** replier Costco → attendu : « Inventaire (1) » sur sa ligne avec son `+`, Costco autonome, aucun chemin.
3. **Biens :** replier Chambre → « Appartement › Chambre ». Toucher au-dessus du texte de Chambre, puis la moitié droite du `›`, puis l'espace libre à droite : chaque fois, Chambre est révélée. La moitié gauche du `›` révèle Appartement. Rétablir Chambre.
4. **Stock :** créer `ZZ-REF14C1-A`, puis `ZZ-REF14C1-B` dedans → racine autonome, `ZZ-REF14C1-A › ZZ-REF14C1-B`. Toucher hors texte, puis supprimer les deux données temporaires.
5. **Actions :** constater que la racine reste sur sa ligne (lecture seule).
6. **Propriétaire :** triple clic et brouillons (séquence REF-14 §18), hors de portée de l'outil.

## 14. Données temporaires

Tests : base en mémoire (`ZZ …`). Appareil : aucune manipulation en C1. Aucune donnée personnelle touchée.

## 15. Normatif et documentaire

- **Référentiel :**
  - ARB-05 : points 7 à 9, statut, implémentation, qualification ;
  - ARB-16 : éligibilité et exceptions ;
  - TAC-05.4 : cohérence sémantique ;
  - TAC-09 : statut, renommage effacé confirmé ;
  - section 21 : **RET-21** ajouté, **OUV-10** résolu ;
  - annexe A : chemin hors Actions.
- **Suivis :** matrice et registre (sections « Suivi V4-REF-14-C1 »), `docs/INDEX.md` (ligne « Livré »).
- **Historique :** aucun rapport historique réécrit.

## 16. Limites et réserves

- **Qualification physique bloquée :** appareil déconnecté ; `14206` non installée.
- **Toujours ouverts :** triple clic et brouillons sur appareil (outil trop lent), chemin Actions réel, réception.
- **Chemin de trois segments :** sur une largeur de 720 dp, il peut remplir la ligne et défiler horizontalement (comportement antérieur). Il n'a alors plus d'espace final.
- **Dépôt :** les moitiés de séparateur et l'espace final reçoivent les taps, pas les dépôts.

---

## Verdicts

| Objet | Implémenté | Testé | Observé | Reçu | Verdict |
|---|---|---|---|---|---|
| Consolidation Git préalable | — | — | — | — | **Satisfaite** (4 commits publiés, avance rapide) |
| Résolution d'OUV-10 | oui | oui | non | non | **Satisfaite** en norme et en code ; physique ouverte |
| Identité permanente de la racine | oui | oui, mutation détectée | non | non | **Satisfaite en test** |
| Accessibilité fonctionnelle des chemins | oui | oui | non | non | **Satisfaite en test** |
| Accessibilité tactile des segments | oui | oui, trois mutations détectées | non | non | **Satisfaite en test** |
| Convergence des quatre espaces | oui (socle seul) | unitaire + Biens | non | non | **Satisfaite** par construction ; Actions sans test widget de racine |
| Compactage descendant | oui | oui | 14204 (REF-14) | non | **Préservé** |
| Protection des sessions | inchangée | oui | non | non | **Préservée** |
| Stabilité graphique et géométrique | oui | mesurée (hauteur, texte) | non | non | **Préservée en test** |
| Préservation cumulative | — | 292 / 4 / 0 | — | — | **Préservée** dans la couverture des tests |
| Couverture automatisée | — | +4 tests | — | — | **Renforcée** |
| Qualification physique | — | — | **non** | — | **Bloquée** (appareil déconnecté) |
| Intégrité des données utilisateur | — | — | — | — | **Préservée** (aucune opération sur l'appareil) |

**Niveau réel :** qualification technique dans la couverture des tests ; qualification sur appareil non réalisée ; réception en attente. Intervention arrêtée à la livraison.
