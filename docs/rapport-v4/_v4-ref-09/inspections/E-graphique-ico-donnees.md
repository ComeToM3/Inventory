# Qualification par inspection de code — Graphique, Icônes/Linguistique, Intégrité

**Méthode :** inspection de code en lecture seule (aucune modification du dépôt, aucune compilation, aucun test exécuté, aucune observation appareil).  
**Référence normative :** `docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md` (V4-REF-06 / C1 / C2).  
**Portée des conclusions :** vérifications limitées à l’inspection statique des chaînes d’exécution ; tout rendu visuel effectif, mesure chromatique sur écran ou comportement OEM reste **Non qualifié (observation appareil requise)**.

## Versions techniques relevées

| Constante | Valeur | Source |
|---|---:|---|
| `schemaVersion` (Drift SQLite) | **25** | `lib/core/database/inventory_database.dart:585` |
| `backupFormatVersion` | **2** | `lib/core/backup/backup_contract.dart:13` |
| `backupMinFormatVersion` | **1** | `lib/core/backup/backup_contract.dart:14` |
| `backupDataSchemaVersion` | **10** | `lib/core/backup/backup_contract.dart:28` (`backupMinDataSchemaVersion = 1` l.29) |

---

## 1. Domaine Graphique

### CHR-01 — Bibliothèque des 21 harmonies

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| CHR-01.1 (Registre 21 harmonies, 4 familles, 15 claires / 6 sombres) | 21 harmonies fixes dans 4 familles (Musicales 4, Matières 7, Nocturnes 5, Élégance 5 dont Velours sombre), défaut Minéral. | Exactement 21 valeurs dans `ChromaticHarmonyId` et 21 entrées dans `ChromaticHarmonies.all` ; 4 familles (`musicales`, `matieres`, `nocturnes`, `elegance`) ; 15 `light`, 6 `dark` (Nocturne, Éclipse, Midnight Jazz, Forêt nocturne, Ambre, Velours) ; `AppearanceDefaults.harmony = mineral`. | `lib/app/appearance/chromatic_harmony.dart:26-61, 149-641, 646` ; `lib/app/appearance/harmony_chrome.dart:133-555` ; appelant `AppearancePreferences` (`lib/app/appearance/appearance_preferences.dart:29-31`) | Acquis conforme (code) | Rendu perceptuel et réception esthétique non qualifiés (observation appareil requise). |
| CHR-01.2 (Persistance et clés legacy) | Clé `appearance.harmony` persistée en Drift `app_preferences` (repli Minéral si inconnue), clés `presence`/`surface_clarity` ignorées au rendu. | `AppearancePreferences.load` lit `appearance.harmony`, parse avec repli `mineral`, ignore `keyPresence`/`keyClarity` ; `ResolvedAppearanceColors.resolve` ignore les paramètres `@Deprecated` `presence`/`surfaceClarity`. | `lib/app/appearance/appearance_preferences.dart:25-63` ; `lib/app/appearance/chromatic_harmony.dart:67-71, 743-763` | Acquis conforme (code) | Exécution runtime non testée. |
| CHR-01.3 (Contrastes) | Palettes prescrites conservées avec réserves WCAG documentées (`inventory`/`master` < 4,5 sur Jazz/Funk/Swing ; `dominant`/`selectionAccent` < 4,5 sur 4 harmonies Élégance). | Valeurs hexadécimales de `ChromaticHarmonies` et `HarmonyChromePalettes` alignées sur les tables A/B/C1/C2 du référentiel ; aucun recalcul dynamique altérant les palettes. | `lib/app/appearance/chromatic_harmony.dart:150-589` ; `lib/app/appearance/harmony_chrome.dart:134-531` | Acquis conforme (code) | Contraste réel sur dalle OLED/LCD non qualifié (observation appareil requise). |

