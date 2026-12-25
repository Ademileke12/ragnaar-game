-- RAGNAAR — Native Aseprite 1.3.18.7-dev 16x16 Biome Tilesets & Architectural Decor
-- Generates 16x16 tileset strips (9 tiles = 144x16) for all 5 biomes:
--   0=Empty, 1=TopGround, 2=SubDirt/Brick, 3=OneWayBridge/Deck, 4=SolidWall/Ceiling,
--   5=SlopeUpRight, 6=SlopeDownRight, 7=WaterTop, 8=WaterDeep, 9=InteriorBackWall
-- Plus rich multi-tile architectural props (longhouse, pine_tree, torch_wall, rune_pillar).

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local TILE_DIR = BASE .. "/assets/stage6/tilesets"
local DEC_DIR  = BASE .. "/assets/stage6/decor"
app.fs.makeDirectory(TILE_DIR)
app.fs.makeDirectory(DEC_DIR)

local function px(im, x, y, c)
  x = math.floor(x); y = math.floor(y)
  if x >= 0 and x < im.width and y >= 0 and y < im.height then im:drawPixel(x, y, c) end
end
local function rect(im, x0, y0, x1, y1, c)
  x0 = math.max(0, math.floor(x0)); y0 = math.max(0, math.floor(y0))
  x1 = math.min(im.width - 1, math.floor(x1)); y1 = math.min(im.height - 1, math.floor(y1))
  for y = y0, y1 do for x = x0, x1 do im:drawPixel(x, y, c) end end
end

local BIOMES = {
  {
    key = "fjord",
    top1 = Color(236, 232, 224, 255), top2 = Color(186, 198, 212, 255),
    sub1 = Color(78, 86, 98, 255),    sub2 = Color(52, 58, 68, 255),    sub3 = Color(36, 40, 48, 255),
    wood1= Color(164, 114, 76, 255),  wood2= Color(110, 72, 48, 255),
    wall1= Color(102, 110, 124, 255), wall2= Color(64, 70, 82, 255),
    wat1 = Color(96, 196, 224, 255),  wat2 = Color(44, 92, 128, 255),   wat3 = Color(28, 56, 84, 255),
    back1= Color(48, 42, 38, 255),    back2= Color(34, 30, 28, 255),
  },
  {
    key = "ice_cave",
    top1 = Color(214, 240, 248, 255), top2 = Color(120, 206, 230, 255),
    sub1 = Color(54, 94, 118, 255),   sub2 = Color(36, 66, 86, 255),    sub3 = Color(22, 42, 58, 255),
    wood1= Color(138, 174, 192, 255), wood2= Color(82, 114, 134, 255),
    wall1= Color(86, 148, 176, 255),  wall2= Color(48, 84, 108, 255),
    wat1 = Color(148, 234, 248, 255), wat2 = Color(48, 138, 176, 255),  wat3 = Color(26, 76, 106, 255),
    back1= Color(28, 44, 58, 255),    back2= Color(20, 32, 44, 255),
  },
  {
    key = "forest",
    top1 = Color(86, 128, 84, 255),   top2 = Color(56, 88, 58, 255),
    sub1 = Color(82, 68, 58, 255),    sub2 = Color(58, 48, 42, 255),    sub3 = Color(38, 32, 30, 255),
    wood1= Color(152, 104, 68, 255),  wood2= Color(98, 64, 42, 255),
    wall1= Color(112, 116, 118, 255), wall2= Color(70, 74, 78, 255),
    wat1 = Color(78, 138, 128, 255),  wat2 = Color(42, 82, 78, 255),    wat3 = Color(26, 52, 52, 255),
    back1= Color(42, 44, 48, 255),    back2= Color(28, 30, 34, 255),
  },
  {
    key = "valhalla",
    top1 = Color(236, 198, 104, 255), top2 = Color(178, 132, 56, 255),
    sub1 = Color(114, 98, 82, 255),   sub2 = Color(78, 66, 56, 255),    sub3 = Color(50, 42, 36, 255),
    wood1= Color(218, 174, 82, 255),  wood2= Color(148, 104, 44, 255),
    wall1= Color(168, 152, 126, 255), wall2= Color(112, 98, 80, 255),
    wat1 = Color(238, 140, 62, 255),  wat2 = Color(174, 66, 36, 255),   wat3 = Color(102, 34, 24, 255),
    back1= Color(64, 48, 38, 255),    back2= Color(44, 34, 28, 255),
  },
}

