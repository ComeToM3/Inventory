# V4-01 — Faisabilité et stratégie des notifications locales Android

**Date :** 5 décembre 2026  
**Nature :** étude technologique documentaire — aucune implémentation, aucune dépendance installée  
**Référence fonctionnelle :** `docs/invetory-v4.md` (V4-00-C1, réception documentaire favorable)  
**Verdict :** **STRATÉGIE ÉTABLIE SOUS RÉSERVES NON BLOQUANTES**

---

## 1. Résumé exécutif

Le besoin (rappel local, début de journée, sans précision à la minute, application fermée) correspond aux **alarmes inexactes** Android, pas à un service permanent, pas à WorkManager périodique, pas aux alarmes exactes.

Recommandation : `flutter_local_notifications` (23.0.4, BSD-3-Clause, Dart ≥ 3.12), mode `inexactAllowWhileIdle`, **une alarme ponctuelle** par rappel actif, reprogrammée à partir de la mémoire métier. `POST_NOTIFICATIONS` (API 33+) et `RECEIVE_BOOT_COMPLETED`. Ni `SCHEDULE_EXACT_ALARM`, ni `USE_EXACT_ALARM`, ni exemption de batterie.

La source de vérité reste le rappel métier. Si Android ne livre pas, l’intention et le rappel demeurent ; la cloche (V4-05) les retrouve dans l’application.

Aucune orientation fonctionnelle n’est remise en cause. L’observation sur Motorola appartient à V4-04, pas à un prototype préalable.

---

## 2. Référentiel et sources

| Source | Usage |
|---|---|
| `docs/invetory-v4.md`, rapport V4-00-C1 | Contrats à respecter |
| `docs/Inventory-v3.md`, `docs/testing.md` | Socle ; pas d’audit |
| Dépôt : `pubspec.yaml`, `.metadata`, `android/app/build.gradle.kts`, `AndroidManifest.xml`, `lib/main.dart`, `main_navigation_screen.dart`, `inventory_tree_controller.dart` | Environnement réel |
| Android, *Schedule alarms* | Alarmes inexactes, Doze, redémarrage — consulté le 5 décembre 2026 |
| Android, *Schedule exact alarms are denied by default* (Android 14) | Alarmes exactes refusées par défaut — déjà établi, non retenu |
| Android, *Notification runtime permission* | `POST_NOTIFICATIONS` à partir d’API 33 |
| AndroidX WorkManager, `PeriodicWorkRequest` | Intervalle minimal 15 min ; première exécution dès que possible |
| pub.dev `flutter_local_notifications` 23.0.4, `AndroidScheduleMode`, guide manifeste | Plugin candidat |

Le rapport V4-00 n’est pas une référence fonctionnelle. Le plugin n’est pas retenu parce qu’un rapport antérieur le citait.

---

## 3. Environnement réel

| Élément | Constat |
|---|---|
| Flutter | `.metadata` : canal stable, révision `c9a6c484230f8b5e408ec57be1ef71dee1e77020`, identifiée comme **3.44.2** |
| Dart | Contrainte `^3.12.0` ; 3.12.2 accompagne Flutter 3.44.2 |
| Android | `minSdk` **24**, `targetSdk` **36**, `compileSdk` = celui du SDK Flutter. `applicationId` `io.github.cometom3.inventory` |
| Manifeste | Caméra seulement. Pas de `POST_NOTIFICATIONS`, pas de boot receiver, pas d’alarme. `android:allowBackup="false"`. Activité `singleTop` |
| Dépendances | Aucune bibliothèque de notification, d’alarme ou de WorkManager |
| Démarrage | `main()` : binding, `InventoryApp(database: InventoryDatabase())`. Pas de file d’intent |
| Navigation | `MainNavigationScreen` : index d’espace en mémoire. `InventoryTreeController.revealNode` déplie les ancêtres via `getPath` |
| Persistance | SQLite 18, sauvegarde format 2 / données 4. Rien lié à une notification OS |

Réutilisable tel quel : identité des nœuds, `revealNode`, changement d’espace, base locale, restauration métier.

À ajouter plus tard (hors de ce mandat) : permission et canal, planificateur, charge utile de notification, raccord au démarrage et après restauration. La sous-ligne d’information n’est pas exposée comme navigation externe.

---

## 4. Capacités Android pertinentes

