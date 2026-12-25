// RAGNAAR Stage 3 — Player Controller (Movement, Jump, 3-Hit Combo, Heavy Slam, Block/Bash, Dodge, Pickaxe Arc & Recall)
import { drawSpriteFrame } from "./assets.js";

export const GROUND_Y = 212;
export const WORLD_W = 3200;

export class Player {
  constructor(x = 120, y = GROUND_Y) {
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.facing = 1; // 1 = right, -1 = left
    this.grounded = true;
    this.onLadder = false;
    this.onStairs = false;
    this.onBoat = false;
    this.climbSurface = "ladder"; // ladder | rope | rigging | stairs
    this.climbPhase = 0;
    this.coyoteTimer = 0;
    this.jumpBuffer = 0;
    this.afterimages = [];
    this.breathTimer = 1.6;
    this.stepDustTimer = 0;
    this.checkpointX = x;
    this.lastSafeX = x;
    this.lastSafeY = y;
    this.shadowY = y;

    this.hp = 120;
    this.maxHp = 120;
    this.stamina = 100;
    this.maxStamina = 100;
    this.weaponDmg = 12;
    this.pickaxeDmg = 22;
    this.pickaxeSpeed = 260;
    this.defense = 0;
    this.blockMitigation = 0.8;
    this.gold = 0;
    this.kills = 0;
    this.onGoldPickup = null;

    this.state = "idle"; // idle, walk, run, jump, combo, heavy, block, bash, dodge, throw, hurt, dead
    this.stateTime = 0;
    this.animTime = 0;
    this.invuln = 0;

    // 3-hit combo tracking
    this.comboStep = 0;      // 0, 1, 2
    this.comboQueued = false;
    this.hitTargets = new Set();

    // Pickaxe throw state
    this.hasPickaxe = true;
    this.pickaxeCooldown = 0;
    this.pickaxe = {
      active: false,
      recalling: false,
      grounded: false,
      x: 0, y: 0, vx: 0, vy: 0,
      rot: 0,
      hitSet: new Set(),
    };
  }

