# -*- coding: utf-8 -*-
"""V4-REF-06-C1 — merge enrichments into permanent referential. Documentary only."""
from __future__ import annotations

import re
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
REF = ROOT / "docs/inventory-documents-directeurs/Inventory-Referentiel-Fonctionnel-Permanent.md"
ENR = Path(__file__).with_name("_ref06c1_enrichments.md")
OUT = qualification_path(REF)


def section(name: str, text: str) -> str:
    m = re.search(
        rf"<!-- SECTION:{re.escape(name)} -->\n(.*?)<!-- /SECTION:{re.escape(name)} -->",
        text,
        flags=re.S,
    )
    if not m:
        raise SystemExit(f"missing enrichment section {name}")
    return m.group(1).strip()


def replace_entry(doc: str, eid: str, body_lines: list[str]) -> str:
    """Replace ### EID block until next ### or # heading."""
    pat = re.compile(
        rf"(### {re.escape(eid)} — [^\n]*\n)(.*?)(?=\n### |\n# |\Z)",
        re.S,
    )
    m = pat.search(doc)
    if not m:
        raise SystemExit(f"entry not found: {eid}")
    title_line = m.group(1)
    new_body = "\n".join(body_lines).rstrip() + "\n\n"
    return doc[: m.start()] + title_line + new_body + doc[m.end() :]


def insert_before(doc: str, marker: str, insert: str) -> str:
    i = doc.find(marker)
    if i < 0:
        raise SystemExit(f"marker not found: {marker[:60]}")
    return doc[:i] + insert.rstrip() + "\n\n" + doc[i:]


