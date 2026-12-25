class_name Railway
extends Node3D
## The train of the high shelf. It starts at the small house, goes into the skirting board, along
## the shelf and through a book, comes out on the mantel across the room, and returns under the
## floor, always a little later than it should. Whoever is as small as its driver can ride.
##
## The rails are six stretches: 0 the station, 2 the shelf and 4 the mantel are in the room, and
## 1, 3 and 5 below it. From one to the next the train jumps, in the dark inside the wall, where
## neither a rider nor anybody else can notice.

enum Stage { WAITING, ROLLING }

const GROUP: StringName = &"railway"
const BUTTONS_KEY: String = "train_buttons"
const STATE: StringName = &"train"
const STATION: int = 0

## Meters a second in the room and below it, and below it when somebody is waiting for the train.
const SPEED: float = 0.34
const SPEED_BELOW: float = 0.50
const SPEED_HURRY: float = 4.0
const PULL: float = 0.16
const BRAKE: float = 0.22
const BRAKE_HARD: float = 0.9
## From the middle of the engine to the front of the train and to its end.
const NOSE: float = 0.10
const TAIL: float = 0.56
## How far past the holes the train is out of sight, and how much rail there is below the floor
## at either end that no rider ever sees.
const HIDDEN: float = 0.10
const BELOW_FROM: float = 0.62
const BELOW_TO: float = 0.16
## The engine stops this far past the middle of the platform, so that the coaches stand before it.
const STOPS_AT: float = 0.215

## Seconds at the station: with nobody around, and as soon as somebody has sat down.
const PAUSE: Vector2 = Vector2(40.0, 110.0)
const PAUSE_ABOARD: float = 4.5
const PAUSE_LEAST: float = 9.0
## A small wizard this close to the station is waited for.
const WAITS_WITHIN: float = 1.4
const WAITS_AT_MOST: float = 60.0
## From here on somebody counts as small enough: how much of the caps, and how tall the eyes.
const SMALL_ENOUGH: float = 0.75
const SMALL_EYES: float = 0.45
## Whoever stands on the rails this far ahead stops the train.
const LOOKS_AHEAD: float = 0.32
const LOOK_SPAN: float = 0.11
const MOST_BUTTONS: int = 14
const SMOKE_FROM: float = 0.04
const LIGHT_FROM: float = 0.5

const LINES_AWAY: Array[String] = [
	"The signal drops. Somewhere behind the wall a very small whistle answers. It is on its way.",
	"The signal drops. The timetable says it was here a minute ago. The timetable is an optimist.",
	"The signal drops. From under the floor comes the sound of somebody hurrying responsibly.",
]
const LINES_LEAVE: Array[String] = [
	"The driver checks a very small watch, nods, and is late.",
	"The train leaves for the Upper Shelf, calling at the Dark, Hearth End and more of the Dark.",
	"A whistle. The house shuts its window against the smoke, as every time.",
]
const LINES_BLOCKED: Array[String] = [
	"The train stops short. The driver looks at a very small watch, and then at you.",
	"Somebody is standing on the line. It is you.",
]
const TOO_LARGE: String = "This would end badly for the coach. Perhaps somebody the size of a mouse."
const NOT_HERE: String = "In the dark, between two walls, is no place to get off."
const NOT_WHILE_GROWN: String = "The caps are wearing off. On the train this has to wait: there are rules. You will grow at the station."
const END_OF_LINE: String = "End of the line for passengers of that size."
const HOP_LINE: String = "You step off into the air. Small wizards fall slowly. It is a long way."

## One row of points for every stretch, a centimeter apart.
@export var stretches: Array[PackedVector3Array] = []
## Where, in meters, stretches 0, 2 and 4 come out of the wall and go back into it.
@export var holes: PackedVector2Array = []
@export var cars: Array[RailCar] = []
@export var seats: Array[Seat] = []
@export var freight: Array[Node3D] = []

var stage: Stage = Stage.WAITING
var stretch: int = STATION
## How far along it the middle of the engine is, in meters.
var along: float = 0.0
var speed: float = 0.0
var buttons: int = 0

var _pause: float = 20.0
var _waited: float = 0.0
var _load: int = 0
## Somebody called it, so it does not dawdle below the floor.
var _is_called: bool = false
var _blocked_for: float = 0.0
var _behind: float = 0.0
var _arm_raised: float = 0.0
## Whether the player has been aboard since the train left the station.
var _whole_lap: bool = false
var _said: int = 0

