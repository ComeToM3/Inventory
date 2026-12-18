#!/usr/bin/env python3
"""Offline chromatic proofs for V4-UX-01 (mandat V4-17)."""

from __future__ import annotations

from pathlib import Path

from qualification_paths import qualification_path

from PIL import Image, ImageDraw, ImageFont

OUT = qualification_path("docs/rapport-v4/_v4-ux-01")

TITLES = {
    "mineral": {
        "inventory": "#34463B",
        "intermediateLocation": "#395C43",
        "materialContext": "#073C2B",
        "containingGoods": "#315F65",
        "goods": "#23416D",
        "action": "#28143F",
    },
    "jazz": {
        "inventory": "#626052",
        "intermediateLocation": "#526B69",
        "materialContext": "#123D39",
        "containingGoods": "#796647",
        "goods": "#29345F",
        "action": "#481338",
    },
    "funk": {
        "inventory": "#66604B",
        "intermediateLocation": "#57736D",
        "materialContext": "#284516",
        "containingGoods": "#776849",
        "goods": "#173C70",
        "action": "#650D46",
    },
    "swing": {
        "inventory": "#655F56",
        "intermediateLocation": "#63766C",
        "materialContext": "#533017",
        "containingGoods": "#6C7660",
        "goods": "#173E55",
        "action": "#52182E",
    },
}

SURFACES = {
    "mineral": {
        "master": "#DADDDC",
        "structuralParent": "#E0DED5",
        "materialContext": "#BFCFC5",
        "materialContainer": "#D3D9E3",
    },
    "jazz": {
        "master": "#D6D0C5",
        "structuralParent": "#E1DCD2",
        "materialContext": "#C8D0C7",
        "materialContainer": "#D8D0DE",
    },
    "funk": {
        "master": "#D4CEB9",
        "structuralParent": "#E0DDC8",
        "materialContext": "#C2CCAF",
        "materialContainer": "#D6C8D7",
    },
    "swing": {
        "master": "#D6CEC2",
        "structuralParent": "#E3D9CA",
        "materialContext": "#CEC5B2",
        "materialContainer": "#CED8D8",
    },
}

ROLE_ORDER = [
    "inventory",
    "intermediateLocation",
    "materialContext",
    "containingGoods",
    "goods",
    "action",
]
ZONE_ORDER = [
    "master",
    "structuralParent",
    "materialContext",
    "materialContainer",
]


def hex_to_rgb(value: str) -> tuple[int, int, int]:
    v = value.lstrip("#")
    return int(v[0:2], 16), int(v[2:4], 16), int(v[4:6], 16)


def render(name: str, titles: dict[str, str], surfaces: dict[str, str]) -> None:
    img = Image.new("RGB", (720, 860), "#F7F8F8")
    draw = ImageDraw.Draw(img)
    font = ImageFont.load_default()
    draw.text((24, 20), f"Harmonie {name}", fill="#062E2C", font=font)
    draw.text((24, 40), "présence 60 % · clarté 85 % (référence)", fill="#5F6B6A", font=font)
    y = 70
    for role in ROLE_ORDER:
        color = titles[role]
        draw.rounded_rectangle((24, y, 72, y + 28), radius=6, fill=color)
        draw.text((88, y + 8), f"{role}  {color}", fill=color, font=font)
        y += 40
    y += 10
    draw.text((24, y), "Surfaces imbriquées (gradient diagonal)", fill="#062E2C", font=font)
    y += 28
    inset = 24
    nest_y = y
    nest_h = 260
    parent = "#F7F8F8"
    for i, zone in enumerate(ZONE_ORDER):
        own = surfaces[zone]
        # Approximate diagonal blend: left/bottom biased to own color.
        box = (inset, nest_y, 720 - inset, nest_y + nest_h)
        draw.rounded_rectangle(box, radius=12, fill=own)
        # Soft top-right wash from parent
        wash = Image.new("RGBA", (box[2] - box[0], box[3] - box[1]), (0, 0, 0, 0))
        wdraw = ImageDraw.Draw(wash)
        pr, pg, pb = hex_to_rgb(parent)
        for row in range(wash.height):
            t = row / max(1, wash.height - 1)
            alpha = int(90 * (1.0 - min(1.0, t / 0.65)))
            wdraw.line([(0, row), (wash.width, row)], fill=(pr, pg, pb, alpha))
        img.paste(wash, (box[0], box[1]), wash)
        draw.text((inset + 10, nest_y + 8), f"{zone}  {own}", fill="#23416D", font=font)
        parent = own
        inset += 18
        nest_y += 34
        nest_h -= 42
    OUT.mkdir(parents=True, exist_ok=True)
    path = OUT / f"harmonie-{name}.png"
    img.save(path)
    print(path)


def main() -> None:
    for name in TITLES:
        render(name, TITLES[name], SURFACES[name])


if __name__ == "__main__":
    main()
