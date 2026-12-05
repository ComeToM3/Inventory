# V3-STAB-01 — Consolidation structurelle du système d'interaction

**Date :** 3 décembre 2026  
**Base :** V3-06-J (`2.0.0+4085` / Motorola 6085)  
**Livré :** `2.0.0+4086` → Motorola **6086**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

## 1. Résumé exécutif

Le recentrage permanent du `Center` et l'effacement d'une saisie en cours étaient deux causes communes, pas deux symptômes isolés. Le premier est remplacé par un ancrage du haut du contenu. Le second suit la règle déjà utilisée pour les fermetures transitoires : un champ non vide n'est pas abandonné.

Les gestes validés, les seuils et les mécanismes de V3-06-J sont conservés. La réception au doigt des parcours combinés reste à faire.

## 2. Documents et composants consultés

Documents : `.cursor/rules/inventory-engineering.mdc` ; `docs/inventory-documents-directeurs/` (Philosophie, Fondements, Principes UX, Onboarding) ; `docs/Inventory-v3.md` ; `docs/rapport-v3/v3-06-j-stabilite-interactions-viewport.md`.

Code : `lib/app/inventory_tree_screen.dart`, `lib/app/inventory_tree_controller.dart`, `lib/app/main_navigation_screen.dart`.

## 3. État initial et corrections déjà démontrées

V3-06-J est pris comme acquis et n'est pas refait :

- Appui ligne par `Listener`, pour résister aux rebuilds des totaux Biens.
- Notification des totaux différée après la frame.
- `_restingTreeViewport` : le clavier ne réduit pas la hauteur de centrage.
- `_ensureQuickFieldVisible` : défilement seulement si le champ sort de la zone visible, sans resoustraire les insets.
- `_runKeepingRowY` : correction de défilement si la ligne a réellement bougé.

Réserves J non rejouées au doigt : triple clic Biens, série de créations, champ masqué par le clavier.

## 4. Cartographie des responsabilités

| État | Propriétaire | Fermeture |
|---|---|---|
| Infos secondaires | `_infoOpenIds` | Défilement utilisateur, autre info, ouverture d'un champ vide |
| Panneau de balayage | `_swipeNodeId`, `_swipeOffset` | Fin de geste, défilement, autre geste |
| Création / renommage | `_quickParentId` ou `_quickRenameId`, `_quickName` | Validation, croix, champ vide seulement |
| Déplacement | `_dragging`, `_pressArmed` | Fin du drag |
| Focus et clavier | `_quickFocus` | Fermeture explicite du champ |
| Défilement | `_scrollController` | — |
| Ancrage vertical | `_RestingTreeAlign` | Recentrage seulement au premier affichage ou si la hauteur de repos change hors interaction |

Peuvent coexister : défilement et arbre au repos. Ne coexistent pas avec une saisie non vide : info, autre création, repli du parent du champ.

## 5. Défauts et causes démontrées

**A — Recentrage à chaque hauteur.** `Center` recalcule le haut du contenu dès que la colonne change de hauteur, même si le clavier ne bouge pas. `_runKeepingRowY` ne peut pas compenser quand l'étendue de défilement est nulle (arbre plus court que l'écran). Cause lue dans le layout, déjà visée par V3-06-J pour le clavier seulement.

**B — Saisie effacée.** L'appui moyen appelait `_closeQuickAdd()`, qui vide toujours le texte. `clearTransientUi` et le balayage ne ferment un champ de création que s'il est vide. Contradiction de la même responsabilité.

