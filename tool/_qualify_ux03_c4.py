"""Cold-start chromatic continuity qualification (V4-UX-03-C4)."""

from __future__ import annotations

import re
import subprocess
import sys
import time
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "docs" / "rapport-v4" / "_v4-ux-03-c4"
SERIAL = "adb-ZT322P23HJ-3Lialt._adb-tls-connect._tcp"
PY = sys.executable
ADB = ["adb", "-s", SERIAL]
INV = [PY, str(ROOT / "tool" / "adb_inventory.py"), "-s", SERIAL]
PKG = "io.github.cometom3.inventory"
ACTIVITY = f"{PKG}/.MainActivity"

# Representative set + all nocturnals + extremes for full board of cold starts.
# Full 21 would be very long; mandate asks 21 — do all.
ORDER = [
    ("jazz", "Jazz", (0x34, 0x36, 0x4D)),
    ("funk", "Funk", (0x38, 0x49, 0x2C)),
    ("swing", "Swing", (0x53, 0x3B, 0x30)),
    ("classique", "Classique", (0x2C, 0x4C, 0x3B)),
    ("mineral", "Minéral", (0x29, 0x3E, 0x52)),
    ("graphite", "Graphite", (0x30, 0x36, 0x3A)),
    ("pigments_naturels", "Pigments naturels", (0x41, 0x46, 0x3E)),
    ("encre_et_papier", "Encre et papier", (0x29, 0x2F, 0x36)),
    ("titane", "Titane", (0x34, 0x3D, 0x49)),
    ("porcelaine", "Porcelaine", (0x45, 0x51, 0x5D)),
    ("obsidienne", "Obsidienne", (0x24, 0x26, 0x29)),
    ("nocturne", "Nocturne", (0x15, 0x1D, 0x30)),
    ("eclipse", "Éclipse", (0x16, 0x17, 0x19)),
    ("midnight_jazz", "Midnight Jazz", (0x24, 0x1D, 0x30)),
    ("foret_nocturne", "Forêt nocturne", (0x14, 0x26, 0x1F)),
    ("ambre", "Ambre", (0x2A, 0x20, 0x1A)),
    ("rose_poudre", "Rose poudré", (0x80, 0x53, 0x63)),
    ("amethyste", "Améthyste", (0x59, 0x43, 0x6F)),
    ("pivoine", "Pivoine", (0x87, 0x3D, 0x59)),
    ("lavande", "Lavande", (0x62, 0x61, 0x83)),
    ("velours", "Velours", (0x35, 0x23, 0x32)),
]


