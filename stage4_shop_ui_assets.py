#!/usr/bin/env python3
"""
RAGNAAR — Stage 4: Pixel-Art Shop Icons & Nordic Armory UI Assets
==================================================================
Exports cropped/centered 32x32 pixel-art icons for all Stage 2 weapons,
clothing, helmets, shields, and Stage 4 upgrades so the Armory & Shop
displays real pixel-art sprites alongside every item.
"""

import os
from PIL import Image

from stage1_palette_and_variants import PAL, px, rect
from stage2_equipment_system import (
    WEAPONS, CLOTHING_SETS, HELMETS, SHIELDS,
    draw_weapon_pose, draw_clothing_frame, draw_helmet_frame, draw_shield_frame,
)

UI_DIR = "/home/ademileke/ubjar/ragnaar_game/assets/stage4/ui"
ICONS_DIR = os.path.join(UI_DIR, "icons")
os.makedirs(ICONS_DIR, exist_ok=True)


def crop_to_icon(img, size=32):
    """Crop non-transparent bounding box and center it in a crisp size x size icon."""
    bbox = img.getbbox()
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    if not bbox:
        return out
    cropped = img.crop(bbox)
    cw, ch = cropped.size
    if cw > size - 4 or ch > size - 4:
        scale = min((size - 4) / cw, (size - 4) / ch)
        cropped = cropped.resize((max(1, int(cw * scale)), max(1, int(ch * scale))), Image.NEAREST)
        cw, ch = cropped.size
    ox = (size - cw) // 2
    oy = (size - ch) // 2
    out.paste(cropped, (ox, oy), cropped)
    return out


def build_upgrade_icons():
    # 1. HP (Crimson Heart)
    hp = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rect(hp, 5, 6, 10, 11, PAL["RC1"])
    rect(hp, 13, 6, 18, 11, PAL["RC1"])
    rect(hp, 4, 8, 19, 13, PAL["RC1"])
    rect(hp, 6, 13, 17, 16, PAL["RC2"])
    rect(hp, 9, 16, 14, 19, PAL["RC2"])
    rect(hp, 6, 7, 8, 9, PAL["SW"])
    hp.save(os.path.join(ICONS_DIR, "upg_hp.png"))

    # 2. Damage (Crossed Blades / X-Axe)
    dmg = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rect(dmg, 11, 4, 12, 20, PAL["LB2"])
    rect(dmg, 5, 5, 10, 11, PAL["IG"])
    rect(dmg, 13, 5, 18, 11, PAL["IG"])
    rect(dmg, 5, 6, 6, 10, PAL["SW"])
    rect(dmg, 17, 6, 18, 10, PAL["SW"])
    dmg.save(os.path.join(ICONS_DIR, "upg_damage.png"))

    # 3. Stamina (Lightning Bolt)
    sta = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rect(sta, 11, 3, 16, 9, PAL["BR1"])
    rect(sta, 8, 9, 15, 13, PAL["SW"])
    rect(sta, 10, 13, 14, 20, PAL["BR1"])
    sta.save(os.path.join(ICONS_DIR, "upg_stamina.png"))

    # 4. Pickaxe Mastery (Runic Pickaxe)
    pkx = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rect(pkx, 11, 7, 12, 20, PAL["LB2"])
    rect(pkx, 5, 5, 18, 8, PAL["CY1"])
    px(pkx, 5, 9, PAL["SW"])
    px(pkx, 18, 9, PAL["SW"])
    pkx.save(os.path.join(ICONS_DIR, "upg_pickaxe.png"))

    # 5. Shieldcraft (Iron-Gold Shield)
    sh = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    rect(sh, 6, 4, 17, 15, PAL["IG"])
    rect(sh, 8, 6, 15, 13, PAL["TB1"])
    rect(sh, 10, 8, 13, 11, PAL["BR1"])
    rect(sh, 8, 15, 15, 19, PAL["IG"])
    sh.save(os.path.join(ICONS_DIR, "upg_shield.png"))


def main():
    for wkey in WEAPONS:
        crop_to_icon(draw_weapon_pose(wkey, "swing"), 32).save(os.path.join(ICONS_DIR, f"weapons_{wkey}.png"))
    for ckey in CLOTHING_SETS:
        crop_to_icon(draw_clothing_frame(ckey), 32).save(os.path.join(ICONS_DIR, f"clothing_{ckey}.png"))
    for hkey in HELMETS:
        crop_to_icon(draw_helmet_frame(hkey), 32).save(os.path.join(ICONS_DIR, f"helmets_{hkey}.png"))
    for skey in SHIELDS:
        crop_to_icon(draw_shield_frame(skey), 32).save(os.path.join(ICONS_DIR, f"shields_{skey}.png"))
    build_upgrade_icons()
    print(f"Exported pixel-art shop icons to {ICONS_DIR}")


if __name__ == "__main__":
    main()
