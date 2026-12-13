import * as T from 'three';
import { Vector3 as V } from 'three';
import { Batch, tau } from './mesh.js';
import { RESERVE, clamp } from './districts.js';
import { LIFETIME } from './breath.js';

// Recess the room two metres into the original building. Keep the front
// texture aligned across the four strips of wall surrounding the opening.
export function facade(b, home, front, width, height, depth, shade) {
  const { x, y } = home.p;
  const floor = y - 0.27;
  const left = -width / 2,
    right = width / 2;
  b.box(x, height / 2 - 0.27, front - depth / 2 - 1, width, height + 0.54, depth - 2, shade, 16);
  function wall(l, r, low, high) {
    const start = b.k.length;
    b.box(x + (l + r) / 2, (low + high) / 2, front - 1, r - l, high - low, 2, shade, 16);
    for (let i = start; i < b.k.length; i++) {
      if (b.n[i * 3 + 2] < 0.9) continue;
      b.uv[i * 2] = (b.p[i * 3] - x) / width + 0.5;
      b.uv[i * 2 + 1] = (b.p[i * 3 + 1] + 0.54) / (height + 0.54);
    }
  }
  wall(left, -0.1, -0.54, height);
  wall(3.9, right, -0.54, height);
  wall(-0.1, 3.9, -0.54, floor);
  wall(-0.1, 3.9, floor + 2.34, height);
  for (const side of [-1, 1]) {
    const sx = x + 1.9 + side * 2.04;
    const sy = floor + 1.17 + side * 1.205;
    b.box(sx, floor + 1.17, front + 0.16, 0.16, 2.52, 0.32, 0x906641, 1);
    b.box(x + 1.9, sy, front + 0.12, 4.42, 0.18, 0.55, 0x9e8f7d, 1);
    b.box(x + 1.9, sy, front + 0.405, 4.39, 0.042, 0.038, 0x856539, 5);
    b.box(x + 1.9 + side * 1.44, floor + 1.17, front + 0.12, 0.045, 2.34, 0.1, 0x3f3322, 2);
    for (let j = 0; j < 8; j++)
      b.tube(sx, floor + 0.12 + j * 0.3, front + 0.33, 0.032, 0.04, 0xa1855b, 5, Math.PI / 2);
  }
  b.box(x + 1.9, floor + 2.221, front + 0.13, 4, 0.057, 0.12, 0x463425, 2);
}

const wood = 0x664432,
  soot = 0x170f11,
  ivory = 0xe7c48e,
  rust = 0x73432d;
// Part numbers are shared with the vertex shader. The neck, free arm,
// support arm and trailing legs move around different pivots.
const wall = 1,
  bulb = 2,
  body = 4,
  head = 5,
  grip = 6,
  reach = 7,
  legs = 8,
  debris = 9,
  waterline = 10;

