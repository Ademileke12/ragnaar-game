-- RAGNAAR — Native Aseprite 1.3.18.7-dev Top-Quality VFX, Master Map & Obstacles
local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S1_DIR  = BASE .. "/assets/stage1/sheets"
local S5_DIR  = BASE .. "/assets/stage5/ui"
local OBS_DIR = BASE .. "/assets/stage6/obstacles"
app.fs.makeDirectory(OBS_DIR)

local PAL = {
  SW  = Color(242, 236, 228, 255),
  IG  = Color(184, 192, 200, 255),
  SB  = Color(118, 128, 140, 255),
  SD  = Color(68, 76, 90, 255),
  CY1 = Color(96, 224, 240, 255),
  CY2 = Color(48, 148, 188, 255),
  BR1 = Color(218, 174, 82, 255),
  FO1 = Color(232, 118, 52, 255),
  RC1 = Color(148, 56, 48, 255),
  LB1 = Color(168, 118, 82, 255),
  LB2 = Color(118, 76, 52, 255),
  LB3 = Color(78, 48, 34, 255),
  SEA = Color(36, 52, 74, 255),
  SEA2= Color(52, 74, 102, 255),
  FG1 = Color(52, 84, 58, 255),
  FG2 = Color(34, 56, 38, 255),
  DRK = Color(24, 22, 28, 255),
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

local function tri(img, x0, y0, x1, y1, x2, y2, col)
  local miny = math.max(0, math.floor(math.min(y0, y1, y2)))
  local maxy = math.min(img.height - 1, math.floor(math.max(y0, y1, y2)))
  local d1 = (y1 ~= y0) and (y1 - y0) or 1
  local d2 = (y1 ~= y2) and (y1 - y2) or 1
  for y = miny, maxy do
    local lx = x0 + (x1 - x0) * ((y - y0) / d1)
    local rx = x2 + (x1 - x2) * ((y - y2) / d2)
    if lx > rx then lx, rx = rx, lx end
    rect(img, lx, y, rx, y, col)
  end
end

-- ===========================================================================
-- 1. TOP-QUALITY VFX IN ASEPRITE
-- ===========================================================================
-- A. Lightning Slam (64x64, 4f)
local sprL = Sprite(64, 64, ColorMode.RGB)
for f = 0, 3 do
  local fr = (f == 0) and sprL.frames[1] or sprL:newEmptyFrame(f + 1)
  fr.duration = 0.083
  local im = Image(64, 64, ColorMode.RGB)
  if f <= 1 then
    local pts = {{29, 1}, {36, 14}, {27, 27}, {35, 40}, {32, 56}}
    for i = 1, #pts - 1 do
      local x0, y0, x1, y1 = pts[i][1], pts[i][2], pts[i+1][1], pts[i+1][2]
      for s = 0, math.abs(y1 - y0) do
        local bx = math.floor(x0 + (x1 - x0) * s / math.max(1, math.abs(y1 - y0)))
        local by = y0 + s
        rect(im, bx - (2 - f), by, bx + (2 - f), by, PAL.CY2)
        rect(im, bx - 1, by, bx + 1, by, PAL.CY1)
        px(im, bx, by, PAL.SW)
      end
    end
    for s = 0, 8 do
      px(im, 36 + s, 14 + s, PAL.CY1)
      px(im, 27 - s, 27 + s, PAL.CY1)
    end
  end
  local r = 7 + f * 6
  rect(im, 32 - r, 52, 32 + r, 58, PAL.FO1)
  rect(im, 32 - math.floor(r * 0.7), 54, 32 + math.floor(r * 0.7), 58, PAL.BR1)
  rect(im, 32 - math.floor(r * 0.35), 55, 32 + math.floor(r * 0.35), 58, PAL.SW)
  for _, sp in ipairs({{-12 - f*3, 46 - f*2}, {12 + f*3, 45 - f*2}, {-6 - f*2, 42 - f*3}, {7 + f*2, 43 - f*3}}) do
    rect(im, 32 + sp[1], sp[2], 32 + sp[1] + 1, sp[2] + 1, (f < 2) and PAL.SW or PAL.BR1)
  end
  sprL:newCel(sprL.layers[1], fr).image = im
end
sprL:saveAs(ASE_DIR .. "/ragnaar_vfx_64.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/vfx_lightning_slam_sheet.png", trim=false }
sprL:close()

-- B. Hit Sparks (32x32, 4f) — Star-burst + radiating streaks
local sprS = Sprite(32, 32, ColorMode.RGB)
for f = 0, 3 do
  local fr = (f == 0) and sprS.frames[1] or sprS:newEmptyFrame(f + 1)
  fr.duration = 0.075
  local im = Image(32, 32, ColorMode.RGB)
  if f == 0 then
    rect(im, 10, 15, 22, 17, PAL.SW); rect(im, 15, 10, 17, 22, PAL.SW)
    rect(im, 13, 13, 19, 19, PAL.BR1)
  end
  local r = 4 + f * 3
  for a = 0, 315, 45 do
    local rad = math.rad(a + f * 12)
    local x, y = 16 + math.cos(rad) * r, 16 + math.sin(rad) * r
    rect(im, x, y, x + 1, y + 1, (f < 2) and PAL.FO1 or PAL.BR1)
    px(im, x + math.cos(rad) * 2, y + math.sin(rad) * 2, PAL.SW)
  end
  sprS:newCel(sprS.layers[1], fr).image = im
end
sprS:saveAs(ASE_DIR .. "/ragnaar_vfx_32.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/vfx_hit_sparks_sheet.png", trim=false }
sprS:close()

-- ===========================================================================
-- 2. DETAILED MASTER NORDIC WORLD MAP (480x180)
-- ===========================================================================
local sprMap = Sprite(480, 180, ColorMode.RGB)
local m = Image(480, 180, ColorMode.RGB)
rect(m, 0, 0, 479, 179, PAL.SEA)
-- Stylized ocean wave dashes
for y = 14, 168, 18 do
  for x = (y % 36 == 14) and 12 or 28, 460, 42 do
    rect(m, x, y, x + 10, y + 1, PAL.SEA2)
  end
end
-- Compass Rose in bottom-left sea
rect(m, 22, 138, 42, 158, PAL.DRK)
rect(m, 31, 134, 33, 162, PAL.BR1); rect(m, 18, 147, 46, 149, PAL.BR1)
rect(m, 30, 146, 34, 150, PAL.SW)

-- 5 Detailed Island/Continent Regions
-- 1. Snowy Fjord (left)
rect(m, 16, 44, 96, 114, PAL.SB); rect(m, 22, 48, 90, 106, PAL.IG)
tri(m, 24, 92, 46, 52, 68, 92, PAL.SD); tri(m, 38, 66, 46, 52, 54, 66, PAL.SW)
-- Viking Longship near fjord
rect(m, 64, 122, 86, 128, PAL.LB2); rect(m, 74, 110, 76, 122, PAL.LB3); rect(m, 68, 112, 82, 118, PAL.RC1)

-- 2. Burning Village
rect(m, 110, 56, 192, 124, PAL.LB3); rect(m, 116, 60, 186, 118, PAL.LB2)
for _, hx in ipairs({124, 154}) do
  rect(m, hx, 78, hx + 20, 96, PAL.LB1); tri(m, hx - 3, 78, hx + 10, 64, hx + 23, 78, PAL.DRK)
  rect(m, hx + 6, 70, hx + 14, 78, PAL.FO1)
end

-- 3. Dark Forest
rect(m, 206, 44, 290, 118, PAL.FG2); rect(m, 212, 48, 284, 112, PAL.FG1)
for tx = 218, 274, 16 do
  tri(m, tx, 84, tx + 7, 58, tx + 14, 84, PAL.FG2)
  tri(m, tx + 1, 98, tx + 7, 74, tx + 13, 98, PAL.FG2)
end

-- 4. Ice Cave Citadel
rect(m, 304, 34, 382, 108, PAL.CY2); rect(m, 310, 38, 376, 102, PAL.CY1)
tri(m, 316, 86, 342, 40, 368, 86, PAL.SW); rect(m, 334, 68, 350, 86, PAL.DRK)

-- 5. Valhalla Gate (Golden Peak)
rect(m, 396, 24, 466, 98, PAL.LB2); rect(m, 402, 28, 460, 92, PAL.BR1)
rect(m, 416, 40, 424, 82, PAL.SW); rect(m, 438, 40, 446, 82, PAL.SW)
rect(m, 412, 34, 450, 42, PAL.SW)

-- Winding stone road connecting all 5 regions + Gold Waypoint Nodes
local nodes = {{56, 98}, {150, 102}, {248, 92}, {342, 82}, {430, 74}}
for i = 1, #nodes - 1 do
  local x0, y0, x1, y1 = nodes[i][1], nodes[i][2], nodes[i+1][1], nodes[i+1][2]
  for s = 0, 12 do
    local rx = math.floor(x0 + (x1 - x0) * s / 12)
    local ry = math.floor(y0 + (y1 - y0) * s / 12)
    rect(m, rx - 1, ry - 1, rx + 2, ry + 1, PAL.SW)
  end
end
for _, n in ipairs(nodes) do
  rect(m, n[1] - 4, n[2] - 4, n[1] + 4, n[2] + 4, PAL.DRK)
  rect(m, n[1] - 3, n[2] - 3, n[1] + 3, n[2] + 3, PAL.BR1)
end

sprMap:newCel(sprMap.layers[1], sprMap.frames[1]).image = m
sprMap:saveAs(ASE_DIR .. "/master_map.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S5_DIR .. "/stage_select_map.png", trim=false }
sprMap:close()

-- ===========================================================================
-- 3. OBSTACLES & HAZARDS (Exported natively from Aseprite)
-- ===========================================================================
local function save_obs(name, w, h, draw_fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  local im = Image(w, h, ColorMode.RGB)
  draw_fn(im)
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/obs_" .. name .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=OBS_DIR .. "/" .. name .. ".png", trim=false }
  sp:close()
end

save_obs("crate", 24, 24, function(im)
  rect(im, 2, 2, 21, 21, PAL.LB3); rect(im, 4, 4, 19, 19, PAL.LB1)
  rect(im, 4, 10, 19, 12, PAL.LB2); rect(im, 2, 2, 21, 4, PAL.IG); rect(im, 2, 19, 21, 21, PAL.IG)
end)

save_obs("spikes", 28, 16, function(im)
  rect(im, 0, 13, 27, 15, PAL.SD)
  for sx = 2, 22, 6 do
    tri(im, sx, 13, sx + 3, 2, sx + 6, 13, PAL.IG)
    px(im, sx + 3, 2, PAL.SW); px(im, sx + 3, 4, PAL.SW)
  end
end)

save_obs("brazier", 20, 28, function(im)
  rect(im, 4, 16, 15, 27, PAL.SD); rect(im, 2, 13, 17, 16, PAL.IG)
  tri(im, 4, 13, 10, 2, 16, 13, PAL.FO1); tri(im, 7, 13, 10, 6, 13, 13, PAL.BR1)
end)

save_obs("platform", 64, 14, function(im)
  rect(im, 0, 0, 63, 13, PAL.SD); rect(im, 2, 1, 61, 5, PAL.IG)
  for x = 4, 56, 12 do rect(im, x, 7, x + 8, 11, PAL.SB) end
end)

print("ASEPRITE_VFX_MAP_OBSTACLES_COMPLETE")
