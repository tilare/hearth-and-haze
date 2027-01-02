class_name FloatingCandle
extends Node3D
## Drifts lazily up and down around where it was placed. Answers one string of the
## lute, nods off with the fire, and knows how to waltz.

const FLARE_SECONDS: float = 0.9
const FLARE_HOP: float = 0.09
const FLARE_GLOW: float = 1.1
const DROWSY_GLOW: float = 0.3
## With this tea in the player, the candles settle down as well.
const CALMING: StringName = &"tea:dusk_chamomile"
const CALM_GLOW: float = 0.55
## Nobody likes a lit candle at the pictures.
const FILM: StringName = &"picture"
const FILM_GLOW: float = 0.3
const WALTZ_HOP: float = 0.14
## With a wizard who dances they only nod along.
const NOD_HOP: float = 0.045
## Candles keep out of the way of heads, politely.
const SHY_REACH: float = 0.95
const SHY_STEP: float = 0.55
const LANDING_REACH: float = 4.0

@export var height: float = 0.12
@export var speed: float = 0.45

var _time: float = randf() * TAU * 4.0
## Counts down from 1 after a note.
var _flare: float = 0.0
## Progress of the waltz, or 1 when not dancing.
var _waltz: float = 1.0
var _drowsy: float = 0.0
var _drowsy_seconds: float = 0.0
var _calm: float = 0.0
var _nods: float = 0.0
var _hushed: float = 0.0
var _dodge: Vector3 = Vector3.ZERO
## Counts down from 1 after a heavy landing below.
var _startled: float = 0.0

@onready var _base: Vector3 = position
@onready var _light: FlickerLight = get_node_or_null("Light") as FlickerLight
@onready var _flame: Node3D = $Part3


func _ready() -> void:
	Events.note_played.connect(_on_note_played)
	Events.tower_struck.connect(func() -> void: _startled = 1.0)
	Events.melody_played.connect(_on_melody_played)
	Events.fire_changed.connect(func(_lit: bool) -> void: _drowsy_seconds = 0.0)
	Events.happened.connect(_on_happened)
	Events.landed.connect(_on_landed)


func _process(delta: float) -> void:
	_time += delta * speed
	_flare = maxf(_flare - delta / FLARE_SECONDS, 0.0)
	_waltz = minf(_waltz + delta / Waltz.SECONDS, 1.0)
	_drowsy_seconds -= delta
	_drowsy = move_toward(_drowsy, 1.0 if _drowsy_seconds > 0.0 else 0.0, delta * 0.35)
	_calm = move_toward(_calm, 1.0 if Codex.holds(CALMING) else 0.0, delta * 0.2)
	_hushed = move_toward(_hushed, 1.0 if Codex.holds(FILM) else 0.0, delta * 0.35)
	# One turn around the room, ending where it began.
	var place: Vector3 = _base.rotated(Vector3.UP, TAU * smoothstep(0.0, 1.0, _waltz))
	var dancing: float = smoothstep(0.0, 0.08, _waltz) * smoothstep(1.0, 0.92, _waltz)
	place.y += sin(_time) * height + sin(_flare * PI) * FLARE_HOP
	place.y += Waltz.lift(_waltz) * WALTZ_HOP * dancing
	_nods = move_toward(_nods, 1.0 if Party.anyone_dances() else 0.0, delta * 0.6)
	var beats: float = DanceBeat.now().x if _nods > 0.0 else 0.0
	# Every other one the other way.
	var swing: float = sin(PI * beats + PI * (get_index() % 2)) * _nods * (1.0 - dancing)
	place.y += absf(swing) * NOD_HOP
	_startled = maxf(_startled - delta / 1.4, 0.0)
	place.y += sin(_startled * TAU * 1.5) * 0.05 * _startled
	_step_aside(place, delta)
	position = place + _dodge
	rotation.z = sin(_time * 0.7) * 0.06 + sin(Waltz.beats(_waltz) * PI / 3.0) * 0.22 * dancing + swing * 0.13
	var brightness: float = (1.0 + _flare * _flare * FLARE_GLOW) * lerpf(1.0, DROWSY_GLOW, _drowsy) \
			* lerpf(1.0, CALM_GLOW, _calm) * lerpf(1.0, FILM_GLOW, _hushed)
	_flame.scale = Vector3.ONE * lerpf(0.55, 1.0, minf(brightness, 1.0)) * (1.0 + _flare * _flare * 0.5)
	if _light:
		_light.intensity = brightness


func _step_aside(place: Vector3, delta: float) -> void:
	var here: Vector3 = (get_parent() as Node3D).to_global(place)
	var aside: Vector3 = Vector3.ZERO
	for head: Vector3 in Party.heads():
		var away: Vector3 = here - head
		aside += away.normalized() * (1.0 - smoothstep(0.35, SHY_REACH, away.length()))
	_dodge = _dodge.lerp(aside.limit_length(1.0) * SHY_STEP, 1.0 - exp(-3.5 * delta))


func _on_landed(place: Vector3, _speed: float) -> void:
	if place.distance_to(Vector3(global_position.x, place.y, global_position.z)) < LANDING_REACH:
		_startled = 1.0


func _on_note_played(string: int, _from: Vector3) -> void:
	if string % get_parent().get_child_count() == get_index():
		_flare = 1.0


func _on_melody_played(melody: MelodyData) -> void:
	if melody.id == &"toads_waltz" and _waltz >= 1.0:
		_waltz = 0.0
	elif melody.id == &"lullaby":
		_drowsy_seconds = Fireplace.DOZE_SECONDS


## Everyone takes a bow.
func _on_happened(moment: StringName) -> void:
	if moment == &"recital":
		_flare = 1.0
