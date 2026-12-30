class_name Grove
extends Node3D
## The forest the room goes back to on Wisecaps: mushrooms and ferns come up in no order, vines grow
## along the beams, glowing threads in the floor join everything to the middle of the rug.
##
## It answers. Whoever comes near a mushroom makes it glow and chime, large ones low, small ones high,
## in the scale of the lute; ferns lean over (trips/grove_plant.gdshader). Every step and every note
## runs through threads and plants as a wave of light, and after a tune the last notes come back out of
## the corners. Everybody hears and sees only their own forest.

## Turns of growing: each plant takes this share of the whole.
const TURNS: float = 0.72
const ONE_TURN: float = 0.25
## How the lights among the plants breathe.
const LIGHT: float = 1.15
const LIGHT_PACE: float = 0.9
## Half tones from the D the chime was made at, up the scale of the lute.
const SCALE: Array[int] = [-14, -12, -10, -7, -5, -2, 0, 2, 5, 7, 10, 12]
## The strings of the lute, in the same measure.
const STRINGS: Array[int] = [-17, -14, -12, -10, -7, -5, -2, 0]
## A mushroom of this height, in meters, sounds lowest, one of that highest.
const HEIGHTS: Vector2 = Vector2(1.0, 0.08)
const CHIME_DB: float = -8.5
const NEAR: float = 0.75
const CHIMES_GAP: float = 0.42
const RESTS: float = 11.0
const FADES: float = 1.4
## Seconds of silence after which the forest repeats what was played, and how much of it.
const ANSWERS_AFTER: float = 1.5
const ANSWER_GAP: float = 0.46
const REMEMBERS: int = 4
## Waves of light: how many at once, how fast, how long, and how strong a step and a note are.
const WAVES: int = 6
const WAVE_SPEED: float = 2.6
const WAVE_LIFE: float = 2.4
const STEP: float = 0.55
const NOTE: float = 1.0

@export var plant_materials: Array[ShaderMaterial] = []
@export var thread_material: ShaderMaterial

## How brightly the great tree calls on everything, from 0 to 1. Set by GreatTree.
var called: float = 0.0

var _time: float = 0.0
var _shown: float = -1.0
var _plants: Array[Node3D] = []
var _lit: Dictionary[MeshInstance3D, float] = {}
## Those that can chime, and how long each still rests.
var _mushrooms: Array[Node3D] = []
var _rest: Dictionary[Node3D, float] = {}
var _quiet: float = 0.0
var _heard: Array[int] = []
var _since_note: float = 0.0
var _next: int = 0
## Middle and age of each wave, and how strong it began.
var _waves: Array[Vector4] = []
var _strengths: Array[float] = []

@onready var _fungi: Node3D = %Fungi
@onready var _vines: Node3D = %Vines
@onready var _lights: Node3D = %FungusLights
@onready var _threads: MeshInstance3D = %Threads
@onready var _chimes: Array[AudioStreamPlayer3D] = [%Chime1, %Chime2, %Chime3]


func _ready() -> void:
	_plants.assign(_fungi.get_children())
	for plant: Node3D in _plants:
		if not plant.is_in_group(&"grove_fern"):
			_mushrooms.append(plant)
	for index: int in WAVES:
		_waves.append(Vector4(0.0, 0.0, 0.0, INF))
		_strengths.append(0.0)
	Events.stepped.connect(func(place: Vector3) -> void: _send_wave(place, STEP))
	Events.note_played.connect(_on_note)
	_show_grown(0.0)


func _process(delta: float) -> void:
	var amount: float = Trips.grown()
	if amount <= 0.0 and _shown == 0.0:
		return
	_time += delta
	_show_grown(amount)
	if amount <= 0.0:
		_heard.clear()
		return
	for index: int in _lights.get_child_count():
		var light: OmniLight3D = _lights.get_child(index) as OmniLight3D
		light.light_energy = amount * LIGHT * (0.75 + 0.25 * sin(_time * LIGHT_PACE + index * 2.1) + 0.5 * MusicPulse.swell)
	_run_waves(delta)
	_fade(delta)
	if amount > 0.7:
		_greet(delta)
		_answer(delta)


## Each sprouts in its turn, following the trip up and back down.
func _show_grown(amount: float) -> void:
	if is_equal_approx(amount, _shown):
		return
	_shown = amount
	visible = amount > 0.01
	_lights.visible = visible
	_fungi.visible = visible
	_vines.visible = visible
	for index: int in _plants.size():
		_grow(_plants[index], float(index) / _plants.size(), amount)
	for index: int in _vines.get_child_count():
		_grow(_vines.get_child(index) as Node3D, fmod(index * 0.618, 1.0), amount)
	thread_material.set_shader_parameter("grown", amount)


