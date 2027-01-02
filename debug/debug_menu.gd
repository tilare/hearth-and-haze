class_name DebugMenu
extends CanvasLayer
## Testing tools in one menu, opened with F1. The game keeps running behind it.
## Removes itself outside debug builds.

## The sections spread over as many columns as fit, and whatever is still too long scrolls.
const COLUMN_WIDTH: float = 200.0
const SECTION_GAP: int = 14
const BUTTON_SIZE: int = 18
const HEADING_SIZE: int = 25
const MARGIN: float = 24.0
const TIME_SPEEDS: Array[float] = [1.0, 20.0, 100.0]

@export var player: Player
@export var tricks: SmokeTricks
@export var weather_effects: WeatherEffects

const SURE: String = "Really? Click once more"
const SURE_SECONDS: float = 4.0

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
	_add_section("Game")
	_add_button("Show fps", func() -> void: Settings.show_fps = not Settings.show_fps)
	_add_button("Switch quality", _switch_quality)
	_add_button("Reset position", func() -> void: player.respawn())
	_add_button("Finish slow changes", func() -> void: Events.slow_changes_skipped.emit())
	_add_button("Take screenshot", _screenshot)
	_add_button("Save now", Progress.save)

	_add_section("Time of day")
	for time: TimePhase in Climate.times:
		_add_button(time.title, Climate.sweep_to.bind(time))
	_add_button("Time speed: 1x", _switch_time_speed)

	_add_section("Weather")
	for weather: WeatherData in Climate.weathers:
		_add_button(weather.title, _set_weather.bind(weather))
	_add_button("Strike lightning", func() -> void: weather_effects.strike())

	_add_section("Moon")
	_add_button("Next night", _show_night.bind(Moon.Kind.PLAIN))
	_add_button("Harvest moon", _show_night.bind(Moon.Kind.HARVEST))
	_add_button("Eclipse, from the start", _show_night.bind(Moon.Kind.ECLIPSE))
	_add_button("Blue moon", _show_night.bind(Moon.Kind.BLUE))

	_add_section("Thunderstorm")
	_add_button("It gathers", _show_storm.bind(0.0))
	_add_button("Its front", _show_storm.bind(Storm.FRONT.x))
	_add_button("It rages", _show_storm.bind(Storm.FULL))
	_add_button("It leaves", _show_storm.bind(Storm.LEAVES))
	_add_button("Strike the tower", func() -> void: weather_effects.strike_tower())
	_add_section("Aurora")
	_add_button("An outburst", _show_aurora)

	_add_section("Sun")
	_add_button("Solar eclipse, from the start", _show_day.bind(Sun.ECLIPSE_EVERY, Sun.ECLIPSE_DAY, Sun.ECLIPSE_HOURS.x))
	_add_button("Green flash, a minute before", _show_day.bind(Sun.FLASH_EVERY, Sun.FLASH_DAY, 0.545))
	_add_button("Sundogs over snow", func() -> void:
		_show_day(1, 0, 0.12)
		Climate.snow_cover = 1.0)

	_add_section("Over the valley")
	_add_button("Send the dragon", _call.bind(PassersBy.GROUP, &"send", [PassersBy.DRAGON]))
	_add_button("Send the witch", _call.bind(PassersBy.GROUP, &"send", [PassersBy.WITCH]))
	_add_button("Whale of stars (Star Tincture)", _call_on.bind(StarWhale.TINCTURE, StarWhale.GROUP, &"call_now"))
	_add_button("Fireworks over the village", _call.bind(Fireworks.GROUP, &"start"))

	_add_section("In the tower")
	_add_button("The great tree (Wisecaps)", _call_on.bind(Trips.SHRINKING, GreatTree.GROUP, &"call_now"))
	_add_button("Small, or large again (Wisecaps)", _change_size)
	_add_button("Call the raven", _call.bind(RavenPerch.GROUP, &"call_raven"))
	_add_button("Send the train", _call.bind(Railway.GROUP, &"send"))
	_add_button("Stir the egg", _call.bind(MysteriousEgg.GROUP, &"stir"))
	_add_button("Fill the dome over the tub", _call.bind(TubDome.DOME_GROUP, &"fill"))

	_add_section("Fishing")
	_add_button("Something bites", _call.bind(FishingRod.GROUP, &"bite"))
	_add_button("Next catch is a fish", _call.bind(FishingRod.GROUP, &"make_next_a_fish"))

	_add_section("Buzz")
	_add_button("Add beer buzz", func() -> void: Events.buzz_added.emit(&"beer", 0.4))
	_add_button("Add joint buzz", func() -> void: Events.buzz_added.emit(&"joint", 0.4))
	_add_button("Sober up", func() -> void: Events.sober_requested.emit())

	_add_section("Trips")
	for trip: TripData in Trips.all:
		_add_button(trip.title, Trips.begin.bind(trip))
	_add_button("Next trip stage", Trips.skip_stage)
	_add_button("Next wave of the trip", Trips.hurry_wave)
	_add_button("Bring the venom", func() -> void: Events.venom_given.emit(player.global_position))

	_add_section("Melodies")
	for file: String in ResourceLoader.list_directory(Lute.MELODIES_DIR):
		var melody: MelodyData = load(Lute.MELODIES_DIR.path_join(file)) as MelodyData
		_add_button(melody.title, func() -> void: Events.melody_played.emit(melody))

	_add_section("Club")
	_add_button("Go to the club", _call.bind(MouseClub.GROUP, &"bring", [player]))
	_add_button("Next song in the club", _call.bind(MouseClub.GROUP, &"ask_for_next"))
	_add_button("Conga line", _call.bind(MouseClub.GROUP, &"call_up", [ClubCrowd.Event.CONGA]))
	_add_button("Wave through the club", _call.bind(MouseClub.GROUP, &"call_up", [ClubCrowd.Event.WAVE]))
	_add_button("Crowd-surfing", _call.bind(MouseClub.GROUP, &"call_up", [ClubCrowd.Event.SURF]))
	_add_button("Circle around you", _call.bind(MouseClub.GROUP, &"call_up", [ClubCrowd.Event.CIRCLE]))
	_add_button("Fog in the club", _call.bind(MouseClub.GROUP, &"play_with", [&"fog"]))
	_add_button("Confetti in the club", _call.bind(MouseClub.GROUP, &"play_with", [&"paper"]))

	_add_section("Unlock")
	_add_button("Fill the Grimoire", Codex.reveal_all)
	_add_button("Unlock all shapes", func() -> void: tricks.unlock_all())
	_add_button("Reveal the constellations", _call.bind(StarDome.GROUP, &"reveal_all"))
	_add_button("Add all letters and trinkets", _call.bind(TrinketShelf.GROUP, &"fill"))
	_add_button("Add all fish", _call.bind(Aquarium.GROUP, &"fill"))
	_add_button("Add all fishing collectibles", _call.bind(FishingSpot.GROUP, &"add_keepsakes"))

	_add_section("Start over")
	_add_careful_button("Reset the Grimoire", _reset_grimoire)
	_add_careful_button("Forget all shapes", func() -> void: tricks.forget_all())
	_add_careful_button("Forget the constellations", _call.bind(StarDome.GROUP, &"forget_all"))
	_add_careful_button("Forget letters and trinkets", _call.bind(TrinketShelf.GROUP, &"empty"))
	_add_careful_button("Remove all fish", _call.bind(Aquarium.GROUP, &"empty"))
	_add_careful_button("Forget everything", _forget_everything, _why_not_forget)


