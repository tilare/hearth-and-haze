class_name MouseClub
extends Node3D
## The Squeakeasy, a nightclub of mice. One gets there through the small house and up its
## stairs, but it would never fit into the wall: it lies far below the tower, and whoever walks
## through the dark passage is moved to a passage just like it, down here.
##
## Nobody grows back while they are in the house or the club, whatever becomes of the trip.

const GROUP: StringName = &"mouse_club"
const STATE: StringName = &"in_club"
## Everything lower than this belongs to the club.
const DEPTH: float = -6.0
## Past the middle by this much, so nobody goes back and forth on the line.
const PAST: float = 0.02
## How far one sees in here.
const FARTHEST: float = 8.0
## What one hears, and the highest tone of it: at the house, inside, on the landing, at the
## curtain, and in the club.
const OUTDOORS: Vector2 = Vector2(0.16, 105.0)
const GROUND_FLOOR: Vector2 = Vector2(0.32, 140.0)
const LANDING: Vector2 = Vector2(0.60, 230.0)
const CURTAIN: Vector2 = Vector2(0.72, 520.0)
const CLUB: Vector2 = Vector2(1.0, 20000.0)
## In the jar, and in the washroom with its doors shut.
const JAR: Vector2 = Vector2(0.40, 240.0)
const WASHROOM: Vector2 = Vector2(0.62, 620.0)
## Behind the wall at -X, and how far south the washroom begins, in the measures of the club.
const BEHIND_WALL: float = -1.62
const WASHROOM_FROM: float = -0.08
const EARSHOT: float = 0.9
const HEARING_RATE: float = 6.0
## How far away the outdoors is in the house and down here, see SoapFilm.shut_out().
const HUSH_HOUSE: float = 1.0
const HUSH_CLUB: float = 6.0

## Something somebody chose is playing, and heard.
const SONG_STATE: StringName = &"club_song"
## The DJ: how many beats he does one thing, what he does in turn, and how long before the next
## piece he listens to it and before a drop his hands go up.
const DJ_BEATS: float = 16.0
const DJ_WORK: Array[ClubMouse.Dance] = [
	ClubMouse.Dance.DECKS, ClubMouse.Dance.SCRATCH, ClubMouse.Dance.DECKS, ClubMouse.Dance.HEADPHONE, ClubMouse.Dance.HANDS_UP, ClubMouse.Dance.SCRATCH,
]
const LISTENS_BEFORE: float = 12.0
const HANDS_UP_BEFORE: float = 4.5
const DJ_CELEBRATES: float = 3.5
const DANCED_AFTER: float = 4.0
## How thick the air is when the fog machine has done its work, and how long everybody is glad about confetti.
const FOG_IN_AIR: float = 0.13
const GLAD_ABOUT_PAPER: float = 3.0

const LINES_IN: Array[String] = [
	"Down here, nobody has ever asked what you do for a living.",
	"The floor is made of buttons. Every coat in the tower has been robbed for this.",
	"It is ten times as loud as it is large.",
]
const LINE_OUT: String = "Your ears go on without it for a while."

@export var house: SmallDoor

var _heard: Vector2 = Vector2(0.0, 105.0)
var _inside: bool = false
var _visits: int = 0
## Seconds danced since coming in.
var _danced_for: float = 0.0
var _ears: ClubEars
var _air: Environment
var _halo: TripHalo
var _usual_far: float = 0.0
## The last song of the player's own that was celebrated.
var _cheered: int = 0
var _celebrates: float = 0.0

