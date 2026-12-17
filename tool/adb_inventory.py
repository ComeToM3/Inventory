#!/usr/bin/env python3
"""Operational ADB helpers scoped to Inventory only (V4-REF-03 / C1).

Guarantees (effective behaviour):
- Package id is fixed: io.github.cometom3.inventory (never invented).
- Device is resolved from `adb devices` (or -s); never assumed silently.
- Injections run only if Inventory is already in the foreground.
- On missing foreground: the requested injection is **cancelled permanently**.
  An optional bring-to-front recovery does **not** execute the cancelled gesture.
- `ensure` brings Inventory to front without force-stop (preserves process/state).
- `restart` force-stops Inventory then starts it (voluntary cold start).
- APK install refuses packages that are not Inventory.
- Focus checks are a gate, not an absolute isolation of `adb input`.

Exit codes:
  0  interaction success (requested action done; Inventory still foreground when applicable)
  1  device / usage error
  2  Inventory not in foreground (focus query)
  3  foreground recovery failed
  4  focus lost after an executed interaction
  5  refused by policy (e.g. BACK without --allow-back)
  6  interaction cancelled (not foreground before inject); recovery may still be ok
  7  APK identity rejected / unverifiable
"""

from __future__ import annotations

import argparse
import os
import re
import shutil
import subprocess
import sys
import time
import zipfile
from pathlib import Path

PKG = "io.github.cometom3.inventory"
ACTIVITY = f"{PKG}/.MainActivity"
FOCUS_RE = re.compile(r"mCurrentFocus=Window\{[^ ]+ u0 ([^\s}]+)")
BADGING_PKG_RE = re.compile(r"package: name='([^']+)'")

def _find_adb() -> str:
    env = os.environ.get("ADB")
    if env and Path(env).exists():
        return env
    which = shutil.which("adb")
    if which:
        return which
    candidates = [
        Path(os.environ.get("LOCALAPPDATA", ""))
        / "Android"
        / "Sdk"
        / "platform-tools"
        / "adb.exe",
        Path(os.environ.get("ANDROID_HOME", "")) / "platform-tools" / "adb.exe",
        Path(os.environ.get("ANDROID_SDK_ROOT", "")) / "platform-tools" / "adb.exe",
        Path(r"C:\Users\ComeToM3\AppData\Local\Android\Sdk\platform-tools\adb.exe"),
    ]
    for c in candidates:
        if c.is_file():
            return str(c)
    sys.exit("adb not found — set ADB or install Android platform-tools")


def _run(
    adb: str,
    serial: str | None,
    *args: str,
    check: bool = True,
) -> subprocess.CompletedProcess[str]:
    cmd = [adb]
    if serial:
        cmd.extend(["-s", serial])
    cmd.extend(args)
    return subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        check=check,
    )


def _list_devices(adb: str) -> list[str]:
    out = _run(adb, None, "devices", "-l").stdout.splitlines()
    serials: list[str] = []
    for line in out[1:]:
        line = line.strip()
        if not line:
            continue
        parts = line.split()
        # `adb devices -l` → "<serial> device product:…"; plain → "<serial>\tdevice"
        if len(parts) >= 2 and parts[1] == "device":
            serials.append(parts[0])
    return serials


def _resolve_serial(adb: str, requested: str | None) -> str:
    serials = _list_devices(adb)
    if requested:
        if requested not in serials:
            sys.exit(
                f"device {requested!r} not connected — available: {serials or '(none)'}"
            )
        return requested
    if len(serials) == 1:
        return serials[0]
    if not serials:
        sys.exit("no adb device connected")
    sys.exit(
        "multiple devices — pass -s <serial> explicitly: " + ", ".join(serials)
    )


def _focus_line(adb: str, serial: str) -> str:
    out = _run(adb, serial, "shell", "dumpsys", "window").stdout
    for line in out.splitlines():
        if "mCurrentFocus=" in line:
            return line.strip()
    return ""


def _focus_token(adb: str, serial: str) -> str | None:
    line = _focus_line(adb, serial)
    m = FOCUS_RE.search(line)
    return m.group(1) if m else None


def _focus_package(adb: str, serial: str) -> str | None:
    token = _focus_token(adb, serial)
    if not token:
        return None
    if "/" in token:
        return token.split("/", 1)[0]
    return token


def _inventory_in_foreground(adb: str, serial: str) -> bool:
    pkg = _focus_package(adb, serial)
    return pkg == PKG