### CHR-02 & ARB-15 — Composition territoriale et hiérarchique

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| CHR-02.1 / ARB-15.1 (5 passes de peinture) | Peindre dans l’ordre : fond maître plein cadre → territoires (`nestLevel > 0`, rayon 12, fusion sup. 11 %) dans un unique `saveLayer` à 60 % → lumière horizontale 51→79 % → contenu fonctionnel. | `_RenderChromaticWorkSurface.paint` exécute exactement les 5 passes dans cet ordre ; `AppearanceDefaults` fixe `matterDensity = 0.60`, `lightTransitionStart = 0.51`, `lightTransitionFull = 0.79`, `topFusionHeight = 0.11`, `surfaceCornerRadius = 12.0`, `surfaceInsetPerNest = 4.0`. | `lib/app/appearance/tree_zone_surface.dart:287-345, 611-643` ; `lib/app/appearance/chromatic_harmony.dart:648-664` | Acquis conforme (code) | Rendu effectif (absence de bande, lissage dégradé) non qualifié (observation appareil requise). |
| CHR-02.2 / ARB-15.2 (Géométrie, scroll et continuité 4 espaces) | Bord gauche aligné sur `leftForDepth`, peek 4 dp droit/bas, synchronisation au scroll, utilisé dans les 4 espaces avec `nestBoost` pour les paths Actions. | `TreeZoneGeometry.leftForDepth` et `edgePeek = 4.0` ; `_ScrollCompositionRepaint` invalide le viewport au scroll ; `ChromaticMasterFill` + `TreeZoneSurfaceBody` utilisés dans `InventoryTreeScreen` (Biens, Stock, À acheter) et `ActionsTreeScreen` (avec `TreeZoneLayout.computeEntries` supportant `nestBoost`). | `lib/app/appearance/tree_zone_surface.dart:31-133, 186-202` ; appelants `lib/app/inventory_tree_screen.dart:1492, 1790, 1845` et `lib/app/actions/actions_tree_screen.dart:593, 820, 855` | Acquis conforme (code) | Continuité visuelle 21 × 4 espaces non qualifiée (observation appareil requise). |

### CHR-03 — AppBar = Navigation = dominante

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| CHR-03.1 (Cadre unifié par la dominante) | AppBar, barre de navigation inférieure et barre système utilisent `dominant` (`surfaceTintColor` transparent, élévation 0), libellés/icônes non sélectionnés `onDominant`, indicateur `selectionAccent`, status bar `dominantDeep`. | `AppTheme.forHarmony` configure `appBarTheme`, `navigationBarTheme` (C2 : fond `dominant`, indicateur `selectionAccent`, icône sélectionnée `dominant`, non sélectionnée et libellés `onDominant`), `SystemUiOverlayStyle` (`statusBarColor: dominantDeep`, `systemNavigationBarColor: dominant`), `scaffoldBackgroundColor: neutralSurface`, FAB/cartes/dialogues/feuilles/chips/inputs. | `lib/app/app_theme.dart:77-307` ; appelant `InventoryApp.build` (`lib/app/inventory_app.dart:154-160`) via `ListenableBuilder` sur `_appearance` ; `MainNavigationScreen` (`lib/app/main_navigation_screen.dart:892, 1027`) | Acquis conforme (code) | Mesure Δ RGB 0 sur appareil non qualifiée (observation appareil requise). |

### CHR-04 — Rôles titres / icônes / surfaces

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| CHR-04.1 (Détermination des 6 rôles et 4 surfaces) | Rôle déterminé par la nature (`action`, `goods`, `containingGoods`, `inventory`, `materialContext` si enfant direct bien/contenant, sinon `intermediateLocation`), jamais par la profondeur. | `chromaticRoleFor` et `surfaceZoneForRole` implémentent exactement cette table ; `goods` et `action` renvoient `null` pour la surface. | `lib/app/appearance/chromatic_harmony.dart:682-717` | Acquis conforme (code) | — |
| CHR-04.2 (Couleur icône = couleur titre) | Le glyphe d’un nœud partage la même couleur de rôle que son titre. | `InventoryNodeLeading` résout `tint = color ?? inventoryTitleColorForNode(node, appearance: ...)` et le transmet à `InventoryGlyph.forNode`. | `lib/app/inventory_node_leading.dart:35-49` ; appelants `lib/app/inventory_tree_screen.dart:2326`, `lib/app/actions/actions_tree_screen.dart:1072, 1231` | Acquis conforme (code) | Rendu visuel non qualifié (observation appareil requise). |

