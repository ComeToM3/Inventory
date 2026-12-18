#!/usr/bin/env python3
"""V4-09-c7 — qualification intégrale lexicale + graphique (sans expansion)."""

from __future__ import annotations

import ast
import hashlib
import json
import re
import urllib.request
from collections import Counter, defaultdict
from pathlib import Path

from qualification_paths import qualification_path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "lib" / "core" / "icons" / "inventory_icon_catalog.dart"
OVERRIDES = ROOT / "lib" / "core" / "icons" / "inventory_icon_overrides.dart"
GEN = ROOT / "tool" / "gen_icon_dictionary.py"
LUCIDE = ROOT / "assets" / "icons" / "lucide"
OUT = qualification_path(ROOT / "docs" / "rapport-v4" / "_v4-09-c7")
CDN = "https://cdn.jsdelivr.net/npm/lucide-static@0.469.0/icons/{}.svg"
FOLDER = {"lu": "lucide", "ph": "phosphor", "ta": "tabler", "orig": "original"}

# Réassignations graphiques ciblées (clé → stem Lucide ou None = retirer override).
# Justesse conceptuelle > esthétique.
GRAPHIC_REMAP: dict[str, str | None] = {
    # sports / balles
    "volleyball_ball": "volleyball",
    "soccer_ball": "circle-dot",
    "football_ball": "circle-dot",
    "basketball": "circle-dot",
    "tennis_racket": "racquet",  # may fail → fallback
    "badminton_racket": "racquet",
    "frisbee": "disc-3",
    "jump_rope": "lasso",
    "punching_bag": "dumbbell",
    # outils / formes génériques
    "can_opener": "can",
    "hole_punch": "scissors",
    "orbital_sander": "disc-3",
    "plunger": "droplet",
    "pie_dish": "pie-chart",
    "wheel_edger": "circle-dashed",
    "bubbles": "sparkles",
    "cotton_pads": "circle",
    "rubber_band": "infinity",
    "tortilla": "circle",
    # minus.svg victims → plus spécifiques
    "belt": "minus",
    "chalk_line": "ruler",
    "chisel": "hammer",
    "comb": "brush",
    "cotton_swabs": "minus",
    "crowbar": "wrench",
    "curtain_rod": "minus",
    "file_tool": "file",
    "hair_straightener": "slash",
    "hockey_stick": "slash",
    "hoe": "shovel",
    "pull_up_bar": "minus",
    "rasp": "ruler",
    "rolling_pin": "cylinder",
    "ski_poles": "slash",
    "tie": "minus",
    # square.svg
    "baking_sheet": "square",
    "cutting_board_wood": "square",
    "dustpan": "trash",
    "duvet_cover": "bed-double",
    "microfiber_cloth": "square",
    "paint_tray": "paint-bucket",
    "plane_tool": "square",
    "raised_bed": "sprout",
    "sleeping_pad": "rectangle-horizontal",
    "tarpaulin": "square",
    "toboggan": "snowflake",
    "tofu": "square",
    "vise": "wrench",
    "waffle_iron": "grid-3x3",
    "washcloth": "square",
    "whiteboard": "tablet",
    # footprint dump — chaussures → footprints OK en famille ; spécialisations
    "hiking": "person-standing",
    "doormat": "rectangle-horizontal",
    "ice_skates": "snowflake",
    "rollerblades": "skateboard",
    "mudroom": "door-closed",
    "shoe_rack": "layout-grid",
    # shirt dump — garder shirt pour vêtements proches ; différencier
    "apron": "shirt",
    "bathrobe": "shirt",
    "scarf": "wind",
    "jeans_pants": "shirt",
    "leggings": "shirt",
    "shorts": "shirt",
    "skirt": "shirt",
    "socks_pair": "shirt",
    "sweater": "shirt",
    "tshirt": "shirt",
    # flame dump
    "air_fryer": "microwave",
    "backpacking_stove": "flame",
    "camping_stove": "flame",
    "deep_fryer": "flame",
    "gas_stove": "flame",
    "glue_gun": "zap",
    "grill": "flame",
    "heat_gun": "flame",
    "heating_pad": "thermometer-sun",
    "hot_sauce": "flame",
    "incense": "flame",
    "induction_cooktop": "circle",
    # wind dump
    "car_vacuum": "fan",
    "curling_iron": "wind",
    "diffuser": "wind",
    "dryer_sheets": "wind",
    "duster": "brush",
    "hair_dryer": "wind",
    "kite": "flag",
    "leaf_blower": "leaf",
    "range_hood": "fan",
    "steamer_clothes": "wind",
    "string_trimmer": "scissors",
    "whisk": "utensils",
    # utensils dump
    "chef_knife": "utensils-crossed",
    "china_cabinet": "layout-grid",
    "flatware": "utensils",
    "garlic_press": "utensils",
    "knife_block": "utensils-crossed",
    "mandoline": "utensils",
    "measuring_spoons": "utensils",
    "paring_knife": "utensils-crossed",
    "spatula": "utensils",
    "tongs": "utensils",
    "utensil_holder": "utensils",
    # cup-soda
    "tea": "coffee",
    "thermos": "cup-soda",
    "juice_bottle": "cup-soda",
    "juicer": "cup-soda",
    "measuring_cup": "cup-soda",
    "milk_frother": "milk",
    "soda_can": "cup-soda",
    "yogurt_cup": "cup-soda",
    # music instruments
    "instrument_drums": "drum",
    "instrument_flute": "music-2",
    "instrument_ukulele": "music-3",
    "instrument_violin": "music-4",
    "music_stand": "music",
    "sheet_music": "music",
    "festival": "party-popper",
    # disc misuse
    "angle_grinder": "disc-3",
    "cd_player": "disc",
    "circular_saw": "disc-3",
    "dishwasher_pods": "droplets",
    "miter_saw": "disc-3",
    "turntable": "disc-3",
    "vinyl_record": "disc-album",
    # baby dump
    "baby_bottle": "baby",
    "baby_food": "baby",
    "changing_table": "baby",
    "child_care": "baby",
    "doll": "toy-brick",
    "nursery": "baby",
    # scissors overshare
    "hedge_trimmer": "scissors",
    "nail_clipper": "scissors",
    "paper_cutter": "scissors",
    "pruning_shears": "scissors",
    "shredder": "scissors",
    "wire_stripper": "scissors",
    # cable family — justified share of cable.svg except extension
    "extension_cord": "cable",
    # gem jewelry — justified gem family
    # box variants
    "hamper": "washing-machine",
    "ottoman": "box",
    "planter_box": "sprout",
    "roof_box": "box",
    "tackle_box": "box",
    "tissue_box": "box",
    "cube": "box",
    # soup
    "rice_bowl": "soup",
    "broth": "soup",
    "ladle": "soup",
    "pasta_sauce": "soup",
    "rice_cooker": "soup",
    "steamer_basket": "soup",
    # bed family
    "crib": "bed-single",
    "crib_bed": "bed-single",
    "mattress": "bed",
    "murphy_bed": "bed",
    # blend family
    "food_processor": "blend",
    "hand_mixer": "blend",
    "immersion_blender": "blend",
    "stand_mixer": "blend",
    # layout-grid
    "card_game": "layout-grid",
    "corkboard": "layout-grid",
    "desk_organizer": "layout-grid",
    "dish_rack": "layout-grid",
    "muffin_tin": "layout-grid",
    "spice_rack": "layout-grid",
}

