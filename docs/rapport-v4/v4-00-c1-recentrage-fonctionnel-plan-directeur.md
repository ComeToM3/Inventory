# V4-00-C1 — Recentrage fonctionnel et consolidation du plan directeur

**Date :** 5 décembre 2026  
**Nature :** documentaire et conceptuelle — aucune modification applicative  
**Référence courante produite :** `docs/invetory-v4.md`  
**Historique conservé :** `docs/rapport-v4/v4-00-plan-directeur-realisation.md` (conclusions non réécrites)  
**Verdict :** **PLAN DIRECTEUR V4 RECENTRÉ — PRÊT POUR VALIDATION**

---

## 1. Résumé exécutif

V4 est recentré sur une application généraliste : intentions liées au matériel, rappels périodiques par durée et fréquence, retour au contexte dans l’arborescence.

Le Stock spécialisé (dates, lots, conservation, traçabilité) est retiré des exigences. Le Stock V3 reste ; il reçoit au plus un rappel, suspendu à niveau nul et repris sur un nouvel intervalle si la désactivation n’était pas volontaire.

Le blueprint a été reconstruit. Les formulations abandonnées n’y figurent plus comme exigences. V4-00 reste la trace du plan initial.

Aucune implémentation n’est ouverte.

---

## 2. Référentiel consulté

| Source | Usage |
|---|---|
| `.cursor/rules/inventory-engineering.mdc` | Cohérence documentaire, pas de rattrapage historique |
| `docs/Inventory-v3.md` | Contrats V3 à préserver ; pointeurs V4 actualisés |
| `docs/invetory-v4.md` (avant correction) | Orientations à remplacer |
| Rapport V4-00 | Historique |
| `docs/testing.md` | Socle inchangé |
| Documents directeurs permanents | Compatibles ; non modifiés |
| Décisions explicites de ce mandat | Prévaut sur V4-00 |

Pas de nouvel audit V3. Pas de modification des documents permanents.

---

## 3. Orientations devenues incompatibles

Retirées de la référence courante :

- dates d’achat, de préparation, d’échéance, prévues, ou limites de conservation comme champs V4 ;
- estimation de conservation et alertes de date limite comme capacité Stock ;
- lots, acquisitions successives datées, sous-stocks ;
- états obligatoires Accompli et Abandonné, historique spécialisé, statistiques ;
- création d’action avec fréquence imposée (défaut sept jours inclus dans la création) ;
- suppression ou accomplissement automatique des actions lors du retrait d’un bien ;
- cadrage par un projet pilote ou un métier alimentaire ;
- notifications Stock définies par l’approche ou le dépassement d’une date limite ;
- mandat V4-03 « Stock temporel » et la suite de découpage qui en dépendait.

Conservé de V4-00 lorsqu’encore applicable : quatre espaces, cloche non-espace, action liée à du matériel existant, rappel distinct de l’intention, unicité de notification, report sans changer la fréquence, pas de cinquième espace, pas d’outil de productivité, notifications locales sans serveur, sauvegarde des données métier, Windows et sync hors V4.

Les champs historiques V3 (dont une date d’achat déjà portée par un bien) ne sont pas supprimés par cette correction.

---

## 4. Décisions désormais établies

