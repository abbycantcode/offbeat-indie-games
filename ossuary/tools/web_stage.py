"""Assemble a browser target without modifying the Linux project or the base campaign."""
from pathlib import Path
import shutil
import re
site=Path('.cache/browser')
site.mkdir(exist_ok=True)
def stage(src,rel=''):
    dst=site/rel/src.name
    dst.parent.mkdir(exist_ok=True)
    if not dst.exists() or dst.stat().st_mtime_ns!=src.stat().st_mtime_ns:
        shutil.copy2(src,dst)
for src in Path('game').glob('*.gd'):stage(src)
for src in Path('game/models').glob('*.glb'):stage(src,'models')
for file in ['decay.webp','glow.gdshader','export_presets.cfg']:stage(Path('game')/file)
for src in Path('browser').glob('*.gd'):stage(src)
for file in ['line_world.gd','budget.gd','controls.gd','arrival.gd','reel.gd','colony.gd','relief.gd','strike.gd','atmosphere.gd','salvage.gd']:
    stage(Path('linux/src')/file)
for file in ['cloud','contact','fall','glove','rook','shade','shaft','strike','wet']:
    stage(Path('linux/src')/(file+'.gdshader'))
for file in ['aftergrowth.glb','barlow-condensed.ttf','ibm-plex-mono.ttf']:
    stage(Path('linux/media')/file,'media')
for src in Path('linux/media').glob('*.jpg'):stage(src,'media')
def write(name,data):
    dst=site/name
    if not dst.exists() or dst.read_text()!=data:dst.write_text(data)
write('project.godot',Path('game/project.godot').read_text()+'\n[physics]\n3d/physics_engine="Jolt Physics"\n')
write('main.tscn',Path('game/main.tscn').read_text().replace('res://line.gd','res://browser.gd'))
for f in (site/'media').glob('*.jpg.import'):
    settings=f.read_text().replace('mipmaps/generate=false','mipmaps/generate=true')
    settings=re.sub(r'process/size_limit=\d+','process/size_limit=1024',settings)
    settings=re.sub(r'compress/mode=\d+','compress/mode=1',settings)
    write(f.relative_to(site),settings)
