class_name WizardState
extends RefCounted
## Everything one has to know about a wizard to draw them: read from the player for the mirror,
## or received from another computer for a visitor.

const WALKING: int = 1
const LEANING: int = 2
const ON_FLOOR: int = 4
const ADRIFT: int = 8
const RAISED: int = 16
const READING: int = 32
## The gesture or dance is told in the same number as the flags: which, and how often one has begun.
const EMOTE_AT: int = 8
const EMOTE_MOST: int = 63
const TURN_AT: int = 14
const TURNS: int = 16
const NUMBERS: int = 21
const LONGEST_VARIETY: int = 40
## Nobody can be further from the middle of the room than this.
const FARTHEST: float = 40.0
const FASTEST: float = 30.0

var feet: Vector3
var eyes: Vector3
var yaw: float = 0.0
var pitch: float = 0.0
var velocity: Vector3
var size: float = 1.0
## Beer and joint together, beer alone, how red the eyes are, and how much a trip sways.
var buzz: float = 0.0
var beer: float = 0.0
var redness: float = 0.0
var sway: float = 0.0
## What a trip shows to everybody: how much of a toad has come through, since whoever took the venom
## cannot see it themselves for most of the time, and the stars that Star Tincture puts into the eyes,
## and the wide pupils of whoever took a Bliss Bomb.
var toad: float = 0.0
var stars: float = 0.0
var bliss: float = 0.0
var walking: bool = true
var leaning: bool = false
var on_floor: bool = true
var adrift: bool = false
## Null while standing, and as soon as they get up.
var seat: Seat
## What is in the hand is told by where it came from: whether it is at the mouth, how much there
## is of it, and which kind. Nothing is held while this is null.
var held: ItemHome
var raised: bool = false
var amount: float = 0.0
var variety: String = ""
var reading: bool = false
## What they do for its own sake (see Emotes), and a number that changes whenever they begin.
var emote: int = 0
var emote_turn: int = 0
## How far the seat is swinging, if it can.
var swing: float = 0.0


func read(player: Player, levels: Buzz, hands: Hands, book: Grimoire) -> void:
	feet = player.global_position
	eyes = player.head_position()
	var aim: Vector3 = -player.get_viewport_camera().global_basis.z
	pitch = asin(clampf(aim.y, -1.0, 1.0))
	# Straight up or down has no direction, so the last one stays.
	if absf(aim.y) <= 0.98:
		yaw = atan2(-aim.x, -aim.z)
	velocity = player.velocity
	size = player.size
	buzz = levels.total()
	beer = levels.levels[&"beer"]
	redness = levels.redness()
	sway = Trips.amount(&"sway")
	toad = Trips.amount(&"faces")
	stars = Trips.amount(&"cosmos")
	bliss = Trips.amount(Closeness.EFFECT)
	walking = player.state == Player.State.WALKING
	leaning = player.lean_in != null
	on_floor = player.is_on_floor()
	adrift = player.adrift
	seat = player.seat if player.state != Player.State.GETTING_UP else null
	held = hands.home if hands.state != Hands.State.RETURNING else null
	raised = held != null and held.item.raised
	amount = held.item.amount() if held else 0.0
	variety = held.item.variety() if held else ""
	reading = book.is_open()
	emote = Emotes.number_of(player.emotes().current)
	emote_turn = player.emotes().turn
	swing = float(seat.get_parent().call(&"swing")) if seat and seat.get_parent().has_method(&"swing") else 0.0


func numbers() -> PackedFloat32Array:
	return PackedFloat32Array([feet.x, feet.y, feet.z, eyes.x, eyes.y, eyes.z, yaw, pitch,
			velocity.x, velocity.y, velocity.z, size, buzz, beer, redness, sway,
			amount, swing, toad, stars, bliss])


func flags() -> int:
	return (WALKING if walking else 0) | (LEANING if leaning else 0) \
			| (ON_FLOOR if on_floor else 0) | (ADRIFT if adrift else 0) \
			| (RAISED if raised else 0) | (READING if reading else 0) \
			| emote << EMOTE_AT | emote_turn << TURN_AT


## Takes what another computer sent. Returns false, and changes nothing, if it makes no sense.
func accept(sent: PackedFloat32Array, sent_flags: int, sent_seat: Seat, sent_held: ItemHome, sent_variety: String) -> bool:
	if sent.size() != NUMBERS:
		return false
	for number: float in sent:
		if not is_finite(number):
			return false
	feet = Vector3(sent[0], sent[1], sent[2]).limit_length(FARTHEST)
	eyes = Vector3(sent[3], sent[4], sent[5]).limit_length(FARTHEST)
	yaw = wrapf(sent[6], -PI, PI)
	pitch = clampf(sent[7], -PI * 0.5, PI * 0.5)
	velocity = Vector3(sent[8], sent[9], sent[10]).limit_length(FASTEST)
	size = clampf(sent[11], Player.TINY_SIZE, 1.0)
	buzz = clampf(sent[12], 0.0, 1.0)
	beer = clampf(sent[13], 0.0, 1.0)
	redness = clampf(sent[14], 0.0, 1.0)
	sway = clampf(sent[15], 0.0, 1.0)
	walking = sent_flags & WALKING != 0
	leaning = sent_flags & LEANING != 0
	on_floor = sent_flags & ON_FLOOR != 0
	adrift = sent_flags & ADRIFT != 0
	seat = sent_seat
	held = sent_held
	raised = sent_flags & RAISED != 0
	reading = sent_flags & READING != 0
	emote = sent_flags >> EMOTE_AT & EMOTE_MOST
	emote_turn = (sent_flags >> TURN_AT) % TURNS
	amount = clampf(sent[16], 0.0, 1.0)
	swing = clampf(sent[17], -1.0, 1.0)
	toad = clampf(sent[18], 0.0, 1.0)
	stars = clampf(sent[19], 0.0, 1.0)
	bliss = clampf(sent[20], 0.0, 1.0)
	variety = sent_variety.left(LONGEST_VARIETY)
	return true


## Becomes what lies between two others.
func blend(from: WizardState, to: WizardState, weight: float) -> void:
	feet = from.feet.lerp(to.feet, weight)
	eyes = from.eyes.lerp(to.eyes, weight)
	yaw = lerp_angle(from.yaw, to.yaw, weight)
	pitch = lerpf(from.pitch, to.pitch, weight)
	velocity = from.velocity.lerp(to.velocity, weight)
	size = lerpf(from.size, to.size, weight)
	buzz = lerpf(from.buzz, to.buzz, weight)
	beer = lerpf(from.beer, to.beer, weight)
	redness = lerpf(from.redness, to.redness, weight)
	sway = lerpf(from.sway, to.sway, weight)
	toad = lerpf(from.toad, to.toad, weight)
	stars = lerpf(from.stars, to.stars, weight)
	bliss = lerpf(from.bliss, to.bliss, weight)
	walking = to.walking
	leaning = to.leaning
	on_floor = to.on_floor
	adrift = to.adrift
	seat = to.seat
	held = to.held
	raised = to.raised
	reading = to.reading
	emote = to.emote
	emote_turn = to.emote_turn
	variety = to.variety
	amount = to.amount
	swing = lerpf(from.swing, to.swing, weight)
