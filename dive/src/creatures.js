// All species face local +Z. Body sections use (z, centre height, width, height).
// Animated skin IDs correspond to the swimming functions in water.js.
import * as T from 'three';
import { Batch, tau } from './mesh.js';
import { rng, sand } from './districts.js';
const V = T.Vector3;
const ink = 0x071519,
  pearl = 0xc6d5c2,
  slate = 0x435b65,
  indigo = 0x263446;
const smooth = new T.SphereGeometry(1, 24, 14);
function hull(shape, sides = 24) {
  const g = new T.BufferGeometry(),
    p = [],
    st = [],
    idx = [];
  for (const [i, [z, y, width, height]] of shape.entries()) {
    for (let j = 0; j <= sides; j++) {
      const a = (j * tau) / sides;
      p.push(width * Math.cos(a), y + height * Math.sin(a), z);
      st.push(j / sides, i / (shape.length - 1));
      const k = i * (sides + 1) + j;
      if (i && j) idx.push(k - sides - 2, k - sides - 1, k, k - sides - 2, k, k - 1);
    }
  }
  g.setAttribute('position', new T.Float32BufferAttribute(p, 3));
  g.setAttribute('uv', new T.Float32BufferAttribute(st, 2));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}
function body(b, shape, c, k) {
  b.add(hull(shape), 0, 0, 0, 1, 1, 1, c, k);
}
// Curved membranes join the leading and trailing edges.
function fin(b, shape, c, k) {
  let last;
  for (const [x, y, z, X, Y, Z] of shape) {
    const a = new V(x, y, z),
      d = new V(X, Y, Z);
    if (last) {
      b.tri(last[0], a, d, c, k);
      b.tri(d, last[1], last[0], c, k);
    }
    last = [a, d];
  }
}
function eye(b, x, y, z, rad, k, iris = 0xb48f58) {
  const side = Math.sign(x);
  b.ball(x, y, z, rad * 0.63, rad, rad * 1.12, iris, k);
  b.ball(x + side * rad * 0.36, y, z + rad * 0.18, rad * 0.51, rad * 0.83, rad * 0.78, ink, k);
  b.ball(
    x + side * rad * 0.81,
    y + rad * 0.33,
    z + rad * 0.35,
    rad * 0.125,
    rad * 0.135,
    rad * 0.125,
    pearl,
    k,
  );
}
function humpback(b) {
  const k = 22,
    c = 0x354956;
  body(
    b,
    [
      [-8.5, 0, 0.035, 0.06],
      [-7.37, 0.04, 0.21, 0.28],
      [-6, 0.08, 0.31, 0.49],
      [-5, 0.12, 0.44, 0.63],
      [-3.5, 0.08, 0.71, 0.89],
      [-2, 0.03, 0.95, 1.16],
      [0, 0.03, 1.24, 1.46],
      [1.32, 0, 1.37, 1.47],
      [2.51, -0.04, 1.41, 1.39],
      [3.43, -0.13, 1.39, 1.24],
      [4.21, -0.14, 1.24, 1.07],
      [5.01, -0.06, 1.12, 0.8],
      [5.81, 0.03, 0.79, 0.54],
      [6.34, 0.09, 0.37, 0.33],
      [6.48, 0.12, 0.07, 0.12],
      [6.51, 0.12, 0, 0],
    ],
    c,
    k,
  );
  for (const sign of [-1, 1]) {
    const d = sign;
    fin(
      b,
      [
        [0, 0, -6.6, 0, 0, -8.24],
        [d * 0.76, 0.12, -6.94, d * 0.76, 0.12, -8.47],
        [d * 1.62, 0.17, -7.36, d * 1.62, 0.17, -8.56],
        [d * 2.42, 0.2, -7.96, d * 2.42, 0.2, -8.65],
        [d * 3.03, 0.08, -8.65, d * 3.03, 0.08, -8.76],
      ],
      0x354b58,
      k,
    );
    fin(
      b,
      [
        [d * 0.9, -0.33, 2.1, d * 0.9, -0.4, 0.22],
        [d * 1.72, -0.48, 1.32, d * 1.72, -0.49, -0.06],
        [d * 2.65, -0.58, 0.09, d * 2.65, -0.58, -0.95],
        [d * 3.5, -0.49, -1.3, d * 3.5, -0.49, -2.02],
        [d * 4.01, -0.41, -2.54, d * 4.01, -0.41, -2.66],
      ],
      0xa1b0ad,
      k,
    );
    eye(b, d * 1.365, -0.26, 3.47, 0.121, k);
    let prev = new V(d * 1.36, -0.29, 3.17);
    for (let j = 1; j <= 14; j++) {
      const q = j / 14;
      const p = new V(d * (1.39 - 0.36 * q - 1.02 * q ** 5), -0.34 + 0.57 * q * q, 3.17 + 3.3 * q);
      b.bar(prev, p, 0.044, ink, k);
      prev = p;
      if (j > 4) b.ball(p.x * 0.91, p.y + 0.31, p.z, 0.06, 0.082, 0.071, slate, k);
    }
    // Throat pleats converge at the lower jaw.
    for (let row = 0; row < 10; row++) {
      let last;
      for (let j = 0; j <= 12; j++) {
        const q = j / 12,
          a = row * 0.124,
          r = 1.42 - q * q * 0.98;
        const v = new V(d * Math.sin(a) * r, -0.08 - Math.cos(a) * (1.4 - 1.18 * q * q), 2.1 + 4.16 * q);
        if (last) b.bar(last, v, 0.026, 0x859499, k);
        last = v;
      }
    }
  }
  b.ball(0, 1.02, -2.24, 0.14, 0.45, 0.64, c, k, 0.56);
  b.tri(new V(0, 1.18, -2.25), new V(0, 1.9, -3.1), new V(0, 0.93, -2.92), c, k);
}
function shark(b) {
  const k = 23,
    c = 0x526c76;
  body(
    b,
    [
      [-3.01, 0, 0.01, 0.022],
      [-2.3, 0, 0.092, 0.113],
      [-1.67, 0, 0.153, 0.185],
      [-0.91, 0, 0.276, 0.31],
      [0, 0, 0.439, 0.42],
      [0.58, -0.02, 0.43, 0.39],
      [1.07, -0.033, 0.344, 0.283],
      [1.54, 0, 0.248, 0.128],
      [1.8, 0.038, 0.1, 0.054],
      [1.87, 0.043, 0, 0],
    ],
    c,
    k,
  );
  fin(
    b,
    [
      [0, 0.29, 0.41, 0, 0.31, -0.48],
      [0, 0.65, 0.04, 0, 0.65, -0.29],
      [0, 0.95, -0.27, 0, 0.94, -0.34],
    ],
    0x2f4755,
    k,
  );
  fin(
    b,
    [
      [0, -0.045, -2.36, 0, 0.03, -2.01],
      [0, 0.11, -2.61, 0, 0.262, -2.31],
      [0, 0.27, -2.81, 0, 0.527, -2.5],
      [0, 0.68, -3.13, 0, 0.81, -2.83],
      [0, 0.955, -3.27, 0, 0.997, -3.24],
    ],
    slate,
    k,
  );
  fin(
    b,
    [
      [0, 0.04, -2.16, 0, 0.04, -2.61],
      [0, -0.16, -2.43, 0, -0.13, -2.63],
      [0, -0.389, -2.67, 0, -0.37, -2.79],
      [0, -0.51, -2.87, 0, -0.52, -2.91],
    ],
    slate,
    k,
  );
  for (const a of [-1, 1]) {
    fin(
      b,
      [
        [a * 0.26, -0.14, 0.71, a * 0.26, -0.14, -0.09],
        [a * 0.75, -0.28, 0.18, a * 0.75, -0.28, -0.36],
        [a * 1.19, -0.4, -0.51, a * 1.19, -0.4, -0.63],
      ],
      slate,
      k,
    );
    eye(b, a * 0.303, 0.013, 1.24, 0.052, k);
    for (let j = 0; j < 5; j++)
      b.ball(a * (0.429 - j * 0.012), -0.034, 0.56 + j * 0.09, 0.014, 0.179, 0.019, indigo, k, -0.19);
    b.bar(new V(a * 0.289, -0.09, 1.17), new V(a * 0.112, -0.082, 1.54), 0.014, ink, k);
  }
}
function turtle(b) {
  const skin = 0x8e995b,
    shell = 0x644f2c;
  b.add(smooth, 0, 0, 0, 0.778, 0.414, 1.08, 0x957140, 25);
  b.add(smooth, 0, -0.116, 0, 0.764, 0.232, 1.064, 0xd8bb79, 25);
  // A continuous shell with the scute pattern projected in local space.
  for (const d of [-1, 1]) {
    for (let j = 0; j <= 14; j++) {
      const a = (j * Math.PI) / 14;
      b.ball(
        d * 0.758 * Math.sin(a),
        -0.026,
        1.062 * Math.cos(a),
        0.073,
        0.046,
        0.131,
        j % 2 ? 0x836033 : 0x614429,
        24,
        0,
        Math.PI / 2 + d * a,
        -0.11 * d,
      );
    }
    b.add(smooth, d * 0.913, -0.088, 0.305, 0.29, 0.062, 0.79, skin, 26, -0.12, -d * 0.91, -0.08);
    b.add(smooth, d * 1.412, -0.17, -0.223, 0.156, 0.048, 0.42, 0x657442, 26, -0.13, -d * 0.53);
    b.add(smooth, d * 0.493, -0.158, -0.784, 0.228, 0.073, 0.446, skin, 24, 0, -d * 0.44);
    for (let j = 0; j < 12; j++) {
      const q = j / 11;
      b.ball(
        d * (0.72 + 0.62 * q),
        -0.025 - 0.079 * q,
        0.57 - 0.619 * q,
        0.051,
        0.02,
        0.046,
        0x514631,
        26,
      );
    }
  }
  b.ball(0, 0, 0.931, 0.152, 0.128, 0.442, skin, 24, -0.21);
  b.add(smooth, 0, 0.09, 1.238, 0.201, 0.196, 0.288, skin, 24, -0.13);
  b.ball(0, 0.02, 1.41, 0.172, 0.085, 0.128, 0xc8ac75, 24);
  b.ball(0, 0.058, 1.479, 0.114, 0.067, 0.065, 0xb39a63, 24);
  b.box(0, 0.038, 1.526, 0.126, 0.009, 0.014, 0x2a2718, 24);
  for (const sign of [-1, 1]) {
    eye(b, sign * 0.165, 0.139, 1.315, 0.048, 24);
    b.ball(sign * 0.065, 0.145, 1.488, 0.014, 0.017, 0.013, ink, 24);
    for (let i = 0; i < 8; i++)
      b.ball(sign * 0.071, 0.267 - i * 0.004, 1.204 + i * 0.024, 0.023, 0.014, 0.024, 0x5a5737, 24);
  }
}
function cuttle(b) {
  const k = 27;
  body(
    b,
    [
      [-0.35, 0, 0.18, 0.13],
      [-0.16, 0, 0.284, 0.29],
      [0.17, 0, 0.39, 0.39],
      [0.61, 0, 0.338, 0.359],
      [1.12, 0, 0.204, 0.256],
      [1.48, 0, 0, 0],
    ],
    0x76294f,
    k,
  );
  b.ball(0, 0, -0.39, 0.315, 0.268, 0.392, 0x934348, k);
  for (const d of [-1, 1]) {
    eye(b, d * 0.303, 0.038, -0.452, 0.083, k, 0x875f32);
    let rows = [];
    for (let i = 0; i <= 17; i++) {
      const q = i / 17,
        z = q * 1.44,
        w = 0.49 * Math.sin(q * 3.14);
      rows.push([d * 0.13, 0, z, d * (0.264 + w * (0.96 + q * 0.62)), 0.086 * Math.sin(q * 12), z]);
      b.ball(d * 0.332 * Math.sin(q * 3.14), 0.16, z, 0.032, 0.033, 0.036, [0.35, 1.1, 1.3], k);
    }
    fin(b, rows, 0x88407b, k);
  }
  for (let j = 0; j < 10; j++) {
    const a = (tau * j) / 10;
    let start = new V(Math.cos(a) * 0.16, Math.sin(a) * 0.15, -0.53);
    for (let i = 1; i <= 12; i++) {
      const q = i / 12,
        r = 0.18 + 0.22 * q + 0.09 * Math.sin(i * 0.7 + j);
      const p = new V(Math.cos(a) * r, Math.sin(a) * r, -0.53 - q * (j % 5 === 0 ? 2.66 : 1.29));
      b.bar(start, p, 0.056 * (1 - q * 0.83), 0xa75963, 28);
      if (i === 12) b.ball(p.x, p.y, p.z, 0.025, 0.031, 0.084, [0.52, 1.33, 1.36], 28);
      start = p;
    }
  }
}
function eel(b) {
  const k = 33;
  body(
    b,
    [
      [-5, 0, 0, 0],
      [-4.5, 0, 0.048, 0.105],
      [-3.4, 0, 0.112, 0.16],
      [-2, 0, 0.13, 0.21],
      [-0.36, 0, 0.155, 0.23],
      [0.25, 0, 0.192, 0.24],
      [0.52, 0.023, 0.171, 0.177],
      [0.79, 0.032, 0.088, 0.063],
      [0.86, 0.046, 0, 0],
    ],
    0x1c4e56,
    k,
  );
  const crest = [];
  for (let j = 0; j <= 52; j++) {
    const z = 0.26 - j * 0.1,
      h = Math.min(1, Math.max(0, (z + 5) / 1.8)),
      r = Math.sin(j * 0.32) * 0.022;
    crest.push([0, 0.02, z, 0, (0.37 + r) * h, z - 0.068]);
  }
  fin(b, crest, 0xe2973d, k);
  for (let d of [-1, 1]) {
    eye(b, d * 0.155, 0.089, 0.524, 0.048, k);
    b.bar(new V(d * 0.069, 0.06, 0.78), new V(d * 0.13, 0.24, 0.948), 0.028, 0xffb53b, k);
  }
}
function octopus(b) {
  const color = 0xbc5736,
    k = 35;
  b.add(smooth, 0, 0.55, -0.29, 0.48, 0.625, 0.54, color, k, -0.41);
  b.ball(0, 0.42, 0.119, 0.42, 0.374, 0.49, 0xcf7145, k);
  for (const d of [-1, 1]) {
    b.ball(d * 0.305, 0.62, 0.322, 0.149, 0.185, 0.18, color, k);
    eye(b, d * 0.383, 0.638, 0.381, 0.091, k, 0xf1ad29);
  }
  for (let j = 0; j < 8; j++) {
    const a = (j * tau) / 8,
      r = 1.11 + 0.28 * Math.cos(j * 2.46);
    let prev = new V(Math.cos(a) * 0.17, 0.392, Math.sin(a) * 0.17);
    for (let i = 1; i <= 21; i++) {
      const q = i / 21,
        theta = a + (j % 2 ? 1 : -1) * q * q * 0.49;
      const radius = 0.157 + r * (q + 0.23 * Math.sin(q * 3.68));
      const tip = new V(
        radius * Math.cos(theta),
        0.14 + 0.21 * (1 - q) ** 3 + 0.061 * Math.cos(i * 0.59 + j) + q ** 6 * 0.38,
        radius * Math.sin(theta),
      );
      b.bar(prev, tip, 0.146 * (1 - q * 0.93), color, k);
      if (i < 16) b.rock(tip.x, 0.06 + tip.y, tip.z, 0.045, 0.041, 0.046, 0xe29960, k);
      prev = tip;
    }
  }
}
function crab(b) {
  const red = 0xb94722,
    k = 34;
  b.add(smooth, 0, 0.239, 0, 0.39, 0.152, 0.282, 0xc45e36, k);
  for (const d of [-1, 1]) {
    b.bar(new V(d * 0.15, 0.264, 0.14), new V(d * 0.17, 0.412, 0.218), 0.023, red, k);
    b.ball(d * 0.17, 0.411, 0.215, 0.04, 0.049, 0.048, ink, k);
    b.bar(new V(d * 0.21, 0.19, 0.12), new V(d * 0.469, 0.228, 0.337), 0.05, red, k);
    b.ball(d * 0.436, 0.293, 0.456, 0.099, 0.113, 0.186, red, k, 0.23);
    b.ball(d * 0.401, 0.371, 0.589, 0.043, 0.051, 0.138, 0xe78b4c, k, 0.39);
    b.ball(d * 0.447, 0.254, 0.611, 0.047, 0.046, 0.108, 0xe78b4c, k, -0.26);
    for (let i = 0; i < 4; i++) {
      const z = 0.24 - i * 0.183;
      const a = new V(0.24 * d, 0.194, z * 0.57),
        m = new V(d * (0.56 + 0.08 * Math.sin(i)), 0.28, z),
        tip = new V(d * 0.76, 0.016, z * 1.61);
      b.bar(a, m, 0.044, red, k);
      b.bar(m, tip, 0.026, 0xdb7a42, k);
      b.ball(m.x, m.y, m.z, 0.052, 0.049, 0.05, 0xe26e30, k);
      b.bar(tip, new V(tip.x * 1.089, -0.078, tip.z * 1.136), 0.014, 0xb4371c, k);
    }
  }
}
function butterfly(b) {
  const k = 29;
  body(
    b,
    [
      [-0.412, 0.02, 0.009, 0.041],
      [-0.312, 0.01, 0.026, 0.068],
      [-0.21, 0.02, 0.074, 0.196],
      [-0.12, 0.05, 0.091, 0.271],
      [0.0, 0.034, 0.107, 0.304],
      [0.104, 0.02, 0.091, 0.244],
      [0.19, 0.006, 0.066, 0.181],
      [0.27, -0.034, 0.04, 0.077],
      [0.35, -0.072, 0.019, 0.022],
      [0.37, -0.075, 0.003, 0.005],
    ],
    0xf4ac3c,
    k,
  );
  fin(
    b,
    [
      [0, 0.11, 0.195, 0, 0.146, -0.236],
      [0, 0.267, 0.068, 0, 0.259, -0.284],
      [0, 0.366, -0.126, 0, 0.336, -0.31],
      [0, 0.395, -0.29, 0, 0.359, -0.492],
      [0, 0.398, -0.47, 0, 0.375, -0.55],
    ],
    0xd68728,
    k,
  );
  fin(
    b,
    [
      [0, -0.08, 0.208, 0, -0.08, -0.281],
      [0, -0.22, 0.082, 0, -0.221, -0.322],
      [0, -0.247, -0.117, 0, -0.261, -0.392],
      [0, -0.315, -0.415, 0, -0.293, -0.424],
    ],
    0xf6ab36,
    k,
  );
  for (const d of [-1, 1]) {
    eye(b, d * 0.067, 0.035, 0.195, 0.028, k);
    fin(
      b,
      [
        [0, 0, -0.314, 0, 0, -0.513],
        [0, 0.082 * d, -0.41, 0, 0.082 * d, -0.505],
        [0, 0.122 * d, -0.488, 0, 0.12 * d, -0.499],
      ],
      0xe69125,
      k,
    );
    fin(
      b,
      [
        [d * 0.104, 0.009, 0.08, d * 0.105, -0.067, 0.042],
        [d * 0.157, -0.056, -0.041, d * 0.146, -0.132, -0.077],
        [d * 0.17, -0.12, -0.142, d * 0.152, -0.147, -0.136],
      ],
      0xd4b455,
      k,
    );
    b.bar(new V(d * 0.084, -0.117, 0.08), new V(d * 0.136, -0.385, -0.04), 0.006, 0xe6da9c, k);
  }
}
const breeds = [
  ['Humpback', humpback, 2.16],
  ['Reef shark', shark, 1.03],
  ['Hawksbill turtle', turtle, 1.01],
  ['Glass squid', cuttle, 0.68],
  ['Ribbon eel', eel, 0.62],
  ['Reef octopus', octopus, 0.83],
  ['Shore crab', crab, 0.56],
  ['Butterflyfish', butterfly, 0.48],
];
export function wildlife(mat, root, s) {
  const random = rng(s.d.seed + 77613),
    between = (a, b) => a + (b - a) * random();
  const prefabs = breeds.map(([, build]) => {
    const b = new Batch();
    build(b);
    return b.mesh(mat);
  });
  const subjects = [];
  const add = (species, x, y, z, len, wid, speed, angle, scale = 1) => {
    const [name, , size] = breeds[species],
      o = prefabs[species].clone();
    o.scale.setScalar(scale);
    root.add(o);
    subjects.push({
      o,
      name,
      species,
      size: size * scale,
      x,
      y,
      z,
      len,
      wid,
      speed,
      angle,
      scale,
      alarm: 0,
    });
  };
  // The mother and calf travel together above the street. Negative speed reverses a route.
  if (s.index === 0) {
    add(0, -15, 19.4, 45, 37, 11, 0.071, 0.02, 1.21);
    add(0, -16, 17.5, 48, 37, 11, 0.071, -0.17, 0.62);
    add(1, 0, 13, 37, 16, 8, -0.224, 2.62, 1.19);
    add(2, 1.2, 7.36, 69.5, 6.44, 2.1, -0.31, 0.44, 0.94);
    add(2, -8.6, 13.2, 56.1, 3.65, 4.6, 0.24, 0.84, 0.76);
    add(3, 5.4, 9.7, 69.5, 2.15, 3.62, 0.23, 0.37, 0.74);
    add(4, -3.2, 5.8, 66, 3.32, 4.65, 0.42, -0.8, 0.81);
    add(5, 3.48, 0, 74, 0.74, 0.44, 0.41, 0.66, 1.14);
    add(6, -3.4, 0, 77, 1.12, 1.22, 0.48, -1, 0.98);
    for (let i = 0; i < 13; i++)
      add(
        7,
        3.2 + between(-1.4, 1.4),
        6.4 + between(-1.07, 0.81),
        74 + between(-1, 1),
        3.2,
        1.8,
        0.51,
        between(0.22, 1.67),
        between(0.34, 0.67),
      );
    for (let i = 0; i < 8; i++)
      add(
        7,
        between(-7, -4),
        between(7, 9),
        72,
        1.8,
        2.6,
        -0.72,
        between(-0.6, 0.6),
        between(0.33, 0.77),
      );
  } else {
    // Distinct migration corridors as the visitor descends.
    add(0, 1, 23, -20, 69, 13, 0.045, 2.6, 1.23);
    if (s.index === 1) {
      add(2, -5, 11.2, 68, 6.1, 3, 0.26, 0.2, 1.01);
      add(2, 2.3, 9, 70, 3, 1.2, -0.22, 0.28, 0.7);
      for (let i = 0; i < 24; i++)
        add(7, between(-3, 3), between(7, 10), between(67, 72), 3, 1.8, 0.58, 0.38, 0.47);
      add(4, 1.8, 12, 62, 5.41, 3.1, -0.29, 0.32, 0.86);
    }
    if (s.index === 2) {
      for (let i = 0; i < 4; i++)
        add(3, 3.6 + i * 0.54, 8 + i * 1.2, 68 - i * 2, 2.3, 3, -0.23, 0.74, 0.74 + i * 0.14);
      add(1, -0.6, 11.8, 67, 7, 2.5, -0.21, 0.47, 0.89);
    }
    if (s.index === 3) {
      add(4, -4, 7.8, 68, 5, 3.5, 0.36, 0.14, 1.12);
      add(3, -3, 14.1, 61, 4, 3.25, 0.28, 1.55, 1.25);
      add(1, 1.6, 10, 50, 5.7, 3.41, -0.29, 0.32, 1.18);
    }
  }
  // Avoid picking a patrol ellipse that swims through a solid block.
  const kinds = [1, 2, 2, 3, 3, 4, 5, 6, 6, 7, 7];
  for (let i = 0; i < 123; i++) {
    const type = kinds[i % kinds.length],
      radius = type === 1 ? 9 : type === 5 || type === 6 ? 1.35 : 3.5;
    let x, z, y;
    for (let j = 0; j < 29; j++) {
      x = between(-92, 92);
      z = between(-92, 92);
      y = type === 1 ? between(12, 20) : type === 5 || type === 6 ? 0 : between(2.6, 15);
      if (
        (z < 65 || Math.abs(x) > 26) &&
        !s.blocks.some(
          (b) =>
            Math.abs(b.x - x) < b.w + radius + 0.72 &&
            Math.abs(b.z - z) < b.l + radius + 0.72 &&
            b.h > y - 2,
        )
      )
        break;
    }
    const dir = random() > 0.5 ? 1 : -1,
      rate = dir * between(0.14, 0.46),
      phase = between(0, tau);
    for (let j = 0; j < (type === 7 ? 6 : 1); j++) {
      add(
        type,
        x + j * 0.41,
        y + (j ? 0.68 * Math.sin(j) : 0),
        z + j * 0.21,
        radius,
        radius * 0.8,
        rate,
        phase + j * 0.21,
        between(0.62, 1.29),
      );
    }
  }
  let called = false;
  const gaze = new V();
  function move(t, dt) {
    if (!called && t > 2.6 && s.index === 0) {
      called = true;
      s.notify('whale', '');
    }
    for (const a of subjects) {
      const { o, x, y, z, len, wid, speed, species, scale } = a;
      const benthic = species === 5 || species === 6;
      if (species !== 0) {
        const dist = (x - s.p.x) ** 2 + (z - s.p.z) ** 2;
        if (dist > 3600) {
          o.visible = false;
          continue;
        }
        const frightened =
          (dist < 85 && s.mode === 'Burst') || (s.time - s.pulse.last < 1.75 && dist < 440);
        a.alarm += ((frightened ? 1 : 0) - a.alarm) * (1 - Math.exp(-dt * (frightened ? 6 : 1.08)));
      }
      a.angle += dt * speed * (1 + a.alarm * 3);
      const q = a.angle,
        px = x + len * Math.sin(q),
        pz = z + wid * Math.cos(q);
      const amp = species === 0 ? 1.36 : species === 7 ? 0.36 : 0.71;
      const py = benthic ? sand(px, pz) + 0.05 : y + amp * Math.sin(2 * q + x * 0.21) + a.alarm * 1.25;
      o.position.set(px, py, pz);
      o.visible =
        species === 0 ||
        o.position.distanceToSquared(s.p) < (species === 6 || species === 7 ? 28 : 52) ** 2;
      if (!o.visible) continue;
      const direction = speed > 0 ? 1 : -1;
      gaze
        .set(len * Math.cos(q), benthic ? 0 : 2 * amp * Math.cos(2 * q + x * 0.21), -wid * Math.sin(q))
        .multiplyScalar(direction)
        .add(o.position);
      o.lookAt(gaze);
      if (!benthic) o.rotateZ((species === 0 ? 0.075 : 0.14) * Math.sin(q * 2) + direction * 0.04);
      if (species === 6) o.rotateY(direction * 1.48);
      if (species === 3) o.scale.z = scale * (1 + 0.14 * Math.sin(t * 3.9 + x));
    }
  }
  return { subjects, move };
}
