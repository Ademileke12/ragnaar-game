#!/usr/bin/env python3
"""
RAGNAAR - Stage 1 Complete Asset Generator (Option A Locked: Outlineless Indie Style)
Generates:
  - All 10 Ragnaar player animation spritesheets (64x64, feet anchored y=58)
  - All 8 enemy & boss spritesheets (64x64 enemies, 128x128 bosses) + arrow projectile
  - 5 VFX spritesheets (hit_sparks, impact_flash, dust_puffs, slash_arcs, death_poofs)
  - Master JSON Atlas (stage1_atlas.json) + ragnaar_stage1_assets.zip
  - 3 crisp 2x/3x preview sheets for visual sign-off
"""

import json
import math
import os
import zipfile
from PIL import Image, ImageDraw

import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from stage1_palette_and_variants import PAL, HEX, ANCHOR_X, ANCHOR_Y, px, rect

OUT_DIR = "/home/ademileke/ubjar/ragnaar_game/assets/stage1"
SHEETS_DIR = os.path.join(OUT_DIR, "sheets")
os.makedirs(SHEETS_DIR, exist_ok=True)


def lpx(img, x, y, col):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((int(x), int(y)), col)


def lrect(img, x0, y0, x1, y1, col):
    for y in range(max(0, int(y0)), min(img.height, int(y1) + 1)):
        for x in range(max(0, int(x0)), min(img.width, int(x1) + 1)):
            img.putpixel((x, y), col)


def new_frame(w=64, h=64):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def save_sheet(name, frames, fw=64, fh=64, fps=10, anchor=(32, 58)):
    n = len(frames)
    sheet = Image.new("RGBA", (fw * n, fh), (0, 0, 0, 0))
    for i, fr in enumerate(frames):
        sheet.paste(fr, (i * fw, 0))
    out_png = os.path.join(SHEETS_DIR, f"{name}.png")
    sheet.save(out_png)
    return {
        "file": f"sheets/{name}.png",
        "frame_width": fw,
        "frame_height": fh,
        "frames": n,
        "fps": fps,
        "anchor": list(anchor),
    }


