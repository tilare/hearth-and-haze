class_name EmoteSound
extends AudioStreamPlayer3D
## What one hears of somebody's gestures and dances: hands that meet, and boots on the boards.

## Applause begins and ends with the hands on their way.
const CLAPPING: Vector2 = Vector2(0.45, 0.45)
const LOUD: Array[StringName] = [&"jig"]
const CLAP_DB: float = -13.0
const STEP_DB: float = -20.0

@export var claps: AudioStream
@export var steps: AudioStream

var _last: int = 0


## Once a frame, with what is being done and since when.
func follow(emote: StringName, seconds: float) -> void:
	var beat: int = 0
	if emote == &"applaud":
		beat = floori(seconds * WizardMotion.CLAPS)
		if beat != _last and seconds > CLAPPING.x and seconds < WizardMotion.GESTURES[emote] - CLAPPING.y:
			_play(claps, CLAP_DB)
	elif emote in LOUD:
		beat = floori(DanceBeat.now(true).x)
		if beat != _last and seconds > 0.5:
			_play(steps, STEP_DB)
	_last = beat


func _play(what: AudioStream, loudness: float) -> void:
	if stream != what:
		stream = what
	volume_db = loudness
	play()
