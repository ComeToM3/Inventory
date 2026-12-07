"""V3-05-A technical seed: representative inventory for integrity validation.

Prepared outside the Inventory UI (SQL + media files). Documented as technical prep.
"""

from __future__ import annotations

import hashlib
import json
import shutil
import sqlite3
import uuid
from pathlib import Path

ROOT = Path(r"C:\Users\ComeToM3\AppData\Local\Temp\inv-v305a")
MEDIA = ROOT / "media"
PHOTOS = MEDIA / "photos"
DOCS = MEDIA / "documents"
DB = ROOT / "inventory.sqlite"
REF = Path(r"C:\Users\ComeToM3\Dev\Inventory\dist\android\v3-05a")
SRC = Path(r"C:\Users\ComeToM3\AppData\Local\Temp\inv-v305a-current.sqlite")

INV = "00000000-0000-4000-8000-000000000001"
GOODS_ROOT = "00000000-0000-4000-8000-000000000010"
STOCK_ROOT = "00000000-0000-4000-8000-000000000011"
TOBUY_ROOT = "00000000-0000-4000-8000-000000000012"
NOW = "2026-11-26T23:00:00.000"


def main() -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    PHOTOS.mkdir(parents=True, exist_ok=True)
    DOCS.mkdir(parents=True, exist_ok=True)
    REF.mkdir(parents=True, exist_ok=True)

    if DB.exists():
        DB.unlink()
    shutil.copy2(SRC, DB)

    uids: dict[str, str] = {}

    def uid(key: str) -> str:
        if key not in uids:
            uids[key] = str(uuid.uuid5(uuid.NAMESPACE_URL, f"v305a:{key}"))
        return uids[key]

    def sha256(path: Path) -> str:
        return hashlib.sha256(path.read_bytes()).hexdigest()

    try:
        from PIL import Image

        def make_webp(path: Path, color: tuple[int, int, int]) -> None:
            Image.new("RGB", (160, 120), color).save(path, "WEBP", quality=80)

        def make_png(path: Path, color: tuple[int, int, int]) -> None:
            Image.new("RGB", (80, 80), color).save(path, "PNG")
    except Exception:
        def make_webp(path: Path, color: tuple[int, int, int]) -> None:
            path.write_bytes(b"RIFF\x18\x00\x00\x00WEBPVP8L" + bytes(color) + b"\x00" * 20)

        def make_png(path: Path, color: tuple[int, int, int]) -> None:
            path.write_bytes(
                bytes.fromhex(
                    "89504e470d0a1a0a0000000d4948445200000001000000010802000000907753de"
                    "0000000c4944415408d763f8ffff3f0005fe02fe"
                )
                + bytes(color)
            )

    make_webp(PHOTOS / "photo-tente.webp", (40, 120, 60))
    make_webp(PHOTOS / "photo-cable.webp", (20, 20, 180))
    make_webp(PHOTOS / "photo-legacy.webp", (180, 80, 20))
    make_png(DOCS / "garantie-demo.png", (200, 200, 50))
    (DOCS / "facture-demo.pdf").write_bytes(
        b"""%PDF-1.1
1 0 obj<< /Type /Catalog /Pages 2 0 R >>endobj
2 0 obj<< /Type /Pages /Kids [3 0 R] /Count 1 >>endobj
3 0 obj<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] >>endobj
trailer<< /Root 1 0 R >>
%%EOF
"""
    )

    con = sqlite3.connect(DB)
    con.execute("PRAGMA foreign_keys=OFF")
    for table in (
        "node_documents",
        "stock_movements",
        "purchase_events",
        "node_categories",
        "local_verification_entries",
        "restoration_journal_entries",
    ):
        con.execute(f"DELETE FROM {table}")
    con.execute("DELETE FROM nodes")
    con.execute("PRAGMA foreign_keys=ON")
    if not con.execute("SELECT 1 FROM inventories WHERE id=?", (INV,)).fetchone():
        con.execute(
            "INSERT INTO inventories(id, name, created_at, updated_at) VALUES (?,?,?,?)",
            (INV, "Inventaire", NOW, NOW),
        )

    def ins_node(**kw: object) -> None:
        cols = list(kw.keys())
        con.execute(
            f"INSERT INTO nodes({','.join(cols)}) VALUES ({','.join('?' for _ in cols)})",
            [kw[c] for c in cols],
        )

    # Goods — permanent root ids required by PermanentRoots
    ins_node(
        id=GOODS_ROOT,
        inventory_id=INV,
        parent_id=None,
        space="goods",
        name="Inventaire",
        node_type="location",
        quantity=None,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    for i, (key, name) in enumerate(
        [("g-maison", "Maison"), ("g-garage", "Garage"), ("g-van", "Van")]
    ):
        ins_node(
            id=uid(key),
            inventory_id=INV,
            parent_id=GOODS_ROOT,
            space="goods",
            name=name,
            node_type="location",
            quantity=None,
            value_mode=None,
            financial_value_cents=None,
            sentimental_value=None,
            status="active",
            created_at=NOW,
            updated_at=NOW,
            sibling_order=i,
            objective="none",
            show_advanced=0,
        )
    ins_node(
        id=uid("g-bureau"),
        inventory_id=INV,
        parent_id=uid("g-maison"),
        space="goods",
        name="Bureau",
        node_type="location",
        quantity=None,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    ins_node(
        id=uid("g-caisse"),
        inventory_id=INV,
        parent_id=uid("g-garage"),
        space="goods",
        name="Caisse a outils",
        node_type="item_container",
        quantity=1,
        value_mode="financial",
        financial_value_cents=4500,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    ins_node(
        id=uid("g-marteau"),
        inventory_id=INV,
        parent_id=uid("g-caisse"),
        space="goods",
        name="marteau de mecanicien",
        node_type="item",
        quantity=1,
        value_mode="financial",
        financial_value_cents=2500,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    ins_node(
        id=uid("g-tournevis"),
        inventory_id=INV,
        parent_id=uid("g-caisse"),
        space="goods",
        name="Tournevis cruciforme",
        node_type="item",
        quantity=2,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=1,
        objective="repair",
        show_advanced=0,
        icon_key="build",
    )

    goods_items = [
        ("g-sac", uid("g-van"), "sac de campig MSR", 1, "financial", 12000, None, "sell", "photos/photo-tente.webp", None, 0),
        ("g-cuchilo", uid("g-van"), "cuchilo de cocina", 1, "sentimental", None, 4, "donate", None, None, 1),
        ("g-corde", uid("g-van"), "Corde 5mm", 1, "financial", 850, None, "none", None, None, 2),
        ("g-recep", uid("g-bureau"), "recepteur bluetooth", 1, "financial", 3500, None, "none", None, None, 0),
        ("g-iphone", uid("g-bureau"), "iPhone 12 mini", 1, "financial", 25000, None, "none", None, None, 1),
        ("g-cable", uid("g-bureau"), "cable HDMI", 3, "financial", 0, None, "none", "photos/photo-cable.webp", None, 2),
        ("g-rtx", uid("g-bureau"), "RTX 4060 Ti", 1, "financial", 45000, None, "sell", None, None, 3),
        ("g-usb", uid("g-maison"), "USB-C 65W", 1, None, None, None, "none", None, None, 1),
        ("g-lampe", uid("g-maison"), "Lampe de poche", 1, "sentimental", None, 5, "none", "photos/photo-legacy.webp", "flashlight_on", 2),
        ("g-special", uid("g-maison"), "Boîte M4 — 50 pcs", 1, "financial", 800, None, "none", None, None, 3),
    ]
    for key, parent, name, qty, vmode, fin, sent, obj, photo, icon, order in goods_items:
        ins_node(
            id=uid(key),
            inventory_id=INV,
            parent_id=parent,
            space="goods",
            name=name,
            node_type="item",
            quantity=qty,
            value_mode=vmode,
            financial_value_cents=fin,
            sentimental_value=sent,
            status="active",
            created_at=NOW,
            updated_at=NOW,
            sibling_order=order,
            objective=obj,
            show_advanced=0,
            photo_rel_path=photo,
            icon_key=icon,
            purchase_price_cents=850 if key == "g-corde" else None,
            purchase_place="Quincaillerie" if key == "g-corde" else None,
        )

    ins_node(
        id=uid("g-old"),
        inventory_id=INV,
        parent_id=None,
        space="goods",
        name="Ancien chargeur HS",
        node_type="item",
        quantity=1,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="withdrawn",
        withdrawal_reason="breakage",
        withdrawn_at=NOW,
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )

    for i, (fname, mime, disp) in enumerate(
        [
            ("facture-demo.pdf", "application/pdf", "facture-demo.pdf"),
            ("garantie-demo.png", "image/png", "garantie-demo.png"),
        ]
    ):
        path = DOCS / fname
        con.execute(
            """INSERT INTO node_documents(
                id, inventory_id, node_id, display_name, rel_path, mime_type, byte_size, sort_index, created_at
            ) VALUES (?,?,?,?,?,?,?,?,?)""",
            (
                uid(f"doc-{i}"),
                INV,
                uid("g-sac"),
                disp,
                f"documents/{fname}",
                mime,
                path.stat().st_size,
                i,
                NOW,
            ),
        )

    # Stock
    ins_node(
        id=STOCK_ROOT,
        inventory_id=INV,
        parent_id=None,
        space="stock",
        name="Inventaire",
        node_type="location",
        quantity=None,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    for i, (key, name) in enumerate(
        [("s-cuisine", "Cuisine"), ("s-salle", "Salle de bain")]
    ):
        ins_node(
            id=uid(key),
            inventory_id=INV,
            parent_id=STOCK_ROOT,
            space="stock",
            name=name,
            node_type="location",
            quantity=None,
            value_mode=None,
            financial_value_cents=None,
            sentimental_value=None,
            status="active",
            created_at=NOW,
            updated_at=NOW,
            sibling_order=i,
            objective="none",
            show_advanced=0,
        )
    # Five Stock levels: 1, 3/4, 2/4, 1/4, 0 (storage 4, 3, 2, 1, 0).
    for i, (key, parent, name, qty) in enumerate(
        [
            ("s-riz", uid("s-cuisine"), "Riz basmati", 4),
            ("s-huile", uid("s-cuisine"), "Huile olive", 3),
            ("s-savon", uid("s-salle"), "Savon liquide", 2),
            ("s-dent", uid("s-salle"), "Dentifrice", 1),
            ("s-pq", uid("s-salle"), "Papier toilette", 0),
        ]
    ):
        ins_node(
            id=uid(key),
            inventory_id=INV,
            parent_id=parent,
            space="stock",
            name=name,
            node_type="item",
            quantity=qty,
            value_mode=None,
            financial_value_cents=None,
            sentimental_value=None,
            stock_unit="niveau",
            status="active",
            created_at=NOW,
            updated_at=NOW,
            sibling_order=i,
            objective="none",
            show_advanced=0,
        )
        # Huile: création au plein puis consommation vers 3/4.
        if key == "s-huile":
            con.execute(
                """INSERT INTO stock_movements(
                    id, inventory_id, node_id, movement_type, delta_quarters, balance_after_quarters, unit, created_at
                ) VALUES (?,?,?,?,?,?,?,?)""",
                (uid(f"sm-{key}"), INV, uid(key), "initial", 4, 4, "niveau", NOW),
            )
            con.execute(
                """INSERT INTO stock_movements(
                    id, inventory_id, node_id, movement_type, delta_quarters, balance_after_quarters, unit, created_at
                ) VALUES (?,?,?,?,?,?,?,?)""",
                (uid("sm-huile2"), INV, uid(key), "consume", -1, 3, "niveau", NOW),
            )
        else:
            con.execute(
                """INSERT INTO stock_movements(
                    id, inventory_id, node_id, movement_type, delta_quarters, balance_after_quarters, unit, created_at
                ) VALUES (?,?,?,?,?,?,?,?)""",
                (uid(f"sm-{key}"), INV, uid(key), "initial", qty, qty, "niveau", NOW),
            )

    # To-buy
    ins_node(
        id=TOBUY_ROOT,
        inventory_id=INV,
        parent_id=None,
        space="to_buy",
        name="Inventaire",
        node_type="location",
        quantity=None,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    ins_node(
        id=uid("t-piles"),
        inventory_id=INV,
        parent_id=TOBUY_ROOT,
        space="to_buy",
        name="Piles AA",
        node_type="item",
        quantity=1,
        desired_quantity=2,
        target_price_cents=1200,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    ins_node(
        id=uid("t-filtre"),
        inventory_id=INV,
        parent_id=TOBUY_ROOT,
        space="to_buy",
        name="Filtre a eau",
        node_type="item",
        quantity=1,
        desired_quantity=1,
        target_price_cents=None,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="active",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=1,
        objective="none",
        show_advanced=0,
    )
    ins_node(
        id=uid("t-acq"),
        inventory_id=INV,
        parent_id=None,
        space="to_buy",
        name="Corde 5mm",
        node_type="item",
        quantity=1,
        desired_quantity=1,
        target_price_cents=900,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="acquired",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    con.execute(
        """INSERT INTO purchase_events(
            id, inventory_id, need_node_id, event_type, quantity, target_price_cents, paid_price_cents,
            destination_space, destination_node_id, destination_parent_id, created_at
        ) VALUES (?,?,?,?,?,?,?,?,?,?,?)""",
        (
            uid("pe1"),
            INV,
            uid("t-acq"),
            "acquire",
            1,
            900,
            850,
            "goods",
            uid("g-corde"),
            uid("g-van"),
            NOW,
        ),
    )
    ins_node(
        id=uid("t-acq2"),
        inventory_id=INV,
        parent_id=None,
        space="to_buy",
        name="Dentifrice",
        node_type="item",
        quantity=1,
        desired_quantity=1,
        target_price_cents=400,
        value_mode=None,
        financial_value_cents=None,
        sentimental_value=None,
        status="acquired",
        created_at=NOW,
        updated_at=NOW,
        sibling_order=0,
        objective="none",
        show_advanced=0,
    )
    con.execute(
        """INSERT INTO purchase_events(
            id, inventory_id, need_node_id, event_type, quantity, target_price_cents, paid_price_cents,
            destination_space, destination_node_id, destination_parent_id, created_at
        ) VALUES (?,?,?,?,?,?,?,?,?,?,?)""",
        (
            uid("pe2"),
            INV,
            uid("t-acq2"),
            "acquire",
            1,
            400,
            399,
            "stock",
            uid("s-dent"),
            uid("s-salle"),
            NOW,
        ),
    )

    con.execute("DELETE FROM app_preferences")
    con.execute(
        "INSERT INTO app_preferences(key, value) VALUES ('show_advanced_by_default', '0')"
    )
    con.commit()

    snap: dict[str, object] = {
        "prepared_how": "technical_sql_seed",
        "inventory_id": INV,
        "counts": {},
        "nodes": [],
        "documents": [],
        "media_sha256": {},
    }
    counts: dict[str, dict[str, int]] = {}
    for space in ("goods", "stock", "to_buy"):
        counts[space] = {}
        for status in ("active", "withdrawn", "acquired", "abandoned"):
            counts[space][status] = con.execute(
                "SELECT COUNT(*) FROM nodes WHERE space=? AND status=?",
                (space, status),
            ).fetchone()[0]
    snap["counts"] = counts
    for row in con.execute(
        """SELECT id, parent_id, space, name, node_type, quantity, value_mode, financial_value_cents,
                  sentimental_value, objective, status, withdrawal_reason, sibling_order, photo_rel_path,
                  icon_key, stock_unit, desired_quantity, target_price_cents
           FROM nodes ORDER BY space, name"""
    ):
        keys = [
            "id",
            "parent_id",
            "space",
            "name",
            "node_type",
            "quantity",
            "value_mode",
            "financial_value_cents",
            "sentimental_value",
            "objective",
            "status",
            "withdrawal_reason",
            "sibling_order",
            "photo_rel_path",
            "icon_key",
            "stock_unit",
            "desired_quantity",
            "target_price_cents",
        ]
        snap["nodes"].append(dict(zip(keys, row)))  # type: ignore[arg-type]
    for row in con.execute(
        """SELECT id, node_id, display_name, rel_path, mime_type, byte_size, sort_index
           FROM node_documents ORDER BY sort_index"""
    ):
        snap["documents"].append(
            dict(
                zip(
                    [
                        "id",
                        "node_id",
                        "display_name",
                        "rel_path",
                        "mime_type",
                        "byte_size",
                        "sort_index",
                    ],
                    row,
                )
            )
        )
    media_sha = {}
    for path in list(PHOTOS.glob("*")) + list(DOCS.glob("*")):
        rel = f"{path.parent.name}/{path.name}"
        media_sha[rel] = sha256(path)
    snap["media_sha256"] = media_sha

    (REF / "reference-state.json").write_text(
        json.dumps(snap, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    (REF / "uids.json").write_text(json.dumps(uids, indent=2), encoding="utf-8")
    print("counts", json.dumps(counts, indent=2))
    print("docs", con.execute("SELECT COUNT(*) FROM node_documents").fetchone()[0])
    print("media", media_sha)
    print("db", DB, DB.stat().st_size)
    con.close()


if __name__ == "__main__":
    main()
