class_name RecordPlayer
extends Node3D
## Plays records. The deck starts and stops; the crate picks which one.
## RecordLibrary finds the records.

const SPIN: float = TAU * 33.3 / 60.0
const ARM_REST: float = 0.0
const ARM_PLAY: float = deg_to_rad(-27.0)
const ARM_LIFT: float = deg_to_rad(9.0)
## What is on the deck the first time.
const FIRST_TITLE: String = "The Lute of Least Resistance"

var records: Array[RecordData] = []
var current: RecordData
var playing: bool = false

var _busy: bool = false
var _spin_speed: float = 0.0
var _label_material: ShaderMaterial

## Where the music comes out; it looks along +Z.
@onready var horn_mouth: Marker3D = %HornMouth

@onready var _deck: Interactable = $Interactable
@onready var _crate: RecordCrate = %Crate
@onready var _crate_area: Interactable = %Crate/Interactable
@onready var _disc: Node3D = %Disc
@onready var _disc_home: Vector3 = _disc.position
@onready var _arm: Node3D = %Arm
@onready var _horn: Node3D = %Horn
@onready var _sparkle: GPUParticles3D = %Sparkle
@onready var _music: AudioStreamPlayer3D = %Music
@onready var _needle: AudioStreamPlayer3D = %Needle
@onready var _swap_sound: AudioStreamPlayer3D = %SwapSound


func _ready() -> void:
	_label_material = (%Label as MeshInstance3D).material_override as ShaderMaterial
	records = RecordLibrary.load_all()
	var title: String = Progress.recall("record", FIRST_TITLE)
	Progress.saving.connect(func() -> void: Progress.remember("record", current.title))
	var first: int = records.find_custom(func(record: RecordData) -> bool: return record.title == title)
	_crate.fill(records)
	_load_record(records[maxi(first, 0)])
	_crate.set_current(current, false)
	_deck.interacted.connect(_on_deck_used)
	_crate.picked.connect(play)
	($Bump as Bump).bumped.connect(_skip_groove)
	Events.picture_started.connect(_make_way)
	# Files without a loop point simply start over.
	_music.finished.connect(func() -> void:
		if playing:
			_music.play())


func _process(delta: float) -> void:
	_spin_speed = move_toward(_spin_speed, SPIN if playing else 0.0, SPIN * delta * 0.9)
	_disc.rotation.y = fposmod(_disc.rotation.y - _spin_speed * delta, TAU)
	var bounce: float = sin(Time.get_ticks_msec() * 0.0075) * 0.018 if _music.playing else 0.0
	_horn.scale = Vector3.ONE * (1.0 + bounce)


## Puts a record on, changing the disc if needed.
func play(record: RecordData) -> void:
	if _busy or (playing and record == current):
		return
	_set_busy(true)
	if playing:
		await _stop()
	if record != current:
		await _swap(record)
	await _start()
	_set_busy(false)


func _on_deck_used() -> void:
	if not playing:
		play(current)
		return
	if _busy:
		return
	_set_busy(true)
	await _stop()
	Events.remarked.emit("The room remembers it was already making a sound.")
	_set_busy(false)


## Two things talking at once is one too many.
func _make_way() -> void:
	if not playing or _busy:
		return
	_set_busy(true)
	await _stop()
	_set_busy(false)


func _start() -> void:
	playing = true
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_arm, "rotation:x", -ARM_LIFT, 0.25)
	tween.tween_property(_arm, "rotation:y", ARM_PLAY, 0.55)
	tween.tween_property(_arm, "rotation:x", 0.0, 0.35)
	await tween.finished
	_needle.play()
	await get_tree().create_timer(0.7, false).timeout
	_music.pitch_scale = 1.0
	_music.volume_db = current.volume_db
	_music.play()
	Events.record_started.emit(current)
	Events.remarked.emit("%s\n%s" % [current.title, current.remark])


func _stop() -> void:
	playing = false
	Events.record_stopped.emit()
	# Winds down like a hand laid on the disc.
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(_music, "pitch_scale", 0.45, 0.7).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_music, "volume_db", -40.0, 0.75).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.chain().tween_property(_arm, "rotation:x", -ARM_LIFT, 0.2)
	tween.chain().tween_property(_arm, "rotation:y", ARM_REST, 0.45).set_trans(Tween.TRANS_SINE)
	tween.chain().tween_property(_arm, "rotation:x", 0.0, 0.2)
	await tween.finished
	_music.stop()


func _swap(record: RecordData) -> void:
	_swap_sound.play()
	_sparkle.restart()
	var up: Vector3 = _disc_home + Vector3.UP * 0.34
	var tween: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(_disc, "position", up, 0.5).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_disc, "rotation:x", TAU * 0.5, 0.5)
	tween.tween_callback(_load_record.bind(record))
	tween.tween_property(_disc, "rotation:x", TAU, 0.4)
	tween.tween_property(_disc, "position", _disc_home, 0.45).set_ease(Tween.EASE_IN)
	await tween.finished
	_disc.rotation.x = 0.0


func _load_record(record: RecordData) -> void:
	current = record
	_music.stream = record.stream
	_label_material.set_shader_parameter("albedo", record.label_color)


## The needle jumps a groove. The record forgives, but repeats itself.
func _skip_groove(_push: Vector3, strength: float) -> void:
	if _busy or not _music.playing:
		return
	_needle.play()
	_music.seek(maxf(_music.get_playback_position() - 0.9 * strength, 0.0))
	var hop: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	hop.tween_property(_arm, "rotation:x", -ARM_LIFT * 0.6, 0.06)
	hop.tween_property(_arm, "rotation:x", 0.0, 0.14)


func _set_busy(value: bool) -> void:
	_busy = value
	_deck.enabled = not value
	_crate_area.enabled = not value
	_deck.prompt = "Lift the needle" if playing else "Play the record"
	_crate.set_current(current, playing)
