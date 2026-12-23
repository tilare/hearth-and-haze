class_name ItemHome
extends Node3D
## Where a held item rests. The item is this node's child until it is taken.

signal taken
signal returned

@export var item: HeldItem
## Optional: takes the item directly. Leave empty if the prop decides when.
@export var interactable: Interactable
## There is one for all wizards together. Of everything else each has their own.
@export var only_one: bool = false


func _ready() -> void:
	item.set_held(false)
	if interactable:
		interactable.interacted.connect(request)
	if only_one:
		Party.room.share_use(self)


func is_away() -> bool:
	return item.get_parent() != self


func request() -> void:
	if only_one:
		Party.room.claim(self, Events.item_requested.emit.bind(self))
	else:
		Events.item_requested.emit(self)


## Whether the player is using it. See SharedRoom.
func is_used() -> bool:
	return is_away()


## Another wizard began or stopped using it.
func set_taken(taken: bool) -> void:
	item.visible = not taken
	if interactable:
		interactable.taken = taken


## Called by the player's hands.
func give() -> void:
	if interactable:
		interactable.enabled = false
	taken.emit()


func receive() -> void:
	item.reparent(self)
	item.transform = Transform3D.IDENTITY
	if interactable:
		interactable.enabled = true
	returned.emit()
