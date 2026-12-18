"""One-shot generator for V4-UX-03-C3 harmony/chrome Dart fragments."""

from __future__ import annotations

from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

titles = {
    "mineral": ("354652", "40566B", "183C59", "315F65", "234B38", "28143F"),
    "jazz": ("626052", "526B69", "123D39", "796647", "29345F", "481338"),
    "funk": ("66604B", "57736D", "284516", "776849", "173C70", "650D46"),
    "swing": ("655F56", "63766C", "533017", "6C7660", "173E55", "52182E"),
    "classique": ("2C4C3B", "055233", "053C27", "054F5C", "123476", "300C5E"),
    "graphite": ("303B42", "344B5A", "183C59", "315F65", "234B38", "28143F"),
    "pigments_naturels": (
        "41463E",
        "4B5847",
        "304D3B",
        "3B5A60",
        "354B69",
        "503C56",
    ),
    "encre_et_papier": (
        "292F36",
        "34443C",
        "183D2E",
        "264B55",
        "20385F",
        "38243F",
    ),
    "titane": ("303B49", "405267", "233F59", "325A61", "34483C", "41344E"),
    "porcelaine": ("45515D", "5C6469", "30566A", "526078", "344C40", "67405E"),
    "obsidienne": ("292D30", "41464B", "243C4A", "364E50", "303D57", "49314D"),
    "nocturne": ("B8C4D4", "A9BBD1", "A0C9E3", "B1CCD1", "D1C6E9", "E0B6D9"),
    "eclipse": ("D2D4D5", "BFC7C9", "B2CDD0", "C5C4D5", "B5C8E0", "D9B9C8"),
    "midnight_jazz": (
        "D1C4D8",
        "BFB1D0",
        "C7B5E6",
        "DBC29A",
        "A9C5E2",
        "E1AFC7",
    ),
    "foret_nocturne": (
        "B6C9B9",
        "B4C5A4",
        "9ED4B1",
        "B1CECA",
        "B3C6E1",
        "E2B5A2",
    ),
    "ambre": ("D9C8B5", "C7B99D", "E3C18B", "D1B7A3", "B6C9C5", "DBA9BC"),
    "rose_poudre": ("65434F", "79515C", "71384F", "655477", "344F65", "853D62"),
    "amethyste": ("514260", "655478", "573579", "365D60", "35466E", "803F69"),
    "pivoine": ("753A51", "885264", "842C51", "3D6550", "46547C", "713765"),
    "lavande": ("555570", "69617F", "51457D", "566440", "315C70", "79496E"),
    "velours": ("DCC5D2", "D1B6C7", "F0B9D0", "C6B9E1", "B9D4D6", "E8C1A5"),
}

surfaces = {
    "mineral": ("D5D9DE", "E0DED5", "ADBFD2", "C4D2C5", "F7F8F6"),
    "jazz": ("D6D0C5", "E1DCD2", "C8D0C7", "D8D0DE", "F7F8F6"),
    "funk": ("D4CEB9", "E0DDC8", "C2CCAF", "D6C8D7", "F7F8F6"),
    "swing": ("D6CEC2", "E3D9CA", "CEC5B2", "CED8D8", "F7F8F6"),
    "classique": ("DDDCD4", "E4E0D4", "B7CBB9", "B9C9D0", "F7F8F6"),
    "graphite": ("D5D7D8", "E2E1DE", "C5CCD0", "CDD1CE", "F7F8F6"),
    "pigments_naturels": ("D6D2C7", "E1DCD0", "AEBBAC", "B8C2C9", "F5F3ED"),
    "encre_et_papier": ("E2DFD6", "E9E5DA", "D2D6CF", "D1D6DF", "FAF8F2"),
    "titane": ("C9CFD4", "DCE0E2", "B4C0CA", "C6C8D1", "F5F7F8"),
    "porcelaine": ("E9E9E5", "F0EEE8", "D9E1E4", "E0DBE5", "F7F8F6"),
    "obsidienne": ("BFC2C4", "D5D6D6", "ADB4BA", "BFC1C9", "F7F8F6"),
    "nocturne": ("202A3A", "303747", "293E53", "393449", "171E2B"),
    "eclipse": ("252729", "343638", "303B40", "3B393F", "1B1D20"),
    "midnight_jazz": ("2D2939", "3B3445", "3C344F", "494038", "211D2B"),
    "foret_nocturne": ("22332B", "343E32", "30483C", "41483D", "192720"),
    "ambre": ("352C25", "45382D", "4A3C2D", "41403A", "241E19"),
    "rose_poudre": ("E5D7DB", "EDE2DF", "D7B8C5", "C9C4D5", "F7F8F6"),
    "amethyste": ("DED7E6", "E8E0EB", "C6B5D8", "C8D5D2", "F7F8F6"),
    "pivoine": ("EAD7DD", "F0E3E5", "DDB2C3", "C3D2C5", "F7F8F6"),
    "lavande": ("E0DFE9", "EBE8EF", "C9C5E0", "D5D9C8", "F7F8F6"),
    "velours": ("40303C", "4C3947", "59394D", "454052", "2D222E"),
}