# Lexical: preferred key for exact term (overrides first-wins).
LEX_PREFER: dict[str, str] = {
    "bacon": "bacon",
    "banane": "lu_banana",
    "banana": "lu_banana",
    "bandage": "lu_bandage",
    "bagage": "luggage",
    "batterie": "battery",
    "bibliotheque": "bookshelf",
    "bibliothèque": "bookshelf",
    "bicycle": "bicycle",
    "bicyclette": "bicycle",
    "blinds": "blinds",
    "barcode": "lu_barcode",
    "arrosoir": "watering_can",
    "aquarium": "aquarium",
    "attic": "attic",
    "avoine": "oatmeal",
    "bac de recyclage": "recycle_bin",
    "bague": "jewelry_ring",
    "balance salle de bain": "scale_bathroom",
    "balcon": "balcony",
    "ballon de volleyball": "volleyball_ball",
    "barre de son": "soundbar",
    "basket": "shopping_basket",  # vs sports — natural ambiguity; prefer container sense
    "berceau": "crib",
    "biberon": "baby_bottle",
    "bleach": "bleach",
    "bloc notes": "notebook_paper",
    "bloc-notes": "notebook_paper",
    "board game": "board_game",
    "boeuf": "beef_meat",
    "boisson gazeuse": "soda_can",
    "perceuse": "drill",
    "cafetiere": "coffee_maker",
    "cafetière": "coffee_maker",
    "chargeur": "charger",
    "frigo": "fridge",
    "extincteur": "fire_extinguisher",
    "tapis de yoga": "yoga_mat",
    "sac de couchage": "sleeping_bag",
    "fauteuil roulant": "wheelchair",
}


