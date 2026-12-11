#!/usr/bin/env python3
"""SVG originaux outline 24px pour l'expansion V4-09-c4."""

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "assets" / "icons" / "original"

# Corps SVG intérieur (déjà dans le viewBox 24).
BODIES = {
    "coffee_maker": '<rect x="5" y="4" width="10" height="16" rx="1"/><path d="M15 8h3a2 2 0 0 1 0 4h-3"/><path d="M8 8h4M7 20h8"/>',
    "hiking_pack": '<path d="M8 7h8v13H8z"/><path d="M10 7V5h4v2"/><path d="M8 11h8M9 20l-2 2M15 20l2 2"/>',
    "sleeping_bag": '<path d="M4 16c2-6 6-8 8-8s6 2 8 8"/><path d="M6 16h12v3H6z"/><circle cx="8" cy="10" r="1.2"/>',
    "charger": '<rect x="7" y="6" width="10" height="12" rx="1.5"/><path d="M10 6V4h4v2M9 18v2M15 18v2"/><path d="M12 9v4M10 11h4"/>',
    "kettle": '<path d="M7 10h8v7a3 3 0 0 1-3 3H10a3 3 0 0 1-3-3z"/><path d="M15 12h3M8 8c1-2 4-2 5 0"/>',
    "toaster": '<rect x="4" y="8" width="16" height="9" rx="1.5"/><path d="M8 8V5M16 8V5M7 17v2M17 17v2"/>',
    "drill": '<path d="M4 11h8v4H4z"/><path d="M12 12h6l2 1v2l-2 1h-6"/><path d="M6 15v3"/>',
    "compass_tool": '<circle cx="12" cy="12" r="8"/><path d="M14 10l-2 6-2-2 2-4z"/>',
    "headlamp": '<path d="M8 14a4 4 0 0 1 8 0v2H8z"/><path d="M9 14V9h6v5M7 16h10"/>',
    "thermos": '<rect x="9" y="6" width="6" height="13" rx="2"/><path d="M10 6V4h4v2M11 10h2"/>',
    "hammock": '<path d="M4 8c4 6 12 6 16 0"/><path d="M4 8V6M20 8V6M6 16l-1 3M18 16l1 3"/>',
    "mirror": '<rect x="6" y="3" width="12" height="16" rx="6"/><path d="M12 19v3M9 22h6"/>',
    "alarm_clock": '<circle cx="12" cy="13" r="6"/><path d="M12 10v3l2 1M7 5L5 7M17 5l2 2"/>',
    "bicycle": '<circle cx="7" cy="16" r="3"/><circle cx="17" cy="16" r="3"/><path d="M7 16l4-6h4l2 6M11 10l-2 6"/>',
    "helmet": '<path d="M5 14a7 7 0 0 1 14 0v2H5z"/><path d="M8 14h8"/>',
    "scissors": '<circle cx="7" cy="7" r="2"/><circle cx="7" cy="17" r="2"/><path d="M9 8l10 8M9 16L19 8"/>',
    "pen": '<path d="M14 4l6 6-9 9H5v-6z"/><path d="M12 6l6 6"/>',
    "stapler": '<path d="M5 14h14v3H5z"/><path d="M6 14V9h10l2 5"/>',
    "watering_can": '<path d="M8 10h7l2 8H8z"/><path d="M15 12h4M6 8h3M5 6l2 2"/>',
    "shovel": '<path d="M12 3v12"/><path d="M8 15h8l-1 5H9z"/>',
    "pliers": '<path d="M8 4l4 8 4-8M10 12l-3 8M14 12l3 8"/>',
    "tape_measure": '<rect x="4" y="8" width="12" height="8" rx="1"/><path d="M16 12h4M7 12h2M11 12h2"/>',
    "level_tool": '<rect x="3" y="10" width="18" height="4" rx="1"/><circle cx="12" cy="12" r="1.2"/>',
    "cutting_board": '<rect x="4" y="6" width="14" height="12" rx="1"/><circle cx="16" cy="8" r="1"/>',
    "honey": '<path d="M9 8h6v11H9z"/><path d="M10 8V5h4v3"/><path d="M9 13h6"/>',
    "jam": '<path d="M8 9h8v10H8z"/><path d="M8 9c0-2 8-2 8 0"/><path d="M10 6h4"/>',
    "cereal": '<path d="M6 10h12v8H6z"/><path d="M8 10c1-3 7-3 8 0"/><circle cx="10" cy="14" r="0.6"/><circle cx="13" cy="13" r="0.6"/>',
    "first_aid": '<rect x="5" y="6" width="14" height="12" rx="1"/><path d="M12 9v6M9 12h6"/>',
    "toothbrush": '<path d="M5 16l10-10"/><path d="M14 5h4v3h-4"/>',
    "baby_bottle": '<path d="M10 7h4v2l1 10H9L10 9z"/><path d="M10 7V5h4v2"/>',
    "iron_board": '<path d="M4 14h16l-2 2H6z"/><path d="M7 16l-1 4M17 16l1 4"/>',
    "sewing": '<rect x="6" y="8" width="12" height="8" rx="1"/><path d="M9 8V5h2M12 16v3M8 12h3"/>',
    "guitar_amp": '<rect x="6" y="4" width="12" height="14" rx="1"/><circle cx="12" cy="11" r="3"/><path d="M9 18h6"/>',
    "microphone": '<rect x="9" y="3" width="6" height="10" rx="3"/><path d="M7 10a5 5 0 0 0 10 0M12 15v5"/>',
    "tripod": '<path d="M12 4v8M12 12L6 20M12 12l6 8M12 12l0 8"/>',
    "binoculars": '<circle cx="8" cy="12" r="3"/><circle cx="16" cy="12" r="3"/><path d="M11 12h2M8 9V6M16 9V6"/>',
    "tent_peg": '<path d="M12 3v14"/><path d="M8 20h8M12 17l-4 3"/>',
    "cooler_bag": '<path d="M7 9h10v11H7z"/><path d="M9 9V7h6v2"/><path d="M7 13h10"/>',
    "laundry_detergent": '<path d="M8 8h8l1 12H7z"/><path d="M9 8V5h6v3"/><path d="M10 13h4"/>',
    "sponge": '<rect x="4" y="9" width="16" height="7" rx="1.5"/><path d="M8 9c0-2 2-3 3-3"/>',
    "trash_bags": '<path d="M8 8h8l1 12H7z"/><path d="M9 8c1-2 5-2 6 0"/>',
    "light_bulb": '<path d="M9 14a4 4 0 1 1 6 0c0 2-1 2-1 4h-4c0-2-1-2-1-4z"/><path d="M10 18h4"/>',
    "extension_cord": '<path d="M4 12h10"/><rect x="14" y="9" width="5" height="6" rx="1"/><path d="M6 10v4"/>',
    "power_strip": '<rect x="3" y="9" width="18" height="6" rx="1"/><path d="M7 12h.01M12 12h.01M17 12h.01"/>',
    "router_mesh": '<rect x="4" y="12" width="16" height="6" rx="1"/><path d="M8 12V8M12 12V6M16 12V8"/>',
    "external_ssd": '<rect x="5" y="7" width="14" height="10" rx="1"/><path d="M8 12h8M16 10v4"/>',
    "webcam": '<rect x="4" y="7" width="12" height="8" rx="1"/><path d="M16 10l4-2v8l-4-2"/>',
    "mouse_pad": '<rect x="3" y="8" width="18" height="10" rx="1"/><path d="M12 10v2a2 2 0 0 1-2 2"/>',
    "notebook_paper": '<rect x="6" y="4" width="12" height="16" rx="1"/><path d="M9 8h6M9 12h6M9 16h4"/>',
    "envelope": '<rect x="3" y="6" width="18" height="12" rx="1"/><path d="M3 7l9 7 9-7"/>',
    "key_ring": '<circle cx="8" cy="12" r="3"/><path d="M11 12h9M16 12v3M19 12v2"/>',
    "wallet_card": '<rect x="3" y="7" width="18" height="11" rx="1"/><path d="M3 11h18M7 15h4"/>',
}

HEAD = (
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" '
    'stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">'
)


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    for name, body in BODIES.items():
        (ROOT / f"{name}.svg").write_text(HEAD + body + "</svg>\n", encoding="utf-8")
    print(f"wrote {len(BODIES)} originals")


if __name__ == "__main__":
    main()
