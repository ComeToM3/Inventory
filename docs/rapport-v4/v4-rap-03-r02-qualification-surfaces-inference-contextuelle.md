# V4-RAP-03-R02 — Qualification des surfaces et enrichissement de l’inférence contextuelle

**Date :** 15 décembre 2026  
**Identifiant :** `v4-rap-03-r02` (mandat reçu : `V4-RAP-03-R02`)  
**Nature :** prolongation du laboratoire isolé + rapport — **aucune** intégration Inventory, **aucun** contrat normatif modifié, **aucun** engagement V4-RAP-04  
**Base :** `v4-rap-02` ; `v4-rap-03` (D1–D6) ; `v4-rap-03-c1` ; `v4-rap-03-r01` ; lab `lab/rap-03-r01/`  
**Environnement :** package `io.github.cometom3.inventorylab.rap03r01.debug` · versionName `0.2.0-lab-r02`  
**Preuves :** émulateur Pixel / `emulator-5554` · `lab/rap-03-r01/results/r02/` · annexes `_v4-rap-03-r02/`  
**Motorola :** connecté (`ZT322P23HJ`) mais **non installé / non modifié** (interdit par mandat)  
**Inventory produit :** non ciblé

---

## Méthode et limites

| Zone | Usage |
|---|---|
| Lab R01 | Socle alarmes, notifs groupées, AdaptivePresenter, UsageStats borné |
| Prolongement R02 | Overlay expérimental, modes de surface comparables, ContextInference, SobrietyMeter |
| Émulateur | Comparaison fonctionnelle réelle des surfaces et états de process |
| Motorola | Hors portée R02 (protocole physique proposé seulement) |

**Interdits respectés :** pas d’intégration produit ; pas de surveillance d’apps (identités non retenues) ; pas de profilage d’habitudes ; pas de modification d’échéance ; pas de relance sensorielle hors DUE ; pas de détournement MessagingStyle ; pas d’install/réglages Motorola.

**Convention :** **Documenté** · **Démontré** (lab/émulateur/tests) · **Hypothétique** · **À qualifier physiquement**.

**Rappel méthodologique :** la disponibilité d’une permission (`SYSTEM_ALERT_WINDOW`, `USE_FULL_SCREEN_INTENT`) n’est **pas** assimilée à la démonstration du comportement UX associé.

---

## 1. Laboratoire actualisé

| Ajout R02 | Rôle |
|---|---|
| `OverlaySurface` | Bannière `TYPE_APPLICATION_OVERLAY` multi-intentions + Vu / Reporter / Consulter |
| `SurfaceForceMode` / `LabSurfaceMode` | Modes comparables : `AUTO`, `NOTIF_ONLY`, `NOTIF_PLUS_FSI`, `NOTIF_PLUS_OVERLAY` |
| `ContextInference` | Occasions CERTAIN / PROBABLE ; jamais un acquittement |
| `LabOrchestrator` | Chemin unique activity / alarme / actions |
| `SobrietyMeter` | Compteurs d’événements (pas de polling imposé) |
| Tests | `ContextInferenceTest` + `AdaptivePresenterTest` — **BUILD SUCCESSFUL** |

---

## 2. Comparaison des surfaces (résultats observables)

| Surface | Apparition | Durée / continuité | Verrouillage | Multi-intentions | Actions | Retrait | Dégradé |
|---|---|---|---|---|---|---|---|
| **Notif ongoing + groupe** | **Démontré** (R01 + R02) | Persistante process-mort | Native lockscreen OEM **À qualifier** | Summary + enfants **Démontré** | Vu/Reporter/Consulter **Démontré** (receiver) | Après ack **Démontré** | Sans notif / DND |
| **Notif + FSI hint** | `fullscreenIntent` **posé** en dumpsys (`final-fsi.txt`) | Durée HUN/FSI OEM **non** mesurée ici | — | Oui via notif | Via notif | Via ack | Sans `canUseFullScreenIntent` |
| **Overlay expérimental** | **Démontré** `overlay_shown n=3` | Process vivant : visible hors lab (Settings focus, pid inchangé) | **Démontré** : hide sur `SCREEN_OFF` ; restore silencieux sur `SCREEN_ON` | Liste unifiée **Démontré** | Boutons overlay → receiver **Démontré** (Vu → n=3→2) | Hide si vide / clear | Skip si pas de permission / contexte non INTERACTIVE |

