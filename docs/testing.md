# Socle permanent de tests — Inventory

**Référence :** V3-ARCH-05 · aligné V3-FINAL-02  
**Version applicative de réception V3 :** `2.0.0+4098` / Motorola **6098** / schéma SQLite **18**  
**Enrichissement V4-03 :** `2.0.0+4099` / Motorola **6099** / schéma SQLite **19** / sauvegarde données **5** (`actions`)  
**Après V4-07 :** `2.0.0+6126` / Motorola arm64 **8126** / schéma SQLite **22** / sauvegarde format **2** / données **7** (`actions`+`notes`, `reminders`) — imports **1–7**  
**Référence produit :** `docs/Inventory-v3.md` (sections A–I) ; Actions/rappels : `docs/v4-contrats-actions-rappels.md`  
**Commande de référence :** `flutter test --concurrency=1`

Ce document définit l’organisation et les règles du filet de non-régression. Il ne remplace ni les documents directeurs ni la référence V3, ni les rapports de mandat. Les futurs mandats enrichissent ce socle lorsqu’un **contrat fonctionnel est approuvé**.

**Portée relative des validations :** un test vert, une analyse statique, une observation partielle ou une réception favorable ne prouvent que le périmètre effectivement exercé. Aucun de ces niveaux ne se substitue automatiquement aux autres (voir référentiel permanent §8).

---

## 1. Organisation

| Zone | Rôle |
|---|---|
| `test/core/domain/` | Invariants métier (`InventoryEngine`, Stock, À acheter, organise, noms, racines) |
| `test/core/database/` | Schéma courant, contraintes SQLite, réouverture |
| `test/core/backup/` | Export, restauration, médias, interruptions, formats pris en charge |
| `test/core/icons/` | Contrat `InventoryIconResolver` (priorité manuelle / automatique) |
| `test/app/tree/` | `TreeGesturePolicy`, `TreeInteractionCoordinator`, `TreeGeometryPolicy` |
| `test/app/` | Contrôleur / navigation / historique / recherche (sans figer le layout) |
| `test/helpers/engine_fixtures.dart` | Racines permanentes + `createUnderRoot` |

Les tests ne doivent **pas** dépendre de l’inventaire personnel de l’appareil.

---

## 2. Niveaux de vérification

| Niveau | Quand l’utiliser | Limite |
|---|---|---|
| Unitaire | Règles déterministes, transitions, politiques | Ne prouve pas le doigt |
| Persistance | FK, atomicité, réouverture, schéma 22 | Bases isolées (mémoire / temp) |
| Widget | Raccordement présentation ↔ coordinateur / contrôleur | Fragile si lié à la structure exacte des widgets |
| Intégration | Parcours multi-couches (backup + médias) | Pas un substitut de réception |
| Réception physique | Gestes, clavier Android, défilement, SAF, caméra | Obligatoire pour la qualité tactile |

Ne pas reproduire chaque garantie à tous les niveaux.

---

## 3. Garanties protégées (permanentes)

- Identité stable (renommage, déplacement) et `icon_key` manuelle.
- Hiérarchie : racines permanentes, `parentRequired`, cycles, frontières d’espaces.
- Valorisation exclusive, agrégations, cycle de vie retrait / suppression.
- Stock (5 niveaux : 1 / 3/4 / 2/4 / 1/4 / 0) et À acheter (création, acquisition, abandon, atomicité).
- Schéma courant : pas de tables catégories / colonne `show_advanced`.
- Sauvegarde / restauration : ids, relations, médias, actions (+ notes), rappels (états temporels), refus corrompu, recovery ; post-restore `cancelAll`+`reconcileAll`.
- Coordinateur : exclusivité sous-ligne, priorité, protection brouillon **création**, sessions.
- Gestes : matrice d’éligibilité, isolation touchSlop drag / balayage.
- Géométrie : hold d’ancrage pendant interaction / viewport réduit (relations, pas pixels).

Hors filet automatisé (réception) : triple clic au doigt, appui moyen 350 ms, clavier, ancrage « agréable », dialogues système.

---

## 4. Fixtures

Utiliser `EngineFixtures` (`goodsRoot` / `stockRoot` / `toBuyRoot` / `createUnderRoot`).

- Tout élément actif concerné a un parent (racine permanente ou descendant).
- Les générateurs d’id de backup démarrent à **≥ 100** pour éviter la collision avec les suffixes de racines (010 / 011 / 012).
- Ne jamais affaiblir un invariant métier pour faire passer une ancienne fixture.

---

## 5. Règles d’évolution de la suite

**Créer** un test seulement pour un contrat approuvé, un invariant durable ou une régression historique démontrée.

**Adapter** lorsque le modèle a évolué (ex. racines permanentes) mais que l’intention du test reste valide.

**Supprimer** lorsqu’il protège exclusivement une fonctionnalité abandonnée, une architecture morte, ou une assertion pixel / structure de widgets sans valeur contractuelle.

**Ignorer (`skip: true`)** uniquement avec justification explicite dans le nom ou un commentaire ARCH ; ne pas laisser d’échecs historiques inexpliqués.

Interdit : objectif de couverture de lignes ; tests sur méthodes privées ; mocks qui masquent le comportement réel ; temporisations arbitraires ; dépendance de production ajoutée seulement pour un test.

Réserve documentée (ARCH-03 / ARCH-05) : un **renommage modifié** n’est pas protégé comme un brouillon de création. Ne pas introduire de dialogue de confirmation sans validation utilisateur.

---

## 6. Commandes

```bash
# Suite permanente (recommandé sous Windows si sqlite3.dll verrouillé : --concurrency=1)
flutter test --concurrency=1

# Sous-ensembles
flutter test test/core/domain/
flutter test test/core/backup/
flutter test test/app/tree/
flutter analyze lib test
```

Si `PathAccessException` sur `build/native_assets/windows/sqlite3.dll` : terminer `flutter_tester.exe` / `dart.exe`, supprimer le DLL verrouillé, relancer.

Pas d’incrément de build ni d’APK lorsque seules les suites / la documentation de tests changent.

Exclusions documentées (ARCH-05) : 4 tests `skip` (FAB Material, recherche expansion, 2 scénarios `node_move` multi-racines) — ne pas les rouvrir sans besoin fonctionnel.
