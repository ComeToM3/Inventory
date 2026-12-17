# V4-REF-02 — Diagnostic des interactions Android hors Inventory

**Date :** 11 décembre 2026  
**Identifiant :** `v4-ref-02`  
**Nature :** diagnostic exclusivement — **aucune** modification de code, scripts, données ni instructions permanentes  
**Sources :** journaux d’exécution ADB des consolidations V4-14 (notamment C1–C5), transcriptions d’agent, `docs/dev-adb.md`, V4-REF-01, référentiel permanent  
**Package réel :** `io.github.cometom3.inventory` / `.MainActivity`

---

## 1. Circonstances du dysfonctionnement

Lors des qualifications Motorola (USB), Inventory quitte régulièrement le premier plan et des applications étrangères (ex. 9GAG, Play Store, Contacts, Téléphone, Paramètres, tiroir système) apparaissent sous les injections ADB.

Le phénomène se produit **pendant** des séquences agent déjà lancées : relance, `input tap` / `swipe`, `KEYCODE_BACK` / `HOME`, dumps UI — pas comme un crash Inventory démontré ouvrant une autre app.

Preuves d’observation (C5 et antérieurs V4-14) :

- `mCurrentFocus` = `com.ninegag.android.app/...HomeActivity` alors que l’agent poursuivait des gestes « Inventory ».
- Dump UI `Ask / Home / Top / Trending…` (9GAG) après une tentative de relance.
- Focus `NotificationShade`, dialogue de permissions Google, panneau Rappels — pendant des taps coordonnés.
- Commentaire explicite dans une séquence C1 : *« Do NOT press back (opens other apps) »* — reconnaissance déjà faite en cours de mandat.
- Nettoyages réactifs : `am force-stop` sur dialer, contacts, settings — symptôme traité, pas la cause.

---

## 2. Commandes et mécanismes concernés

| Mécanisme | Rôle dans le dysfonctionnement |
|---|---|
| `adb shell input tap` / `swipe` / `keyevent` | Injection **globale** vers l’écran / la fenêtre focalisée — **non** bornée au package Inventory |
| `uiautomator dump` + `screencap` | Lisent l’UI **actuelle** ; n’empêchent pas les injections suivantes si le focus a changé |
| `am force-stop <pkg>` + relance | Si `<pkg>` est faux, Inventory n’est pas relancé ; le focus reste ailleurs |
| `monkey -p <pkg> -c LAUNCHER 1` | Correct **si** le package est le bon ; sinon n’ouvre pas Inventory |
| `am start -n …/MainActivity` | Relance fiable **lorsque** le package est exact |
| `KEYCODE_HOME` | Sort d’Inventory vers le lanceur ; les taps suivants frappent icônes / widgets |
| `KEYCODE_BACK` | Peut fermer Inventory, un dialogue, ou laisser un autre contexte — effet dépendant de l’état |
| Coordonnées figées (ex. `671,348`) | Valides seulement si Inventory est au premier plan **et** l’écran attendu est affiché |

`docs/dev-adb.md` couvre connexion, install `-r`, convention `versionCode` arm64 — **pas** l’hygiène d’interaction ni le garde-fou de premier plan.

V4-REF-01 rappelle l’install ADB et l’observation Motorola, sans procédure « abort si focus ≠ Inventory ».

---

## 3. Causes démontrées

### A. Utilisation inadéquate des outils par l’agent (principale)

1. **Mauvais package** — au moins une séquence C5 a ciblé `com.inventory.app` (inexistant) au lieu de `io.github.cometom3.inventory`. `force-stop` / `monkey` n’ont alors aucun effet utile ; le premier plan (ex. 9GAG) reste actif.
2. **Absence de garde-fou de focus** — les scripts enchaînent taps/swipes sans exiger `mCurrentFocus` ∈ Inventory entre les étapes. Quand le focus part, les injections **continuent** sur l’app étrangère.
3. **Séquencement destructeur de contexte** — `KEYCODE_HOME` / `KEYCODE_BACK` hors état UI vérifié font quitter Inventory ; la suite suppose encore la fiche / l’arbre.
4. **Ciblage par coordonnées sans revalidation** — après perte de focus, chargement incomplet (« Chargement de l’inventaire… »), shade ou clavier, les mêmes coordonnées n’atteignent plus le contrôle Inventory prévu.

### B. Limite intrinsèque de l’outillage ADB `input` (structurelle)

`adb shell input` n’est **pas** un pilote d’application : c’est une injection système. Dès qu’Inventory n’est plus au premier plan, toute poursuite est par construction hors cible. Ce n’est pas un défaut du binaire Inventory.

### C. Ce qui n’est pas démontré comme cause

