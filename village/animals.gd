class_name ValleyAnimals
extends Node3D
## Sheep, cows, hens, ducks, deer and two dogs. A herd wanders over its own piece of land; where each of them goes
## next follows from the time, so everybody who looks sees the same. village/plan.tres says who lives where.

const PLAN: VillagePlan = preload("res://village/plan.tres")
## When everybody lies down, and gets up again; deer keep other hours.
const NIGHT: Vector2 = Vector2(0.575, 0.985)
const DEER_HOURS: Array[Vector2] = [Vector2(0.92, 1.0), Vector2(0.0, 0.11), Vector2(0.43, 0.63)]
const DEER: StringName = &"deer"
const DUCK: StringName = &"duck"
const HEN: StringName = &"hen"
const NOWHERE: Vector3 = Vector3(0.0, -5000.0, 0.0)
const DOG_PACE: float = 3.4
const DOG_ROOM: float = 1.35
const DOG_SIZE: float = 1.2
const STEPS: Dictionary[StringName, float] = {&"sheep": 7.0, &"cow": 4.6, &"hen": 26.0, &"duck": 0.0, &"deer": 5.0, &"dog": 9.0}
## What the telescope has something to say about, and which of a herd it is about.
const SIGHTS: Dictionary[StringName, SightData] = {
	&"sheep": preload("res://stars/sights/folk_sheep.tres"), &"cow": preload("res://stars/sights/folk_cows.tres"),
	&"hen": preload("res://stars/sights/folk_hens.tres"), &"duck": preload("res://stars/sights/folk_ducks.tres"),
	&"deer": preload("res://stars/sights/folk_deer.tres"), &"dog": preload("res://stars/sights/folk_dog.tres"),
}

@export var villagers: Villagers

var beasts: Array[Beast] = []
var dogs: Array[Beast] = []

var _land: LandShadow
var _clock: float = 0.0
var _until_seen: float = 0.0


## One animal.
class Beast:
	var node: MeshInstance3D = MeshInstance3D.new()
	var herd: HerdData
	var kind: StringName
	var bed: Vector3
	var lot: float
	var size: float
	var at: Vector3
	var goal: Vector3
	var is_abed: bool = false
	var facing: float = 0.0
	var walked: float = 0.0
	var stride: float = 0.0
	var grazing: float = 0.0
	var lying: float = 0.0
	## For dogs: whom they follow, and where that one has been.
	var follows: Villager
	var trail: PackedVector3Array = []

	func tell(what: StringName, value: float) -> void:
		node.set_instance_shader_parameter(what, value)


func _ready() -> void:
	var count: int = 0
	for herd: HerdData in PLAN.herds:
		for index: int in herd.models.size():
			count += 1
			var one: Beast = _make(herd.models[index], herd.kind, fposmod(float(count) * 0.61803, 1.0))
			one.herd = herd
			one.bed = herd.beds[index]
			one.size = herd.size * lerpf(0.90, 1.08, fposmod(one.lot * 7.0, 1.0))
			beasts.append(one)
	for id: StringName in PLAN.dogs:
		var dog: Beast = _make(PLAN.dogs[id], &"dog", 0.3 + 0.4 * dogs.size())
		dog.follows = villagers.person(id)
		dog.size = DOG_SIZE
		dogs.append(dog)
	Events.slow_changes_skipped.connect(settle)
	settle.call_deferred()


func _make(model: String, kind: StringName, lot: float) -> Beast:
	var one: Beast = Beast.new()
	one.node.mesh = load(model) as Mesh
	one.node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	one.node.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	one.node.extra_cull_margin = 0.5
	one.kind = kind
	one.lot = lot
	add_child(one.node)
	one.tell(&"late", lot)
	return one