### Points de preuve clés

- `NOTIF_ONLY` : `fsi=false overlayHint=false overlayShowing=false` (`e1-log.txt`).
- `NOTIF_PLUS_FSI` : `fsi=true` + `fullscreenIntent=PendingIntent{…}` sur l’item (`final-fsi.txt`) — **permission ≠ preuve de maintien UX**.
- `NOTIF_PLUS_OVERLAY` : `overlay_shown` + focus Settings pendant que le process lab reste vivant (`final-settings-focus.txt`).
- Transitions runtime : `SCREEN_OFF` → overlay retiré, `alert=false` ; `SCREEN_ON` → overlay réaffiché, `alert=false` (`final-runtime-perception.txt`).

---

## 3. Inférence contextuelle enrichie

| Entrée | Sortie typique | Confiance | Sensoriel ? |
|---|---|---|---|
| Trigger `DUE` | `SCHEDULED_DUE` | CERTAIN | Eligible (si caps OK) |
| `USER_PRESENT` / `SCREEN_ON` runtime | Unlock / interactive | CERTAIN | **Non** |
| UsageStats récents KEYGUARD_HIDDEN / SCREEN_INTERACTIVE | `USER_PRESENT_OR_UNLOCK` | **PROBABLE** | **Non** |
| Snapshot INTERACTIVE / LOCKED / OFF | État courant | CERTAIN | **Non** hors DUE |

**Démontré :** consultation UsageStats à l’échéance / infer → `occasion=USER_PRESENT_OR_UNLOCK/PROBABLE` avec `alert=false` (`final-infer.txt`).  
**Invariant :** occasion probable ≠ prise de connaissance ; seul Vu / Reporter (lab) / clear retire l’intention.

Approches comparées (sans fréquence imposée) :

| Approche | R02 | Verdict |
|---|---|---|
| Événementielle (SCREEN_*) | Armée seulement si pending | **Retenir** (process vivant) |
| Ponctuelle (snapshot + UsageStats au tir) | Sur DUE / infer explicite | **Retenir** |
| Intermittente périodique | Non introduite | **Non retenue** faute de besoin démontré |

---

## 4. États de processus

| État | Preuve | Restitution |
|---|---|---|
| **Actif (foreground)** | Focus LabMainActivity | Overlay + notifs |
| **Arrière-plan (HOME)** | Fire alarme, même pid | Overlay + notifs rétablis (`final-bg.txt`) |
| **Force-stop puis cold fire** | pid 5481 → 5689 | Notifs + overlay recréés au réveil receiver (`final-cold.txt`) |
| **Sans pending** | `usage_skipped_no_pending` ; pas d’armement utile | Aucune perception supplémentaire (`final-nopending.txt`) |

**Récupération des transitions manquées :** UsageStats ponctuel au tir d’alarme / infer ; receivers runtime inutiles si process mort — la notif ongoing porte la continuité.

---

## 5. Indicateurs de sobriété (disponibles)

Compteurs session (`final-sobriety.xml`, valeurs relatives à la séquence) :

| Compteur | Ordre de grandeur observé | Lecture |
|---|---|---|
| `alarm_fires` / `due_presentations` | ~5 | Réveils / présentations DUE |
| `silent_refreshes` | ~2 | Refresh sans sensoriel |
| `usage_queries` | ~6 | Consultations UsageStats conditionnées |
| `overlay_attach` / `overlay_detach` | 6 / 4 | Coût UI overlay (process vivant) |
| `action_handled` | ≥1 | Interventions utilisateur |
| `runtime_events` | observés en log (SCREEN_*) | Uniquement si perception armée |