  update(dt, keys, justPressed, enemies, combat, tilemap = null) {
    this.animTime += dt;
    this.stateTime += dt;
    const prevX = this.x;
    const prevY = this.y;
    const groundHere = tilemap ? tilemap.getGroundY(this.x, this.y - 6) : GROUND_Y;
    this.shadowY = groundHere;
    if (this.invuln > 0) this.invuln = Math.max(0, this.invuln - dt);
    if (this.pickaxeCooldown > 0) this.pickaxeCooldown = Math.max(0, this.pickaxeCooldown - dt);
    if (this.grounded) this.coyoteTimer = 0.11;
    else this.coyoteTimer = Math.max(0, this.coyoteTimer - dt);
    if (justPressed["Space"]) this.jumpBuffer = 0.11;
    else this.jumpBuffer = Math.max(0, this.jumpBuffer - dt);
    this.afterimages = this.afterimages.filter(a => (a.life -= dt) > 0);
    if (this.state !== "block" && this.state !== "dodge") {
      this.stamina = Math.min(this.maxStamina, this.stamina + 22 * dt);
    }

    this.updatePickaxe(dt, enemies, combat, tilemap);

    if (this.state === "dead") return;

    // Cold breath puff ambience every ~2.2s when idle or walking
    this.breathTimer -= dt;
    if (this.breathTimer <= 0) {
      this.breathTimer = 2.0 + Math.random() * 1.4;
      combat.spawnVFX("vfx_breath", this.x + this.facing * 6, this.y - 42, 16, 16, 3, 7, 8, 8, this.facing < 0);
    }

    // Footstep snow/dust puffs when walking or running
    if (this.grounded && (this.state === "walk" || this.state === "run")) {
      this.stepDustTimer -= dt;
      if (this.stepDustTimer <= 0) {
        this.stepDustTimer = this.state === "run" ? 0.22 : 0.34;
        combat.spawnVFX("vfx_dust", this.x - this.facing * 6, this.y, 32, 32, 4, 12, 16, 26);
      }
    }

    const moveL = keys["ArrowLeft"] || keys["KeyA"];
    const moveR = keys["ArrowRight"] || keys["KeyD"];
    const dir = (moveR ? 1 : 0) - (moveL ? 1 : 0);

    // State-locked actions (Shift dodge-roll can cancel out of combo/block!)
    const wantsDodge = (justPressed["ShiftLeft"] || justPressed["ShiftRight"]) && this.stamina >= 20;
    if (wantsDodge && (this.state === "combo" || this.state === "block")) {
      this.stamina -= 20;
      this.setState("dodge");
      this.invuln = 0.38;
      this.vx = (dir !== 0 ? dir : this.facing) * 230;
      combat.spawnVFX("vfx_dust", this.x, groundHere, 32, 32, 4, 10, 16, 26);
    } else if (this.state === "interact") {
      this.vx = 0;
      if (this.stateTime >= 0.36) this.setState("idle");
    } else if (this.state === "hurt") {
      this.vx *= Math.pow(0.05, dt);
      if (this.stateTime >= 0.25) this.setState("idle");
    } else if (this.state === "dodge") {
      if (Math.random() < 0.65) this.afterimages.push({ x: this.x, y: this.y, life: 0.14 });
      if (this.stateTime >= 0.38) this.setState("idle");
    } else if (this.state === "combo") {
      this.vx = dir !== 0 ? dir * 55 : 0;
      if (justPressed["KeyJ"] && this.comboStep < 2 && this.stateTime >= 0.04) {
        this.comboQueued = true;
      }
      const stepDur = this.comboStep === 2 ? 0.34 : 0.26;
      // Active hit frame window
      if (this.stateTime >= 0.08 && this.stateTime <= 0.22) {
        const base = this.weaponDmg || 12;
        const dmg = this.comboStep === 2 ? Math.round(base * 2.2) : (this.comboStep === 1 ? Math.round(base * 1.45) : base);
        if (this.comboStep === 2 && !this.hitTargets.has("combo3_fx")) {
          this.hitTargets.add("combo3_fx");
          combat.addShake(5, 0.18);
          combat.addHitstop(0.045);
          combat.spawnVFX("vfx_lightning_slam", this.x + this.facing * 24, groundHere, 64, 64, 4, 12, 32, 58);
        }
        this.checkMeleeHit(this.comboStep === 2 ? 46 : 38, dmg, this.comboStep === 2 ? 160 : 80, this.comboStep === 2, enemies, combat);
      }
      if (this.stateTime >= stepDur) {
        if (this.comboQueued && this.comboStep < 2) {
          this.comboStep++;
          this.comboQueued = false;
          this.stateTime = 0;
          this.hitTargets.clear();
          this.vx = dir !== 0 ? dir * 55 : 0;
        } else {
          this.setState("idle");
        }
      }
    } else if (this.state === "heavy") {
      this.vx = dir !== 0 ? dir * 40 : 0;
      if (this.stateTime >= 0.28 && this.stateTime <= 0.38) {
        if (!this.hitTargets.has("slam_fx")) {
          this.hitTargets.add("slam_fx");
          combat.addShake(6, 0.24);
          combat.addHitstop(0.055);
          combat.spawnVFX("vfx_lightning_slam", this.x + this.facing * 26, groundHere, 64, 64, 4, 12, 32, 58);
        }
        this.checkMeleeHit(52, Math.round((this.weaponDmg || 12) * 3.2), 190, true, enemies, combat);
      }
      if (this.stateTime >= 0.48) this.setState("idle");
    } else if (this.state === "bash") {
      this.vx *= Math.pow(0.05, dt);
      if (this.stateTime >= 0.08 && this.stateTime <= 0.22) {
        this.checkMeleeHit(34, 14, 210, false, enemies, combat, true);
      }
      if (this.stateTime >= 0.32) this.setState(keys["KeyK"] ? "block" : "idle");
    } else if (this.state === "throw") {
      this.vx *= Math.pow(0.05, dt);
      if (this.stateTime >= 0.25) this.setState("idle");
    } else if (this.state === "whirlwind") {
      // U: Whirlwind Axe Tempest (hits both sides, slight drift if holding move!)
      this.vx = dir * 85;
      if (this.stateTime >= 0.06 && this.stateTime <= 0.42) {
        for (const e of enemies) {
          if (e.dead || this.hitTargets.has(e)) continue;
          if (Math.abs(e.x - this.x) <= 44 && Math.abs(e.y - this.y) < 36) {
            this.hitTargets.add(e);
            e.takeDamage(Math.round((this.weaponDmg || 12) * 2.4), Math.sign(e.x - this.x || this.facing) * 140, combat, false, true);
            combat.addShake(4, 0.14);
          }
        }
      }
      if (this.stateTime >= 0.46) this.setState("idle");
    } else if (this.state === "tremor") {
      // I: Odin's Ground Tremor Shockwave
      this.vx = 0;
      if (this.stateTime >= 0.18 && !this.hitTargets.has("tremor_sent")) {
        this.hitTargets.add("tremor_sent");
        combat.addShake(5, 0.2);
        combat.spawnTremor(this.x + this.facing * 20, groundHere, this.facing * 265, Math.round((this.weaponDmg || 12) * 2.6));
      }
      if (this.stateTime >= 0.36) this.setState("idle");
    } else {
      // Free movement / jump / block / initiate attacks
      if (justPressed["ShiftLeft"] || justPressed["ShiftRight"]) {
        if (this.stamina >= 20) {
          this.stamina -= 20;
          this.setState("dodge");
          this.invuln = 0.38;
          this.vx = (dir !== 0 ? dir : this.facing) * 230;
          combat.spawnVFX("vfx_dust", this.x, groundHere, 32, 32, 4, 10, 16, 26);
        }
      } else if (keys["KeyK"] && this.grounded) {
        this.setState("block");
        this.vx = 0;
        if (dir !== 0) this.facing = dir;
        if (justPressed["KeyJ"] && this.stamina >= 15) {
          this.stamina -= 15;
          this.setState("bash");
          this.vx = this.facing * 110;
        }
      } else if (justPressed["KeyJ"]) {
        this.setState("combo");
        this.comboStep = 0;
        this.comboQueued = false;
        this.vx = dir !== 0 ? dir * 55 : 0;
      } else if (justPressed["KeyH"] && this.stamina >= 25) {
        this.stamina -= 25;
        this.setState("heavy");
      } else if (justPressed["KeyU"] && this.stamina >= 30) {
        this.stamina -= 30;
        this.setState("whirlwind");
      } else if (justPressed["KeyI"] && this.stamina >= 30) {
        this.stamina -= 30;
        this.setState("tremor");
      } else if (justPressed["KeyL"]) {
        if (this.hasPickaxe && this.pickaxeCooldown <= 0) {
          this.launchPickaxe();
        } else if (this.pickaxe.active && !this.pickaxe.recalling) {
          this.pickaxe.recalling = true;
          this.pickaxe.grounded = false;
          this.pickaxe.hitSet.clear();
        }
      } else {
        if (this.state === "block") this.setState("idle");
        const speed = keys["KeyZ"] ? 155 : 112;
        this.vx = dir * speed;
        if (dir !== 0) this.facing = dir;
        if ((this.grounded || this.coyoteTimer > 0) && this.jumpBuffer > 0) {
          this.vy = -255;
          this.grounded = false;
          this.coyoteTimer = 0;
          this.jumpBuffer = 0;
          this.setState("jump");
          combat.spawnVFX("vfx_dust", this.x, groundHere, 32, 32, 4, 10, 16, 26);
        } else if (this.grounded) {
          this.state = dir !== 0 ? (speed > 130 ? "run" : "walk") : "idle";
        }
      }
    }

    // Variable jump height (release Space early for crisp short hop) + snappy fall gravity!
    if (!this.grounded && !this.onLadder && this.vy < -60 && !keys["Space"]) {
      this.vy *= 0.55;
    }

    // Physics integration (gravity disabled while climbing ladder/rope/rigging!)
    if (!this.onLadder) {
      this.vy += (this.vy > 0 ? 870 : 680) * dt;
    } else {
      const up = keys["ArrowUp"] || keys["KeyW"];
      const dn = keys["ArrowDown"] || keys["KeyS"];
      const climbSpd = this.climbSurface === "rope" ? 105 : 90;
      this.vy = (dn ? 1 : 0) * climbSpd - (up ? 1 : 0) * climbSpd;
      this.vx = dir * 45;
      this.grounded = false;
      // Scale climb animation speed directly by movement speed so there is zero sliding!
      if (Math.abs(this.vy) > 1) {
        this.climbPhase += (Math.abs(this.vy) / climbSpd) * 9 * dt;
      }
      if (justPressed["Space"]) {
        this.onLadder = false;
        this.vy = -245;
      }
    }
    if (this.onStairs && Math.abs(this.vx) > 1) {
      this.climbPhase += (Math.abs(this.vx) / 112) * 10 * dt;
    }
    this.x += this.vx * dt;
    this.y += this.vy * dt;

    if (tilemap) {
      const haz = tilemap.resolveEntity(this, prevX, prevY, 9, 38, true);
      if (haz === "water") {
        combat.spawnVFX("vfx_dust", this.x, this.y, 32, 32, 4, 12, 16, 26);
        this.takeHit(12, 0, combat);
        if (this.state !== "dead") {
          this.x = this.lastSafeX || 80;
          this.y = (this.lastSafeY || 256) - 6;
          this.vx = 0; this.vy = 0;
        }
      }
    } else {
      if (this.y >= GROUND_Y) {
        this.y = GROUND_Y;
        this.vy = 0;
        if (!this.grounded) {
          this.grounded = true;
          if (this.state === "jump") this.setState("idle");
        }
      }
      this.x = Math.max(20, Math.min(WORLD_W - 20, this.x));
    }
  }

