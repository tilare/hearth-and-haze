class_name Balloon
extends Node3D
## The balloon and its station across the river. Three times a day it takes off, goes once around the valley and
## lands where it began; by night and in bad weather it stands there, tied to its posts. Where it is follows from
## the clock, so everybody in company sees the same without a word being sent. Its pilot is one of the villagers.

const GROUP: StringName = &"balloon"
const PLAN: VillagePlan = preload("res://village/plan.tres")
## When it takes off and lands again, on the clock. In between the pilot looks after things.
const FLIGHTS: Array[Vector2] = [Vector2(0.075, 0.222), Vector2(0.268, 0.412), Vector2(0.457, 0.562)]
## Later than this share of a flight it does not take off any more.
const TOO_LATE: float = 0.5
## So many times as fast it catches up when it is late, and turns back when the weather does.
const HURRY: float = 1.6
const FLEE: float = 3.0
const MOST_WIND: float = 1.6
const MOST_CLOUDS: float = 0.5
## From its middle down to the bottom of the basket, and how high the platform is.
const HANGS: float = 14.6
const PLATFORM: float = 0.8
## The way around, above the floor of the valley; it begins and ends with straight up and straight down.
## The third one passes in front of the balcony.
const ROUND: Array[Vector3] = [
	Vector3(72.0, 66.0, -140.0), Vector3(8.0, 84.0, -108.0), Vector3(-82.0, 91.0, -138.0), Vector3(-168.0, 95.0, -212.0),
	Vector3(-132.0, 99.0, -300.0), Vector3(-20.0, 98.0, -318.0), Vector3(90.0, 94.0, -300.0), Vector3(168.0, 84.0, -252.0),
	Vector3(150.0, 66.0, -192.0),
]
const STRAIGHT_UP: float = 24.0
## Share of a flight in which it gathers speed, and loses it again before it lands.
const EASE: float = 0.14
## Below this, land that drifts on Star Tincture takes it along; the same limit as in materials/surface.gdshaderinc.
const ON_LAND: float = 30.0
## So near the tower the pilot waves.
const GREETS: float = 135.0
const TOWER: Vector3 = Vector3(0.0, 72.0, -8.0)

@export var pilot: MeshInstance3D
@export var dock: Node3D
@export var moorings: Node3D
@export var sock: Node3D
@export var glow: ShaderMaterial

## How far along its flight it is, from 0 to 1. At 0 it stands at its station.
var along: float = 0.0

var _sight: SightData = preload("res://stars/sights/balloon.tres")
var _way: Curve3D
var _flight: int = -1
var _clock: float = 0.0
var _time: float = 0.0
var _spin: float = 0.0
var _waves: float = 0.0
var _villagers: Villagers


# Before anybody is ready: the villagers ask for it at once.
func _enter_tree() -> void:
	var foot: Vector3 = PLAN.balloon.origin + Vector3.UP * (PLATFORM + HANGS)
	var stops: Array[Vector3] = [foot, foot + Vector3.UP * STRAIGHT_UP]
	stops.append_array(ROUND)
	stops.append_array([foot + Vector3.UP * STRAIGHT_UP, foot])
	_way = Curve3D.new()
	_way.bake_interval = 1.0
	for index: int in stops.size():
		var bend: Vector3 = Vector3.ZERO
		if index > 0 and index < stops.size() - 1:
			bend = (stops[index + 1] - stops[index - 1]) / 6.0
			# Straight above the station it only goes up or down.
			if index == 1 or index == stops.size() - 2:
				bend = Vector3.UP * signf(bend.y) * STRAIGHT_UP / 3.0
		_way.add_point(stops[index], -bend, bend)


func _ready() -> void:
	dock.transform = PLAN.balloon
	pilot.set_instance_shader_parameter(&"late", 0.4)
	Events.slow_changes_skipped.connect(settle)
	settle()


func _process(delta: float) -> void:
	# Whatever the hourglass skips, it flies through, only faster.
	var turned: float = fposmod(Climate.clock - _clock, 1.0)
	_clock = Climate.clock
	_time += delta
	_fly(maxf(delta, turned * Climate.DAY_SECONDS) if turned < 0.9 else delta)
	_show(delta)


## Where it belongs at this moment, at once.
func settle() -> void:
	_clock = Climate.clock
	_flight = _flight_at(_clock)
	along = 0.0 if _flight < 0 or _is_foul() else _share(_flight)
	if is_node_ready():
		_show(0.0)


func is_out() -> bool:
	return along > 0.0


static func _flight_at(clock: float) -> int:
	for index: int in FLIGHTS.size():
		if clock > FLIGHTS[index].x and clock < FLIGHTS[index].y:
			return index
	return -1


