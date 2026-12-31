class_name ClubCrowd
extends Node3D
## Everybody who came to the Squeakeasy, no two of them alike. They dance, fetch drinks, sit down
## for a chat, and now and then do something together: a conga line, a wave through the hall,
## somebody carried over everybody's heads, and, very rarely, a circle around a wizard who dances.
##
## All of it but the circle follows from the clock that all players share, so nothing is sent and
## everybody sees the same. Only the host starts a circle, or something out of turn.

enum Event { NONE, CONGA, WAVE, SURF, CIRCLE }

const MESH: String = "res://assets/models/wizard_props/mouse_%s.res"
const CUPS: Array[String] = ["acorn", "thimble", "coupe", "soda"]
const CUP: String = "res://assets/models/wizard_props/mousecup_%s.res"
const SLEEPER: String = "sleeper"
## Places on the floor, in meters of the hall: across, along, and the size of the mouse.
const FLOOR: Dictionary[String, Vector3] = {
	"disco": Vector3(-0.63, -0.41, 0.135), "bee": Vector3(-0.34, -0.46, 0.124), "fan": Vector3(-0.08, -0.40, 0.134), "punk": Vector3(0.21, -0.45, 0.128), "robot": Vector3(0.53, -0.42, 0.133),
	"painter": Vector3(-0.71, -0.19, 0.126), "cowboy": Vector3(-0.45, -0.24, 0.137), "raver": Vector3(-0.19, -0.20, 0.121), "ghost": Vector3(0.10, -0.23, 0.136), "ballerina": Vector3(0.33, -0.21, 0.125),
	"knight": Vector3(0.69, -0.20, 0.139), "hippie": Vector3(-0.59, 0.03, 0.138), "strawberry": Vector3(-0.30, -0.00, 0.127), "sailor": Vector3(0.21, 0.03, 0.132), "aerobics": Vector3(0.71, 0.02, 0.122),
	"rocker": Vector3(-0.68, 0.27, 0.129), "unicorn": Vector3(-0.42, 0.23, 0.133), "pirate": Vector3(-0.11, 0.28, 0.129), "shark": Vector3(0.16, 0.25, 0.140), "frog": Vector3(0.43, 0.29, 0.126),
	"cool": Vector3(0.68, 0.24, 0.135), "bucket": Vector3(-0.50, 0.47, 0.132), "sunflower": Vector3(0.30, 0.48, 0.125),
}
## At the bar, along the walls and in the queue of the washroom: across, along, size; and which way they look, in degrees.
const ASIDE: Dictionary[String, Vector4] = {
	"detective": Vector4(1.140, -0.415, 0.128, 78.0), "gentleman": Vector4(1.140, 0.585, 0.130, 104.0), "swimmer": Vector4(-0.70, 0.98, 0.126, 150.0),
	"cheesehead": Vector4(-1.00, -0.46, 0.130, 70.0), "gardener": Vector4(-0.96, 0.30, 0.122, 100.0), "flapper": Vector4(1.00, 0.74, 0.127, 222.0), "grandpa": Vector4(0.90, 0.63, 0.128, 42.0),
	"astronaut": Vector4(-1.930, 0.300, 0.127, -92.0), "bathrobe": Vector4(-1.800, 0.235, 0.133, -80.0),
}
## Up on the gallery, looking down on everybody.
const UPSTAIRS: Dictionary[String, Vector4] = {
	"diva": Vector4(-1.175, 0.02, 0.131, 90.0), "granny": Vector4(-1.180, 0.56, 0.129, 100.0), "sequins": Vector4(0.42, 0.935, 0.126, 185.0),
}
const GALLERY: float = 0.44
const CHATTING: Array[String] = ["flapper", "grandpa"]
## On the cigar box of the right speaker, in its measures.
const SLEEPS_AT: Vector4 = Vector4(0.082, 0.124, 0.034, 0.125)

const BEATS_PER_DANCE: float = 32.0
const CALM: Array[int] = [ClubMouse.Dance.BOUNCE, ClubMouse.Dance.STEP, ClubMouse.Dance.NOD, ClubMouse.Dance.STEP]
const WILD: Array[int] = [ClubMouse.Dance.HANDS_UP, ClubMouse.Dance.TWIST, ClubMouse.Dance.BOUNCE, ClubMouse.Dance.HANDS_UP, ClubMouse.Dance.STEP]
const WILD_FROM: float = 0.7
## Whoever dances this close to a wizard who dances is delighted.
const DELIGHTED_WITHIN: float = 0.42
## This much more energy all at once is worth a cheer.
const DROP: float = 0.3
## After longer than this without anybody looking, everybody is where they ought to be.
const FORGOTTEN: float = 1.0
## Nearer to where they want to be than this, they need not walk.
const NEAR_ENOUGH: float = 0.015

## One after another they go for a drink, and have it for the rest of the round.
const THIRSTY: Array[String] = ["fan", "cowboy", "ballerina", "sailor", "pirate", "cool", "sunflower"]
const ROUND_SECONDS: float = 26.0
const BAR_X: float = 1.150
const BAR_WAY: float = 0.98
const AT_THE_BAR: Array[float] = [-0.215, 0.0625, 0.3625]
const SERVED_AFTER: float = 16.0
const BACK_AFTER: float = 19.0

