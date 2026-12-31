extends SceneTree
# Saves what props36/moon.py made, with smaller versions for when it is far away (bash dev/moon.sh)
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://assets/sky")
	for q in [["moon_paint", Image.FORMAT_RGB8], ["moon_relief", Image.FORMAT_RGBA8]]:
		var i := Image.create_from_data(2048, 2048, false, q[1], FileAccess.get_file_as_bytes("res://dev/props36/out_slim/%s.bin" % q[0])); i.generate_mipmaps()
		ResourceSaver.save(ImageTexture.create_from_image(i), "res://assets/sky/%s.res" % q[0], ResourceSaver.FLAG_COMPRESS)
	print("MOON SAVED"); quit()
