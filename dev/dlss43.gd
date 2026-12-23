extends "perf3.gd"
# dlss43 status: what the DLSS add-on says about itself.
func run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var main = load("res://main.tscn").instantiate(); root.add_child(main); Input.mouse_mode = 0
	print("CHOSEN ", root.get_node("Settings").upscaler)
	for i in 240: await process_frame
	print("CEF ", ClassDB.class_exists("CefTexture"), "  ADDON ", Engine.has_singleton("LatencyUpscaling"), "  GPU ", RenderingServer.get_video_adapter_name())
	if Engine.has_singleton("LatencyUpscaling"):
		var L = Engine.get_singleton("LatencyUpscaling"); print("DLSS ", L.get_dlss_status(), " | REFLEX ", L.get_reflex_status(), " | FG ", L.get_frame_generation_status()); print(JSON.stringify(L.get_status(), " ").left(3500))
	quit()
