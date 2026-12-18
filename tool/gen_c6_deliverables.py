#!/usr/bin/env python3
"""Génère planche HTML, relevé TSV et exemples comparatifs V4-09-c6."""

from __future__ import annotations

import hashlib
import re
from collections import Counter, defaultdict
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
OUT = qualification_path(ROOT / "docs" / "rapport-v4" / "_v4-09-c6")
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
DICT = ROOT / "lib" / "core" / "icons" / "inventory_icon_dictionary.dart"
GEN = ROOT / "tool" / "gen_icon_dictionary.py"

FOLDER = {"lu": "lucide", "ph": "phosphor", "ta": "tabler", "orig": "original"}

# Domaines pour classement des nouvelles clés lu_/ta_
DOMAIN = {
    "cuisine": (
        "coffee", "oven", "fridge", "microwave", "dishwasher", "toaster", "kettle",
        "utensil", "chef", "cook", "soup", "salad", "pizza", "sandwich", "wine",
        "beer", "milk", "egg", "beef", "fish", "grape", "banana", "carrot", "cherry",
        "wheat", "nut", "bean", "popcorn", "cake", "candy", "cookie", "croissant",
        "donut", "dessert", "ice_cream", "martini", "cup", "bowl", "bottle", "pot",
        "blender", "washing", "wash", "refriger", "food", "vegan", "amphora",
    ),
    "outillage": (
        "drill", "hammer", "wrench", "screwdriver", "pliers", "saw", "axe", "anvil",
        "shovel", "pickaxe", "bolt", "tool", "gavel", "ruler", "tape", "level",
        "construction", "hard_hat", "ladder", "spray",
    ),
    "electronique": (
        "laptop", "phone", "tablet", "monitor", "tv", "camera", "printer", "router",
        "server", "cpu", "battery", "plug", "cable", "usb", "hdmi", "wifi", "bluetooth",
        "charger", "keyboard", "mouse", "speaker", "headphone", "headset", "mic",
        "webcam", "radio", "satellite", "nfc", "memory", "hard_drive", "circuit",
        "microchip", "joystick", "gamepad", "projector", "scanner", "antenna",
    ),
    "mobilier": (
        "chair", "table", "bed", "sofa", "desk", "lamp", "shelf", "cabinet", "door",
        "window", "blind", "curtain", "wardrobe", "drawer", "rocking", "bath", "toilet",
        "shower", "sink", "mirror", "wallpaper",
    ),
    "vetements": (
        "shirt", "shoe", "boot", "hat", "glove", "coat", "jacket", "pants", "sock",
        "scarf", "apparel", "glasses", "watch", "wallet", "handbag", "luggage",
        "backpack", "suitcase",
    ),
    "sport_outdoor": (
        "bike", "tent", "camp", "hiking", "sleeping", "dumbbell", "trophy", "medal",
        "skateboard", "sailboat", "surf", "ski", "volleyball", "football", "basketball",
        "binoculars", "compass", "map", "mountain", "tree", "leaf", "flower", "plant",
        "yoga", "weight", "life_buoy",
    ),
    "transport": (
        "car", "bus", "train", "tram", "truck", "plane", "ship", "boat", "ferry",
        "helicopter", "ambulance", "taxi", "tractor", "forklift", "motorcycle",
    ),
    "sante_bebe": (
        "pill", "syringe", "stethoscope", "bandage", "baby", "crib", "bottle",
        "wheelchair", "accessibility", "microscope", "dna",
    ),
    "bureau_docs": (
        "book", "notebook", "pen", "pencil", "paperclip", "stamp", "receipt",
        "newspaper", "library", "folder", "archive", "clipboard", "calculator",
        "calendar", "mail", "inbox", "tag", "bookmark",
    ),
}


def domain_of(key: str) -> str:
    k = key.lower()
    for dom, tokens in DOMAIN.items():
        if any(t in k for t in tokens):
            return dom
    return "divers"


