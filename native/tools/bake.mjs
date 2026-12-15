// Reuse the original artists' model builders offline. Only Godot resources
// and district data are shipped. The renderer and game do not run JavaScript.
import fs from 'node:fs';
import { build } from '../../dive/node_modules/esbuild/lib/main.js';

const edits = {
  city: [
    ["import { chamber", "import {fitHouse} from '../../native/tools/port.mjs';\nimport { chamber"],
    ["    const front = z + L / 2;", "    const front = z + L / 2;\n    fitHouse(root,mat,x,z,h,w,L,home,tower,index);"],
    ["  const flora = index === 1 ? 2.55 : 1;", "  const flora = index === 1 ? 1.52 : .63;"],
    ["      finish();\n    }\n  const bubbles", "      finish();\n      root.children.at(-1).name='garden';\n    }\n  const bubbles"],
    // The native height field continues into the trench beyond the old map.
    [/  const geo = new T.PlaneGeometry\(264[^]*?  buildStation\(/, '  buildStation('],
    [/  for \(let i = 0; i < 125; i\+\+\) \{[^]*?  const flora/, '  finish();\n  const flora'],
    ['air.push({ home, room, wheel });', 'wheel.name="wheel"+homes.indexOf(home);'],
  ],
  reef: [
    ["import * as T", "import {kelp,coral} from '../../native/tools/gardens.mjs';\nimport * as T"],
    [/    \/\/ Each blade[^]*?(?=    \/\/ Soft polyps)/, `    if (hero) {
      const side = Math.sign(x);
      kelp(b, side*.37, height*.7, .3, height*.8+1.5, x);
      kelp(b, side*.78, height*.69, -.6, height*1.11, z);
      coral(b, new V(-side*radius*.52,height*.71,.68), radius*.86, 0xf85e54, rand);
    }
`],
  ],
  patina: [
    ["i === 2 ? [1.23, 0.59, 0.16] : 0x778378", "i % 2 ? [1.61, .89, .225] : 0x778378"],
    ["i === 2 ? 6 : 3", "i % 2 ? 6 : 3"],
    ["if (i === 2) shine(u.x, 5.49, z + 0.37, 4, 0xff9745, 0.63);",
      "if (i % 2) d.lanterns.push([u.x, 5.54, z]);"],
    [/    const paper = document[^]*?    labels.push\(label\);/,''],
    ["if (typeof document !== 'undefined') homes.forEach(home);","homes.forEach(home);"]],
  chamber: [['room.position.set(', 'room.name="room"+home.name;room.position.set(']],
  instruments: [['arm.position.set(', 'arm.name="dial"+job.name;arm.position.set(']],
  landmarks: [['rotors.push(wheel);','wheel.name="rotor";']],
  journal: [['const entries =','export const entries =']],
  creatures: [
    [/function hull\(shape[^]*?(?=function body)/, "import {loft as hull} from '../../native/tools/surfaces.mjs';\n"],
    [/function fin\(b, shape[^]*?(?=function eye)/, "import {fin} from '../../native/tools/surfaces.mjs';\n"],
    // The throat folds now follow the moving skin in wildlife.gdshader.
    ["if (j > 4) b.ball(p.x * 0.91, p.y + 0.31, p.z", "if (j > 4 && j < 14) b.ball(p.x * 0.934, p.y + 0.234, p.z"],
    [/    \/\/ Throat pleats[^]*?(?=\n  \}\n  b.ball\(0, 1.02)/, ''],
  ],
  life: [[/function form\(shape[^]*?(?=const mackerel)/,
    "import {loft} from '../../native/tools/surfaces.mjs';\nconst form = (rows, sides=28) => loft(rows, sides, sides===12 ? 1 : 3);\n"],
    ["import { V } from './water.js';","const V=T.Vector3;"],
    ...['hunter','shoal'].map(n=>['function '+n+'(', 'export function '+n+'('])],
};
await build({
  entryPoints:['tools/kit.mjs'],bundle:true,format:'esm',platform:'node',outfile:'.cache/bake.mjs',
  plugins:[{name:'native-kit',setup(b){
    b.onLoad({filter:/dive\/src\/.*\.js$/}, ({path})=>{
      const changes = edits[path.split('/').pop().slice(0,-3)];
      if(!changes)return;
      let contents=fs.readFileSync(path,'utf8');
      for(const [from,to] of changes){
        const old=contents;
        contents=old.replace(from,to);
        if(contents===old)throw Error('Update model adapter: '+from);
      }
      return {contents};
    });
  }}]
});
await import('../.cache/bake.mjs');
