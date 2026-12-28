class_name LanternPicture
extends Node
## The page the magic lantern shows: YouTube, in a browser nobody sees (the Godot CEF
## add-on). It hands out the picture as a texture, takes the mouse and keys, and reports
## what is going on. Without the add-on, or headless, it stays dark.
##
## The browser plays its own sound, past Godot's buses: handed over through the add-on it
## crackles on fast sound cards. The page itself sets loudness, side and muffling instead.

## A video started or stopped.
signal playing_changed(playing: bool)
signal failed
## Another video, or it was stopped or started again.
signal film_changed

const GROUP: StringName = &"pictures"
const HOME: String = "https://www.youtube.com/"
## What a video is called on YouTube. Nothing else is ever taken from another computer.
const FILM_NAME: String = "^[A-Za-z0-9_-]{11}$"
const WATCH: String = "https://www.youtube.com/watch?v=%s&t=%ds"
## The film may be this far from the leader's, in seconds, before it jumps.
const APART: float = 1.5
const JUMP_PAUSE: float = 4.0
const LOAD_PATIENCE: float = 12.0
const PAGE_SIZE: Vector2i = Vector2i(1920, 1080)
## Larger letters, because the page is read from across a room.
const ZOOM: float = 1.6
const CURSOR_SPEED: float = 1.25
## Runs inside the page. Five times a second it reports whether a video plays, its average
## color, and whether the video fills the page ("film"), which the class wizfilm does.
const SPY: String = """(() => {
if (window.top !== window || window.wizSpy) return;
window.wizSpy = true;
const css = `html.wizfilm,html.wizfilm body{overflow:hidden!important;scrollbar-width:none!important}
html.wizfilm body *{visibility:hidden!important}
html.wizfilm #movie_player,html.wizfilm #movie_player *{visibility:visible!important}
html.wizfilm #movie_player{position:fixed!important;left:0!important;top:0!important;width:100vw!important;height:100vh!important;z-index:2147483647!important;background:#000!important}
html.wizfilm #movie_player video{left:0!important;top:0!important;width:100vw!important;height:100vh!important;object-fit:contain}`;
const small = document.createElement('canvas');
small.width = small.height = 2;
const pen = small.getContext('2d', {willReadFrequently: true});
let audio = null, gate = null, wall = null, side = null, floor = null;
const heard = {volume: 0, pan: 0, tone: 20000, deep: 0};
const tune = () => {
	if (!audio) return;
	gate.gain.setTargetAtTime(heard.volume, audio.currentTime, 0.06);
	side.pan.setTargetAtTime(heard.pan, audio.currentTime, 0.06);
	wall.frequency.setTargetAtTime(heard.tone, audio.currentTime, 0.1);
	floor.gain.setTargetAtTime(heard.deep, audio.currentTime, 0.3);
};
window.wizHear = (volume, pan, tone, deep) => { Object.assign(heard, {volume, pan, tone, deep}); tune(); };
document.addEventListener('play', event => {
	const voice = event.target;
	if (!(voice instanceof HTMLMediaElement) || voice.wizHeard) return;
	voice.wizHeard = true;
	if (!audio) {
		audio = window.wizAudio = new AudioContext({latencyHint: 0.08, sampleRate: 48000});
		gate = audio.createGain();
		gate.gain.value = 0;
		wall = audio.createBiquadFilter();
		wall.frequency.value = 20000;
		side = audio.createStereoPanner();
		floor = audio.createBiquadFilter();
		floor.type = 'lowshelf';
		floor.frequency.value = 130;
		gate.connect(floor).connect(wall).connect(side).connect(audio.destination);
		tune();
	}
	audio.resume();
	const source = audio.createMediaElementSource(voice);
	source.connect(gate);
	if (window.wizListen) window.wizListen(audio, source);
}, true);
window.wizVideo = () => /^\\/(watch|shorts)/.test(location.pathname) ? document.querySelector('#movie_player video, #shorts-player video') : null;
setInterval(() => {
	const root = document.documentElement;
	if (!root) return;
	if (!document.getElementById('wizcss')) {
		const style = document.createElement('style');
		style.id = 'wizcss';
		style.textContent = css;
		(document.head || root).appendChild(style);
	}
	const video = window.wizVideo();
	const playing = !!video && !video.paused && !video.ended && video.readyState > 2;
	const color = [0, 0, 0], four = [];
	if (playing) try {
		pen.drawImage(video, 0, 0, 2, 2);
		const dots = pen.getImageData(0, 0, 2, 2).data;
		for (let i = 0; i < 16; i++) if (i % 4 < 3) { color[i % 4] += dots[i] / 1020; four.push(dots[i] / 255); }
	} catch (e) {}
	const here = new URL(location.href);
	const film = here.pathname === '/watch' ? here.searchParams.get('v') : here.pathname.startsWith('/shorts/') ? here.pathname.split('/')[2] : '';
	if (window.sendIpcMessage) window.sendIpcMessage(JSON.stringify({
		name: film || '', at: video && isFinite(video.currentTime) ? video.currentTime : 0, over: !!video && video.ended,
		ad: !!document.querySelector('#movie_player.ad-showing'),
		long: video && isFinite(video.duration) ? video.duration : 0, playing, color, four, volume: heard.volume, watching: !!video && location.pathname.startsWith('/watch'), film: root.classList.contains('wizfilm')}));
}, 200);
})()"""

