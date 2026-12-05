# V3-00 — Plan directeur Inventory V3

**Date :** 25 novembre 2026  
**Nature :** documentaire et analytique  
**Code, schéma, dépendances, configuration, compilation, git :** aucun changement applicatif

---

## 1. Résumé exécutif

Le plan proposé est `docs/Inventory-v3.md`. V3 prolonge V2 sans reconstruction : mêmes trois espaces, même moteur, même SQLite et le même `.invbackup`, avec une saisie plus légère, un objectif Donner, des miniatures, une correction d’affichage des titres si elle est faisable hors ligne, et Windows en plus d’Android.

La plupart des exigences s’appuient sur du code déjà là. Deux sujets structurent la suite : le contrat du titre (ne plus écrire la forme affichée dans `name`) et la faisabilité d’un correcteur local. Le portage Windows dépend d’un canal SAF et de plugins dont le support bureau n’est pas démontré. Aucune de ces incertitudes n’empêche de figer le plan.

**Verdict : PLAN DIRECTEUR V3 PRÊT POUR VALIDATION**

## 2. Documents et composants consultés

Documents : `docs/Inventory-v2.md` ; notes 2.0.0 ; M5.4 ; M5.5 (local) ; M5.3-D ; INTER-02 ; INTER-03-C ; M4.2-A (photo) ; UX-CONV-02 (repère ergonomique) ; `.cursor/rules/inventory-engineering.mdc`.

Code, lecture ciblée : `inventory_models.dart` (`ItemObjective`, retraits, valorisation) ; `inventory_name.dart` ; `inventory_engine.dart` (`createNode`, recherche, `withdrawItem`) ; `inventory_database.dart` (schéma 15, colonne `objective` sans CHECK de valeur) ; `inventory_tree_screen.dart` ; `main_navigation_screen.dart` ; `inventory_creation_screen.dart` ; `inventory_inline_sheet.dart` ; `inventory_icon_resolver.dart` ; `goods_photo_store.dart` ; `goods_document_store.dart` ; `android_document_store.dart` ; `MainActivity.kt` (SAF) ; paquet `backup_*` ; `pubspec.yaml` / `pubspec.lock`.

Pas d’audit général de V2.

## 3. Correspondance avec les exigences validées

| Exigence | Lecture |
|---|---|
| F01 Création rapide | Extension. `createNode` a déjà le nom, le parent contextuel et les défauts. Il manque l’entrée courte. L’enchaînement multiple reste une piste. |
| F02 Formulaire complet | Déjà présent. Même entité, pas de drapeau « rapide ». |
| F03 Actions rapides | Capacité d’interaction nouvelle sur objectif et retrait existants. Le swipe d’espace et l’appui long occupent déjà le geste. |
| F04 Donner | Extension de `ItemObjective`. Distinct du retrait `donation`. Pas de migration SQL nécessaire pour la seule valeur. |
| F05 Miniatures | Présentation nouvelle du `photoRelPath` déjà stocké. L’arbre montre aujourd’hui une icône 22, pas la photo. Pas de fichier vignette. |
| F06 Photos | Adaptation de `GoodsPhotoStore` (1280 / qualité 80, un WebP). Documents déjà séparés. Palier non choisi. |
| F07 Correction | Capacité nouvelle. Faisabilité obligatoire. Rien n’est choisi. |
| F08 Titre original | Hypothèse. Le code actuel réécrit une capitale dans `name` via `normalizeForStorage`. Point de départ recommandé : garder le saisi dans `name`, calculer l’affichage. Deux colonnes seulement si l’étude le prouve. |
| F09 Windows | Même application. SAF, `image_picker`, `flutter_image_compress`, `open_filex` à qualifier. `windows_file_picker` est déjà une dépendance transitive, non testée. |
| F10 Sauvegardes | Format 2 / données 3 déjà à chemins relatifs. Évolution de format seulement si une clé JSON nouvelle apparaît (le codec refuse les clés inconnues). |
| Valorisation, usage individuel | Clarifications. Déjà le comportement livré. Aucun développement. |
| Exclusions | Inscrites. Aucune structure préparatoire. |

## 4. Principales conclusions techniques

