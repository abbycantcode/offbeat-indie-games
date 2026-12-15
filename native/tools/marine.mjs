import * as T from '../../dive/node_modules/three/build/three.module.js';
import {Batch} from '../../dive/src/mesh.js';
import {loft, patch, skin, sweep, tau} from './surfaces.mjs';

const V = T.Vector3, {sin, cos, PI} = Math;
const ink = 0x0a1118, gold = 0xeeb458;
const sphere = new T.SphereGeometry(1, 22, 14);

function eye(b, x, y, z, r, side, kind, slit = false) {
  b.ball(side*x, y, z, r*.73, r, r*1.08, ink, kind);
  b.ball(side*(x+r*.21), y, z+r*.12, r*.68, r*.85, r*.92, gold, kind);
  b.ball(side*(x+r*.47), y, z+r*.17, r*.51, r*(slit ? .21 : .65), r*.71, ink, kind);
  b.ball(side*(x+r*.91), y+r*.25, z+r*.36, r*.13, r*.14, r*.13, [1.44,1.63,1.74], kind);
}

function hawksbill(b) {
  // Domed carapace, scalloped trailing rim and a flatter ivory plastron.
  skin(b, patch(96, 26, (u,v) => {
    const a = u*tau, r = cos(v*PI/2);
    const scallop = (.008 + .018*(1-cos(a))) * Math.pow(r, 12) * sin(24*a);
    return [sin(a)*r*(.762 + .092*cos(a) + scallop),
      .439*sin(v*PI/2) - .055*r*r + scallop*.47, r*cos(a)*(1.085 + scallop)];
  }, true), 0xae6325, 25);
  b.add(sphere,0,-.093,0,.745,.215,1.06,0xf3c681,24);
  skin(b, loft([[.62,-.051,.21,.16],[.91,-.016,.164,.135],[1.106,.063,.162,.156],
    [1.26,.116,.218,.204],[1.4,.102,.183,.153],[1.53,.074,.09,.074],
    [1.59,.023,.035,.04],[1.596,-.014,.002,.003]]), 0xb18e57, 24);
  for (const side of [-1,1]) {
    // Fold each flipper into a hydrofoil rather than a flat paddle.
    for (const front of [true,false]) {
      const wing = patch(20, 24, (u,t) => {
        const a = tau*u, width = Math.pow(sin(t*PI),.57);
        const chord = (.31 + .69*width) * (1 - t**9);
        const x = front ? .415 + 1.25*t - .21*t**4 : .286 + .49*t;
        const z = front ? .54 + .175*sin(t*PI) - 1.22*t**1.65 : -.58 - .595*t;
        const span = chord*cos(a);
        return [side*(x + span*.134), -.109 - .135*t + .09*sin(t*PI)
          + .094*chord*sin(a), z + span*(front ? .347 : .254)];
      }, true);
      skin(b,wing,0xc89d5d,front ? 26 : 24);
    }
    eye(b,.187,.151,1.354,.054,side,24);
    b.ball(side*.063,.145,1.5,.016,.013,.022,ink,24);
    skin(b,sweep(11,5,t=>new V(side*(.158-.12*t),.023+.035*sin(t*PI),1.4+.179*t),
      t=>.006+.003*sin(PI*t)),ink,24);
  }
}

function octopus(b) {
  b.add(sphere,0,.578,-.312,.45,.637,.527,0xb54629,35,-.42);
  b.add(sphere,0,.433,.113,.411,.361,.48,0xd65a29,35);
  for (const side of [-1,1]) {
    b.add(sphere,.303*side,.612,.284,.157,.199,.189,0xd56836,35);
    eye(b,.394,.63,.371,.103,side,35,true);
  }
  for (let j=0;j<8;j++) {
    const a = tau*j/8, length = 1.06+.25*cos(j*2.46), turn = j%2 ? 1 : -1;
    const path = t => {
      const theta = a + turn*.234*sin(t*4.8);
      const r = .158+length*(t+.26*sin(t*3.55))+.16*sin(t**4*5);
      return new V(r*cos(theta),.136+.25*(1-t)**3+.056*sin(11*t+j)
        +.28*t**4*(1-cos(t*t*6)),r*sin(theta));
    };
    const width = t => .157*(1-t)**1.22+.006;
    skin(b,sweep(42,10,path,width),0xd55732,35);
    for(let i=0;i<14;i++) {
      const t = .19+.047*i, r = width(t), p = path(t);
      const yaw = a + turn*PI/2;
      b.ball(p.x+.83*r*cos(yaw),p.y-r*.37,p.z+.83*r*sin(yaw),
        .42*r,.35*r,.42*r,0xf8c698,35);
    }
  }
}

function ribbon(b) {
  skin(b,loft([[-5,0,0,0],[-4.5,0,.048,.105],[-3.4,0,.112,.16],[-2,0,.13,.21],
    [-.36,0,.155,.23],[.25,0,.192,.24],[.52,.023,.171,.177],[.79,.032,.088,.063],
    [.86,.046,0,0]],20,12),0x106db2,33);
  for(const side of [-1,1]) {
    eye(b,.155,.089,.524,.044,side,33);
    skin(b,sweep(14,10,t=>new V(side*(.065+t*.074),.062+t*.173,.75+t*.172),
      t=>.018+.043*t**3),gold,33);
    skin(b,patch(7,96,(u,v)=>{
      const height = sin(PI*v)**.5 * (side>0 ? .385 : .252);
      return [.034*u*sin(41*v),side*(height*u+.063*(1-v)),.36-5.36*v-.073*u];
    }),side>0 ? 0xffb024 : 0x174e93,33);
  }
}

