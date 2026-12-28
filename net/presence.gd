extends Node
## What friends see on Discord: that somebody is here, where they sit, the hour, the weather and
## how many wizards there are. Never the code of the tower, and nothing about beer, smoke or
## trips. Only while the game is played, not in tests, and only if the setting allows it.

## Belongs to the project, not to a person, and is no secret.
const APP_ID: String = "1586595409407647908"
## Discord shows no picture unless it is told which one. This is the application's icon, where
## Discord keeps it: a new icon there gets a new address, so change it here as well.
const ICON: String = "https://cdn.discordapp.com/app-icons/%s/aa2faf51f7412e9285b2b7ad85188ea0.png?size=512" % APP_ID
const NAME: String = "Hearth & Haze"
## Discord takes five changes in twenty seconds.
const LOOK_SECONDS: float = 5.0
const IDLE: String = "Pottering about the tower"
## By the beginning of the codex state of a seat.
const SEATS: Dictionary[String, String] = {
	"seated:armchair": "In the armchair by the fire",
	"seated:hammock": "In the hammock",
	"seated:hot_tub": "Soaking in the hot tub",
	"seated:rocking_chair": "Rocking on the balcony",
	"seated:garden_chair": "Out on the balcony",
	"seated:hearth_cushion": "On a cushion by the hearth",
	"seated:window_seat": "In the window, looking out",
	"seated:stool": "At the apothecary table",
	"seated:chessboard": "Pondering a chessboard",
	"seated:coach": "Riding a very small train",
}

var _discord: DiscordRichPresence
var _shown: Dictionary = {}
var _since: int = int(Time.get_unix_time_from_system())
var _party: String = "%016x" % randi()
var _look: Timer = Timer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_look)
	_look.timeout.connect(_tell)
	_look.start(LOOK_SECONDS)
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"discord":
			_tell())


## Whether there is anything to tell. Tools and tests put the room into the tree by themselves,
## so there is no current scene, and the two windows of dev/two.bat are not a game either.
func is_wanted() -> bool:
	return Settings.discord and get_tree().current_scene != null and Party.TRIAL not in OS.get_cmdline_user_args()


func describe() -> Dictionary:
	var about: Dictionary = {
		"details": _doing(),
		"state": "%s, %s" % [Climate.phase.title, Climate.weather.title.to_lower()],
		"timestamps": {"start": _since},
		"assets": {"large_image": ICON, "large_text": NAME},
	}
	if Party.in_company():
		about["party"] = {"id": _party, "size": [Party.members.size(), Party.MOST]}
	return about


func _doing() -> String:
	# The club is a secret, so this is all anybody hears about it.
	if Codex.holds(&"in_club"):
		return "Out. Would not say where"
	if Codex.holds(&"line_out"):
		return "Fishing off the balcony"
	if Codex.holds(&"picture"):
		return "Watching the magic lantern"
	for seat: String in SEATS:
		if Codex.holds_any(seat):
			return SEATS[seat]
	return "Listening to a record" if Codex.holds(&"music") else IDLE


func _tell() -> void:
	if not is_wanted():
		# Closing the connection takes everything back.
		if _discord:
			_discord.queue_free()
			_discord = null
		return
	if not _discord:
		_discord = DiscordRichPresence.new()
		_discord.app_id = APP_ID
		add_child(_discord)
		_shown = {}
	var about: Dictionary = describe()
	if about != _shown:
		_shown = about
		_discord.set_activity(about)
