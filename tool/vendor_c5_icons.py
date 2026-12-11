#!/usr/bin/env python3
"""Vendor Lucide (ISC) + Tabler (MIT) + Phosphor regular (MIT) for V4-09-c5.

Commercial redistribution allowed under the respective licenses; LICENSE files
are copied beside the assets. Network used only at build/vendor time.
"""

from __future__ import annotations

import json
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUCIDE_DIR = ROOT / "assets" / "icons" / "lucide"
TABLER_DIR = ROOT / "assets" / "icons" / "tabler"
PHOSPHOR_DIR = ROOT / "assets" / "icons" / "phosphor"

# Inventory key -> (family, remote file stem without .svg)
# family: lucide | tabler | phosphor
MAP: dict[str, tuple[str, str]] = {
    # Corrections / précision outillage
    "drill": ("lucide", "drill"),
    "construction": ("lucide", "hammer"),
    "saw": ("lucide", "saw"),
    "ladder": ("lucide", "ladder"),
    "plumbing": ("lucide", "droplets"),
    "electrical": ("lucide", "zap"),
    "paint": ("lucide", "paintbrush"),
    # Énergie / charge
    "charger": ("lucide", "battery-charging"),
    "battery": ("lucide", "battery"),
    "power": ("lucide", "plug"),
    "extension_cord": ("lucide", "cable"),
    "power_strip": ("tabler", "outlet"),
    "light_bulb": ("lucide", "lightbulb"),
    "flashlight": ("lucide", "flashlight"),
    # Outdoor
    "hiking_pack": ("lucide", "backpack"),
    "sleeping_bag": ("tabler", "sleep"),
    "camping": ("lucide", "tent"),
    "hiking": ("lucide", "footprints"),
    "compass_tool": ("lucide", "compass"),
    "binoculars": ("lucide", "binoculars"),
    "hammock": ("tabler", "hammock"),
    "headlamp": ("lucide", "headlamp"),
    "thermos": ("lucide", "cup-soda"),
    "helmet": ("lucide", "hard-hat"),
    "bicycle": ("lucide", "bike"),
    # Cuisine / électro
    "coffee_maker": ("tabler", "coffee"),
    "kettle": ("tabler", "bottle"),
    "toaster": ("tabler", "toaster"),
    "microwave": ("lucide", "microwave"),
    "fridge": ("lucide", "refrigerator"),
    "blender": ("lucide", "blend"),
    "cutting_board": ("tabler", "cutting"),
    "flatware": ("lucide", "utensils"),
    "dining": ("lucide", "utensils-crossed"),
    # Maison
    "mirror": ("tabler", "mirror"),
    "alarm_clock": ("lucide", "alarm-clock"),
    "bed": ("lucide", "bed"),
    "sofa": ("lucide", "sofa"),
    "lamp": ("lucide", "lamp"),
    "desk": ("lucide", "desk"),
    "chair": ("lucide", "armchair"),
    "door": ("lucide", "door-open"),
    "fence": ("lucide", "fence"),
    # Bureau
    "scissors": ("lucide", "scissors"),
    "pen": ("lucide", "pen"),
    "stapler": ("tabler", "staple"),
    "notebook_paper": ("lucide", "notebook"),
    "envelope": ("lucide", "mail"),
    "key_ring": ("lucide", "key"),
    "wallet_card": ("lucide", "credit-card"),
    "microphone": ("lucide", "mic"),
    "tripod": ("lucide", "camera"),
    "webcam": ("lucide", "webcam"),
    "external_ssd": ("lucide", "hard-drive"),
    "router_mesh": ("lucide", "router"),
    "mouse_pad": ("lucide", "mouse"),
    "guitar_amp": ("lucide", "speaker"),
    "sewing": ("tabler", "needle"),
    "shovel": ("lucide", "shovel"),
    "pliers": ("tabler", "tool"),
    "tape_measure": ("lucide", "ruler"),
    "level_tool": ("tabler", "ruler-2"),
    "watering_can": ("tabler", "bucket-droplet"),
    "first_aid": ("lucide", "briefcase-medical"),
    "toothbrush": ("tabler", "dental"),
    "baby_bottle": ("lucide", "baby"),
    "honey": ("tabler", "honey"),
    "jam": ("tabler", "jar"),
    "cereal": ("tabler", "bowl"),
    "laundry_detergent": ("tabler", "bottle"),
    "sponge": ("tabler", "sponge"),
    "trash_bags": ("lucide", "trash-2"),
    "cooler_bag": ("tabler", "backpack"),
    "tent_peg": ("tabler", "nail"),
    "iron_board": ("lucide", "iron"),
    "wallet": ("lucide", "wallet"),
    "credit_card": ("lucide", "credit-card"),
    "umbrella": ("lucide", "umbrella"),
    "visibility": ("lucide", "glasses"),
    "stroller": ("lucide", "baby"),
    "pets": ("lucide", "paw-print"),
    "guitar": ("lucide", "guitar"),
    "piano": ("lucide", "piano"),
    "camera": ("lucide", "camera"),
    "videocam": ("lucide", "video"),
    "print": ("lucide", "printer"),
    "router": ("lucide", "router"),
    "hard_drive": ("lucide", "hard-drive"),
    "smartphone": ("lucide", "smartphone"),
    "tablet": ("lucide", "tablet"),
    "laptop": ("lucide", "laptop"),
    "monitor": ("lucide", "monitor"),
    "tv": ("lucide", "tv"),
    "keyboard": ("lucide", "keyboard"),
    "headphones": ("lucide", "headphones"),
    "watch": ("lucide", "watch"),
    "gamepad": ("lucide", "gamepad-2"),
    "car": ("lucide", "car"),
    "directions_bike": ("lucide", "bike"),
    "flight": ("lucide", "plane"),
    "train": ("lucide", "train-front"),
    "directions_boat": ("lucide", "ship"),
    "local_shipping": ("lucide", "truck"),
    "shopping_cart": ("lucide", "shopping-cart"),
    "shopping_bag": ("lucide", "shopping-bag"),
    "backpack": ("lucide", "backpack"),
    "box": ("lucide", "package"),
    "archive": ("lucide", "archive"),
    "safe": ("lucide", "lock"),
    "home": ("lucide", "house"),
    "warehouse": ("lucide", "warehouse"),
    "storefront": ("lucide", "store"),
    "school": ("lucide", "school"),
    "local_hospital": ("lucide", "hospital"),
    "menu_book": ("lucide", "book-open"),
    "book": ("lucide", "book"),
    "newspaper": ("lucide", "newspaper"),
    "mail": ("lucide", "mail"),
    "gift": ("lucide", "gift"),
    "savings": ("lucide", "piggy-bank"),
    "vaccines": ("lucide", "syringe"),
    "medication": ("lucide", "pill"),
    "apparel": ("lucide", "shirt"),
    "shoes": ("lucide", "footprints"),
    "diamond": ("lucide", "gem"),
    "local_florist": ("lucide", "flower-2"),
    "potted_plant": ("lucide", "sprout"),
    "eco": ("lucide", "leaf"),
    "wc": ("lucide", "toilet"),
    "shower": ("lucide", "shower-head"),
    "bathtub": ("lucide", "bath"),
    "wash": ("lucide", "washing-machine"),
    "vacuum": ("tabler", "vacuum"),
    "broom": ("tabler", "broom"),
    "grill": ("lucide", "flame"),
    "air": ("lucide", "fan"),
    "frozen_food": ("lucide", "snowflake"),
    "wine": ("lucide", "wine"),
    "sports_bar": ("lucide", "beer"),
    "local_pizza": ("lucide", "pizza"),
    "cake": ("lucide", "cake"),
    "cookie": ("lucide", "cookie"),
    "icecream": ("lucide", "ice-cream-cone"),
    "egg": ("lucide", "egg"),
    "fruit": ("lucide", "apple"),
    "vegetable": ("lucide", "carrot"),
    "tea": ("lucide", "cup-soda"),
    "local_cafe": ("lucide", "coffee"),
    "rice_bowl": ("lucide", "soup"),
    "soap": ("lucide", "bath"),
    "scale": ("lucide", "scale"),
    "bolt": ("lucide", "plug-zap"),
    "usb": ("lucide", "usb"),
    "cable": ("lucide", "cable"),
    "wifi": ("lucide", "wifi"),
    "bluetooth": ("lucide", "bluetooth"),
    "sd_card": ("lucide", "sd-card"),
    "memory": ("lucide", "cpu"),
    "cast": ("lucide", "cast"),
    "smart_display": ("lucide", "monitor-smartphone"),
    "speaker": ("lucide", "speaker"),
    "speaker_group": ("lucide", "audio-lines"),
    "device_hub": ("lucide", "usb"),
    "phonelink": ("lucide", "smartphone"),
    "fax": ("lucide", "printer"),
    "scanner": ("lucide", "scan"),
    "desktop": ("lucide", "monitor"),
    "computer": ("lucide", "computer"),
    "toolbox": ("lucide", "toolbox"),
    "handyman": ("lucide", "wrench"),
    "home_repair": ("lucide", "hammer"),
    "workshop": ("lucide", "anvil"),
    "build": ("lucide", "wrench"),
    "tire": ("tabler", "tire"),
    "fire_extinguisher": ("tabler", "fire-extinguisher"),
    "stroller": ("tabler", "baby-carriage"),
    "crib": ("lucide", "bed"),
    "toys": ("lucide", "toy-brick"),
    "extension": ("lucide", "puzzle"),
    "casino": ("lucide", "dices"),
    "child_care": ("lucide", "baby"),
    "cruelty_free": ("lucide", "rabbit"),
    "emoji_nature": ("lucide", "leaf"),
    "badge": ("lucide", "badge"),
    "science": ("lucide", "flask-conical"),
    "biotech": ("lucide", "dna"),
    "precision": ("lucide", "cog"),
    "local_mall": ("lucide", "shopping-bag"),
    "redeem": ("lucide", "gift"),
    "receipt": ("lucide", "receipt"),
    "qr_code": ("lucide", "qr-code"),
    "sell": ("lucide", "tag"),
    "category": ("lucide", "layout-grid"),
    "widgets": ("lucide", "layout-dashboard"),
    "cube": ("lucide", "box"),
    "attach_money": ("lucide", "banknote"),
    "currency_exchange": ("lucide", "arrow-left-right"),
    "celebration": ("lucide", "party-popper"),
    "festival": ("lucide", "music"),
    "volunteer": ("lucide", "heart-handshake"),
}