- Généraliste ; aucun pilote ne définit le fonctionnel.
- Pas de dates métier dans les nouveautés V4 ; durées et fréquences seulement. Horodatages internes autorisés, non exposés comme champs métier.
- Actions prolonge l’arbre V3, avec les opérations qui ont un sens dans cet espace.
- Toute action vise un emplacement, un bien ou un bien contenant. Plusieurs actions par élément. Pas d’action orpheline.
- Le chemin dans Actions est reproduit et réutilisé automatiquement. Pas une copie intégrale de Biens. Identité permanente, pas des doublons indépendants.
- Création depuis Actions, depuis Biens, ou après création rapide du contexte manquant.
- Vendre, Donner, Réparer créent tout de suite l’action homonyme, sans rappel ni saisie supplémentaire, sans doublon accidentel.
- Cycle : retirer l’action ; désactiver le rappel ; réactiver manuellement. Pas d’accomplissement obligatoire.
- Retrait ou suppression définitive d’un élément (et d’un contenant qui porte encore des actions) bloqués tant que les actions existent. Pas de destruction automatique des intentions.
- Rappel transversal, y compris sans action. Une responsabilité commune. Un seul rappel par produit Stock.
- Premier rappel après le premier intervalle. Moment privilégié : début de journée. Consultation ou fermeture ≠ fin de l’action. Remplacement plutôt qu’accumulation.
- Stock à zéro : suspension avec conservation de la configuration ; reprise automatique et nouvel intervalle si le rappel était actif. La désactivation volontaire survit au réapprovisionnement.
- Suggestion de durée : assistance facultative, non certitude, non garantie alimentaire. Étude ultérieure.
- Notification Android souhaitée hors premier plan, sans promesses d’heure exacte ni dépendance de la mémoire à la livraison OS.
- Cloche : navigation vers l’arbre et la sous-ligne, pas la fiche systématique.

---

## 5. Organisation de l’espace Actions

Quatrième onglet. Emplacements, biens porteurs présentés comme contenants d’intentions, actions terminales. Un emplacement peut porter des actions directement.

La catégorie technique exacte (nœuds du même schéma, projections, autre table) n’est pas tranchée ici. La représentation fonctionnelle ne crée pas à elle seule un type de données.

---

## 6. Association et représentation

Lien vers l’identité V3 du nœud Biens. Branches Actions créées à la demande, réutilisées si présentes. Renommage et déplacement doivent préserver l’association ; le mécanisme se spécifie en V4-02.

Branches vides après dernière action : ouvert. Pas de purge automatique dans la référence.

---

## 7. Parcours de création

1. Actions, contexte déjà connu : saisie de l’intention seule.
2. Actions, contexte à choisir : sélection d’un élément Biens existant, sans seconde sélection inutile.
3. Biens : action attachée à l’élément courant, chemin matérialisé dans Actions.
4. Contexte absent : création rapide dans Biens, puis association réelle.
5. Objectif : action immédiate homonyme, rappel absent, anti-doublon.

Détail d’interaction lorsque le contexte manque : ouvert, dans ces bornes.

---

## 8. Contrat des rappels

Voir blueprint §7. Principes fermés ; fréquence par défaut, unités, forme du report et recalcul : à écrire dans V4-02 / V4-04 sans rouvrir l’exclusion des échéances.

Réactivation des rappels d’action : manuelle. Récurrence = mémoire, pas tâche qui se recrée après accomplissement.

---

## 9. Évolution limitée du Stock

Aucune évolution de structure. Un rappel. Suspension à quantité nulle, reprise conditionnelle, distinction avec le choix volontaire. Les acquisitions existantes suffisent ; pas de lots.

---

## 10. Assistance contextuelle envisagée

Piste : nom, emplacement, hiérarchie, références externes fiables, sur le principe d’une reconnaissance contextuelle (icônes) sans réutiliser d’office le résolveur actuel. Suggestion modifiable. Pas de catalogue exhaustif dans ce mandat. V4-06, non bloquant, go/no-go après étude. Aucune durée inventée.

---

## 11. Notifications et navigation

Cloche commune. Cible : espace, branches ouvertes, élément, sous-ligne. Contenu exact de la cloche (seulement les rappels pertinents maintenant, sans historique ni calendrier) : proposition non confirmée.

Android : message local hors premier plan, mêmes faits métier que la cloche, limites OS assumées. Étude V4-01. Pas de serveur.

---

## 12. Fondations V3 réutilisables

