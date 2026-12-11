#!/usr/bin/env python3
"""V4-09-c6 — revue lexicale intégrale + corrections ciblées dans gen_icon_dictionary.py."""

from __future__ import annotations

import ast
import json
import re
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "tool" / "gen_icon_dictionary.py"
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
OUT = ROOT / "tool" / "_c6_lexical_audit.json"

# Remaps : si la clé cible existe, retirer le terme des clés sources et l'assurer sur la cible.
# Format: term_normalized -> preferred_key
PREFER = {
    "perceuse": "drill",
    "perceuse electrique": "drill",
    "perceuse électrique": "drill",
    "perceuse sans fil": "drill",
    "visseuse": "drill",
    "foret": "drill",
    "machine a cafe": "coffee_maker",
    "machine à café": "coffee_maker",
    "cafetiere": "coffee_maker",
    "cafetière": "coffee_maker",
    "chargeur": "charger",
    "chargeur usb": "charger",
    "chargeur usb-c": "charger",
    "chargeur usb c": "charger",
    "sac de randonnee": "hiking_pack",
    "sac de randonnée": "hiking_pack",
    "sac a dos de randonnee": "hiking_pack",
    "sac à dos de randonnée": "hiking_pack",
    "sac de couchage": "sleeping_bag",
    "sleeping bag": "sleeping_bag",
    "tapis de yoga": "yoga_mat",
    "yoga mat": "yoga_mat",
    "fauteuil roulant": "wheelchair",
    "wheelchair": "wheelchair",
    "lave linge": "wash",
    "lave-linge": "wash",
    "washing machine": "wash",
    "machine a laver": "wash",
    "machine à laver": "wash",
    "refrigerateur": "fridge",
    "réfrigérateur": "fridge",
    "frigo": "fridge",
    "fridge": "fridge",
    "micro ondes": "microwave",
    "micro-ondes": "microwave",
    "microwave": "microwave",
    "four": "oven",
    "oven": "oven",
    "lave vaisselle": "dishwasher",
    "lave-vaisselle": "dishwasher",
    "dishwasher": "dishwasher",
    "aspirateur": "vacuum",
    "vacuum": "vacuum",
    "bouilloire": "kettle",
    "kettle": "kettle",
    "grille pain": "toaster",
    "grille-pain": "toaster",
    "toaster": "toaster",
    "multiprise": "power_strip",
    "power strip": "power_strip",
}


def load_raw_via_exec() -> list[tuple]:
    text = GEN.read_text(encoding="utf-8")
    # Extract RAW = [ ... ] coarsely
    m = re.search(r"^RAW: list\[tuple\] = \[", text, re.M)
    if not m:
        raise SystemExit("RAW not found")
    start = m.end() - 1
    # find matching bracket
    i = start
    depth = 0
    while i < len(text):
        c = text[i]
        if c == "[":
            depth += 1
        elif c == "]":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
        i += 1
    else:
        raise SystemExit("RAW unclosed")
    raw = ast.literal_eval(text[start:end])
    return raw, start, end, text