## In pairs they sit down in one of the sardine tins; the other one stays free.
const TALKERS: Array[String] = ["disco", "painter", "hippie", "rocker", "robot", "bucket"]
const CHAT_SECONDS: float = 110.0
const CHAT_LASTS: float = 84.0
const SOFA_X: Array[float] = [-0.492, -0.348, 0.188, 0.332]
const SOFA_WAY: Array[float] = [-0.462, -0.340, 0.193, 0.335]
const SOFA_Z: float = 1.196
const SOFA_TOP: float = 0.043
## How far below the hips a mouse meets the seat, in its own height.
const BOTTOM: float = 0.120

## They take turns on the podium, if no wizard wants it: up there for so long in every so many seconds.
const SHOW_OFFS: Array[String] = ["aerobics", "knight", "strawberry", "punk"]
const SHOW_SECONDS: float = 44.0
const SHOW_LASTS: float = 33.0
const ON_TOP: Vector3 = Vector3(0.0, 0.048, 0.0)
const HALFWAY: Vector3 = Vector3(0.145, 0.021, 0.0)
const BESIDE: float = 0.215
## Whoever dances this close to a wizard on the podium turns to look.
const ADMIRES_WITHIN: float = 0.46

## Something for everybody: how often there is a chance for it, and what it may be.
const EVENT_SECONDS: float = 150.0
const CONGA_SHARE: float = 0.38
const WAVE_SHARE: float = 0.72
const SURF_SHARE: float = 0.86
const CONGA_LASTS: float = 52.0
const CONGA_GATHERS: float = 9.0
const CONGA_LINE: Array[String] = ["knight", "unicorn", "bee", "raver", "strawberry", "shark", "frog", "punk", "aerobics", "ghost"]
const CONGA_GAP: float = 0.105
## The way around: half as wide and long as this, with round corners.
const CONGA_WAY: Vector2 = Vector2(0.87, 0.60)
const CONGA_CORNER: float = 0.34
const METERS_PER_BEAT: float = 0.052
const WAVE_LASTS: float = 14.0
const WAVE_SWEEP: float = 3.2
const WAVE_FROM: float = 1.35
const WAVE_WIDTH: float = 0.17

## At some of the drops, if there is room between two other things.
const SURF_AT_DROP: float = 0.45
const SURF_REST: float = 200.0
const SURF_STARS: Array[String] = ["frog", "strawberry", "bee", "raver"]
const SURF_CLIMB: float = 14.0
const SURF_LASTS: float = 17.0
const SURF_UP: Array[Vector3] = [Vector3(0.60, 0.0, -0.655), Vector3(0.60, 0.09, -0.87), Vector3(0.06, 0.09, -0.845)]
## Heels at the edge of the stage; the middle of whoever is carried, right after the fall and at the end.
const SURF_EDGE: Vector3 = Vector3(0.05, 0.09, -0.806)
const SURF_FROM: Vector3 = Vector3(0.05, 0.142, -0.735)
const SURF_TO: Vector3 = Vector3(-0.06, 0.142, -0.155)
const SURF_FALLS: float = 0.85
const SURF_LANDS: float = 1.7
## Half as thick as a mouse in a costume is: that far below its middle are the hands.
const SURF_BACK: float = 0.021
const SURF_FLANK: float = 0.013
## Passed on from hands to hands in so many pushes, one on every other beat.
const SURF_SWING: float = 0.007
## Pairs face each other on both sides of the way, close enough that whoever is carried always lies
## on several of them: how many, from where to where, and how far each stands from the middle.
const LANE_PAIRS: int = 7
const LANE_FROM: float = -0.742
const LANE_TO: float = -0.178
const LANE_WIDE: float = 0.047
## So far beyond head and feet hands still reach.
const LANE_REACH: float = 0.050
## Everybody else leaves the way free, and looks.
const LANE_ROOM: float = 0.135

## A circle around somebody who dances. By request of the user it has to stay a surprise: mostly one
## is simply one of the crowd, and always so when more than one wizard dances.
const CIRCLE_AFTER: float = 22.0
const CIRCLE_AGAIN: float = 75.0
const CIRCLE_CHANCE: float = 0.12
const CIRCLE_CHANCE_WATCHED: float = 0.05
const CIRCLE_FIRST: float = 240.0
const CIRCLE_REST: float = 1200.0
const CIRCLE_LASTS: float = 32.0
const CIRCLE_RADIUS: float = 0.255
## Whoever is not part of it stands at least this far from the middle.
const CIRCLE_OUTSIDE: float = 0.38
const CIRCLE_COUNT: int = 11
const CIRCLE_ROOM: Vector2 = Vector2(0.58, 0.36)
const CIRCLE_LEFT_AFTER: float = 2.5
const CIRCLE_FROM_PODIUM: float = 0.45

## The music has just opened up.
signal dropped

@export var beat: ClubBeat
## The four places in the sardine tins, in the order of SOFA_X.
@export var sofas: Array[Seat]
## What the sleeper sits on.
@export var bed: Node3D
@export var podium: ClubPodium

## Seconds added to the shared clock, for tests.
var time_ahead: float = 0.0

var _dancers: Array[ClubMouse] = []
var _others: Array[ClubMouse] = []
var _by_name: Dictionary[String, ClubMouse] = {}
var _cups: Array[Mesh] = []
var _energy_before: float = 0.0
var _cheer_for: float = 0.0
var _seen_at: float = -INF
## Where each mouse was sent last, and what it is doing there.
var _sent: Dictionary[ClubMouse, Vector3] = {}
var _names: Array[String] = []
var _aside_names: Array[String] = []
## Who lends a hand, from the stage on, and who stands around a wizard.
var _lane: Array[String] = []
var _ring: Array[String] = []
var _before: Event = Event.NONE
var _line: Curve3D
## What the host has set going out of turn: what, when, and around whom.
var _called: Event = Event.NONE
var _called_at: float = -INF
var _circled: int = 0
var _circle_at: Vector3
var _still_for: float = 0.0
var _danced_for: float = 0.0
var _circle_rest: float = CIRCLE_FIRST
var _surf_at: float = -INF
var _surf_judged: float = -INF
var _snores: Array[Label3D] = []