func _share(flight: int) -> float:
	return inverse_lerp(FLIGHTS[flight].x, FLIGHTS[flight].y, _clock)


func _is_foul() -> bool:
	return Climate.air.wind >= MOST_WIND or Climate.air.overcast >= MOST_CLOUDS


func _fly(passed: float) -> void:
	var now: int = _flight_at(_clock)
	if not is_out():
		if now < 0 or _is_foul() or _share(now) > TOO_LATE or not _is_pilot_aboard():
			return
		_flight = now
	# On drifting land it would jump where it leaves the ground.
	if Trips.islands() > 0.0 and position.y < ON_LAND + 4.0:
		return
	var goal: float = _share(now) if now == _flight else 1.0
	var pace: float = HURRY
	if _is_foul():
		goal = roundf(along)
		pace = FLEE
	var long: float = (FLIGHTS[_flight].y - FLIGHTS[_flight].x) * Climate.DAY_SECONDS
	along = move_toward(along, goal, passed * pace / long)
	if along >= 1.0:
		along = 0.0


func _is_pilot_aboard() -> bool:
	if not _villagers:
		_villagers = get_tree().get_first_node_in_group(Villagers.GROUP) as Villagers
	return _villagers != null and _villagers.is_pilot_aboard()


## From a share of the flight to a share of the way: slow where it leaves and where it lands.
static func _eased(share: float) -> float:
	var near: float = minf(share, 1.0 - share)
	var gone: float = near * near / (2.0 * EASE) if near < EASE else near - EASE * 0.5
	gone /= 1.0 - EASE
	return gone if share < 0.5 else 1.0 - gone


func _show(delta: float) -> void:
	var foot: Vector3 = PLAN.balloon.origin + Vector3.UP * PLATFORM
	var place: Vector3 = _way.sample_baked(_eased(along) * _way.get_baked_length(), true)
	var free: float = smoothstep(1.0, 30.0, place.y - foot.y - HANGS)
	var wind: float = clampf(Climate.seen_air.wind, 0.3, 4.0)
	_spin += delta * 0.02 * free
	# It leans with the wind, around the basket: on the ground that stands still.
	var lean: float = wind * lerpf(0.011, 0.006, free) * (1.0 + 0.6 * sin(_time * 0.5) + 0.3 * sin(_time * 1.13))
	var axis: Vector3 = Vector3(Valley.WIND_WAY.y, 0.0, -Valley.WIND_WAY.x).normalized()
	basis = Basis(axis, lean) * Basis(Vector3.UP, _spin)
	position = place + Vector3.DOWN * HANGS + basis.y * HANGS + Vector3.UP * sin(_time * 0.21) * 2.0 * free
	moorings.visible = not is_out()
	_hang_sock(wind)
	var aboard: bool = is_out() or _is_pilot_aboard()
	# He rides along with the land below him, wherever that drifts.
	pilot.visible = aboard and (Trips.islands() <= 0.0 or position.y < ON_LAND)
	_greet(delta)
	# The burner, now and then, and more often while it climbs.
	var climbs: bool = is_out() and along < 0.15
	var burn: float = smoothstep(0.1 if climbs else 0.8, 1.0, sin(_time * (1.1 if climbs else 0.55))) if aboard else 0.0
	glow.set_shader_parameter("emission_energy", burn * lerpf(0.25, 1.0, Climate.seen_look.village_lights) * 1.1)
	_sight.place = global_position


func _hang_sock(wind: float) -> void:
	var gust: float = 0.10 * sin(_time * 1.7) + 0.06 * sin(_time * 3.1)
	var droop: float = clampf(1.25 - wind * 0.55 + gust, 0.06, 1.35)
	var way: float = atan2(-Valley.WIND_WAY.y, Valley.WIND_WAY.x) + 0.25 * sin(_time * 0.37) + gust
	sock.global_basis = Basis(Vector3.UP, way) * Basis(Vector3.BACK, -droop)


func _greet(delta: float) -> void:
	var tower: Vector3 = TOWER - position
	var waving: bool = is_out() and tower.length() < GREETS and sin(_time * 0.6) > -0.2
	_waves = move_toward(_waves, 1.0 if waving else 0.0, delta * 1.5)
	pilot.set_instance_shader_parameter(&"pose", float(Villager.Pose.STAND))
	pilot.set_instance_shader_parameter(&"next_pose", float(Villager.Pose.WAVE))
	pilot.set_instance_shader_parameter(&"changing", _waves)
	pilot.rotation.y = atan2(tower.x, tower.z) - _spin
