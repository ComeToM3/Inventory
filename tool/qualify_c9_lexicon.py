#!/usr/bin/env python3
"""V4-09-c9 — qualification sémantique des enrichissements lexicaux c8.

- Retire les redondances d'accents / tirets / apostrophes déjà couvertes par
  TitleLinguistics.normalize.
- Corrige ou retire les associations sémantiquement incorrectes identifiées.
- Retire les appellations commerciales « nues » (marque seule → concept),
  en conservant les composés qui incluent le type d'objet.
"""

from __future__ import annotations

import json
import re
import subprocess
import unicodedata
from collections import defaultdict
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "tool" / "gen_icon_dictionary.py"
DICT = ROOT / "lib" / "core" / "icons" / "inventory_icon_dictionary.dart"
REL_C8 = ROOT / "docs" / "rapport-v4" / "_v4-09-c8" / "releve-nouvelles-associations.tsv"
OUT = qualification_path(ROOT / "docs" / "rapport-v4" / "_v4-09-c9")

# (key, term) à retirer — incorrect / trompeur / trop large / marque nue
SEMANTIC_REMOVE: set[tuple[str, str]] = {
    # trop larges / hors concept
    # roman/essai/ouvrage/tome/volume : rétablis en c10 (pertinence conceptuelle)
    ("lu_award", "prix"),
    ("lu_award", "lauriers"),
    ("lu_award", "distinction"),
    # objets distincts
    ("instrument_violin", "alto"),
    ("lu_bot", "automate"),
    ("lu_bell_ring", "sonnerie"),
    # mauvaise clé (soupe alimentaire ≠ soup kitchen)
    ("soup_kitchen", "soupe en conserve"),
    ("soup_kitchen", "potage"),
    ("soup_kitchen", "bouillon"),
    ("soup_kitchen", "soupe minute"),
    # sécheuse ≠ lave-linge (glyphe wash = washing-machine)
    ("wash", "secheuse"),
    ("wash", "sécheuse"),
    ("wash", "laveuse secheuse"),
    ("wash", "laveuse-sécheuse"),
    ("wash", "combiné laveuse"),
    # marques nues (sans type d'objet dans le terme)
    ("drill", "dewalt"),
    ("drill", "makita"),
    ("drill", "milwaukee"),
    ("vacuum", "dyson"),
    ("vacuum", "roomba"),
    ("vacuum", "hoover"),
    ("smartphone", "galaxy"),
    ("smartphone", "pixel"),
    ("watch", "fitbit"),
    ("boots_winter", "sorel"),
    ("flashlight", "maglite"),
    ("pen", "bic"),
    # homepod / echo dot : rétablis en c10 (famille enceinte intelligente)
    ("lu_sandwich", "subway"),
}

# Marques / composés commerciaux à conserver (contiennent le type d'objet)
COMMERCIAL_KEEP_NOTE = [
    "chargeur magsafe",
    "manette xbox",
    "manette playstation",
    "manette switch",
    "sac Osprey",
    "sac Deuter",
    "airpods max",
]


def fold(s: str) -> str:
    """Approxime TitleLinguistics.normalize (sans élision l'/d')."""
    s = s.strip().casefold()
    s = "".join(
        c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn"
    )
    s = s.replace("œ", "oe").replace("æ", "ae")
    s = re.sub(r"[’'`´]", " ", s)
    s = re.sub(r"[^a-z0-9\s\-]+", " ", s)
    s = re.sub(r"[\-]+", " ", s)
    s = re.sub(r"\s+", " ", s).trim() if False else re.sub(r"\s+", " ", s).strip()
    return s


def prefer_form(a: str, b: str) -> str:
    """Préfère la forme avec accents / tirets naturels."""
    def score(t: str) -> tuple:
        has_accent = any(
            unicodedata.category(c) == "Mn"
            for c in unicodedata.normalize("NFD", t)
        ) or any(c in t for c in "àâäéèêëïîôùûüçœæÀÂÄÉÈÊËÏÎÔÙÛÜÇ")
        has_hyphen = "-" in t or "’" in t or "'" in t
        return (1 if has_accent else 0, 1 if has_hyphen else 0, len(t))

    return a if score(a) >= score(b) else b


