class_name ClubBeat
extends Node
## The music of the Squeakeasy, and the beat that lights, floor and mice follow.
##
## The pieces run one after another by the clock all players share, so everybody hears the same
## at the same time, and whoever comes in late comes in the middle of something. They only
## really play while somebody could hear them.

const GROUP: StringName = &"club_beat"
const TRACKS_DIR: String = "res://props/club/tracks"
const BUS: StringName = &"Club"
## The end of one piece lies over the beginning of the next for this long.
const MIX_SECONDS: float = 6.0
## Further off than this, and a player is put right.
const OFF_BY: float = 0.12
const LOOK_AFTER: float = 1.0
const SILENT_DB: float = -60.0
## The pieces are made as loud as such music is, which is far louder than anything in the tower.
const LOUDNESS_DB: float = -10.0
const BARS_PER_COLOR: float = 8.0
## From one bar to the next by this much: that is what everybody has waited for.
const DROP: float = 0.24
const PULL: float = 5.0
## How dim the light show is without a sound.
const RESTING: float = 0.12
## Songs from the internet: as loud as the DJ's own, and how wild their quiet and loud parts are.
const SONG_LOUDNESS: float = 0.5
const SONG_ENERGY: Vector2 = Vector2(0.35, 1.0)
## The mice keep to this until the beat of a song is certain.
const USUAL_BPM: float = 112.0

## From 0, out of earshot, to 1, in the middle of it. Set by the club.
var nearness: float = 0.0
## How open the way to the music is: the highest tone that gets through, in Hertz.
var cutoff: float = 120.0
## Seconds added to the shared clock whenever somebody asked for the next piece.
var skipped: float = 0.0

## Counts beats, never jumps.
var beats: float = 0.0
var bass: float = 0.0
var energy: float = 0.0
var track: ClubTrack
## A song somebody chose, and how much of it is heard in place of the DJ's own pieces.
var song: ClubPage
var song_share: float = 0.0

var _tracks: Array[ClubTrack] = []
var _playing: Array[int] = [-1, -1]
var _look_in: float = 0.0
var _warm: Color = Color("ff4d8c")
var _cool: Color = Color("33bfff")
var _song_bpm: float = USUAL_BPM

@onready var _decks: Array[AudioStreamPlayer] = [$DeckA, $DeckB]


func _ready() -> void:
	add_to_group(GROUP)
	var files: PackedStringArray = ResourceLoader.list_directory(TRACKS_DIR)
	files.sort()
	for file: String in files:
		_tracks.append(load(TRACKS_DIR.path_join(file)) as ClubTrack)


func _exit_tree() -> void:
	RenderingServer.global_shader_parameter_set(&"club_beat", Vector4.ZERO)


func _process(delta: float) -> void:
	_look_in -= delta
	var at: Vector2 = _now()
	var index: int = int(at.x)
	track = _tracks[index]
	_set_bus()
	_play(index, at.y)
	if song_share > 0.5:
		_follow_song(delta)
	else:
		_song_bpm = USUAL_BPM
		_follow(at.y, delta)
	_shine()
	if song:
		var volume: float = Settings.get_loudness(&"Master") * Settings.get_loudness(&"Music")
		song.sound_like(volume * SONG_LOUDNESS * nearness * song_share, 0.0, cutoff)


## Which piece is on, and how many seconds into it.
func _now() -> Vector2:
	var time: float = fposmod(Party.shared_seconds() + skipped, _length())
	for index: int in _tracks.size():
		var lasts: float = _tracks[index].seconds() - MIX_SECONDS
		if time < lasts:
			return Vector2(index, time)
		time -= lasts
	return Vector2.ZERO


func _length() -> float:
	var all: float = 0.0
	for one: ClubTrack in _tracks:
		all += one.seconds() - MIX_SECONDS
	return all


## What is on: the piece, seconds into it, and the piece after it.
func playing() -> ClubTrack:
	return _tracks[int(_now().x)]


func seconds_in() -> float:
	return _now().y


func coming() -> ClubTrack:
	return _tracks[(int(_now().x) + 1) % _tracks.size()]


## What has to be skipped so that the next piece begins now.
func to_next() -> float:
	var at: Vector2 = _now()
	return fposmod(skipped + _tracks[int(at.x)].seconds() - MIX_SECONDS - at.y, _length())


## Beats a minute, right now.
func tempo() -> float:
	return _song_bpm if song_share > 0.5 or not track else track.bpm


## Seconds until the next time it all comes back at once, or -1 if nobody can know.
func until_drop() -> float:
	if song_share > 0.5:
		return -1.0
	var at: Vector2 = _now()
	var on: ClubTrack = _tracks[int(at.x)]
	var bar: float = 4.0 * 60.0 / on.bpm
	for number: int in range(int(at.y / bar) + 1, on.energy.size()):
		if on.energy[number] - on.energy[number - 1] > DROP:
			return number * bar - at.y
	return -1.0