function survivor(b, variant) {
  const coat = [0x2c3532, 0x683720, 0x25313d, 0x585345][variant % 4];
  const skin = [0xad7960, 0x8d5740, 0xc0916f][variant % 3];
  const hair = variant % 3 === 2 ? 0x47403c : 0x170f0d;
  const limb = (a, d, r, c, k) => b.bar(new V(...a), new V(...d), r, c, k);

  // Weight off the floor, knees bent, coat belted around the hips.
  for (const side of [-1, 1]) {
    const knee = [side * 0.18, 0.45, 0.21 + side * 0.126];
    const heel = [side * 0.17, 0.14, -0.07 + side * 0.09];
    limb([side * 0.103, 0.79, 0], knee, 0.107, soot, legs);
    limb(knee, heel, 0.076, soot, legs);
    b.ball(...knee, 0.101, 0.103, 0.108, soot, legs);
    b.ball(...heel, 0.082, 0.098, 0.167, soot, legs, 0.75);
  }
  b.ball(0, 0.838, 0, 0.211, 0.21, 0.149, coat, body);
  b.ball(0, 1.077, 0, 0.225, 0.327, 0.152, coat, body, -0.18);
  b.ball(0, 1.256, -0.018, 0.269, 0.129, 0.158, coat, body, 0, 0, -0.11);
  b.ball(0, 0.877, 0, 0.22, 0.046, 0.153, soot, body);
  for (const side of [-1, 1]) {
    limb([side * 0.155, 1.339, 0.076], [side * 0.065, 1.024, 0.134], 0.04, 0x2c1f1a, body);
    b.ball(side * 0.08, 1.341, 0, 0.046, 0.096, 0.114, coat, body, 0, 0, side * -0.41);
  }
  b.tube(0, 1.403, 0, 0.079, 0.234, skin, body);

  // Deep sockets, parted lips and soaked strands silhouetted against the lamp.
  b.ball(0, 1.588, 0.002, 0.133, 0.166, 0.145, skin, head);
  b.ball(0, 1.529, 0.067, 0.114, 0.115, 0.102, skin, head);
  b.ball(0, 1.47, 0.098, 0.085, 0.062, 0.061, skin, head);
  b.ball(0, 1.503, 0.162, 0.038, 0.022, 0.014, soot, head);
  b.ball(0, 1.572, 0.16, 0.025, 0.048, 0.033, skin, head, -0.34);
  for (const side of [-1, 1]) {
    b.ball(side * 0.127, 1.567, 0, 0.021, 0.046, 0.034, skin, head);
    b.ball(side * 0.055, 1.597, 0.136, 0.036, 0.016, 0.011, 0x301917, head);
    b.ball(side * 0.052, 1.619, 0.129, 0.048, 0.01, 0.021, hair, head, 0, 0, side * -0.23);
    b.ball(side * 0.056, 1.601, 0.147, 0.008, 0.005, 0.005, ivory, head);
  }
  b.ball(0, 1.667, -0.037, 0.147, 0.122, 0.154, hair, head, -0.28);
  b.ball(0, 1.573, -0.097, 0.131, 0.143, 0.091, hair, head);
  if (variant % 3 === 1) b.ball(0, 1.45, 0.063, 0.099, 0.084, 0.095, hair, head);
  for (let j = 0; j < 12; j++) {
    const side = j % 2 ? -1 : 1;
    const z = 0.078 - Math.floor(j / 2) * 0.041;
    const len = 0.16 + (variant % 3 === 0 ? 0.076 : 0.019) * (j % 5);
    const x = side * (0.123 - z * 0.098);
    b.tri(
      new V(x, 1.708, z),
      new V(x * 1.29, 1.642, z - 0.056),
      new V(x * 1.14, 1.68 - len, z - 0.069),
      hair,
      head,
    );
  }

  // One hand has a sliding grip on the vertical air riser.
  limb([-0.204, 1.292, 0], [-0.484, 1.455, 0.067], 0.083, coat, grip);
  b.ball(-0.469, 1.468, 0.068, 0.086, 0.083, 0.081, coat, grip);
  limb([-0.475, 1.451, 0.068], [-0.503, 1.68, 0.066], 0.074, coat, grip);
  limb([-0.503, 1.655, 0.066], [-0.53, 1.778, 0.056], 0.052, skin, grip);
  b.ball(-0.522, 1.787, 0.063, 0.061, 0.08, 0.065, skin, grip);
  for (let i = 0; i < 4; i++)
    b.ball(-0.572, 1.764 + i * 0.025, 0.118, 0.061, 0.018, 0.024, skin, grip);

  if (variant % 3 === 1) {
    // Huddled, free hand at the throat.
    limb([0.203, 1.231, 0], [0.32, 1.002, 0.2], 0.084, coat, reach);
    limb([0.32, 1.002, 0.2], [0.132, 1.291, 0.179], 0.068, coat, reach);
    b.ball(0.09, 1.346, 0.146, 0.058, 0.101, 0.046, skin, reach, 0, 0, 0.68);
    for (let j = 0; j < 4; j++)
      b.ball(0.055, 1.364 + j * 0.019, 0.152, 0.067, 0.014, 0.021, skin, reach, 0, 0, -0.22);
  } else {
    // A splayed hand reaches up and towards the diver, short of the glass.
    limb([0.2, 1.25, 0], [0.486, 1.316, 0.152], 0.086, coat, reach);
    b.ball(0.478, 1.31, 0.151, 0.085, 0.083, 0.083, coat, reach);
    limb([0.48, 1.31, 0.152], [0.556, 1.485, 0.253], 0.069, coat, reach);
    limb([0.543, 1.45, 0.23], [0.589, 1.585, 0.299], 0.049, skin, reach);
    b.ball(0.598, 1.623, 0.306, 0.063, 0.083, 0.031, skin, reach, 0.19, 0, -0.124);
    limb([0.56, 1.602, 0.315], [0.51, 1.659, 0.326], 0.018, skin, reach);
    for (let i = 0; i < 4; i++) {
      const x = 0.557 + i * 0.029,
        high = 1.781 - 0.012 * (i - 1) ** 2;
      limb([x, 1.665, 0.308], [x + (i - 1) * 0.022, high, 0.33], 0.012, skin, reach);
    }
  }
}

