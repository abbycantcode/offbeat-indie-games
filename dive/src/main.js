import { mountPad, touchGuide, landscapeHint, touchUI } from './touch.js';
import { qualityBudget } from './quality.js';
import { readSave } from './save.js';
import { entriesFor, mountSpecimen, studySpecies } from './journal.js';
import { equipment } from './equipment.js';
import * as T from 'three';
import { districts, notes, clamp, rng, RESERVE } from './districts.js';
import { rendererFor, plankton } from './water.js';
import { city } from './city.js';
import { seaLife } from './life.js';
import { release } from './mesh.js';
import { Dive } from './sim.js';
import { BREATH, reckoning } from './breath.js';
import { Hydrophone } from './sound.js';
import { $, number, chart, Instruments } from './visor.js';
const canvas = $('ocean'),
  panel = $('content'),
  screen = $('screen');
const sound = new Hydrophone();
const icons = {
  back: 'M21 12H3m8 8-8-8 8-8',
  arrow: 'M3 12h18m-8-8 8 8-8 8',
  lock: 'M5 10h14v10H5zM8 10V7a4 4 0 0 1 8 0v3',
  sound: 'M3 9h4l5-5v16l-5-5H3Z M16 8q4 4 0 8M19 5q7 7 0 14',
  quiet: 'M3 9h4l5-5v16l-5-5H3Z M16 9l6 6m-6 0-6 6'.replace('m-6 0-6 6', 'm-6 0 6-6'),
  headset: 'M3 14v-2a9 9 0 0 1 18 0v2M3 13h4v7H5q-2 0-2-2ZM21 13h-4v7h2q2 0 2-2Z',
};
const icon = (id) => '<svg aria-hidden="true" viewBox="0 0 24 24"><path d="' + icons[id] + '"/></svg>';
const button = (id, caption, cls = '') =>
  '<button class="' + cls + '" data-action="' + id + '">' + caption + '</button>';
const back = (where = 'home', title = 'Back') => button(where, icon('back') + title, 'back');
const primary = (id, caption) => button(id, caption + icon('arrow'), 'primary');
const cta = (a, ...others) => '<div class="cta">' + a + others.join('') + '</div>';
const tag = (s) => '<div class="tag">' + s + '</div>';
const layout = (title, body) => '<h2>' + title + '</h2>' + body;
const settingsKey = 'borrowed-air.prefs',
  saveKey = 'borrowed-air.districts';
const quality = qualityBudget();
const pref = {
  auto: true,
  audio: true,
  sensitivity: 1,
  bob: !matchMedia('(prefers-reduced-motion: reduce)').matches,
  scale: 1,
};
let progress = { unlocked: 0, records: {}, logs: {} },
  saved = true;
try {
  progress = readSave(localStorage, settingsKey, saveKey, districts, studySpecies, pref);
} catch {
  saved = false;
}
function save() {
  try {
    localStorage.setItem(saveKey, JSON.stringify(progress));
    localStorage.setItem(settingsKey, JSON.stringify(pref));
  } catch {
    saved = false;
  }
}
let journalModel,
  journalIdx = 0;
let gear,
  world,
  root,
  s,
  env,
  life,
  hud,
  which = 0,
  view = '',
  last = 0,
  requestId = 0,
  from = 'home',
  selected = 0;
const keys = {};
let look = null,
  wasLocked = false,
  lastMouse = null;
