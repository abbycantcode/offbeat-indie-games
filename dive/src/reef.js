import * as T from 'three';
import { Batch, halo, tau } from './mesh.js';
import { rng, sand } from './districts.js';
const V = T.Vector3;
const plate = new T.CylinderGeometry(1, 0.76, 1, 12);
const sponge = new T.CylinderGeometry(1, 0.68, 1, 12, 1, true);
const spine = new T.ConeGeometry(1, 1, 5);

// Coral is generated in local patches so the renderer can cull whole reefs.
export function reefs(root, world, s) {
  const rand = rng(536 + s.d.seed),
    f = (lo, hi) => lo + (hi - lo) * rand();
  const sites = [],
    palette = [0xac4828, 0xbc6851, 0xaa5d38, 0xb76b3f, 0x934454];
  const hues = [
    [0.28, 0.94, 0.82],
    [0.13, 0.79, 0.99],
    [0.66, 0.43, 1.09],
    [0.98, 0.36, 0.15],
  ];
  const blue = hues[s.index];
  function atoll(x, z, height, radius, hero) {
    const b = new Batch(),
      floor = sand(x, z);
    const stalks = hero ? 8 : 4,
      scale = radius / 1.8;
    const fanColour = palette[Math.floor(rand() * palette.length)];
    b.rock(0, height * 0.418, 0, radius, 0.655 * height, radius * 0.89, 0x7b6f56, 19, 0.17, 0.71);
    for (let i = 0; i < 14; i++) {
      const a = (tau * i) / 14,
        r = radius * f(0.34, 0.83);
      b.rock(
        r * Math.cos(a),
        height * f(0.12, 0.53),
        r * Math.sin(a),
        radius * f(0.17, 0.56),
        height * f(0.24, 0.62),
        radius * f(0.23, 0.54),
        0x83775a,
        19,
        f(-0.35, 0.35),
        a,
      );
    }
    const adjust = hero ? (x > 0 ? Math.PI : 0) : rand() * tau;
    // Sea fans have a dense reticulate silhouette with ochre tips.
    function fan(cx, cy, cz, base, angle, spread, hue) {
      const co = Math.cos(angle),
        sn = Math.sin(angle);
      const worldPt = (u, v, w) => new V(cx + u * co - w * sn, cy + v, cz + u * sn + w * co);
      let previous = [];
      for (let arm = 0; arm <= spread; arm++) {
        const a = (arm / spread - 0.5) * 2.73 + f(-0.03, 0.03);
        const len = f(0.84, 1.12) * (1 - 0.25 * Math.abs(a)) * base;
        const armpts = [worldPt(0, 0, 0)];
        for (let j = 1; j <= 10; j++) {
          const t = j / 10,
            w = t * len,
            dx = w * Math.sin(a) * 1.19;
          const dy = w * Math.cos(a) + base * (t * 0.14 + Math.sqrt(t) * 0.11);
          const p = worldPt(
            dx + base * f(-0.024, 0.024),
            dy,
            base * (Math.sin(dx * 1.63) * 0.104 + f(-0.04, 0.04)),
          );
          b.bar(armpts.at(-1), p, base * (0.022 - 0.014 * t), j > 8 ? 0xcf7641 : hue, 30, true);
          if (previous.length && rand() < 0.52) b.bar(p, previous[j - 1], base * 0.007, hue, 30, true);
          if (j > 6 && rand() < 0.56) {
            b.bar(
              p,
              worldPt(dx + f(-0.12, 0.12) * base, dy + 0.097 * base, 0),
              base * 0.012,
              0xbc5433,
              30,
              true,
            );
          }
          armpts.push(p);
        }
        previous = armpts;
      }
    }
    fan(0, height * 0.92, 0, scale * f(1.19, 1.71), adjust + 0.31, hero ? 29 : 13, fanColour);
    if (hero) fan(0.67 * scale, height * 0.79, 0.68 * scale, scale * 0.92, -0.81, 16, 0x8b3570);
    for (let j = 0; j < stalks; j++) {
      const a = adjust + f(-1.48, 1.48);
      const r = f(0.32, 0.84) * radius,
        cx = r * Math.cos(a),
        cz = r * Math.sin(a);
      let cy = height * f(0.52, 0.8);
      // Layered shelf coral with pale margins.
      for (let i = 0; i < 6; i++) {
        const q = f(0.17, 0.41) * radius;
        const c = i % 2 ? 0xa34e24 : 0xbe7036;
        const lean = f(-0.18, 0.18),
          slope = f(-0.19, 0.19);
        b.add(plate, cx, cy, cz, q, 0.082, q * 0.89, 0xe3946a, 30, lean, a, slope);
        b.add(plate, cx, cy + 0.025, cz, q * 0.93, 0.087, q * 0.81, c, 30, lean, a, slope);
        cy += 0.134;
      }
    }
    // Hollow sponges contain small pools of cold light.
    for (let j = 0; j < (hero ? 24 : 11); j++) {
      const a = f(0, tau),
        r = f(0.16, 0.8) * radius,
        cx = r * Math.cos(a),
        cz = r * Math.sin(a);
      const cy = height * (1.03 - 0.44 * (r / radius) ** 2);
      const h = f(0.21, 0.84) * scale,
        w = f(0.056, 0.142) * scale;
      b.add(sponge, cx, cy, cz, w, h, w, j % 3 === 0 ? 0x603659 : 0x9b4740, 30);
      b.tube(cx, cy + h * 0.5 - 0.031, cz, w, 0.025, 0x041718, 30);
      b.ring(cx, cy + h * 0.5, cz, w, j % 3 ? 0xef8347 : blue, j % 3 ? 30 : 32, Math.PI / 2);
      if (j % 3 === 0) b.tube(cx, cy + h * 0.5 - 0.016, cz, w * 0.66, 0.009, blue, 32);
    }
    // Each blade has an undulating central vein, a rolled edge and a fine tip.
    for (let j = 0; j < (hero ? 18 : 9); j++) {
      const a = f(0, tau),
        r = radius * f(0.45, 1.18);
      const cx = r * Math.cos(a),
        cz = r * Math.sin(a),
        cy = height * f(0.23, 0.56);
      const yaw = f(0, tau),
        h = height * f(0.55, 1.56) + 0.56;
      const lean = f(-0.62, 0.62),
        freq = f(0.4, 0.83);
      let l, c, right;
      for (let i = 0; i <= 13; i++) {
        const q = i / 13,
          width = (0.02 + 0.184 * Math.sin(q * Math.PI)) * (0.81 + 0.24 * Math.cos(i * 3.6));
        const twist = yaw + q * 3,
          dx = width * Math.cos(twist),
          dz = width * Math.sin(twist);
        const p = new V(
          cx + lean * q + 0.226 * Math.sin(q * 6 + a),
          cy + h * q,
          cz + 0.28 * Math.cos(i * freq),
        );
        const e = new V(p.x - dx, p.y + 0.03, p.z - dz),
          g = new V(p.x + dx, p.y + 0.03, p.z + dz);
        if (i) {
          b.tri(l, c, p, 0x426337, 31);
          b.tri(l, p, e, 0x426337, 31);
          b.tri(c, right, g, 0x264f3c, 31);
          b.tri(c, g, p, 0x264f3c, 31);
        }
        l = e;
        c = p;
        right = g;
      }
    }
    // Soft polyps open in rings, with the longest tentacles on the outside.
    for (let cluster = 0; cluster < (hero ? 4 : 2); cluster++) {
      const at = f(0, tau),
        r = radius * f(0.46, 0.77),
        cx = r * Math.cos(at),
        cz = r * Math.sin(at),
        cy = height * 0.94;
      for (let j = 0; j < (hero ? 47 : 22); j++) {
        const a = j * 2.4,
          r = f(0.06, 0.46),
          u = Math.cos(a) * r,
          v = Math.sin(a) * r;
        const tip = new V(cx + u * 1.15, cy + f(0.15, 0.34) + r, cz + v * 1.17);
        const mid = new V(cx + u * 0.64, cy + 0.08 + r * 0.67, cz + v * 0.63);
        b.bar(new V(cx + u * 0.5, cy - 0.27, cz + v * 0.5), mid, 0.044, 0x416351, 31, true);
        b.bar(mid, tip, 0.026, 0x518c7e, 31, true);
        b.rock(tip.x, tip.y, tip.z, 0.027, 0.042, 0.027, blue, 32);
      }
    }
    for (let j = 0; j < 3; j++) {
      const a = adjust + f(-1.51, 1.51),
        u = Math.cos(a) * radius * 1.02,
        v = Math.sin(a) * radius * 1.04;
      const base = sand(x + u, z + v) - floor + 0.13;
      if (j === 1) {
        // Sea star
        for (let i = 0; i < 5; i++) {
          const q = (i * tau) / 5;
          b.ball(
            u + 0.174 * Math.sin(q),
            base,
            v + 0.174 * Math.cos(q),
            0.093,
            0.067,
            0.265,
            0xd66327,
            30,
            0,
            q,
          );
          b.rock(
            u + 0.17 * Math.sin(q),
            base + 0.063,
            v + 0.17 * Math.cos(q),
            0.023,
            0.018,
            0.022,
            0xfaa73b,
            30,
          );
        }
      } else {
        b.rock(u, base, v, 0.223, 0.21, 0.223, 0x251332, 30);
        for (let i = 0; i < 45; i++) {
          const h = f(0.14, 1.48),
            ang = 2.39 * i;
          b.add(
            spine,
            u + 0.23 * Math.sin(h) * Math.sin(ang),
            base + 0.23 * Math.cos(h),
            v + 0.23 * Math.sin(h) * Math.cos(ang),
            0.021,
            0.412,
            0.021,
            0x512651,
            30,
            h,
            ang,
          );
        }
      }
    }
    const o = b.mesh(world.material, root);
    o.position.set(x, floor, z);
    if (hero) halo(o, new V(0, height + 0.2, 0), 3.6, s.index === 3 ? 0xff6633 : 0x32e2db, 0.27);
    world.shadow(x, z, radius * 3.3, radius * 2.8);
    sites.push(o);
  }
  const h = s.d.spawn[1];
  atoll(-6.82, 76.1, h - 2.78, 1.96, true);
  atoll(7.47, 75.92, h - 2.27, 2.13, true);
  atoll(-4.33, 67.2, 2.13, 1.73, true);
  atoll(4.5, 56.6, 2.14, 1.96, true);
  for (let i = 0; i < 52; i++) {
    const x = f(-91, 91),
      z = f(-90, 65);
    if (s.blocks.some((b) => Math.abs(x - b.x) < b.w + 1.5 && Math.abs(z - b.z) < b.l + 1.5)) continue;
    if ([...s.homes, ...s.jobs].some((n) => Math.hypot(x - n.p.x, z - n.p.z) < 5)) continue;
    atoll(x, z, f(1.1, s.index === 1 ? 6.5 : 3.7), f(1.26, 2.65), false);
  }
  return (eye) => {
    for (const patch of sites) patch.visible = patch.position.distanceToSquared(eye) < 42 * 42;
  };
}
