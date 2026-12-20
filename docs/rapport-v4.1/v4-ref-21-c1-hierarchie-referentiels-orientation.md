# V4-REF-21-C1 — Correction de la hiérarchie des référentiels d'orientation

- **Mandat :** « Correction de la hiérarchie des référentiels d'orientation » (propriétaire, 18/12/2026). Le mandat ne porte pas d'identifiant ; il est intégré aux travaux de consolidation de V4-REF-21 et enregistré sous V4-REF-21-C1.
- **Cycle :** Inventory 4.1
- **Date :** 18 décembre 2026
- **Version :** aucune compilation ni installation. La qualification complète, la compilation et l'installation sont reportées à la prochaine livraison cumulative, conformément au mandat (`testing.md` §9). La version installée reste 14217. `pubspec` est inchangé (`2.0.0+6196`), le schéma reste 25, la sauvegarde reste au format 2 / données 10.
- **Aucun commit ni push.**

## 1. Besoin et finalité

Les lieux de premier niveau d'un référentiel (Cuisine, Salon… ; Accueil, Entrepôt…) étaient constitués **directement sous la racine permanente Inventaire**. Avec deux orientations, les pièces de la maison et celles de l'entreprise se mêlaient au même niveau, sans rien qui les regroupe.

Le propriétaire demande une branche par orientation :

```
Inventaire
  Maison ou appartement
    Cuisine
    Chambre principale
    Chambre secondaire
    Salon
    Salle de bain
    Buanderie
```

Ce principe s'applique à Biens, Stock et À acheter, ainsi qu'au référentiel Entreprise. Les structures déjà constituées doivent être corrigées sans doublon, sans réinitialisation, en préservant identités, correspondances et interventions de l'utilisateur.

## 2. État antérieur

- **Catalogue (`EnvironmentCatalog`, V4-REF-19-C1 à V4-REF-21).** Les pièces n'avaient pas de lieu parent (`parent: null`). Seuls les biens contenants en avaient un (Réfrigérateur › Cuisine, Bureau › Chambre…).
- **Constitution (`constituteEnvironment`).** Un lieu sans parent était créé ou adopté sous la racine de l'espace. La préférence `environment.structure` = `hierarchical` marquait les structures constituées par les modèles hiérarchiques ; elle conditionnait le réalignement unique des structures plates de V4-REF-19 (V4-REF-19-C2).
- **Appareil.** Après la réinitialisation de V4-REF-21, le propriétaire a validé une orientation sur 14217 : les pièces se trouvent directement sous Inventaire, liées et non confirmées. C'est exactement l'état que cette correction doit reprendre.

## 3. Références

- **Référentiel fonctionnel :** ENV-02 (référentiels, constitution unique, structures antérieures), ENV-03 (identité, propagation), ENV-04 (présélection), ENV-06 (confirmation), SAU-02, section 21.
- **Règles :** `inventory-project.mdc` §2 (préservation cumulative), §3 (socle arborescent commun), §5 (données, schéma, format), §7 (preuve), §10 (arrêt).
- **Acquis à préserver :** constitution unique et confirmation progressive (V4-REF-20), distinction des natures (RET-37), réalignement des structures plates (V4-REF-19-C2), orientation obligatoire et trois notions distinctes (V4-REF-21).

## 4. Décisions et justifications

