#!/usr/bin/env python3
"""
RAGNAAR — Stage 2: Equipment & Customization Systems
====================================================
Generates modular 64x64 pixel-art equipment layers (anchored at 32, 58) in the
outlineless, barrel-chested indie style:
  - 11 Weapons (each with idle + windup/swing/slam attack animation overlays)
  - 6 Clothing sets (6-frame idle torso/cape overlays)
  - 5 Helmets + Chest/Gloves/Boots armor overlays
  - 6 Shield variants (wooden, 3 painted designs, iron-rimmed, runic)
  - 4 Rarity tiers (common, rare, epic, legendary) with palette tints & glow
  - Sample loadout JSON (`stage2_loadout.json`) & catalog (`stage2_equipment_catalog.json`)
  - Visual preview sheet (`ragnaar_stage2_equipment_preview.png`)
"""

import json
import os
import zipfile
from PIL import Image, ImageDraw

from stage1_palette_and_variants import ANCHOR_X, ANCHOR_Y, PAL, HEX, px, rect

OUT_DIR = "/home/ademileke/ubjar/ragnaar_game/assets/stage2"
LAYERS_DIR = os.path.join(OUT_DIR, "layers")
os.makedirs(LAYERS_DIR, exist_ok=True)


def new_frame(w=64, h=64):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def save_layer_sheet(subdir, name, frames, fw=64, fh=64, fps=8, anchor=(32, 58)):
    folder = os.path.join(LAYERS_DIR, subdir)
    os.makedirs(folder, exist_ok=True)
    n = len(frames)
    sheet = Image.new("RGBA", (fw * n, fh), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        sheet.paste(fr, (i * fw, 0))
    rel = f"layers/{subdir}/{name}.png"
    sheet.save(os.path.join(OUT_DIR, rel))
    return {
        "file": rel,
        "frame_width": fw,
        "frame_height": fh,
        "frames": n,
        "fps": fps,
        "anchor": list(anchor),
    }


# ===========================================================================
# RARITY TIERS (Palette tints + pixel glow)
# ===========================================================================
RARITY_TIERS = {
    "common":    {"tint": None,       "glow": None,        "label": "Common",    "stat_mult": 1.0},
    "rare":      {"tint": PAL["CY1"], "glow": (84, 210, 224, 110), "label": "Rare",      "stat_mult": 1.25},
    "epic":      {"tint": PAL["FO1"], "glow": (222, 108, 48, 120), "label": "Epic",      "stat_mult": 1.55},
    "legendary": {"tint": PAL["BR1"], "glow": (218, 168, 72, 145), "label": "Legendary", "stat_mult": 2.0},
}


def apply_rarity_glow(img, rarity):
    """Apply subtle 1px pixel glow + edge tint for rare/epic/legendary items."""
    cfg = RARITY_TIERS[rarity]
    if cfg["glow"] is None:
        return img
    out = img.copy()
    w, h = out.size
    glow_col = cfg["glow"]
    tint_col = cfg["tint"]
    src = out.load()
    glow_pts = []
    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if src[x, y][3] == 0:
                # Check 4-neighbors
                if any(src[x + dx, y + dy][3] > 180 for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1)]):
                    glow_pts.append((x, y))
    for x, y in glow_pts:
        out.putpixel((x, y), glow_col)
    if rarity == "legendary":
        # Add 2 crisp gold sparkle pixels near bright pixels
        for y in range(4, h - 4, 9):
            for x in range(4, w - 4, 11):
                if src[x, y][3] > 200:
                    out.putpixel((x, y - 2), tint_col)
                    break
    return out


