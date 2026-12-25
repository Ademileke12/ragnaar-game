// RAGNAAR — 16x16 Grid Tilemap Engine (Hills, Slopes, Bridges, Caves, Ceilings, Water & Decor)

export const TILE = 16;

export class TileMap {
  constructor() {
    this.cols = 0;
    this.rows = 0;
    this.worldW = 2560;
    this.worldH = 320;
    this.grid = [];
    this.decor = [];
    this.biome = "fjord";
    this.time = 0;
    this.tilesets = {};
    this.decorImgs = {};

    ["fjord", "ice_cave", "forest", "valhalla"].forEach((b) => {
      const im = new Image();
      im.src = `assets/stage6/tilesets/tileset_${b}.png`;
      this.tilesets[b] = im;
    });
    ["longhouse", "pine_tree", "torch_wall", "rune_pillar"].forEach((d) => {
      const im = new Image();
      im.src = `assets/stage6/decor/${d}.png`;
      this.decorImgs[d] = im;
    });
  }

  loadFromDef(mapDef) {
    this.biome = mapDef.tileset || mapDef.biome || "fjord";
    if (!this.tilesets[this.biome]) this.biome = "fjord";
    const built = mapDef.buildGrid();
    this.grid = built.grid;
    this.decor = built.decor || [];
    this.rows = this.grid.length;
    this.cols = this.grid[0].length;
    this.worldW = this.cols * TILE;
    this.worldH = this.rows * TILE;
  }

  tileAt(c, r) {
    if (c < 0 || c >= this.cols || r < 0 || r >= this.rows) return 0;
    return this.grid[r][c];
  }

  isSolid(t) {
    return t === 1 || t === 2 || t === 4;
  }

  isWater(t) {
    return t === 7 || t === 8;
  }

  // Exact surface Y at world pixel x for a tile (c, r), or null if no surface
  surfaceYAtTile(c, r, x) {
    const t = this.tileAt(c, r);
    const lx = Math.max(0, Math.min(TILE - 1, x - c * TILE));
    if (t === 1 || t === 2 || t === 3 || t === 4) return r * TILE;
    if (t === 5) return (r + 1) * TILE - lx; // Slope up-right /
    if (t === 6) return r * TILE + lx;       // Slope down-right \
    return null;
  }

  // Find ground surface at x nearest to/below y (for VFX, shadows, spawning)
  getGroundY(x, startY = 0) {
    const c = Math.max(0, Math.min(this.cols - 1, Math.floor(x / TILE)));
    const startR = Math.max(0, Math.floor(startY / TILE));
    for (let r = startR; r < this.rows; r++) {
      const sy = this.surfaceYAtTile(c, r, x);
      if (sy !== null && sy >= startY - 4) return sy;
    }
    return (this.rows - 2) * TILE;
  }

