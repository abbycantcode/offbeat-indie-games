import { clamp, TANK } from './districts.js';

export const BREATH = 10;
export const LIFETIME = 45;

// A title describes this crossing. A restored reserve changes who is safe,
// but it can't undo having taken the last breath from that person.
const titles = [
  'Altruism',
  'Self-interest',
  'Rationalization',
  'Moral disengagement',
  'Desensitization',
  'Callousness',
  'Dehumanization',
  'Everyday sadism',
  'Sadism',
];

export function reckoning(s) {
  const count = s.drained.length;
  const last = s.drained.at(-1);
  const all = count === s.homes.length;
  const title = all ? titles.at(-1) : titles[Math.min(count, titles.length - 2)];
  if (!count) {
    if (s.safe < s.homes.length)
      return {
        title: 'Self-preservation',
        line: 'Every pipe still carries a breath. Some are barely audible.',
      };
    return {
      title,
      line: 'You left a full reserve in every home. You can still hear them breathing.',
    };
  }
  const names = s.drained.map((h) => h.resident).join(' · ');
  const line = all
    ? 'Every voice on the line has been inside your lungs.'
    : s.drained.every((h) => h.air > 0)
      ? 'You gave air back. You still know what it sounded like when the knocking stopped.'
      : count === 1
        ? 'You know the sound of ' + last.resident + '’s last breath. You took it with you.'
        : 'By the time you reached ' +
          last.name +
          ', you knew exactly when the knocking would stop.';
  return { title, line, names };
}

export function flood(s, home) {
  s.signal(58);
  if (home.drained) {
    s.notify('flood', home.resident + ' has no air left. The pipe screams again.');
    return;
  }
  home.drained = true;
  s.drained.push(home);
  for (const side of [-1, 1]) {
    s.bubbles.push({ home, side, p: home.p.clone(), age: side > 0 ? -0.32 : 0 });
  }
  s.notify('release', home.resident + ' falls silent. Swim through bubbles · +10 s each');
}

export function drift(s, dt) {
  for (let i = s.bubbles.length - 1; i >= 0; i--) {
    const b = s.bubbles[i];
    const t = (b.age += dt);
    if (t < 0) continue;
    if (t >= LIFETIME) {
      s.bubbles.splice(i, 1);
      continue;
    }
    // Vent above the coupling, separate, then drift up the clear side of the house.
    const spread = 1 - Math.pow(1 - clamp(t / 2.8), 2);
    const origin = b.home.p;
    b.p.set(
      origin.x + b.side * (0.32 + spread * (4.4 + 0.26 * Math.sin(t * 0.73))),
      origin.y + 0.68 + spread * (0.95 + b.side * 0.66) + 0.095 * t + 0.14 * Math.sin(t * 1.6),
      origin.z - 0.42 + spread * (1.9 + 0.43 * Math.cos(t * 0.42)),
    );
    // Don't spend a pickup on a full tank or as it leaves the valve.
    if (t < 1.6 || s.p.distanceToSquared(b.p) > 1.35 ** 2 || s.air > TANK - BREATH) continue;
    s.air += BREATH;
    s.collected++;
    s.bubbles.splice(i, 1);
    s.notify('inhale', '+10 s  /  ' + b.home.resident + '’s air', b.side);
  }
}