@onready var _cheer_sound: AudioStreamPlayer3D = $Cheer


func _ready() -> void:
	Party.room.share(self, {&"call": [TYPE_INT, TYPE_FLOAT, TYPE_INT]}, [&"call"])
	for file: String in CUPS:
		_cups.append(load(CUP % file) as Mesh)
	_names.assign(FLOOR.keys())
	_aside_names.assign(ASIDE.keys() + UPSTAIRS.keys())
	for who: String in FLOOR:
		var spot: Vector3 = FLOOR[who]
		var turn: float = 180.0 + 60.0 * (_luck(_dancers.size(), 3) - 0.5)
		_dancers.append(_add(who, Vector3(spot.x, 0.0, spot.y), spot.z, turn))
	for who: String in ASIDE:
		var spot: Vector4 = ASIDE[who]
		var mouse: ClubMouse = _add(who, Vector3(spot.x, 0.0, spot.y), spot.z, spot.w)
		_others.append(mouse)
	for who: String in UPSTAIRS:
		var spot: Vector4 = UPSTAIRS[who]
		var mouse: ClubMouse = _add(who, Vector3(spot.x, GALLERY, spot.y), spot.z, spot.w)
		mouse.stands_firm = true
		_others.append(mouse)
	_put_to_bed()
	_line = _lay_line()


func live(delta: float) -> void:
	var now: float = _time()
	var at_once: bool = absf(now - _seen_at) > FORGOTTEN
	_seen_at = now
	_notice_drop(delta)
	podium.has_mouse = false
	_foresee(now)
	if not Party.is_visiting():
		_consider_circle(now, delta)
	var event: Event = _event_now(now)
	var since: float = _event_since(now, event)
	if event != _before:
		_before = event
		_gather(event)
	var movers: PackedVector3Array = []
	for mouse: ClubMouse in _dancers:
		if mouse.is_walking() or event == Event.CONGA and mouse.dance == ClubMouse.Dance.CONGA:
			movers.append(mouse.home())
	for index: int in _dancers.size():
		_direct(index, event, since, now, at_once, delta)
		var mouse: ClubMouse = _dancers[index]
		if mouse.dance != ClubMouse.Dance.SURF:
			mouse.live(Party.nearest_eyes(mouse.global_position), delta, 0.0, movers)
	_lend_hands(event, since)
	for index: int in _others.size():
		var mouse: ClubMouse = _others[index]
		var waves: bool = event == Event.WAVE and _is_in_wave(mouse.position.x, since)
		mouse.is_quick = event == Event.WAVE
		mouse.turn_to(ClubMouse.Dance.CHEER if waves else _idling(index))
		mouse.live(Party.nearest_eyes(mouse.global_position), delta, 0.0, movers)
	_snore(now)


func _time() -> float:
	return Party.shared_seconds() + time_ahead


## Something for everybody, right now. For the host, and for F1.
func call_up(event: Event, around: int = 0) -> void:
	Party.room.ask(self, &"call", [event, _time(), around])


func perform(_action: StringName, args: Array, _mine: bool) -> void:
	var event: int = args[0]
	var at: float = args[1]
	if event < 0 or event >= Event.size() or not is_finite(at):
		return
	_called = event as Event
	_called_at = at
	_circled = args[2]
	_still_for = 0.0
	if _called == Event.SURF:
		_surf_at = at + SURF_CLIMB
	if _called == Event.CIRCLE:
		_circle_at = _feet_of(_circled)


func shared_state() -> Dictionary:
	return {"event": int(_called), "at": _called_at, "around": _circled}


func take_state(state: Dictionary) -> void:
	var at: float = float(state.get("at", -INF))
	if is_finite(at):
		perform(&"call", [int(state.get("event", 0)), at, int(state.get("around", 0))], false)


## Whether somebody is being carried, or a line is going round, and so on.
func going_on() -> Event:
	return _event_now(_time())


func mouse_called(who: String) -> ClubMouse:
	return _by_name.get(who)


func _add(who: String, place: Vector3, size: float, turn: float) -> ClubMouse:
	var index: int = _by_name.size()
	var mouse: ClubMouse = ClubMouse.new()
	mouse.mesh = load(MESH % who) as Mesh
	mouse.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(turn)).scaled(Vector3.ONE * size), place)
	mouse.late = _luck(index, 1) * 1.6 - 0.5
	mouse.zeal = 0.75 + 0.5 * _luck(index, 2)
	add_child(mouse)
	_by_name[who] = mouse
	return mouse


## What is on. Whatever was called up goes before what the clock says.
func _event_now(now: float) -> Event:
	if _called != Event.NONE and _called != Event.SURF and now >= _called_at and now < _called_at + _lasts(_called):
		return _called
	if now >= _surf_at - SURF_CLIMB and now < _surf_at + SURF_LASTS:
		return Event.SURF
	var slot: int = int(now / EVENT_SECONDS)
	var planned: Event = _planned(slot)
	var into: float = now - _starts(slot)
	return planned if into >= 0.0 and into < _lasts(planned) else Event.NONE


