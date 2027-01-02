class_name Storm
extends RefCounted
## The life of a thunderstorm, in seconds since it was called: a cloud grows over the mountains, a dark shelf comes
## across the valley, it breaks, rages, and leaves over the roof. Climate asks it for the air of each moment.
## Everything follows from `age`, which is saved with the room and shared with visitors.

const ID: StringName = &"thunderstorm"
## States for the Codex: its front is in sight, and its back.
const IN_SIGHT: StringName = &"storm:coming"
const PARTING: StringName = &"storm:leaving"
## The cloud over the mountains has its full height.
const GROWN: float = 46.0
## The shelf comes up over the ridge, hangs over the valley, and passes overhead.
const FRONT: Vector3 = Vector3(32.0, 60.0, 78.0)
## Wind, rain and the first close strike.
const BREAKS: float = 71.0
const FULL: float = 86.0
## It begins to move on, light shows under its edge, that edge passes overhead, and all is over.
const LEAVES: float = 400.0
const CLEARS: Vector3 = Vector3(412.0, 455.0, 486.0)
const OVER: float = 500.0
## Once the sun is out behind it, there may be a rainbow.
const BOW: float = 474.0
## The front stands so far up in the sky, in radians from the northern horizon, while it hangs over the valley.
const HANGS: float = 0.62
const LIGHT_UNDER: float = 0.50
const BEHIND: float = 3.6
## The cold wind that runs ahead of the rain: how strong, and when.
const OUTFLOW: float = 2.6
const OUTFLOW_AT: Vector4 = Vector4(64.0, 71.0, 78.0, 94.0)
## Where the cloud stands: compass angle in radians. Also in climate/clouds.gdshaderinc.
const COMPASS: float = 0.30
## How quickly everything about it fades when another weather was asked for.
const FADES: float = 6.0

const GATHERING: WeatherData = preload("res://climate/storm/gathering.tres")
const COMING: WeatherData = preload("res://climate/storm/front.tres")
const PASSING: WeatherData = preload("res://climate/storm/passing.tres")

var age: float = 0.0
## How much of it there is to see, from 0 to 1.
var presence: float = 0.0


func begin() -> void:
	age = 0.0


## `passed` is how much time went by for it, which may be less or more than `delta`.
func advance(delta: float, passed: float, is_on: bool) -> void:
	if is_on:
		age += passed
	presence = move_toward(presence, 1.0 if is_on else 0.0, delta / FADES)


## Straight into the middle of it, for whoever does not want to wait.
func skip() -> void:
	age = maxf(age, FULL)
	presence = 1.0


func is_over() -> bool:
	return age >= OVER


## Tells the Codex, and with it everybody who has something to say about it.
func announce() -> void:
	Codex.set_state(IN_SIGHT, presence > 0.5 and age > FRONT.x and age < BREAKS)
	Codex.set_state(PARTING, presence > 0.5 and age > CLEARS.x)


## Right over the tower.
func rages() -> bool:
	return presence > 0.9 and age > BREAKS and age < LEAVES


## It has passed and only its back can be seen.
func is_leaving() -> bool:
	return age >= LEAVES


## The two moments between which the air is now, and how far it is from one to the other. `calm` is what comes after.
func air(full: WeatherData, calm: WeatherData) -> Array:
	if age < FRONT.y:
		return [GATHERING, COMING, smoothstep(FRONT.x + 6.0, FRONT.y, age)]
	if age < LEAVES:
		return [COMING, full, smoothstep(BREAKS - 3.0, FULL, age)]
	if age < CLEARS.y:
		return [full, PASSING, smoothstep(LEAVES, CLEARS.y - 8.0, age)]
	return [PASSING, calm, smoothstep(CLEARS.y, OVER - 3.0, age)]


## What the cold wind ahead of the rain adds.
func outflow() -> float:
	return OUTFLOW * smoothstep(OUTFLOW_AT.x, OUTFLOW_AT.y, age) * smoothstep(OUTFLOW_AT.w, OUTFLOW_AT.z, age)


## How far the front has come, in radians from the northern horizon over the zenith.
func front() -> float:
	var hangs: float = HANGS * smoothstep(FRONT.x, FRONT.y, age)
	var passes: float = clampf(inverse_lerp(FRONT.y, FRONT.z, age), 0.0, 1.0)
	return hangs + (BEHIND - HANGS) * passes * passes * passes


## The same for the edge behind which the sky is clear again.
func back() -> float:
	var shows: float = LIGHT_UNDER * smoothstep(CLEARS.x, CLEARS.y, age)
	var passes: float = clampf(inverse_lerp(CLEARS.y - 8.0, CLEARS.z, age), 0.0, 1.0)
	return shows + (BEHIND - LIGHT_UNDER) * passes * passes


func grown() -> float:
	return smoothstep(0.0, GROWN, age + 4.0) * (1.0 - smoothstep(FULL, FULL + 10.0, age))


## How far away its lightning strikes, in meters, at least and at most.
func distance() -> Vector2:
	if age < BREAKS:
		return Vector2(520.0, 900.0).lerp(Vector2(260.0, 520.0), smoothstep(FRONT.x, BREAKS, age))
	return Vector2(130.0, 480.0).lerp(Vector2(560.0, 950.0), smoothstep(LEAVES - 40.0, CLEARS.y, age))


## Where a strike of its lightning is, seen from the tower: first in the cloud, then anywhere, at last behind the tower.
func way_of_strike() -> Vector3:
	var compass: float = randf_range(-0.62, 0.62)
	if age < FRONT.y:
		compass = COMPASS + randf_range(-0.16, 0.16)
	elif age > CLEARS.x:
		compass = [-1.0, 1.0].pick_random() * randf_range(0.9, 1.7)
	return Vector3(sin(compass), 0.0, -cos(compass))


## For shaders: front, back, height of the cloud, presence.
func shown() -> Vector4:
	return Vector4(front(), back(), grown(), smoothstep(0.0, 1.0, presence))
