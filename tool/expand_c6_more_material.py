#!/usr/bin/env python3
"""V4-09-c6f — complément matériel (Lucide libres + fetch + Tabler restants)."""

from __future__ import annotations

import hashlib
import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUCIDE = ROOT / "assets" / "icons" / "lucide"
TABLER = ROOT / "assets" / "icons" / "tabler"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
DICT_GEN = ROOT / "tool" / "gen_icon_dictionary.py"
CDN = "https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{}.svg"

# Stems déjà sur disque, encore libres, clairement matériels.
DISK_EXTRA = {
    "album": ("album", "disque album"),
    "atom": ("atome", "atom"),
    "beaker": ("becher", "beaker", "verre doseur"),
    "bell-ring": ("sonnette", "cloche sonnante", "bell ring"),
    "biceps-flexed": ("biceps", "muscle", "biceps flexed"),
    "blocks": ("blocs", "cubes", "blocks"),
    "bolt": ("boulon", "bolt"),
    "brain": ("cerveau", "brain"),
    "brick-wall": ("mur brique", "brick wall"),
    "calendar": ("calendrier", "calendar"),
    "cannabis": ("cannabis",),
    "captions": ("sous titres", "captions"),
    "chef-hat": ("toque", "chef hat"),
    "cherry": ("cerise", "cherry"),
    "circuit-board": ("circuit imprime", "circuit board"),
    "clipboard-list": ("presse papiers liste", "clipboard list"),
    "cloudy": ("nuageux", "cloudy"),
    "cone": ("cone", "cone signalisation"),
    "dam": ("barrage", "dam"),
    "disc-3": ("disque 3", "cd 3"),
    "dock": ("dock", "barre dock"),
    "drafting-compass": ("compas dessin", "drafting compass"),
    "ethernet-port": ("port ethernet", "ethernet"),
    "factory": ("usine", "factory"),
    "file-archive": ("archive zip", "file archive"),
    "file-audio": ("fichier audio", "audio file"),
    "file-image": ("fichier image", "image file"),
    "file-music": ("fichier musique", "music file"),
    "file-video": ("fichier video", "video file"),
    "headset": ("casque micro", "headset"),
    "heart": ("coeur", "heart"),
    "leafy-green": ("salade verte", "leafy green"),
    "paintbrush-vertical": ("pinceau vertical", "paintbrush"),
    "radio-receiver": ("recepteur radio", "radio receiver"),
    "radio-tower": ("antenne radio", "radio tower"),
    "scan-barcode": ("scan code barres", "barcode scan"),
    "signpost": ("poteau indicateur", "signpost"),
    "signpost-big": ("grand panneau", "big signpost"),
    "siren": ("sirene", "siren"),
    "volleyball": ("volleyball", "volley"),
    "headset": ("casque micro", "headset"),
}

# À télécharger si absents (Lucide ISC).
FETCH_EXTRA = {
    "anvil": ("enclume", "anvil"),
    "axe": ("hache", "axe"),
    "backpack": ("sac a dos", "backpack"),
    "bathtub": ("baignoire", "bathtub"),
    "bed-double": ("lit double", "double bed"),
    "book-open": ("livre ouvert", "open book"),
    "bookshelf": ("etagere livres", "bookshelf"),
    "cigarette": ("cigarette",),
    "closed-caption": ("sous titres", "closed caption"),
    "container": ("conteneur", "container"),
    "dishwasher": ("lave vaisselle", "dishwasher"),
    "drawer": ("tiroir", "drawer"),
    "frying-pan": ("poele", "frying pan"),
    "gavel": ("marteau juge", "gavel"),
    "handbag": ("sac a main", "handbag"),
    "hard-hat": ("casque chantier", "hard hat"),
    "hoodie": ("hoodie", "sweat a capuche"),
    "iron": ("fer a repasser", "iron"),
    "ladder": ("echelle", "ladder"),
    "luggage": ("bagage", "valise", "luggage"),
    "magnet": ("aimant", "magnet"),
    "motorcycle": ("moto", "motorcycle"),
    "oven": ("four", "oven"),
    "pants": ("pantalon", "pants"),
    "pillow": ("oreiller", "pillow"),
    "pliers": ("pince", "pliers"),
    "popcorn": ("popcorn", "pop corn"),
    "screwdriver": ("tournevis", "screwdriver"),
    "sink": ("evier", "sink"),
    "spray-can": ("bombe aerosol", "spray can"),
    "stapler": ("agrafeuse", "stapler"),
    "stethoscope": ("stethoscope",),
    "suitcase": ("valise", "suitcase"),
    "sunglasses": ("lunettes soleil", "sunglasses"),
    "toaster": ("grille pain", "toaster"),
    "toothbrush": ("brosse a dents", "toothbrush"),
    "tractor": ("tracteur", "tractor"),
    "tree-deciduous": ("arbre feuillu", "deciduous tree"),
    "tree-palm": ("palmier", "palm tree"),
    "tree-pine": ("sapin", "pine"),
    "waves-ladder": ("echelle piscine", "pool ladder"),
}