| Fond | Usage V4 |
|---|---|
| Arbre Option C, gestes, roulettes, fiches, sous-ligne | Actions et accès aux rappels, en retirant ce qui n’a pas de sens |
| Identité des nœuds, renommage, déplacement | Cible des associations |
| Objectifs Vendre / Donner / Réparer | Déclencheurs de création légère |
| Niveaux Stock et acquisition | Condition de suspension du rappel |
| Trois espaces et navigation | Quatrième espace + cloche |
| Sauvegarde format 2 / données 4 | À étendre quand les données métier nouvelles existent |
| `InventoryEngine` | Règles qui relèvent déjà du métier inventaire ; pas le fourre-tout de la planification OS |

Pas de nouvelle dépendance dans ce mandat.

---

## 13. Conséquences architecturales

Responsabilités à séparer : représentation des intentions, association aux identités, créations manuelles et depuis objectifs, rappels communs, suspension conditionnelle, assistance facultative, notifications locales, navigation contextuelle.

Source de vérité identifiable pour chacune. Pas quatre piles de rappel. Pas de duplication des biens. Pas de schéma SQLite dans ce mandat.

---

## 14. Persistance et sauvegarde

Doivent survivre à une sauvegarde complète : actions, liens, configuration et état volontaire ou suspendu des rappels, informations internes nécessaires à reprendre la récurrence.

Peuvent se reconstruire : alarmes et identifiants de notification OS, branches d’affichage si le contrat de V4-02 les définit comme dérivées des identités — à condition que la restauration retrouve le même chemin fonctionnel.

Développement : reconstruction propre possible. Pas de migrations intermédiaires ici. Schéma et format non modifiés par C1.

---

## 15. Nouveau découpage

| ID | Objet | Note par rapport à V4-00 |
|---|---|---|
| V4-01 | Faisabilité notifications Android | Conservé |
| V4-02 | Contrats et modèle | Recadré |
| V4-03 | Espace Actions utilisable | Remplace le Stock temporel |
| V4-04 | Rappels des quatre espaces | Regroupe l’ancien moteur de rappels |
| V4-05 | Cloche et navigation | Conservé dans son rôle |
| V4-06 | Assistance aux durées | Nouveau, non bloquant |
| V4-07 | Sauvegarde effective et réception | Regroupe l’ancienne fin de cycle |

Détail, dépendances et critères : blueprint Partie II.

Chemin : C1 → 01 → 02 → 03 → 04 → 05 → 07, avec 06 en dérivation après 04.

---

## 16. Décisions encore ouvertes

Liste du blueprint §12. Elles ne contredisent pas les décisions fermées. Elles ne bloquent pas la réception de ce document ; elles se traitent dans V4-01, V4-02, V4-04, V4-05 ou V4-06 selon le sujet.

Sort de l’action quand l’objectif change : explicitement non décidé.

---

## 17. Documents modifiés

| Fichier | Action |
|---|---|
| `docs/invetory-v4.md` | Reconstruit comme référence V4-00-C1 |
| `docs/rapport-v4/v4-00-c1-recentrage-fonctionnel-plan-directeur.md` | Créé |
| `docs/rapport-v4/v4-00-plan-directeur-realisation.md` | Bandeau historique uniquement ; corps inchangé |
| `docs/Inventory-v3.md` | Pointeurs §I et arrêt d’annexe vers C1 |

Non modifiés : documents directeurs permanents, `testing.md`, code, schéma, tests, dépendances.

---

## 18. Limites

La faisabilité Android n’est pas démontrée. Le modèle physique des branches Actions n’est pas choisi. L’assistance aux durées n’a ni source ni algorithme. La réception utilisateur de ce texte n’a pas encore eu lieu. V4-00 peut encore être lu par erreur si l’on ignore son bandeau ; la référence à suivre est le blueprint.

---

## 19. Verdict

### **PLAN DIRECTEUR V4 RECENTRÉ — PRÊT POUR VALIDATION**

Le document courant est cohérent avec les décisions de ce mandat. Les exigences abandonnées n’y subsistent pas. Les questions ouvertes sont séparées des règles établies. Le verdict porte sur la référence documentaire, pas sur une faisabilité technique démontrée.

**Arrêt.** Pas de V4-01 tant que ce document n’est pas reçu et que la poursuite n’est pas autorisée.
