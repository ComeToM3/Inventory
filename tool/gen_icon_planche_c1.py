#!/usr/bin/env python3
"""Génère la planche HTML de validation v4-09-c1 (local, sans réseau)."""

from __future__ import annotations

import re
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
OVERRIDES = ROOT / "lib/core/icons/inventory_icon_overrides.dart"
CATALOG = ROOT / "lib/core/icons/inventory_icon_catalog.dart"
OUT_DIR = qualification_path(ROOT / "docs/rapport-v4/_v4-09-c1")
OUT_HTML = OUT_DIR / "planche-glyphes-remplaces.html"
OUT_STATS = OUT_DIR / "comptage-representations.txt"


def parse_overrides() -> list[tuple[str, str, str]]:
    text = OVERRIDES.read_text(encoding="utf-8")
    rows: list[tuple[str, str, str]] = []
    for m in re.finditer(
        r"'([a-z0-9_]+)':\s*_ph\('([^']+)'\)|'([a-z0-9_]+)':\s*_orig\('([^']+)'\)",
        text,
    ):
        if m.group(1):
            rows.append((m.group(1), "phosphor", f"assets/icons/phosphor/{m.group(2)}"))
        else:
            rows.append((m.group(3), "original", f"assets/icons/original/{m.group(4)}"))
    rows.sort(key=lambda r: r[0])
    return rows


def count_material_distinct() -> tuple[int, int]:
    text = CATALOG.read_text(encoding="utf-8")
    keys = re.findall(r"'([a-z0-9_]+)':\s*Icons\.", text)
    icons = re.findall(r"Icons\.([A-Za-z0-9_]+)", text)
    # Filtrer genericFor switch
    material_map = dict(zip(keys, icons[: len(keys)]))
    return len(material_map), len(set(material_map.values()))


def inline_svg(rel: str) -> str:
    path = ROOT / rel
    raw = path.read_text(encoding="utf-8")
    # Neutraliser fill pour teinte Inventory via CSS currentColor
    raw = re.sub(r'\sfill="(?!none)[^"]*"', ' fill="currentColor"', raw)
    raw = re.sub(r"\sfill='(?!none)[^']*'", " fill='currentColor'", raw)
    if "fill=" not in raw and "<svg" in raw:
        raw = raw.replace("<svg", '<svg fill="currentColor"', 1)
    return raw


def main() -> None:
    rows = parse_overrides()
    cat_keys, mat_distinct_before_override = count_material_distinct()
    override_keys = {r[0] for r in rows}
    phosphor = sum(1 for r in rows if r[1] == "phosphor")
    original = sum(1 for r in rows if r[1] == "original")
    assets = {r[2] for r in rows}

    # Représentations distinctes après hybride :
    # Material restants (clés non overridées) + SVG uniques
    text = CATALOG.read_text(encoding="utf-8")
    material_pairs = re.findall(r"'([a-z0-9_]+)':\s*Icons\.([A-Za-z0-9_]+)", text)
    remaining_material = {
        icon for key, icon in material_pairs if key not in override_keys
    }
    distinct_after = len(remaining_material) + len(assets)

    cells = []
    for key, origin, rel in rows:
        badge = "P" if origin == "phosphor" else "O"
        cells.append(
            f'<figure class="cell" data-origin="{origin}">'
            f'<div class="glyph">{inline_svg(rel)}</div>'
            f"<figcaption>{key}<span>{badge}</span></figcaption>"
            f"</figure>"
        )

    html = f"""<!DOCTYPE html>
<html lang="fr">
<head>
<meta charset="utf-8"/>
<title>Inventory — planche qualitative icônes (v4-09-c1)</title>
<style>
  :root {{ --ink: #1F4E4A; --muted: #5a6b69; --bg: #f7f8f7; }}
  body {{ margin: 0; font-family: "Segoe UI", system-ui, sans-serif; background: var(--bg); color: #122; }}
  header {{ padding: 20px 24px 8px; }}
  h1 {{ margin: 0 0 6px; font-size: 20px; }}
  p {{ margin: 0; color: var(--muted); font-size: 13px; }}
  .grid {{ display: grid; grid-template-columns: repeat(auto-fill, minmax(120px, 1fr)); gap: 12px; padding: 16px 24px 32px; }}
  .cell {{ margin: 0; background: #fff; border: 1px solid #e2e8e6; border-radius: 10px; padding: 14px 8px 10px; text-align: center; }}
  .glyph {{ color: var(--ink); height: 36px; display: grid; place-items: center; }}
  .glyph svg {{ width: 28px; height: 28px; }}
  figcaption {{ margin-top: 8px; font-size: 11px; line-height: 1.25; word-break: break-word; }}
  figcaption span {{ display: block; color: var(--muted); font-size: 10px; margin-top: 2px; }}
  .legend {{ padding: 0 24px 24px; font-size: 12px; color: var(--muted); }}
</style>
</head>
<body>
<header>
  <h1>Inventory — planche qualitative icônes (v4-09-c1)</h1>
  <p>{len(rows)} remplacements affichés · P = Phosphor Light · O = original Inventory · teinte #1F4E4A · 28px</p>
</header>
<section class="grid">
{"".join(cells)}
</section>
<p class="legend">Fichiers source relatifs au dépôt ; rendu 100 % local. Ouvrir ce fichier dans un navigateur.</p>
</body>
</html>
"""
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    OUT_HTML.write_text(html, encoding="utf-8")

    stats = f"""v4-09-c1 — comptage représentations
catalogue_keys={cat_keys}
material_icondata_distinct_in_map={mat_distinct_before_override}
overrides_total={len(rows)}
overrides_phosphor={phosphor}
overrides_original={original}
override_assets_distinct={len(assets)}
remaining_material_icondata_distinct={len(remaining_material)}
distinct_graphics_after_hybrid={distinct_after}
"""
    OUT_STATS.write_text(stats, encoding="utf-8")
    print(stats)
    print(f"wrote {OUT_HTML}")


if __name__ == "__main__":
    main()