# ===========================================================================
# 1. WEAPON OVERLAYS (Idle + 3-frame Attack: windup, swing, slam)
# ===========================================================================
WEAPONS = {
    "wooden_club":    {"name": "Wooden Club",    "dmg": 8,  "kind": "club",    "shaft": PAL["LB2"], "head": PAL["LB1"], "edge": PAL["LB3"]},
    "iron_axe":       {"name": "Iron Axe",       "dmg": 12, "kind": "axe",     "shaft": PAL["LB2"], "head": PAL["IG"],  "edge": PAL["SW"]},
    "bearded_axe":    {"name": "Bearded Axe",    "dmg": 16, "kind": "b_axe",   "shaft": PAL["LB3"], "head": PAL["SB"],  "edge": PAL["SW"]},
    "short_sword":    {"name": "Short Sword",    "dmg": 11, "kind": "sword_s", "shaft": PAL["LB3"], "head": PAL["IG"],  "edge": PAL["SW"]},
    "longsword":      {"name": "Longsword",      "dmg": 18, "kind": "sword_l", "shaft": PAL["BR2"], "head": PAL["IG"],  "edge": PAL["SW"]},
    "war_hammer":     {"name": "War Hammer",     "dmg": 22, "kind": "hammer",  "shaft": PAL["LB3"], "head": PAL["SD"],  "edge": PAL["IG"]},
    "spear":          {"name": "Norse Spear",    "dmg": 15, "kind": "spear",   "shaft": PAL["LB2"], "head": PAL["IG"],  "edge": PAL["SW"]},
    "pickaxe_wood":   {"name": "Wood Pickaxe",   "dmg": 9,  "kind": "pick",    "shaft": PAL["LB2"], "head": PAL["LB1"], "edge": PAL["LB3"]},
    "pickaxe_iron":   {"name": "Iron Pickaxe",   "dmg": 14, "kind": "pick",    "shaft": PAL["LB2"], "head": PAL["IG"],  "edge": PAL["SW"]},
    "pickaxe_steel":  {"name": "Steel Pickaxe",  "dmg": 19, "kind": "pick",    "shaft": PAL["LB3"], "head": PAL["SB"],  "edge": PAL["SW"]},
    "pickaxe_runic":  {"name": "Runic Pickaxe",  "dmg": 26, "kind": "pick_r",  "shaft": PAL["CH1"], "head": PAL["CY1"], "edge": PAL["SW"]},
}


