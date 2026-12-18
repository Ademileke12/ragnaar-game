-- RAGNAAR — Step 1: Native Aseprite 1.3.18.7-dev Advanced Character Animations
-- Builds stair-climbing (step-on, climb, idle, step-off), ladder/rope/rigging climb,
-- door/interact/board poses, and cold breath puffs in Aseprite!

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S1_DIR  = BASE .. "/assets/stage1/sheets"

local PAL = {
  CH1 = Color(44, 42, 46, 255),   CH2 = Color(64, 66, 74, 255),
  SW  = Color(242, 236, 228, 255),IG  = Color(184, 192, 200, 255),
  SB  = Color(118, 128, 140, 255),SK1 = Color(240, 204, 174, 255),
  SK2 = Color(216, 168, 134, 255),FG1 = Color(66, 112, 82, 255),
  FG2 = Color(44, 78, 56, 255),   RC1 = Color(132, 56, 48, 255),
  LB2 = Color(118, 76, 52, 255),  LB3 = Color(78, 48, 34, 255),
  BR1 = Color(218, 174, 82, 255), CY1 = Color(96, 224, 240, 255),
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

local function draw_base_body(img, cx, by, l_foot_dy, r_foot_dy, arm_l_dy, arm_r_dy, lean_x)
  rect(img, cx - 14, 57, cx + 10, 58, PAL.SHD)
  -- Boots
  rect(img, cx - 7, 52 + l_foot_dy, cx - 3, 57 + l_foot_dy, PAL.LB3)
  rect(img, cx + 2, 52 + r_foot_dy, cx + 6, 57 + r_foot_dy, PAL.LB3)
  -- Rounded Tartan Torso
  for y = 20 + by, 51 + by do
    local ryl = y - by
    local hw = (ryl < 24) and (8 + (ryl - 20) * 2) or 14
    for x = cx - hw + lean_x, cx + hw + lean_x do
      local col = (((x - cx) + (ryl - 20)) % 6 < 2) and PAL.RC1 or PAL.FG1
      px(img, x, y, col)
    end
  end
  rect(img, cx - 14 + lean_x, 40 + by, cx + 14 + lean_x, 45 + by, PAL.LB2)
  rect(img, cx + 2 + lean_x, 40 + by, cx + 8 + lean_x, 45 + by, PAL.BR1)
  -- Head, Beard, Helm
  rect(img, cx - 4 + lean_x, 14 + by, cx + 4 + lean_x, 21 + by, PAL.SK2)
  px(img, cx + lean_x, 16 + by, PAL.SW); px(img, cx + 3 + lean_x, 16 + by, PAL.SW)
  rect(img, cx - 3 + lean_x, 19 + by, cx + 5 + lean_x, 31 + by, PAL.CH1)
  rect(img, cx - 4 + lean_x, 11 + by, cx + 4 + lean_x, 14 + by, PAL.IG)
  rect(img, cx - 6 + lean_x, 9 + by, cx - 4 + lean_x, 11 + by, PAL.SW)
  rect(img, cx + 3 + lean_x, 9 + by, cx + 5 + lean_x, 11 + by, PAL.SW)
  -- Arms
  rect(img, cx - 16 + lean_x, 27 + by + arm_l_dy, cx - 11 + lean_x, 40 + by + arm_l_dy, PAL.SK2)
  rect(img, cx + 12 + lean_x, 27 + by + arm_r_dy, cx + 17 + lean_x, 40 + by + arm_r_dy, PAL.SK2)
end

-- 1. STAIR CLIMBING (6f: 0=step-on, 1=left-up, 2=idle-on-stairs, 3=right-up, 4=lean-step, 5=step-off)
local sprSt = Sprite(64, 64, ColorMode.RGB)
local stair_poses = {
  {0, -2, 0, -1, 0, 1},   -- step-on
  {-2, -4, 1, -3, -2, 2}, -- left foot step
  {-1, -1, -2, 0, 0, 1},  -- idle-on-stairs
  {-2, 0, -4, 1, 2, 2},   -- right foot step
  {-3, -3, -1, -2, 1, 2}, -- upper stride
  {0, 0, 0, 0, 0, 0},     -- step-off at top
}
for i, p in ipairs(stair_poses) do
  local fr = (i == 1) and sprSt.frames[1] or sprSt:newEmptyFrame(i)
  fr.duration = 0.11
  local im = Image(64, 64, ColorMode.RGB)
  draw_base_body(im, 32, p[1], p[2], p[3], p[4], p[5], p[6])
  sprSt:newCel(sprSt.layers[1], fr).image = im
end
sprSt:saveAs(ASE_DIR .. "/ragnaar_climb_stairs.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/ragnaar_climb_stairs_sheet.png", trim=false }
sprSt:close()

-- 2. LADDER / ROPE / RIGGING CLIMB (4f alternating hand-over-hand)
local sprLad = Sprite(64, 64, ColorMode.RGB)
local lad_poses = {
  {0, -3, 0, -10, -2, 0},
  {-1, -1, -3, -4, -9, 0},
  {0, 0, -3, -9, -3, 0},
  {-1, -3, -1, -3, -10, 0},
}
for i, p in ipairs(lad_poses) do
  local fr = (i == 1) and sprLad.frames[1] or sprLad:newEmptyFrame(i)
  fr.duration = 0.12
  local im = Image(64, 64, ColorMode.RGB)
  draw_base_body(im, 32, p[1], p[2], p[3], p[4], p[5], p[6])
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
  draw_base_body(im, 32, (i == 2 or i == 3) and 1 or 0, 0, 0, 0, -8 - i, 2)
  if i == 3 then rect(im, 46, 22, 50, 26, PAL.CY1) end -- rune touch spark
  sprInt:newCel(sprInt.layers[1], fr).image = im
end
sprInt:saveAs(ASE_DIR .. "/ragnaar_interact_door.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/ragnaar_interact_door_sheet.png", trim=false }
sprInt:close()

-- 4. COLD BREATH PUFF VFX (3f, 16x16)
local sprBr = Sprite(16, 16, ColorMode.RGB)
for i = 1, 3 do
  local fr = (i == 1) and sprBr.frames[1] or sprBr:newEmptyFrame(i)
  fr.duration = 0.14
  local im = Image(16, 16, ColorMode.RGB)
  local r = i + 1
  rect(im, 4 + i * 2, 7 - i, 4 + i * 2 + r, 7 - i + 2, PAL.SW)
  sprBr:newCel(sprBr.layers[1], fr).image = im
end
sprBr:saveAs(ASE_DIR .. "/vfx_breath_puff.aseprite")
app.command.ExportSpriteSheet{ ui=false, type=SpriteSheetType.HORIZONTAL, textureFilename=S1_DIR .. "/vfx_breath_puff_sheet.png", trim=false }
sprBr:close()

print("ASEPRITE_STEP1_ANIMATIONS_COMPLETE")
