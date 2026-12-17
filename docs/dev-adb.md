# Connexion ADB et qualification Android — Inventory

## Principes

- Accepter **USB** et **Wi‑Fi** (débogage sans fil).
- Détecter dynamiquement l’appareil via `adb devices -l` — **ne jamais coder en dur** l’IP, le port ni l’identifiant comme seule source de vérité.
- Privilégier une connexion **déjà disponible** dans `adb devices`.
- USB = secours si le Wi‑Fi échoue.
- Installer uniquement avec `adb -s <identifiant_actif> install -r <apk>` (ou `python tool/adb_inventory.py install <apk>`).
- **Ne jamais** utiliser `flutter install`.
- Sur l’appareil de qualification, **Inventory est la seule application autorisée** (voir § Qualification interactive et référentiel §7.3).

## Identité applicative (impérative)

| Champ | Valeur |
|---|---|
| Package | `io.github.cometom3.inventory` |
| Activité lanceur | `io.github.cometom3.inventory/.MainActivity` |

**Interdiction** d’utiliser un autre package, un identifiant inventé ou « probable » (ex. `com.inventory.app`).

Garde-fou réutilisable : `tool/adb_inventory.py` (constante `PKG` unique).

## Détection

```powershell
adb devices -l
adb mdns services
```

Ou :

```powershell
python tool/adb_inventory.py devices
```

Services mDNS utiles (ne pas confondre) :

| Service | Usage |
|---|---|
| `_adb-tls-pairing._tcp` | Port d’**association** → `adb pair` |
| `_adb-tls-connect._tcp` | Port de **connexion** → `adb connect` |

Si mDNS est vide, lire les ports sur l’écran **Débogage sans fil** du téléphone.

## Association Wi‑Fi (une fois par poste / après oubli)

1. Sur le Motorola : Options pour les développeurs → Débogage sans fil → **Associer un appareil avec un code d’association**.
2. Noter `IP:port_association` et le code temporaire (6 chiffres).
3. Sur Windows :

```powershell
adb pair <IP>:<port_association>
```

Saisir le code lorsqu’il est demandé. Ne pas enregistrer le code dans le dépôt ni les rapports.

## Connexion Wi‑Fi

Sur l’écran principal du débogage sans fil, noter `IP:port_connexion` (différent du port d’association).

```powershell
adb connect <IP>:<port_connexion>
adb devices -l
```

Utiliser ensuite l’identifiant affiché (souvent `<IP>:<port_connexion>`), ou `-s` / `ANDROID_SERIAL`.

## USB (secours)

```powershell
adb devices -l
```

Serial historique Motorola Moto G24 Power : `ZT322P23HJ` (à confirmer à chaque session, ne pas hardcoder comme seule vérité dans les scripts).

## Installation Inventory

```powershell
adb -s <identifiant_actif> install -r <chemin_apk_arm64>
```

```powershell
python tool/adb_inventory.py -s <identifiant_actif> install <chemin_apk_arm64>
```

### Convention `versionCode` (décalage arm64)

- `pubspec.yaml` porte le numéro logique `+6xxx` (ex. `2.0.0+6141`).
- Les APK arm64 installés sur le Motorola de référence utilisent la série `8xxx` (`+2000`, héritée d’un split-per-abi antérieur).
- Avant tout build destiné à l’appareil, vérifier le `versionCode` actuellement installé (`python tool/adb_inventory.py version` ou `dumpsys package io.github.cometom3.inventory`) et passer `--build-number=<installé + 1>` à `flutter build apk --debug --target-platform android-arm64`.

## Qualification interactive (impératif — V4-REF-02 / V4-REF-03 / C1)

`adb shell input` est **global** : toute injection atteint la fenêtre au premier plan, pas « le package Inventory » par magie. Les contrôles de focus de `tool/adb_inventory.py` sont un **garde-fou**, pas une isolation absolue.

### Remise au premier plan vs redémarrage

| Commande | Effet |
|---|---|
| `ensure` | `am start -W` **sans** `force-stop` — préserve processus / navigation / saisie |
| `restart` (ou `launch`) | `force-stop` Inventory puis `am start -W` — cold start **volontaire** |

