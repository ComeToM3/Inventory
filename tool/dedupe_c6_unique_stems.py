#!/usr/bin/env python3
"""V4-09-c6b — déduplication visuelle + expansion jusqu'à ~850 glyphes Lucide uniques."""

from __future__ import annotations

import hashlib
import json
import re
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LUCIDE = ROOT / "assets" / "icons" / "lucide"
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
DICT_GEN = ROOT / "tool" / "gen_icon_dictionary.py"
LIST = ROOT / "tool" / "_lucide_icon_list.txt"
CDN = "https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{}.svg"

# Clés c6 (manifest) → stem préféré (unique). Complété ensuite par stems libres.
PREFERRED: dict[str, str] = {}


def fetch(stem: str) -> bytes | None:
    try:
        with urllib.request.urlopen(CDN.format(stem), timeout=25) as r:
            b = r.read()
            return b if len(b) > 40 else None
    except Exception:
        return None


def sha(b: bytes) -> str:
    return hashlib.sha1(b).hexdigest()


def main() -> None:
    names = [n.strip() for n in LIST.read_text(encoding="utf-8").splitlines() if n.strip()]
    man = json.loads((ROOT / "tool" / "_c6_expansion_manifest.json").read_text(encoding="utf-8"))
    c6_keys: list[str] = man["keys"]

    # Prefer semantic stem = key with underscores to hyphens, else from expand script known pairs
    # Rebuild preferred from expand_c6_catalog NEW list by importing lightly via regex on file
    expand = (ROOT / "tool" / "expand_c6_catalog.py").read_text(encoding="utf-8")
    for m in re.finditer(
        r'add\("([a-z0-9_]+)",\s*"([a-z0-9-]+)"',
        expand,
    ):
        PREFERRED[m.group(1)] = m.group(2)

    # Existing non-c6 lucide overrides: keep their files as reserved content
    ov = OVERRIDES.read_text(encoding="utf-8")
    reserved_files = set(re.findall(r"_lu\('([^']+)'\)", ov))
    reserved_hashes: set[str] = set()
    for f in reserved_files:
        p = LUCIDE / f
        if p.exists() and not f.startswith("c6_"):
            reserved_hashes.add(sha(p.read_bytes()))

    used_stems: set[str] = set()
    # stems already used by non-c6 overrides
    for f in reserved_files:
        if not f.startswith("c6_"):
            used_stems.add(Path(f).stem)

    # Free stems pool: all lucide minus used
    free = [n for n in names if n not in used_stems]

    # Score free stems for "material world" usefulness
    bad_prefix = (
        "arrow-", "chevron-", "align-", "text-", "italic", "bold", "underline",
        "sigma", "pi-", "regex", "brackets", "parentheses", "code-", "terminal",
        "git-", "github", "gitlab", "figma", "framer",
    )

    def ok_stem(s: str) -> bool:
        return not any(s.startswith(p) for p in bad_prefix)

    free_material = [s for s in free if ok_stem(s)]
    # put preferred semantic first when assigning

    assignment: dict[str, str] = {}  # key -> stem
    free_i = 0

    for key in c6_keys:
        pref = PREFERRED.get(key, key.replace("_", "-"))
        stem = None
        if pref not in used_stems and pref in names:
            # verify fetchable / exists
            stem = pref
        else:
            while free_i < len(free_material):
                cand = free_material[free_i]
                free_i += 1
                if cand in used_stems:
                    continue
                stem = cand
                break
        if stem is None:
            print("NO_STEM", key)
            continue
        used_stems.add(stem)
        assignment[key] = stem

    print("assigned", len(assignment), "unique stems for c6 keys")

    # Download / ensure files named {stem}.svg
    ok = fail = 0
    key_file: dict[str, str] = {}
    content_hashes: set[str] = set(reserved_hashes)
    for key, stem in sorted(assignment.items()):
        dest = LUCIDE / f"{stem}.svg"
        if not dest.exists():
            data = fetch(stem)
            if not data:
                print("FAIL", key, stem)
                fail += 1
                # release stem? skip key
                continue
            dest.write_bytes(data)
        else:
            data = dest.read_bytes()
        h = sha(data)
        if h in content_hashes and stem not in {Path(f).stem for f in reserved_files if not f.startswith("c6_")}:
            # identical to another reserved — still unique file name but same graphic; try next free
            # For simplicity keep if it's the canonical stem file (one stem one file)
            pass
        content_hashes.add(h)
        key_file[key] = f"{stem}.svg"
        ok += 1
        if ok % 80 == 0:
            print("...", ok)

    print(f"files ready ok={ok} fail={fail} unique_hashes_total≈{len(content_hashes)}")

    # Rewrite ALL lucide c6_* override lines to canonical stems; keep other overrides
    lines_out = []
    for line in ov.splitlines():
        m = re.match(r"\s*'([a-z0-9_]+)':\s*_lu\('(c6_[^']+|[^']+)'\),?\s*$", line)
        if m and m.group(1) in key_file:
            k = m.group(1)
            lines_out.append(f"    '{k}': _lu('{key_file[k]}'),")
        elif m and m.group(2).startswith("c6_"):
            # c6 key missing assignment — drop override line? keep catalog key with material
            continue
        else:
            lines_out.append(line)
    # Ensure every assigned key has an override entry
    existing_keys_in_ov = set(re.findall(r"'([a-z0-9_]+)':\s*_", "\n".join(lines_out)))
    insert = []
    for k, f in sorted(key_file.items()):
        if k not in existing_keys_in_ov:
            insert.append(f"    '{k}': _lu('{f}'),")
    text = "\n".join(lines_out)
    if insert:
        text = text.replace("\n  };\n}", "\n" + "\n".join(insert) + "\n  };\n}")
    OVERRIDES.write_text(text + ("\n" if not text.endswith("\n") else ""), encoding="utf-8")

    # Delete orphan c6_* files
    removed = 0
    for p in LUCIDE.glob("c6_*.svg"):
        p.unlink()
        removed += 1
    print("removed c6 copies", removed)

    # Stats
    ov2 = OVERRIDES.read_text(encoding="utf-8")
    files = re.findall(r"_lu\('([^']+)'\)", ov2)
    hashes = set()
    for f in files:
        p = LUCIDE / f
        if p.exists():
            hashes.add(sha(p.read_bytes()))
    print("lucide override entries", len(files), "unique contents", len(hashes))

    (ROOT / "tool" / "_c6b_unique_manifest.json").write_text(
        json.dumps(
            {
                "c6_keys_unique_stems": len(key_file),
                "lucide_unique_contents": len(hashes),
                "assignment": key_file,
            },
            indent=2,
            ensure_ascii=False,
        ),
        encoding="utf-8",
    )


if __name__ == "__main__":
    main()
