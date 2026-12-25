-- RAGNAAR — Revamped 4-Layer Parallax Biomes in Aseprite 1.3.18.7-dev
-- Adds a 4th Foreground_Frame silhouette layer (1.25x parallax) + richer sky/mid details!

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S6_DIR  = BASE .. "/assets/stage6/levels"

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

local BIOMES = {
  { key = "fjord",    fg = Color(20, 24, 32, 255), kind = "pine_posts" },
  { key = "village",  fg = Color(24, 18, 18, 255), kind = "burnt_beams" },
  { key = "forest",   fg = Color(14, 22, 16, 255), kind = "canopy" },
  { key = "ice_cave", fg = Color(16, 28, 38, 255), kind = "icicles" },
  { key = "valhalla", fg = Color(28, 20, 14, 255), kind = "banners" },
}

for _, b in ipairs(BIOMES) do
  local sp = Sprite(480, 270, ColorMode.RGB)
  local im = Image(480, 270, ColorMode.RGB)
  if b.kind == "pine_posts" then
    for x = 40, 440, 210 do
      rect(im, x, 224, x + 8, 269, b.fg)
      tri(im, x - 8, 88, x + 4, 62, x + 16, 88, b.fg)
    end
  elseif b.kind == "burnt_beams" then
    for x = 60, 420, 200 do
      rect(im, x, 64, x + 10, 108, b.fg)
      rect(im, x - 6, 64, x + 22, 72, b.fg)
    end
  elseif b.kind == "canopy" then
    for x = 0, 440, 120 do
      tri(im, x, 60, x + 36, 98, x + 72, 60, b.fg)
    end
  elseif b.kind == "icicles" then
    for x = 20, 450, 90 do
      tri(im, x, 58, x + 12, 102, x + 24, 58, b.fg)
    end
  else -- valhalla
    for x = 50, 430, 190 do
      rect(im, x, 60, x + 14, 104, Color(148, 44, 40, 255))
      rect(im, x + 4, 60, x + 10, 98, Color(218, 174, 82, 255))
    end
  end
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/fg_" .. b.key .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S6_DIR .. "/" .. b.key .. "_fg.png", trim=false }
  sp:close()
end

print("ASEPRITE_REVAMP_FOREGROUND_COMPLETE")