def inline_svg(path: Path) -> str:
    raw = path.read_text(encoding="utf-8")
    raw = re.sub(r'\sfill="(?!none)[^"]*"', ' fill="currentColor"', raw)
    raw = re.sub(r"\sstroke=\"#000\"", ' stroke="currentColor"', raw)
    raw = re.sub(r"\sstroke='#000'", " stroke='currentColor'", raw)
    if "currentColor" not in raw and "<svg" in raw:
        raw = raw.replace("<svg", '<svg stroke="currentColor"', 1)
    return raw


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)

    cat_keys = re.findall(r"'([a-z0-9_]+)'\s*:", CATALOG.read_text(encoding="utf-8"))
    ov_text = OVERRIDES.read_text(encoding="utf-8")
    overrides: dict[str, tuple[str, str]] = {}
    for m in re.finditer(r"'([a-z0-9_]+)'\s*:\s*_([a-z]+)\('([^']+)'\)", ov_text):
        overrides[m.group(1)] = (m.group(2), m.group(3))

    hashes: set[str] = set()
    mat = []
    for k in cat_keys:
        if k in overrides:
            fam, fname = overrides[k]
            p = ROOT / "assets" / "icons" / FOLDER[fam] / fname
            if p.exists():
                hashes.add(hashlib.sha256(p.read_bytes()).hexdigest())
        else:
            mat.append(k)
    distinct = len(hashes) + len(mat)

    # New-ish keys: lu_*, ta_* and known c6 expansions
    new_keys = [k for k in cat_keys if k.startswith(("lu_", "ta_")) or k in {
        "hiking_pack", "sleeping_bag", "charger", "coffee_maker", "yoga_mat", "wheelchair",
    }]
    by_dom: dict[str, list[str]] = defaultdict(list)
    for k in new_keys:
        by_dom[domain_of(k)].append(k)

    # Planche: sample representative glyphs (not all 1000+)
    sample_keys = []
    priority = [
        "drill", "fridge", "coffee_maker", "charger", "hiking_pack", "sleeping_bag",
        "yoga_mat", "wheelchair", "wash", "microwave", "oven", "dishwasher", "vacuum",
        "kettle", "toaster", "power_strip", "laptop", "smartphone", "headphones",
        "binoculars", "tent", "backpack", "hammer", "wrench", "printer", "router",
        "lamp", "sofa", "bed", "chair", "car", "bike", "guitar", "camera", "watch",
        "pill", "stethoscope", "baby", "dog", "cat", "plant", "flower", "book",
        "scissors", "pen", "wallet", "umbrella", "fire_extinguisher",
    ]
    for k in priority:
        if k in overrides:
            sample_keys.append(k)
    # add domain samples from lu_
    for dom in sorted(by_dom):
        for k in sorted(by_dom[dom])[:8]:
            if k in overrides and k not in sample_keys:
                sample_keys.append(k)
        if len(sample_keys) >= 160:
            break
    sample_keys = sample_keys[:160]

    cells = []
    for key in sample_keys:
        fam, fname = overrides[key]
        rel = ROOT / "assets" / "icons" / FOLDER[fam] / fname
        if not rel.exists():
            continue
        badge = {"lu": "L", "ph": "P", "ta": "T", "orig": "O"}[fam]
        cells.append(
            f'<figure class="cell" data-origin="{fam}">'
            f'<div class="glyph">{inline_svg(rel)}</div>'
            f"<figcaption>{key}<span>{badge}</span></figcaption></figure>"
        )

    html = f"""<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8"/>
<title>Inventory — planche V4-09-c6</title>
<style>
body{{font-family:Segoe UI,sans-serif;background:#f7f8f7;margin:0;color:#1a2e2c}}
header{{padding:16px 20px}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(118px,1fr));gap:10px;padding:0 20px 28px}}
.cell{{background:#fff;border:1px solid #e2e8e6;border-radius:10px;margin:0;padding:12px 6px;text-align:center}}
.glyph{{color:#1F4E4A;height:36px;display:grid;place-items:center}}
.glyph svg{{width:28px;height:28px}}
figcaption{{font-size:10px;margin-top:6px;word-break:break-word}}
figcaption span{{display:inline-block;margin-left:4px;opacity:.55;font-size:9px}}
.meta{{font-size:13px;color:#456}}
</style>
</head>
<body>
<header>
<h1>Inventory — planche V4-09-c6</h1>
<p class="meta">Échantillon de validation · {len(cells)} glyphes / catalogue {len(cat_keys)} clés ·
{len(hashes)} SVG uniques + {len(mat)} Material = <strong>{distinct} distincts</strong> · 28px · #1F4E4A
<br/>L=Lucide ISC · T=Tabler MIT · P=Phosphor MIT · O=original</p>
</header>
<section class="grid">
{''.join(cells)}
</section>
</body>
</html>
"""
    (OUT / "planche-expansion-massive.html").write_text(html, encoding="utf-8")

    # Relevé associations: all dict entries grouped
    dict_text = DICT.read_text(encoding="utf-8")
    entries = re.findall(
        r"iconKey:\s*'([^']+)',\s*term:\s*'([^']*)'",
        dict_text,
    )
    lines = ["icon_key\tterm\tdomain"]
    for key, term in sorted(entries, key=lambda x: (x[0], x[1])):
        lines.append(f"{key}\t{term}\t{domain_of(key)}")
    (OUT / "releve-associations-lexicales.tsv").write_text(
        "\n".join(lines) + "\n", encoding="utf-8"
    )

    # Domain counts for new keys
    dom_counts = {d: len(v) for d, v in sorted(by_dom.items())}
    (OUT / "repartition-domaines.txt").write_text(
        "Nouveaux / étendus (lu_/ta_ + repères c4-c6)\n"
        + "\n".join(f"{d}: {n}" for d, n in dom_counts.items())
        + f"\ntotal_listés: {sum(dom_counts.values())}\n"
        + f"catalog: {len(cat_keys)}\noverrides: {len(overrides)}\n"
        + f"unique_svg: {len(hashes)}\nmaterial_only: {len(mat)}\ndistinct: {distinct}\n"
        + f"dict_entries: {len(entries)}\n",
        encoding="utf-8",
    )

    # Exemples comparatifs (statique + indication)
    examples = """# Exemples comparatifs — résolution automatique (V4-09-c6)

Titres représentatifs ; résolution via `InventoryIconResolver` (tests + sondage).

| Titre | Attendu | Notes |
|---|---|---|
| Perceuse sans fil DeWalt | `drill` | spécificité outillage préservée |
| Cafetière | `coffee_maker` | vs café générique |
| Chargeur USB-C | `charger` | vs câble |
| Sac de randonnée 45 L | `hiking_pack` | mesure « 45 L » préservée (c2/c3) |
| Sac de couchage | `sleeping_bag` | glyphe original restauré |
| Tapis de yoga | `yoga_mat` | glyphe original dédié |
| Fauteuil roulant | `wheelchair` | Lucide accessibility |
| Frigo | `fridge` | Lucide refrigerator |
| Machine à laver | `wash` | Lucide washing-machine |
| Micro-ondes | `microwave` | |
| Bouilloire | `kettle` | |
| Grille-pain | `toaster` | |
| Multiprise | `power_strip` | |
| Telephone ou ordinateur | _(abstention)_ | coordination `ou` |
| The box | `box` | stopword EN « the » |
"""
    (OUT / "exemples-comparatifs.md").write_text(examples, encoding="utf-8")

    print("wrote", OUT)
    print("distinct", distinct, "dict", len(entries), "planche cells", len(cells))


if __name__ == "__main__":
    main()
