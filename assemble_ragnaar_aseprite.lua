-- RAGNAAR — Aseprite 1.3.18.7-dev Master Assembly & Export Script
-- Imports every frame sequence into native .aseprite projects with named Tags & Layers,
-- saves the .aseprite source files in /home/ademileke/ubjar/ragnaar_game/aseprite/,
-- and exports the final spritesheets via Aseprite's own ExportSpriteSheet command!

local BASE = "/home/ademileke/ubjar/ragnaar_game"
local ASE_DIR = BASE .. "/aseprite"
app.fs.makeDirectory(ASE_DIR)

local function build_aseprite_from_sheets(out_ase, w, h, sheet_specs)
  -- Create master sprite sized w x h
  local spr = Sprite(w, h, ColorMode.RGB)
  local first = true
  local frame_idx = 1

  for _, spec in ipairs(sheet_specs) do
    local tag_name = spec[1]
    local png_path = spec[2]
    local num_frames = spec[3]
    local sheet_img = Image{ fromFile = png_path }
    if sheet_img then
      local start_frame = frame_idx
      for f = 0, num_frames - 1 do
        local fr
        if first then
          fr = spr.frames[1]
          first = false
        else
          fr = spr:newEmptyFrame(frame_idx)
        end
        fr.duration = spec[4] or 0.1
        local cel = spr:newCel(spr.layers[1], fr)
        local sub = Image(w, h, ColorMode.RGB)
        sub:drawImage(sheet_img, Point(-f * w, 0))
        cel.image = sub
        frame_idx = frame_idx + 1
      end
      local end_frame = frame_idx - 1
      local tag = spr:newTag(start_frame, end_frame)
      tag.name = tag_name
      -- Re-export clean spritesheet directly from Aseprite!
      app.command.ExportSpriteSheet{
        ui = false,
        type = SpriteSheetType.HORIZONTAL,
        tag = tag_name,
        textureFilename = png_path,
        trim = false,
      }
    end
  end

  spr:saveAs(out_ase)
  spr:close()
end

-- 1. RAGNAAR PLAYER (.aseprite with 10 animation tags)
local S1 = BASE .. "/assets/stage1/sheets"
build_aseprite_from_sheets(ASE_DIR .. "/ragnaar.aseprite", 64, 64, {
  {"idle",               S1 .. "/ragnaar_idle_sheet.png",               6, 0.125},
  {"walk",               S1 .. "/ragnaar_walk_sheet.png",               8, 0.10},
  {"run",                S1 .. "/ragnaar_run_sheet.png",                8, 0.083},
  {"jump_fall_land",     S1 .. "/ragnaar_jump_fall_land_sheet.png",     6, 0.10},
  {"light_combo",        S1 .. "/ragnaar_light_combo_sheet.png",        9, 0.083},
  {"heavy_slam",         S1 .. "/ragnaar_heavy_slam_sheet.png",         4, 0.10},
  {"block_bash",         S1 .. "/ragnaar_block_bash_sheet.png",         4, 0.10},
  {"pickaxe_throw",      S1 .. "/ragnaar_pickaxe_throw_sheet.png",      4, 0.10},
  {"hurt_death_victory", S1 .. "/ragnaar_hurt_death_victory_sheet.png", 6, 0.125},
  {"dodge_roll",         S1 .. "/ragnaar_dodge_roll_sheet.png",         6, 0.083},
})

-- 2. ALL 6 STANDARD ENEMIES (64x64) + 2 BOSSES (128x128)
local std_enemies = {"raider_grunt", "shield_wall", "archer", "berserker", "draugr", "wolf"}
for _, et in ipairs(std_enemies) do
  build_aseprite_from_sheets(ASE_DIR .. "/enemy_" .. et .. ".aseprite", 64, 64, {
    {"idle",   S1 .. "/enemy_" .. et .. "_idle_sheet.png",   4, 0.10},
    {"walk",   S1 .. "/enemy_" .. et .. "_walk_sheet.png",   4, 0.10},
    {"attack", S1 .. "/enemy_" .. et .. "_attack_sheet.png", 3, 0.10},
    {"hurt",   S1 .. "/enemy_" .. et .. "_hurt_sheet.png",   2, 0.10},
    {"death",  S1 .. "/enemy_" .. et .. "_death_sheet.png",  4, 0.10},
  })
end