- **L'emplacement parent est un lieu du catalogue** (`home` « Maison ou appartement », `company` « Entreprise »), marqué `orientation`. Il bénéficie ainsi, sans mécanisme nouveau, de tout ce que reçoit un lieu : constitution unique par espace, lien d'identité commun aux trois espaces, état non confirmé et fiche non consultée, propagation, suivi des correspondants. Le mandat l'exige (« mêmes règles de constitution unique, de confirmation et de propagation »).
- **Les lieux de premier niveau reçoivent ce parent** (`parent: 'home'` ou `parent: 'company'`). L'ordre du catalogue, parents d'abord, crée l'emplacement d'orientation avant ses lieux.
- **Synonymes de l'emplacement d'orientation :** Maison, Appartement, Logement, Domicile ; Société, Locaux. Un emplacement de l'utilisateur ainsi nommé directement sous Inventaire est adopté au lieu d'être doublé.
- **Une pièce de l'utilisateur sous la racine reste reconnue.** Sans cela, une « Cuisine » créée par l'utilisateur sous Inventaire avant la validation aurait été doublée par une Cuisine dans « Maison ou appartement ». Pour un lieu situé directement dans l'emplacement d'orientation, les nœuds directement sous la racine sont donc aussi candidats. Le nœud est adopté **là où l'utilisateur l'a mis** (ni déplacé, ni renommé) ; s'il y a plusieurs candidats entre ces deux niveaux, le cas est signalé.
- **Correction unique des structures antérieures, au démarrage et après restauration.** Une correction appliquée seulement à la prochaine validation aurait laissé l'appareil et les sauvegardes dans l'ancienne forme. `reviseEnvironmentStructure` s'exécute donc dans `InventoryApp._boot` et `_onInventoryRestored`. Elle n'agit que si la révision vaut `hierarchical` et que des liens existent. Elle ne fait que ce que la constitution ferait pour les lieux **déjà liés** et les emplacements d'orientation dont ils ont besoin ; elle ne crée aucun autre lieu et ne constitue aucune orientation jamais validée. Elle marque la révision `oriented` : elle ne se reproduit pas.
- **Ce qui est rattaché :** seul un nœud lié resté **directement sous la racine** est rattaché, car c'est la position que la constitution lui avait donnée. Renommage, icône et contenu ne s'opposent pas au déplacement : le déplacement les conserve. Une pièce que l'utilisateur a déplacée ailleurs reste où elle est.
- **Confirmation :** le rattachement ne confirme rien (`confirms: false`). Toutefois, une pièce déjà confirmée confirme son nouveau parent, pour respecter l'invariant d'ENV-06 (une branche utilisée est réelle).
- **Aucun parent vide :** si, dans un espace, toutes les pièces liées d'une orientation ont été supprimées ou déplacées par l'utilisateur, l'emplacement d'orientation n'y est pas créé, et rien de l'orientation n'y est reconstitué.
- **Position :** l'emplacement d'orientation créé par la correction prend le rang de la première pièce rattachée, pour que la lecture de la racine ne saute pas (`Inventory-UX-Principles.md` §3).

## 5. Comportements attendus

- **Inventaire vierge, une orientation :** dans chaque espace, un seul nœud sous Inventaire (« Maison ou appartement » ou « Entreprise »), en italique, contenant le référentiel de l'espace avec sa hiérarchie et ses natures.
- **Deux orientations :** deux branches distinctes sous Inventaire, chaque lieu une fois par espace.
- **Orientation ajoutée ensuite :** seule sa branche est créée.
- **Structure constituée par 14216 ou 14217 :** au premier démarrage de la version qui porte la correction, les pièces liées restées sous Inventaire passent dans la branche de leur orientation, dans les trois espaces, sans changer d'identifiant. Leur contenu, leurs correspondances et leur état (proposé ou confirmé) sont conservés.
- **Après la correction :** l'emplacement d'orientation est un emplacement ordinaire. Renommer, déplacer, supprimer ou y ranger quelque chose suit les règles communes ; rien n'est recréé ni replacé.

## 6. Réalisations

