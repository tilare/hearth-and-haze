class_name DebugMenu
extends CanvasLayer
## Testing tools in one menu, opened with F1. The game keeps running behind it.
## Removes itself outside debug builds.

## The sections spread over as many columns as fit, and whatever is still too long scrolls.
const COLUMN_WIDTH: float = 240.0
const MARGIN: float = 24.0
const TIME_SPEEDS: Array[float] = [1.0, 20.0, 100.0]

@export var player: Player
@export var tricks: SmokeTricks
@export var weather_effects: WeatherEffects

const FORGET: String = "Forget everything"
const FORGET_SURE: String = "Really? Click once more"
const SURE_SECONDS: float = 4.0

var _forget: Button
var _time_speed: int = 0
var _sections: Array[VBoxContainer] = []

@onready var _panel: Control = %Panel
@onready var _columns: HBoxContainer = %Columns
@onready var _scroll: ScrollContainer = %Scroll


func _ready() -> void:
	_panel.hide()
	if not OS.is_debug_build():
		queue_free()
		return
	_build()
	_arrange()
	get_viewport().size_changed.connect(_arrange)


func _input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key and key.pressed and not key.echo and key.keycode == KEY_F1 and _is_allowed():
		set_open(not _panel.visible)
		get_viewport().set_input_as_handled()
	elif _panel.visible and event.is_action_pressed("pause"):
		set_open(false)
		get_viewport().set_input_as_handled()


## Not over the pause menu, and not in somebody else's tower.
func _is_allowed() -> bool:
	return _panel.visible or not (get_tree().paused or Party.is_visiting() or Party.in_menu)


func set_open(open: bool) -> void:
	_panel.visible = open
	if open:
		_arrange()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED


## Also used by tests: presses the button with this text.
func press(text: String) -> void:
	for node: Node in _columns.find_children("*", "Button", true, false):
		if (node as Button).text == text:
			(node as Button).pressed.emit()
			return
	push_warning("No debug button called %s" % text)


func _build() -> void:
	_add_section("General")
	_add_button("Show fps", func() -> void: Settings.show_fps = not Settings.show_fps)
	_add_button("Switch quality", _switch_quality)
	_add_button("Reset position", func() -> void: player.respawn())
	_add_button("Finish slow changes", func() -> void: Events.slow_changes_skipped.emit())
	_add_button("Take screenshot", _screenshot)
	_forget = _add_button(FORGET, _forget_everything)
	_add_section("Smoke")
	_add_button("Unlock all shapes", func() -> void: tricks.unlock_all())
	_add_button("Forget all shapes", func() -> void: tricks.forget_all())
	_add_section("Buzz")
	_add_button("Add beer buzz", func() -> void: Events.buzz_added.emit(&"beer", 0.4))
	_add_button("Add joint buzz", func() -> void: Events.buzz_added.emit(&"joint", 0.4))
	_add_button("Sober up", func() -> void: Events.sober_requested.emit())

	_add_section("Grimoire")
	_add_button("Find everything", Codex.reveal_all)
	_add_button("Save now", Progress.save)

	_add_section("Trips")
	for trip: TripData in Trips.all:
		_add_button(trip.title, Trips.begin.bind(trip))
	_add_button("Next trip stage", Trips.skip_stage)
	_add_button("Next wave of the trip", Trips.hurry_wave)
	_add_button("Bring the venom", func() -> void: Events.venom_given.emit(player.global_position))

	_add_section("Characters")
	_add_button("Call the raven", func() -> void: get_tree().call_group(RavenPerch.GROUP, "call_raven"))
	_add_button("Forget letters and trinkets", _forget_post)

	_add_section("Passers-by")
	_add_button("Send the dragon", func() -> void: get_tree().call_group(PassersBy.GROUP, "send", PassersBy.DRAGON))
	_add_button("Send the witch", func() -> void: get_tree().call_group(PassersBy.GROUP, "send", PassersBy.WITCH))
	_add_button("Fireworks over the village", func() -> void: get_tree().call_group(Fireworks.GROUP, "start"))
	_add_button("Send the train", func() -> void: get_tree().call_group(Railway.GROUP, "send"))
	_add_button("Go to the club", func() -> void: get_tree().call_group(MouseClub.GROUP, "bring", player))
	_add_button("Next song in the club", func() -> void: get_tree().call_group(MouseClub.GROUP, "ask_for_next"))
	_add_button("Conga line", func() -> void: get_tree().call_group(MouseClub.GROUP, "call_up", ClubCrowd.Event.CONGA))
	_add_button("Wave through the club", func() -> void: get_tree().call_group(MouseClub.GROUP, "call_up", ClubCrowd.Event.WAVE))
	_add_button("Crowd-surfing", func() -> void: get_tree().call_group(MouseClub.GROUP, "call_up", ClubCrowd.Event.SURF))
	_add_button("Fog in the club", func() -> void: get_tree().call_group(MouseClub.GROUP, "play_with", &"fog"))
	_add_button("Confetti in the club", func() -> void: get_tree().call_group(MouseClub.GROUP, "play_with", &"paper"))
	_add_button("Circle around you", func() -> void: get_tree().call_group(MouseClub.GROUP, "call_up", ClubCrowd.Event.CIRCLE))
	_add_button("Fill the dome over the tub", func() -> void: get_tree().call_group(TubDome.DOME_GROUP, "fill"))
	_add_button("Stir the egg", func() -> void: get_tree().call_group(MysteriousEgg.GROUP, "stir"))

	_add_section("Fishing")
	_add_button("Something bites", func() -> void: get_tree().call_group(FishingRod.GROUP, "bite"))
	_add_button("Next catch is a fish", func() -> void: get_tree().call_group(FishingRod.GROUP, "make_next_a_fish"))
	_add_button("Add all fish", func() -> void: get_tree().call_group(Aquarium.GROUP, "fill"))

	_add_section("Melodies and stars")
	for file: String in ResourceLoader.list_directory(Lute.MELODIES_DIR):
		var melody: MelodyData = load(Lute.MELODIES_DIR.path_join(file)) as MelodyData
		_add_button(melody.title, func() -> void: Events.melody_played.emit(melody))
	_add_button("Reveal the constellations", func() -> void: get_tree().call_group(StarDome.GROUP, "reveal_all"))
	_add_button("Forget the constellations", func() -> void: get_tree().call_group(StarDome.GROUP, "forget_all"))

	_add_section("Time of day")
	for time: TimePhase in Climate.times:
		_add_button(time.title, Climate.sweep_to.bind(time))
	_add_button("Time speed: 1x", _switch_time_speed)
	_add_section("Weather")
	for weather: WeatherData in Climate.weathers:
		_add_button(weather.title, _set_weather.bind(weather))
	_add_button("Strike lightning", func() -> void: weather_effects.strike())