func _process(delta: float) -> void:
	if not _land:
		return
	var turned: float = fposmod(Climate.clock - _clock, 1.0)
	_clock = Climate.clock
	var passed: float = maxf(delta, turned * Climate.DAY_SECONDS) if turned < 0.9 else delta
	for one: Beast in beasts:
		_think(one)
		_move(one, passed, delta)
	for dog: Beast in dogs:
		_follow(dog, passed, delta)
	_until_seen -= delta
	if _until_seen <= 0.0:
		_until_seen = 0.5
		_show_sights()


func settle() -> void:
	_land = get_tree().get_first_node_in_group(LandShadow.GROUP) as LandShadow
	_clock = Climate.clock
	for one: Beast in beasts:
		_think(one)
		one.at = one.goal
		one.facing = one.lot * TAU
		one.lying = 1.0 if one.is_abed and one.kind != DUCK else 0.0
		one.tell(&"lying", one.lying)
		one.node.visible = not (one.is_abed and one.herd.hides)
		_stand(one)
	for dog: Beast in dogs:
		dog.trail = []
		var beside: Vector3 = dog.follows.place.way[dog.follows.place.way.size() - 1] if dog.follows.is_inside() else dog.follows.feet() + Vector3(1.1, 0.0, 0.5)
		if dog.follows.is_inside():
			for spot: Vector3 in dog.follows.place.way:
				beside = spot
				if absf(spot.y - _ground(spot)) < 0.1:
					break
		dog.at = beside
		_stand(dog)


func _ground(place: Vector3) -> float:
	return _land.ground_at(place) + 70.0


func _is_out(one: Beast) -> bool:
	var air: WeatherData = Climate.air
	if one.kind == DEER:
		return air.wind < 2.5 and DEER_HOURS.any(func(when: Vector2) -> bool: return Climate.clock >= when.x and Climate.clock < when.y)
	var late: float = one.lot * 0.012
	var is_day: bool = Climate.clock < NIGHT.x + late or Climate.clock > NIGHT.y + late
	if one.kind == DUCK:
		return is_day
	return is_day and air.rain < 0.45 and air.snow < 0.6 and not (one.kind == HEN and Climate.snow_cover > 0.5)


## Somewhere on their land, a new place every so often.
func _think(one: Beast) -> void:
	one.is_abed = not _is_out(one)
	if one.is_abed:
		one.goal = one.bed
		return
	var span: float = lerpf(one.herd.rest.x, one.herd.rest.y, one.lot)
	var slot: float = floorf((float(Climate.nights) + Climate.clock) * Climate.DAY_SECONDS / span + one.lot * 9.0)
	var side: float = fposmod(sin(slot * 12.9898 + one.lot * 311.7) * 43758.5453, 1.0) * 2.0 - 1.0
	var deep: float = fposmod(sin(slot * 39.346 + one.lot * 127.1) * 24634.6345, 1.0) * 2.0 - 1.0
	var turned: float = deg_to_rad(one.herd.yaw)
	var off: Vector2 = Vector2(side, deep) * one.herd.half
	one.goal = one.herd.middle + Vector3(off.x * cos(turned) + off.y * sin(turned), 0.0, -off.x * sin(turned) + off.y * cos(turned))
	one.goal = _around(one, one.goal)


## Nobody walks through the trough.
func _around(one: Beast, place: Vector3) -> Vector3:
	for shun: Vector3 in one.herd.shuns:
		var off: Vector2 = Vector2(place.x - shun.x, place.z - shun.z)
		if off.length() < shun.y:
			off = (off.normalized() if off.length() > 0.01 else Vector2.RIGHT) * shun.y
			place.x = shun.x + off.x
			place.z = shun.z + off.y
	return place


func _move(one: Beast, passed: float, delta: float) -> void:
	var step: Vector3 = Vector3(one.goal.x - one.at.x, 0.0, one.goal.z - one.at.z)
	var far: float = step.length()
	var moves: bool = far > 0.15
	if moves:
		one.node.show()
		var meters: float = minf(one.herd.pace * passed * (1.6 if one.is_abed else 1.0), far)
		one.at = one.at + step * (meters / far)
		if not one.is_abed:
			one.at = _around(one, one.at)
		one.facing = lerp_angle(one.facing, atan2(step.x, step.z), 1.0 - exp(-2.2 * delta))
		_step(one, meters)
	elif one.is_abed and one.herd.hides:
		one.node.hide()
	_pose(one, moves, one.is_abed and not moves, delta)
	if moves:
		_stand(one)