| Fichier | Modification |
|---|---|
| `lib/core/environment/environment_catalog.dart` | Champ `CataloguePlace.orientation`. Lieux `home` et `company`. `parent` ajouté aux lieux de premier niveau des deux orientations proposées (et à Salle de réunion, partagée par Entreprise et Organisation, cette dernière étant retirée). |
| `lib/core/domain/inventory_engine.dart` | `constituteEnvironment` délègue à `_constitute(contexts, {revisionOnly})`. Nouvelle méthode publique `reviseEnvironmentStructure`. Candidats racine pour les lieux d'orientation. `_orientationMembersAtRoot` et `_attachToOrientation`. `_insertBaseNode(siblingOrder:)`. Révision `oriented` (`_isOrientedStructure`, `_isHierarchicalStructure` l'accepte). |
| `lib/app/inventory_app.dart` | `_reviseEnvironmentStructure()` après le chargement de l'orientation, au démarrage et après restauration ; un échec laisse les structures en place. |
| `lib/app/app_strings.dart` | `orientationHelp` : les éléments proposés sont réunis dans un emplacement propre à chaque usage. |

**Réutilisé :**

- `EnvironmentConstitution.resolve` (adoption, ambiguïté, nature) ;
- `_insertBaseNode` (non confirmé, non consulté) ;
- `_writeNode(confirms: false)` ;
- `_requireValidParent` ;
- `_nextSiblingOrder` ;
- la préférence `environment.structure` ;
- le rafraîchissement par `onStructureChanged`.

**Créé :** le rattachement unique et son déclenchement au démarrage. Aucun moteur parallèle, aucune nouvelle préférence, aucun nouvel écran.

## 7. Règles, conditions, exceptions

