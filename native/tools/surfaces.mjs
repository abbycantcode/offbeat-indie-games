import * as T from '../../dive/node_modules/three/build/three.module.js';

const V = T.Vector3;
export const tau = 2 * Math.PI;

// An indexed parametric patch. Join normals across the UV seam of closed
// cross sections to keep the highlights continuous during turns.
export function patch(columns, rows, sample, closed = false) {
  const vertices = [], uv = [], triangles = [];
  for (let j = 0; j <= rows; j++) {
    for (let i = 0; i <= columns; i++) {
      const u = i / columns, v = j / rows;
      vertices.push(...sample(u, v));
      uv.push(u, v);
      const k = j * (columns + 1) + i;
      if (i && j) triangles.push(k-columns-2, k-columns-1, k, k-columns-2, k, k-1);
    }
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute('position', new T.Float32BufferAttribute(vertices, 3));
  geometry.setAttribute('uv', new T.Float32BufferAttribute(uv, 2));
  geometry.setIndex(triangles);
  geometry.computeVertexNormals();
  if (closed) {
    const normals = geometry.attributes.normal;
    for (let j = 0; j <= rows; j++) {
      const a = j * (columns + 1), b = a + columns;
      const n = new V().fromBufferAttribute(normals, a);
      n.add(new V().fromBufferAttribute(normals, b)).normalize();
      normals.setXYZ(a, n.x, n.y, n.z);
      normals.setXYZ(b, n.x, n.y, n.z);
    }
  }
  return geometry;
}

// Interpolate the artist's sections along the spine with cubic Hermite spans.
export function section(rows, t) {
  const f = t * (rows.length - 1);
  const i = Math.min(rows.length - 2, Math.floor(f)), u = f - i;
  const a = rows[Math.max(0, i - 1)], b = rows[i], c = rows[i + 1];
  const d = rows[Math.min(rows.length - 1, i + 2)];
  return b.map((value, j) => value + u * (c[j] - value) * u * (3 - 2*u)
    + .5*u*(1-u)*((c[j] - a[j])*(1-u) - (d[j] - value)*u));
}

export function loft(rows, sides = 28, spans = 4) {
  return patch(sides, (rows.length - 1) * spans, (u, v) => {
    const [z, y, width, height] = section(rows, v);
    return [width * Math.cos(u * tau), y + height * Math.sin(u * tau), z];
  }, true);
}

// Rounded hydrofoils through the paired leading and trailing edges of a fin.
export function fin(b, rows, color, kind) {
  const horizontal = Math.abs(rows.at(-1)[0]-rows[0][0]) > .18;
  const steps = kind===22 ? 22 : Math.max(6, rows.length*2);
  const wing = patch(kind===22 ? 12 : 6, steps, (u,t) => {
    const [x,y,z,X,Y,Z] = section(rows,t);
    const a = u*tau;
    const chord = Math.hypot(X-x,Y-y,Z-z);
    const point = new V(x,y,z).lerp(new V(X,Y,Z),.5-.5*Math.cos(a));
    const center = kind===22 ? .087 : .054;
    const thickness = center*chord*Math.sin(a);
    if(horizontal) point.y+=thickness;
    else point.x+=thickness;
    if(kind===22) {
      point.z += .041*Math.sin(t*53)*Math.cos(a)**6;
      if(z> -4) point.y-=.45*t;
    }
    return point.toArray();
  },true);
  skin(b,wing,color,kind);
}

// Transport a local frame along a tapered arm, tendril or branch.
export function sweep(steps, sides, path, radius) {
  let tangent, axis = new V(0, 0, 1), cross, center;
  return patch(sides, steps, (u, t) => {
    if (!u) {
      center = path(t);
      tangent = path(Math.min(1, t + .001)).sub(path(Math.max(0, t - .001))).normalize();
      if (Math.abs(tangent.dot(axis)) > .98) axis.set(1, 0, 0);
      cross = new V().crossVectors(tangent, axis).normalize();
      axis = new V().crossVectors(cross, tangent);
    }
    const r = radius(t);
    return center.clone().addScaledVector(axis, Math.cos(u*tau)*r)
      .addScaledVector(cross, Math.sin(u*tau)*r).toArray();
  }, true);
}

export function skin(batch, geometry, color, kind) {
  batch.add(geometry, 0, 0, 0, 1, 1, 1, color, kind);
}
