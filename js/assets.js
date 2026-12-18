// RAGNAAR Stage 3 — Modular Asset & Spritesheet Loader
// Loads Stage 1 spritesheets + Stage 2 equipment overlays cleanly with nearest-neighbor pixel rendering.

export const FRAME_W = 64;
export const FRAME_H = 64;

const SHEET_FILES = {
  // Player
  ragnaar_idle: "assets/stage1/sheets/ragnaar_idle_sheet.png",
  ragnaar_walk: "assets/stage1/sheets/ragnaar_walk_sheet.png",
  ragnaar_run: "assets/stage1/sheets/ragnaar_run_sheet.png",
  ragnaar_jump: "assets/stage1/sheets/ragnaar_jump_fall_land_sheet.png",
  ragnaar_light_combo: "assets/stage1/sheets/ragnaar_light_combo_sheet.png",
  ragnaar_heavy_slam: "assets/stage1/sheets/ragnaar_heavy_slam_sheet.png",
  ragnaar_block_bash: "assets/stage1/sheets/ragnaar_block_bash_sheet.png",
  ragnaar_pickaxe_throw: "assets/stage1/sheets/ragnaar_pickaxe_throw_sheet.png",
  ragnaar_pickaxe_proj: "assets/stage1/sheets/ragnaar_pickaxe_projectile_sheet.png",
  ragnaar_hurt_death: "assets/stage1/sheets/ragnaar_hurt_death_victory_sheet.png",
  ragnaar_dodge: "assets/stage1/sheets/ragnaar_dodge_roll_sheet.png",
  ragnaar_whirlwind: "assets/stage1/sheets/ragnaar_whirlwind_sheet.png",
  ragnaar_climb_stairs: "assets/stage1/sheets/ragnaar_climb_stairs_sheet.png",
  ragnaar_climb_ladder: "assets/stage1/sheets/ragnaar_climb_ladder_sheet.png",
  ragnaar_interact: "assets/stage1/sheets/ragnaar_interact_door_sheet.png",
  // VFX & Projectiles
  vfx_sparks: "assets/stage1/sheets/vfx_hit_sparks_sheet.png",
  vfx_dust: "assets/stage1/sheets/vfx_dust_puffs_sheet.png",
  vfx_slash: "assets/stage1/sheets/vfx_slash_arcs_sheet.png",
  vfx_poof: "assets/stage1/sheets/vfx_death_poofs_sheet.png",
  vfx_lightning_slam: "assets/stage1/sheets/vfx_lightning_slam_sheet.png",
  vfx_tremor: "assets/stage1/sheets/vfx_tremor_wave_sheet.png",
  vfx_breath: "assets/stage1/sheets/vfx_breath_puff_sheet.png",
  proj_arrow: "assets/stage1/sheets/projectile_arrow_sheet.png",
};

const ENEMY_TYPES = [
  "raider_grunt", "shield_wall", "archer", "berserker",
  "draugr", "wolf", "frost_giant", "dragon_jarl",
];

for (const et of ENEMY_TYPES) {
  const prefix = (et === "frost_giant" || et === "dragon_jarl") ? "boss" : "enemy";
  for (const act of ["idle", "walk", "attack", "hurt", "death"]) {
    SHEET_FILES[`${et}_${act}`] = `assets/stage1/sheets/${prefix}_${et}_${act}_sheet.png`;
  }
}

export function loadAllAssets() {
  const images = {};
  const entries = Object.entries(SHEET_FILES);
  return Promise.all(
    entries.map(([key, src]) => new Promise((resolve) => {
      const img = new Image();
      img.onload = () => { images[key] = img; resolve(); };
      img.onerror = () => { images[key] = null; resolve(); };
      img.src = src;
    }))
  ).then(() => images);
}

export function drawSpriteFrame(ctx, img, frameIndex, x, y, fw = 64, fh = 64, flipX = false, anchorX = 32, anchorY = 58) {
  if (!img) return;
  const maxFrames = Math.max(1, Math.floor(img.width / fw));
  const fi = Math.max(0, Math.min(maxFrames - 1, frameIndex | 0));
  ctx.save();
  ctx.translate(Math.round(x), Math.round(y));
  if (flipX) ctx.scale(-1, 1);
  ctx.drawImage(img, fi * fw, 0, fw, fh, -anchorX, -anchorY, fw, fh);
  ctx.restore();
}
