// RAGNAAR — Full 16x16 Grid Tilemap Worlds (Hills, Slopes, Bridges, Caves, Ceilings, Water & Boats)
// Tile IDs: 0=Air, 1=TopGround, 2=SubDirt, 3=OneWayBridge, 4=SolidWall/Ceiling,
//           5=SlopeUp(/), 6=SlopeDown(\), 7=WaterTop, 8=WaterDeep, 9=InteriorBackWall

const ROWS = 20; // 20 * 16 = 320px tall world for true vertical exploration!

function createGrid(cols) {
  return Array.from({ length: ROWS }, () => Array(cols).fill(0));
}

function setGroundSpan(g, c0, c1, topRow) {
  for (let c = Math.max(0, c0); c <= Math.min(g[0].length - 1, c1); c++) {
    g[topRow][c] = 1;
    for (let r = topRow + 1; r < ROWS; r++) g[r][c] = 2;
  }
}

function setSlopeUp(g, startCol, baseTopRow, steps) {
  // Climbs up-right by `steps` tiles
  for (let i = 0; i < steps; i++) {
    const c = startCol + i;
    const r = baseTopRow - 1 - i;
    g[r][c] = 5;
    for (let rr = r + 1; rr < ROWS; rr++) g[rr][c] = 2;
  }
}

function setSlopeDown(g, startCol, highTopRow, steps) {
  // Descends down-right by `steps` tiles
  for (let i = 0; i < steps; i++) {
    const c = startCol + i;
    const r = highTopRow + i;
    g[r][c] = 6;
    for (let rr = r + 1; rr < ROWS; rr++) g[rr][c] = 2;
  }
}

function setWaterSpan(g, c0, c1, surfRow) {
  for (let c = c0; c <= c1; c++) {
    for (let r = 0; r < surfRow; r++) if (g[r][c] === 1 || g[r][c] === 2) g[r][c] = 0;
    g[surfRow][c] = 7;
    for (let r = surfRow + 1; r < ROWS; r++) g[r][c] = 8;
  }
}

function setBridge(g, c0, c1, row) {
  for (let c = c0; c <= c1; c++) g[row][c] = 3;
}

function setInteriorRoom(g, c0, c1, ceilRow, floorRow, decor) {
  for (let c = c0; c <= c1; c++) {
    g[ceilRow][c] = 4;
    for (let r = ceilRow + 1; r < floorRow; r++) g[r][c] = 9;
  }
  for (let c = c0 + 3; c <= c1 - 3; c += 6) {
    decor.push({ kind: "torch_wall", x: c * 16, y: (ceilRow + 2) * 16 });
  }
}