@onready var _signal: Interactable = %Signal
@onready var _arm: Node3D = %SignalArm
@onready var _below: Node3D = %Below
@onready var _halls: Array[Node] = %Halls.get_children()
@onready var _button_pile: Array[Node] = %Buttons.get_children()
@onready var _lamp: OmniLight3D = %Lamp
@onready var _smoke: GPUParticles3D = %Smoke
@onready var _run_sound: AudioStreamPlayer3D = %RunSound
@onready var _whistle: AudioStreamPlayer3D = %Whistle
@onready var _steam_sound: AudioStreamPlayer3D = %SteamSound
@onready var _lever_sound: AudioStreamPlayer3D = %LeverSound
@onready var _run_loudness: float = _run_sound.volume_db


func _ready() -> void:
	add_to_group(GROUP)
	buttons = clampi(int(Progress.recall(BUTTONS_KEY, 0)), 0, MOST_BUTTONS)
	Progress.saving.connect(func() -> void: Progress.remember(BUTTONS_KEY, buttons))
	Party.room.share(self, {&"leave": [], &"call": [], &"load": [TYPE_INT], &"arrive": [TYPE_BOOL]}, [&"leave", &"load", &"arrive"])
	_signal.interacted.connect(func() -> void: Party.room.ask(self, &"call"))
	for seat: Seat in seats:
		seat.refusal = _why_not_aboard
		seat.stay = _why_stay
		seat.occupied_changed.connect(_on_occupied.bind(seat))
	Events.trip_ended.connect(_on_trip_ended)
	Events.slow_changes_skipped.connect(func() -> void: _pause = minf(_pause, 1.0))
	along = _stop_at()
	if not Party.is_visiting():
		_load = randi_range(0, freight.size() - 1)
	_show_load()
	_show_buttons()
	_stand(0.0)


func _process(delta: float) -> void:
	if stage == Stage.WAITING:
		_wait(delta)
	else:
		_roll(delta)
	_stand(speed * delta)
	_show_signal(delta)
	_show_dark()
	_sound()
	_offer_seats()


# What happens

func perform(action: StringName, args: Array, mine: bool) -> void:
	match action:
		&"call":
			_lever_sound.play()
			_arm_raised = 1.0
			if stage == Stage.WAITING:
				if not Party.is_visiting():
					Party.room.ask(self, &"leave")
				if mine:
					Events.remarked.emit(_line(LINES_LEAVE))
			else:
				_is_called = true
				_whistle.play()
				if mine:
					Events.remarked.emit(_line(LINES_AWAY))
			if mine:
				Events.happened.emit(&"train_called")
		&"leave":
			stage = Stage.ROLLING
			_is_called = false
			_whole_lap = is_aboard()
			_whistle.play()
			_steam_sound.play()
			Codex.set_state(STATE, true)
		&"load":
			_load = clampi(args[0] as int, 0, freight.size() - 1)
			_show_load()
		&"arrive":
			_arrive(args[0] as bool)


func shared_state() -> Dictionary:
	return {"load": _load, "stage": stage}


func take_state(state: Dictionary) -> void:
	_load = clampi(int(state.get("load", 0)), 0, freight.size() - 1)
	stage = Stage.ROLLING if int(state.get("stage", 0)) == Stage.ROLLING else Stage.WAITING
	Codex.set_state(STATE, stage == Stage.ROLLING)
	_show_load()


func drift() -> Dictionary:
	return {"stretch": stretch, "along": along, "speed": speed, "called": _is_called}


func follow(state: Dictionary) -> void:
	var there: int = clampi(int(state.get("stretch", stretch)), 0, stretches.size() - 1)
	var far: float = clampf(float(state.get("along", along)), 0.0, _length(there))
	_is_called = bool(state.get("called", false))
	if stage == Stage.WAITING:
		return
	if there == stretch and absf(far - along) < 0.6:
		# Caught up with little by little.
		_behind = far - along
		return
	_behind = 0.0
	# Only the host's train goes around the corner first, so a moment's difference is no mistake.
	if there != stretch and posmod(there - stretch, stretches.size()) in [1, stretches.size() - 1] and speed > 0.0 \
			and (along > _leaves_at(stretch) - 0.4 or along < _enters_at(stretch) + 0.4):
		return
	stretch = there
	along = far
	speed = clampf(float(state.get("speed", speed)), 0.0, SPEED_HURRY)


## For the menu behind F1.
func send() -> void:
	if stage == Stage.WAITING:
		Party.room.ask(self, &"call")


## Whether the player sits in it.
func is_aboard() -> bool:
	return seats.any(func(seat: Seat) -> bool: return seat.occupied)


func _is_anybody_aboard() -> bool:
	return seats.any(func(seat: Seat) -> bool: return seat.is_busy())


# At the station

