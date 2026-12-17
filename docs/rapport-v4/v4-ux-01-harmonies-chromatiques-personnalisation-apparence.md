# V4-UX-01 — Harmonies chromatiques et personnalisation de l’apparence

**Date :** 15 décembre 2026  
**Identifiant :** `v4-ux-01` (mandat reçu : **V4-17** — distinct du rapport historique `v4-17-consolidation-selecteurs-hierarchiques.md`)  
**Base :** acquis V4 arborescence · `TreeHierarchy` · `InventoryTreeScreen` / `ActionsTreeScreen` · `SettingsScreen` · table Drift `app_preferences`  
**Version :** `2.0.0+6175` · APK arm64 **`versionCode=12175`**  
**APK :** `dist/android/inventory-v4-ux-01-harmonies-chromatiques-2.0.0+6175-arm64-debug.apk`  
**Package :** `io.github.cometom3.inventory`  
**Install Moto :** **OK** — Wi‑Fi `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp` · `192.168.0.51:41671` · `firstInstallTime` préservé  
**Nature :** titres + surfaces hiérarchiques + réglages apparence — sans reconstruction de l’arborescence  

---

## 1. Composants et mécanismes réutilisés

| Élément | Rôle |
|---|---|
| `TreeHierarchy` / `TreeHierarchyGutter` / guides | Géométrie, traits, embranchements **inchangés** |
| `InventoryTreeScreen` | Biens / Stock / À acheter — titres + bandeaux de surface |
| `ActionsTreeScreen` + condensation chemins | Actions — mêmes rôles / surfaces |
| `InventoryNodeLeading` / glyphes | Apparence icônes **conservée** (palette legacy) |
| `SettingsScreen` / `InventoryThumbBody` | Intégration des réglages sans nouvel écran |
| Drift `app_preferences` | Persistance locale des préférences (déjà backup-ready) |
| `AppearanceScope` (`InheritedNotifier`) | Diffusion immédiate dans l’arbre widget |

---

## 2. Modifications réalisées

### 2.1 Socle centralisé

| Fichier | Responsabilité |
|---|---|
| `lib/app/appearance/chromatic_harmony.dart` | Rôles, zones, 4 harmonies, présence / clarté, résolution |
| `lib/app/appearance/appearance_preferences.dart` | Charge / écrit `appearance.harmony` · `presence` · `surface_clarity` |
| `lib/app/appearance/appearance_scope.dart` | Accès UI |
| `lib/app/appearance/tree_zone_surface.dart` | Spans de branche + peinture bandeau (coins 12, gradient diagonal) |

Enrichissement ultérieur : ajouter une entrée dans `ChromaticHarmonies` — **sans** dupliquer les mécanismes d’apparence.

### 2.2 Titres

- Couleurs de titre pilotées par **rôle perceptuel**, pas par profondeur.
- Stock / À acheter : les feuilles matérielles partagent le rôle **Bien** (sujet matériel).
- Feuilles Action : rôle **Action**.
- Accents de guide et icônes : **palette legacy** (`inventoryLegacyTitleColor*`) pour ne pas recolorer les traits ni les glyphes.

### 2.3 Surfaces

- Zones : Maître · Parent structurel · Contexte matériel · Contenant matériel.
- Peinture par bandeau de ligne (ListView plat conservé) : coins 12 sur première/dernière ligne de chaque span ; gradient diagonal parent → propre à 65 % ; inset 4 dp par nest ; **sans** bordure / ombre / séparateur ajouté.
- Adaptation aux ouvertures / replis via recalcul des spans sur `visibleEntries` / slots Actions.

### 2.4 Paramètres

Section **Apparence** dans `SettingsScreen` :

- Harmonie : Minéral · Jazz · Funk · Swing  
- Présence chromatique : 20–100 % (réf. 60 %)  
- Clarté des surfaces : 65–97 % (réf. 85 %)  

Application immédiate via `notifyListeners` ; persistance SQLite au relâchement des curseurs / au choix d’harmonie.

### 2.5 Version

- `pubspec.yaml` : `2.0.0+6175`  
- Build installable : `--build-number=12175`

---

## 3. Harmonies intégrées

Palettes de référence (présence 60 %, clarté 85 %) — conformes au mandat :

| Rôle / zone | Minéral | Jazz | Funk | Swing |
|---|---|---|---|---|
| Inventaire | #34463B | #626052 | #66604B | #655F56 |
| Emplacement intermédiaire | #395C43 | #526B69 | #57736D | #63766C |
| Contexte matériel | #073C2B | #123D39 | #284516 | #533017 |
| Bien contenant | #315F65 | #796647 | #776849 | #6C7660 |
| Bien | #23416D | #29345F | #173C70 | #173E55 |
| Action | #28143F | #481338 | #650D46 | #52182E |
| Surface maître | #DADDDC | #D6D0C5 | #D4CEB9 | #D6CEC2 |
| Parent structurel | #E0DED5 | #E1DCD2 | #E0DDC8 | #E3D9CA |
| Contexte matériel (surf.) | #BFCFC5 | #C8D0C7 | #C2CCAF | #CEC5B2 |
| Contenant matériel | #D3D9E3 | #D8D0DE | #D6C8D7 | #CED8D8 |