  applyStats(stats) {
    const hpDiff = stats.maxHp - this.maxHp;
    this.maxHp = stats.maxHp;
    if (hpDiff > 0) this.hp = Math.min(this.maxHp, this.hp + hpDiff);
    this.maxStamina = stats.maxStamina;
    this.stamina = Math.min(this.maxStamina, this.stamina);
    this.weaponDmg = stats.weaponDmg;
    this.pickaxeDmg = stats.pickaxeDmg;
    this.pickaxeSpeed = stats.pickaxeSpeed;
    this.defense = stats.defense;
    this.blockMitigation = stats.blockMitigation;
  }

  setState(s) {
    this.state = s;
    this.stateTime = 0;
    this.hitTargets.clear();
  }

  launchPickaxe() {
    this.hasPickaxe = false;
    this.pickaxeCooldown = 1.2;
    this.setState("throw");
    this.pickaxe.active = true;
    this.pickaxe.recalling = false;
    this.pickaxe.grounded = false;
    this.pickaxe.x = this.x + this.facing * 14;
    this.pickaxe.y = this.y - 28;
    this.pickaxe.vx = this.facing * (this.pickaxeSpeed || 260);
    this.pickaxe.vy = -125;
    this.pickaxe.hitSet.clear();
  }

  updatePickaxe(dt, enemies, combat, tilemap = null) {
    const p = this.pickaxe;
    if (!p.active) return;

    if (p.recalling) {
      const dx = this.x - p.x;
      const dy = (this.y - 26) - p.y;
      const dist = Math.hypot(dx, dy) || 1;
      const spd = 340;
      p.x += (dx / dist) * spd * dt;
      p.y += (dy / dist) * spd * dt;
      p.rot += dt * 16;
      if (dist < 18) {
        p.active = false;
        this.hasPickaxe = true;
      }
    } else if (!p.grounded) {
      p.vy += 420 * dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.rot += dt * 14;
      const floorY = tilemap ? tilemap.getGroundY(p.x, p.y - 6) : GROUND_Y;
      const maxW = tilemap ? tilemap.worldW : WORLD_W;
      if (p.y >= floorY - 6) {
        p.y = floorY - 6;
        p.vx = 0;
        p.vy = 0;
        p.grounded = true;
        combat.spawnVFX("vfx_dust", p.x, floorY, 32, 32, 4, 10, 16, 26);
      }
      if (p.x < 10 || p.x > maxW - 10) {
        p.vx *= -0.4;
      }
    } else {
      // Grounded pickup check
      if (Math.hypot(this.x - p.x, (this.y - 12) - p.y) < 22) {
        p.active = false;
        this.hasPickaxe = true;
      }
    }

    // Pickaxe hit check while flying
    if (p.active && !p.grounded) {
      for (const e of enemies) {
        if (e.dead || p.hitSet.has(e)) continue;
        if (Math.abs(e.x - p.x) < 20 && Math.abs((e.y - 22) - p.y) < 24) {
          p.hitSet.add(e);
          e.takeDamage(this.pickaxeDmg || 22, Math.sign(p.vx || this.facing) * 110, combat, false, true);
        }
      }
    }
  }