func _planned(slot: int) -> Event:
	var luck: float = _luck(slot % 9973, 21)
	if luck < CONGA_SHARE:
		return Event.CONGA
	if luck < WAVE_SHARE:
		return Event.WAVE
	# Songs from outside come without a warning when they open up, so the clock has to do.
	return Event.SURF if luck < SURF_SHARE and beat.song_share > 0.5 else Event.NONE


func _starts(slot: int) -> float:
	return slot * EVENT_SECONDS + 20.0 + 50.0 * _luck(slot % 9973, 22)


func _event_since(now: float, event: Event) -> float:
	if event == _called and now - _called_at < _lasts(event):
		return now - _called_at
	if event == Event.SURF and now < _surf_at + SURF_LASTS and now >= _surf_at - SURF_CLIMB:
		return now - _surf_at + SURF_CLIMB
	return now - _starts(int(now / EVENT_SECONDS))


func _lasts(event: Event) -> float:
	match event:
		Event.CONGA:
			return CONGA_LASTS
		Event.WAVE:
			return WAVE_LASTS
		Event.SURF:
			return SURF_CLIMB + SURF_LASTS
		Event.CIRCLE:
			return CIRCLE_LASTS
	return 0.0


## What one of the dancers does this very moment.
func _direct(index: int, event: Event, since: float, now: float, at_once: bool, delta: float) -> void:
	var mouse: ClubMouse = _dancers[index]
	var who: String = _names[index]
	if event == Event.SURF and who == _star():
		_surf(mouse, since, at_once, delta)
		return
	if mouse.dance == ClubMouse.Dance.SURF:
		mouse.stand_up(mouse.yaw)
		mouse.turn_to(ClubMouse.Dance.CHEER)
	mouse.is_quick = event == Event.WAVE
	if THIRSTY.has(who) and _have_a_drink(mouse, THIRSTY.find(who), now, at_once):
		return
	if event == Event.CONGA and CONGA_LINE.has(who):
		_join_line(mouse, CONGA_LINE.find(who), since, at_once, delta)
		return
	if event != Event.SURF and TALKERS.has(who) and _sit_down(mouse, TALKERS.find(who), now, at_once):
		return
	if (event == Event.NONE or event == Event.WAVE) and SHOW_OFFS.has(who) and _show_off(mouse, SHOW_OFFS.find(who), now, at_once):
		return
	var place: Vector3 = Vector3(FLOOR[who].x, 0.0, FLOOR[who].y)
	var turn: float = PI + 1.05 * (_luck(index, 3) - 0.5)
	var does: ClubMouse.Dance = _dance_of(index)
	if event == Event.WAVE:
		does = ClubMouse.Dance.CHEER if _is_in_wave(mouse.position.x, since) else ClubMouse.Dance.BOUNCE
	elif event == Event.SURF:
		var lane: int = _lane.find(who)
		if lane >= 0:
			place = _place_in_lane(lane)
			var star: Vector3 = _by_name[_star()].position
			var inward: float = -PI * 0.5 if lane % 2 else PI * 0.5
			# Turned to the other side of the way, and a little to whoever is coming.
			turn = inward + clampf(angle_difference(inward, atan2(star.x - place.x, star.z - place.z)), -0.55, 0.55)
			does = ClubMouse.Dance.CARRY if since > SURF_CLIMB - 2.0 and star.z < place.z + 0.12 else ClubMouse.Dance.CHEER
		else:
			var off: float = place.x - _way_at(place.z)
			if absf(off) < LANE_ROOM and place.z < LANE_TO + LANE_ROOM:
				place.x += (LANE_ROOM if off >= 0.0 else -LANE_ROOM) - off
			var star: Vector3 = _by_name[_star()].position
			if since > SURF_CLIMB - 3.0:
				turn = atan2(star.x - place.x, star.z - place.z)
				does = ClubMouse.Dance.CLAP if since < SURF_CLIMB else [ClubMouse.Dance.CHEER, ClubMouse.Dance.HANDS_UP, ClubMouse.Dance.CLAP][index % 3] as ClubMouse.Dance
	elif event == Event.CIRCLE:
		var number: int = _ring.find(who)
		if number >= 0:
			var angle: float = TAU * number / CIRCLE_COUNT
			place = _circle_at + Vector3(sin(angle), 0.0, cos(angle)) * CIRCLE_RADIUS
			turn = angle + PI
			does = ClubMouse.Dance.CHEER if int(beat.beats / 8.0 + number * 0.37) % 4 == 3 else ClubMouse.Dance.CLAP
		else:
			# The others leave the middle to whoever dances there.
			var away: Vector3 = place - _circle_at
			if away.length() < CIRCLE_OUTSIDE:
				place = _circle_at + (away.normalized() if away.length() > 0.01 else Vector3.BACK) * CIRCLE_OUTSIDE
			place = ClubMouse.around_podium(place, ClubMouse.PODIUM_ROOM + 0.005)
	elif podium.has_dancer:
		var there: Vector3 = podium.position - place
		if Vector2(there.x, there.z).length() < ADMIRES_WITHIN:
			turn = atan2(there.x, there.z)
			does = [does, ClubMouse.Dance.CLAP, ClubMouse.Dance.CHEER, does, ClubMouse.Dance.HANDS_UP][(int(beat.beats / 16.0) + index * 3) % 5]
	if _cheer_for > 0.0 and index % 2 == 0 and event != Event.SURF or _is_delighted(index, mouse):
		does = ClubMouse.Dance.CHEER
	_send(mouse, [place], turn, does, at_once)


