extends SceneTree
# Compiles every shader of the game for real, which the headless suite never does, and says which fail: bash dev/run.sh shaders114
func _initialize() -> void:
	var todo: Array[String] = ["res://"]; var n := 0
	while todo:
		var dir: String = todo.pop_back()
		for f in DirAccess.get_directories_at(dir): if not f.begins_with(".") and not f in ["dev", "addons", "launcher"]: todo.append(dir.path_join(f))
		for f in DirAccess.get_files_at(dir):
			if f.ends_with(".gdshader"): print("shader ", dir.path_join(f)); var m := ShaderMaterial.new(); m.shader = load(dir.path_join(f)); m.shader.get_rid(); m.get_rid(); n += 1
	await process_frame; await process_frame; print("COMPILED ", n); quit()
