# V3-STAB-01-C3 — Contrat commun de la sous-ligne d'information

**Date :** 4 décembre 2026  
**Base :** V3-STAB-01-C2, `2.0.0+4090` / Motorola **6090**  
**Livré (artefact) :** `2.0.0+4091` → `versionCode` arm64 **6091**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

## 1. Résumé exécutif

Le clic soutenu (appui moyen ≥ 350 ms au relâchement) ouvre déjà la sous-ligne d’information pour tous les types via `_toggleInfo` / `_infoOpenIds`. La régression observée venait d’une **infobulle de substitution** sur le bouton `+` des contenants : `Tooltip(AppStrings.addInside(displayName))` répétait le titre de la ligne. Un appui prolongé sur cette zone (hors `Listener` du corps de ligne) affichait cette étiquette **sans** ouvrir la sous-ligne ni le crayon.

Correction : le `+` reprend le libellé statique `AppStrings.add` (« Ajouter »), sans le nom de l’élément. Ouverture, contenu et crayon restent dissociés. Seuils et gestes C1/C2 inchangés.

## 2. Contrat historique retrouvé

Sources : V3-06-D, V3-06-G, V3-06-AUD-02, V3-03-A-C2.

| Élément | Décision validée |
|---|---|
| Geste | Appui moyen ≥ 350 ms au relâchement, &lt; 850 ms |
| Portée | Emplacement, bien-contenant, bien simple, produit Stock, besoin ; racine : sous-ligne + crayon, pas de drag |
| Contenu | Biens item : photo / documents / objectif si présents ; sinon corps vide ; crayon toujours |
| Stock / À acheter | Même ouverture ; contenu souvent crayon seul |
| Exclusivité | Une seule sous-ligne (`_infoOpenIds`) |
| `+` | Hors détecteur de ligne ; création d’enfant |

## 3. Régression constatée

Sur 6090 : pour certains types (surtout contenants / emplacements avec `+`), un maintien près de la colonne action montrait une **infobulle reprenant le titre** (« Ajouter dans … ») à la place de la sous-ligne et du crayon.

## 4. Cause démontrée

| Piste | Résultat |
|---|---|
| Condition `type.isItem` sur l’ouverture | Absente dans le code V3 actuel (`_onRowPress` → `_toggleInfo` pour tout type) |
| Ouverture liée à photo / docs / objectif | Absente : `if (infoOpen)` monte toujours `InventoryInlineSheet` + crayon |
| Infobulle de titre | **Démontrée** : seul `Tooltip` de l’arbre embedding `inventoryDisplayName(node.name)` — `AppStrings.addInside(...)` sur `_TrailingCircleButton` du `+` |
| Feedback de drag (≥ 850 ms) | Montre aussi le titre, mais hors fenêtre de l’appui moyen ; non modifié |

Le `+` est hors du `Listener` du corps de ligne : un maintien sur le `+` ne passe pas par `_onRowPress`, donc pas de sous-ligne / crayon — seulement le `Tooltip` à ~500 ms.

## 5. Conditions d’ouverture

| | Avant C3 | Après C3 |
|---|---|---|
| Corps de ligne, 350–850 ms | `_toggleInfo` (tous types) | Inchangé |
| Contenu vide | Sous-ligne 34 dp + crayon | Inchangé |
| `+` long-press | Infobulle « Ajouter dans &lt;titre&gt; » | Infobulle « Ajouter » (sans titre) |
| Contenu affiché | Indicateurs selon données | Inchangé ; pas de filler |

## 6. Composants réutilisés

`InventoryTreeScreen`, `_infoOpenIds`, `_toggleInfo`, `_onRowPress`, `InventoryInlineSheet`, crayon colonne action, `_TrailingCircleButton`, seuils 350 / 850 / 350 ms, C1 (`_dragTouchSlop` 56), C2 (création rapide / ancrage).

## 7. Modifications réalisées

1. `tooltip:` du `+` arbre : `AppStrings.addInside(inventoryDisplayName(...))` → `AppStrings.add`.
2. Commentaires clarifiant la dissociation ouverture / contenu.
3. `pubspec.yaml` : `2.0.0+4091`.

