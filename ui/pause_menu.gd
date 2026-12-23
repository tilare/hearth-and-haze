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
@onready var _quit: Button = %Quit
@onready var _now: Label = %Now
@onready var _main_page: Control = %MainPage
@onready var _settings_page: SettingsPage = %SettingsPage
@onready var _controls_page: ControlsPage = %ControlsPage
@onready var _night: ColorRect = %Night
@onready var _goodbye: Label = %Goodbye


func _ready() -> void:
	hide()
	_resume.pressed.connect(set_open.bind(false))
	_quit.pressed.connect(_on_quit_pressed)
	(%OpenSettings as Button).pressed.connect(func() -> void: _show_page(_settings_page, _settings_page.back))
	(%OpenControls as Button).pressed.connect(func() -> void: _show_page(_controls_page, _controls_page.back))
	_settings_page.back.pressed.connect(func() -> void: _show_page(_main_page, %OpenSettings as Button))
	_controls_page.back.pressed.connect(func() -> void: _show_page(_main_page, %OpenControls as Button))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not _leaving:
		if visible and not _main_page.visible:
			_show_page(_main_page, _resume)
		else:
			set_open(not visible)
		get_viewport().set_input_as_handled()


func set_open(open: bool) -> void:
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
