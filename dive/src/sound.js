// The machinery, regulator, cries and spatial bearings are synthesized locally.
export class Hydrophone {
  constructor() {
    this.on = false;
    this.lastBreath = 0;
    this.lastBeat = 0;
    this.lastSong = 0;
    this.lastValve = 0;
  }
  open(on) {
    if (on && !this.a) {
      try {
        this.a = new AudioContext();
      } catch {
        return;
      }
      const a = this.a;
      this.bus = a.createGain();
      this.bus.gain.value = 0;
      this.bus.connect(a.destination);
      this.noise = a.createBuffer(1, a.sampleRate * 4, a.sampleRate);
      let acc = 0,
        data = this.noise.getChannelData(0);
      for (let i = 0; i < data.length; i++) {
        acc = acc * 0.944 + (Math.random() * 2 - 1) * 0.19;
        data[i] = acc;
      }
      const src = a.createBufferSource();
      src.buffer = this.noise;
      src.loop = true;
      const filter = a.createBiquadFilter();
      filter.frequency.value = 255;
      const water = a.createGain();
      water.gain.value = 0.04;
      src.connect(filter).connect(water).connect(this.bus);
      src.start();
      for (const [freq, gain] of [
        [46, 0.031],
        [69, 0.028],
        [94.1, 0.017],
        [139, 0.01],
      ]) {
        const wave = a.createOscillator();
        wave.frequency.value = freq;
        const g = a.createGain();
        g.gain.value = gain;
        wave.connect(g).connect(this.bus);
        wave.start();
      }
    }
    if (!this.a) return;
    this.on = on;
    if (on) this.a.resume();
    this.bus.gain.setTargetAtTime(on ? 0.32 : 0, this.a.currentTime, 0.05);
  }
  tone(f, to, d, vol, attack = 0.009, delay = 0, pan = 0, noisy = false) {
    if (!this.on || document.hidden) return;
    const a = this.a,
      t = a.currentTime + delay;
    const src = noisy ? a.createBufferSource() : a.createOscillator(),
      g = a.createGain(),
      p = a.createStereoPanner();
    let filter;
    if (noisy) {
      src.buffer = this.noise;
      filter = a.createBiquadFilter();
      filter.type = 'bandpass';
      filter.Q.value = 1.08;
      src.connect(filter);
    }
    let node = filter || src;
    node.frequency.setValueAtTime(f, t);
    node.frequency.exponentialRampToValueAtTime(to, t + d);
    p.pan.value = pan;
    g.gain.setValueAtTime(0.0001, t);
    g.gain.linearRampToValueAtTime(vol, t + attack);
    g.gain.exponentialRampToValueAtTime(0.0001, t + d);
    node.connect(g).connect(p).connect(this.bus);
    src.onended = () => {
      src.disconnect();
      filter?.disconnect();
      g.disconnect();
      p.disconnect();
    };
    src.start(t);
    src.stop(t + d + 0.02);
  }
  pipe(n) {
    const f = [255, 307, 383][n];
    [1, 2, 3, 4].forEach((m, i) =>
      this.tone(f * m, f * m * 1.003, 2.3, [0.19, 0.053, 0.036, 0.011][i], 0.12),
    );
    this.tone(2170, 640, 1.1, 0.053, 0.084, 0, 0, true);
  }
  cue(k, n = 0) {
    switch (k) {
      case 'survey':
        this.tone(440, 659, 0.38, 0.073);
        this.tone(659, 988, 0.62, 0.064, 0.018, 0.18);
        break;
      case 'dissolve':
      case 'strike':
      case 'beam':
        this.tone(1480, 136, 0.44, 0.21, 0.015);
        this.tone(348, 52, 0.71, 0.28);
        this.tone(4000, 367, 0.34, 0.49, 0.018, 0, 0.23, true);
        if (k !== 'beam') this.tone(251, 66, 1.6, 0.6, 0.11, 0.17, -0.12, true);
        if (k === 'dissolve') {
          this.tone(154, 42, 1.91, 0.22, 0.06, 0.16);
          this.tone(560, 76, 1.46, 0.076, 0.19, 0.24);
        }
        break;
      case 'whale':
        this.tone(156, 72, 5.3, 0.105, 1.34, 0, -0.5);
        this.tone(319, 151, 5.9, 0.044, 1, 0.4, -0.48);
        break;
      case 'plea':
        // Three increasingly close blows on the other side of the glass.
        for (const t of [0, 0.41, 0.66]) {
          this.tone(322, 86, 0.21, 0.25, 0.004, t, 0.3);
          this.tone(1280, 408, 0.22, 0.34, 0.005, t, 0.3, true);
          this.tone(908, 869, 0.39, 0.043, 0.006, t, 0.3);
        }
        break;
      case 'inhale':
        this.tone(214, 746, 0.19, 0.18, 0.009, 0, n * 0.32);
        this.tone(580, 1830, 0.75, 0.51, 0.18, 0.06, 0, true);
        this.tone(118, 97, 0.96, 0.12, 0.13, 0.17);
        break;
      case 'release':
      case 'flood':
        if (k === 'release') {
          this.tone(135, 407, 0.28, 0.23, 0.015, 0.04, -0.58);
          this.tone(174, 523, 0.26, 0.22, 0.015, 0.36, 0.58);
        }
        this.tone(1130, 182, 1.47, 0.58, 0.09, 0.34, 0.28, true);
        this.tone(159, 67, 1.22, 0.16, 0.078, 0.38, 0.28);
        this.tone(170, 31, 2, 0.5, 0.02);
        this.tone(2350, 161, 2.3, 0.6, 0.17, 0, 0.32, true);
        this.tone(581, 253, 3.4, 0.12, 0.43, 0.21, 0.21);
        this.tone(296, 130, 4, 0.08, 0.5, 0.18, -0.21);
        break;
      case 'record':
        this.tone(2900, 141, 2, 0.36, 0.016, 0, 0.37, true);
        this.tone(243, 94, 0.11, 0.24, 0.004);
        break;
      case 'eclipse':
        this.tone(84, 25, 10, 0.26, 1.67);
        this.tone(480, 52, 9, 0.39, 2, -0, 0.36, true);
        this.tone(210, 76, 7, 0.081, 1.6, 0.25, -0.43);
        break;
      case 'vent':
        this.tone(1900, 240, 3.7, 0.72, 0.06, 0, 0.21, true);
        break;
      case 'tone':
        this.pipe(n);
        break;
      case 'clear':
      case 'done':
        for (const t of [0, 0.32]) this.tone(161, 56, 0.51, 0.41 - t * 0.5, 0.009, t);
        this.tone(1510, 264, 2.21, 0.42, 0.11, 0.03, 0, true);
        break;
      case 'knock':
        for (let t of [0, 0.37]) {
          this.tone(240, 71, 0.26, 0.25, 0.003, t, -0.35);
          this.tone(650, 134, 0.24, 0.34, 0.002, t, -0.4, true);
        }
        break;
      case 'pulse':
        for (let i = 0; i < 4; i++)
          this.tone(781, 773, 1.86, 0.13 / (1 + i), 0.021, i * 0.37, i % 2 ? 0.43 : -0.36);
        break;
      case 'danger':
        this.tone(81, 31, 3.6, 0.37, 0.34);
        this.tone(327, 54, 3.4, 0.46, 0.37, 0.04, 0.07, true);
        break;
      case 'death':
      case 'hit':
      case 'miss':
        this.tone(390, 36, 0.76, 0.7, 0.003, 0, 0, true);
        this.tone(142, 30, 1.75, 0.35);
        break;
      case 'low':
        this.tone(390, 343, 0.52, 0.18);
        this.tone(390, 343, 0.52, 0.15, 0.01, 0.32);
        break;
      default:
        this.tone(180, 92, 0.08, 0.089, 0.003);
        this.tone(1610, 380, 0.09, 0.14, 0.004, 0, 0, true);
    }
  }
  update(s) {
    if (!this.on) return;
    const t = this.a.currentTime;
    if (s.cruise > 0.24 && t > (this.fin || 0)) {
      this.fin = t + 0.91 - s.cruise * 0.31;
      this.finSide = this.finSide === 1 ? -1 : 1;
      this.tone(275 + 360 * s.cruise, 125, 0.96, 0.29 * s.cruise, 0.19, 0, this.finSide * 0.51, true);
    }
    if (s.transfer && t > this.lastValve) {
      this.lastValve = t + 0.42;
      this.tone(1200, 390, 0.84, 0.32, 0.17, 0, -0.22, true);
    }
    if (t > this.lastBreath) {
      const heavy = s.air < 19 || s.mode === 'Burst';
      this.lastBreath = t + (heavy ? 2.36 : 4.32);
      this.tone(327, 1510, 1.87, 0.26, 0.48, 0, -0.05, true);
      this.tone(811, 129, heavy ? 1.32 : 2.16, 0.26, 0.25, heavy ? 1 : 1.71, 0.13, true);
      for (let i = 0; i < 6; i++)
        this.tone(226 + i * 22, 580 + i * 12, 0.15, 0.041, 0.018, (heavy ? 1 : 1.71) + i * 0.096, 0.14);
    }
    if (s.panic > 0.12 && t > this.lastBeat) {
      this.lastBeat = t + 1.18 - s.panic * 0.73;
      this.tone(87, 39, 0.32, 0.27);
      this.tone(72, 32, 0.24, 0.19, 0.008, 0.21);
      const h = s.hunters.find((h) => h.hp && !h.dormant && h.alert);
      if (h) {
        const pan = Math.sin(Math.atan2(h.p.x - s.p.x, s.p.z - h.p.z) - s.yaw);
        this.tone(190, 67, 0.84, s.panic * 0.47, 0.19, 0, pan, true);
      }
    }
    if (t > this.lastSong) {
      this.lastSong = t + 11 + Math.random() * 14;
      const f = 140 + Math.random() * 95;
      this.tone(f, f * 0.51, 6, 0.054, 1.77, 0.11, -0.56);
      this.tone(f * 1.035, f * 0.7, 5, 0.037, 1.36, 1.12, 0.41);
    }
  }
}
