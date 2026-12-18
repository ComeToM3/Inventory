# -*- coding: utf-8 -*-
"""V4-REF-06-C1 — full-text reading registry of documentary sources."""
from __future__ import annotations

import re
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "docs"
OUT = qualification_path("docs/rapport-v4/_v4-ref-06-c1")
DECISION_RE = re.compile(
    r"(?i)(retenu|approuv|d[eé]cision|remplac|retir[eé]|abandon|"
    r"report[eé]|invariant|comportement attendu|norme|particularit)"
)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    files: list[Path] = []
    for name in ("rapport-v1", "rapport-v2", "rapport-v3", "rapport-v4"):
        d = DOCS / name
        if d.is_dir():
            files.extend(sorted(d.glob("*.md")))
    ddir = DOCS / "inventory-documents-directeurs"
    if ddir.is_dir():
        files.extend(sorted(ddir.glob("*.md")))
    for rel in (
        "Inventory-v3.md",
        "invetory-v4.md",
        "v4-contrats-actions-rappels.md",
        "testing.md",
        "dev-adb.md",
    ):
        p = DOCS / rel
        if p.exists():
            files.append(p)

    rows: list[tuple[str, str, int, int, int]] = []
    hits_total = 0
    for p in files:
        try:
            text = p.read_text(encoding="utf-8")
        except OSError as exc:
            rows.append((p.as_posix(), "ERROR", 0, 0, 0))
            print("ERR", p, exc)
            continue
        lines = text.splitlines()
        hits = sum(1 for line in lines if DECISION_RE.search(line))
        hits_total += hits
        rows.append((p.as_posix(), "READ", len(lines), len(text), hits))

    reg = OUT / "ref06c1-reading-registry.md"
    with reg.open("w", encoding="utf-8") as fh:
        fh.write("# V4-REF-06-C1 — Registre de lecture documentaire\n\n")
        fh.write(
            f"Fichiers lus intégralement (texte chargé) : **{len(rows)}** · "
            f"lignes contenant un marqueur de décision : **{hits_total}**\n\n"
        )
        fh.write(
            "| Fichier | Statut | Lignes | Caractères | Lignes à marqueur |\n"
            "|---|---|---:|---:|---:|\n"
        )
        for path, status, nlines, nchars, nhits in rows:
            rel = path.replace(DOCS.as_posix() + "/", "docs/")
            fh.write(f"| `{rel}` | {status} | {nlines} | {nchars} | {nhits} |\n")

    by_family: dict[str, int] = {}
    for path, status, *_ in rows:
        if status != "READ":
            continue
        if "rapport-v1" in path:
            by_family["V1"] = by_family.get("V1", 0) + 1
        elif "rapport-v2" in path:
            by_family["V2"] = by_family.get("V2", 0) + 1
        elif "rapport-v3" in path:
            by_family["V3"] = by_family.get("V3", 0) + 1
        elif "rapport-v4" in path:
            by_family["V4"] = by_family.get("V4", 0) + 1
        else:
            by_family["autres"] = by_family.get("autres", 0) + 1

    summary = OUT / "ref06c1-reading-summary.md"
    with summary.open("w", encoding="utf-8") as fh:
        fh.write("# Résumé lecture C1\n\n")
        for k, v in sorted(by_family.items()):
            fh.write(f"- {k}: {v} fichiers\n")
        fh.write(f"- total: {len(rows)}\n")

    print(f"Wrote {reg}")
    print(f"Wrote {summary}")
    print(f"files={len(rows)} decision_lines={hits_total} by={by_family}")


if __name__ == "__main__":
    main()
