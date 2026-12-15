import * as T from 'three';
import { tau } from './mesh.js';

const V = T.Vector3, half = Math.PI / 2;
const brass = 0xd09a52, cream = 0xead8a2, tar = 0x162834, copper = 0x407a73;
const orange = 0xe5631a, steel = 0x4e6570;
const white = [1.79, 1.52, .88], amber = [1.54, .69, .17], green = [.21, 1.63, 1.31];
const paint = 53, glass = 54;

function hose(b, points, radius, color, kind = 2) {
  const rail = new T.CatmullRomCurve3(points.map(p => new V(...p)));
  b.add(new T.TubeGeometry(rail, 20, radius, 7, false), 0, 0, 0, 1, 1, 1, color, kind);
}

function port(b, x, y, z, r, color) {
  const sign = Math.sign(z) || 1;
  b.tube(x, y, z, r * 1.21, r * .39, tar, paint, half);
  b.ring(x, y, z + sign * r * .21, r * 1.16, brass, 5);
  b.ring(x, y, z + sign * r * .26, r, cream, paint);
  b.add(new T.SphereGeometry(1, 24, 16), x, y, z + sign * r * .19, r, r, .39*r, color, glass);
  for (let j = 0; j < 10; j++) {
    const a = tau * j / 10;
    b.rock(x + 1.14*r*Math.cos(a), y + 1.14*r*Math.sin(a), z + sign * r *.3, .046,.046,.051, tar, 2);
  }
}

function launch(b, height) {
  // Longitudinal sections, with an upswept stern behind the ballast tanks.
  const sections = [[0,-4.9],[.93,-4.77],[1.68,-4.23],[2.05,-3.63],[2.34,-2.68],
    [2.45,-1.56],[2.45,.44],[2.27,1.76],[1.92,2.91],[1.39,3.84],[.76,4.71],[.41,5.42],[0,5.46]];
  const hull = new T.LatheGeometry(sections.map(p => new T.Vector2(...p)), 48);
  b.add(hull, 0, 3.2, 0, 1, 1, 1, orange, paint, 0, 0, -half);
  for (const [r,x] of sections.slice(2,-1)) {
    const stripe = Math.abs(x + 2.68) < .01 || x === 1.76;
    const seam = new T.CylinderGeometry(r+.041,r+.041,stripe ? .32 : .067,48,1,true);
    b.add(seam,x,3.2,0,1,1,1,stripe ? cream : steel,paint,0,0,half);
  }
  // Multi-panel pressure canopy and the guard rails around its nose.
  b.add(new T.SphereGeometry(1,40,28),-3.45,3.35,0,2.12,1.94,2.03,[1.15,.61,.18],glass);
  for (const a of [-.96,-.34,.34,.96]) {
    const strut = [];
    for (let j=0;j<=8;j++) {
      const q = Math.PI*j/8;
      strut.push([-3.45-2.16*Math.cos(a)*Math.sin(q),3.35+1.98*Math.cos(q),2.07*Math.sin(a)*Math.sin(q)]);
    }
    hose(b,strut,.076,tar,paint);
  }
  for (const offset of [-.58,.48]) {
    const r = Math.sqrt(1-offset*offset);
    b.add(new T.TorusGeometry(1,.037,7,40),-3.45,3.35+1.94*offset,0,2.14*r,2.06*r,1.7,brass,5,half);
  }
  for (const s of [-1,1]) {
    for (const [x,r,z] of [[-1.32,.816,2.35],[.87,.57,2.32],[2.42,.35,2.]]) {
      port(b,x,3.36,s*z,r,[.1,.55,.66]);
    }
    b.add(new T.CapsuleGeometry(.47,5.57,6,18),-.34,1.46,s*1.84,1,1,1,cream,paint,0,0,half);
    for (const x of [-2.38,-.27,1.83]) {
      b.tube(x,1.46,s*1.84,.523,.17,steel,paint,0,0,half);
      b.bar(new V(x,1.51,s*1.89),new V(x,2.43,s*2.12),.097,tar,2);
    }
    hose(b,[[-4.03,1.04,s*1.21],[-3.67,.49,s*1.21],[2.71,.49,s*1.21],
      [3.28,.91,s*1.21]],.125,steel,paint);
    for (const x of [-2.28,1.84])
      b.bar(new V(x,.51,s*1.21),new V(x,1.42,s*1.84),.12,steel,2);
    b.tube(-4.07,2.05,s*1.41,.36,.62,tar,paint,0,0,half);
    b.ball(-4.39,2.05,s*1.41,.184,.311,.311,white,6);
    b.box(4.48,3.22,s*1.35,1.54,.13,2.64,orange,paint,0,s*.25);
    b.box(4.94,3.2+s*1.21,0,1.36,1.97,.175,orange,paint,0,0,-s*.36);
    b.box(5.18,3.2+s*1.8,0,1.38,.215,.193,cream,paint,0,0,-s*.36);
  }
  // Walkway supports, safety rail and striped cable protectors.
  for (const s of [-1,1]) {
    hose(b,[[-2.94,4.87,s*1.37],[-2.63,5.71,s*1.31],[-1.25,5.93,s*1.25],
      [1.13,5.87,s*1.25],[2.42,5.38,s*1.19],[2.79,4.58,s*1.13]],.053,steel,paint);
    for(const x of [-2.33,-1.55,.37,1.24,2.06])
      b.tube(x,x>1.5?5.05:5.47,1.26*s,.043,.93,tar,paint);
    for(const x of [-2.52,-1.29,.03,1.35]) {
      b.tube(x,1.46,1.84*s,.486,.16,tar,paint,0,0,half);
      b.tube(x+.065,1.46,1.84*s,.497,.05,copper,paint,0,0,half);
    }
    hose(b,[[-2.96,2.29,s*1.99],[-2.46,2.04,s*2.24],[-1.07,2.04,s*2.27],
      [.72,2.16,s*2.28],[2.11,2.31,s*1.99],[3.15,2.64,s*1.72]],.058,copper,paint);
    for (const x of [4.47,4.76,5.05])
      b.box(x,4.55,.096*s,.135,.653,.019,tar,paint,0,0,-.35);
  }
  b.tube(5.63,3.2,0,.31,1.35,brass,5,0,0,half);
  b.ring(5.9,3.2,0,1.5,steel,paint,0,half);
  for(let j=0;j<5;j++) {
    const a=j*tau/5;
    b.ball(5.93,3.2+.79*Math.cos(a),.79*Math.sin(a),.123,.625,.234,brass,5,a,.42);
  }
  b.tube(-.13,5.61,0,1.24,1.03,tar,paint);
  b.tube(-.13,6.17,0,1.34,.184,cream,paint);
  b.tube(-.13,6.31,0,.91,.18,orange,paint);
  b.tube(.44,6.98,0,.088,1.29,steel,5);
  b.ball(.44,7.61,0,.183,.214,.183,[1.8,.26,.062],6);
  hose(b,[[-.71,6.15,0],[-.71,7.26,0],[-.88,7.54,0],[-1.43,7.54,0]],.153,brass,5);
  b.tube(-1.41,7.54,0,.244,.28,tar,paint,0,0,half);
  port(b,-.13,5.69,1.19,.272,white);
  // The diver boards through the bottom lock between the skids.
  b.tube(0,.73,0,1.17,.37,tar,paint);
  b.tube(0,.48,0,.904,.119,green,6);
  b.ring(0,.43,0,1.04,brass,5,half);
  hose(b,[[2.87,2.23,1.19],[4.61,.29,1],[5.58,-height*.5,1.82],[2.72,-height-1,3.2]],.093,tar);
}