### CHR-05 & DEM-01 — Continuité de démarrage (cold start chromatique)

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| CHR-05.1 / DEM-01.1 (Miroir SharedPreferences + resync) | `HarmonyLaunchCache` miroite `appearance.harmony` et `appearance.harmony_dominant` sans remplacer Drift, lu avant `runApp`, resynchronisé après `load()`, `setHarmony()` et restauration. | `main()` lit `HarmonyLaunchCache.loadHarmonyId()` avant `runApp` ; `AppearancePreferences` appelle `HarmonyLaunchCache.sync` dans `load()` et `setHarmony()` ; `_onInventoryRestored` appelle `_appearance.load()`. | `lib/main.dart:10-16` ; `lib/app/appearance/harmony_launch_cache.dart:12-28` ; `lib/app/appearance/appearance_preferences.dart:53, 62` ; `lib/app/inventory_app.dart:120-126, 164-172` | Acquis conforme (code) | — |
| CHR-05.2 / DEM-01.2 (Splash et thèmes natifs Android) | 21 thèmes `LaunchTheme.<id>` + drawables + `MainActivity.onCreate` (`setTheme` → `installSplashScreen` → peinture fenêtre/barres → `super.onCreate`), `LaunchTheme` sans cycle parent, thèmes `night` alignés, repli Minéral `#293E52`. | `HarmonyLaunchCache.kt` mappe les 21 ids vers `R.style.LaunchTheme_*` (repli `DEFAULT_DOMINANT = 0xFF293E52`) ; `MainActivity.onCreate` exécute l’ordre exact ; `values/styles.xml`, `values-v31/styles.xml`, `values-night/styles.xml` définissent `LaunchTheme` en inline Minéral sans cycle ; `values/colors.xml` définit les 21 couleurs `splash_*` et `ic_launcher_background = #293E52`. | `android/app/src/main/kotlin/io/github/cometom3/inventory/MainActivity.kt:61-95` ; `HarmonyLaunchCache.kt:14-71` ; `android/app/src/main/res/values/styles.xml:3-100`, `values-v31/styles.xml:3-100`, `values-night/styles.xml:3-50`, `values/colors.xml:3-27` | Acquis conforme (code) | Comportement OEM splash Android 12+ (best-effort) non qualifié (observation appareil requise). |

### DEM-02, PAR-01, SAU-03 — Package Android, Paramètres, Préférences d’apparence

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| DEM-02 (Package & allowBackup) | Package `io.github.cometom3.inventory` et `android:allowBackup="false"`. | `applicationId = "io.github.cometom3.inventory"` et `namespace = "io.github.cometom3.inventory"` dans `build.gradle.kts` ; `android:allowBackup="false"` dans `AndroidManifest.xml`. | `android/app/build.gradle.kts:17, 28` ; `android/app/src/main/AndroidManifest.xml:25` | Acquis conforme (code) | — |
| PAR-01 (Écran Paramètres) | Sections accessibles : Apparence (21 harmonies), Rappels (capacités / essai), Sauvegarde / Restauration. | `SettingsScreen` expose les 3 sections (`_RemindersPresentationSection`, export/restore avec dialogues de confirmation, sélecteur d’harmonies groupé par `ChromaticHarmonyFamily`), ouvert depuis `MainNavigationScreen`. | `lib/app/settings_screen.dart:20-645` ; appelant `lib/app/main_navigation_screen.dart:506` | Acquis conforme (code) | Accessibilité tactile et rendu non qualifiés (observation appareil requise). |
| SAU-03 (Préférences d’apparence) | Harmonie persistée en Drift `app_preferences` et miroitée en `SharedPreferences`. | `_persist(keyHarmony, value.storageValue)` écrit en `appPreferences` puis `HarmonyLaunchCache.sync(value)`. | `lib/app/appearance/appearance_preferences.dart:56-76` | Acquis conforme (code) | Persistance après restart non testée en exécution. |

---

## 2. Domaine Icônes et Linguistique

