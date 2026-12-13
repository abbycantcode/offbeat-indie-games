import * as T from 'three';
import { Vector3 as V } from 'three';
export const tau = Math.PI * 2;
const box = new T.BoxGeometry(),
  rock = new T.IcosahedronGeometry(1, 0),
  round = new T.SphereGeometry(1, 12, 8);
const cyl = new T.CylinderGeometry(1, 1, 1, 10),
  ring = new T.TorusGeometry(1, 0.065, 6, 24);
// Tiny fittings and coral tips rarely occupy more than a few pixels.
const bead = new T.SphereGeometry(1, 7, 5),
  smallRing = new T.TorusGeometry(1, 0.075, 4, 12);
const strand = new T.CylinderGeometry(1, 1, 1, 5, 1, true);
const pos = new V(),
  sc = new V(),
  rot = new T.Quaternion(),
  axis = new V(0, 1, 0),
  m = new T.Matrix4(),
  norm = new T.Matrix3(),
  v = new V(),
  e = new T.Euler();
const tints = new Map();
function color(c) {
  if (Array.isArray(c)) return c;
  if (!tints.has(c)) tints.set(c, [(c >> 16) / 255, ((c >> 8) & 255) / 255, (c & 255) / 255]);
  return tints.get(c);
}
export class Batch {
  constructor() {
    this.p = [];
    this.n = [];
    this.c = [];
    this.k = [];
    this.i = [];
    this.uv = [];
  }
  add(geo, x, y, z, w, h, d, c, k = 3, rx = 0, ry = 0, rz = 0) {
    if (rx !== null) rot.setFromEuler(e.set(rx, ry, rz, 'YXZ'));
    m.compose(pos.set(x, y, z), rot, sc.set(w, h, d));
    norm.getNormalMatrix(m);
    const a = geo.attributes.position,
      b = geo.attributes.normal,
      start = this.k.length;
    const rgb = color(c);
    for (let j = 0; j < a.count; j++) {
      v.fromBufferAttribute(a, j).applyMatrix4(m);
      this.p.push(v.x, v.y, v.z);
      v.fromBufferAttribute(b, j).applyNormalMatrix(norm);
      this.n.push(v.x, v.y, v.z);
      this.c.push(rgb[0], rgb[1], rgb[2]);
      this.k.push(k);
      this.uv.push(geo.attributes.uv?.getX(j) || 0, geo.attributes.uv?.getY(j) || 0);
    }
    if (geo.index) for (const idx of geo.index.array) this.i.push(idx + start);
    else for (let j = 0; j < a.count; j++) this.i.push(j + start);
  }
  box(x, y, z, w, h, d, c, k, rx, ry, rz) {
    this.add(box, x, y, z, w, h, d, c, k, rx, ry, rz);
  }
  rock(x, y, z, w, h, d, c, k, rx, ry, rz) {
    this.add(rock, x, y, z, w, h, d, c, k, rx, ry, rz);
  }
  ball(x, y, z, w, h, d, c, k, rx, ry, rz) {
    this.add(Math.max(w, h, d) < 0.15 ? bead : round, x, y, z, w, h, d, c, k, rx, ry, rz);
  }
  tube(x, y, z, r, h, c, k, rx, ry, rz) {
    this.add(cyl, x, y, z, r, h, r, c, k, rx, ry, rz);
  }
  ring(x, y, z, r, c, k, rx = 0, ry = 0, rz = 0) {
    this.add(r < 0.2 ? smallRing : ring, x, y, z, r, r, r, c, k, rx, ry, rz);
  }
  bar(a, b, r, c, k = 2, square = false) {
    v.subVectors(b, a);
    const h = v.length();
    rot.setFromUnitVectors(axis, v.normalize());
    this.add(
      square ? box : r < 0.14 ? strand : cyl,
      (a.x + b.x) * 0.5,
      (a.y + b.y) * 0.5,
      (a.z + b.z) * 0.5,
      r,
      h,
      r,
      c,
      k,
      null,
    );
  }
  tri(a, b, c, tint, k) {
    const j = this.k.length,
      rgb = color(tint);
    const no = v.subVectors(b, a).cross(pos.subVectors(c, a)).normalize();
    for (const point of [a, b, c]) {
      this.p.push(point.x, point.y, point.z);
      this.n.push(no.x, no.y, no.z);
      this.c.push(...rgb);
      this.k.push(k);
      this.uv.push(0, 0);
    }
    this.i.push(j, j + 1, j + 2);
  }
  mesh(mat, container) {
    const g = new T.BufferGeometry();
    for (const [attr, src, sz] of [
      ['position', this.p, 3],
      ['normal', this.n, 3],
      ['tint', this.c, 3],
      ['kind', this.k, 1],
    ])
      g.setAttribute(attr, new T.Float32BufferAttribute(src, sz));
    g.setAttribute('uv', new T.Float32BufferAttribute(this.uv, 2));
    g.setIndex(this.i);
    g.computeBoundingSphere();
    const o = new T.Mesh(g, mat);
    if (container) container.add(o);
    this.p = this.n = this.c = this.k = this.i = this.uv = null;
    return o;
  }
}
export function glowMap() {
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 128;
  const context = canvas.getContext('2d'),
    g = context.createRadialGradient(64, 64, 0, 64, 64, 64);
  for (const [p, a] of [
    [0, 1],
    [0.06, 0.84],
    [0.15, 0.47],
    [0.37, 0.2],
    [0.62, 0.074],
    [1, 0],
  ])
    g.addColorStop(p, 'rgba(255,255,255,' + a + ')');
  context.fillStyle = g;
  context.fillRect(0, 0, 128, 128);
  return new T.CanvasTexture(canvas);
}
const glow = typeof document === 'undefined' ? null : glowMap();
export function halo(root, p, r, c, intensity = 1) {
  const mat = new T.SpriteMaterial({
    map: glow,
    color: c,
    blending: T.AdditiveBlending,
    depthWrite: false,
    transparent: true,
    opacity: intensity,
  });
  const o = new T.Sprite(mat);
  o.position.copy(p);
  o.scale.setScalar(r);
  o.userData.alpha = intensity;
  root.add(o);
  return o;
}
export function release(group, material) {
  const textures = new Set(),
    meshes = new Set(),
    mats = new Set();
  group.traverse((obj) => {
    if (obj.geometry && !obj.isSprite) meshes.add(obj.geometry);
    if (obj.material && obj.material !== material) {
      mats.add(obj.material);
      if (obj.material.map && obj.material.map !== glow) textures.add(obj.material.map);
    }
  });
  for (const x of [...textures, ...meshes, ...mats]) x.dispose();
  group.removeFromParent();
}