| Besoin | Mécanisme documenté |
|---|---|
| Afficher | `NotificationManager`, canal obligatoire depuis API 26 (donc pour tout Inventory, minSdk 24) |
| Programmer | `AlarmManager.set` / `setAndAllowWhileIdle` (inexact). Depuis API 31, livraison **au plus tôt** à l’instant demandé, et **dans l’heure** qui suit, sauf économiseur ou Doze |
| Répéter | Depuis API 19, toute alarme répétée est inexacte. Une répétition fixe du système ne connaît pas la fréquence métier ni le « prochain matin » |
| Remplacer | `notify` avec le même identifiant remplace la notification affichée |
| Annuler l’affichage | `cancel(id)` |
| Annuler la planification | `AlarmManager.cancel` sur la même requête |
| Ouvrir l’app | `PendingIntent` vers l’activité ; `singleTop` déjà en place |
| Identité du contexte | Extra ou charge utile (chaîne) : identifiant métier, pas un identifiant d’alarme |
| Reconstituer | Au lancement et après `BOOT_COMPLETED`. Les alarmes sont annulées à l’extinction |

WorkManager périodique : minimum **15 minutes**, sujet à Doze, première exécution dès que les contraintes sont remplies. Ce n’est pas un réveil « dans N jours, le matin ». Utile pour du travail de fond régulier, disproportionné ici.

Pas de service de premier plan permanent : une alarme réveille un receveur le temps d’afficher la notification.

---

## 5. Cycle de vie

| Situation | Attendu documenté | Preuve |
|---|---|---|
| Premier plan | Notification possible ; l’app peut aussi s’appuyer sur la cloche | Mécanisme OS standard |
| Arrière-plan / processus tué sans arrêt forcé | L’alarme enregistrée survit au processus | `AlarmManager` est un service système |
| Retrait des récents | En général mort du processus, alarmes conservées | Comportement usuel ; OEM non observé ici |
| Téléphone verrouillé | L’affichage dépend du canal et des réglages utilisateur | Conditionnel |
| Redémarrage | Alarmes **annulées** tant qu’un receveur `BOOT_COMPLETED` ne les recrée pas. Le broadcast n’arrive que si l’utilisateur a déjà lancé l’app au moins une fois | Documentation *Schedule alarms* |
| Doze / économiseur | L’inexacte « allow while idle » peut encore être différée au-delà de la fenêtre d’une heure | Documenté, non quantifié sur le Motorola |
| Arrêt forcé | État *stopped* : plus de broadcasts ni d’alarmes tant que l’utilisateur ne relance pas l’app | Distinct d’une fermeture ordinaire. Non observé dans ce mandat |
| Permission retirée | Plus d’affichage ; la base métier ne change pas | `POST_NOTIFICATIONS` |
| Changement d’heure ou de fuseau | Une alarme déjà posée en instant absolu peut devenir décalée jusqu’au prochain recalcul | Limite connue ; le métier doit rester la règle, pas l’instant OS |

Fermer Inventory n’est pas un arrêt forcé. Rien de cette table n’a été exécuté sur l’appareil de référence dans ce mandat.

---

## 6. Permissions et restrictions

| Permission | Nécessité |
|---|---|
| `POST_NOTIFICATIONS` | Oui à l’exécution à partir d’API 33. Cible 36. Refus : pas de notification système |
| Canal de notification | Oui, un canal « Rappels », importance par défaut |
| `RECEIVE_BOOT_COMPLETED` | Oui pour replanifier après redémarrage |
| `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` | Non. Le besoin n’est pas à la minute ; Android 14 refuse l’exacte par défaut pour une app qui n’est ni réveil ni calendrier |
| Exemption batterie | Non |
| Internet, compte, FCM | Non |

Repli si la permission d’affichage est refusée : ne pas redemander en boucle ; conserver le rappel ; la cloche interne reste le recours quand l’app est ouverte. Un refus n’efface pas l’intention.

---

## 7. Comparaison

| Critère | Plugin Flutter | Kotlin ciblé (AlarmManager + NotificationManager) | WorkManager périodique |
|---|---|---|---|
| Adéquation | Oui, avec alarmes **ponctuelles** inexactes, pas avec son répétiteur horaire générique | Oui, mêmes API | Non pour un matin après N jours |
| Cible Android 24–36 | 23.0.4 annonce Dart 3.12 et les modes inexact / exact | Maîtrisé, plus de code | Intervalle ≥ 15 min |
| Permissions | L’app déclare boot et, seulement si on le choisissait, l’exacte. Le plugin ne déclare plus que `POST_NOTIFICATIONS` et `VIBRATE` | Identique | Inutile ici |
| Remplacement / annulation | Identifiant entier | Identique | Mauvaise unité de temps |
| Navigation | Charge utile + callback au clic et au démarrage à froid | Extra d’intent | Idem si une notif est émise |
| Maintenance | Plugin actif (23.0.4), BSD-3-Clause. Dépendances transitives `timezone`, et en pratique un accès au fuseau local | Aucune dépendance, receveurs et canaux à notre charge | Dépendance en plus, mauvais modèle |
| Évolution | iOS hors périmètre ; le cœur métier Dart reste portable | Logique Android seule, ce qui est acceptable | Non |

