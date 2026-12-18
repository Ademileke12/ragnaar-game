-- RAGNAAR — Native Aseprite 1.3.18.7-dev Viking Longships, Doors, Stairs, Rope & Key
local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local OBS_DIR = BASE .. "/assets/stage6/obstacles"

local PAL = {
  DRK = Color(22, 20, 26, 255),
  LB1 = Color(168, 118, 82, 255),
  LB2 = Color(118, 76, 52, 255),
  LB3 = Color(78, 48, 34, 255),
  RC1 = Color(148, 56, 48, 255),
  SW  = Color(242, 236, 228, 255),
  IG  = Color(184, 192, 200, 255),
  SD  = Color(68, 76, 90, 255),
  BR1 = Color(218, 174, 82, 255),
  CY1 = Color(96, 224, 240, 255),
  FO1 = Color(232, 118, 52, 255),
}

local function rect(img, x0, y0, x1, y1, col)
  x0 = math.max(0, math.floor(x0)); y0 = math.max(0, math.floor(y0))
  x1 = math.min(img.width - 1, math.floor(x1)); y1 = math.min(img.height - 1, math.floor(y1))
  for y = y0, y1 do for x = x0, x1 do img:drawPixel(x, y, col) end end
end

local function save_obj(name, w, h, fn)
  local sp = Sprite(w, h, ColorMode.RGB)
  local im = Image(w, h, ColorMode.RGB)
  fn(im)
  sp:newCel(sp.layers[1], sp.frames[1]).image = im
  sp:saveAs(ASE_DIR .. "/" .. name .. ".aseprite")
  app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=OBS_DIR .. "/" .. name .. ".png", trim=false }
  sp:close()
end

-- 1. VIKING LONGSHIP (144x72) — Dragon prow, striped sail, shields along hull, oars
save_obj("longship", 144, 72, function(im)
  -- Mast & Striped Sail
  rect(im, 69, 6, 73, 52, PAL.LB3)
  for sx = 44, 98, 8 do
    local col = ((sx / 8) % 2 == 0) and PAL.RC1 or PAL.SW
    rect(im, sx, 12, sx + 7, 38, col)
  end
  rect(im, 42, 10, 100, 12, PAL.LB2) -- yardarm
  -- Curved Wooden Hull
  rect(im, 18, 48, 126, 62, PAL.LB2)
  rect(im, 24, 62, 120, 67, PAL.LB3)
  -- Dragon-head Prow (right) & Stern (left)
  rect(im, 124, 34, 132, 52, PAL.LB2)
  rect(im, 126, 26, 139, 36, PAL.BR1) -- dragon head
  rect(im, 134, 28, 136, 30, PAL.FO1) -- eye
  rect(im, 10, 38, 18, 52, PAL.LB3)
  -- Round Shields along gunwale + Oars
  for shx = 30, 114, 14 do
    local sc = ((shx / 14) % 2 == 0) and PAL.BR1 or PAL.RC1
    rect(im, shx, 50, shx + 8, 58, PAL.IG)
    rect(im, shx + 2, 52, shx + 6, 56, sc)
    rect(im, shx + 3, 62, shx + 5, 71, PAL.LB1) -- oar
  end
end)

-- 2. WRECKED / BURNING LONGSHIP (144x64)
save_obj("longship_wrecked", 144, 64, function(im)
  rect(im, 20, 44, 120, 58, PAL.DRK)
  rect(im, 24, 46, 110, 55, PAL.LB3)
  rect(im, 64, 24, 68, 48, PAL.LB3) -- broken mast
  rect(im, 44, 30, 58, 44, PAL.FO1) -- fire
  rect(im, 48, 34, 54, 44, PAL.BR1)
  rect(im, 88, 34, 102, 46, PAL.FO1)
end)

-- 3. DOORS / PORTALS (Closed/Locked & Open Glowing)
save_obj("door_closed", 32, 56, function(im)
  rect(im, 2, 2, 29, 55, PAL.SD); rect(im, 6, 6, 25, 55, PAL.LB3)
  rect(im, 8, 8, 23, 55, PAL.LB2)
  rect(im, 6, 18, 25, 21, PAL.IG); rect(im, 6, 38, 25, 41, PAL.IG)
  rect(im, 14, 26, 18, 32, PAL.BR1) -- keyhole
end)

save_obj("door_open", 32, 56, function(im)
  rect(im, 2, 2, 29, 55, PAL.SD)
  rect(im, 6, 6, 25, 55, PAL.DRK)
  rect(im, 9, 10, 22, 52, PAL.CY1) -- glowing portal!
  rect(im, 12, 14, 19, 48, PAL.SW)
end)

-- 4. STONE STAIRCASE (64x48, 4 stepped tiers going up-right)
save_obj("stairs_right", 64, 48, function(im)
  for s = 0, 3 do
    local x0 = s * 16
    local y0 = 36 - s * 12
    rect(im, x0, y0, 63, 47, PAL.SD)
    rect(im, x0, y0, x0 + 15, y0 + 3, PAL.IG)
  end
end)

-- 5. CLIMBABLE ROPE / SHIP RIGGING (12x64)
save_obj("rope", 12, 64, function(im)
  for y = 0, 63, 4 do
    rect(im, 5, y, 6, y + 2, PAL.LB1)
    rect(im, 4, y + 2, 7, y + 3, PAL.LB2)
  end
end)

-- 6. GOLDEN KEY (16x16)
save_obj("key_item", 16, 16, function(im)
  rect(im, 2, 5, 7, 10, PAL.BR1); rect(im, 4, 7, 5, 8, PAL.DRK)
  rect(im, 7, 7, 14, 8, PAL.BR1)
  rect(im, 11, 8, 12, 11, PAL.SW); rect(im, 13, 8, 14, 11, PAL.SW)
end)

print("ASEPRITE_BOATS_DOORS_STAIRS_COMPLETE")
