# V3-06-D — Uniformisation des interactions, identification des types et informations secondaires

**Date :** 29 novembre 2026  
**Base :** `2.0.0+4065`  
**Version compilée :** `2.0.0+4066` (`versionCode` arm64 **6066**)  
**Appareil cible :** Motorola Moto G24 Power (`ZT322P23HJ`)  
**Verdict :** CODE LIVRÉ — INSTALLATION MOTOROLA BLOQUÉE (ADB ABSENT)

## 1. Règles finales du triple clic

| Cible | Effet |
|---|---|
| Bien simple | Bien simple **frère**, même parent, champ après le bloc visuel |
| Bien-contenant | Bien-contenant **frère** (sans copier enfants / valorisation / photo) ; si ouvert, champ **après** la sous-arborescence visible |
| Emplacement | Emplacement **frère** (plus d’enfant) ; si ouvert, champ après la sous-arborescence |
| Racine `Inventaire` | **Aucun** frère / aucune création rapide ; `+` inchangé |

Persistance : `placeSiblingAfter` sur l’élément ciblé. Valeurs initiales normales du type. `+` reste création d’enfant.

## 2. Suppression de la boucle de création

Cycle unique : triple clic → champ → saisie → validation → **un** élément → fermeture champ + clavier.

Retiré : réancrage sur le créé, `requestFocus` / `_revealQuickAdd` post-succès, vidage anticipé du nom avant succès.

Conservé : garde synchrone `_quickSaving`, `onEditingComplete: () {}`, croix d’annulation.  
Échec : saisie restaurée, champ conservé.

## 3. Couleurs de titre retenues

| Type | Constante | Origine |
|---|---|---|
| Emplacement | `InventoryColors.titleLocation` = `petroleum` `#0B3D3A` | Thème existant |
| Bien-contenant | `InventoryColors.titleContainer` `#3D5A73` | Bleu ardoise, famille froide `chipFill` |
| Bien simple | `InventoryColors.titleItem` = `petroleumDark` `#062E2C` | Texte normal existant |

Helper : `inventoryTitleColor(NodeType)` — type enregistré uniquement. Icônes inchangées. Pas de badge / fond / légende.

## 4. Informations secondaires généralisées

Appui moyen (≥ 350 ms) : ouvre / ferme les infos pour **tous** les types (y compris emplacements et racine).

- Bien / contenant Biens : photo miniature, documents, objectif, crayon (selon modèle).
- Emplacement : sous-ligne compacte + crayon même sans autre indicateur.
- Racine : édition via parcours existant (pas de suppression / drag).

## 5. Indépendance des états

`_infoOpenIds` vs `controller.isExpanded` inchangés et indépendants.  
Sous-ligne immédiatement sous la ligne principale, avant les enfants du listing plat.  
Quatre combinaisons possibles pour les contenants.

## 6. Compacité des sous-lignes

| Élément | Avant | Après |
|---|---:|---:|
| Padding sous-ligne | `fromLTRB(4,0,0,4)` + `bottom: 2` | `fromLTRB(4,0,4,0)`, hauteur fixe **34** |
| Espacement indicateurs | `10` | `8` |
| Crayon (colonne action) | `_TrailingCircleButton` 40 | `IconButton` compact 34 / icône 18 |

Lignes principales : padding vertical `6` inchangé.

## 7. Composants réutilisés

`InventoryTreeScreen`, `_openQuickAdd` / `_submitQuickAdd`, `createNodeAt`, `placeSiblingAfter`, `InventoryInlineSheet`, `InventoryGoodsPhotoThumb`, `_HierarchyGuidePainter` (passThrough), seuils gestuels C2, `PermanentRoots`.

## 8. Anciennes implémentations retirées

- Triple clic emplacement → enfant (`firstChildOfParent` + expand forcé).
- Triple clic limité à `location` / `item` (contenants exclus).
- Boucle successive post-création.
- Infos secondaires réservées à `type.isItem`.
- Appui moyen ignoré sur emplacements.

## 9. Fichiers modifiés

- `lib/app/inventory_tree_screen.dart`
- `lib/app/inventory_inline_sheet.dart`
- `lib/app/inventory_ui.dart`
- `lib/app/app_theme.dart`
- `pubspec.yaml` → `2.0.0+4066`
- APK : `dist/android/Inventory-v3-06d-uniformisation-debug-arm64.apk`

## 10. Compilation et installation

| Étape | Résultat |
|---|---|
| `flutter build apk --debug --target-platform=android-arm64 --split-per-abi` | OK — `versionCode 6066` |
| `adb devices -l` | **Aucun appareil** |
| `adb connect 192.168.0.51:37719` | Échec (port ouvert TCP mais non appairé ADB) |
| `adb install -r` | **Non exécuté** |

Pour installer : USB `ZT322P23HJ` ou Wi‑Fi avec `IP:port` de connexion (+ code `adb pair` si demandé).

## 11. Comportements observés sur Motorola

**Non démontrés** — appareil hors ADB. Validation ergonomique manuelle restante : scénarios §11 du mandat.

## 12. Limites

- Pas de preuve tactile réelle sur Motorola.
- Analyse Flutter des fichiers touchés : aucun problème.
- Distinction `v3-06-d-restauration-arbre-layout.md` (layout) vs le présent rapport (interactions).

## 13. Verdict

**CODE LIVRÉ — INSTALLATION MOTOROLA BLOQUÉE (ADB ABSENT)**

Implémentation prête en `2.0.0+4066`. Installation et réception manuelle dès reconnexion ADB.