Écarté : service permanent, Firebase, alarmes exactes, répétition système `setInexactRepeating` comme horloge métier (elle ne connaît ni la fréquence choisie ni la suspension Stock).

---

## 8. Recommandation

Retenir **`flutter_local_notifications` 23.x** et le paquet **`timezone`**, avec le mode **`AndroidScheduleMode.inexactAllowWhileIdle`**.

Ajouter `timezone` en dépendance directe, comme le recommande le plugin. Le fuseau de l’appareil n’est pas fourni par `timezone` seul : un accès plateforme (`flutter_timezone` ou équivalent déjà justifié) au moment de la mise en œuvre. Ce n’est pas installé ici.

Ne pas coder la récurrence dans le plugin (`periodicallyShow`, composants calendaires). À chaque échéance, ou à chaque réconciliation, **poser la prochaine alarme ponctuelle** calculée par Inventory.

Le choix natif pur reste un repli si le plugin empêchait l’annulation fiable ou la charge utile. Rien dans la documentation actuelle ne l’exige.

---

## 9. Précision et repli

Cible produit : le **début de la journée locale** qui suit l’intervalle complet, avec une tolérance de l’ordre de l’heure, et davantage sous Doze ou économiseur. Cela répond au contrat « sans ponctualité à la minute ».

| Situation | Comportement |
|---|---|
| Permission accordée | Alarme inexacte + notification |
| Permission refusée ou retirée | Pas de notification OS ; rappel métier intact |
| Arrêt forcé | Plus rien tant que l’utilisateur n’ouvre pas l’app ; à l’ouverture, réconciliation |
| Livraison tardive | Acceptée ; pas de rattrapage en rafale des créneaux manqués (une notification courante par rappel) |

---

## 10. Architecture conceptuelle

**Mémoire métier (source de vérité, sauvegardée).** Élément concerné, fréquence, activation volontaire, suspension, prochain instant **calculé selon la règle** (donnée interne, pas un champ date montré à l’utilisateur), report ponctuel. Pas de schéma dans ce mandat.

**Planification.** Traduit les rappels actifs en alarmes. Identifiants d’alarme et notifications OS : reconstructibles, idempotents. Pas dans `InventoryEngine`.

**Présentation.** Notification Android et, plus tard, cloche : toutes deux lisent la mémoire métier. Fermer la notification ne retire pas l’action ni le rappel.

**Navigation.** Charge utile = identité stable (rappel + nœud + espace). À l’ouverture : espace, `revealNode`, puis sous-ligne (V4-05). Si le nœud n’existe plus : ne pas notifier un fantôme ; à l’ouverture, ignorer et annuler.

---

## 11. Compatibilité fonctionnelle

| Comportement approuvé | Conséquence technique |
|---|---|
| Premier rappel après un intervalle entier | Aucune notification à la création ; première alarme au matin qui clôt l’intervalle |
| Fréquence modifiable | Annuler l’alarme, recalculer, reposer |
| Report sans changer la fréquence | Déplacer seulement la prochaine alarme |
| Désactivation volontaire | Annuler alarme et notification affichée ; ne pas reprendre au réapprovisionnement Stock |
| Réactivation manuelle | Nouveau cycle : prochain matin après un intervalle complet |
| Remplacement | Même identifiant de notification par rappel |
| Devenu sans objet | Annuler alarme et notification (retrait d’élément, de rappel ou d’action) |
| Stock à zéro | Suspension : annuler, garder la configuration |
| Retour de stock | Si le rappel était actif avant suspension : nouvel intervalle complet, pas la date ancienne |
| Fermer la notification | N’écrit pas dans le cycle de vie de l’action |

Les formules de « matin » et de report restent à écrire en V4-02. Cette étude ne les remplace pas.

---

## 12. Cohérence et replanification

Opération unique, déterministe : **à partir des rappels métier actifs, annuler les planifications de l’app puis reposer celles qui manquent.** La déclencher à la création, à la modification, à la désactivation, au retrait, au démarrage, après boot, après restauration, et lorsque l’app constate un changement d’heure ou de fuseau.

