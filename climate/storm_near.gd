class_name StormNear
extends Node3D
## A thunderstorm within reach of the tower: violet flames on everything that stands out, more of them the longer
## nothing has struck nearby.

## The tip of the tower's roof, and the other places where flames stand, with their size.
const TIP: Vector3 = Vector3(0.70, 13.85, 0.16)
const PLACES: Dictionary[Vector3, float] = {
	TIP: 1.9, Vector3(-3.09, 1.26, -5.73): 0.20, Vector3(-1.45, 1.53, -7.94): 0.15, Vector3(-5.78, 2.40, -5.70): 0.26,
}
## Small ones run along both railings: middle with the height as y, radius, and from where to where and how far apart,
## in degrees from north to east (dev/props36/make_masonry.py).
const RAILINGS: Array[Array] = [
	[Vector3(-4.73, 0.80, -7.123), 2.15, -176.0, 74.0, 13.0],
	[Vector3(0.0, 1.06, -5.9), 3.1, -54.0, 98.0, 9.5],
]
const ON_RAILING: Vector2 = Vector2(0.07, 0.15)
## Seconds until the air is full again.
const FILLS: float = 24.0
const EMPTIES: float = 3.0
## How much is left after a strike.
const LEFT: float = 0.12
## The flames announce the first strike this many seconds before it.
const AHEAD: float = 12.0
const COMING: StringName = &"storm:coming"
const LEAVING: StringName = &"storm:leaving"

## How full the air is, from 0 to 1.
var charge: float = 0.0


func _ready() -> void:
	for place: Vector3 in PLACES:
		var flame: Elmo = Elmo.make(PLACES[place])
		add_child(flame)
		flame.position = place
	for railing: Array in RAILINGS:
		var angle: float = railing[2]
		while angle < (railing[3] as float):
			var flame: Elmo = Elmo.make(randf_range(ON_RAILING.x, ON_RAILING.y))
			add_child(flame)
			var around: float = deg_to_rad(angle + randf_range(-3.0, 3.0))
			flame.position = (railing[0] as Vector3) + Vector3(sin(around), 0.0, -cos(around)) * (railing[1] as float)
			angle += railing[4] as float


func _process(delta: float) -> void:
	var storm: Storm = Climate.storm
	var is_near: bool = storm.presence > 0.9 and storm.age > Storm.BREAKS - AHEAD and storm.age < Storm.LEAVES
	charge = minf(charge + delta / FILLS, 1.0) if is_near else maxf(charge - delta / EMPTIES, 0.0)
	Codex.set_state(COMING, storm.presence > 0.5 and storm.age > Storm.FRONT.x and storm.age < Storm.BREAKS)
	Codex.set_state(LEAVING, storm.presence > 0.5 and storm.age > Storm.CLEARS.x)
	Elmo.strength = smoothstep(0.1, 1.0, charge) * (1.0 - Trips.opened())


## Something struck close by.
func discharge() -> void:
	charge *= LEFT
