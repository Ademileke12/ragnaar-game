-- RAGNAAR — Native Aseprite 1.3.18.7-dev Designer Menu UI & Advanced Level Props
-- Builds custom sprite buttons, ornate Nordic menu backdrop, climbable ladders,
-- glowing HP horn/chalice pickups, and Runestone checkpoints.

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local UI_DIR  = BASE .. "/assets/stage5/ui"
local OBS_DIR = BASE .. "/assets/stage6/obstacles"

local PAL = {
  DRK = Color(20, 18, 24, 255),
  IRN = Color(74, 72, 86, 255),
  IRN2= Color(118, 124, 138, 255),
  SW  = Color(242, 236, 228, 255),
  BR1 = Color(218, 174, 82, 255),
  BR2 = Color(148, 102, 40, 255),
  BR3 = Color(86, 56, 26, 255),
  LB1 = Color(168, 118, 82, 255),
  LB2 = Color(118, 76, 52, 255),
  LB3 = Color(78, 48, 34, 255),
  RC1 = Color(196, 54, 48, 255),
  RC2 = Color(128, 32, 32, 255),
  CY1 = Color(96, 224, 240, 255),
  CY2 = Color(48, 138, 176, 255),
  FO1 = Color(232, 118, 52, 255),
  SKY1= Color(22, 24, 34, 255),
  SKY2= Color(34, 38, 54, 255),
  SKY3= Color(52, 54, 74, 255),
  SKY4= Color(82, 66, 78, 255),
}

local function px(img, x, y, col)
  x = math.floor(x); y = math.floor(y)
  if x >= 0 and x < img.width and y >= 0 and y < img.height then img:drawPixel(x, y, col) end
end
local function rect(img, x0, y0, x1, y1, col)
  x0 = math.max(0, math.floor(x0)); y0 = math.max(0, math.floor(y0))
  x1 = math.min(img.width - 1, math.floor(x1)); y1 = math.min(img.height - 1, math.floor(y1))
  for y = y0, y1 do for x = x0, x1 do img:drawPixel(x, y, col) end end
end

local function save_sprite(dir, name, w, h, fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  local im = Image(w, h, ColorMode.RGB)
  fn(im)
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/" .. name .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=dir .. "/" .. name .. ".png", trim=false }
  sp:close()
end

-- 1. DESIGNER NORDIC MENU BACKDROP (480x270)
save_sprite(UI_DIR, "menu_bg", 480, 270, function(im)
  rect(im, 0, 0, 479, 68, PAL.SKY1)
  rect(im, 0, 69, 479, 136, PAL.SKY2)
  rect(im, 0, 137, 479, 200, PAL.SKY3)
  rect(im, 0, 201, 479, 269, PAL.SKY4)
  -- Stars & Moon
  for x = 18, 460, 37 do px(im, x, (x * 7) % 110 + 8, PAL.SW) end
  rect(im, 386, 26, 412, 52, PAL.BR1); rect(im, 390, 30, 408, 48, PAL.SW)
  -- Great Hall Pillars & Hanging Torches
  for _, px0 in ipairs({26, 426}) do
    rect(im, px0, 20, px0 + 28, 269, PAL.DRK)
    rect(im, px0 + 4, 24, px0 + 24, 265, PAL.LB3)
    rect(im, px0 + 8, 86, px0 + 20, 96, PAL.IRN2)
    rect(im, px0 + 10, 72, px0 + 18, 86, PAL.FO1)
    rect(im, px0 + 12, 76, px0 + 16, 84, PAL.BR1)
  end
  -- Distant Viking Longship Silhouette & Fjord Horizon
  rect(im, 0, 224, 479, 269, PAL.DRK)
  rect(im, 190, 210, 290, 224, PAL.LB3)
  rect(im, 236, 174, 242, 210, PAL.LB2)
  rect(im, 214, 180, 264, 202, PAL.RC2)
end)

-- 2. CUSTOM SPRITE BUTTONS (140x28) — Iron & Gold Beveled Plates with Corner Rivets
local function draw_btn(im, is_gold)
  local w, h = im.width, im.height
  rect(im, 0, 0, w - 1, h - 1, PAL.DRK)
  rect(im, 2, 2, w - 3, h - 3, is_gold and PAL.BR3 or PAL.IRN)
  rect(im, 3, 3, w - 4, 5, is_gold and PAL.BR1 or PAL.IRN2)   -- top highlight
  rect(im, 3, h - 5, w - 4, h - 4, PAL.DRK)                   -- bottom bevel
  rect(im, 4, 6, w - 5, h - 6, is_gold and PAL.BR2 or Color(48, 46, 58, 255))
  -- Corner rivets
  for _, pt in ipairs({{5,5},{w-7,5},{5,h-7},{w-7,h-7}}) do
    rect(im, pt[1], pt[2], pt[1] + 1, pt[2] + 1, is_gold and PAL.SW or PAL.IRN2)
  end
end
save_sprite(UI_DIR, "btn_sprite_normal", 160, 30, function(im) draw_btn(im, false) end)
save_sprite(UI_DIR, "btn_sprite_gold",   160, 30, function(im) draw_btn(im, true)  end)

-- 3. CLIMBABLE WOODEN LADDER (24x64)
save_sprite(OBS_DIR, "ladder", 24, 64, function(im)
  rect(im, 3, 0, 5, 63, PAL.LB3); rect(im, 4, 0, 5, 63, PAL.LB2)
  rect(im, 18, 0, 20, 63, PAL.LB3); rect(im, 19, 0, 20, 63, PAL.LB2)
  for y = 6, 58, 10 do
    rect(im, 5, y, 18, y + 2, PAL.LB1)
    rect(im, 5, y + 2, 18, y + 2, PAL.LB3)
  end
end)

-- 4. COLLECTIBLE HP PICKUP (Crimson Mead Horn / Vial, 16x16)
save_sprite(OBS_DIR, "hp_potion", 16, 16, function(im)
  rect(im, 5, 2, 10, 4, PAL.BR1)
  rect(im, 4, 5, 11, 13, PAL.RC2)
  rect(im, 5, 6, 10, 12, PAL.RC1)
  rect(im, 6, 7, 7, 10, PAL.SW) -- glass shine
end)

-- 5. RUNESTONE CHECKPOINT (24x40)
save_sprite(OBS_DIR, "runestone", 24, 40, function(im)
  rect(im, 4, 8, 19, 39, PAL.IRN)
  rect(im, 6, 4, 17, 10, PAL.IRN)
  rect(im, 7, 8, 16, 36, PAL.IRN2)
  -- Glowing Cyan Nordic Rune
  rect(im, 11, 12, 12, 28, PAL.CY1)
  rect(im, 8, 16, 15, 18, PAL.CY1)
  px(im, 11, 14, PAL.SW); px(im, 11, 20, PAL.SW)
end)

print("ASEPRITE_DESIGNER_MENU_AND_LADDERS_COMPLETE")