Le plugin peut mémoriser ses alarmes de son côté. Après une restauration, cette mémoire technique d’une installation précédente ne doit pas être rejouée : on l’efface, puis on reconstruit depuis la base restaurée.

Une notification déjà affichée pour un rappel retiré ou suspendu est annulée par le même identifiant. Pas de deuxième identifiant « historique » pour le même rappel.

---

## 13. Navigation contextuelle

Aujourd’hui : pas de route externe. `revealNode(id)` sait déplier le chemin **dans l’espace déjà ouvert**. Le changement d’espace est un index local.

V4-05 pourra, sur le tap ou le démarrage à froid (`getNotificationAppLaunchDetails` côté plugin) : lire la charge utile, sélectionner l’espace, appeler `revealNode`, ouvrir la sous-ligne. Pas la fiche complète par défaut.

Élément disparu entre la programmation et le tap : `getPath` échoue ou le nœud est absent ; ne pas créer de substitut ; retirer la notification.

---

## 14. Persistance et sauvegarde

| À sauvegarder | À reconstruire |
|---|---|
| Identité du rappel, cible, espace, fréquence, actif / désactivé volontairement, suspendu, paramètres internes de récurrence et de report | Alarmes, identifiants entiers de notification, contenu du canal, file du plugin |

La restauration ne doit pas dépendre d’un `PendingIntent` ou d’un identifiant d’alarme de l’ancien téléphone. Après import : vider la planification locale, relire la base, reposer les alarmes.

Format de sauvegarde : non modifié ici. V4-02 devra inclure ces champs métier dans le futur schéma de données, sans y mettre l’état AlarmManager.

---

## 15. Contraintes pour la suite

**V4-02.** Source de vérité = rappel métier. Identités stables de la cible. Récurrence et report calculés hors de l’OS. Suspension Stock distincte de la désactivation volontaire. Prochaine occurrence stockée comme donnée interne. Planification exclue de la sauvegarde et reconstructible. Pas de date métier exposée. Ne pas loger le planificateur dans `InventoryEngine`.

**V4-04.** Déclarer permissions et receveurs ; canal ; mode inexact ; réconciliation au démarrage, au boot et après restauration ; un identifiant de notification par rappel ; demander `POST_NOTIFICATIONS` une fois, sans harceler. Vérifier sur Motorola : délai réel, Doze, verrouillage, redémarrage, arrêt forcé. Ce n’est pas un critère de V4-02.

**V4-05.** Charge utile vers espace + `revealNode` + sous-ligne. Cloche indépendante de la livraison OS. Contenu exact de la cloche : toujours ouvert fonctionnellement.

Le découpage V4-02…07 reste valable.

---

## 16. Incertitudes

Non bloquantes, à observer en V4-04 sur l’appareil de référence :

- écart réel sous Doze ou économiseur au-delà d’une heure ;
- politique OEM après balayage des récents ;
- heure de « début de journée » perçue si la livraison glisse dans la matinée ;
- comportement après arrêt forcé jusqu’à la prochaine ouverture (documenté, non rejoué).

Aucune de ces incertitudes ne contredit le choix inexact ni n’exige de rouvrir C1.

---

## 17. Expérimentation

Pas de protocole préalable. La documentation suffit à choisir le mécanisme. Un prototype ne ferait que rejouer des API déjà décrites. La réception sur Motorola reste prévue quand les rappels existeront (V4-04).

---

## 18. Fichiers modifiés

| Fichier | Action |
|---|---|
| `docs/rapport-v4/v4-01-faisabilite-notifications-android.md` | Créé |
| `docs/invetory-v4.md` | Une ligne d’état sur V4-01 ; plan inchangé dans sa structure |

Aucun code, manifeste, Gradle, dépendance, schéma, test ou sauvegarde.

---

## 19. Verdict

### **STRATÉGIE ÉTABLIE SOUS RÉSERVES NON BLOQUANTES**

La stratégie (alarme inexacte ponctuelle, plugin Flutter, vérité métier, reconstruction idempotente, pas d’exacte) est fondée sur la documentation Android et du plugin, et sur l’état du dépôt. Elle n’est pas une validation sur appareil réel.

Les réserves sont des limites de plateforme déjà acceptées par le contrat fonctionnel (pas de minute garantie, permission refusée, Doze, arrêt forcé). Elles ne bloquent pas V4-02.

**Arrêt.** V4-02 n’est pas ouvert.
