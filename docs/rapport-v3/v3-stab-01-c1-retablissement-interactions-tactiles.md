# V3-STAB-01-C1 — Rétablissement des interactions tactiles

**Date :** 3 décembre 2026  
**Base :** V3-STAB-01, `2.0.0+4086` / Motorola **6086**, non validé  
**Livré :** `2.0.0+4088` → Motorola **6088**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

## 1. Étendue du blocage reproduit

Sur 6086, la barre d'espaces répond. Un trait de doigt simulé sur une ligne de Biens ne produit rien.

La trace ajoutée sur 6087, puis retirée, précise le trajet :

| Geste ADB | Réception |
|---|---|
| Appui immobile 78 ms sur Appartement | `ROW up` : le clic est traité |
| Appui immobile 489 ms | `ROW up` : l'appui intermédiaire est traité |
| `+` d'Inventaire | Ouvre Ajouter. Retour arrière, aucune création |
| Trait de 50 px sur Jeep Patriot | `ROW down` puis `ROW up ignored` |

L'événement arrive à la ligne. Il est ensuite jeté. Ce n'est pas une absence de hit testing.

`_RestingTreeAlign` n'est pas en cause : le pointeur touche la ligne peinte.

## 2. Comparaison des trois espaces

Le même `Listener` sert les trois arbres. Le rejet au-delà de 18 px vaut donc pour Biens, Stock et À acheter. Biens était l'espace reçu au doigt. Stock et À acheter n'ont pas un autre chemin de clic.

La navigation inférieure, hors de ce `Listener`, répond dans les trois cas.

## 3. Cause racine

Deux seuils se contredisent.

- Le clic de ligne est annulé dès que le doigt bouge de plus de **18 px**.
- Le défilement, le balayage et l'appui long n'acceptent le geste qu'à **56 px** (`_dragTouchSlop`).

Entre les deux, aucun geste ne gagne. Un doigt réel dépasse souvent 18 px. Le triple clic, fait de trois appuis, échoue de la même façon. L'écran semble ne rien recevoir.

Un appui parfaitement immobile, comme `adb input swipe` sans déplacement, passe. C'est pourquoi une partie des essais ADB précédents semblait fonctionner.

## 4. Origine

Le seuil de 18 px a été introduit avec le `Listener` de V3-06-J, pour qu'un trait ne compte pas aussi comme un clic. Le seuil de 56 px protège l'appui long contre le défilement. V3-STAB-01 n'a pas créé ce désaccord. Il l'a laissé en place. La réception physique l'a rendu bloquant.

## 5. Correction

Le clic n'est annulé qu'au-delà de `_dragTouchSlop`, le même seuil que les autres gestes. Les durées 350 / 850 / 350 ms sont inchangées. Pas de second recognizer, pas de délai.

La trace `debugPrint` a été retirée avant 6088.

## 6. Acquis préservés

Centrage initial, ancrage `_RestingTreeAlign`, viewport de repos, révélation minimale du champ, protection d'une saisie non vide, `Listener` résistant aux rebuilds des totaux, conventions de geste, règles des trois espaces.

## 7. Interactions individuelles

Preuves ADB, pas au doigt.

| Geste | Biens | Stock | À acheter |
|---|---|---|---|
| Clic avec 40 px de mouvement | L'arbre change, un second appui le ramène à l'état précédent | — | Premier clic sans effet visible (normal : il arme le triple clic) |
| Appui intermédiaire immobile | Reçu sur 6087 (489 ms) | Pression de 35 px : l'écran change | Non isolé |
| Appui prolongé | Non exécuté | Non exécuté | Non exécuté |
| Balayage horizontal | Panneau d'objectifs de Uhh ouvert, aucune action exécutée, puis refermé | Non isolé | Non isolé |
| Défilement | Arbre court : pas de déplacement visible | Non isolé | Non isolé |
| Bouton `+` | Ouvre Ajouter (6087), fermé sans enregistrer | Non isolé | Non isolé |
| Changement d'espace | Biens, Stock et À acheter s'ouvrent | idem | idem |

## 8. Parcours combinés

Non exécutés jusqu'au bout. Ils créent, renomment ou déplacent des possessions. Ce n'est pas fait dans l'inventaire personnel.

Le triple clic ADB (trois traits rapprochés sur Friteuse) n'a pas ouvert le champ : l'intervalle entre commandes dépasse la fenêtre de 350 ms. Ce n'est pas une preuve d'échec au doigt.

## 9. Preuves

- 6086 : trait de 50 px ignoré (`ROW up ignored`), appui immobile accepté.
- 6088 : trait de 40 px sur Appartement modifie l'arbre, le second appui restaure l'image de départ.
- Balayage : panneau Vendre / Donner / Réparer / Aucun visible, puis arbre revenu sans ce panneau.
- Aucun élément ajouté. Les libellés et les montants revus sont ceux d'origine (Inventaire 5 645 $, Jeep Patriot 4 000 $, Fraise, Réfrigérateur et ses quatre produits).

## 10. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` (`2.0.0+4088`)
- `docs/rapport-v3/v3-stab-01-c1-retablissement-interactions-tactiles.md`

## 11. Version installée

| Élément | Valeur |
|---|---|
| APK | `build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk` |
| Paquet | `io.github.cometom3.inventory`, `versionName` 2.0.0, `versionCode` **6088** |
| Appareil | Motorola `moto_g24_power` |
| Install | `adb install -r`. Aucune désinstallation. |
| Build intermédiaire | 6087, traces seulement, remplacé par 6088 |

La signature debug est celle déjà installée (même chaîne que 6086).

## 12. Vérifications non effectuées

- Triple clic, création, renommage, clavier et déplacement au doigt.
- Trois créations successives dans chaque espace.
- Appui prolongé.
- Défilement d'un arbre plus haut que l'écran.

## 13. Défauts résiduels

Aucun bloquant connu dans le mécanisme corrigé.

Le triple clic et les parcours d'écriture restent à recevoir au doigt. Un trait plus long que 56 px appartient au défilement ou au balayage, comme avant.

## 14. Verdict

**EN ATTENTE DE VALIDATION UTILISATEUR**

La cause est démontrée et corrigée. 6088 est sur le Motorola. La réception au doigt du triple clic et des créations n'est pas faite.
