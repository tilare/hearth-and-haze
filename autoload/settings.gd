extends Node
## Player preferences, saved to user://settings.cfg shortly after a change. _describe() lists
## every one of them; the settings page is built from that list. Keys are here too.

signal changed(key: StringName)
## Something about the graphics changed, be it a preset or a single setting.
signal quality_changed

## Saved as numbers, so new ones go to the end.
enum Quality { HIGH, MAX_BEAUTY, LOW, MEDIUM, CUSTOM }
enum Upscaler { OFF, FSR2, DLSS }
enum WindowMode { FULLSCREEN, EXCLUSIVE, WINDOW }

const PATH: String = "user://settings.cfg"
const SAVE_DELAY: float = 0.5
const DEFAULT_VOLUME: float = 0.8
const DISPLAY: StringName = &"Display"
const GRAPHICS: StringName = &"Graphics"
const SOUND: StringName = &"Sound"
const CONTROLS: StringName = &"Controls"
const COMFORT: StringName = &"Comfort"
const TABS: Array[StringName] = [DISPLAY, GRAPHICS, SOUND, CONTROLS, COMFORT]
## Volume sliders, one per audio bus.
const BUSES: Array[StringName] = [&"Master", &"Music", &"Ambience", &"Effects", &"Voices"]
const KEYS: StringName = &"keys"
## What can have another key, and what it is called on the page.
const ACTIONS: Dictionary[StringName, String] = {
	&"move_forward": "Forward", &"move_back": "Back", &"move_left": "Left", &"move_right": "Right",
	&"hurry": "Hurry", &"jump": "Jump, get up", &"crouch": "Crouch",
	&"interact": "Use, sit, lean in", &"use_item": "Use what you hold", &"put_away": "Put away, step back",
	&"grimoire": "Grimoire", &"emote": "Gestures, dances", &"join_in": "Join in", &"not_now": "Not now",
}
const DEFAULT_DEVICE: String = "Default"
const NORMAL_WINDOW: int = 0

var all: Array[Setting] = []

var head_bob: bool:
	get: return _values[&"head_bob"]
	set(value): put(&"head_bob", value)
var mouse_sensitivity: float:
	get: return _values[&"mouse_sensitivity"]
	set(value): put(&"mouse_sensitivity", value)
var toggle_crouch: bool:
	get: return _values[&"toggle_crouch"]
	set(value): put(&"toggle_crouch", value)
var head_sway: float:
	get: return _values[&"head_sway"]
	set(value): put(&"head_sway", value)
var flashing: float:
	get: return _values[&"flashing"]
	set(value): put(&"flashing", value)
var trip_intensity: float:
	get: return _values[&"trip_intensity"]
	set(value): put(&"trip_intensity", value)
var text_size: float:
	get: return _values[&"text_size"]
var text_backing: bool:
	get: return _values[&"text_backing"]
## Width of the view in degrees, before seats and lenses change it.
var field_of_view: float:
	get: return _values[&"field_of_view"]
	set(value): put(&"field_of_view", value)
var brightness: float:
	get: return _values[&"brightness"]
var show_fps: bool:
	get: return _values[&"show_fps"]
	set(value): put(&"show_fps", value)
var quality: Quality:
	get: return _values[&"quality"]
	set(value): put(&"quality", int(value))
var upscaler: Upscaler:
	get: return _values[&"upscaler"]
var upscale_quality: int:
	get: return _values[&"upscale_quality"]
var frame_generation: bool:
	get: return _values[&"frame_generation"]
var reflex: int:
	get: return _values[&"reflex"]
var sharpness: float:
	get: return _values[&"sharpness"]
var antialiasing: int:
	get: return _values[&"antialiasing"]
var shadows: int:
	get: return _values[&"shadows"]
var bounce: int:
	get: return _values[&"bounce"]
var corners: int:
	get: return _values[&"corners"]
var reflections: bool:
	get: return _values[&"reflections"]
var haze: int:
	get: return _values[&"haze"]
var smoke: int:
	get: return _values[&"smoke"]
var mirror: int:
	get: return _values[&"mirror"]

## Whether friends on Discord see that somebody is here. See net/presence.gd.
var discord: bool:
	get: return _values[&"discord"]

var _values: Dictionary[StringName, Variant] = {}
var _by_key: Dictionary[StringName, Setting] = {}
var _first_keys: Dictionary[StringName, Array] = {}
var _loading: bool = false
var _dirty: bool = false
## Somebody else's window is in front.
var _away: bool = false


