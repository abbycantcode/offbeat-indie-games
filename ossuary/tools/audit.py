"""Check the shipping folder rather than Godot's intermediate export."""
from pathlib import Path
import struct, hashlib, json, gzip, subprocess, re
root=Path(__file__).resolve().parents[1]
site=root.parent/'dist'
all_files=sorted(p for p in site.rglob('*') if p.is_file())
for name in ('index.html','interiors.js','interiors.css','_headers','line.pck','line.js','engine.bin','inflate.js'):
    assert site.joinpath(name).is_file(), name
for path in all_files:
    assert 0 < path.stat().st_size < 25_000_000, path
    assert path.suffix not in ('.glb','.wav','.mp4','.png','.jpeg','.jpg','.env'),path
    if path.suffix in ('.webp','.mp3'):
        meta=json.loads(subprocess.check_output(['ffprobe','-loglevel','error','-show_streams','-of','json',str(path)]))['streams'][0]
        if path.suffix=='.webp':
            assert meta['codec_name']=='webp' and max(meta['width'],meta['height'])<=1024
        else:
            assert meta['codec_name']=='mp3' and float(meta['duration'])>0
            subprocess.run(['ffmpeg','-v','error','-xerror','-i',str(path),'-f','null','-'],check=True)
        print(path.name,meta.get('duration') or str((meta['width'],meta['height'])))
sound=(site/'sound.js').read_text()
voices=re.findall(r"^  (\w+):'",sound.split('const voices={')[1].split('}')[0],re.M)
effects=sound.split("const paths='")[1].split("'")[0].split()
assert len(voices)==12
assert {p.stem for p in (site/'sound').glob('*.mp3')}==set(voices+effects)
print('Radio recordings',len(voices),'other cues',len(effects))
for path in [site/x for x in ('index.html','shell.js','interiors.js','journal.js','sound.js','line.css','interiors.css')]:
    assert 'be'+'ll' not in path.read_text().lower(),path
    assert path.read_bytes()==(root/'web'/path.name).read_bytes(),path
target=root/'.cache/browser'
assert 'res://browser.gd' in (target/'main.tscn').read_text()
assert '3d/physics_engine="Jolt Physics"' in (target/'project.godot').read_text()
maps=list((root/'linux/media').glob('*.jpg'))
assert len(maps)==6
for src in maps:
    staged=target/'media'/src.name
    assert staged.read_bytes()==src.read_bytes(),src
    settings=staged.with_suffix('.jpg.import').read_text()
    assert 'mipmaps/generate=true' in settings and 'process/size_limit=1024' in settings,src
for src in [root/'linux/src/line_world.gd',root/'linux/src/reel.gd',root/'browser/browser.gd',root/'linux/media/aftergrowth.glb']:
    assert src.read_bytes()==(target/('media' if src.suffix=='.glb' else '')/src.name).read_bytes()
for gd in target.glob('*.gd'):
    assert 'be'+'ll' not in gd.read_text().lower(),gd
total=0
for name in ['line','props','depths','interiors','fungal','revenant']:
    model=(root/'art'/(name+'.glb')).read_bytes()
    glb=json.loads(model[20:20+struct.unpack_from('<I',model,12)[0]])
    for mesh in glb['meshes']:
        for part in mesh['primitives']:
            assert 'KHR_draco_mesh_compression' in part['extensions'],mesh['name']
    total+=len(glb['meshes'])
print('Draco models',total)
model=(target/'media/aftergrowth.glb').read_bytes()
kit=json.loads(model[20:20+struct.unpack_from('<I',model,12)[0]])
assert len(kit['meshes'])==47
print('Aftergrowth meshes',len(kit['meshes']),'total meshes',total+len(kit['meshes']),'mipmapped surface maps',len(maps))
assert 'variant/thread_support=false' in (root/'game/export_presets.cfg').read_text()
assert 'renderer/rendering_method="gl_compatibility"' in (root/'game/project.godot').read_text()
engine=gzip.decompress((site/'engine.bin').read_bytes())
assert engine[:4]==bytes([0])+b'asm'
if (root/'.cache/line.wasm').exists():
    assert engine==(root/'.cache/line.wasm').read_bytes()
    assert (site/'line.pck').read_bytes()==(root/'.cache/line.pck').read_bytes()
print('WASM sha256',hashlib.sha256(engine).hexdigest())
print('PASS',len(all_files),'files,',sum(p.stat().st_size for p in all_files),'bytes, largest',max((p.stat().st_size,p.name) for p in all_files))
