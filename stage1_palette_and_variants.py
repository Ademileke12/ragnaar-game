#!/usr/bin/env python3
"""
RAGNAAR - Stage 1 (Deliverable 1 - Indie Outlineless Painterly Pixel Style):
  - Master 28-color Muted Nordic Indie Palette (ragnaar_master_palette.png)
  - 3 Layered 64x64 Ragnaar Base-Character Options (ragnaar_base_variants.png)
    matching the barrel-chested, stubby-booted, textured-cluster style!
"""

import json
import os
from PIL import Image, ImageDraw

OUT_DIR = "/home/ademileke/ubjar/ragnaar_game/assets/stage1"
os.makedirs(OUT_DIR, exist_ok=True)

# ===========================================================================
# 1. MASTER 28-COLOR MUTED NORDIC INDIE PALETTE (No harsh black outlines!)
# ===========================================================================
MASTER_PALETTE = [
    ("CH1", "#2c2a30", "Charcoal Deep"),
    ("CH2", "#4c4848", "Charcoal Mid"),
    ("CH3", "#686464", "Charcoal Highlight"),
    ("SW",  "#eef2f6", "Snow / Helm White"),
    ("IG",  "#b8c4d0", "Silver Steel Hi"),
    ("SB",  "#7d8a98", "Steel Blue Mid"),
    ("SD",  "#4e5a68", "Steel Blue Dark"),
    ("SK1", "#f2d6be", "Skin Sunlit"),
    ("SK2", "#d9a988", "Skin Mid"),
    ("SK3", "#b0785e", "Skin Shadow"),
    ("SK4", "#7d4e3d", "Skin Deep"),
    ("FG1", "#597868", "Nordic Tartan Green"),
    ("FG2", "#3b5447", "Deep Pine Green"),
    ("RC1", "#8c3d3f", "Russet Tartan Red"),
    ("RC2", "#5c282b", "Russet Shadow"),
    ("LB1", "#8a624b", "Leather / Fur Light"),
    ("LB2", "#634132", "Leather / Fur Mid"),
    ("LB3", "#422923", "Leather / Boot Dark"),
    ("BR1", "#e6c26e", "Brass / Gold Hi"),
    ("BR2", "#a8823c", "Brass / Gold Mid"),
    ("FO1", "#ff8438", "Fire Orange Hi"),
    ("FO2", "#cc4b24", "Fire Ember"),
    ("TB1", "#4b6b84", "Fjord Tunic Blue"),
    ("TB2", "#2f475c", "Fjord Tunic Dark"),
    ("BL1", "#d49c5e", "Blonde / Auburn Hi"),
    ("BL2", "#9e6438", "Auburn Mid"),
    ("CY1", "#86e8f2", "Runic Ice Cyan"),
    ("DM1", "#6ea672", "Draugr Moss"),
]

PAL = {
    code: tuple(int(hx.lstrip("#")[i:i+2], 16) for i in (0, 2, 4)) + (255,)
    for code, hx, _ in MASTER_PALETTE
}
HEX = {code: hx for code, hx, _ in MASTER_PALETTE}

FRAME_W, FRAME_H = 64, 64
ANCHOR_X, ANCHOR_Y = 32, 58  # Feet bottom strictly anchored at y=58!


def new_canvas():
    return Image.new("RGBA", (FRAME_W, FRAME_H), (0, 0, 0, 0))


def px(img, x, y, col):
    if 0 <= x < FRAME_W and 0 <= y < FRAME_H:
        img.putpixel((int(x), int(y)), col)


def rect(img, x0, y0, x1, y1, col):
    for y in range(max(0, int(y0)), min(FRAME_H, int(y1) + 1)):
        for x in range(max(0, int(x0)), min(FRAME_W, int(x1) + 1)):
            img.putpixel((x, y), col)