**Non mesuré ici :** consommation mAh précise, durée cumulative CPU — indicateurs proxy (réveils, attaches, requêtes) seulement.  
**Aucun service FGS** introduit. **Aucun polling** périodique.

---

## 6. Mécanismes retenus / écartés / restants

| Statut | Mécanisme |
|---|---|
| **Retenu (lab → conception)** | Notif HIGH ongoing groupée + `onlyAlertOnce` ; alerte sensorielle réservée à DUE ; snapshot contexte ; perception runtime conditionnée aux pending |
| **Prometteur — à qualifier Motorola** | FSI (durée / autre app) ; overlay (batterie, OEM, gesture) ; lockscreen ON/OFF |
| **Optionnel** | UsageStats ponctuel borné pour occasions PROBABLE |
| **Écarté** | Polling permanent ; surveillance packages ; MessagingStyle ; Activity forcée comme surface principale ; exacte obligatoire |
| **Restant** | Mesure auditive Q1 ; durée HUN réelle ; stabilité overlay OEM ; coûts énergétiques instrumentés |

---

## 7. Limites des preuves

- Émulateur ≠ Motorola (OEM, batterie, lockscreen global).
- Ouverture de Settings pour continuité overlay = test lab émulateur, pas une qualification Inventory ADB produit.
- FSI : intent attaché **Démontré** ; comportement plein écran perçu **non** validé.
- Perception runtime absente si process mort (documenté Android 8+).
- Compteurs sobriété = intensité d’événements, pas joules.

---

## 8. Recommandation pour la qualification physique

Sans installation tant qu’autorisation explicite absente. Protocole proposé (sur le lab, pas Inventory) :

1. Installer uniquement le package lab ; grant notif ; documenter overlay / FSI / usage avant/après.
2. Rejouer modes `NOTIF_ONLY` / `NOTIF_PLUS_FSI` / `NOTIF_PLUS_OVERLAY` avec observation visuelle/auditive.
3. Q1–Q5 C1 : écran éteint, lockscreen ON/OFF, unlock sans second bip, autre app + FSI, groupe.
4. Overlay : continuité multi-apps, hide au lock, restore silencieux, actions Vu/Reporter/Consulter.
5. Force-stop + alarme ; mesurer retard et surfaces restaurées.
6. Vérifier logs : aucune identité d’app tierce ; sobriété sans pending.
7. Désinstaller le lab ; restaurer réglages touchés.

---

## 9. Recommandation de conception (mise à jour R01→R02)

1. **Socle** inchangé : notifications persistantes + alerte 1× à l’échéance.
2. **Overlay** désormais **comparable expérimentalement** : utile comme surface flottante process-vivant, masquée hors INTERACTIVE ; ne remplace pas la notif pour process-mort.
3. **FSI** reste candidat prioritaire de flottant « natif » à trancher sur Motorola avant d’adopter l’overlay en produit.
4. **Inférence** : combiner snapshot CERTAIN + events runtime + UsageStats PROBABLE ; ne jamais traiter une occasion comme « Vu ».
5. **Sobriété** : pas d’activité de perception sans pending — **Démontré**.
6. Ne pas ouvrir V4-RAP-04 ni figer les contrats de présentation avant qualification physique des surfaces flottantes.

---

## 10. Verdict expérimental

### **SURFACES COMPARABLES LIVRÉES — OVERLAY ET INFÉRENCE DÉMONTRÉS SUR ÉMULATEUR — FSI/OEM ET COÛTS PHYSIQUES EN ATTENTE — INTÉGRATION NON ENGAGÉE**

R02 prolonge le lab R01 avec une surface overlay réelle, des modes de présentation forcés comparables, une inférence d’occasions CERTAIN/PROBABLE distincte de l’acquittement, et des compteurs de sobriété. La continuité process-mort reste portée par les notifications ; l’overlay et la perception runtime exigent un process vivant et se retirent proprement à l’écran éteint. Motorola non installé. V4-RAP-04 non engagé.

**Arrêt** après livraison du laboratoire actualisé et du présent rapport.