func _is_delighted(index: int, mouse: ClubMouse) -> bool:
	var own: Player = Party.own_player()
	return index % 3 != 1 and Codex.holds(&"dancing") and own and own.global_position.distance_to(mouse.global_position) < DELIGHTED_WITHIN


## One at a time on the turning wheel. It comes down as soon as a wizard takes an interest.
func _show_off(mouse: ClubMouse, number: int, now: float, at_once: bool) -> bool:
	var turn: int = int(now / SHOW_SECONDS)
	if posmod(turn, SHOW_OFFS.size()) != number or now - turn * SHOW_SECONDS > SHOW_LASTS or not podium.is_free():
		return false
	var out: Vector3 = mouse.home() - podium.position
	out = Vector3(out.x, 0.0, out.z).normalized() if out.length() > 0.02 else Vector3.LEFT
	var step: Vector3 = podium.position + out * HALFWAY.x + Vector3.UP * HALFWAY.y
	mouse.climbs_ahead = true
	var phrase: int = int(beat.beats / BEATS_PER_DANCE)
	var does: ClubMouse.Dance = WILD[int(_luck(number, phrase + 71) * 0.999 * WILD.size())] as ClubMouse.Dance
	_send(mouse, [podium.position + out * BESIDE, step, podium.position + ON_TOP], podium.angle(), does, at_once)
	if not mouse.is_walking():
		# It turns with what it stands on.
		mouse.face(podium.angle())
	podium.has_mouse = not mouse.is_walking() or mouse.home().y > 0.03
	return true


## Walks somewhere if it is not there yet, and does something once it is.
func _send(mouse: ClubMouse, way: PackedVector3Array, turn: float, does: ClubMouse.Dance, at_once: bool) -> void:
	var goal: Vector3 = way[way.size() - 1]
	if at_once:
		mouse.put(goal, turn)
	elif not _sent.has(mouse) or not _sent[mouse].is_equal_approx(goal) or not mouse.is_walking():
		if mouse.home().distance_to(goal) > NEAR_ENOUGH:
			mouse.go(_out_of_the_lounge(mouse.home()) + way, turn)
		else:
			mouse.yaw = turn
	_sent[mouse] = goal
	mouse.turn_to(ClubMouse.Dance.WALK if mouse.is_walking() else does)


## Whoever is behind the pencils, on a seat or up on the stage takes the way out first.
func _out_of_the_lounge(from: Vector3) -> PackedVector3Array:
	if from.z > 1.0:
		var sofa: int = _nearest_sofa(from.x)
		return [Vector3(SOFA_WAY[sofa], 0.0, 1.115), Vector3(SOFA_WAY[sofa], 0.0, 0.70)]
	if from.y > 0.01 and from.y < 0.06 and Vector2(from.x - podium.position.x, from.z - podium.position.z).length() < 0.17:
		var out: Vector3 = Vector3(-0.6, 0.0, 0.8) if from.y > 0.03 else Vector3(from.x - podium.position.x, 0.0, from.z - podium.position.z).normalized()
		return [podium.position + out * HALFWAY.x + Vector3.UP * HALFWAY.y, podium.position + out * BESIDE]
	if from.z > 0.78 and absf(from.x) < 0.8:
		return [Vector3(SOFA_WAY[_nearest_sofa(from.x)], 0.0, 0.70)]
	if from.y > 0.05 and from.z < -0.70:
		return [SURF_UP[1], SURF_UP[0]]
	if from.x > 1.05:
		return [Vector3(BAR_WAY, 0.0, from.z)]
	return []


func _nearest_sofa(x: float) -> int:
	var best: int = 0
	for index: int in SOFA_X.size():
		if absf(SOFA_X[index] - x) < absf(SOFA_X[best] - x):
			best = index
	return best


## Whose turn at the bar it is goes round, and everybody else still has theirs from last time.
func _have_a_drink(mouse: ClubMouse, number: int, now: float, at_once: bool) -> bool:
	var service: int = int(now / ROUND_SECONDS)
	var into: float = now - service * ROUND_SECONDS
	var turn: int = posmod(service - number, THIRSTY.size())
	if turn != 0 or into >= BACK_AFTER:
		mouse.hold(_cups[posmod(service - turn + number, _cups.size())])
		return false
	var z: float = AT_THE_BAR[posmod(service, AT_THE_BAR.size())]
	if into >= SERVED_AFTER:
		mouse.hold(_cups[posmod(service + number, _cups.size())])
	elif at_once or mouse.home().x > BAR_WAY:
		mouse.hold(null)
	_send(mouse, [Vector3(BAR_WAY, 0.0, z), Vector3(BAR_X, 0.0, z)], PI * 0.5, ClubMouse.Dance.CHAT, at_once)
	return true


## A pair at a time, in the one tin or the other. Whoever wants to sit there gets the place.
func _sit_down(mouse: ClubMouse, number: int, now: float, at_once: bool) -> bool:
	var session: int = int(now / CHAT_SECONDS)
	if now - session * CHAT_SECONDS > CHAT_LASTS or posmod(session, TALKERS.size() / 2) != number / 2:
		return false
	var seat: int = (session % 2) * 2 + number % 2
	if seat < sofas.size() and sofas[seat].is_busy():
		return false
	var top: float = SOFA_TOP - BOTTOM * mouse.size
	# Half turned to the other one.
	var turn: float = PI + (0.45 if number % 2 else -0.45)
	var way: PackedVector3Array = [Vector3(SOFA_WAY[seat], 0.0, 0.70), Vector3(SOFA_WAY[seat], 0.0, 1.112), Vector3(SOFA_X[seat], top, SOFA_Z)]
	_send(mouse, way, turn, ClubMouse.Dance.SIT, at_once)
	return true


