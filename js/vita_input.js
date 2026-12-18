// RAGNAAR — PS Vita Input Mapper (Gamepad API + Touch Controls -> Game Keys)
// Exact PS Vita Layout:
//   D-Pad / Left Stick : Move & Climb (ArrowLeft/Right/Up/Down)
//   Cross (X)          : Jump (Space)
//   Square ([])        : 3-Hit Combo (KeyJ)
//   Triangle (/\)      : Heavy Lightning Slam (KeyH) / Open Door (KeyE)
//   Circle (O)         : Dodge Roll (ShiftLeft)
//   L Trigger          : Block / Shield Bash (KeyK)
//   R Trigger          : Pickaxe Throw & Recall (KeyL)
//   Select / Start     : Whirlwind (KeyU) / Pause (Escape)

export const VITA_BUTTON_MAP = [
  { vita: "D-Pad / Stick", action: "Move & Climb" },
  { vita: "Cross (✕)",     action: "Jump" },
  { vita: "Square (□)",    action: "3-Hit Combo" },
  { vita: "Triangle (△)",  action: "Lightning Slam / Door" },
  { vita: "Circle (○)",    action: "Dodge Roll" },
  { vita: "L Trigger",     action: "Block (+□ Bash)" },
  { vita: "R Trigger",     action: "Pickaxe Throw/Recall" },
  { vita: "Select / Start",action: "Whirlwind / Pause" },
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

    // 2. Poll HTML5 Gamepad API (PS Vita / DualShock / Standard)
    const pads = navigator.getGamepads ? navigator.getGamepads() : [];
    const pad = pads && (pads[0] || pads[1]);
    if (!pad) return;

    const btn = (i) => Boolean(pad.buttons[i] && pad.buttons[i].pressed);
    const axX = pad.axes[0] || 0;
    const axY = pad.axes[1] || 0;

    const mapped = {
      ArrowLeft:  btn(14) || axX < -0.35,
      ArrowRight: btn(15) || axX > 0.35,
      ArrowUp:    btn(12) || axY < -0.35,
      ArrowDown:  btn(13) || axY > 0.35,
      Space:      btn(0), // Cross (X)
      ShiftLeft:  btn(1), // Circle (O)
      KeyJ:       btn(2), // Square ([])
      KeyH:       btn(3), // Triangle (/\)
      KeyE:       btn(3), // Triangle (/\) also interacts with doors
      KeyK:       btn(4), // L Trigger
      KeyL:       btn(5), // R Trigger
      KeyU:       btn(8), // Select -> Whirlwind
      Escape:     btn(9), // Start -> Pause
    };

    for (const [code, down] of Object.entries(mapped)) {
      if (down && !this.prevPad[code]) justPressed[code] = true;
      if (down) keys[code] = true;
      else if (this.prevPad[code] && !this.touchKeys[code]) keys[code] = false;
      this.prevPad[code] = down;
    }
  }
}