chrome_mandated = {
    "mineral": ("293E52", "ADBFD2", "light"),
    "jazz": ("34364D", "C8D0C7", "light"),
    "funk": ("38492C", "C2CCAF", "light"),
    "swing": ("533B30", "CEC5B2", "light"),
    "classique": ("2C4C3B", "B7CBB9", "light"),
    "graphite": ("30363A", "C5CCD0", "light"),
    "pigments_naturels": ("41463E", "AEBBAC", "light"),
    "encre_et_papier": ("292F36", "D2D6CF", "light"),
    "titane": ("343D49", "B4C0CA", "light"),
    "porcelaine": ("45515D", "D9E1E4", "light"),
    "obsidienne": ("242629", "ADB4BA", "light"),
    "nocturne": ("151D30", "A0C9E3", "dark"),
    "eclipse": ("161719", "B2CDD0", "dark"),
    "midnight_jazz": ("241D30", "C7B5E6", "dark"),
    "foret_nocturne": ("14261F", "9ED4B1", "dark"),
    "ambre": ("2A201A", "E3C18B", "dark"),
    "rose_poudre": ("805363", "D7B8C5", "light"),
    "amethyste": ("59436F", "C6B5D8", "light"),
    "pivoine": ("873D59", "DDB2C3", "light"),
    "lavande": ("626183", "C9C5E0", "light"),
    "velours": ("352332", "F0B9D0", "dark"),
}

existing_chrome = {
    "mineral": dict(
        dominant="293E52",
        dominantDeep="1E2E3D",
        selectionAccent="ADBFD2",
        selectionSoft="D9E3EC",
        focusAccent="6A8499",
        neutralSurface="F7F8F6",
        card="FFFFFF",
        outline="D2D6DA",
        mutedText="5A646E",
        chipFill="E4E9EE",
        selectedRow="E8ECF0",
        navUnselected="6B7682",
        onDominant="FFFFFF",
        bodyText="1E2E3D",
        treeGuide="8A9695",
    ),
    "jazz": dict(
        dominant="34364D",
        dominantDeep="252636",
        selectionAccent="C8D0C7",
        selectionSoft="E6EBE6",
        focusAccent="7E8783",
        neutralSurface="F7F8F6",
        card="FFFFFF",
        outline="D3D5D4",
        mutedText="5C5E68",
        chipFill="E6E8E6",
        selectedRow="E9EBE9",
        navUnselected="6E707A",
        onDominant="FFFFFF",
        bodyText="252636",
        treeGuide="8A9695",
    ),
    "funk": dict(
        dominant="38492C",
        dominantDeep="28341F",
        selectionAccent="C2CCAF",
        selectionSoft="E4E9D9",
        focusAccent="7A8A62",
        neutralSurface="F7F8F6",
        card="FFFFFF",
        outline="D4D7CF",
        mutedText="5E6656",
        chipFill="E6EADF",
        selectedRow="E9EDE3",
        navUnselected="6F7864",
        onDominant="FFFFFF",
        bodyText="28341F",
        treeGuide="8A9695",
    ),
    "swing": dict(
        dominant="533B30",
        dominantDeep="3C2A22",
        selectionAccent="CEC5B2",
        selectionSoft="EAE5DB",
        focusAccent="8A7B6A",
        neutralSurface="F7F8F6",
        card="FFFFFF",
        outline="D7D3CC",
        mutedText="6A625A",
        chipFill="EAE6DF",
        selectedRow="EDE9E3",
        navUnselected="7A7168",
        onDominant="FFFFFF",
        bodyText="3C2A22",
        treeGuide="8A9695",
    ),
    "classique": dict(
        dominant="2C4C3B",
        dominantDeep="1D3327",
        selectionAccent="B7CBB9",
        selectionSoft="DDE7DF",
        focusAccent="6E8F78",
        neutralSurface="F7F8F6",
        card="FFFFFF",
        outline="D4D6D1",
        mutedText="5B675F",
        chipFill="E6EBE6",
        selectedRow="E9EEE9",
        navUnselected="6D7A72",
        onDominant="FFFFFF",
        bodyText="1D3327",
        treeGuide="8A9695",
    ),
}