const pad = touchUI ? mountPad(keys, (key) => s.action(key), turn) : null;
if (touchUI) {
  matchMedia('(orientation: portrait)').addEventListener('change', (event) => {
    if (view !== 'play') return;
    if (event.matches) pause();
    else clearInputs();
  });
}
const rand = rng(831);
for (let i = 0; i < 74; i++) {
  const particle = document.createElement('i'),
    r = 0.6 + rand() * 2.6 + 'px';
  Object.assign(particle.style, {
    left: rand() * 100 + '%',
    top: rand() * 120 + '%',
    width: r,
    height: r,
    animationDelay: -rand() * 23 + 's',
    animationDuration: 9 + rand() * 19 + 's',
  });
  $('dust').append(particle);
}
function renderScale() {
  return pref.auto ? quality.scale : pref.scale;
}
function updateSound() {
  const b = $('utils').firstElementChild;
  b.innerHTML = icon(pref.audio ? 'sound' : 'quiet');
  b.setAttribute('aria-pressed', pref.audio);
}
function clearInputs() {
  pad?.reset();
  for (const key of Object.keys(keys)) delete keys[key];
  lastMouse = null;
  look = null;
}
function closeBook(restore = true) {
  if (!journalModel) return;
  cancelAnimationFrame(requestId);
  journalModel.release();
  journalModel = null;
  if (restore) world.resize(renderScale());
}
function page(name, html) {
  closeBook(name !== 'journal');
  view = name;
  if (document.pointerLockElement === canvas) document.exitPointerLock();
  wasLocked = false;
  clearInputs();
  cancelAnimationFrame(requestId);
  screen.hidden = false;
  $('hud').hidden = true;
  $('utils').hidden = ['chart', 'loading'].includes(name);
  screen.className = name;
  const hint = touchUI && ['home', 'brief', 'pause'].includes(name) ? landscapeHint : '';
  panel.innerHTML = name === 'home' ? html + hint : hint + html;
  screen.scrollTop = 0;
  panel.focus({ preventScroll: true });
  $('hit').style.opacity = '0';
  $('mask').hidden = !s;
  if (name !== 'home' && name !== 'loading') sound.cue('click');
}
function home() {
  if (root) {
    release(root, world.material);
    root = null;
  }
  s = null;
  life = null;
  env = null;
  hud = null;
  document.body.classList.remove('playing');
  const next = progress.unlocked;
  page(
    'home',
    '<div class="crest"><img src="bell.svg" alt="">Survival horror</div><h1>Borrowed<br>Air</h1><div class="mainmenu">' +
      button('brief-' + next, next ? 'Continue dive' : 'Start dive') +
      button('districts', 'Districts') +
      button('manual', 'Field manual') +
      button('settings', 'Settings') +
      '</div>',
  );
  $('content').insertAdjacentHTML(
    'afterend',
    '<div class="footnote">' + icon('headset') + 'Headphones recommended</div>',
  );
}
function districtsMenu() {
  page(
    'districts',
    back() +
      tag('Dive chart') +
      layout(
        'Districts',
        '<p>Repair a line to open the next district. Replay a dive to save more households.</p><div class="list">' +
          districts
            .map((d, i) => {
              const available = i <= progress.unlocked,
                r = progress.records[i];
              return (
                '<button ' +
                (available ? 'data-action="brief-' + i + '"' : 'disabled') +
                '>' +
                number(i + 1) +
                ' <span>' +
                d.name +
                '</span><small>' +
                (r
                  ? r.saved + ' / ' + d.homes.length + ' safe' + (progress.logs?.[i] ? ' · tape' : '')
                  : available
                    ? d.depth + ' m'
                    : 'Locked') +
                '</small>' +
                icon(available ? 'arrow' : 'lock') +
                '</button>'
              );
            })
            .join('') +
          '</div>',
      ) +
      (!saved ? '<p>Progress is available for this session only.</p>' : ''),
  );
}
function brief(i) {
  if (!districts[i] || i > progress.unlocked) return;
  selected = i;
  const d = districts[i];
  page(
    'brief',
    back('districts', 'Districts') +
      tag('District ' + number(i + 1) + '  /  ' + d.depth + ' m') +
      layout(d.name, '<p>' + d.story + '</p>') +
      '<div class="brief"><b>' +
      d.jobs.map((j) => j[1]).join(' → ') +
      '</b><span>' +
      d.hazard +
      '</span><em>You have 60 seconds of air. Borrow up to 28 seconds at an amber window. Leave 16 for the family.</em></div>' +
      (progress.logs?.[i] && d.log
        ? '<div class="brief"><b>Recovered · ' + d.log[3] + '</b>“' + d.log[4] + '”</div>'
        : '') +
      (touchUI
        ? touchGuide()
        : '<p><kbd>W A S D</kbd> Swim &nbsp; <kbd>Mouse / arrows</kbd> Look &nbsp; <kbd>Space</kbd> Rise &nbsp; <kbd>Q</kbd> Dive<br><kbd>E</kbd> Use / borrow &nbsp; <kbd>X</kbd> Return air &nbsp; <kbd>M</kbd> Chart<br><kbd>Click / F</kbd> Pulse beam &nbsp; <kbd>Shift</kbd> Burst &nbsp; <kbd>C</kbd> Silent</p>') +
      cta(primary('begin', 'Enter water'), button('manual', 'Field manual', 'secondary')),
  );
}
function manual() {
  page(
    'manual',
    back(from) +
      tag('Municipal diving service') +
      layout(
        'Field manual',
        '<p>Follow the mint diamond. Swim within 3.8 m of a station to work it. At a pressure valve, tap ' +
          (touchUI ? 'the hand' : 'E') +
          ' twice on separate passes through green. Wrong timing costs air.</p>',
      ) +
      (touchUI
        ? touchGuide()
        : '<div class="bindings">' +
          [
            ['W A S D', 'Swim'],
            ['Mouse / ↑ ↓ ← →', 'Look'],
            ['Space / Q', 'Rise / sink'],
            ['Shift', 'Burst swim'],
            ['C', 'Swim quietly'],
            ['Click / F', 'Pulse beam'],
            ['V', 'Vent decoy · 8 s'],
            ['R', 'Sonar'],
            ['E', 'Use / draw air'],
            ['X', 'Give air back'],
            ['M', 'District chart'],
            ['J', 'Wildlife journal'],
            ['1 2 3', 'Play a note'],
            ['Esc / P', 'Pause'],
          ]
            .map(([k, t]) => '<span>' + t + '<kbd>' + k + '</kbd></span>')
            .join('') +
          '</div>') +
      '<p>A coral reticle marks a threat. ' +
      (touchUI
        ? 'Drag the fire button to aim as you shoot. Each lit arc is one charge. '
        : 'Click or press F to fire the visor beam. ') +
      'Stingers and Rakers dissolve in one pulse. Lantern maws need two hits. Each charge takes 4.5 seconds to return. The noise draws other hunters.</p>' +
      '<p>Watch an animal through the reticle to log it. Identify three different species in one dive to repair one seal and refill the beam. A white cross marks a recorder. Recovering it patches one seal and attracts hunters.</p>' +
      '<p>At an amber wheel, ' +
      (touchUI
        ? 'hold the hand icon to borrow air. Hold the curved arrow to give it back.'
        : 'hold E to borrow air. Hold X to give it back.') +
      ' Flow stops at 16 s. Release and hold again to draw from the reserve. Restore it before ringing the bell to save the household.</p>' +
      '<p>The first time a flat runs dry, the pipe calls the hunters and vents two gold-rimmed bubbles. Swim through each within 45 seconds for 10 s of air. Leave space in your tank. Giving air back won’t erase a name from your dive record.</p>' +
      '<div class="brief"><span>Open the chart to pin a home. Sonar reveals hunters for five seconds and draws them to your position. A bubble decoy costs 8 s of air and distracts hunters for 6 s. Break sight behind a building and swim quietly.</span><span>A bite costs 13 s and one seal. A sting costs 7 s and one seal. The third hit ends the dive.</span>' +
      (touchUI
        ? '<span>Burst and silent swimming stay on until you tap again, switch modes or pause. The hand appears within reach of a coupling. At the choir bell, tap the notes in order.</span>'
        : '<span>Move the mouse to look. If you reach the edge, leave the pointer there to keep turning. Arrow keys also turn the view.</span>') +
      '</div>',
  );
}
function settings() {
  page(
    'settings',
    back(from) +
      layout(
        'Settings',
        '<label class="setting">Look sensitivity <input data-pref="sensitivity" type="range" min=".25" max="2.5" step=".05" value="' +
          pref.sensitivity +
          '"></label>' +
          '<label class="setting">Render resolution<select data-pref="scale"><option value="auto" ' +
          (pref.auto ? 'selected' : '') +
          '>Auto</option>' +
          [0.6, 0.8, 1]
            .map(
              (n) =>
                '<option value="' +
                n +
                '" ' +
                (!pref.auto && pref.scale === n ? 'selected' : '') +
                '>' +
                n * 100 +
                '%</option>',
            )
            .join('') +
          '</select></label>' +
          '<label class="setting">Camera sway<input data-pref="bob" type="checkbox" ' +
          (pref.bob ? 'checked' : '') +
          '></label>' +
          '<label class="setting">Underwater sound<input data-pref="audio" type="checkbox" ' +
          (pref.audio ? 'checked' : '') +
          '></label>',
      ) +
      '<div class="brief"><span>Auto adjusts the resolution as you swim. This browser saves your settings and completed dives.</span></div>',
  );
}
function journal(i = journalIdx) {
  if (!s || s.end) return;
  const entries = entriesFor(s);
  journalIdx = (i + entries.length) % entries.length;
  const entry = entries[journalIdx],
    hazard = journalIdx >= 9;
  const logged = s.survey.has(entry[0]);
  page(
    'journal',
    '<div class="cabinet"><div class="folio">' +
      back('resume', 'Return to dive') +
      tag(
        'Wildlife journal &nbsp; / &nbsp; ' + number(journalIdx + 1) + ' of ' + number(entries.length),
      ) +
      layout(entry[0], '<div class="habitat">' + entry[1] + '</div><p>' + entry[2] + '</p>') +
      '<div class="brief"><b>' +
      (hazard
        ? 'Dangerous species'
        : logged
          ? 'Sighted on this dive'
          : progress.species?.[entry[0]]
            ? 'Sighted on a previous dive'
            : 'No sighting recorded') +
      '</b><span>' +
      (s.survey.size >= 3
        ? 'Survey complete · ' + s.survey.size + ' species logged'
        : s.survey.size +
          ' / 3 surveyed · Watch a harmless animal through the reticle to record it. Log three species in one dive to repair a seal and refill the beam.') +
      '</span></div>' +
      '<div class="bookNav">' +
      button('previous', icon('back') + 'Previous', 'secondary') +
      button('next', 'Next' + icon('arrow'), 'secondary') +
      '</div></div>' +
      '<div class="specimen"><div id="plate"></div><small>Drag specimen to rotate</small></div></div>',
  );
  journalModel = mountSpecimen(world, s, entry, $('plate'), !pref.bob);
  function animate(now) {
    if (view !== 'journal') return;
    journalModel.frame(now);
    requestId = requestAnimationFrame(animate);
  }
  requestId = requestAnimationFrame(animate);
}
function pause() {
  if (!s || s.end) return;
  page(
    'pause',
    tag('Municipal diving service  /  ' + s.d.name) +
      layout(
        'Dive paused',
        '<div class="mainmenu">' +
          button('resume', 'Resume dive') +
          button('map', 'District chart') +
          button('journal', 'Wildlife journal') +
          button('manual', 'Field manual') +
          button('settings', 'Settings') +
          button('retry', 'Restart district') +
          button('leave', 'End dive') +
          '</div>',
      ),
  );
}
function map() {
  if (!s || s.end) return;
  const pin = s.pin;
  page(
    'chart',
    '<div class="chartLayout"><div>' +
      tag('District ' + number(which + 1) + '  /  ' + Math.ceil(s.air) + ' s air') +
      layout(
        s.d.name,
        '<p>' +
          s.d.hazard +
          '</p><div class="brief">' +
          s.jobs
            .map(
              (j, i) =>
                '<span class="' +
                (j === s.job ? 'current' : j.done ? 'done' : '') +
                '">' +
                (j.done ? '✓' : number(i + 1)) +
                ' &nbsp; ' +
                j.name +
                ' · ' +
                Math.round(j.p.distanceTo(s.p)) +
                ' m · ' +
                (s.d.depth - j.p.y) +
                ' m deep</span>',
            )
            .join('') +
          (s.code.length ? '<em>Call &nbsp; ' + s.code.map((i) => notes[i]).join(' → ') + '</em>' : '') +
          '</div><p>' +
          (pin?.cache
            ? 'Recorder marked. Recover the tape to repair one seal. The signal attracts hunters.'
            : pin
              ? pin.resident +
                ' · Flat ' +
                pin.name +
                ' · ' +
                Math.ceil(pin.air) +
                ' s left · ' +
                Math.max(0, Math.floor(pin.air - RESERVE)) +
                ' s to spare.'
              : s.cache?.done
                ? '“' + s.d.log[4] + '”'
                : 'Pin an amber home or the white recorder cross.') +
          '</p><p class="species">Survey · ' +
          (s.survey.size ? [...s.survey].join(' / ') : 'Look at three species to patch your suit.') +
          '</p>',
      ) +
      cta(
        primary('resume', 'Back to dive'),
        pin ? button('unpin', 'Clear pin', 'secondary') : button('pause', 'Pause menu', 'secondary'),
      ) +
      '</div><div>' +
      chart(s) +
      '<div class="legend">▲ You　✚ Tape <b>◆ Station</b><em>● Home</em><span class="jelly">● Jelly</span></div></div></div>',
  );
}
function diveRecord(s) {
  const { title, line, names } = reckoning(s);
  const count = s.drained.length;
  const marks = s.homes.map((_, i) => (i < count ? '<i class="empty"></i>' : '<i></i>')).join('');
  const stats = [
    ['Residents drained', count],
    ['Homes safe', s.safe + ' / ' + s.homes.length],
    ['Bubbles caught', s.collected],
    ['Creatures killed', s.defeated],
    ['Species observed', s.survey.size],
  ];
  return `<section class="report ${count ? 'dark' : ''}">
    <div class="verdict"><small>Dive title</small><span aria-hidden="true">${marks}</span></div>
    <h3>${title}</h3>
    <p>${line}</p>
    ${names ? '<div class="names">' + names + '</div>' : ''}
    <dl>${stats.map(([label, n]) => '<div><dt>' + label + '</dt><dd>' + n + '</dd></div>').join('')}</dl>
    <div class="logline">
      ${Math.floor(s.time / 60)}m ${Math.floor(s.time % 60)}s · ${Math.round(s.distance || 0)} m travelled ·
      ${Math.ceil(s.taken)} s borrowed · +${BREATH * s.collected} s from bubbles
    </div>
    ${s.cache?.done ? '<em>Tape recovered · ' + s.d.log[3] + '</em>' : ''}
  </section>`;
}
function endScreen(reason) {
  const complete = reason === 'complete',
    lastSector = which === districts.length - 1;
  const stats = diveRecord(s);
  if (complete) {
    progress.unlocked = Math.min(districts.length - 1, Math.max(progress.unlocked, which + 1));
    const record = progress.records[which];
    if (!record || s.safe >= record.saved)
      progress.records[which] = { saved: s.safe, time: Math.ceil(s.time) };
    save();
    const all = Object.values(progress.records).reduce((a, b) => a + b.saved, 0),
      count = districts.reduce((a, b) => a + b.homes.length, 0);
    page(
      'ending',
      tag(s.d.name + '  /  Line restored') +
        layout(
          lastSector ? 'The city breathes' : 'Bell answered',
          '<p>' +
            (lastSector
              ? all === count && !s.drained.length && s.safe === s.homes.length
                ? 'Every window shines. For the first time in years, the people under the water open their mouths to sing. Beneath the pump, another city sings back.'
                : 'Across your best crossings, ' +
                  all +
                  ' of ' +
                  count +
                  ' households kept their reserves. The pump begins to turn. Behind the dark windows, pale shapes start to applaud.'
              : 'The pressure doors unlock below you. ' +
                districts[which + 1].name +
                ' is now accessible.') +
            '</p>',
        ) +
        stats +
        cta(
          lastSector
            ? primary('districts', 'View districts')
            : primary('brief-' + (which + 1), 'Next district'),
          button('retry', 'Replay', 'secondary'),
          button('home', 'Main menu'),
        ),
    );
  } else {
    const hint =
      reason === 'Out of air'
        ? 'Check the chart before you set out. Pin an occupied flat along your route. Burst swimming costs more than twice the air.'
        : reason === 'Seal hardened'
          ? 'Fill your tank before lifting the seal. Take a direct route to the turbine.'
          : reason === 'Jellyfish sting'
            ? 'Move above the jellyfish. The filaments hang three metres below their bells.'
            : 'A hunter can hear a burst swim from across a street. Break line of sight. Switch to silent swimming to dim your suit.';
    page(
      'ending',
      tag(s.d.name + '  /  Signal lost') +
        layout(reason, '<p>' + hint + '</p>') +
        stats +
        cta(primary('retry', 'Retry district'), button('home', 'Main menu', 'secondary')),
    );
  }
}
function onEvent(k, msg, n) {
  sound.cue(k, n);
  if (k === 'whale') return;
  if (k === 'release' || k === 'inhale') hud.breathUntil = s.time + 2.5;
  if (k === 'danger' && s.time < hud.breathUntil) return;
  if (k === 'death' || k === 'clear') {
    endScreen(msg);
    return;
  }
  if (k === 'survey') {
    progress.species ??= {};
    for (const name of s.survey) progress.species[name] = true;
    save();
  }
  if (k === 'record') {
    progress.logs ??= {};
    progress.logs[which] = true;
    save();
  }
  hud.say(
    msg,
    k === 'record' ? 9 : ['danger', 'beam', 'dissolve', 'strike', 'survey'].includes(k) ? 2.2 : 4,
  );
}
function capture() {
  if (touchUI || !canvas.requestPointerLock || document.pointerLockElement) return;
  try {
    canvas.requestPointerLock()?.catch(() => {});
  } catch {}
}
function setup(i) {
  which = i;
  page('loading', tag('Descending') + layout(districts[i].name, '<p>Pressurizing the suit…</p>'));
  try {
    if (!world) {
      world = rendererFor(canvas);
      plankton(world);
      gear = equipment(world);
    }
    world.resize(renderScale());
    if (root) release(root, world.material);
    root = new T.Group();
    world.scene.add(root);
    journalIdx = 0;
    s = new Dive(i, onEvent);
    world.setLevel(s.d);
    env = city(world, s.d, i, root, s.homes, s.jobs);
    s.blocks = env.blocks;
    life = seaLife(world, s.d, i, root, s);
    world.cast(root);
    hud = new Instruments(s);
    hud.say(
      touchUI
        ? 'Swipe to look · Drag the fire button to aim'
        : 'Mouse or arrows to look · Click or F to fire · M for chart',
      7,
    );
    document.body.classList.add('playing');
    resume();
  } catch (error) {
    console.error(error);
    if (root) release(root, world.material);
    root = null;
    s = null;
    document.body.classList.remove('playing');
    page(
      'error',
      layout(
        'Cannot start the dive',
        '<p>This game uses WebGL 2. Open it in a current desktop browser with graphics acceleration enabled.</p>',
      ) + cta(button('home', 'Main menu', 'primary')),
    );
  }
}
function resume() {
  closeBook();
  if (!s || s.end) return;
  view = 'play';
  screen.hidden = true;
  $('utils').hidden = true;
  $('hud').hidden = false;
  $('mask').hidden = false;
  clearInputs();
  last = 0;
  quality.clear();
  capture();
  cancelAnimationFrame(requestId);
  requestId = requestAnimationFrame(frame);
}
function frame(now) {
  if (view !== 'play') return;
  const dt = last ? clamp((now - last) / 1000, 0, 0.12) : 0;
  last = now;
  for (let left = dt; left > 0; left -= 1 / 60) s.step(Math.min(1 / 60, left), keys);
  if (s.end) return;
  if (pref.auto && s.time > 0.35 && quality.sample(dt)) world.resize(renderScale());
  const c = world.camera,
    t = s.time,
    bob = pref.bob ? 0.011 : 0;
  c.position.copy(s.p);
  c.position.y += bob * (3.3 * Math.sin(t * 1.9) + s.cruise * 5.5 * Math.sin(s.stroke));
  c.rotation.set(
    s.pitch + bob * 0.35 * Math.cos(t * 1.51),
    -s.yaw,
    bob *
      (Math.sin(t * 1.13) +
        s.hurt * 8 * Math.sin(t * 38) +
        s.bank * 91 +
        s.cruise * 1.07 * Math.cos(s.stroke * 0.5)),
    'YXZ',
  );
  gear(s, t, dt, pref.bob);
  sound.update(s);
  env.update(s, t);
  life(t, dt);
  world.uniforms.origin.value.copy(s.origin);
  world.draw(
    t,
    s.mode !== 'Silent',
    t - s.ping < 3 ? (t - s.ping) * 27 : -8,
    s.hurt,
    s.air / 90,
    pref.bob ? 1 : 0,
  );
  hud.update(c);
  pad?.update(s);
  requestId = requestAnimationFrame(frame);
}
function action(id) {
  if (!id) return;
  if (id === 'full') {
    if (document.fullscreenElement) document.exitFullscreen();
    else document.documentElement.requestFullscreen?.().catch(() => {});
    return;
  }
  if (id === 'sound') {
    pref.audio = !pref.audio;
    save();
    updateSound();
    sound.open(pref.audio);
    const check = document.querySelector('[data-pref=audio]');
    if (check) check.checked = pref.audio;
    return;
  }
  document.querySelector('.footnote')?.remove();
  sound.open(pref.audio);
  if (id.startsWith('brief-')) {
    brief(Number(id.slice(6)));
    return;
  }
  if (id === 'tape') {
    s.pin = s.cache;
    map();
    return;
  }
  if (id.startsWith('pin-')) {
    s.pin = s.homes[Number(id.slice(4))];
    map();
    return;
  }
  if (id === 'manual' || id === 'settings') from = view;
  const routes = {
    manual,
    settings,
    home,
    districts: districtsMenu,
    brief: () => brief(selected),
    begin: () => setup(selected),
    retry: () => setup(which),
    journal,
    previous: () => journal(journalIdx - 1),
    next: () => journal(journalIdx + 1),
    map,
    pause,
    resume,
    unpin: () => {
      s.pin = null;
      map();
    },
    leave: () =>
      page(
        'leave',
        layout(
          'End dive?',
          '<p>You’ll lose progress on this crossing. Unlocked districts stay available.</p>',
        ) + cta(primary('resume', 'Stay underwater'), button('home', 'End dive', 'secondary')),
      ),
  };
  routes[id]?.();
}
document.addEventListener('click', (ev) => {
  const key = ev.target.closest('#prompt [data-key]')?.dataset.key;
  if (key && view === 'play') s.action(key);
  else action(ev.target.closest('[data-action]')?.dataset.action);
});
document.addEventListener('change', (e) => {
  const input = e.target,
    k = input.dataset.pref;
  if (!k) return;
  if (k === 'scale') {
    pref.auto = input.value === 'auto';
    if (!pref.auto) pref.scale = Number(input.value);
    quality.clear();
    world?.resize(renderScale());
  } else if (k === 'bob' || k === 'audio') pref[k] = input.checked;
  else if (k === 'sensitivity') pref.sensitivity = Number(input.value);
  else return;
  save();
  sound.open(pref.audio);
  updateSound();
});
document.addEventListener('keydown', (ev) => {
  const k = ev.code;
  if (view === 'play') {
    if (k.startsWith('Arrow')) {
      ev.preventDefault();
      keys.edgeX = keys.edgeY = 0;
    }
    if (ev.repeat || (ev.ctrlKey && k !== 'ControlLeft')) return;
    // Keep quick key taps that start and finish between rendered frames.
    if (k.startsWith('Arrow')) (keys.taps ??= {})[k] = true;
    if (['Escape', 'KeyP', 'KeyM', 'Space', 'Tab'].includes(k)) ev.preventDefault();
    if (k === 'Escape' || k === 'KeyP') {
      pause();
      return;
    }
    if (k === 'KeyM' || k === 'Tab') {
      map();
      return;
    }
    if (k === 'KeyJ') {
      journal();
      return;
    }
    keys[k] = true;
    s.action(k);
  } else if (!ev.repeat) {
    if (view === 'journal' && (k === 'Escape' || k === 'KeyJ')) {
      ev.preventDefault();
      resume();
    } else if (view === 'journal' && (k === 'ArrowLeft' || k === 'ArrowRight')) {
      ev.preventDefault();
      journal(journalIdx + (k === 'ArrowLeft' ? -1 : 1));
    } else if (view === 'chart' && (k === 'KeyM' || k === 'Escape')) {
      ev.preventDefault();
      resume();
    } else if (view === 'pause' && (k === 'Escape' || k === 'KeyP')) resume();
    else if (view === 'leave' && k === 'Escape') pause();
    else if (k === 'Escape' && view !== 'home')
      action(panel.querySelector('.back')?.dataset.action || 'home');
    else if (k === 'Enter' && ev.target.matches('g.house')) action(ev.target.dataset.action);
  }
});
document.addEventListener('keyup', (e) => {
  keys[e.code] = false;
});
document.addEventListener('pointerlockchange', () => {
  if (document.pointerLockElement === canvas) {
    wasLocked = true;
    keys.edgeX = keys.edgeY = 0;
  } else if (wasLocked && view === 'play') {
    wasLocked = false;
    pause();
  }
});
function turn(dx, dy) {
  if (view !== 'play') return;
  const gain = pref.sensitivity * (touchUI ? 0.005 : 0.00236);
  s.yaw += dx * gain;
  s.pitch = clamp(s.pitch - dy * gain, -1.535, 1.535);
}
document.addEventListener('mousemove', (e) => {
  if (view !== 'play') return;
  if (document.pointerLockElement === canvas) {
    turn(e.movementX, e.movementY);
    return;
  }
  if (touchUI || look || e.sourceCapabilities?.firesTouchEvents) return;
  // Uncaptured mice still control the view without holding any button.
  // The outer strip keeps turning past the edge of an embedded viewport.
  const dx = lastMouse ? e.clientX - lastMouse.x : e.movementX || 0;
  const dy = lastMouse ? e.clientY - lastMouse.y : e.movementY || 0;
  lastMouse = { x: e.clientX, y: e.clientY };
  if (Math.abs(dx) + Math.abs(dy) < Math.max(700, innerWidth * 0.75)) turn(dx, dy);
  const edge = (coord, size) =>
    Math.sign(coord - size / 2) * clamp((Math.abs(coord - size / 2) - size / 2 + 30) / 30) ** 2;
  keys.edgeX = edge(e.clientX, innerWidth) * 2.22 * pref.sensitivity;
  keys.edgeY = -edge(e.clientY, innerHeight) * 1.65 * pref.sensitivity;
});
document.addEventListener('mouseleave', () => {
  keys.edgeX = keys.edgeY = 0;
  lastMouse = null;
  if (!document.pointerLockElement) keys.Fire = false;
});
canvas.addEventListener('pointerdown', (e) => {
  if (view !== 'play') return;
  if (e.pointerType === 'mouse') {
    if (e.button === 0) {
      keys.Fire = true;
      s.action('Fire');
      if (!document.pointerLockElement) capture();
    }
    return;
  }
  if (look) return;
  look = { id: e.pointerId, x: e.clientX, y: e.clientY };
  canvas.setPointerCapture(e.pointerId);
});
document.addEventListener('pointermove', (e) => {
  if (view !== 'play' || document.pointerLockElement) return;
  if (look?.id === e.pointerId) {
    turn(e.clientX - look.x, e.clientY - look.y);
    look.x = e.clientX;
    look.y = e.clientY;
  }
});
for (const type of ['pointerup', 'pointercancel', 'lostpointercapture'])
  document.addEventListener(type, (e) => {
    if (e.pointerType === 'mouse') keys.Fire = false;
    if (look?.id === e.pointerId) look = null;
  });
window.addEventListener('blur', () => {
  if (view === 'play') pause();
});
document.addEventListener('visibilitychange', () => {
  if (document.hidden) {
    if (view === 'play') pause();
    sound.a?.suspend();
  } else if (pref.audio) sound.a?.resume();
});
window.addEventListener('resize', () => {
  if (journalModel) journalModel.resize();
  else world?.resize(renderScale());
});
if (!document.fullscreenEnabled) $('utils').lastElementChild.hidden = true;
updateSound();
home();