## Finds the beat. wizTempo() gets when it was how loud, and answers with beats per minute, how
## far into a beat second 0 is, and how sure that is.
const EAR: String = """;(() => {
if (window.top !== window || window.wizTempo) return;
const FROM = 72, TO = 178, STEP = 0.5;
window.wizTempo = (heard, before) => {
	const n = heard.length;
	let mean = 0, all = 0;
	for (const h of heard) mean += h[1] / n;
	for (const h of heard) all += Math.abs(h[1] - mean);
	const wave = f => {
		let re = 0, im = 0;
		for (const h of heard) { const w = 2 * Math.PI * f * h[0], o = h[1] - mean; re += o * Math.cos(w); im -= o * Math.sin(w); }
		return [re, im];
	};
	let best = null;
	for (let bpm = FROM; bpm <= TO; bpm += STEP) {
		const f = bpm / 60, one = wave(f), two = wave(2 * f), four = wave(4 * f);
		// Rather a tempo one dances to, and rather the one it was a moment ago.
		let score = Math.hypot(...one) + 0.6 * Math.hypot(...two) + 0.3 * Math.hypot(...four);
		score *= Math.exp(-0.5 * Math.pow(Math.log2(bpm / 112) / 0.6, 2));
		if (before && Math.abs(bpm - before) < 2) score *= 1.25;
		if (!best || score > best.score) best = {score, bpm, wave: one};
	}
	// Between two steps of the search.
	let bpm = best.bpm, top = Math.hypot(...best.wave), at = best.wave;
	for (let near = best.bpm - STEP; near <= best.bpm + STEP; near += STEP / 10) {
		const w = wave(near / 60);
		if (Math.hypot(...w) > top) { top = Math.hypot(...w); bpm = near; at = w; }
	}
	return {bpm, phase: Math.atan2(at[1], at[0]) / (2 * Math.PI), sure: all > 0 ? top / all : 0};
};
let ear = null, audio = null, bands = null, before = 0, most = 1e-9, loudest = 1e-9, told = 0, counted = 0, steady = 0;
let heard = [], levels = [], beat = {bpm: 0, phase: 0, sure: 0};
window.wizListen = (context, source) => {
	if (!ear) {
		audio = context;
		ear = audio.createAnalyser();
		ear.fftSize = 1024;
		ear.smoothingTimeConstant = 0;
		bands = new Float32Array(ear.frequencyBinCount);
	}
	source.connect(ear);
};
setInterval(() => {
	const video = window.wizVideo && window.wizVideo();
	if (!ear || !video || video.paused) { heard = []; levels = []; beat = {bpm: 0, phase: 0, sure: 0}; before = 0; steady = 0; return; }
	const now = audio.currentTime;
	if (levels.length && now - levels[levels.length - 1][0] < 0.008) return;
	ear.getFloatFrequencyData(bands);
	let low = 0, full = 0;
	for (let i = 1; i < 340; i++) { const power = isFinite(bands[i]) ? Math.pow(10, bands[i] / 10) : 0; full += power; if (i < 4) low += power; }
	most = Math.max(most * 0.9993, low, 1e-7);
	loudest = Math.max(loudest * 0.9996, full, 1e-7);
	const loud = Math.log(1 + 40 * low / most) + 0.4 * Math.log(1 + 40 * full / loudest);
	heard.push([now, Math.max(loud - before, 0)]);
	before = loud;
	levels.push([now, Math.sqrt(low / most), Math.sqrt(full / loudest)]);
	while (heard.length && now - heard[0][0] > 12) heard.shift();
	while (levels.length && now - levels[0][0] > 1) levels.shift();
	if (now - counted > 1 && heard.length > 150 && now - heard[0][0] > 4) { counted = now; 
		const was = beat.bpm;
		beat = window.wizTempo(heard, steady ? was : 0);
		// Speech has a beat as well, but never the same one for long.
		steady = Math.abs(beat.bpm - was) < 1.5 ? Math.min(steady + 1, 4) : 0;
		beat.sure *= Math.min(steady, 3) / 3;
	}
	if (now - told < 0.03 || !window.sendIpcMessage) return;
	told = now;
	// What is analysed now is heard a little later.
	const ago = now - Math.min((audio.baseLatency || 0) + (audio.outputLatency || 0), 0.4);
	let then = levels[0];
	for (const level of levels) if (level[0] <= ago) then = level;
	const turns = ago * beat.bpm / 60 + beat.phase;
	window.sendIpcMessage(JSON.stringify({ear: [beat.bpm, turns - Math.floor(turns), beat.sure, then[1], then[2]]}));
}, 12);
})()"""

