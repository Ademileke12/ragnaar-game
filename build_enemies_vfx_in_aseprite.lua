-- RAGNAAR — Native Aseprite 1.3.18.7-dev Generator for 8 Enemies/Bosses & VFX
-- Draws every pixel directly in Aseprite Lua, saves .aseprite files, and exports PNG sheets.

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
local S1_DIR  = BASE .. "/assets/stage1/sheets"

local PAL = {
  CH1 = Color(42, 40, 44, 255),
  CH2 = Color(56, 56, 64, 255),
  SW  = Color(236, 231, 223, 255),
  IG  = Color(180, 190, 198, 255),
  SB  = Color(108, 118, 132, 255),
  SD  = Color(68, 76, 90, 255),
  SK1 = Color(238, 200, 168, 255),
  SK2 = Color(214, 168, 134, 255),
  FG1 = Color(78, 106, 76, 255),
  FG2 = Color(54, 76, 54, 255),
  RC1 = Color(138, 54, 48, 255),
  RC2 = Color(98, 36, 34, 255),
  LB1 = Color(174, 126, 86, 255),
  LB2 = Color(140, 92, 62, 255),
  LB3 = Color(92, 58, 40, 255),
  BR1 = Color(218, 168, 72, 255),
  BR2 = Color(164, 114, 44, 255),
  FO1 = Color(222, 108, 48, 255),
  FO2 = Color(180, 74, 34, 255),
  TB1 = Color(75, 108, 130, 255),
  TB2 = Color(50, 72, 92, 255),
  BL1 = Color(216, 176, 118, 255),
  BL2 = Color(178, 128, 76, 255),
  CY1 = Color(84, 210, 224, 255),
  DM1 = Color(102, 158, 102, 255),
  SHD = Color(36, 34, 42, 140),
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

local function draw_enemy_frame(etype, action, f)
  local is_boss = (etype == "frost_giant" or etype == "dragon_jarl")
  local W, H = is_boss and 128 or 64, is_boss and 128 or 64
  local img = Image(W, H, ColorMode.RGB)
  local cx = math.floor(W / 2)
  local base_y = is_boss and 116 or 58

  if action == "death" and f >= 3 then
    rect(img, cx - (is_boss and 24 or 14), base_y - 6, cx + (is_boss and 24 or 14), base_y, PAL.SHD)
    return img
  end

  local bob = (action == "idle" and (f % 4 == 1 or f % 4 == 2)) and -1 or ((action == "walk") and -(f % 2) or 0)
  local hurt = (action == "hurt")

  if etype == "wolf" then
    local strides = {0, 3, -2, 2}
    local st = (action == "walk") and strides[(f % 4) + 1] or 0
    local lunge = (action == "attack") and -5 or 0
    rect(img, cx - 14 + lunge, base_y - 1, cx + 14 + lunge, base_y, PAL.SHD)
    local cf = hurt and PAL.SW or PAL.CH2
    local ch = hurt and PAL.SW or PAL.SB
    rect(img, cx - 12 + lunge, base_y - 14 + bob, cx + 10 + lunge, base_y - 6 + bob, cf)
    rect(img, cx - 10 + lunge, base_y - 14 + bob, cx + 6 + lunge, base_y - 11 + bob, ch)
    rect(img, cx - 19 + lunge, base_y - 16 + bob, cx - 11 + lunge, base_y - 10 + bob, ch)
    px(img, cx - 15 + lunge, base_y - 15 + bob, PAL.FO1)
    rect(img, cx + 10 + lunge, base_y - 13 + bob, cx + 17 + lunge, base_y - 10 + bob, cf)
    rect(img, cx - 10 + lunge + st, base_y - 6, cx - 7 + lunge + st, base_y - 1, PAL.CH1)
    rect(img, cx + 6 + lunge - st, base_y - 6, cx + 9 + lunge - st, base_y - 1, PAL.CH1)
    return img
  end

  if is_boss then
    local c_skin  = hurt and PAL.SW or ((etype == "frost_giant") and PAL.CY1 or PAL.SK2)
    local c_armor = hurt and PAL.SW or ((etype == "frost_giant") and PAL.SD  or PAL.CH1)
    local c_sh    = hurt and PAL.SW or ((etype == "frost_giant") and PAL.SB  or PAL.CH2)
    local c_trim  = (etype == "frost_giant") and PAL.IG or PAL.BR1
    rect(img, cx - 28, base_y - 2, cx + 28, base_y + 1, PAL.SHD)
    local strides = {0, 4, 0, -4}
    local st = (action == "walk") and strides[(f % 4) + 1] or 0
    rect(img, cx - 18 + st, base_y - 16, cx - 6 + st, base_y - 1, PAL.CH1)
    rect(img, cx + 6 - st, base_y - 16, cx + 18 - st, base_y - 1, PAL.CH1)
    for y = base_y - 76 + bob, base_y - 16 + bob do
      local hw = (y < base_y - 42 + bob) and 28 or 22
      rect(img, cx - hw, y, cx + hw, y, c_armor)
      rect(img, cx - hw + 4, y, cx + 4, y, (etype == "frost_giant") and c_skin or c_sh)
    end
    rect(img, cx - 23, base_y - 30 + bob, cx + 23, base_y - 22 + bob, PAL.LB3)
    rect(img, cx - 5, base_y - 30 + bob, cx + 5, base_y - 22 + bob, c_trim)
    rect(img, cx + 26, base_y - 68 + bob, cx + 34, base_y - 34 + bob, c_skin)

    local atk_hit = (action == "attack" and f >= 1)
    local bhx, bhy
    if atk_hit then
      rect(img, cx - 40, base_y - 54 + bob, cx - 24, base_y - 44 + bob, c_skin)
      bhx, bhy = cx - 42, base_y - 48 + bob
    else
      rect(img, cx - 38, base_y - 72 + bob, cx - 24, base_y - 62 + bob, c_skin)
      bhx, bhy = cx - 40, base_y - 68 + bob
    end

    rect(img, cx - 10, base_y - 96 + bob, cx + 10, base_y - 76 + bob, c_skin)
    rect(img, cx - 8, base_y - 80 + bob, cx + 8, base_y - 62 + bob, (etype == "frost_giant") and PAL.IG or PAL.CH2)
    if etype == "dragon_jarl" then
      rect(img, cx - 14, base_y - 104 + bob, cx + 14, base_y - 92 + bob, PAL.BR1)
      rect(img, cx - 22, base_y - 114 + bob, cx - 12, base_y - 98 + bob, PAL.FO1)
      rect(img, cx + 12, base_y - 114 + bob, cx + 22, base_y - 98 + bob, PAL.FO1)
    else
      rect(img, cx - 12, base_y - 106 + bob, cx + 12, base_y - 94 + bob, PAL.SW)
    end
    px(img, cx - 4, base_y - 88 + bob, PAL.FO1)
    px(img, cx + 4, base_y - 88 + bob, PAL.FO1)

    rect(img, bhx - 4, bhy - 4, bhx + 4, bhy + 4, c_sh)
    if atk_hit then
      for stp = -6, 17 do rect(img, bhx - stp, bhy + stp, bhx - stp + 2, bhy + stp + 2, PAL.LB2) end
      rect(img, bhx - 24, bhy + 12, bhx - 10, bhy + 34, c_trim)
      rect(img, bhx - 26, bhy + 15, bhx - 20, bhy + 32, PAL.SW)
      local fxc = (etype == "frost_giant") and PAL.CY1 or PAL.FO1
      rect(img, bhx - 34, base_y - 6, bhx - 4, base_y, fxc)
      rect(img, bhx - 26, base_y - 10, bhx - 12, base_y - 2, PAL.SW)
    else
      rect(img, bhx - 2, bhy - 22, bhx + 2, bhy + 12, PAL.LB2)
      rect(img, bhx - 8, bhy - 32, bhx + 6, bhy - 14, c_trim)
      rect(img, bhx - 10, bhy - 30, bhx - 5, bhy - 16, PAL.SW)
    end
    rect(img, bhx - 3, bhy - 3, bhx + 3, bhy + 3, c_skin)
    return img
  end

  local pal_map = {
    raider_grunt = {PAL.RC1, PAL.RC2, PAL.SK2, PAL.SB,  PAL.LB2},
    shield_wall  = {PAL.TB1, PAL.TB2, PAL.SK2, PAL.IG,  PAL.SD},
    archer       = {PAL.FG1, PAL.FG2, PAL.SK2, PAL.LB1, PAL.CH2},
    berserker    = {PAL.FO2, PAL.RC2, PAL.SK1, PAL.BL1, PAL.BL2},
    draugr       = {PAL.DM1, PAL.CH1, PAL.DM1, PAL.CY1, PAL.SD},
  }
  local p = pal_map[etype]
  local t_col  = hurt and PAL.SW or p[1]
  local s_col  = hurt and PAL.SW or p[2]
  local sk_col = hurt and PAL.SW or p[3]
  local acc    = p[4]
  local hair   = hurt and PAL.SW or p[5]

  rect(img, cx - 11, base_y - 1, cx + 11, base_y, PAL.SHD)
  local strides = {0, 3, 0, -3}
  local st = (action == "walk") and strides[(f % 4) + 1] or 0
  rect(img, cx - 7 + st, base_y - 7, cx - 3 + st, base_y - 1, PAL.LB3)
  rect(img, cx + 3 - st, base_y - 7, cx + 7 - st, base_y - 1, PAL.LB3)
  for y = base_y - 32 + bob, base_y - 6 + bob do
    local hw = (y < base_y - 14 + bob) and 10 or 8
    rect(img, cx - hw, y, cx + hw, y, t_col)
    rect(img, cx + 2, y, cx + hw, y, s_col)
  end
  rect(img, cx - 8, base_y - 14 + bob, cx + 8, base_y - 11 + bob, PAL.LB3)
  rect(img, cx - 4, base_y - 14 + bob, cx - 1, base_y - 11 + bob, PAL.BR2)
  rect(img, cx + 10, base_y - 29 + bob, cx + 13, base_y - 15 + bob, sk_col)

  local atk_e = (action == "attack" and f >= 1)
  local ehx, ehy
  if etype == "shield_wall" then
    rect(img, cx - 13, base_y - 28 + bob, cx - 9, base_y - 19 + bob, sk_col)
    ehx, ehy = cx - 11, base_y - 21 + bob
  elseif etype == "archer" then
    rect(img, cx - 16, base_y - 26 + bob, cx - 9, base_y - 22 + bob, sk_col)
    ehx, ehy = cx - 16, base_y - 24 + bob
  elseif atk_e then
    rect(img, cx - 18, base_y - 25 + bob, cx - 9, base_y - 21 + bob, sk_col)
    ehx, ehy = cx - 18, base_y - 23 + bob
  else
    rect(img, cx - 15, base_y - 29 + bob, cx - 9, base_y - 25 + bob, sk_col)
    ehx, ehy = cx - 15, base_y - 27 + bob
  end

  rect(img, cx - 4, base_y - 40 + bob, cx + 4, base_y - 32 + bob, sk_col)
  rect(img, cx - 4, base_y - 34 + bob, cx + 3, base_y - 25 + bob, hair)
  if etype == "archer" then
    rect(img, cx - 5, base_y - 43 + bob, cx + 5, base_y - 38 + bob, s_col)
  elseif etype == "raider_grunt" or etype == "shield_wall" then
    rect(img, cx - 5, base_y - 43 + bob, cx + 5, base_y - 39 + bob, acc)
  end
  px(img, cx - 2, base_y - 36 + bob, (etype == "draugr") and acc or PAL.SW)
  px(img, cx + 1, base_y - 36 + bob, (etype == "draugr") and acc or PAL.SW)

  if etype == "shield_wall" then
    rect(img, cx - 15, base_y - 31 + bob, cx - 6, base_y - 12 + bob, acc)
    rect(img, cx - 13, base_y - 27 + bob, cx - 8, base_y - 16 + bob, t_col)
  elseif etype == "archer" then
    rect(img, ehx, ehy - 10, ehx + 2, ehy + 10, PAL.LB1)
    rect(img, ehx - 1, ehy - 2, ehx + 1, ehy + 1, sk_col)
    if atk_e and f == 1 then rect(img, ehx - 8, ehy - 1, ehx + 2, ehy, PAL.SW) end
  else
    if atk_e then
      rect(img, ehx - 8, ehy - 1, ehx + 4, ehy + 1, PAL.LB2)
      rect(img, ehx - 10, ehy - 5, ehx - 5, ehy + 4, acc)
      rect(img, ehx - 11, ehy - 4, ehx - 9, ehy + 3, PAL.SW)
    else
      rect(img, ehx - 1, ehy - 10, ehx + 1, ehy + 4, PAL.LB2)
      rect(img, ehx - 5, ehy - 13, ehx + 2, ehy - 7, acc)
      rect(img, ehx - 6, ehy - 12, ehx - 4, ehy - 8, PAL.SW)
    end
    rect(img, ehx - 1, ehy - 1, ehx + 1, ehy + 2, sk_col)
  end
  return img
end

local all_enemies = {"raider_grunt", "shield_wall", "archer", "berserker", "draugr", "wolf", "frost_giant", "dragon_jarl"}
for _, et in ipairs(all_enemies) do
  local is_b = (et == "frost_giant" or et == "dragon_jarl")
  local W, H = is_b and 128 or 64, is_b and 128 or 64
  local prefix = is_b and "boss_" or "enemy_"
  local spr = Sprite(W, H, ColorMode.RGB)
  local first = true
  local fidx = 1
  local acts = {{"idle", 4}, {"walk", 4}, {"attack", 3}, {"hurt", 2}, {"death", 4}}
  for _, a in ipairs(acts) do
    local act, nf = a[1], a[2]
    local sf = fidx
    for f = 0, nf - 1 do
      local fr = first and spr.frames[1] or spr:newEmptyFrame(fidx)
      first = false
      fr.duration = 0.10
      spr:newCel(spr.layers[1], fr).image = draw_enemy_frame(et, act, f)
      fidx = fidx + 1
    end
    local tag = spr:newTag(sf, fidx - 1)
    tag.name = act
    app.command.ExportSpriteSheet{
      ui = false,
      type = SpriteSheetType.HORIZONTAL,
      tag = act,
      textureFilename = S1_DIR .. "/" .. prefix .. et .. "_" .. act .. "_sheet.png",
      trim = false,
    }
  end
  spr:saveAs(ASE_DIR .. "/" .. prefix .. et .. ".aseprite")
  spr:close()
end

print("ASEPRITE_ENEMIES_NATIVE_COMPLETE")
