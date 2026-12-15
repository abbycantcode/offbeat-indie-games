"""Pure geometry shared by the station validator and the UE editor importer."""
import json
import math
import struct

def read_nodes(file):
    with file.open("rb") as stream:
        stream.seek(12)
        size,kind=struct.unpack("<I4s",stream.read(8))
        if kind!=b"JSON":
            raise ValueError("Invalid glTF header")
        nodes=json.loads(stream.read(size))["nodes"]
    return {node["name"]:node.get("translation",node.get("matrix",[])[12:15] or [0.,0.,0.])
            for node in nodes if "mesh" in node}

def convert(point,turn):
    # Right-handed metres with Y up to left-handed centimetres with Z up.
    # Resolve the root yaw produced by Interchange using measured scene landmarks.
    x,y,z=point
    a,b=((x,z),(-z,x),(-x,-z),(z,-x))[turn]
    return 100*a,100*b,100*y

def calibration(nodes,positions):
    pairs=[(p,positions[name]) for name,p in nodes.items()
           if name in positions and math.hypot(p[0],p[2])>2.]
    scores=[sum(math.dist(convert(p,turn),location)<6 for p,location in pairs)
            for turn in range(4)]
    best=max(scores)
    if best<6 or best<len(pairs)*.7 or scores.count(best)!=1:
        raise ValueError(f"Cannot match mesh axes and scale, found {scores} matching points")
    return scores.index(best)

def to_keys(take,turn):
    keys=[]
    for frame in take["frames"]:
        eye=convert(frame[:3],turn)
        aim=convert(frame[3:],turn)
        dx,dy,dz=(q-p for p,q in zip(eye,aim))
        pitch=math.degrees(math.atan2(dz,math.hypot(dx,dy)))
        yaw=math.degrees(math.atan2(dy,dx))
        if keys:
            yaw=keys[-1][5]+math.remainder(yaw-keys[-1][5],360.)
        keys.append((*eye,0.,pitch,yaw,1.,1.,1.))
    return keys

def lens(take,aspect):
    return math.degrees(2*math.atan(aspect*math.tan(math.radians(take["fov_y"])/2)))

def load_shots(folder):
    data=json.loads((folder/"Arrivals.json").read_text(encoding="utf-8"))
    files=sorted(folder.glob("Station*.glb"))
    if len(files)!=7 or set(data["locations"])!={f.stem for f in files} or data["rate"]!=30:
        raise ValueError("Station, shot count or frame rate mismatch")
    for i,glb in enumerate(files):
        take=data["locations"][glb.stem]
        frames=take["frames"]
        if len(frames)!=(144 if i==6 else 114) or not 48<lens(take,data["aspect"])<89:
            raise ValueError("Invalid frame count or lens on "+glb.name)
        for row in frames:
            if len(row)!=6 or not all(map(math.isfinite,row)) or math.dist(row[:3],row[3:])<.35:
                raise ValueError("Invalid dolly position or target")
    return data