def draw_weapon_pose(wkey, pose="idle", bob=0):
    """Draw weapon overlay aligned to Ragnaar's hand grip (hx, hy) + fist wrap."""
    fr = new_frame(64, 64)
    w = WEAPONS[wkey]
    cx = ANCHOR_X
    by = bob
    kind = w["kind"]
    sh, hd, ed = w["shaft"], w["head"], w["edge"]

    if pose == "idle":
        hx, hy = cx + 14, 42 + by
        # Held upright/diagonal at side
        if kind in ("sword_s", "sword_l"):
            ln = 12 if kind == "sword_s" else 17
            rect(fr, hx - 1, hy - ln, hx + 1, hy - 2, hd)
            rect(fr, hx, hy - ln, hx + 1, hy - 2, ed)
            rect(fr, hx - 3, hy - 2, hx + 3, hy - 1, PAL["BR1"])
            rect(fr, hx - 1, hy, hx + 1, hy + 4, sh)
        elif kind == "spear":
            rect(fr, hx - 1, hy - 22, hx + 1, hy + 10, sh)
            rect(fr, hx - 2, hy - 26, hx + 2, hy - 21, hd)
            px(fr, hx, hy - 28, ed)
        elif kind == "club":
            rect(fr, hx - 1, hy - 10, hx + 1, hy + 3, sh)
            rect(fr, hx - 2, hy - 14, hx + 2, hy - 7, hd)
        elif kind == "hammer":
            rect(fr, hx - 1, hy - 12, hx + 1, hy + 4, sh)
            rect(fr, hx - 5, hy - 16, hx + 5, hy - 10, hd)
            rect(fr, hx + 3, hy - 16, hx + 5, hy - 10, ed)
        elif kind in ("pick", "pick_r"):
            rect(fr, hx - 1, hy - 11, hx + 1, hy + 4, sh)
            rect(fr, hx - 5, hy - 12, hx + 5, hy - 9, hd)
            px(fr, hx + 5, hy - 10, ed)
            px(fr, hx - 5, hy - 10, ed)
            if kind == "pick_r":
                px(fr, hx, hy - 11, PAL["SW"])
        else:  # axe / b_axe
            rect(fr, hx - 1, hy - 11, hx + 1, hy + 4, sh)
            rect(fr, hx, hy - 13, hx + 5, hy - 7, hd)
            if kind == "b_axe":
                rect(fr, hx + 1, hy - 7, hx + 4, hy - 4, hd)
            rect(fr, hx + 4, hy - 13, hx + 5, hy - 7, ed)

    elif pose == "windup":
        hx, hy = cx + 15, 14 + by
        if kind in ("sword_s", "sword_l"):
            ln = 11 if kind == "sword_s" else 15
            rect(fr, hx - 1, hy - ln, hx + 1, hy - 2, hd)
            rect(fr, hx - 3, hy - 2, hx + 3, hy - 1, PAL["BR1"])
            rect(fr, hx - 1, hy, hx + 1, hy + 4, sh)
        elif kind == "spear":
            rect(fr, hx - 12, hy - 1, hx + 10, hy + 1, sh)
            rect(fr, hx + 10, hy - 2, hx + 15, hy + 2, hd)
        else:
            rect(fr, hx - 1, hy - 9, hx + 1, hy + 5, sh)
            rect(fr, hx - 4, hy - 12, hx + 5, hy - 7, hd)
            rect(fr, hx + 4, hy - 12, hx + 5, hy - 7, ed)

    elif pose == "swing":
        hx, hy = cx + 22, 29 + by
        if kind in ("sword_s", "sword_l"):
            ln = 12 if kind == "sword_s" else 17
            rect(fr, hx - 3, hy - 1, hx + 2, hy + 1, sh)
            rect(fr, hx + 2, hy - 3, hx + 3, hy + 3, PAL["BR1"])
            rect(fr, hx + 3, hy - 1, hx + 3 + ln, hy + 1, hd)
            rect(fr, hx + 4, hy - 1, hx + 3 + ln, hy, ed)
        elif kind == "spear":
            rect(fr, hx - 10, hy - 1, hx + 16, hy + 1, sh)
            rect(fr, hx + 16, hy - 2, hx + 22, hy + 2, hd)
            px(fr, hx + 23, hy, ed)
        elif kind == "club":
            rect(fr, hx - 3, hy - 1, hx + 9, hy + 1, sh)
            rect(fr, hx + 6, hy - 3, hx + 12, hy + 3, hd)
        elif kind == "hammer":
            rect(fr, hx - 4, hy - 1, hx + 9, hy + 1, sh)
            rect(fr, hx + 7, hy - 6, hx + 13, hy + 6, hd)
            rect(fr, hx + 11, hy - 6, hx + 13, hy + 6, ed)
        elif kind in ("pick", "pick_r"):
            rect(fr, hx - 4, hy - 1, hx + 9, hy + 1, sh)
            rect(fr, hx + 7, hy - 6, hx + 10, hy + 6, hd)
            px(fr, hx + 10, hy - 6, ed)
            px(fr, hx + 10, hy + 6, ed)
        else:
            rect(fr, hx - 4, hy - 1, hx + 10, hy + 1, sh)
            rect(fr, hx + 7, hy - 6, hx + 12, hy + 5, hd)
            rect(fr, hx + 11, hy - 6, hx + 13, hy + 5, ed)

    elif pose == "slam":
        hx, hy = cx + 22, 40 + by
        for s in range(-3, 10):
            px(fr, hx + s, hy + s, sh)
            px(fr, hx + s, hy + s + 1, sh)
        if kind in ("sword_s", "sword_l"):
            rect(fr, hx + 5, hy + 5, hx + 14, hy + 14, hd)
            px(fr, hx + 15, hy + 15, ed)
        elif kind == "hammer":
            rect(fr, hx + 5, hy + 4, hx + 13, hy + 13, hd)
            rect(fr, hx + 10, hy + 6, hx + 13, hy + 13, ed)
        else:
            rect(fr, hx + 6, hy + 4, hx + 12, hy + 13, hd)
            rect(fr, hx + 10, hy + 6, hx + 13, hy + 14, ed)

    # Re-draw clenched knuckles/thumb OVER shaft at (hx, hy) so grip stays solid
    rect(fr, hx - 1, hy - 2, hx + 2, hy + 2, PAL["SK1"])
    px(fr, hx - 2, hy - 1, PAL["SK2"])
    return fr