def fetch(stem: str) -> bytes | None:
    try:
        with urllib.request.urlopen(CDN.format(stem), timeout=15) as r:
            b = r.read()
            return b if len(b) > 40 else None
    except Exception:
        return None


def load_raw() -> tuple[list, int, int, str]:
    text = GEN.read_text(encoding="utf-8")
    m = re.search(r"^RAW: list\[tuple\] = \[", text, re.M)
    if not m:
        raise SystemExit("RAW missing")
    start = m.end() - 1
    i, depth = start, 0
    while i < len(text):
        if text[i] == "[":
            depth += 1
        elif text[i] == "]":
            depth -= 1
            if depth == 0:
                end = i + 1
                break
        i += 1
    else:
        raise SystemExit("RAW unclosed")
    return ast.literal_eval(text[start:end]), start, end, text


def patch_gen_first_wins_to_best_boost() -> None:
    """Remplace la dédup first-wins par choix du boost maximal."""
    text = GEN.read_text(encoding="utf-8")
    old = '''    seen_terms: set[str] = set()
    count = 0
    for row in RAW:
        if not row or row[0] is False:
            continue
        icon, pref, boost, *terms = row
        pref_code = {
            None: "null",
            "L": "NodeType.location",
            "C": "NodeType.itemContainer",
            "I": "NodeType.item",
        }[pref]
        for term in terms:
            key = term.strip().lower()
            if not key or key in seen_terms:
                continue
            seen_terms.add(key)
            words = len(key.split())
            priority = boost + words * 10
            lines.append(
                "    InventoryIconEntry("
                f"iconKey: '{icon}', "
                f"term: '{esc(term)}', "
                f"priority: {priority}, "
                f"preferredType: {pref_code}"
                "),"
            )
            count += 1
'''
    new = '''    # V4-09-c7: en cas de terme concurrent, conserver le boost le plus élevé
    # (puis préférence LEX via ordre RAW enrichi), pas le premier vu.
    best: dict[str, tuple[int, str, str, str, int]] = {}
    # term_norm -> (boost, icon, term_display, pref_code, words)
    for row in RAW:
        if not row or row[0] is False:
            continue
        icon, pref, boost, *terms = row
        pref_code = {
            None: "null",
            "L": "NodeType.location",
            "C": "NodeType.itemContainer",
            "I": "NodeType.item",
        }[pref]
        for term in terms:
            key = term.strip().lower()
            if not key:
                continue
            words = len(key.split())
            priority = boost + words * 10
            prev = best.get(key)
            if prev is None or boost > prev[0] or (boost == prev[0] and words > prev[4]):
                best[key] = (boost, icon, term, pref_code, words)

    count = 0
    for key in sorted(best.keys(), key=lambda k: (-best[k][0] - best[k][4] * 10, k)):
        boost, icon, term, pref_code, words = best[key]
        priority = boost + words * 10
        lines.append(
            "    InventoryIconEntry("
            f"iconKey: '{icon}', "
            f"term: '{esc(term)}', "
            f"priority: {priority}, "
            f"preferredType: {pref_code}"
            "),"
        )
        count += 1
'''
    if "V4-09-c7: en cas de terme concurrent" in text:
        print("gen already patched for boost-max")
        return
    if old not in text:
        raise SystemExit("gen_icon_dictionary main loop not found for patch")
    GEN.write_text(text.replace(old, new), encoding="utf-8")
    print("patched gen_icon_dictionary boost-max dedup")


def apply_lex_prefer(raw: list) -> tuple[list, int]:
    """Réordonne / renforce les lignes pour que LEX_PREFER gagne au boost."""
    # Append high-boost preferred rows at end (boost 5) so boost-max picks them
    # Also strip preferred terms from non-preferred keys
    changed = 0
    new_raw = []
    for row in raw:
        row = list(row)
        key = row[0]
        terms = row[3:]
        kept = []
        for t in terms:
            pref = LEX_PREFER.get(str(t).casefold()) or LEX_PREFER.get(str(t))
            if pref and pref != key:
                changed += 1
                continue
            kept.append(t)
        if kept:
            new_raw.append(tuple([key, row[1], row[2], *kept]))
        elif len(terms) == 0:
            new_raw.append(tuple(row))
    # ensure prefer terms exist on preferred keys with high boost
    existing = {(r[0], str(t).casefold()) for r in new_raw for t in r[3:]}
    for term, key in LEX_PREFER.items():
        if (key, term.casefold()) not in existing:
            new_raw.append((key, "I", 5, term))
            changed += 1
        else:
            # bump boost on that key's row containing term — add dedicated high row
            new_raw.append((key, "I", 5, term))
            changed += 1
    return new_raw, changed


