from pathlib import Path
from shutil import copytree,copyfile
import gzip
root=Path('../dist')
cache=Path('.cache')
copytree('web',root,dirs_exist_ok=True)
for cue in Path('linux/media').glob('*.mp3'):
    copyfile(cue,root/'sound'/cue.name)
for family,weight in [('anton',400),('barlow-condensed',600),('ibm-plex-mono',500)]:
    folder=Path('node_modules/@fontsource')/family
    copyfile(folder/'files'/f'{family}-latin-{weight}-normal.woff2',root/(family+'.woff2'))
    copyfile(folder/'LICENSE',root/(family+'.txt'))
for name in ['line.pck','line.audio.worklet.js','line.audio.position.worklet.js']:
    copyfile(cache/name,root/name)
# Keep the runtime single-threaded and well below the per-object limit.
# Intercept only the template's own wasm fetch, without patching global fetch.
engine=(cache/'line.js').read_text()
needle="return fetch(file).then(function (response) {"
assert engine.count(needle)==1
engine=engine.replace(needle,"return (file==='line.wasm' ? loadRailEngine() : fetch(file)).then(function (response) {")
data=(cache/'line.wasm').read_bytes()
compressed=gzip.compress(data,compresslevel=9,mtime=0)
(root/'engine.bin').write_bytes(compressed)
assert gzip.decompress((root/'engine.bin').read_bytes())==data
copyfile('node_modules/fflate/umd/index.js',root/'inflate.js')
copyfile('node_modules/fflate/LICENSE',root/'fflate-license.txt')
loader='''
async function loadRailEngine(){
 const response=await fetch("engine.bin")
 if(!response.ok)throw Error("Engine unavailable")
 let body
 if(typeof DecompressionStream==='function'){
  body=response.body.pipeThrough(new DecompressionStream('gzip'))
 }else{
  await new Promise((resolve,reject)=>{
   const script=document.createElement('script')
   script.src='inflate.js';script.onload=resolve;script.onerror=reject
   document.head.append(script)
  })
  body=fflate.gunzipSync(new Uint8Array(await response.arrayBuffer()))
 }
 return new Response(body,{headers:{"Content-Type":"application/wasm","Content-Length":"WASM_LENGTH"}})
}
'''
(root/'line.js').write_text(engine+loader.replace('WASM_LENGTH',str(len(data))))
files=[p for p in root.rglob('*') if p.is_file()]
for f in files:
    if f.stat().st_size>=25000000: raise SystemExit(str(f)+' too large')
print(len(files),'static files, largest',max((p.stat().st_size,str(p)) for p in files))