Aucune instrumentation temporaire laissée. Aucun filler, aucun nouveau contenu métier, aucun recognizer concurrent.

## 8. Acquis préservés

Clic simple, triple clic, appui moyen info, appui long drag, balayages, renommage rapide, protection saisies non vides, ancrage / arbres courts, clavier, densités, seuils, règles des trois espaces, C1 et C2.

## 9. Compilation

| Étape | Résultat |
|---|---|
| `flutter build apk --debug --split-per-abi --target-platform=android-arm64` | OK |
| APK arm64 | `build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk` |
| Copie | `dist/android/Inventory-v3-stab-01-c3-debug-arm64.apk` |
| `versionName` / `versionCode` arm64 | 2.0.0 / **6091** |

## 10. Installation Motorola

| Contrôle | Résultat |
|---|---|
| Connexion | `adb connect 192.168.0.51:36111` (`moto_g24_power` / `ZT322P23HJ`) |
| Avant | `versionCode` **6090**, `lastUpdateTime=2026-12-03 21:11:11` |
| `adb install -r` arm64 | **Success** |
| Après | `versionCode` **6091**, `lastUpdateTime=2026-12-04 13:26:10` |
| Désinstallation / effacement | Aucun |

Inventaire personnel conservé (montants observés à l’ouverture : Inventaire 5 645 $, Jeep Patriot 4 000 $, etc.).

## 11. Vérifications techniques (émulateur x64, seed démo)

APK x64 installé sur `Inventory_Moto_G24_API34` (`versionCode` ABI x64 **8091**). Preuves par `uiautomator` + captures dans `dist/android/`.

| Parcours | Résultat |
|---|---|
| Bien simple « Vase » → appui moyen | `content-desc` **Modifier** présent ; crayon visible |
| Emplacement « Vide » (sans média) → appui moyen | **Modifier** présent |
| Bien-contenant « Armoire » → appui moyen | **Modifier** présent |
| Stock « Vis » → appui moyen | **Modifier** présent |
| À acheter « Liste » → appui moyen | **Modifier** présent |
| Libellé accessibilité du `+` | **Ajouter** (plus de « Ajouter dans &lt;titre&gt; ») |
| Chaîne « Ajouter dans » dans la hiérarchie | Absente |

### Motorola (après install 6091)

| Parcours ADB | Résultat |
|---|---|
| Ouverture app / arbre Biens | Inventaire 5 645 $ visible |
| Appui moyen sur Appartement | **Modifier** présent |
| Libellés `+` | « Ajouter » uniquement |

Gestes ADB ≠ doigt. Enchaînements complets et réception tactile : **à valider par l’utilisateur**.

## 12. Distinctions de statut

| Couche | Statut |
|---|---|
| Implémenté | Oui |
| Compilé arm64 6091 | Oui |
| Installé Motorola `install -r` | Oui (6090 → 6091) |
| Vérifié techniquement (émulateur) | Oui |
| Observé sur inventaire personnel (ADB) | Oui : appui moyen Appartement → **Modifier** ; `+` = « Ajouter » (sans titre) |
| Validé utilisateur (doigt) | Non |

## 13. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `pubspec.yaml` (`2.0.0+4091`)
- `docs/rapport-v3/v3-stab-01-c3-contrat-sous-ligne-information.md`

## 14. Réception physique (Motorola)

1. Réactiver le débogage USB ou Wi‑Fi ; `adb install -r` de l’APK arm64 6091.
2. Appui moyen sur emplacement, contenant, bien simple, produit Stock, besoin : sous-ligne + crayon.
3. Confirmer qu’aucune infobulle ne répète le titre à la place de la sous-ligne.
4. Info → crayon → retour ; info → triple clic ; changement d’espace sans état d’info fantôme.

## 15. Verdict

**EN ATTENTE DE VALIDATION UTILISATEUR**

Cause démontrée et corrigée. **6091** installé sur le Motorola (`install -r`, données conservées). Ouverture Appartement → crayon observée via ADB. Réception tactile au doigt et parcours combinés restent à valider.
