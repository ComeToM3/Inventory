# M5.5 — Clôture Git et référence officielle Inventory V2

**Date :** 25 novembre 2026  
**Mandat :** Clôture Git uniquement — aucun changement fonctionnel, aucune recompilation, aucune intervention appareil  
**Rapport :** local (non inclus dans le commit officiel `v2.0.0`)

---

## 1. Résumé exécutif

La référence Git officielle d’Inventory V2.0.0 est établie et publiée.

- Commit : `069693da02959a6af08f96ea6e6365aca09ed5ee`
- Tag annoté : `v2.0.0` → même commit
- Publié sur `origin/main` et `origin` tags
- APK officiel intact (SHA-256 inchangé)
- Aucun secret dans le commit
- Aucun développement V3

**Verdict : INVENTORY V2 — CLÔTURE GIT VALIDÉE**

---

## 2. État Git initial

| Élément | Valeur |
|---|---|
| Branche | `main` |
| HEAD | `1d6b69be2a026faecbac745acfcf17788d13dbe6` |
| Sync | `main` = `origin/main` |
| Remote | `https://github.com/ComeToM3/Inventory.git` |
| Tag `v2.0.0` | Absent localement et à distance |
| Working tree | Modifications INTER-03-C + versionnement M5.4 + docs/rapports non commités ; `dist/` non suivi |

---

## 3. Fichiers enregistrés et exclusions

### Inclus (137 fichiers)

- Sources INTER-03-C : `app_strings.dart`, `inventory_tree_controller.dart`, `inventory_ui.dart`, `purchase_models.dart`
- Suppressions : `inventory_advanced_section.dart`, `persistence_check_controller.dart`, `persistence_check_screen.dart`
- Versionnement : `pubspec.yaml` → `2.0.0+4051`
- Plan directeur : `docs/Inventory-v2.md`
- Rapports : INTER-02, INTER-03, INTER-03-C, M5.3-D, M5.4
- Notes : `docs/rapport-v2/notes-version-2.0.0.md`
- Preuves UI : `docs/rapport-v2/_m53d/`, `docs/rapport-v2/_m54/`

### Exclus volontairement

| Exclusion | Motif |
|---|---|
| `dist/**` (APK, `.sha256`, INSTALL/REBUILD locaux) | Artefacts binaires historiquement hors Git (`*.apk` gitignored) |
| `android/key.properties` | Secrets de signature |
| Keystores / `.jks` | Secrets |
| Bases SQLite, `.invbackup`, caches, `build/` | Données / temporaires |
| Le présent rapport M5.5 | Conservé local pour ne pas déplacer le commit tagué |

### Distinction compilation / documentation

- **Sources de compilation M5.4 :** code INTER-03-C + `pubspec.yaml` `2.0.0+4051` (présents dans le commit).
- **Documentation / preuves :** plan directeur et rapports M5.3-D/M5.4, dossiers `_m53d` / `_m54` (enregistrés dans le même commit de clôture).
- **Reproductibilité binaire exacte :** non revendiquée (aucune recompilation comparative dans M5.5).

---

## 4. Vérification d’absence de secrets

| Contrôle | Résultat |
|---|---|
| Noms de fichiers staged (`key.properties`, `.jks`, `.apk`, credentials) | Aucun |
| Scan contenu (mots de passe / clés privées / tokens) | Aucun hit |
| `android/key.properties` | Présent localement, gitignored, non commités |

---

## 5. Vérification de l’artefact officiel

| Contrôle | Résultat |
|---|---|
| Fichier | `dist/android/Inventory-v2.0.0-arm64-release-vc6051.apk` |
| Empreinte recalculée | `3663833136096f34f740be65ff93054d0cb0fe36e2186653765b95d5e00a4833` |
| Correspondance M5.4 | **OK** |
| Régénération | Non effectuée |
| Ajout Git | Non (convention `*.apk`) |

Traçabilité documentaire versionnée : `notes-version-2.0.0.md` + `m5-4-livraison-officielle-cloture-v2.md` (nom, version, versionCode, ABI, SHA-256, commande de build, DN certificat production non secret).

---

## 6. Commit officiel

| Champ | Valeur |
|---|---|
| Message | `release: finalize Inventory v2.0.0` |
| SHA complet | `069693da02959a6af08f96ea6e6365aca09ed5ee` |
| Parent | `1d6b69be2a026faecbac745acfcf17788d13dbe6` |
| Stats | 137 fichiers, +1843 / −471 |

---

## 7. Tag annoté `v2.0.0`

| Champ | Valeur |
|---|---|
| Type | Annoté |
| Cible | `069693da02959a6af08f96ea6e6365aca09ed5ee` |
| Contenu | Inventory V2 ; 2.0.0 ; versionCode 6051 ; APK ARM64 release ; livraison 2026-11-25 ; SHA-256 de l’artefact |
| Remplacement de tag existant | Non applicable (création neuve ; correction d’annotation locale avant push uniquement) |

---

## 8. Résultats des push

| Opération | Résultat |
|---|---|
| `git push origin main` | `1d6b69b..069693d  main -> main` |
| `git push origin v2.0.0` | `* [new tag] v2.0.0 -> v2.0.0` |
| Force push | Non utilisé |

---

## 9. Vérification du dépôt distant

| Contrôle | Résultat |
|---|---|
| `HEAD` local | `069693da02959a6af08f96ea6e6365aca09ed5ee` |
| `origin/main` | Identique |
| `v2.0.0^{}` (commit peelé) | Identique |
| Tag distant présent | Oui (`refs/tags/v2.0.0`) |
| Modifications V2 pertinentes non enregistrées | Aucune (seul `?? dist/` local) |

---

## 10. État Git final

| Élément | Valeur |
|---|---|
| Branche | `main` synchronisée avec `origin/main` |
| Tag | `v2.0.0` local + distant |
| Working tree | Propre hors `dist/` (artefacts locaux) |
| Rapport M5.5 | Local uniquement (`docs/rapport-v2/m5-5-cloture-git-v2.md`) |

---

## 11. Réserves documentaires conservées

Conservées telles que documentées en M5.3-D / M5.4 — **non transformées en validations** :

| Réserve | Statut |
|---|---|
| Acquisition besoin → Biens / Stock | Non rejouée en réception finale release |
| Export effectif `.invbackup` | Non démontré bout-en-bout |
| Restauration contrôlée + médias après redémarrage | Non démontrée |
| Caméra / galerie / docs / DnD doigt | Non rejoués en M5.4 |
| Refus de sauvegarde avant wipe | N’est **pas** une preuve du mécanisme de sauvegarde |

Clôture Git autorisée sans nouvelle campagne de validation.

Fonctionnalités effectivement démontrées en M5.4 (démarrage, 3 espaces, création/consultation bien, persistance, accès Paramètres/sauvegarde) restent distinguées des réserves ci-dessus.

---

## 12. Confirmation absence V3

Aucune branche V3, aucune conception V3, aucune modification fonctionnelle hors périmètre de clôture.

---

## 13. Verdict final

**INVENTORY V2 — CLÔTURE GIT VALIDÉE**

**STOP** — attendre les instructions de l’utilisateur.