# ===========================================================================
# 2. CLOTHING SETS (6-frame idle torso/cape overlays)
# ===========================================================================
CLOTHING_SETS = {
    "rags":                {"name": "Peasant Rags",        "c1": PAL["SB"],  "c2": PAL["SD"],  "belt": PAL["LB3"], "fur": False},
    "leather_tunic":       {"name": "Leather Tunic",       "c1": PAL["LB2"], "c2": PAL["LB3"], "belt": PAL["BR1"], "fur": False},
    "wool_fur_cloak":      {"name": "Wool & Fur Cloak",    "c1": PAL["TB1"], "c2": PAL["TB2"], "belt": PAL["LB2"], "fur": True},
    "chainmail":           {"name": "Norse Chainmail",     "c1": PAL["IG"],  "c2": PAL["SD"],  "belt": PAL["LB3"], "fur": False},
    "scale_shirt":         {"name": "Iron Scale Shirt",    "c1": PAL["SB"],  "c2": PAL["CH2"], "belt": PAL["BR1"], "fur": False},
    "berserker_bear_pelt": {"name": "Berserker Bear-Pelt", "c1": PAL["CH2"], "c2": PAL["CH1"], "belt": PAL["RC1"], "fur": True},
}


def draw_clothing_frame(ckey, bob=0):
    fr = new_frame(64, 64)
    c = CLOTHING_SETS[ckey]
    cx, by = ANCHOR_X, bob
    wb, ww = 13, 11
    for y in range(21 + by, 52 + by):
        ry_loc = y - by
        hw = (wb - (25 - ry_loc) * 2) if ry_loc < 25 else (ww if ry_loc > 46 else (wb if ry_loc < 38 else ww + 1))
        for x in range(cx - hw, cx + hw + 1):
            if ckey in ("chainmail", "scale_shirt"):
                col = PAL["SW"] if (x + y) % 3 == 0 and x < cx + 2 else (c["c2"] if x > cx + hw - 4 else c["c1"])
            elif ckey == "rags":
                col = c["c2"] if (x + y * 2) % 5 == 0 else c["c1"]
            else:
                col = c["c2"] if x > cx + hw - 3 or ry_loc > 49 else c["c1"]
            px(fr, x, y, col)
    if c["fur"]:
        # Chunky shoulder fur mantle
        rect(fr, cx - 14, 21 + by, cx + 14, 26 + by, PAL["LB1"] if ckey == "wool_fur_cloak" else PAL["CH1"])
        rect(fr, cx - 12, 22 + by, cx + 10, 24 + by, PAL["SW"] if ckey == "wool_fur_cloak" else PAL["CH3"])
    # Belt
    rect(fr, cx - ww - 1, 41 + by, cx + ww + 1, 46 + by, PAL["LB3"])
    rect(fr, cx - ww, 42 + by, cx + ww, 45 + by, c["belt"])
    rect(fr, cx + 1, 41 + by, cx + 6, 46 + by, PAL["BR2"])
    rect(fr, cx + 2, 42 + by, cx + 5, 45 + by, PAL["BR1"])
    return fr


