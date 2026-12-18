#!/usr/bin/env python3
"""V4-UX-04 comparative captures — Inventory only (adb_inventory gates)."""

from __future__ import annotations

import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
ANNEX = ROOT / "docs" / "rapport-v4" / "_v4-ux-04"
ADB_PY = ROOT / "tool" / "adb_inventory.py"

TABS = {
    "biens": (90, 1500),
    "stock": (270, 1500),
    "acheter": (450, 1500),
    "actions": (630, 1500),
}


def run(cmd: list[str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8")


def adb_inv(*args: str) -> subprocess.CompletedProcess[str]:
    return run([sys.executable, str(ADB_PY), *args])


def ensure_fg() -> None:
    r = adb_inv("ensure")
    if r.returncode != 0:
        raise SystemExit(f"ensure failed: {r.stdout}\n{r.stderr}")
    f = adb_inv("focus")
    if "inventory_fg=yes" not in (f.stdout + f.stderr):
        raise SystemExit(f"not foreground: {f.stdout}")


def tap(x: int, y: int) -> None:
    ensure_fg()
    r = adb_inv("tap", str(x), str(y))
    if r.returncode != 0:
        raise SystemExit(f"tap cancelled/failed ({x},{y}): {r.stdout}\n{r.stderr}")
    time.sleep(0.9)


def screencap(name: str) -> Path:
    ensure_fg()
    remote = f"/sdcard/{name}.png"
    local = ANNEX / f"{name}.png"
    run(["adb", "shell", "screencap", "-p", remote])
    run(["adb", "pull", remote, str(local)])
    run(["adb", "shell", "rm", remote])
    print(f"captured {local.name}")
    return local


def main() -> None:
    ANNEX.mkdir(parents=True, exist_ok=True)
    ensure_fg()
    time.sleep(1.5)
    for key, (x, y) in TABS.items():
        tap(x, y)
        screencap(f"space-{key}")
    # Return to Biens
    tap(*TABS["biens"])
    screencap("space-biens-return")
    print("OK comparative spaces")


if __name__ == "__main__":
    main()