### ICO-01, ICO-02, ICO-03, MED-01 — Catalogue, résolveur et lexique

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| ICO-01.1 / MED-01 (Priorités de résolution & abstention) | Ordre : `icon_key` manuel > expressions multi-mots > jetons mono-mot > bonus `preferredType` > générique ; abstention sur `ou`/`or` ou score faible ; lecture du texte stocké sans Hunspell. | `InventoryIconResolver.resolveKey` vérifie d’abord `manualKey` connu dans `InventoryIconCatalog`, appelle `TitleLinguistics.interpret(name, includeDisplayOrthography: false)`, évalue `_phrases` (poids 80 + 60 + 25×mots) puis `matchingTokens` (poids 10), ajoute +40 si `preferredType == type`, +35 tête nominale + bonus gauche, −45 `complement`, −55 `modifier`/`secondary`, abstient sur `_isCoordinatedAmbiguity` (`ou`/`or` avec ≥ 2 clés `content` score ≥ 40) ou `best.score < 20 && !best.phraseMatch`. | `lib/core/icons/inventory_icon_resolver.dart:138-325` ; `lib/core/icons/inventory_icon_catalog.dart:11-50` | Acquis conforme (code) | Couverture lexicale et sondages non exécutés (pas de `flutter test`). |
| ICO-02 (Sources hybrides locales & licences) | Material + SVG vendored (Lucide, Tabler, Phosphor) + originaux, résolution `specFor` → overrides puis Material, aucun appel réseau, licences embarquées. | `InventoryIconCatalog.specFor` consulte `InventoryIconOverrides.byKey` (préfixes `lucide`, `tabler`, `phosphor`, `original`) puis `_icons` Material ; `pubspec.yaml` déclare les 4 dossiers d’assets et `assets/icons/NOTICE.txt` ; aucun import réseau. | `lib/core/icons/inventory_icon_catalog.dart:22-29` ; `lib/core/icons/inventory_icon_overrides.dart:7-50` ; `pubspec.yaml:38-42` | Acquis conforme (code) | Comptage exhaustif des 1 212 clés et réception visuelle des planches non qualifiés. |
| ICO-03 (Gouvernance lexicale) | Dictionnaire généré, marques nues non élues, aucun téléchargement runtime. | `InventoryIconResolver` relègue les jetons protégés/modèles en `_TokenRole.secondary` et bloque leur élection si un autre `content`/`complement` existe ; dictionnaire statique compilé dans `inventory_icon_dictionary.dart`. | `lib/core/icons/inventory_icon_resolver.dart:111-113, 253-260` | Acquis conforme (code) | Relecture du corpus lexical hors périmètre. |

### ICO-04 & ICO-05 — Choix manuel et rendu du leading

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| ICO-04 (Choix manuel `icon_key`) | Sélecteur compact `InventoryIconPickerSheet` depuis la fiche, alimenté par `selectableKeys`, persistant `nodes.icon_key` sans écrasement au renommage. | `showInventoryIconPickerSheet` appelé depuis `inventory_creation_screen.dart:580` ; `InventoryIconCatalog.selectableKeys` expose toutes les clés ; `resolveKey` priorise `manualKey`. | `lib/app/inventory_icon_picker_sheet.dart:11` ; `lib/app/inventory_creation_screen.dart:580` ; `lib/core/icons/inventory_icon_resolver.dart:143-147` | Acquis conforme (code) | Parcours bout-en-bout sur appareil non qualifié. |
| ICO-05 (Rendu leading : taille, photo vs glyphe, couleur) | ICO-05 attend un créneau **22×22** dans `InventoryNodeLeading` où la **photo principale remplace le glyphe** ; couleur du glyphe = couleur du titre. | **Divergence constatée :** `InventoryNodeLeading.size` vaut **18.0** (pas 22×22) et affiche **uniquement le glyphe** (`/// Tree leading slot: type / chosen icon only (photos live on the info line)`). La photo est affichée dans `InventoryGoodsPhotoThumb` (18 dp, `cacheWidth`/`cacheHeight` adaptés au DPR) sur la sous-ligne d’information — ce qui correspond à **BIE-05** (« miniature sous-ligne 18 dp »). Couleur du glyphe = couleur de titre : conforme. | `lib/app/inventory_node_leading.dart:12-51` (`InventoryNodeLeading`, `size = 18.0`), `55-152` (`InventoryGoodsPhotoThumb`, `size = 18.0`) ; appelants `lib/app/inventory_tree_screen.dart:2326`, `lib/app/actions/actions_tree_screen.dart:1072, 1231` | Contradiction documentaire | Voir section Divergences (`DIV-01`). |