# ===========================================================================
# 3. ARMOR PIECES (Helmets + Chest/Gloves/Boots)
# ===========================================================================
HELMETS = {
    "bare":             {"name": "Bare Head"},
    "leather_cap":      {"name": "Leather Cap"},
    "horned":           {"name": "Horned Helm"},
    "nasal_helm":       {"name": "Nasal Helm"},
    "full_viking_helm": {"name": "Full Viking Helm"},
}


def draw_helmet_frame(hkey, bob=0):
    fr = new_frame(64, 64)
    cx, by = ANCHOR_X, bob
    if hkey == "bare":
        return fr
    if hkey == "leather_cap":
        rect(fr, cx - 5, 11 + by, cx + 5, 14 + by, PAL["LB2"])
        rect(fr, cx - 4, 10 + by, cx + 4, 12 + by, PAL["LB1"])
    elif hkey == "horned":
        rect(fr, cx - 4, 11 + by, cx + 4, 14 + by, PAL["SB"])
        rect(fr, cx - 3, 10 + by, cx + 3, 13 + by, PAL["IG"])
        rect(fr, cx - 6, 8 + by, cx - 4, 11 + by, PAL["SW"])
        rect(fr, cx + 4, 8 + by, cx + 6, 11 + by, PAL["IG"])
    elif hkey == "nasal_helm":
        rect(fr, cx - 5, 10 + by, cx + 5, 14 + by, PAL["IG"])
        rect(fr, cx - 4, 9 + by, cx + 4, 11 + by, PAL["SW"])
        rect(fr, cx, 13 + by, cx + 1, 18 + by, PAL["IG"])  # nasal guard
    elif hkey == "full_viking_helm":
        rect(fr, cx - 5, 10 + by, cx + 5, 15 + by, PAL["SB"])
        rect(fr, cx - 4, 9 + by, cx + 4, 11 + by, PAL["BR1"])
        rect(fr, cx - 5, 15 + by, cx - 2, 18 + by, PAL["IG"])  # cheek guard
        rect(fr, cx + 2, 15 + by, cx + 5, 18 + by, PAL["IG"])
        rect(fr, cx, 14 + by, cx + 1, 18 + by, PAL["BR1"])
    return fr


# ===========================================================================
# 4. SHIELD TYPES (Wooden, 3 Painted, Iron-Rimmed, Runic)
# ===========================================================================
SHIELDS = {
    "none":           {"name": "No Shield"},
    "wooden_round":   {"name": "Wooden Round Shield"},
    "painted_raven":  {"name": "Painted Raven Shield"},
    "painted_sun":    {"name": "Painted Sun Shield"},
    "painted_dragon": {"name": "Painted Dragon Shield"},
    "iron_rimmed":    {"name": "Iron-Rimmed Shield"},
    "runic":          {"name": "Runic Shield"},
}


def draw_shield_frame(skey, bob=0):
    fr = new_frame(64, 64)
    if skey == "none":
        return fr
    sx, sy = ANCHOR_X + 6, 33 + bob
    for ry in range(-8, 9):
        for rx in range(-4, 5):
            if (rx * rx) / 16.0 + (ry * ry) / 64.0 <= 1.0:
                rim = abs(rx) >= 3 or abs(ry) >= 7
                boss = abs(rx) <= 1 and abs(ry) <= 2
                if skey == "wooden_round":
                    col = PAL["LB3"] if rim else (PAL["IG"] if boss else PAL["LB2"])
                elif skey == "painted_raven":
                    col = PAL["IG"] if rim else (PAL["SW"] if boss else (PAL["CH1"] if ry < 0 else PAL["TB2"]))
                elif skey == "painted_sun":
                    col = PAL["BR1"] if rim else (PAL["SW"] if boss else PAL["FO1"])
                elif skey == "painted_dragon":
                    col = PAL["BR2"] if rim else (PAL["BR1"] if boss else PAL["RC1"])
                elif skey == "iron_rimmed":
                    col = PAL["SW"] if rim else (PAL["BR1"] if boss else PAL["LB2"])
                else:  # runic
                    col = PAL["CY1"] if rim else (PAL["SW"] if boss else PAL["CH1"])
                px(fr, sx + rx, sy + ry, col)
    return fr


