class_name FishingSpot
extends Node3D
## A holder on the railing for a rod, and the hole in the air that its line goes into.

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
	_rod.portal = %Portal


func _process(_delta: float) -> void:
	_use.prompt = PROMPTS.get(_rod.stage, PROMPTS[FishingRod.Stage.IDLE])
