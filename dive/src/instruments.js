import * as T from 'three';
import { Batch, tau } from './mesh.js';
import { rng } from './districts.js';

// A porcelain dial, bolted onto the relay cabinet. Its limits use exactly
// the same angle as the two latches in the pressure task.
function enamel(job) {
  const plate = document.createElement('canvas');
  plate.width = plate.height = 512;
  const c = plate.getContext('2d'),
    rand = rng(9241);
  c.translate(256, 256);
  const bg = c.createRadialGradient(0, -88, 4, 0, 0, 267);
  bg.addColorStop(0, '#f2e9bb');
  bg.addColorStop(0.73, '#cbcbaa');
  bg.addColorStop(0.88, '#a99367');
  bg.addColorStop(1, '#2f332e');
  c.fillStyle = bg;
  c.fillRect(-256, -256, 512, 512);
  const black = '#202f2d';
  function arc(r, a, b, color, width) {
    c.beginPath();
    c.arc(0, 0, r, a - Math.PI / 2, b - Math.PI / 2);
    c.strokeStyle = color;
    c.lineWidth = width;
    c.stroke();
  }
  arc(211, 0, tau, black, 2);
  arc(201, -2.2, 2.2, black, 3);
  if (job.type === 'valve') arc(177, -0.616, 0.616, '#20765c', 51);
  arc(179, -2.2, -1.76, '#983d28', 41);
  arc(179, 1.76, 2.2, '#983d28', 41);
  c.fillStyle = black;
  c.textAlign = 'center';
  c.textBaseline = 'middle';
  for (let i = 0; i <= 50; i++) {
    let a = (i / 50 - 0.5) * 4.4;
    c.save();
    c.rotate(a);
    c.fillRect(-1.5, -201, i % 5 ? 2 : 5, i % 5 ? 18 : 44);
    c.restore();
    if (i % 5 === 0) {
      c.font = 'bold 26px monospace';
      c.fillText(i / 5, 132 * Math.sin(a), -132 * Math.cos(a));
    }
  }
  c.font = 'bold 19px monospace';
  c.fillText('M • D • S', 0, -62);
  c.font = 'bold 24px monospace';
  c.fillText(job.name.toUpperCase(), 0, 101, 233);
  c.font = 'bold 17px monospace';
  c.fillText(job.type === 'tone' ? 'HYDROPHONE' : 'PRESSURE', 0, 133);
  c.fillRect(-49, 156, 98, 2);
  for (let j = 0; j < 5000; j++) {
    c.fillStyle = rand() < 0.5 ? '#71432426' : '#fffcdf39';
    c.fillRect(rand() * 512 - 256, rand() * 512 - 256, 1 + rand() * 4, rand() * 4);
  }
  for (let i = 0; i < 49; i++)
    arc(76 + rand() * 168, i, i + 0.03 + rand() * 0.21, '#4f3e212c', rand() * 1.8);
  const tex = new T.CanvasTexture(plate);
  return new T.Mesh(new T.CircleGeometry(0.457, 56), new T.MeshBasicMaterial({ map: tex }));
}
export function cabinet(job, b, mat, root) {
  const { x, y, z } = job.p,
    mid = y + 0.14;
  const dark = 0x2c3333,
    brass = 0x875630,
    edge = 0x9b7c4c,
    mint = [0.28, 0.87, 0.71];
  const axle = new T.CylinderGeometry(1, 1, 1, 40);
  const wheel = (r, offset, h, col, k = 2) =>
    b.add(axle, x, mid, z + offset, r, h, r, col, k, Math.PI / 2);
  b.box(x, y, z, 1.56, 2, 0.96, 0x3a514c, 2);
  b.box(x, y, z + 0.51, 1.42, 1.85, 0.145, dark, 2);
  b.box(x, y + 1.03, z + 0.04, 1.79, 0.063, 1.21, brass, 2);
  for (const sign of [-1, 1]) {
    b.box(x + sign * 0.689, y, z + 0.59, 0.059, 1.87, 0.062, brass, 2);
    for (let i = 0; i < 7; i++) {
      b.tube(x + sign * 0.84, y + 1.1 - 0.36 * i, z, 0.154, 0.066, dark, 2);
      b.box(x + sign * 0.84, y + 0.76, z + 0.153, 0.04, 0.62, 0.04, dark, 2);
    }
    for (let i = 0; i < 6; i++) {
      b.tube(x + sign * 0.654, y - 0.8 + i * 0.319, z + 0.633, 0.038, 0.078, edge, 5, Math.PI / 2);
      b.box(x + sign * 0.654, y - 0.8 + i * 0.319, z + 0.676, 0.052, 0.009, 0.011, dark, 2, 0, 0, i * 2);
    }
  }
  wheel(0.612, 0.613, 0.104, brass);
  wheel(0.575, 0.665, 0.091, dark);
  wheel(0.524, 0.69, 0.073, edge);
  b.ring(x, mid, z + 0.739, 0.488, brass, 5);
  for (let i = 0; i < 16; i++) {
    let a = (i * tau) / 16;
    b.tube(
      x + 0.551 * Math.cos(a),
      mid + 0.551 * Math.sin(a),
      z + 0.72,
      0.023,
      0.043,
      edge,
      5,
      Math.PI / 2,
    );
  }
  for (let i = 0; i < 5; i++) {
    b.box(x - 0.39 + i * 0.196, y - 0.655, z + 0.612, 0.158, 0.125, 0.072, brass, 2);
    b.box(
      x - 0.39 + i * 0.196,
      y - 0.655,
      z + 0.657,
      0.119,
      0.052,
      0.013,
      i === 0 ? [1, 0.37, 0.08] : mint,
      6,
    );
  }
  b.tube(x, y + 1.33, z, 0.117, 0.48, mint, 6);
  b.tube(x, y + 1.6, z, 0.156, 0.09, brass, 5);
  wheel(0.044, 0.798, 0.053, dark);
  wheel(0.023, 0.836, 0.028, edge, 5);
  const dial = typeof document === 'undefined' ? null : enamel(job);
  if (dial) {
    dial.position.set(x, mid, z + 0.735);
    root.add(dial);
  }
  const needle = new Batch();
  needle.box(0, 0.146, 0, 0.018, 0.465, 0.014, 0x8b1b0f, 6);
  needle.box(0, -0.063, 0, 0.039, 0.112, 0.022, dark, 2);
  const arm = needle.mesh(mat, root);
  arm.position.set(x, mid, z + 0.761);
  return (state, dist) => {
    if (dial) dial.visible = arm.visible = dist < 24;
    const task = job === state.job;
    const reading = job.done
      ? 1
      : task
        ? job.type === 'valve'
          ? state.cycle
          : state.charge
        : 0.04 + 0.014 * Math.sin(state.time * 3);
    arm.rotation.z = (0.5 - reading) * 4.4;
  };
}