@onready var _hall: Node3D = %Hall
@onready var _passage: ClubPassage = $Passage
@onready var _beat: ClubBeat = $Beat
@onready var _crowd: ClubCrowd = %Crowd
@onready var _lights: ClubLights = %Lights
@onready var _bar: ClubBar = %Bar
@onready var _dj: ClubMouse = %Dj
@onready var _dj_use: Interactable = $DjUse
@onready var _dj_talker: Talker = $DjTalker
@onready var _decks: Array[Node3D] = [%DeckLeft, %DeckRight]
@onready var _floor: ShaderMaterial = (%Floor as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial
@onready var _tiles: ShaderMaterial = (%Tiles as MeshInstance3D).mesh.surface_get_material(0) as ShaderMaterial
@onready var _queue: ClubQueue = $Queue
@onready var _song: ClubPage = $Song
@onready var _booth: ClubBooth = $Booth
@onready var _jar: ClubJar = %Jar
@onready var _speakers: Array[ClubSpeaker] = [$Hall/SpeakerLeft, $Hall/SpeakerRight]
@onready var _doors: Array[ClubDoor] = [$Hall/WashDoor1, $Hall/WashDoor2]
@onready var _fog: ClubFog = $FogMachine
@onready var _podium: ClubPodium = %Podium
@onready var _popper: ClubPopper = $Popper
@onready var _chatters: Array[ClubChatter] = [$Cloakroom, $Stall]
@onready var _way: Vector3 = _passage.global_position - house.passage().global_position


func _ready() -> void:
	add_to_group(GROUP)
	# Before the player moves, so that the move belongs to one of the two places only.
	process_physics_priority = -10
	Party.room.share(self, {&"skip": [TYPE_FLOAT]})
	_dj_use.interacted.connect(_on_dj)
	_crowd.dropped.connect(_on_dropped)
	_fog.pressed.connect(_on_fog)
	_popper.fired.connect(_on_paper)
	_podium.conquered.connect(_on_podium)
	_ears = ClubEars.new()
	add_child(_ears)
	_queue.use_page(_song)
	_beat.song = _song
	_booth.use_beat(_beat)
	_booth.picked.connect(_on_picked)
	_queue.gave_up.connect(func(_title: String) -> void: _dj_talker.say_about(&"broken"))
	_make_air()
	_hall.hide()


func _exit_tree() -> void:
	SoapFilm.shut_out(get_instance_id(), 0.0)
	Trips.keep_small = false
	Codex.set_state(SONG_STATE, false)


func _physics_process(_delta: float) -> void:
	var player: Player = Party.own_player()
	if not player:
		return
	_update_size(player)
	if player.state != Player.State.WALKING:
		return
	if house.passage().is_in(player.global_position) and house.passage().to_local(player.global_position).z < -PAST:
		_move(player, _way, true)
	elif _passage.is_in(player.global_position) and _passage.to_local(player.global_position).z > PAST:
		_move(player, -_way, false)


## Small as long as one is in the house or down here. Whoever stands before the door grows.
func _update_size(player: Player) -> void:
	var small: bool = player.size < Interactor.TINY_ENOUGH
	Trips.keep_small = small and (is_below(player.global_position) or house.holds(player.global_position, Trips.keep_small))
	player.slim = Trips.keep_small


func _move(player: Player, way: Vector3, inside: bool) -> void:
	for puff: Node in player.tricks().get_children():
		if puff is SmokeShape:
			(puff as SmokeShape).global_position += way
	player.shift(way)
	_set_inside(inside)


func _set_inside(inside: bool) -> void:
	if _inside == inside:
		return
	_inside = inside
	var camera: Camera3D = Party.own_player().get_viewport_camera()
	if inside:
		_usual_far = camera.far
		camera.far = FARTHEST
		camera.environment = _air
	else:
		camera.far = _usual_far
		camera.environment = null
		_hand_back()
	_danced_for = 0.0
	Codex.set_state(STATE, inside)
	Events.club_changed.emit(inside)
	if inside:
		Events.happened.emit(&"club_entered")
		Events.remarked.emit(LINES_IN[_visits % LINES_IN.size()])
		_visits += 1
	else:
		Events.remarked.emit(LINE_OUT)


func _notice_dancing(delta: float) -> void:
	if not _inside or not Codex.holds(&"dancing") or _danced_for > DANCED_AFTER:
		return
	_danced_for += delta
	if _danced_for > DANCED_AFTER:
		Events.happened.emit(&"club_danced")
		_dj_talker.say_about(&"danced")


## Mug, joint and pipe of the bar stay here.
func _hand_back() -> void:
	var hands: Hands = Party.own_player().get_node(^"Head/Camera/Hands") as Hands
	if hands.home and _bar.owns(hands.home):
		Events.put_away_requested.emit()


func _process(delta: float) -> void:
	var player: Player = Party.own_player()
	if not player:
		return
	# Whoever is taken away from here by other means than the passage.
	var below: bool = is_below(player.global_position)
	if below != _inside:
		_set_inside(below)
	_listen(player.get_viewport_camera().global_position, delta)
	_play_songs(player, delta)
	_hall.visible = below or Party.heads().any(is_below) and is_below(get_viewport().get_camera_3d().global_position)
	if not _hall.visible:
		return
	_air.adjustment_enabled = not is_equal_approx(Settings.brightness, 1.0)
	_air.adjustment_brightness = Settings.brightness
	_halo.update()
	_notice_dancing(delta)
	_celebrates = maxf(_celebrates - delta, 0.0)
	_floor.set_shader_parameter(&"visitor", (%Floor as Node3D).to_local(player.global_position))
	_podium.live(delta, _beat, _fog.amount)
	_crowd.live(delta)
	_fog.live(delta, _podium.bright)
	_popper.live(delta)
	_lights.fog = _fog.amount
	_lights.live(delta)
	_thicken_air()
	_bar.live(delta)
	_booth.live(delta)
	_jar.live(delta)
	for speaker: ClubSpeaker in _speakers:
		speaker.live(_beat.bass, delta)
	for door: ClubDoor in _doors:
		door.live(delta)
	for one: ClubChatter in _chatters:
		one.live(delta)
	_tiles.set_shader_parameter(&"film_share", _queue.share)
	if _queue.share > 0.0 and _song.get_picture():
		_tiles.set_shader_parameter(&"film", _song.get_picture())
	_dj.turn_to(_busy_with())
	_dj.live(Party.nearest_eyes(_dj.global_position), delta, _dj_talker.mouth)
	for deck: Node3D in _decks:
		deck.rotate_y(-TAU * 0.55 * delta)


## What the DJ does. He knows his own pieces, so he knows what comes; with other people's he makes do.
func _busy_with() -> ClubMouse.Dance:
	var drop: float = _beat.until_drop()
	_dj.is_quick = drop >= 0.0 and drop < HANDS_UP_BEFORE or _celebrates > 0.0
	if _celebrates > 0.0:
		return ClubMouse.Dance.CHEER
	if drop >= 0.0 and drop < HANDS_UP_BEFORE:
		return ClubMouse.Dance.BUILD
	var mix: float = _beat.until_mix()
	if mix >= 0.0 and mix < LISTENS_BEFORE:
		return ClubMouse.Dance.HEADPHONE
	return DJ_WORK[int(_beat.beats / DJ_BEATS) % DJ_WORK.size()]


static func is_below(place: Vector3) -> bool:
	return place.y < DEPTH and Vector2(place.x, place.z).length() < 4.0


func _listen(ears: Vector3, delta: float) -> void:
	var goal: Vector2 = Vector2(0.0, OUTDOORS.y)
	var hush: float = 0.0
	if is_below(ears):
		var along: float = clampf(inverse_lerp(PAST, -0.17, _passage.to_local(ears).z), 0.0, 1.0) if _passage.is_in(ears) else 1.0
		goal = CURTAIN.lerp(CLUB, along * along)
		var here: Vector3 = to_local(ears)
		if here.x < BEHIND_WALL and not _passage.is_in(ears):
			goal = CLUB.lerp(WASHROOM, clampf((BEHIND_WALL - here.x) / 0.12, 0.0, 1.0)) if here.z > WASHROOM_FROM else goal
		var deep: float = _jar.depth_of(ears)
		if deep > 0.0:
			goal = Vector2(lerpf(CLUB.x, JAR.x, deep), CLUB.y * pow(JAR.y / CLUB.y, sqrt(deep)))
		hush = HUSH_CLUB
	elif house.holds(ears, true):
		hush = HUSH_HOUSE
		var there: Vector3 = house.passage().to_local(ears)
		if house.is_upstairs(ears):
			goal = LANDING.lerp(CURTAIN, clampf(1.0 - Vector2(there.x - 0.05, there.z - 0.155).length() / 0.16, 0.0, 1.0))
		else:
			goal = GROUND_FLOOR
	else:
		var far: float = ears.distance_to(house.global_position)
		goal.x = OUTDOORS.x * clampf(1.0 - far / EARSHOT, 0.0, 1.0)
	_heard = _heard.lerp(goal, 1.0 - exp(-HEARING_RATE * delta))
	_beat.nearness = _heard.x if _heard.x > 0.002 else 0.0
	_beat.cutoff = _heard.y
	SoapFilm.shut_out(get_instance_id(), hush)
	_ears.inside = is_below(ears)


## Songs play for whoever is in house or club, and nobody has to be there for the list to go on.
func _play_songs(player: Player, delta: float) -> void:
	var near: bool = _is_near(player.head_position())
	var alone: bool = not Party.guests().any(func(guest: Guest) -> bool:
		return is_instance_valid(guest) and _is_near(guest.body.state.eyes))
	_queue.live(near, alone, delta)
	if not near:
		_booth.rest()
	_beat.song_share = _queue.share
	Codex.set_state(SONG_STATE, _queue.sounding and _inside)
	var song: ClubQueue.Song = _queue.current()
	if song and _queue.sounding and _inside and song.by == Party.own_id() and song.key != _cheered:
		_cheered = song.key
		Events.happened.emit(&"club_song")


func _is_near(eyes: Vector3) -> bool:
	return is_below(eyes) or house.holds(eyes, true)


func _on_dropped() -> void:
	(%Confetti as GPUParticles3D).restart()
	_celebrates = DJ_CELEBRATES
	if _inside:
		Trips.hurry_wave()


func _on_fog(mine: bool) -> void:
	if mine:
		Events.happened.emit(&"club_fog")
		_dj_talker.say_about(&"fog")


func _on_paper(mine: bool) -> void:
	_crowd.applaud(GLAD_ABOUT_PAPER)
	_celebrates = DJ_CELEBRATES
	if _inside:
		Trips.hurry_wave()
	if mine:
		Events.happened.emit(&"club_confetti")
		_dj_talker.say_about(&"confetti")


func _on_podium() -> void:
	Events.happened.emit(&"club_podium")
	_dj_talker.say_about(&"podium")


func _on_picked(film: String, title: String) -> void:
	if _queue.is_full():
		_booth.say("Twelve is as far as he can count.")
		return
	_queue.add(film, title)
	_dj_talker.say_about(&"asked")


func _on_dj() -> void:
	_dj_talker.say_about(&"chat")


## The DJ goes on to the next piece.
func ask_for_next() -> void:
	if _queue.current():
		_queue.skip()
		return
	Party.room.ask(self, &"skip", [_beat.to_next()])


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	var seconds: float = args[0]
	if is_finite(seconds):
		_beat.skipped = clampf(seconds, 0.0, 36000.0)


func shared_state() -> Dictionary:
	return {"skipped": _beat.skipped}


func take_state(state: Dictionary) -> void:
	perform(&"skip", [float(state.get("skipped", 0.0))], false)


## Something for the whole crowd, for F1.
func call_up(event: ClubCrowd.Event) -> void:
	_crowd.call_up(event)


## Fog and paper out of turn, for F1.
func play_with(what: StringName) -> void:
	if what == &"fog":
		Party.room.ask(_fog, &"press")
	else:
		Party.room.ask(_popper, &"fire", [randi_range(1, 9999)])


## Straight there, for F1. Whoever is too large is made small first.
func bring(player: Player) -> void:
	if is_below(player.global_position):
		return
	if player.size > Interactor.TINY_ENOUGH:
		for trip: TripData in Trips.all:
			if trip.id == Trips.SHRINKING and not Trips.current == trip:
				Trips.begin(trip)
				Trips.skip_stage()
		Trips.make_small()
		while player.size > Player.TINY_SIZE * 1.02 and Trips.is_active():
			await get_tree().physics_frame
	player.shift(_passage.to_global(Vector3(0.0, 0.004, -0.155)) - player.global_position)


func _thicken_air() -> void:
	var fog: float = _fog.amount
	_air.fog_enabled = fog > 0.003
	_air.fog_density = FOG_IN_AIR * fog
	_air.fog_light_color = _beat.warm().lerp(_beat.cool(), 0.5).lerp(Color("5a4a78"), 0.6)
	_air.fog_light_energy = 0.10 + 0.14 * _beat.energy


## The air down here has no sky, no far light bouncing about, and nothing to pay for either.
func _make_air() -> void:
	_air = Environment.new()
	_air.background_mode = Environment.BG_COLOR
	_air.background_color = Color.BLACK
	_air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_air.ambient_light_color = Color("6a5588")
	_air.ambient_light_energy = 0.70
	_air.tonemap_mode = Environment.TONE_MAPPER_AGX
	var room: Environment = get_world_3d().environment
	if room:
		_air.tonemap_mode = room.tonemap_mode
		_air.tonemap_exposure = room.tonemap_exposure
		_air.tonemap_white = room.tonemap_white
	_air.glow_enabled = true
	_air.glow_intensity = 0.6
	_air.glow_bloom = 0.04
	_air.glow_hdr_threshold = 0.95
	_air.ssao_enabled = true
	_air.ssao_radius = 0.06
	_air.ssao_intensity = 2.0
	_halo = TripHalo.new(_air)
