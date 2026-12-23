class_name CharacterData
extends Resource
## Who is talking: name, voice and everything they know how to say.

@export var title: String
@export var color: Color = Color.WHITE
## Short mumbles, played one after another while the text appears.
@export var mumbles: AudioStream
@export var pitch: float = 1.0
@export var volume_db: float = 0.0
## Mumbles per second.
@export var pace: float = 6.0
## How likely they are to comment on something that happens.
@export_range(0.0, 1.0) var chattiness: float = 0.5
@export var lines: Array[SpokenLine] = []


func about(topic: StringName) -> Array[SpokenLine]:
	return lines.filter(func(line: SpokenLine) -> bool:
		return line.topic == topic and line.needs.all(Codex.holds))