Preuves hors appareil : `docs/rapport-v4/_v4-ux-01/harmonie-{mineral,jazz,funk,swing}.png`.

---

## 4. Détermination des rôles chromatiques

| Rôle | Critère |
|---|---|
| Inventaire | Racine permanente (`PermanentRoots`) |
| Emplacement intermédiaire | `location` sans enfant direct item / item_container (ou enfants non encore chargés) |
| Contexte matériel | `location` avec au moins un enfant direct item ou item_container |
| Bien contenant | `item_container` |
| Bien | `item` (tous espaces) |
| Action | feuille Action (`isActionLeaf`) |

La dominance suit le **rôle informationnel**, pas la profondeur. Aucune progression pâle→foncé imposée.

---

## 5. Surfaces hiérarchiques

1. Calcul des spans sur l’arbre aplati (début = nœud de zone, fin = dernier descendant visible plus profond).  
2. Chaque ligne peint la tranche des surfaces englobantes (extérieur → intérieur).  
3. Shader : `Alignment.topRight` → `bottomLeft`, stops `[0, 0.65, 1]` (couleur parente → propre → propre).  
4. Géométrie de ligne, gutter, indentations : **inchangés**.

---

## 6. Conservation des préférences

| Clé | Valeur |
|---|---|
| `appearance.harmony` | `mineral` / `jazz` / `funk` / `swing` |
| `appearance.presence` | `0.20`…`1.00` |
| `appearance.surface_clarity` | `0.65`…`0.97` |

Stockage : table `app_preferences` (SQLite locale). Chargement au boot (`InventoryApp`).  
**Persistance après kill/relaunch :** *implémenté* ; *non observé* sur Motorola (appareil absent).

---

## 7. Preuves visuelles des quatre harmonies

| Preuve | Niveau |
|---|---|
| PNG Minéral / Jazz / Funk / Swing (réf. 60/85) | *généré* hors appareil — `_v4-ux-01/` |
| Arborescence réelle Biens / Stock / À acheter / Actions | *non observé* sur appareil |
| Extrêmes 20 % / 100 % et 65 % / 97 % sur appareil | *non observé* |

Les PNG confirment la distinction des quatre harmonies et le schéma de surfaces imbriquées à la référence.

---

## 8. Préservation des traits et embranchements

| Élément | Mesure | Niveau |
|---|---|---|
| `TreeHierarchy.strokeColor` / épaisseur / axes | Non modifié | *implémenté* (revue code) |
| Accents d’attache | Toujours dérivés de la **palette legacy** | *implémenté* |
| Indentations, compteurs, compactage, gestes | Hors périmètre de changement | *implémenté* |
| Observation visuelle sur Motorola | — | *non réalisée* (pas d’appareil) |

---

## 9. Compilation et installation Motorola

| Étape | Résultat | Niveau |
|---|---|---|
| `flutter test test/app/appearance/chromatic_harmony_test.dart` | 4/4 OK | *testé* |
| `dart analyze` (fichiers touchés) | 0 erreur | *analysé* |
| `flutter build apk --debug --target-platform android-arm64 --build-number=12175` | OK | *compilé* |
| Identité APK (`aapt dump badging`) | `io.github.cometom3.inventory` · `versionCode=12175` · `versionName=2.0.0` | *vérifié* |
| `adb devices` / mDNS | Motorola Wi‑Fi `192.168.0.51:41671` (`adb-ZT322P23HJ-3Lialt…`) | *observé* (15 déc. 21:18) |
| `adb_inventory.py install` | **Success** → `versionCode=12175` | *installé* |
| `firstInstallTime` | `2026-11-25 23:22:32` **inchangé** | *observé* |
| `lastUpdateTime` | `2026-12-15 21:18:35` | *observé* |
| `ensure` + focus | Inventory au premier plan | *observé* |

---

## 10. Limites et validations physiques restantes

1. **Réception visuelle** : quatre harmonies dans les quatre espaces ; replis/ouvertures ; préservation perçue des traits.  
2. **Persistance** : choisir une harmonie ≠ défaut, tuer l’app, relancer.  
3. **Extrêmes** de présence / clarté : lisibilité et distinction des rôles.  
4. Surfaces : le gradient diagonal est reconstruit par **tranches de lignes** (hauteurs estimées égales par index) — perceptuellement conforme, non pixel-parfait sur hauteurs variables (sous-lignes info).

Aucun chantier esthétique supplémentaire engagé.

---

## 11. Verdict

**Objectif satisfait** dans le périmètre livré : grammaire, quatre harmonies, surfaces, réglages, persistance locale, tests, APK `12175` **installé** sur Motorola avec **données préservées** (`firstInstallTime` inchangé).

**Reste à charge utilisateur** : réception visuelle / ergonomique sur appareil (harmonies, traits, extrêmes, persistance perçue).

**Arrêt** — hors enrichissement fonctionnel.
