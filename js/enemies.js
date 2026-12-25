// RAGNAAR Stage 3 — Enemy AI System (Patrol, Chase, Attack, Retreat) for all 8 Enemy & Boss Types
import { drawSpriteFrame } from "./assets.js";
import { GROUND_Y, WORLD_W } from "./player.js";

const ENEMY_STATS = {
  raider_grunt: { hp: 50,  spd: 48,  dmg: 10, reach: 30, aggro: 190, cd: 1.1, gold: 10, boss: false },
  shield_wall:  { hp: 85,  spd: 34,  dmg: 12, reach: 28, aggro: 180, cd: 1.3, gold: 16, boss: false },
  archer:       { hp: 40,  spd: 44,  dmg: 9,  reach: 165,aggro: 260, cd: 1.8, gold: 14, boss: false, ranged: true },
  berserker:    { hp: 65,  spd: 78,  dmg: 15, reach: 30, aggro: 220, cd: 0.75,gold: 18, boss: false },
  draugr:       { hp: 90,  spd: 42,  dmg: 16, reach: 32, aggro: 200, cd: 1.25,gold: 20, boss: false },
  wolf:         { hp: 35,  spd: 98,  dmg: 8,  reach: 26, aggro: 230, cd: 0.9, gold: 8,  boss: false },
  frost_giant:  { hp: 240, spd: 32,  dmg: 24, reach: 54, aggro: 320, cd: 1.6, gold: 60, boss: true },
  dragon_jarl:  { hp: 320, spd: 38,  dmg: 28, reach: 58, aggro: 340, cd: 1.45,gold: 100,boss: true },
};

export class Enemy {
  constructor(type, x, y = GROUND_Y) {
    this.type = type;
    this.cfg = ENEMY_STATS[type];
    this.x = x;
    this.y = y;
    this.vx = 0;
    this.vy = 0;
    this.grounded = true;
    this.facing = -1; // -1 = facing left toward Ragnaar by default (sprites drawn facing left)
    this.hp = this.cfg.hp;
    this.maxHp = this.cfg.hp;
    this.state = "patrol"; // patrol, chase, attack, retreat, hurt, dead
    this.stateTime = 0;
    this.animTime = Math.random() * 2;
    this.atkCd = 0.4;
    this.didHit = false;
    this.patrolDir = -1;
    this.patrolTimer = 1.5;
    this.dead = false;
    this.removeReady = false;
  }

