"""Unreal Editor 5.7+ entry point for the environment review project."""
from pathlib import Path
import unreal
import sys
import re

root=Path(unreal.Paths.convert_relative_path_to_full(unreal.Paths.project_dir()))
sys.path.insert(0,str(root/"Content"/"Python"))
import line_camera

cinema=line_camera.load_shots(root/"SourceArt")
scenes=sorted((root/"SourceArt").glob("Station*.glb"))
if len(scenes)!=7:
    raise RuntimeError("Expected the six stations and West Bank in SourceArt")
actors=unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
levels=unreal.get_editor_subsystem(unreal.LevelEditorSubsystem)
bridge=unreal.InterchangeManager.get_interchange_manager_scripted()

def add(cls,label,point,rotation):
    obj=actors.spawn_actor_from_class(cls,point,rotation)
    if not obj:
        raise RuntimeError("Could not create "+label)
    obj.set_actor_label(label)
    return obj

def sequence(glb,folder,imported):
    # Measure placed geometry instead of assuming an importer-specific axis preset.
    nodes=line_camera.read_nodes(glb)
    points={}
    for obj in imported:
        label=obj.get_actor_label()
        match=re.search(r"([A-Za-z][A-Za-z0-9]*_[0-9]{4})(?:$|[^0-9])",label)
        if match and match.group(1) in nodes:
            p=obj.get_actor_location()
            points[match.group(1)]=(p.x,p.y,p.z)
    turn=line_camera.calibration(nodes,points)
    shot=cinema["locations"][glb.stem]
    keys=line_camera.to_keys(shot,turn)
    count=len(keys)
    x,y,z,roll,pitch,yaw=keys[0][:6]
    camera=add(unreal.CameraActor,"Arrival | "+glb.stem,unreal.Vector(x,y,z),
               unreal.Rotator(roll=roll,pitch=pitch,yaw=yaw))
    component=camera.get_component_by_class(unreal.CameraComponent)
    component.set_aspect_ratio(cinema["aspect"])
    component.set_constraint_aspect_ratio(True)
    component.set_field_of_view(line_camera.lens(shot,cinema["aspect"]))
    component.set_mobility(unreal.ComponentMobility.MOVABLE)
    tools=unreal.AssetToolsHelpers.get_asset_tools()
    movie=tools.create_asset("LS_"+glb.stem,folder,unreal.LevelSequence,unreal.LevelSequenceFactoryNew())
    if not movie:
        raise RuntimeError("Unable to create sequence for "+glb.stem)
    movie.set_display_rate(unreal.FrameRate(numerator=cinema["rate"],denominator=1))
    movie.set_playback_start(0)
    movie.set_playback_end(count)
    binding=movie.add_possessable(camera)
    transform=binding.add_track(unreal.MovieScene3DTransformTrack).add_section()
    transform.set_range(0,count)
    channels=transform.get_all_channels()
    if len(channels)<9:
        raise RuntimeError("Missing transform channels")
    for frame,row in enumerate(keys):
        for channel,value in zip(channels,row):
            channel.add_key(unreal.FrameNumber(value=frame),float(value),
                            interpolation=unreal.MovieSceneKeyInterpolation.LINEAR)
    for channel in channels[:6]:
        if channel.get_num_keys()!=count:
            raise RuntimeError("Incomplete camera channel")
    cuts=movie.add_track(unreal.MovieSceneCameraCutTrack)
    cut=cuts.add_section()
    cut.set_range(0,count)
    cut.set_camera_binding_id(movie.get_binding_id(binding))
    player=add(unreal.LevelSequenceActor,"Station arrival",unreal.Vector(),unreal.Rotator())
    player.set_sequence(movie)
    playback=player.get_editor_property("playback_settings")
    playback.set_editor_property("auto_play",True)
    player.set_editor_property("playback_settings",playback)
    if not unreal.EditorAssetLibrary.save_loaded_asset(movie,only_if_is_dirty=False):
        raise RuntimeError("Failed to save camera sequence")
    origin=line_camera.convert((2.33,1.1,0.),turn)
    view=line_camera.to_keys({"frames":[[2.33,1.1,0.,7.,1.1,-9.]]},turn)[0]
    add(unreal.PlayerStart,"Platform",unreal.Vector(*origin),unreal.Rotator(yaw=view[5]))
    unreal.log(f"Saved {count} frames for {glb.stem} with root rotation {turn*90}")

def import_station(glb):
    folder="/Game/Line/"+glb.stem
    map_name=folder+"/L_"+glb.stem
    marker=root/"Saved"/(glb.stem+".ok")
    if unreal.EditorAssetLibrary.does_asset_exist(map_name):
        if not marker.exists() or not unreal.EditorAssetLibrary.does_asset_exist(folder+"/LS_"+glb.stem):
            raise RuntimeError("Unverified map already exists. Review before importing: "+map_name)
        unreal.log_warning("Keeping existing map "+map_name)
        return
    source=unreal.InterchangeManager.create_source_data(str(glb))
    if not bridge.can_translate_source_data(source,True):
        raise RuntimeError("Enable Interchange glTF scene import in this editor")
    if not levels.new_level(map_name):
        raise RuntimeError("Could not create "+map_name)
    settings=unreal.ImportAssetParameters()
    settings.set_editor_property("is_automated",True)
    settings.set_editor_property("import_level",levels.get_current_level())
    if not bridge.import_scene(folder+"/Art",source,settings):
        raise RuntimeError("Interchange scene import failed for "+glb.name)
    bridge.wait_until_all_tasks_done(False)
    if len(actors.get_all_level_actors())<20:
        raise RuntimeError("Missing station actors in "+map_name)
    origin=unreal.Vector(0,0,0)
    sun=add(unreal.DirectionalLight,"Late afternoon",unreal.Vector(0,0,520),unreal.Rotator(0,-26,37))
    sun.get_component_by_class(unreal.DirectionalLightComponent).set_intensity(4.1)
    add(unreal.SkyAtmosphere,"Overcast sky",origin,unreal.Rotator())
    add(unreal.SkyLight,"Cloud bounce",unreal.Vector(0,0,400),unreal.Rotator())
    add(unreal.ExponentialHeightFog,"Tide mist",unreal.Vector(0,0,-240),unreal.Rotator())
    sequence(glb,folder,actors.get_all_level_actors())
    if not levels.save_current_level():
        raise RuntimeError("Could not save "+map_name)
    if not unreal.EditorAssetLibrary.save_directory(folder,only_if_is_dirty=True,recursive=True):
        raise RuntimeError("Could not save imported content for "+glb.name)
    marker.write_text(map_name+"\n",encoding="utf-8")
    unreal.log("Saved "+map_name)

for scene in scenes:
    import_station(scene)
(root/"Saved"/"StationImport.ok").write_text("Seven station scenes and camera sequences processed\n",encoding="utf-8")
