import { target, survey } from './src/resonance.js';
import assert from 'node:assert/strict';
import { Group, MeshBasicMaterial, Vector3 as V } from 'three';
import { Dive, overlap } from './src/sim.js';
import { districts, RESERVE, TANK } from './src/districts.js';
import { drift, flood, LIFETIME, reckoning } from './src/breath.js';
import { city } from './src/city.js';
import { release } from './src/mesh.js';

const dt = 1 / 60;
const tick = (s, keys, n) => {
  for (let i = 0; i < n; i++) s.step(dt, keys);
};
{
  const events = [];
  const dive = new Dive(0, (event) => events.push(event));
  dive.hunters.length = dive.jellies.length = 0;
  dive.p.copy(dive.homes[0].p);
  dive.air = 37;
  tick(dive, { KeyE: true }, 240);
  assert.equal(dive.homes[0].air, RESERVE);
  assert.equal(dive.safe, dive.homes.length);
  assert.equal(dive.bubbles.length, 0);
  assert.equal(reckoning(dive).title, 'Altruism');
  dive.step(dt, {});
  tick(dive, { KeyE: true }, 90);
  assert(dive.homes[0].air > 0 && dive.homes[0].air < RESERVE);
  assert.equal(dive.bubbles.length, 0);
  assert.equal(dive.drained.length, 0);
  assert.equal(reckoning(dive).title, 'Self-preservation');
  tick(dive, { KeyE: true }, 20);
  assert.equal(dive.homes[0].air, 0);
  assert.equal(dive.safe, dive.homes.length - 1);
  assert.equal(dive.bubbles.length, 2);
  assert.equal(dive.drained.length, 1);
  assert.deepEqual(events, ['knock', 'plea', 'release']);
  const title = reckoning(dive).title;
  tick(dive, { KeyX: true }, 152);
  assert.equal(dive.safe, dive.homes.length);
  assert.equal(reckoning(dive).title, title);
  assert.equal(dive.collected, 0);
  assert.equal(reckoning(dive).names, dive.homes[0].resident);
  tick(dive, { KeyE: true }, 82);
  dive.step(dt, {});
  tick(dive, { KeyE: true }, 110);
  assert.equal(dive.homes[0].air, 0);
  assert.equal(dive.bubbles.length, 2);
  assert.equal(dive.drained.length, 1);
  assert.equal(events.at(-1), 'flood');
  dive.p.copy(dive.bubbles[0].p);
  dive.air = TANK - 9;
  dive.step(dt, {});
  assert.equal(dive.bubbles.length, 2, 'a full tank must not waste a pickup');
  dive.air = 30;
  for (const expected of [1, 2]) {
    const before = dive.air;
    dive.p.copy(dive.bubbles[0].p);
    dive.step(dt, {});
    assert.equal(dive.collected, expected);
    assert(Math.abs(dive.air - before + dt * 0.81 - 10) < 1e-6);
    assert.equal(events.at(-1), 'inhale');
  }
  assert.equal(dive.bubbles.length, 0);
  dive.action('KeyR');
  let ping = dive.ping;
  tick(dive, {}, 12);
  dive.action('KeyR');
  assert.equal(ping, dive.ping);
  const idle = new Dive(0);
  idle.air = 4;
  tick(idle, {}, 310);
  assert.equal(idle.end, 'Out of air');
}
{
  const s = new Dive(2);
  const titles = new Set([reckoning(s).title]);
  for (const h of s.homes) {
    h.air = 0;
    flood(s, h);
    titles.add(reckoning(s).title);
  }
  assert.equal(titles.size, s.homes.length + 1);
  assert.equal(reckoning(s).title, 'Sadism');
  assert.equal(s.bubbles.length, 2 * s.homes.length);
  drift(s, LIFETIME + 1);
  assert.equal(s.bubbles.length, 0);
  assert.equal(s.collected, 0);
  assert.equal(new Dive(2).drained.length, 0);
  console.log('Air transfers, titles, pickup timing, tank capacity and repeat drains passed');
}
{
  const s = new Dive(0);
  s.p.copy(s.cache.p);
  s.health = 1;
  s.hunters[0].p.copy(s.p).add(new V(34, 0, 0));
  tick(s, { KeyE: true }, 140);
  assert(s.cache.done);
  assert.equal(s.health, 2);
  assert(s.hunters[0].alert > 0);
  tick(s, { KeyE: true }, 150);
  assert.equal(s.health, 2, 'The recorder cannot repair more than once');
  const before = s.air;
  s.action('KeyV');
  s.action('KeyV');
  assert.equal(s.air, before - 8);
  s.step(dt, {});
  assert.equal(s.hunters[0].aim.x, s.bait.x);
  assert.equal(s.hunters[0].aim.z, s.bait.z);
}
{
  const s = new Dive(1);
  s.near = s.job;
  s.time = Math.PI / (2 * 3.14);
  s.action('KeyE');
  assert.equal(s.air, 57);
  s.time = 1;
  s.action('KeyE');
  s.action('KeyE');
  assert.equal(s.job.progress, 1, 'Both latches need separate passes');
  s.time = 2;
  s.action('KeyE');
  assert.equal(s.stage, 1);
}
{
  const s = new Dive(
    2,
    () => {},
    () => 0.93,
  );
  for (let i = 0; i < 3; i++) s.advance();
  s.near = s.job;
  s.action('Digit3');
  s.action('Digit1');
  assert.equal(s.air, 56);
  assert.equal(s.entered, 0);
  for (let i = 0; i < 3; i++) s.action('Digit3');
  assert.equal(s.end, 'complete');
}
{
  const s = new Dive(3);
  for (let i = 0; i < 3; i++) s.advance();
  assert.equal(s.deadline, 52);
  s.time = 52;
  s.step(dt, {});
  assert.equal(s.end, 'Seal hardened');
}
{
  // Six degrees of steering, acceleration, speed and near-station braking.
  const swim = (keys, time) => {
    const s = new Dive(0);
    s.pitch = 0;
    tick(s, keys, time * 60);
    return s;
  };
  const cruise = swim({ KeyW: true }, 2),
    burst = swim({ KeyW: true, ShiftLeft: true }, 2),
    quiet = swim({ KeyW: true, KeyC: true }, 2);
  const latched = { forward: 1, swimMode: 'ShiftLeft' };
  const padDive = swim(latched, 2);
  assert.equal(padDive.distance, burst.distance);
  assert.equal(padDive.air, burst.air);
  latched.swimMode = 'KeyC';
  tick(padDive, latched, 1);
  assert.equal(padDive.mode, 'Silent');
  latched.swimMode = null;
  tick(padDive, latched, 1);
  assert.equal(padDive.mode, 'Swim');
  assert(cruise.distance > 11.5 && cruise.distance < 12.6);
  assert(burst.distance > 19 && burst.distance < 21.6);
  assert(quiet.distance > 5.7 && quiet.distance < 6.45);
  assert(quiet.noise < cruise.noise && cruise.noise < burst.noise);
  assert(quiet.air > cruise.air && cruise.air > burst.air);
  assert(swim({ KeyQ: true }, 1).p.y < 3);
  assert(swim({ Space: true }, 1).p.y > 13);
  const l = swim({ ArrowLeft: true, ArrowUp: true }, 0.5),
    r = swim({ ArrowRight: true, ArrowDown: true }, 0.5);
  assert(l.yaw < -1 && l.pitch > 0.74 && r.yaw > 1 && r.pitch < -0.74);
  assert(Math.abs(l.yaw + r.yaw) < 1e-6);
  const tap = new Dive(0),
    initialPitch = tap.pitch;
  tick(tap, { taps: { ArrowUp: true, ArrowLeft: true } }, 30);
  assert(
    tap.yaw < -0.02 &&
      tap.yaw > -0.05 &&
      tap.pitch > initialPitch + 0.01 &&
      tap.pitch < initialPitch + 0.04,
  );
  const start = cruise.p.z;
  cruise.p.copy(cruise.homes[0].p);
  cruise.p.z += 2;
  const near = cruise.p.z;
  tick(cruise, {}, 60);
  assert(near - cruise.p.z < 0.86 && cruise.v.length() < 0.01 && start < 72);
  console.log('Look, pitch, swim, boost, silent mode, braking and vertical movement passed');
}
for (const index of [0, 2]) {
  const s = new Dive(index),
    h = s.hunters[0];
  s.pitch = s.yaw = 0;
  h.p.copy(s.p);
  h.p.z -= 14;
  h.dir.set(0, 0, 1);
  const other = s.hunters[1];
  other.p.copy(s.p);
  other.p.x += 19;
  s.blocks.push({ x: s.p.x, z: s.p.z - 6, w: 2, l: 1, h: 22, base: 0 });
  target(s);
  assert.equal(s.focus, null);
  s.action('Fire');
  assert.equal(s.pulse.hit, false);
  assert.equal(s.pulse.units, 1);
  assert(other.alert > 0);
  s.blocks.length = 0;
  s.time = 5;
  s.step(dt, {});
  assert.equal(s.pulse.units, 2);
  target(s);
  assert.equal(s.focus, h);
  s.action('KeyF');
  s.action('KeyF');
  assert.equal(s.pulse.units, 1, 'cooldown blocks double taps');
  assert.equal(s.pulse.hit, true);
  if (index === 2) {
    assert.equal(h.hp, 1);
    assert.equal(s.defeated, 0);
    s.time += 0.55;
    s.action('Fire');
    assert.equal(s.pulse.units, 0);
    s.time += 0.6;
    s.action('Fire');
    assert.equal(s.pulse.units, 0);
  }
  assert.equal(h.hp, 0);
  assert.equal(s.defeated, 1);
  const pos = h.p.clone();
  s.p.copy(pos);
  tick(s, {}, 10);
  assert(h.p.equals(pos));
  assert.equal(s.health, 3, 'defeated hunter cannot bite');
  assert(!s.focus);
}
{
  const s = new Dive(0),
    j = s.jellies[0];
  s.pitch = s.yaw = 0;
  j.p.copy(s.p);
  j.p.z -= 9;
  s.action('Fire');
  assert.equal(j.hp, 0);
  s.health = 1;
  s.pulse.units = 0;
  const specimen = (name) => ({
    name,
    size: 0.6,
    o: { visible: true, position: s.p.clone().add(new V(0, 0, -6)) },
  });
  // A second hostile in line takes priority over observation. Move it
  // aside before counting fish, even when their silhouettes overlap.
  const h = s.hunters[0];
  s.threatsList = [h, j];
  h.p.copy(s.p);
  h.p.z -= 16;
  survey(s, [specimen('Turtle')], 1);
  assert(s.focus === h);
  assert.equal(s.survey.size, 0);
  h.p.x += 20;
  for (const name of ['Turtle', 'Turtle', 'Crab', 'Octopus']) {
    const a = [specimen(name)];
    survey(s, a, 0.2);
    assert(s.study < 0.82 || s.survey.has(name));
    survey(s, a, 0.65);
  }
  assert.equal(s.survey.size, 3);
  assert.equal(s.health, 2);
  assert.equal(s.pulse.units, 2);
  survey(s, [specimen('Ray')], 1);
  assert.equal(s.health, 2);
}
{
  const s = new Dive(0),
    h = s.hunters[0];
  h.p.copy(s.p);
  h.p.z -= 3;
  h.dir.set(0, 0, 1);
  s.step(dt, {});
  assert.equal(s.health, 2);
  const after = h.p.distanceTo(s.p);
  tick(s, {}, 15);
  assert(h.p.distanceTo(s.p) > after, 'a biting hunter backs away');
  const waiting = s.hunters.find((o) => o.wake === 1);
  assert(waiting.dormant);
  s.advance();
  assert(!waiting.dormant);
}
console.log(
  'Pulse occlusion, cooldown, refill, enemy health, recovery, surveys and hunter waves passed',
);
// Aim through the same focus cone and cabinet occlusion checks as a player.
function fight(s) {
  if (!s.pulse.units || s.time < s.pulse.ready) return;
  const yaw = s.yaw,
    pitch = s.pitch;
  const enemies = s.threatsList
    .filter((a) => a.hp && !a.dormant && a.p.distanceTo(s.p) < (a.dir ? (a.alert ? 23 : 12) : 5))
    .sort((a, b) => a.p.distanceToSquared(s.p) - b.p.distanceToSquared(s.p));
  for (const e of enemies) {
    const dir = e.p.clone().sub(s.p);
    s.yaw = Math.atan2(dir.x, -dir.z);
    s.pitch = Math.atan2(dir.y, Math.hypot(dir.x, dir.z));
    target(s);
    if (s.focus === e) {
      s.action('KeyF');
      break;
    }
  }
  s.yaw = yaw;
  s.pitch = pitch;
}
const paths = [
  [
    '6B',
    [-25, 10, 61],
    0,
    '8A',
    [-25, 12, 4],
    [5, 14, -22],
    '7F',
    1,
    [46, 18, -27],
    [48, 15, 10],
    '3A',
    [26, 14, 34],
    '9E',
    [2, 13, 39],
    2,
  ],
  [
    '1G',
    [35, 19, 46],
    [48, 15, 22],
    0,
    '2G',
    [48, 22, -4],
    [28, 21, -40],
    '3G',
    [14, 21, -38],
    [14, 13, -71],
    1,
    [-8, 17, -76],
    [-30, 17, -56],
    '5G',
    2,
    [-53, 22, 14],
    [-33, 21, 36],
    [-24, 18, 62],
    '7G',
    3,
  ],
  [
    '1S',
    [-38, 22, 56],
    '2S',
    0,
    '3S',
    [-53, 14, -41],
    '4S',
    1,
    '5S',
    [45, 17, -66],
    '6S',
    2,
    '7S',
    [27, 15, 16],
    [25, 16, 33],
    '8S',
    [5, 16, 40],
    3,
  ],
  [
    [2, 22, 68],
    'tape',
    '8P',
    '1P',
    [48, 22, 65],
    [48, 20, 31],
    [51, 12, 5],
    0,
    '2P',
    [46, 15, -21],
    '3P',
    1,
    [7, 21, -74],
    '4P',
    [-27, 21, -73],
    '5P',
    [-50, 14, -55],
    [-67, 11, -46],
    2,
    [-69, 18, -19],
    '6P',
    [-38, 17, -4],
    '7P',
    3,
    [-6, 14, 12],
    [-13, 16, 26],
    '8P',
    [-12, 15, 36],
    [-1, 9, 51],
    [-2, 9, 61],
    4,
  ],
];
// Steer using the normal swimming controls and physics. Leave the predators, tides and timers active.
let failures = 0;
for (const [index, d] of districts.entries()) {
  const s = new Dive(
    index,
    (type, msg) => {
      if (type === 'hit' && process.env.LOG) console.log('hit', msg, s.p.toArray());
    },
    () => 0.58,
  );
  const destination = s.jobs.at(-1);
  assert.deepEqual(destination.p.toArray(), d.station, d.name + ' station must line up with the final job');
  assert(d.result && d.accent.length === 3, d.name + ' missing station light or completion title');
  const group = new Group(),
    material = new MeshBasicMaterial();
  s.blocks = city({ material, shadow() {} }, d, index, group, s.homes, s.jobs).blocks;
  const check = new Dive(index);
  for (const home of check.homes) {
    assert(home.resident);
    home.air = 0;
    flood(check, home);
  }
  for (let t = 0; t < LIFETIME; t += 0.2) {
    drift(check, 0.2);
    for (const b of check.bubbles) {
      if (b.age < 1.6) continue;
      assert(
        !s.blocks.some((block) => overlap(b.p, block, 0.67)),
        b.home.name + ' pickup obstructed',
      );
      assert(b.p.distanceTo(b.home.p) > 3.55);
    }
  }
  for (const a of [...s.homes, ...s.jobs, ...(s.cache ? [s.cache] : [])])
    assert(!s.blocks.find((b) => overlap(a.p, b)), d.name + ' ' + a.name + ' blocked');
  release(group, material);
  material.dispose();
  try {
    for (const dest of paths[index]) {
      const point = Array.isArray(dest);
      const obj = point
        ? { p: new V(...dest) }
        : typeof dest === 'number'
          ? s.jobs[dest]
          : dest === 'tape'
            ? s.cache
            : s.homes.find((h) => h.name === dest);
      const target = obj.p;
      if (
        index === 3 &&
        (dest === '1P' || dest === '4P' || dest === 2 || dest === '6P' || (point && dest[0] === -6))
      )
        s.action('KeyV');
      let steps = 0,
        delta = new V();
      while (s.p.distanceTo(target) > (point ? 1.4 : 2.02)) {
        delta.subVectors(target, s.p);
        delta.x -= (s.flow * delta.length()) / 6.35;
        s.yaw = Math.atan2(delta.x, -delta.z);
        s.pitch = Math.atan2(delta.y, Math.hypot(delta.x, delta.z));
        if (steps % 15 === 0) fight(s);
        s.step(dt, {
          KeyW: true,
          KeyC: index === 3 && dest === '1P',
          ShiftLeft: index === 3 && (dest === '4P' || dest === '5P'),
        });
        if (s.end || steps++ > 2800)
          throw Error(
            (s.end || 'Wall') +
              ' heading to ' +
              (obj.name || dest) +
              ' at ' +
              s.p.toArray().map(Math.round) +
              ' after ' +
              Math.round(s.time) +
              's',
          );
      }
      if (point) continue;
      tick(s, {}, 6);
      if (s.near !== obj) throw Error('Missed ' + obj.name);
      const work = (n) => {
        for (let i = 0; i < n; i++) {
          if (i % 15 === 0) fight(s);
          s.step(dt, { KeyE: true });
        }
      };
      if (obj.home) {
        if (obj.air > RESERVE) work(174);
      } else if (obj.type === 'code') s.code.forEach((note) => s.action('Digit' + (note + 1)));
      else if (obj.type === 'valve') {
        let guard = 0;
        while (s.job === obj && guard++ < 300) {
          s.step(dt, {});
          if (s.cycle > 0.44 && s.cycle < 0.56) s.action('KeyE');
        }
      } else work(272);
      if (process.env.LOG) console.log(d.name, obj.name, s.health, Math.round(s.air), s.end);
    }
    assert.equal(s.end, 'complete');
    assert.equal(s.safe, s.homes.length);
    console.log(
      d.name,
      'passed',
      Math.round(s.time),
      's',
      Math.round(s.distance),
      'm',
      s.safe,
      'safe',
      s.health,
      'seals',
      s.defeated,
      'threats dissolved',
    );
  } catch (e) {
    console.error(d.name, e.message);
    failures++;
  }
}
assert.equal(failures, 0);