def draw_swatch_image(path):
    cols, rows, cw, ch, pad, header = 7, 4, 110, 54, 10, 38
    img = Image.new("RGB", (cols * cw + pad * 2, rows * ch + pad * 2 + header), PAL["CH1"][:3])
    d = ImageDraw.Draw(img)
    d.text((14, 12), "RAGNAAR MASTER PALETTE (28 COLORS - INDIE NORDIC)", fill=PAL["BR1"][:3])
    for idx, (code, hx, _) in enumerate(MASTER_PALETTE):
        x0 = pad + (idx % cols) * cw
        y0 = header + pad + (idx // cols) * ch
        d.rectangle([x0, y0, x0 + cw - 8, y0 + 28], fill=PAL[code][:3], outline=PAL["IG"][:3])
        d.text((x0 + 2, y0 + 31), f"{code} {hx}", fill=PAL["SW"][:3])
    img.save(path)


# ===========================================================================
# 2. OUTLINELESS BARREL-CHESTED 64x64 RAGNAAR BASE ENGINE (SWAPPABLE LAYERS)
# ===========================================================================
def build_ragnaar_layers(variant="A"):
    """
    Outlineless silhouette-first pixel art matching the uploaded reference:
      - Massive rounded upper torso tapering to stubby boots at y=58
      - Textured dithered tartan/fur clusters on tunic
      - Chunky sunlit muscular forearms + silver bracers
      - Wide heavy leather belt with big brass buckle
      - Thick layered beard & hair + distinct Nordic helm
    """
    specs = {
        "A": {
            "name": "Option A: Highland Chieftain (Tartan & Horned Helm)",
            "w_body": 13, "w_waist": 11,
            "t_a": PAL["FG1"], "t_b": PAL["RC1"], "t_sh": PAL["FG2"],
            "hair": (PAL["CH1"], PAL["CH2"], PAL["CH3"]),
            "beard": (PAL["CH1"], PAL["CH2"], PAL["CH3"]),
            "helm": "horned",
            "cape": (PAL["RC2"], PAL["LB3"]),
        },
        "B": {
            "name": "Option B: Fjord Berserker (Broad Pelt & Auburn Beard)",
            "w_body": 15, "w_waist": 12,
            "t_a": PAL["LB2"], "t_b": PAL["RC1"], "t_sh": PAL["LB3"],
            "hair": (PAL["BL1"], PAL["BL2"], PAL["LB2"]),
            "beard": (PAL["BL1"], PAL["BL2"], PAL["LB2"]),
            "helm": "winged",
            "cape": (PAL["LB2"], PAL["LB3"]),
        },
        "C": {
            "name": "Option C: Iron Raider (Fjord Blue & Nasal Helm)",
            "w_body": 12, "w_waist": 10,
            "t_a": PAL["TB1"], "t_b": PAL["SB"], "t_sh": PAL["TB2"],
            "hair": (PAL["LB2"], PAL["LB3"], PAL["CH2"]),
            "beard": (PAL["LB2"], PAL["LB3"], PAL["CH2"]),
            "helm": "nasal",
            "cape": (PAL["SD"], PAL["CH1"]),
        },
    }
    sp = specs[variant]
    cx = ANCHOR_X
    wb = sp["w_body"]
    ww = sp["w_waist"]

    layers = {k: new_canvas() for k in ("shadow", "cape", "boots", "body", "tunic", "belt", "bracers", "head", "beard", "hair", "helm")}

    # 1. Soft cast ground shadow at y=58..59
    rect(layers["shadow"], cx - wb - 4, 57, cx + ww, 58, (36, 34, 42, 140))

    # 2. Flowing Cape behind shoulders (left side)
    c1, c2 = sp["cape"]
    rect(layers["cape"], cx - wb - 1, 24, cx - 2, 49, c1)
    rect(layers["cape"], cx - wb - 2, 32, cx - 5, 51, c2)

    # 3. Stubby Viking Boots anchored at y=58 (no harsh outline!)
    rect(layers["boots"], cx - 8, 51, cx - 4, 57, PAL["LB3"])
    rect(layers["boots"], cx - 7, 51, cx - 5, 55, PAL["LB2"])
    rect(layers["boots"], cx + 4, 51, cx + 8, 57, PAL["LB3"])
    rect(layers["boots"], cx + 5, 51, cx + 7, 54, PAL["LB2"])
    # Boots extend 1px toe forward
    rect(layers["boots"], cx - 8, 56, cx - 3, 57, PAL["LB3"])
    rect(layers["boots"], cx + 4, 56, cx + 9, 57, PAL["LB3"])

    # 4. Chunky Muscular Arms & Hands (outlineless, bright top-left skin highlight!)
    # Left (near) muscular arm hanging at side
    rect(layers["body"], cx - wb - 3, 27, cx - wb + 2, 46, PAL["SK2"])
    rect(layers["body"], cx - wb - 2, 31, cx - wb + 1, 41, PAL["SK1"])  # sunlit bicep/forearm block!
    rect(layers["body"], cx - wb - 3, 24, cx - wb + 2, 29, PAL["LB2"])  # sleeve shoulder cap
    # Right (far) arm slightly back/ready
    rect(layers["body"], cx + wb - 2, 27, cx + wb + 3, 45, PAL["SK3"])
    rect(layers["body"], cx + wb - 1, 29, cx + wb + 2, 38, PAL["SK2"])
    rect(layers["body"], cx + wb - 2, 24, cx + wb + 3, 29, PAL["LB3"])
    # Hands / Fists
    rect(layers["body"], cx - wb - 2, 45, cx - wb + 1, 48, PAL["SK2"])
    rect(layers["body"], cx + wb - 1, 44, cx + wb + 2, 47, PAL["SK3"])

    # 5. Barrel-Chested Tunic & Skirt (y=21..51) with rich textured tartan/fur pixel clusters!
    for y in range(21, 52):
        # Rounded barrel-chest silhouette: narrow at shoulders (y=21), widest at chest (y=30), tapers at kilt hem
        if y < 25:
            hw = wb - (25 - y) * 2
        elif y > 46:
            hw = ww
        else:
            hw = wb if y < 38 else ww + 1
        for x in range(cx - hw, cx + hw + 1):
            # Textured diagonal tartan / woven cluster pattern!
            diag = ((x - cx) + (y - 21)) % 6
            diag2 = ((x - cx) - (y - 21)) % 6
            if x > cx + hw - 3 or y > 49:
                col = sp["t_sh"]
            elif diag < 2 or diag2 < 1:
                col = sp["t_b"]
            else:
                col = sp["t_a"]
            px(layers["tunic"], x, y, col)

    # 6. Wide Heavy Leather Belt + Big Brass Buckle (y=41..46)
    rect(layers["belt"], cx - ww - 1, 41, cx + ww + 1, 46, PAL["LB3"])
    rect(layers["belt"], cx - ww, 42, cx + ww, 45, PAL["LB2"])
    # Big Brass/Gold Buckle slightly right of center (3/4 view!)
    rect(layers["belt"], cx + 1, 41, cx + 6, 46, PAL["BR2"])
    rect(layers["belt"], cx + 2, 42, cx + 5, 45, PAL["BR1"])
    rect(layers["belt"], cx + 3, 43, cx + 4, 44, PAL["LB3"])  # inner belt cutout

    # 7. Steel/Silver Wrist Bracers
    rect(layers["bracers"], cx - wb - 3, 42, cx - wb + 2, 45, PAL["SB"])
    rect(layers["bracers"], cx - wb - 2, 42, cx - wb + 1, 44, PAL["IG"])
    rect(layers["bracers"], cx + wb - 2, 41, cx + wb + 3, 44, PAL["SD"])
    rect(layers["bracers"], cx + wb - 1, 41, cx + wb + 1, 43, PAL["SB"])

    # 8. Head & Minimalist Expressive Face (y=13..22)
    rect(layers["head"], cx - 3, 14, cx + 4, 21, PAL["SK2"])
    rect(layers["head"], cx - 2, 15, cx + 2, 19, PAL["SK1"])
    # Minimal 2px white-highlight eyes + tiny nose
    px(layers["head"], cx - 1, 16, PAL["SW"])
    px(layers["head"], cx + 2, 16, PAL["SW"])
    px(layers["head"], cx + 1, 18, PAL["SK3"])

    # 9. Hair & Thick Layered Beard (defining the classic reference silhouette!)
    h1, h2, h3 = sp["hair"]
    rect(layers["hair"], cx - 5, 13, cx + 5, 22, h1)
    rect(layers["hair"], cx - 6, 16, cx - 3, 25, h2)
    px(layers["hair"], cx - 4, 15, h3)

    b1, b2, b3 = sp["beard"]
    rect(layers["beard"], cx - 3, 18, cx + 5, 29, b1)
    rect(layers["beard"], cx - 2, 20, cx + 4, 32, b2)
    rect(layers["beard"], cx - 1, 30, cx + 3, 34, b1)
    # Subtle grey/light highlight clusters inside beard + tiny mouth pixel
    px(layers["beard"], cx, 23, b3)
    px(layers["beard"], cx + 2, 26, b3)
    px(layers["beard"], cx + 1, 20, PAL["SW"])

    # 10. Iconic Nordic Iron Helm (Winged / Horned / Nasal)
    if sp["helm"] == "horned":
        rect(layers["helm"], cx - 4, 11, cx + 4, 14, PAL["SB"])
        rect(layers["helm"], cx - 3, 10, cx + 3, 13, PAL["IG"])
        # Small white-tipped horns
        rect(layers["helm"], cx - 6, 8, cx - 4, 11, PAL["SW"])
        rect(layers["helm"], cx + 4, 8, cx + 6, 11, PAL["IG"])
    elif sp["helm"] == "winged":
        rect(layers["helm"], cx - 4, 11, cx + 4, 14, PAL["SD"])
        rect(layers["helm"], cx - 3, 10, cx + 3, 12, PAL["IG"])
        rect(layers["helm"], cx - 7, 9, cx - 4, 12, PAL["SW"])
        rect(layers["helm"], cx + 4, 9, cx + 7, 12, PAL["IG"])
    else:  # nasal
        rect(layers["helm"], cx - 4, 10, cx + 4, 14, PAL["SB"])
        rect(layers["helm"], cx - 3, 9, cx + 3, 12, PAL["IG"])
        rect(layers["helm"], cx, 13, cx + 1, 17, PAL["IG"])

    order = ["shadow", "cape", "boots", "body", "tunic", "belt", "bracers", "hair", "head", "beard", "helm"]
    comp = new_canvas()
    for k in order:
        comp.alpha_composite(layers[k])

    return comp, layers, sp


def main():
    swatch_path = os.path.join(OUT_DIR, "ragnaar_master_palette.png")
    draw_swatch_image(swatch_path)
    print(f"Saved {swatch_path}")

    pw, ph = 64 * 4, 64 * 4
    preview = Image.new("RGB", (pw * 3 + 40, ph + 72), PAL["CH2"][:3])
    d = ImageDraw.Draw(preview)
    d.text((14, 10), "STAGE 1: CHOOSE RAGNAAR VARIANT (OUTLINELESS INDIE PIXEL STYLE)", fill=PAL["BR1"][:3])

    manifest = {"palette": HEX, "frame_size": [FRAME_W, FRAME_H], "anchor": [ANCHOR_X, ANCHOR_Y], "variants": {}}
    for idx, var in enumerate(("A", "B", "C")):
        comp, layers, sp = build_ragnaar_layers(var)
        vdir = os.path.join(OUT_DIR, f"variant_{var}")
        os.makedirs(vdir, exist_ok=True)
        comp.save(os.path.join(vdir, f"ragnaar_base_{var}.png"))
        for lname, lim in layers.items():
            lim.save(os.path.join(vdir, f"layer_{lname}.png"))
        manifest["variants"][var] = {"label": sp["name"], "layers": list(layers.keys())}

        x0 = 10 + idx * (pw + 10)
        y0 = 36
        # Neutral mid-grey studio backdrop matching the uploaded reference!
        d.rectangle([x0, y0, x0 + pw, y0 + ph], fill=(130, 130, 130), outline=PAL["IG"][:3])
        ay = y0 + ANCHOR_Y * 4
        d.line([(x0 + 8, ay), (x0 + pw - 8, ay)], fill=PAL["FO1"][:3], width=1)
        up = comp.resize((pw, ph), Image.NEAREST)
        preview.paste(up, (x0, y0), up)
        d.text((x0 + 6, y0 + ph + 8), sp["name"], fill=PAL["SW"][:3])

    var_path = os.path.join(OUT_DIR, "ragnaar_base_variants.png")
    preview.save(var_path)
    with open(os.path.join(OUT_DIR, "stage1_manifest.json"), "w") as mf:
        json.dump(manifest, mf, indent=2)
    print(f"Saved {var_path}")


if __name__ == "__main__":
    main()
