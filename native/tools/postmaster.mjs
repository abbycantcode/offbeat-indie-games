import * as T from '../../dive/node_modules/three/build/three.module.js';
import {coral} from './gardens.mjs';
import {patch, skin, sweep, tau} from './surfaces.mjs';

const V = T.Vector3, {cos, sin, PI, sqrt} = Math;
const iron = 0x523c31, navy = 0x213849, brass = 0xe2ae61, cream = 0xebd9ad;
const timber = 0x936342, dark = 0x09151b, copper = 0x367875;
const amber = [1.7,.84,.23], cold = [.18,1.17,1.38];

export function postmaster(b, rand) {
  const half = PI/2;
  const sheer = t => 16.9+2.32*t**7+1.45*(1-t)**11;
  const width = t => 10*sqrt(Math.max(0,1-t**4))*(1-.97*(1-t)**24);
  const height = (t,v) => -2.35+v*(sheer(t)+2.35);
  const beam = (t,v) => width(t)*(1-.61*(1-v)**4);
  const length = (t,v) => t*90-45-(1-v)**2*(5*t**6-2*(1-t)**6);
  function line(steps, fn, r, c=iron, k=2) {
    let a = fn(0);
    for(let i=1;i<=steps;i++) {
      const p = fn(i/steps);
      b.bar(a,p,r,c,k);
      a=p;
    }
  }
  function cable(a,z,sag,r=.049) {
    line(12,t=>new V(...a).lerp(new V(...z),t).add(new V(0,-sin(t*PI)*sag,0)),r);
  }
  function deck(t,side,dy=0) {
    return new V(side*width(t),sheer(t)+dy,90*t-45);
  }

  // Flared bow, rounded counter stern, and continuous strakes. The two
  // half-shells share the same sheer line as the deck and railing.
  for (const s of [-1,1]) {
    for(const [bottom,top,color] of [[0,.6,0x9a3525],[.6,.95,navy],[.95,1,cream]]) {
      skin(b,patch(100,12,(u,q)=>{
        const t = s>0 ? 1-u : u, v=bottom+q*(top-bottom);
        return [s*beam(t,v),height(t,v),length(t,v)];
      }),color,43);
    }
    for(const v of [.59,.63,.936,.987]) {
      line(64,t=>new V(s*beam(t,v),height(t,v),length(t,v)),.094,v===.936?brass:iron,5);
    }
    for(let j=0;j<37;j++) {
      const t=(j+1)/39, y=height(t,.829);
      const x=s*(beam(t,.829)+.075), z=length(t,.829);
      const yaw= Math.atan((width(t+.002)-width(t-.002))/.36);
      const glow = (j+Number(s>0))%7===2 || j===17;
      b.ring(x,y,z,.408,brass,5,0,half-s*yaw);
      b.tube(x,y,z,.386,.105,glow?amber:dark,glow?6:8,0,-s*yaw,half);
      if(j%4!==2) {
        line(4,q=>new V(x+s*.16,y-.3-q*(.46+rand()*.97),z+q*.22),.045,copper,7);
      }
    }
    for(let i=0;i<56;i++) {
      const t = i/56;
      if(i>14 && i<21 || i>41 && i<44) continue;
      b.bar(deck(t,s),deck(t,s,1.22),.05,cream,5);
      for(const dy of [.47,1.17]) b.bar(deck(t,s,dy),deck((i+1)/56,s,dy),.049,brass,5);
    }
    // Recessed breaches with torn frames and buckled steel plates.
    for(const [z,y,r] of [[-19,7.6,3.2],[6,9,1.83]]) {
      const x = s*(width((z+45)/90)+.08);
      b.ball(x,y,z,.43,r,r*1.57,dark,8);
      for(let j=0;j<15;j++) {
        const a = tau*j/15;
        const tip = new V(x+s*rand()*1.43,y+r*.77*cos(a),z+r*1.29*sin(a));
        const edge = u => new V(x-s*.39,y+r*1.19*cos(u),z+r*1.9*sin(u));
        b.tri(edge(a-.25),edge(a+.24),tip,rand()>.48 ? iron : navy,43);
        if(j%3===0) b.bar(edge(a+.27),tip,.098,iron,2);
      }
    }
    for(const z of [-35,-29,27,34]) {
      const x=s*width((z+45)/90)*.69;
      b.tube(x,17.7,z,.41,1.37,iron,2);
      b.tube(x,18.37,z,.53,.14,brass,5);
    }
  }
  skin(b,patch(4,100,(u,t)=>deck(t,1-2*u).toArray()),timber,1);

  // Promenade galleries, enclosed salons, brass window frames and shutters.
  for(let level=0;level<3;level++) {
    const w=7.42-level*1.18, y=18.38+level*2.86;
    const bays=19-4*level, z0=-1+level*2.59, len=bays*2.38;
    b.box(0,y,z0,w*2,2.86,len,cream,44);
    b.box(0,y+1.45,z0,w*2+1.88,.21,len+1.3,navy,43);
    b.box(0,y+1.29,z0,w*2+1.65,.12,len+1.1,brass,5);
    for(const s of [-1,1]) {
      for(let j=0;j<bays;j++) {
        const z=z0+(j-(bays-1)*.5)*2.38;
        const lit=rand()<.22;
        b.box(s*(w+.04),y+.16,z,.21,1.43,1.74,iron,2);
        b.box(s*(w+.16),y+.16,z,.084,1.23,1.58,lit ? amber : dark,lit ? 45 : 8);
        b.box(s*(w+.23),y+.16,z,.085,1.32,.072,brass,5);
        if(level===0) b.tube(s*(w+.84),y,z+1.13,.089,2.68,cream,44);
      }
      b.box(s*(w+.73),y-.51,z0,.08,.122,len,brass,5);
      for(let j=-3;j<=3;j++) {
        const lit = level===2 && j%3!==0;
        b.box(j*w*.255,y+.16,z0+s*(len*.5+.074),w*.213,1.31,.15,lit ? amber : dark,lit ? 45 : 8);
      }
    }
  }
  // Articulated davits carry clinker-built lifeboats over the water.
  for(const s of [-1,1]) {
    for(const z of [-16,-5,6,16]) {
      const x = 9.13*s, y=21.22;
      for(const end of [-1,1]) {
        const f = z+end*2.37;
        skin(b,sweep(10,6,t=>new V(s*(7.49+1.7*t*t),19.8+4.35*sin(t*1.69),f),()=>.112),cream,44);
        cable([x,24.12,f],[x,21.49,f],0,.036);
      }
      if((s<0 && z===-5)||(s>0 && z===6)) continue;
      skin(b,patch(18,16,(u,v)=>{
        const a = PI*u, r = sin(v*PI)**.55;
        return [x+r*cos(a),y+.27*(1-r)-r*sin(a),z+7.6*(v-.5)];
      }),0xd88544,1);
      b.ball(x,y-.09,z,.928,.11,3.62,navy,44);
      for(let i=-2;i<=2;i++) b.box(x,y,z+i*1.11,1.52,.088,.18,timber,1);
    }
  }
  // The aft funnel has split at the collar.
  for(const z of [-11,9]) {
    const tilt = z<0 ? -.32 : -.127;
    const stack = (v,r,h,c,k) => b.add(new T.CylinderGeometry(r,r,h,36,1,true),
      0,25.34+v*cos(tilt),z+v*sin(tilt),1,1,1,c,k,tilt);
    stack(5.88,2.78,12.2,0xe45626,43);
    stack(10.8,2.87,3,navy,43);
    for(const v of [.61,1.16,4.21,8.19,9.27,11.94,12.29])
      stack(v,2.94,v===8.19?.78:.24,v===8.19 ? cream : iron,44);
    b.tube(0,25.34+10.48*cos(tilt),z+10.48*sin(tilt),2.71,.12,dark,8,tilt);
    for(const s of [-1,1]) {
      for(const side of [-1,1]) cable([s*2.69,34,z+9*sin(tilt)],[s*5.73,23.98,z+side*6.3],.48);
      for(let j=0;j<14;j++) b.box(s*2.89,26+j*.6,z+(.66+j*.6)*Math.tan(tilt),.23,.09,1.13,iron,2);
      for(const end of [-1,1]) {
        const x = s*3.61, f=z+end*3.85;
        b.tube(x,26.83,f,.53,3.09,copper,2);
        b.ball(x,28.41,f,.84,.84,.84,cream,44);
        b.tube(x,28.41,f+.655,.58,.28,iron,2,half);
        b.tube(x,28.41,f+.813,.475,.051,dark,8,half);
      }
    }
  }
  for(const s of [-1,1]) {
    const z=s*30;
    b.tube(0,32,z,.29,30,timber,1);
    b.tube(0,41,z,1.21,1.2,brass,5);
    b.ball(0,47,z,.234,.33,.234,s>0?cold:amber,6);
    b.box(0,39,z,15,.24,.24,timber,1);
    for(const side of [-1,1]) {
      cable([7*side,39,z],[0,46,z],.71);
      cable([7*side,39,z],[4.03*side,18,s*37],1.61);
      cable([0,46,z],[5.9*side,26,s*13],1.46);
      for(let j=-2;j<=2;j++) cable([7*side,18,s*29+j*1.54],[0,41,z],1.13,.037);
      for(let j=0;j<21;j++) {
        const t=j/22, r=(1-t)*7*side;
        b.box(r,18+23*t-1.13*sin(t*PI),s*(29+t),.06,.067,6.18*(1-t),iron,2);
      }
    }
  }
  // The old pennant, weed streaming from snagged stays, and colonies
  // attached above and below the boot stripe.
  for(const s of [-1,1]) {
    skin(b,patch(17,6,(u,v)=>[u*6.4,44.3+2*v-u*(.44+.72*v),30*s+sin(u*8+v*2)*u*.9]),
      s===1 ? 0x9d4231 : copper,52);
    for(let i=0;i<17;i++) {
      const t=.058+rand()*.856;
      const x=s*width(t), z=t*90-45, y=sheer(t);
      const len=1.17+rand()*5;
      for(let j=0;j<3;j++) {
        const f=z+.26*j;
        const weed=patch(3,12,(u,v)=>[x+s*(.06+.22*v+.21*sin(v*6+j)), y-len*v*(1-.17*j),
          f+.56*v+.16*sin(j+v*7)+.21*u*(1-v)]);
        skin(b,weed,j===0?0x337469:0x506539,52);
      }
      const h = 6.34+rand()*4.34;
      for(let j=0;j<16;j++) {
        const r = .14+rand()*.382;
        b.rock(x-s*rand()*.24,h+rand()*1.33,z+rand()*1.71,r,.6*r,r,j%4?0xa86643:0x44847b,30);
      }
      if(i%4===0) coral(b,deck(t,s*.93),1.16,0xdb4841,rand);
    }
  }
  cable([0,46,30],[0,46,-30],5.93,.072);
  cable([0,42,30],[0,42,-30],4.62);
}