def fetch(url: str) -> bytes | None:
    try:
        with urllib.request.urlopen(url, timeout=25) as r:
            return r.read()
    except Exception:
        return None


def lucide_url(stem: str) -> str:
    return f"https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{stem}.svg"


def tabler_url(stem: str) -> str:
    return f"https://cdn.jsdelivr.net/npm/@tabler/icons@3.26.0/icons/outline/{stem}.svg"


def phosphor_url(stem: str) -> str:
    return f"https://cdn.jsdelivr.net/npm/@phosphor-icons/core@2.1.1/assets/regular/{stem}.svg"


def write_license_lucide() -> None:
    text = fetch("https://raw.githubusercontent.com/lucide-icons/lucide/main/LICENSE")
    if text:
        (LUCIDE_DIR / "LICENSE").write_bytes(text)


def write_license_tabler() -> None:
    text = fetch("https://raw.githubusercontent.com/tabler/tabler-icons/main/LICENSE")
    if text:
        (TABLER_DIR / "LICENSE").write_bytes(text)


def main() -> None:
    LUCIDE_DIR.mkdir(parents=True, exist_ok=True)
    TABLER_DIR.mkdir(parents=True, exist_ok=True)
    write_license_lucide()
    write_license_tabler()

    ok = fail = 0
    mapping_out: dict[str, str] = {}
    for key, (family, stem) in sorted(MAP.items()):
        if family == "lucide":
            data = fetch(lucide_url(stem))
            dest = LUCIDE_DIR / f"{stem}.svg"
            rel = f"assets/icons/lucide/{stem}.svg"
        elif family == "tabler":
            data = fetch(tabler_url(stem))
            dest = TABLER_DIR / f"{stem}.svg"
            rel = f"assets/icons/tabler/{stem}.svg"
        else:
            data = fetch(phosphor_url(stem))
            dest = PHOSPHOR_DIR / f"{stem}.svg"
            rel = f"assets/icons/phosphor/{stem}.svg"
        if not data or len(data) < 40:
            print("FAIL", key, family, stem)
            fail += 1
            continue
        dest.write_bytes(data)
        mapping_out[key] = f"{family}:{rel}"
        ok += 1
        print("OK", key, family, stem, len(data))

    manifest = ROOT / "tool" / "_c5_vendor_manifest.json"
    manifest.write_text(json.dumps(mapping_out, indent=2, ensure_ascii=False), encoding="utf-8")
    print(f"done ok={ok} fail={fail} -> {manifest}")


if __name__ == "__main__":
    main()