import { readSave } from './src/save.js';
import { qualityBudget } from './src/quality.js';
{
  const storage = {
    getItem(key) {
      return JSON.stringify(
        key === 'prefs'
          ? { scale: 10, sensitivity: 'broken', audio: false, unrelated: true }
          : {
              unlocked: 80,
              records: { 0: { saved: 'old' }, 1: { saved: 2, time: 92 }, 2: { saved: 98 } },
              logs: { 0: true, 2: 1 },
              species: { Turtle: true, Unlisted: true },
            },
      );
    },
  };
  const pref = { scale: 1, sensitivity: 1, audio: true };
  const data = readSave(storage, 'prefs', 'save', districts, ['Turtle'], pref);
  assert.deepEqual(pref, { scale: 1, sensitivity: 1, audio: false });
  assert.deepEqual(data, {
    unlocked: districts.length - 1,
    records: { 1: { saved: 2, time: 92 } },
    logs: { 0: true },
    species: { Turtle: true },
  });
  const quality = qualityBudget();
  for (let i = 0; i < 180; i++) quality.sample(1 / 60);
  assert.equal(quality.scale, 1);
  quality.sample(0.12);
  assert.equal(quality.scale, 1);
  for (let i = 0; i < 80; i++) quality.sample(1 / 30);
  assert(quality.scale < 0.85 && quality.scale >= 0.5);
  const lower = quality.scale;
  quality.clear();
  for (let i = 0; i < 1200; i++) quality.sample(1 / 60);
  assert(quality.scale > lower && quality.scale <= 1);
  console.log('Local save validation and adaptive rendering passed');
}
