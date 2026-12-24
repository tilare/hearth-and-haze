class_name Fireworks
extends Node3D
## On some nights the village has something to celebrate. What it is, nobody up here ever finds out.
## The host decides when; the whole show follows from one number, so everybody sees the same.

const GROUP: StringName = &"fireworks"
const STATE: StringName = &"fireworks"
## Seconds of clear night before the first show, and between later ones.
const FIRST: Vector2 = Vector2(120.0, 420.0)
const GAP: Vector2 = Vector2(900.0, 1500.0)
const POOL: int = 14
## The meadow behind the village, where they are set off, and how high they burst.
const MEADOW: Vector3 = Vector3(-42.0, -54.0, -206.0)
const MEADOW_SIZE: Vector2 = Vector2(46.0, 7.0)
const HEIGHT: Vector2 = Vector2(76.0, 112.0)
const EYES: Vector3 = Vector3(0.0, 1.6, -7.0)
const SPEED_OF_SOUND: float = 343.0
## In plain view for this long, and one has seen them.
const SEEN_SECONDS: float = 1.0
const COLORS: Array[Color] = [
	Color(1.0, 0.62, 0.22), Color(1.0, 0.32, 0.30), Color(0.72, 0.42, 1.0), Color(0.28, 0.85, 0.80),
	Color(0.45, 0.62, 1.0), Color(1.0, 0.48, 0.72), Color(0.62, 0.92, 0.42), Color(1.0, 0.86, 0.50),
]
const GOLD: Color = Color(1.0, 0.70, 0.30)

## One entry per firework, in order of time: when, what, two colors, from where, how high, how large.
var plan: Array[Dictionary] = []
## How far the show is, or below 0 when there is none.
var elapsed: float = -1.0

var _next: float = 0.0
var _index: int = 0
var _seed: int = 0
var _seen: float = 0.0
var _pool: Array[Firework] = []
## Sounds on their way here: {"due", "sound", "at"}.
var _coming: Array[Dictionary] = []
var _sight: SightData = preload("res://stars/sights/fireworks.tres")

@onready var _voices: Array[AudioStreamPlayer3D] = _find_voices()


func _ready() -> void:
	add_to_group(GROUP)
	_next = randf_range(FIRST.x, FIRST.y)
	Party.room.share(self, {&"begin": [TYPE_INT, TYPE_FLOAT]}, [&"begin"])
	for index: int in POOL:
		var one: Firework = Firework.new()
		add_child(one)
		_pool.append(one)
	_sight.place = MEADOW + Vector3.UP * (HEIGHT.x + HEIGHT.y) * 0.5


func _process(delta: float) -> void:
	_let_sounds_arrive(delta)
	for one: Firework in _pool:
		if not one.is_free() and one.advance(delta, Vector3(0.42, 0.0, -0.12) * Climate.air.wind * 1.6):
			_sound_from("fireworks_burst_%d" % (_index % 3 + 1), one.global_position)
	if elapsed >= 0.0:
		_go_on(delta)
	elif not Party.is_visiting() and is_fit():
		_next -= delta
		if _next <= 0.0:
			start()


## A dark night in which something can be seen, and nobody gets wet.
func is_fit() -> bool:
	var air: WeatherData = Climate.air
	return Climate.look.stars > 0.6 and air.rain < 0.15 and air.snow < 0.35 and air.fog_on_sky < 0.4 and air.wind < 3.0


func start() -> void:
	if elapsed >= 0.0:
		return
	begin(randi() & 0xffffff, 0.0)
	Party.room.tell(self, &"begin", [_seed, elapsed])


func begin(number: int, along: float) -> void:
	_seed = number
	plan = make_plan(number)
	elapsed = along
	_seen = 0.0
	_index = 0
	while _index < plan.size() and plan[_index].time < along - 1.0:
		_index += 1
	Codex.set_state(STATE, true)


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	begin(args[0] as int, clampf(args[1] as float, 0.0, 200.0))


func shared_state() -> Array:
	return [_seed, elapsed] if elapsed >= 0.0 else []


func take_state(now: Array) -> void:
	if now.size() == 2 and now[0] is int and now[1] is float:
		perform(&"begin", now, false)


