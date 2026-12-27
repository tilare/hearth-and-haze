class_name Chronicler
extends Node
## Decides what the self-turning book writes next: what is about to happen, what has just
## happened, or how things stand.

## What happened longer ago than this is not worth a page.
const MEMORY_SECONDS: float = 720.0
const MOST_MOMENTS: int = 6
## So many lines go by before one comes back.
const FORGETS_AFTER: int = 14
## After writing about what happened, it is likely to look up for once.
const LOOKS_UP: float = 0.4

@export var chronicle: Chronicle

## What happened and is not written down yet, the latest last.
var _moments: Array[StringName] = []
var _ages: PackedFloat32Array = []
var _written: Array[ChronicleLine] = []
## What was foretold, for as long as it lasts.
var _foretold: Array[StringName] = []
var _looked_back: bool = false
var _known: Dictionary[StringName, bool] = {}
var _omens: Array[StringName] = []


func _ready() -> void:
	for line: ChronicleLine in chronicle.lines:
		if line.moment:
			_known[line.moment] = true
		if line.foretells and line.foretells not in _omens:
			_omens.append(line.foretells)
	Codex.moment_passed.connect(_notice)


func _process(delta: float) -> void:
	for index: int in range(_ages.size() - 1, -1, -1):
		_ages[index] += delta
		if _ages[index] > MEMORY_SECONDS:
			_forget(index)


func _notice(moment: StringName) -> void:
	if not _known.has(moment):
		return
	if moment in _moments:
		_forget(_moments.find(moment))
	_moments.append(moment)
	_ages.append(0.0)
	if _moments.size() > MOST_MOMENTS:
		_forget(0)


func _forget(index: int) -> void:
	_moments.remove_at(index)
	_ages.remove_at(index)


## A line about something that has only just begun, or nothing. It says so once.
func foretell() -> ChronicleLine:
	for omen: StringName in _omens:
		if not Codex.holds(omen):
			_foretold.erase(omen)
		elif omen not in _foretold:
			_foretold.append(omen)
			return _pick(chronicle.lines.filter(func(line: ChronicleLine) -> bool:
				return line.foretells == omen and line.fits()))
	return null


## What it writes for somebody who is reading.
func next_line() -> ChronicleLine:
	if not (_looked_back and randf() < LOOKS_UP):
		while not _moments.is_empty():
			var moment: StringName = _moments[-1]
			_forget(_moments.size() - 1)
			var line: ChronicleLine = _pick(chronicle.lines.filter(func(about: ChronicleLine) -> bool:
				return about.moment == moment and about.fits() and about not in _written))
			if line:
				_looked_back = true
				return line
	_looked_back = false
	return _pick(_about_now())


## What it writes to itself. Nothing is used up by that.
func murmur() -> ChronicleLine:
	return _about_now().pick_random()


func _about_now() -> Array:
	var fitting: Array = chronicle.lines.filter(
			func(line: ChronicleLine) -> bool: return line.is_about_now() and line.fits())
	var fresh: Array = fitting.filter(func(line: ChronicleLine) -> bool: return line not in _written)
	return fitting if fresh.is_empty() else fresh


## What needs more to be true is the better joke, so it comes up more often.
func _pick(lines: Array) -> ChronicleLine:
	if lines.is_empty():
		return null
	var weights: PackedFloat32Array = []
	for line: ChronicleLine in lines:
		weights.append(1.0 + 3.0 * line.needs.size())
	var line: ChronicleLine = lines[RandomNumberGenerator.new().rand_weighted(weights)]
	_written.erase(line)
	_written.append(line)
	if _written.size() > FORGETS_AFTER:
		_written.pop_front()
	return line
