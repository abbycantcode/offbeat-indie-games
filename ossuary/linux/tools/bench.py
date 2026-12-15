"""Openable modelling file. Place each module on the floor at original scale."""
from pathlib import Path
import bpy
from mathutils import Vector

base=Path(__file__).resolve().parents[1]
source=base.parent/'.cache'/'Aftergrowth.blend'
dst=base/'atelier'/'Aftergrowth.blend'
dst.parent.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name='The Ossuary Line | Aftergrowth'
with bpy.data.libraries.load(str(source),link=False) as (src,contents):
    contents.objects=list(src.objects)
library={obj.name:obj for obj in contents.objects}
groups=[
    ('01  Station memories', 'Catchment Oilskins Votives NightCart Espalier Porcelain'),
    ('02  Listeners and Wardens', 'Receiver Oilskin Mantle Sinew Vesper'),
    ('03  Cab and freight', 'Baggage Sutures Filigree Brass Litter Duct'),
    ('04  Canopy', 'Ivy Rush Copse Garden Fern Birch'),
    ('05  Intake Hall', 'Nerves Stamen'),
    ('06  West Bank', 'SignalBridge Drum0 Drum1 Drum2 Drum3 LiveLamp'), ('07  Viaduct', 'Pile Tenements'),
    ('08  Relief line', 'ReliefCar Trestle CisternTower Rook RollCall ServiceRack'),
    ('09  Filter beds', 'Rosette Bladder Brine Hook'), ('10  Dynamo', 'Offhand Ampere'), ('11  Tanker siding', 'Reservoir Hoist')
]
paint=bpy.data.materials.new('Line | painted corners')
paint.use_nodes=True
nodes=paint.node_tree.nodes
attr=nodes.new('ShaderNodeVertexColor')
attr.layer_name='COLOR_0'
attr.location=(-410,225)
base_shader=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
paint.node_tree.links.new(attr.outputs[0],base_shader.inputs['Base Color'])
base_shader.inputs['Roughness'].default_value=.73
y=0.
for name,line in groups:
    col=bpy.data.collections.new(name)
    scene.collection.children.link(col)
    row=[library.pop(n) for n in line.split()]
    width=sum(o.dimensions.x+1 for o in row)
    x=-width/2
    depth=max(o.dimensions.y for o in row)
    for obj in row:
        col.objects.link(obj)
        obj.data.materials.append(paint)
        low=Vector(tuple(min(b[i] for b in obj.bound_box) for i in range(3)))
        dim=obj.dimensions
        obj.location=Vector((x+.5,y+(depth-dim.y)/2,0))-low
        x+=dim.x+1
    print('PASS',name,len(row))
    y+=depth+1.9
assert not library
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type!='VIEW_3D':continue
        view=area.spaces.active
        view.shading.color_type='VERTEX'
        view.shading.show_cavity=True
        view.overlay.show_floor=False
        view.overlay.show_axis_x=False
        view.overlay.show_axis_y=False
        view.region_3d.view_distance=16.
        view.region_3d.view_location=Vector((0,3,1.2))
        view.region_3d.view_rotation=Vector((-2,11,-7)).to_track_quat('-Z','Y')
        view.clip_end=600.
scene.camera=None
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(dst),compress=True)
bpy.ops.wm.open_mainfile(filepath=str(dst))
objects=list(bpy.context.scene.objects)
assert len(objects)==47 and all(o.data.color_attributes.get('COLOR_0') for o in objects)
assert len({tuple(o.location) for o in objects})==47
print('PASS',len(objects),'editable modules with vertex paint')
