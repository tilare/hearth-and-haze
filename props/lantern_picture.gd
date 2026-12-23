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

const HOME: String = "https://www.youtube.com/"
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
	audio.createMediaElementSource(voice).connect(gate);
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
	const color = [0, 0, 0];
	if (playing) try {
		pen.drawImage(video, 0, 0, 2, 2);
		const dots = pen.getImageData(0, 0, 2, 2).data;
		for (let i = 0; i < 16; i++) if (i % 4 < 3) color[i % 4] += dots[i] / 1020;
	} catch (e) {}
	if (window.sendIpcMessage) window.sendIpcMessage(JSON.stringify({
		playing, color, volume: heard.volume, watching: !!video && location.pathname.startsWith('/watch'), film: root.classList.contains('wizfilm')}));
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

## The add-on's CefTexture node, untyped because the add-on may be missing.
var _page: TextureRect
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
	_page.set(&"preload_script", SPY)
	_page.set(&"url", address)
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
	_set_playing(bool(report["playing"]))
	# The page forgets all it was told whenever it loads anew.
	if absf(float(report["volume"]) - _hearing.x) > 0.001:
		_tell_hearing()
	var film: bool = _wants_film and bool(report["watching"])
	if film != bool(report["film"]):
		_dress(film)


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