def main() -> None:
    cat_keys = set(re.findall(r"'([a-z0-9_]+)'\s*:", CATALOG.read_text(encoding="utf-8")))
    ov_keys = set(re.findall(r"'([a-z0-9_]+)'\s*:\s*_", OVERRIDES.read_text(encoding="utf-8")))

    raw, start, end, text = load_raw_via_exec()

    # term -> list of (key, prio)
    by_term: dict[str, list[tuple[str, int]]] = defaultdict(list)
    examined = 0
    for row in raw:
        key = row[0]
        boost = row[2] if len(row) > 2 else 0
        terms = row[3:]
        for t in terms:
            examined += 1
            by_term[t.casefold()].append((key, boost))

    collisions = {
        t: entries
        for t, entries in by_term.items()
        if len({k for k, _ in entries}) > 1
    }

    # Apply PREFER remaps into RAW structure
    corrected = 0
    added = 0
    preserved = 0

    # index rows by key
    rows_by_key: dict[str, list[int]] = defaultdict(list)
    for i, row in enumerate(raw):
        rows_by_key[row[0]].append(i)

    new_raw = [list(row) for row in raw]

    def ensure_term(key: str, term: str, ptype: str = "I", boost: int = 2) -> None:
        nonlocal added
        if key not in cat_keys:
            return
        # find a row for key
        idxs = rows_by_key.get(key)
        if not idxs:
            new_raw.append([key, ptype, boost, term])
            rows_by_key[key].append(len(new_raw) - 1)
            added += 1
            return
        i = idxs[0]
        existing = {str(x).casefold() for x in new_raw[i][3:]}
        if term.casefold() not in existing:
            new_raw[i].append(term)
            added += 1

    def remove_term_from_other_keys(term: str, keep: str) -> None:
        nonlocal corrected
        tl = term.casefold()
        for i, row in enumerate(new_raw):
            if row[0] == keep:
                continue
            before = len(row)
            row[:] = row[:3] + [t for t in row[3:] if str(t).casefold() != tl]
            if len(row) < before:
                corrected += 1

    for term, pref in PREFER.items():
        if pref not in cat_keys:
            # try alternate
            continue
        remove_term_from_other_keys(term, pref)
        ensure_term(pref, term)

    # Ensure every catalog key with override has at least one lexical hook if missing
    keys_with_terms = {row[0] for row in new_raw}
    orphan_keys = sorted((cat_keys & ov_keys) - keys_with_terms)
    for key in orphan_keys:
        label = key.replace("lu_", "").replace("ta_", "").replace("ph_", "").replace("_", " ")
        new_raw.append([key, "I", 1, label])
        added += 1

    preserved = examined - corrected  # approximate associations kept

    # Rebuild GEN RAW section carefully: keep comments by regenerating only if changed
    # Prefer surgical: write companion remap block instead of rewriting whole RAW
    marker = "# ——— V4-09-c6 lexical realign ———"
    if marker not in text:
        # Append ensure rows for remaps + orphans as extra tuples before ]
        extra_rows = []
        for term, pref in sorted(PREFER.items()):
            if pref in cat_keys:
                extra_rows.append(f'    ("{pref}", "I", 3, "{term}"),')
        for key in orphan_keys:
            label = key.replace("lu_", "").replace("ta_", "").replace("ph_", "").replace("_", " ")
            extra_rows.append(f'    ("{key}", "I", 1, "{label}"),')
        block = "\n    " + marker + "\n" + "\n".join(extra_rows) + "\n"
        text2 = text.replace("\n]\n\nOUT =", block + "]\n\nOUT =")
        GEN.write_text(text2, encoding="utf-8")
    else:
        text2 = text

    # Re-parse for final stats
    raw2, _, _, _ = load_raw_via_exec()
    by_term2: dict[str, set[str]] = defaultdict(set)
    assoc = 0
    for row in raw2:
        for t in row[3:]:
            assoc += 1
            by_term2[str(t).casefold()].add(row[0])
    collisions2 = {t: sorted(ks) for t, ks in by_term2.items() if len(ks) > 1}

    # Keys covered
    keys_covered = {row[0] for row in raw2}
    coverage = len(keys_covered & cat_keys)

    stats = {
        "catalog_keys": len(cat_keys),
        "override_keys": len(ov_keys),
        "dictionary_rows": len(raw2),
        "associations_examined": assoc,
        "associations_corrected": corrected,
        "associations_added": added,
        "associations_preserved_approx": max(0, assoc - corrected - added),
        "keys_with_lexicon": coverage,
        "orphan_keys_filled": len(orphan_keys),
        "collisions_remaining": len(collisions2),
        "collision_sample": dict(list(sorted(collisions2.items()))[:25]),
        "prefer_targets_missing": [k for k in sorted(set(PREFER.values())) if k not in cat_keys],
    }
    OUT.write_text(json.dumps(stats, indent=2, ensure_ascii=False), encoding="utf-8")
    print(json.dumps(stats, indent=2, ensure_ascii=False)[:2000])
    print("...")
    print("orphan filled", len(orphan_keys), "collisions", len(collisions2))


if __name__ == "__main__":
    main()
