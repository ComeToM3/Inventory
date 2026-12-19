# V5-REF-06 — Consolidation, versionnement et publication du patrimoine V5

| | |
|---|---|
| **Mandat** | V5-REF-06 |
| **Date** | 19 décembre 2026 |
| **Dépôt** | `https://github.com/ComeToM3/Inventory` (public), branche `main` |
| **Nature** | Versionnement et publication. Aucune modification du produit, du schéma ni de la sauvegarde applicative. Aucune expérimentation. Aucune suppression. Travaux 4.1 préservés. Aucune publication forcée, réécriture d'historique ni fusion |

---

## 0. Synthèse

- **Périmètre admissible publié en totalité.** Les **8 commits V5** de `main` (6 antérieurs et 2 créés par ce mandat) sont publiés sur `origin/main` en avance rapide : `406a64e..d7a58e7`. Ce rapport est publié par un neuvième commit.
- **Laboratoire non publié, conformément aux réserves en vigueur.** La branche `experiment/v5-01` reste locale ; le dépôt distant ne contient que `main` et aucun dossier `experiments/`.
- **Travaux 4.1 préservés.** Les 102 entrées non commitées (59 modifiées, 27 supprimées, 16 non suivies) sont intactes. Les passages 4.1 des index partagés ont été exclus ligne par ligne.
- **Contrôles de confidentialité.** Aucun secret, aucune donnée nominative nouvelle, aucun corpus, aucun binaire.
- **Réserve existante, inchangée.** Le nom occulté dans le rapport C21 subsiste dans l'historique déjà publié.
- **Anomalie de référence.** Le mandat vise les travaux « jusqu'à V5-REF-05-C2 », mais **aucun rapport V5-REF-05-C2 n'existe**. Le dernier rapport est V5-REF-05-C1 ; c'est le périmètre retenu.

---

## 1. État Git initial

| Élément | État constaté |
|---|---|
| Worktree principal | `C:/Users/ComeToM3/Dev/Inventory`, branche `main` @ `dae97f9` |
| Worktree du laboratoire | `C:/Users/ComeToM3/Dev/Inventory-v5-01`, branche `experiment/v5-01` @ `082794e` |
| Dépôt distant | `origin` ; une seule branche distante, `main` @ `406a64e` |
| `main` par rapport à `origin/main` | En avance de 6 commits, sans retard : avance rapide possible |
| Commits locaux non publiés | `610ce05`, `9573df1`, `47a9260`, `84b23b7`, `6071c55`, `dae97f9` (V5-REF-02-C1 à V5-REF-04-C1) |
| Modifications V5 non commitées | Rapports V5-REF-05 et V5-REF-05-C1 (non suivis) ; `docs/Inventory-V5-Blueprint.md` ; `docs/rapport-v5/README.md` ; segments V5 de `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` |
| Modifications 4.1 non commitées | `.cursor/rules/*`, `lib/`, `test/`, référentiel fonctionnel, `docs/dev-adb.md`, `docs/testing.md`, `docs/v4-contrats-actions-rappels.md`, regroupement `rapport-v4/` → `rapport-v4.1/`, passages 4.1 de `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` |
| Laboratoire | Branche jamais publiée. Copie de travail : `docs/Inventory-V5-Blueprint.md` modifié et `docs/rapport-v5/` non suivi. Ce sont des copies documentaires antérieures à ce mandat ; elles ne sont pas touchées |

---

## 2. Périmètre retenu

| Ensemble | Décision | Motif |
|---|---|---|
| 6 commits locaux V5-REF-02-C1 à V5-REF-04-C1 | **Publiés** | Documentation V5, déjà séparée des travaux 4.1 lors de leur création ; contrôlés au §4 |
| Rapport V5-REF-05 | **Commit dédié, publié** | Trace historique de la conception initiale, non modifiée |
| Rapport V5-REF-05-C1, Blueprint V5, point d'entrée V5, segments V5 des index | **Commit dédié, publié** | Décisions approuvées et leur report documentaire |
| Ce rapport, actualisation du point d'entrée et des segments V5 des index | **Commit final, publié** | Traçabilité de la publication |
| Branche `experiment/v5-01` | **Exclue** | Réserve en vigueur : `tooling/c21_annotate.py` contient des données de documents restreints ; présence de corpus et de dérivés restreints (V5-REF-02, V5-REF-02-C1) |
| Travaux 4.1 | **Exclus** | Hors mandat ; aucune autorisation |
| Copies documentaires de la copie de travail du laboratoire | **Exclues, non touchées** | Hors périmètre de `main` ; aucune suppression autorisée |

