class_name HotTub
extends Node3D
## A round tub on the open end of the balcony, wide enough to walk around in. Up the steps and over
## the edge, or in with a jump. Pillows on the rim mark where one can sit in the water; there is
## also a place on the edge and a bench. The stove heats the water. A duck lives here.

const LIT_KEY: String = "tub_lit"
const HEAT_KEY: String = "tub_heat"
const HEAT_SECONDS: float = 45.0
const COOL_SECONDS: float = 300.0
## From here on it counts as warm.
const WARM: float = 0.55
## Warm water for this long, and it is written down.
const SOAK_SECONDS: float = 10.0
const RINGS: int = 8
const NO_RING: Vector4 = Vector4(0.0, 0.0, 99.0, 0.0)
## Half the width of the water that the duck may use, and its distance from a chest.
const DUCK_ROOM: float = 0.98
const DUCK_MANNERS: float = 0.40
const DUCK_FLOATS: float = -0.018
## Inside of the staves, for the feet.
const INSIDE: float = 1.15
## Coming down faster than this makes a splash.
const SPLASH_SPEED: float = 2.6
## Every so many meters through the water make a sound and a wave.
const WADE_STRIDE: float = 0.5
const EMBER_GLOW: float = 2.4
const WATER_LAMP: float = 1.15
const STOVE_LAMP: float = 1.1
## What Climate calls daylight at night and by day.
const NIGHT: float = 0.3
const NOON: float = 2.0
const BUBBLES_DB: float = -16.0
const SILENT_DB: float = -50.0

const WARM_LINES: Array[String] = [
	"Every bone you own sends its regards.",
	"The water is exactly right. It has been waiting to tell you.",
	"You are soup now. It is not as bad as they say.",
]
const SUIT_LINES: Array[String] = [
	"Stripes and a hat. Every inch the professional.",
	"The suit was made for this. It has waited since before there were tubs.",
]
const COLD_NIGHT_LINES: Array[String] = [
	"Cold above the neck, warm below. This is how weather was meant to be used.",
	"Snow lands on your hat and thinks better of it.",
	"The stars are out, and so are you, and only one of you is warm.",
]
const COOL_LINES: Array[String] = [
	"It is a barrel of very honest water. The stove is right there.",
	"Cold. You are awake in places you had forgotten.",
]
const SPLASH_LINES: Array[String] = [
	"There were steps.",
	"About a third of the tub is now valley.",
	"The duck will remember this.",
]
const ROBE_LINES: Array[String] = [
	"Hat on, robe on. There was a bathing suit on the stool.",
]
const CHANGED_LINES: Array[String] = [
	"Stripes. The mountains look away, out of respect.",
	"It still fits. It fits somebody, in any case.",
	"Your knees see daylight for the first time in a century. They have questions.",
]
const DRESSED_LINES: Array[String] = [
	"Robe on. You are taken seriously again, by the robe.",
	"Your clothes are exactly as warm as you left them.",
]
## What somebody in the water looks like from above: in a robe, and in a bathing suit.
const ROBE_IN_WATER: Color = Color(0.10, 0.045, 0.16, 0.75)
const SKIN_IN_WATER: Color = Color(0.62, 0.34, 0.20, 0.55)
const EDGE_LINES: Array[String] = [
	"Half in, half out. A diplomatic position.",
	"From up here the duck looks almost respectful.",
]
const BENCH_LINES: Array[String] = [
	"A bench with firewood under it. The bench tries not to think about that.",
	"You watch the water. Someone has to.",
]
const LIT_LINES: Array[String] = [
	"The stove takes a breath. The water will need a moment.",
	"Lit. Somewhere in the pipes, something begins to hum.",
]
const OUT_LINES: Array[String] = [
	"The stove goes out. The water keeps its warmth a while, out of loyalty.",
]
## The player among those in the water; the others go by the number of their computer.
const OWN: int = 0
const MOST_BATHERS: int = 4
## How quickly the duck comes to where the host's is.
const DUCK_AGREES: float = 1.5
const DUCK_LINES: Array[String] = [
	"Squeak.",
	"The duck has heard your theory and has one remark.",
	"It squeaks. The hat was not your idea. You think.",
	"Somewhere in the valley, a dog sits up.",
	"The duck outranks you in here. You both know it.",
]

var lit: bool = true
## From 0 to 1.
var heat: float = 1.0