## How sure the page has to be of a beat before anybody dances to it.
const SURE: Vector2 = Vector2(0.055, 0.12)

## By how many decibels the bass of every page is lifted. Set by TripSound.
static var deeper: float = 0.0

var playing: bool = false
## Average color of the video.
var color: Color = Color.BLACK
## Something is there to be shown.
var ready_to_show: bool = false
## Where the pointer is on the page, from 0 to 1.
var cursor: Vector2 = Vector2(0.5, 0.5)
## Where the page opens.
var address: String = HOME
## The video on the page, or nothing, and how far into it, in seconds.
var film: String = ""
var film_at: float = 0.0
var in_ad: bool = false
## It has come to its end, and how long all of it is, in seconds.
var over: bool = false
var length: float = 0.0
## Of the song that plays: its tempo, how certain that is, how hard the bass hits and how loud it is.
var bpm: float = 0.0
var sure: float = 0.0
var bass: float = 0.0
var level: float = 0.0

## The add-on's CefTexture node, untyped because the add-on may be missing.
var _page: TextureRect
## What the leader's lantern shows, and when that was known. See MagicLantern.
var _follows: bool = false
var _goal: String = ""
var _goal_at: float = 0.0
var _goal_plays: bool = false
var _told: float = 0.0
## When it last jumped, or was sent to another page.
var _jumped: float = -INF
var _sent: float = -INF
var _wants_film: bool = false
var _resumes: bool = false
## Loudness from 0 to 1, side from -1 to 1, and the highest pitch that comes through.
var _hearing: Vector3 = Vector3(0.0, 0.0, 20000.0)
var _deeper: float = 0.0
var _phase: float = 0.0
var _phase_told: float = 0.0

@onready var _frame: SubViewport = $Frame


func _ready() -> void:
	add_to_group(GROUP)


## Whether any of it reaches the player.
func is_heard() -> bool:
	return _hearing.x > 0.0


static func is_possible() -> bool:
	return ClassDB.class_exists(&"CefTexture") and DisplayServer.get_name() != "headless"


