class_name EmoteSound
extends AudioStreamPlayer3D
## What one hears of somebody's gestures and dances: hands that meet, and boots on the boards.

## Applause begins and ends with the hands on their way: only claps in between are heard.
const CLAPPING: Vector2 = Vector2(0.45, 0.70)
## The palms meet this much of a clap before they are closest.
const EARLY: float = 0.04
## Somebody with a thing in one hand pats their robe, which is softer and lower.
const PAT_DB: float = -9.0
const PAT_PITCH: float = 0.72
const LOUD: Array[StringName] = [&"jig"]
const CLAP_DB: float = -13.0
const STEP_DB: float = -20.0
## So close to the ears only max_db counts, so it follows the loudness this far above.
const CLOSE_DB: float = 13.0

@export var claps: AudioStream
@export var steps: AudioStream

var _last: int = 0


## Once a frame, with what is being done, since when, and what is held meanwhile.
func follow(emote: StringName, seconds: float, held: HeldItem = null) -> void:
	var beat: int = 0
	if emote == &"applaud":
		beat = floori(seconds * WizardMotion.CLAPS + EARLY)
		# The lute takes both hands.
		if beat != _last and held is not Lute and seconds > CLAPPING.x and seconds < WizardMotion.GESTURES[emote] - CLAPPING.y:
			_play(claps, CLAP_DB + (PAT_DB if held else 0.0), PAT_PITCH if held else 1.0)
	elif emote in LOUD:
		beat = floori(DanceBeat.now(true).x)
		if beat != _last and seconds > 0.5:
			_play(steps, STEP_DB)
	_last = beat


func _play(what: AudioStream, loudness: float, pitch: float = 1.0) -> void:
	if stream != what:
		stream = what
	volume_db = loudness
	max_db = loudness + CLOSE_DB
	pitch_scale = pitch
	play()