# Tabler restants sur disque.
TABLER_EXTRA = {
    "bottle": ("bouteille", "bottle"),
    "bowl": ("bol", "bowl"),
    "outlet": ("prise murale", "outlet", "prise electrique"),
}


def fetch(stem: str) -> bytes | None:
    try:
        with urllib.request.urlopen(CDN.format(stem), timeout=20) as r:
            b = r.read()
            return b if len(b) > 40 else None
    except Exception:
        return None


def esc(s: str) -> str:
    return s.replace("\\", "\\\\").replace('"', '\\"')


def main() -> None:
    ov = OVERRIDES.read_text(encoding="utf-8")
    used_lu = set(re.findall(r"_lu\('([^']+)\.svg'\)", ov))
    used_ta = set(re.findall(r"_ta\('([^']+)\.svg'\)", ov))
    existing = set(re.findall(r"'([a-z0-9_]+)'\s*:", CATALOG.read_text(encoding="utf-8")))

    new: list[tuple[str, str, str, tuple[str, ...]]] = []  # key, fam, file, labels

    # Disk lucide extras
    for stem, labels in DISK_EXTRA.items():
        if stem in used_lu:
            continue
        if not (LUCIDE / f"{stem}.svg").exists():
            continue
        key = "lu_" + stem.replace("-", "_")
        if key in existing:
            continue
        new.append((key, "lu", f"{stem}.svg", labels))
        existing.add(key)
        used_lu.add(stem)

    # Fetch lucide
    skip_brand = {"trello"}
    for stem, labels in FETCH_EXTRA.items():
        if stem in skip_brand or stem in used_lu:
            continue
        key = "lu_" + stem.replace("-", "_")
        if key in existing:
            continue
        dest = LUCIDE / f"{stem}.svg"
        if not dest.exists():
            data = fetch(stem)
            if not data:
                print("FETCH FAIL", stem)
                continue
            dest.write_bytes(data)
            print("fetched", stem)
        new.append((key, "lu", f"{stem}.svg", labels))
        existing.add(key)
        used_lu.add(stem)

    # Tabler
    for stem, labels in TABLER_EXTRA.items():
        if stem in used_ta:
            continue
        if not (TABLER / f"{stem}.svg").exists():
            continue
        key = "ta_" + stem.replace("-", "_")
        if key in existing:
            continue
        new.append((key, "ta", f"{stem}.svg", labels))
        existing.add(key)
        used_ta.add(stem)

    print("new keys", len(new))
    if not new:
        return

    cat = CATALOG.read_text(encoding="utf-8")
    insert = [f"    '{k}': Icons.category_outlined," for k, *_ in new]
    idx = cat.rfind("\n  };\n}")
    CATALOG.write_text(cat[:idx] + "\n" + "\n".join(insert) + cat[idx:], encoding="utf-8")

    ov2 = OVERRIDES.read_text(encoding="utf-8")
    add_ov = [f"    '{k}': _{fam}('{fname}')," for k, fam, fname, _ in new]
    OVERRIDES.write_text(
        ov2.replace("\n  };\n}", "\n" + "\n".join(add_ov) + "\n  };\n}"),
        encoding="utf-8",
    )

    gen = DICT_GEN.read_text(encoding="utf-8")
    marker = "V4-09-c6f more material"
    if marker not in gen:
        rows = [f"    # ——— {marker} ———"]
        for k, _fam, _f, labels in new:
            args = ", ".join(f'"{esc(x)}"' for x in labels)
            rows.append(f'    ("{k}", "I", 1, {args}),')
        gen = gen.replace("\n]\n\nOUT =", "\n" + "\n".join(rows) + "\n]\n\nOUT =")
        DICT_GEN.write_text(gen, encoding="utf-8")

    # stats
    ov3 = OVERRIDES.read_text(encoding="utf-8")
    hashes: set[str] = set()
    for fam, folder in (("lu", "lucide"), ("ph", "phosphor"), ("ta", "tabler"), ("orig", "original")):
        for f in re.findall(rf"_{fam}\('([^']+)'\)", ov3):
            p = ROOT / "assets" / "icons" / folder / f
            if p.exists():
                hashes.add(hashlib.sha256(p.read_bytes()).hexdigest())
    cat_keys = re.findall(r"'([a-z0-9_]+)'\s*:", CATALOG.read_text(encoding="utf-8"))
    over = set(re.findall(r"'([a-z0-9_]+)'\s*:\s*_", ov3))
    mat = [k for k in cat_keys if k not in over]
    distinct = len(hashes) + len(mat)
    print("catalog", len(cat_keys), "unique svg", len(hashes), "mat", len(mat), "DISTINCT", distinct)
    (ROOT / "tool" / "_c6f_stats.json").write_text(
        json.dumps(
            {
                "new_keys": len(new),
                "catalog": len(cat_keys),
                "unique_svg": len(hashes),
                "material_only": len(mat),
                "distinct": distinct,
            },
            indent=2,
        ),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
