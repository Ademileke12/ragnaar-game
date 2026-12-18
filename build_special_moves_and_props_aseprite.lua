-- RAGNAAR — Native Aseprite 1.3.18.7-dev Special Power Moves & Side-Scrolling Level Props
local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S1_DIR  = BASE .. "/assets/stage1/sheets"
local OBS_DIR = BASE .. "/assets/stage6/obstacles"

local PAL = {
  CH1 = Color(44, 42, 46, 255),  SW  = Color(242, 236, 228, 255),
  IG  = Color(184, 192, 200, 255), SB = Color(118, 128, 140, 255),
  SD  = Color(68, 76, 90, 255),  SK1 = Color(240, 204, 174, 255),
  SK2 = Color(216, 168, 134, 255), FG1 = Color(66, 112, 82, 255),
  RC1 = Color(132, 56, 48, 255), LB1 = Color(168, 118, 82, 255),
  LB2 = Color(118, 76, 52, 255), LB3 = Color(78, 48, 34, 255),
  BR1 = Color(218, 174, 82, 255), FO1 = Color(232, 118, 52, 255),
  CY1 = Color(96, 224, 240, 255), CY2 = Color(48, 148, 188, 255),
  SHD = Color(42, 40, 48, 135),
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

-- 1. RAGNAAR WHIRLWIND TEMPEST (4 frames, 64x64)
local sprW = Sprite(64, 64, ColorMode.RGB)
for f = 0, 3 do
  local fr = (f == 0) and sprW.frames[1] or sprW:newEmptyFrame(f + 1)
  fr.duration = 0.075
  local im = Image(64, 64, ColorMode.RGB)
  local cx = 32
  rect(im, cx - 16, 56, cx + 16, 58, PAL.SHD)
  -- Spinning torso
  for y = 20, 50 do
    local hw = (y < 25) and 10 or 14
    for x = cx - hw, cx + hw do
      local col = (((x + y + f * 3) % 6) < 2) and PAL.RC1 or PAL.FG1
      px(im, x, y, col)
    end
  end
  rect(im, cx - 14, 39, cx + 14, 44, PAL.LB2)
  rect(im, cx - 3, 39, cx + 3, 44, PAL.BR1)
  rect(im, cx - 4, 12, cx + 4, 20, PAL.CH1)
  rect(im, cx - 4, 10, cx + 4, 13, PAL.IG)
  -- Extended spinning X-axe blades left & right + cyan/gold vortex rings!
  local dir = (f % 2 == 0) and 1 or -1
  rect(im, cx - 26, 29, cx + 26, 31, PAL.LB2)
  rect(im, cx + dir * 20, 22, cx + dir * 28, 38, PAL.IG)
  rect(im, cx + dir * 26, 23, cx + dir * 28, 37, PAL.SW)
  -- Whirlwind energy rings
  rect(im, cx - 28, 25 + (f % 2) * 3, cx + 28, 26 + (f % 2) * 3, PAL.CY1)
  rect(im, cx - 24, 35 - (f % 2) * 3, cx + 24, 36 - (f % 2) * 3, PAL.SW)
  rect(im, cx - 20, 42, cx + 20, 43, PAL.BR1)
  sprW:newCel(sprW.layers[1], fr).image = im
end
sprW:saveAs(ASE_DIR .. "/ragnaar_whirlwind.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/ragnaar_whirlwind_sheet.png", trim=false }
sprW:close()

-- 2. TRAVELING GROUND TREMOR SHOCKWAVE PROJECTILE (4 frames, 32x32)
local sprT = Sprite(32, 32, ColorMode.RGB)
for f = 0, 3 do
  local fr = (f == 0) and sprT.frames[1] or sprT:newEmptyFrame(f + 1)
  fr.duration = 0.08
  local im = Image(32, 32, ColorMode.RGB)
  local h = 10 + (f % 2) * 6
  rect(im, 4, 31 - h, 27, 31, PAL.CY2)
  rect(im, 8, 31 - h + 2, 23, 31, PAL.CY1)
  rect(im, 12, 31 - h + 5, 19, 31, PAL.SW)
  rect(im, 2, 28, 29, 31, PAL.FO1)
  rect(im, 6, 29, 25, 31, PAL.BR1)
  sprT:newCel(sprT.layers[1], fr).image = im
end
sprT:saveAs(ASE_DIR .. "/vfx_tremor_wave.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/vfx_tremor_wave_sheet.png", trim=false }
sprT:close()

-- 3. LEVEL PROPS IN ASEPRITE (Watchtower, Healing Mead Barrel, Boss Gate)
local function save_prop(name, w, h, fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  local im = Image(w, h, ColorMode.RGB)
  fn(im)
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/prop_" .. name .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=OBS_DIR .. "/" .. name .. ".png", trim=false }
  sp:close()
end

save_prop("mead_barrel", 20, 24, function(im)
  rect(im, 3, 4, 16, 22, PAL.LB3); rect(im, 5, 5, 14, 21, PAL.LB1)
  rect(im, 3, 7, 16, 9, PAL.BR1); rect(im, 3, 16, 16, 18, PAL.BR1)
  rect(im, 8, 11, 11, 14, PAL.RC1) -- crimson healing cross/rune!
end)

save_prop("watchtower", 48, 88, function(im)
  rect(im, 8, 26, 13, 87, PAL.LB3); rect(im, 34, 26, 39, 87, PAL.LB3)
  rect(im, 14, 44, 33, 50, PAL.LB2)
  rect(im, 4, 20, 43, 28, PAL.LB1)
  rect(im, 6, 4, 41, 20, PAL.SD); rect(im, 10, 8, 37, 18, PAL.SB)
  rect(im, 18, 2, 29, 10, PAL.FO1) -- beacon fire
end)

save_prop("boss_gate", 44, 72, function(im)
  rect(im, 2, 10, 12, 71, PAL.SD); rect(im, 31, 10, 41, 71, PAL.SD)
  rect(im, 0, 2, 43, 12, PAL.IG); rect(im, 14, 12, 29, 71, PAL.CH1)
  rect(im, 18, 22, 25, 36, PAL.BR1) -- glowing gold rune on gate
end)

print("ASEPRITE_SPECIAL_MOVES_AND_PROPS_COMPLETE")