def load_c8_terms() -> set[tuple[str, str]]:
    out: set[tuple[str, str]] = set()
    for line in REL_C8.read_text(encoding="utf-8").splitlines()[1:]:
        if not line.strip():
            continue
        key, term, *_ = line.split("\t")
        out.add((key, term))
    return out


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    c8 = load_c8_terms()
    before_n = len(re.findall(r"InventoryIconEntry\(", DICT.read_text(encoding="utf-8")))
    before_entries = re.findall(
        r"iconKey: '([^']+)', term: '([^']*)'",
        DICT.read_text(encoding="utf-8"),
    )
    before_folds = {fold(t) for _, t in before_entries}

    # Collect all current RAW terms per key from generated dict (source of truth for presence)
    # Operate on gen_icon_dictionary.py lines
    text = GEN.read_text(encoding="utf-8")
    lines = text.splitlines(keepends=True)

    # First pass: gather terms per key from RAW tuple lines
    key_terms: dict[str, list[str]] = defaultdict(list)
    line_keys: list[str | None] = []
    for line in lines:
        m = re.match(
            r'^\s*\("([a-z0-9_]+)",\s*(?:"[LCI]"|None),\s*\d+,(.*?)\)\s*,?\s*$',
            line.rstrip("\n"),
        )
        if not m:
            line_keys.append(None)
            continue
        key = m.group(1)
        terms = re.findall(r'"([^"]*)"', m.group(2))
        key_terms[key].extend(terms)
        line_keys.append(key)

    # Decide removals
    remove: set[tuple[str, str]] = set(SEMANTIC_REMOVE)
    reasons: dict[tuple[str, str], str] = {
        k: "semantic_incorrect_or_too_broad_or_bare_brand" for k in SEMANTIC_REMOVE
    }

    # Fold redundancies: among all terms per key, keep one per fold;
    # if a redundant form is a c8 addition (or any when both fold-equal), drop extras.
    for key, terms in key_terms.items():
        by_fold: dict[str, list[str]] = defaultdict(list)
        for t in terms:
            by_fold[fold(t)].append(t)
        for f, group in by_fold.items():
            uniq = list(dict.fromkeys(group))  # preserve order, dedupe exact
            if len(uniq) <= 1:
                continue
            keep = uniq[0]
            for cand in uniq[1:]:
                keep = prefer_form(keep, cand)
            for t in uniq:
                if t == keep:
                    continue
                # Only remove if this term appears in c8 releve OR both are fold-dups
                # (qualification targets c8; also clean fold dups that c8 introduced)
                if (key, t) in c8 or (key, keep) in c8 or True:
                    # Always safe to remove fold duplicate — recognition preserved
                    remove.add((key, t))
                    reasons[(key, t)] = f"linguistic_redundancy_fold={f!r}_keep={keep!r}"

    # Apply removals line by line
    removed_count = 0
    removed_rows: list[tuple[str, str, str]] = []
    out_lines: list[str] = []
    in_raw = False
    for line in lines:
        if line.startswith("RAW:"):
            in_raw = True
            out_lines.append(line)
            continue
        if in_raw and line.startswith("]"):
            in_raw = False
            out_lines.append(line)
            continue
        if not in_raw:
            out_lines.append(line)
            continue
        m = re.match(
            r'^(\s*\("([a-z0-9_]+)",\s*(?:"[LCI]"|None),\s*\d+,)(.*?)(\),?\s*)$',
            line.rstrip("\n"),
        )
        if not m:
            out_lines.append(line)
            continue
        key = m.group(2)
        terms = re.findall(r'"([^"]*)"', m.group(3))
        kept = []
        for t in terms:
            if (key, t) in remove:
                removed_count += 1
                removed_rows.append((key, t, reasons.get((key, t), "removed")))
                continue
            kept.append(t)
        if not kept:
            continue  # drop empty row
        rebuilt = (
            m.group(1)
            + " "
            + ", ".join(f'"{t}"' for t in kept)
            + m.group(4)
        )
        if line.endswith("\n"):
            rebuilt += "\n"
        out_lines.append(rebuilt)

    GEN.write_text("".join(out_lines), encoding="utf-8")
    subprocess.check_call(["python", str(GEN)], cwd=str(ROOT))

    after_text = DICT.read_text(encoding="utf-8")
    after_n = len(re.findall(r"InventoryIconEntry\(", after_text))
    after_entries = re.findall(r"iconKey: '([^']+)', term: '([^']*)'", after_text)
    after_folds = {fold(t) for _, t in after_entries}

    # c8 effective: c8 terms still present
    c8_still = [(k, t) for k, t in c8 if any(ek == k and et == t for ek, et in after_entries)]
    c8_removed = [(k, t) for k, t in sorted(c8) if (k, t) not in {(a, b) for a, b in c8_still}]
    c8_folds_before = {fold(t) for _, t in c8}
    c8_folds_after = {fold(t) for _, t in c8_still}

    # Relevé corrections
    rel = ["action\ticon_key\tterm\treason"]
    seen = set()
    for key, term, reason in sorted(removed_rows, key=lambda x: (x[2], x[0], x[1])):
        sig = (key, term)
        if sig in seen:
            continue
        seen.add(sig)
        action = "removed_semantic" if "semantic" in reason else "removed_redundancy"
        if "brand" in reason or (key, term) in SEMANTIC_REMOVE and reason.startswith("semantic"):
            if term.casefold() in {
                "dewalt",
                "makita",
                "milwaukee",
                "dyson",
                "roomba",
                "hoover",
                "galaxy",
                "pixel",
                "fitbit",
                "sorel",
                "maglite",
                "bic",
                "homepod",
                "echo dot",
                "subway",
            }:
                action = "removed_bare_brand"
            elif (key, term) in {
                ("menu_book", "essai"),
                ("menu_book", "roman"),
                ("lu_award", "prix"),
                ("lu_award", "lauriers"),
                ("lu_award", "distinction"),
                ("book", "ouvrage"),
                ("book", "tome"),
                ("book", "volume"),
                ("instrument_violin", "alto"),
                ("lu_bot", "automate"),
                ("lu_bell_ring", "sonnerie"),
                ("soup_kitchen", "soupe en conserve"),
                ("soup_kitchen", "potage"),
                ("soup_kitchen", "bouillon"),
                ("soup_kitchen", "soupe minute"),
                ("wash", "secheuse"),
                ("wash", "sécheuse"),
                ("wash", "laveuse secheuse"),
                ("wash", "laveuse-sécheuse"),
                ("wash", "combiné laveuse"),
            }:
                action = "removed_semantic"
            else:
                action = "removed_semantic"
        if reason.startswith("linguistic"):
            action = "removed_redundancy"
        rel.append(f"{action}\t{key}\t{term}\t{reason}")

    (OUT / "releve-corrections.tsv").write_text("\n".join(rel) + "\n", encoding="utf-8")

    # commercial kept
    kept_commercial = []
    for k, t in after_entries:
        tl = t.casefold()
        if any(x in tl for x in ("magsafe", "xbox", "playstation", "osprey", "deuter", "airpods")):
            kept_commercial.append((k, t))

    stats = {
        "before_dict_entries": before_n,
        "after_dict_entries": after_n,
        "delta_entries": after_n - before_n,
        "before_distinct_normalized_forms": len(before_folds),
        "after_distinct_normalized_forms": len(after_folds),
        "delta_normalized_forms": len(after_folds) - len(before_folds),
        "c8_releve_raw": len(c8),
        "c8_terms_still_present": len(c8_still),
        "c8_terms_removed": len(c8_removed),
        "c8_distinct_folds_before": len(c8_folds_before),
        "c8_distinct_folds_after": len(c8_folds_after),
        "corrections_listed": len(rel) - 1,
        "semantic_remove_targets": len(SEMANTIC_REMOVE),
        "commercial_compounds_kept": kept_commercial,
        "commercial_keep_policy": COMMERCIAL_KEEP_NOTE,
        "c8_removed_sample": c8_removed[:40],
    }
    (OUT / "qualification-stats.json").write_text(
        json.dumps(stats, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    print(json.dumps({k: v for k, v in stats.items() if k != "commercial_compounds_kept"}, indent=2, ensure_ascii=False))
    print("commercial kept", kept_commercial)


if __name__ == "__main__":
    main()