def main() -> None:
    doc = REF.read_text(encoding="utf-8")
    enr = ENR.read_text(encoding="utf-8")

    # Header consolidation note
    doc = doc.replace(
        "**Date de constitution :** 17 décembre 2026 · mandat **V4-REF-06**",
        "**Date de constitution :** 17 décembre 2026 · mandat **V4-REF-06**  \n"
        "**Consolidation :** 17 décembre 2026 · mandat **V4-REF-06-C1** "
        "(exhaustivité, granularité, contradictions, pérennité)",
    )

    # Insert traçabilité note after schema paragraph
    schema_note = (
        "\n\n**Traçabilité des subdivisions (C1) :** les IDs existants sont préservés ; "
        "les comportements indépendants ajoutés portent des IDs nouveaux "
        "(`ARB-16`…, `RAP-07`…, `OBJ-03`, `FIC-05`, `BIE-05`/`06`, `STO-03`, "
        "`ACH-03`/`04`, `TAC-11`, `MED-01`, `ARB-17`…`19`) avec renvoi à l’entrée "
        "parente le cas échéant.\n"
    )
    if "Traçabilité des subdivisions (C1)" not in doc:
        doc = doc.replace(
            "`RET`/`REP`/`OUV`.\n",
            "`RET`/`REP`/`OUV`." + schema_note,
        )

    # Modalités after Autorité block — before Schéma
    if "## Modalités d’actualisation du référentiel" not in doc:
        modalities = section("MODALITES_ACTUALISATION", enr)
        doc = insert_before(doc, "## Schéma d’identifiants", modalities + "\n\n---\n\n")

    # --- Enrich existing critical entries ---
    doc = replace_entry(
        doc,
        "ARB-05",
        [
            "- **Finalité :** Densifier la projection Actions via chemins `A › B › C`.",
            "- **Besoin :** Réduire la hauteur des ancêtres structuraux sans feuilles matérielles affichées.",
            "- **Justification :** V4-08-C2 (trois présentations) ; V4-11 / C1 ; UX-04.",
            "- **Comportement attendu :** Vue d’ensemble — les ancêtres éligibles sont fusionnés en `_PathSlot` ; tap segment → révélation temporaire ; détails opérationnels = **ARB-16**. **Ce n’est pas** le seul « compactage » du produit : Biens/Stock compactent par densité (padding) ; À acheter par icon-only (**ARB-06**).",
            "- **Conditions :** Espace Actions seulement pour le mécanisme **path**.",
            "- **Règles et paramètres :** `nestBoost = nodes.length - 1` ; particularité **S** justifiée (pas une divergence d’implémentation non documentée).",
            "- **États :** condensé / révélé / stand-alone (voir ARB-16).",
            "- **Exceptions :** Biens/Stock/À acheter : pas de path (N) — **décision** V4-08-C2, non un oubli.",
            "- **Interactions :** ARB-16, ARB-17, CHR territoires, TAC expand.",
            "- **Applicabilité espaces :** Actions (**S**)",
            "- **Données / persistance :** N/A (UI)",
            "- **Critères de conformité observables :**",
            "  - **Complet :** path interactif sur hiérarchie profonde éligible ; territoires peints (nestBoost > 0) ; pas de path exigé hors Actions.",
            "  - **Partiel :** path sans territoires / sans révélation.",
            "  - **Incorrect :** exiger le même path en Biens ; traiter l’absence de path hors Actions comme régression.",
            "  - **Absent :** aucune condensation Actions alors que chaînes ≥2 éligibles.",
            "- **Références :** V4-08-C2 ; V4-11-C1 ; UX-04 ; `actions_tree_screen`",
            "- **Statut décision :** Retenu (particularité Actions) — contradiction C-ARB-05 **résolue** en C1",
        ],
    )

    doc = replace_entry(
        doc,
        "ARB-06",
        [
            "- **Finalité :** Densifier À acheter en priorisant les besoins.",
            "- **Besoin :** Réduire le bruit textuel des emplacements ouverts.",
            "- **Justification :** V4-08-C2.",
            "- **Comportement attendu :** `toBuyIconOnly` : nœud structural **et** expanded → **icône seule** ; titre porté par Semantics (a11y) ; **le nœud reste dans la liste** (guides/indentation inchangés). Ne pas confondre masquage de titre et disparition d’emplacement.",
            "- **Conditions :** Espace `to_buy`.",
            "- **Règles et paramètres :** Besoins d’achat = lignes normales (titre visible).",
            "- **États :** icon-only / titre complet (replié ou non structural).",
            "- **Exceptions :** —",
            "- **Interactions :** ACH-02 (alias métier) ; guides ARB.",
            "- **Applicabilité espaces :** À acheter (**S**)",
            "- **Données / persistance :** N/A",
            "- **Critères de conformité observables :**",
            "  - **Complet :** ancêtre déplié = icône ; enfants/besoins visibles ; label a11y présent.",
            "  - **Incorrect :** nœud retiré de la liste à l’expand ; disparition des emplacements.",
            "  - **Absent :** titres toujours visibles sur ancêtres dépliés (non-conformité à C2).",
            "- **Références :** V4-08-C2 ; UX-04 ; `inventory_tree_screen` `toBuyIconOnly`",
            "- **Statut décision :** Retenu (particularité) — C-ARB-06 **résolue**",
        ],
    )

    doc = replace_entry(
        doc,
        "ARB-07",
        [
            "- **Finalité :** Estimer le contenu `(N)` sur le titre.",
            "- **Besoin :** Anticiper l’ouverture sans sous-ligne.",
            "- **Justification :** V4-12 (réceptionné) ; API unifiée UX-04 (`directChildCount`).",
            "- **Comportement attendu :** Vue d’ensemble — compteurs d’enfants matériels directs sur titres des contenants ; détails = **ARB-18**. Actions : même logique matérielle (hors feuilles d’intention).",
            "- **Conditions :** Types `canContain`.",
            "- **Règles et paramètres :** Voir ARB-18 (préchargement, `(0)`, exclusion Actions, retrait sous-ligne).",
            "- **États :** null si cache non chargé → `(N)`.",
            "- **Exceptions :** Délai court possible (limite V4-12).",
            "- **Interactions :** ARB-18 ; ARB-19.",
            "- **Applicabilité espaces :** Commun (**C**) / Actions adapté (**A**)",
            "- **Données / persistance :** Cache contrôleur",
            "- **Critères de conformité observables :** Voir ARB-18.",
            "- **Références :** V4-12 ; UX-04",
            "- **Statut décision :** Retenu — C-ARB-07 **résolue** via ARB-18",
        ],
    )

    doc = replace_entry(
        doc,
        "TAC-07",
        [
            "- **Finalité :** Ajuster rapidement la fréquence depuis la ligne.",
            "- **Besoin :** Cycle sans ouvrir la fiche.",
            "- **Justification :** Contrats §4.4 (C5/C6/C7) ; `ReminderDefaults.quickCycleDays`.",
            "- **Comportement attendu :** Tap trailing `N🔔` (rappel **actif** Actions) parcourt **1 → 3 → 7 → 14 → 30 → 1**. Valeur hors grille conservée jusqu’au tap suivant. **Orthogonal** à la roulette fiche 1..90 et à `ReminderDurationControl` (voir **FIC-05**). Édition libre / retrait : fiche ou éditeur (`openReminderEditor`).",
            "- **Conditions :** Rappel actif ; feuille Actions.",
            "- **Règles et paramètres :** Sans rappel actif : pas de cloche ligne (C7).",
            "- **États :** idle / après-cycle",
            "- **Exceptions :** —",
            "- **Interactions :** `setReminderInterval` ; FIC-04/05 ; RAP-01/06/10",
            "- **Applicabilité espaces :** Actions",
            "- **Données / persistance :** `interval_days` (+ nouvel `anchor_at` à la modification)",
            "- **Critères de conformité observables :**",
            "  - **Complet :** cycle grille ; hors-grille préservé un tap ; fiche permet autre valeur 1..90.",
            "  - **Incorrect :** cycle seul sans accès fiche ; confusion avec report minutes.",
            "- **Références :** §4.4 ; `ReminderDefaults.quickCycleDays`",
            "- **Statut décision :** Retenu — C-TAC-07 **résolue**",
        ],
    )

    doc = replace_entry(
        doc,
        "BIE-03",
        [
            "- **Finalité :** Intentions structurelles Vendre / Donner / Réparer liées au bien.",
            "- **Besoin :** Matérialiser l’intention sans double saisie.",
            "- **Justification :** Contrats §3.4 (création / anti-doublon / retrait manuel) **tels qu’amendés par V4-13** pour le changement d’objectif.",
            "- **Comportement attendu :**",
            "  1. Attribution objectif → crée action `objective_*` **sans rappel** ; anti-doublon sur `(target, origin)` ; pose indicateur non consulté.",
            "  2. **Changement** d’objectif (Vendre↔Donner↔Réparer) → **actualisation in-place** de l’action d’origine (même `id`, notes et rappel conservés ; titre/`origin` mis à jour) — **V4-13** (remplace delete+recreate du libellé antérieur §3.4).",
            "  3. Objectif → **Aucun** → retrait de l’action `objective_*` (cascade rappel).",
            "  4. Retrait **manuel** de l’action objectif → **conserve** l’objectif bien ; **pas** de recréation auto.",
            "  5. Actions `manual` jamais touchées par la sync objectif.",
            "  6. Retrait objectif / création action : **uniquement** fiche Bien ou balayage objectif arbre — bouton « Ajouter une action » fiche retiré (RET-05 / V4-13).",
            "- **Conditions :** Item Biens.",
            "- **Règles et paramètres :** `ItemObjective` ; `ActionOrigin.forObjective`.",
            "- **États :** Aucun / Vendre / Donner / Réparer",
            "- **Exceptions :** Conflit rare deux origins → résolution Engine (V4-13).",
            "- **Interactions :** REL-02 ; ACT ; DON-06 ; INV-03",
            "- **Applicabilité espaces :** Biens (+ projection Actions)",
            "- **Données / persistance :** nodes.objective + actions",
            "- **Critères de conformité observables :**",
            "  - **Complet :** Vendre→Donner conserve id/notes ; Aucun retire action ; delete manuel sans recréation ; manuel intact.",
            "  - **Incorrect :** delete+recreate perdant notes/rappel au changement ; double action même origin.",
            "- **Références :** V4-13 ; contrats §3.4 ; `InventoryEngine._syncObjectiveActions`",
            "- **Statut décision :** Retenu — C-BIE-REL **résolue** (norme = V4-13 ; contrats §3.4 texte à aligner)",
        ],
    )

    doc = replace_entry(
        doc,
        "REL-02",
        [
            "- **Finalité :** Synchroniser Actions d’origine objectif avec l’objectif Bien.",
            "- **Besoin :** Une intention structurelle ↔ une action traçable.",
            "- **Justification :** §3.4 + **V4-13**.",
            "- **Comportement attendu :** Identique à BIE-03 pour le cycle de vie ; projection Actions rafraîchie (`reloadActionsOnly`) après save Bien.",
            "- **Conditions :** Changement d’objectif validé (fiche ou balayage).",
            "- **Règles et paramètres :** Anti-doublon `origin` ; in-place sur changement.",
            "- **États :** —",
            "- **Exceptions :** —",
            "- **Interactions :** BIE-03 ; ACT-01",
            "- **Applicabilité espaces :** Biens / Actions",
            "- **Données / persistance :** actions (+ cascade reminders)",
            "- **Critères de conformité observables :** Voir BIE-03 ; sous-ligne/fiche Actions reflètent le nouvel objectif.",
            "- **Références :** V4-13 ; contrats §3.4",
            "- **Statut décision :** Retenu",
        ],
    )

    doc = replace_entry(
        doc,
        "ACH-02",
        [
            "- **Finalité :** Alias métier de ARB-06 pour l’espace À acheter.",
            "- **Besoin :** Traçabilité depuis le domaine Achats.",
            "- **Justification :** V4-08-C2.",
            "- **Comportement attendu :** Identique **ARB-06** (icon-only titres, nœuds présents).",
            "- **Conditions :** À acheter.",
            "- **Règles et paramètres :** —",
            "- **États :** —",
            "- **Exceptions :** —",
            "- **Interactions :** ARB-06",
            "- **Applicabilité espaces :** À acheter",
            "- **Données / persistance :** N/A",
            "- **Critères de conformité observables :** Voir ARB-06.",
            "- **Références :** V4-08-C2",
            "- **Statut décision :** Retenu (particularité)",
        ],
    )

    doc = replace_entry(
        doc,
        "FIC-04",
        [
            "- **Finalité :** Configurer fréquence et heure d’un rappel **existant**.",
            "- **Besoin :** Personnaliser après activation volontaire.",
            "- **Justification :** Contrats §4.4 C7 ; V4-RAP-01 ; V4-15-C1.",
            "- **Comportement attendu :** En édition d’action, sélecteurs intervalle (`1..90` j) + heure/minute **si et seulement si** `reminder != null`. Activation initiale = balayage LTR → 7 j (**RAP-06**) puis trailing/fiche. Pas de dates d’échéance métier. Surfaces distinctes : **FIC-05**.",
            "- **Conditions :** Édition action avec rappel actif/présent.",
            "- **Règles et paramètres :** Absents en création pure / sans rappel = parcours C7 (pas une disparition de capacité).",
            "- **États :** sans rappel (champs absents) / avec rappel (champs visibles)",
            "- **Exceptions :** Arbitrage **A5** si une affordance « configurer avant activation » est souhaitée ultérieurement — **non** norme actuelle.",
            "- **Interactions :** RAP-06/01/09/10 ; TAC-07 ; FIC-05",
            "- **Applicabilité espaces :** Actions",
            "- **Données / persistance :** reminders",
            "- **Critères de conformité observables :**",
            "  - **Complet :** après swipe 7 j, fiche montre fréquence+heure ; modification persistée.",
            "  - **Partiel :** champs visibles mais non branchés Engine.",
            "  - **Incorrect :** impossible d’activer un rappel (ni swipe ni autre).",
            "  - **Inaccessible :** rappel actif mais champs absents en édition.",
            "  - **Norme ≠ préférence :** absence des champs **avant** activation = conforme C7, pas régression.",
            "- **Références :** §4.4 ; `action_creation_screen` ; V4-15-C1",
            "- **Statut décision :** Retenu — C-FIC-04 / A5 documentés",
        ],
    )

    doc = replace_entry(
        doc,
        "OBJ-01",
        [
            "- **Finalité :** Détails libres structurés (précisions) sur une action.",
            "- **Besoin :** Clarifier l’intention sans sous-tâches.",
            "- **Justification :** V4-15-C1.",
            "- **Comportement attendu :** Points sérialisés newline (`ActionNotes`) ; UI puces ; legacy monobloc = 1 point ; restitution fiche / sous-ligne / bulle via `ActionConsultationBody`. Manipulation individuelle détaillée = **OBJ-03**.",
            "- **Conditions :** Actions.",
            "- **Règles et paramètres :** Colonne `notes` ; plafond 2000 ; pas de nouveau champ SQLite.",
            "- **États :** 0..n points",
            "- **Exceptions :** —",
            "- **Interactions :** OBJ-03 ; RAP-08 ; ARB-19",
            "- **Applicabilité espaces :** Actions",
            "- **Données / persistance :** `actions.notes`",
            "- **Critères de conformité observables :** Points listés sur toutes les surfaces de consultation ; legacy préservé.",
            "- **Références :** V4-15-C1 ; `ActionNotes`",
            "- **Statut décision :** Retenu",
        ],
    )

    doc = replace_entry(
        doc,
        "RAP-01",
        [
            "- **Finalité :** Mémoire périodique sans agenda.",
            "- **Besoin :** Réactivation d’attention.",
            "- **Justification :** Contrats §4.4–4.5.",
            "- **Comportement attendu :** `interval_days ≥ 1` ; défaut activation **7** ; premier avis après intervalle complet ; matin défaut 08:00 (heure fiche personnalisable — RAP-09) ; modification intervalle = nouvel `anchor_at` ; pas de rattrapage en rafale ; pas de création auto à la création d’action.",
            "- **Conditions :** Rappel enabled sur action.",
            "- **Règles et paramètres :** Cycle rapide et roulettes : FIC-05 / TAC-07.",
            "- **États :** enabled / disabled",
            "- **Exceptions :** —",
            "- **Interactions :** RAP-06…12 ; Policy",
            "- **Applicabilité espaces :** Actions (config) ; présentation transversale",
            "- **Données / persistance :** reminders",
            "- **Critères de conformité observables :**",
            "  - **Complet :** échéance cohérente ; changement fréquence recalcule ; une attention à la fois.",
            "  - **Incorrect :** file d’occurrences ; échéance métier type calendrier.",
            "- **Références :** contrats §4",
            "- **Statut décision :** Retenu",
        ],
    )

    # Insert new entries before section 21
    new_entries = section("NEW_ENTRIES", enr)
    if "### ARB-16 —" not in doc:
        doc = insert_before(
            doc,
            "# 21. Décisions de retrait, remplacement et report",
            "# 3 bis / 11 bis / 12 bis — Entrées ajoutées V4-REF-06-C1\n\n"
            + new_entries
            + "\n\n---\n\n",
        )

    # Contradictions + correspondence before Annexe A
    contra = section("CONTRADICTIONS_RESOLUES", enr)
    corr = section("CORRESPONDANCE_REF05", enr)
    if "## Contradictions — résolution C1" not in doc:
        doc = insert_before(
            doc,
            "# Annexe A — Confrontation code",
            contra + "\n\n" + corr + "\n\n---\n\n",
        )

    # Enrich Annexe A with C1 notes
    if "V4-REF-06-C1" not in doc.split("# Annexe A", 1)[-1][:400]:
        doc = doc.replace(
            "# Annexe A — Confrontation code (17 déc. 2026)\n\n"
            "*Norme = corps du référentiel. Ci-dessous : lecture de code uniquement (pas tests, pas device).*\n",
            "# Annexe A — Confrontation code (17 déc. 2026 · enrichi C1)\n\n"
            "*Norme = corps du référentiel. Ci-dessous : lecture de code uniquement (pas tests, pas device). "
            "C1 : chaînes path (`_condenseActionsSlots`), sync objectifs (`_syncObjectiveActions` V4-13), "
            "compteurs (`directChildCount`), sélecteurs rappel (fiche vs cycle vs ReminderDurationControl).*\n",
        )

    # Extend annex A table rows if missing
    extra_rows = """| Path formation/stand-alone | `_canJoinPath` / `_mustStandAlone` | Intégré (ARB-16) |
| Déploiement progressif Actions | pas d’auto-expand ancêtres refresh | Intégré (ARB-17) |
| Compteurs titre + ensure* | `directChildCount` | Intégré (ARB-18) |
| Objectif change in-place | `_syncObjectiveActions` | Intégré (BIE-03) |
| Précisions multi-puces | `ActionNotes` + UI C1 | Intégré (OBJ-03) |
| Fiche temporelle si reminder | `reminder != null` | Intégré (FIC-04) — A5 ouvert |
| Cycle vs roulette | quickCycleDays + CompactRoulette + DurationControl | Intégré (FIC-05) |
"""
    if "_canJoinPath" not in doc:
        doc = doc.replace(
            "| reminderEligible nœuds | `false` | Intégré |\n",
            "| reminderEligible nœuds | `false` | Intégré |\n" + extra_rows,
        )

    # Update Annexe B index
    old_b = (
        "IDN-01…03 · DON-01…06 · ARB-01…15 · TAC-01…10 · BIE-01…04 · STO-01…02 · "
        "ACH-01…02 · ACT-01…07 · REL-01…05 · FIC-01…04 · OBJ-01…02 · RAP-01…06 · "
        "REC-01…02 · ICO-01 · LIN-01…02 · CHR-01…05 · NAV-01…03 · SAU-01…03 · "
        "PAR-01 · DEM-01…02 · INV-01…04 · RET/REP/OUV (§21).\n\n"
        "**Total :** 90+ entrées nominatives · 21 harmonies · matrices applicabilité + relations."
    )
    new_b = (
        "IDN-01…03 · DON-01…06 · ARB-01…19 · TAC-01…11 · BIE-01…06 · STO-01…03 · "
        "ACH-01…04 · ACT-01…07 · REL-01…05 · FIC-01…05 · OBJ-01…03 · RAP-01…12 · "
        "REC-01…02 · ICO-01 · LIN-01…02 · MED-01 · CHR-01…05 · NAV-01…03 · SAU-01…03 · "
        "PAR-01 · DEM-01…02 · INV-01…04 · RET/REP/OUV (§21).\n\n"
        "**Total (C1) :** ~115+ entrées nominatives · 21 harmonies · matrices · relations · "
        "contradictions résolues · correspondance REF-05 · modalités d’actualisation.\n\n"
        "*Fin du référentiel permanent. Actualisation selon section « Modalités d’actualisation » "
        "après décision utilisateur explicite.*"
    )
    if old_b in doc:
        doc = doc.replace(old_b, new_b)
    else:
        # fallback: replace total line
        doc = re.sub(
            r"\*\*Total :\*\*.*",
            new_b.split("\n\n", 1)[1] if False else (
                "**Total (C1) :** ~115+ entrées nominatives · 21 harmonies · matrices · "
                "relations · contradictions · correspondance REF-05 · modalités d’actualisation."
            ),
            doc,
            count=1,
        )
        if "ARB-01…19" not in doc:
            doc = doc.replace("ARB-01…15", "ARB-01…19")
            doc = doc.replace("TAC-01…10", "TAC-01…11")
            doc = doc.replace("BIE-01…04", "BIE-01…06")
            doc = doc.replace("STO-01…02", "STO-01…03")
            doc = doc.replace("ACH-01…02", "ACH-01…04")
            doc = doc.replace("FIC-01…04", "FIC-01…05")
            doc = doc.replace("OBJ-01…02", "OBJ-01…03")
            doc = doc.replace("RAP-01…06", "RAP-01…12")
            if "MED-01" not in doc.split("Annexe B")[-1]:
                doc = doc.replace("ICO-01 · LIN-01…02", "ICO-01 · LIN-01…02 · MED-01")

    # Remove duplicate fin line if double
    doc = doc.replace(
        "*Fin du référentiel permanent. Actualisation uniquement après décision utilisateur "
        "explicite couvrant le périmètre modifié.*\n",
        "",
    )

    # How to use — add C1 bullets
    if "Modalités d’actualisation" in doc and "selon les modalités C1" not in doc:
        doc = doc.replace(
            "2. Après validation utilisateur : actualiser l’entrée ciblée et la section 21 si retrait/remplacement.\n",
            "2. Après validation utilisateur : actualiser l’entrée ciblée et la section 21 si retrait/remplacement "
            "(procédure détaillée : **Modalités d’actualisation**).\n",
        )

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(doc, encoding="utf-8")
    n_entries = len(re.findall(r"^### [A-Z]{2,3}-\d+", doc, flags=re.M))
    print(f"Wrote {OUT}")
    print(f"lines={doc.count(chr(10))+1} chars={len(doc)} entries={n_entries}")


if __name__ == "__main__":
    main()