## Puts the sections into columns, each into the shortest one so far, and keeps the panel
## inside the window.
func _arrange() -> void:
	var space: Vector2 = get_viewport().get_visible_rect().size - Vector2.ONE * MARGIN * 2.0
	var frame: Vector2 = _panel.get_theme_stylebox(&"panel").get_minimum_size()
	var gap: float = _columns.get_theme_constant(&"separation")
	var bar: float = _scroll.get_v_scroll_bar().get_combined_minimum_size().x
	var width: float = COLUMN_WIDTH
	for section: VBoxContainer in _sections:
		width = maxf(width, section.get_combined_minimum_size().x)
	var count: int = clampi(int((space.x - frame.x - bar + gap) / (width + gap)), 1, _sections.size())
	for section: VBoxContainer in _sections:
		if section.get_parent():
			section.get_parent().remove_child(section)
	for column: Node in _columns.get_children():
		_columns.remove_child(column)
		column.queue_free()
	var heights: PackedFloat32Array = []
	for i: int in count:
		var column: VBoxContainer = VBoxContainer.new()
		column.custom_minimum_size.x = width
		column.add_theme_constant_override(&"separation", 12)
		_columns.add_child(column)
		heights.append(0.0)
	for section: VBoxContainer in _sections:
		var shortest: int = 0
		for i: int in count:
			if heights[i] < heights[shortest]:
				shortest = i
		_columns.get_child(shortest).add_child(section)
		heights[shortest] += section.get_combined_minimum_size().y + 12.0
	var wanted: Vector2 = _columns.get_combined_minimum_size()
	var room: float = space.y - (_panel.get_combined_minimum_size().y - _scroll.get_combined_minimum_size().y)
	_scroll.custom_minimum_size = Vector2(wanted.x + (bar if wanted.y > room else 0.0), minf(wanted.y, room))
	_panel.reset_size()


func _add_section(title: String) -> void:
	_sections.append(VBoxContainer.new())
	var label: Label = Label.new()
	label.text = title
	label.theme_type_variation = &"SectionLabel"
	_sections.back().add_child(label)


func _add_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(action)
	_sections.back().add_child(button)
	return button


## Tower, save and Grimoire, all of it. Settings stay.
func _forget_everything() -> void:
	if Party.stage != Party.Stage.ALONE:
		Events.remarked.emit("Not while the tower is open to others. Close it first.")
	elif _forget.text == FORGET:
		_forget.text = FORGET_SURE
		get_tree().create_timer(SURE_SECONDS).timeout.connect(_forget.set_text.bind(FORGET))
	else:
		set_open(false)
		Party.start_anew()


## The shelf shows it after a restart.
func _forget_post() -> void:
	for letter: LetterData in RavenPost.letters():
		Progress.forget(letter.progress_id())
	for trinket: TrinketData in RavenPost.trinkets():
		Progress.forget(trinket.progress_id())
	Events.remarked.emit("The raven will deliver everything again. Restart to clear the shelf.")


func _switch_quality() -> void:
	var is_high: bool = Settings.quality == Settings.Quality.HIGH
	Settings.quality = Settings.Quality.MAX_BEAUTY if is_high else Settings.Quality.HIGH
	Events.remarked.emit("Quality: %s" % ("Max Beauty" if is_high else "High"))


func _switch_time_speed() -> void:
	var old: String = "Time speed: %dx" % int(TIME_SPEEDS[_time_speed])
	_time_speed = (_time_speed + 1) % TIME_SPEEDS.size()
	Climate.speed = TIME_SPEEDS[_time_speed]
	for node: Node in _columns.find_children("*", "Button", true, false):
		if (node as Button).text == old:
			(node as Button).text = "Time speed: %dx" % int(Climate.speed)


## Night-only weather brings the night with it.
func _set_weather(weather: WeatherData) -> void:
	if weather.night_only:
		Climate.sweep_to(Climate.find_time(Climate.NIGHT))
	Climate.set_weather(weather)


func _screenshot() -> void:
	_panel.hide()
	await RenderingServer.frame_post_draw
	var stamp: String = Time.get_datetime_string_from_system().replace(":", "-")
	var path: String = "user://screenshot_%s.png" % stamp
	var error: Error = get_viewport().get_texture().get_image().save_png(path)
	_panel.show()
	var text: String = ProjectSettings.globalize_path(path) if error == OK else error_string(error)
	Events.remarked.emit("Screenshot: %s" % text)