function shelter(b, variant) {
  const finish = [0x997854, 0x817265, 0x986849, 0x87846a][variant % 4];
  b.box(0, 1.17, -1.95, 4.04, 2.38, 0.06, finish, wall);
  for (const side of [-1, 1]) {
    b.box(side * 1.99, 1.17, -1, 0.03, 2.34, 2, 0x503932);
    b.box(0, 1.17 + side * 1.165, -1, 4, 0.04, 2, wood);
    b.box(side * 1.81, 1.17, -0.28, 0.119, 2.37, 0.22, wood, 3, 0, 0, side * 0.09);
    for (let j = 0; j < 3; j++) {
      b.box(
        side * 1.51,
        0.27 + j * 0.19,
        -1.29,
        1.23,
        0.142,
        0.12,
        wood,
        3,
        0.1,
        0.08,
        side * (j * 0.15 - 0.44),
      );
    }
  }
  // Ceiling joists and a corroded pipe still connected to the street valve.
  for (const z of [-0.45, -1.47]) b.box(0, 2.282, z, 4.01, 0.117, 0.165, wood);
  b.tube(-0.79, 1.095, -0.763, 0.052, 2.19, rust);
  b.tube(0, 2.17, -0.763, 0.065, 4.02, rust, 3, 0, 0, Math.PI / 2);
  for (let j = 0; j < 4; j++) {
    b.tube(-0.79, 0.19 + 0.42 * j, -0.763, 0.069, 0.086, rust);
    b.tube(-1.65 + j * 1.14, 2.17, -0.763, 0.083, 0.12, rust, 3, 0, 0, Math.PI / 2);
  }
  b.tube(-0.79, 2.17, -0.763, 0.087, 0.127, rust);
  for (let j = 0; j < 2; j++) {
    const at = (t) =>
      new V(
        -1.99 + 3.86 * t,
        2.352 - (1.26 - 0.08 * (variant % 3) - j * 0.154) * Math.sin(t * 3.14) ** 2,
        -1.62 + j * 0.25,
      );
    for (let i = 0; i < 16; i++) b.bar(at(i / 16), at((i + 1) / 16), j ? 0.017 : 0.026, soot, 3);
  }
  // Slipped picture frame, water stains and tally marks on the plaster.
  b.box(-1.31, 1.32, -1.865, 0.56, 0.74, 0.095, wood, 3, 0, 0, 0.27);
  b.box(-1.31, 1.32, -1.807, 0.477, 0.656, 0.02, ivory, 3, 0, 0, 0.27);
  b.ball(-1.334, 1.394, -1.78, 0.094, 0.122, 0.019, soot, 3, 0, 0, 0.27);
  b.ball(-1.27, 1.19, -1.78, 0.173, 0.102, 0.02, soot, 3, 0, 0, 0.27);
  for (let j = 0; j < 1 + (variant % 3); j++) {
    const x = 1.092 + 0.252 * j;
    for (let i = 0; i < 4; i++)
      b.box(
        x + i * 0.052,
        1.543,
        -1.905,
        0.013,
        0.17 + 0.028 * Math.sin(i),
        0.01,
        soot,
        3,
        0,
        0,
        0.093,
      );
    b.box(x + 0.075, 1.54, -1.894, 0.012, 0.254, 0.009, soot, 3, 0, 0, 1.053);
  }
  b.box(1.59, 1.03, -1.32, 0.196, 3.04, 0.155, wood, 3, 0, 0, variant % 2 ? 0.31 : -0.54);
  // Caged emergency lamp above the last air pocket.
  b.tube(0.7, 2.14, -1.32, 0.016, 0.38, soot);
  b.tube(0.7, 1.981, -1.32, 0.079, 0.084, soot);
  b.tube(0.7, 1.914, -1.32, 0.146, 0.041, rust);
  b.ball(0.7, 1.793, -1.32, 0.079, 0.139, 0.079, 0xffcc7a, bulb);
  for (let i = 0; i < 6; i++) {
    const a = (tau * i) / 6;
    b.tube(0.7 + Math.cos(a) * 0.114, 1.799, -1.32 + Math.sin(a) * 0.114, 0.009, 0.252, soot);
  }
  for (let i = 0; i < 2; i++) b.ring(0.7, 1.67 + i * 0.102, -1.32, 0.121, soot, 3, Math.PI / 2);
  for (let j = 0; j < 6; j++) {
    const x = 0.8 + ((j * 0.79) % 1.21);
    b.box(
      j % 2 ? -x : x,
      0,
      -0.3 - j * 0.205,
      0.27 + (j % 3) * 0.218,
      0.062,
      0.1,
      wood,
      debris,
      0,
      0.47 * j,
    );
  }
  survivor(b, variant);
}

