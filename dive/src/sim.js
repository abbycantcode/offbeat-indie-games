import { makePulse, fire, updatePulse } from './resonance.js';
import { drift, flood } from './breath.js';
import { Vector3 as V } from 'three';
import { TANK, AIR, RESERVE, districts, radius, rng, clamp, notes, sand } from './districts.js';

const sight = new V(),
  temp = new V(),
  dest = new V(),
  diff = new V();
export function overlap(p, b, r = 0.43) {
  return (
    p.y < b.h + r && p.y > b.base - r && Math.abs(p.x - b.x) < b.w + r && Math.abs(p.z - b.z) < b.l + r
  );
}
function covered(a, b, blocks) {
  const dx = b.x - a.x,
    dz = b.z - a.z,
    dy = b.y - a.y;
  for (const q of blocks) {
    if (
      q.w < 0.8 ||
      Math.abs(a.x - q.x) > Math.abs(dx) + q.w ||
      Math.abs(a.z - q.z) > Math.abs(dz) + q.l
    )
      continue;
    const x1 = (q.x - q.w - a.x) / (dx || 0.00001),
      x2 = (q.x + q.w - a.x) / (dx || 0.00001);
    const z1 = (q.z - q.l - a.z) / (dz || 0.00001),
      z2 = (q.z + q.l - a.z) / (dz || 0.00001);
    const t = Math.max(0, Math.min(x1, x2), Math.min(z1, z2));
    if (
      t < Math.min(1, Math.max(x1, x2), Math.max(z1, z2)) &&
      a.y + dy * t < q.h &&
      a.y + dy * t > q.base
    )
      return true;
  }
  return false;
}
export class Dive {
  constructor(index, notify = () => {}, dice = Math.random) {
    const d = districts[index],
      random = rng(d.seed + 9);
    this.notify = notify;
    this.d = d;
    this.index = index;
    this.p = new V(...d.spawn);
    this.v = new V();
    this.yaw = 0;
    this.pitch = 0.101;
    this.time = 0;
    this.air = 60;
    this.health = 3;
    this.hurt = 0;
    this.invul = 0;
    this.impact = new V();
    this.bank = 0;
    this.stroke = 0;
    this.cruise = 0;
    this.turnV = 0;
    this.tiltV = 0;
    this.mode = 'Drift';
    this.blocks = [];
    this.stage = 0;
    this.charge = 0;
    this.deadline = 0;
    this.end = '';
    this.ping = -100;
    this.origin = this.p.clone();
    this.panic = 0;
    this.noise = 0;
    this.warning = 0;
    this.vent = -100;
    this.bait = this.p.clone();
    this.cache = d.log
      ? { p: new V(...d.log.slice(0, 3)), name: 'Recorder', cache: true, done: false }
      : null;
    this.eclipse = -99;
    this.shadowCenter = new V();
    this.shadowYaw = 0;
    this.code = [];
    this.entered = 0;
    this.pin = null;
    this.homes = d.homes.map(([x, y, z, name, resident]) => ({
      p: new V(x, y, z),
      name,
      resident,
      air: AIR,
      home: true,
      drained: false,
    }));
    this.drained = [];
    this.bubbles = [];
    this.collected = 0;
    this.jobs = d.jobs.map(([type, name, x, y, z, verb, clue]) => ({
      type,
      name,
      p: new V(x, y, z),
      verb,
      clue,
      done: false,
      progress: 0,
      note: Math.floor(dice() * 3),
    }));
    this.jellies = Array.from({ length: d.stings }, (_, i) => {
      const spot = this.jobs[i % (d.jobs.length - 1)].p;
      const base = spot
        .clone()
        .add(new V((random() - 0.5) * 18, random() * 4 - 1, (random() - 0.5) * 18));
      base.y = clamp(base.y, 3.3, 19);
      if (i % 3 === 0) base.lerp(this.jobs[(i + 1) % d.jobs.length].p, 0.44);
      return { base, p: base.clone(), phase: random() * 6.28 };
    });
    this.jellies.push({ base: new V(index % 2 ? 7 : -8, 9.6, 71), p: new V(), phase: 0.63 });
    this.hunters = d.hunters.map(([x, y, z, r, wake = 0], i) => ({
      dormant: wake > 0,
      wake,
      p: new V(x, y, z),
      base: new V(x, y, z),
      dir: new V(0, 0, -1),
      aim: new V(),
      r,
      phase: i * 2 + 1,
      alert: 0,
      retreat: 0,
      stuck: 0,
    }));
    makePulse(this);
  }
  get job() {
    return this.jobs[this.stage];
  }
  get taken() {
    return this.homes.reduce((a, h) => a + AIR - h.air, 0);
  }
  get safe() {
    return this.homes.filter((h) => h.air >= RESERVE - 0.01).length;
  }
  get cycle() {
    return 0.5 + 0.5 * Math.sin(this.time * (2.77 + this.index * 0.37));
  }
  get flow() {
    return (this.d.current || 0) * Math.sin(this.time * 0.53) * (0.5 + 0.5 * Math.cos(this.p.z * 0.073));
  }
  signal(range) {
    for (const h of this.hunters)
      if (h.hp && !h.dormant && h.retreat <= 0 && h.p.distanceTo(this.p) < range) {
        h.aim.copy(this.p);
        h.alert = 9;
      }
  }
  action(key) {
    if (this.end) return;
    const s = this.job;
    if (key === 'KeyV') {
      if (this.time - this.vent < 16) {
        this.notify('click', 'Vent recharging');
        return;
      }
      if (this.air <= 8) {
        this.notify('click', 'Insufficient air to vent');
        return;
      }
      this.air -= 8;
      this.vent = this.time;
      this.bait.copy(this.p);
      this.notify('vent', 'Bubble decoy  /  −8 s  /  Swim away now');
      return;
    }
    if (key === 'KeyF' || key === 'Fire') {
      fire(this);
      return;
    }
    if (key === 'KeyR') {
      if (this.time - this.ping < 10) return;
      this.ping = this.time;
      this.origin.copy(this.p);
      this.signal(64);
      this.notify('pulse', 'Sonar pulse  /  Noise travels');
      return;
    }
    if (this.near !== s) return;
    if (s.type === 'valve' && key === 'KeyE') {
      if (this.cycle >= 0.36 && this.cycle <= 0.64) {
        if (this.time - (s.last || -2) < 0.34) return;
        s.last = this.time;
        s.progress++;
        if (s.progress >= 2) this.advance();
        else this.notify('click', 'First latch seated. Match once more.');
      } else {
        s.progress = 0;
        this.signal(49);
        this.air -= 3;
        this.notify('miss', 'Pressure surge  /  −3 s  /  Both latches released');
      }
    }
    if (s.type === 'code' && /^Digit[123]$/.test(key)) {
      const note = Number(key.slice(-1)) - 1;
      if (this.code[this.entered] === note) {
        this.notify('tone', 'Note ' + (this.entered + 1) + '  /  ' + notes[note], note);
        this.entered++;
        if (this.entered === this.code.length) this.advance();
      } else {
        this.entered = 0;
        this.signal(53);
        this.air -= 4;
        this.notify('miss', 'Wrong chord  /  −4 s  /  Start again');
      }
    }
  }
  finish(reason) {
    if (this.end) return;
    this.end = reason;
    this.notify(reason === 'complete' ? 'clear' : 'death', reason);
  }
  advance() {
    const s = this.job;
    s.done = true;
    this.stage++;
    this.charge = 0;
    this.near = null;
    if (this.stage === this.jobs.length) {
      this.finish('complete');
      return;
    }
    if (s.type === 'tone') {
      this.code.push(s.note);
      this.notify('tone', notes[s.note] + '  /  ' + s.clue, s.note);
    } else this.notify('done', s.clue);
    if (s.type === 'seal') this.deadline = this.time + 52;
    if (s.type === 'pump') {
      this.deadline = 0;
      this.signal(90);
    }
    for (const h of this.hunters)
      if (h.dormant && h.wake <= this.stage) {
        h.dormant = false;
        h.alert = 11;
        h.aim.copy(this.p);
      }
    this.signal(34);
    this.pin = null;
    if (this.stage === this.jobs.length - 1) {
      this.eclipse = this.time;
      this.shadowCenter.copy(this.p);
      this.shadowYaw = this.yaw;
    }
  }
  damage(reason, loss) {
    if (this.invul > 0) return;
    this.health--;
    this.air -= loss;
    this.invul = 4.1;
    this.hurt = 1;
    this.notify('hit', reason + '  /  −' + loss + ' s  /  Suit ruptured');
    if (this.health <= 0 || this.air <= 0) this.finish(reason);
  }
  threats(dt) {
    let nearest = 80,
      seen = false;
    this.closest = null;
    for (const j of this.jellies) {
      if (!j.hp) continue;
      const a = this.time * 0.51 + j.phase;
      j.p.set(
        j.base.x + Math.sin(a * 0.51) * 3,
        j.base.y + Math.cos(a) * 1.27,
        j.base.z + Math.cos(a * 0.63) * 3.1,
      );
      diff.subVectors(this.p, j.p);
      if (Math.hypot(diff.x, diff.z) < 1.16 && diff.y < 0.99 && diff.y > -2.65)
        this.damage('Jellyfish sting', 7);
    }
    for (const h of this.hunters) {
      if (!h.hp || h.dormant) continue;
      const dist = this.p.distanceTo(h.p);
      const range = (this.index > 1 && this.mode !== 'Silent' ? 9 : 0) + this.noise;
      const tricked = this.time - this.vent < 6.5 && h.p.distanceToSquared(this.bait) < 38 * 38;
      h.alert = Math.max(0, h.alert - dt);
      h.retreat = Math.max(0, h.retreat - dt);
      const hears = dist < range && (!covered(this.p, h.p, this.blocks) || dist < this.noise * 0.52);
      if (tricked) {
        h.alert = 2.1;
        h.aim.copy(this.bait);
        h.aim.y += 1.3;
      } else if (h.retreat === 0 && (hears || dist < 4.7)) {
        h.alert = 6.6;
        h.aim.copy(this.p);
      }
      if (h.retreat > 0) dest.copy(h.p).sub(this.p).normalize().multiplyScalar(15).add(h.p);
      else if (h.alert > 0) {
        dest.copy(h.aim);
        if (dist < nearest) {
          nearest = dist;
          this.closest = h;
        }
        seen = true;
        if (tricked) dest.add(temp.set(1.8 * Math.cos(this.time), 1, 1.8 * Math.sin(this.time)));
        if (h.aim.distanceToSquared(h.p) < 2 && !hears) h.alert = 0;
      } else {
        const a = this.time * 0.109 + h.phase;
        dest.set(
          h.base.x + Math.cos(a) * h.r,
          h.base.y + 4 * Math.sin(a * 0.73),
          h.base.z + Math.sin(a) * h.r,
        );
      }
      let approach = diff.subVectors(dest, h.p).normalize();
      if (h.stuck > 0) {
        approach.y = 0.91;
        approach.normalize();
        h.stuck -= dt;
      }
      h.dir.lerp(approach, 1 - Math.exp(-dt * (h.alert ? 3.5 : 1.81))).normalize();
      const speed = h.retreat ? 5.5 : h.alert ? 6.85 + this.index * 0.38 : 3.5;
      temp.copy(h.p).addScaledVector(h.dir, speed * dt);
      // Back away after contact before turning, so the moving jaw never
      // travels through the visor when the hunter reverses direction.
      if (h.retreat > 3.32)
        temp.copy(h.p).addScaledVector(diff.subVectors(h.p, this.p).normalize(), dt * 8.6);
      if (temp.distanceToSquared(this.p) < 2.72 ** 2) {
        diff.subVectors(temp, this.p);
        if (diff.lengthSq() < 0.0001) diff.copy(h.dir).negate();
        temp.copy(this.p).addScaledVector(diff.normalize(), 2.72);
      }
      let blocked = this.blocks.find((b) => overlap(temp, b, 0.55));
      if (blocked) {
        h.stuck = 1.32;
        temp.x = h.p.x;
        temp.z = h.p.z;
        temp.y = h.p.y + dt * speed;
      }
      temp.y = clamp(temp.y, 1.6, 25);
      h.p.copy(temp);
      if (dist < 3.04 && !h.retreat && !covered(h.p, this.p, this.blocks)) {
        h.retreat = 4.4;
        h.alert = 0;
        this.damage(this.index > 1 ? 'Lantern maw' : 'Raker bite', 13);
      }
    }
    if (!this.end && seen && nearest < 24 && !this.danger) this.notify('danger', 'A hunter is closing');
    this.danger = seen && nearest < 24;
    this.panic = clamp(1 - nearest / 26);
  }
  step(dt, keys) {
    if (this.end) return;
    this.time += dt;
    this.hurt = Math.max(0, this.hurt - dt * 1.4);
    this.invul = Math.max(0, this.invul - dt);
    if (this.time - this.eclipse > 3.8 && this.time - this.eclipse <= 3.8 + dt)
      this.notify('eclipse', 'Something is passing overhead.');
    const axis = (a, b) => Number(!!(keys[a] || keys.taps?.[a])) - Number(!!(keys[b] || keys.taps?.[b]));
    const horizontal = axis('ArrowRight', 'ArrowLeft'),
      pitch = axis('ArrowUp', 'ArrowDown');
    if (keys.taps) keys.taps = null;
    // Short taps make fine adjustments. Holds pan continuously, with an
    // exponential approach so frame rate changes do not affect rotation.
    const accel = 1 - Math.exp(-dt * 19);
    this.turnV += (horizontal * 2.39 - this.turnV) * accel;
    this.tiltV += (pitch * 1.76 - this.tiltV) * accel;
    this.yaw += (this.turnV + (keys.edgeX || 0)) * dt;
    this.pitch = clamp(this.pitch + (this.tiltV + (keys.edgeY || 0)) * dt, -1.535, 1.535);
    const sn = Math.sin(this.yaw),
      cs = Math.cos(this.yaw),
      cp = Math.cos(this.pitch);
    sight.set(sn * cp, Math.sin(this.pitch), -cs * cp);
    let forward = axis('KeyW', 'KeyS') + (keys.forward || 0),
      side = axis('KeyD', 'KeyA') + (keys.side || 0);
    const vertical = axis('Space', 'KeyQ') - Number(!!keys.ControlLeft);
    const movement = temp
      .set(cs * side, vertical, sn * side)
      .addScaledVector(sight, forward)
      .clampLength(0, 1);
    const moving = movement.lengthSq() > 0.01,
      fast = moving && (keys.ShiftLeft || keys.ShiftRight || keys.swimMode === 'ShiftLeft'),
      quiet = (keys.KeyC || keys.swimMode === 'KeyC') && !fast;
    this.mode = fast ? 'Burst' : quiet ? 'Silent' : moving ? 'Swim' : 'Drift';
    this.noise = fast ? 43 : quiet ? 4 : moving ? 16 : 7;
    const docked = this.near && (keys.KeyE || keys.KeyX) && !moving;
    const speed = fast ? 10.8 : quiet ? 3.25 : 6.35;
    this.stroke += dt * (fast ? 8.4 : quiet ? 3.2 : 5.6);
    this.bank += (-side * 0.058 - this.turnV * 0.014 - this.bank) * (1 - Math.exp(-dt * 5.4));
    temp.multiplyScalar(speed * (1 + 0.052 * Math.sin(this.stroke)));
    temp.x += this.flow;
    if (docked) temp.setScalar(0);
    const drag = docked ? 18 : this.v.dot(temp) < 0 ? 11 : moving ? 7.65 : this.near ? 9.5 : 4.65;
    const oldX = this.p.x,
      oldY = this.p.y,
      oldZ = this.p.z;
    this.v.lerp(temp, 1 - Math.exp(-dt * drag));
    for (const axis of ['x', 'z', 'y']) {
      const prev = this.p[axis];
      this.p[axis] += this.v[axis] * dt;
      if (this.blocks.some((b) => overlap(this.p, b))) {
        this.p[axis] = prev;
        this.v[axis] = 0;
      }
    }
    this.p.y = clamp(this.p.y, sand(this.p.x, this.p.z) + 1.19, 24.5);
    this.p.x = clamp(this.p.x, -radius, radius);
    this.p.z = clamp(this.p.z, -radius, radius);
    const travel = Math.hypot(this.p.x - oldX, this.p.y - oldY, this.p.z - oldZ);
    this.distance = (this.distance || 0) + travel;
    this.cruise += (Math.min(1, travel / (dt * 10.8)) - this.cruise) * (1 - Math.exp(-dt * 6));
    this.air -= dt * (fast ? 3.15 : moving ? (quiet ? 1.02 : 1.49) : 0.81);
    drift(this, dt);
    updatePulse(this, dt, keys);
    this.threats(dt);
    if (this.end) return;
    if (this.deadline && this.time > this.deadline) {
      this.finish('Seal hardened');
      return;
    }
    const job = this.job;
    let near =
      this.p.distanceTo(job.p) < 3.8 ? job : this.homes.find((h) => h.p.distanceTo(this.p) < 3.55);
    if (!near && this.cache && !this.cache.done && this.cache.p.distanceTo(this.p) < 3.7)
      near = this.cache;
    if (this.near !== near) {
      this.charge = 0;
      this.pastReserve = false;
    }
    this.near = near;
    this.transfer = false;
    if (!keys.KeyE) this.pastReserve = false;
    if (near?.home) {
      this.pin = null;
      const old = near.air;
      let delta = 0;
      if (keys.KeyX) delta = -Math.max(0, Math.min(this.air - 1, AIR - old, dt * 10));
      else if (keys.KeyE) {
        if (old > RESERVE + 0.001) {
          delta = Math.min(old - RESERVE, dt * 10, TANK - this.air);
          if (old - delta <= RESERVE + 0.001) {
            this.pastReserve = true;
            this.notify('knock', near.resident + ' knocks twice. The last 16 s belong to them.');
          }
        } else if (!this.pastReserve) delta = Math.min(old, dt * 10, TANK - this.air);
      }
      if (delta !== 0) {
        near.air = clamp(old - delta, 0, AIR);
        // Use the same tolerance for the display and the automatic shutoff.
        if (Math.abs(near.air - RESERVE) <= 0.001) near.air = RESERVE;
        if (near.air < 0.00001) near.air = 0;
        this.air = clamp(this.air + delta, 0, TANK);
        this.transfer = true;
        if (!near.air) flood(this, near);
        else if (old >= RESERVE && near.air < RESERVE)
          this.notify('plea', 'The knocking gets faster.');
        if (old < RESERVE && near.air >= RESERVE)
          this.notify('knock', near.resident + ' knocks twice. The reserve is full again.');
      }
    }
    if (near?.cache && keys.KeyE) {
      this.charge += dt / 2.3;
      if (this.charge >= 1) {
        this.cache.done = true;
        this.pin = null;
        this.charge = 0;
        this.near = null;
        const torn = this.health < 3;
        this.health = Math.min(3, this.health + 1);
        this.signal(54);
        this.notify('record', (torn ? 'Seal repaired. ' : '') + '“' + this.d.log[4] + '”');
      }
    } else if (job === near && job.type !== 'valve' && job.type !== 'code' && keys.KeyE) {
      this.charge += dt / (job.type === 'pump' ? 4.4 : job.type === 'exit' ? 2.65 : 3.2);
      if (this.charge >= 1) this.advance();
    } else this.charge = 0;
    if (this.air <= 0) this.finish('Out of air');
    if (this.air < 17 && this.time >= this.warning) {
      this.warning = this.time + 8;
      this.notify('low', 'Air critical  /  Find an amber window');
    }
  }
}