local bosses = {"frost_giant", "dragon_jarl"}
for _, bt in ipairs(bosses) do
  build_aseprite_from_sheets(ASE_DIR .. "/boss_" .. bt .. ".aseprite", 128, 128, {
    {"idle",   S1 .. "/boss_" .. bt .. "_idle_sheet.png",   4, 0.10},
    {"walk",   S1 .. "/boss_" .. bt .. "_walk_sheet.png",   4, 0.10},
    {"attack", S1 .. "/boss_" .. bt .. "_attack_sheet.png", 3, 0.12},
    {"hurt",   S1 .. "/boss_" .. bt .. "_hurt_sheet.png",   2, 0.10},
    {"death",  S1 .. "/boss_" .. bt .. "_death_sheet.png",  4, 0.10},
  })
end

-- 3. VFX & PROJECTILES
build_aseprite_from_sheets(ASE_DIR .. "/ragnaar_vfx_64.aseprite", 64, 64, {
  {"lightning_slam", S1 .. "/vfx_lightning_slam_sheet.png", 4, 0.083},
})
build_aseprite_from_sheets(ASE_DIR .. "/ragnaar_vfx_48.aseprite", 48, 48, {
  {"slash_arcs",  S1 .. "/vfx_slash_arcs_sheet.png",  3, 0.083},
  {"death_poofs", S1 .. "/vfx_death_poofs_sheet.png", 4, 0.10},
})
build_aseprite_from_sheets(ASE_DIR .. "/ragnaar_vfx_32.aseprite", 32, 32, {
  {"hit_sparks", S1 .. "/vfx_hit_sparks_sheet.png", 4, 0.083},
  {"dust_puffs", S1 .. "/vfx_dust_puffs_sheet.png", 4, 0.10},
})

-- 4. STAGE 2 EQUIPMENT LAYERS (.aseprite)
local S2 = BASE .. "/assets/stage2/layers"
build_aseprite_from_sheets(ASE_DIR .. "/ragnaar_weapons.aseprite", 64, 64, {
  {"wooden_club_idle",   S2 .. "/weapons/weapon_wooden_club_idle_sheet.png",   6, 0.125},
  {"iron_axe_idle",      S2 .. "/weapons/weapon_iron_axe_idle_sheet.png",      6, 0.125},
  {"bearded_axe_idle",   S2 .. "/weapons/weapon_bearded_axe_idle_sheet.png",   6, 0.125},
  {"short_sword_idle",   S2 .. "/weapons/weapon_short_sword_idle_sheet.png",   6, 0.125},
  {"longsword_idle",     S2 .. "/weapons/weapon_longsword_idle_sheet.png",     6, 0.125},
  {"war_hammer_idle",    S2 .. "/weapons/weapon_war_hammer_idle_sheet.png",    6, 0.125},
  {"spear_idle",         S2 .. "/weapons/weapon_spear_idle_sheet.png",         6, 0.125},
  {"pickaxe_runic_idle", S2 .. "/weapons/weapon_pickaxe_runic_idle_sheet.png", 6, 0.125},
})

build_aseprite_from_sheets(ASE_DIR .. "/ragnaar_armor_and_shields.aseprite", 64, 64, {
  {"rags",                S2 .. "/clothing/clothing_rags_idle_sheet.png",                6, 0.125},
  {"leather_tunic",       S2 .. "/clothing/clothing_leather_tunic_idle_sheet.png",       6, 0.125},
  {"wool_fur_cloak",      S2 .. "/clothing/clothing_wool_fur_cloak_idle_sheet.png",      6, 0.125},
  {"chainmail",           S2 .. "/clothing/clothing_chainmail_idle_sheet.png",           6, 0.125},
  {"scale_shirt",         S2 .. "/clothing/clothing_scale_shirt_idle_sheet.png",         6, 0.125},
  {"berserker_bear_pelt", S2 .. "/clothing/clothing_berserker_bear_pelt_idle_sheet.png", 6, 0.125},
  {"horned_helm",         S2 .. "/helmets/helmet_horned_idle_sheet.png",                 6, 0.125},
  {"nasal_helm",          S2 .. "/helmets/helmet_nasal_helm_idle_sheet.png",             6, 0.125},
  {"full_viking_helm",    S2 .. "/helmets/helmet_full_viking_helm_idle_sheet.png",       6, 0.125},
  {"runic_shield",        S2 .. "/shields/shield_runic_idle_sheet.png",                  6, 0.125},
})

print("ASEPRITE_EXPORT_COMPLETE")
