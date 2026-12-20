# Connexion ADB et qualification Android — Inventory

## Principes

- Accepter **USB** et **Wi‑Fi** (débogage sans fil).
- Détecter dynamiquement l’appareil via `adb devices -l` — **ne jamais coder en dur** l’IP, le port ni l’identifiant comme seule source de vérité.
- Privilégier une connexion **déjà disponible** dans `adb devices`.
- USB = secours si le Wi‑Fi échoue.
- Installer uniquement avec `adb -s <identifiant_actif> install -r <apk>` (ou `python tool/adb_inventory.py install <apk>`).
- **Ne jamais** utiliser `flutter install`.
- Sur l’appareil de qualification, **Inventory est la seule application autorisée** (voir § Qualification interactive et `.cursor/rules/inventory-project.mdc` §6).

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

**Quand :** à la clôture d’un ensemble cohérent de modifications, après la suite complète, ou sur demande explicite du propriétaire. Pas de compilation ni d’installation après chaque modification intermédiaire (`docs/testing.md` §9).

```powershell
adb -s <identifiant_actif> install -r <chemin_apk>
```

```powershell
python tool/adb_inventory.py -s <identifiant_actif> install <chemin_apk>
```

### `versionCode` : origine, variantes et vérification (actualisé V4-REF-10)

**Origine.** `android/app/build.gradle.kts` reprend `versionCode = flutter.versionCode`. Il n’y a aucun décalage propre au projet. La valeur produite est le `--build-number` passé à `flutter build`, ou à défaut le numéro après `+` dans `pubspec.yaml`. Le numéro du `pubspec` (`2.0.0+6196` au 17/12/2026) est **sans relation fixe** avec le code installé. **Aucune formule ne doit être inscrite** : le code installé se lit sur l’appareil.

**Variantes produites** (constat sur les artefacts locaux du 16/12/2026, lu avec `aapt dump badging`) :

| Commande | Artefact | `versionCode` |
|---|---|---|
| `flutter build apk --debug --build-number=N` | `build/app/outputs/flutter-apk/app-debug.apk` (copie identique : `apk/debug/app-debug.apk`) — APK **universel** | `N` |
| `… --split-per-abi --build-number=N` | `app-armeabi-v7a-*.apk` / `app-arm64-v8a-*.apk` / `app-x86_64-*.apk` | `N+1000` / `N+2000` / `N+4000` (décalage Flutter par ABI) |

La procédure antérieure parlait de « `+2000` / série 8xxx ». Ce décalage ne vaut que pour l’APK arm64 **découpé par ABI**. Ce n’est pas une règle générale. Au 17/12/2026, l’appareil porte `versionCode` **14199** (`versionName` 2.0.0). Le `base.apk` installé a la même empreinte SHA-256 que l’APK **universel** debug local (`36081a47…650b`), dont `output-metadata.json` indique 14199.

**Avant une compilation destinée à l’appareil** (mandat autorisant compilation et installation) :

1. Lire le code installé : `python tool/adb_inventory.py -s <id> version` (`versionCode`, `versionName`, `firstInstallTime`, `lastUpdateTime`).
2. Choisir `N` de sorte que le `versionCode` **produit** par la variante soit au moins égal au code installé + 1, en tenant compte du décalage par ABI s’il y a découpage. Ne modifier ni `pubspec.yaml` ni la version produit sans mandat.
3. Après compilation, contrôler le code produit : `build/app/outputs/apk/debug/output-metadata.json` (APK universel) ou `aapt dump badging <apk>`. Noter la SHA-256 de l’APK.

**Installation cumulative et contrôle :**

1. `python tool/adb_inventory.py -s <id> install <apk>`, qui vérifie le package puis exécute `install -r`. Un `versionCode` inférieur est refusé par Android : ne jamais contourner ce refus par une désinstallation.
2. Relire `version` : le `versionCode` attendu doit être présent, `lastUpdateTime` doit avoir changé et **`firstInstallTime` doit être inchangé**, ce qui prouve une installation cumulative avec données conservées.
3. Empreinte installée : `adb -s <id> shell pm path io.github.cometom3.inventory`, puis `adb -s <id> shell sha256sum <chemin base.apk>` (sous Git Bash, préfixer `MSYS_NO_PATHCONV=1`). La comparer à la SHA-256 de l’APK local.

