# V4-RAP-03-R02-C1 — Préparation de la qualification physique du laboratoire

**Date :** 15 décembre 2026  
**Identifiant :** `v4-rap-03-r02-c1` (mandat reçu : `V4-RAP-03-R02-C1`)  
**Nature :** installation et préparation — **aucune** modification Inventory, **aucune** permission/réglage système automatiques, **aucun** développement supplémentaire, **aucun** engagement V4-RAP-04  
**Base :** `v4-rap-03-c1` ; `v4-rap-03-r01` ; `v4-rap-03-r02` ; référentiel opérationnel / ADB  
**Appareil :** Motorola Moto G24 Power · `ZT322P23HJ` · Android 14  
**Qualification visuelle / sonore / vibratoire / gestuelle :** à réaliser par l’utilisateur

---

## 1. Confirmation d’installation

| Élément | Valeur constatée |
|---|---|
| APK source | `lab/rap-03-r01/app/build/outputs/apk/debug/app-debug.apk` |
| Package | `io.github.cometom3.inventorylab.rap03r01.debug` (**distinct** d’Inventory) |
| `versionName` | `0.2.0-lab-r02` |
| `versionCode` | `1` |
| Installation | `adb install -r` → **Success** sur `ZT322P23HJ` |
| Chemin installé | `pm path` OK sous `/data/app/…/io.github.cometom3.inventorylab.rap03r01.debug-…/base.apk` |
| Lancement | `LabMainActivity` · LaunchState **COLD** · TotalTime ~1,7 s |
| Focus | `mCurrentFocus` = lab `LabMainActivity` (confirmé) |
| Désinstallation | **non** effectuée (mandat) |

**Inventory (contrôle) :** `io.github.cometom3.inventory` · `versionName=2.0.0` · `versionCode=12174` · `lastUpdateTime=2026-12-15 16:27:07` — **inchangé** avant/après.

**Permissions :** **aucune** accordée automatiquement. État lecture seule juste après install :

| Autorisation / capacité | État observé |
|---|---|
| `POST_NOTIFICATIONS` | `granted=false` |
| `SYSTEM_ALERT_WINDOW` (overlay) | `granted=false` |
| `PACKAGE_USAGE_STATS` | `granted=false` |
| `SCHEDULE_EXACT_ALARM` | `granted=false` |
| `USE_FULL_SCREEN_INTENT` | `granted=true` (état système à l’install — **non modifié** par l’agent) |
| Importance app notifs | `NONE` tant que notifs non autorisées |
| Canal lab `lab_rap03r01_reminders` | Créé au 1er lancement (HIGH + vibration pattern lab) |

Preuves : `lab/rap-03-r01/results/r02-c1/` et `docs/rapport-v4/_v4-rap-03-r02-c1/`.

---

## 2. Modes expérimentaux disponibles (console lab)

Après ouverture de **Inventory Lab RAP-03-R02**, la console propose notamment :

| Bouton / mode | Usage pour la qualification |
|---|---|
| Ajouter 1 / 3 intentions | Jeu d’essai synthétique (pas de données Inventory) |
| Présenter maintenant (DUE) | Alerte sensorielle autorisée (si notifs OK) |
| Refresh contexte (silencieux) | Pas de nouveau son/vibration attendu |
| Mode AUTO / NOTIF_ONLY / NOTIF+FSI / NOTIF+OVERLAY | Comparaison des surfaces |
| Armer / désarmer perception SCREEN_* | Transitions écran (process vivant) |
| UsageStats coarse | Seulement si accès usage accordé **et** pending |
| Alarme inexacte / exacte +20 s | Démarrage de cycle (exacte si autorisée) |
| Ouvrir réglages notif / usage / overlay | Raccourcis vers les écrans système (configuration **manuelle**) |
| Clear intentions + notifs + overlay | Remise à zéro du lab |

---

## 3. Instructions de configuration manuelle (utilisateur)

Configurer **uniquement** le package lab. Ne pas changer Inventory sauf si vous le souhaitez hors de ce mandat.

### 3.1 Indispensable pour les notifications

1. Ouvrir le lab → **Ouvrir réglages notif app** (ou Réglages système → Apps → Inventory Lab RAP-03-R02 → Notifications).
2. Autoriser les notifications.
3. Vérifier le canal **Lab rappels (expérimental)** : importance élevée, son et vibration selon votre test.

### 3.2 Pour comparer l’overlay