def write_raw(raw: list, start: int, end: int, text: str) -> None:
    # Serialize RAW back — use repr-like with double quotes via custom
    def fmt_row(row: tuple) -> str:
        icon, pref, boost, *terms = row
        pref_s = "None" if pref is None else f'"{pref}"'
        terms_s = ", ".join(json.dumps(t, ensure_ascii=False) for t in terms)
        return f'    ("{icon}", {pref_s}, {boost}, {terms_s}),'

    body = "[\n" + "\n".join(fmt_row(r) for r in raw) + "\n]"
    # Dangerous to rewrite whole RAW (loses comments). Instead append prefer block only.
    # So this function unused for full rewrite — kept for safety.
    GEN.write_text(text[:start] + body + text[end:], encoding="utf-8")


def append_lex_prefer_block() -> int:
    text = GEN.read_text(encoding="utf-8")
    marker = "# ——— V4-09-c7 lexical prefer ———"
    if marker in text:
        print("lex prefer block already present")
        return 0
    rows = [f"    {marker}"]
    for term, key in sorted(LEX_PREFER.items(), key=lambda x: x[0]):
        rows.append(f'    ("{key}", "I", 5, {json.dumps(term, ensure_ascii=False)}),')
    block = "\n" + "\n".join(rows) + "\n"
    if "\n]\n\nOUT =" not in text:
        raise SystemExit("OUT marker missing")
    GEN.write_text(text.replace("\n]\n\nOUT =", block + "]\n\nOUT ="), encoding="utf-8")
    return len(LEX_PREFER)


def strip_conflicting_terms_from_raw() -> int:
    """Retire des lignes RAW les termes dont LEX_PREFER désigne une autre clé."""
    text = GEN.read_text(encoding="utf-8")
    removed = 0
    lines = text.splitlines(keepends=True)
    out = []
    in_raw = False
    for line in lines:
        if line.startswith("RAW:"):
            in_raw = True
            out.append(line)
            continue
        if in_raw and line.startswith("]"):
            in_raw = False
            out.append(line)
            continue
        if not in_raw:
            out.append(line)
            continue
        m = re.match(
            r'^(\s*\("([a-z0-9_]+)",\s*(?:"[LCI]"|None),\s*\d+,)(.*?)(\),?\s*)$',
            line,
        )
        if not m:
            out.append(line)
            continue
        key = m.group(2)
        terms = re.findall(r'"([^"]*)"', m.group(3))
        # first quoted in prefix? terms only from group 3
        new_terms = []
        for t in terms:
            pref = LEX_PREFER.get(t.casefold())
            if pref and pref != key:
                removed += 1
                continue
            new_terms.append(t)
        if not new_terms:
            continue
        rebuilt = (
            m.group(1)
            + " "
            + ", ".join(f'"{t}"' for t in new_terms)
            + m.group(4)
        )
        if line.endswith("\n") and not rebuilt.endswith("\n"):
            rebuilt += "\n"
        out.append(rebuilt)
    GEN.write_text("".join(out), encoding="utf-8")
    return removed


def ensure_stem(stem: str, used: set[str]) -> str | None:
    """Return available stem (on disk or fetched)."""
    # aliases if missing
    aliases = {
        "racquet": "tennis-ball",  # fallback
        "can": "cylinder",
        "circle-dot": "circle-dot",
        "lasso": "lasso",
        "infinity": "infinity",
        "slash": "slash",
        "file": "file",
        "grid-3x3": "grid-3x3",
        "person-standing": "person-standing",
        "circle-dashed": "circle-dashed",
        "rectangle-horizontal": "rectangle-horizontal",
        "pie-chart": "pie-chart",
        "bed-double": "bed-double",
        "thermometer-sun": "thermometer-sun",
        "party-popper": "party-popper",
        "disc-album": "disc-album",
        "toy-brick": "toy-brick",
        "utensils-crossed": "utensils-crossed",
        "door-closed": "door-closed",
        "washing-machine": "washing-machine",
        "skateboard": "skateboard",
        "drum": "drum",
        "music-2": "music-2",
        "music-3": "music-3",
        "music-4": "music-4",
    }
    candidates = [stem]
    if stem in aliases:
        candidates.append(aliases[stem])
    for cand in candidates:
        dest = LUCIDE / f"{cand}.svg"
        if dest.exists():
            return cand
        data = fetch(cand)
        if data:
            dest.write_bytes(data)
            print("fetched", cand)
            return cand
    return None


