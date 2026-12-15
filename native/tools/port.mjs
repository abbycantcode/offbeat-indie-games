import * as T from '../../dive/node_modules/three/build/three.module.js';
import {Batch} from '../../dive/src/mesh.js';
import {rng} from '../../dive/src/districts.js';
import {tau} from './surfaces.mjs';

const V = T.Vector3, {cos,sin,PI} = Math;
const brass = 0xeeb367, copper = 0x338878, cream = 0xcbb592, blue = 0x1f4254;
const wood = 0x624535;

function roofLight(b,x,y,z,r,color) {
  b.tube(x,y,z,r,.16,blue,8,PI/2);
  b.ring(x,y,z+.076,r,brass,5);
  for(let j=0;j<6;j++) {
    const a = j*PI/3;
    b.box(x+.46*r*cos(a), y+.46*r*sin(a),z+.1,r*.96,r*.076,.07,cream,44,0,0,a);
  }
  b.tube(x,y,z+.13,r*.32,.09,color,45,PI/2);
}

export function fitHouse(root,mat,x,z,h,w,len,home,tower,index) {
  const b = new Batch(), front = z+len/2;
  const rand = rng(Math.round(x*5321+z*1243));
  const enamel = [copper,0x336459,0x475276,0x994928][index];
  const gable = [0x58b7cb,0x9ed75c,0xb97ef7,0xf8864c][index];
  const levels=tower?4:3, cols=tower?4:3;
  for(let i=0;i<levels;i++) {
    const y = h - (i+.5)*(h+.54)/levels;
    for(let j=0;j<cols;j++) {
      const cx = x+((j+.5)/cols-.5)*w;
      if(!tower && i===levels-1 && j===1) continue;
      if(home && j>0 && Math.abs(y-home.p.y-.9)<1.3+h*.13) continue;
      const height = Math.min(h/levels*.63,3.18);
      const broken = rand()<.27;
      if(!broken) {
        b.box(cx,y,front+.043,1.29,height,.068,rand()<.26?gable:blue,46);
        for(const side of [-1,1])
          b.box(cx+side*.217,y,front+.093,.043,height,.074,cream,44);
        b.box(cx,y+.09,front+.11,1.34,.06,.08,cream,44);
      }
      if(!tower && rand()<.66) {
        const s=rand()>.5?1:-1;
        b.box(cx+s*1.026,y,front+.115,.54,height,.171,enamel,44,.0,0,broken?.19:0);
        for(const side of [-1,1])
          b.box(cx+s*1.026,y+side*height*.34,front+.206,.53,.079,.084,wood,2);
      }
    }
  }
  if(!tower) {
    const top = h+.25+w*.5*Math.tan(.5);
    roofLight(b,x,h+1.36,front+.32,.736,gable);
    b.box(x,top,z,.24,.24,len+1.6,enamel,44);
    for(const s of [-1,1]) {
      b.bar(new V(x,top,front+.71),new V(x+s*w*.54,h+.06,front+.71),.087,brass,5);
      for(let i=0;i<9;i++) {
        const f = z+(i/8-.5)*len;
        b.box(x+s*w*.25,top-.25*w*Math.tan(.5)+.15,f,w*.589,.063,.062,enamel,44,0,0,-s*.5);
      }
      b.box(x+s*w*.49,h*.5,front+.21,.27,h,.27,enamel,44);
      for(let j=0;j<3;j++) b.box(x+s*w*.49,h*(1-j/3),front+.21,.46,.24,.38,cream,44);
    }
    b.tube(x,top+.64,front+.51,.08,1.5,brass,5);
    b.add(new T.OctahedronGeometry(.22),x,top+1.49,front+.51,1,2,1,brass,5);
  } else {
    const cx=x+2;
    b.add(new T.ConeGeometry(2.18,1.62,12),cx,h+3.23,z,1,1,1,enamel,44);
    for(const dy of [.54,2.31]) b.tube(cx,h+dy,z,1.68,.14,brass,5);
    for(let j=0;j<6;j++) {
      const a=tau*j/6;
      b.tube(cx+1.61*sin(a),h+1.42,z+1.61*cos(a),.115,1.65,gable,45);
    }
    b.box(x,h+.36,z,w+.88,.12,len+.93,brass,5);
  }
  if(home) {
    const p=home.p;
    for(const s of [-1,1]) {
      const cx = p.x+1.9+s*2.22;
      b.box(cx,p.y+.92,front+.26,.237,2.91,.434,copper,44);
      for(const dy of [-.39,2.23]) b.box(cx,p.y+dy,front+.31,.392,.221,.52,brass,5);
      b.bar(new V(cx,p.y+2.17,front+.55),new V(p.x+1.9,p.y+2.89,front+.55),.093,brass,5);
    }
    b.box(p.x+1.9,p.y+2.39,front+.49,5.1,.19,1.29,enamel,44,-.12);
    b.box(p.x+1.9,p.y-.42,front+.39,4.94,.18,1.08,wood,1);
  }
  const obj=b.mesh(mat,root);
  obj.name='joinery';
}