## They meet at the edge of the floor, go round it as one, and scatter.
func _join_line(mouse: ClubMouse, number: int, since: float, at_once: bool, delta: float) -> void:
	var ahead: float = maxf(since - CONGA_GATHERS, 0.0) * beat.tempo() / 60.0 * METERS_PER_BEAT - number * CONGA_GAP
	var whole: float = _line.get_baked_length()
	var place: Vector3 = _line.sample_baked(fposmod(ahead, whole))
	var next: Vector3 = _line.sample_baked(fposmod(ahead + 0.03, whole)) - place
	var turn: float = atan2(next.x, next.z)
	if since < CONGA_GATHERS or at_once:
		_send(mouse, [place], turn, ClubMouse.Dance.CONGA, at_once)
		return
	mouse.carry(place, turn, delta)
	mouse.turn_to(ClubMouse.Dance.CONGA)


func _lay_line() -> Curve3D:
	var line: Curve3D = Curve3D.new()
	line.bake_interval = 0.02
	for corner: int in 4:
		var middle: Vector2 = (CONGA_WAY - Vector2.ONE * CONGA_CORNER) * Vector2(1.0 if corner in [0, 3] else -1.0, 1.0 if corner < 2 else -1.0)
		for step: int in 9:
			var angle: float = PI * 0.5 * (corner + step / 8.0)
			line.add_point(Vector3(middle.x + cos(angle) * CONGA_CORNER, 0.0, middle.y + sin(angle) * CONGA_CORNER))
	line.add_point(line.get_point_position(0))
	return line


func _is_in_wave(x: float, since: float) -> bool:
	var sweep: int = int(since / WAVE_SWEEP)
	var front: float = lerpf(-WAVE_FROM, WAVE_FROM, fposmod(since, WAVE_SWEEP) / WAVE_SWEEP)
	return absf(x - (front if sweep % 2 == 0 else -front)) < WAVE_WIDTH


func _star() -> String:
	return SURF_STARS[int(_luck(int(fposmod(_surf_at, 9973.0)), 31) * 0.999 * SURF_STARS.size())]


## Who takes part, for as long as it lasts.
func _gather(event: Event) -> void:
	if event == Event.SURF:
		# Everybody without a drink, and as many talkers as it takes.
		_lane = CONGA_LINE.duplicate()
		_lane.erase(_star())
		_lane.append_array(TALKERS.slice(0, 2 * LANE_PAIRS - _lane.size()))
		_lane.sort_custom(func(a: String, b: String) -> bool: return FLOOR[a].y < FLOOR[b].y)
	elif event == Event.CIRCLE:
		# In the order in which they stand around anyway, so nobody has to cross it.
		_ring = CONGA_LINE.duplicate()
		_ring.append("hippie")
		_ring.sort_custom(func(a: String, b: String) -> bool: return _angle_to(a) < _angle_to(b))


func _angle_to(who: String) -> float:
	return fposmod(atan2(FLOOR[who].x - _circle_at.x, FLOOR[who].y - _circle_at.z), TAU)


## Up the steps of the stage, backs to the edge, falls, and is passed on from hands to hands.
func _surf(mouse: ClubMouse, since: float, at_once: bool, delta: float) -> void:
	var up: float = since - SURF_CLIMB
	if up < 0.0:
		if mouse.dance == ClubMouse.Dance.SURF:
			mouse.stand_up(mouse.yaw)
		# Has a good look at the crowd first, and turns around at the last moment.
		var turned: bool = up > -1.6
		_send(mouse, SURF_UP + [SURF_EDGE] as Array[Vector3], PI if turned else 0.0, ClubMouse.Dance.BUILD if turned else ClubMouse.Dance.HANDS_UP, at_once)
		mouse.live(Party.nearest_eyes(mouse.global_position), delta)
		return
	mouse.is_quick = true
	mouse.dance = ClubMouse.Dance.SURF
	mouse.turn_to(ClubMouse.Dance.SURF)
	mouse.live(Party.nearest_eyes(mouse.global_position), delta)
	var pushes: float = _pushes(up)
	var afloat: float = smoothstep(SURF_FALLS, SURF_FALLS + 1.5, up) * (1.0 - smoothstep(SURF_LASTS - SURF_LANDS - 0.8, SURF_LASTS - SURF_LANDS, up))
	# Many hands do not all push the same way.
	var turn: float = PI + afloat * 0.20 * sin(pushes * 1.9)
	mouse.lie(_surfer_at(up), turn, _lying(up) + afloat * 0.05 * sin(pushes * PI), afloat * 0.24 * sin(pushes * 2.4 + 1.0))
	mouse.yaw = PI


## 0 upright, 1 flat on the back. Slowly at first, as one falls.
func _lying(up: float) -> float:
	var falls: float = clampf(up / SURF_FALLS, 0.0, 1.0)
	return pow(falls, 2.2) * (1.0 - smoothstep(SURF_LASTS - SURF_LANDS, SURF_LASTS - 0.3, up))


## How often somebody has pushed until now: each push is quick, and then there is a rest.
func _pushes(up: float) -> float:
	var count: float = maxf(up - SURF_FALLS, 0.0) * beat.tempo() / 120.0
	return floorf(count) + smoothstep(0.0, 0.65, fposmod(count, 1.0))


