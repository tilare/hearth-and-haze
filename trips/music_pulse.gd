class_name MusicPulse
extends Node
## What the music is doing right now, whoever makes it: the club, a record, the lute or a film.
## Read by everything that swells with it on Bliss Bombs. Works only while such a trip is on.

const EFFECT: StringName = &"swell"
const BUS: StringName = &"Music"
const LOW: Vector2 = Vector2(35.0, 180.0)
const FULL: Vector2 = Vector2(35.0, 6000.0)
## Below this a bus is silent.
const SILENCE: float = 0.0008
## How fast the loudest bass so far is forgotten, so that quiet records swell as well.
const FORGETS: float = 0.12
## It swells and sinks; nothing ever jumps.
const RISES: float = 13.0
const SINKS: float = 4.5
## Without music everything breathes by itself, slowly.
const CALM_SECONDS: float = 6.5
const CALM_DEPTH: float = 0.45

## From 0 to 1: how hard the bass hits, how loud it is altogether, and the two as one gentle movement.
static var bass: float = 0.0
static var loud: float = 0.0
static var swell: float = 0.0

var _most: float = SILENCE
var _seconds: float = 0.0


func _exit_tree() -> void:
	bass = 0.0
	loud = 0.0
	swell = 0.0


func _process(delta: float) -> void:
	if Trips.amount(EFFECT) <= 0.0:
		bass = 0.0
		loud = 0.0
		swell = 0.0
		return
	_seconds += delta
	var heard: Vector2 = _listen(delta)
	bass = lerpf(bass, heard.x, 1.0 - exp(-(RISES if heard.x > bass else SINKS) * delta))
	loud = lerpf(loud, heard.y, 1.0 - exp(-1.5 * delta))
	var calm: float = CALM_DEPTH * (0.5 - 0.5 * cos(_seconds / CALM_SECONDS * TAU))
	swell = lerpf(calm, bass, loud * Settings.flashing)


## Bass, and whether there is any music.
func _listen(delta: float) -> Vector2:
	var club: ClubBeat = get_tree().get_first_node_in_group(ClubBeat.GROUP) as ClubBeat
	if club and club.nearness > 0.05:
		return Vector2(club.bass, 1.0) * clampf(club.nearness * 1.2, 0.0, 1.0)
	for node: Node in get_tree().get_nodes_in_group(LanternPicture.GROUP):
		var picture: LanternPicture = node as LanternPicture
		if picture.playing and picture.is_heard():
			return Vector2(picture.bass * picture.bass, 1.0 if picture.level > 0.02 else 0.0)
	return _listen_to_bus(delta)


func _listen_to_bus(delta: float) -> Vector2:
	var bus: int = AudioServer.get_bus_index(BUS)
	for slot: int in AudioServer.get_bus_effect_count(bus):
		# Never kept: a bus makes new ones whenever something is added to it.
		var analyzer: AudioEffectSpectrumAnalyzerInstance = AudioServer.get_bus_effect_instance(bus, slot) as AudioEffectSpectrumAnalyzerInstance
		if analyzer:
			var low: float = analyzer.get_magnitude_for_frequency_range(LOW.x, LOW.y).length()
			var full: float = analyzer.get_magnitude_for_frequency_range(FULL.x, FULL.y).length()
			_most = maxf(maxf(_most * exp(-FORGETS * delta), low), SILENCE * 4.0)
			return Vector2(low / _most, 1.0) if maxf(low, full) > SILENCE else Vector2.ZERO
	return Vector2.ZERO
