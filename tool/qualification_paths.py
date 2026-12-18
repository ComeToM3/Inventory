"""Isolation of generated qualification outputs from historical evidence.

Default target: ``build/qualification/<path below docs/>``.
With ``INVENTORY_PROMOTE_QUALIFICATION=1`` the documentary path under ``docs/``
is returned; promotion is then visible in ``git status`` and must be committed
by an authorised mandate. Mirror of ``test/helpers/qualification_output.dart``.
"""

from __future__ import annotations

import os
from pathlib import Path

PROMOTE_ENV = "INVENTORY_PROMOTE_QUALIFICATION"
ROOT = Path(__file__).resolve().parents[1]


def qualification_path(archive: Path | str) -> Path:
    """Map a ``docs/...`` path (absolute under ROOT or repo-relative)."""
    path = Path(archive)
    rel = path.resolve().relative_to(ROOT) if path.is_absolute() else path
    if not rel.parts or rel.parts[0] != "docs":
        raise ValueError(f"qualification output must live under docs/: {archive}")
    if os.environ.get(PROMOTE_ENV) == "1":
        print(f"[qualification] PROMOTION into {rel.as_posix()}")
        return ROOT / rel
    return ROOT / "build" / "qualification" / Path(*rel.parts[1:])