function manta(b) {
  // One foil from tip to tip. Thicker central sections form the body,
  // ending in two rolled cephalic lobes channelling water to the mouth.
  skin(b, patch(28,72,(u,t) => {
    const x=3-6*t, v=Math.abs(x)/3;
    const width=1.26*(1-v**1.46)**.67;
    const z=.032-.85*v**1.67+width*cos(tau*u);
    const thickness=(.33-.24*v**.36)*(1-v**2);
    return [x,.047-v*.106+thickness*sin(tau*u),z];
  },true),0x25475c,15);
  b.add(sphere,0,0,1.188,.477,.105,.11,ink,15);
  for(const s of [-1,1]) {
    eye(b,.677,.105,1.009,.087,s,15);
    skin(b,patch(14,22,(u,v)=>{
      const a=u*PI*1.33+v*1.06;
      return [s*(.518+.192*cos(a)*(1-v*.47)),.047-.51*v*v+.172*sin(a),.76+v*.89];
    }),0x54878b,15);
  }
  skin(b,sweep(28,7,t=>new V(0,.026+.244*t*t,-.9-3.04*t),t=>.136*(1-t)**7+.019),0x23445c,15);
  skin(b,loft([[-1.76,.09,0,.008],[-1.5,.225,.06,.236],[-1.23,.14,.09,.134],
    [-.85,.11,0,.01]],12),0x275166,15);
}

function squid(b) {
  skin(b,loft([[-.38,0,.165,.129],[-.168,0,.309,.296],[.18,.01,.38,.344],
    [.59,0,.33,.332],[1.094,.025,.205,.224],[1.46,.053,0,0]]),0xb6406e,27);
  b.add(sphere,0,.02,-.39,.345,.258,.343,0x8b384d,27);
  for(const s of [-1,1]) {
    eye(b,.277,.056,-.47,.123,s,27);
    skin(b,patch(8,36,(u,v)=>{
      const z=v*1.54-.07;
      return [s*(.145+(.29+u*.31)*sin(v*PI)**.84),.034+.052*u*sin(v*11),z];
    }),0xcb6286,27);
    for(let j=0;j<13;j++) {
      const t=(j+.5)/13;
      b.ball(s*(.186+.184*sin(t*PI)),.078,1.38*t-.084,.022,.027,.029,[.32,1.42,1.54],27);
    }
  }
  for(let j=0;j<10;j++) {
    const a = tau*j/10, length=j%5===0 ? 2.48 : 1.04+sin(j)*.18;
    const path = t=>{
      const r=.158+.17*t+.073*sin(t*8+a);
      return new V(cos(a)*r,sin(a)*r,-.49-t*length);
    };
    skin(b,sweep(29,7,path,t=>.064*(1-t)**1.52+.008),0xdc7582,28);
    if(length>2) {
      const p=path(1);
      b.ball(p.x,p.y,p.z,.038,.034,.154,[.51,1.11,1.41],28);
    }
  }
}

function medusa(b) {
  // Scalloped mantle with radial canals. The continuous oral arms curl in
  // opposite directions, surrounded by much thinner fishing tentacles.
  skin(b,patch(96,32,(u,v)=>{
    const a = u*tau, theta = .002+v*1.899;
    const r = sin(theta)*(.792+.031*cos(16*a)*v);
    return [r*cos(a),.68*cos(theta)+.05*v**6*sin(16*a),r*sin(a)];
  },true),0x69cefd,13);
  for(let j=0;j<4;j++) {
    const a = j*PI/2;
    skin(b,patch(7,40,(u,v)=>{
      const curl = a + 4.6*v + .42*sin(11*v+a);
      const radius = .167+u*(.35-.235*v)+.071*sin(40*v+u*3);
      return [radius*cos(curl),-.047-1.97*v+.064*u*sin(51*v),radius*sin(curl)];
    }),0xf699db,41);
  }
  for(let j=0;j<32;j++) {
    const a = j*tau/32, h = 1.04+1.02*sin(j*1.63)**2+(j%4 ? 0 : .97);
    const path = t => {
      const r = .747-.17*t+.14*t*sin(8*t+a*4);
      const turn = a+.49*t+.116*t*sin(12*t+a*6);
      return new V(r*cos(turn),-.165-t*h,r*sin(turn));
    };
    skin(b,sweep(24,5,path,t=>.015*(1-t)+.003), j%4 ? 0x749bea : 0xfbcafd,42);
  }
}

export function nativeAnimals(material, models) {
  function model(sculpt) {
    const batch = new Batch();
    sculpt(batch);
    return batch.mesh(material);
  }
  // Use the same ordering as the wildlife journal and the simulation.
  return [
    models[0], models[1], model(hawksbill), model(squid), model(ribbon),
    model(octopus), models[6], models[7], model(manta), model(medusa),
  ];
}