  checkMeleeHit(reach, dmg, knockX, isCrit, enemies, combat, stun = false) {
    for (const e of enemies) {
      if (e.dead || this.hitTargets.has(e)) continue;
      const dx = e.x - this.x;
      if (dx * this.facing >= -8 && Math.abs(dx) <= reach && Math.abs(e.y - this.y) < 34) {
        this.hitTargets.add(e);
        e.takeDamage(dmg, this.facing * knockX, combat, stun, isCrit);
        if (isCrit) combat.addShake(4, 0.12);
      }
    }
  }

  takeHit(dmg, knockX, combat) {
    if (this.invuln > 0 || this.state === "dead") return;
    const rawDmg = Math.max(1, dmg - (this.defense || 0));
    // Block check if facing incoming attack
    if (this.state === "block" && Math.sign(knockX) !== this.facing) {
      const chip = Math.max(1, Math.floor(rawDmg * (1 - (this.blockMitigation || 0.8))));
      this.hp = Math.max(0, this.hp - chip);
      this.vx = knockX * 0.35;
      combat.spawnVFX("vfx_sparks", this.x + this.facing * 12, this.y - 26);
      combat.spawnDamageNumber(this.x, this.y, chip, "#54d2e0", false);
      combat.addShake(2, 0.08);
      return;
    }
    this.hp = Math.max(0, this.hp - rawDmg);
    this.invuln = 0.45;
    this.vx = knockX;
    combat.spawnVFX("vfx_sparks", this.x, this.y - 26);
    combat.spawnBlood(this.x, this.y - 26, 6, Math.sign(knockX) || 1);
    combat.spawnDamageNumber(this.x, this.y, rawDmg, "#de6c30", true);
    combat.addShake(4, 0.15);
    if (this.hp <= 0) {
      this.setState("dead");
    } else {
      this.setState("hurt");
    }
  }

