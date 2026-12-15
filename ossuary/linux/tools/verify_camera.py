"""Round-trip the camera math without substituting for an Unreal Editor run."""
import math
import sys
from pathlib import Path
root=Path(__file__).resolve().parents[1]/"unreal"
sys.path.insert(0,str(root/"Content"/"Python"))
import line_camera as camera

def validate():
    data=camera.load_shots(root/"SourceArt")
    for name,shot in sorted(data["locations"].items()):
        landmarks=camera.read_nodes(root/"SourceArt"/(name+".glb"))
        for turn in range(4):
            # Use known marker locations to test each candidate world orientation.
            c,s=((1,0),(0,1),(-1,0),(0,-1))[turn]
            pts={id:((x*c-z*s)*100,(x*s+z*c)*100,y*100) for id,(x,y,z) in landmarks.items()}
            assert camera.calibration(landmarks,pts)==turn
            keys=camera.to_keys(shot,turn)
            for i,(key,row) in enumerate(zip(keys,shot["frames"])):
                x,y,z=key[:3]
                assert math.dist([(x*c+y*s)/100,z/100,(y*c-x*s)/100],row[:3])<.0001
                yaw=math.radians(key[5])
                pitch=math.radians(key[4])
                a,b=math.cos(yaw)*math.cos(pitch),math.sin(yaw)*math.cos(pitch)
                direction=(a*c+b*s,math.sin(pitch),b*c-a*s)
                dist=math.dist(row[:3],row[3:])
                assert math.dist([v+dist*d for v,d in zip(row,direction)],row[3:])<.0001
                if i:
                    assert math.dist(key[:3],keys[i-1][:3])<12
                    assert math.dist(key[3:6],keys[i-1][3:6])<5
        try:
            camera.calibration(landmarks,{name:list(v) for name,v in landmarks.items()})
        except ValueError:
            pass
        else:
            raise RuntimeError("Unexpectedly accepted incorrect scene units")
        print("PASS",name,len(keys),"camera frames, scale rejection and target reconstruction")

if __name__=="__main__":
    validate()
