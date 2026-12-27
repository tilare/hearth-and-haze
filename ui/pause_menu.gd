class_name PauseMenu
extends CanvasLayer
## Pauses the game: a small first page, company, settings, and every key. With others in the
## tower nothing stops, and only the player stands still. Esc goes back one page,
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
@onready var _company_page: CompanyPage = %CompanyPage
@onready var _title: Label = %Title
@onready var _night: ColorRect = %Night
@onready var _goodbye: Label = %Goodbye


func _ready() -> void:
	hide()
	_resume.pressed.connect(set_open.bind(false))
	_quit.pressed.connect(_on_quit_pressed)
	(%OpenSettings as Button).pressed.connect(func() -> void: _show_page(_settings_page, _settings_page.back))
	(%OpenControls as Button).pressed.connect(func() -> void: _show_page(_controls_page, _controls_page.back))
	(%OpenCompany as Button).pressed.connect(func() -> void: _show_page(_company_page, _company_page.first_button()))
	_company_page.back.pressed.connect(func() -> void: _show_page(_main_page, %OpenCompany as Button))
	Party.changed.connect(_hold_the_room)
	_settings_page.back.pressed.connect(func() -> void: _show_page(_main_page, %OpenSettings as Button))
	_controls_page.back.pressed.connect(func() -> void: _show_page(_main_page, %OpenControls as Button))


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not _leaving:
		if visible and not _main_page.visible:
			_show_page(_main_page, _resume)
		else:
			set_open(not visible)
		get_viewport().set_input_as_handled()
	elif visible:
		# The room may be running behind this, and must not hear what is meant for the menu.
		get_viewport().set_input_as_handled()


## Alone the room stops. In company it cannot, so only the wizard does.
func _hold_the_room() -> void:
	var runs_on: bool = visible and Party.in_company()
	get_tree().paused = visible and not runs_on
	if runs_on != Party.in_menu:
		Events.menu_opened.emit(runs_on)
	_title.text = "Chilling, Together" if runs_on else "Chilling, Paused"


func set_open(open: bool) -> void:
	visible = open
	_hold_the_room()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
	if open:
		_describe_now()
		_show_page(_main_page, _resume)


func _show_page(page: Control, focus: Button) -> void:
	for other: Control in [_main_page, _company_page, _settings_page, _controls_page]:
		other.visible = other == page
	focus.grab_focus()


## What the room is up to, and how much of it is written down.
func _describe_now() -> void:
	var pictures: Array[CodexEntry] = Codex.pictures()
	var lines: String = "%s, %s" % [Climate.phase.title, Climate.weather.title.to_lower()]
	_now.text = "%s\n%d of %d pictures in the Grimoire" % [lines, pictures.filter(Codex.is_found).size(), pictures.size()]


func _on_quit_pressed() -> void:
	if _leaving:
		return
	_leaving = true
	Progress.save()
	Party.say_goodbye()
	_goodbye.text = GOODBYES.pick_random()
	_night.show()
	var night: Tween = create_tween()
	night.tween_property(_night, "modulate:a", 1.0, GOODBYE_SECONDS)
	night.tween_interval(GOODBYE_SECONDS)
	night.tween_callback(get_tree().quit)