## Where the middle of whoever is carried is.
func _surfer_at(up: float) -> Vector3:
	var size: float = _by_name[_star()].size
	var whole: float = _pushes(SURF_LASTS - SURF_LANDS)
	var along: float = clampf(_pushes(up) / whole, 0.0, 1.0)
	var place: Vector3 = SURF_FROM.lerp(SURF_TO, along)
	place.x = _way_at(place.z)
	# They give way under the fall, and every push lifts a little.
	var after: float = maxf(up - SURF_FALLS, 0.0)
	place.y += -0.020 * sin(after * 9.0) * exp(-after * 3.2) + SURF_SWING * absf(sin(_pushes(up) * PI)) * minf(after, 1.0)
	if up < SURF_FALLS:
		# About the heels, with a little hop.
		var share: float = up / SURF_FALLS
		var tipped: float = _lying(up) * PI * 0.5
		var heels: Vector3 = SURF_EDGE + Vector3.UP * 0.022 * sin(share * PI)
		var tall: float = ClubMouse.MIDDLE * size
		place = (heels + Vector3(0.0, cos(tipped), sin(tipped)) * tall).lerp(place, smoothstep(0.45, 1.0, share))
	else:
		# Set down feet first.
		place.y = lerpf(place.y, ClubMouse.MIDDLE * size, smoothstep(SURF_LASTS - SURF_LANDS + 0.1, SURF_LASTS - 0.1, up))
	return place


## Whoever is near enough has both hands under whoever is carried.
func _lend_hands(event: Event, since: float) -> void:
	var up: float = since - SURF_CLIMB
	var star: ClubMouse = _by_name[_star()]
	var carried: float = 0.0
	if event == Event.SURF and up > 0.0:
		carried = smoothstep(SURF_FALLS * 0.55, SURF_FALLS, up) * (1.0 - smoothstep(SURF_LASTS - SURF_LANDS + 0.2, SURF_LASTS - 0.7, up))
	for index: int in _dancers.size():
		var mouse: ClubMouse = _dancers[index]
		if carried <= 0.0 or not _lane.has(_names[index]) or mouse.is_walking():
			mouse.lift(Vector3.ZERO, 0.0)
			continue
		# The nearest place on its back, a little to this side.
		var spine: Vector3 = star.basis.y
		var along: float = (mouse.position - star.position).dot(spine) / spine.length_squared()
		var beyond: float = maxf(maxf(-along, along - 0.9), 0.0) * star.size
		var there: Vector3 = star.position + spine * clampf(along, 0.08, 0.80)
		there += Vector3(signf(mouse.position.x - there.x) * SURF_FLANK, -SURF_BACK, 0.0)
		mouse.lift(there, carried * (1.0 - smoothstep(LANE_REACH * 0.3, LANE_REACH, beyond)))


## Their way is not quite straight.
func _way_at(z: float) -> float:
	var along: float = inverse_lerp(SURF_FROM.z, SURF_TO.z, z)
	return lerpf(SURF_FROM.x, SURF_TO.x, along) + 0.022 * sin(along * PI * 2.0)


func _place_in_lane(number: int) -> Vector3:
	var z: float = lerpf(LANE_FROM, LANE_TO, float(number / 2) / (LANE_PAIRS - 1))
	return Vector3(_way_at(z) + (LANE_WIDE if number % 2 else -LANE_WIDE), 0.0, z)


## With the DJ's own pieces one knows beforehand when it all comes back.
func _foresee(now: float) -> void:
	if beat.song_share > 0.5:
		# The clock has said so, see _planned().
		var slot: int = int(now / EVENT_SECONDS)
		if _planned(slot) == Event.SURF and now < _starts(slot) + 1.0:
			_surf_at = _starts(slot) + SURF_CLIMB
		return
	var left: float = beat.until_drop()
	if left < 0.0 or left > SURF_CLIMB + 4.0 or left < SURF_CLIMB:
		return
	var at: float = now + left
	if absf(at - _surf_judged) < 5.0:
		return
	_surf_judged = at
	# In steps of a minute, so that all computers toss the same coin.
	var number: int = int(roundf(at / 60.0)) % 9973
	if at - _surf_at > SURF_REST and _luck(number, 41) < SURF_AT_DROP and _event_now(at) == Event.NONE and _event_now(now) == Event.NONE:
		_surf_at = at


static func is_dancing(state: WizardState) -> bool:
	return state.emote > 0 and Emotes.DANCES.has(Emotes.name_of(state.emote)) and MouseClub.is_below(state.eyes)


## Only on the host, and only for somebody who has danced by themselves for a while.
func _consider_circle(now: float, delta: float) -> void:
	_circle_rest = maxf(_circle_rest - delta, 0.0)
	var dancing: Array[int] = []
	var here: int = 0
	var own: Player = Party.own_player()
	if own and MouseClub.is_below(own.global_position):
		here += 1
		if Codex.holds(&"dancing"):
			dancing.append(0)
	for guest: Guest in Party.guests():
		if is_instance_valid(guest) and MouseClub.is_below(guest.body.state.eyes):
			here += 1
			if is_dancing(guest.body.state):
				dancing.append(guest.id)
	if _called == Event.CIRCLE and now < _called_at + CIRCLE_LASTS:
		_watch_circle(dancing, delta)
		return
	if dancing.size() != 1:
		_danced_for = 0.0
		return
	var before: float = _danced_for
	_danced_for += delta
	var tries: bool = before < CIRCLE_AFTER and _danced_for >= CIRCLE_AFTER or before >= CIRCLE_AFTER and int(before / CIRCLE_AGAIN) != int(_danced_for / CIRCLE_AGAIN)
	if not tries or _circle_rest > 0.0 or _event_now(now) != Event.NONE or not has_room(_feet_of(dancing[0])):
		return
	if randf() < (CIRCLE_CHANCE if here == 1 else CIRCLE_CHANCE_WATCHED):
		_circle_rest = CIRCLE_REST
		call_up(Event.CIRCLE, dancing[0])