def main():
    catalog = {
        "anchor": [ANCHOR_X, ANCHOR_Y],
        "frame_size": [64, 64],
        "rarity_tiers": {k: {"label": v["label"], "stat_mult": v["stat_mult"]} for k, v in RARITY_TIERS.items()},
        "weapons": {},
        "clothing": {},
        "helmets": {},
        "shields": {},
    }

    # 1. Generate Weapons (idle + 3-frame attack)
    for wkey, winfo in WEAPONS.items():
        idle_frs = [draw_weapon_pose(wkey, "idle", bob=(1 if f in (2, 3) else 0)) for f in range(6)]
        atk_frs = [
            draw_weapon_pose(wkey, "windup"),
            draw_weapon_pose(wkey, "swing"),
            draw_weapon_pose(wkey, "slam"),
        ]
        catalog["weapons"][wkey] = {
            "name": winfo["name"],
            "base_damage": winfo["dmg"],
            "idle": save_layer_sheet("weapons", f"weapon_{wkey}_idle_sheet", idle_frs, fps=8),
            "attack": save_layer_sheet("weapons", f"weapon_{wkey}_attack_sheet", atk_frs, fps=10),
        }

    # 2. Generate Clothing Sets (6f idle)
    for ckey, cinfo in CLOTHING_SETS.items():
        frs = [draw_clothing_frame(ckey, bob=(1 if f in (2, 3) else 0)) for f in range(6)]
        catalog["clothing"][ckey] = {
            "name": cinfo["name"],
            "idle": save_layer_sheet("clothing", f"clothing_{ckey}_idle_sheet", frs, fps=8),
        }

    # 3. Generate Helmets (6f idle)
    for hkey, hinfo in HELMETS.items():
        frs = [draw_helmet_frame(hkey, bob=(1 if f in (2, 3) else 0)) for f in range(6)]
        catalog["helmets"][hkey] = {
            "name": hinfo["name"],
            "idle": save_layer_sheet("helmets", f"helmet_{hkey}_idle_sheet", frs, fps=8),
        }

    # 4. Generate Shields (6f idle)
    for skey, sinfo in SHIELDS.items():
        frs = [draw_shield_frame(skey, bob=(1 if f in (2, 3) else 0)) for f in range(6)]
        catalog["shields"][skey] = {
            "name": sinfo["name"],
            "idle": save_layer_sheet("shields", f"shield_{skey}_idle_sheet", frs, fps=8),
        }

    # 5. Generate Rarity Showcase (Legend/Epic/Rare/Common glowed Runic Pickaxe & Shield)
    rarity_samples = []
    for rkey in ("common", "rare", "epic", "legendary"):
        w_fr = apply_rarity_glow(draw_weapon_pose("bearded_axe", "idle"), rkey)
        s_fr = apply_rarity_glow(draw_shield_frame("runic"), rkey)
        combo = Image.alpha_composite(s_fr, w_fr)
        rarity_samples.append((rkey, combo))

    # 6. Write Catalog JSON + Sample Loadout JSON
    with open(os.path.join(OUT_DIR, "stage2_equipment_catalog.json"), "w") as f:
        json.dump(catalog, f, indent=2)

    sample_loadout = {
        "character": "ragnaar_option_a",
        "equipped": {
            "clothing": {"id": "berserker_bear_pelt", "rarity": "epic"},
            "helmet":   {"id": "full_viking_helm",    "rarity": "rare"},
            "weapon":   {"id": "bearded_axe",         "rarity": "legendary"},
            "pickaxe":  {"id": "pickaxe_runic",       "rarity": "legendary"},
            "shield":   {"id": "runic",               "rarity": "epic"},
        },
    }
    with open(os.path.join(OUT_DIR, "stage2_loadout.json"), "w") as f:
        json.dump(sample_loadout, f, indent=2)

    # 7. Export Preview Sheet
    prev = Image.new("RGB", (920, 620), (130, 130, 130))
    dr = ImageDraw.Draw(prev)
    dr.text((16, 12), "STAGE 2: WEAPONS (11), CLOTHING (6), HELMETS (5), SHIELDS (7) & RARITIES (4)", fill=PAL["BR1"][:3])

    # Row 1: Weapons (swing pose at 1.5x -> 96x96)
    dr.text((16, 40), "WEAPONS (SWING):", fill=PAL["SW"][:3])
    for i, wkey in enumerate(WEAPONS):
        im = draw_weapon_pose(wkey, "swing").resize((80, 80), Image.NEAREST)
        x = 16 + i * 82
        prev.paste(im, (x, 58), im)
        dr.text((x, 140), wkey[:9], fill=PAL["SW"][:3])

    # Row 2: Clothing Sets
    dr.text((16, 175), "CLOTHING SETS:", fill=PAL["SW"][:3])
    for i, ckey in enumerate(CLOTHING_SETS):
        im = draw_clothing_frame(ckey).resize((96, 96), Image.NEAREST)
        x = 16 + i * 110
        prev.paste(im, (x, 195), im)
        dr.text((x, 294), ckey[:13], fill=PAL["SW"][:3])

    # Row 3: Helmets + Shields
    dr.text((16, 330), "HELMETS & SHIELDS:", fill=PAL["SW"][:3])
    for i, hkey in enumerate(HELMETS):
        im = draw_helmet_frame(hkey).resize((88, 88), Image.NEAREST)
        x = 16 + i * 92
        prev.paste(im, (x, 350), im)
        dr.text((x, 440), hkey[:11], fill=PAL["SW"][:3])
    for i, skey in enumerate([k for k in SHIELDS if k != "none"]):
        im = draw_shield_frame(skey).resize((88, 88), Image.NEAREST)
        x = 480 + i * 72
        prev.paste(im, (x, 350), im)
        dr.text((x, 440), skey.replace("painted_", "")[:9], fill=PAL["SW"][:3])

    # Row 4: Rarity Tiers
    dr.text((16, 480), "RARITY TIERS (COMMON / RARE / EPIC / LEGENDARY):", fill=PAL["SW"][:3])
    for i, (rkey, rim) in enumerate(rarity_samples):
        im = rim.resize((96, 96), Image.NEAREST)
        x = 16 + i * 120
        prev.paste(im, (x, 500), im)
        dr.text((x + 12, 598), rkey.upper(), fill=PAL["SW"][:3])

    prev_path = os.path.join(OUT_DIR, "ragnaar_stage2_equipment_preview.png")
    prev.save(prev_path)

    # Zip bundle
    zip_path = os.path.join(OUT_DIR, "ragnaar_stage2_assets.zip")
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.write(os.path.join(OUT_DIR, "stage2_equipment_catalog.json"), "stage2_equipment_catalog.json")
        zf.write(os.path.join(OUT_DIR, "stage2_loadout.json"), "stage2_loadout.json")
        for root, _, files in os.walk(LAYERS_DIR):
            for fn in sorted(files):
                full = os.path.join(root, fn)
                zf.write(full, os.path.relpath(full, OUT_DIR))

    print(f"Stage 2 built: {len(WEAPONS)} weapons, {len(CLOTHING_SETS)} clothing, {len(HELMETS)} helmets, {len(SHIELDS)} shields -> {zip_path}")


if __name__ == "__main__":
    main()
