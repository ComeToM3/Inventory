# V3-03-A-C1 — Correction de l’intégration de la création rapide

**Date :** 25 novembre 2026  
**Statut :** EN ATTENTE DE VALIDATION UTILISATEUR

## 1. Bouton + rétabli

Le `+` contextuel retrouve le parcours de V2 (`v2.0.0`). Il ouvre le sélecteur de type, puis le formulaire complet, avec l’emplacement de la ligne présélectionné. Le menu Ajouter fait de même à la racine. Stock et À acheter n’ont pas changé de parcours.

Les commandes ajoutées seulement pour rejoindre la fiche depuis le champ rapide sont retirées : l’icône « Fiche complète », le passage du brouillon, et le paramètre qui préremplissait le nom. La fiche ne demande aucun appui de plus qu’en V2.

## 2. Reconnaissance du triple appui

Le compteur vit sur la ligne, dans `InventoryTreeScreen`. Il concerne uniquement l’espace Biens, et seulement un emplacement ou un bien simple.

Le premier appui agit tout de suite : développement ou repli pour un emplacement, détails pour un bien simple. Il n’attend pas les appuis suivants.

Les deuxième et troisième appuis comptent s’ils touchent la même ligne et si chacun arrive dans les 400 ms du précédent. Ils ne relancent pas l’action du premier. Au troisième, le champ rapide s’ouvre.

Un appui sur une autre ligne recommence le compte. Un appui plus lent que 400 ms est un nouvel appui simple. Les appuis sur le chevron, le `+` et le crayon ne passent pas par ce détecteur : le chevron est son propre bouton, le `+` et le crayon sont hors de la zone de la ligne.

Stock, À acheter et le bien contenant ne sont pas comptés. Chacun de leurs appuis reste l’action déjà en place.

## 3. Conflits de gestes

Le clic simple, le chevron, le défilement, l’appui long, le déplacement et le réordonnancement gardent leurs détecteurs. L’appui long ferme le champ rapide et remet le compteur à zéro, comme un déplacement le faisait déjà.

Deux effets restent visibles pendant le triple appui :

- Sur un emplacement déjà ouvert, le premier appui le replie, puis le troisième le rouvre pour montrer le champ. Le repli est bref.
- Sur un bien simple, le premier appui ouvre ou ferme les détails, puis le troisième les remet dans l’état d’avant ce premier appui.
- Deux appuis rapides sur la même ligne ne font que l’action du premier. Le second est absorbé. Il faut attendre 400 ms pour qu’un nouvel appui simple agisse.

Ces effets viennent du choix de ne pas retarder le clic simple. Aucun bouton permanent n’a été ajouté.

## 4. Réutilisation de la saisie rapide

Le même champ, le même clavier et la même touche Suivant servent aux emplacements et aux biens. Suivant crée, vide le champ et le laisse prêt. La croix termine. Replier la branche parente ou commencer un déplacement ferme aussi le champ. La confirmation est la nouvelle ligne.

Seul le contexte change : l’identifiant du parent et le type créé.

## 5. Destinations

| Ligne touchée | Création |
|---|---|
| Emplacement Biens | Sous-emplacement, nom seul, règles de nom existantes |
| Bien simple | Bien frère, même parent, quantité 1, valeur financière 0 $, objectif Aucun |
| Bien contenant | Aucune. Ses appuis restent ceux d’aujourd’hui |
| Stock, À acheter | Aucune saisie rapide |

Donner, l’affichage des titres, le titre stocké, la fiche, les photos, le format de sauvegarde 2, le schéma de données 4 et le schéma SQLite 15 sont inchangés. Aucune dépendance n’a été ajoutée.

## 6. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `lib/app/main_navigation_screen.dart`
- `lib/app/inventory_creation_screen.dart`
- `lib/app/app_strings.dart`
- `docs/Inventory-v3.md`

L’analyse Dart de ces fichiers d’application ne signale aucun nouveau défaut. L’avertissement déjà présent sur le `+` (`onAddChild` comparé à null) est laissé tel quel.

## 7. Version installée

Compilation debug arm64 : `dist/android/Inventory-v3-03a-c1-debug-arm64.apk` (91 621 634 octets).

Mise à jour directe sur le Motorola Moto G24 Power `ZT322P23HJ` (`adb install -r`). Les signatures étaient compatibles. Inventory n’a pas été désinstallé. La clé de production n’a pas été utilisée.

- `versionName` 2.0.0
- `versionCode` 4051
- `lastUpdateTime` 2026-11-25 23:33:09
- processus `io.github.cometom3.inventory`, pid 649
- `MainActivity` au premier plan
- aucun `FATAL` dans le journal au démarrage

## 8. Comportements démontrés

La capture au démarrage montre Inventory · Biens, la racine Inventaire (1), le bien Hghjk à 0 $, le `+`, et la barre Biens / Stock / À acheter. Les données déjà présentes ont traversé la mise à jour.

Le triple appui, l’enchaînement de plusieurs créations, la fermeture du champ, le déplacement et la survie d’un élément créé après redémarrage n’ont pas été exercés sur l’appareil. Les créer depuis ici aurait modifié l’inventaire de développement.

## 9. Limitations

Le repli-réouverture d’un emplacement déjà ouvert, et l’absorption du deuxième appui, sont les limites de coexistence retenues. Si elles gênent l’usage, l’alternative minimale est un déclencheur distinct du clic, à choisir après essai. Aucun bouton n’est ajouté d’avance.

La destination d’un bien contenant n’est pas décidée : enfant ou frère. Le cas reste ouvert.

## 10. Décisions en attente

- Le triple appui est-il acceptable à l’usage, y compris le repli bref d’un emplacement ouvert ?
- La fenêtre de 400 ms convient-elle ?
- Où créer lorsqu’un bien contenant reçoit le triple appui ?

La validation ergonomique appartient à l’utilisation réelle. V3-03-B n’est pas commencé. Aucun commit n’a été fait.
