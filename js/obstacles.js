// RAGNAAR — World Props & Interactions: Stairs, Ladders, Ropes, Boats, Keys, Doors, Crates & Hazards
import { GROUND_Y } from "./player.js";
import { WORLD_MAPS } from "./maps.js";

export class ObstacleManager {
  constructor() {
    this.items = [];
    this.boats = [];
    this.doors = [];
    this.time = 0;
    this.imgs = {};
    const names = [
      "crate", "spikes", "brazier", "platform", "mead_barrel",
      "watchtower", "boss_gate", "ladder", "hp_potion", "runestone",
      "longship", "longship_wrecked", "door_closed", "door_open",
      "stairs_right", "rope", "key_item",
    ];
    names.forEach((k) => {
      const im = new Image();
      im.src = `assets/stage6/obstacles/${k}.png`;
      this.imgs[k] = im;
    });
  }

  loadWorld(mapIdx) {
    const m = WORLD_MAPS[mapIdx] || WORLD_MAPS[0];
    this.items = [];
    this.boats = [];
    this.doors = [];

    (m.stairs || []).forEach(s => {
      const sy = (s.y !== undefined) ? s.y : (GROUND_Y - 48);
      this.items.push({ kind: "stairs_right", x: s.x, y: sy, w: 64, h: 48 });
    });
    (m.ladders || []).forEach(l => {
      const ly = (l.y !== undefined) ? l.y : (GROUND_Y - l.h);
      this.items.push({ kind: "ladder", x: l.x, y: ly, w: 24, h: l.h, surface: "ladder" });
    });
    (m.ropes || []).forEach(r => {
      const ry = (r.y !== undefined) ? r.y : (GROUND_Y - r.h);
      this.items.push({ kind: "rope", x: r.x, y: ry, w: 12, h: r.h, surface: "rope" });
    });
    (m.platforms || []).forEach(p => {
      this.items.push({ kind: "platform", x: p.x, y: p.y, w: p.w, h: 14 });
    });
    (m.potions || []).forEach(p => {
      this.items.push({ kind: "hp_potion", x: p.x, y: p.y, w: 16, h: 16, heal: p.heal, dead: false });
    });
    (m.keys || []).forEach(k => {
      this.items.push({ kind: "key_item", x: k.x, y: k.y, w: 16, h: 16, keyId: k.id, dead: false });
    });
    (m.crates || []).forEach(c => {
      const cx = (typeof c === "number") ? c : c.x;
      const cy = (typeof c === "number") ? (GROUND_Y - 24) : c.y;
      this.items.push({ kind: "crate", x: cx, y: cy, w: 24, h: 24, dead: false });
    });
    (m.hazards || []).forEach(h => {
      const hh = h.kind === "brazier" ? 28 : 16;
      const hw = h.kind === "brazier" ? 20 : 28;
      const hy = (h.y !== undefined) ? h.y : (GROUND_Y - hh);
      this.items.push({ kind: h.kind, x: h.x, y: hy, w: hw, h: hh, hazard: true, dmg: 9 });
    });
    (m.boats || []).forEach((b, idx) => {
      const by = (b.y !== undefined) ? b.y : (GROUND_Y - 58);
      this.boats.push({
        kind: b.kind,
        x: b.x,
        baseX: b.x,
        baseY: by,
        y: by,
        w: 144,
        h: 72,
        vx: b.vx || 0,
        phase: idx * 1.3,
        dx: 0,
        dy: 0,
      });
    });
    (m.doors || []).forEach(d => {
      const dy = (d.y !== undefined) ? d.y : (GROUND_Y - 56);
      this.doors.push({ ...d, y: dy, open: !d.locked });
    });
  }

  loadStage(idx) {
    this.loadWorld(idx);
  }

