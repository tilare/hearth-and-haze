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

const LONGEST_TITLE: int = 70
## Colors of a film are rarely as strong as those of a club.
const SATURATION: float = 0.72
const GREY: float = 0.10

@export var for_choosing: bool = false

## The two colors of the film that differ most.
var warm: Color = Color("ff4d8c")
var cool: Color = Color("33bfff")


func _script() -> String:
	return SPY + PICKER if for_choosing else super()


func _on_report(message: String) -> void:
	if message.begins_with("{\"pick\""):
		_take_pick(message)
	else:
		super(message)
		if not message.begins_with("{\"ear\""):
			_take_colors(message)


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