- **Rattachement :** il exige la révision ≠ `oriented`, un lieu dont le parent du catalogue est un emplacement d'orientation, un nœud lié actif dont le parent est la racine de l'espace, et un parent valide (sinon, rien n'est fait).
- **Correction seule (`revisionOnly`) :** un lieu non lié est ignoré. Un emplacement d'orientation non lié n'est établi que si au moins une de ses pièces liées est encore sous la racine.
- **Validation dans Paramètres d'une structure non encore corrigée** (révision `hierarchical`, ou absente pour une structure plate) : même rattachement, plus la constitution des lieux manquants. Pour une structure plate, le réalignement de V4-REF-19-C2 range directement les nœuds plats intacts dans l'emplacement d'orientation ; ils figurent dans « éléments de base réorganisés ».
- **Ambiguïté de l'emplacement d'orientation** (deux « Maison » sous la racine) : signalée, rien n'est rattaché pour cette orientation dans cet espace. La révision est néanmoins marquée `oriented` ; l'utilisateur garde la main.
- **Orientations retirées :** Travail autonome et Organisation n'ont pas d'emplacement d'orientation ; ce qu'elles avaient constitué reste tel quel.

## 8. Interdépendances

- **Propagation (ENV-03) :** une structure de l'utilisateur créée dans « Maison ou appartement » se propage sous le correspondant de cet emplacement dans les deux autres espaces, par identité. Rien de nouveau n'a été nécessaire.
- **Présélection (ENV-04) :** l'emplacement d'orientation n'appartient à aucun genre de lieu ; il n'est jamais proposé comme position d'un objet. La puce d'une pièce se lit désormais avec son parent, selon la règle commune « Parent › Nom » : « Maison ou appartement › Salle de bain ». « Cuisine › Garde-manger » est inchangé.
- **Confirmation (ENV-06) :** l'emplacement d'orientation est confirmé dès qu'une pièce l'est (invariant des ancêtres).
- **Sauvegarde (SAU-02) :** une sauvegarde antérieure restaurée est corrigée au retour de la restauration. Aucune clé ni aucun format nouveaux.

## 9. Acquis

- **Préservés :**
  - constitution unique, non-recréation après renommage, déplacement, suppression ou changement de nature ;
  - distinction des natures et refus d'adopter un homonyme d'une autre nature ;
  - signalement des homonymes ;
  - réalignement plat unique ;
  - « choix ultérieur jamais défait » ;
  - confirmation progressive ;
  - correspondances en attente ;
  - orientation obligatoire ;
  - sauvegarde et restauration.
- **Enrichis :** l'adoption reconnaît la pièce de l'utilisateur sous la racine.
- **Remplacés :** la constitution des lieux de premier niveau directement sous Inventaire (**RET-41**).

## 10. Parcours complémentaires

- Création, acquisition, déplacement et propagation agissent sur les mêmes nœuds qu'avant ; seul leur chemin s'allonge d'un niveau.
- La position par défaut d'une création sans correspondance reste la racine.
- Le compactage des chemins (ARB-05) s'applique à la branche comme à toute autre.

## 11. Vérifications et niveau de preuve

| Vérification | Niveau | Résultat |
|---|---|---|
| Tests moteur, catalogue, constitution, préférences et widgets d'environnement (`environment_stock_structure_test`, `environment_catalog_test`, `environment_constitution_test`, `environment_preferences_test`, `environment_assistance_test`) | Qualification technique ciblée | **113 réussis, 0 échec** |
| Nouveaux tests : branche unique par espace ; deux branches ; parent non confirmé et non consulté ; rattachement unique des structures REF-20/21 (identifiants, contenu, liens, confirmation, rang) ; interventions conservées ; aucun parent vide ; correction seule sans orientation nouvelle ; choix ultérieur jamais défait ; inventaire vierge sans effet ; pièce de l'utilisateur sous la racine adoptée sans être déplacée ni doublée ; italique du parent levé par la confirmation d'une pièce | Qualification technique ciblée | Réussis |
| `dart analyze` des fichiers touchés | Qualification technique | Aucun problème introduit (2 remarques préexistantes : `backup_payload.dart`, `inventory_engine.dart:53`) |
| Suite complète, `flutter analyze` global, compilation, installation, observation sur appareil | — | **Non réalisés** (reportés par le mandat) |

La correction de l'inventaire de l'appareil (structure constituée par 14217) est **implémentée et testée sur une reproduction** de cet état. Elle n'est **pas observée** sur l'appareil.

## 12. Divergences, limites

- **Libellés plus longs :** les puces de présélection des pièces sont plus longues (« Maison ou appartement › Salle de bain »). C'est la règle commune, conservée. Un raccourcissement relèverait d'une décision ergonomique.
- **Affichage :** l'affichage typographique existant (`InventoryName.display`) s'applique au nom du parent comme à tout titre.
- **Pièce adoptée sous la racine :** elle reste hors de la branche, par respect du choix de l'utilisateur. La branche contient alors les autres pièces.
- **Normalisation de 0 $ :** divergence de V4-REF-21, inchangée et hors périmètre.

## 13. Identifiants normatifs

ENV-02 (actualisée) ; RET-41 (nouveau) ; ENV-03, ENV-04, ENV-06, SAU-02 (inchangées, interactions vérifiées par les tests).

## 14. Actualisations documentaires

- **Référentiel fonctionnel :**
  - ENV-02 : justification, branches d'orientation, candidats racine, structure antérieure aux branches, critères, références, statut ;
  - section 21 : RET-41 ;
  - annexe A : ligne « Branches d'orientation ».
- **`docs/INDEX.md` :** compteur `rapport-v4`, entrée « Intégré, non livré (V4-REF-21-C1) », registre §6.6.

## 15. Arbitrages ouverts

Aucun nouveau. Le format des puces de présélection pour les pièces d'une branche d'orientation (§12) pourra être soumis au propriétaire s'il le souhaite, à la réception.

## 16. Verdict

**Objectif satisfait au niveau « intégré, qualification technique ciblée ».** La hiérarchie par orientation et la correction unique des structures existantes sont implémentées, atteignables (validation de l'orientation, démarrage, restauration) et couvertes par des tests ciblés réussis. La suite complète, la compilation, l'installation cumulative (`install -r`) et l'observation sur le Motorola — y compris le rattachement des pièces de l'inventaire réceptionné en cours — sont à faire à la prochaine livraison cumulative. Réception en attente.