export const WORLD_MAPS = [
  // =========================================================================
  // WORLD 1: VIKING FISHING VILLAGE (Hills, Longhouses, Timber Bridges, River, Docks)
  // =========================================================================
  {
    id: "viking_village",
    name: "1. Viking Fishing Village",
    biome: "fjord",
    tileset: "fjord",
    worldW: 160 * 16,
    worldH: ROWS * 16,
    spawnX: 80,
    spawnY: 16 * 16,
    particle: { color: "#ece7df", vy: 26 },
    cutscene: "Dawn breaks over the Viking fishing village. Climb the snow-covered hills, cross the timber bridge over the icy river, and fight your way to the docks.",
    buildGrid() {
      const cols = 160;
      const g = createGrid(cols);
      const decor = [];

      // Zone 1 (0..32): Village square with Longhouse & Pines (floor row 16 -> y=256)
      setGroundSpan(g, 0, 32, 16);
      decor.push({ kind: "pine_tree", x: 12, y: 16 * 16 - 64 });
      decor.push({ kind: "longhouse", x: 110, y: 16 * 16 - 64 });
      decor.push({ kind: "pine_tree", x: 240, y: 16 * 16 - 64 });
      decor.push({ kind: "longhouse", x: 320, y: 16 * 16 - 64 });

      // Zone 2 (33..55): Hill climb up to Row 13 + Watchtower Loft!
      setSlopeUp(g, 33, 16, 3);       // cols 33..35 rise to row 13
      setGroundSpan(g, 36, 54, 13);   // elevated ridge (y=208)
      setBridge(g, 41, 49, 9);        // upper secret loft (y=144) reached via ladder!
      decor.push({ kind: "pine_tree", x: 37 * 16, y: 13 * 16 - 64 });
      decor.push({ kind: "pine_tree", x: 51 * 16, y: 13 * 16 - 64 });
      setSlopeDown(g, 55, 13, 3);     // cols 55..57 descend back to row 16

      // Zone 3 (58..82): Icy River Canyon with wooden bridge & lower stones!
      setGroundSpan(g, 58, 63, 16);
      setWaterSpan(g, 64, 77, 17);    // river water at row 17 (y=272)
      setBridge(g, 64, 77, 15);       // high timber bridge across river (y=240)
      setGroundSpan(g, 78, 92, 16);
      decor.push({ kind: "longhouse", x: 81 * 16, y: 16 * 16 - 64 });

      // Zone 4 (93..122): Covered Smuggler's Hall (real ceiling + interior back-wall + torches!)
      setGroundSpan(g, 93, 122, 16);
      setInteriorRoom(g, 96, 118, 10, 16, decor);
      setBridge(g, 102, 112, 13);     // interior balcony walkway!

      // Zone 5 (123..159): Harbor Docks, Moored Longship & Portal Arch
      setGroundSpan(g, 123, 133, 16);
      setWaterSpan(g, 134, 149, 17);  // harbor water with docked longship!
      setBridge(g, 134, 137, 16);     // wooden pier lip
      setGroundSpan(g, 150, 159, 16);
      decor.push({ kind: "rune_pillar", x: 152 * 16, y: 16 * 16 - 64 });

      return { grid: g, decor };
    },
    waves: [
      { triggerX: 240,  enemies: ["raider_grunt", "wolf"] },
      { triggerX: 600,  enemies: ["raider_grunt", "archer"] },
      { triggerX: 1120, enemies: ["shield_wall", "raider_grunt"] },
      { triggerX: 1640, enemies: ["berserker", "archer"] },
    ],
    stairs:  [{ x: 18 * 16, y: 16 * 16 - 48 }],
    ladders: [{ x: 42 * 16, y: 9 * 16, h: 64 }, { x: 103 * 16, y: 13 * 16, h: 48 }],
    ropes:   [],
    boats:   [{ x: 137 * 16, y: 17 * 16 - 52, kind: "docked", vx: 0 }],
    keys:    [{ x: 46 * 16, y: 8 * 16, id: "fjord_key" }],
    potions: [{ x: 44 * 16, y: 8 * 16, heal: 25 }, { x: 107 * 16, y: 12 * 16, heal: 30 }],
    crates:  [{ x: 25 * 16, y: 16 * 16 - 24 }, { x: 84 * 16, y: 16 * 16 - 24 }, { x: 115 * 16, y: 16 * 16 - 24 }],
    hazards: [{ x: 48 * 16, y: 13 * 16 - 16, kind: "spikes" }, { x: 108 * 16, y: 16 * 16 - 28, kind: "brazier" }],
    doors:   [{ x: 155 * 16, y: 16 * 16 - 56, toMap: 1, spawnX: 80, locked: false, label: "TO FROZEN FJORD (E)" }],
  },

  // =========================================================================
  // WORLD 2: FROZEN FJORD (Glacial Caverns, Ice Floes, Wrecked Ship & Sea Key)
  // =========================================================================
  {
    id: "frozen_fjord",
    name: "2. Frozen Fjord",
    biome: "ice_cave",
    tileset: "ice_cave",
    worldW: 160 * 16,
    worldH: ROWS * 16,
    spawnX: 80,
    spawnY: 16 * 16,
    particle: { color: "#54d2e0", vy: 30 },
    cutscene: "Ice floes drift between sheer glacial cliffs. Venture through the Ice Cavern to claim the Sea Key and unseal the ship gate!",
    buildGrid() {
      const cols = 160;
      const g = createGrid(cols);
      const decor = [];

      // Shore + Return Gate
      setGroundSpan(g, 0, 22, 16);
      decor.push({ kind: "rune_pillar", x: 12 * 16, y: 16 * 16 - 64 });

      // Ice Floe Stepping Islands across glacial water!
      setWaterSpan(g, 23, 56, 17);
      setGroundSpan(g, 26, 33, 15);
      setGroundSpan(g, 38, 45, 14);
      setGroundSpan(g, 49, 54, 15);

      // Enclosed Glacial Cavern (with ceiling, back-wall, upper ice bridge & torches!)
      setGroundSpan(g, 57, 108, 16);
      setInteriorRoom(g, 60, 104, 8, 16, decor);
      setSlopeUp(g, 68, 16, 2);
      setGroundSpan(g, 70, 82, 14);
      setSlopeDown(g, 83, 14, 2);
      setBridge(g, 72, 92, 11); // high ice catwalk holding Sea Key!

      // Frozen Shipwreck Bay
      setWaterSpan(g, 109, 144, 17);
      setGroundSpan(g, 122, 130, 15);
      setGroundSpan(g, 145, 159, 16);
      decor.push({ kind: "rune_pillar", x: 149 * 16, y: 16 * 16 - 64 });
      return { grid: g, decor };
    },
    waves: [
      { triggerX: 280,  enemies: ["wolf", "raider_grunt"] },
      { triggerX: 980,  enemies: ["shield_wall", "archer"] },
      { triggerX: 1520, enemies: ["berserker", "draugr"] },
      { triggerX: 2150, enemies: ["frost_giant"] },
    ],
    stairs:  [],
    ladders: [{ x: 73 * 16, y: 11 * 16, h: 48 }],
    ropes:   [{ x: 91 * 16, y: 11 * 16, h: 80 }],
    boats:   [{ x: 111 * 16, y: 17 * 16 - 50, kind: "wrecked", vx: 0 }, { x: 132 * 16, y: 17 * 16 - 52, kind: "docked", vx: 0 }],
    keys:    [{ x: 82 * 16, y: 10 * 16, id: "sea_key" }],
    potions: [{ x: 41 * 16, y: 13 * 16, heal: 25 }, { x: 78 * 16, y: 10 * 16, heal: 35 }],
    crates:  [{ x: 64 * 16, y: 16 * 16 - 24 }, { x: 98 * 16, y: 16 * 16 - 24 }],
    hazards: [{ x: 75 * 16, y: 14 * 16 - 16, kind: "spikes" }, { x: 126 * 16, y: 15 * 16 - 16, kind: "spikes" }],
    doors:   [
      { x: 3 * 16,   y: 16 * 16 - 56, toMap: 0, spawnX: 151 * 16, locked: false, label: "BACK TO VILLAGE (E)" },
      { x: 154 * 16, y: 16 * 16 - 56, toMap: 2, spawnX: 80,       locked: true,  keyId: "sea_key", label: "SAIL TO OPEN SEA (E)" }
    ],
  },

  // =========================================================================
  // WORLD 3: OPEN-SEA LONGSHIP ARMADA (Rocking Ships, Rigging, Sea Stacks)
  // =========================================================================
  {
    id: "open_sea",
    name: "3. Open-Sea Ship Deck",
    biome: "fjord",
    tileset: "fjord",
    worldW: 150 * 16,
    worldH: ROWS * 16,
    spawnX: 80,
    spawnY: 15 * 16,
    particle: { color: "#ece7df", vy: 34 },
    cutscene: "Stormy waves pound the Viking armada! Leap from deck to deck across rocking longships, climb ship rigging, and storm the fortress cliffs.",
    buildGrid() {
      const cols = 150;
      const g = createGrid(cols);
      const decor = [];

      // Starting Pier
      setGroundSpan(g, 0, 14, 15);
      // Open Sea Water across cols 15..134 with rocky islets & overhead rigging walkways!
      setWaterSpan(g, 15, 134, 17);
      setBridge(g, 16, 36, 15);  // flagship deck 1
      setBridge(g, 22, 30, 11);  // mast crow's nest 1
      setGroundSpan(g, 52, 60, 15); // sea stack rock
      setBridge(g, 66, 86, 15);  // flagship deck 2
      setBridge(g, 72, 80, 11);  // mast crow's nest 2
      setGroundSpan(g, 102, 110, 14); // sea stack cliff
      // Landing Cliff
      setGroundSpan(g, 135, 149, 15);
      decor.push({ kind: "rune_pillar", x: 138 * 16, y: 15 * 16 - 64 });
      return { grid: g, decor };
    },
    waves: [
      { triggerX: 280,  enemies: ["raider_grunt", "archer"] },
      { triggerX: 980,  enemies: ["berserker", "shield_wall"] },
      { triggerX: 1620, enemies: ["raider_grunt", "berserker", "archer"] },
    ],
    stairs:  [],
    ladders: [],
    ropes:   [{ x: 26 * 16, y: 11 * 16, h: 64 }, { x: 76 * 16, y: 11 * 16, h: 64 }],
    boats:   [
      { x: 38 * 16,  y: 17 * 16 - 52, kind: "sailing", vx: 16 },
      { x: 88 * 16,  y: 17 * 16 - 50, kind: "wrecked", vx: 0 },
      { x: 114 * 16, y: 17 * 16 - 52, kind: "sailing", vx: 18 },
    ],
    keys:    [],
    potions: [{ x: 26 * 16, y: 10 * 16, heal: 30 }, { x: 76 * 16, y: 10 * 16, heal: 35 }],
    crates:  [{ x: 32 * 16, y: 15 * 16 - 24 }, { x: 82 * 16, y: 15 * 16 - 24 }],
    hazards: [{ x: 56 * 16, y: 15 * 16 - 28, kind: "brazier" }],
    doors:   [
      { x: 3 * 16,   y: 15 * 16 - 56, toMap: 1, spawnX: 150 * 16, locked: false, label: "BACK TO FJORD (E)" },
      { x: 144 * 16, y: 15 * 16 - 56, toMap: 3, spawnX: 80,       locked: false, label: "LAND AT FORTRESS (E)" }
    ],
  },

  // =========================================================================
  // WORLD 4: STONE FORTRESS & BURIAL BARROW (Multi-Floor Dungeon & Catacombs)
  // =========================================================================
  {
    id: "stone_fortress",
    name: "4. Stone Fortress & Barrow",
    biome: "forest",
    tileset: "forest",
    worldW: 160 * 16,
    worldH: ROWS * 16,
    spawnX: 80,
    spawnY: 16 * 16,
    particle: { color: "#669e66", vy: 20 },
    cutscene: "Mossy battlements hide a sunken Draugr barrow. Descend into the torchlit crypts, find the Great Hall Key, and survive the fortress gauntlet.",
    buildGrid() {
      const cols = 160;
      const g = createGrid(cols);
      const decor = [];

      // Forest Approach
      setGroundSpan(g, 0, 26, 16);
      decor.push({ kind: "pine_tree", x: 10 * 16, y: 16 * 16 - 64 });
      decor.push({ kind: "pine_tree", x: 20 * 16, y: 16 * 16 - 64 });

      // Outer Stone Fortress Rampart (Two-story enclosed keep!)
      setGroundSpan(g, 27, 74, 16);
      setInteriorRoom(g, 30, 70, 7, 16, decor);
      setBridge(g, 34, 66, 12); // second floor battlements!
      decor.push({ kind: "rune_pillar", x: 48 * 16, y: 16 * 16 - 64 });

      // Sunken Crypt Valley (descend slopes down to row 18, then climb back up!)
      setSlopeDown(g, 75, 16, 2);
      setGroundSpan(g, 77, 118, 18);
      setInteriorRoom(g, 78, 116, 10, 18, decor);
      setBridge(g, 88, 106, 14); // crypt treasure ledge!
      setSlopeUp(g, 119, 18, 2);

      // Citadel Gate Courtyard
      setGroundSpan(g, 121, 159, 16);
      decor.push({ kind: "rune_pillar", x: 132 * 16, y: 16 * 16 - 64 });
      decor.push({ kind: "rune_pillar", x: 148 * 16, y: 16 * 16 - 64 });
      return { grid: g, decor };
    },
    waves: [
      { triggerX: 320,  enemies: ["draugr", "archer"] },
      { triggerX: 820,  enemies: ["shield_wall", "draugr"] },
      { triggerX: 1360, enemies: ["berserker", "draugr", "archer"] },
      { triggerX: 2040, enemies: ["frost_giant"] },
    ],
    stairs:  [{ x: 38 * 16, y: 16 * 16 - 48 }, { x: 82 * 16, y: 18 * 16 - 48 }],
    ladders: [{ x: 62 * 16, y: 12 * 16, h: 64 }, { x: 102 * 16, y: 14 * 16, h: 64 }],
    ropes:   [],
    boats:   [],
    keys:    [{ x: 96 * 16, y: 13 * 16, id: "hall_key" }],
    potions: [{ x: 50 * 16, y: 11 * 16, heal: 30 }, { x: 92 * 16, y: 13 * 16, heal: 40 }],
    crates:  [{ x: 44 * 16, y: 16 * 16 - 24 }, { x: 110 * 16, y: 18 * 16 - 24 }],
    hazards: [{ x: 56 * 16, y: 16 * 16 - 28, kind: "brazier" }, { x: 95 * 16, y: 18 * 16 - 16, kind: "spikes" }],
    doors:   [
      { x: 3 * 16,   y: 16 * 16 - 56, toMap: 2, spawnX: 140 * 16, locked: false, label: "BACK TO SEA (E)" },
      { x: 154 * 16, y: 16 * 16 - 56, toMap: 4, spawnX: 80,       locked: true,  keyId: "hall_key", label: "ENTER GREAT HALL (E)" }
    ],
  },

  // =========================================================================
  // WORLD 5: VALHALLA GREAT HALL (Grand Boss Arena with Balconies & Fire Pits)
  // =========================================================================
  {
    id: "boss_arena",
    name: "5. Valhalla Great Hall",
    biome: "valhalla",
    tileset: "valhalla",
    worldW: 96 * 16,
    worldH: ROWS * 16,
    spawnX: 80,
    spawnY: 16 * 16,
    particle: { color: "#daa848", vy: -18 },
    cutscene: "Golden torches roar along the colonnade of Valhalla's Great Hall. Defeat the Dragon-Helm Jarl to claim the Nordic Crown!",
    buildGrid() {
      const cols = 96;
      const g = createGrid(cols);
      const decor = [];

      setGroundSpan(g, 0, 95, 16);
      setInteriorRoom(g, 2, 93, 6, 16, decor);
      // Raised Royal Dais in the center + Twin Upper Balconies
      setSlopeUp(g, 34, 16, 2);
      setGroundSpan(g, 36, 62, 14);
      setSlopeDown(g, 63, 14, 2);
      setBridge(g, 18, 30, 11);
      setBridge(g, 68, 80, 11);
      decor.push({ kind: "rune_pillar", x: 14 * 16, y: 16 * 16 - 64 });
      decor.push({ kind: "rune_pillar", x: 48 * 16, y: 14 * 16 - 64 });
      decor.push({ kind: "rune_pillar", x: 82 * 16, y: 16 * 16 - 64 });
      return { grid: g, decor };
    },
    waves: [
      { triggerX: 280, enemies: ["berserker", "shield_wall"] },
      { triggerX: 620, enemies: ["dragon_jarl"] },
    ],
    stairs:  [],
    ladders: [{ x: 20 * 16, y: 11 * 16, h: 80 }, { x: 76 * 16, y: 11 * 16, h: 80 }],
    ropes:   [],
    boats:   [],
    keys:    [],
    potions: [{ x: 24 * 16, y: 10 * 16, heal: 45 }, { x: 72 * 16, y: 10 * 16, heal: 45 }],
    crates:  [{ x: 30 * 16, y: 16 * 16 - 24 }, { x: 68 * 16, y: 16 * 16 - 24 }],
    hazards: [{ x: 32 * 16, y: 16 * 16 - 28, kind: "brazier" }, { x: 66 * 16, y: 16 * 16 - 28, kind: "brazier" }],
    doors:   [{ x: 3 * 16, y: 16 * 16 - 56, toMap: 3, spawnX: 150 * 16, locked: false, label: "BACK TO FORTRESS (E)" }],
  },
];