func _notification(what: int) -> void:
	# The pause menu holds the video too.
	if what == NOTIFICATION_PAUSED:
		_resumes = playing
		hold()
	elif what == NOTIFICATION_UNPAUSED and _resumes:
		_resumes = false
		_run("window.wizVideo && window.wizVideo()?.play()")


## Opens the page, or shows it again where it was left.
func open() -> void:
	if not is_possible():
		failed.emit()
		return
	if _page:
		_page.set(&"browser_hidden", false)
		return
	_page = ClassDB.instantiate(&"CefTexture") as TextureRect
	_page.set(&"preload_script", _script())
	_sent = _now()
	_page.set(&"url", WATCH % [_goal, int(_goal_now())] if _follows and _goal else address)
	_page.size = Vector2(PAGE_SIZE)
	_page.connect(&"ipc_message", _on_report)
	_page.connect(&"load_finished", _on_loaded)
	_page.connect(&"load_error", _on_load_error)
	_frame.size = PAGE_SIZE
	_frame.add_child(_page)
	if AudioServer.get_driver_name() == "Dummy":
		# Test runs are silent, and the browser would not know.
		_page.call(&"set_audio_muted", true)


## Stops the video and puts the page away. It costs nothing while hidden.
func close() -> void:
	hold()
	_set_playing(false)
	if _page:
		_page.set(&"browser_hidden", true)


func get_picture() -> Texture2D:
	return _page.texture if _page else null


func hold() -> void:
	_run("window.wizVideo && window.wizVideo()?.pause()")


func go_back() -> void:
	if _page:
		_page.call(&"go_back")


## Shows what somebody else's lantern shows. An empty name means that they are still choosing.
func follow(name_of_film: String, at: float, plays: bool) -> void:
	if name_of_film and not is_film(name_of_film):
		return
	_follows = true
	_goal = name_of_film
	_goal_at = maxf(at, 0.0)
	_goal_plays = plays
	_told = _now()


func go_own_way() -> void:
	_follows = false


static func is_film(called: String) -> bool:
	return RegEx.create_from_string(FILM_NAME).search(called) != null


static func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _goal_now() -> float:
	return _goal_at + (_now() - _told if _goal_plays else 0.0)


## Called with every report of the page.
func _keep_up() -> void:
	var now: float = _now()
	if _goal.is_empty():
		if playing:
			hold()
	elif film != _goal:
		if now - _sent > LOAD_PATIENCE or film and now - _sent > JUMP_PAUSE:
			_sent = now
			_run("location.href = '%s'" % (WATCH % [_goal, int(_goal_now())]))
	elif in_ad or over or now - _jumped < JUMP_PAUSE:
		return
	elif playing != _goal_plays:
		_jumped = now - JUMP_PAUSE + 1.0
		_run("window.wizVideo && window.wizVideo()?.%s()" % ("play" if _goal_plays else "pause"))
	elif absf(film_at - _goal_now()) > APART:
		_jumped = now
		_run("{ const video = window.wizVideo && window.wizVideo(); if (video) video.currentTime = %f; }" % _goal_now())


## How the video sounds from where the player is.
func sound_like(volume: float, pan: float, tone: float) -> void:
	var hearing: Vector3 = Vector3(snappedf(volume, 0.005), snappedf(pan, 0.02), snappedf(tone, 50.0))
	var bottom: float = snappedf(deeper, 0.5)
	if hearing != _hearing or bottom != _deeper:
		_hearing = hearing
		_deeper = bottom
		_tell_hearing()


## Whether a chosen video should fill the whole sheet, or the page be shown for choosing.
func show_film(wanted: bool) -> void:
	_wants_film = wanted
	_dress(wanted)


func focus() -> void:
	if _page:
		_page.grab_focus()


## Passes the mouse and keys on. The pointer belongs to the sheet, not to the screen.
func take_input(event: InputEvent) -> void:
	if not _page:
		return
	var copy: InputEvent = event.duplicate() as InputEvent
	var mouse: InputEventMouse = copy as InputEventMouse
	if mouse:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		if motion:
			var step: Vector2 = motion.relative * CURSOR_SPEED * Settings.mouse_sensitivity / Vector2(PAGE_SIZE)
			cursor = (cursor + step).clamp(Vector2.ZERO, Vector2.ONE)
		mouse.position = cursor * Vector2(PAGE_SIZE)
		mouse.global_position = mouse.position
	_frame.push_input(copy, true)


