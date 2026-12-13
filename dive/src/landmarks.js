import * as T from 'three';
import { Batch, tau } from './mesh.js';
import { rng } from './districts.js';
const V = T.Vector3,
  half = Math.PI / 2;
const iron = 0x4e4943,
  verdigris = 0x718f79,
  brass = 0x986136;
export function landmarks(mat, root, zone, shine, block) {
  const b = new Batch(),
    rand = rng(27581);
  const f = (a, z) => a + (z - a) * rand();
  const rotors = [];
  if (zone === 1) {
    // Former lift cables are now laden with bladders and hanging fronds.
    for (let q = 0; q < 21; q++) {
      const x = (q % 2 ? 1 : -1) * f(7.7, 13.3),
        z = 73 - q * 6.75;
      let top = new V(x, 0, z);
      const shift = f(-1.57, 1.57);
      for (let j = 1; j <= 21; j++) {
        const p = new V(
          x + Math.sin(j * 0.41 + q) * 1.04 + shift * j * 0.14,
          j * 1.18,
          z + Math.sin(j * 0.39) * 1.14,
        );
        b.bar(top, p, 0.062, verdigris, 31);
        for (let side of [-1, 1]) {
          if (rand() > 0.8) continue;
          const w = f(0.14, 0.34),
            v = new V(side * f(1.6, 3.6), f(0.27, 2.73), f(-1.34, 1.24));
          let a = top,
            c = top;
          for (let k = 1; k <= 8; k++) {
            const t = k / 8,
              pt = top.clone().addScaledVector(v, t);
            pt.y += 0.41 * Math.sin(t * 4);
            const l = pt.clone(),
              r = pt.clone();
            l.y -= w * Math.sin(t * 3.14);
            r.y += w * Math.sin(t * 3.14);
            r.z += 0.26 * Math.sin(k * 0.9);
            l.z -= 0.22 * Math.sin(k * 0.9);
            b.tri(a, c, r, 0x345949, 31);
            b.tri(a, r, l, 0x517840, 31);
            a = l;
            c = r;
          }
          if (j % 4 === 0) {
            b.ball(
              top.x + 0.25 * side,
              top.y + 0.31,
              top.z,
              0.225,
              0.47,
              0.18,
              [0.86, 0.69, 0.118],
              32,
              0.22,
              0.14,
              -side * 0.57,
            );
            if (side === 1) shine(top.x, top.y + 0.28, top.z + 0.23, 3.67, 0xffbc42, 0.4);
          }
        }
        top = p;
      }
    }
  } else if (zone === 2) {
    // Suspended rose windows, with the choir's four-petal motif.
    for (const [x, y, z, r] of [
      [-6.1, 14.5, 63, 3.23],
      [6, 13.6, 44, 2.8],
      [-6, 12, 7, 3.83],
      [4.6, 9, -45, 3.26],
      [-6.2, 10, -64, 3.41],
    ]) {
      for (const t of [1.01, 0.92, 0.47, 0.21]) b.ring(x, y, z, r * t, brass, 2);
      for (let j = 0; j < 12; j++) {
        const q = (tau * j) / 12;
        const pt = (a, d, offset = 0) =>
          new V(x + Math.sin(a) * d * r, y + Math.cos(a) * d * r, z + offset);
        const a = pt(q, 0.21),
          u = pt(q - 0.205, 0.62),
          v = pt(q + 0.205, 0.62),
          d = pt(q, 0.936);
        const tint = j % 3 ? [0.34, 0.61, 1.14] : [0.89, 0.25, 0.73];
        b.tri(a, u, d, tint, 32);
        b.tri(d, v, a, tint, 32);
        for (const [m, n] of [
          [a, u],
          [u, d],
          [d, v],
          [v, a],
        ])
          b.bar(m, n, 0.048, iron, 2);
        b.bar(pt(q + 0.263, 0.46), pt(q + 0.263, 1.05), 0.11, brass, 2, true);
        b.ball(d.x, d.y, d.z, 0.109, 0.109, 0.14, [1.3, 0.76, 0.26], 6);
        const mid = pt(q, 0.61, 0.016);
        b.ring(mid.x, mid.y, mid.z, 0.19, 0x443329, 2);
      }
      b.ball(x, y, z, r * 0.21, r * 0.21, 0.13, [1, 0.71, 0.28], 6);
      shine(x, y, z + 0.45, r * 2.97, 0x736aff, 0.63);
      for (const d of [-1, 1]) {
        b.tube(x + d * r * 0.48, y + r * 1.7, z, 0.04, r * 1.65, iron, 2);
        for (let a = 1; a <= 4; a++)
          b.tube(x + d * r * 0.48, y + r * (0.83 + a * 0.32), z, 0.081, 0.117, brass, 2);
      }
    }
  } else if (zone === 3) {
    for (let i = 0; i < 9; i++) {
      const x = (i % 2 ? -1 : 1) * 7.98,
        z = 75.25 - i * 19,
        y = i % 2 ? 6.1 : 9.3;
      const r = i % 2 ? 3.62 : 4.17;
      block(x, z + 0.14, 2 * r, 1.91, y + r * 0.69, y - r * 0.69);
      block(x, z + 0.14, r * 1.34, 1.91, y + r, y - r);
      b.tube(x, y, z - 0.2, r + 0.47, 1.27, iron, 2, half);
      b.tube(x, y, z + 0.51, r, 0.12, 0x1a1511, 2, half);
      b.tube(x, y, z + 0.61, r * 0.91, 0.061, [0.78, 0.16, 0.046], 32, half);
      b.ring(x, y, z + 0.64, r, brass, 2);
      b.ring(x, y, z + 0.71, r * 0.91, [1.47, 0.21, 0.044], 6);
      const blades = new Batch();
      for (let k = 0; k < 12; k++) {
        let angle = (k * tau) / 12;
        const p = (a, d) => new V(Math.sin(a) * r * d, Math.cos(a) * r * d, 0);
        const c = p(angle, 0.2),
          d = p(angle + 0.41, 0.21),
          a = p(angle + 0.61, 0.88),
          e = p(angle + 0.28, 0.88);
        blades.tri(c, d, a, 0x493b29, 2);
        blades.tri(a, e, c, 0x52321d, 2);
        blades.bar(e, c, 0.064, brass, 2);
        const bolt = p(angle, 1);
        b.tube(x + bolt.x, y + bolt.y, z + 0.91, 0.142, 0.33, brass, 5, half);
      }
      b.tube(x, y, z + 0.96, r * 0.26, 0.65, iron, 2, half);
      b.tube(x, y, z + 1.31, r * 0.12, 0.18, brass, 2, half);
      for (let k = -4; k <= 4; k++) {
        const dist = k * r * 0.174;
        const ext = Math.sqrt(r * r * 0.91 - dist * dist);
        b.bar(new V(x + dist, y - ext, z + 1.14), new V(x + dist, y + ext, z + 1.14), 0.058, iron, 2);
      }
      const wheel = blades.mesh(mat, root);
      wheel.position.set(x, y, z + 0.84);
      rotors.push(wheel);
      shine(x, y, z + 1.45, r * 3.46, 0xff4b11, 0.83);
    }
  }
  if (b.k.length) b.mesh(mat, root);
  return (t, state) => {
    for (const wheel of rotors)
      wheel.rotation.z =
        (t * 0.49 + 0.092 * Math.sin(t * 1.17)) *
        Math.sign(wheel.position.x) *
        (state.stage > 3 ? 2 : 1);
  };
}
