import * as T from '../../dive/node_modules/three/build/three.module.js';
import {Batch} from '../../dive/src/mesh.js';
import {patch, skin, sweep, tau} from './surfaces.mjs';

const V = T.Vector3, {cos,sin,PI} = Math;

// Blades and fronds carry their own length and midrib coordinates. A
// single current in the vertex shader moves all leaves sharing a stem.
function leaf(b, origin, azimuth, height, reach, breadth, turn, color) {
  const blade = patch(4,13,(u,t)=>{
    const a = azimuth+turn*t, offset = 2*u-1;
    const curl = breadth*(1+.17*cos(t*24)) * sin(PI*t)**.72;
    const along = reach*t**1.42 + height*.044*sin(5*t) + curl*.25*offset**2;
    return [origin.x+cos(azimuth)*along+sin(a)*curl*offset,
      origin.y+height*(t+.085*sin(PI*t))+.16*curl*sin(t*16+u*3),
      origin.z+sin(azimuth)*along-cos(a)*curl*offset];
  });
  skin(b,blade,color,48);
}

export function kelp(b, x, y, z, h, seed) {
  const path = t => new V(x+.126*h*(sin(t*5+seed)-sin(seed)),y+t*h,z+.093*h*sin(t*6));
  skin(b,sweep(18,5,path,t=>h*(.009-.007*t)),0x537333,49);
  const greens = [0x227958,0x4bab71,0x99b444,0x5d9039];
  for(let j=0;j<15;j++) {
    const t = .14+.055*j, a = seed+j*2.4;
    leaf(b,path(t),a,h*(.27+.14*sin(j*2.57)),h*(.083+.17*(1-t)),h*.026,2.08,greens[j%4]);
  }
}

export function coral(b,root,r,color,rand) {
  // Branch by budding at intervals along the skeleton. Short terminal
  // twigs are closed by the pale growing tip.
  function branch(p,a,h,w,spread,order) {
    const path = t => new V(p.x+cos(a)*spread*t+.08*h*sin(t*6),
      p.y+h*t,p.z+sin(a)*spread*t+.073*h*sin(t*5));
    skin(b,sweep(5,5,path,t=>w*(1-.64*t)),color,50);
    if(order===0) {
      const q = path(1);
      b.rock(q.x,q.y,q.z,.52*w,.78*w,.51*w,0xffb990,50);
      return;
    }
    for(let i=0;i<3;i++) {
      branch(path(.35+i*.27),a+i*2.37+rand(),h*(.52+.31*rand()),w*.59,h*.45,order-1);
    }
  }
  for(let j=0;j<6;j++)
    branch(root,j*2.4,r*(.31+.46*rand()),r*.064,r*(.29+.42*rand()),2);
}

export function gardenModels(mat,rand) {
  const parts = [];
  for(let type=0;type<3;type++) {
    const b = new Batch();
    for(let i=0;i<28;i++) {
      const a = i*2.4, r = 1.46*rand();
      const base = new V(r*cos(a),-.22,r*sin(a));
      leaf(b,base,a, .54+rand()*.83, .19+rand()*.66, .076+rand()*.11,1.67,
        [0x328764,0x207460,0x659949][i%3]);
    }
    if(type===0) {
      coral(b,new V(0,-.1,0),1.78,0xfb573e,rand);
      coral(b,new V(.78,-.07,.56),1.04,0xcf397f,rand);
    } else if(type===1) {
      for(let j=0;j<3;j++) kelp(b,cos(j*2.4),-.25,sin(j*2.4),3+rand()*4,j*2);
    } else {
      for(let j=0;j<15;j++) {
        const a=j*2.4, r=.32*Math.sqrt(j), x=r*cos(a), z=r*sin(a);
        const h=1.63-r+.34*rand(), size=.11+rand()*.18;
        // Fluted tube sponges turn inward around a luminous inner lip.
        skin(b,patch(19,11,(u,t)=>{
          const v=u*tau, width=size*(.52+.48*sin(1.97*t)+.053*sin(13*v)-.48*t**12);
          return [x*(1+.25*t)+width*cos(v),h*t-.09+.04*sin(4*v)*t-.28*h*t**10,
            z*(1+.25*t)+width*sin(v)];
        },true),j%2 ? 0xe05863 : 0x923272,51);
      }
    }
    const o=b.mesh(mat);
    o.name=['staghorn','kelp','sponge'][type];
    parts.push(o);
  }
  return parts;
}
