# V3-ARCH-04-C2 — Vérification finale et simplification des contraintes de migration

**Date :** 4 décembre 2026  
**Base livrée avant C2 :** `2.0.0+4094` / Motorola **6094**, schéma SQLite **18**  
**Livré C2 :** `2.0.0+4095` → Motorola **6095**  
**Verdict :** **EN ATTENTE DE VALIDATION UTILISATEUR**

---

## 1. Infobulles — trois espaces (observé appareil)

Appareil : Motorola connecté (`adb`), APK **6095**, base réinitialisée puis peuplée pour les trois espaces.

| Espace | Maintien ~550–600 ms sur `+` | Bulle descriptive |
|---|---|---|
| Biens (`Salon`) | Ouverture de « Ajouter » au relâchement (tap) | **Aucune** pendant le maintien |
| Stock (`Cave`) | Idem | **Aucune** |
| À acheter (`Chaise` / `+` racine) | Idem | **Aucune** |

Captures : `dist/android/arch04-c2-biens-medium.png`, `arch04-c2-stock-medium.png`, `arch04-c2-acheter-medium.png`, `arch04-c2-biens-plus-hold.png`.

**Code (non rejoué en C2 pour suppression) :** les `Tooltip` / `IconButton.tooltip` de l’arbre ont déjà été retirés en C1 (`_TrailingCircleButton`, crayon, balayage, valorisation inline → `Semantics` uniquement). Aucune bulle descriptive résiduelle observée ; aucun mécanisme d’arbre à supprimer supplémentaire.

Libellés d’accessibilité conservés (`content-desc` : « Ajouter », « Modifier », « Vendre », etc.).

---

## 2. Interactions essentielles (observé appareil)

| Interaction | Biens | Stock | À acheter |
|---|---|---|---|
| Appui moyen (~400 ms) → sous-ligne | Oui — crayon `Modifier` sans info complémentaire | Oui | Oui |
| Crayon | Ouvre « Modifier Emplacement » (`Salon`) | Présent | Présent |
| Clic simple / création rapide | Création `Salon` puis `Lampe` | `Cave` puis `Vis` | `Chaise` sous racine |
| Balayage | Oui — `Vendre` / `Donner` / `Réparer` / `Aucun` | Non rejoué exhaustivement | Non rejoué exhaustivement |
| Retour état normal | Oui après annulation fiche / fermeture balayage / navigation onglets | Oui | Oui |
| Interactions successives | Création → medium → crayon → annuler → + enfant → balayage | Création → medium | Création → medium |

**Déplacement par appui long :** non démontré de bout en bout au doigt via ADB (`LongPressDraggable`, délai 850 ms). Mécanisme toujours présent dans le code ; pas d’anomalie constatée sur les autres gestes.

---

## 3. Migrations / réparations résiduelles (évaluation)

Mécanismes C1 liés à l’incident FK (`RENAME` → `nodes_old_v16`, rebuild v17, réparation v18) :

- **Plus nécessaires** pour un produit dont la conservation des bases de développement intermédiaires n’est pas une contrainte.
- Une migration corrective supplémentaire v18→v19 serait disproportionnée.
- Continuité officielle : **sauvegarde / restauration** (format publié, data schema **4**).

---

## 4. Stratégie SQLite retenue

**Conservation du schéma courant (18) + `onUpgrade` par reconstruction propre.**

Justification :

1. Le modèle courant est déjà propre (pas de `categories` / `node_categories` / `show_advanced` / `description` / `unit_cost_cents`).
2. L’utilisateur autorise la perte de l’inventaire personnel de développement.
3. Remplacer les chaînes v16→v17→v18 par un drop + `createAll` + inventaire / racines par défaut élimine la dette FK sans nouvelle migration palliative.
4. Les formats de sauvegarde publiés restent le chemin de continuité ; non abandonnés.

Alternative écartée : conserver les migrations intermédiaires « pour ne rien casser » alors qu’elles sont la source de la complexité FK.

---

## 5. Mécanismes supplémentaires retirés (C2)

| Élément | Traitement |
|---|---|
| `_migrateToV16` / `_migrateToV17` / réparation FK v18 incrémentale | Remplacés par `_recreateCurrentSchema` si `from < to` |
| Obligation de valider une migration v16→v18 réelle | Abandonnée (décision utilisateur C2) |

Aucun retrait supplémentaire d’UI / de fiches / d’ergonomie.

---

## 6. Intégrité du modèle courant

### Base propre après `pm clear` + premier boot (puis force-stop / relance)

| Contrôle | Résultat |
|---|---|
| `PRAGMA user_version` | **18** |
| `PRAGMA integrity_check` | **ok** |
| `PRAGMA foreign_key_check` | **0** ligne |
| Racines permanentes | `Inventaire` ×3 (`goods` / `stock` / `to_buy`) |
| Tables obsolètes | Absentes (`categories`, `node_categories`) |
| Colonnes obsolètes `nodes` | Absentes (`show_advanced`, `description`, `unit_cost_cents`) |
| Colonnes conservées | `barcode_ref`, achat, `stock_unit`, `condition`, `icon_key`, docs/mouvements présents |