  resolveEntity(ent, prevX, prevY, halfW = 9, height = 38, isPlayer = false) {
    // 1. Horizontal wall check (only check mid/upper body so slopes & step-ups aren't blocked!)
    const colL = Math.floor((ent.x - halfW) / TILE);
    const colR = Math.floor((ent.x + halfW) / TILE);
    const topR = Math.floor((ent.y - height + 4) / TILE);
    const midR = Math.floor((ent.y - 16) / TILE);
    if (ent.x > prevX) {
      for (let r = topR; r <= midR; r++) {
        if (this.isSolid(this.tileAt(colR, r))) {
          ent.x = colR * TILE - halfW - 0.5;
          if (ent.vx > 0) ent.vx = 0;
          break;
        }
      }
    } else if (ent.x < prevX) {
      for (let r = topR; r <= midR; r++) {
        if (this.isSolid(this.tileAt(colL, r))) {
          ent.x = (colL + 1) * TILE + halfW + 0.5;
          if (ent.vx < 0) ent.vx = 0;
          break;
        }
      }
    }

    // Clamp to world width
    ent.x = Math.max(16, Math.min(this.worldW - 16, ent.x));

    if (ent.onLadder) return false;

    // 2. Ceiling collision when moving upward
    const headCol = Math.floor(ent.x / TILE);
    const headRow = Math.floor((ent.y - height) / TILE);
    if (ent.vy < 0 && this.isSolid(this.tileAt(headCol, headRow))) {
      ent.y = (headRow + 1) * TILE + height;
      ent.vy = 0;
    }

    // 3. Floor & Slope landing (check center and slightly inside feet)
    let landed = false;
    const footCol = Math.floor(ent.x / TILE);
    const footRow = Math.floor(ent.y / TILE);

    // Check slopes first at footRow and footRow - 1 (smooth uphill & downhill walking)
    for (let r = Math.max(0, footRow - 1); r <= Math.min(this.rows - 1, footRow + 1); r++) {
      const t = this.tileAt(footCol, r);
      if (t === 5 || t === 6) {
        const sy = this.surfaceYAtTile(footCol, r, ent.x);
        if (ent.vy >= 0 && ent.y >= sy - 10 && prevY <= sy + 14) {
          ent.y = sy;
          ent.vy = 0;
          landed = true;
          break;
        }
      }
    }

    // Check solid ground & one-way bridges
    if (!landed && ent.vy >= 0) {
      for (let r = Math.max(0, footRow - 1); r <= Math.min(this.rows - 1, footRow + 1); r++) {
        const t = this.tileAt(footCol, r);
        if (t === 1 || t === 2 || t === 4 || t === 3) {
          const tileTop = r * TILE;
          // One-way bridges (3) only catch if feet were above or near top
          const tol = (t === 3) ? 8 : 14;
          if (ent.y >= tileTop && prevY <= tileTop + tol) {
            ent.y = tileTop;
            ent.vy = 0;
            landed = true;
            break;
          }
        }
      }
    }

    if (landed) {
      ent.grounded = true;
      if (ent.state === "jump") ent.setState?.("idle");
      if (isPlayer) {
        ent.lastSafeX = ent.x;
        ent.lastSafeY = ent.y;
      }
    } else if (!ent.onStairs && !ent.onBoat) {
      ent.grounded = false;
    }

    // 4. Water / Pit Hazard check
    const curT = this.tileAt(footCol, Math.min(this.rows - 1, Math.floor((ent.y - 4) / TILE)));
    if (this.isWater(curT) || ent.y > this.worldH + 24) {
      return "water";
    }
    return false;
  }

  drawBackLayer(ctx, camX, camY, viewW, viewH, dt = 0) {
    this.time += dt;
    const ts = this.tilesets[this.biome];
    const c0 = Math.max(0, Math.floor(camX / TILE));
    const c1 = Math.min(this.cols - 1, Math.ceil((camX + viewW) / TILE));
    const r0 = Math.max(0, Math.floor(camY / TILE));
    const r1 = Math.min(this.rows - 1, Math.ceil((camY + viewH) / TILE));

    // Pass 1: Interior Back-Walls (Tile 9) drawn behind decor & characters
    if (ts && ts.complete && ts.naturalWidth) {
      for (let r = r0; r <= r1; r++) {
        for (let c = c0; c <= c1; c++) {
          if (this.grid[r][c] === 9) {
            ctx.drawImage(ts, 9 * TILE, 0, TILE, TILE, c * TILE, r * TILE, TILE, TILE);
          }
        }
      }
    }

    // Pass 2: Architectural Decor Props (Longhouses, Pine Trees, Torches, Rune Pillars)
    for (const d of this.decor) {
      const im = this.decorImgs[d.kind];
      if (im && im.complete && im.naturalWidth) {
        if (d.x + im.width < camX - 16 || d.x > camX + viewW + 16) continue;
        ctx.drawImage(im, Math.round(d.x), Math.round(d.y));
        // Torch flame flicker glow
        if (d.kind === "torch_wall" && Math.floor(this.time * 10 + d.x) % 2 === 0) {
          ctx.fillStyle = "rgba(232, 118, 52, 0.25)";
          ctx.fillRect(Math.round(d.x - 2), Math.round(d.y - 2), 20, 14);
        }
      }
    }
  }

  drawTerrain(ctx, camX, camY, viewW, viewH) {
    const ts = this.tilesets[this.biome];
    if (!ts || !ts.complete || !ts.naturalWidth) return;
    const c0 = Math.max(0, Math.floor(camX / TILE));
    const c1 = Math.min(this.cols - 1, Math.ceil((camX + viewW) / TILE));
    const r0 = Math.max(0, Math.floor(camY / TILE));
    const r1 = Math.min(this.rows - 1, Math.ceil((camY + viewH) / TILE));

    for (let r = r0; r <= r1; r++) {
      for (let c = c0; c <= c1; c++) {
        const t = this.grid[r][c];
        if (t === 0 || t === 9) continue;
        const bob = (t === 7) ? Math.round(Math.sin(this.time * 3 + c * 0.7)) : 0;
        ctx.drawImage(ts, t * TILE, 0, TILE, TILE, c * TILE, r * TILE + bob, TILE, TILE);
      }
    }
  }
}
