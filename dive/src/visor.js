import { Vector3 } from 'three';
import { AIR, RESERVE, TANK, notes, clamp, rng } from './districts.js';
import { glyph, touchUI } from './touch.js';
import { BREATH } from './breath.js';
const use = touchUI ? glyph('KeyE') : '<kbd>E</kbd>';
const give = touchUI ? glyph('KeyX') : '<kbd>X</kbd>';
// Generate the two impact patterns only once. Thin reflected edges sit one
// pixel away from the dark fissures, leaving the centre of the mask clear.
function fracture(seed) {
  const rand = rng(seed);
  let lines = '';
  function split(x, y, a, len, depth) {
    lines += 'M' + x.toFixed(1) + ' ' + y.toFixed(1);
    for (let i = 0; i < 8; i++) {
      a += (rand() - 0.5) * 0.55;
      x += (Math.cos(a) * len) / 8;
      y += (Math.sin(a) * len) / 8;
      lines += 'L' + x.toFixed(1) + ' ' + y.toFixed(1);
      if (depth > 0 && (i === 3 || i === 6)) {
        split(x, y, a + (rand() < 0.5 ? -1 : 1) * (0.38 + rand() * 0.74), len * 0.32, depth - 1);
        lines += 'M' + x.toFixed(1) + ' ' + y.toFixed(1);
      }
    }
  }
  for (let j = 0; j < 11; j++) split(51, 154, j * 0.572 + rand() * 0.27, 18 + rand() ** 2 * 222, 2);
  return (
    '<svg class="fracture" aria-hidden="true" viewBox="0 0 320 320"><path stroke="#000b10" stroke-width="1.7" d="' +
    lines +
    '"/><path stroke="#ccfafa" transform="translate(.9 1)" stroke-width=".76" d="' +
    lines +
    '"/></svg>'
  );
}
export const $ = (id) => document.getElementById(id);
export const number = (n) => String(n).padStart(2, '0');
const cardinal = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
export const bearing = (a) => ((((a * 180) / Math.PI) % 360) + 360) % 360;
const fmt = (n) => Math.ceil(n) + ' m';
function set(id, html) {
  const node = $(id);
  if (node.last !== html) {
    node.innerHTML = html;
    node.last = html;
  }
}
function text(id, txt) {
  if ($(id).textContent !== txt) $(id).textContent = txt;
}
const point = new Vector3();
const degrees = (n) => String(Math.round(n) % 360).padStart(3, '0') + '°';
export class Instruments {
  constructor(s) {
    this.s = s;
    this.until = 0;
    this.toast = '';
    if (!$('mask').children.length) $('mask').innerHTML = fracture(256) + fracture(986);
    $('mask').dataset.seals = 3;
    this.targets = [
      ...s.jobs,
      ...s.homes,
      ...(s.cache ? [s.cache] : []),
      ...s.hunters.map((h) => ({ p: h.p, hunter: true, entity: h, name: h.name })),
    ];
    $('markers').innerHTML = this.targets
      .map(
        (item) =>
          '<div class="marker ' +
          (item.home ? 'air' : item.hunter ? 'bad' : '') +
          '"><i></i><b></b></div>',
      )
      .join('');
    this.markers = Array.from($('markers').children);
    $('ticks').innerHTML = Array.from({ length: 19 }, () => '<i><b></b></i>').join('');
    this.ticks = Array.from($('ticks').children);
    this.ticks.forEach(
      (tick, j) => (tick.style.left = 'calc(' + (50 + (j - 9) * 5.7) + '% + var(--drift,0%))'),
    );
  }
  say(txt, time = 4) {
    this.toast = txt;
    this.until = this.s.time + time;
  }
  update(camera) {
    const s = this.s,
      target = s.pin || s.job,
      t = s.time;
    if (s.end) return;
    set(
      'objective',
      '<small>' +
        number(s.index + 1) +
        ' / ' +
        s.d.name +
        '</small><h3>' +
        s.job.name +
        '</h3><span>' +
        s.job.verb +
        ' · ' +
        (s.stage + 1) +
        ' / ' +
        s.jobs.length +
        '</span>',
    );
    const y = bearing(s.yaw);
    const sector = Math.floor(y / 5);
    if (this.sector !== sector) {
      this.sector = sector;
      for (const [j, tick] of this.ticks.entries()) {
        const deg = ((sector + j - 9) * 5 + 360) % 360;
        const label = deg % 45 === 0 ? cardinal[deg / 45] : '';
        tick.className = label ? 'major' : '';
        if (tick.firstChild.textContent !== label) tick.firstChild.textContent = label;
      }
    }
    if (this.heading !== y) {
      this.heading = y;
      $('ticks').style.setProperty('--drift', (5 * sector - y) * 1.14 + '%');
    }
    text('bearing', degrees(y));
    const scan = t - s.ping < 5;
    for (let [i, item] of this.targets.entries()) {
      const el = this.markers[i],
        dist = item.p.distanceTo(s.p),
        primary = item === target;
      if (
        (item.entity && (item.entity === s.focus || dist < 5)) ||
        s.near === item ||
        (!primary &&
          !(item.home && item.air > 0.1 && (dist < 22 || scan)) &&
          !(item.hunter && item.entity.hp && !item.entity.dormant && scan && dist < 67) &&
          !(item.cache && !item.done && (dist < 20 || scan)))
      ) {
        el.hidden = true;
        continue;
      }
      point.copy(item.p).project(camera);
      const outside = point.z > 1 || Math.abs(point.x) > 0.89 || Math.abs(point.y) > 0.76;
      if (!primary && outside) {
        el.hidden = true;
        continue;
      }
      if (
        (s.focus || s.time - s.pulse.last < 0.62 || s.specimen || s.near) &&
        Math.abs(point.x) < 0.19 &&
        Math.abs(point.y) < 0.21
      ) {
        el.hidden = true;
        continue;
      }
      el.hidden = false;
      if (point.z > 1) {
        point.x = point.x > 0 ? -1 : 1;
        point.y = 0;
      }
      el.style.left = 50 + clamp(point.x, -0.84, 0.84) * 50 + '%';
      el.style.top = 50 - clamp(point.y, -0.66, 0.6) * 50 + '%';
      let label = (item.home || item.cache ? item.name + '  ' : '') + fmt(dist);
      if (primary && outside)
        label =
          point.x < -0.84
            ? '◀ ' + label
            : point.x > 0.84
              ? label + ' ▶'
              : point.y > 0.6
                ? '▲ ' + label
                : '▼ ' + label;
      if (el.lastChild.textContent !== label) el.lastChild.textContent = label;
    }
    const bearingOfThreat =
      s.danger && s.closest ? Math.atan2(s.closest.p.x - s.p.x, s.p.z - s.closest.p.z) - s.yaw : 0;
    $('threat').hidden = !s.danger;
    if (s.danger)
      $('threat').style.transform = 'translate(-50%,-50%) rotate(' + bearingOfThreat + 'rad)';
    text(
      'warning',
      s.danger
        ? 'HUNTER · ' + Math.ceil(s.p.distanceTo(s.closest.p)) + ' M'
        : s.air < 17
          ? 'LOW AIR'
          : Math.max(Math.abs(s.p.x), Math.abs(s.p.z)) > 96
            ? 'DISTRICT LIMIT'
            : s.p.y >= 24.45
              ? 'PRESSURE CEILING'
              : '',
    );
    text('seconds', String(Math.max(0, Math.ceil(s.air))));
    $('tank').style.color = s.air < 17 ? 'var(--red)' : s.air < 31 ? 'var(--gold)' : 'var(--sea)';
    $('arc').style.strokeDashoffset = 276.46 * (1 - s.air / TANK);
    text('depth', (s.d.depth - s.p.y).toFixed(1) + ' m');
    set('health', '<i></i>'.repeat(s.health) + '<i class="broken"></i>'.repeat(3 - s.health));
    if (this.seals !== s.health) {
      this.seals = s.health;
      $('mask').dataset.seals = s.health;
    }
    text('mode', s.mode);
    const beam = s.pulse;
    set(
      'beam',
      '<kbd>F</kbd> ' +
        (beam.units < 2 ? Math.max(1, Math.ceil(beam.refill - t)) + ' s' : 'Beam') +
        ' ' +
        [1, 2].map((count) => '<i class="' + (beam.units >= count ? 'full' : '') + '"></i>').join(''),
    );
    const hit = t - beam.last < 0.31 && beam.hit;
    // Keep wildlife behind a dissolving hunter from appearing as the hit.
    const animal = t - beam.last < 0.48 ? null : s.specimen?.name;
    const state = hit ? 'hit' : s.focus ? 'hostile' : animal ? 'survey' : '';
    let breath = '';
    if (!s.focus && !animal && !s.near) {
      for (const b of s.bubbles) {
        if (b.age < 1.6 || b.p.distanceToSquared(s.p) > 16 ** 2) continue;
        point.copy(b.p).project(camera);
        const close = b.p.distanceToSquared(s.p) < 1.6 ** 2;
        if (!close && (point.z > 1 || Math.abs(point.x) > 0.15 || Math.abs(point.y) > 0.21))
          continue;
        breath = s.air > TANK - BREATH ? 'Needs 10 s of tank space' : 'Swim through · +10 s';
        break;
      }
    }
    if (this.lock !== state) {
      $('reticle').dataset.state = state;
      this.lock = state;
    }
    set(
      'focus',
      s.near
        ? ''
        : s.focus
          ? s.focus.name + ' · ' + s.focus.hp + ' ' + (s.focus.hp === 1 ? 'hit' : 'hits')
          : animal
            ? animal + (s.survey.has(animal) ? ' ✓' : '<i></i>')
            : breath,
    );
    if (animal && $('focus').lastElementChild)
      $('focus').lastElementChild.style.width = Math.min(100, (s.study / 0.82) * 100) + '%';
    const delay = 10 - (t - s.ping);
    set('ping', '<kbd>R</kbd> ' + (delay > 0 ? 'Sonar ' + Math.ceil(delay) + ' s' : 'Sonar ready'));
    set(
      'decoy',
      '<kbd>V</kbd> ' + (t - s.vent < 16 ? 'Vent ' + Math.ceil(16 - t + s.vent) + ' s' : 'Decoy · 8 s'),
    );
    text(
      'seal',
      s.deadline
        ? 'Seal · ' + Math.ceil(s.deadline - t) + ' s'
        : s.pin?.cache
          ? 'Tape waypoint'
          : s.pin
            ? 'Air waypoint'
            : Math.abs(s.flow) > 0.45
              ? 'Current ' + (s.flow > 0 ? '→' : '←')
              : '',
    );
    $('hit').style.opacity = String(
      Math.max(s.hurt, clamp(1 - s.air / 21) * (0.35 + Math.sin(t * 5) * 0.14)),
    );
    text('message', t < this.until ? this.toast : '');
    const near = s.near;
    if (this.atHome !== !!near?.home) {
      this.atHome = !!near?.home;
      $('hud').classList.toggle('at-home', this.atHome);
    }
    let html = '';
    if (near?.home) {
      const air = Math.ceil(near.air),
        danger = near.air <= RESERVE + 0.001;
      html =
        '<strong>' +
        near.resident +
        ' · Flat ' +
        near.name +
        ' · ' +
        air +
        ' s</strong><div class="meter"><i></i></div>';
      if (air)
        html += danger
          ? s.pastReserve
            ? 'Release, then hold ' + use + ' to drain'
            : 'Hold ' + use + ' Take reserve'
          : 'Hold ' + use + ' Borrow';
      else html += 'Flooded';
      if (air < AIR && !s.pastReserve) html += ' &nbsp; ' + give + ' Give back';
    } else if (near) {
      html = '<strong>' + near.name + '</strong>';
      if (near.type === 'valve')
        html +=
          use + ' Stop inside green · ' + near.progress + '/2<div class="meter dial"><i></i></div>';
      else if (near.type === 'code')
        html +=
          'Repeat the call · ' +
          s.entered +
          '/3<br>' +
          notes
            .map((n, i) => '<button data-key="Digit' + (i + 1) + '">' + (i + 1) + ' ' + n + '</button>')
            .join('');
      else
        html +=
          'Hold ' +
          use +
          ' ' +
          (near.cache ? 'Recover tape & patch suit' : near.verb) +
          '<div class="meter"><i></i></div>';
    }
    set('prompt', html);
    if (near) {
      const bar = $('prompt').querySelector('.meter i');
      if (bar && near.home) {
        bar.style.width = (near.air / AIR) * 100 + '%';
        bar.style.background = near.air <= RESERVE + 0.001 ? 'var(--red)' : 'var(--gold)';
      } else if (bar && near.type === 'valve') bar.style.left = s.cycle * 100 + '%';
      else if (bar) bar.style.width = Math.round(s.charge * 100) + '%';
    }
  }
}
export function chart(s) {
  const p = (n) => 250 + n * 2.27;
  let data =
    '<defs><pattern id="grid" width="45.4" height="45.4" patternUnits="userSpaceOnUse" x="23" y="23"><path d="M45.4 0H0V45.4" stroke="#adfff7" opacity=".23" fill="none"/></pattern></defs><rect x="23" y="23" width="454" height="454" fill="url(#grid)" stroke="#588586"/><text x="245" y="17">N</text><text x="230" y="494">20 m</text>';
  for (const b of s.blocks)
    data +=
      '<rect x="' +
      p(b.x - b.w) +
      '" y="' +
      p(b.z - b.l) +
      '" width="' +
      4.54 * b.w +
      '" height="' +
      4.54 * b.l +
      '" fill="#2a4a4d" stroke="#456666" stroke-width=".6"/>';
  let path = '';
  for (const a of s.jobs) path += p(a.p.x) + ',' + p(a.p.z) + ' ';
  data +=
    '<polyline stroke="#72e1d4" fill="none" stroke-dasharray="3 6" opacity=".53" points="' +
    path +
    '"/>';
  for (const j of s.jellies)
    if (j.hp)
      data += '<circle cx="' + p(j.p.x) + '" cy="' + p(j.p.z) + '" r="4" fill="#aa98ff" opacity=".8"/>';
  for (const [i, h] of s.homes.entries()) {
    const x = p(h.p.x),
      z = p(h.p.z);
    data +=
      '<g class="house" data-action="pin-' +
      i +
      '" tabindex="0" role="button" aria-label="Flat ' +
      h.name +
      ', ' +
      h.resident +
      ', ' +
      Math.ceil(h.air) +
      ' seconds"><circle cx="' +
      x +
      '" cy="' +
      z +
      '" r="16" fill="transparent"/><circle cx="' +
      x +
      '" cy="' +
      z +
      '" r="6" fill="' +
      (h.air > RESERVE ? '#fed08a' : '#bc6754') +
      '" stroke="' +
      (s.pin === h ? 'white' : 'none') +
      '" stroke-width="3"/><text x="' +
      (x + 9) +
      '" y="' +
      (z - 3) +
      '">' +
      h.name +
      '</text></g>';
  }
  for (const [i, j] of s.jobs.entries()) {
    const x = p(j.p.x),
      z = p(j.p.z);
    data +=
      '<g transform="translate(' +
      x +
      ' ' +
      z +
      ')" opacity="' +
      (j.done ? 0.3 : 1) +
      '"><rect x="-9" y="-9" width="18" height="18" transform="rotate(45)" fill="' +
      (s.job === j ? '#8bffdb' : '#376f70') +
      '"/><text x="-3.5" y="4" class="station ' +
      (s.job === j ? 'active' : '') +
      '">' +
      (i + 1) +
      '</text></g>';
  }
  if (s.cache && !s.cache.done)
    data +=
      '<g class="house" data-action="tape" role="button" tabindex="0" aria-label="Pin recorder" transform="translate(' +
      p(s.cache.p.x) +
      ' ' +
      p(s.cache.p.z) +
      ')"><circle r="15" fill="transparent"/><path d="M-7 0h14M0 -7V7" stroke="white" stroke-width="4"/></g>';
  if (s.time - s.ping < 5)
    for (const h of s.hunters)
      if (h.hp && !h.dormant)
        data += '<circle cx="' + p(h.p.x) + '" cy="' + p(h.p.z) + '" r="8" fill="#ef6250"/>';
  data +=
    '<path d="M0-12 8 10 0 5 -8 10Z" fill="white" stroke="#061113" transform="translate(' +
    p(s.p.x) +
    ' ' +
    p(s.p.z) +
    ') rotate(' +
    bearing(s.yaw) +
    ')"/>';
  return '<svg id="chartMap" viewBox="0 0 500 500" aria-label="District chart">' + data + '</svg>';
}
