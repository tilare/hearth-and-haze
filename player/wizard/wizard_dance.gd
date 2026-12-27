class_name WizardDance
extends RefCounted
## The dances of the wizard: for every moment of a dance, how hips, back, head, feet and hands
## differ from standing still. Beats go in, a pose comes out; WizardMotion puts it on the body.
## Everything is in the space of the skeleton: +X his left, +Y up, +Z ahead.

enum { LEFT, RIGHT }

## Dances that need a quick beat.
const QUICK: Array[StringName] = [&"jig", &"raven", &"fever", &"twist"]
## Seconds from one dance to the next.
const CHANGE_SECONDS: float = 0.6

## Of the hips: how far they are off, and how they lean, turn and tilt.
var hips: Vector3
var lean: Vector3
var chest: Vector3
var head: Vector3
## How far each foot is from where it stands, how its heel is lifted, how far its toes turn.
var feet: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]
var heels: PackedFloat32Array = [0.0, 0.0]
var toes: PackedFloat32Array = [0.0, 0.0]
## 0 for feet that step by themselves, because the dance goes around.
var leads_feet: float = 1.0
## Radians the whole wizard turns with every beat.
var turning: float = 0.0
## For each hand as in WizardMotion.Reach, relative to the chest.
var places: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]
var fingers: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]
var palms: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]
var elbows: PackedVector3Array = [Vector3.ZERO, Vector3.ZERO]
var curls: PackedFloat32Array = [0.0, 0.0]
## An outstretched index finger.
var points: PackedFloat32Array = [0.0, 0.0]
var smile: float = 0.0
var squint: float = 0.0

var kind: StringName = &""

var _before: WizardDance
var _changed: float = 1.0


## Once a frame. `beats` may be any number; the dances repeat.
func step(what: StringName, beats: float, delta: float) -> void:
	if what != kind:
		if kind:
			_before = _copy()
			_changed = 0.0
		kind = what
	_changed = minf(_changed + delta / CHANGE_SECONDS, 1.0)
	_clear()
	call(&"_" + kind, beats)
	if _before and _changed < 1.0:
		_mix(_before, 1.0 - smoothstep(0.0, 1.0, _changed))
	else:
		_before = null


static func _wave(turns: float) -> float:
	return sin(TAU * turns)


static func _part(value: float, from: float, to: float, soft: float) -> float:
	return smoothstep(from, from + soft, value) * (1.0 - smoothstep(to - soft, to, value))


func _hand(side: int, place: Vector3, along: Vector3, palm: Vector3, elbow: Vector3, curl: float) -> void:
	places[side] = place
	fingers[side] = along
	palms[side] = palm
	elbows[side] = elbow
	curls[side] = curl


## The same for both, said for the left one.
func _both(place: Vector3, along: Vector3, palm: Vector3, elbow: Vector3, curl: float) -> void:
	var over: Vector3 = Vector3(-1.0, 1.0, 1.0)
	_hand(LEFT, place, along, palm, elbow, curl)
	_hand(RIGHT, place * over, along * over, palm * over, elbow * over, curl)


func _on_hip(side: int) -> void:
	var out: float = 1.0 if side == LEFT else -1.0
	_hand(side, Vector3(out * 0.185, 0.93, 0.035), Vector3(-out * 0.35, -0.55, 0.75), Vector3(-out * 0.9, 0.1, -0.35), Vector3(out * 1.0, 0.1, -0.35), 0.35)


# ---- the dances

## From one foot to the other, for whoever would rather not commit.
func _sway(b: float) -> void:
	var p: float = _wave(b * 0.5)
	hips = Vector3(0.085 * p, -0.014 - 0.045 * absf(p), 0.0)
	lean = Vector3(0.0, 0.10 * p, -0.07 * p)
	chest = Vector3(0.02, -0.10 * p, 0.09 * p)
	head = Vector3(0.05 * absf(p), 0.0, 0.17 * p)
	heels = [0.35 * maxf(-p, 0.0), 0.35 * maxf(p, 0.0)]
	for side: int in 2:
		var out: float = 1.0 if side == LEFT else -1.0
		_hand(side, Vector3(out * 0.215, 1.05 + 0.06 * p * out, 0.27 + 0.05 * p * out), Vector3(-out * 0.35, 0.30, 0.9), Vector3(-out * 0.9, -0.1, -0.3), Vector3(out * 0.8, -0.7, -0.35), 0.75)
	smile = 0.55