  draw(ctx, images) {
    const flip = this.facing < 0;
    let sheet = images.ragnaar_idle;
    let fi = Math.floor(this.animTime * 8) % 6;

    if (this.state === "dead") {
      sheet = images.ragnaar_hurt_death;
      fi = 2;
    } else if (this.state === "hurt") {
      sheet = images.ragnaar_hurt_death;
      fi = Math.floor(this.stateTime * 10) % 2;
    } else if (this.state === "dodge") {
      sheet = images.ragnaar_dodge;
      fi = Math.min(5, Math.floor((this.stateTime / 0.38) * 6));
    } else if (this.state === "walk") {
      sheet = images.ragnaar_walk;
      fi = Math.floor(this.animTime * 10) % 8;
    } else if (this.state === "run") {
      sheet = images.ragnaar_run;
      fi = Math.floor(this.animTime * 12) % 8;
    } else if (this.state === "jump") {
      sheet = images.ragnaar_jump;
      fi = this.vy < -60 ? 1 : (this.vy < 40 ? 2 : 3);
    } else if (this.state === "combo") {
      sheet = images.ragnaar_light_combo;
      const local = Math.min(2, Math.floor((this.stateTime / 0.28) * 3));
      fi = this.comboStep * 3 + local;
    } else if (this.state === "heavy" || this.state === "tremor") {
      sheet = images.ragnaar_heavy_slam;
      fi = Math.min(3, Math.floor((this.stateTime / 0.48) * 4));
    } else if (this.onLadder) {
      sheet = images.ragnaar_climb_ladder;
      fi = Math.floor(this.climbPhase) % 4;
    } else if (this.onStairs) {
      sheet = images.ragnaar_climb_stairs;
      fi = Math.abs(this.vx) > 4 ? (1 + (Math.floor(this.climbPhase) % 4)) : 2;
    } else if (this.state === "interact") {
      sheet = images.ragnaar_interact;
      fi = Math.min(3, Math.floor((this.stateTime / 0.36) * 4));
    } else if (this.state === "whirlwind") {
      sheet = images.ragnaar_whirlwind;
      fi = Math.floor(this.stateTime * 16) % 4;
    } else if (this.state === "block") {
      sheet = images.ragnaar_block_bash;
      fi = 0;
    } else if (this.state === "bash") {
      sheet = images.ragnaar_block_bash;
      fi = 2;
    } else if (this.state === "throw") {
      sheet = images.ragnaar_pickaxe_throw;
      fi = Math.min(3, Math.floor((this.stateTime / 0.25) * 4));
    }

    // Ground-locked shadow when airborne (uses live tilemap floor Y!)
    if (!this.grounded) {
      const sy = this.shadowY || GROUND_Y;
      const airH = Math.max(0, sy - this.y);
      const sw = Math.max(10, Math.round(28 - airH * 0.25));
      ctx.fillStyle = "rgba(36, 34, 42, 0.55)";
      ctx.fillRect(Math.round(this.x - sw / 2), Math.round(sy - 1), sw, 2);
    }

    const drawH = this.grounded ? 64 : 56;
    const drawFrame = () => {
      if (!sheet) return;
      const maxFrames = Math.max(1, Math.floor(sheet.width / 64));
      const fIdx = Math.max(0, Math.min(maxFrames - 1, fi | 0));
      ctx.save();
      ctx.translate(Math.round(this.x), Math.round(this.y));
      if (flip) ctx.scale(-1, 1);
      ctx.drawImage(sheet, fIdx * 64, 0, 64, drawH, -32, -58, 64, drawH);
      ctx.restore();
    };

    for (const a of this.afterimages) {
      ctx.save();
      ctx.globalAlpha = 0.35;
      drawSpriteFrame(ctx, images.ragnaar_dodge, 1, a.x, a.y, 64, 64, flip, 32, 58);
      ctx.restore();
    }

    if (this.invuln > 0 && Math.floor(this.invuln * 20) % 2 === 1 && this.state !== "dodge") {
      ctx.save();
      ctx.globalAlpha = 0.55;
      drawFrame();
      ctx.restore();
    } else {
      drawFrame();
    }

    // Draw flying/grounded pickaxe projectile
    if (this.pickaxe.active) {
      const pf = Math.floor(this.pickaxe.rot) % 4;
      drawSpriteFrame(ctx, images.ragnaar_pickaxe_proj, pf, this.pickaxe.x, this.pickaxe.y, 24, 24, false, 12, 12);
    }
  }
}
