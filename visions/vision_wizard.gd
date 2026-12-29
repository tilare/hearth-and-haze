class_name VisionWizard
extends Node3D
## A wizard inside a vision. They wear whatever The Wizard wears, which nobody mentions.
## Looks along +Z.

## Where they look: to the side and up.
@export var look: Vector2 = Vector2.ZERO
@export var tired: float = 0.0
@export var surprise: float = 0.0
## What they do now and then, out of WizardMotion.GESTURES.
@export var habits: Array[StringName] = []
@export var habit_gap: float = 6.0

var _next: float = 2.0
var _count: int = 0

@onready var _figure: WizardFigure = $Figure
@onready var _motion: WizardMotion = $Motion


func _ready() -> void:
	WizardFigure.dress_like_own(_figure)
	_motion.restless = false
	_motion.look = look


func _process(delta: float) -> void:
	_motion.tired = tired
	_motion.surprise = surprise
	_next -= delta
	if _next <= 0.0 and not habits.is_empty():
		_next = habit_gap
		_motion.act(habits[_count % habits.size()])
		_count += 1
	_motion.advance(delta)