## Around and around with a partner who is not there, down on one, up on two and three.
func _waltz(b: float) -> void:
	var up: float = sin(fposmod(b / 3.0, 1.0) * PI)
	var p: float = _wave(b / 6.0)
	hips = Vector3(0.045 * p, -0.040 + 0.055 * up, 0.0)
	lean = Vector3(-0.03, 0.0, -0.05 * p)
	chest = Vector3(-0.05, 0.10 * p, 0.03 * p)
	head = Vector3(-0.06, 0.30, 0.07 * p)
	heels = [0.42 * up, 0.42 * up]
	leads_feet = 0.0
	turning = TAU / 12.0
	_hand(LEFT, Vector3(0.44, 1.34 + 0.02 * up, 0.25), Vector3(0.45, 0.75, 0.45), Vector3(-0.35, -0.35, 0.85), Vector3(0.8, -0.6, -0.3), 0.40)
	_hand(RIGHT, Vector3(-0.07, 1.19 + 0.02 * up, 0.40), Vector3(0.95, 0.10, 0.20), Vector3(0.20, 0.0, -1.0), Vector3(-1.0, -0.15, 0.1), 0.22)
	smile = 0.45
	squint = 0.55


## Both hands on a long spoon, and now and then a pinch of something.
func _cauldron(b: float) -> void:
	var a: float = TAU * b * 0.5
	var pot: Vector3 = Vector3(0.11 * cos(a), 1.00, 0.36 + 0.06 * sin(a))
	var bar: float = fposmod(b, 8.0)
	var pinch: float = _part(bar, 5.6, 8.0, 0.7)
	hips = Vector3(-0.055 * cos(a), -0.065, -0.035 * sin(a))
	lean = Vector3(0.08, 0.10 * cos(a), 0.05 * cos(a))
	chest = Vector3(0.10, 0.12 * cos(a), -0.05 * cos(a))
	head = Vector3(0.16 - 0.10 * pinch, 0.10 * cos(a) - 0.18 * pinch, 0.08 * pinch)
	feet = [Vector3(0.035, 0.0, 0.03), Vector3(-0.035, 0.0, -0.03)]
	heels = [0.25 * maxf(cos(a), 0.0), 0.25 * maxf(-cos(a), 0.0)]
	_hand(LEFT, pot + Vector3(0.030, -0.045, 0.0), Vector3(-0.45, 0.0, 0.9), Vector3(-0.9, 0.0, -0.45), Vector3(0.9, -0.5, -0.3), 0.95)
	_hand(RIGHT, pot + Vector3(-0.030, 0.055, 0.0), Vector3(0.45, 0.0, 0.9), Vector3(0.9, 0.0, -0.45), Vector3(-0.9, -0.4, -0.3), 0.95)
	var high: Vector3 = Vector3(-0.12, 1.36 + 0.025 * _wave(b * 2.0), 0.40)
	places[RIGHT] = places[RIGHT].lerp(high, pinch)
	fingers[RIGHT] = fingers[RIGHT].lerp(Vector3(0.45, -0.75, 0.45), pinch)
	palms[RIGHT] = palms[RIGHT].lerp(Vector3(0.45, -0.25, -0.85), pinch)
	curls[RIGHT] = lerpf(curls[RIGHT], 0.45 + 0.2 * _wave(b * 2.0), pinch)
	smile = 0.3 + 0.5 * pinch


## Hands on the hips, one knee after the other, and once around.
func _jig(b: float) -> void:
	var hop: float = absf(sin(PI * b))
	var kicks: int = LEFT if fposmod(b, 2.0) < 1.0 else RIGHT
	var out: float = 1.0 if kicks == LEFT else -1.0
	hips = Vector3(-0.03 * out * hop, -0.050 + 0.105 * hop, 0.0)
	lean = Vector3(-0.03, 0.10 * out * hop, 0.05 * out * hop)
	chest = Vector3(0.0, -0.08 * out * hop, -0.04 * out * hop)
	head = Vector3(-0.05 + 0.07 * hop, 0.0, 0.09 * out * hop)
	feet[kicks] = Vector3(0.02 * out, 0.21, 0.17) * hop
	feet[1 - kicks] = Vector3(0.0, 0.035, 0.0) * hop
	heels[kicks] = 0.30 * hop
	heels[1 - kicks] = 0.35 * hop
	var phrase: float = fposmod(b, 16.0)
	turning = TAU / 4.0 if phrase >= 8.0 and phrase < 12.0 else 0.0
	_on_hip(LEFT)
	_on_hip(RIGHT)
	# One arm goes up for the last four.
	var up: float = _part(phrase, 11.7, 16.0, 0.6)
	places[RIGHT] = places[RIGHT].lerp(Vector3(-0.33, 1.66 + 0.03 * hop, 0.14), up)
	fingers[RIGHT] = fingers[RIGHT].lerp(Vector3(-0.15 + 0.25 * out * hop, 1.0, 0.05), up)
	palms[RIGHT] = palms[RIGHT].lerp(Vector3(0.25, 0.0, 1.0), up)
	elbows[RIGHT] = elbows[RIGHT].lerp(Vector3(-0.9, -0.3, 0.0), up)
	curls[RIGHT] = lerpf(curls[RIGHT], 0.05, up)
	smile = 0.95