  update(dt, player, combat, tilemap = null) {
    this.animTime += dt;
    this.stateTime += dt;
    if (this.atkCd > 0) this.atkCd = Math.max(0, this.atkCd - dt);
    const prevX = this.x;
    const prevY = this.y;

    const finishMove = () => {
      if (tilemap) {
        this.vy += 680 * dt;
        this.y += this.vy * dt;
        const haz = tilemap.resolveEntity(this, prevX, prevY, 10, this.cfg.boss ? 86 : 38, false);
        if (haz === "water") {
          this.x = prevX;
          this.y = prevY;
          this.vx = 0; this.vy = 0;
        }
      } else {
        this.clampX();
      }
    };

    if (this.state === "dead") {
      if (this.stateTime >= 0.45) this.removeReady = true;
      return;
    }

    if (this.state === "hurt") {
      this.vx *= Math.pow(0.05, dt);
      this.x += this.vx * dt;
      if (this.stateTime >= 0.22) {
        this.state = "chase";
        this.stateTime = 0;
      }
      finishMove();
      return;
    }

    const dx = player.x - this.x;
    const dist = Math.abs(dx);
    const enraged = this.cfg.boss && this.hp <= this.maxHp * 0.5;

    if (this.state === "windup") {
      // Lock movement during anticipation telegraph so player can read & react!
      this.vx = 0;
      this.facing = dx >= 0 ? 1 : -1;
      const windDur = this.cfg.boss ? (enraged ? 0.30 : 0.45) : 0.32;
      if (this.stateTime >= windDur) {
        this.state = "attack";
        this.stateTime = 0;
        this.didHit = false;
        this.didBossFinisher = false;
        if (this.type === "berserker") this.vx = this.facing * 120;
      }
      return;
    }

    if (this.state === "attack") {
      this.vx = this.type === "berserker" ? this.vx * Math.pow(0.08, dt) : 0;
      this.x += this.vx * dt;
      const atkDur = this.cfg.boss ? (enraged ? 0.50 : 0.62) : 0.36;
      if (!this.didHit && this.stateTime >= 0.16) {
        this.didHit = true;
        if (this.cfg.ranged) {
          const dir = dx >= 0 ? 1 : -1;
          combat.spawnArrow(this.x + dir * 14, this.y - 24, dir * 195, this.cfg.dmg);
        } else if (dist <= this.cfg.reach + 8 && Math.abs(player.y - this.y) < 38) {
          player.takeHit(this.cfg.dmg, (dx >= 0 ? 1 : -1) * (this.cfg.boss ? 160 : 95), combat);
          if (this.cfg.boss) combat.addShake(5, 0.18);
        }
      }
      // Boss 2nd-hit epic slam finisher!
      if (this.cfg.boss && !this.didBossFinisher && this.stateTime >= 0.42) {
        this.didBossFinisher = true;
        const slamX = this.x + this.facing * 36;
        const slamY = tilemap ? tilemap.getGroundY(slamX, this.y - 8) : GROUND_Y;
        combat.spawnVFX("vfx_lightning_slam", slamX, slamY, 64, 64, 4, 12, 32, 58);
        combat.addShake(6, 0.22);
        if (Math.abs(player.x - slamX) < 38 && Math.abs(player.y - this.y) < 40) {
          player.takeHit(Math.round(this.cfg.dmg * 1.25), (dx >= 0 ? 1 : -1) * 190, combat);
        }
      }
      if (this.stateTime >= atkDur) {
        this.atkCd = enraged ? this.cfg.cd * 0.65 : this.cfg.cd;
        // Wolf / Archer / Raider briefly retreat after attacking
        if (this.type === "wolf" || this.type === "archer" || this.type === "raider_grunt") {
          this.state = "retreat";
          this.stateTime = 0;
        } else {
          this.state = "chase";
          this.stateTime = 0;
        }
      }
      return;
    }

    if (this.state === "retreat") {
      const away = dx >= 0 ? -1 : 1;
      this.facing = -away;
      this.vx = away * this.cfg.spd * 0.9;
      this.x += this.vx * dt;
      const dur = this.type === "archer" ? 0.85 : 0.45;
      if (this.stateTime >= dur || (this.type !== "archer" && dist > 90)) {
        this.state = "chase";
        this.stateTime = 0;
      }
      finishMove();
      return;
    }

    // Patrol vs Chase
    if (player.state === "dead" || dist > this.cfg.aggro) {
      this.state = "patrol";
      this.patrolTimer -= dt;
      if (this.patrolTimer <= 0) {
        this.patrolDir *= -1;
        this.patrolTimer = 1.6 + Math.random() * 1.2;
      }
      this.facing = this.patrolDir;
      this.vx = this.patrolDir * this.cfg.spd * 0.45;
      this.x += this.vx * dt;
    } else {
      this.state = "chase";
      this.facing = dx >= 0 ? 1 : -1;
      if (this.cfg.ranged && dist < 75) {
        // Archer backs away if player gets too close
        this.state = "retreat";
        this.stateTime = 0;
      } else if (dist <= this.cfg.reach && this.atkCd <= 0) {
        this.state = "windup";
        this.stateTime = 0;
      } else if (dist > this.cfg.reach - 4) {
        this.vx = this.facing * this.cfg.spd;
        this.x += this.vx * dt;
      }
    }
    finishMove();
  }

  clampX() {
    this.x = Math.max(22, Math.min(WORLD_W - 22, this.x));
  }

  takeDamage(dmg, knockX, combat, stun = false, isCrit = false) {
    if (this.dead) return;
    // Shield-wall blocks 60% of frontal non-crit/non-stun hits
    if (this.type === "shield_wall" && !isCrit && !stun && Math.sign(knockX) !== this.facing) {
      const reduced = Math.max(2, Math.floor(dmg * 0.4));
      this.hp = Math.max(0, this.hp - reduced);
      this.vx = knockX * 0.3;
      combat.spawnVFX("vfx_sparks", this.x + this.facing * 10, this.y - 24);
      combat.spawnDamageNumber(this.x, this.y, reduced, "#54d2e0", false);
      if (this.hp <= 0) this.die(combat);
      return;
    }

    this.hp = Math.max(0, this.hp - dmg);
    this.vx = this.cfg.boss ? knockX * 0.25 : knockX;
    combat.spawnVFX("vfx_sparks", this.x, this.y - (this.cfg.boss ? 48 : 24));
    combat.spawnBlood(this.x, this.y - (this.cfg.boss ? 46 : 22), isCrit ? 12 : 6, Math.sign(knockX) || 1);
    combat.spawnDamageNumber(this.x, this.y - (this.cfg.boss ? 26 : 0), dmg, isCrit ? "#daa848" : "#ece7df", isCrit);

    if (this.hp <= 0) {
      this.die(combat);
    } else if (!this.cfg.boss || stun) {
      this.state = "hurt";
      this.stateTime = 0;
    }
  }