### LIN-01, LIN-02, LIN-03, LIN-04 — Pipelines linguistiques et unicité

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| LIN-01 (Stockage intact, 3 pipelines séparés, Hunspell hors ligne) | `normalizeForStorage` conserve la saisie brute (trim, non vide, ≤ 80) ; `TitleOrthography` corrige à l’affichage uniquement (stems Hunspell embarqués) ; `TitleLinguistics` indépendant de Hunspell. | `InventoryName.normalizeForStorage` trim + vérifie vide/80 sans altérer ; `InventoryName.display` appelle `TitleOrthography.instance.correctTitle` ; `InventoryIconResolver` appelle `TitleLinguistics.interpret(..., includeDisplayOrthography: false)`. | `lib/core/domain/inventory_name.dart:9-61` ; `lib/core/domain/title_orthography.dart:18-150` ; `lib/core/icons/inventory_icon_resolver.dart:150-153` | Acquis conforme (code) | — |
| LIN-02 (Unicité des noms de biens) | Clé `uniquenessKey(name) = TitleLinguistics.normalize(name)` sur `item`/`item_container` de `goods`, refus `duplicateGoodsName`, doublons historiques tolérés. | `InventoryName.uniquenessKey` délègue à `TitleLinguistics.normalize` ; `InventoryEngine` vérifie la clé, tolère la réenregistrement de la propre clé (`existingStoredName`) et lève `InventoryErrorCode.duplicateGoodsName` ; géré dans les écrans arbre, création, action et acquisition. | `lib/core/domain/inventory_name.dart:16` ; `lib/core/domain/inventory_engine.dart:1827-1907` ; appelants `lib/app/inventory_tree_screen.dart:1005, 1220`, `lib/app/inventory_creation_screen.dart:1235, 1454`, `lib/app/actions/action_creation_screen.dart:465`, `lib/app/purchase_acquire_screen.dart:222` | Acquis conforme (code) | OUV-01 (emplacements) et OUV-09 (association UI à l’acquisition) restent des arbitrages ouverts. |
| LIN-03 & LIN-04 (Interprétation & élection) | `normalize` préserve `45 L` (élisions apostrophe uniquement), morphologie légère, DL-1 / préfixe ≥ 4 uniques, abréviations productives, hiérarchie objet > complément > marque et abstention `ou`/`or`. | `TitleLinguistics.normalize` ne retire `[dl]|qu` qu’avant apostrophe ; `productiveAbbreviations` (`ordi`, `tel`), `_uniquePrefixExpansion`, `_uniqueFuzzyAgainstVocabulary` ; `InventoryIconResolver` applique les rôles, poids et abstention. | `lib/core/domain/title_linguistics.dart:49-149` ; `lib/core/icons/inventory_icon_resolver.dart:98-325` | Acquis conforme (code) | Sondages de non-régression non exécutés. |

---

## 3. Domaine Intégrité, Données et Médias

### DON-01..05 — Modèle de données et protections structurelles

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| DON-01 (Nœuds `nodes`) | Table `Nodes` en Drift schéma 25, backup données 10, écritures via `InventoryEngine`. | Table `Nodes` définie dans `inventory_database.dart:29`, `schemaVersion => 25`, `backupDataSchemaVersion = 10`. | `lib/core/database/inventory_database.dart:29, 585` ; `lib/core/backup/backup_contract.dart:28` | Acquis conforme (code) | — |
| DON-02 (Racines permanentes) | Trois racines permanentes non supprimables/déplaçables, créées via bootstrap. | `PermanentRoots.isPermanentId` protège suppression, déplacement et conversion dans `InventoryEngine` ; `ensurePermanentRoot` présent. | `lib/core/domain/inventory_engine.dart:1540, 1597, 1747, 2031, 3334` | Acquis conforme (code) | — |
| DON-03 & DON-04 (Actions et Rappels) | Tables `InventoryActions` et `Reminders` en schéma 25 / backup 10. | Tables `InventoryActions` (l.387) et `Reminders` (l.432) présentes dans `inventory_database.dart`. | `lib/core/database/inventory_database.dart:387, 432` | Acquis conforme (code) | Détail des contrats RAP/ACT hors périmètre de ce lot. |
| DON-05 (Emplacement système « À classer ») | Enfant direct de la racine Biens, en tête, `SystemLocations.unfiledGoodsId`, protégé contre rename/delete/move/convert. | `InventoryEngine` place `SystemLocations.unfiledGoodsId` en tête sous `PermanentRoots.goodsId` et protège son identité. | `lib/core/domain/inventory_engine.dart:1404-1408, 1917-1979` | Acquis conforme (code) | — |