def _emit(result: str, **fields: str) -> None:
    parts = [f"RESULT={result}"]
    parts.extend(f"{k}={v}" for k, v in fields.items())
    print(" ".join(parts))


def cmd_devices(adb: str, _serial: str | None) -> int:
    serials = _list_devices(adb)
    for s in serials:
        print(s)
    if not serials:
        print("(none)", file=sys.stderr)
        return 1
    return 0


def cmd_focus(adb: str, serial: str) -> int:
    line = _focus_line(adb, serial)
    pkg = _focus_package(adb, serial)
    token = _focus_token(adb, serial)
    print(line or "(no mCurrentFocus)")
    print(f"package={pkg or '(unknown)'}")
    print(f"token={token or '(unknown)'}")
    fg = pkg == PKG
    print(f"inventory_fg={'yes' if fg else 'no'}")
    if fg:
        _emit("success", action="focus")
        return 0
    _emit("focus_absent", action="focus", package=pkg or "unknown")
    return 2


def _start_activity(adb: str, serial: str, *, force_stop: bool) -> int:
    """Start Inventory MainActivity. force_stop=True = voluntary cold restart."""
    if force_stop:
        _run(adb, serial, "shell", "am", "force-stop", PKG, check=False)
        time.sleep(0.4)
    proc = _run(
        adb,
        serial,
        "shell",
        "am",
        "start",
        "-W",
        "-n",
        ACTIVITY,
        check=False,
    )
    if proc.stdout:
        sys.stdout.write(proc.stdout)
    if proc.stderr:
        sys.stderr.write(proc.stderr)
    time.sleep(0.8)
    if not _inventory_in_foreground(adb, serial):
        _emit(
            "recovery_failed",
            action="restart" if force_stop else "ensure",
            focus=_focus_line(adb, serial) or "none",
        )
        return 3
    _emit(
        "success",
        action="restart" if force_stop else "ensure",
        mode="cold" if force_stop else "bring_to_front",
    )
    return 0 if proc.returncode == 0 else proc.returncode


def cmd_ensure(adb: str, serial: str) -> int:
    """Bring Inventory to foreground without force-stop (preserve process/state)."""
    if _inventory_in_foreground(adb, serial):
        _emit("success", action="ensure", mode="already_foreground")
        return 0
    print(
        "Inventory not foreground — bring-to-front (no force-stop)",
        file=sys.stderr,
    )
    return _start_activity(adb, serial, force_stop=False)


def cmd_restart(adb: str, serial: str) -> int:
    """Voluntary cold start: force-stop Inventory only, then start."""
    print("Cold restart Inventory (force-stop + start)", file=sys.stderr)
    return _start_activity(adb, serial, force_stop=True)


def cmd_launch(adb: str, serial: str) -> int:
    """Alias of restart (explicit cold start). Prefer `ensure` to preserve context."""
    return cmd_restart(adb, serial)


def _cancel_injection_for_missing_fg(
    adb: str,
    serial: str,
    action: str,
    *,
    attempt_recovery: bool,
) -> int:
    """Cancel the requested injection. Never execute it after recovery."""
    focus = _focus_line(adb, serial) or "none"
    pkg = _focus_package(adb, serial) or "unknown"
    print(
        f"CANCELLED: {action} not executed — Inventory not in foreground",
        file=sys.stderr,
    )
    print(f"focus: {focus}", file=sys.stderr)

    recovery = "skipped"
    if attempt_recovery:
        # Bring-to-front only — do not force-stop; do not run the cancelled gesture.
        rc = _start_activity(adb, serial, force_stop=False)
        if rc == 0 and _inventory_in_foreground(adb, serial):
            recovery = "ok"
            print(
                "FOREGROUND_RECOVERED: Inventory brought to front — "
                "re-qualify the screen before issuing a new gesture",
                file=sys.stderr,
            )
        else:
            recovery = "failed"
            print(
                "FOREGROUND_RECOVERY_FAILED: stop intervention",
                file=sys.stderr,
            )
            _emit(
                "cancelled",
                action=action,
                reason="focus_absent",
                recovery=recovery,
                package=pkg,
            )
            return 3

    _emit(
        "cancelled",
        action=action,
        reason="focus_absent",
        recovery=recovery,
        package=pkg,
    )
    # Interaction remains cancelled even when recovery=ok.
    return 6


def _require_fg_for_injection(adb: str, serial: str, action: str) -> None:
    """Abort with exit 6 if Inventory is not foreground. Does not run `action`."""
    if _inventory_in_foreground(adb, serial):
        return
    raise SystemExit(_cancel_injection_for_missing_fg(
        adb, serial, action, attempt_recovery=True
    ))