func _init() -> void:
	_describe()
	for setting: Setting in all:
		_by_key[setting.key] = setting
		_values[setting.key] = setting.fallback
	for action: StringName in ACTIONS:
		_first_keys[action] = InputMap.action_get_events(action)


func _ready() -> void:
	var file: ConfigFile = ConfigFile.new()
	# A missing file is fine: every setting has a fallback.
	file.load(PATH)
	_loading = true
	for setting: Setting in all:
		# A preset may have changed since the file was written.
		if setting.key not in Graphics.DETAILS or quality == Quality.CUSTOM:
			put(setting.key, file.get_value(setting.section, setting.key, _first_value(setting, file)))
	_load_keys(file)
	_loading = false


func _exit_tree() -> void:
	if _dirty:
		_save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_away = what == NOTIFICATION_APPLICATION_FOCUS_OUT
		_apply_pace()
		_apply_volume(&"Master")


func find(key: StringName) -> Setting:
	return _by_key[key]


func value_of(key: StringName) -> Variant:
	return _values[key]


func put(key: StringName, value: Variant) -> void:
	value = _by_key[key].fit(value)
	var is_new: bool = value != _values[key]
	if not is_new and not _loading:
		return
	_values[key] = value
	if key == &"quality" and value != Quality.CUSTOM:
		_values.merge(Graphics.preset(value), true)
	elif key in Graphics.DETAILS and not _loading:
		_values[&"quality"] = Graphics.preset_of(_values)
	_apply(key, is_new)
	changed.emit(key)
	if _by_key[key].tab == GRAPHICS:
		quality_changed.emit()
	_queue_save()


func get_volume(bus: StringName) -> float:
	return _values[bus]


## What a slider does to the sound itself. Squared, so it feels even to the ear.
func get_loudness(bus: StringName) -> float:
	if bus == &"Master" and _is_hushed():
		return 0.0
	return get_volume(bus) * get_volume(bus)


## Volume runs from 0 (silent) to 1 (full).
func set_volume(bus: StringName, volume: float) -> void:
	put(bus, volume)


## Everything as it was on the first day, or only one tab.
func reset(tab: StringName = &"") -> void:
	for setting: Setting in all:
		if (not tab or setting.tab == tab) and setting.key not in Graphics.DETAILS:
			put(setting.key, setting.fallback)
	if not tab or tab == CONTROLS:
		for action: StringName in ACTIONS:
			_set_events(action, _first_keys[action])
		_keys_changed()


## Gives an action another key or mouse button. If that one was taken, the two swap.
func bind(action: StringName, event: InputEvent) -> void:
	var clean: InputEvent = _decode(_encode(event))
	var before: Array[InputEvent] = InputMap.action_get_events(action)
	for other: StringName in ACTIONS:
		if other != action and InputMap.action_get_events(other).any(func(taken: InputEvent) -> bool: return _encode(taken) == _encode(clean)):
			_set_events(other, before)
	_set_events(action, [clean])
	_keys_changed()


## Keys with a fixed meaning cannot be given away.
func can_bind(event: InputEvent) -> bool:
	var key: InputEventKey = event as InputEventKey
	if key:
		var code: Key = _physical(key)
		return code != KEY_NONE and code != KEY_ESCAPE and code != KEY_F1 and (code < KEY_1 or code > KEY_8)
	var button: InputEventMouseButton = event as InputEventMouseButton
	return button != null and (button.button_index < MOUSE_BUTTON_WHEEL_UP or button.button_index > MOUSE_BUTTON_WHEEL_RIGHT)


## Screens and sound devices come and go.
func refresh_choices() -> void:
	find(&"monitor").choices = _list_monitors()
	find(&"output_device").choices = _list_devices()