var _waiting: bool = false
var _flare: float = 0.0
var _stir: float = 0.0
var _soaked: float = 0.0
var _next_ring: int = 0
var _rings: Array[Vector4] = []
var _duck_at: Vector2 = Vector2(0.38, -0.12)
var _duck_speed: Vector2 = Vector2.ZERO
var _duck_turn: float = 0.6
var _squeezed: float = 0.0
## How far the duck still has to go to be where the host's is.
var _duck_off: Vector2 = Vector2.ZERO
var _bathers: Dictionary[int, Bather] = {OWN: Bather.new()}
## Whether the player is in the water.
var _in_water: bool:
	get:
		return _bathers[OWN].inside
var _player: Player
var _time: float = 0.0

@onready var _dome: TubDome = $Dome
@onready var _water_seats: Array[Node] = $WaterSeats.get_children()
@onready var _edge: Seat = $EdgeSeat
@onready var _bench: Seat = $BenchSeat
@onready var _stove_use: Interactable = $StoveUse
@onready var _towels: Interactable = $Towels
@onready var _clothes: MeshInstance3D = %Clothes
@onready var _cloth_sound: AudioStreamPlayer3D = %ClothSound
@onready var _duck_use: Interactable = $DuckUse
@onready var _water: MeshInstance3D = %Water
@onready var _fallen: TubLeaves = %Leaves
@onready var _surface: ShaderMaterial = _water.material_override
@onready var _ember: MeshInstance3D = %Ember
@onready var _glow: ShaderMaterial = _ember.material_override
@onready var _stove_light: FlickerLight = %StoveLight
@onready var _water_light: OmniLight3D = %WaterLight
@onready var _steam: GPUParticles3D = %Steam
@onready var _steam_look: ShaderMaterial = _steam.material_override
@onready var _smoke: GPUParticles3D = %ChimneySmoke
@onready var _spray: GPUParticles3D = %Spray
@onready var _duck: Node3D = %Duck
@onready var _bubbles: AudioStreamPlayer3D = %Bubbles
@onready var _splash_sound: AudioStreamPlayer3D = %SplashSound
@onready var _step_sound: AudioStreamPlayer3D = %WadeSound
@onready var _squeak: AudioStreamPlayer3D = %Squeak
@onready var _light_sound: AudioStreamPlayer3D = %LightSound
@onready var _snuff_sound: AudioStreamPlayer3D = %SnuffSound


func _ready() -> void:
	lit = bool(Progress.recall(LIT_KEY, true))
	heat = clampf(float(Progress.recall(HEAT_KEY, 1.0)), 0.0, 1.0)
	Progress.saving.connect(_remember)
	Party.room.share(self, {&"set": [TYPE_BOOL], &"squeeze": [TYPE_VECTOR2]})
	for index: int in RINGS:
		_rings.append(NO_RING)
	_stove_use.prompt = _stove_prompt()
	for seat: Seat in _all_seats():
		seat.occupied_changed.connect(_on_occupied_changed.bind(seat))
	_stove_use.interacted.connect(_cast)
	_duck_use.interacted.connect(squeeze)
	_towels.interacted.connect(_change)
	Events.clothes_changed.connect(func(_worn: Dictionary) -> void: _fold_clothes())
	_fold_clothes()
	Events.slow_changes_skipped.connect(func() -> void: heat = 1.0 if lit else 0.0)
	($Bump as Bump).bumped.connect(func(push: Vector3, strength: float) -> void: _slosh(push, strength))


func _process(delta: float) -> void:
	_time += delta
	heat = move_toward(heat, 1.0 if lit else 0.0, delta / (HEAT_SECONDS if lit else COOL_SECONDS))
	Codex.set_state(&"tub_warm", heat > WARM)
	_flare = move_toward(_flare, 1.0 if lit else 0.0, delta / 1.2)
	var anybody: bool = _bathers.values().any(func(bather: Bather) -> bool: return bather.inside)
	_stir = move_toward(_stir, 0.10 if anybody else 0.0, delta * 0.5)
	for index: int in RINGS:
		_rings[index].z += delta
	_soak(delta)
	_float_duck(delta)
	_fallen.drift(delta, _water.position.y, _stir, _bodies())
	_show(delta)


func _bodies() -> Array[Vector2]:
	var there: Array[Vector2] = []
	for bather: Bather in _bathers.values():
		if bather.inside:
			there.append(bather.at)
	return there


func _change() -> void:
	Events.swimwear_asked.emit()
	_cloth_sound.play()
	Events.remarked.emit((CHANGED_LINES if _swims() else DRESSED_LINES).pick_random())


func _swims() -> bool:
	return bool(Progress.recall(WizardClothing.SWIMWEAR_KEY, false))