families = {
    "musicales": ["jazz", "funk", "swing", "classique"],
    "matieres": [
        "mineral",
        "graphite",
        "pigments_naturels",
        "encre_et_papier",
        "titane",
        "porcelaine",
        "obsidienne",
    ],
    "nocturnes": [
        "nocturne",
        "eclipse",
        "midnight_jazz",
        "foret_nocturne",
        "ambre",
    ],
    "elegance": ["rose_poudre", "amethyste", "pivoine", "lavande", "velours"],
}
family_of = {h: f for f, hs in families.items() for h in hs}
order = [h for f in families for h in families[f]]
assert len(order) == 21


def dart_id(s: str) -> str:
    parts = s.split("_")
    return parts[0] + "".join(p.capitalize() for p in parts[1:])


def hex_to_rgb(h: str) -> tuple[float, float, float]:
    h = h.lstrip("#")
    return tuple(int(h[i : i + 2], 16) for i in (0, 2, 4))  # type: ignore[return-value]


def rgb_to_hex(rgb: tuple[float, float, float]) -> str:
    return "".join(f"{int(max(0, min(255, round(c)))):02X}" for c in rgb)


def mix(a, b, t):
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def darken(c, t=0.28):
    return mix(c, (0, 0, 0), t)


def lighten(c, t=0.55):
    return mix(c, (255, 255, 255), t)


chrome = dict(existing_chrome)
for name, (dom, acc, expr) in chrome_mandated.items():
    if name in existing_chrome:
        continue
    d = hex_to_rgb(dom)
    a = hex_to_rgb(acc)
    neu = hex_to_rgb(surfaces[name][4])
    parent = hex_to_rgb(surfaces[name][1])
    if expr == "light":
        deep = rgb_to_hex(darken(d, 0.30))
        chrome[name] = dict(
            dominant=dom,
            dominantDeep=deep,
            selectionAccent=acc,
            selectionSoft=rgb_to_hex(lighten(a, 0.45)),
            focusAccent=rgb_to_hex(mix(a, d, 0.45)),
            neutralSurface=surfaces[name][4],
            card="FFFFFF",
            outline=rgb_to_hex(mix(d, (210, 210, 210), 0.72)),
            mutedText=rgb_to_hex(mix(d, (120, 120, 120), 0.35)),
            chipFill=rgb_to_hex(mix(neu, a, 0.18)),
            selectedRow=rgb_to_hex(mix(neu, a, 0.22)),
            navUnselected=rgb_to_hex(mix(d, (140, 140, 145), 0.4)),
            onDominant="FFFFFF",
            bodyText=deep,
            treeGuide="8A9695",
        )
    else:
        chrome[name] = dict(
            dominant=dom,
            dominantDeep=rgb_to_hex(darken(d, 0.25)),
            selectionAccent=acc,
            selectionSoft=rgb_to_hex(mix(neu, a, 0.28)),
            focusAccent=rgb_to_hex(mix(a, d, 0.35)),
            neutralSurface=surfaces[name][4],
            card=rgb_to_hex(parent),
            outline=rgb_to_hex(mix(parent, (200, 200, 200), 0.25)),
            mutedText=rgb_to_hex(mix(a, (180, 180, 190), 0.35)),
            chipFill=rgb_to_hex(mix(neu, a, 0.12)),
            selectedRow=rgb_to_hex(mix(neu, a, 0.20)),
            navUnselected=rgb_to_hex(mix(a, (160, 160, 170), 0.45)),
            onDominant="FFFFFF",
            bodyText=rgb_to_hex(mix(a, (240, 240, 242), 0.55)),
            treeGuide=rgb_to_hex(mix(a, (140, 150, 160), 0.4)),
        )

