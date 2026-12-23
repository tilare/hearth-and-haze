class_name SmokeTricks
extends Node3D
## Chooses and blows smoke shapes, and notices when a new trick is discovered.
## Every breath is a plain puff unless a shape was chosen for it on the wheel.
## Sits under the camera; its position is where smoke leaves the mouth.

const PUFF_CHARGE: float = 0.12
const BALCONY_Z: float = -6.0
const FULL_DRAW: float = 0.85

@export var library: SmokeLibrary
@export var puff: SmokeShapeData
@export var player: Player

## Position in choices(). 0 is a plain puff.
var selected: int = 0

@onready var _exhale_sound: AudioStreamPlayer = %ExhaleSound
@onready var _unlock_sound: AudioStreamPlayer = %UnlockSound
@onready var _thread_sound: AudioStreamPlayer = %ThreadSound


func _ready() -> void:
	Events.smoke_threaded.connect(_on_threaded)
	Events.smoke_touched_fire.connect(_on_touched_fire)
	Events.dragon_puffed.connect(_on_dragon_puffed)


func unlocked() -> Array[SmokeShapeData]:
	return library.shapes.filter(
			func(shape: SmokeShapeData) -> bool: return shape.unlocked_at_start or Progress.has(shape.progress_id()))


## What the wheel steps through: a plain puff, then every discovered shape.
func choices() -> Array[SmokeShapeData]:
	var list: Array[SmokeShapeData] = [puff]
	list.append_array(unlocked())
	return list


func current() -> SmokeShapeData:
	var list: Array[SmokeShapeData] = choices()
	return list[mini(selected, list.size() - 1)]


func select(step: int) -> void:
	var count: int = choices().size()
	selected = posmod(selected + step, count)
	Events.smoke_shape_selected.emit(current(), selected, count)


## Blows the chosen shape, which has to be chosen again for the next breath.
## A very short draw only makes a puff and keeps the choice.
func exhale(charge: float, tint: Color) -> void:
	if selected == 0:
		exhale_cloud(charge, tint)
		return
	_exhale_sound.pitch_scale = lerpf(1.25, 0.9, charge)
	_exhale_sound.play()
	blow(puff, charge, tint, global_transform)
	if charge < PUFF_CHARGE:
		return
	var shape: SmokeShape = blow(current(), charge, tint, global_transform)
	selected = 0
	Events.smoke_exhaled.emit(shape, charge)
	if shape.kind != SmokeShape.Kind.RING:
		return
	if global_position.z < BALCONY_Z:
		unlock(&"ship")
	elif charge > FULL_DRAW and player.seat and player.seat.get_parent() is Hammock:
		unlock(&"jellyfish")


func exhale_cloud(charge: float, tint: Color) -> void:
	Events.puffed.emit()
	_exhale_sound.pitch_scale = 1.05
	_exhale_sound.play()
	for index: int in 1 + int(charge * 2.99):
		blow(puff, clampf(charge + index * 0.15, 0.0, 1.0), tint, global_transform)


func blow(data: SmokeShapeData, charge: float, tint: Color, from: Transform3D) -> SmokeShape:
	var shape: SmokeShape = data.scene.instantiate() as SmokeShape
	shape.data = data
	shape.tint = tint
	# Lives here but moves on its own.
	shape.top_level = true
	add_child(shape)
	shape.launch(from, charge)
	return shape


func unlock(id: StringName) -> void:
	var data: SmokeShapeData = library.find(id)
	if not Progress.discover(data.progress_id()):
		return
	_unlock_sound.play()
	Events.smoke_shape_unlocked.emit(data)
	Events.remarked.emit("New smoke trick: %s\n%s" % [data.title, data.unlock_remark])


func unlock_all() -> void:
	for shape: SmokeShapeData in library.shapes:
		Progress.discover(shape.progress_id())


func forget_all() -> void:
	for shape: SmokeShapeData in library.shapes:
		Progress.forget(shape.progress_id())
	selected = 0


func _on_threaded(shape: SmokeShape, _hoop: SmokeShape) -> void:
	_thread_sound.play()
	if shape.kind == SmokeShape.Kind.RING:
		unlock(&"leapfrog")


func _on_touched_fire(shape: SmokeShape) -> void:
	if shape.kind == SmokeShape.Kind.RING:
		unlock(&"dragon")


func _on_dragon_puffed(dragon: SmokeShape) -> void:
	var from: Transform3D = Transform3D(dragon.global_basis.orthonormalized(), dragon.global_position)
	from.origin -= from.basis.z * 0.2 * dragon.scale.x
	blow(library.find(&"ring"), 0.0, dragon.tint, from)
