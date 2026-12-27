class_name RecordCrate
extends Node3D
## A crate of sleeves to flip through. Lean in, go through the records or the styles, and
## click to play. Holds however many records it is given.

signal picked(record: RecordData)

enum Row { STYLE, RECORD }

const ALL_STYLES: String = "All"
## Room for sleeves inside the crate, front to back.
const DEPTH: float = 0.4
const MAX_GAP: float = 0.035
const LIFT: float = 0.17
const HIDDEN_Y: float = -0.34
const SETTLE_RATE: float = 11.0

@export var sleeve_scene: PackedScene

var _records: Array[RecordData] = []
var _sleeves: Array[RecordSleeve] = []
var _styles: Array[String] = [ALL_STYLES]
var _style: int = 0
## Indices into the records, for the chosen style.
var _shown: Array[int] = []
var _selected: int = 0
var _playing: RecordData
var _row: int = Row.RECORD

@onready var _lean: LeanIn = $LeanIn
@onready var _rack: Node3D = %Rack
@onready var _flip_sound: AudioStreamPlayer3D = %FlipSound


func _ready() -> void:
	_lean.entered.connect(_on_entered)
	_lean.row_pressed.connect(_change_row)
	_lean.side_pressed.connect(func(step: int) -> void: _flip(step) if _row == Row.RECORD else _change_style(step))
	_lean.confirmed.connect(_pick)


func _process(delta: float) -> void:
	var weight: float = 1.0 - exp(-SETTLE_RATE * delta)
	for index: int in _sleeves.size():
		var place: Transform3D = _place(_shown.find(index))
		var sleeve: RecordSleeve = _sleeves[index]
		sleeve.transform = sleeve.transform.interpolate_with(place, weight)
		sleeve.visible = sleeve.position.y > HIDDEN_Y + 0.02


func fill(records: Array[RecordData]) -> void:
	_records = records
	for index: int in records.size():
		var sleeve: RecordSleeve = sleeve_scene.instantiate() as RecordSleeve
		_rack.add_child(sleeve)
		sleeve.show_record(records[index])
		_sleeves.append(sleeve)
		if not _styles.has(records[index].style):
			_styles.append(records[index].style)
	_show_style(0)
	for index: int in _sleeves.size():
		_sleeves[index].transform = _place(index)


## Turns the crate to the record on the deck.
func set_current(record: RecordData, playing: bool) -> void:
	_playing = record if playing else null
	if not _lean.active:
		_show_style(0)
		_selected = maxi(_records.find(record), 0)


func selected_record() -> RecordData:
	return _records[_shown[_selected]]


func _on_entered() -> void:
	_row = Row.RECORD
	_describe()


func _change_row(step: int) -> void:
	_row = posmod(_row + step, Row.size())
	_describe()


func _flip(step: int) -> void:
	_selected = posmod(_selected + step, _shown.size())
	_flip_sound.pitch_scale = randf_range(0.95, 1.2)
	_flip_sound.play()
	_describe()


func _change_style(step: int) -> void:
	_show_style(posmod(_style + step, _styles.size()))
	_flip_sound.pitch_scale = 0.8
	_flip_sound.play()
	_describe()


func _show_style(style: int) -> void:
	_style = style
	_selected = 0
	_shown.clear()
	for index: int in _records.size():
		if style == 0 or _records[index].style == _styles[style]:
			_shown.append(index)


func _pick() -> void:
	var record: RecordData = selected_record()
	_lean.leave()
	picked.emit(record)


## Where a sleeve belongs, by its position in the shown list (-1 if not shown).
func _place(order: int) -> Transform3D:
	if order < 0:
		return Transform3D(Basis.IDENTITY, Vector3(0.0, HIDDEN_Y, 0.0))
	var gap: float = minf(DEPTH / maxi(_shown.size(), 1), MAX_GAP)
	var from_front: Vector3 = Vector3(0.0, 0.0, gap * (_shown.size() - 1) * 0.5 - gap * order)
	if not _lean.active:
		return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-9.0)), from_front)
	if order == _selected:
		return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-16.0)), from_front + Vector3.UP * LIFT)
	# Sleeves already passed fall toward the viewer, the rest wait behind.
	if order < _selected:
		return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(48.0)), from_front + Vector3(0.0, -0.05, 0.04))
	return Transform3D(Basis(Vector3.RIGHT, deg_to_rad(-19.0)), from_front + Vector3(0.0, 0.0, -0.02))


func _describe() -> void:
	var record: RecordData = selected_record()
	Events.lean_listed.emit([
		LeanRow.new("Style", _styles[_style], _style, _styles.size()),
		LeanRow.new("Record", record.title, _selected, _shown.size()),
	] as Array[LeanRow], _row)
	var parts: PackedStringArray = []
	if record.credit:
		parts.append("[color=#a893b0]by %s[/color]" % record.credit)
	if record == _playing:
		parts.append("[color=#8fe6dc]playing[/color]")
	Events.lean_described.emit("   ".join(parts))