function nursery(b,height) {
  // Three separate feeder columns wind around the common header.
  for (let j=-1;j<=1;j++) {
    const x=j*3.09, h=j===0 ? 7.44 : 5.69;
    b.add(new T.CapsuleGeometry(1.18,h-2.36,8,20),x,.78+h/2,0,1,1,1,[.093,.82,.52],glass);
    for(let i=0;i<5;i++) {
      const a=i*tau/5;
      const rail=[];
      for(let q=0;q<=10;q++) {
        const t=q/10, angle=a+2.33*t;
        rail.push([x+1.21*Math.sin(angle),1.54+(h-1.48)*t,1.21*Math.cos(angle)]);
      }
      hose(b,rail,.066,copper,paint);
    }
    for(const y of [1.31,h]) {
      b.tube(x,y,0,1.36,.58,copper,paint);
      b.tube(x,y+.33,0,1.4,.117,brass,5);
      b.tube(x,y-.31,0,1.4,.117,brass,5);
    }
    b.tube(x,1,0,.79,.63,tar,paint);
    port(b,x,1.36,1.39,.232,green);
    hose(b,[[x,h+.31,0],[x,h+1.42,0],[x*.64,8.82,-1],[0,9.64,-2.16]],.22,brass,5);
  }
  b.tube(0,.62,0,.49,8.64,copper,paint,0,0,half);
  for(const s of [-1,1]) {
    hose(b,[[s*3.74,.61,0],[s*5,.61,0],[s*5.47,-.23,0],[s*5.47,-height-1,0]],.41,copper,paint);
    for(let j=0;j<7;j++) b.tube(s*5.47,-j*1.55,0,.508,.178,brass,5);
  }
  port(b,0,.48,.48,.581,green);
}

