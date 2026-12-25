// RAGNAAR Stage 3 — Combat Effects, Damage Numbers, Projectiles & Screen Shake
import { drawSpriteFrame } from "./assets.js";

export class CombatSystem {
  constructor() {
    this.vfx = [];
    this.damageNumbers = [];
    this.projectiles = [];
    this.bloodParticles = [];
    this.dismantleChunks = [];
    this.drops = [];
    this.shakeTime = 0;
    this.shakeMag = 0;
    this.hitstopTimer = 0;
  }

  addHitstop(dur = 0.045) {
    this.hitstopTimer = Math.max(this.hitstopTimer, dur);
  }

  spawnGoldDrop(x, y, amount = 10, isLoot = false) {
    this.drops.push({
      x: x + (Math.random() * 14 - 7),
      y: y - 14,
      vx: (Math.random() * 2 - 1) * 55,
      vy: -(90 + Math.random() * 60),
      amount,
      isLoot,
      life: 16,
    });
  }

  spawnBlood(x, y, count = 8, dir = 1) {
    const reds = ["#9b2d26", "#b8382c", "#6e1a16", "#de4a3c"];
    for (let i = 0; i < count; i++) {
      this.bloodParticles.push({
        x: x + (Math.random() * 8 - 4),
        y: y + (Math.random() * 8 - 4),
        vx: dir * (30 + Math.random() * 90) + (Math.random() * 60 - 30),
        vy: -(40 + Math.random() * 110),
        size: Math.random() < 0.35 ? 2 : 1,
        color: reds[i % reds.length],
        grounded: false,
        life: 3.5 + Math.random() * 2.0,
      });
    }
  }

  spawnDismantle(x, y, bodyCol = "#8a3630", armorCol = "#6c7684", isBoss = false) {
    const pieces = isBoss ? 6 : 4;
    for (let i = 0; i < pieces; i++) {
      this.dismantleChunks.push({
        x: x + (Math.random() * 12 - 6),
        y: y - 16 - Math.random() * 18,
        vx: (Math.random() * 2 - 1) * (isBoss ? 140 : 105),
        vy: -(95 + Math.random() * 110),
        w: isBoss ? 7 : 5,
        h: isBoss ? 6 : 4,
        col: i === 0 ? armorCol : bodyCol,
        bounces: 0,
        life: 4.5,
      });
    }
  }

  addShake(mag = 4, duration = 0.16) {
    this.shakeMag = Math.max(this.shakeMag, mag);
    this.shakeTime = Math.max(this.shakeTime, duration);
  }

  spawnVFX(sheetKey, x, y, fw = 32, fh = 32, frames = 4, fps = 12, anchorX = 16, anchorY = 16, flipX = false) {
    this.vfx.push({
      sheetKey, x, y, fw, fh, frames, fps, anchorX, anchorY, flipX,
      t: 0, frame: 0, done: false,
    });
  }

  spawnDamageNumber(x, y, amount, color = "#ece7df", crit = false) {
    this.damageNumbers.push({
      x: x + (Math.random() * 10 - 5),
      y: y - 42,
      vy: -38,
      text: crit ? `${amount}!` : `${amount}`,
      color,
      life: 0.75,
      maxLife: 0.75,
      crit,
    });
  }

  spawnArrow(x, y, vx, dmg = 10) {
    this.projectiles.push({
      kind: "arrow",
      x, y, vx, vy: 0, dmg,
      fromEnemy: true,
      done: false,
    });
  }

  spawnTremor(x, y, vx, dmg = 34) {
    this.projectiles.push({
      kind: "tremor",
      x, y, vx, vy: 0, dmg,
      fromEnemy: false,
      t: 0,
      hitSet: new Set(),
      done: false,
    });
  }

