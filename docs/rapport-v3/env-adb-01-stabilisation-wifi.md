# ENV-ADB-01 — Diagnostic et stabilisation de la connexion ADB Wi‑Fi

**Date :** 29 novembre 2026  
**Poste :** Windows 10.0.26300  
**Cible :** Motorola (IP `192.168.0.51`, port observé `37719`)  
**Verdict :** **ADB WI-FI OPÉRATIONNEL**

### Suite 29 nov. — association et connexion réussies

- Association : `adb pair` réussi (guid `adb-ZT322P23HJ-3Lialt`). Code non conservé ici.
- Connexion : `192.168.0.51:46041` (`_adb-tls-connect._tcp` via mDNS + `adb connect`).
- Identification confirmée :
  - modèle `moto g24 power`
  - Android `14`
  - serial `ZT322P23HJ`
  - package `io.github.cometom3.inventory` présent
- Reconnexion après `adb disconnect` : OK vers `192.168.0.51:46041`.
- Identifiant ADB actif typique : `192.168.0.51:46041` (le port de connexion peut changer ; toujours relire `adb devices -l`).

## 1. Cause réelle de l’échec initial

`192.168.0.51:37719` est un **port d’association TLS** (`adb pair`), pas un port de connexion.

Preuves :

- `adb connect 192.168.0.51:37719` → échec (comportement observé précédemment et reproduit).
- `adb pair 192.168.0.51:37719` → invite `Enter pairing code:` (sans code : `No pairing code provided`).
- Ping OK ; TCP `37719` ouvert ; pas de bannière ADB en clair (attendu pour TLS pairing).
- Port `5555` fermé (mode TCP/IP classique non actif).

## 2. Environnement ADB

| Élément | Valeur |
|---|---|
| `where adb` | Unique : `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe` |
| Version | Android Debug Bridge 1.0.41 / Platform-Tools **36.0.2-14143358** |
| Compatibilité pairing TLS | OK (Platform-Tools récents) |
| `adb devices -l` | Vide (aucune session) |
| `adb mdns check` | Daemon Openscreen présent |
| `adb mdns services` | **Aucun** service (`_adb-tls-pairing` / `_adb-tls-connect` absents) |

## 3. Réseau

| Check | Résultat |
|---|---|
| Ping `192.168.0.51` | OK (~200 ms, TTL 64) |
| TCP `37719` | Ouvert |
| TCP `5555` | Fermé |
| Interface PC | Ethernet `192.168.0.25` |
| Profil Windows | **Public** (« Réseau 2 ») — peut freiner mDNS |
| Pare-feu | Règles `adb.exe`, Android Studio, mDNS présentes (Allow) |
| VPN | Aucune connexion VPN listée |
| Découverte mDNS | Vide malgré daemon OK |

Pas de désactivation du pare-feu. Pas de scan large.

## 4. Association / connexion

| Étape | État |
|---|---|
| Association valide existante | **Non** |
| `adb pair 192.168.0.51:37719` | Bloqué : **code temporaire requis** |
| `adb connect` (port connexion) | Non tenté utilement : port de connexion non confirmé (distinct du 37719) |
| Identification Motorola | Non atteinte |

## 5. Action utilisateur requise

Sur le Motorola, écran **Débogage sans fil** :

1. Ouvrir **Associer un appareil avec un code d’association**.
2. Communiquer :
   - `IP:port_association` (peut être `192.168.0.51:37719` ou un autre port affiché),
   - le **code à 6 chiffres**,
   - et sur l’écran principal : `IP:port_connexion` (autre port).

Ensuite, côté PC (sans conserver le code dans le dépôt) :

```powershell
adb pair <IP>:<port_association>
adb connect <IP>:<port_connexion>
adb devices -l
```

Option utile si mDNS reste vide : passer le profil Ethernet de **Public** à **Privé** (Paramètres réseau Windows), sans désactiver le pare-feu.

## 6. Instructions permanentes

Créé / mis à jour :

- `docs/dev-adb.md` — procédure USB/Wi‑Fi, détection dynamique, `install -r`, interdiction de `flutter install`
- `dist/android/INSTALL.md` — renvoi vers détection dynamique + `adb -s … install -r`

## 7. Validation Motorola / reconnexion

Non exécutées (pas d’appareil dans `adb devices`).

## 8. Verdict

**ADB WI-FI OPÉRATIONNEL**

Association TLS réussie ; connexion stable sur le port `_adb-tls-connect` ; Motorola `ZT322P23HJ` identifié ; reconnexion après déconnexion volontaire validée.