func _wait(delta: float) -> void:
	speed = 0.0
	if Party.is_visiting():
		return
	_pause -= delta
	_waited += delta
	if _pause > 0.0:
		return
	if not _is_anybody_aboard() and _waited < WAITS_AT_MOST and _is_somebody_small_near():
		return
	Party.room.ask(self, &"leave")


func _is_somebody_small_near() -> bool:
	var platform: Vector3 = global_transform * RailCar.place_on(stretches[STATION], _middle(STATION))
	for eyes: Vector3 in Party.heads():
		if eyes.y < SMALL_EYES and eyes.distance_to(platform) < WAITS_WITHIN:
			return true
	return false


func _arrive(with_button: bool) -> void:
	stage = Stage.WAITING
	stretch = STATION
	along = _stop_at()
	speed = 0.0
	_is_called = false
	_waited = 0.0
	_pause = PAUSE_LEAST if _is_anybody_aboard() else randf_range(PAUSE.x, PAUSE.y)
	_steam_sound.play()
	Codex.set_state(STATE, false)
	if with_button and buttons < MOST_BUTTONS:
		buttons += 1
		_show_buttons()
	if is_aboard():
		if _whole_lap:
			Events.happened.emit(&"train_ridden")
		if not _is_small():
			Events.remarked.emit(END_OF_LINE)
			Party.own_player().get_up()
	if not Party.is_visiting():
		# Never the same twice in a row.
		Party.room.ask(self, &"load", [(_load + randi_range(1, freight.size() - 1)) % freight.size()])


func _on_occupied(occupied: bool, seat: Seat) -> void:
	if not occupied:
		return
	if stage == Stage.WAITING:
		_pause = PAUSE_ABOARD
	if seat.occupied:
		Events.happened.emit(&"train_boarded")


func _on_trip_ended(_trip: TripData) -> void:
	if not is_aboard():
		return
	await get_tree().create_timer(4.0, false).timeout
	if is_aboard() and stage == Stage.ROLLING:
		Events.remarked.emit(NOT_WHILE_GROWN)


func _is_small() -> bool:
	return Trips.amount(&"shrink") >= SMALL_ENOUGH * 0.5


func _why_not_aboard() -> String:
	return "" if Trips.amount(&"shrink") >= SMALL_ENOUGH * 0.9 else TOO_LARGE


## Anywhere in the room one may hop off, but not inside the walls.
func _why_stay() -> String:
	var here: float = along - cars[1].behind
	if stretch % 2 == 1 or here < _hole(stretch).x + 0.15 or here > _hole(stretch).y - 0.15:
		return NOT_HERE
	if stretch != STATION:
		Events.remarked.emit(HOP_LINE)
	return ""


## They are only there for whoever fits in, while the train stands.
func _offer_seats() -> void:
	var open: bool = stage == Stage.WAITING and Trips.amount(&"shrink") >= SMALL_ENOUGH * 0.9
	for seat: Seat in seats:
		seat.interactable.enabled = open and not seat.occupied


# On the way

func _roll(delta: float) -> void:
	var goal: float = SPEED
	if stretch % 2 == 1:
		goal = SPEED_HURRY if _is_called and not _is_anybody_aboard() else SPEED_BELOW
	var slows: float = BRAKE
	if stretch == STATION and along < _stop_at():
		goal = minf(goal, sqrt(2.0 * BRAKE * maxf(_stop_at() - along, 0.0)) + 0.012)
	if _is_blocked():
		if _blocked_for == 0.0 and speed > 0.05:
			_whistle.play()
			if Party.own_player().head_position().distance_to(cars[0].global_position) < 2.0:
				Events.remarked.emit(_line(LINES_BLOCKED))
		_blocked_for += delta
		goal = 0.0
		slows = BRAKE_HARD
	else:
		_blocked_for = 0.0
	speed = move_toward(speed, goal, (PULL if goal > speed else slows) * delta * (10.0 if goal > 1.0 or speed > 1.0 else 1.0))
	var before: float = along
	var caught_up: float = _behind * minf(delta * 1.5, 1.0)
	_behind -= caught_up
	along += speed * delta + caught_up
	if stretch == STATION and before < _stop_at() and along >= _stop_at() - 0.003:
		along = minf(along, _stop_at())
		if not Party.is_visiting():
			Party.room.ask(self, &"arrive", [_load == 0])
	elif along >= _leaves_at(stretch):
		var over: float = along - _leaves_at(stretch)
		stretch = (stretch + 1) % stretches.size()
		along = _enters_at(stretch) + over


