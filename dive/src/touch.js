export const touchUI =
  matchMedia('(pointer: coarse)').matches ||
  /Android|Mobile|iPad|iPhone|iPod/.test(navigator.userAgent) ||
  (navigator.maxTouchPoints > 1 && /Macintosh/.test(navigator.userAgent));

// The same marks appear on the controls, in the briefing and at couplings.
const paths = {
  KeyF: 'M12 2v3m0 14v3M2 12h3m14 0h3M9 4.6a8 8 0 0 0-4.4 4.4m0 6A8 8 0 0 0 9 19.4m6 0a8 8 0 0 0 4.4-4.4m0-6A8 8 0 0 0 15 4.6M13.6 7.5 9 13h3l-1.4 3.5 4.5-5.4H12Z',
  KeyR: 'M12 11a1 1 0 1 0 0 2 1 1 0 1 0 0-2M8 8a5.7 5.7 0 0 0 0 8m8 0a5.7 5.7 0 0 0 0-8M5 5a10 10 0 0 0 0 14m14 0a10 10 0 0 0 0-14',
  ShiftLeft: 'M3 5l7 7-7 7m8-14 7 7-7 7',
  KeyC: 'M3 3l18 18M5.8 6.1 2 9v6h4l6 5v-7m0-6V4L9.5 6M16 8q3 3 1.5 6M19 5q4.5 4 2 12',
  KeyV: 'M13.5 15.5a5.5 5.5 0 1 1-11 0 5.5 5.5 0 1 1 11 0M20.5 6.5a3.5 3.5 0 1 1-7 0 3.5 3.5 0 0 1 7 0M21 16a1.5 1.5 0 1 1-3 0 1.5 1.5 0 0 1 3 0M6 15q0-1.5 1.6-1.9',
  Space: 'M5 12l7-7 7 7m-14 6 7-7 7 7',
  KeyQ: 'M5 6l7 7 7-7m-14 6 7 7 7-7',
  KeyE: 'M7 13V5a1.6 1.6 0 0 1 3.2 0v5-7a1.6 1.6 0 0 1 3.2 0v7-5a1.6 1.6 0 0 1 3.2 0v6-3a1.6 1.6 0 0 1 3.2 0v6a7.5 7.5 0 0 1-13.3 5l-4-5.6Q1.4 10 5 11Z',
  KeyX: 'M9 4 3 10l6 6M4 10h10q7 0 7 7v2',
  map: 'M2 6l7-3 6 3 7-3v15l-7 3-6-3-7 3ZM9 3v15m6-12v15',
  pause: 'M8 5v14m8-14v14',
  journal: 'M12 6Q8 3 2 5v14q6-2 10 1 4-3 10-1V5q-6-2-10 1v14',
  rotate: 'M3 9a8 8 0 0 1 8-7m-3 4 3-4-4-1M21 15a8 8 0 0 1-8 7m3-4-3 4 4 1M3 14l11-9 6 7-11 9Z',
};
export const glyph = (key) =>
  '<svg aria-hidden="true" viewBox="0 0 24 24" class="glyph ' +
  key +
  '"><path d="' +
  paths[key] +
  '"/></svg>';
export const landscapeHint =
  '<div class="rotate-hint">' +
  glyph('rotate') +
  '<span>Rotate to landscape for a wider view.</span></div>';
const bindings = {
  KeyF: ['Beam', 'Fire · hold to repeat'],
  KeyR: ['Ping', 'Ping sonar'],
  ShiftLeft: ['Burst', 'Toggle burst'],
  KeyC: ['Quiet', 'Toggle silent swim'],
  KeyV: ['Decoy', 'Decoy · costs 8 s'],
  KeyE: ['Use', 'Hold to use or borrow'],
  KeyX: ['Return air', 'Hold to return air'],
  Space: ['Rise'],
  KeyQ: ['Dive'],
};
export function touchGuide() {
  return (
    '<p>Swim with the left stick. Swipe to look. Slide up or down on the rocker to change depth.</p><div class="pad-guide">' +
    ['KeyF', 'KeyR', 'ShiftLeft', 'KeyC', 'KeyV', 'KeyE', 'KeyX']
      .map((key) => '<span>' + glyph(key) + bindings[key][1] + '</span>')
      .join('') +
    '</div>'
  );
}

