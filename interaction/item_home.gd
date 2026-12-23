class_name ItemHome
extends Node3D
## Where a held item rests. The item is this node's child until it is taken.

signal taken
signal returned

@export var item: HeldItem
## Optional: takes the item directly. Leave empty if the prop decides when.
@export var interactable: Interactable


func _ready() -> void:
	item.set_held(false)
	if interactable:
		interactable.interacted.connect(request)


func is_away() -> bool:
	return item.get_parent() != self


func request() -> void:
	Events.item_requested.emit(self)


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
