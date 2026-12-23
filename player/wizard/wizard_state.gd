class_name WizardState
extends RefCounted
## Everything one has to know about a wizard to draw them: read from the player for the mirror,
## or received from another computer for a visitor.

const WALKING: int = 1
const LEANING: int = 2
const ON_FLOOR: int = 4
const ADRIFT: int = 8
const NUMBERS: int = 16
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
var walking: bool = true
var leaning: bool = false
var on_floor: bool = true
var adrift: bool = false
## Null while standing, and as soon as they get up.
var seat: Seat


func read(player: Player, levels: Buzz) -> void:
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
	walking = player.state == Player.State.WALKING
	leaning = player.lean_in != null
	on_floor = player.is_on_floor()
	adrift = player.adrift
	seat = player.seat if player.state != Player.State.GETTING_UP else null


func numbers() -> PackedFloat32Array:
	return PackedFloat32Array([feet.x, feet.y, feet.z, eyes.x, eyes.y, eyes.z, yaw, pitch,
			velocity.x, velocity.y, velocity.z, size, buzz, beer, redness, sway])


func flags() -> int:
	return (WALKING if walking else 0) | (LEANING if leaning else 0) \
			| (ON_FLOOR if on_floor else 0) | (ADRIFT if adrift else 0)


## Takes what another computer sent. Returns false, and changes nothing, if it makes no sense.
func accept(sent: PackedFloat32Array, sent_flags: int, sent_seat: Seat) -> bool:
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
	walking = to.walking
	leaning = to.leaning
	on_floor = to.on_floor
	adrift = to.adrift
	seat = to.seat