```powershell
python tool/adb_inventory.py ensure
python tool/adb_inventory.py restart   # seulement si un redémarrage est voulu
```

Préférer `am start -W` / `ensure` à `monkey`.

### Règles

1. Résoudre l’appareil (`devices` / `-s`) avant toute commande.
2. S’assurer qu’Inventory est au premier plan (`ensure` ou déjà ouvert).
3. **Avant chaque injection** : vérifier le premier plan.

```powershell
python tool/adb_inventory.py focus
# exit 0 seulement si Inventory est au premier plan
```

4. Injecter **uniquement** via le garde-fou :

```powershell
python tool/adb_inventory.py tap <x> <y>
python tool/adb_inventory.py swipe <x1> <y1> <x2> <y2> [duration_ms]
```

Si Inventory n’est **pas** au premier plan au moment de l’appel : l’injection est **annulée** (`RESULT=cancelled`, exit `6`). Une récupération `ensure` éventuelle **n’exécute pas** le geste ; il faut re-qualifier l’écran puis rappeler la commande.

5. Si le focus est perdu **après** une injection exécutée : `RESULT=focus_lost_after` (exit `4`) — la récupération de focus ne masque pas l’échec de continuité.
6. Si Inventory ne peut pas être remis au premier plan : **interrompre** l’intervention et signaler le blocage.
7. Vérifier l’état d’interface (dump / libellés utiles) avant les gestes qui en dépendent ; ne pas taper pendant « Chargement de l’inventaire… » si le parcours l’exige.
8. **Interdit** : `KEYCODE_HOME` en qualification.
9. `KEYCODE_BACK` : seulement avec autorisation explicite et Inventory déjà au premier plan :

```powershell
python tool/adb_inventory.py back --allow-back
```

Sans `--allow-back` : `RESULT=refused` (exit `5`). Après BACK, un exit `0` n’est renvoyé que si Inventory reste au premier plan.

10. **Interdit** : consultation / manipulation / fermeture d’apps hors Inventory « pour nettoyer l’écran ».
11. **Install** : `python tool/adb_inventory.py install <apk>` refuse tout APK dont le package n’est pas vérifié comme `io.github.cometom3.inventory`.

### Codes résultat (`RESULT=…`)

| RESULT | Signification |
|---|---|
| `success` | Action demandée effectuée (et focus Inventory OK le cas échéant) |
| `refused` | Refus de politique (BACK, APK non Inventory, etc.) |
| `cancelled` | Geste **non exécuté** (pas de focus avant) ; `recovery=ok|failed|skipped` |
| `focus_lost_after` | Geste envoyé puis perte de focus |
| `focus_absent` / `recovery_failed` | Diagnostic / échec de remise au premier plan |

### Sobriété des preuves

- Privilégier code, logs, dumps ciblés et observations nécessaires.
- Pas de captures / vidéos systématiques.
- **Aucun screenrecord / vidéo** sans autorisation explicite de l’utilisateur.
- Ne pas accumuler d’artefacts intermédiaires inutiles ni substituer une pile de preuves techniques à la réception physique utilisateur.

## Reconnexion

```powershell
adb disconnect
adb connect <IP>:<port_connexion>
adb devices -l
```

Si `unauthorized` / échec TLS : refaire l’association (`adb pair`).

## Pièges connus

- `adb connect` sur un **port d’association** échoue toujours — utiliser `adb pair` d’abord, puis le **port de connexion**.
- Profil réseau Windows **Public** peut empêcher la découverte mDNS ; la connexion manuelle par IP:port reste possible après association.
- Un seul `adb.exe` recommandé : Android SDK Platform-Tools.
- Poursuivre des `input tap` après perte de focus envoie les gestes dans une autre application (cause démontrée V4-REF-02).
- `force-stop` / `monkey` sur un **mauvais** package laisse une app étrangère au premier plan.

## Références

- Référentiel permanent §7.3
- `docs/rapport-v4/v4-ref-02-diagnostic-interactions-android-hors-inventory.md`
- `docs/rapport-v4/v4-ref-03-consolidation-discipline-operationnelle-android-qualification.md`
- `tool/adb_inventory.py`
