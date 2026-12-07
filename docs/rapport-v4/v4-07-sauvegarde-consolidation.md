# V4-07 — Consolidation sauvegarde / restauration V4

**Date :** 6 décembre 2026  
**Livré :** `2.0.0+6126` · APK arm64 prêt (`versionCode` ABI **8126**)  
**Install Motorola :** en attente — appareil USB `moto g24 power` présent en état *Unknown*, interface ADB absente (aucune donnée touchée)  
**Sauvegarde :** format **2** / données **7** · SQLite Drift **22**

---

## 1. Modifications

| Domaine | Contenu |
|---|---|
| Contrat backup | Schéma données **7** : nœuds/médias V3 + `actions` (+ `notes`) + `reminders` (`anchor_at`, `snooze_until`, `enabled`, `interval_days`) |
| Compatibilité | Import **1–7** ; anciennes sauvegardes sans actions/rappels/notes acceptées |
| Restauration OS | `cancelAll` puis `reconcileAll` après succès (`InventoryApp._onInventoryRestored`) — pas de doublons ni schedules obsolètes |
| Validation | `snooze_until` typé ; round-trip notes / snooze / Off |
| Tests | `backup_export_test` (clés schéma 7) ; `backup_v4_roundtrip_test` |
| Docs | `invetory-v4.md`, `v4-contrats-actions-rappels.md`, blueprint V5 versionné (sans implémentation) |

Aucun changement ergonomique hors restauration/notifications.

---

## 2. Validations

| Preuve | Résultat |
|---|---|
| `flutter test test/core/backup/…` (export + V4 round-trip + actions) | OK |
| Install Motorola `adb install -r` arm64 | **Bloqué** — `adb devices` vide ; USB Motorola Status=Unknown |
| Données C8 sur appareil | Intactes (aucune opération device exécutée) |
| Dépôt | `main` = `origin/main` synchronisés |

---

## 3. Limites

- V4-06 (assistance durées) non livré — hors sauvegarde.
- Médias absents du seed C8 : couverts par tests médias existants, pas rejoués sur Motorola dans ce mandat.
- Parcours UI SAF bout-en-bout : dépend permissions appareil ; mécanisme inchangé.
- Réception utilisateur formelle de V4-07 : en attente.
- Install Motorola : reconnecter USB (transfert de fichiers + débogage USB autorisé), puis `adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-debug.apk`.

---

## 4. Commits publiés

| SHA | Message |
|---|---|
| `35c0a02` | feat(v4): add Actions, reminders and stock domain persistence |
| `61b4001` | feat(v4): schedule Android reminders with reconcile-after-restore path |
| `069d6f1` | feat(v4): deliver Actions space and shared tree interaction grammar |
| `8855065` | feat(v4): consolidate backup and restore for full V4 acquis |
| `dc521ca` | docs(v4): record V4 mandates, contracts and V5 blueprint |
| `4eb4dd0` | chore(v4): add reproducible demo seeds for temporal experimentation |
| `787b6ed` | docs(v4): record published commit SHAs for V4-07 backup report |
| `6047e95` | docs(v4): note Motorola ADB blocker for V4-07 install |

Commits docs de finalisation de table inclus sur `main`. Branche locale = `origin/main`.

---

## 5. Verdict

### **SAUVEGARDE V4 CONSOLIDÉE — ACQUIS PRÉSERVÉS (DEVICE NON TOUCHÉ) — DÉPÔT SYNCHRONISÉ — BLUEPRINT V5 INTÉGRÉ**

**Réserve :** install Motorola `+6126` non effectuée — ADB indisponible.
