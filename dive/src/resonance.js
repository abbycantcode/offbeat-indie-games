import { Vector3 } from 'three';
import { sand } from './districts.js';

const ray = new Vector3(),
  offset = new Vector3(),
  spot = new Vector3();
const reach = 38;
// The visor and the simulation use one sight line. The range is also used
// by the flash renderer so you get a splash against a wall on a miss.
export function aimPoint(s, maxRange = reach) {
  const cp = Math.cos(s.pitch);
  ray.set(cp * Math.sin(s.yaw), Math.sin(s.pitch), -cp * Math.cos(s.yaw));
  let far = maxRange;
  for (const b of s.blocks) {
    const x0 = (b.x - b.w - s.p.x) / (ray.x || 1e-8),
      x1 = (b.x + b.w - s.p.x) / (ray.x || 1e-8);
    const z0 = (b.z - b.l - s.p.z) / (ray.z || 1e-8),
      z1 = (b.z + b.l - s.p.z) / (ray.z || 1e-8);
    const y0 = (b.base - s.p.y) / (ray.y || 1e-8),
      y1 = (b.h - s.p.y) / (ray.y || 1e-8);
    const entry = Math.max(0, Math.min(x0, x1), Math.min(y0, y1), Math.min(z0, z1));
    const exit = Math.min(Math.max(x0, x1), Math.max(y0, y1), Math.max(z0, z1));
    if (entry <= exit) far = Math.min(far, entry);
  }
  if (ray.y < -0.02) {
    for (let t = 1; t < far; t += 0.55) {
      spot.copy(s.p).addScaledVector(ray, t);
      if (spot.y < sand(spot.x, spot.z)) {
        far = t;
        break;
      }
    }
  }
  return far;
}
export function makePulse(s) {
  s.pulse = {
    last: -90,
    ready: 0,
    units: 2,
    refill: 0,
    origin: new Vector3(),
    end: new Vector3(),
    hit: false,
    kill: false,
  };
  s.defeated = 0;
  s.focus = null;
  s.survey = new Set();
  s.specimen = null;
  s.study = 0;
  for (const h of s.hunters) {
    h.hp = s.index < 2 ? 1 : 2;
    h.name = s.index < 2 ? 'Raker' : 'Lantern maw';
  }
  for (const j of s.jellies) {
    j.hp = 1;
    j.name = 'Stinger';
  }
  s.threatsList = [...s.hunters, ...s.jellies];
}
export function target(s) {
  let chosen = null,
    score = Infinity;
  const far = aimPoint(s);
  for (const obj of s.threatsList) {
    if (!obj.hp || obj.dormant) continue;
    // The head and upper body bend with the creature. Sample the centreline
    // at several joints instead of requiring a tiny hit at the pivot.
    const hunter = !!obj.dir;
    for (let i = hunter ? -3 : -1; i <= (hunter ? 2 : 0); i++) {
      spot.copy(obj.p);
      if (hunter) spot.addScaledVector(obj.dir, i);
      else spot.y += i * 1.45;
      offset.subVectors(spot, s.p);
      const dist = offset.dot(ray);
      if (dist <= 0 || dist > far) continue;
      const cross = Math.max(0, offset.lengthSq() - dist * dist);
      const size = (hunter ? (i < -1 ? 0.76 : 1.33) : 0.96) + dist * 0.045;
      const quality = dist + (cross / (size * size)) * 5;
      if (cross < size * size && quality < score) {
        chosen = obj;
        score = quality;
        s.impact.copy(spot);
      }
    }
  }
  if (!chosen) s.impact.copy(s.p).addScaledVector(ray, far);
  s.focus = chosen;
  return far;
}
export function fire(s) {
  const p = s.pulse,
    t = s.time;
  if (t < p.ready) return;
  if (!p.units) {
    s.notify('click', 'Beam recharging');
    return;
  }
  target(s);
  const obj = s.focus;
  p.origin.copy(s.p);
  p.end.copy(s.impact);
  p.hit = !!obj;
  p.kill = false;
  p.last = t;
  p.ready = t + 0.48;
  if (p.units === 2) p.refill = t + 4.5;
  p.units--;
  s.signal(48);
  if (obj) {
    obj.hp--;
    if (!obj.hp) {
      p.kill = true;
      obj.deadAt = t;
      obj.alert = 0;
      s.defeated++;
      s.focus = null;
      s.notify('dissolve', obj.name + ' dissolved');
    } else {
      obj.retreat = 0.65;
      s.notify('strike', 'Shell broken · One more pulse');
    }
  } else s.notify('beam', 'Pulse missed · Noise travels');
}
export function updatePulse(s, dt, keys) {
  const p = s.pulse;
  if (p.units < 2 && s.time >= p.refill) {
    p.units++;
    p.refill = s.time + 4.5;
  }
  if ((keys.KeyF || keys.Fire) && s.time >= p.ready && p.units) fire(s);
}
export function survey(s, subjects, dt) {
  const far = target(s);
  let nearest = null,
    best = Infinity;
  if (!s.focus && !s.near)
    for (const fish of subjects) {
      if (!fish.o.visible) continue;
      offset.subVectors(fish.o.position, s.p);
      const distance = offset.dot(ray);
      if (distance <= 0 || distance > Math.min(far, 29)) continue;
      const error = Math.max(0, offset.lengthSq() - distance * distance);
      const limit = fish.size + 0.044 * distance;
      const score = error / (limit * limit);
      if (score < 1 && score < best) {
        nearest = fish;
        best = score;
      }
    }
  if (s.specimen !== nearest) {
    s.study = 0;
    s.specimen = nearest;
  }
  if (!nearest || s.survey.has(nearest.name)) return;
  s.study += dt;
  if (s.study >= 0.82) {
    s.survey.add(nearest.name);
    if (s.survey.size === 3) {
      s.health = Math.min(3, s.health + 1);
      s.pulse.units = 2;
      s.notify('survey', 'Survey complete · Suit patched and beam charged');
    } else s.notify('survey', nearest.name + ' logged · ' + s.survey.size + ' species');
  }
}
