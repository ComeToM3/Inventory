# V4-REF-03-C1 — Consolidation des garanties du garde-fou opérationnel Android

**Date :** 11 décembre 2026  
**Identifiant :** `v4-ref-03-c1`  
**Base :** V4-REF-03 ; V4-REF-02  
**Nature :** correction de `tool/adb_inventory.py` + harmonisation `docs/dev-adb.md` / référentiel §7.3 — **aucun** changement fonctionnel Inventory, **aucune** interaction apps étrangères, **aucune** capture/vidéo/install applicative  

---

## 1. Écarts corrigés

| Écart (annoncé vs effectif V4-REF-03) | Correction C1 |
|---|---|
| `_require_fg_or_abort` relançait Inventory puis **exécutait quand même** le geste | Focus absent → geste **annulé définitivement** (`RESULT=cancelled`, exit `6`) ; recovery éventuelle **sans** rejouer le geste |
| `ensure` / `launch` = `force-stop` systématique (perte de contexte) | `ensure` = bring-to-front **sans** `force-stop` ; `restart`/`launch` = cold start volontaire |
| `back` après perte de focus renvoyait le code de **succès** de `launch` | `RESULT=focus_lost_after` (exit `4`) ; recovery ne masque pas l’échec |
| `install` sans vérification d’identité APK | Refus si package ≠ `io.github.cometom3.inventory` ou identité invérifiable (exit `7`) |
| Messages / codes peu discriminants | `RESULT=success\|refused\|cancelled\|focus_lost_after\|…` + codes documentés |

---

## 2. Garanties effectivement instaurées

1. **Annulation réelle** — pas de focus Inventory avant `tap`/`swipe`/`back` ⇒ injection non envoyée ; même si `ensure` réussit ensuite.
2. **Re-qualification obligatoire** — message explicite : re-qualifier l’écran avant un nouveau geste.
3. **Périmètre APK** — install refusé hors package Inventory vérifié (`aapt` / repli manifeste binaire contenant le package).
4. **Préservation de contexte** — `ensure` ne fait plus de `force-stop` ; redémarrage seulement via `restart`.
5. **Restitution** — succès / refus / annulation / perte de focus après coup / échec de recovery distingués sur stdout (`RESULT=…`) et codes de sortie.
6. **Limite assumée** — le garde-fou n’est **pas** une isolation absolue d’`adb input` (doc + docstring + §7.3).

---

## 3. Vérifications réalisées (locales, ciblées)

| Vérification | Résultat |
|---|---|
| `py_compile tool/adb_inventory.py` | OK |
| `back` sans `--allow-back` (sans appareil) | `RESULT=refused`, exit **5** |
| Identité APK Inventory `…+6153-arm64-debug.apk` | `io.github.cometom3.inventory` |
| APK/zip factice sans package Inventory | identité `None` → refus prévu |
| CLI `ensure` / `restart` distincts | OK |

Pas d’injection sur appareil, pas d’apps étrangères, pas de multimédia.

---

## 4. Instructions harmonisées

- `tool/adb_inventory.py` (comportement C1)
- `docs/dev-adb.md` — ensure vs restart ; annulation ; `RESULT` ; install identitaire
- Référentiel permanent **§7.3** — annulation du geste, re-qualification, ensure vs restart, non-isolation absolue
- Pointeur d’amendement sur le rapport V4-REF-03

---

## 5. Limites techniques restantes

- Fenêtre entre contrôle de focus et `input` : une bascule concurrente reste possible (course OS) — non éliminable sans pilote d’accessibilité dédié.
- Sans `aapt`, la vérification APK se limite à la présence du package Inventory dans le manifeste binaire (refus si absent ; pas une preuve cryptographique).
- Contournement possible via `adb shell input` brut — interdit par §7.3, hors enforcement OS.

---

## 6. Verdict

### **GARANTIES DU GARDE-FOU ALIGNÉES SUR LE COMPORTEMENT EFFECTIF — GESTE ANNULÉ SI FOCUS ABSENT — CONTEXTE PRÉSERVÉ PAR `ensure` — ARRÊT**
