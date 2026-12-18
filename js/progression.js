// RAGNAAR Stage 4 — Progression, Upgrade Shop, Equipment Comparison & Save/Load (localStorage)

export const SAVE_KEY = "ragnaar_save_v1";

export const UPGRADE_DEFS = {
  hp:       { name: "Vitality (+10 Max HP)",     baseCost: 25,  stepCost: 20, maxLvl: 10, perLvl: "+10 HP" },
  damage:   { name: "Norse Might (+4 DMG)",      baseCost: 30,  stepCost: 25, maxLvl: 10, perLvl: "+4 DMG" },
  stamina:  { name: "Endurance (+15 Stamina)",   baseCost: 20,  stepCost: 15, maxLvl: 8,  perLvl: "+15 STA" },
  pickaxe:  { name: "Pickaxe Mastery (+5 DMG/Spd)", baseCost: 35, stepCost: 25, maxLvl: 8, perLvl: "+5 PKX" },
  shield:   { name: "Shieldcraft (+5% Block)",   baseCost: 25,  stepCost: 20, maxLvl: 6,  perLvl: "+5% BLK" },
};

export const SHOP_GEAR = {
  weapons: [
    { id: "iron_axe",      name: "Iron Axe",      cost: 0,   dmg: 12, rarity: "common" },
    { id: "wooden_club",   name: "Wooden Club",   cost: 15,  dmg: 10, rarity: "common" },
    { id: "short_sword",   name: "Short Sword",   cost: 35,  dmg: 14, rarity: "common" },
    { id: "spear",         name: "Norse Spear",   cost: 55,  dmg: 17, rarity: "rare" },
    { id: "bearded_axe",   name: "Bearded Axe",   cost: 80,  dmg: 20, rarity: "rare" },
    { id: "longsword",     name: "Longsword",     cost: 110, dmg: 23, rarity: "epic" },
    { id: "war_hammer",    name: "War Hammer",    cost: 150, dmg: 28, rarity: "epic" },
    { id: "pickaxe_runic", name: "Runic Pickaxe", cost: 220, dmg: 34, rarity: "legendary" },
  ],
  clothing: [
    { id: "rags",                name: "Peasant Rags",        cost: 0,   def: 0,  hp: 0,  rarity: "common" },
    { id: "leather_tunic",       name: "Leather Tunic",       cost: 30,  def: 2,  hp: 10, rarity: "common" },
    { id: "wool_fur_cloak",      name: "Wool & Fur Cloak",    cost: 60,  def: 4,  hp: 20, rarity: "rare" },
    { id: "chainmail",           name: "Norse Chainmail",     cost: 100, def: 6,  hp: 30, rarity: "epic" },
    { id: "scale_shirt",         name: "Iron Scale Shirt",    cost: 140, def: 8,  hp: 40, rarity: "epic" },
    { id: "berserker_bear_pelt", name: "Berserker Bear-Pelt", cost: 200, def: 10, hp: 60, rarity: "legendary" },
  ],
  helmets: [
    { id: "bare",             name: "Bare Head",        cost: 0,   def: 0, hp: 0,  rarity: "common" },
    { id: "leather_cap",      name: "Leather Cap",      cost: 25,  def: 1, hp: 5,  rarity: "common" },
    { id: "horned",           name: "Horned Helm",      cost: 50,  def: 3, hp: 15, rarity: "rare" },
    { id: "nasal_helm",       name: "Nasal Helm",       cost: 85,  def: 4, hp: 20, rarity: "epic" },
    { id: "full_viking_helm", name: "Full Viking Helm", cost: 140, def: 6, hp: 35, rarity: "legendary" },
  ],
  shields: [
    { id: "wooden_round",   name: "Wooden Round",   cost: 0,   blk: 0.05, rarity: "common" },
    { id: "painted_raven",  name: "Painted Raven",  cost: 40,  blk: 0.10, rarity: "rare" },
    { id: "painted_dragon", name: "Painted Dragon", cost: 75,  blk: 0.14, rarity: "epic" },
    { id: "iron_rimmed",    name: "Iron-Rimmed",    cost: 110, blk: 0.18, rarity: "epic" },
    { id: "runic",          name: "Runic Shield",   cost: 175, blk: 0.24, rarity: "legendary" },
  ],
};

export function defaultProgress() {
  return {
    gold: 40,
    bestWave: 1,
    upgrades: { hp: 0, damage: 0, stamina: 0, pickaxe: 0, shield: 0 },
    owned: {
      weapons: ["iron_axe"],
      clothing: ["rags"],
      helmets: ["bare"],
      shields: ["wooden_round"],
    },
    equipped: {
      weapons: "iron_axe",
      clothing: "rags",
      helmets: "bare",
      shields: "wooden_round",
    },
  };
}

export function loadProgress() {
  try {
    const raw = localStorage.getItem(SAVE_KEY);
    if (!raw) return defaultProgress();
    const parsed = JSON.parse(raw);
    return { ...defaultProgress(), ...parsed };
  } catch {
    return defaultProgress();
  }
}

export function saveProgress(prog) {
  try {
    localStorage.setItem(SAVE_KEY, JSON.stringify(prog));
  } catch {}
}

export function getUpgradeCost(prog, key) {
  const def = UPGRADE_DEFS[key];
  const lvl = prog.upgrades[key] || 0;
  return def.baseCost + lvl * def.stepCost;
}

export function computePlayerStats(prog) {
  const w = SHOP_GEAR.weapons.find(i => i.id === prog.equipped.weapons) || SHOP_GEAR.weapons[0];
  const c = SHOP_GEAR.clothing.find(i => i.id === prog.equipped.clothing) || SHOP_GEAR.clothing[0];
  const h = SHOP_GEAR.helmets.find(i => i.id === prog.equipped.helmets) || SHOP_GEAR.helmets[0];
  const s = SHOP_GEAR.shields.find(i => i.id === prog.equipped.shields) || SHOP_GEAR.shields[0];

  return {
    maxHp: 120 + (prog.upgrades.hp || 0) * 10 + (c.hp || 0) + (h.hp || 0),
    maxStamina: 100 + (prog.upgrades.stamina || 0) * 15,
    weaponDmg: w.dmg + (prog.upgrades.damage || 0) * 4,
    pickaxeDmg: 22 + (prog.upgrades.pickaxe || 0) * 5,
    pickaxeSpeed: 260 + (prog.upgrades.pickaxe || 0) * 20,
    defense: (c.def || 0) + (h.def || 0),
    blockMitigation: Math.min(0.95, 0.75 + (prog.upgrades.shield || 0) * 0.05 + (s.blk || 0)),
  };
}
