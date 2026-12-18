# V4-REF-09-C1 — Journal des observations physiques

**Appareil :** Motorola moto g24 power (`ZT322P23HJ`, connexion ADB sans fil `adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp`), Android 14 (SDK 34).  
**Date :** 17 décembre 2026, 22 h 16 à 22 h 23 (UTC−5).  
**Outils :**
- `tool/adb_inventory.py` (`devices`, `version`, `focus`, `ensure`, `tap`, `swipe`) ;
- deux aides hors dépôt :
  - un lecteur d’interface (`uiautomator dump`), qui refuse de lire si Inventory n’a pas le focus ;
  - une rafale de taps pour le triple clic, précédée et suivie d’un contrôle du focus.

**Aucune vidéo.** Aucune écriture dans les données d’Inventory (voir « Bilan des données »).

## 1. Environnement (lectures passives)

| Relevé | Résultat | Commande |
|---|---|---|
| Version installée | `versionName=2.0.0`, `versionCode=14199`, `minSdk=24`, `targetSdk=36`, `firstInstallTime=2026-11-25 23:22:32`, `lastUpdateTime=2026-12-16 21:53:25` | `adb_inventory.py version` ; `dumpsys package` |
| Empreinte de l’APK installé | `36081a47fd9c23bddffdb688b4b6d2fdcd6e39ffd0f5a9faadc2e409226b650b` | `sha256sum` de `base.apk` sur l’appareil |
| Empreinte de l’APK local | Identique : `build/app/outputs/apk/debug/app-debug.apk`, compilé le 16 décembre à 21:53:14 ; `output-metadata.json` : `versionCode 14199` | `sha256sum` |
| Sources modifiées après la compilation | Aucune (`lib/`, `android/app/src/`, `pubspec.yaml`) | `find -newer` |
| Restriction d’arrière-plan | `RUN_ANY_IN_BACKGROUND: ignore`. Inventory figure dans « Restricted packages » d’AlarmManager | `appops get` ; `dumpsys alarm` |
| Groupe de mise en veille | 10 (actif) | `am get-standby-bucket` |
| Alarme exacte | `SCHEDULE_EXACT_ALARM: granted=false` | `dumpsys package` |
| Notifications | `POST_NOTIFICATIONS: granted=true` ; canal `inventory_reminders_v3` actif ; `v2` supprimé | `dumpsys package` ; `dumpsys notification` |
| Notifications Inventory affichées | Aucune | `dumpsys notification --noredact` |
| Alarmes Inventory en attente **avant** ouverture | **Aucune** (UID `u0a277` absent de « Pending alarms per uid ») ; processus arrêté | `dumpsys alarm` ; `pidof` |
| Historique des suppressions | 10 entrées `Reason=alarm_cancelled`, du 16 décembre 19:15:28 au 16 décembre **22:09:38** ; toutes visaient le 17 décembre à 08:00 | `dumpsys alarm` (Removal history) |
| Statistiques de délivrance | Aucune entrée Inventory | `dumpsys alarm` |
| Alarmes en attente **après** démarrage à froid | 1 : `ACTION_FIRE`, `origWhen=2026-12-18 08:00`, `window=+1h`, donc inexacte | `dumpsys alarm` |

## 2. Interactions réalisées

Les coordonnées sont en pixels physiques (écran de 720×1612). Avant chaque geste, le focus d’Inventory a été vérifié par l’outil.

| # | Geste | Conditions initiales | Résultat constaté | Preuve |
|---|---|---|---|---|
| 1 | `ensure` | Processus arrêté ; les Paramètres Android au premier plan (non touchés) | Démarrage à froid en 6,5 s ; Biens affiché ; cloche « 1 » | [01](01-biens-initial.png) |
| 2 | Tap sur « 15 $ » (Support) | Arbre au repos | Roulette 10 / 15 / 20 $ ; « Enregistrer » (✓) en `[468,698][538,768]` ; « Annuler » en `[636,698][706,768]` ; colonne du montant `[538..636]` | [02](02-valorisation-ouverte.png) |
| 3 | Tap sur « Annuler » | Édition ouverte | Fermeture ; 15 $ inchangé | Lecture d’interface |
| 4 | Triple clic sur « Chambre », puis saisie de `Qtest` | Arbre au repos | Brouillon de contenant frère, placé après le sous-arbre de Chambre ; champ `Qtest` ; bouton « Terminer » | [03](03-brouillon-saisi.png) |
| 5 | Tap sur « 15 $ » | Brouillon non vide ouvert | **Brouillon disparu** ; édition de valorisation ouverte | [04](04-valorisation-avec-brouillon.png) |
| 6 | Tap sur « Annuler » | — | Arbre identique à l’état initial ; **aucun nœud `Qtest`** | Lecture d’interface |
| 7 | Triple clic sur « Support », puis saisie de `Qtest` | Arbre au repos | Brouillon frère de Support dans Chambre | Lecture d’interface |
| 8 | Tap sur « Appartement » | Brouillon non vide sous Appartement › Chambre | Appartement replié ; **brouillon non visible** | [05](05-repli-ancetre-brouillon.png) |
| 9 | Appui moyen de 520 ms sur « Stationnement » | Brouillon masqué | **Aucune réaction** : pas de sous-ligne, pas de message | Capture locale non conservée |
| 10 | Triple clic sur « Jeep Patriot » | Brouillon masqué | **Aucune réaction** : pas de brouillon, pas de message | Lecture d’interface |
| 11 | Tap sur « Appartement » | — | Redéploiement ; **brouillon `Qtest` intact** | Lecture d’interface |
| 12 | Tap dans le vide (360, 1250) | Brouillon non vide ouvert | Brouillon conservé (protection) | Lecture d’interface |
| 13 | Tap sur « 15 $ », puis « Annuler » | — | Brouillon abandonné ; aucun nœud créé | Lecture d’interface |
| 14 | Appui moyen sur « Chambre » | Arbre au repos | Sous-ligne : total « 1 835 $ » et crayon « Modifier » | [07](07-sous-ligne-chambre.png) |
| 15 | Tap dans le vide (360, 1250), puis (360, 300) | Sous-ligne ouverte | **Sous-ligne toujours ouverte** après chacun des deux taps | Lecture d’interface |
| 16 | Appui moyen sur « Chambre » | Sous-ligne ouverte | Sous-ligne fermée | Lecture d’interface |
| 17 | Balayage gauche-droite sur « Support » | Arbre au repos | Panneau : « Renommer », « Retirer de l’inventaire », « Supprimer la fiche » | Lecture d’interface |
| 18 | Tap sur « Renommer » | — | **Annulé par le garde-fou** (`RESULT=cancelled`) : le lanceur Motorola, puis Chess, étaient au premier plan. Téléphone utilisé par son propriétaire. Échec de la remise au premier plan automatique. **Arrêt des injections** | Sortie de l’outil |

## 3. Bilan des données

- Aucun enregistrement validé : pas de « Terminer » sur un brouillon non vide, pas de ✓, pas de renommage soumis.
- Aucun nœud créé : vérifié par lecture d’interface après les étapes 6 et 13.
- Aucune action, aucun rappel ni aucun acquittement modifié.
- Les deux brouillons `Qtest` n’ont existé qu’en mémoire et ont été abandonnés.
- Le démarrage à froid a exécuté la réconciliation normale des rappels, et planifié une alarme Android. C’est le comportement ordinaire de l’application à son ouverture, sans écriture dans SQLite par l’intervenant.
- État laissé : panneau de balayage ouvert sur « Support » (affichage seulement) ; Inventory en arrière-plan.
