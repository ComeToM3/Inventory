#!/usr/bin/env python3
"""Planche graphique complète V4-09-c7 (toutes les clés catalogue)."""

from __future__ import annotations

import hashlib
import re
from collections import defaultdict
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
OUT = qualification_path(ROOT / "docs" / "rapport-v4" / "_v4-09-c7")
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
FOLDER = {"lu": "lucide", "ph": "phosphor", "ta": "tabler", "orig": "original"}


def inline_svg(path: Path) -> str:
    raw = path.read_text(encoding="utf-8")
    raw = re.sub(r'\sfill="(?!none)[^"]*"', ' fill="currentColor"', raw)
    raw = re.sub(r'\sstroke="#000"', ' stroke="currentColor"', raw)
    raw = re.sub(r"\sstroke='#000'", " stroke='currentColor'", raw)
    if "currentColor" not in raw and "<svg" in raw:
        raw = raw.replace("<svg", '<svg stroke="currentColor"', 1)
    return raw


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    pairs = re.findall(
        r"'([a-z0-9_]+)':\s*Icons\.([A-Za-z0-9_]+)",
        CATALOG.read_text(encoding="utf-8"),
    )
    ov = {
        m.group(1): (m.group(2), m.group(3))
        for m in re.finditer(
            r"'([a-z0-9_]+)':\s*_([a-z]+)\('([^']+)'\)",
            OVERRIDES.read_text(encoding="utf-8"),
        )
    }

    hashes: set[str] = set()
    cells = []
    shared_note: dict[str, int] = defaultdict(int)
    file_users: dict[str, list[str]] = defaultdict(list)

    for key, mat in pairs:
        if key in ov:
            fam, fname = ov[key]
            file_users[f"{fam}/{fname}"].append(key)

    for key, mat in pairs:
        if key in ov:
            fam, fname = ov[key]
            path = ROOT / "assets" / "icons" / FOLDER[fam] / fname
            h = hashlib.sha256(path.read_bytes()).hexdigest()
            hashes.add(h)
            nshare = len(file_users[f"{fam}/{fname}"])
            badge = {"lu": "L", "ph": "P", "ta": "T", "orig": "O"}[fam]
            share = f" ·×{nshare}" if nshare > 1 else ""
            glyph = inline_svg(path)
            cells.append(
                f'<figure class="cell" data-origin="{fam}" data-share="{nshare}">'
                f'<div class="glyph">{glyph}</div>'
                f"<figcaption>{key}<span>{badge}{share}</span></figcaption></figure>"
            )
        else:
            cells.append(
                f'<figure class="cell" data-origin="material" data-share="1">'
                f'<div class="glyph mat">{mat}</div>'
                f"<figcaption>{key}<span>M</span></figcaption></figure>"
            )

    mat_only = sum(1 for k, _ in pairs if k not in ov)
    distinct = len(hashes) + mat_only  # material IconData all unique in practice

    html = f"""<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8"/>
<title>Inventory — planche complète V4-09-c7</title>
<style>
body{{font-family:Segoe UI,sans-serif;background:#f7f8f7;margin:0;color:#1a2e2c}}
header{{padding:16px 20px;position:sticky;top:0;background:#f7f8f7ee;backdrop-filter:blur(6px);z-index:2;border-bottom:1px solid #e2e8e6}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(110px,1fr));gap:8px;padding:12px 16px 32px}}
.cell{{background:#fff;border:1px solid #e2e8e6;border-radius:8px;margin:0;padding:10px 4px;text-align:center}}
.cell[data-share]:not([data-share="1"]){{border-color:#c9b896}}
.glyph{{color:#1F4E4A;height:34px;display:grid;place-items:center}}
.glyph svg{{width:26px;height:26px}}
.glyph.mat{{font-size:9px;line-height:1.15;color:#5a6;word-break:break-all;padding:0 4px}}
figcaption{{font-size:9px;margin-top:5px;word-break:break-word}}
figcaption span{{display:inline-block;margin-left:3px;opacity:.55}}
.meta{{font-size:13px;color:#456;max-width:960px}}
</style>
</head>
<body>
<header>
<h1>Inventory — planche complète V4-09-c7</h1>
<p class="meta">{len(pairs)} clés · {len(ov)} SVG overrides · {mat_only} Material ·
{len(hashes)} contenus SVG uniques · <strong>~{distinct} représentations distinctes (hash+Material)</strong>
<br/>L=Lucide · T=Tabler · P=Phosphor · O=original · M=Material (nom IconData)
<br/>Bordure ambrée = glyphe partagé (×n). Appréciation visuelle humaine requise pour l’équivalence perçue.</p>
</header>
<section class="grid">
{''.join(cells)}
</section>
</body>
</html>
"""
    (OUT / "planche-catalogue-complet.html").write_text(html, encoding="utf-8")
    print("planche", len(cells), "distinct~", distinct)


if __name__ == "__main__":
    main()