out = ROOT / "tool" / "_gen_ux03_c3_out"
out.mkdir(exist_ok=True)

enum_lines = [f"  {dart_id(n)}('{n}')," for n in order]
(out / "enum.txt").write_text("\n".join(enum_lines) + "\n", encoding="utf-8")

harmony_blocks = []
for name in order:
    t = titles[name]
    s = surfaces[name]
    expr = (
        "ChromaticExpression.dark"
        if chrome_mandated[name][2] == "dark"
        else "ChromaticExpression.light"
    )
    fam = {
        "musicales": "ChromaticHarmonyFamily.musicales",
        "matieres": "ChromaticHarmonyFamily.matieres",
        "nocturnes": "ChromaticHarmonyFamily.nocturnes",
        "elegance": "ChromaticHarmonyFamily.elegance",
    }[family_of[name]]
    did = dart_id(name)
    harmony_blocks.append(
        f"""  static const {did} = ChromaticHarmony(
    id: ChromaticHarmonyId.{did},
    family: {fam},
    expression: {expr},
    titles: HarmonyTitlePalette(
      inventory: Color(0xFF{t[0]}),
      intermediateLocation: Color(0xFF{t[1]}),
      materialContext: Color(0xFF{t[2]}),
      containingGoods: Color(0xFF{t[3]}),
      goods: Color(0xFF{t[4]}),
      action: Color(0xFF{t[5]}),
    ),
    surfaces: HarmonySurfacePalette(
      master: Color(0xFF{s[0]}),
      structuralParent: Color(0xFF{s[1]}),
      materialContext: Color(0xFF{s[2]}),
      materialContainer: Color(0xFF{s[3]}),
    ),
    lightConvergence: Color(0xFF{s[4]}),
  );"""
    )
(out / "harmonies.dartfrag").write_text(
    "\n\n".join(harmony_blocks) + "\n", encoding="utf-8"
)

chrome_blocks = []
for name in order:
    c = chrome[name]
    did = dart_id(name)
    is_dark = chrome_mandated[name][2] == "dark"
    chrome_blocks.append(
        f"""  static const {did} = HarmonyChromePalette(
    dominant: Color(0xFF{c['dominant']}),
    dominantDeep: Color(0xFF{c['dominantDeep']}),
    selectionAccent: Color(0xFF{c['selectionAccent']}),
    selectionSoft: Color(0xFF{c['selectionSoft']}),
    focusAccent: Color(0xFF{c['focusAccent']}),
    neutralSurface: Color(0xFF{c['neutralSurface']}),
    card: Color(0xFF{c['card']}),
    outline: Color(0xFF{c['outline']}),
    mutedText: Color(0xFF{c['mutedText']}),
    chipFill: Color(0xFF{c['chipFill']}),
    selectedRow: Color(0xFF{c['selectedRow']}),
    navUnselected: Color(0xFF{c['navUnselected']}),
    onDominant: Color(0xFF{c['onDominant']}),
    bodyText: Color(0xFF{c['bodyText']}),
    treeGuide: Color(0xFF{c['treeGuide']}),
    isDark: {str(is_dark).lower()},
  );"""
    )
(out / "chrome.dartfrag").write_text(
    "\n\n".join(chrome_blocks) + "\n", encoding="utf-8"
)

(out / "all.txt").write_text(
    ",\n    ".join(dart_id(n) for n in order) + "\n", encoding="utf-8"
)
(out / "byid.txt").write_text(
    "\n".join(
        f"    ChromaticHarmonyId.{dart_id(n)} => {dart_id(n)}," for n in order
    )
    + "\n",
    encoding="utf-8",
)
(out / "chromeby.txt").write_text(
    "\n".join(
        f"    ChromaticHarmonyId.{dart_id(n)} => {dart_id(n)}," for n in order
    )
    + "\n",
    encoding="utf-8",
)

print("wrote", out)
print("count", len(order))
