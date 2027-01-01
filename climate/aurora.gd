class_name Aurora
extends RefCounted
## What the northern lights are doing: long quiet arcs, then an outburst overhead, over and over. Follows from the
## clock all wizards here share, so that everybody sees the same. How it looks is climate/aurora.gdshaderinc.

## It is up and out of itself.
const DANCING: StringName = &"aurora:dancing"
## From one outburst to the next, in seconds, and when within that it begins to stir, is wild, and has calmed down.
const TURN: float = 210.0
const WAKES: Vector2 = Vector2(0.34, 0.56)
const RESTS: Vector2 = Vector2(0.78, 0.98)
## Even at its quietest it moves a little. Not every outburst is as strong as the last.
const QUIET: float = 0.06
const WEAKEST: float = 0.72
## The lute wakes it: how much each note does, and how many seconds that takes to wear off.
const NOTE_STIRS: float = 0.075
const STIRRED_SECONDS: float = 75.0
const STRINGS: float = 7.0
const LONG_AGO: float = 99.0
## The light it throws on the land, when quiet and when wild, and what of it comes into the room.
const QUIET_LIGHT: Color = Color(0.004, 0.075, 0.030)
const WILD_LIGHT: Color = Color(0.060, 0.230, 0.110)
## What brass and glass in the room mirror of it.
const GLEAM: float = 0.9

## The light that falls from it on everything outdoors. Also read by the daylight in arch and windows.
static var light: Color = Color.BLACK

## How wild it is, from 0 to 1.
var wild: float = 0.0
## Set by tools that want it to hold still; below 0 it does as it likes.
var held: float = -1.0
var _stirred: float = 0.0
var _ages: Vector4 = Vector4.ONE * LONG_AGO
var _tones: Vector4 = Vector4.ZERO


func _init() -> void:
	Events.note_played.connect(_on_note)


## `seen` is how much of it the eyes get, `below` whether they are in the club, where there is no sky.
func update(delta: float, seen: float, below: bool) -> void:
	_stirred = move_toward(_stirred, 0.0, delta / STIRRED_SECONDS)
	_ages += Vector4.ONE * delta
	var seconds: float = Party.shared_seconds()
	wild = held if held >= 0.0 else maxf(wildness(seconds), smoothstep(0.0, 0.85, _stirred))
	var shown: float = 0.0 if below else seen
	light = QUIET_LIGHT.lerp(WILD_LIGHT, wild) * shown
	RenderingServer.global_shader_parameter_set(&"aurora_state", Vector4(shown, wild, seconds, Settings.flashing))
	if shown <= 0.0:
		return
	RenderingServer.global_shader_parameter_set(&"aurora_ages", _ages)
	RenderingServer.global_shader_parameter_set(&"aurora_tones", _tones)


## Tells the Codex, and with it everybody who has something to say about it.
func announce(visible: bool) -> void:
	Codex.set_state(DANCING, visible and wild > 0.6)


## Wakes it at once. For the debug menu.
func call_up() -> void:
	_stirred = 1.0


## How wild it is by itself at a moment of the shared clock.
static func wildness(seconds: float) -> float:
	var turn: float = floorf(seconds / TURN)
	var along: float = seconds / TURN - turn
	var strength: float = lerpf(WEAKEST, 1.0, fposmod(sin(turn * 12.9898) * 43758.5453, 1.0))
	return lerpf(QUIET, strength, smoothstep(WAKES.x, WAKES.y, along) * smoothstep(RESTS.y, RESTS.x, along))


func _on_note(string: int, _from: Vector3) -> void:
	_ages = Vector4(0.0, _ages.x, _ages.y, _ages.z)
	_tones = Vector4(clampf(float(string) / STRINGS, 0.0, 1.0), _tones.x, _tones.y, _tones.z)
	_stirred = minf(_stirred + NOTE_STIRS, 1.0)
