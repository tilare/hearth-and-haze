class_name ClubQueue
extends Node
## What the DJ was asked to play: a list of songs from YouTube, the same for everybody, up to
## twelve. The first one is on. Every computer in earshot plays it in a browser of its own, and all
## keep to the clock they share: whoever comes in later comes in the middle of the song.
##
## Only the name of a video (eleven letters) and a title in plain text ever go to another computer.

signal changed
## A song could not be played by anybody.
signal gave_up(title: String)

const MOST_SONGS: int = 12
## The clock begins with whoever hears the song first. Advertisements may keep others waiting.
const APART: float = 1.5
## A page that has not begun to play after this long never will.
const PATIENCE: float = 30.0
const ASK_AFTER: float = 1.0
const LONGEST_SONG: float = 6.0 * 3600.0
## The host turns to the next song this long after the end, if no page has said so.
const OVERTIME: float = 3.0
const FADE_SECONDS: float = 1.8


class Song:
	var key: int
	var film: String
	var title: String
	## The computer it came from.
	var by: int


var songs: Array[Song] = []
## Whether the first song has begun, and when, by the shared clock, which may be before the game was
## started; and how long it is, if known.
var begun: bool = false
var started: float = 0.0
var length: float = 0.0
## Whether one hears it here, and how much of the way from the DJ's own music to it.
var sounding: bool = false
var share: float = 0.0

var _page: ClubPage
var _next_key: int = 1
## The page has caught up with the clock once.
var _settled: bool = false
var _waited: float = 0.0
var _ask_in: float = 0.0


func _ready() -> void:
	Party.room.share(self, {
		&"add": [TYPE_STRING, TYPE_STRING, TYPE_INT],
		&"remove": [TYPE_INT],
		&"skip": [TYPE_INT],
		&"pace": [TYPE_INT, TYPE_FLOAT, TYPE_FLOAT],
	})


func use_page(page: ClubPage) -> void:
	_page = page


func current() -> Song:
	return songs[0] if songs else null


func is_full() -> bool:
	return songs.size() >= MOST_SONGS


## Seconds into the song, by the shared clock.
func elapsed() -> float:
	return maxf(Party.shared_seconds() - started, 0.0) if begun else 0.0


func add(film: String, title: String) -> void:
	Party.room.ask(self, &"add", [film, title, Party.own_id()])


func remove(song: Song) -> void:
	Party.room.ask(self, &"remove", [song.key])


func skip() -> void:
	if current():
		Party.room.ask(self, &"skip", [current().key])


## Songs are taken back only by whoever chose them, or by the host.
func can_remove(song: Song, who: int) -> bool:
	return who == Party.HOST or song.by == who


func may(action: StringName, args: Array, who: int) -> bool:
	match action:
		&"add":
			return args[2] == who and not is_full()
		&"remove":
			return songs.any(func(song: Song) -> bool: return song.key == args[0] and can_remove(song, who))
		_:
			return current() != null and current().key == args[0]


func perform(action: StringName, args: Array, _mine: bool) -> void:
	match action:
		&"add":
			if LanternPicture.is_film(args[0]) and not is_full():
				songs.append(_make(_next_key, args[0], args[1], args[2]))
				_next_key += 1
		&"remove", &"skip":
			var first: Song = current()
			songs = songs.filter(func(song: Song) -> bool: return song.key != args[0])
			if first != current():
				_begin_anew()
		&"pace":
			if current() and current().key == args[0]:
				begun = true
				started = clampf(args[1], Party.shared_seconds() - LONGEST_SONG, Party.shared_seconds() + 1.0)
				length = clampf(args[2], 0.0, LONGEST_SONG)
	changed.emit()


static func _make(key: int, film: String, title: String, by: int) -> Song:
	var song: Song = Song.new()
	song.key = key
	song.film = film
	song.title = ClubPage.fit_title(title)
	song.by = by
	return song


func shared_state() -> Dictionary:
	return {"songs": songs.map(func(song: Song) -> Array: return [song.key, song.film, song.title, song.by]),
			"next": _next_key, "begun": begun, "started": started, "length": length}


func take_state(state: Dictionary) -> void:
	songs.clear()
	for entry: Variant in state.get("songs", []):
		if entry is Array and (entry as Array).size() == 4 and not is_full() and LanternPicture.is_film(str((entry as Array)[1])):
			songs.append(_make(int((entry as Array)[0]), str((entry as Array)[1]), str((entry as Array)[2]), int((entry as Array)[3])))
	_next_key = int(state.get("next", 1))
	begun = bool(state.get("begun", false))
	started = float(state.get("started", 0.0))
	length = float(state.get("length", 0.0))
	changed.emit()


func _begin_anew() -> void:
	begun = false
	length = 0.0
	_settled = false
	_waited = 0.0


## Once a frame. `near` is whether the player could hear it, `alone` whether nobody else could.
func live(near: bool, alone: bool, delta: float) -> void:
	_ask_in -= delta
	var song: Song = current()
	if song and near:
		_play(song, alone, delta)
	else:
		sounding = false
		_settled = false
		_waited = 0.0
		_page.follow("", 0.0, false)
		if not near and share <= 0.0:
			_page.shut()
	share = move_toward(share, 1.0 if sounding else 0.0, delta / FADE_SECONDS)
	# The host watches the clock also while nobody is there.
	if song and begun and length > 0.0 and elapsed() > length + OVERTIME and not Party.is_visiting():
		_ask(&"skip", [song.key])


func _play(song: Song, alone: bool, delta: float) -> void:
	if LanternPicture.is_possible() and not _page.is_open():
		_page.follow(song.film, elapsed(), true)
		_page.open()
		_page.show_film(true)
	var is_on: bool = _page.film == song.film and _page.playing and not _page.in_ad
	var off_by: float = _page.film_at - elapsed()
	_settled = is_on and (_settled or not begun or absf(off_by) < APART)
	# Alone, the clock follows the song: after an advertisement it goes on where it was.
	var leads: bool = _settled and (not begun or alone)
	_page.follow(song.film, _page.film_at if leads or not begun and _page.film == song.film else elapsed(), true)
	if is_on:
		_waited = 0.0
		if leads and (not begun or absf(off_by) > APART) or begun and length <= 0.0 and _page.length > 0.0:
			_ask(&"pace", [song.key, Party.shared_seconds() - _page.film_at if leads else started, _page.length])
	elif not _page.in_ad:
		_waited += delta
	sounding = is_on and begun
	if _page.over and _page.film == song.film and begun:
		_ask(&"skip", [song.key])
	elif not begun and _waited > PATIENCE and _page.is_open():
		gave_up.emit(song.title)
		_ask(&"skip", [song.key])


func _ask(action: StringName, args: Array) -> void:
	if _ask_in <= 0.0:
		_ask_in = ASK_AFTER
		Party.room.ask(self, action, args)