def apply_graphic_remaps() -> dict:
    ov = OVERRIDES.read_text(encoding="utf-8")
    cat_keys = set(re.findall(r"'([a-z0-9_]+)':\s*Icons\.", CATALOG.read_text(encoding="utf-8")))

    # Remove orphan overrides
    orphans_removed = []
    for orphan in ("car", "directions_bike", "gift", "sofa"):
        if re.search(rf"'{orphan}':\s*_", ov) and orphan not in cat_keys:
            ov = re.sub(rf"\s*'{orphan}':\s*_[a-z]+\('[^']+'\),\n?", "\n", ov)
            orphans_removed.append(orphan)

    used = set(re.findall(r"_lu\('([^']+)\.svg'\)", ov))
    changed = []
    failed = []

    for key, stem in GRAPHIC_REMAP.items():
        if key not in cat_keys:
            continue
        if stem is None:
            # remove override
            new_ov, n = re.subn(rf"\s*'{key}':\s*_[a-z]+\('[^']+'\),\n?", "\n", ov)
            if n:
                ov = new_ov
                changed.append((key, "REMOVED"))
            continue
        resolved = ensure_stem(stem, used)
        if not resolved:
            failed.append((key, stem))
            continue
        # replace or insert
        if re.search(rf"'{key}':\s*_", ov):
            ov = re.sub(
                rf"'{key}':\s*_[a-z]+\('[^']+'\)",
                f"'{key}': _lu('{resolved}.svg')",
                ov,
            )
        else:
            ov = ov.replace("\n  };\n}", f"\n    '{key}': _lu('{resolved}.svg'),\n  }};\n}}")
        used.add(resolved)
        changed.append((key, resolved))

    OVERRIDES.write_text(ov, encoding="utf-8")
    return {"orphans_removed": orphans_removed, "changed": changed, "failed": failed}


def classify_collisions(raw: list) -> list[dict]:
    by_term: dict[str, set[str]] = defaultdict(set)
    for row in raw:
        for t in row[3:]:
            by_term[str(t).casefold()].add(row[0])
    rows = []
    for term, keys in sorted(by_term.items()):
        if len(keys) < 2:
            continue
        pref = LEX_PREFER.get(term)
        if pref and pref in keys:
            klass = "corrected_prefer_specific"
            action = f"prefer:{pref}"
        elif keys <= {"bacon", "meat"} or "meat" in keys and any("beef" in k or "bacon" in k for k in keys):
            klass = "natural_ambiguity_or_hypernym"
            action = "keep_semantic"
        elif any(k.startswith("lu_") for k in keys) and any(not k.startswith("lu_") for k in keys):
            klass = "historic_vs_lucide_duplicate"
            action = "prefer_historic_or_specific"
        else:
            # heuristic: if keys share prefix/family
            klass = "review_natural_or_conflict"
            action = "keep_unless_demonstrated"
        rows.append(
            {
                "term": term,
                "keys": sorted(keys),
                "class": klass,
                "action": action,
            }
        )
    return rows


