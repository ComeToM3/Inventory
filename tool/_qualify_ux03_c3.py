"""Motorola qualification for V4-UX-03-C3 — Inventory only."""

from __future__ import annotations

import re
import subprocess
import sys
import time
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "rapport-v4" / "_v4-ux-03-c3"
SERIAL = "adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp"
PY = sys.executable
ADB = ["adb", "-s", SERIAL]
INV = [PY, str(ROOT / "tool" / "adb_inventory.py"), "-s", SERIAL]

ORDER = [
    ("jazz", "Jazz"),
    ("funk", "Funk"),
    ("swing", "Swing"),
    ("classique", "Classique"),
    ("mineral", "Minéral"),
    ("graphite", "Graphite"),
    ("pigments_naturels", "Pigments naturels"),
    ("encre_et_papier", "Encre et papier"),
    ("titane", "Titane"),
    ("porcelaine", "Porcelaine"),
    ("obsidienne", "Obsidienne"),
    ("nocturne", "Nocturne"),
    ("eclipse", "Éclipse"),
    ("midnight_jazz", "Midnight Jazz"),
    ("foret_nocturne", "Forêt nocturne"),
    ("ambre", "Ambre"),
    ("rose_poudre", "Rose poudré"),
    ("amethyste", "Améthyste"),
    ("pivoine", "Pivoine"),
    ("lavande", "Lavande"),
    ("velours", "Velours"),
]

DOMS = {
    "jazz": (0x34, 0x36, 0x4D),
    "funk": (0x38, 0x49, 0x2C),
    "swing": (0x53, 0x3B, 0x30),
    "classique": (0x2C, 0x4C, 0x3B),
    "mineral": (0x29, 0x3E, 0x52),
    "graphite": (0x30, 0x36, 0x3A),
    "pigments_naturels": (0x41, 0x46, 0x3E),
    "encre_et_papier": (0x29, 0x2F, 0x36),
    "titane": (0x34, 0x3D, 0x49),
    "porcelaine": (0x45, 0x51, 0x5D),
    "obsidienne": (0x24, 0x26, 0x29),
    "nocturne": (0x15, 0x1D, 0x30),
    "eclipse": (0x16, 0x17, 0x19),
    "midnight_jazz": (0x24, 0x1D, 0x30),
    "foret_nocturne": (0x14, 0x26, 0x1F),
    "ambre": (0x2A, 0x20, 0x1A),
    "rose_poudre": (0x80, 0x53, 0x63),
    "amethyste": (0x59, 0x43, 0x6F),
    "pivoine": (0x87, 0x3D, 0x59),
    "lavande": (0x62, 0x61, 0x83),
    "velours": (0x35, 0x23, 0x32),
}

MASTERS = {
    "jazz": (0xD6, 0xD0, 0xC5),
    "funk": (0xD4, 0xCE, 0xB9),
    "swing": (0xD6, 0xCE, 0xC2),
    "classique": (0xDD, 0xDC, 0xD4),
    "mineral": (0xD5, 0xD9, 0xDE),
    "graphite": (0xD5, 0xD7, 0xD8),
    "pigments_naturels": (0xD6, 0xD2, 0xC7),
    "encre_et_papier": (0xE2, 0xDF, 0xD6),
    "titane": (0xC9, 0xCF, 0xD4),
    "porcelaine": (0xE9, 0xE9, 0xE5),
    "obsidienne": (0xBF, 0xC2, 0xC4),
    "nocturne": (0x20, 0x2A, 0x3A),
    "eclipse": (0x25, 0x27, 0x29),
    "midnight_jazz": (0x2D, 0x29, 0x39),
    "foret_nocturne": (0x22, 0x33, 0x2B),
    "ambre": (0x35, 0x2C, 0x25),
    "rose_poudre": (0xE5, 0xD7, 0xDB),
    "amethyste": (0xDE, 0xD7, 0xE6),
    "pivoine": (0xEA, 0xD7, 0xDD),
    "lavande": (0xE0, 0xDF, 0xE9),
    "velours": (0x40, 0x30, 0x3C),
}


def run(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=ROOT, check=check, capture_output=True, text=True)


def focus_ok() -> bool:
    r = run(INV + ["focus"], check=False)
    return "inventory_fg=yes" in (r.stdout + r.stderr)


def ensure_fg() -> None:
    if not focus_ok():
        run(INV + ["ensure"], check=False)
        time.sleep(0.5)


def tap(x: int, y: int) -> None:
    ensure_fg()
    if not focus_ok():
        raise RuntimeError("LOST focus before tap")
    r = run(INV + ["tap", str(x), str(y)], check=False)
    if "REFUSED" in (r.stdout + r.stderr) or "LOST" in (r.stdout + r.stderr):
        raise RuntimeError(f"tap failed: {r.stdout} {r.stderr}")


def swipe_up() -> None:
    ensure_fg()
    run(INV + ["swipe", "360", "1050", "360", "480", "380"], check=False)
    time.sleep(0.5)


def cap(name: str) -> Path:
    ensure_fg()
    path = OUT / f"{name}.png"
    run(ADB + ["shell", "screencap", "-p", "/sdcard/Pictures/inv_c3.png"])
    run(ADB + ["pull", "/sdcard/Pictures/inv_c3.png", str(path)])
    print("cap", name, flush=True)
    return path


