class_name Letter
extends HeldItem
## The raven's post. One sheet that shows any letter received so far.

var _letters: Array[LetterData] = []
var _index: int = 0
## In another wizard's hands: which letter it is.
var _shown: String = ""
var _covering: bool = false

@onready var _text: Label3D = %Text
@onready var _seal: MeshInstance3D = %Seal
@onready var _rustle: AudioStreamPlayer3D = %Rustle


func variety() -> String:
	return String(_letters[_index].id) if _index < _letters.size() else ""


func imitate(_amount: float, which: String) -> void:
	if which == _shown:
		return
	_shown = which
	for letter: LetterData in RavenPost.letters():
		if String(letter.id) == which:
			show_letter(letter)


func _process(delta: float) -> void:
	super(delta)
	var covering: bool = held and raised and not is_puppet
	if covering != _covering:
		_covering = covering
		Events.view_covered_changed.emit(covering)


func set_held(value: bool) -> void:
	super(value)
	# Picking up a letter means reading it.
	raised = value


## Click to hold it closer or further away.
func use() -> void:
	super()
	raised = not raised


func scroll(step: int) -> void:
	if _letters.size() > 1:
		show_letter(_letters[posmod(_index + step, _letters.size())])
		_rustle.play()


## Looks up which letters have arrived.
func refresh() -> void:
	_letters = RavenPost.letters().filter(
			func(letter: LetterData) -> bool: return Progress.has(letter.progress_id()))


func count() -> int:
	return _letters.size()


func newest() -> LetterData:
	return _letters.back()


func show_letter(letter: LetterData) -> void:
	_index = maxi(_letters.find(letter), 0)
	_text.text = "%s\n \n%s" % [letter.text, letter.sender]
	(_seal.material_override as ShaderMaterial).set_shader_parameter("albedo", letter.seal_color)