## While the player is in the bathing suit, robe and boots are on the stool, in their own color.
func _fold_clothes() -> void:
	_towels.prompt = "Change back into your clothes" if _swims() else "Change into your bathing suit"
	_clothes.visible = _swims()
	if not _swims():
		return
	var cloth: ShaderMaterial = _clothes.get_surface_override_material(0) as ShaderMaterial
	if not cloth:
		cloth = _clothes.mesh.surface_get_material(0).duplicate() as ShaderMaterial
		_clothes.set_surface_override_material(0, cloth)
	var worn: Array[WizardClothing] = WizardClothing.worn_from(Progress.recall(WizardClothing.SAVE_KEY, {}))
	cloth.set_shader_parameter("albedo", worn[WizardClothing.Slot.COLOR].dyes[&"robe"])


## A pinch of duck.
func squeeze() -> void:
	Party.room.ask(self, &"squeeze", [Vector2(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2))])


func _squeeze_duck(push: Vector2, mine: bool) -> void:
	_squeezed = 1.0
	_duck_speed += push.limit_length(0.4)
	_ring(_duck_at, 0.7)
	_squeak.pitch_scale = randf_range(0.92, 1.12)
	_squeak.play()
	if not mine:
		return
	Events.remarked.emit(DUCK_LINES.pick_random())
	Events.happened.emit(&"duck_squeezed")


func _physics_process(_delta: float) -> void:
	_mind_guests()
	if not _player:
		_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
		return
	var feet: Vector3 = to_local(_player.global_position)
	var here: Vector2 = Vector2(feet.x, feet.z)
	var level: float = _water.global_position.y
	var inside: bool = _player.state == Player.State.WALKING and here.length() < INSIDE
	_player.water_level = level if inside else -INF
	var wades: bool = _player.is_wading()
	_bathers[OWN].swims = WizardFigure.worn == WizardClothing.SWIM_PART
	for seat: Seat in _water_seats:
		if seat.occupied:
			var eyes: Vector3 = to_local(seat.eye.global_position)
			_move_bather(OWN, true, Vector2(eyes.x, eyes.z), 0.0, true)
			return
	_move_bather(OWN, wades, here, -_player.velocity.y)


## The same for everybody else, going by what one sees of them.
func _mind_guests() -> void:
	var present: Array[int] = [OWN]
	for guest: Guest in Party.guests():
		if not is_instance_valid(guest) or not guest.visible:
			continue
		present.append(guest.id)
		var state: WizardState = guest.body.state
		var feet: Vector3 = to_local(state.feet)
		if state.seat in _water_seats:
			var eyes: Vector3 = to_local(state.seat.eye.global_position)
			_move_bather(guest.id, true, Vector2(eyes.x, eyes.z), 0.0, true)
		else:
			var wades: bool = state.walking and Vector2(feet.x, feet.z).length() < INSIDE and feet.y < _water.position.y - 0.05
			_move_bather(guest.id, wades, Vector2(feet.x, feet.z), -state.velocity.y)
		_bathers[guest.id].swims = guest.body.figure().robe == WizardClothing.SWIM_PART
	for id: int in _bathers.keys():
		if id not in present:
			_move_bather(id, false, _bathers[id].at, 0.0)
			if _bathers[id].amount <= 0.0:
				_bathers.erase(id)


func _move_bather(id: int, inside: bool, where: Vector2, falling: float, sits: bool = false) -> void:
	if not _bathers.has(id):
		_bathers[id] = Bather.new()
	var bather: Bather = _bathers[id]
	if bather.inside != inside:
		_get_wet(bather, inside, falling, where, id == OWN)
	if not inside:
		return
	if not sits:
		bather.waded += where.distance_to(bather.at)
		if bather.waded > WADE_STRIDE:
			bather.waded = 0.0
			_stir = minf(_stir + 0.14, 0.7)
			_ring(where, 0.8)
			_step_sound.pitch_scale = randf_range(0.95, 1.25)
			_step_sound.play()
	bather.at = where


## The first moment in the water, and the last.
func _get_wet(bather: Bather, value: bool, falling: float, where: Vector2, own: bool) -> void:
	bather.inside = value
	bather.waded = 0.0
	if own:
		_soaked = 0.0
	var plunge: bool = value and falling > SPLASH_SPEED
	if value:
		bather.at = where
	else:
		where = bather.at
	_stir = 1.0 if plunge else 0.6
	_ring(where, 1.6 if plunge else 1.0)
	_duck_speed += (_duck_at - where).normalized() * (0.9 if plunge else 0.3)
	if plunge:
		_splash_sound.play()
		_spray_at(Vector3(where.x, 0.0, where.y), 1.0)
		if own:
			Events.remarked.emit(SPLASH_LINES.pick_random())
			Events.happened.emit(&"tub_splash")
		return
	_step_sound.pitch_scale = 0.95 if value else 0.85
	_step_sound.play()
	if value and own:
		Events.remarked.emit(_line())