## Somebody on the rails: small and right on them, or large and with both feet at the station.
func _is_blocked() -> bool:
	if stretch % 2 == 1:
		return false
	for eyes: Vector3 in Party.heads():
		var place: Vector3 = to_local(eyes)
		var up: float = place.y - stretches[stretch][0].y
		if up < 0.0 or up > (SMALL_EYES if stretch != STATION else 2.0):
			continue
		var wide: float = 0.075 if up < SMALL_EYES else 0.26
		for step: int in 6:
			var ahead: Vector3 = RailCar.place_on(stretches[stretch], along + NOSE + 0.02 + LOOKS_AHEAD * step / 5.0)
			if Vector2(ahead.x - place.x, ahead.z - place.z).length() < wide:
				return true
	return false


func _length(which: int) -> float:
	return (stretches[which].size() - 1) * 0.01


func _hole(which: int) -> Vector2:
	return holes[floori(which / 2.0)]


func _middle(which: int) -> float:
	return (_hole(which).x + _hole(which).y) * 0.5


func _stop_at() -> float:
	return _middle(STATION) + STOPS_AT


func _enters_at(which: int) -> float:
	return BELOW_FROM if which % 2 == 1 else _hole(which).x - NOSE - HIDDEN


func _leaves_at(which: int) -> float:
	return _length(which) - BELOW_TO if which % 2 == 1 else _hole(which).y + TAIL + HIDDEN


# What one sees and hears

func _stand(moved: float) -> void:
	var rails: PackedVector3Array = stretches[stretch]
	for car: RailCar in cars:
		car.stand(rails, along, moved)
	for seat: Seat in seats:
		var car: RailCar = seat.get_parent() as RailCar
		var here: float = along - car.behind
		var way: Vector3 = global_basis * RailCar.way_on(rails, here, LOOK_SPAN)
		seat.eye.global_basis = Basis.looking_at(Vector3(way.x, 0.0, way.z), Vector3.UP)
		_place_exit(seat, car.position)


## At the station one steps onto the platform, elsewhere off the edge of the board.
func _place_exit(seat: Seat, at: Vector3) -> void:
	var inward: Vector3 = -Vector3(at.x, 0.0, at.z).normalized()
	if stretch != STATION:
		seat.exit.position = at + inward * 0.17
	elif _is_small():
		seat.exit.position = at - inward * 0.145 + Vector3.UP * (0.012 - at.y)
	else:
		# Whoever is about to grow needs to be out from under the shelf with the trinkets.
		seat.exit.position = at + inward * 0.45 + Vector3.UP * (0.012 - at.y)


func _show_load() -> void:
	for index: int in freight.size():
		freight[index].visible = index == _load


func _show_buttons() -> void:
	for index: int in _button_pile.size():
		(_button_pile[index] as Node3D).visible = index < buttons


func _show_signal(delta: float) -> void:
	var wanted: float = 1.0 if stage == Stage.ROLLING and stretch != STATION or _is_called else 0.0
	_arm_raised = move_toward(_arm_raised, wanted, delta * 1.6)
	# Overshoots a little, as such arms do.
	_arm.rotation.z = deg_to_rad(-38.0) * (1.0 - smoothstep(0.0, 1.0, _arm_raised)) + deg_to_rad(4.0) * sin(_arm_raised * PI * 3.0) * (1.0 - _arm_raised)
	_signal.prompt = "Give the signal" if stage == Stage.WAITING else "Call the train back"


## What is inside walls and floor exists only for whoever rides through it.
func _show_dark() -> void:
	var inside: bool = is_aboard()
	_below.visible = inside
	for index: int in _halls.size():
		(_halls[index] as Node3D).visible = inside and stretch == index * 2 + 1
	_smoke.emitting = speed > SMOKE_FROM and stretch % 2 == 0
	# Deep inside the wall its light would only shine through the floor.
	_lamp.visible = inside or stretch % 2 == 0 and along > _hole(stretch).x - LIGHT_FROM and along < _hole(stretch).y + LIGHT_FROM


func _sound() -> void:
	var share: float = clampf(speed / SPEED, 0.0, 1.6)
	var heard: bool = share > 0.02 and (stretch % 2 == 0 or is_aboard())
	if heard != _run_sound.playing:
		if heard:
			_run_sound.play()
		else:
			_run_sound.stop()
	_run_sound.pitch_scale = clampf(0.45 + 0.55 * share, 0.4, 1.3)
	_run_sound.volume_db = _run_loudness + linear_to_db(clampf(share, 0.05, 1.0)) * 0.5 - (0.0 if is_aboard() else 3.0)


func _line(lines: Array[String]) -> String:
	_said += 1
	return lines[_said % lines.size()]
