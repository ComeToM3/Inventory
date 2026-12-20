# V4-REF-19-C1 — Constitution hiérarchique initiale de l'environnement

**Mandat :** « Inventory V4.1 — Constitution hiérarchique initiale de l'environnement » (identifiant attribué : V4-REF-19-C1, consolidation de V4-REF-19).
**Cycle :** Inventory 4.1 — consolidation. **Version installée :** `14214` (pubspec `2.0.0+6196` inchangé ; schéma 25 et format de sauvegarde inchangés). **Aucun commit ni push.**

## 1. Besoin et finalité

V4-REF-19 constituait dans Stock des **listes plates** d'emplacements (Réfrigérateur, Garde-manger… sous la racine), sur demande explicite dans Paramètres (« Préparer les emplacements de base »), et établissait dans Biens le seul lieu racine utilisé. Le mandat demande :

1. une constitution **automatique** à toute validation de l'orientation (première utilisation ou Paramètres), sans commande supplémentaire, toujours sans doublon ni recréation ;
2. des référentiels **hiérarchiques** distinguant **emplacements** et **biens contenants**, pour quatre environnements ;
3. une continuité **progressive et hiérarchique** vers Biens (la branche réellement utilisée, nature conservée, contenant valorisable ensuite, aucun transfert de produit) ;
4. une assistance prédictive adaptée aux hiérarchies et aux contenants, présélectionnant directement dans le champ Position existant ;
5. la compatibilité avec les structures de V4-REF-19, sans réorganisation automatique ni conversion de nature.

## 2. État antérieur (V4-REF-19, 14213)

- `EnvironmentCatalog` : lieux plats (tous emplacements), trois familles (`personal`, `professional`, `organization` = « Entreprise et organisation »).
- `constituteStockStructure` : résolution parmi les enfants de la racine Stock seulement.
- Continuité : premier lieu de base lié rencontré en remontant, établi comme emplacement sous la racine Biens ; déclenchée par tout nœud non emplacement.
- Paramètres : cases appliquées immédiatement, commande « Préparer les emplacements de base ».
- Assistance : listes d'identifiants de lieux ; propositions libellées par nom (chemin seulement pour les homonymes).

## 3. Références applicables

ENV-01 à ENV-04 (référentiel fonctionnel), DON-06 (fiche non consultée), LIN-02 (unicité des noms de biens), BIE-02 (valorisation), BIE-08 (pas de bien simple sous la racine Biens), FIC-02, ACH-03, SAU-02, PAR-01 ; RET-26, RET-28 à RET-30 ; OUV-01 (non tranché, non sollicité). Rapport V4-REF-19 §13 (préparation multi-environnements) : la règle pure `EnvironmentConstitution` y est réutilisée et étendue, sans profil ni séparation de données.

## 4. Décisions et justifications

| Sujet | Décision | Justification |
|---|---|---|
| Environnements | `UsageContext` : `personal` « Maison ou appartement », `professional` « Travail autonome », **`business` « Entreprise » (nouveau)**, `organization` « Organisation » | Demande du mandat. Valeurs stockées stables. |
| Ancienne valeur `organization` | Lue comme **Organisation**, sans conversion | Aucune transformation silencieuse de préférences ; l'utilisateur coche Entreprise s'il le souhaite. Limite signalée (§12). |
| Référentiels | Catalogue unique, chaque lieu a `type` (emplacement / bien contenant), `parent` (lieu du catalogue) et `sharedKind` (genre partagé) | Un seul catalogue sert constitution, reconnaissance et assistance (pas de second référentiel). |
| Sobriété | 9 lieux (maison), 6 (travail autonome), 7 (entreprise), 6 (organisation), chacun mêlant emplacements et contenants | « Ne pas transformer tous les éléments en emplacements » ; structures minimales. |
| Noms de contenants | Distincts dans tout le catalogue (« Armoire de bureau », « Armoire à fournitures », « Armoire de secrétariat », « Armoire de rangement ») | Unicité des noms de biens (LIN-02) : deux contenants homonymes ne pourraient coexister dans Biens. |
| Identifiants | Réutilisés quand le lieu garde son sens (`fridge`, `pantry`, `bathroom`, `laundry`, `office`, `workshop`, `vehicle`, `stockroom`, `warehouse`, `reception`, `shipping`, `maintenance`, `kitchen`, `bedroom`, `living`, `administration`) | Les liens de V4-REF-19 restent valides : ni doublon ni recréation après mise à jour. |
| Déclencheur de continuité | Rangement d'un **produit** (nœud `item`) — création, acquisition, déplacement d'un sous-arbre qui en contient | Le mandat parle de « ranger effectivement un produit » ; les contenants de base sont de la structure : sans cette restriction, la Cuisine apparaissait « utilisée » dès sa constitution (constaté en test). |
| Nature dans Biens | Celle du **nœud Stock réel**, pas celle du catalogue | « Préserver la nature » ; un Réfrigérateur plat de V4-REF-19 (emplacement) reste un emplacement dans Biens : aucune conversion arbitraire. |
| Identité d'un contenant dans Biens | Par son nom, partout dans Biens (bien unique non lié) | LIN-02 : le nom identifie un bien ; un « Frigo » déjà inventorié au garage est reconnu, non dupliqué ni déplacé. |
| Paramètres | Sélection locale + bouton **Valider** (enregistre et constitue, message de résultat) ; toujours actif, répétable | Même grammaire que l'invite initiale ; « Préparer » devient inutile (RET-32). |

