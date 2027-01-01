class_name RecordData
extends Resource
## One record for the record player.

@export var title: String
## Groups records in the crate, e.g. "Medieval".
@export var style: String
@export var credit: String
@export_multiline var remark: String
@export var label_color: Color = Color.WHITE
## In relief on its sleeve, not more than 0.06 m from the middle and 0.005 m thick.
@export var picture: Mesh
## Evens out loudness between records.
@export var volume_db: float = 0.0
## Loops best with the loop mode set in its import settings; otherwise it starts over.
@export var stream: AudioStream
