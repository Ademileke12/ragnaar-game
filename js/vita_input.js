// RAGNAAR — DualShock 4 (PS4), Xbox, Standard Gamepad & PS Vita Input Mapper
// Standard HTML5 Gamepad Mapping (PS4 DualShock 4 / Xbox / PS Vita):
//   D-Pad / Left Stick : Move & Climb Ladders/Ropes (ArrowLeft/Right/Up/Down)
//   Cross (X) / A      : Jump & Continue Cutscene (Space)
//   Square ([]) / X    : 3-Hit X-Axe Combo (KeyJ)
//   Triangle (/\) / Y  : Heavy Lightning Slam (KeyH) & Open Door (KeyE)
//   Circle (O) / B     : Dodge Roll (ShiftLeft)
//   L1 / LB            : Shield Block (+ Square = Shield Bash) (KeyK)
//   R1 / RB            : Pickaxe Throw & Recall (KeyL)
//   L2 / LT            : Whirlwind Axe Tempest (KeyU)
//   R2 / RT            : Odin's Ground Tremor Wave (KeyI)
//   Options / Start    : Pause / Resume (Escape)

export const VITA_BUTTON_MAP = [
  { vita: "D-Pad / L-Stick", action: "Move & Climb" },
  { vita: "Cross (✕)",       action: "Jump / Continue" },
  { vita: "Square (□)",      action: "3-Hit Combo" },
  { vita: "Triangle (△)",    action: "Lightning Slam / Door" },
  { vita: "Circle (○)",      action: "Dodge Roll" },
  { vita: "L1 / R1",         action: "Block / Pickaxe" },
  { vita: "L2 / R2",         action: "Whirlwind / Odin Tremor" },
  { vita: "Options (Start)", action: "Pause / Resume" },
];

export class VitaInput {
  constructor() {
    this.prevPad = {};
    this.touchKeys = {};
    this.prevTouch = {};
  }

  setTouch(code, down) {
    this.touchKeys[code] = down;
  }

  poll(keys, justPressed) {
    // 1. Poll Touch Overlay
    for (const [code, down] of Object.entries(this.touchKeys)) {
      if (down && !this.prevTouch[code]) justPressed[code] = true;
      keys[code] = down;
      this.prevTouch[code] = down;
    }

    // 2. Poll HTML5 Gamepad API (scan all slots for PS4 DualShock 4 / Xbox / Vita)
    const pads = navigator.getGamepads ? Array.from(navigator.getGamepads()).filter(Boolean) : [];
    const pad = pads.find(p => p.connected) || pads[0];
    if (!pad) return;

    const btn = (i) => Boolean(pad.buttons[i] && (pad.buttons[i].pressed || pad.buttons[i].value > 0.35));
    const axX = pad.axes[0] || 0;
    const axY = pad.axes[1] || 0;

    const mapped = {
      ArrowLeft:  btn(14) || axX < -0.35,
      ArrowRight: btn(15) || axX > 0.35,
      ArrowUp:    btn(12) || axY < -0.35,
      ArrowDown:  btn(13) || axY > 0.35,
      Space:      btn(0),           // Cross (X) / A -> Jump
      ShiftLeft:  btn(1),           // Circle (O) / B -> Dodge Roll
      KeyJ:       btn(2),           // Square ([]) / X -> 3-Hit Combo
      KeyH:       btn(3),           // Triangle (/\) / Y -> Lightning Slam
      KeyE:       btn(3),           // Triangle (/\) / Y -> Open Door
      KeyK:       btn(4),           // L1 / LB -> Block (+ Square = Bash)
      KeyL:       btn(5),           // R1 / RB -> Pickaxe Throw & Recall
      KeyU:       btn(6) || btn(8), // L2 / LT (or Select) -> Whirlwind
      KeyI:       btn(7),           // R2 / RT -> Odin's Tremor Wave
      Escape:     btn(9),           // Options / Start -> Pause
    };

    for (const [code, down] of Object.entries(mapped)) {
      if (down && !this.prevPad[code]) justPressed[code] = true;
      if (down) keys[code] = true;
      else if (this.prevPad[code] && !this.touchKeys[code]) keys[code] = false;
      this.prevPad[code] = down;
    }
  }
}