Hypothèses non retenues comme défauts à corriger : coexistence des gestes avec des seuils différents (18 px pour ignorer un trait, 56 px pour le défilement et l'appui long). Cette zone évite qu'un balayage incomplet devienne un tap. Les seuils n'ont pas été modifiés.

## 6. Conflit structurel

Le `Center` et l'ancrage d'interaction se disputaient la même position. L'ancrage par défilement était une compensation, inopérante sur un arbre court.

## 7. Corrections réalisées

1. `_RestingTreeAlign` remplace `Center`. Le haut est fixé au premier layout. Un changement de hauteur de l'enfant le conserve. Le recentrage n'a lieu que si la hauteur de repos change (rotation) et qu'aucune interaction ni le clavier ne tient l'ancre.
2. Un champ non vide n'est plus fermé par un appui moyen, par une autre création, ni par le repli de son parent.

`_runKeepingRowY` et `_ensureQuickFieldVisible` restent. Le premier ne défile que si la ligne a bougé. Le second ne défile que si le champ est hors de la zone visible.

## 8. Compensations retirées

`Center` comme recentrage continu. Aucun délai, aucune marge permanente, aucune animation ajoutés.

## 9. Comportements préservés

Arborescence, racine, couleurs, traits, densité, infos secondaires, valorisations, objectifs, balayages, confirmations, déplacement, acquisition, médias, persistance. Seuils 350 / 850 / 350 ms inchangés. Viewport de repos et révélation minimale du champ inchangés.

## 10. Parcours combinés

| Parcours | Résultat |
|---|---|
| A Info puis création | Info seule, sans création. Ancre stable. Création non exécutée. |
| B Renommage et déplacement | Non exécuté. |
| C Clavier, arbres court et long | Non exécuté. |
| D Déplacements successifs | Non exécuté. |
| E Trois espaces | Basculer Biens → Stock → À acheter → Biens. Positions Biens identiques au retour. |
| F Démarrage | Ouverture directe sur l'arbre. Inventaire Biens à y=430, stable une seconde plus tard et au retour d'espace. |

## 11. Preuves

| Observation | Avant | Après |
|---|---|---|
| Version installée | 6085, certificat debug `SHA-256 0f1b6576…` | 6086, même certificat, `install -r` |
| Démarrage Biens | — | Inventaire y=430, dernier rang Khb y=1062. Pas de second saut après 1 s. |
| Retour Biens | y=430 / 876 / 934 / 1062 (Inventaire, Uhh, Friteuse, Khb) | Mêmes ordonnées |
| Info sur Uhh | Inventaire 430, Friteuse 934, Khb 1062 | Info ouverte : Inventaire **430**, Uhh **876**, Friteuse 993, Khb 1121. Fermée : retour exact à 430 / 876 / 934 / 1062. |

Les appuis ADB ne sont pas des gestes du doigt. Aucune possession n'a été créée, renommée, déplacée ou supprimée.

## 12. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` (`2.0.0+4086`)
- `docs/rapport-v3/v3-stab-01-consolidation-systeme-interaction.md`

## 13. Compilation et installation

| Élément | Valeur |
|---|---|
| Analyse `inventory_tree_screen.dart` | Aucun problème |
| Compilation | `flutter build apk --debug --split-per-abi` — arm64 et x64 |
| APK installé | `build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk` |
| Paquet | `io.github.cometom3.inventory`, `versionName` 2.0.0, `versionCode` **6086** |
| Appareil | Motorola `moto_g24_power`, `adb-ZT322P23HJ-3Lialt (2)._adb-tls-connect._tcp` |
| Signature | Identique à l'APK déjà installé (debug Android) |
| Install | `adb -s <identifiant> install -r` — Success. Aucune désinstallation. |

L'émulateur `Inventory_Moto_G24_API34` a démarré parce que le téléphone n'était pas encore visible. Il n'a pas servi : le Motorola est apparu ensuite. Il a été arrêté. L'APK x64 n'a pas été installé.

## 14. Défauts résiduels

Aucun bloquant connu dans le périmètre.

Significatif connu : aucun nouveau. Les réserves tactiles de V3-06-J (triple clic, créations successives, champ bas sous le clavier) ne sont pas levées.

Facultatif : après qu'un arbre a dépassé l'écran, son repli ne le recentre pas. Le haut reste celui de la liste longue. Le centrage initial, lui, est inchangé.

## 15. Vérifications non effectuées

- Triple clic, création rapide, renommage, clavier, déplacement, balayage d'action : pas au doigt.
- Cas clavier « champ déjà visible » et « champ masqué » : non rejoués sur cette build.
- Persistance après fermeture de l'application : non rejouée (aucune écriture faite).
- Aucune campagne de tests automatisés.

## 16. Réception physique restante

À faire au doigt, sans modifier les possessions existantes autrement que par des éléments clairement identifiables :

1. Info ouverte, puis création rapide sur un autre élément, plusieurs fois.
2. Renommage, fermeture du clavier, déplacement, consultation de l'info.
3. Création et renommage : arbre court, arbre long, ligne haute, ligne au bord du clavier, ligne masquée.
4. Déplacements, plier / déplier, info, balayage, création, changement d'espace.
5. Fermer et rouvrir l'application après une modification volontaire.

## 17. Verdict

**EN ATTENTE DE VALIDATION UTILISATEUR**

Implémenté, compilé, installé (6086). Observé par ADB : démarrage, trois espaces, info ouverte et fermée sans déplacer l'ancre. Non validé au doigt. La stabilisation ne continue pas, et ni Windows, ni le guidage, ni la V4 ne sont commencés.
