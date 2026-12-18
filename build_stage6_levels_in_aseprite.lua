-- RAGNAAR — Stage 6: Native Aseprite 1.3.18.7-dev Parallax Biomes & Tilesets
-- Builds 5 distinct 480x270 Nordic biomes (Snowy Fjord, Burning Village, Dark Forest,
-- Ice Cave, Valhalla Gate) with separate Far, Mid, and Ground layers in .aseprite
-- and exports each parallax layer PNG for smooth multi-speed scrolling!

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S6_DIR  = BASE .. "/assets/stage6/levels"
app.fs.makeDirectory(ASE_DIR)
app.fs.makeDirectory(S6_DIR)

local function rect(img, x0, y0, x1, y1, col)
  x0 = math.max(0, math.floor(x0)); y0 = math.max(0, math.floor(y0))
  x1 = math.min(img.width - 1, math.floor(x1)); y1 = math.min(img.height - 1, math.floor(y1))
  for y = y0, y1 do for x = x0, x1 do img:drawPixel(x, y, col) end end
end

local function tri(img, x0, y0, x1, y1, x2, y2, col)
  local miny = math.max(0, math.floor(math.min(y0, y1, y2)))
  local maxy = math.min(img.height - 1, math.floor(math.max(y0, y1, y2)))
  local d1 = (y1 ~= y0) and (y1 - y0) or 1
  local d2 = (y1 ~= y2) and (y1 - y2) or 1
  for y = miny, maxy do
    local t1 = (y - y0) / d1
    local t2 = (y - y2) / d2
    local lx = x0 + (x1 - x0) * t1
    local rx = x2 + (x1 - x2) * t2
    if lx > rx then lx, rx = rx, lx end
    rect(img, lx, y, rx, y, col)
  end
end

local BIOMES = {
  {
    key = "fjord",
    sky = {Color(35,40,51,255), Color(43,50,64,255), Color(58,69,86,255), Color(88,103,122,255)},
    far = Color(43,49,60,255), mid = Color(62,74,90,255), acc = Color(236,231,223,255),
    g1 = Color(138,149,163,255), g2 = Color(53,57,68,255), kind = "peaks"
  },
  {
    key = "village",
    sky = {Color(43,29,28,255), Color(74,37,32,255), Color(120,56,40,255), Color(168,86,52,255)},
    far = Color(48,30,28,255), mid = Color(72,46,36,255), acc = Color(222,108,48,255),
    g1 = Color(92,74,62,255), g2 = Color(46,38,34,255), kind = "village"
  },
  {
    key = "forest",
    sky = {Color(22,30,28,255), Color(32,45,40,255), Color(44,64,54,255), Color(59,84,68,255)},
    far = Color(26,38,32,255), mid = Color(38,58,42,255), acc = Color(92,58,40,255),
    g1 = Color(76,92,74,255), g2 = Color(38,44,38,255), kind = "forest"
  },
  {
    key = "ice_cave",
    sky = {Color(22,34,44,255), Color(32,52,68,255), Color(46,76,96,255), Color(76,116,138,255)},
    far = Color(28,46,60,255), mid = Color(84,150,180,255), acc = Color(210,236,244,255),
    g1 = Color(168,194,208,255), g2 = Color(44,60,74,255), kind = "ice"
  },
  {
    key = "valhalla",
    sky = {Color(38,30,24,255), Color(68,50,32,255), Color(110,80,42,255), Color(168,126,60,255)},
    far = Color(54,40,26,255), mid = Color(140,104,48,255), acc = Color(218,168,72,255),
    g1 = Color(122,110,92,255), g2 = Color(56,48,40,255), kind = "valhalla"
  },
}

for _, b in ipairs(BIOMES) do
  local spr = Sprite(480, 270, ColorMode.RGB)
  local lFar = spr.layers[1]; lFar.name = "Far_Sky"
  local lMid = spr:newLayer(); lMid.name = "Mid_Parallax"
  local lGnd = spr:newLayer(); lGnd.name = "Ground_Tile"

  -- 1. Far Sky + Distant Peaks
  local imFar = Image(480, 270, ColorMode.RGB)
  for i = 1, 4 do rect(imFar, 0, (i - 1) * 53, 479, i * 53, b.sky[i]) end
  tri(imFar, 0, 212, 95, 100, 195, 212, b.far)
  tri(imFar, 150, 212, 260, 82, 370, 212, b.far)
  tri(imFar, 310, 212, 420, 96, 480, 212, b.far)
  spr:newCel(lFar, spr.frames[1]).image = imFar

  -- 2. Mid Parallax Layer (biome-specific silhouettes!)
  local imMid = Image(480, 270, ColorMode.RGB)
  if b.kind == "peaks" then
    for x = 20, 440, 110 do
      tri(imMid, x, 208, x + 45, 140, x + 90, 208, b.mid)
      tri(imMid, x + 32, 160, x + 45, 140, x + 58, 160, b.acc)
    end
  elseif b.kind == "village" then
    for x = 30, 420, 120 do
      rect(imMid, x, 168, x + 52, 208, b.mid)
      tri(imMid, x - 6, 168, x + 26, 142, x + 58, 168, b.far)
      rect(imMid, x + 12, 152, x + 24, 166, b.acc) -- fire
    end
  elseif b.kind == "forest" then
    for x = 16, 450, 56 do
      rect(imMid, x + 10, 174, x + 16, 208, b.acc)
      tri(imMid, x, 184, x + 13, 126, x + 26, 184, b.mid)
      tri(imMid, x + 2, 164, x + 13, 116, x + 24, 164, b.mid)
    end
  elseif b.kind == "ice" then
    for x = 20, 440, 90 do
      tri(imMid, x, 208, x + 18, 134, x + 36, 208, b.mid)
      tri(imMid, x + 12, 150, x + 18, 134, x + 24, 150, b.acc)
      tri(imMid, x + 40, 0, x + 52, 65, x + 64, 0, b.mid) -- icicles
    end
  else -- valhalla
    for x = 28, 430, 96 do
      rect(imMid, x, 120, x + 16, 208, b.mid)
      rect(imMid, x - 4, 114, x + 20, 122, b.acc)
      rect(imMid, x + 4, 124, x + 12, 208, b.acc)
    end
  end
  spr:newCel(lMid, spr.frames[1]).image = imMid

  -- 3. Ground Tile Strip
  local imGnd = Image(480, 270, ColorMode.RGB)
  rect(imGnd, 0, 208, 479, 213, b.g1)
  rect(imGnd, 0, 214, 479, 269, b.g2)
  for x = 0, 464, 24 do
    rect(imGnd, x + 4, 220, x + 16, 224, b.mid)
  end
  spr:newCel(lGnd, spr.frames[1]).image = imGnd

  spr:saveAs(ASE_DIR .. "/level_" .. b.key .. ".aseprite")
  -- Export each parallax layer individually via Aseprite!
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, layer="Far_Sky",     textureFilename=S6_DIR .. "/" .. b.key .. "_far.png",    trim=false }
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, layer="Mid_Parallax",textureFilename=S6_DIR .. "/" .. b.key .. "_mid.png",    trim=false }
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, layer="Ground_Tile", textureFilename=S6_DIR .. "/" .. b.key .. "_ground.png", trim=false }
  spr:close()
end

print("ASEPRITE_STAGE6_LEVELS_COMPLETE")
