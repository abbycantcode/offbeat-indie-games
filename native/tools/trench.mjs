import {coral, kelp} from './gardens.mjs';
import {postmaster} from './postmaster.mjs';
import {patch, sweep, skin} from './surfaces.mjs';

// Outer shelf kit. Y is height above a structure's local foundation.
export function outer(B,T,mat,rand,vents){
  const V=T.Vector3, pi=Math.PI, tau=pi*2, half=pi/2;
  const rock=0x727765, basalt=0x36484b, verdigris=0x478477, brass=0xde9453, iron=0x6f4938;
  const teal=[.15,1.43,1.62], lamp=[1.95,1.04,.28], pearl=0xd7c69c;
  const parts=[];
  let b=new B();
  function store(name){
    const obj=b.mesh(mat);
    obj.name=name;
    parts.push(obj);
    b=new B();
  }
  function chain(fn,n,r,c,k=2){
    let p=fn(0);
    for(let j=1;j<=n;j++){
      const q=fn(j/n);
      b.bar(p,q,r,c,k);
      p=q;
    }
  }
  function dome(y,r,h,c,k=5){
    const g=new T.SphereGeometry(1,40,16,0,tau,0,half);
    b.add(g,0,y,0,r,h,r,c,k);
    for(let i=0;i<16;i++){
      const a=tau*i/16;
      chain(t=>new V(Math.cos(t*half)*r*Math.sin(a),y+h*Math.sin(t*half),Math.cos(t*half)*r*Math.cos(a)),12,.13,brass,5);
    }
  }
  function disc(x,y,z,r,col){
    for(let i=0;i<3;i++)b.ring(x,y,z+i*.1,r-i*.47,i===1?col:brass,i===1?6:5);
    const n=12;
    for(let j=0;j<n;j++){
      const a=tau*j/n;
      b.bar(new V(x,y,z),new V(x+r*Math.cos(a),y+r*Math.sin(a),z),.145,brass,5);
      b.ring(x+r*.69*Math.cos(a),y+r*.69*Math.sin(a),z,r*.18,col,6);
    }
    b.ring(x,y,z,r*.34,pearl,5);
    b.ball(x,y,z,r*.17,r*.17,r*.16,col,6);
  }
  // A suspended aqueduct. Repeat every 48 metres along x.
  for(const x of [-24,24]){
    b.box(x,-29,0,4,128,6,rock,4);
    for(const z of [-3,3]){
      b.box(x,12,z,1.9,48,1.3,rock,3);
      b.box(x,27,z,1,8,1.51,teal,6);
    }
    for(let i=0;i<6;i++)b.box(x,14+i*4,0,5,.5,7,basalt,3);
    b.add(new T.ConeGeometry(2.8,12,4),x,42,0,1,1,1,verdigris,2,0,.78);
    b.tube(x,49,0,.09,5,brass,5);
  }
  for(const z of [-2.5,2.5]){
    for(let i=0;i<36;i++){
      const a=(i+.5)*pi/36;
      const h=23-22*Math.sin(a);
      b.box(22*Math.cos(a),9.5+22*Math.sin(a),z,2.5,2.42,1.2,i%3===0?basalt:rock,3,0,0,a);
      if(i%2===0) b.box(22*Math.cos(a),33-h/2,z,.62,h,.66,rock,4);
      if(rand()<.52)chain(t=>new V(22*Math.cos(a)+.6*Math.sin(t*5+a),9+22*Math.sin(a)-t*(6+4*Math.cos(a*5)),z+t*1.2),9,.06,verdigris,7);
    }
    chain(t=>new V(21*Math.cos(t*pi),9.5+21*Math.sin(t*pi),z),32,.19,brass,5);
    for(let j=-11;j<=11;j++)b.box(j*2,35.5,z,.21,1.8,.21,iron,2);
    b.box(0,36.4,z,48,.18,.18,brass,5);
  }
  b.box(0,34,0,48,1.8,6.6,rock,4);
  b.tube(0,35.4,0,.53,48,iron,2,0,0,half);
  store('arcade');
  // The Sun Clock, a cathedral-sized open planetarium.
  for(let j=0;j<16;j++){
    const a=j*tau/16,x=Math.sin(a)*22,z=Math.cos(a)*22;
    b.add(new T.CylinderGeometry(1.42,1.64,54,24),x,26,z,1,1,1,0xc1c2b0,44);
    for(let i=0;i<5;i++)b.tube(x,48+i,z,1.65+i*.12,.6,brass,5);
    b.tube(x,18,z,2.2,6,verdigris,44);
    for(const h of [14.98,15.66,20.43,21.14]) b.tube(x,h,z,2.34,.21,brass,5);
    for(let row=0;row<2;row++){
      const h=12+row*29;
      skin(b,sweep(18,6,t=>{
        const arc=a+.3927*t;
        return new V(22*Math.sin(arc),h+6*Math.sin(t*pi),22*Math.cos(arc));
      },()=>.29),verdigris,44);
    }
    b.tube(x,36,z,1.54,2.29,verdigris,44);
    for(const h of [34.91,37.09]) b.tube(x,h,z,1.63,.19,teal,6);
    for(let k=0;k<8;k++) {
      const tilt=k*tau/8;
      b.box(x+Math.sin(tilt)*1.54,36,z+Math.cos(tilt)*1.54,.084,2.2,.11,brass,5,0,tilt);
    }
    b.tube(x,56,z,.27,10,brass,5);
    b.ball(x,61,z,.44,.6,.44,lamp,6);
    b.box(22*Math.sin(a+.196),53,22*Math.cos(a+.196),9,2,4,rock,3,0,a+.196);
  }
  dome(54,22,17,verdigris,2);
  b.tube(0,74,0,2.2,8,brass,5);
  b.add(new T.ConeGeometry(3,17,12),0,86,0,1,1,1,verdigris,2);
  for(let i=0;i<3;i++)b.ring(0,32,0,18-i*2,brass,5,i*.55,i*.73,i);
  disc(0,32,0,11,lamp);
  b.tube(0,4,0,23,9,rock,4);
  store('clock');
  postmaster(b, rand);
  store('liner');
  // The whalefall. The arches of the ribs follow the swim-through openings.
  const ivory = 0xd5b986;
  for(let i=0;i<31;i++){
    const z=i*3-45,t=i/31,r=4+13*Math.sin(t*pi);
    const radius=1.2+1.12*Math.sin(t*pi);
    b.tube(0,5,z,radius,2.78,ivory,47,half);
    b.tube(0,5,z-1.09,radius*1.16,.54,ivory,47,half);
    b.add(new T.ConeGeometry(1,4+rand()*2,8),0,8.42,z,1,1,1,ivory,47,.29);
    if(i>26)continue;
    for(const s of [-1,1]){
      const reach = i%7===4 && s>0 ? 1.96 : 2.71+.18*rand();
      const bone = u=>new V(s*(1+Math.sin(u*reach)*r),5+r*(1-Math.cos(u*reach)),z+4*u);
      skin(b,sweep(27,10,bone,u=>1.26-.81*u+.11*Math.sin(11*u)),ivory,47);
      b.ball(s*1.8,5,z,1.5,1.3,1.2,ivory,47);
      const tip=bone(1);
      for(let j=0;j<3;j++) {
        const root=bone(.26+rand()*.55);
        b.ball(root.x+s*.72,root.y,root.z,.47,.21,.52,j===0?teal:verdigris,j===0?32:30);
      }
      if(i%4===0) coral(b,tip,1.36,0xff614e,rand);
    }
  }
  for(const s of [-1,1]){
    // Deep orbits and tapering maxilla, with a broken lower jaw.
    b.add(new T.TorusGeometry(4.66,1.32,10,32),s*6,11,43,1,1,.96,ivory,47,0,.36*s);
    for(let j=0;j<2;j++){
      const jaw=t=>new V(s*((j?9:12)*(1-t**1.33)+.55),
        j?12+4*Math.sin(t*pi)-7*t:3+2*t,43+25*t);
      skin(b,sweep(34,13,jaw,t=>j?2.65-1.67*t:1.61-.92*t),ivory,47);
    }
    for(let j=0;j<14;j++){
      const t=j/14;
      b.add(new T.ConeGeometry(.47,2+rand()*2.17,8),s*(12*(1-t**1.33)+.55),
        5+2*t,43+t*25,1,1,1,pearl,47,-.12,0,.19*s);
    }
  }
  store('bones');
  // Deep thermal vents, mineral petals, siphonophores.
  for(let i=0;i<29;i++){
    const a=i*2.4,r=Math.sqrt(i)*5,x=r*Math.cos(a),z=r*Math.sin(a),h=54-i*1.57+rand()*9;
    skin(b,patch(24,23,(u,t)=>{
      const theta=tau*u;
      const crag=.28*Math.sin(9*theta+t*7)+.43*Math.cos(theta*6-t*13)+.26*Math.sin(7*theta+t*27);
      const radius=1+3*(1-t)+crag*(1.17-.74*t);
      return [x+Math.cos(theta)*radius,h*t-6*(1-t),z-Math.sin(theta)*radius];
    },true),basalt,19);
    b.tube(x,h,z,1.23,.58,lamp,6);
    vents.push([x,h,z]);
    for(let k=0;k<11;k++){
      const m=rand()*5,v=rand()*h;
      b.tube(x+2*Math.cos(m),v,z+2*Math.sin(m),2,.23,0xc95138,30,.18,m,.25);
      b.tube(x+2*Math.cos(m),v+.12,z+2*Math.sin(m),1.88,.15,brass,5,.18,m,.25);
    }
    for(let j=0;j<3;j++) {
      const a=j*2.1;
      const stem=t=>new V(x+Math.sin(a+t*7)*(.4+t*2),h+t*(7+j*3),z+Math.cos(a+t*7)*(.4+t*2));
      skin(b,sweep(22,5,stem,t=>.055+.079*Math.sin(pi*t)),0xe46423,49);
      for(let q=0;q<10;q++) {
        const p=stem((q+.5)/10);
        b.rock(p.x,p.y,p.z,.111,.17,.111,j===1?teal:lamp,32);
      }
    }
  }
  store('vents');
  // Deep city spires with lit slits.
  b.tube(0,14,0,5,64,0x71695d,4);
  for(let i=0;i<10;i++){
    const a=tau*i/10;
    b.tube(5*Math.cos(a),18,5*Math.sin(a),.79,56,rock,3);
    b.add(new T.ConeGeometry(.92,6,6),5.6*Math.cos(a),48,5.6*Math.sin(a),1,1,1,verdigris,44);
    const u=a+pi/10;
    b.box(4.87*Math.cos(u),22,4.87*Math.sin(u),1.63,39,.23,verdigris,44,0,half-u);
    for(let j=0;j<6;j++) {
      b.box(5.04*Math.cos(u),6.5+7*j,5.04*Math.sin(u),1.08,3.97,.16,j%3?0x236878:0xb4803c,46,0,half-u);
    }
    for(let j=0;j<5;j++)if(rand()<.6)b.tube(5.79*Math.cos(a),5+j*8,5.79*Math.sin(a),.22,4,i%3?teal:lamp,6);
  }
  for(let j=0;j<7;j++)b.tube(0,3+j*7,0,6.6,.72,brass,5);
  dome(46,5.4,9,verdigris,2);
  b.tube(0,56,0,.26,15,brass,5);
  b.tube(0,55,0,1.42,2.2,verdigris,44);
  b.tube(0,56.55,0,1.15,1.05,lamp,6);
  b.add(new T.ConeGeometry(1.86,2.67,10),0,58.39,0,1,1,1,verdigris,44);
  for(const y of [1,45,46]) b.tube(0,y,0,6.07,.51,brass,5);
  store('spire');
  for(let i=0;i<18;i++){
    const a=i*2.4,r=Math.sqrt(i)*1.88,s=rand()*4+2;
    b.rock(r*Math.sin(a),-1,r*Math.cos(a),s,rand()*8+1,s,rock,19,0,a,.3);
    const x=r*Math.sin(a), z=r*Math.cos(a);
    if(i%3===0) kelp(b,x,0,z,7+rand()*9,a);
    if(i%4===1) coral(b,new V(x,1,z),3.1,0xda4e63,rand);
    for(let j=0;j<5;j++){
      const h=4+rand()*6;
      skin(b,sweep(12,5,t=>new V(x+Math.sin(a+j+t*4),h*t,z+Math.cos(a+j+t*4)),t=>.057*(1-.73*t)),verdigris,49);
      for(let k=0;k<4;k++){
        const t=1-k*.046;
        b.rock(x+Math.sin(a+j+t*4),h*t,z+Math.cos(a+j+t*4),.083,.17,.083,i%3?teal:lamp,32);
      }
    }
  }
  store('outcrop');
  b.tube(0,-4,0,.19,8,brass,5);
  b.tube(0,-1,0,.42,1,teal,6);
  disc(0,1.45,0,1.74,teal);
  store('echo');
  return parts;
}