// One shared height field for the moving surface, the wet line on the
// glass and the light on each object. Even a full home is already flooded.
const waterHeight = `
uniform float time, air, phase;
float level(vec2 p){
  float t=time*1.72+phase;
  float wave=sin(p.x*6.4-t)*.023+sin(p.y*9.+p.x*3.7+t*1.3)*.018;
  float loss=1.-air;
  return 1.07+.74*loss+.596*pow(loss,5.)+wave;
}`;

const interiorVertex =
  waterHeight +
  `
attribute vec3 tint;
attribute float kind;
uniform float slump;
varying vec3 albedo, normalLocal, local, world;
flat varying float part;
mat2 turn(float a){return mat2(cos(a),sin(a),-sin(a),cos(a));}
void main(){
  vec3 p=position, n=normal;
  float stress=1.-smoothstep(.14,.78,air);
  float t=time+phase;
  if(kind>=4. && kind<=8.){
    float strain=sin(t*3.4+stress*sin(t*3.4))*.5+.5;
    float lift=min(.329,.52*(1.-air))+.022*strain*(1.-slump);
    if(kind==5.){
      // Looking first at the diver, then up into the pocket.
      float tilt=.22+.39*stress+.14*strain*(1.-slump)-1.36*slump;
      mat2 r=turn(tilt);
      vec3 pivot=vec3(0.,1.418,0.);
      p-=pivot;
      p.zy=r*p.zy;
      n.zy=r*n.zy;
      r=turn(-.61-.28*sin(t*1.3)*(1.-slump)-.24*stress);
      p.xz=r*p.xz;
      n.xz=r*n.xz;
      p+=pivot;
    } else if(kind==6. || kind==7.){
      bool grip=kind==6.;
      vec2 shoulder=grip?vec2(-.204,1.292):vec2(.203,1.246);
      float tremor=.03*sin(t*9.)+.015*sin(time*16.);
      float angle=grip ? 1.74*slump :
        mix(.057+.154*sin(t*1.96)+stress*(.21+tremor),-1.88,slump);
      mat2 r=turn(angle);
      p.xy=shoulder+r*(p.xy-shoulder);
      n.xy=r*n.xy;
    } else if(kind==8.){
      float d=max(0.,.8-p.y);
      p.x-=d*(.22+.22*sin(t*1.64)+.58*slump);
      p.z+=d*(.34*sin(t*2.35)+.27*slump);
      p.y+=d*.74*slump;
    }
    float bob=(1.-slump)*(.032*sin(t*2.58)+.031*strain);
    p.x+=bob*(1.-smoothstep(1.24,1.76,p.y)*float(kind==6.));
    p.y+=lift-.81*slump;
    p+=vec3(-.22,0.,-.82);
  } else if(kind==9. || kind==10.){
    p.y+=min(2.38,level(p.xz));
    if(kind==9.)p.x+=.111*sin(t+p.z*4.);
  }
  local=p; normalLocal=n; albedo=tint; part=kind;
  world=(modelMatrix*vec4(p,1.)).xyz;
  gl_Position=projectionMatrix*viewMatrix*vec4(world,1.);
}`;