def _after_injection_focus(adb: str, serial: str, action: str) -> int:
    if _inventory_in_foreground(adb, serial):
        _emit("success", action=action)
        return 0
    print(f"FOCUS_LOST_AFTER: {action} was sent but focus left Inventory", file=sys.stderr)
    # Recover process without claiming the interaction succeeded.
    rc = _start_activity(adb, serial, force_stop=False)
    recovery = "ok" if rc == 0 else "failed"
    _emit(
        "focus_lost_after",
        action=action,
        recovery=recovery,
    )
    return 4


def cmd_tap(adb: str, serial: str, x: int, y: int) -> int:
    _require_fg_for_injection(adb, serial, "tap")
    _run(adb, serial, "shell", "input", "tap", str(x), str(y))
    return _after_injection_focus(adb, serial, "tap")


def cmd_swipe(
    adb: str,
    serial: str,
    x1: int,
    y1: int,
    x2: int,
    y2: int,
    duration_ms: int,
) -> int:
    _require_fg_for_injection(adb, serial, "swipe")
    _run(
        adb,
        serial,
        "shell",
        "input",
        "swipe",
        str(x1),
        str(y1),
        str(x2),
        str(y2),
        str(duration_ms),
    )
    return _after_injection_focus(adb, serial, "swipe")


def cmd_back(adb: str, serial: str, allow: bool) -> int:
    if not allow:
        print(
            "REFUSED: KEYCODE_BACK requires --allow-back "
            "(only when an Inventory overlay must be dismissed)",
            file=sys.stderr,
        )
        _emit("refused", action="back", reason="allow_back_required")
        return 5
    _require_fg_for_injection(adb, serial, "back")
    _run(adb, serial, "shell", "input", "keyevent", "KEYCODE_BACK")
    # BACK may leave Inventory by design (e.g. leave a sheet). Still report clearly.
    return _after_injection_focus(adb, serial, "back")


def _find_aapt() -> str | None:
    for name in ("aapt", "aapt.exe", "aapt2", "aapt2.exe"):
        which = shutil.which(name)
        if which:
            return which
    base_candidates = [
        Path(os.environ.get("LOCALAPPDATA", "")) / "Android" / "Sdk" / "build-tools",
        Path(os.environ.get("ANDROID_HOME", "")) / "build-tools",
        Path(os.environ.get("ANDROID_SDK_ROOT", "")) / "build-tools",
    ]
    for base in base_candidates:
        if not base.is_dir():
            continue
        versions = sorted(base.iterdir(), reverse=True)
        for ver in versions:
            for exe in ("aapt.exe", "aapt", "aapt2.exe", "aapt2"):
                cand = ver / exe
                if cand.is_file():
                    return str(cand)
    return None


def _apk_package_name(apk: Path) -> str | None:
    aapt = _find_aapt()
    if aapt:
        proc = subprocess.run(
            [aapt, "dump", "badging", str(apk)],
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )
        # aapt2 uses "dump badging" similarly when invoked as aapt2
        if proc.returncode != 0 and Path(aapt).name.startswith("aapt2"):
            proc = subprocess.run(
                [aapt, "dump", "badging", str(apk)],
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                check=False,
            )
        m = BADGING_PKG_RE.search(proc.stdout)
        if m:
            return m.group(1)
    # Fallback: binary scan of APK for the known package string in a package: name= context.
    try:
        with zipfile.ZipFile(apk) as zf:
            # Prefer binary XML manifest presence + unique package marker.
            if "AndroidManifest.xml" not in zf.namelist():
                return None
            raw = zf.read("AndroidManifest.xml")
    except (OSError, zipfile.BadZipFile):
        return None
    # Compiled binary manifest: package appears as UTF-16LE or UTF-8 fragments.
    marker = PKG.encode("utf-8")
    marker16 = PKG.encode("utf-16le")
    if marker not in raw and marker16 not in raw:
        return None
    # Without aapt we can only affirm the Inventory package string is present —
    # refuse if another common inventory-like false id also appears alone? Require PKG.
    return PKG