### SAU-01 & SAU-02 — SQLite Drift et Backup `.invbackup`

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| SAU-01 (SQLite Drift) | `schemaVersion = 25`, stratégie `from < 20` recreate, migrations 20→25. | `schemaVersion => 25` ; `MigrationStrategy.onUpgrade` traite `from < 20` puis paliers 21..25. | `lib/core/database/inventory_database.dart:585-624` | Acquis conforme (code) | OUV-06 (politique upgrade distribuée) ouvert ; migrations non exécutées. |
| SAU-02 (Backup `.invbackup`) | Format 2 (imports 1–2), data schema 10 (imports 1–10), plafond 512 Mio, journal `pending` → `db_ready` → `committed`, recovery bloquant si `unreliable`, post-restore `cancelAll` + `reconcileAll`. | `backup_contract.dart` fixe format 2 (min 1), data schema 10 (min 1), `backupMaxFileBytes = 512 MiB` ; `BackupRestorer` transitionne `pending` → `db_ready` → `committed` ; `InventoryApp._boot` inspecte `RestorationRecovery` et bloque si `unreliable` ; `_onInventoryRestored` exécute `cancelAll()`, `reconcileAll()`, `_appearance.load()`. | `lib/core/backup/backup_contract.dart:13-38, 105-140` ; `lib/core/backup/backup_restorer.dart:119, 138, 163, 183-220` ; `lib/app/inventory_app.dart:76-95, 120-126` | Acquis conforme (code) | Roundtrip réel et crash mid-restore non testés en exécution. |

### BIE-05 & BIE-06 — Médias (photo principale et documents)

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| BIE-05 (Photo principale Biens) | Une photo principale WebP q80, `keepExif: false`, côté long ≤ 320 px, stockée en `photos/<uuid>.webp` (référence SQLite uniquement), miniature sous-ligne 18 dp. | `GoodsPhotoStore` fixe `maxLongSide = 320`, `webpQuality = 80`, `keepExif: false`, chemin `photos/<uuid>.webp` avec sanitisation `..`/absolu ; `InventoryGoodsPhotoThumb` affiche 18 dp en sous-ligne. | `lib/core/media/goods_photo_store.dart:22-119` ; `lib/app/inventory_node_leading.dart:55-152` | Acquis conforme (code) | Capture caméra et compression réelle non exécutées. |
| BIE-06 (Documents justificatifs) | Multi-documents Biens, PDF/JPEG/PNG/WebP, max 15 Mo, copie fidèle sans recompression, table `node_documents`. | `GoodsDocumentStore` fixe `maxBytes = 15 MiB`, `allowedExtensions = {'pdf', 'jpg', 'jpeg', 'png', 'webp'}`, copie brute `source.copy` / stream sans recompression ; table `NodeDocuments` en base et sauvegarde. | `lib/core/media/goods_document_store.dart:14-120` ; `lib/core/database/inventory_database.dart:501` | Acquis conforme (code) | Ouverture lecture seule via app Android non testée. |

### INV-01..05 — Invariants transversaux

