import fs from 'node:fs';
import * as T from '../../dive/node_modules/three/build/three.module.js';
import {city} from '../../dive/src/city.js';
import {reefs} from '../../dive/src/reef.js';
import {wildlife} from '../../dive/src/creatures.js';
import {hunter,shoal} from '../../dive/src/life.js';
import {entries} from '../../dive/src/journal.js';
import {districts,rng} from '../../dive/src/districts.js';
import {Dive} from '../../dive/src/sim.js';
import {Batch} from '../../dive/src/mesh.js';
import {gardenModels} from './gardens.mjs';
import {nativeAnimals} from './marine.mjs';
import {outer} from './trench.mjs';

const material=new T.MeshBasicMaterial(), world={material,shadow(){}};
function pack(name,objects){
  const fd=fs.openSync('.cache/'+name+'.bin','w');
  const nodes=[];
  let total=0;
  for(const o of objects){
    const a=o.geometry?.attributes;
    if(!a?.kind || (o.material!==material && !o.name.startsWith('room')))continue;
    const n=a.position.count;
    const idx=Uint32Array.from(o.geometry.index.array);
    for(let i=0;i<idx.length;i+=3)[idx[i],idx[i+1]]=[idx[i+1],idx[i]];
    const tint=new Float32Array(4*n);
    for(let i=0;i<n;i++){
      for(let j=0;j<3;j++)tint[i*4+j]=a.tint.array[3*i+j]*0.5;
      tint[4*i+3]=a.kind.array[i]/255;
    }
    for(const arr of [a.position.array,a.normal.array,a.uv.array,tint,idx])fs.writeSync(fd,arr);
    total+=n;
    nodes.push([o.name,n,idx.length,o.position.toArray(),o.scale.toArray()]);
  }
  fs.closeSync(fd);
  fs.writeFileSync('.cache/'+name+'.json',JSON.stringify(nodes));
  console.log(name,nodes.length,'batches,',total,'vertices');
}
const vents = [];
for(const [index,d] of districts.entries()){
  const s=new Dive(index), root=new T.Group();
  d.lanterns=[];
  s.blocks=city(world,d,index,root,s.homes,s.jobs).blocks;
  const reef=new T.Group();
  reefs(reef,world,s);
  reef.children.forEach(o=>o.name='reef');
  const fauna=wildlife(material,new T.Group(),s).subjects;
  if(!index){
    const animals=entries.slice(0,8).map(([name])=>fauna.find(f=>f.name===name).o);
    animals.forEach(o=>o.scale.setScalar(1));
    const models = nativeAnimals(material, animals);
    models.push(hunter(material,false), hunter(material,true), shoal(material,rng(420)));
    const fleet=outer(Batch,T,material,rng(920),vents);
    pack('fleet',[...models,...fleet,...gardenModels(material,rng(315))]);
  }
  pack('port'+index,[...root.children,...reef.children]);
  d.vents=vents;
  d.blocks=s.blocks;
  d.fauna=fauna.map(({o,...fish})=>fish);
  d.jellies=s.jellies.map(j=>[...j.base.toArray(),j.phase]);
}
fs.writeFileSync('game/kit/data.json',JSON.stringify({districts,entries}));