## Puts the sections into columns, from top to bottom and in their order, so that what belongs
## together stays together. As few columns as it takes without scrolling, or as many as fit.
func _arrange() -> void:
	var space: Vector2 = get_viewport().get_visible_rect().size - Vector2.ONE * MARGIN * 2.0
	var frame: Vector2 = _panel.get_theme_stylebox(&"panel").get_minimum_size()
	var gap: float = _columns.get_theme_constant(&"separation")
	var bar: float = _scroll.get_v_scroll_bar().get_combined_minimum_size().x
	var room: float = space.y - (_panel.get_combined_minimum_size().y - _scroll.get_combined_minimum_size().y)
	var width: float = COLUMN_WIDTH
	var heights: PackedFloat32Array = []
	for section: VBoxContainer in _sections:
		var least: Vector2 = section.get_combined_minimum_size()
		width = maxf(width, least.x)
		heights.append(least.y)
	var most: int = clampi(int((space.x - frame.x - bar + gap) / (width + gap)), 1, _sections.size())
	var places: PackedInt32Array = _share_out(heights, most)
	for count: int in range(1, most):
		var fewer: PackedInt32Array = _share_out(heights, count)
		if _tallest(heights, fewer) <= room:
			places = fewer
			break
	for section: VBoxContainer in _sections:
		if section.get_parent():
			section.get_parent().remove_child(section)
	for column: Node in _columns.get_children():
		_columns.remove_child(column)
		column.queue_free()
	for index: int in _sections.size():
		while _columns.get_child_count() <= places[index]:
			var column: VBoxContainer = VBoxContainer.new()
			column.custom_minimum_size.x = width
			column.add_theme_constant_override(&"separation", SECTION_GAP)
			_columns.add_child(column)
		_columns.get_child(places[index]).add_child(_sections[index])
	var wanted: Vector2 = _columns.get_combined_minimum_size()
	_scroll.custom_minimum_size = Vector2(wanted.x + (bar if wanted.y > room else 0.0), minf(wanted.y, room))
	_panel.reset_size()