1. Dans le lab → **Ouvrir permission overlay** (ou Accès spécial → Afficher par-dessus d’autres apps).
2. Autoriser **uniquement** pour le lab.
3. Revenir au lab → mode **NOTIF+OVERLAY** → **Présenter maintenant (DUE)**.

### 3.3 Pour UsageStats (inférence optionnelle)

1. **Ouvrir accès usage** → activer pour le lab seulement.
2. Utiliser **Inférence + UsageStats** ou **UsageStats coarse** avec des intentions en attente.

### 3.4 Optionnels

- **Alarmes exactes** : Réglages → Apps → Accès spécial → Alarmes et rappels (si vous voulez Q8 exacte).
- **FSI** : déjà `granted=true` à l’observation ; si le système le retire, le rétablir pour le mode **NOTIF+FSI**.
- **Notifications écran de verrouillage** (réglage **global** Android) : utile pour Q2/Q3 C1 — à basculer consciemment et noter l’état.

---

## 4. Protocole de qualification concis

Noter pour chaque étape : **vu / entendu / vibré / non observé**, et le mode lab utilisé. Pas de capture requise.

### Préparation

1. Autoriser au minimum les **notifications** (§3.1).
2. **Clear** puis **Ajouter 3 intentions**.
3. Garder Inventory fermé ou non sollicité pour cette session lab.

### A — Notifications natives

1. Mode **NOTIF_ONLY** → **Présenter maintenant (DUE)**.
2. Observer heads-up / shade / son / vibration.
3. **Refresh contexte** : confirmer **absence** de nouveau bip.
4. Tirer le panneau : groupe + actions **Vu / Reporter / Consulter**.

### B — FSI

1. Mode **NOTIF+FSI** → DUE.
2. Comparer durée / insistante de la surface vs A (surtout hors lab au premier plan si vous le testez vous-même).
3. Ne pas conclure depuis la seule permission FSI.

### C — Overlay

1. Accorder overlay (§3.2) → mode **NOTIF+OVERLAY** → DUE.
2. Vérifier bannière lab multi-intentions + boutons.
3. Passer une autre app **vous-même** : l’overlay reste-t-il ?
4. Verrouiller / éteindre l’écran puis déverrouiller : retrait puis retour **sans** nouveau bip ?
5. **Vu** sur une intention : retrait partiel ; **Clear** : tout disparaît.

### D — Transitions et alarme

1. **Armer perception** (avec pending) → éteindre / allumer / déverrouiller.
2. **Alarme inexacte +20 s** : écran éteint à l’échéance si possible (Q1).
3. Optionnel : force-arrêt du lab dans Réglages Apps, puis attendre une alarme déjà armée — continuité via notification.

### E — Commandes

Sur notif et/ou overlay : **Consulter** (ouvre le lab, sans auto-« Vu »), **Reporter** / **Vu** (retrait de la surface lab).

### Fin de session

Laisser le lab installé. Vous pouvez Clear les intentions. Ne pas désinstaller sauf décision ultérieure.

---

## 5. Limites connues et restant à qualifier

| Limite | Détail |
|---|---|
| Lab ≠ Inventory | Intentions synthétiques ; aucun pont métier |
| Process mort | Overlay et perception SCREEN_* disparaissent ; la notif ongoing porte la continuité |
| Permission ≠ comportement | FSI / overlay accordés ne prouvent pas la durée ni le confort OEM |
| Exacte | Non accordée à l’install ; repli inexact attendu |
| UsageStats | Optionnel ; occasions **PROBABLE** ≠ prise de connaissance |
| Lockscreen global | Souvent off sur cet appareil (RAP-02) — Q2/Q3 dépendent de votre réglage |
| Émulateur R02 | Preuves techniques déjà faites ; **ce mandat** prépare seulement la réception physique |
| Agent | Pas de capture, pas d’apps tierces, pas de grant automatique |

**Restant à qualifier par vous :** perceptibilité sonore/vibratoire réelle ; durée HUN/FSI Motorola ; stabilité overlay multi-apps ; lockscreen ON/OFF ; confort gestuel des actions.

---

## 6. Verdict

### **LABORATOIRE R02 INSTALLÉ ET LANCÉ SUR MOTOROLA — CONFIGURATION MANUELLE À CHARGE UTILISATEUR — QUALIFICATION PHYSIQUE NON RÉALISÉE PAR L’AGENT**

Package `io.github.cometom3.inventorylab.rap03r01.debug` · `0.2.0-lab-r02` installé et au premier plan. Inventory intact. Permissions non modifiées automatiquement. Protocole et instructions ci-dessus. V4-RAP-04 non engagé.

**Arrêt.**
