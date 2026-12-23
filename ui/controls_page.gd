class_name ControlsPage
extends PanelContainer
## Every key in the game. Names of keys come from the input map, so they cannot lie.

## Section title, then rows: keys (input actions, or plain text) and what they do.
const SECTIONS: Array[Array] = [
	["Getting about", [
		[[&"move_forward", &"move_left", &"move_back", &"move_right"], "Wander"],
		[["Mouse"], "Look around"],
		[[&"hurry"], "Hurry, if you must"],
		[[&"jump"], "Jump, or get up from a seat"],
		[[&"crouch"], "Hold to crouch"],
	]],
	["Things", [
		[[&"interact"], "Use, sit down, lean in"],
		[[&"use_item"], "Use what you hold"],
		[[&"put_away"], "Put it back, or step away"],
		[[&"grimoire"], "Open the Grimoire"],
		[[&"move_left", &"move_right"], "Turn pages, sleeves and dials"],
	]],
	["Smoke", [
		[[&"use_item"], "Hold to draw, let go to blow"],
		[["Wheel"], "Choose the next shape"],
	]],
	["Lute", [
		[["1", "–", "8"], "Pluck a string"],
		[[&"use_item"], "Strum a chord"],
	]],
	["Fishing rod", [
		[[&"use_item"], "Hold and let go to cast, hold to reel in"],
		[[&"put_away"], "Leave it in its holder, line and all"],
	]],
	["Magic lantern", [
		[["Mouse", "Keys"], "Go to the page while leaning in"],
		[["Alt", "←"], "Back one page"],
		[[&"put_away"], "Sit back and watch"],
	]],
	["The rest", [
		[[&"pause"], "This menu, or out of anything"],
		[["F1"], "Time, weather and other cheating"],
	]],
]
const BUTTON_NAMES: Dictionary[int, String] = {
	MOUSE_BUTTON_LEFT: "Left mouse", MOUSE_BUTTON_RIGHT: "Right mouse",
	MOUSE_BUTTON_WHEEL_UP: "Wheel", MOUSE_BUTTON_WHEEL_DOWN: "Wheel",
}
const KEYS_WIDTH: float = 172.0

@onready var back: Button = %ControlsBack
@onready var _columns: HBoxContainer = %ControlColumns


func _ready() -> void:
	for index: int in SECTIONS.size():
		# Two long sections share the first column, the short ones the second.
		var column: VBoxContainer = _columns.get_child(0 if index < 2 else 1) as VBoxContainer
		_add_section(column, SECTIONS[index])


static func key_name(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		var key: InputEventKey = event as InputEventKey
		var button: InputEventMouseButton = event as InputEventMouseButton
		if key:
			var code: Key = key.keycode
			if code == KEY_NONE:
				code = DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode) \
						if DisplayServer.get_name() != "headless" else key.physical_keycode
			return OS.get_keycode_string(code).replace("Escape", "Esc")
		if button:
			return BUTTON_NAMES.get(button.button_index, "Mouse")
	return "?"


func _add_section(column: VBoxContainer, section: Array) -> void:
	var title: Label = Label.new()
	title.text = section[0]
	title.theme_type_variation = &"SectionLabel"
	column.add_child(title)
	for row: Array in section[1]:
		var line: HBoxContainer = HBoxContainer.new()
		line.add_theme_constant_override("separation", 18)
		var keys: HBoxContainer = HBoxContainer.new()
		keys.custom_minimum_size.x = KEYS_WIDTH
		keys.alignment = BoxContainer.ALIGNMENT_END
		keys.add_theme_constant_override("separation", 5)
		for key: Variant in row[0]:
			var cap: Label = Label.new()
			cap.text = key_name(key) if key is StringName else str(key)
			if cap.text != "–":
				cap.theme_type_variation = &"KeyLabel"
			keys.add_child(cap)
		var meaning: Label = Label.new()
		meaning.text = row[1]
		line.add_child(keys)
		line.add_child(meaning)
		column.add_child(line)
	var gap: Control = Control.new()
	gap.custom_minimum_size.y = 8.0
	column.add_child(gap)
