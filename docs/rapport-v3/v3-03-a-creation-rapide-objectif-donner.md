# V3-03-A — Création rapide et objectif Donner

**Date :** 25 novembre 2026  
**Preuves :** `docs/rapport-v3/_v303a/verifications.md`

## 1. Résumé exécutif

Un bien s’ajoute depuis son contenant en ne saisissant que le nom, dans l’arbre. Le formulaire complet reste accessible. L’objectif Donner est une valeur de plus dans le sélecteur existant. Il ne retire pas le bien.

Le parcours n’a pas été observé sur le Motorola. L’artefact de développement est prêt. Son installation attend une autorisation, parce que sa signature ne peut pas remplacer Inventory 2.0.0.

## 2. Périmètre réalisé

Réalisé : création rapide Biens, enchaînement des noms, conservation du formulaire complet, objectif `donate`.

Non commencé : balayages, miniatures, Windows, correction orthographique, refonte de l’arbre ou du formulaire.

## 3. Solution ergonomique retenue

Le `+` déjà présent sur un contenant Biens ouvre un champ de nom juste sous son contenu, sur la même grille que les lignes. Aucun bouton permanent n’est ajouté aux lignes.

- La touche Suivant du clavier crée le bien et vide le champ.
- La croix, alignée sur la colonne du `+`, termine la saisie. Un second appui sur le même `+` la termine aussi.
- L’icône à gauche de la croix, visible seulement pendant la saisie, ouvre le sélecteur de type puis le formulaire complet, au même emplacement. Un nom déjà tapé est repris dans la fiche d’un bien.
- Le menu Ajouter continue d’ouvrir le formulaire complet à la racine.
- Stock et À acheter conservent leur `+` actuel.

Le champ se ferme si la branche est repliée ou si un déplacement commence, pour ne pas gêner le défilement, l’expansion et l’appui long.

Cette disposition est proposée. Elle n’est pas validée visuellement.

## 4. Nombre d’interactions

Depuis un contenant, avant : `+`, choix du type, nom, enregistrement, retour à l’arbre. Le bien suivant recommence, ou reste dans la fiche grâce à « Enregistrer et ajouter un autre ».

Depuis un contenant, maintenant : `+`, nom, Suivant. Le bien apparaît sous le contenant. Le suivant est un nom et Suivant. Terminer est un appui.

La fiche complète demande un appui de plus qu’avant lorsqu’on part du `+` du contenant : l’icône de fiche, puis le type. Le menu Ajouter n’a pas changé.

## 5. Composants existants réutilisés

`InventoryEngine.createNode`, via `InventoryTreeController.createNodeAt`. Quantité 1, valorisation financière 0 $, objectif Aucun, sans photo ni document. Type bien simple. Même validations de nom.

Le formulaire est `InventoryCreationScreen`, inchangé dans sa structure. Les pastilles d’objectif sont la rangée déjà générée depuis `ItemObjective.values`. Le libellé d’arbre est `InventoryInlineSheet`.

## 6. Saisie successive

Il n’y a pas de mode séparé. Tant que le champ reste ouvert, chaque validation crée le bien, conserve l’emplacement et rend le champ au nom suivant. Un nom vide ne crée rien. Un nom trop long affiche le message existant et laisse le texte.

Aucun message de succès à chaque bien : la ligne qui apparaît est la confirmation. Un bandeau à chaque objet couvrirait la saisie.

## 7. Conservation du formulaire complet

Le formulaire n’est pas reconstruit. Il garde le nom, le contenant, la position, la quantité, l’objectif, la valorisation exclusive, la photo et les documents. Un bien créé rapidement s’ouvre ensuite par le crayon déjà présent sur sa ligne. Les deux parcours appellent le même moteur.

## 8. Intégration de l’objectif Donner

`ItemObjective` vaut `none`, `sell`, `donate`, `repair`. La valeur enregistrée est `donate`. Pas de colonne nouvelle, pas de migration. Le schéma SQLite reste 15.

L’ordre des pastilles est Aucun, Vendre, Donner, Réparer. Une seule est active. Aucun reste le défaut. L’arbre affiche Donner comme il affiche déjà Vendre et Réparer, seulement quand un objectif est choisi. Pas de couleur nouvelle.

Choisir Donner laisse le bien actif. Le retrait pour don, `WithdrawalReason.donation`, n’est pas déclenché.