## Elbows, then wings, with the head of somebody who has seen a crumb.
func _raven(b: float) -> void:
	var flap: float = _wave(b)
	var wide: float = _part(fposmod(b, 8.0), 3.8, 8.0, 0.55)
	var p: float = _wave(b * 0.5)
	hips = Vector3(0.035 * p, -0.085 + 0.030 * absf(p), -0.03)
	lean = Vector3(0.16, 0.0, -0.05 * p)
	chest = Vector3(0.06, 0.12 * p * (1.0 - wide), 0.0)
	var peck: float = pow(maxf(flap, 0.0), 2.0)
	head = Vector3(-0.22 + 0.34 * peck * (1.0 - 0.6 * wide), 0.32 * p * (1.0 - wide), 0.0)
	feet = [Vector3(0.02, 0.10 * maxf(p, 0.0), 0.05 * maxf(p, 0.0)), Vector3(-0.02, 0.10 * maxf(-p, 0.0), 0.05 * maxf(-p, 0.0))]
	heels = [0.35 * maxf(p, 0.0), 0.35 * maxf(-p, 0.0)]
	toes = [0.25, -0.25]
	_both(Vector3(0.165, 1.165, 0.135).lerp(Vector3(0.53, 1.27 + 0.17 * flap, 0.05), wide),
			Vector3(-0.65, -0.35, 0.55).lerp(Vector3(0.95, 0.45 * _wave(b - 0.12), 0.05), wide),
			Vector3(-0.50, 0.0, -0.85).lerp(Vector3(0.0, -1.0, 0.10), wide),
			Vector3(1.0, -0.35 + 0.75 * flap, -0.10).lerp(Vector3(0.3, -0.7, -0.6), wide), lerpf(0.85, 0.0, wide))
	smile = 0.35


## One finger to the stars, one to the floor, and no regrets.
func _fever(b: float) -> void:
	var side: int = RIGHT if fposmod(b, 16.0) < 8.0 else LEFT
	var out: float = 1.0 if side == LEFT else -1.0
	var over: Vector3 = Vector3(out, 1.0, 1.0)
	var high: float = smoothstep(0.18, 0.82, 0.5 + 0.5 * cos(PI * b))
	# The arms change places every eight beats: one is back at the hip before the other leaves it, and
	# the body passes through the middle meanwhile.
	var eighth: float = fposmod(b, 8.0)
	var takes_over: float = smoothstep(0.0, 1.0, eighth) * (1.0 - smoothstep(7.0, 8.0, eighth))
	var p: float = (high * 2.0 - 1.0) * out * takes_over
	hips = Vector3(-0.070 * p, -0.045 + 0.020 * high, 0.0)
	lean = Vector3(0.0, 0.14 * p, 0.09 * p)
	chest = Vector3(0.04 - 0.08 * high, 0.10 * p, -0.07 * p)
	head = Vector3(0.10 - 0.26 * high, (0.40 * high - 0.10) * out * takes_over, 0.0)
	feet[1 - side] = Vector3(-0.07 * out, 0.0, 0.03) * takes_over
	heels[1 - side] = 0.30 * (1.0 - high) * takes_over
	heels[side] = 0.30 * high * takes_over
	_on_hip(side)
	var place: Vector3 = Vector3(-0.05, 0.98, 0.31).lerp(Vector3(0.37, 1.66, 0.17), high) + Vector3(0.10, 0.0, 0.12) * sin(PI * high)
	var along: Vector3 = Vector3(-0.60, -0.60, 0.35).lerp(Vector3(0.55, 0.85, 0.15), high) + Vector3(0.0, 0.0, 0.5) * sin(PI * high)
	var palm: Vector3 = Vector3(0.20, -0.45, -0.85).lerp(Vector3(-0.35, 0.05, 0.90), high) + Vector3(-0.6, -0.3, 0.0) * sin(PI * high)
	places[side] = places[side].lerp(place * over, takes_over)
	fingers[side] = fingers[side].lerp(along * over, takes_over)
	palms[side] = palms[side].lerp(palm * over, takes_over)
	elbows[side] = elbows[side].lerp(Vector3(0.9, -0.5, -0.2) * over, takes_over)
	curls[side] = lerpf(curls[side], 1.15, takes_over)
	points[side] = takes_over
	_on_hip(1 - side)
	smile = 0.8