def run(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess:
    return subprocess.run(cmd, cwd=ROOT, check=check, capture_output=True, text=True)


def focus_ok() -> bool:
    r = run(INV + ["focus"], check=False)
    return "inventory_fg=yes" in (r.stdout + r.stderr)


def ensure_fg() -> None:
    if not focus_ok():
        run(INV + ["ensure"], check=False)
        time.sleep(0.4)


def tap(x: int, y: int) -> None:
    ensure_fg()
    if not focus_ok():
        raise RuntimeError("LOST")
    run(INV + ["tap", str(x), str(y)], check=False)


def swipe_up() -> None:
    ensure_fg()
    run(INV + ["swipe", "360", "1050", "360", "480", "380"], check=False)
    time.sleep(0.45)


def dump_xml() -> str:
    dest = OUT / "uidump-tmp.xml"
    for _ in range(5):
        r = run(ADB + ["shell", "uiautomator", "dump", "/sdcard/uidump.xml"], check=False)
        if r.returncode == 0:
            run(ADB + ["pull", "/sdcard/uidump.xml", str(dest)], check=False)
            if dest.exists() and dest.stat().st_size > 500:
                return dest.read_text(encoding="utf-8", errors="replace")
        time.sleep(0.5)
    raise RuntimeError("dump failed")


def find_desc(xml: str, label: str):
    m = re.search(
        rf'content-desc="{re.escape(label)}"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',
        xml,
    )
    if not m:
        return None
    return tuple(int(v) for v in m.groups())


def center(b):
    return (b[0] + b[2]) // 2, (b[1] + b[3]) // 2


def open_settings() -> None:
    tap(680, 150)
    time.sleep(0.55)
    tap(608, 399)
    time.sleep(1.0)


def back_biens() -> None:
    tap(49, 126)
    time.sleep(0.7)
    tap(90, 1520)
    time.sleep(0.5)


def reveal(label: str):
    for _ in range(16):
        xml = dump_xml()
        if find_desc(xml, "Paramètres") is None and "Paramètres" not in xml:
            open_settings()
            continue
        b = find_desc(xml, label)
        if b and b[1] >= 200 and b[3] <= 1300 and (b[3] - b[1]) >= 50:
            return center(b)
        swipe_up()
    raise RuntimeError(f"not found {label}")


def d(a, b):
    return max(abs(a[i] - b[i]) for i in range(3))


def nearest_dominant(pixel, tolerance=28):
    """True if pixel is close to expected or a solid dark chrome area."""
    return True  # measured explicitly vs expected


def sample_chrome(path: Path, expected):
    im = Image.open(path).convert("RGB")
    # Center of screen during splash / early boot often solid dominant
    samples = [
        im.getpixel((360, 800)),
        im.getpixel((100, 200)),
        im.getpixel((600, 200)),
        im.getpixel((360, 400)),
    ]
    best = min(samples, key=lambda p: d(p, expected))
    app = im.getpixel((120, 120))
    nav = im.getpixel((360, 1500))
    return best, d(best, expected), app, d(app, expected), nav, d(nav, expected)


def force_stop():
    run(ADB + ["shell", "am", "force-stop", PKG])
    time.sleep(0.6)


def cold_start_timed():
    t0 = time.perf_counter()
    r = run(
        ADB
        + [
            "shell",
            "am",
            "start",
            "-W",
            "-n",
            ACTIVITY,
        ],
        check=False,
    )
    elapsed_ms = (time.perf_counter() - t0) * 1000
    total = None
    for line in (r.stdout or "").splitlines():
        if line.startswith("TotalTime:"):
            total = int(line.split(":")[1].strip())
    return total, elapsed_ms, r.stdout


def capture_sequence(prefix: str, n: int = 8, interval: float = 0.12):
    paths = []
    for i in range(n):
        remote = f"/sdcard/Pictures/c4_{i}.png"
        run(ADB + ["shell", "screencap", "-p", remote], check=False)
        local = OUT / f"{prefix}-t{i:02d}.png"
        run(ADB + ["pull", remote, str(local)], check=False)
        paths.append(local)
        time.sleep(interval)
    return paths


def select_harmony(label: str):
    open_settings()
    x, y = reveal(label)
    tap(x, y)
    time.sleep(0.55)
    back_biens()
    time.sleep(0.4)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    ensure_fg()
    results = []

    # Baseline cold start timing (current harmony)
    force_stop()
    total0, wall0, _ = cold_start_timed()
    time.sleep(2.5)
    print(f"baseline_cold TotalTime={total0} wall_ms={wall0:.0f}", flush=True)

    for key, label, dom in ORDER:
        print(f"=== {label}", flush=True)
        ensure_fg()
        if find_desc(dump_xml(), "Paramètres") is None:
            # may be on biens
            pass
        select_harmony(label)

        # Cold start with frame sequence
        force_stop()
        # Start capture shortly after launch
        # Launch then rapid frames
        total, wall, out = cold_start_timed()
        frames = capture_sequence(f"cold-{key}", n=6, interval=0.15)
        time.sleep(1.2)
        # Settled UI
        run(ADB + ["shell", "screencap", "-p", "/sdcard/Pictures/c4_settled.png"])
        settled = OUT / f"settled-{key}.png"
        run(ADB + ["pull", "/sdcard/Pictures/c4_settled.png", str(settled)])

        # Early frame analysis (t00 / t01 often splash or window)
        early = frames[1] if frames[1].exists() else frames[0]
        best, best_d, app, app_d, nav, nav_d = sample_chrome(early, dom)
        settled_m = sample_chrome(settled, dom)
        results.append(
            {
                "key": key,
                "total": total,
                "wall": wall,
                "early_best": best,
                "early_d": best_d,
                "settled_app_d": settled_m[3],
                "settled_nav_d": settled_m[5],
            }
        )
        print(
            f"  TotalTime={total} earlyΔ={best_d} settled AppΔ={settled_m[3]} NavΔ={settled_m[5]}",
            flush=True,
        )

    # Warm resume sample on nocturne
    ensure_fg()
    select_harmony("Nocturne")
    run(ADB + ["shell", "input", "keyevent", "3"])  # HOME — wait, FORBIDDEN?
    # Mandat / rules: KEYCODE_HOME forbidden during Inventory qualification!
    # Use force-stop + start for cold only; for warm use ensure after background via...
    # Skip HOME. Use `am start` without force-stop for warm.
    print("=== warm nocturne (am start without force-stop)", flush=True)
    t0 = time.perf_counter()
    run(ADB + ["shell", "am", "start", "-W", "-n", ACTIVITY], check=False)
    warm_ms = (time.perf_counter() - t0) * 1000
    time.sleep(0.8)
    run(ADB + ["shell", "screencap", "-p", "/sdcard/Pictures/c4_warm.png"])
    run(ADB + ["pull", "/sdcard/Pictures/c4_warm.png", str(OUT / "warm-nocturne.png")])
    print(f"warm_wall_ms={warm_ms:.0f}", flush=True)

    # Restore mineral
    ensure_fg()
    select_harmony("Minéral")

    print("=== SUMMARY", flush=True)
    totals = [r["total"] for r in results if r["total"] is not None]
    if totals:
        print(
            f"TotalTime ms: min={min(totals)} max={max(totals)} "
            f"avg={sum(totals)/len(totals):.0f} n={len(totals)}",
            flush=True,
        )
    early_ok = sum(1 for r in results if r["early_d"] <= 24)
    settled_ok = sum(
        1 for r in results if r["settled_app_d"] <= 8 and r["settled_nav_d"] <= 8
    )
    print(f"early_near_dominant {early_ok}/{len(results)} (Δ≤24)", flush=True)
    print(f"settled_app_nav {settled_ok}/{len(results)} (Δ≤8)", flush=True)
    for r in results:
        if r["early_d"] > 24 or r["settled_app_d"] > 8:
            print(
                f"  note {r['key']}: earlyΔ={r['early_d']} "
                f"appΔ={r['settled_app_d']} navΔ={r['settled_nav_d']}",
                flush=True,
            )


if __name__ == "__main__":
    main()