func _soak(delta: float) -> void:
	for bather: Bather in _bathers.values():
		bather.amount = move_toward(bather.amount, 1.0 if bather.inside else 0.0, delta * 1.6)
	if not _in_water or heat < WARM:
		return
	var before: float = _soaked
	_soaked += delta
	if before < SOAK_SECONDS and _soaked >= SOAK_SECONDS:
		Events.happened.emit(&"tub_soaked")


func _all_seats() -> Array[Seat]:
	var all: Array[Seat] = [_edge, _bench]
	for seat: Node in _water_seats:
		all.append(seat as Seat)
	return all


## One seat at a time; the others do not call while somebody is comfortable.
func _on_occupied_changed(occupied: bool, seat: Seat) -> void:
	if Party.shown.is_echo:
		return
	for other: Seat in _all_seats():
		other.interactable.enabled = not occupied
	if not occupied:
		return
	if seat == _edge:
		Events.remarked.emit(EDGE_LINES.pick_random())
	elif seat == _bench:
		Events.remarked.emit(BENCH_LINES.pick_random())


func _line() -> String:
	if heat < WARM:
		return COOL_LINES.pick_random()
	if Climate.air.snow > 0.2 or Climate.look.daylight < 0.5:
		return COLD_NIGHT_LINES.pick_random()
	return (WARM_LINES + (SUIT_LINES if _swims() else ROBE_LINES)).pick_random()


func _slosh(push: Vector3, strength: float) -> void:
	_stir = minf(_stir + 0.4 * strength, 1.0)
	var way: Vector3 = global_basis.inverse() * push
	_ring(Vector2(-way.x, -way.z).limit_length(1.0) * 0.8, 0.8)
	_duck_speed += Vector2(way.x, way.z).limit_length(1.0) * 0.3


func _ring(where: Vector2, strength: float) -> void:
	_rings[_next_ring] = Vector4(where.x, where.y, 0.0, strength)
	_next_ring = (_next_ring + 1) % RINGS


func _spray_at(where: Vector3, amount: float) -> void:
	_spray.position = Vector3(where.x, _water.position.y, where.z)
	_spray.amount_ratio = amount
	_spray.restart()


func _float_duck(delta: float) -> void:
	var step: float = minf(delta, 0.05)
	var air: Vector3 = global_basis.inverse() * Wind.at(global_position + Vector3.UP)
	_duck_speed += Vector2(air.x, air.z) * 0.10 * step
	# The bubbles turn everything slowly around the middle.
	_duck_speed += Vector2(-_duck_at.y, _duck_at.x) * 0.10 * heat * step
	_duck_speed -= _duck_speed * 0.8 * step
	var agreed: Vector2 = _duck_off * (1.0 - exp(-DUCK_AGREES * step))
	_duck_off -= agreed
	_duck_at += _duck_speed * step + agreed
	if _duck_at.length() > DUCK_ROOM:
		var out: Vector2 = _duck_at.normalized()
		_duck_at = out * DUCK_ROOM
		_duck_speed -= out * maxf(_duck_speed.dot(out), 0.0) * 1.5
	for bather: Bather in _bathers.values():
		if bather.inside:
			_keep_from(bather.at, DUCK_MANNERS)
			_duck_at = _duck_at.limit_length(DUCK_ROOM)
	_duck_turn += (0.10 * heat + _duck_speed.length() * 0.9) * step
	_squeezed = move_toward(_squeezed, 0.0, delta * 3.2)
	var press: float = sin(_squeezed * PI) * 0.22
	var bob: float = 0.006 * sin(_time * 1.9) + 0.02 * _stir * sin(_time * 6.0)
	_duck.position = Vector3(_duck_at.x, _water.position.y + DUCK_FLOATS + bob, _duck_at.y)
	_duck.rotation = Vector3(0.07 * sin(_time * 1.5) + 0.2 * _stir * sin(_time * 5.1), _duck_turn, 0.07 * sin(_time * 1.9 + 1.0))
	(_duck.get_child(0) as Node3D).position.y = -0.03 * press
	(_duck.get_child(0) as Node3D).rotation.z = press
	_duck_use.position = _duck.position


func _keep_from(place: Vector2, reach: float) -> void:
	var away: Vector2 = _duck_at - place
	if away.length() < reach:
		_duck_at = place + (away.normalized() if away.length() > 0.001 else Vector2.UP) * reach


