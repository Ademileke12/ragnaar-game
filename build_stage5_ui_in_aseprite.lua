-- RAGNAAR — Stage 5: Native Aseprite 1.3.18.7-dev Logo & Nordic Stage Select Map
local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S5_DIR  = BASE .. "/assets/stage5/ui"
app.fs.makeDirectory(ASE_DIR)
app.fs.makeDirectory(S5_DIR)

local PAL = {
  BG  = Color(26, 28, 36, 255),
  SEA = Color(42, 58, 78, 255),
  ICE = Color(140, 178, 198, 255),
  FOR = Color(46, 72, 48, 255),
  ASH = Color(58, 52, 56, 255),
  GLD = Color(218, 168, 72, 255),
  FIR = Color(222, 108, 48, 255),
  SW  = Color(236, 231, 223, 255),
  IRN = Color(150, 160, 170, 255),
  DRK = Color(22, 20, 26, 255),
}

local function rect(img, x0, y0, x1, y1, col)
  x0 = math.max(0, math.floor(x0)); y0 = math.max(0, math.floor(y0))
  x1 = math.min(img.width - 1, math.floor(x1)); y1 = math.min(img.height - 1, math.floor(y1))
  for y = y0, y1 do for x = x0, x1 do img:drawPixel(x, y, col) end end
end

-- 1. RAGNAAR Pixel Logo (160x40) with crossed X-axes & runes
local sprLogo = Sprite(160, 40, ColorMode.RGB)
local limg = Image(160, 40, ColorMode.RGB)
rect(limg, 2, 4, 157, 35, PAL.DRK)
rect(limg, 4, 6, 155, 33, Color(42, 36, 44, 255))
rect(limg, 4, 6, 155, 7, PAL.GLD)
rect(limg, 4, 32, 155, 33, PAL.GLD)
-- Crossed X-axe emblem on left & right
for _, ox in ipairs({14, 145}) do
  rect(limg, ox - 1, 10, ox + 1, 29, PAL.IRN)
  rect(limg, ox - 5, 11, ox - 2, 18, PAL.SW)
  rect(limg, ox + 2, 11, ox + 5, 18, PAL.SW)
end
-- Blocky pixel letters: R A G N A A R
local glyphs = {
  R = {"1110","1001","1110","1010","1001"},
  A = {"0110","1001","1111","1001","1001"},
  G = {"0111","1000","1011","1001","0111"},
  N = {"1001","1101","1011","1001","1001"},
}
local word = {"R","A","G","N","A","A","R"}
local gx = 32
for _, ch in ipairs(word) do
  local g = glyphs[ch]
  for r = 1, 5 do
    for c = 1, 4 do
      if g[r]:sub(c, c) == "1" then
        rect(limg, gx + (c - 1) * 3, 12 + (r - 1) * 3, gx + (c - 1) * 3 + 2, 12 + (r - 1) * 3 + 2, PAL.GLD)
        rect(limg, gx + (c - 1) * 3, 12 + (r - 1) * 3, gx + (c - 1) * 3 + 1, 12 + (r - 1) * 3 + 1, PAL.SW)
      end
    end
  end
  gx = gx + 14
end
sprLogo:newCel(sprLogo.layers[1], sprLogo.frames[1]).image = limg
sprLogo:saveAs(ASE_DIR .. "/ragnaar_logo.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S5_DIR .. "/ragnaar_logo.png", trim=false }
sprLogo:close()

-- 2. Nordic Stage Select Map (320x120) with 5 distinct regions
local sprMap = Sprite(320, 120, ColorMode.RGB)
local mimg = Image(320, 120, ColorMode.RGB)
rect(mimg, 0, 0, 319, 119, PAL.SEA)
-- 5 Biome landmasses: Fjord, Village, Forest, Ice Cave, Valhalla Gate
rect(mimg, 12, 54, 68, 96, PAL.ICE)     -- 1. Snowy Fjord
rect(mimg, 74, 48, 130, 92, PAL.ASH)    -- 2. Burning Village
rect(mimg, 136, 40, 196, 88, PAL.FOR)   -- 3. Dark Forest
rect(mimg, 202, 34, 256, 82, PAL.ICE)   -- 4. Ice Cave
rect(mimg, 260, 22, 308, 76, PAL.GLD)   -- 5. Valhalla Gate
-- Dotted travel path
for x = 40, 284, 8 do
  rect(mimg, x, 66 - math.floor((x - 40) / 10), x + 3, 68 - math.floor((x - 40) / 10), PAL.SW)
end
-- Burning village embers + Valhalla spire
rect(mimg, 96, 52, 108, 62, PAL.FIR)
rect(mimg, 278, 12, 290, 32, PAL.SW)
sprMap:newCel(sprMap.layers[1], sprMap.frames[1]).image = mimg
sprMap:saveAs(ASE_DIR .. "/stage_select_map.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S5_DIR .. "/stage_select_map.png", trim=false }
sprMap:close()

print("ASEPRITE_STAGE5_UI_COMPLETE")