# ===========================================================================
# 1. MODULAR RAGNAAR OPTION A FRAME COMPOSITOR (WITH POSE & WEAPON PARAMS)
# ===========================================================================
def draw_ragnaar_pose(
    dx=0, dy=0,
    bob=0,
    beard_sway=0,
    leg_mode="idle", leg_phase=0,
    arm_l_pose="idle", arm_r_pose="idle",
    weapon=None, shield=False,
    hurt=False, dead=False, roll_phase=None,
    power_fx=None,
):
    """Render one 64x64 Option A Ragnaar frame with feet anchored at y=58 (unless jumping/rolling)."""
    fr = new_frame(64, 64)
    cx = ANCHOR_X + dx

    if roll_phase is not None:
        # Compact tumbling barrel-chested dodge roll at y=42..58
        ry = 48
        ang = roll_phase * 60
        ball = new_frame(28, 28)
        rect(ball, 4, 4, 23, 23, PAL["FG1"])
        for y in range(4, 24):
            for x in range(4, 24):
                if ((x + y) % 6) < 2:
                    px(ball, x, y, PAL["RC1"])
        rect(ball, 5, 11, 22, 15, PAL["LB2"])  # leather belt
        rect(ball, 12, 11, 15, 15, PAL["BR1"]) # brass buckle
        rect(ball, 8, 2, 18, 6, PAL["IG"])     # helm glimpse
        rot = ball.rotate(-ang, resample=Image.NEAREST)
        rect(fr, cx - 12, 57, cx + 12, 58, (36, 34, 42, 140))
        fr.paste(rot, (cx - 14, ry - 14), rot)
        return fr

    if dead:
        # Fallen horizontally on ground at y=48..58 (no gore!)
        rect(fr, cx - 18, 56, cx + 18, 58, (36, 34, 42, 140))
        rect(fr, cx - 16, 46, cx + 10, 56, PAL["FG2"])
        rect(fr, cx - 12, 47, cx + 6, 55, PAL["RC1"])
        rect(fr, cx - 2, 46, cx + 2, 56, PAL["LB2"])
        rect(fr, cx, 49, cx + 2, 52, PAL["BR1"])
        rect(fr, cx - 20, 47, cx - 13, 54, PAL["CH1"])
        rect(fr, cx - 22, 48, cx - 18, 53, PAL["IG"])  # fallen helm
        return fr

    # Ground shadow (shrinks when jumping!)
    sh_w = max(6, 15 - abs(dy) // 2)
    rect(fr, cx - sh_w, 57, cx + sh_w - 2, 58, (36, 34, 42, 140))

    by = dy + bob  # upper body vertical offset

    # 1. Cape behind
    rect(fr, cx - 14, 24 + by, cx - 2, 49 + by, PAL["RC2"])
    rect(fr, cx - 15 - beard_sway, 32 + by, cx - 5, 51 + by, PAL["LB3"])

    # 2. Boots (feet strictly at y=58 + dy!)
    if leg_mode == "idle":
        lx, rx = cx - 8, cx + 4
        ly, ry = 51 + dy, 51 + dy
    elif leg_mode in ("walk", "run"):
        stride = [0, 3, 5, 3, 0, -3, -5, -3][leg_phase % 8]
        lift_l = -2 if leg_phase in (1, 2, 3) else 0
        lift_r = -2 if leg_phase in (5, 6, 7) else 0
        lx, rx = cx - 6 + stride, cx + 2 - stride
        ly, ry = 51 + dy + lift_l, 51 + dy + lift_r
    elif leg_mode == "lunge":
        lx, rx = cx - 11, cx + 6
        ly, ry = 51 + dy, 51 + dy
    else:  # jump/tuck
        lx, rx = cx - 8, cx + 4
        ly, ry = 48 + dy, 49 + dy

    rect(fr, lx, ly, lx + 4, ly + 6, PAL["LB3"])
    rect(fr, lx + 1, ly, lx + 3, ly + 4, PAL["LB2"])
    rect(fr, lx, ly + 5, lx + 5, ly + 6, PAL["LB3"])
    rect(fr, rx, ry, rx + 4, ry + 6, PAL["LB3"])
    rect(fr, rx + 1, ry, rx + 3, ry + 4, PAL["LB2"])
    rect(fr, rx, ry + 5, rx + 5, ry + 6, PAL["LB3"])

    # 3. Barrel-Chested Tartan Tunic (Option A!)
    wb, ww = 13, 11
    for y in range(21 + by, 52 + by):
        ry_loc = y - by
        hw = (wb - (25 - ry_loc) * 2) if ry_loc < 25 else (ww if ry_loc > 46 else (wb if ry_loc < 38 else ww + 1))
        for x in range(cx - hw, cx + hw + 1):
            diag = ((x - cx) + (ry_loc - 21)) % 6
            diag2 = ((x - cx) - (ry_loc - 21)) % 6
            if hurt:
                col = PAL["SW"] if (x + y) % 2 == 0 else PAL["FO1"]
            elif x > cx + hw - 3 or ry_loc > 49:
                col = PAL["FG2"]
            elif diag < 2 or diag2 < 1:
                col = PAL["RC1"]
            else:
                col = PAL["FG1"]
            px(fr, x, y, col)

    # 4. Wide Leather Belt & Brass Buckle
    rect(fr, cx - ww - 1, 41 + by, cx + ww + 1, 46 + by, PAL["LB3"])
    rect(fr, cx - ww, 42 + by, cx + ww, 45 + by, PAL["LB2"])
    rect(fr, cx + 1, 41 + by, cx + 6, 46 + by, PAL["BR2"])
    rect(fr, cx + 2, 42 + by, cx + 5, 45 + by, PAL["BR1"])
    rect(fr, cx + 3, 43 + by, cx + 4, 44 + by, PAL["LB3"])

    # 5. Far (Right) Arm + Hand-Gripped Weapon
    # Determine hand grip center (hx, hy) so arm, shaft, and clenched fingers align!
    if arm_r_pose == "idle":
        # Upper arm + forearm + iron bracer + relaxed fist
        rect(fr, cx + 11, 25 + by, cx + 16, 36 + by, PAL["SK3"])
        rect(fr, cx + 12, 27 + by, cx + 15, 34 + by, PAL["SK2"])
        rect(fr, cx + 11, 24 + by, cx + 16, 27 + by, PAL["LB3"])  # shoulder leather
        rect(fr, cx + 12, 35 + by, cx + 16, 40 + by, PAL["IG"])   # bracer
        hx, hy = cx + 14, 42 + by
    elif arm_r_pose == "windup":
        # Raised shoulder & forearm holding axe overhead
        rect(fr, cx + 11, 22 + by, cx + 16, 29 + by, PAL["SK2"])
        rect(fr, cx + 13, 15 + by, cx + 17, 23 + by, PAL["IG"])   # bracer
        hx, hy = cx + 15, 14 + by
    elif arm_r_pose == "swing":
        # Extended forward arm & bracer
        rect(fr, cx + 11, 26 + by, cx + 17, 32 + by, PAL["SK2"])
        rect(fr, cx + 16, 27 + by, cx + 21, 32 + by, PAL["IG"])   # bracer
        hx, hy = cx + 22, 29 + by
    elif arm_r_pose == "uppercut":
        # Low-to-high rising reverse cleave arm
        rect(fr, cx + 11, 24 + by, cx + 17, 31 + by, PAL["SK2"])
        rect(fr, cx + 16, 20 + by, cx + 21, 26 + by, PAL["IG"])   # bracer
        hx, hy = cx + 21, 19 + by
    elif arm_r_pose == "slam":
        # Angled downward driving arm
        rect(fr, cx + 11, 28 + by, cx + 17, 35 + by, PAL["SK2"])
        rect(fr, cx + 16, 33 + by, cx + 21, 39 + by, PAL["IG"])   # bracer
        hx, hy = cx + 22, 40 + by
    elif arm_r_pose == "victory":
        # Raised triumphant arm
        rect(fr, cx + 11, 18 + by, cx + 16, 27 + by, PAL["SK1"])
        rect(fr, cx + 12, 14 + by, cx + 16, 19 + by, PAL["IG"])   # bracer
        hx, hy = cx + 14, 12 + by
    else:
        hx, hy = cx + 14, 42 + by

    # Draw palm behind shaft first
    rect(fr, hx - 2, hy - 2, hx + 2, hy + 2, PAL["SK3"])

    # X-Type Double-Bladed Viking Battle Axe passing THROUGH (hx, hy)
    if weapon == "windup":
        rect(fr, hx - 1, hy - 9, hx + 1, hy + 5, PAL["LB2"])
        px(fr, hx, hy + 6, PAL["BR2"])  # pommel
        # Double-bit X-axe head (symmetrical blades left & right)
        rect(fr, hx - 6, hy - 13, hx - 1, hy - 6, PAL["IG"])
        rect(fr, hx + 1, hy - 13, hx + 6, hy - 6, PAL["IG"])
        rect(fr, hx - 2, hy - 11, hx + 2, hy - 8, PAL["SB"])
        rect(fr, hx - 6, hy - 12, hx - 5, hy - 7, PAL["SW"])
        rect(fr, hx + 5, hy - 12, hx + 6, hy - 7, PAL["SW"])
    elif weapon == "swing":
        # Horizontal-forward X-axe
        rect(fr, hx - 4, hy - 1, hx + 10, hy + 1, PAL["LB2"])
        px(fr, hx - 5, hy, PAL["BR2"])
        rect(fr, hx + 7, hy - 7, hx + 13, hy - 1, PAL["IG"])
        rect(fr, hx + 7, hy + 1, hx + 13, hy + 7, PAL["IG"])
        rect(fr, hx + 8, hy - 2, hx + 11, hy + 2, PAL["SB"])
        rect(fr, hx + 12, hy - 6, hx + 13, hy - 2, PAL["SW"])
        rect(fr, hx + 12, hy + 2, hx + 13, hy + 6, PAL["SW"])
    elif weapon == "uppercut":
        # Angled upward X-axe rising cleave
        for step in range(-3, 10):
            px(fr, hx + step, hy - step, PAL["LB2"])
            px(fr, hx + step, hy - step + 1, PAL["LB3"])
        px(fr, hx - 4, hy + 3, PAL["BR2"])
        rect(fr, hx + 5, hy - 14, hx + 11, hy - 8, PAL["IG"])
        rect(fr, hx + 9, hy - 10, hx + 14, hy - 4, PAL["IG"])
        rect(fr, hx + 8, hy - 11, hx + 11, hy - 7, PAL["SB"])
        rect(fr, hx + 6, hy - 14, hx + 10, hy - 13, PAL["SW"])
        rect(fr, hx + 13, hy - 9, hx + 14, hy - 5, PAL["SW"])
    elif weapon == "slam":
        # Diagonal-downward X-axe driving into ground
        for step in range(-3, 10):
            px(fr, hx + step, hy + step, PAL["LB2"])
            px(fr, hx + step, hy + step + 1, PAL["LB3"])
        px(fr, hx - 4, hy - 3, PAL["BR2"])
        rect(fr, hx + 5, hy + 4, hx + 11, hy + 11, PAL["IG"])
        rect(fr, hx + 9, hy + 8, hx + 14, hy + 14, PAL["IG"])
        rect(fr, hx + 7, hy + 6, hx + 11, hy + 10, PAL["SB"])
        rect(fr, hx + 10, hy + 13, hx + 14, hy + 14, PAL["SW"])
    elif weapon == "victory":
        rect(fr, hx - 1, hy - 10, hx + 1, hy + 4, PAL["LB2"])
        px(fr, hx, hy + 5, PAL["BR2"])
        rect(fr, hx - 6, hy - 14, hx - 1, hy - 7, PAL["IG"])
        rect(fr, hx + 1, hy - 14, hx + 6, hy - 7, PAL["IG"])
        rect(fr, hx - 6, hy - 13, hx - 5, hy - 8, PAL["SW"])
        rect(fr, hx + 5, hy - 13, hx + 6, hy - 8, PAL["SW"])

    # Draw clenched fingers & thumb OVER the weapon shaft so hand visibly grips it!
    rect(fr, hx - 1, hy - 2, hx + 2, hy + 2, PAL["SK1"])
    px(fr, hx - 2, hy - 1, PAL["SK2"])  # thumb wrap
    px(fr, hx + 2, hy + 1, PAL["SK3"])  # knuckle shade

    # 6. Hair, Head, Beard, Horned Helm
    rect(fr, cx - 5, 13 + by, cx + 5, 22 + by, PAL["CH1"])
    rect(fr, cx - 6, 16 + by, cx - 3, 25 + by, PAL["CH2"])
    rect(fr, cx - 3, 14 + by, cx + 4, 21 + by, PAL["SK2"])
    rect(fr, cx - 2, 15 + by, cx + 2, 19 + by, PAL["SK1"])
    px(fr, cx - 1, 16 + by, PAL["SW"])
    px(fr, cx + 2, 16 + by, PAL["SW"])

    rect(fr, cx - 3 + beard_sway, 18 + by, cx + 5 + beard_sway, 29 + by, PAL["CH1"])
    rect(fr, cx - 2 + beard_sway, 20 + by, cx + 4 + beard_sway, 32 + by, PAL["CH2"])
    rect(fr, cx - 1 + beard_sway, 30 + by, cx + 3 + beard_sway, 34 + by, PAL["CH1"])
    px(fr, cx + beard_sway, 23 + by, PAL["CH3"])
    px(fr, cx + 2 + beard_sway, 26 + by, PAL["CH3"])
    px(fr, cx + 1 + beard_sway, 20 + by, PAL["SW"])

    rect(fr, cx - 4, 11 + by, cx + 4, 14 + by, PAL["SB"])
    rect(fr, cx - 3, 10 + by, cx + 3, 13 + by, PAL["IG"])
    rect(fr, cx - 6, 8 + by, cx - 4, 11 + by, PAL["SW"])
    rect(fr, cx + 4, 8 + by, cx + 6, 11 + by, PAL["IG"])

    # 7. Near (Left) Arm + Optional Round Shield
    if arm_l_pose == "idle":
        rect(fr, cx - 16, 27 + by, cx - 11, 46 + by, PAL["SK2"])
        rect(fr, cx - 15, 31 + by, cx - 12, 41 + by, PAL["SK1"])
        rect(fr, cx - 16, 24 + by, cx - 11, 29 + by, PAL["LB2"])
        rect(fr, cx - 16, 42 + by, cx - 11, 45 + by, PAL["SB"])
        rect(fr, cx - 15, 42 + by, cx - 12, 44 + by, PAL["IG"])
    elif arm_l_pose == "block":
        rect(fr, cx - 15, 29 + by, cx - 8, 38 + by, PAL["SK1"])
    elif arm_l_pose == "bash":
        rect(fr, cx - 10, 29 + by, cx + 2, 36 + by, PAL["SK1"])

    if shield:
        sx = cx + (14 if arm_l_pose == "bash" else 6)
        sy = 33 + by
        for ry in range(-8, 9):
            for rx in range(-4, 5):
                if (rx * rx) / 16.0 + (ry * ry) / 64.0 <= 1.0:
                    col = PAL["IG"] if abs(rx) >= 3 or abs(ry) >= 7 else (PAL["BR1"] if abs(rx) <= 1 and abs(ry) <= 2 else PAL["LB2"])
                    px(fr, sx + rx, sy + ry, col)

    # 8. Powerful Move Visual Effects (Lightning Strike, Slam Shockwave, Slash Arcs, Bash Wave)
    if power_fx == "charge":
        # Crackling lightning aura around raised axe
        for sx_p, sy_p in [(hx - 4, hy - 14), (hx + 8, hy - 10), (hx + 2, hy - 17), (hx - 6, hy - 6)]:
            px(fr, sx_p, sy_p, PAL["CY1"])
            px(fr, sx_p + 1, sy_p - 1, PAL["SW"])
    elif power_fx == "cleave":
        # Wide bright cyan+white overhead cleave arc
        for deg in range(-55, 45, 5):
            rad = math.radians(deg)
            ax = int(cx + 14 + math.cos(rad) * 16)
            ay = int(28 + by + math.sin(rad) * 18)
            rect(fr, ax, ay, ax + 1, ay + 1, PAL["CY1"])
            px(fr, ax + 1, ay, PAL["SW"])
    elif power_fx == "lightning_slam":
        # Jagged vertical lightning bolt striking the axe impact point (ix, 55) + ground shockwave!
        ix = min(61, hx + 11)
        bolt_pts = [(ix - 3, 2), (ix + 2, 12), (ix - 2, 22), (ix + 3, 32), (ix - 1, 43), (ix, 55)]
        for i in range(len(bolt_pts) - 1):
            x0, y0 = bolt_pts[i]
            x1, y1 = bolt_pts[i + 1]
            steps = max(1, abs(y1 - y0))
            for s in range(steps + 1):
                bx = int(x0 + (x1 - x0) * s / steps)
                by_p = int(y0 + (y1 - y0) * s / steps)
                rect(fr, bx - 1, by_p, bx + 1, by_p, PAL["CY1"])
                px(fr, bx, by_p, PAL["SW"])
        # Ground shockwave ring + fire/gold impact sparks
        rect(fr, ix - 10, 54, ix + 6, 57, PAL["BR1"])
        rect(fr, ix - 7, 55, ix + 4, 57, PAL["SW"])
        for sp_x, sp_y in [(ix - 11, 50), (ix + 5, 49), (ix - 6, 47), (ix + 2, 51)]:
            px(fr, sp_x, sp_y, PAL["FO1"])
            px(fr, sp_x, sp_y + 1, PAL["BR1"])
    elif power_fx == "slash":
        # Crisp white/silver light-attack slash arc
        for deg in range(-35, 35, 6):
            rad = math.radians(deg)
            ax = int(cx + 16 + math.cos(rad) * 14)
            ay = int(30 + by + math.sin(rad) * 12)
            px(fr, ax, ay, PAL["SW"])
            px(fr, ax - 1, ay, PAL["IG"])
    elif power_fx == "finisher":
        # Heavy combo finisher gold/white slash + ground spark
        for deg in range(-45, 50, 5):
            rad = math.radians(deg)
            ax = int(cx + 16 + math.cos(rad) * 16)
            ay = int(32 + by + math.sin(rad) * 15)
            rect(fr, ax, ay, ax + 1, ay + 1, PAL["BR1"])
            px(fr, ax + 1, ay, PAL["SW"])
    elif power_fx == "bash_wave":
        # Kinetic shield-bash shockwave in front of shield
        rect(fr, cx + 20, 26 + by, cx + 22, 40 + by, PAL["CY1"])
        rect(fr, cx + 22, 28 + by, cx + 24, 38 + by, PAL["SW"])
        px(fr, cx + 25, 30 + by, PAL["BR1"])
        px(fr, cx + 25, 36 + by, PAL["BR1"])

    return fr


# ===========================================================================
# 2. ENEMY & BOSS SPRITE GENERATORS (DISTINCT SILHOUETTES & COLOR IDENTITIES)
# ===========================================================================
def draw_enemy_frame(etype, action="idle", f=0):
    is_boss = etype in ("frost_giant", "dragon_jarl")
    W_e, H_e = (128, 128) if is_boss else (64, 64)
    fr = new_frame(W_e, H_e)
    cx = W_e // 2
    base_y = 116 if is_boss else 58

    if action == "death" and f >= 3:
        # Clean fallen/dissolved silhouette
        rect(fr, cx - (24 if is_boss else 14), base_y - 6, cx + (24 if is_boss else 14), base_y, (44, 42, 48, 160))
        return fr

    bob = -1 if (action == "idle" and f % 4 in (1, 2)) else (-(f % 2) if action == "walk" else 0)
    hurt = (action == "hurt")

    if etype == "wolf":
        # Low fast horizontal 4-legged Norse wolf (charcoal + silver fur)
        stride = [0, 3, -2, 2][f % 4] if action == "walk" else 0
        lunge = -5 if action == "attack" else 0
        rect(fr, cx - 14 + lunge, base_y - 1, cx + 14 + lunge, base_y, (36, 34, 42, 140))
        c_fur = PAL["SW"] if hurt else PAL["CH2"]
        c_hi = PAL["SW"] if hurt else PAL["SB"]
        rect(fr, cx - 12 + lunge, base_y - 14 + bob, cx + 10 + lunge, base_y - 6 + bob, c_fur)
        rect(fr, cx - 10 + lunge, base_y - 14 + bob, cx + 6 + lunge, base_y - 11 + bob, c_hi)
        # Snout facing left toward Ragnaar + ears + tail
        rect(fr, cx - 19 + lunge, base_y - 16 + bob, cx - 11 + lunge, base_y - 10 + bob, c_hi)
        px(fr, cx - 15 + lunge, base_y - 15 + bob, PAL["FO1"])  # fierce orange eye!
        rect(fr, cx + 10 + lunge, base_y - 13 + bob, cx + 17 + lunge, base_y - 10 + bob, c_fur)
        # 4 legs
        rect(fr, cx - 10 + lunge + stride, base_y - 6, cx - 7 + lunge + stride, base_y - 1, PAL["CH1"])
        rect(fr, cx + 6 + lunge - stride, base_y - 6, cx + 9 + lunge - stride, base_y - 1, PAL["CH1"])
        return fr

    if is_boss:
        # 128x128 Bosses (Frost Giant vs Dragon-Helm Jarl) using full 128x128 lrect!
        c_skin = PAL["SW"] if hurt else (PAL["CY1"] if etype == "frost_giant" else PAL["SK2"])
        c_armor = PAL["SW"] if hurt else (PAL["SD"] if etype == "frost_giant" else PAL["CH1"])
        c_sh = PAL["SW"] if hurt else (PAL["SB"] if etype == "frost_giant" else PAL["CH2"])
        c_trim = PAL["IG"] if etype == "frost_giant" else PAL["BR1"]
        lrect(fr, cx - 28, base_y - 2, cx + 28, base_y + 1, (36, 34, 42, 150))
        stride = [0, 4, 0, -4][f % 4] if action == "walk" else 0
        lrect(fr, cx - 18 + stride, base_y - 16, cx - 6 + stride, base_y - 1, PAL["CH1"])
        lrect(fr, cx + 6 - stride, base_y - 16, cx + 18 - stride, base_y - 1, PAL["CH1"])
        # Broad tapered boss torso + fur/scale clusters
        for y in range(base_y - 76 + bob, base_y - 16 + bob):
            hw = 28 if y < base_y - 42 + bob else 22
            lrect(fr, cx - hw, y, cx + hw, y, c_armor)
            lrect(fr, cx - hw + 4, y, cx + 4, y, c_skin if etype == "frost_giant" else c_sh)
        # Belt & buckle
        lrect(fr, cx - 23, base_y - 30 + bob, cx + 23, base_y - 22 + bob, PAL["LB3"])
        lrect(fr, cx - 5, base_y - 30 + bob, cx + 5, base_y - 22 + bob, c_trim)
        # Muscular boss arms (right arm relaxed, left arm grips massive weapon!)
        lrect(fr, cx + 26, base_y - 68 + bob, cx + 34, base_y - 34 + bob, c_skin)
        atk_hit = (action == "attack" and f >= 1)
        if atk_hit:
            # Extended forward-downward arm gripping greataxe / ice-club
            lrect(fr, cx - 40, base_y - 54 + bob, cx - 24, base_y - 44 + bob, c_skin)
            bhx, bhy = cx - 42, base_y - 48 + bob
        else:
            # Raised/ready arm gripping weapon shaft
            lrect(fr, cx - 38, base_y - 72 + bob, cx - 24, base_y - 62 + bob, c_skin)
            bhx, bhy = cx - 40, base_y - 68 + bob

        # Head, Beard & Boss Helm / Ice Crown
        lrect(fr, cx - 10, base_y - 96 + bob, cx + 10, base_y - 76 + bob, c_skin)
        lrect(fr, cx - 8, base_y - 80 + bob, cx + 8, base_y - 62 + bob, PAL["IG"] if etype == "frost_giant" else PAL["CH2"])
        if etype == "dragon_jarl":
            lrect(fr, cx - 14, base_y - 104 + bob, cx + 14, base_y - 92 + bob, PAL["BR1"])
            lrect(fr, cx - 22, base_y - 114 + bob, cx - 12, base_y - 98 + bob, PAL["FO1"])
            lrect(fr, cx + 12, base_y - 114 + bob, cx + 22, base_y - 98 + bob, PAL["FO1"])
        else:
            lrect(fr, cx - 12, base_y - 106 + bob, cx + 12, base_y - 94 + bob, PAL["SW"])
        lpx(fr, cx - 4, base_y - 88 + bob, PAL["FO1"])
        lpx(fr, cx + 4, base_y - 88 + bob, PAL["FO1"])

        # Boss Weapon shaft passing THROUGH fist (bhx, bhy) + clenched fist over shaft
        lrect(fr, bhx - 4, bhy - 4, bhx + 4, bhy + 4, c_sh)  # palm behind
        if atk_hit:
            # Forward-downward slam shaft + massive blade/club
            for st in range(-6, 18):
                lrect(fr, bhx - st, bhy + st, bhx - st + 2, bhy + st + 2, PAL["LB2"])
            lrect(fr, bhx - 24, bhy + 12, bhx - 10, bhy + 34, c_trim)
            lrect(fr, bhx - 26, bhy + 15, bhx - 20, bhy + 32, PAL["SW"])
            # Boss slam shockwave FX (ice burst for Frost Giant, fire/lightning for Dragon Jarl)
            fx_c = PAL["CY1"] if etype == "frost_giant" else PAL["FO1"]
            lrect(fr, bhx - 34, base_y - 6, bhx - 4, base_y, fx_c)
            lrect(fr, bhx - 26, base_y - 10, bhx - 12, base_y - 2, PAL["SW"])
            lpx(fr, bhx - 28, base_y - 14, fx_c)
            lpx(fr, bhx - 10, base_y - 13, PAL["BR1"])
        else:
            # Upright shaft in fist
            lrect(fr, bhx - 2, bhy - 22, bhx + 2, bhy + 12, PAL["LB2"])
            lrect(fr, bhx - 8, bhy - 32, bhx + 6, bhy - 14, c_trim)
            lrect(fr, bhx - 10, bhy - 30, bhx - 5, bhy - 16, PAL["SW"])
        # Clenched boss fingers/knuckles OVER shaft
        lrect(fr, bhx - 3, bhy - 3, bhx + 3, bhy + 3, c_skin)
        return fr

    # Standard 64x64 Enemies (barrel-chested indie silhouettes, helms/hoods, distinct gear!)
    pal_map = {
        "raider_grunt": (PAL["RC1"], PAL["RC2"], PAL["SK2"], PAL["SB"],  PAL["LB2"]),
        "shield_wall":  (PAL["TB1"], PAL["TB2"], PAL["SK2"], PAL["IG"],  PAL["SD"]),
        "archer":       (PAL["FG1"], PAL["FG2"], PAL["SK2"], PAL["LB1"], PAL["CH2"]),
        "berserker":    (PAL["FO2"], PAL["RC2"], PAL["SK1"], PAL["BL1"], PAL["BL2"]),
        "draugr":       (PAL["DM1"], PAL["CH1"], PAL["DM1"], PAL["CY1"], PAL["SD"]),
    }
    t_col, s_col, sk_col, acc_col, hair_col = pal_map[etype]
    if hurt:
        t_col = s_col = sk_col = hair_col = PAL["SW"]

    rect(fr, cx - 11, base_y - 1, cx + 11, base_y, (36, 34, 42, 140))
    stride = [0, 3, 0, -3][f % 4] if action == "walk" else 0
    rect(fr, cx - 7 + stride, base_y - 7, cx - 3 + stride, base_y - 1, PAL["LB3"])
    rect(fr, cx + 3 - stride, base_y - 7, cx + 7 - stride, base_y - 1, PAL["LB3"])
    # Rounded chest torso + leather belt
    for y in range(base_y - 32 + bob, base_y - 6 + bob):
        hw = 10 if y < base_y - 14 + bob else 8
        rect(fr, cx - hw, y, cx + hw, y, t_col)
        rect(fr, cx + 2, y, cx + hw, y, s_col)
    rect(fr, cx - 8, base_y - 14 + bob, cx + 8, base_y - 11 + bob, PAL["LB3"])
    rect(fr, cx - 4, base_y - 14 + bob, cx - 1, base_y - 11 + bob, PAL["BR2"])
    # Muscular arms (right arm relaxed, left arm extends to grip weapon/bow/shield!)
    rect(fr, cx + 10, base_y - 29 + bob, cx + 13, base_y - 15 + bob, sk_col)
    atk_e = (action == "attack" and f >= 1)
    if etype == "shield_wall":
        rect(fr, cx - 13, base_y - 28 + bob, cx - 9, base_y - 19 + bob, sk_col)
        ehx, ehy = cx - 11, base_y - 21 + bob
    elif etype == "archer":
        rect(fr, cx - 16, base_y - 26 + bob, cx - 9, base_y - 22 + bob, sk_col)
        ehx, ehy = cx - 16, base_y - 24 + bob
    elif atk_e:
        rect(fr, cx - 18, base_y - 25 + bob, cx - 9, base_y - 21 + bob, sk_col)
        ehx, ehy = cx - 18, base_y - 23 + bob
    else:
        rect(fr, cx - 15, base_y - 29 + bob, cx - 9, base_y - 25 + bob, sk_col)
        ehx, ehy = cx - 15, base_y - 27 + bob

    # Head, Beard & Helm/Hood
    rect(fr, cx - 4, base_y - 40 + bob, cx + 4, base_y - 32 + bob, sk_col)
    rect(fr, cx - 4, base_y - 34 + bob, cx + 3, base_y - 25 + bob, hair_col)  # beard
    if etype == "archer":
        rect(fr, cx - 5, base_y - 43 + bob, cx + 5, base_y - 38 + bob, s_col)  # hood
    elif etype in ("raider_grunt", "shield_wall"):
        rect(fr, cx - 5, base_y - 43 + bob, cx + 5, base_y - 39 + bob, acc_col)  # iron helm
    px(fr, cx - 2, base_y - 36 + bob, acc_col if etype == "draugr" else PAL["SW"])
    px(fr, cx + 1, base_y - 36 + bob, acc_col if etype == "draugr" else PAL["SW"])

    if etype == "shield_wall":
        rect(fr, cx - 15, base_y - 31 + bob, cx - 6, base_y - 12 + bob, acc_col)
        rect(fr, cx - 13, base_y - 27 + bob, cx - 8, base_y - 16 + bob, t_col)
    elif etype == "archer":
        # Bow stave passing through gripping fist (ehx, ehy)
        rect(fr, ehx, ehy - 10, ehx + 2, ehy + 10, PAL["LB1"])
        rect(fr, ehx - 1, ehy - 2, ehx + 1, ehy + 1, sk_col)  # fingers gripping bow
        if atk_e and f == 1:
            rect(fr, ehx - 8, ehy - 1, ehx + 2, ehy, PAL["SW"])
    else:
        # Weapon shaft passing THROUGH fist (ehx, ehy), then fingers drawn OVER shaft
        if atk_e:
            rect(fr, ehx - 8, ehy - 1, ehx + 4, ehy + 1, PAL["LB2"])
            rect(fr, ehx - 10, ehy - 5, ehx - 5, ehy + 4, acc_col)
            rect(fr, ehx - 11, ehy - 4, ehx - 9, ehy + 3, PAL["SW"])
        else:
            rect(fr, ehx - 1, ehy - 10, ehx + 1, ehy + 4, PAL["LB2"])
            rect(fr, ehx - 5, ehy - 13, ehx + 2, ehy - 7, acc_col)
            rect(fr, ehx - 6, ehy - 12, ehx - 4, ehy - 8, PAL["SW"])
        # Clenched fist over shaft
        rect(fr, ehx - 1, ehy - 1, ehx + 1, ehy + 2, sk_col)
    return fr


# ===========================================================================
# 3. VFX & PROJECTILES
# ===========================================================================
def build_vfx_sheets():
    vfx = {}
    # 1. Hit sparks (4f, 32x32)
    sparks = []
    for f in range(4):
        im = new_frame(32, 32)
        r = 4 + f * 3
        for ang in range(0, 360, 45):
            rad = math.radians(ang + f * 15)
            x, y = int(16 + math.cos(rad) * r), int(16 + math.sin(rad) * r)
            rect(im, x, y, x + 1, y + 1, PAL["FO1"] if f < 2 else PAL["BR1"])
        sparks.append(im)
    vfx["vfx_hit_sparks_sheet"] = save_sheet("vfx_hit_sparks_sheet", sparks, 32, 32, fps=12, anchor=(16, 16))

    # 2. Dust puffs (4f, 32x32)
    dust = []
    for f in range(4):
        im = new_frame(32, 32)
        sz = 6 - f
        rect(im, 16 - sz - f * 2, 22 - sz, 16 + sz - f, 26, PAL["IG"] if f < 2 else PAL["SB"])
        dust.append(im)
    vfx["vfx_dust_puffs_sheet"] = save_sheet("vfx_dust_puffs_sheet", dust, 32, 32, fps=10, anchor=(16, 26))

    # 3. Slash arcs (3f, 48x48)
    slashes = []
    for f in range(3):
        im = new_frame(48, 48)
        for deg in range(-60 + f * 20, 40 + f * 20, 6):
            rad = math.radians(deg)
            x, y = int(20 + math.cos(rad) * 18), int(24 + math.sin(rad) * 18)
            rect(im, x, y, x + 2, y + 2, PAL["SW"] if f == 1 else PAL["IG"])
        slashes.append(im)
    vfx["vfx_slash_arcs_sheet"] = save_sheet("vfx_slash_arcs_sheet", slashes, 48, 48, fps=12, anchor=(24, 24))

    # 4. Death poofs & Blood-free impact flashes (4f, 48x48)
    poofs = []
    for f in range(4):
        im = new_frame(48, 48)
        for dx, dy in [(-8, -4), (8, -6), (0, -10), (-6, 4), (6, 4)]:
            s = max(1, 5 - f)
            rect(im, 24 + dx * (f + 1) // 2 - s, 24 + dy * (f + 1) // 2 - s, 24 + dx * (f + 1) // 2 + s, 24 + dy * (f + 1) // 2 + s, PAL["SB"])
        poofs.append(im)
    vfx["vfx_death_poofs_sheet"] = save_sheet("vfx_death_poofs_sheet", poofs, 48, 48, fps=10, anchor=(24, 24))

    # 5. Arrow projectile (1f, 24x8)
    arr = new_frame(24, 8)
    rect(arr, 2, 3, 18, 4, PAL["LB1"])
    rect(arr, 17, 2, 21, 5, PAL["IG"])
    rect(arr, 1, 1, 4, 6, PAL["SW"])
    vfx["projectile_arrow_sheet"] = save_sheet("projectile_arrow_sheet", [arr], 24, 8, fps=10, anchor=(12, 4))

    # 6. Lightning Strike & Slam Shockwave VFX (4f, 64x64)
    lslam = []
    for f in range(4):
        im = new_frame(64, 64)
        if f in (0, 1):
            pts = [(30, 2), (35, 15), (28, 28), (34, 41), (32, 56)]
            for i in range(len(pts) - 1):
                x0, y0 = pts[i]
                x1, y1 = pts[i + 1]
                steps = max(1, abs(y1 - y0))
                for s in range(steps + 1):
                    bx = int(x0 + (x1 - x0) * s / steps)
                    by_p = int(y0 + (y1 - y0) * s / steps)
                    rect(im, bx - (2 if f == 0 else 1), by_p, bx + (2 if f == 0 else 1), by_p, PAL["CY1"])
                    px(im, bx, by_p, PAL["SW"])
        r = 6 + f * 5
        rect(im, 32 - r, 54 - (1 if f == 0 else 0), 32 + r, 58, PAL["BR1"] if f < 2 else PAL["FO1"])
        rect(im, 32 - r // 2, 55, 32 + r // 2, 58, PAL["SW"])
        lslam.append(im)
    vfx["vfx_lightning_slam_sheet"] = save_sheet("vfx_lightning_slam_sheet", lslam, 64, 64, fps=12, anchor=(32, 58))
    return vfx


def main():
    atlas = {"palette": HEX, "sheets": {}}

    # --- RAGNAAR (OPTION A) ANIMATIONS ---
    atlas["sheets"]["ragnaar_idle_sheet"] = save_sheet(
        "ragnaar_idle_sheet",
        [draw_ragnaar_pose(bob=(1 if f in (2, 3) else 0), beard_sway=(1 if f in (3, 4) else 0)) for f in range(6)],
        fps=8,
    )
    atlas["sheets"]["ragnaar_walk_sheet"] = save_sheet(
        "ragnaar_walk_sheet",
        [draw_ragnaar_pose(leg_mode="walk", leg_phase=f, bob=(-1 if f % 4 == 1 else 0)) for f in range(8)],
        fps=10,
    )
    atlas["sheets"]["ragnaar_run_sheet"] = save_sheet(
        "ragnaar_run_sheet",
        [draw_ragnaar_pose(leg_mode="run", leg_phase=f, bob=(-2 if f % 4 == 1 else 0), beard_sway=1) for f in range(8)],
        fps=12,
    )
    atlas["sheets"]["ragnaar_jump_fall_land_sheet"] = save_sheet(
        "ragnaar_jump_fall_land_sheet",
        [
            draw_ragnaar_pose(dy=-6, leg_mode="jump"),
            draw_ragnaar_pose(dy=-12, leg_mode="jump"),
            draw_ragnaar_pose(dy=-8, leg_mode="jump"),
            draw_ragnaar_pose(dy=-2, leg_mode="jump"),
            draw_ragnaar_pose(dy=0, bob=2, leg_mode="lunge"),
            draw_ragnaar_pose(dy=0, bob=0, leg_mode="idle"),
        ],
        fps=10,
    )
    atlas["sheets"]["ragnaar_light_combo_sheet"] = save_sheet(
        "ragnaar_light_combo_sheet",
        [
            # Hit 1: Quick horizontal slash
            draw_ragnaar_pose(arm_r_pose="windup", weapon="windup"),
            draw_ragnaar_pose(leg_mode="lunge", arm_r_pose="swing", weapon="swing", power_fx="slash"),
            draw_ragnaar_pose(arm_r_pose="swing", weapon="swing"),
            # Hit 2: Rising uppercut cleave with cyan arc
            draw_ragnaar_pose(arm_r_pose="slam", weapon="slam", bob=1),
            draw_ragnaar_pose(leg_mode="lunge", arm_r_pose="uppercut", weapon="uppercut", bob=-1, power_fx="cleave"),
            draw_ragnaar_pose(arm_r_pose="uppercut", weapon="uppercut"),
            # Hit 3: Epic finisher leap & lightning-gold slam!
            draw_ragnaar_pose(arm_r_pose="windup", weapon="windup", dy=-3, power_fx="charge"),
            draw_ragnaar_pose(leg_mode="lunge", arm_r_pose="slam", weapon="slam", bob=2, power_fx="lightning_slam"),
            draw_ragnaar_pose(arm_r_pose="idle"),
        ],
        fps=12,
    )
    atlas["sheets"]["ragnaar_heavy_slam_sheet"] = save_sheet(
        "ragnaar_heavy_slam_sheet",
        [
            draw_ragnaar_pose(arm_r_pose="windup", weapon="windup", power_fx="charge"),
            draw_ragnaar_pose(arm_r_pose="windup", weapon="windup", bob=-2, power_fx="charge"),
            draw_ragnaar_pose(leg_mode="lunge", arm_r_pose="swing", weapon="swing", power_fx="cleave"),
            draw_ragnaar_pose(leg_mode="lunge", arm_r_pose="slam", weapon="slam", bob=2, power_fx="lightning_slam"),
        ],
        fps=10,
    )
    atlas["sheets"]["ragnaar_block_bash_sheet"] = save_sheet(
        "ragnaar_block_bash_sheet",
        [
            draw_ragnaar_pose(arm_l_pose="block", shield=True),
            draw_ragnaar_pose(arm_l_pose="block", shield=True, bob=1),
            draw_ragnaar_pose(leg_mode="lunge", arm_l_pose="bash", shield=True, power_fx="bash_wave"),
            draw_ragnaar_pose(arm_l_pose="block", shield=True),
        ],
        fps=10,
    )
    # Pickaxe Throw (wind-up, release, spinning projectile, pickup)
    pick_frames = [
        draw_ragnaar_pose(arm_r_pose="windup", weapon="windup"),
        draw_ragnaar_pose(leg_mode="lunge", arm_r_pose="swing"),
        draw_ragnaar_pose(arm_r_pose="idle"),
        draw_ragnaar_pose(leg_mode="lunge", bob=2),
    ]
    atlas["sheets"]["ragnaar_pickaxe_throw_sheet"] = save_sheet("ragnaar_pickaxe_throw_sheet", pick_frames, fps=10)

    proj_frames = []
    for f in range(4):
        p_im = new_frame(24, 24)
        rect(p_im, 10, 4, 13, 20, PAL["LB2"])
        rect(p_im, 4, 4, 19, 8, PAL["IG"])
        rect(p_im, 16, 5, 19, 7, PAL["SW"])
        proj_frames.append(p_im.rotate(-f * 90, resample=Image.NEAREST))
    atlas["sheets"]["ragnaar_pickaxe_projectile_sheet"] = save_sheet("ragnaar_pickaxe_projectile_sheet", proj_frames, 24, 24, fps=12, anchor=(12, 12))

    atlas["sheets"]["ragnaar_hurt_death_victory_sheet"] = save_sheet(
        "ragnaar_hurt_death_victory_sheet",
        [
            draw_ragnaar_pose(hurt=True, dx=-2),
            draw_ragnaar_pose(hurt=True, dx=-4),
            draw_ragnaar_pose(dead=True),
            draw_ragnaar_pose(dead=True),
            draw_ragnaar_pose(arm_r_pose="victory", weapon="victory"),
            draw_ragnaar_pose(arm_r_pose="victory", weapon="victory", bob=-1),
        ],
        fps=8,
    )
    atlas["sheets"]["ragnaar_dodge_roll_sheet"] = save_sheet(
        "ragnaar_dodge_roll_sheet",
        [draw_ragnaar_pose(roll_phase=f) for f in range(6)],
        fps=12,
    )

    # --- 8 ENEMIES + BOSSES ---
    enemies = ["raider_grunt", "shield_wall", "archer", "berserker", "draugr", "wolf", "frost_giant", "dragon_jarl"]
    for et in enemies:
        is_b = et in ("frost_giant", "dragon_jarl")
        fw, fh = (128, 128) if is_b else (64, 64)
        anc = (64, 116) if is_b else (32, 58)
        prefix = "boss" if is_b else "enemy"
        for act, nf in [("idle", 4), ("walk", 4), ("attack", 3), ("hurt", 2), ("death", 4)]:
            frs = [draw_enemy_frame(et, act, f) for f in range(nf)]
            atlas["sheets"][f"{prefix}_{et}_{act}_sheet"] = save_sheet(f"{prefix}_{et}_{act}_sheet", frs, fw, fh, fps=10, anchor=anc)

    # --- VFX ---
    atlas["sheets"].update(build_vfx_sheets())

    with open(os.path.join(OUT_DIR, "stage1_atlas.json"), "w") as af:
        json.dump(atlas, af, indent=2)

    # --- ZIP EXPORT ---
    zip_path = os.path.join(OUT_DIR, "ragnaar_stage1_assets.zip")
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.write(os.path.join(OUT_DIR, "stage1_atlas.json"), "stage1_atlas.json")
        for fn in sorted(os.listdir(SHEETS_DIR)):
            zf.write(os.path.join(SHEETS_DIR, fn), f"sheets/{fn}")

    # --- 3 CRISP PREVIEW SHEETS ---
    # 1. Ragnaar Player Preview
    p_rows = [
        ("IDLE (6F)", "ragnaar_idle_sheet"),
        ("WALK (8F)", "ragnaar_walk_sheet"),
        ("RUN (8F)", "ragnaar_run_sheet"),
        ("LIGHT COMBO (9F)", "ragnaar_light_combo_sheet"),
        ("HEAVY / SLAM (4F)", "ragnaar_heavy_slam_sheet"),
        ("BLOCK / BASH (4F)", "ragnaar_block_bash_sheet"),
        ("DODGE ROLL (6F)", "ragnaar_dodge_roll_sheet"),
    ]
    prev_p = Image.new("RGB", (64 * 2 * 9 + 160, len(p_rows) * 140 + 40), (130, 130, 130))
    dp = ImageDraw.Draw(prev_p)
    dp.text((12, 10), "STAGE 1: RAGNAAR (OPTION A) PLAYER ANIMATION SHEETS (2X)", fill=PAL["BR1"][:3])
    for ri, (lbl, sname) in enumerate(p_rows):
        y0 = 36 + ri * 140
        dp.text((12, y0 + 50), lbl, fill=PAL["SW"][:3])
        im = Image.open(os.path.join(SHEETS_DIR, f"{sname}.png"))
        up = im.resize((im.width * 2, im.height * 2), Image.NEAREST)
        prev_p.paste(up, (150, y0), up)
    prev_p.save(os.path.join(OUT_DIR, "ragnaar_stage1_player_preview.png"))

    # 2. Enemies & Bosses Preview
    e_rows = [(et.upper(), f"{'boss' if et in ('frost_giant','dragon_jarl') else 'enemy'}_{et}_attack_sheet", 1 if et in ("frost_giant","dragon_jarl") else 2) for et in enemies]
    prev_e = Image.new("RGB", (680, len(e_rows) * 136 + 40), (130, 130, 130))
    de = ImageDraw.Draw(prev_e)
    de.text((12, 10), "STAGE 1: 8 ENEMIES & BOSSES (ATTACK SHEETS)", fill=PAL["BR1"][:3])
    for ri, (lbl, sname, sc) in enumerate(e_rows):
        y0 = 36 + ri * 136
        de.text((12, y0 + 50), lbl, fill=PAL["SW"][:3])
        im = Image.open(os.path.join(SHEETS_DIR, f"{sname}.png"))
        up = im.resize((im.width * sc, im.height * sc), Image.NEAREST)
        prev_e.paste(up, (140, y0), up)
    prev_e.save(os.path.join(OUT_DIR, "ragnaar_stage1_enemies_preview.png"))

    print(f"Built {len(atlas['sheets'])} spritesheets + stage1_atlas.json + {zip_path}")


if __name__ == "__main__":
    main()
