class_name KeyNames
extends RefCounted
## What keys are called, read from the input map, so no text can be wrong about them.
## Texts name actions in braces: "[{interact}]  Pet the cat".

const BUTTONS: Dictionary[int, String] = {
	MOUSE_BUTTON_LEFT: "Left mouse", MOUSE_BUTTON_RIGHT: "Right mouse", MOUSE_BUTTON_MIDDLE: "Middle mouse",
	MOUSE_BUTTON_WHEEL_UP: "Wheel", MOUSE_BUTTON_WHEEL_DOWN: "Wheel",
	MOUSE_BUTTON_XBUTTON1: "Side mouse 1", MOUSE_BUTTON_XBUTTON2: "Side mouse 2",
}


static func of_action(action: StringName) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		return of_event(event)
	return "?"


static func of_event(event: InputEvent) -> String:
	var key: InputEventKey = event as InputEventKey
	if key:
		var code: Key = key.keycode
		if code == KEY_NONE:
			code = (DisplayServer.keyboard_get_keycode_from_physical(key.physical_keycode)
					if DisplayServer.get_name() != "headless" else key.physical_keycode)
		return OS.get_keycode_string(code).replace("Escape", "Esc")
	var button: InputEventMouseButton = event as InputEventMouseButton
	return BUTTONS.get(button.button_index, "Mouse %d" % button.button_index) if button else "?"


## Puts the names of keys into a text.
static func fill(text: String) -> String:
	var from: int = text.find("{")
	while from >= 0:
		var to: int = text.find("}", from)
		var action: StringName = StringName(text.substr(from + 1, to - from - 1))
		if to < 0 or not InputMap.has_action(action):
			break
		text = text.left(from) + of_action(action) + text.substr(to + 1)
		from = text.find("{", from)
	return text
