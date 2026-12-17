# V4-REF-03 — Consolidation de la discipline opérationnelle Android et des moyens de qualification

**Date :** 11 décembre 2026  
**Identifiant :** `v4-ref-03`  
**Base :** V4-REF-02 (causes démontrées) ; V4-REF-01 ; consolidations V4-14  
**Nature :** consolidation **opérationnelle et documentaire** — **aucun** changement fonctionnel applicatif, **aucune** interaction avec des apps étrangères, **aucune** modification des données utilisateur  
**Références mises à jour :** référentiel permanent §7.3 ; `docs/dev-adb.md` ; `tool/adb_inventory.py` ; pointeurs V4-REF-01 §5.7 et `docs/invetory-v4.md`  

**Amendement :** garanties effectives du garde-fou consolidées dans **V4-REF-03-C1** (`docs/rapport-v4/v4-ref-03-c1-garanties-garde-fou-operationnel-android.md`).

---

## 1. Corrections opérationnelles réalisées

| Cause V4-REF-02 | Traitement |
|---|---|
| Package inventé / faux | Constante unique `io.github.cometom3.inventory` dans `tool/adb_inventory.py` + doc impérative |
| `input` global sans garde-fou | `tap` / `swipe` / `back` exigent Inventory au premier plan ; sinon **BLOCKED** |
| Poursuite hors focus | Interruption + tentative de relance **directe** Inventory seulement ; jamais d’apps tierces |
| `HOME` / `BACK` destructeurs | `HOME` non exposé ; `BACK` refusé sans `--allow-back` |
| Relance ambiguë (`monkey`, mauvais pkg) | `launch` / `ensure` = `am force-stop` **Inventory** + `am start -W -n …MainActivity` |
| Doc limitée à l’install | `docs/dev-adb.md` étendu : identité, qualification interactive, sobriété des preuves |
| Référentiel silencieux | Nouveau **§7.3** impératif dans `.cursor/rules/inventory-engineering.mdc` |

---

## 2. Garde-fous effectivement instaurés

Outil : `tool/adb_inventory.py`

| Commande | Effet |
|---|---|
| `devices` | Liste les serials connectés (ciblage explicite) |
| `focus` | Affiche `mCurrentFocus` ; code sortie ≠ 0 si hors Inventory |
| `ensure` / `launch` | Remet Inventory au premier plan sans toucher d’autres packages |
| `tap` / `swipe` | Vérifient le focus **avant** ; échouent si perte de focus **après** |
| `back --allow-back` | Seul chemin BACK autorisé ; sinon refus |
| `install` / `version` | Install `-r` et lecture version du package réel |

Vérification locale : module compilable (`py_compile`) ; `devices` opérationnel (aucun appareil connecté au moment du smoke-test — comportement d’échec propre).

**Hors outil :** les règles §7.3 s’imposent à toute séquence ADB manuelle ; en cas d’impossibilité de garantir le périmètre → **arrêt** et signalement.

---

## 3. Instructions consolidées

| Lieu | Contenu |
|---|---|
| Référentiel permanent **§7.3** | Périmètre Inventory-only, package réel, focus, HOME/BACK, sobriété preuves / **interdiction vidéo sans autorisation** |
| `docs/dev-adb.md` | Procédure opérationnelle unique (connexion + install + qualification interactive + pièges V4-REF-02) |
| V4-REF-01 §5.7 | Pointeur vers §7.3 / `dev-adb` / outil (pas de duplication du protocole) |
| `docs/invetory-v4.md` | Pointeur V4-REF-03 |

Pas de second document « parallèle » de procédure : une source opérationnelle (`dev-adb.md`) + règles impératives permanentes + mécanisme exécutable.

---

## 4. Sobriété des moyens de qualification

Intégrée au §7.3 et à `dev-adb.md` :

- Priorité code / logs / observations ciblées.
- Captures non systématiques.
- Vidéo uniquement avec autorisation utilisateur explicite.
- Pas de substitution à la réception physique.

Aucune capture ni vidéo produite pour le présent mandat.

---

## 5. Limites

- Les garde-fous s’appliquent lorsque l’agent **utilise** `tool/adb_inventory.py` (ou respecte §7.3). Un contournement volontaire par `adb shell input` brut reste techniquement possible — interdit par le référentiel.
- `adb input` reste global au niveau OS ; le script mitige par pré/post-contrôle de focus, pas par un sandbox Android.
- Usage humain concurrent du téléphone pendant l’ADB : hors contrôle outil — en cas de perte de focus répétée → stop et signalement.
- Smoke-test sans appareil connecté : pas de rejeu interactif sur Motorola dans ce mandat (non requis pour une consolidation documentaire / outillage).

---

## 6. Verdict

### **DISCIPLINE ANDROID CONSOLIDÉE — §7.3 + `dev-adb.md` + `tool/adb_inventory.py` — CAUSES V4-REF-02 TRAITÉES AU NIVEAU OPÉRATIONNEL — ARRÊT**