## A slow beginning, then pictures between flowers, a crowded end, and one last golden willow.
static func make_plan(number: int) -> Array[Dictionary]:
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = number
	var shows: Array[Dictionary] = []
	var pictures: Array[Firework.Shape] = [Firework.Shape.HEART, Firework.Shape.STAR, Firework.Shape.MOON, Firework.Shape.HAT, Firework.Shape.CAT]
	var flowers: Array[Firework.Shape] = [Firework.Shape.PEONY, Firework.Shape.PEONY, Firework.Shape.RING, Firework.Shape.WILLOW, Firework.Shape.PALM]
	for index: int in range(pictures.size() - 1, 0, -1):
		var other: int = dice.randi_range(0, index)
		var kept: Firework.Shape = pictures[index]
		pictures[index] = pictures[other]
		pictures[other] = kept
	var time: float = 0.5
	var add: Callable = func(time_: float, shape: Firework.Shape, size: float) -> void:
		var color: int = dice.randi_range(0, COLORS.size() - 1)
		var picture: bool = shape >= Firework.Shape.HEART
		var side: float = 0.0 if picture else dice.randf_range(-1.0, 1.0)
		shows.append({
			"time": time_, "shape": shape, "size": size,
			"first": GOLD if shape == Firework.Shape.WILLOW else COLORS[color],
			"second": GOLD if shape == Firework.Shape.WILLOW else COLORS[(color + dice.randi_range(1, 4)) % COLORS.size()],
			"from": MEADOW + Vector3(side * MEADOW_SIZE.x * 0.6, 0.0, dice.randf_range(-1.0, 1.0) * MEADOW_SIZE.y),
			"burst": MEADOW + Vector3(side * MEADOW_SIZE.x + dice.randf_range(-5.0, 5.0), HEIGHT.y if picture else dice.randf_range(HEIGHT.x, HEIGHT.y), dice.randf_range(-1.0, 1.0) * MEADOW_SIZE.y),
		})
	for index: int in 3:
		add.call(time, Firework.Shape.PEONY, 0.75 + 0.12 * index)
		time += 3.4
	for index: int in 4:
		add.call(time, pictures[index], 1.0)
		time += 4.2
		for flower: int in 4:
			add.call(time, flowers[dice.randi_range(0, flowers.size() - 1)], dice.randf_range(0.75, 1.05))
			time += dice.randf_range(1.0, 2.4)
		time += 1.4
	time += 1.5
	for index: int in 13:
		add.call(time, flowers[index % flowers.size()], dice.randf_range(0.8, 1.15))
		time += 0.62
	time += 3.2
	add.call(time, Firework.Shape.WILLOW, 1.7)
	return shows


func _go_on(delta: float) -> void:
	elapsed += delta
	while _index < plan.size() and plan[_index].time <= elapsed:
		_set_off(plan[_index], elapsed - (plan[_index].time as float))
		_index += 1
	_notice(delta)
	if _index >= plan.size() and elapsed > (plan[-1].time as float) + 9.0:
		_finish()


func _set_off(what: Dictionary, late: float) -> void:
	for one: Firework in _pool:
		if one.is_free():
			var place: Vector3 = what.burst
			# Pictures face the tower.
			var flat: Vector3 = EYES - place
			one.global_transform = Transform3D(Basis.looking_at(Vector3(-flat.x, 0.0, -flat.z)), place)
			one.launch(what.shape as Firework.Shape, what.first as Color, what.second as Color, _from_seen(one, what.from as Vector3), what.size as float, late)
			if _index % 3 == 0:
				_sound_from("fireworks_rise", what.from as Vector3)
			return


## The launching place in the turned space of the firework.
func _from_seen(one: Firework, from: Vector3) -> Vector3:
	return one.global_position + one.global_basis.inverse() * (from - one.global_position)


func _finish() -> void:
	elapsed = -1.0
	_next = randf_range(GAP.x, GAP.y)
	Codex.set_state(STATE, false)
	_sound_from("fireworks_cheer", MEADOW)


func _notice(delta: float) -> void:
	if _seen < 0.0:
		return
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not camera:
		return
	for one: Firework in _pool:
		if one.is_free() or one.seconds < one.climb or not camera.is_position_in_frustum(one.global_position):
			continue
		var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(camera.global_position, one.global_position, 1)
		var hit: Dictionary = camera.get_world_3d().direct_space_state.intersect_ray(query)
		if hit.is_empty() or str((hit.collider as Node).get_path()).contains("/Window"):
			_seen += delta
			if _seen > SEEN_SECONDS:
				_seen = -1.0
				Events.happened.emit(&"saw:fireworks")
			return


## Sound needs its time to get here.
func _sound_from(sound: String, at: Vector3) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	var way: float = camera.global_position.distance_to(at) if camera else 0.0
	_coming.append({"due": way / SPEED_OF_SOUND, "sound": sound, "at": at})


func _let_sounds_arrive(delta: float) -> void:
	for index: int in range(_coming.size() - 1, -1, -1):
		_coming[index].due -= delta
		if _coming[index].due <= 0.0:
			_play(_coming[index].sound as String, _coming[index].at as Vector3)
			_coming.remove_at(index)


func _play(sound: String, at: Vector3) -> void:
	for voice: AudioStreamPlayer3D in _voices:
		if not voice.playing:
			voice.stream = load("res://assets/audio/effects/%s.wav" % sound)
			voice.global_position = at
			voice.pitch_scale = randf_range(0.90, 1.10)
			voice.play()
			return


func _find_voices() -> Array[AudioStreamPlayer3D]:
	var found: Array[AudioStreamPlayer3D] = []
	for index: int in 6:
		var voice: AudioStreamPlayer3D = AudioStreamPlayer3D.new()
		voice.bus = &"Outside"
		voice.unit_size = 60.0
		voice.max_db = -6.0
		voice.volume_db = -3.0
		voice.max_distance = 900.0
		voice.attenuation_filter_db = 0.0
		add_child(voice)
		found.append(voice)
	return found