  update(dt, player, enemies, tilemap = null) {
    if (this.shakeTime > 0) {
      this.shakeTime = Math.max(0, this.shakeTime - dt);
      if (this.shakeTime === 0) this.shakeMag = 0;
    }

    for (const v of this.vfx) {
      v.t += dt;
      v.frame = Math.floor(v.t * v.fps);
      if (v.frame >= v.frames) v.done = true;
    }
    this.vfx = this.vfx.filter(v => !v.done);

    for (const d of this.damageNumbers) {
      d.y += d.vy * dt;
      d.vy += 45 * dt;
      d.life -= dt;
    }
    this.damageNumbers = this.damageNumbers.filter(d => d.life > 0);

    for (const p of this.projectiles) {
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      if (p.t !== undefined) p.t += dt;
      if (p.x < -40 || p.x > (tilemap ? tilemap.worldW + 60 : 3260)) p.done = true;
      if (p.fromEnemy && !p.done) {
        if (Math.abs(p.x - player.x) < 16 && Math.abs(p.y - (player.y - 24)) < 20) {
          player.takeHit(p.dmg, Math.sign(p.vx) * 90, this);
          p.done = true;
        }
      } else if (p.kind === "tremor" && !p.done) {
        if (p.t > 1.1) p.done = true;
        for (const e of enemies) {
          if (e.dead || p.hitSet.has(e)) continue;
          if (Math.abs(e.x - p.x) < 24 && Math.abs(e.y - p.y) < 34) {
            p.hitSet.add(e);
            e.takeDamage(p.dmg, Math.sign(p.vx) * 140, this, true, true);
          }
        }
      }
    }
    this.projectiles = this.projectiles.filter(p => !p.done);

    for (const b of this.bloodParticles) {
      b.life -= dt;
      if (!b.grounded) {
        const gY = tilemap ? tilemap.getGroundY(b.x, b.y - 4) : 212;
        b.vy += 420 * dt;
        b.x += b.vx * dt;
        b.y += b.vy * dt;
        if (b.y >= gY) {
          b.y = gY - (Math.random() < 0.5 ? 1 : 0);
          b.vx = 0; b.vy = 0;
          b.grounded = true;
        }
      }
    }
    this.bloodParticles = this.bloodParticles.filter(b => b.life > 0);

    for (const c of this.dismantleChunks) {
      c.life -= dt;
      const gY = tilemap ? tilemap.getGroundY(c.x, c.y) : 212;
      c.vy += 460 * dt;
      c.x += c.vx * dt;
      c.y += c.vy * dt;
      if (c.y >= gY - c.h) {
        c.y = gY - c.h;
        if (c.bounces < 2 && Math.abs(c.vy) > 40) {
          c.vy *= -0.45;
          c.vx *= 0.6;
          c.bounces++;
        } else {
          c.vy = 0; c.vx = 0;
        }
      }
    }
    this.dismantleChunks = this.dismantleChunks.filter(c => c.life > 0);

    for (const dr of this.drops) {
      dr.life -= dt;
      const gY = tilemap ? tilemap.getGroundY(dr.x, dr.y - 4) : 212;
      dr.vy += 420 * dt;
      dr.x += dr.vx * dt;
      dr.y += dr.vy * dt;
      if (dr.y >= gY - 4) {
        dr.y = gY - 4;
        dr.vy = 0;
        dr.vx *= 0.7;
      }
      if (Math.abs(dr.x - player.x) < 20 && Math.abs(dr.y - (player.y - 12)) < 26) {
        player.gold += dr.amount;
        if (player.onGoldPickup) player.onGoldPickup(dr.amount, dr.isLoot);
        this.spawnDamageNumber(player.x, player.y - 34, dr.isLoot ? `+${dr.amount}G LOOT` : `+${dr.amount}G`, "#daa848", dr.isLoot);
        dr.life = 0;
      }
    }
    this.drops = this.drops.filter(dr => dr.life > 0);
  }

  getShakeOffset() {
    if (this.shakeTime <= 0) return { sx: 0, sy: 0 };
    return {
      sx: Math.round((Math.random() * 2 - 1) * this.shakeMag),
      sy: Math.round((Math.random() * 2 - 1) * this.shakeMag),
    };
  }

  draw(ctx, images) {
    for (const b of this.bloodParticles) {
      ctx.fillStyle = b.color;
      ctx.fillRect(Math.round(b.x), Math.round(b.y), b.size, b.size);
    }
    for (const c of this.dismantleChunks) {
      ctx.fillStyle = c.col;
      ctx.fillRect(Math.round(c.x), Math.round(c.y), c.w, c.h);
      // Blood stain pixels on dismantled body chunk
      ctx.fillStyle = "#9b2d26";
      ctx.fillRect(Math.round(c.x), Math.round(c.y), 2, 2);
      ctx.fillRect(Math.round(c.x + c.w - 2), Math.round(c.y + c.h - 1), 2, 1);
    }
    for (const dr of this.drops) {
      const gx = Math.round(dr.x);
      const gy = Math.round(dr.y);
      ctx.fillStyle = dr.isLoot ? "#54d2e0" : "#daa848";
      ctx.fillRect(gx - 3, gy - 3, 6, 6);
      ctx.fillStyle = "#ece7df";
      ctx.fillRect(gx - 1, gy - 2, 2, 2);
    }
    for (const p of this.projectiles) {
      if (p.kind === "arrow") {
        drawSpriteFrame(ctx, images.proj_arrow, 0, p.x, p.y, 24, 8, p.vx < 0, 12, 4);
      } else if (p.kind === "tremor") {
        const tf = Math.floor((p.t || 0) * 14) % 4;
        drawSpriteFrame(ctx, images.vfx_tremor, tf, p.x, p.y, 32, 32, p.vx < 0, 16, 32);
      }
    }
    for (const v of this.vfx) {
      drawSpriteFrame(ctx, images[v.sheetKey], v.frame, v.x, v.y, v.fw, v.fh, v.flipX, v.anchorX, v.anchorY);
    }
    ctx.save();
    ctx.textAlign = "center";
    for (const d of this.damageNumbers) {
      ctx.globalAlpha = Math.min(1, d.life / 0.3);
      ctx.font = d.crit ? "bold 11px monospace" : "bold 9px monospace";
      ctx.fillStyle = "#16151b";
      ctx.fillText(d.text, Math.round(d.x) + 1, Math.round(d.y) + 1);
      ctx.fillStyle = d.color;
      ctx.fillText(d.text, Math.round(d.x), Math.round(d.y));
    }
    ctx.restore();
  }
}