def metrics() -> dict:
    cat_pairs = re.findall(
        r"'([a-z0-9_]+)':\s*Icons\.([A-Za-z0-9_]+)",
        CATALOG.read_text(encoding="utf-8"),
    )
    cat_keys = [k for k, _ in cat_pairs]
    uk = set(cat_keys)
    ov_text = OVERRIDES.read_text(encoding="utf-8")
    overrides = {
        m.group(1): (m.group(2), m.group(3))
        for m in re.finditer(r"'([a-z0-9_]+)':\s*_([a-z]+)\('([^']+)'\)", ov_text)
    }
    with_ov = uk & set(overrides)
    without = uk - set(overrides)
    orphans = sorted(set(overrides) - uk)

    by_hash: dict[str, list] = defaultdict(list)
    by_file: dict[tuple, list] = defaultdict(list)
    for k in with_ov:
        fam, fname = overrides[k]
        p = ROOT / "assets" / "icons" / FOLDER[fam] / fname
        h = hashlib.sha256(p.read_bytes()).hexdigest()
        by_hash[h].append(k)
        by_file[(fam, fname)].append(k)

    mat_icons = {k: ic for k, ic in cat_pairs if k in without}
    shared_files = {f: ks for f, ks in by_file.items() if len(ks) > 1}

    return {
        "catalog_keys": len(uk),
        "override_map_entries": len(overrides),
        "override_keys_in_catalog": len(with_ov),
        "override_orphans": orphans,
        "material_only_keys": len(without),
        "material_distinct_icondata": len(set(mat_icons.values())),
        "unique_svg_content_hashes": len(by_hash),
        "shared_svg_file_groups": len(shared_files),
        "keys_in_shared_groups": sum(len(v) for v in shared_files.values()),
        "distinct_representations": len(by_hash) + len(set(mat_icons.values())),
        "check_sum": len(with_ov) + len(without),
    }


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    before = metrics()

    patch_gen_first_wins_to_best_boost()
    removed = strip_conflicting_terms_from_raw()
    added = append_lex_prefer_block()
    graphic = apply_graphic_remaps()

    # regenerate dict via subprocess pattern — call main of gen
    import subprocess

    subprocess.check_call(["python", str(GEN)], cwd=str(ROOT))

    raw, _, _, _ = load_raw()
    collisions = classify_collisions(raw)
    after = metrics()

    # dict entry count
    dict_n = len(
        re.findall(
            r"InventoryIconEntry\(",
            (ROOT / "lib/core/icons/inventory_icon_dictionary.dart").read_text(encoding="utf-8"),
        )
    )

    # write collision classification
    lines = ["term\tkeys\tclass\taction"]
    for c in collisions:
        lines.append(f"{c['term']}\t{'|'.join(c['keys'])}\t{c['class']}\t{c['action']}")
    (OUT / "qualification-collisions-lexicales.tsv").write_text(
        "\n".join(lines) + "\n", encoding="utf-8"
    )

    # shared graphics after
    ov = {
        m.group(1): (m.group(2), m.group(3))
        for m in re.finditer(
            r"'([a-z0-9_]+)':\s*_([a-z]+)\('([^']+)'\)",
            OVERRIDES.read_text(encoding="utf-8"),
        )
    }
    uk = set(re.findall(r"'([a-z0-9_]+)':\s*Icons\.", CATALOG.read_text(encoding="utf-8")))
    by_file: dict[str, list] = defaultdict(list)
    for k, (fam, fname) in ov.items():
        if k in uk:
            by_file[f"{fam}/{fname}"].append(k)
    g_lines = ["file\tkey_count\tkeys\tjudgment"]
    for f, ks in sorted(by_file.items(), key=lambda x: -len(x[1])):
        if len(ks) < 2:
            continue
        # judgment
        stem = Path(f).stem
        if stem in {"shirt", "droplet", "droplets", "cable", "gem", "scissors", "utensils", "flame", "bed", "blend", "soup", "box", "footprints", "wrench", "baby", "layout-grid", "cup-soda", "music", "zap", "leaf"}:
            judgment = "shared_family_justified_or_residual"
        elif stem in {"circle", "square", "minus"}:
            judgment = "generic_residual_needs_human"
        else:
            judgment = "shared_review"
        g_lines.append(f"{f}\t{len(ks)}\t{'|'.join(sorted(ks))}\t{judgment}")
    (OUT / "qualification-partages-graphiques.tsv").write_text(
        "\n".join(g_lines) + "\n", encoding="utf-8"
    )

    stats = {
        "before": before,
        "after": after,
        "lex_terms_stripped": removed,
        "lex_prefer_rows_added": added,
        "graphic": {
            "orphans_removed": graphic["orphans_removed"],
            "changed_count": len(graphic["changed"]),
            "failed": graphic["failed"],
            "changed_sample": graphic["changed"][:40],
        },
        "collisions_classified": len(collisions),
        "collision_classes": dict(Counter(c["class"] for c in collisions)),
        "dict_entries": dict_n,
    }
    (OUT / "qualification-stats.json").write_text(
        json.dumps(stats, indent=2, ensure_ascii=False), encoding="utf-8"
    )
    print(json.dumps(stats, indent=2, ensure_ascii=False)[:3000])


if __name__ == "__main__":
    main()