const interiorFragment =
  waterHeight +
  `
uniform sampler2D noiseTex;
uniform float density;
uniform vec3 water;
varying vec3 albedo, normalLocal, local, world;
flat varying float part;
void main(){
  vec3 n=normalize(normalLocal);
  vec3 ray=vec3(.7,1.79,-1.32)-local;
  float d2=dot(ray,ray);
  vec2 uv=local.xy+local.z*.071;
  vec3 speck=texture2D(noiseTex,uv*vec2(.85,.43)).rgb;
  float pattern=.56+.66*speck.g;
  if(part==1.){
    vec3 damage=texture2D(noiseTex,uv*vec2(2.5,.34)).rgb;
    float stripes=cos(44.*uv.x);
    float petal=sin(uv.y*34.)*sin(uv.x*22.);
    pattern*=(.93+.12*stripes-.18*smoothstep(.64,.74,petal));
    pattern*=.39+.65*smoothstep(.3,.54,damage.g+speck.r*.45-.18);
    pattern*=.44+.56*smoothstep(.0,.53,2.4-local.y-damage.r*.32);
  }
  float diffuse=max(dot(normalize(ray),n),0.);
  float light=(.071+1.36*diffuse)/(.25+d2*.52);
  float flicker=.96+.035*sin(time*5.+phase)
    -(1.-smoothstep(.05,.4,air))*(.14+.12*sin(time*7.+phase));
  vec3 dry=albedo*vec3(1.52,.836,.36)*light*pattern;
  dry+=vec3(.085,.141,.152)*max(n.z,0.)*albedo;
  if(part==2.)dry=albedo*vec3(3.,2.36,1.2);
  if(part>=4. && part<=8.){
    float rim=pow(1.-abs(n.z),3.);
    dry+=vec3(.98,.49,.14)*(pow(diffuse,4.)*.59+rim*max(0.,n.x)*.79);
    dry+=vec3(.12,.19,.19)*rim*.31;
  }
  float dark=1.-smoothstep(.001,.104,air);
  float h=level(local.xz);
  float noise=texture2D(noiseTex,uv*.27+vec2(.051*time,.027*time)).g;
  float flooded=max(dark,1.-smoothstep(h-.006,h+.008,local.y));
  vec3 wet=albedo*vec3(.115,.34,.36)*(.34+.52*noise+.2*n.y);
  wet*=.49+.55*smoothstep(0.,1.29,local.y);
  float depth=max(0.,h-local.y);
  wet+=vec3(.032,.21,.23)*exp(-depth*4.)*(.18+noise*noise);
  vec3 color=mix(dry*flicker,wet,flooded);
  if(part==10.){
    vec2 ripple=texture2D(noiseTex,local.xz*vec2(.48,.82)+vec2(.03,-.07)*time).rg;
    float reflection=exp(-abs(local.x-.7+(ripple.x-.5)*1.75)*3.2);
    color=vec3(.035,.14,.15)*(.6+ripple.g*.97)
      +vec3(1.56,.87,.29)*reflection*(.33+ripple.g)*(1.-dark);
  }
  color*=.58+.43*smoothstep(0.,.35,min(2.-abs(local.x),local.y));
  color+=vec3(.34,.57,.49)*exp(-abs(h-local.y)*106.)*(1.-dark)*.49;
  float mist=1.-exp(-density*max(0.,length(cameraPosition-world)-2.));
  float alpha=part==10. ? (gl_FrontFacing ? .64 : .24) : 1.;
  gl_FragColor=vec4(mix(color,water*.82,mist),alpha);
}`;

