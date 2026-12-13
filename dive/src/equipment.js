import * as T from 'three';
import { rng } from './districts.js';

// Two strands of light converge from the rim of the visor. Both endpoints
// are in world space so a passing building can hide the discharge.
export function equipment(world) {
  const { camera, scene, uniforms } = world;
  const wire = new T.BufferGeometry();
  const ribbon = [],
    index = [];
  const n = 54;
  for (let side = 0; side < 2; side++)
    for (let j = 0; j <= n; j++) {
      const i = ribbon.length / 3;
      for (const edge of [-1, 1]) ribbon.push(j / n, edge, side * 2 - 1);
      if (j) index.push(i - 2, i, i - 1, i - 1, i, i + 1);
    }
  wire.setAttribute('position', new T.Float32BufferAttribute(ribbon, 3));
  wire.setIndex(index);
  const vars = {
    ...uniforms,
    age: { value: 1 },
    impact: { value: new T.Vector3() },
    lethal: { value: 0 },
    contact: { value: 0 },
  };
  function glow(g, vertexShader, fragmentShader, points = false) {
    const mat = new T.ShaderMaterial({
      uniforms: vars,
      vertexShader,
      fragmentShader,
      transparent: true,
      blending: T.AdditiveBlending,
      depthWrite: false,
      side: T.DoubleSide,
    });
    const obj = points ? new T.Points(g, mat) : new T.Mesh(g, mat);
    obj.frustumCulled = false;
    obj.renderOrder = 14;
    scene.add(obj);
    return obj;
  }
  const light = glow(
    wire,
    `
 uniform vec3 impact;
 uniform float age,time;
 varying vec2 st;
 void main(){
  float t=position.x,side=position.z;
  vec3 end=(viewMatrix*vec4(impact,1.)).xyz;
  vec3 p=mix(vec3(side*.304,-.273,-.305),end,t);
  float warp=sin(t*3.14159);
  p.xy+=warp*.042*vec2(cos(t*52.-time*47.+side),sin(t*49.+time*41.))*side;
  p.xy+=vec2(side*.67,.72)*position.y*(.05+t*.085+age*.085);
  st=position.xy;
  gl_Position=projectionMatrix*vec4(p,1.);
 }`,
    `
 uniform float age,time;varying vec2 st;
 void main(){
  float width=abs(st.y);
  vec3 rgb=vec3(.028,.83,1.)*.54*pow(1.-width,2.8)+vec3(1.,.99,.84)*(1.-smoothstep(.0,.155,width));
  float alpha=(1.-smoothstep(.07,.39,age))*(.86+.14*sin(st.x*110.-time*85.));
  gl_FragColor=vec4(rgb,alpha);
 }`,
  );
  const points = [],
    r = rng(162);
  for (let i = 0; i < 500; i++) {
    const a = r() * Math.PI * 2,
      y = r() * 2 - 1,
      rad = Math.cbrt(r()),
      spread = Math.sqrt(1 - y * y) * rad;
    points.push(Math.sin(a) * spread, y * rad, Math.cos(a) * spread);
  }
  const g = new T.BufferGeometry();
  g.setAttribute('position', new T.Float32BufferAttribute(points, 3));
  const sparks = glow(
    g,
    `
 uniform float age,lethal,contact;
 uniform vec3 impact;
 varying float a,s;
 void main(){
  float t=age/(.7+lethal*1.2);
  s=fract(position.z*298.);
  vec3 p=impact+position*(.45+lethal*2.64+contact*.6)*pow(t,.47)*(1.1+.41*s);
  p.y+=age*age*(.6+s*.77);
  p.xz+=.14*sin(10.*age+position.zx*3.);
  vec4 v=viewMatrix*vec4(p,1.);
  gl_Position=projectionMatrix*v;gl_PointSize=clamp((19.+s*83.)/max(1.,-v.z),2.,28.);
  a=(1.-smoothstep(s*.41,.72+.28*s,t))*(.35+.57*s);
 }`,
    `
 varying float a,s;uniform float lethal,age;
 void main(){
  vec2 uv=gl_PointCoord-.5;float r=length(uv);
  float w=1.-smoothstep(.04,.49,r);
  vec3 color=mix(vec3(.12,.92,1.),vec3(1.,.36,.11),lethal*step(.28,s));
  gl_FragColor=vec4(color,a*(w*w+.36*(1.-smoothstep(.0,.068,abs(r-.34)))));
 }`,
    true,
  );
  return function update(s, t, dt, move) {
    const p = s.pulse,
      age = t - p.last;
    light.visible = age < 0.39;
    sparks.visible = age < 1.95;
    vars.age.value = age;
    vars.impact.value.copy(p.end);
    vars.lethal.value = Number(p.kill);
    vars.contact.value = Number(p.hit);
    uniforms.burst.value = 1 - Math.min(age / 0.56, 1);
    uniforms.flashAt.value.copy(p.end);
    uniforms.rush.value = move ? s.cruise : 0;
    const fov = (camera.aspect < 1 ? 86 : 74) + (move ? 9 * s.cruise * s.cruise : 0);
    if (Math.abs(fov - camera.fov) > 0.018) {
      camera.fov = fov;
      camera.updateProjectionMatrix();
    }
  };
}
