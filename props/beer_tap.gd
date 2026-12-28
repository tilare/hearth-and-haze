class_name BeerTap
extends Node3D
## The keg's tap. The stream leaves the spout, lands on the beer in the mug and
## rises with it, then breaks off and falls when the tap closes.

const HANDLE_OPEN: float = deg_to_rad(75.0)
const HANDLE_SECONDS: float = 0.25
const FALL_SECONDS: float = 0.16

## How far below the spout the stream starts and ends.
var _head: float = 0.0
var _tail: float = 0.0
var _mug: Tankard

@onready var _handle: Node3D = %Handle
@onready var _spout: Node3D = %Spout
@onready var _stream: Node3D = %Stream
@onready var _splash: GPUParticles3D = %Splash
@onready var _drip: Node3D = %Drip
@onready var _sound: AudioStreamPlayer3D = %PourSound


func _ready() -> void:
	_stream.hide()
	_drip.hide()
	_splash.emitting = false


func _process(_delta: float) -> void:
	if not _stream.visible:
		return
	if _mug:
		_head = _depth_to_beer()
		_splash.position.y = -_head
	_stream.position.y = -_tail
	_stream.scale.y = maxf(_head - _tail, 0.001)


## Fills the mug, which must already be under the spout.
func pour(mug: Tankard, seconds: float) -> void:
	_sound.play()
	var opening: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	opening.tween_property(_handle, "rotation:x", HANDLE_OPEN, HANDLE_SECONDS)
	await opening.finished

	_head = 0.0
	_tail = 0.0
	_stream.show()
	var falling: Tween = create_tween()
	var depth: float = _drop_to(mug)
	falling.tween_property(self, "_head", depth, FALL_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await falling.finished

	_mug = mug
	_splash.emitting = true
	var filling: Tween = create_tween()
	filling.tween_property(mug, "fill", 1.0, seconds)
	filling.parallel().tween_property(_handle, "rotation:x", 0.0, HANDLE_SECONDS).set_delay(seconds - HANDLE_SECONDS)
	await filling.finished

	_splash.emitting = false
	_mug = null
	var ending: Tween = create_tween()
	ending.tween_property(self, "_tail", _head, FALL_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await ending.finished
	_stream.hide()
	_let_drip(_head)


func _depth_to_beer() -> float:
	return _drop_to(_mug)


## Down to the beer in the measures of the spout, which is smaller in smaller places.
func _drop_to(mug: Tankard) -> float:
	return (_spout.global_position.y - mug.beer_surface().y) / _spout.global_basis.get_scale().y


## One last drop.
func _let_drip(depth: float) -> void:
	_drip.show()
	_drip.position.y = 0.0
	_drip.scale = Vector3.ONE * 0.1
	var tween: Tween = create_tween()
	tween.tween_property(_drip, "scale", Vector3.ONE, 0.5)
	tween.tween_property(_drip, "position:y", -depth, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_drip.hide)