for _, b in ipairs(BIOMES) do
  local sp = Sprite(160, 16, ColorMode.RGB) -- 10 slots (0..9) of 16x16
  local im = Image(160, 16, ColorMode.RGB)

  -- Tile 1 (x=16): Top Terrain (snow/grass/marble lip + textured stone below)
  rect(im, 16, 0, 31, 3, b.top1)
  rect(im, 16, 4, 31, 5, b.top2)
  for x = 17, 30, 3 do px(im, x, 5, b.top1); px(im, x + 1, 6, b.top2) end
  rect(im, 16, 6, 31, 15, b.sub1)
  for y = 7, 15, 4 do
    rect(im, 16, y, 31, y, b.sub3)
    for x = 16 + ((y % 8 == 7) and 0 or 4), 31, 8 do rect(im, x, y, x, math.min(15, y + 3), b.sub3) end
  end
  rect(im, 17, 7, 22, 9, b.sub2); rect(im, 25, 11, 30, 13, b.sub2)

  -- Tile 2 (x=32): Underground Stone/Brick Fill
  rect(im, 32, 0, 47, 15, b.sub2)
  for y = 0, 15, 4 do
    rect(im, 32, y, 47, y, b.sub3)
    for x = 32 + ((y % 8 == 0) and 2 or 6), 47, 8 do
      rect(im, x, y, x, math.min(15, y + 3), b.sub3)
      px(im, x + 1, y + 1, b.sub1)
    end
  end

  -- Tile 3 (x=48): One-Way Wooden Bridge / Catwalk Plank
  rect(im, 48, 0, 63, 4, b.wood1)
  rect(im, 48, 4, 63, 6, b.wood2)
  for x = 51, 62, 4 do rect(im, x, 0, x, 6, b.sub3) end
  rect(im, 48, 7, 50, 11, b.wood2); rect(im, 61, 7, 63, 11, b.wood2)

  -- Tile 4 (x=64): Solid Carved Fortress Wall / Ceiling Block
  rect(im, 64, 0, 79, 15, b.wall1)
  rect(im, 64, 0, 79, 1, b.top2); rect(im, 64, 14, 79, 15, b.sub3)
  rect(im, 66, 3, 77, 12, b.wall2)
  rect(im, 68, 5, 75, 10, b.wall1)
  px(im, 65, 1, b.top1); px(im, 78, 1, b.top1)

  -- Tile 5 (x=80): Slope Up-Right (/)
  for lx = 0, 15 do
    local top_y = 15 - lx
    rect(im, 80 + lx, top_y, 80 + lx, math.min(15, top_y + 3), b.top1)
    if top_y + 4 <= 15 then rect(im, 80 + lx, top_y + 4, 80 + lx, 15, b.sub1) end
  end

  -- Tile 6 (x=96): Slope Down-Right (\)
  for lx = 0, 15 do
    local top_y = lx
    rect(im, 96 + lx, top_y, 96 + lx, math.min(15, top_y + 3), b.top1)
    if top_y + 4 <= 15 then rect(im, 96 + lx, top_y + 4, 96 + lx, 15, b.sub1) end
  end

  -- Tile 7 (x=112): Water / Lava Surface with Foam Crest
  rect(im, 112, 3, 127, 5, b.wat1)
  for x = 113, 126, 4 do px(im, x, 2, b.top1); px(im, x + 1, 3, b.top1) end
  rect(im, 112, 6, 127, 15, b.wat2)
  for x = 114, 125, 5 do rect(im, x, 9, x + 2, 9, b.wat1) end

  -- Tile 8 (x=128): Deep Water
  rect(im, 128, 0, 143, 15, b.wat3)
  for y = 3, 13, 5 do rect(im, 130 + (y % 4), y, 136 + (y % 4), y, b.wat2) end

  -- Tile 9 (x=144): Non-Solid Interior Back-Wall (Timber / Cave / Hall)
  rect(im, 144, 0, 159, 15, b.back1)
  for y = 0, 15, 4 do rect(im, 144, y, 159, y, b.back2) end
  rect(im, 151, 0, 152, 15, b.back2)

  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/tileset_" .. b.key .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=TILE_DIR .. "/tileset_" .. b.key .. ".png", trim=false }
  sp:close()
end

