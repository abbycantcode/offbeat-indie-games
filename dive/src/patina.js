import { landmarks } from './landmarks.js';
import * as T from 'three';
import { Vector3 as V } from 'three';
import { rng } from './districts.js';
import { Batch, tau } from './mesh.js';

const oak = 0x795739,
  iron = 0x4f4943,
  brass = 0xa07a49,
  rock = 0x81786b,
  pale = 0xb7baaa;
const half = Math.PI / 2;
// Salt, vines and traces of habitation have a separate seed from collision geometry.
export function archaeology(world, d, index, root, homes, shine, block) {
  const random = rng(d.seed + 631),
    f = (a, b) => a + random() * (b - a);
  const mat = world.material,
    actors = [];
  let b = new Batch();
  function flush() {
    b.mesh(mat, root);
    b = new Batch();
  }
  function weed(x, y, z, s) {
    const tint = [f(0.17, 0.36), f(0.28, 0.4), f(0.05, 0.15)];
    let last = new V(x, y, z);
    for (let i = 0; i < 6; i++) {
      let p = new V(x + Math.sin(i + x) * 0.16, y - (s * (i + 1)) / 6, z + f(-0.11, 0.11));
      let end = p.clone().add(new V(f(-0.26, 0.24), -s * 0.21, f(-0.19, 0.28)));
      b.tri(last, p, end, tint, 7);
      last = p;
    }
  }
  function driftNet(x, y, z, dx, dy, dz, h) {
    const at = (u, v) =>
      new V(
        x + u * dx,
        y + u * dy - h * v - Math.sin(u * 3.14) * h * 0.85,
        z + u * dz + 0.79 * Math.sin(v * 3.14) + 0.35 * Math.sin(u * 6.28),
      );
    const N = 13,
      M = 6;
    for (let i = 0; i < N; i++)
      for (let j = 0; j < M; j++) {
        let A = at(i / N, j / M),
          E = at((i + 1) / N, (j + 1) / M);
        if (random() > 0.16) b.bar(A, E, 0.031, pale, 3, true);
        if (random() > 0.15) b.bar(at((i + 1) / N, j / M), at(i / N, (j + 1) / M), 0.03, pale, 3, true);
        if (j === 0 || j === M - 1) {
          b.bar(A, at((i + 1) / N, j / M), 0.048, oak, 2, true);
          if (random() < 0.27) weed(A.x, A.y, A.z, f(0.5, 2));
        }
      }
  }
  function home(h) {
    const { x, y, z } = h.p,
      front = z - 2.5;
    // A real figure between the waterline and the exterior window mullions.
    const body = new Batch();
    const shade = 0x221812;
    body.ball(0, 0.35, 0, 0.176, 0.256, 0.144, shade, 8, -0.13, 0, -0.13);
    body.ball(-0.02, -0.32, 0, 0.351, 0.56, 0.128, shade, 8);
    body.tube(0, 0.085, 0, 0.105, 0.21, shade, 8);
    body.bar(new V(0.16, -0.1, 0.01), new V(0.46, 0.043, 0.05), 0.088, shade, 8);
    body.bar(new V(0.46, 0.043, 0.05), new V(0.47, 0.4, 0.06), 0.061, shade, 8);
    body.ball(0.47, 0.408, 0.063, 0.072, 0.101, 0.057, shade, 8);
    for (let j = 0; j < 5; j++) {
      body.bar(
        new V(0.41 + j * 0.03, 0.43, 0.078),
        new V(0.36 + j * 0.055, 0.593 + 0.04 * Math.sin(j), 0.077),
        0.013,
        shade,
        8,
      );
    }
    let person = body.mesh(mat, root);
    person.position.set(x + 1.29, y + 0.75, front + 0.584);
    actors.push({ home: h, person, pos: person.position.clone() });
    // Veranda railing, louvres, rusty drain clamps, air hoses.
    for (let sign of [-1, 1]) {
      for (let i = 0; i <= 11; i++) {
        const xx = x + sign * (0.97 + i * 0.336);
        const lean = i === 7 ? 0.21 : 0.012;
        b.box(xx, 1.08, z + 0.01, 0.069, 1.31, 0.068, 0xab9376, 1, 0, 0, lean);
        if (i % 4 === 0) b.ball(xx, 1.84, z, 0.103, 0.13, 0.103, brass, 5);
      }
      b.box(x + sign * 2.9, 1.74, z, 3.94, 0.118, 0.125, oak, 1);
      b.box(x + sign * 2.9, 0.49, z, 3.94, 0.127, 0.125, oak, 1);
      b.bar(new V(x + sign * 4.77, 2.28, z), new V(x + sign * 4, 3.17, z), 0.132, oak, 1, true);
      for (let i = 0; i < 5; i++)
        b.box(
          x + sign * (3.9 + i * 0.26),
          y + 1.05,
          front + 0.15,
          0.18,
          1.75,
          0.14,
          iron,
          1,
          0,
          0,
          -sign * 0.1,
        );
      for (let i = 0; i < 12; i++) {
        const yy = 0.5 + i * 0.87;
        b.tube(x + sign * 5.045, yy, front + 0.1, 0.125, 0.85, 0x5f4e3b, 2);
        b.tube(x + sign * 5.045, yy + 0.43, front + 0.1, 0.154, 0.037, brass, 5);
      }
    }
    for (let i = 0; i < 31; i++) {
      const xx = x + f(-4.95, 4.95),
        yy = random() < 0.55 ? 3.24 : Math.max(10, y + 3) + 0.29 + (5 - Math.abs(xx - x)) * 0.53;
      weed(xx, yy, yy < 4 ? z + 0.21 : front + 0.57, f(0.37, 2.8));
    }
    // The small copper gauge is connected to the window by a pair of copper lines.
    for (let sign of [-1, 1]) {
      const a = x + sign * 0.49;
      b.bar(new V(a, y - 0.35, z), new V(a, y - 0.43, front + 0.3), 0.049, brass, 5);
      for (let j = 0; j < 7; j++) b.tube(a, y - 0.39, z - 0.27 * j, 0.067, 0.052, oak, 2, half);
    }
    b.box(x, y - 0.92, z + 0.36, 1.37, 0.392, 0.116, brass, 5);
    b.box(x, y - 0.92, z + 0.432, 1.28, 0.349, 0.054, iron, 2);
    // Screen-printed flat number, attached to the valve.
    const paper = document.createElement('canvas');
    paper.width = 256;
    paper.height = 64;
    const ctx = paper.getContext('2d');
    ctx.fillStyle = '#112527';
    ctx.fillRect(0, 0, 256, 64);
    ctx.fillStyle = '#ffd591';
    ctx.font = 'bold 46px monospace';
    ctx.textAlign = 'center';
    ctx.fillText('FLAT ' + h.name, 128, 47);
    const tex = new T.CanvasTexture(paper);
    tex.colorSpace = T.SRGBColorSpace;
    const label = new T.Mesh(new T.PlaneGeometry(1.21, 0.305), new T.MeshBasicMaterial({ map: tex }));
    label.position.set(x, y - 0.92, z + 0.465);
    root.add(label);
    actors.at(-1).label = label;
    flush();
  }
  if (typeof document !== 'undefined') homes.forEach(home);
  const [bx, by, bz] = d.bell;
  // A corroded riveted gantry with broken safety cables and seaweed snagged on the joints.
  for (let j = -1; j <= 1; j += 2) {
    const xx = bx + j * 6.76;
    for (let i = 1; i < by + 7; i += 1.8) {
      b.box(xx, i, bz + 1.39, 0.76, 0.62, 0.56, 0x604634, 2);
      for (let a = 0; a < 4; a++)
        b.rock(
          xx + ((a % 2) - 0.5) * 0.44,
          i + ((a >> 1) - 0.5) * 0.33,
          bz + 1.68,
          0.083,
          0.084,
          0.068,
          brass,
          5,
        );
      b.rock(xx + f(-0.3, 0.38), i, bz + 1.08, 0.48, 0.58, 0.4, rock, 19, 0.2, i);
      weed(xx, i, bz + 1.67, f(0.68, 2.85));
    }
    for (let i = 0; i < 33; i++) {
      let x = bx + f(-7, 7);
      weed(x, by + 6.75, bz + 1.42 * j, f(0.3, 3.56));
      b.rock(x, by + 6.51, bz + 1.36 * j, 0.28, 0.26, 0.18, rock, 19);
    }
  }
  driftNet(bx + 6.7, by + 6, bz + 1.31, 10, -6, 8, 3.4);
  driftNet(bx - 6.7, by + 6, bz - 1.28, -13.2, -6, -7.3, 3);
  for (let h of homes.slice(0, 4)) driftNet(h.p.x - 4.8, 10.2, h.p.z - 2, -11, 2.5, -2.5, 4.1);
  // Old gas lamps and bent roadside railings.
  for (let i = -3; i <= 3; i++) {
    const x = i % 2 === 0 ? 5.6 : -5.9,
      z = i * 23 + 4;
    let a = new V(x, 0, z),
      u = a.clone().add(new V(f(-0.72, 0.72), 5, 0));
    b.bar(a, u, 0.088, iron);
    b.tube(x, 0.67, z, 0.24, 1.68, iron, 2);
    for (let k = 0; k < 3; k++) b.tube(x, 0.87 + k * 0.29, z, 0.257, 0.1, brass, 5);
    b.box(u.x, u.y, u.z, 0.49, 0.14, 0.49, brass, 2);
    b.box(
      u.x,
      u.y + 0.54,
      z,
      0.43,
      0.92,
      0.43,
      i === 2 ? [1.23, 0.59, 0.16] : 0x778378,
      i === 2 ? 6 : 3,
    );
    if (i === 2) shine(u.x, 5.49, z + 0.37, 4, 0xff9745, 0.63);
    for (let j = 0; j < 4; j++) {
      const q = new V((j % 2) - 0.5, 0, (j >> 1) - 0.5);
      b.bar(
        u.clone().addScaledVector(q, 0.4),
        u
          .clone()
          .addScaledVector(q, 0.7)
          .add(new V(0, 1, 0)),
        0.064,
        iron,
        2,
        true,
      );
    }
    b.add(new T.ConeGeometry(0.64, 0.53, 4), u.x, u.y + 1.26, z, 1, 1, 1, iron, 2, 0, 0.78);
    for (let j = 0; j < 19; j++) {
      const zz = z - 10 + j * 0.33;
      b.box(x, 1, zz, 0.055, 1.86, 0.052, iron, 2, 0.04 * random());
      b.add(new T.ConeGeometry(0.092, 0.36, 5), x, 2, zz, 1, 1, 1, brass, 2);
    }
    b.box(x, 1.67, z - 7, 0.074, 0.077, 6.15, iron, 2);
  }
  flush();
  // Each district has a navigational silhouette visible from its own bell.
  if (index === 0) {
    for (let side of [-1, 1])
      for (let z of [-61, -31, 0, 41, 68]) {
        const x = side * (z === 68 ? 16 : 10) + f(-0.8, 0.8);
        const h = f(9, 17);
        const a = new V(x, 0, z),
          top = new V(x + f(-1, 1), h, z);
        b.bar(a, top, 0.24, oak, 1);
        for (let j = 0; j < 7; j++) {
          const start = a.clone().lerp(top, 0.38 + j * 0.086);
          const end = start.clone().add(new V(f(-4, 4), f(0.95, 3.1), f(-3, 3)));
          b.bar(start, end, 0.12, oak, 1);
          for (let k = 0; k < 4; k++) {
            const q = start.clone().lerp(end, 0.35 + k * 0.19),
              tip = q.clone().add(new V(f(-1.4, 1.4), f(0.53, 2.4), f(-1.3, 1.3)));
            b.bar(q, tip, 0.045, oak, 1);
            weed(q.x, q.y, q.z, f(0.35, 2.4));
          }
        }
      }
  } else if (index === 1) {
    for (let i = 0; i < 31; i++) {
      const x = (i % 2 ? 1 : -1) * f(9, 36),
        z = f(-72, 51),
        size = f(3.3, 8.7);
      for (let j = 0; j < 8; j++) {
        let a = new V(x, 0, z),
          v = new V(f(-1, 1), f(0.8, 1.81), f(-1, 1));
        for (let k = 0; k < 7; k++) {
          let end = a.clone().addScaledVector(v, size * 0.19);
          b.bar(a, end, 0.14 * (1 - k * 0.086), 0x8f4135, 3);
          v.x += f(-0.54, 0.54);
          v.z += f(-0.63, 0.63);
          a = end;
          b.rock(
            a.x,
            a.y,
            a.z,
            0.18,
            0.31,
            0.15,
            k === 6 ? [0.94, 0.49, 0.32] : 0xbd5844,
            k === 6 ? 6 : 3,
          );
        }
      }
      if (i % 6 === 0) flush();
    }
  } else if (index === 2) {
    for (let z = -70; z <= 69; z += 16) {
      for (let j of [-1, 1]) {
        if (random() < 0.17) continue;
        block(j * 8, z, 1.8, 1.8, 13.7);
        b.tube(j * 8, 6.7, z, 0.9, 14, rock, 3);
        for (let i = 0; i < 13; i++) b.tube(j * 8, i + 1, z, 0.95, 0.093, rock, 3);
        b.tube(j * 8, 13, z, 1.4, 0.86, pale, 3);
        for (let i = 0; i < 9; i++) {
          let a = ((i + 0.5) * Math.PI) / 18;
          b.box(j * 8 * Math.cos(a), 13.7 + 8 * Math.sin(a), z, 1.28, 1.31, 1.35, rock, 3, 0, 0, j * a);
          weed(j * 8 * Math.cos(a), 13.24 + 8 * Math.sin(a), z, f(0.36, 3.1));
        }
      }
    }
  } else {
    for (let z = -79; z <= 85; z += 19) {
      const height = f(13, 22);
      for (let j of [-1, 1]) {
        block(j * 8, z, 2.52, 2.52, height + 0.93);
        b.tube(j * 8, height * 0.5, z, 1.27, height, rustColor(), 2);
        b.tube(j * 8, height, z, 1.53, 1.81, iron, 2);
        for (let i = 0; i < 4; i++) b.tube(j * 8, height - i * 3.91, z, 1.39, 0.42, brass, 2);
        b.tube(j * 8, height + 0.97, z, 0.38, 0.35, [1.8, 0.116, 0.063], 6);
        shine(j * 8, height + 0.98, z, 6, 0xff2d19, 0.87);
      }
      block(0, z, 16.4, 1.38, height + 0.69, height - 0.69);
      b.tube(0, height, z, 0.72, 16.4, 0x845840, 2, 0, 0, half);
    }
  }
  if (b.k.length) flush();
  const animate = landmarks(mat, root, index, shine, block);
  return (s, t) => {
    animate(t, s);
    for (const { home, person, pos, label } of actors) {
      const dist = s.p.distanceTo(pos);
      label.visible = dist < 22;
      person.position.y = pos.y + 0.054 * Math.sin(t * 1.17 + pos.x);
      person.rotation.z = 0.046 * Math.cos(t + pos.x);
      person.visible = home.air > 0;
    }
  };
  function rustColor() {
    return random() > 0.5 ? 0x694632 : 0x485152;
  }
}
