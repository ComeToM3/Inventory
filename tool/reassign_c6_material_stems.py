#!/usr/bin/env python3
"""V4-09-c6c — réassigner des stems Lucide matériellement pertinents (pas file-*)."""

from __future__ import annotations

import hashlib
import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUCIDE = ROOT / "assets" / "icons" / "lucide"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
LIST = ROOT / "tool" / "_lucide_icon_list.txt"
CDN = "https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{}.svg"

KW = (
    "lamp", "chair", "table", "bed", "sofa", "bath", "shower", "toilet", "sink",
    "fridge", "refrigerator", "oven", "microwave", "washer", "washing", "iron",
    "shirt", "shoe", "footprints", "bike", "car", "bus", "truck", "plane", "train",
    "ship", "anchor", "hammer", "drill", "wrench", "screwdriver", "axe", "saw",
    "paint", "brush", "roller", "ladder", "fence", "door", "key", "lock", "safe",
    "book", "newspaper", "mail", "pen", "pencil", "scissors", "paperclip", "clipboard",
    "phone", "smartphone", "tablet", "laptop", "monitor", "tv", "camera", "video",
    "mic", "speaker", "headphones", "radio", "watch", "battery", "plug", "cable",
    "usb", "wifi", "bluetooth", "router", "server", "hard-drive", "cpu", "memory",
    "bag", "backpack", "briefcase", "package", "box", "archive", "trash", "recycle",
    "plant", "flower", "leaf", "tree", "sprout", "apple", "carrot", "cherry", "grape",
    "banana", "beef", "fish", "egg", "milk", "coffee", "cup", "wine", "beer", "pizza",
    "cake", "cookie", "soup", "utensils", "chef", "pot", "flame", "snowflake", "droplet",
    "pill", "syringe", "heart", "activity", "dumbbell", "bike", "tent", "compass",
    "map", "binoculars", "flashlight", "lantern", "candle", "umbrella", "glasses",
    "gem", "gift", "ticket", "toy", "puzzle", "dice", "music", "guitar", "piano",
    "baby", "dog", "cat", "bird", "rabbit", "paw", "bone", "house", "building",
    "warehouse", "store", "school", "hospital", "factory", "garage", "fan", "heater",
    "thermometer", "scale", "ruler", "timer", "clock", "alarm", "bell", "shovel",
    "pickaxe", "anvil", "cog", "nut", "bolt", "disc", "cylinder", "container",
    "shopping", "cart", "wallet", "credit-card", "banknote", "piggy", "stamp",
    "id-card", "passport", "trophy", "medal", "flag", "ribbon", "party", "balloon",
    "sun", "cloud", "moon", "wind", "waves", "life-buoy", "accessibility",
    "stroller", "crib", "needle", "thread", "shirt", "hanger", "sock",
    "microwave", "blender", "sandwich", "wheat", "bean", "nut", "droplets",
    "spray", "sparkles", "shield", "hard-hat", "hand", "ear", "eye", "scan",
    "gauge", "laser", "network", "cast", "projector", "printer", "scanner",
    "keyboard", "mouse", "webcam", "joystick", "gamepad", "headset",
    "amp", "drum", "violin", "trumpet", "headphones", "volcano", "mountain",
    "palmtree", "cactus", "shrub", "trees", "hop", "shell", "snail",
    "tractor", "trailer", "forklift", "ambulance", "siren",
    "microwave", "heater", "air-vent", "pipe", "valve", "faucet",
    "brick", "concrete", "wood", "fence", "gate", "mailbox",
    "toolbox", "utility-pole", "satellite", "antenna", "radar",
    "orbit", "rocket", "telescope", "microscope", "test-tube", "flask",
    "dna", "virus", "bacteria", "pill-bottle", "bandage", "stethoscope",
    "wheelchair", "cane", "crutches", "hospital", "ambulance",
    "fire-extinguisher", "smoke", "alarm-smoke", "siren",
    "socket", "outlet", "lightbulb", "lamp-desk", "lamp-floor", "lamp-wall",
    "chandelier", "spotlight", "flashlight", "torch",
    "sofa", "armchair", "rocking-chair", "bench", "stool",
    "bed-double", "bed-single", "bed", "pillow", "blanket",
    "wardrobe", "dresser", "drawer", "cabinet", "shelf",
    "mirror", "frame", "image", "palette", "canvas",
    "vase", "bowl", "plate", "mug", "glass-water", "bottle", "jar",
    "knife", "fork", "spoon", "chopsticks", "cutting",
    "fridge", "freezer", "dishwasher", "sink",
    "toilet", "shower", "bath", "towel", "soap",
    "broom", "vacuum", "mop", "bucket", "sponge",
    "washer", "dryer", "iron", "hanger",
    "car", "bus", "tram", "train", "bike", "scooter", "skateboard",
    "plane", "helicopter", "ship", "sailboat", "anchor",
    "fuel", "ev", "charging", "parking", "traffic",
    "tent", "backpack", "map", "compass", "signpost",
    "fishing", "fish", "bug", "worm",
    "ball", "football", "volleyball", "tennis", "golf", "bowling",
    "swimming", "surfing", "sailing", "skiing", "snowboarding",
    "hiking", "footprints", "person-standing", "person-standing",
)