## Seconds until the next piece begins to come in, or -1 while a song is on.
func until_mix() -> float:
	if song_share > 0.5:
		return -1.0
	var at: Vector2 = _now()
	return _tracks[int(at.x)].seconds() - MIX_SECONDS - at.y


func _play(index: int, seconds: float) -> void:
	var heard: bool = nearness > 0.001 and song_share < 0.999
	var before: int = posmod(index - 1, _tracks.size())
	var mixing: bool = seconds < MIX_SECONDS
	var share: float = clampf(seconds / MIX_SECONDS, 0.0, 1.0)
	for number: int in _tracks.size():
		if heard and number == index:
			_spin(number, seconds, sqrt(share))
		elif heard and mixing and number == before:
			_spin(number, _tracks[number].seconds() - MIX_SECONDS + seconds, sqrt(1.0 - share))
		else:
			_stop(number)
	if _look_in <= 0.0:
		_look_in = LOOK_AFTER


func _spin(number: int, seconds: float, loudness: float) -> void:
	var deck: int = _playing.find(number)
	if deck < 0:
		deck = _playing.find(-1)
		if deck < 0:
			return
		_playing[deck] = number
		_decks[deck].stream = _tracks[number].stream
		_decks[deck].play(seconds)
	elif _look_in <= 0.0 and _decks[deck].playing and absf(_decks[deck].get_playback_position() - seconds) > OFF_BY:
		_decks[deck].seek(seconds)
	_decks[deck].volume_db = maxf(linear_to_db(loudness * sqrt(1.0 - song_share)), SILENT_DB)


func _stop(number: int) -> void:
	var deck: int = _playing.find(number)
	if deck >= 0:
		_decks[deck].stop()
		_playing[deck] = -1


func _set_bus() -> void:
	var index: int = AudioServer.get_bus_index(BUS)
	AudioServer.set_bus_volume_db(index, maxf(linear_to_db(nearness) + LOUDNESS_DB, SILENT_DB))
	(AudioServer.get_bus_effect(index, 0) as AudioEffectFilter).cutoff_hz = cutoff


func _follow(seconds: float, delta: float) -> void:
	var beat: float = seconds * track.bpm / 60.0
	beats += track.bpm / 60.0 * delta
	beats += wrapf(beat - beats, -4.0, 4.0) * minf(delta * PULL, 1.0)
	var bar: float = beat / 4.0
	energy = lerpf(energy, maxf(track.at_bar(track.energy, bar), RESTING), 1.0 - exp(-4.0 * delta))
	bass = track.at_bar(track.kick, bar) * exp(-fposmod(beat, 1.0) * 4.0)
	var pair: int = int(bar / BARS_PER_COLOR) * 2 % track.colors.size()
	_warm = _warm.lerp(track.colors[pair], 1.0 - exp(-1.5 * delta))
	_cool = _cool.lerp(track.colors[pair + 1], 1.0 - exp(-1.5 * delta))


## The page listens to the song. If it is not sure of the beat, everybody keeps dancing at the last
## one, and only bass and loudness move the lights.
func _follow_song(delta: float) -> void:
	if song.sure > 0.3 and song.bpm > 0.0:
		_song_bpm = lerpf(_song_bpm, song.bpm, 1.0 - exp(-4.0 * delta))
	beats += _song_bpm / 60.0 * delta
	beats += wrapf(song.phase() - fposmod(beats, 1.0), -0.5, 0.5) * song.sure * minf(delta * PULL, 1.0)
	energy = lerpf(energy, lerpf(SONG_ENERGY.x, SONG_ENERGY.y, smoothstep(0.1, 0.75, song.level)), 1.0 - exp(-1.2 * delta))
	bass = maxf(song.bass * song.bass, bass * exp(-12.0 * delta))
	_warm = _warm.lerp(song.warm, 1.0 - exp(-2.0 * delta))
	_cool = _cool.lerp(song.cool, 1.0 - exp(-2.0 * delta))


func _shine() -> void:
	RenderingServer.global_shader_parameter_set(&"club_beat", Vector4(fposmod(beats, 4096.0), bass, energy, Settings.flashing))
	RenderingServer.global_shader_parameter_set(&"club_warm", _warm)
	RenderingServer.global_shader_parameter_set(&"club_cool", _cool)


func warm() -> Color:
	return _warm


func cool() -> Color:
	return _cool


## 1 on the beat, falling until the next, as in club_light.gdshaderinc.
func pulse(sharpness: float) -> float:
	return lerpf(0.45, exp(-fposmod(beats, 1.0) * sharpness), Settings.flashing)