func _describe() -> void:
	_add(&"window_mode", DISPLAY, "video", "Window", WindowMode.FULLSCREEN, "Fullscreen lets you switch to other windows quickly. Exclusive hands the whole screen to the game, which can be a little faster.").from([
		[WindowMode.FULLSCREEN, "Fullscreen"], [WindowMode.EXCLUSIVE, "Exclusive fullscreen"], [WindowMode.WINDOW, "In a window"]])
	_add(&"monitor", DISPLAY, "video", "Screen", -1, "Which screen the tower stands on.").from(_list_monitors(), true)
	_add(&"window_height", DISPLAY, "video", "Window size", NORMAL_WINDOW, "Only in a window. You can also pull at its edges.").from([
		[NORMAL_WINDOW, "Three quarters of the screen"], [720, "1280 x 720"], [900, "1600 x 900"], [1080, "1920 x 1080"], [1440, "2560 x 1440"]])
	_add(&"vsync", DISPLAY, "video", "VSync", DisplayServer.VSYNC_ENABLED, "Waits for the screen, so the picture never tears. Adaptive stops waiting when the game falls behind.").from([
		[DisplayServer.VSYNC_ENABLED, "On"], [DisplayServer.VSYNC_ADAPTIVE, "Adaptive"], [DisplayServer.VSYNC_DISABLED, "Off"]])
	_add(&"fps_limit", DISPLAY, "video", "Frame limit", 0, "Fewer frames keep the graphics card cool and quiet. Nothing in this room is in a hurry.").from([
		[0, "None"], [30, "30"], [60, "60"], [90, "90"], [120, "120"], [144, "144"], [165, "165"], [240, "240"], [360, "360"]])
	_add(&"fps_away", DISPLAY, "video", "Limit in the background", 0, "While another window is in front. The fire keeps burning, only less often.").from([
		[0, "Same as above"], [60, "60"], [30, "30"], [15, "15"]])
	_add(&"reflex", DISPLAY, "video", "NVIDIA Reflex", 0, "The view follows your hand a little sooner. Boost also keeps the graphics card at full speed, which makes it warmer.").from([
		[0, "Off"], [1, "On"], [2, "On + Boost"]])
	_add(&"brightness", DISPLAY, "video", "Brightness", 1.0, "How bright the whole picture is.").between(0.7, 1.4, 0.05)
	_add(&"field_of_view", DISPLAY, "video", "Field of view", 75.0, "How much of the room you see at once.").between(60.0, 95.0, 1.0, "%d°", 1.0)
	_add(&"show_fps", DISPLAY, "video", "Show frames per second", false, "A small number in the corner.")

	_add(&"quality", GRAPHICS, "video", "Preset", Quality.HIGH, "Sets everything below at once. If you change something yourself, this says Custom.").from([
		[Quality.LOW, "Low"], [Quality.MEDIUM, "Medium"], [Quality.HIGH, "High"], [Quality.MAX_BEAUTY, "Max Beauty"], [Quality.CUSTOM, "Custom"]])
	_add(&"upscaler", GRAPHICS, "video", "Upscaling", Upscaler.OFF, "Draws fewer pixels and works out the rest, which is much faster. DLSS looks best and needs an NVIDIA RTX card, FSR 2 works on every card.").from([
		[Upscaler.OFF, "Off"], [Upscaler.DLSS, "NVIDIA DLSS"], [Upscaler.FSR2, "AMD FSR 2"]])
	_add(&"upscale_quality", GRAPHICS, "video", "Upscaling quality", 1, "Native draws every pixel and only smooths edges; with DLSS that is called DLAA. Performance draws a quarter of them.").from([
		[0, "Native (DLAA)"], [1, "Quality"], [2, "Balanced"], [3, "Performance"]])
	_add(&"frame_generation", GRAPHICS, "video", "Frame Generation", false, "DLSS adds a picture between every two, so everything moves more smoothly. It does not react sooner. Keeps Reflex on and VSync off.")
	_add(&"sharpness", GRAPHICS, "video", "Sharpness", 0.9, "How crisp FSR 2 makes the picture. DLSS decides for itself.").between(0.0, 1.0, 0.05)
	_add(&"antialiasing", GRAPHICS, "graphics", "Smooth edges", 2, "Takes the stairs out of slanted lines. Upscaling does this by itself.").from([
		[0, "Off"], [1, "SMAA"], [2, "MSAA 2x"], [3, "MSAA 4x"], [4, "MSAA 8x"]])
	_add(&"shadows", GRAPHICS, "graphics", "Shadows", 2, "How soft and exact shadows are.").from([[0, "Low"], [1, "Medium"], [2, "High"], [3, "Best"]])
	_add(&"bounce", GRAPHICS, "graphics", "Bounced light", 2, "Light that comes back from walls and floor. The room gets much of its warmth from it, and it costs the most.").from([
		[0, "Off"], [1, "Low"], [2, "High"], [3, "Best"]])
	_add(&"corners", GRAPHICS, "graphics", "Shade in corners", 1, "Soft darkness where things meet. Full adds the light between them.").from([[0, "Off"], [1, "Simple"], [2, "Full"]])
	_add(&"reflections", GRAPHICS, "graphics", "Reflections", false, "Shiny surfaces show what is around them.")
	_add(&"haze", GRAPHICS, "graphics", "Haze", 2, "The air in the room, and the beams of light in it.").from([[0, "Off"], [1, "Low"], [2, "High"], [3, "Best"]])
	_add(&"smoke", GRAPHICS, "graphics", "Smoke and flames", 2, "How fine smoke, fire and certain other places are drawn.").from([[0, "Low"], [1, "Medium"], [2, "High"], [3, "Best"]])
	_add(&"mirror", GRAPHICS, "graphics", "Mirror", 2, "How sharp the person in the mirror is. Their opinions stay the same.").from([[0, "Soft"], [1, "Normal"], [2, "Sharp"]])

	_add(&"Master", SOUND, "audio", "Everything", 1.0, "The whole room at once.")
	_add(&"Music", SOUND, "audio", "Music", DEFAULT_VOLUME, "Records, the lute, and films on the magic lantern.")
	_add(&"Ambience", SOUND, "audio", "Ambience", DEFAULT_VOLUME, "Fire, wind, rain, and whatever lives outside.")
	_add(&"Effects", SOUND, "audio", "Effects", DEFAULT_VOLUME, "Everything you touch, pour, light or drop.")
	_add(&"Voices", SOUND, "audio", "Voices", DEFAULT_VOLUME, "Skull, toad, raven, mirror. The cat has no volume.")
	_add(&"output_device", SOUND, "audio", "Play through", DEFAULT_DEVICE, "Films on the magic lantern always use the standard device of Windows.").from(_list_devices(), true)
	_add(&"mute_away", SOUND, "audio", "Quiet in the background", false, "Silence while another window is in front.")

	_add(&"mouse_sensitivity", CONTROLS, "controls", "Mouse sensitivity", 1.0, "How fast you look around.").between(0.2, 3.0, 0.05, "%.2f", 1.0)
	_add(&"toggle_crouch", CONTROLS, "controls", "Toggle crouch", false, "Press once to crouch and again to stand up, instead of holding the key. Jumping also stands you up.")

	_add(&"text_size", COMFORT, "comfort", "Text size", 1.0, "Remarks, prompts, and what the others say.").between(0.8, 1.5, 0.05)
	_add(&"text_backing", COMFORT, "comfort", "Dark behind text", false, "Easier to read before snow and bright windows.")
	_add(&"head_bob", COMFORT, "comfort", "Head bob", true, "The view moves with your steps.")
	_add(&"head_sway", COMFORT, "comfort", "Head sway", 1.0, "How much beer and smoke move the view.")
	_add(&"flashing", COMFORT, "comfort", "Lightning flashes", 0.7, "How bright lightning is.")
	_add(&"trip_intensity", COMFORT, "comfort", "Trip intensity", 1.0, "The strength of everything a trip does.").between(0.2, 1.0, 0.05)
	_add(&"discord", COMFORT, "comfort", "Discord Rich Presence", true, "Friends there see that you are in the tower, where you sit, the hour and the weather. Never the code of the tower, nor what you smoke.")


