class_name ClubPage
extends LanternPicture
## YouTube in the club. One page is for choosing: a click on a video does not open it, but hands
## its name to the DJ. Another one plays what was chosen, and listens to it, so that lights and
## mice know where the beat is.

## Somebody clicked a video.
signal picked(film: String, title: String)

## Catches clicks on videos, and keeps the previews quiet.
const PICKER: String = """;(() => {
if (window.top !== window || window.wizPicker) return;
window.wizPicker = true;
const HOLDER = 'ytd-rich-item-renderer,ytd-video-renderer,ytd-compact-video-renderer,ytd-grid-video-renderer,ytd-playlist-video-renderer,ytd-playlist-panel-video-renderer,yt-lockup-view-model,ytm-shorts-lockup-view-model,ytm-shorts-lockup-view-model-v2,ytd-reel-item-renderer';
const nameIn = (address) => {
	const to = new URL(address, location.href);
	if (to.pathname === '/watch') return to.searchParams.get('v') || '';
	return to.pathname.startsWith('/shorts/') ? to.pathname.split('/')[2] : '';
};
const pick = (name, title) => window.sendIpcMessage && window.sendIpcMessage(JSON.stringify({pick: name, title: (title || '').trim().slice(0, 200)}));
window.addEventListener('click', event => {
	const link = event.target instanceof Element && event.target.closest('a[href]');
	if (!link) return;
	const host = new URL(link.href, location.href).hostname;
	if (!/(^|\\.)(youtube|google)\\.[a-z.]+$/.test(host) || /googleadservices|doubleclick|\\/aclk|\\/pagead/.test(link.href)) {
		// Advertisements lead out of the club, and there is no way back.
		event.preventDefault();
		event.stopImmediatePropagation();
		return;
	}
	const name = nameIn(link.href);
	if (!name) return;
	event.preventDefault();
	event.stopImmediatePropagation();
	const holder = link.closest(HOLDER);
	const words = holder && ['#video-title', 'h3 a', 'h3', '[title]'].map(what => holder.querySelector(what)).find(found => found && (found.getAttribute('title') || found.textContent).trim());
	pick(name, (words && (words.getAttribute('title') || words.textContent)) || link.getAttribute('title') || link.textContent);
}, true);
document.addEventListener('play', event => event.target.pause && event.target.pause(), true);
let last = '';
setInterval(() => {
	// Some ways of the page lead to a video without a click on a link.
	const name = nameIn(location.href);
	if (name && name !== last) { pick(name, document.title.replace(/ - YouTube$/, '')); history.back(); }
	last = name;
}, 400);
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

const LONGEST_TITLE: int = 70
## How sure the page has to be of a beat before anybody dances to it.
const SURE: Vector2 = Vector2(0.055, 0.12)
## Colors of a film are rarely as strong as those of a club.
const SATURATION: float = 0.72
const GREY: float = 0.10

@export var for_choosing: bool = false

## Of the song that plays: its tempo, how certain that is, how hard the bass hits and how loud it is.
var bpm: float = 0.0
var sure: float = 0.0
var bass: float = 0.0
var level: float = 0.0
## The two colors of the film that differ most.
var warm: Color = Color("ff4d8c")
var cool: Color = Color("33bfff")

var _phase: float = 0.0
var _phase_told: float = 0.0


func _script() -> String:
	return SPY + (PICKER if for_choosing else EAR)


## How far into a beat the song is, from 0 to 1.
func phase() -> float:
	return fposmod(_phase + (_now() - _phase_told) * bpm / 60.0, 1.0)


func shut() -> void:
	super()
	bpm = 0.0
	sure = 0.0
	bass = 0.0
	level = 0.0


func _on_report(message: String) -> void:
	if message.begins_with("{\"ear\""):
		_take_beat(message)
	elif message.begins_with("{\"pick\""):
		_take_pick(message)
	else:
		super(message)
		_take_colors(message)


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


func _take_pick(message: String) -> void:
	var report: Variant = JSON.parse_string(message)
	if report is not Dictionary:
		return
	var called: String = str((report as Dictionary)["pick"])
	if is_film(called):
		picked.emit(called, fit_title(str((report as Dictionary).get("title", ""))))


## Titles come from the internet and from other computers: plain text, one line, not too long.
static func fit_title(title: String) -> String:
	var plain: String = ""
	for index: int in mini(title.length(), 400):
		var letter: int = title.unicode_at(index)
		plain += " " if letter < 32 or letter == 127 or letter >= 0x200b and letter <= 0x200f or letter >= 0x2028 and letter <= 0x202e or letter >= 0x2066 and letter <= 0x2069 else title[index]
	plain = " ".join(plain.split(" ", false))
	if plain.length() > LONGEST_TITLE:
		plain = plain.left(LONGEST_TITLE - 1).strip_edges() + "…"
	return plain if plain else "Something without a name"


func _take_colors(message: String) -> void:
	var report: Variant = JSON.parse_string(message)
	if report is not Dictionary or (report as Dictionary).get("four") is not Array:
		return
	var four: Array = (report as Dictionary)["four"]
	if four.size() != 12:
		return
	var found: Array[Color] = []
	for index: int in 4:
		var dot: Color = Color(float(four[index * 3]), float(four[index * 3 + 1]), float(four[index * 3 + 2]))
		if dot.s > GREY and dot.v > 0.04:
			found.append(dot)
	if found.is_empty():
		return
	found.sort_custom(func(a: Color, b: Color) -> bool: return a.s * a.v > b.s * b.v)
	var other: float = found[0].h
	for dot: Color in found:
		if _apart(dot.h, found[0].h) > _apart(other, found[0].h):
			other = dot.h
	# One color alone is no light show.
	if _apart(other, found[0].h) < 0.10:
		other = fposmod(found[0].h + 0.38, 1.0)
	warm = Color.from_hsv(found[0].h, SATURATION, 1.0)
	cool = Color.from_hsv(other, SATURATION, 1.0)


static func _apart(one: float, other: float) -> float:
	return absf(wrapf(one - other, -0.5, 0.5))
