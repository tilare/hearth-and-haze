class_name BrassBell
extends Node3D
## Ringing it clears every effect: one clear note that washes over the room.

const WAVE_SIZE: float = 14.0
const WAVE_SECONDS: float = 2.0

const LINES: Array[String] = [
	"One clear note. The room sits up straight.",
	"Sobriety arrives, looking faintly disappointed.",
	"Everything is exactly as big as it should be. Pity.",
]
const OUTLASTED_LINE: String = "One clear note. The venom hears it out politely and carries on."

var _tween: Tween

@onready var _interactable: Interactable = $Interactable
@onready var _bell: Node3D = %Bell
@onready var _wave: MeshInstance3D = %Wave
@onready var _sound: AudioStreamPlayer3D = %RingSound


func _ready() -> void:
	_wave.hide()
	_interactable.interacted.connect(func() -> void: Events.sober_requested.emit())
	# Also rings when sobering up from the debug menu.
	Events.sober_requested.connect(_ring)


func _ring() -> void:
	_sound.play()
	Events.remarked.emit(OUTLASTED_LINE if Trips.outlasts_bell() else LINES.pick_random())
	if _tween:
		_tween.kill()
	_wave.show()
	_wave.scale = Vector3.ONE * 0.1
	_tween = create_tween().set_parallel()
	_tween.tween_property(_wave, "scale", Vector3.ONE * WAVE_SIZE, WAVE_SECONDS) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_wave, "transparency", 1.0, WAVE_SECONDS).from(0.35)
	_tween.tween_method(_swing, 1.0, 0.0, 2.6)
	_tween.chain().tween_callback(_wave.hide)


func _swing(left: float) -> void:
	_bell.rotation.x = sin((1.0 - left) * 24.0) * left * left * 0.6