## 9. Vérifications de persistance et de sauvegarde

Sur une copie isolée : `donate` est enregistré, remplacé par `sell`, ramené à `none`, puis remis à `donate`. L’export est au format 2 et au schéma de données 4. Après restauration, le bien est actif, le nom est intact, l’objectif est `donate`.

La fermeture réelle de l’application n’a pas été faite. La relecture passe par le même `getNode` après réouverture de la base.

Un montant financier de 0 $ est bien écrit dans SQLite. À l’import d’une sauvegarde, la règle déjà en place transforme ce 0 en valorisation absente. Ce n’est pas propre à Donner et le format n’a pas été rouvert.

## 10. Vérification du contrat du titre

`sac de camping MSR` est enregistré tel quel. L’affichage calculé est `Sac De Camping MSR`. Une modification de quantité seule ne réécrit pas le nom.

La recherche n’a pas été modifiée : elle interroge le texte enregistré sans tenir compte de la casse. Le parcours dans l’application installée n’a pas été observé.

## 11. État de la compilation Android

`flutter build apk --debug --target-platform android-arm64` a réussi.

Artefact : `dist/android/Inventory-v3-03a-debug-arm64.apk` (91 621 634 octets).

Même identifiant d’application que Inventory 2.0.0 : `io.github.cometom3.inventory`. La compilation de débogage n’utilise pas la signature de production. Android refusera de remplacer l’application officielle. Elle n’a pas été désinstallée, et `flutter install` n’a pas été utilisé.

L’installation n’est pas faite. Elle effacerait les données de la version 2.0.0 si l’application officielle était retirée pour lever le conflit de signature.

## 12. Fichiers modifiés

- `lib/core/domain/inventory_models.dart`
- `lib/app/app_strings.dart`
- `lib/app/inventory_inline_sheet.dart`
- `lib/app/inventory_creation_screen.dart`
- `lib/app/inventory_tree_screen.dart`
- `lib/app/main_navigation_screen.dart`
- `lib/app/inventory_ui.dart` — commentaire du nom affiché
- `docs/Inventory-v3.md`
- `docs/rapport-v3/v3-03-a-creation-rapide-objectif-donner.md`
- `docs/rapport-v3/_v303a/verifications.md`

Aucun test permanent ajouté. Aucun commit.

## 13. Preuves disponibles

Sonde isolée réussie, décrite dans `_v303a/verifications.md`. Analyse statique des fichiers touchés, sans erreur. APK de débogage produit.

## 14. Comportements non démontrés

- Saisie réelle dans l’arbre sur le téléphone.
- Ouverture du formulaire et retour du titre original à l’écran.
- Affichage de Donner dans l’arbre installé.
- Redémarrage de l’application.
- Recherche depuis l’écran de recherche.
- Défilement, expansion et déplacement pendant la saisie, observés seulement par la structure du code.
- Encodage photographique à 320 pixels.

## 15. Risques bloquants et réserves

Aucun blocage de code. La signature empêche une mise à jour directe : c’est une décision d’installation, pas un défaut du parcours.

Réserves : ergonomie non vue, conflit de signature, valorisation 0 $ normalisée à l’import des sauvegardes par une règle antérieure.

## 16. Décisions ergonomiques soumises à validation

- Le `+` Biens ouvre le champ court plutôt que le sélecteur de type.
- L’enchaînement se fait par la touche Suivant, sans bouton Enregistrer supplémentaire.
- La fiche complète contextuelle est l’icône à côté de la croix.
- Le menu Ajouter reste le formulaire complet à la racine.
- Pas de bandeau de confirmation à chaque bien.

## 17. Verdict

**V3-03-A IMPLÉMENTÉ — VALIDATION UTILISATEUR NÉCESSAIRE**

| Sujet | Implémenté | Vérifié techniquement | Observé dans l’application |
|---|---|---|---|
| Création par le nom dans l’arbre | Oui | Moteur, pas l’écran | Non |
| Saisie successive | Oui | Non sur l’écran | Non |
| Formulaire complet conservé | Oui | Code | Non |
| Objectif Donner | Oui | Base et sauvegarde | Non |
| Titre original | Oui | Sonde | Non |
| Compilation Android | Oui | APK produit | Non installé |

**Arrêt.** V3-03-B n’est pas commencé.