func _add(key: StringName, tab: StringName, section: String, title: String, fallback: Variant, help: String) -> Setting:
	var setting: Setting = Setting.new(key, tab, section, title, fallback, help)
	all.append(setting)
	return setting


## What to assume when the file says nothing: older files knew only fullscreen or not, and
## only presets.
func _first_value(setting: Setting, file: ConfigFile) -> Variant:
	if setting.key == &"window_mode" and not file.get_value("video", "fullscreen", true):
		return WindowMode.WINDOW
	if setting.key in Graphics.DETAILS:
		return _values[setting.key]
	return setting.fallback


func _apply(key: StringName, is_new: bool) -> void:
	if key in BUSES:
		_apply_volume(key)
		return
	match key:
		&"window_mode", &"monitor", &"window_height":
			# On starting, the window already is as the project says.
			if is_new:
				_apply_window(key)
		&"vsync":
			if is_new:
				_apply_vsync()
		&"fps_limit", &"fps_away", &"reflex":
			if is_new:
				_apply_pace()
		&"upscaler", &"frame_generation":
			if is_new:
				_apply_vsync()
				_apply_pace()
		&"output_device":
			if is_new:
				var device: String = _values[&"output_device"]
				AudioServer.output_device = device if device in AudioServer.get_output_device_list() else DEFAULT_DEVICE
		&"mute_away":
			_apply_volume(&"Master")


