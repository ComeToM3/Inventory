#!/usr/bin/env python3
"""Retire des associations concurrentes injustifiées (terme exact → clé la plus spécifique)."""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
GEN = ROOT / "tool" / "gen_icon_dictionary.py"

# term -> keep_key (retirer ce terme des autres lignes RAW)
KEEP = {
    "autobus": "directions_bus",
    "bus": "directions_bus",
    "perceuse": "drill",
    "cafetiere": "coffee_maker",
    "cafetière": "coffee_maker",
    "machine a cafe": "coffee_maker",
    "machine à café": "coffee_maker",
    "chargeur": "charger",
    "sac de couchage": "sleeping_bag",
    "tapis de yoga": "yoga_mat",
    "fauteuil roulant": "wheelchair",
    "frigo": "fridge",
    "refrigerateur": "fridge",
    "réfrigérateur": "fridge",
    "lave linge": "wash",
    "lave-linge": "wash",
    "machine a laver": "wash",
    "machine à laver": "wash",
    "micro-ondes": "microwave",
    "micro ondes": "microwave",
    "bouilloire": "kettle",
    "grille-pain": "toaster",
    "grille pain": "toaster",
    "multiprise": "power_strip",
    "aspirateur": "vacuum",
    "sac de randonnee": "hiking_pack",
    "sac de randonnée": "hiking_pack",
    "jumelles": "binoculars",
    "lampe torche": "flashlight",
    "extincteur": "fire_extinguisher",
    "casque audio": "headphones",
    "ordinateur portable": "laptop",
    "smartphone": "smartphone",
    "tablette": "tablet",
    "imprimante": "print",
    "refrigerateur": "fridge",
}


def main() -> None:
    text = GEN.read_text(encoding="utf-8")
    removed = 0

    # Operate line by line on RAW tuple lines
    lines = text.splitlines(keepends=True)
    out = []
    in_raw = False
    for line in lines:
        if line.startswith("RAW:"):
            in_raw = True
            out.append(line)
            continue
        if in_raw and line.startswith("]"):
            in_raw = False
            out.append(line)
            continue
        if not in_raw:
            out.append(line)
            continue

        m = re.match(
            r'^(\s*\("([a-z0-9_]+)",\s*[^,]+,\s*\d+,)(.*?)(\),?\s*)$',
            line,
        )
        if not m:
            out.append(line)
            continue
        key = m.group(2)
        prefix, terms_blob, suffix = m.group(1), m.group(3), m.group(4)
        # parse quoted terms
        terms = re.findall(r'"([^"]*)"', terms_blob)
        new_terms = []
        changed = False
        for t in terms:
            keep = KEEP.get(t) or KEEP.get(t.casefold())
            if keep and keep != key:
                removed += 1
                changed = True
                continue
            new_terms.append(t)
        if not changed:
            out.append(line)
            continue
        if not new_terms:
            # drop empty row
            continue
        rebuilt = prefix + " " + ", ".join(f'"{t}"' for t in new_terms) + suffix
        if not rebuilt.endswith("\n"):
            # preserve newline from original
            if line.endswith("\n"):
                rebuilt += "\n"
        out.append(rebuilt)

    GEN.write_text("".join(out), encoding="utf-8")
    print("terms removed from non-preferred keys", removed)


if __name__ == "__main__":
    main()