## The column of each section, so that the tallest of `count` columns is as short as possible.
func _share_out(heights: PackedFloat32Array, count: int) -> PackedInt32Array:
	var limit: float = 0.0
	for height: float in heights:
		limit = maxf(limit, height)
	while true:
		var places: PackedInt32Array = []
		var column: int = 0
		var filled: float = 0.0
		for height: float in heights:
			if filled > 0.0 and filled + SECTION_GAP + height > limit:
				column += 1
				filled = 0.0
			filled += height + (SECTION_GAP if filled > 0.0 else 0)
			places.append(column)
		if column < count:
			return places
		limit += 10.0
	return []


func _tallest(heights: PackedFloat32Array, places: PackedInt32Array) -> float:
	var sums: Dictionary[int, float] = {}
	for index: int in heights.size():
		var column: int = places[index]
		sums[column] = sums[column] + SECTION_GAP + heights[index] if sums.has(column) else heights[index]
	return sums.values().max()


func _add_section(title: String) -> void:
	_sections.append(VBoxContainer.new())
	var label: Label = Label.new()
	label.text = title
	label.theme_type_variation = &"SectionLabel"
	label.add_theme_font_size_override(&"font_size", HEADING_SIZE)
	_sections.back().add_child(label)


func _add_button(text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override(&"font_size", BUTTON_SIZE)
	if action.is_valid():
		button.pressed.connect(action)
	_sections.back().add_child(button)
	return button


## For what cannot be taken back: only the second click does it. `refusal` may say why not now.
func _add_careful_button(text: String, action: Callable, refusal: Callable = Callable()) -> void:
	var button: Button = _add_button(text, Callable())
	button.pressed.connect(func() -> void:
		var why: String = refusal.call() if refusal.is_valid() else ""
		if why:
			Events.remarked.emit(why)
		elif button.text == text:
			button.text = SURE
			get_tree().create_timer(SURE_SECONDS).timeout.connect(button.set_text.bind(text))
		else:
			button.text = text
			action.call())


func _call(group: StringName, method: StringName, args: Array = []) -> void:
	for node: Node in get_tree().get_nodes_in_group(group):
		node.callv(method, args)


## The shapes go too: four pictures only ask whether they are known, and would be back at once.
func _reset_grimoire() -> void:
	tricks.forget_all()
	Codex.forget_all()


## Tower, save and Grimoire, all of it. Settings stay.
func _forget_everything() -> void:
	set_open(false)
	Party.start_anew()


func _why_not_forget() -> String:
	return "" if Party.stage == Party.Stage.ALONE else "Not while the tower is open to others. Close it first."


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


## Goes to the next night with such a moon, at once and under a clear sky.
func _show_night(kind: Moon.Kind) -> void:
	if kind == Moon.Kind.PLAIN:
		Climate.nights += 1
	else:
		Climate.nights = Moon.next_night(kind, Climate.nights + 1)
	Climate.clock = Moon.ECLIPSE_HOURS.x if kind == Moon.Kind.ECLIPSE else Climate.find_time(Climate.NIGHT).center
	Climate.set_weather(Climate.weathers[0])


## Brings the night and the northern lights, and wakes them.
## The thunderstorm from this second of its life.
func _show_storm(age: float) -> void:
	_set_weather(Climate.find_weather(Storm.ID))
	Climate.storm.age = age


func _show_aurora() -> void:
	_set_weather(Climate.find_weather(&"aurora"))
	(get_tree().get_first_node_in_group(&"room_environment") as RoomEnvironment).aurora.call_up()


## Goes to the next day that has this place in the turn of `every`, at once and under a clear sky.
func _show_day(every: int, which: int, clock: float) -> void:
	Climate.nights = Sun.next_day(every, which, Climate.nights + 1)
	Climate.clock = clock
	Climate.set_weather(Climate.weathers[0])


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


## Takes Star Tincture first if need be, for nobody else can see it.
## Begins a trip if it is not on, and calls what belongs to its peak.
func _call_on(id: StringName, group: StringName, method: StringName) -> void:
	_begin_peak(id)
	_call(group, method)


func _begin_peak(id: StringName) -> void:
	if not Trips.current or Trips.current.id != id:
		for trip: TripData in Trips.all:
			if trip.id == id:
				Trips.begin(trip)
	while Trips.stage == Trips.Stage.BUILD:
		Trips.skip_stage()


func _change_size() -> void:
	if not Trips.small:
		_begin_peak(Trips.SHRINKING)
	Trips.small = not Trips.small