def open_settings() -> None:
    tap(680, 150)
    time.sleep(0.6)
    tap(608, 399)
    time.sleep(1.1)


def back_biens() -> None:
    tap(49, 126)
    time.sleep(0.75)
    tap(90, 1520)
    time.sleep(0.6)


def dump_xml() -> str:
    dest = OUT / "uidump-tmp.xml"
    for attempt in range(6):
        r = run(
            ADB + ["shell", "uiautomator", "dump", "/sdcard/uidump.xml"],
            check=False,
        )
        if r.returncode != 0:
            print(f"dump retry {attempt} rc={r.returncode}", flush=True)
            time.sleep(0.7)
            ensure_fg()
            continue
        run(ADB + ["pull", "/sdcard/uidump.xml", str(dest)], check=False)
        if dest.exists():
            text = dest.read_text(encoding="utf-8", errors="replace")
            if len(text) > 500:
                return text
        time.sleep(0.5)
    raise RuntimeError("uiautomator dump failed")


def find_desc(xml: str, label: str) -> tuple[int, int, int, int] | None:
    pat = (
        rf'content-desc="{re.escape(label)}"[^>]*'
        rf'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"'
    )
    m = re.search(pat, xml)
    if not m:
        return None
    return tuple(int(v) for v in m.groups())  # type: ignore[return-value]


def center(b: tuple[int, int, int, int]) -> tuple[int, int]:
    return (b[0] + b[2]) // 2, (b[1] + b[3]) // 2


def in_settings(xml: str) -> bool:
    return find_desc(xml, "Paramètres") is not None or "Paramètres" in xml


def reveal(label: str) -> tuple[int, int]:
    """Scroll settings until label fully tappable; return center."""
    for _ in range(16):
        xml = dump_xml()
        if not in_settings(xml):
            open_settings()
            continue
        b = find_desc(xml, label)
        if b is None:
            swipe_up()
            continue
        top, bottom = b[1], b[3]
        height = bottom - top
        if top >= 200 and bottom <= 1300 and height >= 50:
            return center(b)
        if bottom > 1280 or height < 50:
            swipe_up()
            continue
        if top < 200:
            # scroll down
            ensure_fg()
            run(INV + ["swipe", "360", "500", "360", "1000", "350"], check=False)
            time.sleep(0.45)
            continue
        swipe_up()
    raise RuntimeError(f"not found: {label}")


def d(a, b) -> int:
    return max(abs(a[i] - b[i]) for i in range(3))


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    measures: list = []
    ensure_fg()
    open_settings()
    cap("settings-selector-top")
    swipe_up()
    cap("settings-selector-mid")
    swipe_up()
    swipe_up()
    cap("settings-selector-bottom")

    # Return to Biens then settings for clean top
    back_biens()
    open_settings()

    for key, label in ORDER:
        print("===", label, flush=True)
        xml = dump_xml()
        if not in_settings(xml):
            open_settings()
        x, y = reveal(label)
        tap(x, y)
        time.sleep(0.55)
        cap(f"settings-{key}")
        back_biens()
        path = cap(f"{key}-biens")
        im = Image.open(path).convert("RGB")
        app = im.getpixel((200, 120))
        nav = im.getpixel((360, 1500))
        master = im.getpixel((30, 250))
        row = (
            key,
            app,
            d(app, DOMS[key]),
            nav,
            d(nav, DOMS[key]),
            master,
            d(master, MASTERS[key]),
        )
        measures.append(row)
        print(
            f"  Δapp={row[2]} Δnav={row[4]} Δmaster={row[6]}",
            flush=True,
        )
        # Re-enter settings for next
        open_settings()

    # Nocturnal component samples (assume nocturne last-but-not; force select)
    # After loop we are in settings with velours selected; switch to nocturne
    x, y = reveal("Nocturne")
    tap(x, y)
    time.sleep(0.45)
    back_biens()
    cap("nocturne-biens-extra")
    tap(600, 150)
    time.sleep(0.85)
    cap("nocturne-search")
    tap(49, 126)
    time.sleep(0.55)
    tap(520, 150)
    time.sleep(0.95)
    cap("nocturne-bell")
    tap(360, 1100)
    time.sleep(0.4)

    open_settings()
    x, y = reveal("Minéral")
    tap(x, y)
    time.sleep(0.4)
    back_biens()
    cap("mineral-biens-final")

    print("=== MEASURES AppBar/nav/master ===", flush=True)
    for row in measures:
        print(
            f"{row[0]}: AppBar={row[1]} Δ={row[2]} | nav={row[3]} Δ={row[4]} | "
            f"master={row[5]} Δ={row[6]}",
            flush=True,
        )

    def lum(c):
        def f(x):
            x = x / 255
            return x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4

        return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2])

    def contrast(a, b):
        L1, L2 = sorted([lum(a), lum(b)])
        return (L2 + 0.05) / (L1 + 0.05)

    print("=== contrasts white/dom ===", flush=True)
    for key, dom in DOMS.items():
        print(key, round(contrast((255, 255, 255), dom), 2), flush=True)

    got = {m[0] for m in measures}
    missing = [k for k in DOMS if k not in got]
    print("captured", len(got), "missing", missing, flush=True)
    bad = [m for m in measures if m[2] > 8 or m[4] > 8]
    print("high_delta", [(m[0], m[2], m[4], m[6]) for m in bad], flush=True)


if __name__ == "__main__":
    main()
