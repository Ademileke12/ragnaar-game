-- RAGNAAR — Native Aseprite 1.3.18.7-dev High-Craft Character & Combat Generator
-- Redesigned to match the reference Highland Chieftain silhouette:
--   * Rounded pear/barrel-chested torso (no boxy edges), diagonal green/russet tartan
--   * Thick curved muscular arms with bicep highlight & silver wrist bracers
--   * Rounded textured charcoal beard, rosy cheeks, tiny mouth highlight, tilted horned crown
--   * Wide brown belt with tall rectangular brass buckle, staggered stubby boots, long shadow
--   * X-Type double-bladed Viking battle axe + top-quality tapered slash & lightning VFX

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S1_DIR  = BASE .. "/assets/stage1/sheets"
app.fs.makeDirectory(ASE_DIR)
app.fs.makeDirectory(S1_DIR)

local PAL = {
  CH1 = Color(44, 42, 46, 255),    -- dark charcoal hair/beard base
  CH2 = Color(64, 66, 74, 255),    -- mid charcoal beard
  CH3 = Color(92, 96, 106, 255),   -- beard/hair speckle highlight
  SW  = Color(242, 236, 228, 255), -- snow white highlight
  IG  = Color(184, 192, 200, 255), -- silver helm/bracer/blade
  SB  = Color(118, 128, 140, 255), -- steel blue-grey shade
  SD  = Color(74, 82, 94, 255),    -- deep steel
  SK1 = Color(240, 204, 174, 255), -- bright skin highlight
  SK2 = Color(216, 168, 134, 255), -- mid warm skin
  SK3 = Color(176, 124, 96, 255),  -- skin shadow / rosy cheek
  FG1 = Color(66, 112, 82, 255),   -- highland tartan green
  FG2 = Color(44, 78, 56, 255),    -- deep tartan green
  RC1 = Color(132, 56, 48, 255),   -- russet tartan red
  RC2 = Color(92, 38, 34, 255),    -- deep russet
  LB1 = Color(168, 118, 82, 255),  -- warm leather
  LB2 = Color(118, 76, 52, 255),   -- belt/sleeve brown
  LB3 = Color(78, 48, 34, 255),    -- dark boot/belt brown
  BR1 = Color(218, 174, 82, 255),  -- brass buckle / gold
  BR2 = Color(156, 114, 46, 255),  -- dark brass
  FO1 = Color(232, 118, 52, 255),  -- ember orange
  CY1 = Color(96, 224, 240, 255),  -- lightning cyan
  CY2 = Color(48, 148, 188, 255),  -- deep electric blue
  SHD = Color(42, 40, 48, 135),    -- cast ground shadow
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
      if ((x - cx)^2) / (rx^2) + ((y - cy)^2) / (ry^2) <= 1.0 then
        px(img, x, y, col)
      end
    end
  end
end

local function draw_ragnaar_frame(opts)
  local img = Image(64, 64, ColorMode.RGB)
  local cx = 32 + (opts.dx or 0)
  local dy = opts.dy or 0
  local bob = opts.bob or 0
  local by = dy + bob
  local bsw = opts.beard_sway or 0

  if opts.roll_phase ~= nil then
    local ry = 48
    rect(img, cx - 14, 57, cx + 10, 58, PAL.SHD)
    ellipse(img, cx, ry, 11, 11, PAL.FG1)
    for y = ry - 11, ry + 11 do
      for x = cx - 11, cx + 11 do
        if ((x - cx)^2 + (y - ry)^2) <= 110 and ((x + y + opts.roll_phase * 3) % 6) < 2 then
          px(img, x, y, PAL.RC1)
        end
      end
    end
    rect(img, cx - 10, ry - 2, cx + 10, ry + 2, PAL.LB2)
    rect(img, cx - 2, ry - 2, cx + 2, ry + 2, PAL.BR1)
    local hx = (opts.roll_phase % 2 == 0) and (cx - 4) or (cx + 1)
    rect(img, hx, ry - 12, hx + 4, ry - 8, PAL.IG)
    return img
  end

  if opts.dead then
    rect(img, cx - 18, 56, cx + 18, 58, PAL.SHD)
    ellipse(img, cx - 2, 51, 15, 5, PAL.FG2)
    rect(img, cx - 2, 46, cx + 2, 56, PAL.LB2)
    rect(img, cx - 1, 49, cx + 1, 52, PAL.BR1)
    ellipse(img, cx - 16, 50, 4, 4, PAL.CH1)
    rect(img, cx - 21, 48, cx - 17, 53, PAL.IG)
    return img
  end

  -- Long left-leaning cast ground shadow matching reference!
  rect(img, cx - 22, 57, cx + 7, 58, PAL.SHD)
  rect(img, cx - 14, 56, cx + 5, 57, PAL.SHD)

  -- Staggered stubby boots (front left foot lower at y=58, back right foot at y=56!)
  local lx, rx, ly, ry = cx - 6, cx + 4, 53 + dy, 51 + dy
  if opts.leg == "walk" or opts.leg == "run" then
    local strides = {0, 3, 5, 3, 0, -3, -5, -3}
    local ph = (opts.phase or 0) % 8
    local st = strides[ph + 1]
    local ll = (ph >= 1 and ph <= 3) and -2 or 0
    local lr = (ph >= 5 and ph <= 7) and -2 or 0
    lx, rx = cx - 6 + st, cx + 3 - st
    ly, ry = 53 + dy + ll, 52 + dy + lr
  elseif opts.leg == "lunge" then
    lx, rx = cx - 10, cx + 7
  elseif opts.leg == "jump" then
    ly, ry = 49 + dy, 48 + dy
  end
  -- Back leg (slightly higher)
  rect(img, rx, ry, rx + 2, ry + 4, PAL.LB3)
  rect(img, rx, ry + 3, rx + 3, ry + 4, PAL.LB2)
  -- Front leg (grounded at y=58)
  rect(img, lx, ly, lx + 2, ly + 5, PAL.LB3)
  rect(img, lx, ly + 4, lx + 3, ly + 5, PAL.LB2)

  -- 1. Rounded Pear-Shaped Barrel-Chested Tartan Torso + Kilt Hem (matching reference!)
  -- Curve smoothly from narrow top shoulders (y=19) to wide belly (y=36..49)
  for y = 19 + by, 51 + by do
    local ryl = y - by
    local hw
    if ryl < 23 then
      hw = 7 + (ryl - 19) * 2
    elseif ryl < 32 then
      hw = 13 + math.floor((ryl - 23) / 3)
    elseif ryl < 46 then
      hw = 15
    else
      hw = 14
    end
    for x = cx - hw, cx + hw do
      local d1 = ((x - cx) + (ryl - 19)) % 7
      local d2 = ((x - cx) - (ryl - 19)) % 7
      local col
      if opts.hurt then
        col = ((x + y) % 2 == 0) and PAL.SW or PAL.FO1
      elseif x > cx + hw - 3 or ryl > 49 then
        col = PAL.FG2
      elseif d1 < 3 then
        col = (d2 < 2) and PAL.RC2 or PAL.RC1
      elseif d2 < 2 then
        col = PAL.RC2
      else
        col = PAL.FG1
      end
      px(img, x, y, col)
    end
  end

  -- 2. Thick Brown Belt & Tall Rectangular Brass Buckle (right-of-center like reference!)
  rect(img, cx - 15, 39 + by, cx + 15, 45 + by, PAL.LB2)
  rect(img, cx - 15, 44 + by, cx + 15, 45 + by, PAL.LB3)
  rect(img, cx + 2, 39 + by, cx + 9, 45 + by, PAL.BR1) -- tall brass buckle
  rect(img, cx + 4, 40 + by, cx + 7, 44 + by, PAL.LB3) -- buckle center cutout
  rect(img, cx + 5, 41 + by, cx + 6, 42 + by, PAL.BR1) -- buckle pin

  -- 3. Left Arm (Viewer's Left: Massive curved muscular arm with bicep highlight & bracer!)
  local al = opts.arm_l or "idle"
  if al == "idle" then
    -- Brown leather sleeve cap
    ellipse(img, cx - 14, 27 + by, 4, 4, PAL.LB3)
    -- Curved muscular skin forearm hanging naturally
    for y = 29 + by, 42 + by do
      local off = math.floor((y - (29 + by)) * 0.25)
      rect(img, cx - 17 + off, y, cx - 11 + off, y, PAL.SK2)
    end
    -- Bright bicep highlight patch + silver wrist bracer + fist
    ellipse(img, cx - 14, 34 + by, 2, 3, PAL.SK1)
    rect(img, cx - 14, 40 + by, cx - 10, 43 + by, PAL.IG)
    rect(img, cx - 13, 42 + by, cx - 10, 43 + by, PAL.SB)
    rect(img, cx - 13, 43 + by, cx - 10, 45 + by, PAL.SK2)
  elseif al == "block" then
    rect(img, cx - 15, 29 + by, cx - 8, 37 + by, PAL.SK1)
  elseif al == "bash" then
    rect(img, cx - 10, 29 + by, cx + 3, 36 + by, PAL.SK1)
  end

  if opts.shield then
    local sx = cx + ((al == "bash") and 14 or 6)
    local sy = 33 + by
    for ry_s = -8, 8 do
      for rx_s = -4, 4 do
        if (rx_s * rx_s) / 16.0 + (ry_s * ry_s) / 64.0 <= 1.0 then
          local col = (math.abs(rx_s) >= 3 or math.abs(ry_s) >= 7) and PAL.IG or ((math.abs(rx_s) <= 1 and math.abs(ry_s) <= 2) and PAL.BR1 or PAL.LB2)
          px(img, sx + rx_s, sy + ry_s, col)
        end
      end
    end
  end

  -- 4. Head, Rosy Cheeks, Textured Charcoal Beard & Tilted Horned Crown
  -- Dark flowing hair behind head
  ellipse(img, cx, 19 + by, 6, 6, PAL.CH1)
  -- Warm face + rosy cheek tint + bright 2px eyes
  rect(img, cx - 2, 14 + by, cx + 5, 20 + by, PAL.SK2)
  rect(img, cx + 1, 15 + by, cx + 4, 17 + by, PAL.SK1)
  px(img, cx + 3, 18 + by, PAL.SK3) -- rosy cheek
  px(img, cx, 16 + by, PAL.SW)
  px(img, cx + 3, 16 + by, PAL.SW)

  -- Rounded thick textured charcoal beard (like reference!)
  ellipse(img, cx + 1 + bsw, 25 + by, 5, 7, PAL.CH1)
  px(img, cx + 1 + bsw, 19 + by, PAL.SW) -- tiny white mouth/tooth glint
  -- Beard grey texture speckles
  px(img, cx - 1 + bsw, 23 + by, PAL.CH2)
  px(img, cx + 3 + bsw, 25 + by, PAL.CH3)
  px(img, cx + bsw, 28 + by, PAL.CH2)
  px(img, cx + 2 + bsw, 30 + by, PAL.CH3)

  -- Tilted Silver Horned Crown (matching reference!)
  rect(img, cx - 4, 11 + by, cx + 3, 14 + by, PAL.IG)
  rect(img, cx - 3, 12 + by, cx + 2, 13 + by, PAL.SB)
  -- Left & right horns
  rect(img, cx - 6, 9 + by, cx - 4, 11 + by, PAL.SW)
  px(img, cx - 7, 8 + by, PAL.IG)
  rect(img, cx + 2, 8 + by, cx + 4, 11 + by, PAL.SW)
  px(img, cx + 3, 7 + by, PAL.SW)

  -- 5. Right Arm (Viewer's Right) + Hand-Gripped X-Type Double-Bladed Axe
  local ap = opts.arm_r or "idle"
  local hx, hy = cx + 15, 36 + by
  if ap == "idle" then
    -- Muscular arm angled slightly out/down with silver bracer
    ellipse(img, cx + 13, 25 + by, 4, 3, PAL.LB3)
    rect(img, cx + 13, 27 + by, cx + 17, 34 + by, PAL.SK2)
    rect(img, cx + 14, 28 + by, cx + 16, 32 + by, PAL.SK1)
    rect(img, cx + 13, 33 + by, cx + 17, 36 + by, PAL.IG)
    hx, hy = cx + 15, 37 + by
  elseif ap == "windup" then
    rect(img, cx + 12, 20 + by, cx + 17, 27 + by, PAL.SK2)
    rect(img, cx + 13, 14 + by, cx + 17, 20 + by, PAL.IG)
    hx, hy = cx + 15, 13 + by
  elseif ap == "swing" then
    rect(img, cx + 12, 25 + by, cx + 18, 30 + by, PAL.SK2)
    rect(img, cx + 17, 26 + by, cx + 22, 30 + by, PAL.IG)
    hx, hy = cx + 23, 28 + by
  elseif ap == "uppercut" then
    rect(img, cx + 12, 23 + by, cx + 18, 29 + by, PAL.SK2)
    rect(img, cx + 17, 19 + by, cx + 22, 24 + by, PAL.IG)
    hx, hy = cx + 22, 18 + by
  elseif ap == "slam" then
    rect(img, cx + 12, 27 + by, cx + 18, 34 + by, PAL.SK2)
    rect(img, cx + 17, 32 + by, cx + 22, 38 + by, PAL.IG)
    hx, hy = cx + 23, 39 + by
  elseif ap == "victory" then
    rect(img, cx + 12, 17 + by, cx + 17, 26 + by, PAL.SK1)
    rect(img, cx + 13, 13 + by, cx + 17, 18 + by, PAL.IG)
    hx, hy = cx + 15, 11 + by
  end

  rect(img, hx - 2, hy - 2, hx + 2, hy + 2, PAL.SK3) -- palm
  local wp = opts.weapon
  if wp == "windup" or wp == "victory" then
    rect(img, hx - 1, hy - 9, hx + 1, hy + 5, PAL.LB2)
    px(img, hx, hy + 6, PAL.BR1)
    rect(img, hx - 6, hy - 13, hx - 1, hy - 6, PAL.IG)
    rect(img, hx + 1, hy - 13, hx + 6, hy - 6, PAL.IG)
    rect(img, hx - 6, hy - 12, hx - 5, hy - 7, PAL.SW)
    rect(img, hx + 5, hy - 12, hx + 6, hy - 7, PAL.SW)
  elseif wp == "swing" then
    rect(img, hx - 4, hy - 1, hx + 11, hy + 1, PAL.LB2)
    rect(img, hx + 7, hy - 7, hx + 13, hy - 1, PAL.IG)
    rect(img, hx + 7, hy + 1, hx + 13, hy + 7, PAL.IG)
    rect(img, hx + 12, hy - 6, hx + 13, hy - 2, PAL.SW)
    rect(img, hx + 12, hy + 2, hx + 13, hy + 6, PAL.SW)
  elseif wp == "uppercut" then
    for s = -3, 9 do
      px(img, hx + s, hy - s, PAL.LB2); px(img, hx + s, hy - s + 1, PAL.LB3)
    end
    rect(img, hx + 5, hy - 14, hx + 11, hy - 8, PAL.IG)
    rect(img, hx + 9, hy - 10, hx + 14, hy - 4, PAL.IG)
    rect(img, hx + 13, hy - 9, hx + 14, hy - 5, PAL.SW)
  elseif wp == "slam" then
    for s = -3, 9 do
      px(img, hx + s, hy + s, PAL.LB2); px(img, hx + s, hy + s + 1, PAL.LB3)
    end
    rect(img, hx + 5, hy + 4, hx + 11, hy + 11, PAL.IG)
    rect(img, hx + 9, hy + 8, hx + 14, hy + 14, PAL.IG)
    rect(img, hx + 10, hy + 13, hx + 14, hy + 14, PAL.SW)
  end
  -- Clenched fingers wrapping OVER handle
  rect(img, hx - 1, hy - 2, hx + 2, hy + 2, PAL.SK1)
  px(img, hx - 2, hy - 1, PAL.SK2)

  -- 6. High-Craft Tapered Combat VFX (Multi-tone arcs, branching lightning & crater shockwaves!)
  local fx = opts.fx
  if fx == "charge" then
    for _, pt in ipairs({{hx - 5, hy - 15}, {hx + 7, hy - 13}, {hx, hy - 18}, {hx - 7, hy - 6}}) do
      rect(img, pt[1], pt[2], pt[1] + 1, pt[2] + 1, PAL.CY1)
      px(img, pt[1], pt[2], PAL.SW)
    end
  elseif fx == "slash" then
    -- Thick tapered white+cyan slash arc!
    for d = -48, 42, 4 do
      local r = math.rad(d)
      local rad = 16
      local ax = cx + 16 + math.cos(r) * rad
      local ay = 29 + by + math.sin(r) * 14
      local th = (math.abs(d) < 20) and 2 or 1
      rect(img, ax - th, ay, ax, ay + th, PAL.IG)
      rect(img, ax, ay, ax + th, ay + 1, PAL.SW)
    end
  elseif fx == "cleave" then
    -- Wide electric cyan+white rising uppercut arc with trailing speed lines
    for d = -68, 48, 3 do
      local r = math.rad(d)
      local ax = cx + 14 + math.cos(r) * 18
      local ay = 26 + by + math.sin(r) * 19
      local th = (math.abs(d) < 28) and 2 or 1
      rect(img, ax - 1, ay, ax + th, ay + th, PAL.CY2)
      rect(img, ax, ay, ax + 1, ay + 1, PAL.CY1)
      if math.abs(d) < 24 then px(img, ax + 1, ay, PAL.SW) end
    end
  elseif fx == "lightning_slam" then
    -- Branching jagged sky-to-ground lightning bolt + crater shockwave!
    local ix = math.min(59, hx + 11)
    local pts = {{ix - 4, 1}, {ix + 3, 12}, {ix - 3, 24}, {ix + 4, 36}, {ix - 1, 46}, {ix, 56}}
    for i = 1, #pts - 1 do
      local x0, y0 = pts[i][1], pts[i][2]
      local x1, y1 = pts[i+1][1], pts[i+1][2]
      local steps = math.max(1, math.abs(y1 - y0))
      for s = 0, steps do
        local bx = math.floor(x0 + (x1 - x0) * s / steps)
        local byp = math.floor(y0 + (y1 - y0) * s / steps)
        rect(img, bx - 2, byp, bx + 2, byp, PAL.CY2)
        rect(img, bx - 1, byp, bx + 1, byp, PAL.CY1)
        px(img, bx, byp, PAL.SW)
      end
    end
    -- Branching side-forks
    for s = 0, 7 do
      px(img, ix + 3 + s, 12 + s, PAL.CY1)
      px(img, ix - 3 - s, 24 + s, PAL.CY1)
    end
    -- Crater shockwave ring + flying sparks
    rect(img, ix - 12, 53, ix + 7, 57, PAL.FO1)
    rect(img, ix - 9, 54, ix + 5, 57, PAL.BR1)
    rect(img, ix - 5, 55, ix + 2, 57, PAL.SW)
    px(img, ix - 12, 49, PAL.FO1); px(img, ix + 6, 48, PAL.BR1); px(img, ix - 6, 46, PAL.SW)
  elseif fx == "bash_wave" then
    rect(img, cx + 19, 24 + by, cx + 21, 42 + by, PAL.CY2)
    rect(img, cx + 21, 26 + by, cx + 23, 40 + by, PAL.CY1)
    rect(img, cx + 23, 28 + by, cx + 25, 38 + by, PAL.SW)
  end

  return img
end

local tags = {
  {"ragnaar_idle_sheet", 0.125, {
    {bob=0}, {bob=0}, {bob=1}, {bob=1, beard_sway=1}, {bob=0, beard_sway=1}, {bob=0}
  }},
  {"ragnaar_walk_sheet", 0.10, (function()
    local t = {}
    for f = 0, 7 do t[#t+1] = {leg="walk", phase=f, bob=(f % 4 == 1) and -1 or 0} end
    return t
  end)()},
  {"ragnaar_run_sheet", 0.083, (function()
    local t = {}
    for f = 0, 7 do t[#t+1] = {leg="run", phase=f, bob=(f % 4 == 1) and -2 or 0, beard_sway=1} end
    return t
  end)()},
  {"ragnaar_jump_fall_land_sheet", 0.10, {
    {dy=-6, leg="jump"}, {dy=-12, leg="jump"}, {dy=-8, leg="jump"},
    {dy=-2, leg="jump"}, {dy=0, bob=2, leg="lunge"}, {dy=0}
  }},
  {"ragnaar_light_combo_sheet", 0.083, {
    {arm_r="windup", weapon="windup"},
    {leg="lunge", arm_r="swing", weapon="swing", fx="slash"},
    {arm_r="swing", weapon="swing"},
    {arm_r="slam", weapon="slam", bob=1},
    {leg="lunge", arm_r="uppercut", weapon="uppercut", bob=-1, fx="cleave"},
    {arm_r="uppercut", weapon="uppercut"},
    {arm_r="windup", weapon="windup", dy=-3, fx="charge"},
    {leg="lunge", arm_r="slam", weapon="slam", bob=2, fx="lightning_slam"},
    {arm_r="idle"},
  }},
  {"ragnaar_heavy_slam_sheet", 0.10, {
    {arm_r="windup", weapon="windup", fx="charge"},
    {arm_r="windup", weapon="windup", bob=-2, fx="charge"},
    {leg="lunge", arm_r="swing", weapon="swing", fx="cleave"},
    {leg="lunge", arm_r="slam", weapon="slam", bob=2, fx="lightning_slam"},
  }},
  {"ragnaar_block_bash_sheet", 0.10, {
    {arm_l="block", shield=true},
    {arm_l="block", shield=true, bob=1},
    {leg="lunge", arm_l="bash", shield=true, fx="bash_wave"},
    {arm_l="block", shield=true},
  }},
  {"ragnaar_pickaxe_throw_sheet", 0.10, {
    {arm_r="windup", weapon="windup"},
    {leg="lunge", arm_r="swing"},
    {arm_r="idle"},
    {leg="lunge", bob=2},
  }},
  {"ragnaar_hurt_death_victory_sheet", 0.125, {
    {hurt=true, dx=-2}, {hurt=true, dx=-4}, {dead=true}, {dead=true},
    {arm_r="victory", weapon="victory"}, {arm_r="victory", weapon="victory", bob=-1},
  }},
  {"ragnaar_dodge_roll_sheet", 0.083, {
    {roll_phase=0}, {roll_phase=1}, {roll_phase=2}, {roll_phase=3}, {roll_phase=4}, {roll_phase=5}
  }},
}

local spr = Sprite(64, 64, ColorMode.RGB)
local first = true
local fidx = 1

for _, entry in ipairs(tags) do
  local name, dur, frames = entry[1], entry[2], entry[3]
  local sf = fidx
  for _, opts in ipairs(frames) do
    local fr = first and spr.frames[1] or spr:newEmptyFrame(fidx)
    first = false
    fr.duration = dur
    spr:newCel(spr.layers[1], fr).image = draw_ragnaar_frame(opts)
    fidx = fidx + 1
  end
  local tag = spr:newTag(sf, fidx - 1)
  tag.name = name
  app.command.ExportSpriteSheet{
    ui = false, type = SpriteSheetType.HORIZONTAL, tag = name,
    textureFilename = S1_DIR .. "/" .. name .. ".png", trim = false,
  }
end

spr:saveAs(ASE_DIR .. "/ragnaar.aseprite")
spr:close()
print("ASEPRITE_RAGNAAR_REDESIGN_COMPLETE")