func _follow(dog: Beast, passed: float, delta: float) -> void:
	if not dog.follows.is_inside():
		var there: Vector3 = dog.follows.feet()
		if (dog.trail.is_empty() and dog.at.distance_to(there) > DOG_ROOM * 1.6) or (not dog.trail.is_empty() and dog.trail[-1].distance_to(there) > 0.6):
			dog.trail.append(there)
	var meters: float = DOG_PACE * passed
	var moves: bool = false
	var keeps: float = DOG_ROOM if not dog.follows.is_inside() else DOG_ROOM * 1.6
	while meters > 0.0 and not dog.trail.is_empty() and dog.at.distance_to(dog.follows.feet()) > keeps:
		var step: Vector3 = dog.trail[0] - dog.at
		var far: float = step.length()
		var goes: float = minf(meters, far)
		if far > 0.001:
			dog.at += step * (goes / far)
			dog.facing = lerp_angle(dog.facing, atan2(step.x, step.z), 1.0 - exp(-7.0 * delta))
			_step(dog, goes)
			moves = true
		meters -= maxf(goes, 0.01)
		if goes >= far:
			dog.trail.remove_at(0)
	if not moves and dog.at.distance_to(dog.follows.feet()) <= keeps:
		dog.trail.clear()
	_pose(dog, moves, not moves and not dog.follows.is_walking() and dog.follows.place.dwell > 0.0, delta)
	if moves:
		_stand(dog)


func _step(one: Beast, meters: float) -> void:
	one.walked = fposmod(one.walked + meters * STEPS[one.kind], TAU * 64.0)
	one.tell(&"walked", one.walked)


func _pose(one: Beast, moves: bool, lies: bool, delta: float) -> void:
	var stride: float = move_toward(one.stride, 1.0 if moves else 0.0, delta * 3.0)
	if stride != one.stride:
		one.stride = stride
		one.tell(&"stride", stride)
	var lying: float = move_toward(one.lying, 1.0 if lies and one.kind != DUCK else 0.0, delta * 0.7)
	if lying != one.lying:
		one.lying = lying
		one.tell(&"lying", lying)
	var eats: bool = not moves and not lies and one.kind != &"dog" and fposmod(one.lot * 17.0 + floorf(Climate.clock * 90.0) * 0.37, 1.0) < 0.75
	var grazing: float = move_toward(one.grazing, 1.0 if eats else 0.0, delta * 0.8)
	if grazing != one.grazing:
		one.grazing = grazing
		one.tell(&"grazing", grazing)


func _stand(one: Beast) -> void:
	var place: Vector3 = one.at
	if one.kind == DUCK:
		place.y = maxf(one.herd.middle.y, _ground(one.at))
	elif one.kind != &"dog":
		place.y = _ground(one.at)
	one.at.y = place.y
	one.node.position = place
	one.node.basis = Basis(Vector3.UP, one.facing).scaled_local(Vector3.ONE * one.size)


func _show_sights() -> void:
	for sight: SightData in SIGHTS.values():
		sight.place = NOWHERE
	for one: Beast in beasts:
		# The first of every kind that is out; south of the tower no telescope reaches them.
		var sight: SightData = SIGHTS[one.kind]
		if sight.place == NOWHERE and one.node.visible and one.at.z < -20.0:
			sight.place = to_global(one.at + Vector3.UP * 0.6 * one.size)
	for dog: Beast in dogs:
		if dog.lying > 0.5:
			var sight: SightData = SIGHTS[&"dog"]
			sight.place = to_global(dog.at + Vector3.UP * 0.4)