## Sauvegarde et réinitialisation des données d’Inventory (V4-REF-21)

Les données de l’appareil de qualification sont des **données utilisateur**. Une sauvegarde se fait en lecture seule. La réinitialisation est **destructive** : elle n’est exécutée qu’avec une autorisation explicite du propriétaire, propre à cette opération, et après une sauvegarde vérifiée.

**Contenu privé d’Inventory** (`/data/data/io.github.cometom3.inventory`, APK debug donc `run-as` disponible) :

- `files/inventory.sqlite` : base Drift, journal `delete`, sans fichier `-wal` ;
- `files/photos/` et `files/documents/` : médias ;
- `shared_prefs/` : caches d’apparence et planification des rappels, reconstruits depuis la base ;
- `cache/`, `code_cache/` et `app_flutter/` : caches et ressources régénérés.

Aucun stockage externe propre n’existe (`/storage/emulated/0/Android/data/<package>` absent au 18/12/2026). Les fichiers `.invbackup` exportés vers `Download` relèvent du stockage partagé et ne font pas partie des données de l’application.

**Sauvegarde brute** (copie exacte, lecture seule) :

```bash
adb -s <id> exec-out "run-as io.github.cometom3.inventory tar -cf - files shared_prefs" > donnees-privees.tar
adb -s <id> shell "run-as io.github.cometom3.inventory sha256sum files/inventory.sqlite"   # à comparer à la copie extraite
```

Vérifications :

1. Empreinte identique entre la base de l’appareil et la base extraite.
2. `PRAGMA integrity_check` = `ok` sur la copie, ouverte en lecture seule.
3. Optionnellement, export au format `.invbackup` depuis la copie par le code de l’application (`BackupExporter.buildFileBytes`), puis restauration dans une base vierge (`BackupRestorer`) et comparaison table par table.

**Réinitialisation** (après autorisation) :

1. Vérifier l’appareil et le package : `python tool/adb_inventory.py -s <id> version`.
2. Exécuter `adb -s <id> shell pm clear io.github.cometom3.inventory`.
3. Effets de cette commande :
   - efface **toutes** les données privées d’Inventory et arrête l’application ;
   - annule ses alarmes et ses notifications ;
   - peut retirer les autorisations accordées à l’exécution (notifications, alarmes exactes), qui seront alors redemandées par Inventory.
4. Ce que la commande ne touche pas :
   - l’APK installé, son `versionCode` et `firstInstallTime` ;
   - le stockage partagé (`Download`) ;
   - les autres applications.
5. Contrôler ensuite : `version` inchangé, puis `ensure` et `focus`. Le choix du profil (Domestique ou Entreprise) de la première utilisation doit s’afficher (ENV-01). La réinitialisation efface les deux profils et le registre `profiles.json`.
   Si Android redemande l’autorisation des notifications (fenêtre de `com.google.android.permissioncontroller`, observée en V4.1-REF-22), `focus` échoue et l’invite d’orientation reste dessous : ne pas répondre à la place du propriétaire. L’état vierge se vérifie alors en lecture seule dans la base (trois racines `Inventaire`, aucune préférence `environment.*`).

**Restauration**, au choix :

- dans Inventory, Paramètres › Restaurer, à partir du `.invbackup` ;
- copie brute exacte : Inventory arrêté, puis `adb -s <id> exec-in "run-as io.github.cometom3.inventory tar -xf -" < donnees-privees.tar`. Le `versionCode` installé doit être identique ou supérieur, avec le même schéma ou un schéma migrable.

Ne jamais désinstaller pour réinitialiser.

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

- `.cursor/rules/inventory-project.mdc` §6 (ancien « référentiel permanent §7.3 », voir `docs/INDEX.md` §7)
- `docs/rapport-v4/v4-ref-02-diagnostic-interactions-android-hors-inventory.md`
- `docs/rapport-v4/v4-ref-03-consolidation-discipline-operationnelle-android-qualification.md`
- `tool/adb_inventory.py`
