extends SceneTree


func _init():
	for name in ["fleet", "port0", "port1", "port2", "port3"]:
		var base = "../.cache/" + name
		var data = JSON.parse_string(FileAccess.get_file_as_string(base + ".json"))
		var file = FileAccess.open(base + ".bin", FileAccess.READ)
		var kit = Resource.new()
		var meshes = []
		for item in data:
			var n = int(item[1])
			var arrays = []
			arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX] = file.get_buffer(12 * n).to_vector3_array()
			arrays[Mesh.ARRAY_NORMAL] = file.get_buffer(12 * n).to_vector3_array()
			arrays[Mesh.ARRAY_TEX_UV] = file.get_buffer(8 * n).to_vector2_array()
			arrays[Mesh.ARRAY_COLOR] = file.get_buffer(16 * n).to_color_array()
			arrays[Mesh.ARRAY_INDEX] = file.get_buffer(int(item[2]) * 4).to_int32_array()
			var mesh: ArrayMesh
			if name == "fleet" or item[0] in ["reef", "garden"]:
				var source = ImporterMesh.new()
				source.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays)
				source.generate_lods(25., 60., [])
				mesh = source.get_mesh()
			else:
				mesh = ArrayMesh.new()
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			mesh.resource_name = item[0]
			meshes.append([mesh, Vector3(item[3][0], item[3][1], item[3][2]), item[4][0]])
		kit.set_meta("models", meshes)
		if ResourceSaver.save(kit, "res://kit/" + name + ".res", ResourceSaver.FLAG_COMPRESS) != OK:
			quit(1)
			return
		print("Packed ", name)
	quit()
