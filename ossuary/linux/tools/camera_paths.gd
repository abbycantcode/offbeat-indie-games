extends SceneTree
const Track=preload("res://arrival.gd")

func _initialize():
	var target=OS.get_environment("PLATES")
	if target.is_empty():
		quit(2)
		return
	var data={"rate":Track.FPS,"aspect":16./9.,"locations":{}}
	for i in 7:
		var name="Station%02d_"%(i+1)+Track.NAMES[i].replace(" ","")
		var poses=[]
		for frame in Track.LENGTHS[i]:
			var pose=Track.sample(i,float(frame)/Track.LENGTHS[i])
			var eye=pose[0]
			var at=pose[1]
			poses.append([eye.x,eye.y,eye.z,at.x,at.y,at.z])
		data.locations[name]={"fov_y":Track.LENS[i],"frames":poses}
		print("PASS ",name,"  ",poses.size()," samples")
	var file=FileAccess.open(target+"/Arrivals.json",FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_string(JSON.stringify(data,"",true,true))
	file.close()
	quit()