## It breaks up as soon as there is nothing left to see.
func _watch_circle(dancing: Array[int], delta: float) -> void:
	var there: bool = dancing.has(_circled) and _feet_of(_circled).distance_to(_circle_at) < CIRCLE_RADIUS
	_still_for = 0.0 if there else _still_for + delta
	if _still_for > CIRCLE_LEFT_AFTER:
		call_up(Event.NONE)


## Whether a circle around this place stays on the dance floor.
func has_room(place: Vector3) -> bool:
	return absf(place.x) < CIRCLE_ROOM.x and absf(place.z) < CIRCLE_ROOM.y and absf(place.y) < 0.02 \
			and Vector2(place.x - podium.position.x, place.z - podium.position.z).length() > CIRCLE_FROM_PODIUM


## Where somebody stands, in the measures of the hall. 0 is the host, whoever looks.
func _feet_of(id: int) -> Vector3:
	var guest_id: int = 1 if id == 0 else id
	if id == Party.own_id() or id == 0 and not Party.is_visiting():
		return to_local(Party.own_player().global_position) if Party.own_player() else Vector3.ZERO
	for guest: Guest in Party.guests():
		if is_instance_valid(guest) and guest.id == guest_id:
			var eyes: Vector3 = to_local(guest.body.state.eyes)
			return Vector3(eyes.x, 0.0, eyes.z)
	return Vector3.ZERO


## Those who only came to look.
func _idling(index: int) -> ClubMouse.Dance:
	var who: String = _aside_names[index]
	if CHATTING.has(who):
		return ClubMouse.Dance.CHAT
	if _cheer_for > 0.0 and index % 3 == 0:
		return ClubMouse.Dance.CHEER
	return [ClubMouse.Dance.REST, ClubMouse.Dance.NOD, ClubMouse.Dance.NOD, ClubMouse.Dance.STEP][int(_luck(index, 50 + int(beat.beats / 64.0) % 997) * 3.999)]


## Asleep on the loudest thing in the house since the second record.
func _put_to_bed() -> void:
	var mouse: ClubMouse = ClubMouse.new()
	mouse.mesh = load(MESH % SLEEPER) as Mesh
	mouse.dance = ClubMouse.Dance.SLEEP
	mouse.stands_firm = true
	mouse.transform = Transform3D(Basis(Vector3.UP, 0.25).scaled(Vector3.ONE * SLEEPS_AT.w), Vector3(SLEEPS_AT.x, SLEEPS_AT.y, SLEEPS_AT.z))
	bed.add_child(mouse)
	_by_name[SLEEPER] = mouse
	for index: int in 3:
		var snore: Label3D = Label3D.new()
		snore.text = "z"
		snore.font = load("res://assets/fonts/im_fell_english/IMFellEnglish-Italic.ttf") as Font
		snore.font_size = 64
		snore.pixel_size = 0.00035
		snore.outline_size = 10
		snore.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		snore.modulate = Color("d8ccff")
		mouse.get_parent().add_child(snore)
		_snores.append(snore)


func _snore(now: float) -> void:
	for index: int in _snores.size():
		var share: float = fposmod(now / 4.5 + index / 3.0, 1.0)
		var snore: Label3D = _snores[index]
		snore.position = Vector3(SLEEPS_AT.x + 0.015 + 0.035 * share + 0.006 * sin(share * 9.0), SLEEPS_AT.y + 0.115 + 0.085 * share, SLEEPS_AT.z + 0.03)
		snore.scale = Vector3.ONE * lerpf(0.5, 1.15, share)
		var seen: float = sin(share * PI)
		snore.modulate.a = seen
		snore.outline_modulate.a = seen * 0.5


## Everybody is delighted for a moment.
func applaud(seconds: float) -> void:
	_cheer_for = maxf(_cheer_for, seconds)
	_cheer_sound.play()


## Everybody changes at their own moment, and all computers agree on it well enough.
func _dance_of(index: int) -> ClubMouse.Dance:
	var phrase: int = int((beat.beats + _luck(index, 4) * BEATS_PER_DANCE) / BEATS_PER_DANCE)
	var list: Array[int] = WILD if beat.energy > WILD_FROM else CALM
	return list[int(_luck(index, phrase + 5) * 0.999 * list.size())] as ClubMouse.Dance


func _notice_drop(delta: float) -> void:
	_cheer_for = maxf(_cheer_for - delta, 0.0)
	var now: float = beat.energy
	if now - _energy_before > DROP:
		_energy_before = now
		_cheer_for = 3.5
		_cheer_sound.play()
		dropped.emit()
	_energy_before = lerpf(_energy_before, now, 1.0 - exp(-0.6 * delta))


## The same number between 0 and 1 for the same question.
func _luck(index: int, salt: int) -> float:
	return fposmod(sin(index * 127.1 + salt * 311.7) * 43758.5453, 1.0)
