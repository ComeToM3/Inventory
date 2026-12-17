# V4-16 — Préparation à la validation physique en conditions réelles

**Date :** 12 décembre 2026  
**Identifiant :** `v4-16` (mandat reçu : `V4-16`)  
**Appareil :** Motorola Moto G24 Power (`ZT322P23HJ`)  
**APK préparé / installé :** `2.0.0+6166` · artefact `dist/android/inventory-v4-16-preparation-validation-physique-2.0.0+6166-arm64-debug.apk` · `versionCode` observé **12166**  
**Données antérieures :** sauvegardées puis réinitialisées (`pm clear`)  
**Annexes :** `docs/rapport-v4/_v4-16/` · `dist/backups/v4-16/`  
**Références :** mécanisme `BackupExporter` / `.invbackup` ; racines `PermanentRoots` ; seeds `tool/seed_*.dart` (génération manuelle uniquement)

---

## 1. Sauvegarde réalisée

| Élément | Détail |
|---|---|
| Source | SQLite appareil `files/inventory.sqlite` (schéma **23**) avant reset |
| Contenu observé | 32 nœuds (goods 16 / stock 10 / to_buy 6) · 14 actions · 12 rappels |
| Mécanisme | `BackupExporter.buildFileBytes()` + `BackupCodec.decodeAndVerify` (même pipeline que Paramètres → sauvegarde) |
| Emplacement principal (hors app) | `dist/backups/v4-16/inventory-motorola-pre-v4-16-20261212-084256.invbackup` (**39 418** o) |
| Copie annexe projet | `docs/rapport-v4/_v4-16/` (sqlite pré-reset + même `.invbackup`) |
| Copie appareil (hors data app) | `/sdcard/Download/Inventory-v4-16/inventory-motorola-pre-v4-16-20261212-084256.invbackup` |
| Intégrité | **Vérifiée** (`decodeAndVerify` OK ; export test vert) |

Copie brute complémentaire : `docs/rapport-v4/_v4-16/inventory-pre-reset.sqlite`.

---

## 2. Version installée

| Champ | Valeur |
|---|---|
| `versionName` | `2.0.0` |
| `pubspec` / artefact | `+6166` |
| `versionCode` installé | **12166** (observé après `install -r`) |
| `firstInstallTime` | 2026-11-25 (préservé — pas d’uninstall) |
| Périmètre code | Arbre courant incluant acquis V4-15-C1 (précisions) et interventions parallèles présentes dans le working tree |

Les APK proto `dist/proto/v4-14-r01*` n’ont **pas** été installés (recherche, hors produit de validation réelle).

---

## 3. Opérations de réinitialisation

1. Force-stop Inventory.  
2. Export `.invbackup` vérifié (ci-dessus).  
3. Installation `install -r` de l’APK `+6166`.  
4. **`adb shell pm clear io.github.cometom3.inventory`** — Success (données applicatives effacées).  
5. Relance `MainActivity` ; inventaire SQLite neuf créé (`inventories` = 1).  
6. Constat immédiat post-clear : **0** action · **0** rappel · `inventory_reminder_schedules.xml` = map vide.  
7. Archivage du seed C8 présent sur l’appareil :  
   `/sdcard/Download/Inventory-C8/…c8….invbackup` → `/sdcard/Download/Inventory-archives/demo-seeds/` (hors chemin de restauration « évident »).

SQLite prêt « racines Inventaire seules » généré hors appareil pour reprise : `docs/rapport-v4/_v4-16/inventory-blank-roots.sqlite` (3 racines `Inventaire`, 0 action, 0 rappel).

---

## 4. Neutralisation des seeds

| Point | Constat |
|---|---|
| Auto-injection au démarrage / update | **Absente** dans le code produit (aucune restauration automatique d’assets `.invbackup`) |
| Seeds de développement | Conservés sous `tool/seed_*.dart` — génération **manuelle** uniquement |
| Risque résiduel | Restauration **volontaire** d’un ancien `.invbackup` depuis Fichiers / Paramètres |
| Mesure prise | Seed C8 déplacé hors `Download/Inventory-C8/` vers `Inventory-archives/demo-seeds/` |

Les prochaines `install -r` conservent les données utilisateur (pas d’uninstall, pas de clear implicite).

---

## 5. État initial des quatre espaces / rappels

| Contrôle | Résultat | Niveau |
|---|---|---|
| Actions = 0 | Observé SQLite post-clear | **Observé (données)** |
| Rappels = 0 | Observé SQLite + prefs schedules vides | **Observé (données)** |
| Pas de demo nodes pré-chargés | Table `nodes` vide juste après clear (racines créées au premier `ensurePermanentRoot` UI) | **Observé (données)** |
| Biens / Stock / À acheter / Actions — UI « Inventaire » seul | **Non capturé** — voir limites | En attente |

---

## 6. Limites

- Après clear, le **NotificationShade** est resté bloqué au premier plan ; les injections ADB Inventory ont été refusées (garde-fou). Un **reboot** a été tenté pour rétablir l’UI.  
- Le reboot a **coupé le débogage sans fil** ; l’appareil (`192.168.0.51`) répond au ping mais **aucun service ADB** n’est redécouvert (`adb devices` vide ; mDNS sans service).  
- En conséquence : **pas** de captures UI des quatre espaces vierges, **pas** de confirmation visuelle « Inventaire » seul, **pas** de laisser Inventory ouvert sous contrôle ADB.  
- Dès réactivation du débogage sans fil (ou USB) : lancer Inventory → les racines `Inventaire` se créent via `ensurePermanentRoot` ; optionnellement pousser `inventory-blank-roots.sqlite` si une session n’a pas encore matérialisé les racines.

---

## 7. Verdict

**Favorable sous réserves — sauvegarde vérifiée, APK récent installé, données applicatives réinitialisées, seeds non auto-réinjectés — qualification UI / ouverture contrôlée en attente de reconnexion ADB.**

Objectif de préparation des **données** satisfait. Objectif « laisser Inventory ouvert sur l’état vierge » **non clôturé visuellement** tant que l’ADB n’est pas rétabli.

**Arrêt** du mandat V4-16 hors reconnexion éventuelle. Pas de commit.