  die(combat) {
    this.dead = true;
    this.state = "dead";
    this.stateTime = 0;
    const bodyColors = {
      raider_grunt: ["#8a3630", "#6c7684"],
      shield_wall:  ["#4b6c82", "#b4bec6"],
      archer:       ["#4e6a4c", "#74543e"],
      berserker:    ["#de6c30", "#8c5c42"],
      draugr:       ["#669e66", "#2a282c"],
      wolf:         ["#383840", "#6c7684"],
      frost_giant:  ["#54d2e0", "#d4dad8"],
      dragon_jarl:  ["#2a282c", "#daa848"],
    };
    const [bCol, aCol] = bodyColors[this.type] || ["#8a3630", "#6c7684"];
    combat.spawnBlood(this.x, this.y - (this.cfg.boss ? 44 : 20), this.cfg.boss ? 24 : 16, 1);
    combat.spawnBlood(this.x, this.y - (this.cfg.boss ? 44 : 20), this.cfg.boss ? 16 : 10, -1);
    combat.spawnDismantle(this.x, this.y, bCol, aCol, this.cfg.boss);
    combat.spawnGoldDrop(this.x, this.y, this.cfg.gold, false);
    if (this.cfg.boss || Math.random() < 0.35) {
      combat.spawnGoldDrop(this.x + 6, this.y, this.cfg.boss ? 45 : 15, true);
    }
  }

  draw(ctx, images) {
    // Enemy sprites in Stage 1 face LEFT by default, so flipX when facing RIGHT (1)
    const flip = this.facing > 0;
    const fw = this.cfg.boss ? 128 : 64;
    const fh = this.cfg.boss ? 128 : 64;
    const ax = this.cfg.boss ? 64 : 32;
    const ay = this.cfg.boss ? 116 : 58;

    let act = "idle";
    let fi = Math.floor(this.animTime * 8) % 4;
    if (this.state === "dead") {
      act = "death";
      fi = Math.min(3, Math.floor((this.stateTime / 0.45) * 4));
    } else if (this.state === "hurt") {
      act = "hurt";
      fi = Math.floor(this.stateTime * 10) % 2;
    } else if (this.state === "windup") {
      act = "attack";
      fi = 0; // hold windup anticipation frame
    } else if (this.state === "attack") {
      act = "attack";
      fi = Math.min(2, Math.floor((this.stateTime / 0.36) * 3));
    } else if (Math.abs(this.vx) > 4 || this.state === "patrol" || this.state === "chase" || this.state === "retreat") {
      act = "walk";
      fi = Math.floor(this.animTime * 9) % 4;
    }

    const sheet = images[`${this.type}_${act}`];
    drawSpriteFrame(ctx, sheet, fi, this.x, this.y, fw, fh, flip, ax, ay);

    // Attack Telegraph (!) + Archer Dotted Aim Line during windup
    if (this.state === "windup") {
      const wy = Math.round(this.y - (this.cfg.boss ? 118 : 56));
      const flash = Math.floor(this.stateTime * 20) % 2 === 0;
      ctx.fillStyle = flash ? "#de6c30" : "#daa848";
      ctx.fillRect(Math.round(this.x - 1), wy, 3, 7);
      ctx.fillRect(Math.round(this.x - 1), wy + 9, 3, 2);
      if (this.type === "archer") {
        ctx.fillStyle = "rgba(222, 108, 48, 0.55)";
        for (let d = 18; d < 120; d += 8) {
          ctx.fillRect(Math.round(this.x + this.facing * d), Math.round(this.y - 24), 3, 1);
        }
      }
    }

    // Health bar above enemy
    if (!this.dead && this.hp < this.maxHp) {
      const bw = this.cfg.boss ? 56 : 26;
      const bh = 3;
      const bx = Math.round(this.x - bw / 2);
      const by = Math.round(this.y - (this.cfg.boss ? 110 : 50));
      ctx.fillStyle = "#16151b";
      ctx.fillRect(bx - 1, by - 1, bw + 2, bh + 2);
      ctx.fillStyle = this.cfg.boss ? "#de6c30" : "#b8443a";
      ctx.fillRect(bx, by, Math.round((this.hp / this.maxHp) * bw), bh);
    }
  }
}