| ID (disposition) | Attendu (1 phrase) | Constaté | Mécanismes (fichier:ligne, appelant) | Classification | Limites |
|---|---|---|---|---|---|
| INV-01 (Pas de dates métier V4) | Aucune échéance métier d’action exposée en V4. | Non inspecté sur l’ensemble des fiches/écrans Actions (hors périmètre de fichiers de ce lot) ; table `InventoryActions` sans champ d’échéance. | `lib/core/database/inventory_database.dart:387` | Non qualifié (inspection UI Actions hors périmètre) | À confirmer sur les écrans Actions/Rappels. |
| INV-02 (Écriture métier via Engine) | Aucune écriture métier Drift directe depuis l’UI (`lib/app/**`). | Grep sur `lib/app/**` : **aucune** écriture métier directe ; seul `AppearancePreferences._persist` écrit dans `appPreferences` (préférence d’apparence technique, non donnée métier). | `lib/app/appearance/appearance_preferences.dart:72` ; `lib/core/domain/inventory_engine.dart:3520` | Acquis conforme (code) | — |
| INV-03 (Garde-fou retrait sous actions) | Refuse retrait/suppression d’un nœud Biens si des actions existent dans le sous-arbre. | `InventoryEngine` vérifie `inventoryActions` et lève `InventoryException(InventoryErrorCode.nodeHasActions)`. | `lib/core/domain/inventory_engine.dart:2457-2462` | Acquis conforme (code) | — |
| INV-04 (Local / offline) | Fonctionnement autonome sans réseau ni compte cloud. | **Aucune** permission `INTERNET` dans `AndroidManifest.xml` ; **aucune** dépendance réseau (`http`, `dio`, etc.) dans `pubspec.yaml` ; **aucun** appel `HttpClient`/`Uri.http`/`Uri.https` dans `lib/`. | `android/app/src/main/AndroidManifest.xml:1-125` ; `pubspec.yaml:9-28` | Acquis conforme (code) | — |
| INV-05 (Données UI retirées non abandonnées) | Colonnes `barcode_ref`, `purchase_*` et `node_documents` conservées en DB et en backup. | Présentes dans `Nodes` (`inventory_database.dart:76-85`), `backup_snapshot_reader.dart:150-153`, `backup_data_writer.dart:73-76`, `backup_payload.dart:153-156`, `backup_codec.dart:258, 544-547`. | `lib/core/database/inventory_database.dart:76-85` ; `lib/core/backup/backup_snapshot_reader.dart:150-153` ; `lib/core/backup/backup_data_writer.dart:73-76` | Acquis conforme (code) | — |

---

## 4. Divergences

### DIV-01 — Contradiction documentaire ICO-05 vs BIE-05 et code sur l’emplacement et la taille du leading / photo

- **Exigence concernée :** `ICO-05` (l.1774-1787) vs `BIE-05` (l.2654-2671).
- **Attendu (ICO-05) :** Créneau **22×22** (`InventoryNodeLeading`) où la **photo principale remplace le glyphe** sur la ligne d’arbre.
- **Constaté :** Dans `lib/app/inventory_node_leading.dart:12-51`, `InventoryNodeLeading.size` vaut **18.0** et n’affiche **jamais** la photo (glyphe uniquement, avec commentaire explicite `photos live on the info line`). La photo principale est affichée à **18 dp** dans `InventoryGoodsPhotoThumb` (`lib/app/inventory_node_leading.dart:55-152`) sur la **sous-ligne d’information**, ce qui est conforme à **BIE-05** (« miniature sous-ligne 18 dp »).
- **Conditions :** Toute ligne d’un bien disposant d’une photo principale dans l’arbre Biens.
- **Preuve :** Inspection directe de `lib/app/inventory_node_leading.dart:12-152` et comparaison avec `Inventory-Referentiel-Fonctionnel-Permanent.md:1776, 2659`.
- **Cause démontrée :** `ICO-05` conserve une formulation antérieure (photo dans le leading 22×22) alors que `BIE-05` et l’implémentation ont déplacé la miniature photo (18 dp) sur la sous-ligne et réduit le leading à 18 dp (commentaire C7 geometry).
- **Interdépendances :** `ICO-05`, `BIE-05`, `ARB-10` (géométrie compacte), `ARB-19` (sous-ligne Biens).
- **Gravité :** Mineure (contradiction documentaire interne au référentiel ; aucun dysfonctionnement technique constaté, arbitrage éditorial requis pour aligner `ICO-05` sur `BIE-05` ou inversement).
