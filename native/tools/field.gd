extends SceneTree


func _init():
	for name in ["field", "optics", "shade0", "shade1", "shade2", "shade3"]:
		var field = Image.create_from_data(
			512, 512, false, Image.FORMAT_RGB8, FileAccess.get_file_as_bytes("../.cache/" + name + ".rgb")
		)
		field.generate_mipmaps()
		var tex = ImageTexture.create_from_image(field)
		ResourceSaver.save(tex, "res://media/" + name + ".res")
	quit()