func _grow(plant: Node3D, place_in_line: float, amount: float) -> void:
	var turn: float = place_in_line * TURNS
	var grown: float = smoothstep(turn, turn + ONE_TURN, amount)
	plant.visible = grown > 0.01
	# Up first, then out.
	var wide: float = grown * grown
	plant.scale = Vector3(wide, grown, wide) + Vector3.ONE * 0.001


## Whoever comes close is noticed.
func _greet(delta: float) -> void:
	_quiet -= delta
	for mushroom: Node3D in _rest.keys():
		_rest[mushroom] -= delta
		if _rest[mushroom] <= 0.0:
			_rest.erase(mushroom)
	var player: Player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if not player or _quiet > 0.0:
		return
	var nearest: Node3D = null
	var least: float = NEAR
	for mushroom: Node3D in _mushrooms:
		var away: float = mushroom.global_position.distance_to(player.global_position)
		if away < least and not _rest.has(mushroom):
			least = away
			nearest = mushroom
	if nearest:
		_quiet = CHIMES_GAP
		_rest[nearest] = RESTS
		_ring(nearest, _own_note(nearest), 0.0)


func _own_note(mushroom: Node3D) -> int:
	var height: float = (mushroom.get_child(0) as Node3D).scale.y
	var along: float = clampf(inverse_lerp(log(HEIGHTS.x), log(HEIGHTS.y), log(height)), 0.0, 1.0)
	return SCALE[roundi(along * (SCALE.size() - 1))]


func _ring(mushroom: Node3D, note: int, louder: float) -> void:
	_lit[mushroom.get_child(0) as MeshInstance3D] = 1.0
	var chime: AudioStreamPlayer3D = _chimes[_next]
	_next = (_next + 1) % _chimes.size()
	chime.global_position = mushroom.global_position + Vector3.UP * 0.2
	chime.pitch_scale = pow(2.0, note / 12.0)
	chime.volume_db = CHIME_DB + louder
	chime.play()


func _on_note(string: int, from: Vector3) -> void:
	if Trips.grown() <= 0.0:
		return
	_send_wave(from, NOTE)
	_heard.append(string)
	if _heard.size() > REMEMBERS:
		_heard.pop_front()
	_since_note = 0.0


## Nobody has played for a moment: the last notes come back, from here and there.
func _answer(delta: float) -> void:
	_since_note += delta
	if _heard.is_empty() or _since_note < ANSWERS_AFTER:
		return
	_since_note = ANSWERS_AFTER - ANSWER_GAP
	var string: int = _heard.pop_front()
	var mushroom: Node3D = _mushrooms.pick_random() as Node3D
	_ring(mushroom, STRINGS[clampi(string, 0, STRINGS.size() - 1)], 3.0)
	_send_wave(mushroom.global_position, NOTE * 0.6)


func _fade(delta: float) -> void:
	for model: MeshInstance3D in _lit.keys():
		_lit[model] -= delta / FADES
		model.set_instance_shader_parameter("lit", maxf(_lit[model], 0.0))
		if _lit[model] <= 0.0:
			_lit.erase(model)


func _send_wave(place: Vector3, strength: float) -> void:
	if Trips.grown() <= 0.0:
		return
	var oldest: int = 0
	for index: int in WAVES:
		if _waves[index].w > _waves[oldest].w:
			oldest = index
	_waves[oldest] = Vector4(place.x, place.y, place.z, 0.0)
	_strengths[oldest] = strength


func _run_waves(delta: float) -> void:
	var fronts: PackedVector4Array = []
	var strengths: PackedFloat32Array = []
	for index: int in WAVES:
		_waves[index].w += delta
		var wave: Vector4 = _waves[index]
		var left: float = clampf(1.0 - wave.w / WAVE_LIFE, 0.0, 1.0)
		fronts.append(Vector4(wave.x, wave.y, wave.z, minf(wave.w, WAVE_LIFE) * WAVE_SPEED))
		strengths.append(_strengths[index] * left)
	for material: ShaderMaterial in plant_materials + [thread_material]:
		material.set_shader_parameter("waves", fronts)
		material.set_shader_parameter("wave_strengths", strengths)
		material.set_shader_parameter("called", called)
