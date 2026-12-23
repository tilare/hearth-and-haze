extends Node
## Player preferences, saved to user://settings.cfg shortly after a change.

signal quality_changed

enum Quality { HIGH, MAX_BEAUTY }

const PATH: String = "user://settings.cfg"
const SAVE_DELAY: float = 0.5
const DEFAULT_VOLUME: float = 0.8
## Volume sliders, one per audio bus.
const BUSES: Array[StringName] = [&"Master", &"Music", &"Ambience", &"Effects", &"Voices"]

var head_bob: bool = true:
	set(value):
		head_bob = value
		_queue_save()
var mouse_sensitivity: float = 1.0:
	set(value):
		mouse_sensitivity = clampf(value, 0.1, 4.0)
		_queue_save()
## Strength of the buzz's head sway, from 0 (off) to 1.
var head_sway: float = 1.0:
	set(value):
		head_sway = clampf(value, 0.0, 1.0)
		_queue_save()
## Brightness of lightning and other flashes, from 0 (none) to 1.
var flashing: float = 0.7:
	set(value):
		flashing = clampf(value, 0.0, 1.0)
		_queue_save()
## Strength of every trip effect, from faint to full.
var trip_intensity: float = 1.0:
	set(value):
		trip_intensity = clampf(value, 0.2, 1.0)
		_queue_save()
## Width of the view in degrees, before seats and lenses change it.
var field_of_view: float = 75.0:
	set(value):
		field_of_view = clampf(value, 60.0, 95.0)
		_queue_save()
## The whole screen, or a window.
var fullscreen: bool = true:
	set(value):
		if fullscreen != value:
			fullscreen = value
			_apply_window()
		_queue_save()
var quality: Quality = Quality.HIGH:
	set(value):
		quality = value
		quality_changed.emit()
		_queue_save()

var _volumes: Dictionary[StringName, float] = {}
var _loading: bool = false
var _dirty: bool = false


func _ready() -> void:
	var file: ConfigFile = ConfigFile.new()
	# A missing file is fine: every value below has a default.
	file.load(PATH)
	_loading = true
	head_bob = bool(file.get_value("comfort", "head_bob", true))
	head_sway = float(file.get_value("comfort", "head_sway", 1.0))
	flashing = float(file.get_value("comfort", "flashing", 0.7))
	trip_intensity = float(file.get_value("comfort", "trip_intensity", 1.0))
	mouse_sensitivity = float(file.get_value("controls", "mouse_sensitivity", 1.0))
	field_of_view = float(file.get_value("video", "field_of_view", 75.0))
	fullscreen = bool(file.get_value("video", "fullscreen", true))
	quality = clampi(int(file.get_value("video", "quality", Quality.HIGH)), 0, Quality.size() - 1) as Quality
	for bus: StringName in BUSES:
		var fallback: float = 1.0 if bus == &"Master" else DEFAULT_VOLUME
		set_volume(bus, float(file.get_value("audio", bus, fallback)))
	_loading = false


func _exit_tree() -> void:
	if _dirty:
		_save()


func get_volume(bus: StringName) -> float:
	return _volumes[bus]


## What a slider does to the sound itself. Squared, so it feels even to the ear.
func get_loudness(bus: StringName) -> float:
	return _volumes[bus] * _volumes[bus]


## Volume runs from 0 (silent) to 1 (full).
func set_volume(bus: StringName, volume: float) -> void:
	_volumes[bus] = clampf(volume, 0.0, 1.0)
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, linear_to_db(get_loudness(bus)))
	AudioServer.set_bus_mute(index, is_zero_approx(_volumes[bus]))
	_queue_save()


## Everything as it was on the first day.
func reset() -> void:
	head_bob = true
	head_sway = 1.0
	flashing = 0.7
	trip_intensity = 1.0
	mouse_sensitivity = 1.0
	field_of_view = 75.0
	fullscreen = true
	quality = Quality.HIGH
	for bus: StringName in BUSES:
		set_volume(bus, 1.0 if bus == &"Master" else DEFAULT_VOLUME)


func _apply_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var window: Window = get_window()
	window.mode = Window.MODE_FULLSCREEN if fullscreen else Window.MODE_WINDOWED
	if not fullscreen:
		window.size = DisplayServer.screen_get_size(window.current_screen) * 3 / 4
		window.move_to_center()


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
	file.set_value("comfort", "head_bob", head_bob)
	file.set_value("comfort", "head_sway", head_sway)
	file.set_value("comfort", "flashing", flashing)
	file.set_value("comfort", "trip_intensity", trip_intensity)
	file.set_value("controls", "mouse_sensitivity", mouse_sensitivity)
	file.set_value("video", "quality", quality)
	file.set_value("video", "field_of_view", field_of_view)
	file.set_value("video", "fullscreen", fullscreen)
	for bus: StringName in BUSES:
		file.set_value("audio", bus, _volumes[bus])
	var error: Error = file.save(PATH)
	if error != OK:
		push_warning("Could not save settings: %s" % error_string(error))