## Hips one way, shoulders the other, slowly down and up again. The robe does the rest.
func _twist(b: float) -> void:
	var p: float = _wave(b * 0.5)
	var low: float = 0.5 - 0.5 * cos(TAU * b / 8.0)
	hips = Vector3(0.02 * p, -0.055 - 0.085 * low, -0.02 * low)
	lean = Vector3(0.05 + 0.08 * low, 0.50 * p, 0.0)
	chest = Vector3(0.02, -0.72 * p, 0.05 * p)
	head = Vector3(-0.02, 0.0, 0.08 * p)
	feet = [Vector3(0.03, 0.0, 0.02), Vector3(-0.03, 0.0, -0.02)]
	heels = [0.30 + 0.15 * low, 0.30 + 0.15 * low]
	toes = [0.55 * p, 0.55 * p]
	for side: int in 2:
		var out: float = 1.0 if side == LEFT else -1.0
		_hand(side, Vector3(out * 0.235, 1.09, 0.25), Vector3(-out * 0.25, 0.15, 0.95), Vector3(-out * 0.95, -0.1, -0.25), Vector3(out * 0.9, -0.5, -0.45), 0.95)
	smile = 0.85


## Arms up, eyes shut. There should be a small flame in each hand.
func _candle(b: float) -> void:
	var p: float = _wave(b * 0.25)
	hips = Vector3(0.065 * p, -0.012 - 0.02 * absf(p), 0.0)
	lean = Vector3(-0.02, 0.0, -0.06 * p)
	chest = Vector3(-0.05, 0.0, -0.03 * p)
	head = Vector3(-0.12, 0.0, 0.05 * p)
	heels = [0.25 * maxf(-p, 0.0), 0.25 * maxf(p, 0.0)]
	for side: int in 2:
		var out: float = 1.0 if side == LEFT else -1.0
		_hand(side, Vector3(out * 0.44 + 0.05 * p, 1.55 - 0.03 * p * out, 0.2), Vector3(out * 0.08 + 0.35 * p, 1.0, 0.05), Vector3(-out * 0.35, 0.0, 0.95), Vector3(out * 0.9, -0.5, -0.1), 0.12)
	smile = 0.5
	squint = 0.92


# ---- from one to the next

func _clear() -> void:
	hips = Vector3.ZERO
	lean = Vector3.ZERO
	chest = Vector3.ZERO
	head = Vector3.ZERO
	feet.fill(Vector3.ZERO)
	heels.fill(0.0)
	toes.fill(0.0)
	points.fill(0.0)
	leads_feet = 1.0
	turning = 0.0
	smile = 0.0
	squint = 0.0


func _copy() -> WizardDance:
	var copy: WizardDance = WizardDance.new()
	for field: StringName in [&"hips", &"lean", &"chest", &"head", &"leads_feet", &"smile", &"squint"]:
		copy.set(field, get(field))
	for field: StringName in [&"feet", &"heels", &"toes", &"places", &"fingers", &"palms", &"elbows", &"curls", &"points"]:
		# Packed arrays are shared until somebody writes into one.
		copy.set(field, get(field).duplicate())
	return copy


func _mix(other: WizardDance, weight: float) -> void:
	for field: StringName in [&"hips", &"lean", &"chest", &"head", &"leads_feet", &"smile", &"squint"]:
		set(field, lerp(get(field), other.get(field), weight))
	for side: int in 2:
		feet[side] = feet[side].lerp(other.feet[side], weight)
		heels[side] = lerpf(heels[side], other.heels[side], weight)
		toes[side] = lerpf(toes[side], other.toes[side], weight)
		places[side] = places[side].lerp(other.places[side], weight)
		fingers[side] = fingers[side].lerp(other.fingers[side], weight)
		palms[side] = palms[side].lerp(other.palms[side], weight)
		elbows[side] = elbows[side].lerp(other.elbows[side], weight)
		curls[side] = lerpf(curls[side], other.curls[side], weight)
		points[side] = lerpf(points[side], other.points[side], weight)