const glassFragment =
  waterHeight +
  `
uniform sampler2D noiseTex;
varying vec2 st;
void main(){
  vec2 uv=st*vec2(1.71,1.);
  vec3 grit=texture2D(noiseTex,uv*.85).rgb;
  float edge=max(abs(st.x-.5),abs(st.y-.5))*2.;
  float salt=smoothstep(.68,1.,edge)*smoothstep(.29,.67,grit.g);
  float shine=texture2D(noiseTex,uv*vec2(.37,1.4)+time*.012).r;
  float h=level(vec2(st.x*4.-2.,0.));
  float line=exp(-abs(st.y*2.34-h)*121.)*smoothstep(.01,.13,air);
  float reflection=smoothstep(.56,.82,shine+st.y*.065);
  float drops=smoothstep(.64,.76,texture2D(noiseTex,uv*vec2(3.72,1.64)).g);
  vec3 color=mix(vec3(.18,.41,.46),vec3(.81,1.,.89),line+reflection*.5);
  gl_FragColor=vec4(color,.028+.26*salt+.076*reflection+.72*line+.108*drops);
}`;

export function chamber(world, root, home, front, shine, variant) {
  const { x, y } = home.p;
  const light = shine(x + 1.9, y + 1.08, front + 0.49, 7, 0xff993b, 0.5);
  const uniforms = {
    ...world.uniforms,
    phase: { value: variant * 1.6 },
    air: { value: 1 },
    slump: { value: 0 },
  };
  const b = new Batch();
  shelter(b, variant);
  const shader = {
    uniforms,
    side: T.DoubleSide,
    vertexShader: interiorVertex,
    fragmentShader: interiorFragment,
  };
  const room = b.mesh(new T.ShaderMaterial(shader), root);
  room.position.set(x + 1.9, y - 0.27, front);
  if (variant % 2) room.scale.x = -1;
  const surface = new Batch();
  surface.add(
    new T.PlaneGeometry(4, 1.946, 32, 14),
    0,
    0,
    -0.973,
    1,
    1,
    1,
    ivory,
    waterline,
    -Math.PI / 2,
  );
  const pool = surface.mesh(
    new T.ShaderMaterial({ ...shader, transparent: true, depthWrite: false }),
    root,
  );
  pool.position.copy(room.position);
  pool.scale.copy(room.scale);
  const glass = new T.Mesh(
    new T.PlaneGeometry(4, 2.34),
    new T.ShaderMaterial({
      uniforms,
      transparent: true,
      depthWrite: false,
      vertexShader: `varying vec2 st;
      void main(){st=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}`,
      fragmentShader: glassFragment,
    }),
  );
  glass.position.set(x + 1.9, y + 0.9, front + 0.046);
  glass.scale.copy(room.scale);
  root.add(glass);
  let last = 0;
  return (ratio, t, distance) => {
    room.visible = distance < 76;
    glass.visible = distance < 24;
    pool.visible = glass.visible && ratio > 0;
    light.visible = ratio > 0;
    light.userData.alpha =
      (0.12 + clamp((distance - 4) / 11) * 0.58) *
      (home.air < RESERVE ? 0.47 + 0.18 * Math.sin(t * 7) : 1);
    uniforms.air.value = ratio;
    const target = ratio <= 0 ? 1 : 0;
    uniforms.slump.value += (target - uniforms.slump.value) * (1 - Math.exp(-3 * (t - last)));
    last = t;
  };
}

