# V3-06-H — Création rapide intégrée et actions contextuelles

**Date :** 30 novembre 2026  
**Base :** `2.0.0+4069`  
**Version installée :** `2.0.0+4070` (`versionCode` arm64 **6070**)  
**APK :** `dist/android/Inventory-v3-06h-creation-rapide-debug-arm64.apk`  
**Appareil :** Motorola `192.168.0.51:36845` (`moto_g24_power`)  
**Verdict :** INSTALLÉ SUR MOTOROLA — RÉCEPTION UTILISATEUR ATTENDUE

## 1. Swipes — comportement final

Composant conservé : `_GoodsSwipeRow` (unifié V3-06-G).

| Direction | Actions | Présentation |
|---|---|---|
| Gauche (offset &lt; 0) | Vendre · Donner · Réparer · Aucun | Bande `chipFill` superposée **depuis la droite** |
| Droite (offset &gt; 0) | Retirer · Supprimer | Même bande, superposée **depuis la gauche** |

- **Plus de `Transform.translate`** de la ligne : icône, titre, indentation et ramifications restent aux mêmes coordonnées.
- Révélation progressive par largeur d’overlay (`ClipRect` + `OverflowBox`).
- Clic explicite obligatoire ; confirmations retrait / suppression inchangées.
- Swipes limités aux biens simples / contenants de l’espace Biens.

## 2. Notifications

### Supprimées (résultat immédiatement visible)

- `creationSuccess` (« Élément ajouté. ») — fiche / création depuis la nav.
- `editSuccess` (« Modifications enregistrées. ») — retour d’édition arbre / nav.
- Objectif / quantité / déplacement / réordonnancement : déjà sans snackbar de succès (erreurs seules).

### Conservées

- Erreurs (création, sauvegarde, déplacement, etc.).
- Confirmations dialogales avant retrait / suppression.
- Succès des parcours spéciaux : retrait, suppression, abandon, acquisition.
- Sauvegarde / restauration (settings) inchangés.
- Canal : SnackBar flottant (V3-06-F) — aucune bannière poussant le layout.

## 3. Ramifications pendant la création rapide

### Cause des interruptions

1. `_QuickAddRow` peignait la gouttière en **`passThrough`** sans icône ni coude.
2. Absence du **padding horizontal 4** des lignes ordinaires → décalage d’axe.
3. La ligne précédente calculait `nextDepth` **sans** tenir compte du champ inséré → stems incorrects.
4. Champ `OutlineInputBorder` + gouttière « formulaire » ≠ géométrie native.

### Corrections géométriques

- Même `padding` horizontal 4.
- Même `_hierarchyWidthForDepth` + `_indentForDepth` + `_HierarchyGuidePainter` **avec coude** (pas `passThrough`).
- Guide de la ligne précédente : `nextDepth = quickDepth` lorsqu’elle précède le champ.
- Guide du champ : même `_guideForDepth` qu’un frère réel.
- Icône à la position standard (`InventoryNodeLeading.size`).

## 4. Création rapide — ligne native

Dimensions alignées sur une ligne ordinaire :

- Hauteur de contenu ~ ligne (padding vertical texte 6).
- Roulette financière compacte **34 × itemExtent 17** dans la colonne prix (56 dp).
- Saisie : `InputBorder.none`, style titre coloré par type.
- Colonne action : annulation (×) inchangée.
- Cycle unique : une création → fermeture champ + clavier ; pas de succès snackbar.

Types (inchangés) : frère du même type que la cible ; restriction Inventaire préservée.

## 5. Icône dynamique

- Moteur réutilisé : `InventoryIconResolver` via `inventoryIconForName`.
- Affichage : `ListenableBuilder` sur le contrôleur de nom (pas de rebuild arbre entier).
- Vide → générique du type ; reconnu → dictionnaire ; inconnu → repli catalogue.
- Création **sans** `iconKey` manuel → résolution automatique persistée comme pour une fiche.

## 6. Roulette financière

- Composant : `InventoryCompactRoulette` (+ params optionnels `viewportHeight` / `itemExtent`).
- Constantes : `financialStepCents` (5 $), `financialMaxStepIndex` (déjà validés).
- Initiale 0 $ ; enregistrée dans `createNodeAt(... valuation: FinancialValuation(_quickCents))` pour `type.isItem` en Biens.
- `NotificationListener` existant bloque la propagation du scroll vers l’arbre.
- Hors périmètre : emplacements, Stock, À acheter, sentimental.

## 7. Fichiers modifiés

| Fichier | Rôle |
|---|---|
| `lib/app/inventory_tree_screen.dart` | Swipe overlay, quick-add natif, guides, valorisation |
| `lib/app/inventory_compact_roulette.dart` | Tailles viewport optionnelles |
| `lib/app/main_navigation_screen.dart` | Suppression notifs succès ordinaires |
| `pubspec.yaml` | `2.0.0+4070` |

## 8. Compilation / installation

| Étape | Résultat |
|---|---|
| `flutter analyze` (fichiers touchés) | OK |
| `flutter build apk --debug --split-per-abi --target-platform=android-arm64` | OK |
| `adb devices -l` | `192.168.0.51:36845` `moto_g24_power` |
| `adb install -r` | **Success** — `versionCode=6070` |
| Lancement | OK (`monkey` launcher) |

Captures : `docs/rapport-v3/_v3-06-h/apres-install.png`, `arbre-biens.png` (arbre Biens après install).

## 9. Observations physiques (Motorola)

**Réalisé :**

- Connexion Wi‑Fi ADB et install `6070` confirmées.
- Application lancée ; arbre Biens visible (Inventaire → Appartement → Support / Chambre Joh).
- Capture `arbre-biens.png` : ramifications continues, colonnes prix / `+` présentes.

**Non démontré ici (réception manuelle) :**

- Immobile du titre pendant swipe gauche / droite.
- Triple clic × 3 types, continuité des branches pendant saisie, icône live, roulette, persistance après redémarrage.
- Absence de snackbar après création / édition / objectif / déplacement.
- Capture dédiée d’une création rapide dans une branche imbriquée.

## 10. Limites

- Validation gestuelle fine et captures métier laissées à la réception utilisateur.
- Roulette arbre en hauteur 34 (adaptation visuelle) ; fiches conservent 48.
- Aucun commit / tag / push.

**STOP.**
