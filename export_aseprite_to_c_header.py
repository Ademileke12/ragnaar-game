#!/usr/bin/env python3
"""Convert Aseprite-exported PNG sprites into ABGR8888 C arrays for native PS Vita eboot.bin."""
import os
from PIL import Image

BASE = "/home/ademileke/ubjar/ragnaar_game"
OUT_H = os.path.join(BASE, "psvita_pkg", "assets_vita.h")

SPRITES = [
    ("spr_ragnaar_idle",   "assets/stage1/sheets/ragnaar_idle_sheet.png"),
    ("spr_ragnaar_walk",   "assets/stage1/sheets/ragnaar_walk_sheet.png"),
    ("spr_ragnaar_combo",  "assets/stage1/sheets/ragnaar_light_combo_sheet.png"),
    ("spr_ragnaar_slam",   "assets/stage1/sheets/ragnaar_heavy_slam_sheet.png"),
    ("spr_enemy_idle",     "assets/stage1/sheets/enemy_raider_grunt_idle_sheet.png"),
    ("spr_enemy_atk",      "assets/stage1/sheets/enemy_raider_grunt_attack_sheet.png"),
    ("spr_boss_atk",       "assets/stage1/sheets/boss_dragon_jarl_attack_sheet.png"),
    ("spr_vfx_slam",       "assets/stage1/sheets/vfx_lightning_slam_sheet.png"),
    ("spr_longship",       "assets/stage6/obstacles/longship.png"),
    ("spr_door",           "assets/stage6/obstacles/door_open.png"),
    ("spr_ladder",         "assets/stage6/obstacles/ladder.png"),
    ("spr_stairs",         "assets/stage6/obstacles/stairs_right.png"),
]

with open(OUT_H, "w") as f:
    f.write("#ifndef ASSETS_VITA_H\n#define ASSETS_VITA_H\n#include <stdint.h>\n\n")
    for name, rel in SPRITES:
        im = Image.open(os.path.join(BASE, rel)).convert("RGBA")
        w, h = im.size
        f.write(f"#define {name.upper()}_W {w}\n#define {name.upper()}_H {h}\n")
        f.write(f"static const uint32_t {name}[] = {{\n")
        pxs = list(im.getdata())
        for i in range(0, len(pxs), 12):
            chunk = pxs[i:i+12]
            vals = [f"0x{(a<<24)|(b<<16)|(g<<8)|r:08x}" for (r, g, b, a) in chunk]
            f.write("  " + ",".join(vals) + ",\n")
        f.write("};\n\n")
    f.write("#endif\n")

print("Wrote", OUT_H)
