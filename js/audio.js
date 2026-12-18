// RAGNAAR Stage 6 — 16-Bit Web Audio Chiptune Music & Sound Effects Synthesizer

export class AudioEngine {
  constructor() {
    this.ctx = null;
    this.muted = false;
    this.musicOn = true;
    this.bgmTimer = null;
    this.step = 0;
    // D-minor heroic Nordic chiptune bass + melody notes (Hz)
    this.melody = [293.66, 349.23, 440.0, 523.25, 440.0, 392.0, 349.23, 329.63];
    this.bass   = [146.83, 146.83, 174.61, 174.61, 130.81, 130.81, 164.81, 146.83];
  }

  ensureCtx() {
    if (!this.ctx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (AC) this.ctx = new AC();
    }
    if (this.ctx && this.ctx.state === "suspended") {
      this.ctx.resume().catch(() => {});
    }
  }

  tone(freq, dur = 0.08, type = "square", vol = 0.08, slideTo = null) {
    if (this.muted) return;
    this.ensureCtx();
    if (!this.ctx) return;
    const now = this.ctx.currentTime;
    const osc = this.ctx.createOscillator();
    const gain = this.ctx.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(freq, now);
    if (slideTo) osc.frequency.exponentialRampToValueAtTime(Math.max(20, slideTo), now + dur);
    gain.gain.setValueAtTime(vol, now);
    gain.gain.exponentialRampToValueAtTime(0.001, now + dur);
    osc.connect(gain);
    gain.connect(this.ctx.destination);
    osc.start(now);
    osc.stop(now + dur);
  }

  playSwing()   { this.tone(320, 0.09, "triangle", 0.09, 110); }
  playHit()     { this.tone(150, 0.10, "sawtooth", 0.11, 55); }
  playSlam()    { this.tone(220, 0.24, "sawtooth", 0.14, 38); this.tone(660, 0.14, "square", 0.06, 180); }
  playBlock()   { this.tone(540, 0.08, "square", 0.08, 360); }
  playThrow()   { this.tone(440, 0.12, "triangle", 0.07, 680); }
  playGold()    { this.tone(880, 0.06, "square", 0.06); setTimeout(() => this.tone(1174, 0.09, "square", 0.06), 55); }
  playClick()   { this.tone(520, 0.04, "square", 0.05); }

  startMusic() {
    if (this.bgmTimer) return;
    this.bgmTimer = setInterval(() => {
      if (this.muted || !this.musicOn) return;
      const i = this.step % this.melody.length;
      this.tone(this.melody[i], 0.16, "square", 0.03);
      this.tone(this.bass[i],   0.20, "triangle", 0.04);
      this.step++;
    }, 240);
  }

  stopMusic() {
    if (this.bgmTimer) {
      clearInterval(this.bgmTimer);
      this.bgmTimer = null;
    }
  }
}
