class_name StormNear
extends Node3D
## A thunderstorm within reach of the tower: violet flames on everything that stands out, more of them the longer
## nothing has struck nearby, and whoever looks up into the clouds can call the lightning down with the wand.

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
## How far up one has to look to call it, how far ahead the place is that one looks at, and how long the sky needs.
const LOOKS_UP: float = deg_to_rad(20.0)
const ARM: float = 2.0
const PLACE_SIZE: float = 0.16
const RESTS: float = 25.0
const COMING: StringName = &"storm:coming"
const LEAVING: StringName = &"storm:leaving"
const PROMPT: String = "Call the lightning"
const LINES: Array[String] = [
	"The sky was asked politely, and answered at once.",
	"Every hair on The Wizard stood up to have a better look.",
	"It struck the roof, as agreed. The roof has been through worse, and says so.",
	"For a moment the whole valley had a shadow.",
]

## How full the air is, from 0 to 1.
var charge: float = 0.0

var _rests: float = 0.0
var _told: int = 0
var _use: Interactable
var _aim: Node3D
@onready var _effects: WeatherEffects = get_parent() as WeatherEffects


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
	_aim = Node3D.new()
	add_child(_aim)
	_aim.position = TIP
	_use = Interactable.new()
	_use.name = "Use"
	_use.id = &"storm"
	_use.prompt = PROMPT
	_use.enabled = false
	_use.collision_layer = 0
	_use.collision_mask = 0
	_use.monitoring = false
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "Shape"
	shape.shape = SphereShape3D.new()
	(shape.shape as SphereShape3D).radius = PLACE_SIZE
	_use.add_child(shape)
	add_child(_use)
	_use.interacted.connect(func() -> void: Events.spell_requested.emit(Wand.CALL, _aim, Party.room.ask.bind(self, &"call")))
	Party.room.share(self, {&"call": []})


func _process(delta: float) -> void:
	_rests = maxf(_rests - delta, 0.0)
	var storm: Storm = Climate.storm
	var is_near: bool = storm.presence > 0.9 and storm.age > Storm.BREAKS - AHEAD and storm.age < Storm.LEAVES
	charge = minf(charge + delta / FILLS, 1.0) if is_near else maxf(charge - delta / EMPTIES, 0.0)
	Codex.set_state(COMING, storm.presence > 0.5 and storm.age > Storm.FRONT.x and storm.age < Storm.BREAKS)
	Codex.set_state(LEAVING, storm.presence > 0.5 and storm.age > Storm.CLEARS.x)
	Elmo.strength = smoothstep(0.1, 1.0, charge) * (1.0 - Trips.opened())


func _physics_process(_delta: float) -> void:
	var eyes: Camera3D = get_viewport().get_camera_3d()
	if not eyes:
		return
	var way: Vector3 = -eyes.global_basis.z
	_use.enabled = Climate.storm.rages() and _rests <= 0.0 and way.y > sin(LOOKS_UP) \
			and eyes.global_position.z < WeatherEffects.ARCH_Z and Wind.calm.w <= 0.0 \
			and Trips.amount(&"shrink") < Interactor.TINY_ENOUGH and Trips.opened() < 0.1
	# Even one that cannot be used would hide what is behind it from the look.
	_use.collision_layer = Interactable.LAYER if _use.enabled else 0
	# Straight ahead, whatever is there, so that only sky lets one look at it.
	_use.global_position = eyes.global_position + way * ARM


## Something struck close by.
func discharge() -> void:
	charge *= LEFT


func perform(_action: StringName, _args: Array, mine: bool) -> void:
	# Two at once call one bolt.
	var is_heard: bool = Climate.storm.rages() and _rests <= 0.0
	_rests = RESTS
	if not is_heard:
		return
	if not Party.is_visiting():
		_effects.strike_tower()
	if mine:
		Events.happened.emit(&"lightning_called")
		await get_tree().create_timer(2.4, false).timeout
		Events.remarked.emit(LINES[_told % LINES.size()])
		_told += 1
