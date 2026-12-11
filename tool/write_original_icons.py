#!/usr/bin/env python3
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "assets" / "icons" / "original"
OUT.mkdir(parents=True, exist_ok=True)

SVGS = {
    "fridge.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="6" y="2.5" width="12" height="19" rx="1.5"/><line x1="6" y1="10" x2="18" y2="10"/><line x1="9" y1="6.5" x2="9" y2="8"/><line x1="9" y1="13.5" x2="9" y2="15.5"/></svg>
""",
    "freezer.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="3" width="14" height="18" rx="1.5"/><path d="M9 8.5h6M9 12h6M9 15.5h4"/></svg>
""",
    "cooler.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4 9h16v10a1.5 1.5 0 0 1-1.5 1.5h-13A1.5 1.5 0 0 1 4 19V9z"/><path d="M7 9V7a2 2 0 0 1 2-2h6a2 2 0 0 1 2 2v2"/><path d="M9 13h6"/></svg>
""",
    "sugar.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M8 8h8l1 12H7L8 8z"/><path d="M9 8V6.5A3 3 0 0 1 12 3.5 3 3 0 0 1 15 6.5V8"/><circle cx="12" cy="14" r="1.2"/></svg>
""",
    "oil.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M10 3h4v3l2 2v11a2 2 0 0 1-2 2h-4a2 2 0 0 1-2-2V8l2-2V3z"/><path d="M10 8h4"/></svg>
""",
    "chocolate.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="7" width="14" height="10" rx="1"/><path d="M5 12h14M12 7v10M8.5 7v10M15.5 7v10"/></svg>
""",
    "pasta.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M5 16c2-4 4-6 7-6s5 2 7 6"/><path d="M6 12c1.5-2 3.2-3 6-3s4.5 1 6 3"/><path d="M7 8.5c1-1.2 2.5-2 5-2s4 .8 5 2"/></svg>
""",
    "meat.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><ellipse cx="12" cy="12" rx="7" ry="5" transform="rotate(-20 12 12)"/><circle cx="10" cy="11" r="1.2"/></svg>
""",
    "spice.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 10h6v10H9z"/><path d="M9 10c0-3 1.5-5 3-5s3 2 3 5"/><circle cx="11" cy="14" r="0.6" fill="#000" stroke="none"/><circle cx="13" cy="16" r="0.6" fill="#000" stroke="none"/><circle cx="12" cy="18" r="0.6" fill="#000" stroke="none"/></svg>
""",
    "dairy.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M9 4h6l1 3v13a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1V7l1-3z"/><path d="M8 7h8"/></svg>
""",
    "dishwasher.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="3" width="16" height="18" rx="1.5"/><path d="M4 8h16"/><circle cx="12" cy="14" r="3"/><circle cx="17" cy="5.5" r="0.7" fill="#000" stroke="none"/></svg>
""",
    "vacuum.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="6" width="10" height="10" rx="2"/><path d="M14 10h4l2 6H14"/><circle cx="9" cy="18.5" r="1.5"/><circle cx="17" cy="18.5" r="1.5"/></svg>
""",
    "laundry_basket.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9h12l-1.2 11H7.2L6 9z"/><path d="M5 9h14"/><path d="M9 5.5c.8-1 1.8-1.5 3-1.5s2.2.5 3 1.5"/></svg>
""",
    "canned_food.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><ellipse cx="12" cy="5" rx="5" ry="2"/><path d="M7 5v12c0 1.1 2.2 2 5 2s5-.9 5-2V5"/><ellipse cx="12" cy="17" rx="5" ry="2"/></svg>
""",
    "greenhouse.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4 20V10l8-6 8 6v10"/><path d="M12 4v16"/><path d="M4 12h16"/><path d="M8 20v-4h3"/></svg>
""",
    "hallway.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M3 21V7l9-4 9 4v14"/><path d="M12 21V10"/><path d="M7 14h3M14 14h3"/><path d="M7 18h3"/></svg>
""",
    "pantry.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="5" y="3" width="14" height="18" rx="1"/><path d="M5 8h14M5 13h14M5 18h14"/><path d="M9 8v5M15 13v5"/></svg>
""",
    "attic.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M3 19h18"/><path d="M5 19V11l7-6 7 6v8"/><path d="M10 19v-5h4v5"/></svg>
""",
    "sauce.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M10 3h4v4l1 2v10a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2V9l1-2V3z"/><path d="M10 9h4"/></svg>
""",
    "seafood.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12s3-5 8-5 8 5 8 5-3 5-8 5-8-5-8-5z"/><circle cx="16" cy="11" r="0.9" fill="#000" stroke="none"/><path d="M12 7v10"/></svg>
""",
    "jewelry_box.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="9" width="16" height="11" rx="1.5"/><path d="M8 9V7a4 4 0 0 1 8 0v2"/><path d="M12 13v3"/></svg>
""",
    "crate.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="6" width="16" height="13" rx="1"/><path d="M4 10h16M4 14h16M9 6v13M15 6v13"/></svg>
""",
    "oven.svg": """
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="3" width="16" height="18" rx="1.5"/><rect x="7" y="9" width="10" height="8" rx="0.5"/><circle cx="8" cy="6" r="0.7" fill="#000" stroke="none"/><circle cx="11" cy="6" r="0.7" fill="#000" stroke="none"/></svg>
""",
}


def main() -> None:
    for name, content in SVGS.items():
        (OUT / name).write_text(content.strip() + "\n", encoding="utf-8")
    notice = Path(__file__).resolve().parents[1] / "assets" / "icons" / "NOTICE.txt"
    notice.write_text(
        "Inventory icon assets\n"
        "=====================\n\n"
        "assets/icons/original/*.svg\n"
        "  Original outline pictograms authored for Inventory.\n"
        "  License: same as the Inventory project source.\n\n"
        "Phosphor Icons (pub package phosphor_flutter)\n"
        "  License: MIT — https://github.com/phosphor-icons/core\n\n"
        "Material Icons\n"
        "  Provided by the Flutter SDK (uses-material-design).\n",
        encoding="utf-8",
    )
    print(f"wrote {len(SVGS)} svgs -> {OUT}")


if __name__ == "__main__":
    main()