func _apply_volume(bus: StringName) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(get_volume(bus) * get_volume(bus)))
	AudioServer.set_bus_mute(index, is_zero_approx(get_loudness(bus)))


func _is_hushed() -> bool:
	return _away and _values[&"mute_away"]


func _apply_pace() -> void:
	var limit: int = _values[&"fps_limit"]
	var away: int = _values[&"fps_away"]
	Graphics.apply_pace(away if _away and away > 0 and (limit == 0 or away < limit) else limit)


## Frame Generation decides itself when a picture is shown, so it cannot wait for the screen.
func _apply_vsync() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode: DisplayServer.VSyncMode = DisplayServer.VSYNC_DISABLED if Graphics.makes_frames() else _values[&"vsync"]
	if DisplayServer.window_get_vsync_mode() != mode:
		DisplayServer.window_set_vsync_mode(mode)


func _apply_window(key: StringName) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var window: Window = get_window()
	var mode: WindowMode = _values[&"window_mode"]
	var screen: int = _values[&"monitor"]
	if key == &"window_height" and mode != WindowMode.WINDOW:
		return
	if key == &"monitor" or mode == WindowMode.WINDOW:
		# A window that fills one screen cannot move to another.
		window.mode = Window.MODE_WINDOWED
	if screen >= 0 and screen < DisplayServer.get_screen_count():
		window.current_screen = screen
	match mode:
		WindowMode.FULLSCREEN:
			window.mode = Window.MODE_FULLSCREEN
		WindowMode.EXCLUSIVE:
			window.mode = Window.MODE_EXCLUSIVE_FULLSCREEN
		WindowMode.WINDOW:
			var height: int = _values[&"window_height"]
			var room: Vector2i = DisplayServer.screen_get_usable_rect(window.current_screen).size
			window.size = room * 3 / 4 if height == NORMAL_WINDOW else Vector2i(height * 16 / 9, height).min(room)
			window.move_to_center()


func _list_monitors() -> Array[Array]:
	var monitors: Array[Array] = [[-1, "Wherever it is"]]
	for index: int in DisplayServer.get_screen_count():
		var size: Vector2i = DisplayServer.screen_get_size(index)
		monitors.append([index, "Screen %d, %d x %d" % [index + 1, size.x, size.y]])
	return monitors


func _list_devices() -> Array[Array]:
	var devices: Array[Array] = []
	for device: String in AudioServer.get_output_device_list():
		devices.append([device, "Standard" if device == DEFAULT_DEVICE else device])
	return devices


func _load_keys(file: ConfigFile) -> void:
	for action: StringName in ACTIONS:
		var event: InputEvent = _decode(str(file.get_value(KEYS, action, "")))
		_set_events(action, [event] if event and can_bind(event) else _first_keys[action])
	changed.emit(KEYS)


func _set_events(action: StringName, events: Array) -> void:
	InputMap.action_erase_events(action)
	for event: InputEvent in events:
		InputMap.action_add_event(action, event)


func _keys_changed() -> void:
	changed.emit(KEYS)
	_queue_save()


## By its place on the keyboard, so it stays put when the language of the keyboard changes.
func _physical(key: InputEventKey) -> Key:
	return key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode


func _encode(event: InputEvent) -> String:
	var button: InputEventMouseButton = event as InputEventMouseButton
	if button:
		return "mouse %d" % button.button_index
	var key: InputEventKey = event as InputEventKey
	return "key %d" % _physical(key) if key else ""


func _decode(text: String) -> InputEvent:
	var parts: PackedStringArray = text.split(" ")
	if parts.size() != 2 or not parts[1].is_valid_int():
		return null
	if parts[0] == "mouse":
		var button: InputEventMouseButton = InputEventMouseButton.new()
		button.button_index = parts[1].to_int() as MouseButton
		return button
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = parts[1].to_int() as Key
	return key


func _queue_save() -> void:
	if _loading or _dirty:
		return
	_dirty = true
	await get_tree().create_timer(SAVE_DELAY).timeout
	if _dirty:
		_save()


func _save() -> void:
	_dirty = false
	var file: ConfigFile = ConfigFile.new()
	for setting: Setting in all:
		file.set_value(setting.section, setting.key, _values[setting.key])
	for action: StringName in ACTIONS:
		var code: String = _encode(InputMap.action_get_events(action)[0])
		if code != _encode(_first_keys[action][0]):
			file.set_value(KEYS, action, code)
	var error: Error = file.save(PATH)
	if error != OK:
		push_warning("Could not save settings: %s" % error_string(error))
