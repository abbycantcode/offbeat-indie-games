import { archaeology } from './patina.js';
import { cabinet } from './instruments.js';
import * as T from 'three';
import { Vector3 as V } from 'three';
import { Batch, tau, halo } from './mesh.js';
import { rng, sand, radius, RESERVE } from './districts.js';

const rust = 0x92583b,
  coal = 0x34322c,
  cream = 0xbab696,
  wood = 0x806248,
  stone = 0x918c78,
  bronze = 0xc18a4d,
  verdigris = 0x617961,
  ink = 0x101d1e,
  gold = [1.9, 1.19, 0.45],
  mint = [0.31, 1.45, 1.35];
const half = Math.PI / 2;
export function city(world, d, index, root, homes, jobs) {
  const rand = rng(d.seed),
    decay = rng(d.seed + 13),
    rnd = (a, b) => a + (b - a) * rand(),
    mat = world.material;
  const blocks = [],
    glows = [],
    air = [],
    ports = [];
  const shine = (x, y, z, sz, col, alpha = 1) => {
    const g = halo(root, new V(x, y, z), sz, col, alpha);
    glows.push(g);
    return g;
  };
  const reserved = [...homes, ...jobs].map((o) => o.p);
  const [bx, by, bz] = d.bell;
  let B = new Batch();
  const finish = () => {
    if (B.k.length) B.mesh(mat, root);
    B = new Batch();
  };
  function block(x, z, w, l, h, base = -3) {
    blocks.push({ x, z, w: w / 2, l: l / 2, h, base });
    world.shadow(x, z, w * 1.14, l * 1.18);
  }
  function free(x, z, w, l, margin = 3) {
    return (
      !blocks.some(
        (b) => Math.abs(b.x - x) < b.w + w / 2 + margin && Math.abs(b.z - z) < b.l + l / 2 + margin,
      ) &&
      !reserved.some((p) => Math.abs(p.x - x) < w / 2 + 4 && Math.abs(p.z - z) < l / 2 + 4) &&
      Math.abs(x) > w / 2 + 5
    );
  }
  function cable(a, b, slump, r = 0.052, c = coal, N = 12) {
    let last = a;
    for (let i = 1; i <= N; i++) {
      let t = i / N,
        cur = a.clone().lerp(b, t);
      cur.y -= 4 * t * (1 - t) * slump;
      B.bar(last, cur, r, c, 2, r < 0.044);
      last = cur;
    }
  }
  function dirt(x, y, z, r) {
    for (let i = 0; i < 7; i++) {
      let c = rnd(0.07, 0.42) * r;
      B.rock(
        x + rnd(-1, 1) * r,
        y + 0.08,
        z + rnd(-1, 1) * r,
        c,
        c * rnd(0.5, 1.3),
        c,
        rand() > 0.3 ? stone : 0x817458,
        3,
        rand(),
        i,
      );
    }
  }
  function house(x, z, h, w, L, home = null, tower = false) {
    const front = z + L / 2;
    const decor = () => decay();
    const floors = tower ? 4 : 3;
    const shade = tower ? 0xc7c6b5 : 0xb1afa2;
    block(x, z, w + 0.28, L + 0.25, h + (tower ? 0.25 : 1.45));
    B.box(x, h / 2 - 0.27, z, w, h + 0.54, L, shade, tower ? 17 : 16);
    const cols = tower ? 4 : 3;
    for (let f = 0; f < floors; f++) {
      const y = h - ((f + 0.5) * (h + 0.54)) / floors;
      B.box(x, y - (h / floors) * 0.468, z, w + 0.21, 0.105, L + 0.22, stone, 3);
      for (let j = 0; j < cols; j++) {
        const xx = x + ((j + 0.5) / cols - 0.5) * w;
        if (f === floors - 1 && j === 1 && !tower) {
          B.box(xx, 1.49, front + 0.09, 1.86, 3.12, 0.2, coal, 1);
          B.box(xx, 1.52, front + 0.22, 1.53, 2.76, 0.075, 0x736953, 1);
          B.box(xx, 2.18, front + 0.29, 1.16, 1, 0.041, ink, 8);
          B.box(xx, 0.41, front + 0.9, 2.55, 0.38, 1.82, stone);
          B.box(xx, 0.12, front + 1.4, 3, 0.22, 2.4, stone);
          B.ball(xx + 0.58, 1.37, front + 0.31, 0.079, 0.075, 0.087, bronze, 5);
          continue;
        }
        const broken = decor() < 0.27;
        if (!tower) {
          B.box(xx, y - h * 0.105, front + 0.125, 1.94, 0.116, 0.32, cream, 3);
          B.box(xx, y + h * 0.122, front + 0.12, 1.96, 0.13, 0.28, 0x989078, 3);
          if (broken) B.box(xx, y - 0.21, front + 0.16, 1.89, 0.2, 0.11, wood, 1, 0, 0, 0.47 - decor());
          for (const dir of [-1, 1]) {
            B.box(xx + dir * 0.702, y, front + 0.076, 0.07, h * 0.219, 0.14, 0x936f49, 1);
          }
        }
      }
      if (tower && f !== floors - 1) {
        B.box(x, y - h / 8, front + 0.66, w + 0.44, 0.22, 1.51, stone);
        B.box(x, y - h / 8 + 0.92, front + 1.38, w + 0.27, 0.084, 0.092, rust, 2);
        for (let j = 0; j < 13; j++)
          if (decor() > 0.12)
            B.box(x + (j / 12 - 0.5) * w, y - h / 8 + 0.51, front + 1.38, 0.072, 0.91, 0.069, coal, 2);
      }
      for (let sign of [-1, 1]) {
        B.box(x + sign * (w * 0.5 - 0.07), y, front + 0.08, 0.2, h / floors, 0.17, cream, 1);
      }
    }
    if (!tower) {
      B.box(x, h + 0.79, z, w * 0.73, 1.65, L - 0.1, wood, 1);
      for (let s of [-1, 1]) {
        const pitch = 0.5,
          peak = h + 0.25 + w * 0.25 * Math.tan(pitch);
        B.box(x + w * 0.25 * s, peak, z, w * 0.6, 0.27, L + 1.21, 0x595346, 2, 0, 0, -pitch * s);
        B.box(x + w * 0.25 * s, peak, z + L / 2 + 0.59, w * 0.6, 0.32, 0.17, cream, 1, 0, 0, -pitch * s);
        B.tri(
          new V(x - w / 2, h, front + 0.02),
          new V(x + w / 2, h, front + 0.02),
          new V(x, h + 0.25 + w * 0.5 * Math.tan(pitch), front + 0.02),
          wood,
          1,
        );
      }
      B.box(x, h + 1.13, front + 0.095, 0.92, 1.4, 0.12, coal, 1);
      B.box(x - w * 0.27, h + 2.13, z - 1, 1, 3, 1, stone, 4);
      B.box(x - w * 0.27, h + 3.55, z - 1, 1.31, 0.33, 1.25, stone);
      B.box(x, 3.4, front + 1.32, w + 0.6, 0.19, 3.01, 0x756049, 1, 0.18);
      for (const i of [-0.48, -0.17, 0.17, 0.48])
        B.box(x + i * w, 1.65, front + 2.48, 0.18, 3.5, 0.18, cream, 1);
    } else {
      B.box(x, h, z, w + 0.74, 0.39, L + 0.74, stone);
      for (let s of [-1, 1]) B.box(x + s * (w / 2 - 0.1), h + 0.48, z, 0.27, 1.21, L, stone);
      B.tube(x + 2, h + 1.2, z, 1.6, 2.6, coal, 2);
      B.tube(x - 3, h + 2.7, z, 0.078, 5.5, coal, 2);
    }
    B.tube(x - w / 2 - 0.12, h * 0.5, front - 0.2, 0.19, h + 0.34, rust, 2);
    if (!home) return;
    const p = home.p,
      sy = p.y + 0.8,
      screenX = x + 1.67;
    // A moving waterline eats into a real lit window above the hose.
    const glass = new Batch();
    B.box(screenX, sy, front + 0.38, 3.1, 2.45, 0.21, coal, 1);
    glass.box(0, 1, 0, 2.73, 2, 0.062, [1.72, 0.91, 0.28], 20);
    const pane = glass.mesh(mat, root);
    pane.position.set(screenX, sy - 1, front + 0.52);
    for (const s of [-1, 0, 1]) B.box(screenX + s * 0.91, sy, front + 0.81, 0.062, 2.19, 0.09, coal, 1);
    B.box(screenX, sy, front + 0.81, 2.88, 0.087, 0.094, coal, 1);
    const light = shine(screenX, sy, front + 0.97, 6, 0xffb041, 0.58);
    B.tube(p.x, p.y - 0.75, p.z, 0.34, 1.5, rust, 2);
    B.tube(p.x, p.y - 1.35, p.z, 0.56, 0.32, bronze, 5);
    B.tube(p.x, p.y, p.z, 0.64, 0.54, 0x191e1e, 2, half);
    B.ring(p.x, p.y, p.z + 0.32, 0.63, [0.85, 0.48, 0.146], 6);
    B.ring(p.x, p.y, p.z + 0.03, 0.74, 0x72502f, 2);
    B.tube(p.x, p.y, p.z + 0.3, 0.18, 0.51, 0x7f412b, 2, half);
    B.tube(p.x, p.y, p.z + 0.578, 0.105, 0.063, 0x2b3235, 2, half);
    B.tube(p.x, p.y, p.z + 0.614, 0.061, 0.021, 0x835734, 5, half);
    for (let i = 0; i < 18; i++) {
      const a = (i * tau) / 18;
      B.tube(
        p.x + 0.55 * Math.sin(a),
        p.y + 0.55 * Math.cos(a),
        p.z + 0.28,
        0.028,
        0.047,
        0x6b512b,
        5,
        half,
      );
    }
    const spokes = new Batch();
    for (let j = 0; j < 3; j++) {
      const a = (j * tau) / 6;
      spokes.box(0, 0, 0, 0.072, 1.24, 0.064, 0x734029, 2, 0, 0, a);
      for (let side of [-1, 1])
        spokes.tube(
          -side * 0.615 * Math.sin(a),
          side * 0.615 * Math.cos(a),
          -0.041,
          0.062,
          0.17,
          0x95522e,
          2,
          half,
        );
    }
    spokes.ring(0, 0, 0, 0.621, 0x854329, 2);
    const wheel = spokes.mesh(mat, root);
    wheel.position.set(p.x, p.y, p.z + 0.42);
    cable(new V(p.x, p.y - 1.25, p.z), new V(x - 3, 1.4, front + 0.2), 1.6, 0.11, 0xbc5324);
    air.push({ home, pane, light, sy, wheel });
    world.shadow(x, p.z, 3, 2);
  }
  function signal(s) {
    const { x, y, z } = s.p;
    B.tube(x, (y - 2) / 2, z, 0.54, y + 1, coal, 2);
    B.tube(x, 0.26, z, 1.05, 0.48, rust, 2);
    for (let i = 1; i < y - 1; i += 1.5) B.tube(x, i, z, 0.66, 0.21, rust, 2);
    for (let sign of [-1, 1]) {
      B.bar(new V(x + sign * 2, -0.3, z), new V(x, y * 0.76, z), 0.16, rust);
      B.tube(x + sign * 0.84, y, z, 0.13, 2.4, bronze, 5);
      B.tube(x + sign * 0.84, y + 0.72, z, 0.15, 0.47, mint, 6);
    }
    const meter = cabinet(s, B, mat, root);
    ports.push({ s, meter, light: shine(x, y + 1.35, z + 0.17, 5, 0x4fffe4, 0.75) });
    world.shadow(x, z, 4, 3);
  }
  function bell() {
    const x = bx,
      z = bz,
      y = by;
    const profile = [
      [0, 5],
      [0.9, 4.95],
      [1.86, 4.53],
      [2.33, 4.1],
      [2.78, 3.12],
      [3.14, 1.33],
      [3.53, 0.63],
      [4.08, 0.24],
      [4.14, -0.05],
      [3.91, -0.16],
      [3.58, -0.04],
      [3.06, 0.65],
      [2.54, 2.92],
      [1.59, 3.91],
      [0, 4.35],
    ];
    const shell = new T.LatheGeometry(
      profile.map((a) => new T.Vector2(...a)),
      76,
    );
    for (let i = 0; i < shell.attributes.uv.count; i++) {
      let yPos = shell.attributes.position.getY(i);
      shell.attributes.uv.setXY(
        i,
        shell.attributes.uv.getX(i) * 3 + 0.61,
        Math.max(0.001, Math.min(0.999, (yPos - 0.82) / 3.22)),
      );
    }
    B.add(shell, x, y, z, 1, 1, 1, 0xe5ba82, 18);
    block(x, z, 6.55, 6.55, y + 5.2, y + 0.61);
    for (const [h, r] of [
      [0.08, 4.11],
      [0.42, 3.82],
      [1, 3.37],
      [4.41, 2.07],
    ]) {
      const t = new T.TorusGeometry(r, h === 1.35 ? 0.055 : 0.115, 7, 64);
      B.add(t, x, y + h, z, 1, 1, 1, bronze, 5, half);
    }
    for (let j = 0; j < 24; j++) {
      const a = (j * tau) / 24,
        s = Math.sin(a),
        c = Math.cos(a);
      B.ball(x + s * 3.57, y + 0.65, z + c * 3.57, 0.082, 0.1, 0.083, bronze, 5);
    }
    B.ring(x, y + 5.41, z, 0.78, bronze, 5);
    B.tube(x, y + 0.33, z, 3.62, 0.079, gold, 6);
    B.tube(x, y - 0.41, z, 0.16, 1.57, bronze, 5);
    B.ball(x, y - 1.09, z, 0.4, 0.48, 0.4, bronze, 5);
    const top = y + 6.5;
    for (let sign of [-1, 1]) {
      for (let f of [-1, 1]) {
        const xx = x + sign * 6.76,
          zz = z + f * 1.37;
        B.box(xx, top / 2 - 0.54, zz, 0.49, top + 1.55, 0.49, rust, 2);
        B.box(xx, 1, zz, 1.1, 2.5, 1.14, stone);
        block(xx, zz, 0.48, 0.48, top);
        for (let i = 0; i < top - 1; i += 2)
          B.bar(new V(xx, i, zz), new V(xx, i + 2, z - f * 1.37), 0.22, 0x956d49, 2, true);
        B.bar(new V(xx, top - 4.4, zz), new V(xx - sign * 3.5, top, zz), 0.26, coal, 2, true);
      }
      B.box(x, top, z + sign * 1.37, 14.64, 0.38, 0.41, rust, 2);
      B.box(x, top + 1.14, z + sign * 1.37, 14.64, 0.26, 0.28, rust, 2);
      for (let i = 0; i < 14; i++)
        B.bar(
          new V(x + i - 7, top, z + sign * 1.37),
          new V(x + i - 6, top + 1.1, z + sign * 1.37),
          0.18,
          rust,
          2,
          true,
        );
    }
    B.box(x, top, z, 1, 0.52, 3.18, coal, 2);
    shine(x, y - 0.83, z, 11, 0xffbf56, 0.91);
    shine(x, y - 3, z, 8, 0xffbb49, 0.31);
    for (let h = 0; h < 6; h++)
      B.ring(x + 4.9, top - 0.34 - h * 0.35, z + 1.35, 0.26, bronze, 5, 0, (h % 2) * half);
    cable(new V(x - 3, y, z), new V(x - 8, 0.2, z + 4), 2, 0.072, 0xb04629);
  }
  function telegraph(x, z) {
    const h = rnd(8, 13);
    B.tube(x, h * 0.5 - 0.3, z, 0.135, h + 0.8, wood, 1);
    B.box(x, h - 0.57, z, 2.75, 0.22, 0.2, wood, 1);
    for (let j of [-1, 1]) B.tube(x + j, h - 0.31, z, 0.104, 0.46, cream);
    return new V(x, h - 0.3, z);
  }
  function vehicle(x, z) {
    B.box(x, 0.64, z, 2.48, 1.06, 4.78, 0x70543f, 2);
    B.box(x, 1.52, z - 0.15, 2.19, 1.15, 2.52, coal, 2);
    B.box(x, 2.11, z - 0.15, 2.22, 0.13, 2.55, rust, 2);
    B.box(x, 1.56, z - 0.14, 2.24, 0.77, 2.27, ink, 8);
    B.box(x, 1.56, z + 1.15, 1.95, 0.82, 0.1, ink, 8);
    B.box(x, 0.48, z + 2.41, 2.54, 0.18, 0.2, 0x919392, 2);
    for (let i of [-1, 1]) {
      for (let j of [-1, 1]) B.tube(x + i * 1.2, 0.39, z + j * 1.57, 0.43, 0.28, coal, 8, 0, 0, half);
      B.tube(x + i * 0.91, 0.82, z + 2.4, 0.21, 0.14, cream, 2, half);
    }
    block(x, z, 2.45, 4.7, 2.1);
  }
  // The sand on the road and the collision floor share a height field.
  const geo = new T.PlaneGeometry(264, 264, 154, 154);
  geo.rotateX(-half);
  const pos = geo.attributes.position;
  for (let i = 0; i < pos.count; i++) pos.setY(i, sand(pos.getX(i), pos.getZ(i)));
  geo.computeVertexNormals();
  B.add(geo, 0, 0, 0, 1, 1, 1, 0xc2bba0, 0);
  finish();
  bell();
  finish();
  for (const h of homes) {
    const p = h.p;
    house(p.x, p.z - 7, Math.max(10, p.y + 3), 10, 9, h);
    finish();
  }
  for (const s of jobs.slice(0, -1)) signal(s);
  finish();
  for (let side of [-1, 1]) {
    let last;
    for (let z = -98; z < 95; z += 24) {
      let pole = telegraph(side * 7.4, z);
      if (last) {
        for (const k of [-1, 1]) {
          const off = new V(k, 0, 0);
          cable(last.clone().add(off), pole.clone().add(off), 2.7, 0.065);
        }
      }
      last = pole;
      if (rand() < 0.55 && Math.abs(z - bz) > 9) vehicle(side * 3.2, z + 5);
    }
  }
  // Above the old curb runs the municipal air main.
  for (let i = -98; i < 98; i += 12) {
    B.tube(-5.25, 0.44, i, 0.26, 12, 0x84735b, 2, half);
    B.tube(-5.25, 0.44, i + 5, 0.36, 0.42, bronze, 5, half);
  }
  finish();
  function cathedral(x, z) {
    block(x, z, 12, 16, 18);
    B.box(x, 7, z, 12, 17, 16, stone, 4);
    for (let k of [-1, 1]) {
      B.box(x + k * 3, 18, z, 9, 0.6, 16.3, coal, 2, 0, 0, -k * 0.77);
      B.box(x + 5 * k, 10, z + 7, 3.6, 22, 4, stone, 4);
      B.add(new T.ConeGeometry(3, 8, 4), x + 5 * k, 25, z + 7, 1, 1, 1, coal, 2, 0, 0.8);
      for (let i = -1; i < 2; i++) B.box(x + k * 6, 6, z + i * 4, 1, 13, 0.72, stone);
    }
    B.box(x, 3, z + 8, 4, 7, 0.44, coal, 1);
    B.ring(x, 11, z + 8.12, 2.4, cream, 3);
    for (let j = 0; j < 6; j++) B.box(x, 11, z + 8.14, 0.19, 4.62, 0.28, cream, 3, 0, 0, j * 0.524);
    B.box(x, 20, z + 7, 0.32, 6, 0.34, bronze, 5);
    B.box(x, 21, z + 7, 3, 0.3, 0.34, bronze, 5);
  }
  function stack(x, z, h) {
    const r = rnd(2.64, 4.5);
    block(x, z, 2 * r, 2 * r, h);
    B.tube(x, h * 0.5 - 0.48, z, r, h + 1, 0x9a9a8b, 2);
    for (let i = 1; i < h; i += 2.6) B.tube(x, i, z, r + 0.16, 0.27, bronze, 5);
    for (let k of [-1, 1]) {
      B.tube(x + k * 0.58, h * 0.5, z + r, 0.097, h, bronze, 5);
      B.tube(x + k * r, h * 0.58, z, 0.39, h * 1.19, verdigris, 2);
    }
    for (let i = 1; i < h; i += 0.74) B.box(x, i, z + r, 1.16, 0.086, 0.1, rust, 2);
    B.tube(x, h - 0.23, z, r + 0.4, 0.6, coal, 2);
    B.tube(x, h + 0.16, z, r * 0.84, 0.22, ink, 8);
  }
  if (index === 2) cathedral(-18, -33);
  for (let sx of [-1, 1])
    for (let ix = 0; ix < 5; ix++) {
      for (let j = -4; j <= 4; j++) {
        let x = (17 + ix * 21 + rnd(-2.2, 2.2)) * sx,
          z = 7 + j * 24 + rnd(-4, 4);
        if (!free(x, z, 13, 13, 2.8)) continue;
        if (index === 1 && rand() < 0.57) continue;
        if (index === 3 && rand() < 0.82) stack(x, z, rnd(12, 28));
        else if (index === 2 && rand() < 0.16) cathedral(x, z);
        else {
          const tall = ix >= 1 && rand() < 0.58;
          house(x, z, tall ? rnd(15, 27) : rnd(8, 12), tall ? 13 : 10, 11, null, tall);
        }
        if (B.k.length > 16000) finish();
      }
      finish();
    }
  if (index === 2) {
    for (let i = 0; i < 145; i++) {
      let x = rnd(-78, 78),
        z = rnd(-80, 80),
        y = sand(x, z),
        a = rnd(-0.41, 0.41);
      B.box(x, y + 0.86, z, 0.22, 2.58, 0.28, stone, 3, 0, 0, a);
      B.box(x - 0.57 * a, y + 1.43, z, 1.42, 0.22, 0.28, stone, 3, 0, 0, a);
      B.rock(x, y, z, 0.88, 0.48, 1.29, stone);
    }
  }
  if (index === 3) {
    for (let sign of [-1, 1]) {
      B.tube(2 + sign * 6, 4, -9, 1.8, 9, bronze, 5);
      B.tube(2 + sign * 6, 9, -9, 2, 0.68, rust, 2);
      B.tube(2 + sign * 6, 4, -37, 1.12, 55, 0x8a5342, 2, half);
    }
    for (let i = 0; i < 3; i++) B.ring(2, 7, -10 - i, 5.8, rust, 2);
    for (let i = 0; i < 10; i++) {
      const a = (i * tau) / 10;
      B.box(2 + Math.sin(a) * 3, 7 + Math.cos(a) * 3, -10, 1.38, 4.5, 0.37, coal, 2, 0.31, 0, -a);
    }
  }
  for (let i = 0; i < 125; i++) {
    const a = (i * tau) / 125,
      x = (Math.cos(a) * 114) / Math.max(Math.abs(Math.cos(a)), Math.abs(Math.sin(a))),
      z = (Math.sin(a) * 114) / Math.max(Math.abs(Math.cos(a)), Math.abs(Math.sin(a)));
    B.rock(x, 4, z, 12, rnd(15, 44), 13, 0x6c6d5e, 3, 0, rand());
  }
  finish();
  const flora = index === 1 ? 2.55 : 1;
  for (let cz = -90; cz <= 90; cz += 45)
    for (let cx = -90; cx <= 90; cx += 45) {
      // Kelp blades have tapered, twisted triangles and share a bending field.
      for (let j = 0; j < 32 * flora; j++) {
        const x = cx + rnd(-21, 21),
          z = cz + rnd(-21, 21),
          y = sand(x, z);
        const r = rnd(0.36, 1.6);
        B.rock(
          x,
          y - 0.07,
          z,
          r,
          r * rnd(0.35, 1.05),
          r * 0.79,
          rand() < 0.5 ? stone : 0x8f896a,
          19,
          rnd(-0.2, 0.2),
          z,
        );
        if (j % 3 === 0) dirt(x, y, z, r);
        if (j % 5 === 0) world.shadow(x, z, r * 2.4, r * 2.4, 0.72);
        if (j % 6 === 0) {
          const c = rand() > 0.58 ? 0xba5b3e : 0x934d46;
          for (let a = 0; a < 8; a++) {
            let base = new V(x + 0.33 * Math.cos(a), y, z + 0.36 * Math.sin(a));
            let joint = base.clone().add(new V(0.32 * Math.cos(a), rnd(0.7, 1.8), 0.38 * Math.sin(a)));
            B.bar(base, joint, 0.092, c, 3, true);
            for (let i = 0; i < 3; i++)
              B.bar(
                joint,
                joint.clone().add(new V(rnd(-0.27, 0.27), rnd(0.21, 0.49), rnd(-0.28, 0.28))),
                0.055,
                c,
                3,
                true,
              );
          }
        }
        const tall = rand() < 0.22;
        for (let a = 0; a < 7; a++) {
          const h = tall ? rnd(1.6, 6.8) * Math.sqrt(flora) : rnd(0.42, 2.47);
          const c = [rnd(0.12, 0.4), rnd(0.24, 0.48), rnd(0.095, 0.23)],
            w = rnd(0.073, 0.24),
            dx = rnd(-1, 1),
            dz = rnd(-1, 1);
          let A = new V(x + dx, y - 0.32, z + dz),
            C = A.clone();
          const steps = tall ? 7 : 4;
          for (let i = 1; i <= steps; i++) {
            const t = i / steps,
              ang = t * 4 + x + dz;
            const u = x + dx * (1 + t * 0.64) + Math.sin(ang) * 0.28,
              v = z + dz * (1 + t * 0.41);
            const width = w * Math.sin(t * 3.14);
            let D = new V(u - width, y + t * h, v - width * Math.cos(ang)),
              E = new V(u + width, y + t * h, v + width * Math.cos(ang));
            if (i > 1) B.tri(A, C, E, c, 7);
            B.tri(A, E, D, c, 7);
            A = D;
            C = E;
          }
        }
      }
      finish();
    }
  const animate = archaeology(world, d, index, root, homes, shine, block);
  for (const [x, z, height, diameter] of [
    [-6.82, 76.1, d.spawn[1] - 2.78, 3.44],
    [7.47, 75.92, d.spawn[1] - 2.27, 3.65],
    [-4.33, 67.2, 2.13, 2.85],
    [4.5, 56.6, 2.14, 3.36],
  ]) {
    block(x, z, diameter, diameter * 0.86, sand(x, z) + height * 0.89);
  }
  return {
    blocks,
    glows,
    update(state, t) {
      const player = state.p;
      animate(state, t);
      for (const { home, pane, light, sy, wheel } of air) {
        const ratio = home.air / 44;
        pane.scale.y = Math.max(0.001, ratio);
        pane.position.y = sy + 1 - 2 * ratio;
        wheel.rotation.z = ratio * 8;
        pane.visible = light.visible = home.air > 0;
        light.userData.alpha = ratio * (home.air < RESERVE ? 0.55 + 0.25 * Math.sin(t * 7) : 0.47);
      }
      for (const { s, light, meter } of ports) {
        light.userData.alpha = s.done ? 0.08 : s === state.job ? 0.7 : 0.35;
        meter(state, s.p.distanceTo(player));
      }
      for (const g of glows)
        g.material.opacity = g.userData.alpha * Math.exp(-g.position.distanceTo(player) * d.mist * 0.69);
    },
  };
}
