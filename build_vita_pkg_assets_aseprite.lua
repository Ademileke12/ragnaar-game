-- RAGNAAR — Native Aseprite 1.3.18.7-dev PS Vita LiveArea & sce_sys Artwork
-- Generates:
--   * sce_sys/icon0.png (128x128 PS Vita bubble icon)
--   * sce_sys/livearea/contents/bg.png (840x500 LiveArea background)
--   * sce_sys/livearea/contents/startup.png (280x158 LiveArea gate banner)

local BASE    = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local PKG_DIR = BASE .. "/psvita_pkg"
local SYS_DIR = PKG_DIR .. "/sce_sys"
local LA_DIR  = SYS_DIR .. "/livearea/contents"
app.fs.makeDirectory(LA_DIR)

local PAL = {
  DRK = Color(20, 18, 26, 255),
  SKY1= Color(24, 28, 40, 255),
  SKY2= Color(42, 50, 68, 255),
  SKY3= Color(74, 86, 108, 255),
  FG1 = Color(66, 112, 82, 255),
  RC1 = Color(132, 56, 48, 255),
  LB2 = Color(118, 76, 52, 255),
  LB3 = Color(78, 48, 34, 255),
  SK2 = Color(216, 168, 134, 255),
  CH1 = Color(44, 42, 46, 255),
  IG  = Color(184, 192, 200, 255),
  SW  = Color(242, 236, 228, 255),
  BR1 = Color(218, 174, 82, 255),
  FO1 = Color(232, 118, 52, 255),
  CY1 = Color(96, 224, 240, 255),
}

local function rect(img, x0, y0, x1, y1, col)
  x0 = math.max(0, math.floor(x0)); y0 = math.max(0, math.floor(y0))
  x1 = math.min(img.width - 1, math.floor(x1)); y1 = math.min(img.height - 1, math.floor(y1))
  for y = y0, y1 do for x = x0, x1 do img:drawPixel(x, y, col) end end
end

local function save_art(ase_name, out_png, w, h, fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  local im = Image(w, h, ColorMode.RGB)
  fn(im)
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/" .. ase_name .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=out_png, trim=false }
  sp:close()
end

-- 1. PS VITA BUBBLE ICON (128x128) — Ragnaar Bust + Crossed X-Axe
save_art("vita_icon0", SYS_DIR .. "/icon0.png", 128, 128, function(im)
  rect(im, 0, 0, 127, 63, PAL.SKY1)
  rect(im, 0, 64, 127, 127, PAL.SKY2)
  rect(im, 2, 2, 125, 5, PAL.BR1); rect(im, 2, 122, 125, 125, PAL.BR1)
  -- Ragnaar bust
  for y = 44, 116 do
    local hw = (y < 54) and (16 + (y - 44) * 2) or 34
    for x = 64 - hw, 64 + hw do
      local col = (((x + y) % 14) < 5) and PAL.RC1 or PAL.FG1
      im:drawPixel(x, y, col)
    end
  end
  rect(im, 30, 92, 98, 104, PAL.LB2)
  rect(im, 60, 92, 74, 104, PAL.BR1)
  rect(im, 52, 24, 76, 46, PAL.SK2)
  rect(im, 58, 30, 62, 34, PAL.SW); rect(im, 70, 30, 74, 34, PAL.SW)
  rect(im, 50, 38, 78, 76, PAL.CH1)
  rect(im, 48, 16, 80, 24, PAL.IG)
  rect(im, 40, 8, 48, 18, PAL.SW); rect(im, 80, 8, 88, 18, PAL.SW)
  -- X-Axe on right
  rect(im, 98, 16, 104, 88, PAL.LB2)
  rect(im, 84, 14, 98, 34, PAL.IG); rect(im, 104, 14, 118, 34, PAL.IG)
  rect(im, 84, 16, 87, 32, PAL.SW); rect(im, 115, 16, 118, 32, PAL.SW)
end)

-- 2. LIVEAREA BACKGROUND (840x500) — Fjord Mountains, Northern Lights & Longship
save_art("vita_livearea_bg", LA_DIR .. "/bg.png", 840, 500, function(im)
  rect(im, 0, 0, 839, 140, PAL.SKY1)
  rect(im, 0, 141, 839, 280, PAL.SKY2)
  rect(im, 0, 281, 839, 499, PAL.SKY3)
  -- Aurora Borealis cyan/gold bands
  rect(im, 80, 60, 420, 74, PAL.CY1); rect(im, 220, 80, 680, 92, PAL.FG1)
  -- Mountains & Longship silhouette
  rect(im, 0, 380, 839, 499, PAL.DRK)
  rect(im, 520, 340, 720, 380, PAL.LB3)
  rect(im, 616, 230, 626, 340, PAL.LB2)
  rect(im, 560, 245, 680, 315, PAL.RC1)
end)

-- 3. LIVEAREA STARTUP GATE BANNER (280x158) — RAGNAAR Gold Gate
save_art("vita_startup", LA_DIR .. "/startup.png", 280, 158, function(im)
  rect(im, 0, 0, 279, 157, PAL.DRK)
  rect(im, 4, 4, 275, 153, PAL.LB3)
  rect(im, 8, 8, 271, 149, PAL.SKY1)
  rect(im, 8, 8, 271, 12, PAL.BR1); rect(im, 8, 145, 271, 149, PAL.BR1)
  -- Pixel "PLAY RAGNAAR" X-axe crest in center
  rect(im, 136, 26, 143, 124, PAL.LB2)
  rect(im, 108, 28, 136, 58, PAL.IG); rect(im, 144, 28, 172, 58, PAL.IG)
  rect(im, 108, 30, 113, 56, PAL.SW); rect(im, 167, 30, 172, 56, PAL.SW)
  rect(im, 120, 96, 160, 114, PAL.BR1)
end)

print("ASEPRITE_VITA_PKG_ART_COMPLETE")