-- ===========================================================================
-- ARCHITECTURAL DECOR PROPS IN ASEPRITE
-- ===========================================================================
local function save_dec(name, w, h, fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  local im = Image(w, h, ColorMode.RGB)
  fn(im)
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/decor_" .. name .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=DEC_DIR .. "/" .. name .. ".png", trim=false }
  sp:close()
end

-- 1. Viking Longhouse (96x64)
save_dec("longhouse", 96, 64, function(im)
  local w1, w2, w3 = Color(148, 100, 66, 255), Color(102, 66, 44, 255), Color(62, 40, 28, 255)
  local snow, fire, gold, stone = Color(236, 232, 224, 255), Color(232, 128, 48, 255), Color(218, 174, 82, 255), Color(96, 104, 118, 255)
  -- Chimney
  rect(im, 68, 4, 78, 20, stone)
  -- Pitched Shingle Roof + Snow Trim + Dragon Gables
  for ry = 0, 24 do
    local x0 = 4 + (24 - ry)
    local x1 = 91 - (24 - ry)
    rect(im, x0, 10 + ry, x1, 10 + ry, (ry % 4 == 0) and w3 or w2)
    rect(im, x0, 10 + ry, x0 + 3, 10 + ry, snow)
    rect(im, x1 - 3, 10 + ry, x1, 10 + ry, snow)
  end
  rect(im, 42, 4, 53, 12, gold) -- ridge dragon ornament
  -- Timber walls & planks
  rect(im, 10, 35, 85, 63, w1)
  for y = 39, 60, 5 do rect(im, 10, y, 85, y, w3) end
  rect(im, 10, 35, 14, 63, w3); rect(im, 81, 35, 85, 63, w3)
  -- Glowing Hearth Windows + Carved Arch Door
  rect(im, 20, 42, 30, 50, w3); rect(im, 22, 44, 28, 48, fire); rect(im, 24, 45, 26, 47, gold)
  rect(im, 65, 42, 75, 50, w3); rect(im, 67, 44, 73, 48, fire); rect(im, 69, 45, 71, 47, gold)
  rect(im, 41, 42, 54, 63, w3); rect(im, 43, 44, 52, 63, w2); rect(im, 45, 51, 50, 54, gold)
end)

-- 2. Snow-Dusted Pine Tree (32x64)
save_dec("pine_tree", 32, 64, function(im)
  local tr, g1, g2, sw = Color(86, 54, 38, 255), Color(54, 92, 64, 255), Color(34, 60, 44, 255), Color(236, 232, 224, 255)
  rect(im, 13, 46, 18, 63, tr)
  local tiers = {{6, 18, 10}, {16, 34, 13}, {28, 48, 15}}
  for _, t in ipairs(tiers) do
    for y = t[1], t[2] do
      local frac = (y - t[1]) / math.max(1, t[2] - t[1])
      local hw = math.floor(1 + frac * t[3])
      rect(im, 16 - hw, y, 16 + hw, y, (y % 3 == 0) and g2 or g1)
      if frac < 0.28 then rect(im, 16 - hw, y, 16 + math.floor(hw / 2), y, sw) end
    end
  end
end)

-- 3. Flickering Wall Sconce Torch (16x24)
save_dec("torch_wall", 16, 24, function(im)
  rect(im, 6, 10, 9, 22, Color(78, 52, 36, 255))
  rect(im, 4, 9, 11, 12, Color(132, 140, 152, 255))
  rect(im, 5, 3, 10, 9, Color(232, 118, 52, 255))
  rect(im, 6, 5, 9, 9, Color(218, 174, 82, 255))
  rect(im, 7, 7, 8, 9, Color(242, 236, 228, 255))
end)

-- 4. Carved Runic Stone Pillar (24x64)
save_dec("rune_pillar", 24, 64, function(im)
  local s1, s2, s3, cy = Color(138, 146, 158, 255), Color(86, 94, 108, 255), Color(52, 58, 68, 255), Color(96, 224, 240, 255)
  rect(im, 2, 0, 21, 6, s1); rect(im, 2, 58, 21, 63, s1)
  rect(im, 5, 6, 18, 58, s2); rect(im, 5, 6, 8, 58, s1); rect(im, 16, 6, 18, 58, s3)
  rect(im, 11, 16, 12, 42, cy); rect(im, 9, 22, 14, 24, cy); rect(im, 9, 34, 14, 36, cy)
end)

print("ASEPRITE_TILESETS_AND_DECOR_COMPLETE")
