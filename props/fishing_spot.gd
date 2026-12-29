class_name FishingSpot
extends Node3D
## A holder on the railing for a rod, and the hole in the air that its line goes into.

const GROUP: StringName = &"fishing_spot"
const PROMPTS: Dictionary[FishingRod.Stage, String] = {
	FishingRod.Stage.IDLE: "Take the fishing rod",
	FishingRod.Stage.CASTING: "Take the rod, the line is out",
	FishingRod.Stage.WAITING: "Take the rod, the line is out",
	FishingRod.Stage.BITE: "Something is on the line",
}

@onready var _home: ItemHome = %RodHome
@onready var _rod: FishingRod = _home.item as FishingRod
@onready var _use: Interactable = $Interactable


func _ready() -> void:
	add_to_group(GROUP)
	_rod.portal = %Portal
	Party.room.share(self, {&"line": [TYPE_INT, TYPE_FLOAT, TYPE_STRING], &"parted": [TYPE_STRING, TYPE_VECTOR3, TYPE_BOOL], &"fill": []}, [&"fill"])
	_rod.line_changed.connect(func() -> void: Party.room.tell(self, &"line", _line()))
	_rod.parted.connect(func(data: CatchData, from: Vector3, kept: bool) -> void:
		Party.room.tell(self, &"parted", [String(data.id), from, kept]))


func _line() -> Array:
	return [_rod.stage, _rod.out, String(_rod.caught.id) if _rod.caught else ""]


## For the debug menu: every keepsake at once, each in its place.
func add_keepsakes() -> void:
	Party.room.ask(self, &"fill")


func _add_keepsakes(mine: bool) -> void:
	var added: int = 0
	for keepsake: Keepsake in get_tree().get_nodes_in_group(Keepsake.GROUP):
		added += int(keepsake.add())
	if added > 0 and mine:
		Events.happened.emit(&"keepsake")
		Events.happened.emit(&"keepsakes_all")


## What another wizard does with the rod, and what becomes of their catch.
func perform(action: StringName, args: Array, mine: bool) -> void:
	if action == &"fill":
		_add_keepsakes(mine)
		return
	if action == &"line":
		_rod.follow(args[0], args[1], args[2])
		return
	var data: CatchData = CatchLibrary.find(StringName(args[0] as String))
	if not data:
		return
	_rod.count_catch(data)
	if args[2]:
		Party.shown.echo(Events.catch_landed.emit.bind(data, args[1]))
	else:
		_rod.throw_back(data, args[1])


func shared_state() -> Array:
	return _line()


func take_state(now: Array) -> void:
	perform(&"line", now, false)


func _process(_delta: float) -> void:
	_use.prompt = PROMPTS.get(_rod.stage, PROMPTS[FishingRod.Stage.IDLE])
