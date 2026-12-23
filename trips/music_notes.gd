class_name MusicNotes
extends Node3D
## Music one can see: while a trip has "ripples", colored notes float out of the horn of the
## record player, a few on every beat and single ones in between. They drift through the room
## on the air, bob in time, and dissolve.

signal beat

const SHAPES: Array[Mesh] = [
	preload("res://assets/models/wizard_props/note_quarter.res"),
	preload("res://assets/models/wizard_props/note_eighth.res"),
	preload("res://assets/models/wizard_props/note_pair.res"),
	preload("res://assets/models/wizard_props/note_eighth.res"),
	preload("res://assets/models/wizard_props/note_pair.res"),
	preload("res://assets/models/wizard_props/note_clef.res"),
]
const LOOK: Shader = preload("res://trips/music_note.gdshader")
## As many as can be in the air at once.
const COUNT: int = 72
const LIFE: Vector2 = Vector2(8.0, 12.0)
const GROW: float = 0.7
const FADE: float = 1.8
const SIZE: Vector2 = Vector2(0.75, 1.55)
## Out of the horn in a fan, then slower and slower until only the air moves them.
const PUSH: Vector2 = Vector2(0.7, 1.9)
const FAN: float = 0.6
const DRAG: float = 0.45
const RISE: float = 0.055
const DRIFT: float = 0.13
## They keep to the room and below the beams.
const ROOM: float = 4.7
const CEILING: float = 3.3
## Seconds between beats, at least. Keeps them calm, whatever the music.
const MIN_GAP: float = 0.45
const PER_BEAT: Vector2i = Vector2i(2, 4)
## Seconds between single notes from beat to beat, for quiet music without any.
const TRICKLE: float = 0.55
const SILENCE: float = 0.0005
const LOW: Vector2 = Vector2(40.0, 260.0)
const HIGH: Vector2 = Vector2(260.0, 4000.0)

## The mouth of the horn. The music comes out along its +Z.
var horn: Node3D

var _average: float = 0.0
var _since_beat: float = 0.0
var _until_next: float = 0.0
var _next: int = 0
var _time: float = 0.0
var _notes: Array[MeshInstance3D] = []
var _ages: PackedFloat32Array = PackedFloat32Array()
var _lives: PackedFloat32Array = PackedFloat32Array()
var _sizes: PackedFloat32Array = PackedFloat32Array()
var _speeds: PackedVector3Array = PackedVector3Array()


func _ready() -> void:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = LOOK
	for index: int in COUNT:
		var note: MeshInstance3D = MeshInstance3D.new()
		note.mesh = SHAPES[index % SHAPES.size()]
		note.material_override = material
		note.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		note.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		note.visible = false
		add_child(note)
		_notes.append(note)
		_ages.append(INF)
		_lives.append(1.0)
		_sizes.append(1.0)
		_speeds.append(Vector3.ZERO)
	AudioServer.add_bus_effect(AudioServer.get_bus_index(&"Music"), AudioEffectSpectrumAnalyzer.new(), 0)


func _process(delta: float) -> void:
	var amount: float = Trips.amount(&"ripples")
	visible = amount > 0.0
	if not visible:
		return
	_time += delta
	_listen(delta, amount)
	var eyes: Camera3D = get_viewport().get_camera_3d()
	for index: int in COUNT:
		_float(index, delta, amount, eyes)


## How many are in the air.
func count() -> int:
	return _notes.filter(func(note: MeshInstance3D) -> bool: return note.visible).size() if visible else 0


## Lets one go from the horn, unless too many are out already.
func send() -> void:
	var index: int = _next
	if _ages[index] < _lives[index]:
		return
	_next = (_next + 1) % COUNT
	var way: Vector3 = Vector3(randf_range(-FAN, FAN), randf_range(-FAN * 0.4, FAN), 1.0).normalized()
	_notes[index].global_position = horn.global_transform * Vector3(randf_range(-0.05, 0.05), randf_range(-0.05, 0.05), 0.0)
	_notes[index].set_instance_shader_parameter(&"hue", randf())
	_ages[index] = 0.0
	_lives[index] = randf_range(LIFE.x, LIFE.y)
	_sizes[index] = randf_range(SIZE.x, SIZE.y)
	_speeds[index] = horn.global_basis.orthonormalized() * way * randf_range(PUSH.x, PUSH.y)


func _listen(delta: float, amount: float) -> void:
	_since_beat += delta
	_until_next -= delta
	# Looked up every time, because adding any effect to the bus replaces it.
	var spectrum: AudioEffectSpectrumAnalyzerInstance = AudioServer.get_bus_effect_instance(
			AudioServer.get_bus_index(&"Music"), 0) as AudioEffectSpectrumAnalyzerInstance
	var level: float = (spectrum.get_magnitude_for_frequency_range(LOW.x, LOW.y).length()
			+ spectrum.get_magnitude_for_frequency_range(HIGH.x, HIGH.y).length())
	if level > SILENCE:
		if level > _average * 1.25 and _since_beat > MIN_GAP:
			_since_beat = 0.0
			beat.emit()
			for turn: int in roundi(randi_range(PER_BEAT.x, PER_BEAT.y) * maxf(amount, 0.3)):
				send()
		elif _until_next <= 0.0:
			_until_next = TRICKLE * randf_range(0.6, 1.4) / maxf(amount, 0.3)
			send()
	_average = lerpf(_average, level, 1.0 - exp(-3.0 * delta))


func _float(index: int, delta: float, amount: float, eyes: Camera3D) -> void:
	var note: MeshInstance3D = _notes[index]
	_ages[index] += delta
	var age: float = _ages[index]
	note.visible = age < _lives[index]
	if not note.visible:
		return
	var at: Vector3 = note.global_position
	_speeds[index] *= exp(-DRAG * delta)
	var drift: Vector3 = Vector3(sin(_time * 0.5 + index * 2.4), 0.6 * sin(_time * 0.8 + index), cos(_time * 0.43 + index * 1.7)) * DRIFT
	drift += Vector3.UP * RISE + Wind.at(at) * 0.35
	at += (_speeds[index] + drift * smoothstep(0.0, 2.0, age)) * delta
	var flat: Vector2 = Vector2(at.x, at.z).limit_length(ROOM) if at.z > -ROOM else Vector2(at.x, at.z)
	note.global_position = Vector3(flat.x, minf(at.y, CEILING), flat.y)
	# Always readable from where one looks, rocking a little, and hopping on the beat.
	var turn: float = 0.0
	if eyes != null:
		var away: Vector3 = eyes.global_position - note.global_position
		turn = atan2(away.x, away.z)
	var hop: float = exp(-_since_beat * 5.0)
	var grown: float = ease(clampf(age / GROW, 0.0, 1.0), 0.35)
	note.global_basis = (Basis(Vector3.UP, turn + 0.35 * sin(_time * 0.7 + index)) * Basis(Vector3.BACK, 0.24 * sin(_time * 1.6 + index * 1.3))
			).scaled(Vector3.ONE * _sizes[index] * maxf(grown, 0.02) * (1.0 + 0.16 * hop))
	note.set_instance_shader_parameter(&"left", smoothstep(0.0, FADE, _lives[index] - age) * smoothstep(0.0, 0.3, amount))
	note.set_instance_shader_parameter(&"hop", hop)
