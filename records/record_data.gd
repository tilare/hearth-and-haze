class_name RecordData
extends Resource
## One record for the record player.

@export var title: String
## Groups records in the crate, e.g. "Medieval".
@export var style: String
@export var credit: String
@export_multiline var remark: String
@export var label_color: Color = Color.WHITE
## Evens out loudness between records.
@export var volume_db: float = 0.0
## Loops best with the loop mode set in its import settings; otherwise it starts over.
@export var stream: AudioStream
## Beats per minute for whoever dances to it, counted from the very beginning; 0 if there is no
## steady beat. dev/tempo67.py measures it.
@export var bpm: float = 0.0