function organ(b) {
  // Pipe heights follow two flanking choirs, with the console beneath them.
  for(let j=-9;j<=9;j++) {
    const x=.565*j, h=3.4+Math.abs(j)*.59+.45*Math.cos(j*2.4);
    b.add(new T.CylinderGeometry(.234,.234,h,16,1,true),x,.68+h/2,-.34,1,1,1,brass,5);
    b.tube(x,h+.69,-.34,.266,.126,cream,paint);
    b.box(x,h-.12,-.094,.236,.62,.065,tar,8);
    b.box(x,h-.38,-.047,.242,.137,.047,[.85,.44,1.65],6);
    b.tube(x,1.48,-.34,.274,.28,copper,paint);
  }
  b.box(0,1.01,0,11.18,.72,1.65,0x633522,1);
  b.box(0,1.44,0,11.39,.15,1.74,brass,5);
  b.tube(0,3.54,.44,2.13,.41,tar,paint,half);
  b.ring(0,3.54,.69,2.15,brass,5);
  for(let i=0;i<12;i++) {
    const a=i*tau/12;
    b.ball(1.25*Math.sin(a),3.54+1.25*Math.cos(a),.75,.204,.782,.157,
      i%2 ? [.42,.59,1.64] : [1.53,.37,.76],glass,0,0,-a);
  }
  port(b,0,3.54,.75,.56,white);
  for(let i=-10;i<=10;i++)
    b.box(i*.239,.712,1.17,.221,.161,.74,i%7===0?white:cream,i%7===0?6:paint,.29);
  for(const s of [-1,1]) {
    b.bar(new V(s*5.47,.71,0),new V(s*5.47,17.,0),.071,tar);
    b.tube(s*5.47,1.,0,.32,1.64,brass,5);
  }
}

function lift(b, height) {
  for(const s of [-1,1]) {
    b.box(s*4.36,1.,0,.57,2*height+4,.91,steel,paint);
    b.box(s*4.36,1.,.49,.12,2*height+4,.068,brass,5);
    b.tube(s*2.62,7.3,0,1.02,.57,orange,paint,half);
    b.ring(s*2.62,7.3,.31,.88,tar,2);
    b.tube(s*2.62,7.3,.44,.28,.46,brass,5,half);
    b.tube(s*3.62,11.,0,.087,8.53,tar,2);
    for(let j=0;j<4;j++)
      b.box(s*3.52,1.52+j*1.28,0,.36,.313,4.7,steel,paint);
    b.box(s*3.38,3.59,2.15,.29,5.96,.38,orange,paint);
    b.tube(s*3.43,7.,1.87,.246,.71,[1.7,.17,.055],6);
  }
  for(const y of [.76,6.27]) {
    b.box(0,y,0,7.34,.57,4.66,tar,paint);
    for(let j=-7;j<=7;j++)
      b.box(j*.458,y,2.35,.249,.592,.066,orange,paint,0,0,-.49);
  }
  b.box(0,3.49,-2.31,6.79,5.4,.22,steel,paint);
  for(let j=-8;j<=8;j++) b.box(j*.382,3.47,2.06,.061,5.61,.067,cream,paint);
  for(let j=0;j<6;j++) {
    b.box(0,1.4+.86*j,2.12,6.79,.064,.08,steel,paint);
    b.tube(0,1.36+.87*j,-2.11,.086,4.13,j%2?steel:amber,j%2?2:6,0,0,half);
  }
  b.box(0,3.64,2.23,3.07,2.16,.23,orange,paint);
  for(const s of [-1,1]) b.box(.48*s,3.52,2.37,.284,1.51,.087,tar,paint,0,0,s*.79);
}

export function buildStation(b, district, index, block, shine) {
  const [x,y,z] = district.station;
  const start = b.k.length;
  [launch,nursery,organ,lift][index](b,y);
  const [w,d,h] = [[10.1,4.86,6.4],[8.43,2.54,8.13],[10.8,1.92,7.18],[7.24,4.64,6.71]][index];
  block(x,z,w,d,y+h,y+.61);
  if(index===1 || index===3) {
    const extent = index===1?5.47:4.36;
    for(const s of [-1,1]) block(x+s*extent,z,.78,.89,y+(index===1?.64:11.));
  }
  const light = [0xffac43,0x39ffad,0xbd76ff,0xff5332][index];
  shine(x,y+.34,z,7,light,.63);
  if(index===0) shine(x-4.49,y+2.05,z+1.41,4,0xffdd85,.84);
  // The static batch lives in world space in both renderers.
  for (let i = start * 3; i < b.p.length; i += 3) {
    b.p[i] += x;
    b.p[i+1] += y;
    b.p[i+2] += z;
  }
}