---

## 3. Vérifications documentaires

| Contrôle | Résultat |
|---|---|
| Liens relatifs des 10 documents V5 publiés (rapports V5-REF, point d'entrée, Blueprint) | Tous résolus |
| Statuts du Blueprint | Les décisions de V5-REF-05-C1 sont marquées « Validé » ; la projection est marquée « Remplacé » ; les modalités sont renvoyées aux arbitrages ouverts (A4 à A21) |
| Distinction prospectif, expérimental, implémenté | Blueprint « Expérimental ou prospectif » (`docs/INDEX.md`). Point d'entrée « sans autorité normative ». Rapports V5-REF-05 et V5-REF-05-C1 explicitement non implémentés. Référentiel fonctionnel inchangé (V5 reportée, REP-04) |
| Documents directeurs | Seules les deux mentions déjà commitées en V5-REF-04 (`Inventory-Distributed-Environment.md`, `Inventory-Technical-Sustainability.md`) les concernent. Aucune incohérence |
| Index | Segments V5 mis à jour : 9 rapports de référence |
| Point d'entrée V5 | **Corrigé.** Le statut « commités localement, non poussés » était devenu inexact ; il indique désormais « publiés » |
| Rapports historiques V5-REF-05 et V5-REF-05-C1 | Leurs mentions « non commité », exactes à leur date, ne sont pas réécrites |

Aucune décision fonctionnelle n'a été rouverte.

---

## 4. Contrôles de confidentialité et de publication

**Corpus examiné :**
- le diff complet `origin/main..main` (13 fichiers, avant les nouveaux commits) ;
- les deux rapports V5-REF-05 et V5-REF-05-C1 ;
- les diffs du Blueprint et du point d'entrée.

Soit 3 785 lignes au total.

| Contrôle | Méthode | Résultat |
|---|---|---|
| Secrets, authentification | Recherche d'adresses électroniques, de clés (`ghp_`, `sk-`, blocs PGP, RSA, OpenSSH), et des termes « token », « secret », « password », « phrase secrète » | Aucun secret. « Token » désigne des unités de modèle. La phrase secrète de la sauvegarde n'apparaît nulle part ; seule sa procédure est décrite |
| Données nominatives | Recherche de numéros de téléphone, IBAN, numéros de client ou de facture, noms de commerçants | Aucune donnée nominative nouvelle. Les mentions « Amazon » décrivent des catégories du corpus public ATI, déjà publiées pour la plupart dans le rapport C21 |
| Corpus restreints, dérivés | Recherche des noms de fichiers de documents et des montants de documents restreints | Aucun document ni extrait. Seuls des agrégats et des codes de corpus (ATI, FCC) |
| Modèles, binaires, archives | Liste des fichiers non Markdown dans le diff sortant | Aucun : 100 % Markdown. Les noms d'archives chiffrées cités ne sont pas des fichiers versionnés |
| Volume | Taille des diffs | +3 496 / −32 lignes de texte avant les nouveaux commits |
| Chemins locaux | `C:/Users/ComeToM3/...` | L'identifiant est celui du compte GitHub public : aucune information nouvelle |
| Branche expérimentale | `git ls-remote --heads origin` après publication | Seule `refs/heads/main` existe |

**Réserve d'historique (inchangée, non bloquante pour ce mandat).** Le commit `610ce05` occulte un nom de personne dans la version courante du rapport C21. Ce nom **subsiste dans l'historique publié** (commit `b6934d3` et antérieurs). Il est donc visible sur le dépôt public. La publication de `610ce05` n'ajoute aucune exposition. Le retrait de l'historique exigerait une réécriture et une publication forcée, interdites sans décision du propriétaire.

---

## 5. Commits

| Commit | Message | Périmètre |
|---|---|---|
| `610ce05b1d309ad917c4011fe2df43c99eeee5b7` | docs(v5): redact a third-party personal name in C21 report (V5-REF-02-C1) | Rapport C21 |
| `9573df12c0a0aba04ebcdd7e7e91ba50b4e47d6f` | docs(v5): REF-01 audit, REF-02 conservation, REF-02-C1 securing and V5 heritage entry point | Rapports V5-REF-01, 02, 02-C1 ; point d'entrée |
| `47a9260b2f0cdf1706e2cd1a47eef477be658dce` | docs(v5): keep Inventory 4.1 rapport-v4 line out of V5 commits (V5-REF-02-C1) | Index |
| `84b23b71030f688975a4d0f48481bee0db831dc0` | docs(v5): finalize V5-REF-02-C1 report (commits and 4.1 preservation record) | Rapport V5-REF-02-C1 |
| `6071c5515216a983a11c88f170bd3bd2d14a61ae` | docs(v5): REF-03 hardware qualification, REF-04 computational vision and REF-04-C1 strict metric requalification | Rapports V5-REF-03, 04, 04-C1 ; Blueprint §12 bis ; deux documents directeurs ; index (segments V5) |
| `dae97f9adb18b91c50d4a4efd3aa285b6207994f` | docs(v5): finalize V5-REF-04-C1 report (backup complement 2 integrity and restoration proofs) | Rapport V5-REF-04-C1 |
| **`d4edbce63a859a0721bf7b84b9077fb049c0c85f`** (créé) | docs(v5): REF-05 initial functional design of the fifth space | Rapport V5-REF-05, seul |
| **`d7a58e7b8ceb73e6736948bd761405a81722260f`** (créé) | docs(v5): REF-05-C1 Analyse consolidation, Blueprint owner decisions and V5 index segments | Rapport V5-REF-05-C1 ; Blueprint ; point d'entrée ; segments V5 de `docs/INDEX.md` (2 lignes) et de `docs/INDEX-ARCHIVES.md` (1 ligne) |
| Commit final (créé) | docs(v5): REF-06 consolidation, versioning and publication report | Ce rapport ; point d'entrée ; segments V5 des index |

**Méthode d'isolement des index partagés.**
- La version indexée a été construite à partir de `HEAD`, en n'y appliquant que les remplacements V5, puis inscrite par `git hash-object -w` et `git update-index --cacheinfo`.
- La copie de travail n'a pas été réécrite par Git.
- La ligne mixte de `docs/INDEX.md` porte à la fois l'inventaire de `rapport-v4/` (4.1) et celui de `rapport-v5/` (V5). Seul le segment V5 y est commité ; « `rapport-v4/` (127) » reste la valeur commitée et la valeur 4.1 (« 128 », regroupement `rapport-v4.1/`) reste non commitée.
- Vérification : après commit, le diff restant de ces deux fichiers ne contient que des passages 4.1 (+126 / −13 lignes).

Chaque commit a été examiné (`git diff --cached --stat` et contenu) avant sa création.

---

## 6. Publication et preuves

| Vérification | Résultat |
|---|---|
| Compatibilité préalable | `git fetch` puis `git merge-base --is-ancestor origin/main main` : avance rapide confirmée ; `origin/main` = `406a64e` avant la publication |
| Publication | `git push origin main` : `406a64e..d7a58e7  main -> main`, sans option de forçage |
| Référence distante | `git ls-remote origin refs/heads/main` = `d7a58e7b8ceb73e6736948bd761405a81722260f` ; `git status -sb` : `main...origin/main`, ni avance ni retard |
| Présence par l'API GitHub | `GET /repos/ComeToM3/Inventory/commits/d7a58e7` renvoie le commit et son message. `GET /contents/docs/rapport-v5/v5-ref-05-c1-…md` renvoie 46 964 octets |
| Patrimoine privé | `GET /contents/experiments` : **404**. Seule la branche distante `main` existe |

Le commit de ce rapport succède directement à `d7a58e7`. Un fichier ne peut pas contenir l'identifiant du commit qui l'introduit : la vérification de sa publication est consignée dans le message de livraison du mandat.

---

## 7. Modifications volontairement exclues

- **Tous les travaux 4.1**, y compris leurs passages dans `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md`.
- **La branche `experiment/v5-01`** et tout le patrimoine expérimental : résultats, corpus, outillage, manifestes.
- **Les copies documentaires non suivies** de la copie de travail du laboratoire.

---

## 8. Conservation du patrimoine expérimental

| Couche | État |
|---|---|
| **Publiable et publié** | Rapports V5, Blueprint, point d'entrée, segments d'index |
| **Versionné localement** | `experiment/v5-01` @ `082794e`, inchangé. `verify_integrity.py`, exécuté par ce mandat : `ok=4234 changed=0 missing=0` (`present_unhashed=6291` : fichiers hors manifeste, ressources exclues ou générées, comme précédemment) |
| **Sauvegarde privée** | Clé USB : archive initiale, complément 1, complément 2 (V5-REF-04-C1), restaurations vérifiées le 2026-12-19. Non manipulée par ce mandat |
| **Ressources externes reproductibles** | Cache Hugging Face et moteurs llama.cpp, révisions consignées (`EXTERNAL_RESOURCES.md`, `HF_CACHE_MANIFEST.tsv`). Inchangés |

**Sauvegarde complémentaire.** Aucune n'est nécessaire.
- Le laboratoire n'a pas changé depuis le complément 2.
- Les nouveaux éléments, les rapports V5-REF-05, V5-REF-05-C1 et V5-REF-06, sont publics donc conservés sur le dépôt distant. Ils ne contiennent rien de privé.
- Le bundle de `main` sur la clé s'arrête à `dae97f9`. Les commits suivants sont publics.

Aucune ressource expérimentale n'a été supprimée.

---

## 9. Anomalies, réserves et limites

1. **V5-REF-05-C2 inexistant.** Le mandat le cite comme borne ; le dernier rapport est V5-REF-05-C1. Si un mandat C2 était attendu, il n'a pas été produit et n'est donc pas publié.
2. **Nom de personne dans l'historique public** (rapport C21, commit `b6934d3` et antérieurs). Réserve connue depuis V5-REF-02-C1. Seule une réécriture d'historique avec publication forcée la lèverait : décision du propriétaire.
3. **Laboratoire non publiable en l'état** (`tooling/c21_annotate.py`, corpus restreints). Réserve maintenue.
4. **Copies documentaires non suivies** dans la copie de travail du laboratoire. Elles sont antérieures et sans risque de publication, la branche étant locale. Leur sort relève d'une décision ultérieure.
5. **Limites des contrôles.** Les recherches de confidentialité reposent sur des motifs et une lecture ciblée. Elles réduisent le risque sans prouver l'absence de toute information sensible. Le corpus contrôlé est entièrement textuel et documentaire.

---

## 10. Préservation des travaux parallèles

| Contrôle | Résultat |
|---|---|
| Entrées non commitées après publication | 102 : 59 modifiées, 27 supprimées, 16 non suivies. Toutes relèvent de 4.1 ; aucune n'est V5 |
| Fichiers partagés | `docs/INDEX.md` et `docs/INDEX-ARCHIVES.md` gardent tous leurs passages 4.1 dans la copie de travail ; seuls les segments V5 ont été commités |
| Opérations sur la copie de travail | Aucune remise à zéro, mise de côté ni extraction. L'index n'a reçu que les fichiers V5 |
| Code, tests, règles, référentiel | Non indexés, non modifiés |

---

## 11. État Git final

| Élément | État |
|---|---|
| `main` | Ce rapport compris, aligné sur `origin/main` après la publication finale (voir §6) |
| `origin/main` | Contient les 9 commits V5 de ce périmètre |
| `experiment/v5-01` | Locale, @ `082794e`, non publiée |
| Copie de travail principale | Travaux 4.1 intacts |

---

## 12. Verdict

**Patrimoine V5 consolidé, versionné et publié pour le périmètre admissible ; point de référence établi**, avec les réserves explicites du §9 :
- laboratoire non publié par décision antérieure ;
- nom de personne présent dans l'historique public depuis avant ce mandat ;
- borne « V5-REF-05-C2 » inexistante.

Le point de référence avant la conception technique est `origin/main` à l'issue de ce mandat, avec `experiment/v5-01` @ `082794e` et la sauvegarde privée du 2026-12-19.

Le mandat suivant n'est pas engagé. Fin du mandat V5-REF-06 après vérification de la publication.
