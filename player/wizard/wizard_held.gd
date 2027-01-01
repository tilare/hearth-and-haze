class_name WizardHeld
extends RefCounted
## What the slim wizard has in his hands: it goes before the chest or to the lips, and the hands take
## it the way the player's own do (WizardOwnArm), with the very same grip. Used by WizardMotion.

## The player's own hands are drawn at 0.78 of his, so whatever they hold grows with them.
const SCALE: float = 1.282
## Things look along -Z, the skeleton along +Z.
const FACING: Transform3D = Transform3D(Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 1.0, 0.0), Vector3(0.0, 0.0, -1.0), Vector3(0.0, 0.0, 0.0))
## Around what things are held, above the origin.
const CHEST: Vector3 = Vector3(0.0, 1.30, 0.0)
## Where each thing is: ahead is -Z, to his right +X, then degrees.
const AT: Dictionary[StringName, Array] = {
	&"Tankard": [Vector3(0.02, -0.34, -0.37), Vector3(4.0, -30.0, 0.0)],
	&"Teacup": [Vector3(0.05, -0.27, -0.35), Vector3(4.0, -10.0, 0.0)],
	&"BlissGlass": [Vector3(0.07, -0.29, -0.35), Vector3(4.0, 0.0, 0.0)],
	&"LongPipe": [Vector3(0.13, -0.18, -0.21), Vector3(-10.0, -10.0, 0.0)],
	&"Joint": [Vector3(0.13, -0.16, -0.375), Vector3(-4.0, 74.0, 0.0)],
	&"Letter": [Vector3(-0.02, -0.16, -0.395), Vector3(-46.0, -7.0, -3.0)],
	&"WateringCan": [Vector3(0.21, -0.35, -0.39), Vector3(-11.0, 10.0, 12.0)],
	&"FishingRod": [Vector3(0.22, -0.53, -0.25), Vector3(-45.0, 8.0, 4.0)],
	&"Lute": [Vector3(0.09, -0.44, -0.29), Vector3(-12.0, 178.0, -52.0)],
	&"Grimoire": [Vector3(0.0, -0.06, -0.34), Vector3(-47.0, -6.0, -1.0)],
}
## What it is used like: what is not at the lips, compared to the chest as above.
const USED: Dictionary[StringName, Array] = {
	&"Letter": [Vector3(0.0, -0.02, -0.42), Vector3(-22.0, 0.0, 0.0)],
	&"WateringCan": [Vector3(0.19, -0.34, -0.445), Vector3(-31.0, 22.0, 8.0)],
	&"FishingRod": [Vector3(0.21, -0.38, -0.24), Vector3(-8.0, 6.0, -5.0)],
}
## Degrees at the lips, and the place in the thing that touches them.
const SIPPED: Dictionary[StringName, Array] = {
	&"Tankard": [Vector3(40.0, -22.0, 0.0), Vector3(0.0, 0.155, 0.060)],
	&"Teacup": [Vector3(38.0, -14.0, 0.0), Vector3(0.0, 0.094, 0.052)],
	&"BlissGlass": [Vector3(38.0, 0.0, 0.0), Vector3(0.0, 0.118, 0.037)],
	&"LongPipe": [Vector3(-12.0, -20.0, 0.0), Vector3(0.0, 0.0, 0.0)],
	&"Joint": [Vector3(-15.0, 27.0, 0.0), Vector3(0.0, 0.0, -0.006)],
}
## How much further a cup tips as it empties.
const CUPS: Array[StringName] = [&"Tankard", &"Teacup", &"BlissGlass"]
const TIPS_ON: float = 34.0
## The wand's own movements are made for the player's eyes. How much of them is left, and from where.
const FLICK: float = 0.80
const FLICK_AT: Vector3 = Vector3(0.03, -0.01, 0.05)
## Whatever is in the hand floats here while the wand is out.
const SET_ASIDE: Vector3 = Vector3(-0.16, -0.16, -0.04)
## Knees need room: how much further away these are in a seat.
const ON_LAP: Dictionary[StringName, Vector3] = {
	&"Lute": Vector3(0.0, 0.10, -0.03),
	&"WateringCan": Vector3(0.0, 0.04, 0.0),
	&"FishingRod": Vector3(0.0, 0.05, 0.0),
}
const PIPE_BOWL: float = 0.535
## The stem is shorter than the player's, or no arm could reach the bowl.
const PIPE_LENGTH: float = 0.42
## What is further from the chest than this is out of reach.
const OUT_OF_REACH: float = 0.85
const LUTE_SCALE: float = 1.0

var thing: Node3D
var kind: StringName
## His wand. It counts only while it casts.
var wand: Wand
## Between the chest and the lips.
var lift: float = 0.0
## Of a drink: how much is left.
var left: float = 1.0
## How short the stem of the pipe is here.
var squeeze: float = 1.0
## The real things stay before the player's eyes, and these go into his hands instead. For the mirror.
var twin: HeldTwin
var wand_twin: HeldTwin
## Where the thing is in the world if it has only just been taken, from where it will be.
var way: Callable
## It floats home by itself.
var is_leaving: bool = false
## Tuning: replaces the tables above.
var trial: Array = []

