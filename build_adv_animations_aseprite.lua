-- RAGNAAR — Native Aseprite 1.3.18.7-dev Advanced Character Animations
-- Uses the EXACT redesigned Highland Chieftain silhouette, tartan, beard, crown,
-- curved arms with silver bracers, and tall brass buckle so stairs/ladder/door match Idle 1:1!

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S1_DIR  = BASE .. "/assets/stage1/sheets"

local PAL = {
  CH1 = Color(44, 42, 46, 255),   CH2 = Color(64, 66, 74, 255),
  CH3 = Color(92, 96, 106, 255),  SW  = Color(242, 236, 228, 255),
  IG  = Color(184, 192, 200, 255),SB  = Color(118, 128, 140, 255),
  SK1 = Color(240, 204, 174, 255),SK2 = Color(216, 168, 134, 255),
  SK3 = Color(176, 124, 96, 255), FG1 = Color(66, 112, 82, 255),
  FG2 = Color(44, 78, 56, 255),   RC1 = Color(132, 56, 48, 255),
  RC2 = Color(92, 38, 34, 255),   LB2 = Color(118, 76, 52, 255),
  LB3 = Color(78, 48, 34, 255),   BR1 = Color(218, 174, 82, 255),
  CY1 = Color(96, 224, 240, 255), SHD = Color(42, 40, 48, 135),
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
local function ellipse(img, cx, cy, rx, ry, col)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      if ((x - cx)^2) / (rx^2) + ((y - cy)^2) / (ry^2) <= 1.0 then px(img, x, y, col) end
    end
  end
end

local function draw_base_body(img, cx, by, l_foot_dy, r_foot_dy, arm_l_dy, arm_r_dy, lean_x, show_shadow)
  if show_shadow then
    rect(img, cx - 22, 57, cx + 7, 58, PAL.SHD)
    rect(img, cx - 14, 56, cx + 5, 57, PAL.SHD)
  end

  -- Staggered stubby boots matching Idle
  rect(img, cx + 4 + lean_x, 51 + r_foot_dy, cx + 6 + lean_x, 55 + r_foot_dy, PAL.LB3)
  rect(img, cx + 4 + lean_x, 54 + r_foot_dy, cx + 7 + lean_x, 55 + r_foot_dy, PAL.LB2)
  rect(img, cx - 6 + lean_x, 53 + l_foot_dy, cx - 4 + lean_x, 57 + l_foot_dy, PAL.LB3)
  rect(img, cx - 6 + lean_x, 56 + l_foot_dy, cx - 3 + lean_x, 57 + l_foot_dy, PAL.LB2)

  -- Rounded Pear-Shaped Barrel-Chested Tartan Torso (1:1 with Idle!)
  for y = 19 + by, 51 + by do
    local ryl = y - by
    local hw = (ryl < 23) and (7 + (ryl - 19) * 2) or ((ryl < 32) and (13 + math.floor((ryl - 23) / 3)) or ((ryl < 46) and 15 or 14))
    for x = cx - hw + lean_x, cx + hw + lean_x do
      local d1 = ((x - (cx + lean_x)) + (ryl - 19)) % 7
      local d2 = ((x - (cx + lean_x)) - (ryl - 19)) % 7
      local col
      if x > cx + hw + lean_x - 3 or ryl > 49 then col = PAL.FG2
      elseif d1 < 3 then col = (d2 < 2) and PAL.RC2 or PAL.RC1
      elseif d2 < 2 then col = PAL.RC2
      else col = PAL.FG1 end
      px(img, x, y, col)
    end
  end

  -- Thick Brown Belt & Tall Rectangular Brass Buckle
  rect(img, cx - 15 + lean_x, 39 + by, cx + 15 + lean_x, 45 + by, PAL.LB2)
  rect(img, cx - 15 + lean_x, 44 + by, cx + 15 + lean_x, 45 + by, PAL.LB3)
  rect(img, cx + 2 + lean_x, 39 + by, cx + 9 + lean_x, 45 + by, PAL.BR1)
  rect(img, cx + 4 + lean_x, 40 + by, cx + 7 + lean_x, 44 + by, PAL.LB3)
  rect(img, cx + 5 + lean_x, 41 + by, cx + 6 + lean_x, 42 + by, PAL.BR1)

  -- Left Arm with sleeve cap, bicep highlight & silver wrist bracer
  ellipse(img, cx - 14 + lean_x, 27 + by + arm_l_dy, 4, 4, PAL.LB3)
  rect(img, cx - 16 + lean_x, 29 + by + arm_l_dy, cx - 11 + lean_x, 41 + by + arm_l_dy, PAL.SK2)
  ellipse(img, cx - 14 + lean_x, 34 + by + arm_l_dy, 2, 3, PAL.SK1)
  rect(img, cx - 15 + lean_x, 40 + by + arm_l_dy, cx - 10 + lean_x, 43 + by + arm_l_dy, PAL.IG)
  rect(img, cx - 14 + lean_x, 43 + by + arm_l_dy, cx - 11 + lean_x, 45 + by + arm_l_dy, PAL.SK2)

  -- Head, Rosy Cheek, Textured Charcoal Beard & Tilted Horned Crown (1:1 with Idle!)
  ellipse(img, cx + lean_x, 19 + by, 6, 6, PAL.CH1)
  rect(img, cx - 2 + lean_x, 14 + by, cx + 5 + lean_x, 20 + by, PAL.SK2)
  rect(img, cx + 1 + lean_x, 15 + by, cx + 4 + lean_x, 17 + by, PAL.SK1)
  px(img, cx + 3 + lean_x, 18 + by, PAL.SK3)
  px(img, cx + lean_x, 16 + by, PAL.SW); px(img, cx + 3 + lean_x, 16 + by, PAL.SW)

  ellipse(img, cx + 1 + lean_x, 25 + by, 5, 7, PAL.CH1)
  px(img, cx + 1 + lean_x, 19 + by, PAL.SW)
  px(img, cx - 1 + lean_x, 23 + by, PAL.CH2); px(img, cx + 3 + lean_x, 25 + by, PAL.CH3)
  px(img, cx + lean_x, 28 + by, PAL.CH2); px(img, cx + 2 + lean_x, 30 + by, PAL.CH3)

  rect(img, cx - 4 + lean_x, 11 + by, cx + 3 + lean_x, 14 + by, PAL.IG)
  rect(img, cx - 3 + lean_x, 12 + by, cx + 2 + lean_x, 13 + by, PAL.SB)
  rect(img, cx - 6 + lean_x, 9 + by, cx - 4 + lean_x, 11 + by, PAL.SW); px(img, cx - 7 + lean_x, 8 + by, PAL.IG)
  rect(img, cx + 2 + lean_x, 8 + by, cx + 4 + lean_x, 11 + by, PAL.SW); px(img, cx + 3 + lean_x, 7 + by, PAL.SW)

  -- Right Arm with sleeve cap & silver wrist bracer
  ellipse(img, cx + 13 + lean_x, 25 + by + arm_r_dy, 4, 3, PAL.LB3)
  rect(img, cx + 13 + lean_x, 27 + by + arm_r_dy, cx + 17 + lean_x, 34 + by + arm_r_dy, PAL.SK2)
  rect(img, cx + 14 + lean_x, 28 + by + arm_r_dy, cx + 16 + lean_x, 32 + by + arm_r_dy, PAL.SK1)
  rect(img, cx + 13 + lean_x, 33 + by + arm_r_dy, cx + 17 + lean_x, 36 + by + arm_r_dy, PAL.IG)
end

-- 1. STAIR CLIMBING (6f)
local sprSt = Sprite(64, 64, ColorMode.RGB)
local stair_poses = {
  {0, -2, 0, -1, 0, 1},
  {-1, -4, 1, -3, -2, 1},
  {0, -1, -2, 0, 0, 1},
  {-1, 0, -4, 1, 2, 1},
  {-2, -3, -1, -2, 1, 1},
  {0, 0, 0, 0, 0, 0},
}
for i, p in ipairs(stair_poses) do
  local fr = (i == 1) and sprSt.frames[1] or sprSt:newEmptyFrame(i)
  fr.duration = 0.11
  local im = Image(64, 64, ColorMode.RGB)
  draw_base_body(im, 32, p[1], p[2], p[3], p[4], p[5], p[6], true)
  sprSt:newCel(sprSt.layers[1], fr).image = im
end
sprSt:saveAs(ASE_DIR .. "/ragnaar_climb_stairs.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/ragnaar_climb_stairs_sheet.png", trim=false }
sprSt:close()

-- 2. LADDER / ROPE / RIGGING CLIMB (4f)
local sprLad = Sprite(64, 64, ColorMode.RGB)
local lad_poses = {
  {0, -3, 0, -9, -2, 0},
  {-1, -1, -3, -3, -8, 0},
  {0, 0, -3, -8, -3, 0},
  {-1, -3, -1, -2, -9, 0},
}
for i, p in ipairs(lad_poses) do
  local fr = (i == 1) and sprLad.frames[1] or sprLad:newEmptyFrame(i)
  fr.duration = 0.12
  local im = Image(64, 64, ColorMode.RGB)
  draw_base_body(im, 32, p[1], p[2], p[3], p[4], p[5], p[6], false)
  sprLad:newCel(sprLad.layers[1], fr).image = im
end
sprLad:saveAs(ASE_DIR .. "/ragnaar_climb_ladder.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/ragnaar_climb_ladder_sheet.png", trim=false }
sprLad:close()

-- 3. OPEN DOOR / INTERACT / BOARD BOAT (4f)
local sprInt = Sprite(64, 64, ColorMode.RGB)
for i = 1, 4 do
  local fr = (i == 1) and sprInt.frames[1] or sprInt:newEmptyFrame(i)
  fr.duration = 0.10
  local im = Image(64, 64, ColorMode.RGB)
  draw_base_body(im, 32, (i == 2 or i == 3) and 1 or 0, 0, 0, 0, -7 - i, 1, true)
  if i == 3 then rect(im, 47, 22, 51, 26, PAL.CY1) end
  sprInt:newCel(sprInt.layers[1], fr).image = im
end
sprInt:saveAs(ASE_DIR .. "/ragnaar_interact_door.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/ragnaar_interact_door_sheet.png", trim=false }
sprInt:close()

print("ASEPRITE_CLIMB_MATCH_COMPLETE")