| Hypothèse | Statut |
|---|---|
| Bug Inventory qui lancerait 9GAG / Play Store | **Non démontré** — aucune Intent Inventory vers ces apps dans les journaux examinés |
| Défaut de `docs/dev-adb.md` « cassant » ADB | **Non** — la doc est incomplète sur l’interaction, pas fausse sur l’install |
| `monkey` seul ouvre toujours une app étrangère | **Non** — avec le bon `-p`, il lance Inventory ; le problème apparaît surtout avec mauvais package + HOME/BACK + input sans garde |

---

## 4. Pourquoi les interactions se poursuivent hors Inventory

Enchaînement typique observé :

1. Focus perdu (HOME/BACK, shade, app déjà ouverte, mauvais relaunch).
2. L’agent ne s’arrête pas : dump éventuellement incohérent, puis `input` suivant.
3. Les taps atterrissent dans l’app étrangère (navigation 9GAG, etc.), ce qui **aggrave** l’écart.
4. Tentatives de « récupération » (`force-stop` d’apps tierces, nouveaux taps) sans recentrer Inventory d’abord.

Cause opératoire : **pipelines linéaires sans condition d’arrêt sur le package au premier plan**.

---

## 5. Adéquation des mécanismes existants

| Mécanisme | Correctement utilisé ? |
|---|---|
| Package `io.github.cometom3.inventory` | Souvent oui ; **parfois non** (erreur démontrée) |
| `am start -n …MainActivity` | Disponible et fiable — parfois remplacé par `monkey` ou omis après mauvais `force-stop` |
| `install -r` / préservation `firstInstallTime` | Conformément à `dev-adb.md` |
| Vérification `dumpsys window` / `mCurrentFocus` | Utilisée **sporadiquement**, rarement comme **précondition** d’injection |
| Abort si UI ≠ Inventory | **Non instauré** |

Les outils existants suffisent techniquement ; la discipline d’emploi manque.

---

## 6. Instructions permanentes et documentation opérationnelle

| Document | Suffisance pour ce risque |
|---|---|
| Référentiel permanent | Exige preuves / non-régression / pas de perte de données — **silencieux** sur l’hygiène ADB multi-apps |
| `docs/dev-adb.md` | Suffisant pour **connexion + install** ; **inadapté / incomplet** pour qualification interactive |
| V4-REF-01 | Rappelle install + observation appareil ; **pas** de protocole anti-dérive de focus |

**Verdict documentaire :** les instructions ne sont pas « mal écrites » sur l’install ; elles sont **insuffisantes** sur le contrôle du premier plan. Le dysfonctionnement vient surtout d’une **mauvaise application / absence de procédure**, pas d’une contradiction normative.

**Nécessité de compléter les instructions permanentes / `dev-adb.md` :** **oui, réelle** — de façon ciblée (hygiène d’interaction), **après validation** (hors présent mandat). Pas de refonte du référentiel d’ingénierie requise pour ce seul sujet.

---

## 7. Limites du diagnostic

- Mandat non reproducteur : pas de nouvelle ouverture volontaire d’apps étrangères.
- Pas d’audit exhaustif de toutes les sessions V4 — échantillon V4-14 / C5 et journaux associés.
- Impossible de départager ici la part éventuelle d’usage humain concurrent du téléphone pendant l’ADB (hypothèse ouverte).
- Les outils « computer use » Cursor n’ont pas été la voie principale des dérives V4-14 examinées (ADB shell).

---

## 8. Corrections recommandées (non engagées)

Sous réserve de validation propriétaire :

1. **Garde-fou obligatoire** avant chaque lot `input` : `mCurrentFocus` (ou `topResumedActivity`) contient `io.github.cometom3.inventory` — sinon **stop** + `am start -n …MainActivity` + nouvel dump.
2. **Package unique** documenté et recopié depuis `dev-adb.md` / constante ; interdire les identifiants inventés (`com.inventory.app`).
3. **Interdire** `KEYCODE_HOME` en qualification Inventory ; `KEYCODE_BACK` seulement si le dump confirme un overlay Inventory à fermer.
4. Préférer `am start -W -n …MainActivity` à `monkey` pour la relance.
5. Attendre un dump « prêt » (ex. `Inventaire`, pas « Chargement… ») avant le premier tap métier.
6. Étendre `docs/dev-adb.md` (ou une fiche qualification courte) avec ce protocole — plutôt qu’alourdir le référentiel permanent.

---

## 9. Verdict

### **CAUSE PRINCIPALE DÉMONTRÉE : OUTILLAGE ADB `input` GLOBAL + ABSENCE DE GARDE-FOU DE PREMIER PLAN + ERREURS DE PACKAGE / SÉQUENCEMENT PAR L’AGENT — PAS UN DÉFAUT FONCTIONNEL D’INVENTORY OUVRANT DES APPS TIERCES**

Compléter la doc opérationnelle ADB est **justifié** ; aucune correction code Inventory n’est indiquée par ce diagnostic.

**Arrêt** — pas de chantier correctif engagé.