## 5. Référentiels hiérarchiques

| Environnement | Emplacements (› biens contenants) |
|---|---|
| Maison ou appartement | **Cuisine** › Réfrigérateur, Garde-manger ; **Chambre** › Bureau, Commode ; **Salon** ; **Salle de bain** ; **Buanderie** |
| Travail autonome | **Bureau** › Armoire de bureau ; **Atelier** › Armoire à outils ; *Véhicule* (bien contenant racine) ; **Réserve** |
| Entreprise | **Accueil** ; **Administration** › Armoire à fournitures ; **Entrepôt** › Rayonnage ; **Expédition** ; **Salle de pause** |
| Organisation | **Secrétariat** › Armoire de secrétariat ; **Salle de réunion** ; **Local de rangement** › Armoire de rangement ; **Local d'entretien** |

Lieux seulement reconnus (jamais créés) : Garage, Espace de travail, Production. Synonymes : Frigo, Frigidaire, Cellier, Salle de bains, Salle d'eau, Séjour, Réception, Maintenance, Remise, Cafétéria, Servante…

## 6. Mécanismes réalisés

**Réutilisés sans changement :** `EnvironmentLinks` (`environment.links`), `EnvironmentPreferences` (`environment.contexts`), `InventoryParentField` (présélection, choix explicite, nom vidé), `InventoryIconResolver.resolveKey`, `TitleLinguistics` (clé de nom), `showFirstUseOrientation` et le rafraîchissement Stock de `MainNavigationScreen`, `_requireValidParent`, `_findGoodsNameConflict`, `setValuation`.

**Adaptés :**

