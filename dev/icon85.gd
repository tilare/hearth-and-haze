extends SceneTree
# Asks the Discord that runs on this computer to show the presence with its picture, and prints its answer: bash dev/run.sh icon85
func _init() -> void: run()
func run() -> void:
	await process_frame; var D = root.get_node("Presence"); var src := FileAccess.get_file_as_string("res://addons/discord_rich_presence/discord_rich_presence.gd").replace("class_name DiscordRichPresence", "").replace("	match op:\n		_OP_FRAME:\n", "	match op:\n		_OP_FRAME:\n			if str(body.get(\"cmd\",\"\")) == \"SET_ACTIVITY\": print(\"ANSWER \", body.get(\"evt\"), \" \", (body.get(\"data\") if body.get(\"data\") else {}).get(\"assets\"))\n")
	var s := GDScript.new(); s.source_code = src; print("built ", s.reload()); var d = s.new(); d.app_id = D.APP_ID; root.add_child(d); d.set_activity(D.describe()); await create_timer(15.0).timeout; d.queue_free(); await create_timer(1.0).timeout; quit()
