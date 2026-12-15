"""Check each GLB and collapse identical mesh records before Interchange import."""
from pathlib import Path
import json
import os
import struct

folder=Path(os.environ.get("PLATES", Path(__file__).resolve().parents[1]/"unreal"/"SourceArt"))
files=sorted(folder.glob("Station*.glb"))
assert len(files)==7
for i,path in enumerate(files):
    data=path.read_bytes()
    magic,version,length,n,kind=struct.unpack_from("<4sIII4s",data)
    assert (magic,version,length,kind)==(b"glTF",2,len(data),b"JSON")
    doc=json.loads(data[20:20+n])
    binary=data[20+n:]
    size,kind=struct.unpack_from("<I4s",binary)
    assert kind==b"BIN\0" and size==len(binary)-8
    for view in doc["bufferViews"]:
        assert view.get("byteOffset",0)+view["byteLength"]<=size
    assert doc["nodes"][0]["name"]==path.stem
    names={m["name"] for m in doc["meshes"]}
    assert {"Ivy","Fern","Litter","Cab","Tenements"}<=names
    if i<6:
        assert {"RollCall","ServiceRack","Stalker","Hook",f"Wing{i}",f"Deck{i}"}<=names
        assert len({"Rosette","Brine","Receiver"}&names)>=2
    if i<6:assert ["Catchment","Oilskins","Votives","NightCart","Espalier","Porcelain"][i] in names
    if 2<=i<=5:assert "Vesper" in names
    if i==5:assert {"KilnHost","Iris","Stamen","Nerves"}<=names
    if i==6:assert {"SignalBridge","Drum0","Drum1","Drum2","Drum3","LiveLamp"}<=names
    unique={}
    meshes=[]
    lookup=[]
    for mesh in doc["meshes"]:
        for prim in mesh["primitives"]:
            assert {"COLOR_0","POSITION","NORMAL"}<=prim["attributes"].keys()
            assert doc["accessors"][prim["indices"]]["count"]%3==0
        key=json.dumps(mesh["primitives"],sort_keys=True)
        if key not in unique:
            unique[key]=len(meshes)
            meshes.append(mesh)
        lookup.append(unique[key])
    things=0
    for node in doc["nodes"]:
        if "mesh" in node:
            node["mesh"]=lookup[node["mesh"]]
            things+=1
    doc["meshes"]=meshes
    assert 15<len(meshes)<things and things>150
    if "GODOT_single_root" in doc["extensionsUsed"]:
        doc["extensionsUsed"].remove("GODOT_single_root")
        # glTF light intensities are in candela. Scale the in-game artistic values.
        for light in doc["extensions"]["KHR_lights_punctual"]["lights"]:
            light["intensity"]*=90
    encoded=json.dumps(doc,separators=(",",":"),allow_nan=False).encode()
    encoded+=b" "*(-len(encoded)%4)
    output=struct.pack("<4sIII4s",b"glTF",2,20+len(encoded)+len(binary),len(encoded),b"JSON")+encoded+binary
    if data!=output:
        temp=path.with_suffix(".tmp")
        temp.write_bytes(output)
        temp.replace(path)
    print(f"PASS {path.stem} • {things} placements • {len(meshes)} distinct meshes • {len(doc['extensions']['KHR_lights_punctual']['lights'])} lights")
