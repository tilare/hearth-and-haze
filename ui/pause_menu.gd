class_name PauseMenu
extends CanvasLayer
## Pauses the game: a small first page, settings, and every key. Esc goes back one page,
## and from the first page back to the room. Processes even while paused.

const GOODBYES: Array[String] = [
	"Good night.",
	"The fire will keep.",
	"The cat has it from here.",
	"Mind the step. All two hundred of them.",
]
const GOODBYE_SECONDS: float = 0.7

var _leaving: bool = false


@onready var _resume: Button = %Resume
@onready var _head_bob: CheckButton = %HeadBob
@onready var _quality: OptionButton = %Quality
@onready var _sensitivity: HSlider = %Sensitivity
@onready var _head_sway: HSlider = %HeadSway
@onready var _flashing: HSlider = %Flashing
@onready var _trip_intensity: HSlider = %TripIntensity
@onready var _quit: Button = %Quit
@onready var _fullscreen: CheckButton = %Fullscreen
@onready var _field_of_view: HSlider = %FieldOfView
@onready var _now: Label = %Now
@onready var _main_page: Control = %MainPage
@onready var _settings_page: Control = %SettingsPage
@onready var _controls_page: ControlsPage = %ControlsPage
@onready var _night: ColorRect = %Night
@onready var _goodbye: Label = %Goodbye


func _ready() -> void:
	hide()
	_resume.pressed.connect(set_open.bind(false))
	_head_bob.toggled.connect(func(on: bool) -> void: Settings.head_bob = on)
	_quality.item_selected.connect(func(index: int) -> void: Settings.quality = index as Settings.Quality)
	_quit.pressed.connect(_on_quit_pressed)
	(%OpenSettings as Button).pressed.connect(func() -> void: _show_page(_settings_page, %SettingsBack as Button))
	(%OpenControls as Button).pressed.connect(func() -> void: _show_page(_controls_page, _controls_page.back))
	(%SettingsBack as Button).pressed.connect(func() -> void: _show_page(_main_page, %OpenSettings as Button))
	_controls_page.back.pressed.connect(func() -> void: _show_page(_main_page, %OpenControls as Button))
	(%Defaults as Button).pressed.connect(func() -> void:
		Settings.reset()
		_load_values())
	_fullscreen.toggled.connect(func(on: bool) -> void: Settings.fullscreen = on)
	_field_of_view.value_changed.connect(func(value: float) -> void: Settings.field_of_view = value)
	_show_value(_field_of_view, "%d°", 1.0)

	_sensitivity.value_changed.connect(func(value: float) -> void: Settings.mouse_sensitivity = value)
	_show_value(_sensitivity, "%.2f", 1.0)
	_head_sway.value_changed.connect(func(value: float) -> void: Settings.head_sway = value)
	_show_value(_head_sway, "%d%%", 100.0)
	_flashing.value_changed.connect(func(value: float) -> void: Settings.flashing = value)
	_show_value(_flashing, "%d%%", 100.0)
	_trip_intensity.value_changed.connect(func(value: float) -> void: Settings.trip_intensity = value)
	_show_value(_trip_intensity, "%d%%", 100.0)
	for bus: StringName in Settings.BUSES:
		var slider: HSlider = _volume_slider(bus)
		slider.value_changed.connect(func(value: float) -> void: Settings.set_volume(bus, value))
		_show_value(slider, "%d%%", 100.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not _leaving:
		if visible and not _main_page.visible:
			_show_page(_main_page, _resume)
		else:
			set_open(not visible)
		get_viewport().set_input_as_handled()


func set_open(open: bool) -> void:
	if open:
		_load_values()
	visible = open
	get_tree().paused = open
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	if open:
		_describe_now()
		_show_page(_main_page, _resume)


func _show_page(page: Control, focus: Button) -> void:
	for other: Control in [_main_page, _settings_page, _controls_page]:
		other.visible = other == page
	focus.grab_focus()


## What the room is up to, and how much of it is written down.
func _describe_now() -> void:
	var found: int = Codex.entries.filter(Codex.is_found).size()
	var lines: String = "%s, %s" % [Climate.phase.title, Climate.weather.title.to_lower()]
	_now.text = "%s\n%d of %d things in the Grimoire" % [lines, found, Codex.entries.size()]


func _load_values() -> void:
	_head_bob.button_pressed = Settings.head_bob
	_fullscreen.button_pressed = Settings.fullscreen
	_field_of_view.value = Settings.field_of_view
	_quality.select(Settings.quality)
	_sensitivity.value = Settings.mouse_sensitivity
	_head_sway.value = Settings.head_sway
	_flashing.value = Settings.flashing
	_trip_intensity.value = Settings.trip_intensity
	for bus: StringName in Settings.BUSES:
		_volume_slider(bus).value = Settings.get_volume(bus)


func _volume_slider(bus: StringName) -> HSlider:
	return get_node("%" + bus) as HSlider


func _on_quit_pressed() -> void:
	if _leaving:
		return
	_leaving = true
	Progress.save()
	_goodbye.text = GOODBYES.pick_random()
	_night.show()
	var night: Tween = create_tween()
	night.tween_property(_night, "modulate:a", 1.0, GOODBYE_SECONDS)
	night.tween_interval(GOODBYE_SECONDS)
	night.tween_callback(get_tree().quit)


## Keeps the number beside a slider up to date.
func _show_value(slider: HSlider, format: String, factor: float) -> void:
	var label: Label = slider.get_parent().get_node("Value") as Label
	var update: Callable = func(value: float) -> void: label.text = format % snappedf(value * factor, 0.01)
	slider.value_changed.connect(update)
	update.call(slider.value)
