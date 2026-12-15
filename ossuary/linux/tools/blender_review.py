"""Import the actual station GLBs, stage the arrival cameras and check near clipping."""
from pathlib import Path
from mathutils import Vector
import json
import math
import bpy
import sys
import os

base=Path(__file__).resolve().parents[1]
source=Path(os.environ.get('PLATES', base/'unreal'/'SourceArt'))
files=sorted(source.glob('Station*.glb'))
assert len(files)==7
paths=json.loads((source/'Arrivals.json').read_text())
write_files='--save-scenes' in sys.argv
dest=base/'atelier'/'Stations'
if write_files:
    dest.mkdir(parents=True,exist_ok=True)

def point(x,y,z):
    return Vector((x,-z,y))

def dolly(name,scene,take):
    camera=bpy.data.cameras.new('Arrival lens')
    camera.sensor_fit='VERTICAL'
    camera.sensor_height=24
    camera.lens=12/math.tan(math.radians(take['fov_y'])*.5)
    camera.clip_start=.022
    camera.clip_end=123
    cam=bpy.data.objects.new('Arrival | '+name,camera)
    scene.collection.objects.link(cam)
    scene.camera=cam
    scene.render.fps=paths['rate']
    scene.render.resolution_x=1920
    scene.render.resolution_y=1080
    scene.render.resolution_percentage=100
    scene.frame_start=1
    scene.frame_end=len(take['frames'])
    cam.rotation_mode='QUATERNION'
    graph=bpy.context.evaluated_depsgraph_get()
    aspect=paths['aspect']
    tan_y=12/camera.lens
    nearest=123.
    previous=None
    for frame,row in enumerate(take['frames'],1):
        at=point(*row[:3])
        direction=(point(*row[3:])-at).normalized()
        rot=direction.to_track_quat('-Z','Y')
        if previous and previous.dot(rot)<0:rot.negate()
        previous=rot.copy()
        for u,v in [(0,0),(-1,-1),(1,-1),(1,1),(-1,1)]:
            ray=rot@Vector((u*tan_y*aspect,v*tan_y,-1)).normalized()
            hit,where,_,_,obj,_=scene.ray_cast(graph,at,ray,distance=camera.clip_end)
            if hit:
                depth=(where-at).dot(direction)
                nearest=min(nearest,depth)
                if depth<camera.clip_start:
                    raise ValueError(f'{name} camera clipped by {obj.name} on frame {frame}')
        cam.location=at
        cam.rotation_quaternion=rot
        cam.keyframe_insert(data_path='location',frame=frame)
        cam.keyframe_insert(data_path='rotation_quaternion',frame=frame)
    print('PASS',name,scene.frame_end,'camera poses, five rays per pose, minimum sampled depth',round(nearest,3),'m')
    scene.frame_set(1)
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            view=area.spaces.active
            view.shading.color_type='VERTEX'
            view.overlay.show_overlays=False
            view.region_3d.view_perspective='CAMERA'
    if write_files:
        result=dest/(name+'.blend')
        bpy.context.preferences.filepaths.save_version=0
        bpy.ops.wm.save_as_mainfile(filepath=str(result),compress=True)
        bpy.ops.wm.open_mainfile(filepath=str(result))
        scene=bpy.context.scene
        for idx in [0,len(take['frames'])//2,len(take['frames'])-1]:
            row=take['frames'][idx]
            scene.frame_set(idx+1)
            actual=scene.camera.matrix_world
            assert (actual.translation-point(*row[:3])).length<1e-4
            expected=(point(*row[3:])-point(*row[:3])).normalized()
            assert expected.dot(-actual.to_3x3().col[2])>.9999
        print('PASS',name,'reopened with start, midpoint and end camera keys')

for file in files:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(file))
    scene=bpy.context.scene
    shapes=[o for o in scene.objects if o.type=='MESH']
    rails=[o for o in shapes if o.name.startswith('Guideway_')]
    ivy=[o for o in shapes if o.name.startswith('Ivy_')]
    assert len({round(o.matrix_world.translation.y) for o in rails})>5
    assert len({round(o.matrix_world.translation.y) for o in ivy})>5
    assert all(o.data.color_attributes for o in shapes)
    assert all(10<o.dimensions.y<14 for o in rails)
    assert any(o.type=='LIGHT' for o in scene.objects)
    print('PASS',file.stem,len(shapes),'painted mesh placements',len(rails),'rail sections')
    dolly(file.stem,scene,paths['locations'][file.stem])