  update(dt, player, combat, keys, justPressed, keysHeld, onDoorEnter) {
    this.time += dt;
    let touchingLadder = false;
    let onStairsNow = false;
    let onBoatNow = false;
    const up = keys && (keys["ArrowUp"] || keys["KeyW"]);
    const dn = keys && (keys["ArrowDown"] || keys["KeyS"]);

    // 1. Update bobbing & sailing Viking Longships
    for (const b of this.boats) {
      const prevX = b.x;
      const prevY = b.y;
      if (b.vx !== 0) {
        b.x += b.vx * dt;
        if (Math.abs(b.x - b.baseX) > 95) b.vx *= -1;
      }
      b.y = b.baseY + Math.sin(this.time * 2.4 + b.phase) * 3;
      b.dx = b.x - prevX;
      b.dy = b.y - prevY;

      const deckY = b.y + 48;
      if (!player.onLadder && player.vy >= 0 && player.x >= b.x + 12 && player.x <= b.x + b.w - 12) {
        if (player.y >= deckY - 8 && player.y <= deckY + 14) {
          player.y = deckY;
          player.vy = 0;
          player.grounded = true;
          onBoatNow = true;
          player.x += b.dx;
          if (player.state === "jump") player.setState("idle");
        }
      }
    }

    // 2. Update stairs, ladders, ropes, platforms, keys, potions, crates & hazards
    for (const ob of this.items) {
      if (ob.dead || ob.deco) continue;
      if (ob.kind === "stairs_right") {
        const baseBottom = ob.y + ob.h;
        if (!player.onLadder && player.x >= ob.x && player.x <= ob.x + ob.w) {
          const t = (player.x - ob.x) / ob.w;
          const stairY = baseBottom - t * ob.h;
          if (player.y >= stairY - 10 && player.y <= stairY + 16 && player.vy >= 0) {
            player.y = stairY;
            player.vy = 0;
            player.grounded = true;
            onStairsNow = true;
          }
        }
      } else if (ob.kind === "ladder" || ob.kind === "rope") {
        if (Math.abs(player.x - (ob.x + ob.w / 2)) < 16 && player.y >= ob.y - 6 && player.y <= ob.y + ob.h + 6) {
          touchingLadder = true;
          player.climbSurface = ob.surface || "ladder";
          if (up || dn) player.onLadder = true;
        }
      } else if (ob.kind === "platform") {
        if (!player.onLadder && player.vy >= 0 && player.x >= ob.x - 6 && player.x <= ob.x + ob.w + 6) {
          if (player.y >= ob.y && player.y <= ob.y + 12) {
            player.y = ob.y;
            player.vy = 0;
            player.grounded = true;
            if (player.state === "jump") player.setState("idle");
          }
        }
      } else if (ob.kind === "hp_potion") {
        if (Math.abs(player.x - (ob.x + 8)) < 18 && Math.abs((player.y - 16) - (ob.y + 8)) < 24) {
          ob.dead = true;
          player.hp = Math.min(player.maxHp, player.hp + ob.heal);
          combat.spawnDamageNumber(player.x, player.y - 36, `+${ob.heal} HP`, "#66bb6a", true);
        }
      } else if (ob.kind === "key_item") {
        if (Math.abs(player.x - (ob.x + 8)) < 20 && Math.abs((player.y - 16) - (ob.y + 8)) < 24) {
          ob.dead = true;
          if (keysHeld) keysHeld.add(ob.keyId);
          combat.spawnDamageNumber(player.x, player.y - 36, "KEY FOUND!", "#daa848", true);
        }
      } else if (ob.kind === "crate") {
        const hitByMelee = (player.state === "combo" || player.state === "heavy" || player.state === "whirlwind") &&
          player.stateTime >= 0.06 && player.stateTime <= 0.25 &&
          Math.abs((ob.x + 12) - (player.x + (player.state === "whirlwind" ? 0 : player.facing * 24))) < 32 &&
          Math.abs(player.y - (ob.y + 24)) < 30;
        const hitByPick = player.pickaxe.active && !player.pickaxe.grounded &&
          Math.abs((ob.x + 12) - player.pickaxe.x) < 18 &&
          Math.abs((ob.y + 12) - player.pickaxe.y) < 18;
        if (hitByMelee || hitByPick) {
          ob.dead = true;
          combat.spawnVFX("vfx_dust", ob.x + 12, ob.y + 24, 32, 32, 4, 10, 16, 26);
          combat.spawnGoldDrop(ob.x + 12, ob.y + 24, 15, true);
        }
      } else if (ob.hazard) {
        if (player.invuln <= 0 && player.state !== "dodge" &&
            Math.abs(player.x - (ob.x + ob.w / 2)) < ob.w / 2 + 4 &&
            player.y >= ob.y + 2 && player.y <= ob.y + ob.h + 6) {
          player.takeHit(ob.dmg, -player.facing * 95, combat);
        }
      }
    }

    if (!touchingLadder) player.onLadder = false;
    player.onStairs = onStairsNow;
    player.onBoat = onBoatNow;
    this.items = this.items.filter(ob => !ob.dead);

    // 3. Doors / Portals interaction (E / Triangle)
    if (justPressed && justPressed["KeyE"]) {
      for (const d of this.doors) {
        const doorFootY = d.y + 56;
        if (Math.abs(player.x - (d.x + 16)) < 32 && Math.abs(player.y - doorFootY) < 32) {
          if (d.locked && !(keysHeld && keysHeld.has(d.keyId))) {
            combat.spawnDamageNumber(d.x + 16, d.y - 6, "LOCKED! NEED KEY", "#de6c30", true);
          } else {
            d.locked = false;
            d.open = true;
            player.setState("interact");
            if (onDoorEnter) onDoorEnter(d);
          }
          break;
        }
      }
    }
  }

  draw(ctx, player) {
    for (const b of this.boats) {
      const im = this.imgs[b.kind === "wrecked" ? "longship_wrecked" : "longship"];
      if (im && im.complete && im.naturalWidth) {
        ctx.drawImage(im, Math.round(b.x), Math.round(b.y));
      }
    }
    for (const d of this.doors) {
      const im = this.imgs[d.open ? "door_open" : "door_closed"];
      if (im && im.complete && im.naturalWidth) {
        ctx.drawImage(im, Math.round(d.x), Math.round(d.y));
      }
      if (player && Math.abs(player.x - (d.x + 16)) < 42) {
        ctx.font = "bold 8px monospace";
        ctx.textAlign = "center";
        ctx.fillStyle = d.locked ? "#de6c30" : "#54d2e0";
        ctx.fillText(d.label, Math.round(d.x + 16), Math.round(d.y - 6));
        ctx.textAlign = "left";
      }
    }
    for (const ob of this.items) {
      const im = this.imgs[ob.kind];
      if (!im || !im.complete || !im.naturalWidth) continue;
      if (ob.kind === "ladder" || ob.kind === "rope") {
        // Tile vertically to match ob.h cleanly!
        for (let oy = 0; oy < ob.h; oy += im.height) {
          const drawH = Math.min(im.height, ob.h - oy);
          ctx.drawImage(im, 0, 0, im.width, drawH, Math.round(ob.x), Math.round(ob.y + oy), im.width, drawH);
        }
      } else {
        ctx.drawImage(im, Math.round(ob.x), Math.round(ob.y));
      }
    }
  }
}