def fetch(stem: str) -> bytes | None:
    try:
        with urllib.request.urlopen(CDN.format(stem), timeout=20) as r:
            b = r.read()
            return b if len(b) > 40 else None
    except Exception:
        return None


def main() -> None:
    names = [n.strip() for n in LIST.read_text(encoding="utf-8").splitlines() if n.strip()]
    name_set = set(names)
    pool = sorted({n for n in names if any(k in n for k in KW)})
    print("material pool", len(pool))

    expand = (ROOT / "tool" / "expand_c6_catalog.py").read_text(encoding="utf-8")
    preferred = dict(re.findall(r'add\("([a-z0-9_]+)",\s*"([a-z0-9-]+)"', expand))
    man = json.loads((ROOT / "tool" / "_c6_expansion_manifest.json").read_text(encoding="utf-8"))
    c6_keys = man["keys"]

    ov = OVERRIDES.read_text(encoding="utf-8")
    # stems used by non-c6 lucide overrides
    used: set[str] = set()
    c6_set = set(c6_keys)
    for m in re.finditer(r"'([a-z0-9_]+)':\s*_lu\('([^']+)'\)", ov):
        key, fname = m.group(1), m.group(2)
        if key not in c6_set:
            used.add(Path(fname).stem)

    free = [s for s in pool if s not in used]
    free_i = 0
    assignment: dict[str, str] = {}

    for key in c6_keys:
        pref = preferred.get(key, "")
        stem = None
        if pref in name_set and pref not in used and pref in pool:
            stem = pref
        else:
            # try variants of key
            for cand in (
                key.replace("_", "-"),
                key.split("_")[0],
                "-".join(key.split("_")[:2]),
            ):
                if cand in name_set and cand not in used and cand in pool:
                    stem = cand
                    break
        if stem is None:
            while free_i < len(free):
                cand = free[free_i]
                free_i += 1
                if cand not in used:
                    stem = cand
                    break
        if stem is None:
            print("NO_POOL", key)
            continue
        used.add(stem)
        assignment[key] = stem

    print("assigned", len(assignment))

    key_file: dict[str, str] = {}
    ok = fail = 0
    for key, stem in sorted(assignment.items()):
        dest = LUCIDE / f"{stem}.svg"
        if not dest.exists():
            data = fetch(stem)
            if not data:
                fail += 1
                print("FAIL", key, stem)
                continue
            dest.write_bytes(data)
        key_file[key] = f"{stem}.svg"
        ok += 1
        if ok % 100 == 0:
            print("...", ok)
    print(f"ok={ok} fail={fail}")

    # rewrite overrides: replace c6 key lucide lines
    lines = []
    seen = set()
    for line in ov.splitlines():
        m = re.match(r"\s*'([a-z0-9_]+)':\s*_lu\('([^']+)'\),?\s*$", line)
        if m and m.group(1) in key_file:
            k = m.group(1)
            lines.append(f"    '{k}': _lu('{key_file[k]}'),")
            seen.add(k)
        else:
            lines.append(line)
    text = "\n".join(lines)
    missing = [f"    '{k}': _lu('{f}')," for k, f in sorted(key_file.items()) if k not in seen]
    if missing:
        text = text.replace("\n  };\n}", "\n" + "\n".join(missing) + "\n  };\n}")
    # header comment
    text = text.replace("V4-09-c5", "V4-09-c5/c6")
    OVERRIDES.write_text(text + ("\n" if not text.endswith("\n") else ""), encoding="utf-8")

    # unique content stats for lucide
    hashes = set()
    for f in re.findall(r"_lu\('([^']+)'\)", text):
        p = LUCIDE / f
        if p.exists():
            hashes.add(hashlib.sha1(p.read_bytes()).hexdigest())
    print("lucide unique contents", len(hashes))

    (ROOT / "tool" / "_c6c_material_assignment.json").write_text(
        json.dumps(key_file, indent=2, ensure_ascii=False), encoding="utf-8"
    )


if __name__ == "__main__":
    main()
