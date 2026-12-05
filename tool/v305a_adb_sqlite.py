"""Binary-safe inventory.sqlite pull from emulator."""
from __future__ import annotations

import hashlib
import json
import sqlite3
import subprocess
import sys
from pathlib import Path

ADB = r"C:\Users\ComeToM3\AppData\Local\Android\sdk\platform-tools\adb.exe"
DEV = "emulator-5554"
PKG = "io.github.cometom3.inventory"


def pull(dest: Path) -> Path:
    proc = subprocess.run(
        [ADB, "-s", DEV, "exec-out", "run-as", PKG, "cat", "files/inventory.sqlite"],
        capture_output=True,
        check=True,
    )
    dest.write_bytes(proc.stdout)
    return dest


def pull_media(rel: str, dest: Path) -> str:
    proc = subprocess.run(
        [ADB, "-s", DEV, "exec-out", "run-as", PKG, "cat", f"files/{rel}"],
        capture_output=True,
        check=True,
    )
    dest.write_bytes(proc.stdout)
    return hashlib.sha256(proc.stdout).hexdigest()


def snapshot(db: Path) -> dict:
    con = sqlite3.connect(db)
    con.row_factory = sqlite3.Row
    out: dict = {"counts": {}, "names_by_space": {}, "objectives": {}, "photos": [], "docs": []}
    for space in ("goods", "stock", "to_buy"):
        out["counts"][space] = dict(
            con.execute(
                "SELECT status, COUNT(*) FROM nodes WHERE space=? GROUP BY status",
                (space,),
            ).fetchall()
        )
        out["names_by_space"][space] = [
            r[0]
            for r in con.execute(
                "SELECT name FROM nodes WHERE space=? AND status='active' ORDER BY name",
                (space,),
            )
        ]
    out["objectives"] = dict(
        con.execute(
            "SELECT objective, COUNT(*) FROM nodes WHERE space='goods' AND status='active' GROUP BY objective"
        ).fetchall()
    )
    out["photos"] = [
        dict(r)
        for r in con.execute(
            "SELECT name, photo_rel_path FROM nodes WHERE photo_rel_path IS NOT NULL ORDER BY name"
        )
    ]
    out["docs"] = [
        dict(r)
        for r in con.execute(
            "SELECT display_name, rel_path, byte_size FROM node_documents ORDER BY sort_index"
        )
    ]
    out["integrity"] = con.execute("PRAGMA integrity_check").fetchone()[0]
    out["fk"] = con.execute("PRAGMA foreign_key_check").fetchall()
    out["typos"] = [
        r[0]
        for r in con.execute(
            "SELECT name FROM nodes WHERE name LIKE '%campig%' OR name LIKE '%cuchilo%' OR name LIKE '%recepteur%'"
        )
    ]
    return out


if __name__ == "__main__":
    dest = Path(sys.argv[1] if len(sys.argv) > 1 else r"C:\Users\ComeToM3\AppData\Local\Temp\inv-v305a-live.sqlite")
    pull(dest)
    print(json.dumps(snapshot(dest), indent=2, ensure_ascii=False, default=str))
