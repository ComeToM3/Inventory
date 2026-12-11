#!/usr/bin/env python3
"""V4-09-c6d — qualité d'abord : stems préférés (partage OK) + expansion 1:1 restante."""

from __future__ import annotations

import hashlib
import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUCIDE = ROOT / "assets" / "icons" / "lucide"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
DICT_GEN = ROOT / "tool" / "gen_icon_dictionary.py"
LIST = ROOT / "tool" / "_lucide_icon_list.txt"
CDN = "https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{}.svg"

SYNONYM = {
    "basement": "warehouse",
    "hanger": "shirt",
    "chandelier": "lightbulb",
    "candle": "flame",
    "bowl": "soup",
    "pot": "utensils",
    "roll": "sticky-note",
    "shakers": "coffee",
    "cube": "box",
    "blade": "scissors",
    "laser": "scan",
    "ladder": "stairs",
    "boards": "skateboard",
    "milestone": "flag",
    "rows-3": "table",
    "panel-top": "layout-dashboard",
    "layout-panel-top": "layout-dashboard",
    "separator-vertical": "columns-2",
    "lamp-floor": "lamp",
    "square-dashed": "square",
    "circle-dashed": "circle",
    "git-fork": "fork",
    "flip-vertical": "unfold-vertical",
    "move-vertical": "move",
    "person-standing": "person-standing",
    "life-buoy": "life-buoy",
    "bean": "coffee",
    "nut": "cherry",
    "drumstick": "beef",
    "cylinder": "box",
    "container": "package",
    "hexagon": "shapes",
    "gauge": "activity",
    "filter": "funnel",
    "network": "share-2",
    "pen-tool": "pen",
    "sticky-note": "sticky-note",
    "highlighter": "pen",
    "calculator": "calculator",
    "id-card": "id-card",
    "stamp": "stamp",
    "ribbon": "gift",
    "palette": "palette",
    "cloud-rain": "cloud-rain",
    "cloud": "cloud",
    "moon": "moon",
    "sun": "sun",
    "ear": "ear",
    "eye": "eye",
    "hand": "hand",
    "sparkles": "sparkles",
    "accessibility": "accessibility",
    "recycle": "recycle",
    "disc": "disc-3",
    "radio": "radio",
    "map": "map",
    "ticket": "ticket",
    "trophy": "trophy",
    "medal": "medal",
    "flag": "flag",
    "dice-5": "dice-5",
    "toy-brick": "toy-brick",
    "rabbit": "rabbit",
    "music": "music",
    "timer": "timer",
    "scan": "scan",
    "frame": "frame",
    "image": "image",
    "flower": "flower",
    "library": "library",
    "door-closed": "door-closed",
    "building-2": "building-2",
    "bed-double": "bed-double",
    "table-2": "table-2",
    "glass-water": "glass-water",
    "cup-soda": "cup-soda",
    "utensils-crossed": "utensils-crossed",
    "chef-hat": "chef-hat",
    "sandwich": "sandwich",
    "wheat": "wheat",
    "milk": "milk",
    "beef": "beef",
    "pill": "pill",
    "dumbbell": "dumbbell",
    "baby": "baby",
    "dog": "dog",
    "cat": "cat",
    "bird": "bird",
    "fish": "fish",
    "link": "link",
    "minus": "minus",
    "circle": "circle",
    "square": "square",
    "triangle": "triangle",
    "layers": "layers",
    "grid-3x3": "grid-3x3",
    "layout-grid": "layout-grid",
    "columns-2": "columns-2",
    "unfold-vertical": "unfold-vertical",
    "shapes": "shapes",
    "funnel": "funnel",
    "share-2": "share-2",
    "disc-3": "disc-3",
    "fork": "git-fork",
    "skateboard": "bike",  # fallback if no skateboard
}


def fetch(stem: str) -> bytes | None:
    try:
        with urllib.request.urlopen(CDN.format(stem), timeout=20) as r:
            b = r.read()
            return b if len(b) > 40 else None
    except Exception:
        return None


def resolve_stem(pref: str, names: set[str]) -> str | None:
    for cand in (pref, SYNONYM.get(pref, ""), SYNONYM.get(SYNONYM.get(pref, ""), "")):
        if cand and cand in names:
            return cand
    # partial
    for n in sorted(names):
        if pref and (pref in n or n in pref):
            return n
    return None


