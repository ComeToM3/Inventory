# Connexion ADB — Inventory (USB et Wi‑Fi)

## Principes

- Accepter **USB** et **Wi‑Fi** (débogage sans fil).
- Détecter dynamiquement l’appareil via `adb devices -l` — **ne jamais coder en dur** l’IP, le port ni l’identifiant.
- Privilégier une connexion **déjà disponible** dans `adb devices`.
- USB = secours si le Wi‑Fi échoue.
- Installer uniquement avec `adb -s <identifiant_actif> install -r <apk>`.
- **Ne jamais** utiliser `flutter install`.

## Détection

```powershell
adb devices -l
adb mdns services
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

Utiliser ensuite l’identifiant affiché (souvent `<IP>:<port_connexion>`).

## USB (secours)

```powershell
adb devices -l
```

Serial historique Motorola Moto G24 Power : `ZT322P23HJ` (à confirmer à chaque session, ne pas hardcoder dans les scripts).

## Installation Inventory

```powershell
adb -s <identifiant_actif> install -r <chemin_apk_arm64>
```

### Convention `versionCode` (décalage arm64)

- `pubspec.yaml` porte le numéro logique `+6xxx` (ex. `2.0.0+6141`).
- Les APK arm64 installés sur le Motorola de référence utilisent la série `8xxx` (`+2000`, héritée d’un split-per-abi antérieur).
- Avant tout build destiné à l’appareil, vérifier le `versionCode` actuellement installé (`adb -s <id> shell dumpsys package io.github.cometom3.inventory | rg versionCode`) et passer `--build-number=<installé + 1>` à `flutter build apk --debug --target-platform android-arm64`.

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
