import { reefs } from './reef.js';
import { wildlife } from './creatures.js';
import { survey } from './resonance.js';
import * as T from 'three';
import { Batch, tau, halo } from './mesh.js';
import { V } from './water.js';
import { rng } from './districts.js';
const spine = 0x476873,
  bone = 0xc4bba4,
  black = 0x141d23;
// Loft elliptical sections along a curve, tapering the spine into the tail.
function form(shape, sides = 28) {
  const g = new T.BufferGeometry(),
    p = [],
    st = [],
    idx = [];
  for (const [i, [z, y, width, height]] of shape.entries()) {
    for (let j = 0; j <= sides; j++) {
      const a = (tau * j) / sides;
      p.push(Math.cos(a) * width, y + Math.sin(a) * height, z);
      st.push(j / sides, i / (shape.length - 1));
      let k = i * (sides + 1) + j;
      if (i && j) idx.push(k - sides - 2, k - sides - 1, k, k - sides - 2, k, k - 1);
    }
  }
  g.setAttribute('position', new T.Float32BufferAttribute(p, 3));
  g.setAttribute('uv', new T.Float32BufferAttribute(st, 2));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}
const mackerel = form(
  [
    [-0.79, 0.01, 0.012, 0.028],
    [-0.66, 0, 0.03, 0.045],
    [-0.48, 0, 0.063, 0.085],
    [-0.19, 0.01, 0.124, 0.175],
    [0.13, 0.01, 0.142, 0.218],
    [0.33, 0.02, 0.128, 0.19],
    [0.48, 0.027, 0.096, 0.134],
    [0.61, 0.018, 0.058, 0.08],
    [0.68, 0.009, 0.031, 0.04],
    [0.706, 0, 0, 0],
  ],
  12,
);
const iris = new T.SphereGeometry(1, 8, 5);
function hunter(mat, lantern) {
  const b = new Batch(),
    k = 11,
    skin = lantern ? 0x514955 : 0x385256;
  const jaws = lantern ? 1.19 : 1;
  const rand = rng(lantern ? 247 : 348);
  const body = form(
    [
      [-5.62, 0.08, 0.005, 0.032],
      [-5.11, 0.07, 0.056, 0.17],
      [-4.38, 0.01, 0.12, 0.23],
      [-3.9, 0.018, 0.194, 0.32],
      [-3.2, 0.031, 0.32, 0.41],
      [-2.4, 0.013, 0.49, 0.53],
      [-1.6, 0.03, 0.65, 0.73],
      [-0.5, 0.07, 0.82, 0.89],
      [0.14, 0.071, 0.9, 0.99],
      [0.61, 0.11, 0.98, 1.13],
      [1.14, 0.12, 1.03, 1.12],
      [1.49, 0.08, 1.03, 1.15],
      [1.76, 0.033, 1.01, 1.1],
      [2, -0.035, 0.94, 1.06],
      [2.16, -0.083, 0.86, 1.02],
      [2.27, -0.129, 0.846, 0.98],
      [2.32, -0.13, 0.819, 0.94],
    ],
    36,
  );
  b.add(body, 0, 0, 0, 1, jaws, 1, skin, k);
  const mouth = form([
    [2.33, -0.13, 0.827, 0.934],
    [2.27, -0.13, 0.763, 0.857],
    [2.04, -0.15, 0.608, 0.76],
    [1.83, -0.14, 0.43, 0.53],
    [1.24, -0.13, 0, 0],
  ]);
  b.add(mouth, 0, 0, 0, 1, jaws, 1, 0x4c1524, k);
  b.ball(0, -0.39, 1.79, 0.38, 0.29, 0.39, 0x3b1726, k);
  for (let i = 0; i < 41; i++) {
    const a = (i * tau) / 41,
      x = Math.cos(a),
      y = Math.sin(a),
      size = 0.16 + rand() * 0.56;
    for (let row = 0; row < 2; row++) {
      let r = 0.804 - row * 0.146,
        h = 0.915 - row * 0.137;
      let length = size * (row ? 0.69 : 1);
      const tooth = new T.ConeGeometry(0.024 + rand() * 0.036, length, 7);
      b.add(
        tooth,
        x * (r - length * 0.38),
        (-0.13 + y * (h - length * 0.38)) * jaws,
        2.35 - row * 0.25,
        1,
        1,
        1,
        0x9c916b,
        k,
        0.42,
        0,
        a + Math.PI / 2,
      );
    }
    b.ball(x * 0.829, (-0.13 + y * 0.924) * jaws, 2.32, 0.074, 0.083, 0.097, 0x634444, k);
  }
  for (let i = 0; i < 31; i++) {
    const z = 1.51 - i * 0.21,
      ht = 1.22 - Math.max(0, -z) * 0.213;
    const tip = ht + rand() * 0.32 + 0.13 + 0.93 * Math.exp(-Math.pow((z + 0.85) * 1.66, 2));
    b.tri(new V(0, ht - 0.31, z), new V(0, tip, z - 0.53), new V(0, ht - 0.37, z - 0.58), spine, k);
    b.bar(new V(0, ht - 0.34, z), new V(0, tip, z - 0.53), 0.029, 0x878274, k, true);
  }
  for (const sign of [-1, 1]) {
    for (let j = 0; j < (lantern ? 3 : 1); j++) {
      const x = (0.863 + j * 0.07) * sign,
        y = 0.53 * jaws - j * 0.17,
        z = 1.86 - j * 0.28;
      b.ball(x, y, z, 0.202 - j * 0.04, 0.195 - j * 0.04, 0.215 - j * 0.04, black, k);
      b.ball(
        x + sign * 0.068,
        y + 0.019,
        z + 0.116,
        0.111 - j * 0.024,
        0.121 - j * 0.024,
        0.105 - j * 0.022,
        lantern ? [0.56, 1.81, 1.65] : [2.13, 0.41, 0.12],
        6,
      );
      b.ball(x + sign * 0.098, y + 0.022, z + 0.195, 0.041, 0.086, 0.04, black, k);
    }
    for (let i = 0; i < 6; i++) {
      const x = sign * (0.987 - i * 0.054);
      b.ball(
        x,
        0.11,
        1.15 - i * 0.227,
        0.073,
        0.61 - i * 0.047,
        0.054,
        0x10121a,
        k,
        -0.26,
        0,
        -0.088 * sign,
      );
      b.ball(
        x + sign * 0.014,
        0.12,
        0.99 - i * 0.227,
        0.062,
        0.62 - i * 0.041,
        0.057,
        0x64757e,
        k,
        -0.21,
        0,
        -0.092 * sign,
      );
    }
    for (let j = 0; j < 20; j++) {
      const t = j / 19;
      const tip = new V(
        (1.16 + 1.84 * Math.pow(t, 1.68)) * sign,
        -0.18 - 0.68 * Math.sin(t * 3.1),
        -1.34 - 0.42 * t + 0.091 * Math.sin(j * 1.9),
      );
      const base = new V(sign * 0.63, -0.21, 0.68 - 1.71 * (1 - t));
      b.bar(base, tip, 0.018, spine, k, true);
      b.tri(base, tip, new V(0.74 * sign, -0.2, 0.44), 0x243440, k);
    }
    for (let j = 0; j < 5; j++) {
      let last = new V(0.665 * sign, -0.67 + j * 0.065, 2.12);
      for (let i = 1; i < 11; i++) {
        let p = new V(
          sign * (0.71 + Math.sqrt(i * 0.1) * (1.09 + 0.24 * j)),
          -0.65 - i * 0.166 + 0.13 * j + Math.sin(i * 0.43) * 0.22,
          2.12 - i * i * (0.023 + 0.004 * j),
        );
        b.bar(last, p, 0.059 * (1 - i / 11), spine, k);
        last = p;
      }
    }
    b.tri(new V(0, 0.1, -4.23), new V(0.1, 1.51 * sign, -6.2), new V(0.04, 0.0, -5.46), skin, k);
  }
  if (lantern) {
    let last = new V(0, 1, 1);
    for (let i = 1; i <= 21; i++) {
      const a = i * 0.124,
        p = new V(0, 1 + Math.sin(a) * 1.51, 2.2 - Math.cos(a) * 1.23);
      b.bar(last, p, 0.041, spine, k);
      last = p;
    }
    b.ball(last.x, last.y, last.z, 0.18, 0.24, 0.18, [0.62, 1.65, 1.46], 6);
  }
  return b.mesh(mat);
}
function jelly(mat) {
  const b = new Batch();
  const dome = new T.SphereGeometry(0.82, 48, 21, 0, tau, 0, 1.81);
  for (let j = 0; j < 8; j++) {
    const a = (tau * j) / 8;
    b.ball(
      0.37 * Math.cos(a),
      -0.14,
      0.37 * Math.sin(a),
      0.127,
      0.39,
      0.121,
      [0.58, 0.78, 1.15],
      13,
      0.14,
    );
  }
  for (let i = 0; i < 13; i++) {
    const a = (tau * i) / 13;
    let prev;
    for (let j = 0; j <= 18; j++) {
      const theta = (j / 18) * 1.79,
        r = 0.833 * Math.sin(theta);
      const tip = new V(Math.cos(a) * r, 0.628 * Math.cos(theta), Math.sin(a) * r);
      if (prev) b.bar(prev, tip, 0.009, [0.43, 0.71, 0.84], 6, true);
      prev = tip;
    }
  }
  b.add(dome, 0, 0, 0, 1, 0.76, 1, [0.31, 0.73, 0.92], 13);
  b.ring(0, -0.128, 0, 0.806, [0.34, 1.19, 1.4], 6, Math.PI / 2);
  for (let i = 0; i < 24; i++) {
    const a = (i * tau) / 24,
      x = Math.sin(a) * 0.74,
      z = Math.cos(a) * 0.74;
    let v = new V(x, 0.05, z);
    b.ball(x, -0.21, z, 0.072, 0.14, 0.07, [0.51, 0.69, 1.2], 13);
    for (let j = 1; j < 25; j++) {
      const p = new V(
        x + Math.sin(i + j * 0.42) * 0.14,
        -j * (i % 2 ? 0.069 : 0.117),
        z + 0.13 * Math.cos(i + j * 0.42),
      );
      b.bar(v, p, 0.035 * (1 - j * 0.036), [0.53, 0.7, 1.1], 13, true);
      v = p;
    }
  }
  return b.mesh(mat);
}
function shoal(mat, rand) {
  let b = new Batch();
  // Merge each school once. Vertex displacement is local to each swimmer.
  const count = 12 + Math.floor(rand() * 17);
  for (let i = 0; i < count; i++) {
    const x = rand() * 9 - 4,
      y = rand() * 3,
      z = rand() * 6,
      s = 0.36 + rand() * 0.53;
    const p = (a, h, d) => new V(x + a * s, y + h * s, z + d * s);
    const fin = (a, h, d, color) => b.tri(p(...a), p(...h), p(...d), color, 21);
    b.add(mackerel, x, y, z, s, s, s, i % 3 === 0 ? 0x42898f : i % 3 === 1 ? 0x8493a9 : 0x98afb0, 14);
    for (const sign of [-1, 1]) {
      b.add(
        iris,
        x + sign * 0.09 * s,
        y + s * 0.06,
        z + s * 0.475,
        s * 0.022,
        s * 0.04,
        s * 0.044,
        0xb39b54,
        21,
      );
      b.add(
        iris,
        x + sign * 0.104 * s,
        y + s * 0.06,
        z + s * 0.48,
        s * 0.015,
        s * 0.03,
        s * 0.031,
        0x0b1116,
        21,
      );
      b.rock(
        x + sign * 0.118 * s,
        y + s * 0.075,
        z + s * 0.485,
        s * 0.006,
        s * 0.009,
        s * 0.008,
        0xddfbfe,
        21,
      );
      fin(
        [0.13 * sign, 0.036, 0.28],
        [0.27 * sign, -0.088, -0.23],
        [0.14 * sign, -0.061, 0.14],
        0x304e57,
      );
      fin(
        [0.057 * sign, -0.11, 0.08],
        [0.099 * sign, -0.24, -0.22],
        [0.028 * sign, -0.081, -0.32],
        0x8d8055,
      );
      fin([0, 0, -0.69], [0, 0.32 * sign, -1.093], [0, 0.115 * sign, -0.776], 0x425e62);
      fin([0, 0.15 * sign, -0.868], [0, 0, -0.58], [0, 0, -0.813], 0x657879);
      fin([0, 0.052 * sign, -0.55], [0, 0.108 * sign, -0.669], [0, 0.046 * sign, -0.645], 0x99783e);
    }
    fin([0, 0.19, 0.179], [0, 0.322, -0.064], [0, 0.149, -0.27], 0x304e53);
    fin([0, 0.151, -0.113], [0, 0.235, -0.14], [0, 0.078, -0.54], 0x406871);
  }
  return b.mesh(mat);
}
function ray(mat) {
  const b = new Batch(),
    k = 15;
  const body = form([
    [-1.84, 0.074, 0.06, 0.052],
    [-1.28, 0.01, 0.29, 0.116],
    [-0.62, 0.04, 0.58, 0.191],
    [0, 0.06, 0.79, 0.237],
    [0.54, 0.031, 0.761, 0.236],
    [0.93, 0.024, 0.628, 0.183],
    [1.113, 0.067, 0.41, 0.102],
    [1.148, 0.089, 0.29, 0.034],
  ]);
  b.add(body, 0, 0, 0, 1, 1, 1, 0x354b5b, k);
  b.ball(0, 0.027, 1.096, 0.43, 0.086, 0.053, 0x071318, k);
  b.tri(new V(0, 0.072, -1.16), new V(0, 0.53, -1.62), new V(0, 0.06, -1.78), 0x192c3d, k);
  for (const d of [-1, 1]) {
    let last;
    for (let i = 0; i <= 29; i++) {
      const q = i / 29,
        x = d * (0.34 + 2.64 * q);
      const profile = [];
      for (let j = 0; j <= 6; j++) {
        const width = j / 6;
        const z = 1 - q * q * 1.78 - width * (1 - q) ** 0.69 * 2.35;
        const pt = new V(x, 0.012 - 0.17 * q + 0.125 * Math.sin(width * Math.PI) * (1 - q), z);
        profile.push(pt);
        if (i && j) {
          const c = j === 1 || i > 26 ? 0x31404a : j === 2 && i < 15 ? 0xb0bec0 : 0x243c4d;
          b.tri(last[j - 1], last[j], pt, c, k);
          b.tri(profile[j - 1], last[j - 1], pt, c, k);
        }
      }
      last = profile;
    }
    b.ball(d * 0.591, 0.093, 0.87, 0.106, 0.106, 0.14, 0x17262d, k);
    b.ball(d * 0.659, 0.125, 0.94, 0.061, 0.063, 0.068, 0x060c12, k);
    let horn = [];
    for (let j = 0; j <= 11; j++) {
      const t = j / 11;
      horn.push([
        d * (0.444 + 0.113 * t),
        0.092 - 0.43 * t * t,
        0.925 + t * 0.7,
        d * (0.69 - 0.17 * t),
        -0.103 - 0.37 * t * t,
        0.89 + 0.7 * t,
      ]);
      const a = horn[j];
      if (j) {
        const l = horn[j - 1];
        b.tri(new V(...l.slice(0, 3)), new V(...l.slice(3)), new V(...a.slice(3)), 0x44646e, k);
        b.tri(new V(...l.slice(0, 3)), new V(...a.slice(3)), new V(...a.slice(0, 3)), 0x92a3a0, k);
      }
    }
  }
  b.bar(new V(0, 0.049, -1.41), new V(0, 0.29, -4.12), 0.029, 0x142124, k);
  return b.mesh(mat);
}
export function seaLife(world, d, index, root, state) {
  const mat = world.material,
    rand = rng(d.seed + 283);
  const reef = reefs(root, world, state);
  const ecology = wildlife(mat, root, state);
  const schools = [],
    predators = [],
    jellies = [];
  let recorder;
  if (state.cache) {
    const tape = new Batch(),
      p = state.cache.p;
    tape.box(0, -p.y * 0.5 - 0.28, 0, 0.25, p.y + 1, 0.24, 0x795137, 2);
    tape.box(0, 0, 0, 1.86, 1.36, 0.96, 0x966032, 5);
    for (let sign of [-1, 1]) {
      tape.box(0, 0, sign * 0.51, 1.71, 1.12, 0.13, 0x243039, 2);
      tape.box(0, 0, sign * 0.63, 1, 0.21, 0.1, [1.31, 1.4, 1.42], 6);
      tape.box(0, 0, sign * 0.63, 0.21, 1, 0.1, [1.31, 1.4, 1.42], 6);
      tape.bar(new V(sign * 0.66, 0.47, 0), new V(sign * 0.66, 1.18, 0), 0.07, bone, 2);
      tape.ring(sign * 0.37, 0.98, 0.04, 0.38, 0xac9479, 5);
    }
    recorder = tape.mesh(mat, root);
    recorder.position.copy(p);
    halo(recorder, new V(0, 1, 0), 6, 0xadfeff, 0.45);
  }
  const leviathan = hunter(mat, true);
  leviathan.scale.set(5.5, 4.4, 6.8);
  root.add(leviathan);
  const monster = hunter(mat, index > 1);
  for (const h of state.hunters) {
    const o = monster.clone();
    root.add(o);
    if (index > 1) halo(o, new V(0, 1.64, 3.25), 3.1, 0x61f2dc, 0.46);
    for (const sign of [-1, 1]) halo(o, new V(sign * 0.93, 0.5, 1.91), 0.89, 0xff3014, 0.43);
    predators.push({ h, o });
  }
  const medusa = jelly(mat);
  for (const j of state.jellies) {
    const o = medusa.clone();
    root.add(o);
    const glow = halo(o, new V(0, 0.14, 0), 5.7, 0x71e8ff, 0.32);
    jellies.push({ o, glow, j });
  }
  for (let i = 0; i < 41; i++) {
    const manta = i % 8 === 5,
      o = manta ? ray(mat) : shoal(mat, rand);
    root.add(o);
    let a = i * 1.73,
      base = new V(rand() * 167 - 84, 2 + rand() * 16, rand() * 167 - 84);
    if (i === 0) base.set(-3, 11, 39);
    if (i === 1) base.set(16, 6, 49);
    if (i === 5) base.set(-18, 16, 50);
    if (manta && index === 2) {
      base.set((i % 3) * 2 - 3, 11 + i * 0.16, 74 - i * 0.68);
      a = i * 0.04;
    }
    if (i === 2) base.set(1, 9, 71);
    if (i === 3) base.set(16, 9, 49);
    if (i === 4) base.set(-11, 13, 46);
    schools.push({
      o,
      base,
      a,
      manta,
      escape: new V(),
      r: manta && index === 2 ? 5 : i === 2 ? 12 : 9 + rand() * 12,
      s: 0.092 + rand() * 0.104,
    });
  }
  for (const g of schools) if (g.manta) ecology.subjects.push({ o: g.o, name: 'Manta ray', size: 2 });
  state.models = new Map(ecology.subjects.map((item) => [item.name, item.o]));
  state.models.set('Stinger', medusa);
  state.models.set(index > 1 ? 'Lantern maw' : 'Raker', monster);
  // Each plume rises out of a physical coupling, past the bell and towards the surface.
  const particles = [],
    seeds = [];
  const perVent = 56;
  const flow = new Float32Array(state.homes.length).fill(1);
  for (const p of [...state.homes, ...state.jobs]) {
    for (let i = 0; i < perVent; i++) {
      particles.push(p.p.x + rand() - 0.5, p.p.y, p.p.z + rand());
      seeds.push(rand());
    }
  }
  const vents = particles.length / 3;
  for (let i = 0; i < 550; i++) {
    particles.push((rand() - 0.5) * 2, 0, (rand() - 0.5) * 2);
    seeds.push(rand());
  }
  const geo = new T.BufferGeometry();
  geo.setAttribute('position', new T.Float32BufferAttribute(particles, 3));
  geo.setAttribute('seed', new T.Float32BufferAttribute(seeds, 1));
  const bubbles = new T.Points(
    geo,
    new T.ShaderMaterial({
      transparent: true,
      depthWrite: false,
      uniforms: {
        ...world.uniforms,
        bait: { value: state.bait },
        age: { value: 100 },
        offset: { value: vents },
        flow: { value: flow },
      },
      blending: T.AdditiveBlending,
      vertexShader: `uniform float time,age,offset;uniform vec3 bait;attribute float seed;varying float fade;
 uniform float flow[${flow.length}];
 void main(){
  float y=mod(seed*15.+time*(1.3+seed*.52),15.);
  vec3 p=position+vec3(sin(y+time+seed*8.)*.41+y*.084,y,.21*cos(y+seed*13.));
  bool jet=float(gl_VertexID)>=offset;
  if(jet){
    p=bait+position*(.62+age*.35)+vec3(.45*sin(seed*10.+time),age*(.37+seed*1.18),0.);
  }
  vec4 v=viewMatrix*vec4(p,1.);
  fade=(1.-smoothstep(0.,46.,-v.z))*(1.-smoothstep(10.,15.,y));
  int vent=gl_VertexID/${perVent};
  if(vent<${flow.length})fade*=flow[vent];
  if(jet)fade*=1.-smoothstep(5.,7.,age);
  gl_Position=projectionMatrix*v;gl_PointSize=clamp((37.+seed*61.)/max(.1,-v.z),1.,18.);
 }`,
      fragmentShader: `varying float fade;void main(){float r=length(gl_PointCoord-.5);gl_FragColor=vec4(.71,.95,1.,fade*(1.-smoothstep(.0,.12,abs(r-.38)))*(.88-gl_PointCoord.y*.69));}`,
    }),
  );
  bubbles.frustumCulled = false;
  root.add(bubbles);
  return function move(t, dt) {
    bubbles.material.uniforms.age.value = t - state.vent;
    for (let i = 0; i < flow.length; i++) flow[i] = Math.min(1, state.homes[i].air / 8);
    const eye = state.p;
    ecology.move(t, dt);
    reef(eye);
    if (recorder) recorder.visible = !state.cache.done;
    const age = t - state.eclipse;
    leviathan.visible = age > 1 && age < 18;
    const shade = leviathan.visible ? Math.pow(Math.sin(((age - 1) * Math.PI) / 17), 2) : 0;
    world.uniforms.day.value = d.light * (1 - 0.81 * shade);
    world.uniforms.water.value.fromArray(d.water).multiplyScalar(1 - 0.77 * shade);
    if (leviathan.visible) {
      const a = state.shadowYaw,
        across = (age - 8.5) * 7.8;
      leviathan.position.copy(state.shadowCenter);
      leviathan.position.x += Math.cos(a) * across + 12 * Math.sin(a);
      leviathan.position.z += Math.sin(a) * across - 12 * Math.cos(a);
      leviathan.position.y = 28 + 2 * Math.cos(age * 0.62);
      leviathan.rotation.set(0.02, Math.PI / 2 - a, 0.092 * Math.sin(t), 'YXZ');
    }
    for (const { h, o } of predators) {
      o.visible = !!h.hp && !h.dormant;
      if (!o.visible) continue;
      o.position.copy(h.p);
      o.lookAt(h.dir.clone().add(h.p));
      o.rotateZ(0.09 * Math.sin(t * 2));
      for (const sprite of o.children)
        sprite.material.opacity = sprite.userData.alpha * Math.exp(-h.p.distanceTo(eye) * d.mist * 1.3);
    }
    for (const { j, o, glow } of jellies) {
      o.visible = !!j.hp;
      if (!o.visible) continue;
      o.position.copy(j.p);
      const pulse = Math.sin(t * 2.5 + j.phase);
      o.scale.set(1 + pulse * 0.11, 1 - pulse * 0.11, 1 + pulse * 0.11);
      glow.material.opacity = (0.35 + 0.07 * pulse) * Math.exp(-j.p.distanceTo(eye) * d.mist);
    }
    for (const group of schools) {
      const { o, base, r, s, escape } = group;
      const hazard = state.hunters.find(
        (h) => h.hp && !h.dormant && h.p.distanceToSquared(o.position) < 121,
      )?.p;
      const spooked = hazard || eye.distanceToSquared(o.position) < 42;
      group.a += dt * s * (spooked ? 3.6 : 1);
      const a = group.a;
      o.position.set(
        base.x + r * Math.sin(a),
        base.y + 1.72 * Math.sin(a * 2),
        base.z + r * Math.cos(a),
      );
      const source = hazard || eye;
      const dist = o.position.distanceTo(source);
      const speed = 1 - Math.exp(-dt * (spooked ? 3.9 : 1.12));
      const push = Math.max(0, (hazard ? 12 : 6.3) - dist) / Math.max(0.1, dist);
      escape
        .multiplyScalar(1 - speed)
        .addScaledVector(o.position, speed * push)
        .addScaledVector(source, -speed * push);
      o.position.add(escape);
      o.rotation.set(-0.08 * Math.cos(a * 2), a + Math.PI / 2, 0.096 * Math.sin(a * 4));
      o.visible = o.position.distanceToSquared(eye) < 3700;
    }
    survey(state, ecology.subjects, dt);
  };
}