def main() -> None:
    names = set(n.strip() for n in LIST.read_text(encoding="utf-8").splitlines() if n.strip())
    expand = (ROOT / "tool" / "expand_c6_catalog.py").read_text(encoding="utf-8")
    preferred = dict(re.findall(r'add\("([a-z0-9_]+)",\s*"([a-z0-9-]+)"', expand))
    man = json.loads((ROOT / "tool" / "_c6_expansion_manifest.json").read_text())
    c6_keys = man["keys"]

    assignment: dict[str, str] = {}
    for key in c6_keys:
        pref = preferred.get(key, key.replace("_", "-"))
        stem = resolve_stem(pref, names)
        if not stem:
            print("UNRESOLVED", key, pref)
            continue
        dest = LUCIDE / f"{stem}.svg"
        if not dest.exists():
            data = fetch(stem)
            if not data:
                # synonym retry
                alt = SYNONYM.get(pref)
                if alt and alt in names:
                    stem = alt
                    dest = LUCIDE / f"{stem}.svg"
                    if not dest.exists():
                        data = fetch(stem)
                if not data:
                    print("FAIL", key, pref)
                    continue
                dest.write_bytes(data)
            else:
                dest.write_bytes(data)
        assignment[key] = f"{stem}.svg"

    print("c6 preferred assignments", len(assignment))

    # Patch overrides for c6 keys
    ov = OVERRIDES.read_text(encoding="utf-8")
    lines = []
    seen = set()
    c6_set = set(c6_keys)
    for line in ov.splitlines():
        m = re.match(r"\s*'([a-z0-9_]+)':\s*_lu\('([^']+)'\),?\s*$", line)
        if m and m.group(1) in assignment:
            k = m.group(1)
            lines.append(f"    '{k}': _lu('{assignment[k]}'),")
            seen.add(k)
        elif m and m.group(1) in c6_set:
            continue
        else:
            lines.append(line)
    text = "\n".join(lines)
    missing = [f"    '{k}': _lu('{f}')," for k, f in sorted(assignment.items()) if k not in seen]
    if missing:
        text = text.replace("\n  };\n}", "\n" + "\n".join(missing) + "\n  };\n}")
    OVERRIDES.write_text(text + ("\n" if not text.endswith("\n") else ""), encoding="utf-8")

    # Expand with unused lucide material stems as new 1:1 keys to raise distinct count
    used_stems = set()
    for m in re.finditer(r"_lu\('([^']+)'\)", text):
        used_stems.add(Path(m.group(1)).stem)

    KW = (
        "lamp", "chair", "table", "bed", "sofa", "bath", "shirt", "shoe", "bike",
        "car", "hammer", "wrench", "book", "phone", "camera", "bag", "box", "key",
        "plant", "flower", "apple", "fish", "egg", "coffee", "wine", "pill", "dog",
        "cat", "tent", "map", "watch", "battery", "plug", "guitar", "piano", "baby",
        "truck", "plane", "ship", "train", "fan", "snow", "flame", "droplet", "gift",
        "trophy", "medal", "ticket", "wallet", "printer", "router", "server", "cpu",
        "dumbbell", "bike", "anchor", "umbrella", "glasses", "gem", "scissors", "pen",
    )
    pool = [n for n in sorted(names) if n not in used_stems and any(k in n for k in KW)]
    # exclude abstract UI
    pool = [n for n in pool if not n.startswith(("arrow-", "chevron-", "align-", "text-"))]

    existing = set(re.findall(r"'([a-z0-9_]+)':\s*Icons\.", CATALOG.read_text(encoding="utf-8")))
    new_keys = []
    for stem in pool:
        key = "lu_" + stem.replace("-", "_")
        if key in existing:
            continue
        dest = LUCIDE / f"{stem}.svg"
        if not dest.exists():
            data = fetch(stem)
            if not data:
                continue
            dest.write_bytes(data)
        # FR/EN naive labels from stem
        label = stem.replace("-", " ")
        new_keys.append((key, stem, label))
        existing.add(key)
        if len(new_keys) >= 200:
            break

    print("extra 1:1 keys", len(new_keys))

    # catalog insert
    cat = CATALOG.read_text(encoding="utf-8")
    insert = [f"    '{k}': Icons.category_outlined," for k, _, _ in new_keys]
    if insert:
        idx = cat.rfind("\n  };\n}")
        cat = cat[:idx] + "\n" + "\n".join(insert) + cat[idx:]
        CATALOG.write_text(cat, encoding="utf-8")

    # overrides append
    ov2 = OVERRIDES.read_text(encoding="utf-8")
    add_ov = [f"    '{k}': _lu('{stem}.svg')," for k, stem, _ in new_keys]
    if add_ov:
        ov2 = ov2.replace("\n  };\n}", "\n" + "\n".join(add_ov) + "\n  };\n}")
        OVERRIDES.write_text(ov2, encoding="utf-8")

    # dictionary RAW append
    gen = DICT_GEN.read_text(encoding="utf-8")
    if "V4-09-c6d extra" not in gen:
        rows = ["    # ——— V4-09-c6d extra 1:1 Lucide ———"]
        for k, stem, label in new_keys:
            rows.append(
                f'    ("{k}", "I", 1, "{label}", "{stem.replace("-", "")}"),'
            )
        gen = gen.replace("\n]\n\nOUT =", "\n" + "\n".join(rows) + "\n]\n\nOUT =")
        DICT_GEN.write_text(gen, encoding="utf-8")

    # stats
    ov3 = OVERRIDES.read_text(encoding="utf-8")
    hashes = set()
    for fam, folder in (("lu", "lucide"), ("ph", "phosphor"), ("ta", "tabler"), ("orig", "original")):
        for f in re.findall(rf"_{fam}\('([^']+)'\)", ov3):
            p = ROOT / "assets" / "icons" / folder / f
            if p.exists():
                hashes.add(hashlib.sha1(p.read_bytes()).hexdigest())
    cat_keys = re.findall(r"'([a-z0-9_]+)':\s*Icons\.([A-Za-z0-9_]+)", CATALOG.read_text(encoding="utf-8"))
    over = set(re.findall(r"'([a-z0-9_]+)':\s*_", ov3))
    mat = {i for k, i in cat_keys if k not in over}
    print("catalog", len(cat_keys), "unique svg", len(hashes), "mat", len(mat), "DISTINCT", len(hashes) + len(mat))

    (ROOT / "tool" / "_c6d_stats.json").write_text(
        json.dumps(
            {
                "catalog": len(cat_keys),
                "unique_svg": len(hashes),
                "material_only": len(mat),
                "distinct": len(hashes) + len(mat),
                "extra_1to1": len(new_keys),
            },
            indent=2,
        ),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
