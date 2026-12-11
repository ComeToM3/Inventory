# V4-08-C2 — Présentations arborescentes retenues

**Date :** 7 décembre 2026  
**Livré / installé :** `2.0.0+6131` · Motorola arm64 **8131** (Wi‑Fi ADB)  
**Données / rappels :** préservés (`firstInstallTime` 2026-11-25 ; pas de re-seed)

---

## 1. Corrections

| Décision | Réalisation |
|---|---|
| Police | Rétablie à **15** (taille réceptionnée) — plus de réduction typographique |
| Compacité | Padding / hauteur de ligne uniquement (`locationVerticalPadding` 2 → 0 si déplié) |
| Secondaires | `(n)` + total $ restent en **sous-ligne info** |

---

## 2. Par espace

| Espace | Présentation |
|---|---|
| **Biens / Stock** | Lignes compactes : titres + icônes + embranchements ; hauteur réduite, surtout si déplié |
| **À acheter** | Ancêtres **dépliés** = **icônes seules** (titre en sémantique) ; besoins d’achat en lignes normales |
| **Actions** | Chemin horizontal dynamique `A › B › C` ; chaque segment cliquable → représentation arborescente normale ; interaction ailleurs → recondensation |

Socle commun : `TreeHierarchy`, `TreeRowPressDetector`, Zones B/C — un seul moteur.

---

## 3. Preuves

| Preuve | Résultat |
|---|---|
| `flutter analyze` | OK |
| Install Wi‑Fi `adb install -r` | **Success** · `versionCode=8131` · `firstInstallTime` conservé |
| Captures | `docs/rapport-v4/_v4-08-c2/01-biens.png` · `02-stock.png` · `03-a-acheter.png` · `04-actions.png` |

---

## 4. Verdict

### **TROIS PRÉSENTATIONS LIVRÉES — POLICE RÉTABLIE — ACQUIS PRÉSERVÉS**

**Arrêt.**