- `EnvironmentCatalog` (`lib/core/environment/environment_catalog.dart`) : `CataloguePlace.type`, `.parent`, `.sharedKind` / `.kind` ; `stockBaseFor` parents d'abord ; `designatedBy(name, {type})` départage les homonymes du catalogue par nature (« Bureau » emplacement = `office`, contenant = `desk`).
- `EnvironmentConstitution.resolve` : `candidates` génériques (enfants du parent, ou biens de Biens pour un contenant) ; nœuds déjà liés à un autre lieu exclus.
- `InventoryEngine` :
  - `constituteStockStructure` : parcours parents d'abord ; candidats = enfants du nœud du lieu parent (racine, ou nœud lié où qu'il ait été déplacé) ; sous-lieux d'un parent supprimé, ambigu ou non contenant ignorés.
  - `_insertBaseNode` (remplace `_insertMaterializedLocation`) : nature du lieu ou imposée ; contenant Biens quantité 1 sans valorisation ; contenant Stock sans quantité ; « fiche non consultée ».
  - `_establishGoodsContinuity` : branche Stock du haut vers le bas ; `_goodsContextOf` (nœud Biens du plus proche ancêtre de base ; ancêtre supprimé → plus haut ; ancêtre en attente → arrêt) ; `_goodsNodeFor` (adoption / création / attente, jamais d'exception vers l'opération de l'utilisateur).
  - `pendingGoodsContinuity` : mêmes règles (ambiguïté ou nom de bien déjà pris), places seulement bloquées derrière une autre non répétées.
  - `_holdsProduct` (remplace `_holdsContent`) ; `createNode` ne déclenche la continuité que pour un produit Stock.
- `EnvironmentAffinity` : listes de **genres** (`supplies`, `desk`, `dresser`, `tools`, `shelving`, `storage`, `breakroom`, `secretariat`…), `_clothing` pour les vêtements ; reconnaissance des nœuds réels par lien puis nom selon leur nature ; **départage hiérarchique** : entre nœuds du meilleur genre, ceux dont un ancêtre a un genre adapté passent devant.
- `InventoryParentField._chipLabels` : propositions libellées « Parent › Nom » ; chemin complet si encore homonymes.
- `_OrientationSettingsSection` : sélection locale + **Valider** ; commande et textes « Préparer » retirés.
- `AppStrings` : libellés des quatre environnements, aide d'orientation, `orientationValidated`, message d'attente élargi.

**Créé :** aucun écran, geste, dialogue ni état nouveau ; aucun nouveau moteur.

## 7. Règles, conditions et exceptions

- Constitution : uniquement à la validation (invite ou Paramètres) avec au moins un environnement ; jamais dans Biens, À acheter ni Actions.
- Lieu lié : jamais recréé (même renommé, déplacé, supprimé) ; ses sous-lieux ne sont pas recréés s'il est supprimé.
- Adoption : nœud non lié, même parent, nom ou synonyme ; nature conservée. Plusieurs : signalé (« non créé, car présent plusieurs fois »).
- Continuité : produit rangé → branche de base établie dans Biens ; sous-emplacements personnels non répliqués ; produits jamais transférés ; échec impossible de l'opération de l'utilisateur pour cause de continuité (attente signalée dans Paramètres).
- Assistance : sans parent contextuel ; jamais d'espace choisi ; choix explicite définitif ; abstention si ambigu ou inconnu.

## 8. Interdépendances

Continuité appelée depuis `createNode` (produit Stock), `acquireNeed` (Stock, nouveau produit) et `_writeMove` (Stock, sous-arbre contenant un produit) — mêmes points d'entrée qu'en V4-REF-19. La continuité respecte BIE-08 (seuls emplacements et contenants à la racine Biens) et LIN-02 (vérification préalable du nom, aucune exception levée). L'assistance s'appuie sur `placeOfLinkedNodes` (Stock et Biens) déjà chargé par `InventoryTreeController.loadPlaceOfLinkedNodes`.

## 9. Acquis

- **Préservés :** quatre espaces et leurs règles ; identité des lieux (RET-26) ; absence de lieux virtuels (RET-28) ; présélection directe révocable (RET-30) ; invite de première utilisation unique ; acquisition vers Stock/Biens ; fiche non consultée ; sauvegarde/restauration sans changement de format ; clé retirée `environment.stock_suggestions` ignorée.
- **Enrichis :** constitution (hiérarchie, natures, quatre environnements) ; continuité (hiérarchique) ; assistance (genres, contexte, libellés).
- **Remplacés :** structure plate et trois familles (**RET-31**) ; commande « Préparer » et cases immédiates (**RET-32**) ; continuité du seul lieu racine déclenchée par tout contenu (**RET-33**).
- **Retirés :** chaînes `stockStructureAction`, `stockStructureHelp`.

## 10. Compatibilité avec les structures de V4-REF-19

Un inventaire constitué en V4-REF-19 (liens `fridge`, `pantry`, `bathroom`, `laundry`, `office`… vers des emplacements racine) :

- Validation après mise à jour : les lieux liés sont **conservés** à leur place et dans leur nature (aucun déplacement de « Réfrigérateur » dans « Cuisine », aucune conversion en contenant) ; seuls les lieux manquants sont ajoutés (Cuisine et Garde-manger s'il manquait, Chambre, Commode…). Le Réfrigérateur plat reste le Réfrigérateur de l'utilisateur ; il peut le déplacer dans la Cuisine, le lien suit.
- **Cas résiduel documenté :** l'emplacement racine « Bureau » de V4-REF-19 (lien `office`) reste la pièce de travail ; le référentiel maison ajoute un bien contenant « Bureau » dans la Chambre. Ce sont deux lieux distincts de branches distinctes (homonymes admis, OUV-01 non sollicité) ; aucun n'est fusionné ni converti automatiquement.
- Continuité d'un lieu plat : établi dans Biens avec sa nature d'emplacement.
- Préférence `organization` : lue comme Organisation (§4).

Testé : `structure plate de REF-19 : liens conservés, rien réorganisé ni converti` ; `structure plate de REF-19 : nature du nœud Stock conservée`.

## 11. Vérifications et niveau de preuve

| Critère du mandat | Preuve | Niveau |
|---|---|---|
| Constitution automatique après validation (première utilisation) | `environment_assistance_test` « première utilisation : la structure est constituée » (Cuisine › Réfrigérateur, Garde-manger…) | Qualification technique (widget) |
| Constitution automatique à la validation dans Paramètres ; cocher sans valider ne crée rien ; répétition sans doublon ; décocher ne retire rien | « Paramètres : cocher ne crée rien ; Valider… », « décocher puis Valider ne retire rien » | Qualification technique (widget) |
| Hiérarchie de chaque référentiel ; emplacements / contenants | `environment_stock_structure_test` (maison, travail autonome, entreprise, organisation) ; `environment_catalog_test` (parents d'abord, natures, ni tout emplacements ni tout contenants) | Qualification technique |
| Contextes multiples | « contextes multiples : union, chaque lieu une fois » (28 éléments) | Qualification technique |
| Personnalisation, absence de doublons | adoption au même parent, homonyme d'une autre branche, homonymes signalés, renommé/déplacé/supprimé jamais recréé (descendants compris), environnement ajouté ensuite | Qualification technique |
| Continuité hiérarchique progressive | Lait → Biens Cuisine › Réfrigérateur (contenant, quantité 1, non valorisé, vide) ; pièce seule ; branche voisine ; sous-emplacement personnel ; adoption pièce et bien existants ; attentes (homonymes) ; suppression jamais recréée ; rattachement plus haut ; déplacement ; acquisition ; hors base sans effet | Qualification technique |
| Valorisation ultérieure du contenant | « bien contenant valorisable ensuite » (`setValuation` 899,00 $) | Qualification technique |
| Présélection | Café → Cuisine › Garde-manger ; Lait → Cuisine › Réfrigérateur ; Shampooing → Salle de bain ; Papier imprimante → Chambre › Bureau (widget) et Armoire de bureau (travail) ; départage par contexte (frigo de la cuisine vs garage) ; choix explicite et parent contextuel prioritaires | Qualification technique (unitaire + widget) |
| Sauvegarde et restauration | hiérarchie, natures, liens Stock et Biens restaurés, revalidation sans effet (`environment_stock_structure_test`, `environment_preferences_test`) | Qualification technique |
| Non-régression cumulative | `flutter analyze lib test` : aucune erreur (1 avertissement préexistant hors périmètre, `backup_payload.dart`) ; suite complète **436 réussis / 4 ignorés / 0 échec** (418 avant) | Qualification technique |
| Installation | `flutter build apk --debug --build-number=14214` ; `adb -s … install -r` ; `versionCode=14214`, `firstInstallTime` 2026-11-25 inchangé, SHA-256 APK = base.apk (`8a6b1f68…ff32`) ; `ensure` + `focus` (premier plan confirmé) ; arborescence Biens de l'utilisateur affichée, aucune exception au journal | Installation réalisée ; démarrage observé |

**Non vérifié :** constitution, continuité et présélection sur l'appareil — non exercées sur l'inventaire de l'appareil (données utilisateur, aucune autorisation de les modifier). Réception utilisateur en attente.

## 12. Divergences, limites

- Valeur `organization` antérieure : sens restreint à « Organisation » (pas de conversion vers Entreprise).
- Homonymes du catalogue « Bureau » (pièce de travail / meuble) : départagés par nature ; un utilisateur à la fois « maison » et « travail autonome » a deux « Bureau » dans des branches distinctes — voulu.
- Un bien simple existant portant le nom d'un contenant de base (ex. « Frigo » au garage) est adopté comme représentant dans Biens : il ne peut rien contenir ; les éventuels sous-lieux de base resteraient alors en attente (aucun dans les référentiels actuels).
- La continuité retente à chaque rangement ; l'attente n'est visible que dans Paramètres.
- `flutter analyze` sur tout le dépôt signale des erreurs dans des artefacts hors périmètre (`build/ref11`, `integration_test/dev17…`, `tool/eval_title_orthography.dart`), préexistantes.

## 13. Identifiants normatifs concernés

ENV-01, ENV-02, ENV-03, ENV-04 (actualisés) ; DON-06, PAR-01 (actualisés) ; RET-31, RET-32, RET-33 (créés) ; annexe A (lignes ENV) ; LIN-02, BIE-02, BIE-08 (interactions, inchangés).

## 14. Actualisations documentaires

- Référentiel fonctionnel : ENV-01 à ENV-04 réécrits sur leurs identifiants ; DON-06, PAR-01 ; section 21 (RET-31 à 33) ; annexe A (14214).
- `docs/INDEX.md` §6 : entrée « Livré (V4-REF-19-C1) ».
- Rapport V4-REF-19 non réécrit (historique) ; son §13 (multi-environnements) reste valable, la règle pure ayant seulement gagné des candidats génériques.

## 15. Arbitrages ouverts

Aucun sollicité. OUV-01 (unicité des noms d'emplacements) reste ouvert ; la constitution n'en dépend pas.

## 16. Verdict

**Objectif satisfait au niveau de la qualification technique, installé ; qualification fonctionnelle sur appareil et réception utilisateur en attente.** Fichiers touchés : `environment_catalog.dart`, `environment_constitution.dart`, `environment_affinity.dart`, `inventory_engine.dart`, `inventory_parent_field.dart`, `settings_screen.dart`, `usage_context_selector.dart`, `app_strings.dart` ; tests `environment_stock_structure_test`, `environment_catalog_test`, `environment_constitution_test`, `environment_assistance_test`, `environment_preferences_test` ; documents ci-dessus. Travaux parallèles non touchés ; aucun commit.
