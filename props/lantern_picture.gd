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
let audio = null, gate = null, wall = null, side = null;
const heard = {volume: 0, pan: 0, tone: 20000};
const tune = () => {
	if (!audio) return;
	gate.gain.setTargetAtTime(heard.volume, audio.currentTime, 0.06);
	side.pan.setTargetAtTime(heard.pan, audio.currentTime, 0.06);
	wall.frequency.setTargetAtTime(heard.tone, audio.currentTime, 0.1);
};
window.wizHear = (volume, pan, tone) => { Object.assign(heard, {volume, pan, tone}); tune(); };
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
		gate.connect(wall).connect(side).connect(audio.destination);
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

@onready var _frame: SubViewport = $Frame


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
	if hearing != _hearing:
		_hearing = hearing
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
	return SPY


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


func _on_loaded(_url: String, _status: int) -> void:
	_page.call(&"set_zoom_level", ZOOM)
	ready_to_show = true


func _on_load_error(_url: String, code: int, _text: String) -> void:
	# -3 is only a page that was left before it finished loading.
	if code != -3 and not ready_to_show:
		failed.emit()


func _on_report(message: String) -> void:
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
	_run("window.wizHear && window.wizHear(%f, %f, %f)" % [_hearing.x, _hearing.y, _hearing.z])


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
