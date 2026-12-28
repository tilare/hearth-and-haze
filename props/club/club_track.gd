class_name ClubTrack
extends Resource
## A piece the DJ of the Squeakeasy has made, and what the lights need to know about it.
## Files in props/club/tracks/, written by dev/club_music74.py together with the music.

@export var title: String
## What the DJ would call it, for his screen.
@export var style: String
@export var stream: AudioStream
@export var bpm: float = 124.0
## One number per bar of four beats: how wild it is, and how hard the drum hits. From 0 to 1.
@export var energy: PackedFloat32Array
@export var kick: PackedFloat32Array
## Pairs of colors that take turns, eight bars each.
@export var colors: PackedColorArray


func seconds() -> float:
	return energy.size() * 4.0 * 60.0 / bpm


func at_bar(row: PackedFloat32Array, bar: float) -> float:
	if row.is_empty():
		return 0.0
	return row[clampi(int(bar), 0, row.size() - 1)]