- Création rapide, Donner, miniatures et actions rapides ne justifient pas un nouveau modèle.
- Le codec de sauvegarde est fermé sur les clés du schéma de données 3. Un second titre persisté force un schéma de données 4 et une migration. L’hypothèse « affichage calculé » évite les deux.
- `objective` n’a pas de CHECK SQL. `donate` reste dans le champ actuel. Une telle sauvegarde n’a pas à être relue par le binaire 2.0.0. V3 doit relire les valeurs V2.
- Les chemins média sont relatifs et refusent l’absolu. Le transfert Android/Windows est d’abord un problème de sélecteur de fichier (SAF), pas de format.
- Le plan V2 annonçait des miniatures régénérables et une déduplication SHA. Le code livré n’a ni l’un ni l’autre. Le plan V3 suit le code.
- Aucun garde `Platform` dans `lib/`. Le métier est déjà partageable ; les bords fichiers, photos et gestes ne le sont pas encore prouvés.

## 5. Complexités significatives

- **Élevée :** correction linguistique locale ; portage Windows (plugins et SAF).
- **Modérée :** création rapide dans l’arbre, gestes coexistants, décodage des photos sans agrandir les lignes, choix du palier photo, contrat de nom.
- **Faible :** formulaire complet (déjà là), objectif Donner.

F07 peut être écarté sans arrêter F01–F06 ni F09–F10. Ce n’est pas un motif pour découper davantage les phases.

## 6. Contradictions

- `InventoryName.normalizeForStorage` écrit une forme d’affichage dans l’unique titre. Cela contredit V3-F08 si on l’étend. À corriger dans les fondations, pas dans ce mandat.
- Plan V2 §7.1 (miniatures, SHA-256) contre M4.2-A et `GoodsPhotoStore` (un fichier, pas de vignette, pas de dédup). Le code prévaut.
- Plan V2 §16 exclut Windows. V3 l’inclut explicitement. Ce n’est pas un conflit interne à V3.
- Les réserves M5.3-D / M5.4 / M5.5 sur la sauvegarde réellement démontrée restent ouvertes. Le plan ne les convertit pas en validation.

Aucune contradiction entre exigences validées n’oblige un arbitrage avant d’accepter le plan.

## 7. Décisions indispensables restant ouvertes

Pour **accepter le plan** : aucune.

Avant implémentation seulement :

- Go ou no-go du correcteur local (critères dans le plan, section 12.A).
- Hypothèse A ou B sur le titre, à l’issue de cette étude. A est le point de départ.
- Liste d’adaptations Windows avant de créer le runner.

Modalités de geste, enchaînement des créations, palier photo : améliorations de conception, pas des blocages de fondation.

## 8. Études de faisabilité recommandées

Un seul mandat V3-01 :

- A — correcteur local (langues, licence, mémoire, seuils, titre original).
- B — plugins et SAF sous Windows, Drift, répertoires privés.
- C — relecture croisée du `.invbackup` actuel, sans nouveau mécanisme.
- D — protocole court 128 / 256 / 320 contre l’actuel 1280, hors documents.

## 9. Feuille de route proposée

V3-00 plan → V3-01 études → V3-02 contrats de données (nom, photos, lecture des sauvegardes V2, migration seulement si exigée) → V3-03 création rapide, formulaire complet, Donner, correction si retenue, puis actions et miniatures → V3-04 Windows et transfert → V3-05 inventaire personnel → V3-06 retours réels → V3-07 livraison.

L’usage personnel peut précéder Windows. Il attend le contrat de nom, le palier photo des nouvelles images, et de préférence la création rapide.

## 10. Fichiers créés

- `docs/Inventory-v3.md`
- `docs/rapport-v3/v3-00-plan-directeur.md`

Aucun document historique V2 modifié.

## 11. Absence de modification applicative

Aucun fichier sous `lib/`, `test/`, `android/`, `pubspec.yaml`, schéma, migration, règle Cursor ou configuration de build n’a été modifié. Aucune compilation, installation, branche, commit, tag ou push.

## 12. Verdict

**PLAN DIRECTEUR V3 PRÊT POUR VALIDATION**

En attente de validation explicite. V3-01 n’est pas commencé.
