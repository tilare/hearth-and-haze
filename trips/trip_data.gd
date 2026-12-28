class_name TripData
extends Resource
## One trip: which effects it mixes, how long it lasts and what is said about it.

@export var id: StringName
@export var title: String
@export_group("Course")
@export var build_seconds: float = 50.0
@export var peak_seconds: float = 180.0
@export var afterglow_seconds: float = 70.0
## The bell cannot end this one; it has to be waited out.
@export var outlasts_bell: bool = false
## Trips that this one simply takes the place of, instead of being refused.
@export var takes_over: Array[StringName] = []
## Seconds to climb back up if it is taken again while it wears off. 0: it has to end first.
@export var again_seconds: float = 0.0
@export_subgroup("Waves")
## Between its waves the trip rests at this strength. 0: it has the slow, shallow waves of the others.
@export_range(0.0, 1.0) var wave_rest: float = 0.0
@export var wave_every: float = 80.0
@export var wave_seconds: Vector2 = Vector2(20.0, 30.0)
## However much brings the next one sooner, it leaves at least this long in between.
@export var wave_gap: float = 30.0
@export_group("Effects")
## Strength of each effect at the peak, from 0 to 1. Names are listed in trips.gd.
@export var effects: Dictionary[StringName, float] = {}
## Multiplies the colors of the view at the peak.
@export var tint: Color = Color.WHITE
@export var sound: AudioStream
@export var sound_db: float = -14.0
## Its sound makes way for any music.
@export var yields_to_music: bool = false
## Played once from the start, for trips that announce themselves.
@export var onset: AudioStream
@export_group("Words")
@export_multiline var taken_line: String
@export_multiline var again_lines: Array[String] = []
## Said one after another, spread over the peak and afterglow. Empty when the trip speaks
## in its own way, as the breakthrough does.
@export_multiline var lines: Array[String] = []
@export_multiline var end_line: String
## What is left of it on coming back, for trips that go somewhere. One is said.
@export_multiline var keepsakes: Array[String] = []
## Said when this is offered while another trip is still going.
@export_multiline var refusals: Array[String] = []


func seconds() -> float:
	return build_seconds + peak_seconds + afterglow_seconds