## The same for whoever has a pointer of their own, at this place on the page.
func pass_on(event: InputEvent, at: Vector2) -> void:
	if not _page:
		return
	var copy: InputEvent = event.duplicate() as InputEvent
	if copy is InputEventMouse:
		(copy as InputEventMouse).position = at
		(copy as InputEventMouse).global_position = at
	_frame.push_input(copy, true)


## What runs inside the page.
func _script() -> String:
	return SPY + EAR


## How far into a beat the song is, from 0 to 1.
func phase() -> float:
	return fposmod(_phase + (_now() - _phase_told) * bpm / 60.0, 1.0)


func is_open() -> bool:
	return _page != null


## Lets go of the page altogether. The next open() begins with a new one.
func shut() -> void:
	if not _page:
		return
	_set_playing(false)
	_page.queue_free()
	_page = null
	ready_to_show = false
	film = ""
	film_at = 0.0
	length = 0.0
	over = false
	in_ad = false
	bpm = 0.0
	sure = 0.0
	bass = 0.0
	level = 0.0


func _on_loaded(_url: String, _status: int) -> void:
	_page.call(&"set_zoom_level", ZOOM)
	ready_to_show = true


func _on_load_error(_url: String, code: int, _text: String) -> void:
	# -3 is only a page that was left before it finished loading.
	if code != -3 and not ready_to_show:
		failed.emit()


func _take_beat(message: String) -> void:
	var report: Variant = JSON.parse_string(message)
	if report is not Dictionary or (report as Dictionary)["ear"] is not Array:
		return
	var parts: Array = (report as Dictionary)["ear"]
	if parts.size() != 5 or not parts.all(func(part: Variant) -> bool: return part is float):
		return
	bpm = clampf(parts[0], 0.0, 200.0)
	_phase = clampf(parts[1], 0.0, 1.0)
	_phase_told = _now()
	sure = smoothstep(SURE.x, SURE.y, parts[2])
	bass = clampf(parts[3], 0.0, 1.0)
	level = clampf(parts[4], 0.0, 1.0)


func _on_report(message: String) -> void:
	if message.begins_with("{\"ear\""):
		_take_beat(message)
		return
	var json: JSON = JSON.new()
	if json.parse(message) != OK or json.data is not Dictionary:
		return
	var report: Dictionary = json.data
	var parts: Array = report["color"]
	color = Color(float(parts[0]), float(parts[1]), float(parts[2]))
	var called: String = str(report.get("name", ""))
	called = called if is_film(called) else ""
	var changed: bool = called != film or playing != bool(report["playing"])
	film = called
	film_at = float(report.get("at", 0.0))
	in_ad = bool(report.get("ad", false))
	over = bool(report.get("over", false))
	length = 0.0 if in_ad else float(report.get("long", 0.0))
	_set_playing(bool(report["playing"]))
	if changed:
		film_changed.emit()
	if _follows:
		_keep_up()
	# The page forgets all it was told whenever it loads anew.
	if absf(float(report["volume"]) - _hearing.x) > 0.001:
		_tell_hearing()
	var fills: bool = _wants_film and bool(report["watching"])
	if fills != bool(report["film"]):
		_dress(fills)


func _tell_hearing() -> void:
	_run("window.wizHear && window.wizHear(%f, %f, %f, %f)" % [_hearing.x, _hearing.y, _hearing.z, _deeper])


func _dress(film: bool) -> void:
	_run("document.documentElement.classList.toggle('wizfilm', %s);window.dispatchEvent(new Event('resize'))" % str(film).to_lower())


func _set_playing(value: bool) -> void:
	if playing == value:
		return
	playing = value
	playing_changed.emit(playing)


func _run(code: String) -> void:
	if _page:
		_page.call(&"eval", code)