export function mountPad(keys, action, turn) {
  const touch = document.getElementById('touch');
  document.body.classList.add('touch-ui');
  for (const tool of document.querySelectorAll('#tools button')) {
    tool.setAttribute('aria-label', tool.lastChild.textContent.trim());
    tool.innerHTML = glyph(tool.dataset.action);
  }
  const buttons = {};
  const controls = document.getElementById('pads');
  const rocker = document.getElementById('rocker');
  const stick = document.getElementById('stick');
  const stickCap = stick.firstElementChild;
  const toggles = ['ShiftLeft', 'KeyC'];
  // Track each thumb separately. A captured drag can leave the button and still release.
  const pointers = new Map();
  for (const [key, [name]] of Object.entries(bindings)) {
    const b = document.createElement('button');
    b.dataset.key = key;
    b.setAttribute('aria-label', name);
    b.innerHTML = glyph(key);
    if (key === 'KeyF') b.innerHTML += '<i></i><i></i>';
    if (toggles.includes(key)) b.setAttribute('aria-pressed', 'false');
    if (key === 'KeyE' || key === 'KeyX') b.hidden = true;
    (key === 'Space' || key === 'KeyQ' ? rocker : controls).append(b);
    buttons[key] = b;
  }
  function toggle(key) {
    keys.swimMode = keys.swimMode === key ? null : key;
    for (const k of toggles) buttons[k].setAttribute('aria-pressed', keys.swimMode === k);
  }
  function hold(key, down) {
    buttons[key].classList.toggle('held', down);
    keys[key] = down;
  }
  // Geometry is measured once on contact, never in the render loop.
  function move(e) {
    const p = pointers.get(e.pointerId);
    if (!p) return;
    if (p.stick) {
      const x = e.clientX - p.x,
        y = e.clientY - p.y;
      const scale = Math.max(p.radius, Math.hypot(x, y));
      keys.side = x / scale;
      keys.forward = -y / scale;
      stickCap.style.transform =
        'translate(' + keys.side * p.radius + 'px,' + -keys.forward * p.radius + 'px)';
    } else if (p.rocker) {
      const y = e.clientY - p.mid;
      const key = y < -4 ? 'Space' : y > 4 ? 'KeyQ' : null;
      if (key !== p.key) {
        if (p.key) hold(p.key, false);
        if (key) hold(key, true);
        p.key = key;
      }
    } else if (p.key === 'KeyF') {
      turn(e.clientX - p.x, e.clientY - p.y);
      p.x = e.clientX;
      p.y = e.clientY;
    }
  }
  function release(id) {
    const p = pointers.get(id);
    if (!p) return;
    pointers.delete(id);
    if (p.stick) {
      keys.forward = keys.side = 0;
      stickCap.style.transform = 'none';
    } else if (p.key) hold(p.key, false);
  }
  touch.onpointerdown = (e) => {
    const b = e.target.closest('button');
    const target = b?.parentElement === rocker ? rocker : b || e.target.closest('#stick');
    if (!target) return;
    e.preventDefault();
    const key = b?.dataset.key;
    if (toggles.includes(key)) return toggle(key);
    for (const p of pointers.values()) if (p.target === target) return;
    target.setPointerCapture(e.pointerId);
    const p = { target, key, x: e.clientX, y: e.clientY };
    pointers.set(e.pointerId, p);
    if (target === stick) {
      const r = stick.getBoundingClientRect();
      Object.assign(p, {
        stick: true,
        x: r.left + r.width / 2,
        y: r.top + r.height / 2,
        radius: r.width * 0.31,
      });
      move(e);
    } else if (target === rocker) {
      const r = rocker.getBoundingClientRect();
      Object.assign(p, { rocker: true, key: null, mid: r.top + r.height / 2 });
      move(e);
    } else {
      hold(key, true);
      action(key);
    }
  };
  touch.onpointermove = move;
  for (const event of ['pointerup', 'pointercancel', 'lostpointercapture'])
    touch.addEventListener(event, (e) => release(e.pointerId));
  touch.oncontextmenu = (e) => e.preventDefault();
  const cooldown = (key, seconds) => {
    const value = seconds > 0 ? String(Math.ceil(seconds)) : '';
    if (buttons[key].dataset.cooldown !== value) buttons[key].dataset.cooldown = value;
  };
  return {
    reset() {
      for (const id of pointers.keys()) release(id);
      for (const k of toggles) buttons[k].setAttribute('aria-pressed', 'false');
    },
    update(s) {
      const near = s.near;
      const hideUse = !near || near.type === 'code' || (near.home === true && near.air <= 0);
      const hideReturn = !near?.home;
      if (buttons.KeyE.hidden !== hideUse || buttons.KeyX.hidden !== hideReturn) {
        buttons.KeyE.hidden = hideUse;
        buttons.KeyX.hidden = hideReturn;
        for (const [id, p] of pointers) if (p.target.hidden) release(id);
      }
      const charges = String(s.pulse.units);
      if (buttons.KeyF.dataset.charges !== charges) buttons.KeyF.dataset.charges = charges;
      cooldown('KeyF', s.pulse.units ? 0 : s.pulse.refill - s.time);
      cooldown('KeyR', s.ping + 10 - s.time);
      cooldown('KeyV', s.vent + 16 - s.time);
    },
  };
}