func _show(delta: float) -> void:
	_surface.set_shader_parameter("rings", _rings)
	_surface.set_shader_parameter("heat", heat)
	_surface.set_shader_parameter("stir", _stir)
	_surface.set_shader_parameter("rain", 0.0 if _dome.is_standing() else Climate.air.rain)
	var bodies: PackedVector3Array = PackedVector3Array()
	var looks: PackedVector4Array = PackedVector4Array()
	for bather: Bather in _bathers.values():
		if bodies.size() < MOST_BATHERS:
			bodies.append(Vector3(bather.at.x, bather.at.y, bather.amount))
			var look: Color = SKIN_IN_WATER if bather.swims else ROBE_IN_WATER
			looks.append(Vector4(look.r, look.g, look.b, look.a))
	bodies.resize(MOST_BATHERS)
	looks.resize(MOST_BATHERS)
	_surface.set_shader_parameter("bodies", bodies)
	_surface.set_shader_parameter("looks", looks)
	var flicker: float = 0.85 + 0.15 * sin(_time * 7.0) * sin(_time * 4.3)
	_glow.set_shader_parameter("emission_energy", EMBER_GLOW * _flare * flicker + 0.12 * heat)
	_stove_light.intensity = STOVE_LAMP * _flare
	var day: float = clampf((Climate.look.daylight - NIGHT) / (NOON - NIGHT), 0.0, 1.0)
	_water_light.light_energy = WATER_LAMP * heat * lerpf(1.0, 0.25, day)
	_water_light.visible = heat > 0.02
	# More steam the colder the air.
	var cold: float = clampf(0.55 + 0.45 * (1.0 - day) + 0.4 * Climate.air.snow, 0.0, 1.0)
	_steam.emitting = heat > 0.08
	_steam.amount_ratio = clampf(heat * cold, 0.05, 1.0)
	_steam_look.set_shader_parameter("strength", smoothstep(0.05, 0.8, heat) * cold * (1.0 - 0.85 * _dome.smoke_here()))
	var sky: Color = Climate.look.horizon_color.lerp(Color.WHITE, 0.6) * lerpf(0.72, 1.0, day)
	_steam_look.set_shader_parameter("tint", sky + Color(0.10, 0.055, 0.02) * heat * (1.0 - day))
	_smoke.emitting = _flare > 0.3 and Trips.opened() < 0.2
	# Under the dome the outdoors is hushed, but not what is in there.
	var bus: StringName = &"Effects" if _dome.has_eyes_inside() else SoapFilm.OUTSIDE_BUS
	if _bubbles.bus != bus and _bubbles.bus != ClubEars.ELSEWHERE:
		_bubbles.bus = bus
	var loud: float = lerpf(SILENT_DB, BUBBLES_DB, sqrt(heat))
	_bubbles.volume_db = move_toward(_bubbles.volume_db, loud, delta * 30.0)


func _cast() -> void:
	if _waiting:
		return
	_waiting = true
	Events.spell_requested.emit(Wand.PINCH if lit else Wand.EMBER, _ember, Party.room.ask.bind(self, &"set", [not lit]))


func perform(action: StringName, args: Array, mine: bool) -> void:
	if action == &"squeeze":
		_squeeze_duck(args[0], mine)
		return
	if mine:
		_waiting = false
	if lit == args[0]:
		return
	lit = args[0]
	_stove_use.prompt = _stove_prompt()
	(_light_sound if lit else _snuff_sound).play()
	if mine:
		Events.remarked.emit((LIT_LINES if lit else OUT_LINES).pick_random())


func drift() -> Dictionary:
	return {"heat": heat, "duck": _duck_at, "duck_speed": _duck_speed}


func follow(state: Dictionary) -> void:
	heat = clampf(state["heat"], 0.0, 1.0)
	_duck_off = (state["duck"] as Vector2).limit_length(DUCK_ROOM) - _duck_at
	_duck_speed = (state["duck_speed"] as Vector2).limit_length(1.0)


func _stove_prompt() -> String:
	return "Put out the tub's stove" if lit else "Light the tub's stove"


func _remember() -> void:
	Progress.remember(LIT_KEY, lit)
	Progress.remember(HEAT_KEY, heat)


## Somebody in the water.
class Bather:
	var inside: bool = false
	## In a bathing suit.
	var swims: bool = false
	## Across the tub, from its middle.
	var at: Vector2 = Vector2.ZERO
	## How much of them there is to see, from 0 to 1.
	var amount: float = 0.0
	var waded: float = 0.0