### Après opérations métier + redémarrage (observé)

| Espace | Nœuds |
|---|---|
| goods | racine + `Salon` + `Lampe` |
| stock | racine + `Cave` + `Vis` |
| to_buy | racine + `Chaise` |

`foreign_key_check` toujours vide ; hiérarchie `Lampe`→`Salon`→racine goods intacte après `force-stop` / relance (UI Biens : Inventaire (1) → Salon (1) → Lampe).

### Tests automatisés (exécutés)

- `test/core/database/inventory_database_test.dart` — schéma sans structures obsolètes, contraintes, upgrade ancien schéma → recreate : **OK**
- `test/core/backup/backup_arch04_c2_roundtrip_test.dart` — export/restore schéma courant : **OK**

---

## 7. Export et restauration

| Preuve | Nature | Résultat |
|---|---|---|
| `backup_arch04_c2_roundtrip_test.dart` | Automatisé | IDs et relations conservés après export → restore |
| Écran Paramètres (appareil) | Observé | Actions « Sauvegarder l’inventaire » / « Restaurer une sauvegarde » présentes |
| Round-trip fichier `.invbackup` via sélecteur Android | Non exécuté | Bloqué par le dialogue système de fichiers (hors automatisation ADB fiable) |

Contrat data schema **4** inchangé (clés JSON nulles / tableaux vides pour compatibilité des formats publiés).

---

## 8. Réinitialisation réalisée

| Action | Détail |
|---|---|
| `adb shell pm clear io.github.cometom3.inventory` | **Success** — uniquement le package Inventory |
| Motif | Valider initialisation propre du schéma 18 après simplification `onUpgrade` ; inventaire perso de développement non conservé (autorisation utilisateur) |
| Effet | Base vide puis racines créées ; données de test C2 créées ensuite |

Aucune autre application touchée.

---

## 9. Fichiers modifiés (périmètre C2)

Principaux :

- `lib/core/database/inventory_database.dart` — `onUpgrade` → `_recreateCurrentSchema`
- `lib/core/database/inventory_database.g.dart` — (état schéma 18, généré)
- `test/core/database/inventory_database_test.dart` — garanties modèle courant / recreate
- `test/core/backup/backup_arch04_c2_roundtrip_test.dart` — **nouveau**
- `pubspec.yaml` — `2.0.0+4095`

Les suppressions d’infobulles d’arbre relèvent de **C1** (déjà livrées) ; C2 les a **vérifiées**, pas réécrites.

---

## 10. Version effectivement validée

| Artefact | Valeur |
|---|---|
| `pubspec` | `2.0.0+4095` |
| `versionCode` installé | **6095** |
| Schéma SQLite | **18** |
| Installation | `adb install -r` (pas `flutter install`) |

---

## 11. Limites des vérifications

- Gestes via **ADB** (swipe durée fixe), pas une réception digitale exhaustive utilisateur.
- Appui long **déplacement** non démontré de bout en bout.
- Export/restore **fichier** sur l’appareil non bouclé (SAF) ; preuve principale = test automatisé + présence UI Paramètres.
- Premier écran après `pm clear` est resté un spinner jusqu’à un `force-stop` / relance (orthographe titres ~3 s + init) ; ensuite UI stable.
- Pas d’audit général ; pas de batterie de migrations historiques v16→v18.

---

## 12. Verdict de préparation pour V3-ARCH-03

| Critère | Statut |
|---|---|
| Bulles descriptives abandonnées (3 espaces) | Observé OK |
| Gestes essentiels (medium, crayon, création, balayage Biens) | Observé OK |
| Modèle courant propre + intégrité FK | Démontré (appareil + tests) |
| Migrations intermédiaires de développement | Simplifiées (recreate) |
| Sauvegarde format courant | Test OK ; UI présente |
| Assainissement ARCH-04 / C1 / C2 | **Prêt à clôturer côté technique** sous réserve validation utilisateur |

**Préparation V3-ARCH-03 : OUI**, sous réserve de validation utilisateur de cette réception.

V3-ARCH-03 **non démarré**. Aucun commit / push.

---

## Distinction observé / code seul

| Sujet | Observé appareil | Code / tests seulement |
|---|---|---|
| Absence de bulles | Oui (3 espaces) | Confirmé absence `Tooltip` arbre |
| Sous-ligne + crayon | Oui | — |
| Crayon fonctionnel | Oui (Biens) | — |
| Balayage | Oui (Biens) | Semantics sans Tooltip (C1) |
| Persistance après restart | Oui | — |
| `integrity_check` / FK | Oui (copie SQLite) | + tests |
| Export/restore | UI Paramètres vue | Round-trip automatisé |
| Recreate `onUpgrade` | — | Tests + lecture code |
| Drag appui long | Non démontré | Mécanisme présent |