def cmd_install(adb: str, serial: str, apk: Path) -> int:
    if not apk.is_file():
        print(f"REFUSED: apk not found: {apk}", file=sys.stderr)
        _emit("refused", action="install", reason="missing_apk")
        return 7
    pkg_name = _apk_package_name(apk)
    if pkg_name is None:
        print(
            "REFUSED: cannot verify APK package identity with certainty",
            file=sys.stderr,
        )
        _emit("refused", action="install", reason="identity_unverifiable")
        return 7
    if pkg_name != PKG:
        print(
            f"REFUSED: APK package {pkg_name!r} is not Inventory ({PKG})",
            file=sys.stderr,
        )
        _emit(
            "refused",
            action="install",
            reason="wrong_package",
            package=pkg_name,
        )
        return 7
    print(f"APK identity ok: {pkg_name}", file=sys.stderr)
    proc = _run(adb, serial, "install", "-r", str(apk), check=False)
    if proc.stdout:
        sys.stdout.write(proc.stdout)
    if proc.stderr:
        sys.stderr.write(proc.stderr)
    if proc.returncode == 0:
        _emit("success", action="install", package=pkg_name)
    else:
        _emit("failed", action="install", package=pkg_name)
    return proc.returncode


def cmd_version(adb: str, serial: str) -> int:
    out = _run(adb, serial, "shell", "dumpsys", "package", PKG).stdout
    found = False
    for key in ("versionCode=", "versionName=", "firstInstallTime=", "lastUpdateTime="):
        for line in out.splitlines():
            if key in line:
                print(line.strip())
                found = True
                break
    if not found:
        _emit("refused", action="version", reason="package_not_installed")
        return 7
    _emit("success", action="version", package=PKG)
    return 0


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Inventory-only ADB operations (V4-REF-03-C1)"
    )
    parser.add_argument(
        "-s",
        "--serial",
        default=os.environ.get("ANDROID_SERIAL"),
        help="adb serial (default: sole connected device or ANDROID_SERIAL)",
    )
    sub = parser.add_subparsers(dest="cmd", required=True)

    sub.add_parser("devices", help="list connected device serials")
    sub.add_parser("focus", help="print current focus; exit 2 if not Inventory")
    sub.add_parser(
        "ensure",
        help="bring Inventory to foreground without force-stop (preserve state)",
    )
    sub.add_parser(
        "restart",
        help="voluntary cold start: force-stop Inventory then am start -W",
    )
    sub.add_parser(
        "launch",
        help="alias of restart (cold start); prefer ensure to preserve context",
    )
    sub.add_parser("version", help="print installed Inventory version fields")

    p_tap = sub.add_parser("tap", help="tap only if Inventory already foreground")
    p_tap.add_argument("x", type=int)
    p_tap.add_argument("y", type=int)

    p_swipe = sub.add_parser("swipe", help="swipe only if Inventory already foreground")
    p_swipe.add_argument("x1", type=int)
    p_swipe.add_argument("y1", type=int)
    p_swipe.add_argument("x2", type=int)
    p_swipe.add_argument("y2", type=int)
    p_swipe.add_argument("duration_ms", type=int, nargs="?", default=300)

    p_back = sub.add_parser("back", help="KEYCODE_BACK (refused unless --allow-back)")
    p_back.add_argument(
        "--allow-back",
        action="store_true",
        help="explicitly authorize BACK while Inventory is foreground",
    )

    p_install = sub.add_parser(
        "install",
        help="adb install -r after verifying APK package == Inventory",
    )
    p_install.add_argument("apk", type=Path)

    args = parser.parse_args(argv)
    adb = _find_adb()

    if args.cmd == "devices":
        return cmd_devices(adb, None)

    # Policy refusal that does not need a device / foreign interaction.
    if args.cmd == "back" and not args.allow_back:
        return cmd_back(adb, "unused", allow=False)

    # Install identity gate can run before device connect fails obscurely —
    # still requires device for the actual install; verify APK first locally.
    if args.cmd == "install":
        serial = _resolve_serial(adb, args.serial)
        return cmd_install(adb, serial, args.apk)

    serial = _resolve_serial(adb, args.serial)

    if args.cmd == "focus":
        return cmd_focus(adb, serial)
    if args.cmd == "ensure":
        return cmd_ensure(adb, serial)
    if args.cmd == "restart":
        return cmd_restart(adb, serial)
    if args.cmd == "launch":
        return cmd_launch(adb, serial)
    if args.cmd == "version":
        return cmd_version(adb, serial)
    if args.cmd == "tap":
        return cmd_tap(adb, serial, args.x, args.y)
    if args.cmd == "swipe":
        return cmd_swipe(
            adb, serial, args.x1, args.y1, args.x2, args.y2, args.duration_ms
        )
    if args.cmd == "back":
        return cmd_back(adb, serial, args.allow_back)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