// A shared shell and a small wake. Only allocate meshes for released breaths.
export function escapingAir(world, root) {
  const pool = [];
  let geometry, material;
  function make() {
    if (!geometry) {
      const batch = new Batch();
      batch.add(new T.SphereGeometry(1, 36, 22), 0, 0, 0, 1, 1, 1, ivory);
      for (let i = 0; i < 14; i++) {
        const a = i * 2.4,
          r = 0.038 + (i % 4) * 0.022;
        batch.ball(Math.cos(a) * 0.83, -0.66 - i * 0.078, Math.sin(a) * 0.58, r, r, r, ivory);
      }
      material = new T.ShaderMaterial({
        uniforms: world.uniforms,
        transparent: true,
        depthWrite: false,
        vertexShader: `
          varying vec3 view, n;
          uniform float time;
          void main(){
            vec3 p=position;
            p*=1.+.033*sin(time*4.1+p.y*4.8+p.x*2.)+.016*cos(p.z*7.+time*2.);
            vec4 w=modelMatrix*vec4(p,1.);
            n=mat3(modelMatrix)*normal;
            view=cameraPosition-w.xyz;
            gl_Position=projectionMatrix*viewMatrix*w;
          }`,
        fragmentShader: `
          varying vec3 view, n;
          uniform sampler2D noiseTex;
          uniform float time, density;
          void main(){
            vec3 N=normalize(n), V=normalize(view);
            vec3 R=reflect(-V,N);
            float face=clamp(dot(N,V),0.,1.);
            float rim=pow(1.-face,2.4);
            float caustic=texture2D(noiseTex,R.xz*.25+time*.014).g;
            float sky=smoothstep(.28,.93,R.y+.3*(caustic-.5));
            float glint=pow(max(dot(R,normalize(vec3(-.45,.87,.27))),0.),62.);
            vec3 color=mix(vec3(.25,.86,.95),vec3(1.,.69,.27),smoothstep(-.5,.3,-N.y));
            color*=.58+rim*1.84+.31*caustic;
            color+=vec3(.55,.85,.89)*(sky*.64+glint);
            float alpha=.14+rim*1.3+.61*sky+.8*glint+.19*pow(1.-face,.66);
            gl_FragColor=vec4(color,min(1.,alpha)*exp(-density*max(length(view)-7.,0.)));
          }`,
      });
      geometry = batch.mesh(material).geometry;
    }
    const mesh = new T.Mesh(geometry, material);
    pool.push(mesh);
    root.add(mesh);
    return mesh;
  }
  return (state) => {
    let i = 0;
    for (const b of state.bubbles) {
      if (b.age < 0 || state.p.distanceToSquared(b.p) > 46 ** 2) continue;
      const mesh = pool[i] || make();
      i++;
      mesh.visible = true;
      mesh.position.copy(b.p);
      const r = 0.67 * clamp(b.age * 2.3) * clamp((LIFETIME - b.age) * 1.4);
      mesh.scale.set(r, r * (0.91 + 0.066 * Math.sin(b.age * 3.4)), r);
    }
    for (; i < pool.length; i++) pool[i].visible = false;
  };
}