var _arms: Array[WizardOwnArm] = []
var _aside: float = 0.0


## Null for empty hands.
func take(what: Node3D) -> void:
	thing = what
	_arms = _arms_of(what)
	if what:
		kind = _kind_of(what)


func is_casting() -> bool:
	return is_instance_valid(wand) and wand.is_visible_in_tree() and (wand.get_node("Grip") as Node3D).visible


## Puts the thing in its place and tells the hands. Called after the head has been placed.
func arrange(motion: WizardMotion, delta: float) -> void:
	for side: int in 2:
		motion.grip[side] = null
	var world: Transform3D = motion.figure.skeleton.global_transform
	var casting: bool = is_casting()
	_aside = move_toward(_aside, 1.0 if casting else 0.0, delta * 4.0)
	if is_instance_valid(thing):
		var at: Transform3D = _place(motion)
		if kind == &"Grimoire":
			# The book opens and rises inside its node.
			at = at * _inside(thing, "Book").affine_inverse()
		if way.is_valid():
			at = world.affine_inverse() * (way.call(world * at) as Transform3D)
		if twin:
			twin.place(world * at, squeeze)
		else:
			thing.global_transform = world * at
			if thing is FishingRod:
				(thing as FishingRod).placed()
		_tell(motion, _arms, thing, at, casting)
		motion.purse = lift * (1.0 if kind == &"LongPipe" or kind == &"Joint" else 0.4)
	if casting:
		var inside: Transform3D = _inside(wand, "Grip")
		var flick: Transform3D = Transform3D(inside.basis.scaled(Vector3.ONE * SCALE), inside.origin * FLICK + FLICK_AT)
		var at: Transform3D = motion.chest_frame(CHEST) * FACING * flick * inside.affine_inverse()
		if wand_twin:
			wand_twin.place(world * at)
		else:
			wand.global_transform = world * at
		_tell(motion, _arms_of(wand), wand, at, false)
	motion.settle_grips(delta)


func _tell(motion: WizardMotion, arms: Array[WizardOwnArm], what: Node3D, at: Transform3D, only_left: bool) -> void:
	var back: Transform3D = what.global_transform.affine_inverse()
	for arm: WizardOwnArm in arms:
		var side: int = WizardMotion.LEFT if arm.side == WizardOwnArm.Which.LEFT else WizardMotion.RIGHT
		# His left hand comes to the neck of the lute from below, while the player's own reaches over it.
		if arm.name != &"Below" and arm.get_parent().has_node("Below"):
			continue
		if only_left and side == WizardMotion.RIGHT:
			continue
		var here: Transform3D = back * arm.global_transform
		if kind == &"LongPipe" and what == thing:
			# The bowl comes closer when the stem is shortened, and the hand with it.
			here.origin.z += PIPE_BOWL * (1.0 - squeeze)
		if is_leaving and what == thing or (at * here).origin.distance_to(motion.bones.at[motion.chest()]) > OUT_OF_REACH:
			continue
		motion.grip[side] = arm
		motion.grip_at[side] = at * here


static func _inside(what: Node3D, part: String) -> Transform3D:
	return (what.get_node(part) as Node3D).transform.orthonormalized()


static func _arms_of(what: Node3D) -> Array[WizardOwnArm]:
	var arms: Array[WizardOwnArm] = []
	if what:
		for node: Node in what.find_children("*", "Node3D", true, false):
			if node is WizardOwnArm:
				arms.append(node as WizardOwnArm)
	return arms


## In the space of the skeleton, which looks along +Z.
func _place(motion: WizardMotion) -> Transform3D:
	var size: Vector3 = Vector3.ONE * (LUTE_SCALE if kind == &"Lute" else SCALE)
	var rest: Array = AT[kind] if trial.is_empty() else trial
	var chest: Transform3D = motion.chest_frame(CHEST)
	var at: Transform3D = chest * FACING * _turned(rest[0] as Vector3, rest[1] as Vector3)
	var weight: float = smoothstep(0.0, 1.0, lift)
	if weight > 0.0:
		var used: Transform3D = at
		if SIPPED.has(kind):
			var sip: Array = SIPPED[kind]
			var degrees: Vector3 = sip[0]
			if kind in CUPS:
				degrees.x += TIPS_ON * (1.0 - left)
			used = motion.lips() * FACING * _turned(Vector3.ZERO, degrees) * Transform3D(Basis.IDENTITY, -(sip[1] as Vector3) * SCALE)
		elif USED.has(kind):
			used = chest * FACING * _turned(USED[kind][0] as Vector3, USED[kind][1] as Vector3)
		at = at.interpolate_with(used, weight)
	if ON_LAP.has(kind):
		at.origin += chest.basis * FACING.basis * (ON_LAP[kind] * motion.seated())
	at.origin += chest.basis * FACING.basis * SET_ASIDE * smoothstep(0.0, 1.0, _aside)
	return Transform3D(at.basis.orthonormalized().scaled(size), at.origin)


static func _turned(place: Vector3, degrees: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(degrees * (PI / 180.0)), place)


static func _kind_of(what: Node3D) -> StringName:
	if what is Grimoire:
		return &"Grimoire"
	return StringName((what.get_script() as Script).get_global_name())
