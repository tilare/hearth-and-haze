class_name WizardDrape
extends RefCounted
## Robe, cape, beard, hair, hat and trinket of the slim wizard: rows of bones whose ends are pulled
## toward where they would rest, lag behind, fall, and are kept off legs, body, floor and seat.
## Used by WizardMotion, after the body and before the bones are handed over.

const SKIRTS: int = 12
const CAPES: int = 5
const FASTEST: float = 9.0
## Beyond this in one frame somebody was moved, not walking.
const FRESH_AFTER: float = 0.6
## Share of the wizard's speed at which the cloth is at ease; the rest is wind against it.
const ALONG: float = 0.86
const THIGH: float = 0.088
const SHIN: float = 0.072
## How thick a leg is for the cloth beside it, and how much further that cloth goes along.
const LEG_ROOM: float = 0.095
const LAP_ROOM: float = 0.105
## How thick the legs are at hip, knee and ankle.
const FOLDED: Array[float] = [0.055, 0.070, 0.066]
## The left boot at rest from the ball of the foot to its tip, and how thick it is there.
const BOOT: Array[Vector4] = [Vector4(0.100, 0.060, 0.10, 0.060), Vector4(0.130, 0.048, 0.25, 0.052), Vector4(0.142, 0.100, 0.30, 0.052)]
## The mantle over the robe.
const ROBE_ROOM: float = 0.055
const LEG_WIDTH: Vector2 = Vector2(0.12, 0.27)
const TRUNK: float = 0.165
## A sleeve before the mantle, and how far to its sides the cloth goes along.
const SLEEVE_ROOM: float = 0.075
const SLEEVE_WIDTH: Vector2 = Vector2(0.07, 0.20)


class Chain:
	var bones: PackedInt32Array
	## From where each bone begins to where it ends, at rest.
	var rows: PackedVector3Array
	var lengths: PackedFloat32Array
	## In the world.
	var tips: PackedVector3Array
	var speeds: PackedVector3Array
	var stiff: float = 100.0
	var drag: float = 10.0
	var weight: float = 3.0
	## Outward at rest.
	var out: Vector3
	var angle: float = 0.0
	## Radians off its place at most, and what each further joint may add.
	var room: float = 9.0
	var more: float = 0.0


## Sitting surface above the skeleton's origin.
var seat: float = -INF
## Its height that far ahead of the hips, see WizardMotion.
var surface: Callable
## Whether there is something behind the back.
var leans: bool = false
var sitting: float = 0.0
var crossed: float = 0.0
var lying: float = 0.0
## Sitting with the legs on the seat.
var along: float = 0.0
## A hand in the beard: how firmly, and how far down it is.
var pull: Vector2
## How much thicker the legs are in what is worn.
var thick: float = 0.0
var fresh: bool = true

var _b: WizardBones
var _skirt: Array[Chain] = []
var _cape: Array[Chain] = []
var _beard: Chain
var _hat: Chain
var _trinket: Chain
var _hair: Array[Chain] = []
var _hips: int
var _chest: int
var _spine: int
var _head: int
var _thighs: PackedInt32Array
var _shins: PackedInt32Array
var _ankles: PackedInt32Array
var _toes: PackedInt32Array
var _shoulders: PackedInt32Array
var _elbows: PackedInt32Array
var _wrists: PackedInt32Array
var _was_at: Vector3
## How fast the body goes, in the skeleton's space: the air inside a robe goes along with it.
var _carried: Vector3
## Places along both legs that have to stay inside the robe, and how far a strip has to open for them.
var _inside: PackedVector3Array = []
var _least: float = -9.0
var _delta: float = 0.016
var _into: Transform3D
var _out: Transform3D
## Down, in the skeleton's space.
var _down: Vector3


func _init(of: WizardBones) -> void:
	_b = of
	_hips = of.id("hips")
	_spine = of.id("spine")
	_chest = of.id("chest")
	_head = of.id("head")
	_thighs = of.pair("upperleg")
	_shins = of.pair("lowerleg")
	_ankles = of.pair("foot")
	_toes = of.pair("toes")
	_shoulders = of.pair("upperarm")
	_elbows = of.pair("lowerarm")
	_wrists = of.pair("hand")
	for i: int in SKIRTS:
		var strip: Chain = _chain(["skirt_%d_0" % i, "skirt_%d_1" % i, "skirt_%d_2" % i], 0.214, 115.0, 9.5, 2.4)
		strip.angle = TAU * i / SKIRTS
		strip.out = Vector3(sin(strip.angle), 0.0, cos(strip.angle))
		_skirt.append(strip)
	for i: int in CAPES:
		var strip: Chain = _chain(["cape_%d_0" % i, "cape_%d_1" % i, "cape_%d_2" % i], 0.38, 60.0, 7.5, 2.4)
		strip.angle = deg_to_rad(100.0 + 40.0 * i)
		strip.out = Vector3(sin(strip.angle), 0.0, cos(strip.angle))
		_cape.append(strip)
	_beard = _chain(["beard_0", "beard_1", "beard_2", "beard_3"], 0.127, 210.0, 13.0, 2.0)
	_beard.room = 0.9
	_hat = _chain(["hat_1", "hat_2", "hat_3", "hat_4"], 0.09, 520.0, 20.0, 1.2)
	# Its wide lower part hardly bends, or the cloth folds into itself.
	_hat.room = 0.035
	_hat.more = 0.085
	_trinket = _chain(["trinket"], 0.119, 26.0, 2.6, 6.0)
	_hair = [_chain(["hair_0", "hair_1"], 0.20, 150.0, 12.0, 2.0), _chain(["side.l"], 0.29, 130.0, 11.0, 2.0), _chain(["side.r"], 0.29, 130.0, 11.0, 2.0)]
	for hair: Chain in _hair:
		hair.room = 0.6


func _chain(names: PackedStringArray, last: float, stiff: float, drag: float, weight: float) -> Chain:
	var chain: Chain = Chain.new()
	for bone: String in names:
		chain.bones.append(_b.id(bone))
	for j: int in names.size():
		var row: Vector3
		if j + 1 < names.size():
			row = _b.rest[chain.bones[j + 1]] - _b.rest[chain.bones[j]]
		elif j > 0:
			row = chain.rows[j - 1].normalized() * last
		else:
			row = Vector3.DOWN * last
		chain.rows.append(row)
		chain.lengths.append(row.length())
	chain.tips.resize(names.size())
	chain.speeds.resize(names.size())
	chain.stiff = stiff
	chain.drag = drag
	chain.weight = weight
	return chain


func hang(delta: float, out: Transform3D, into: Transform3D) -> void:
	_delta = clampf(delta, 0.004, 0.034)
	_into = into
	_out = out
	_down = (into.basis * Vector3.DOWN).normalized()
	var here: Vector3 = out * _b.at[_hips]
	if here.distance_to(_was_at) > FRESH_AFTER * out.basis.x.length():
		fresh = true
	var goes: Vector3 = into.basis * ((here - _was_at) / _delta)
	_carried = Vector3.ZERO if fresh else _carried.lerp(goes * ALONG, 1.0 - exp(-14.0 * _delta))
	_was_at = here
	_hang_beard()
	_hang_hat()
	for hair: Chain in _hair:
		var turn: Quaternion = _b.turned[_head].slerp(_b.turned[_chest], 0.35)
		for j: int in hair.bones.size():
			_swing(hair, j, turn, turn * Vector3.BACK * (-1.0 if hair == _hair[0] else 0.0), 4 if lying > 0.5 else 0)
	_hang_skirt()
	_hang_cape()


## Both legs from hip to the tip of the boot, with how thick they are, for the robe above them.
func folded_legs() -> PackedVector4Array:
	var legs: PackedVector4Array = []
	for side: int in 2:
		var places: Array[Vector3] = [_b.at[_thighs[side]], _b.at[_shins[side]], _b.at[_ankles[side]]]
		for i: int in places.size():
			legs.append(Vector4(places[i].x, places[i].y, places[i].z, FOLDED[i] + thick * 0.35))
		for part: Vector4 in BOOT:
			var place: Vector3 = Vector3(part.x if side == 0 else -part.x, part.y, part.z) - _b.rest[_toes[side]]
			place = _b.at[_toes[side]] + _b.turned[_toes[side]] * place
			legs.append(Vector4(place.x, place.y, place.z, part.w))
	return legs


## Places one bone; `turn` is how it would hang by itself, `out` the way the cloth gives when something is inside it.
func _swing(chain: Chain, j: int, turn: Quaternion, out: Vector3, against: int) -> void:
	var bone: int = chain.bones[j]
	var up: int = _b.parent(bone)
	var root: Vector3 = _b.at[up] + _b.turned[up] * (_b.rest[bone] - _b.rest[up])
	var length: float = chain.lengths[j]
	var aim: Vector3 = turn * chain.rows[j]
	var goal: Vector3 = root + aim
	var now: Vector3
	var speed: Vector3
	if fresh:
		now = goal
		speed = Vector3.ZERO
	else:
		var was: Vector3 = _into * chain.tips[j]
		speed = _into.basis * chain.speeds[j]
		# What hangs down at rest has its weight in its shape already.
		var heavy: Vector3 = _down - turn * Vector3.DOWN
		speed += ((goal - was) * chain.stiff + heavy * chain.weight) * _delta - _carried
		speed = (speed * exp(-chain.drag * _delta)).limit_length(FASTEST) + _carried
		now = was + speed * _delta
	var free: Vector3 = now
	if against > 0:
		now = _kept_out(now, out, against)
	var way: Vector3 = (now - root).normalized()
	var rest_way: Vector3 = aim / length
	var off: float = rest_way.angle_to(way)
	var most: float = chain.room + chain.more * j
	if off > most:
		way = rest_way.slerp(way, most / off)
	if _least > -9.0:
		var under: Vector3 = _b.turned[_hips] * Vector3.DOWN
		if atan2(way.dot(out), way.dot(under)) < _least:
			var beside: Vector3 = way - out * way.dot(out) - under * way.dot(under)
			way = ((out * sin(_least) + under * cos(_least)) * sqrt(maxf(1.0 - beside.length_squared(), 0.0)) + beside).normalized()
	now = root + way * length
	chain.tips[j] = _out * now
	# What pushes the cloth stops it, but does not throw it.
	chain.speeds[j] = _out.basis * (speed + ((now - free) / _delta).limit_length(1.5) * 0.35)
	_b.turn_to(bone, Quaternion(rest_way, way) * turn if rest_way.dot(way) > -0.999 else turn)


## How far the next piece of a strip has to open, so that no part of a leg beside it shows.
func _opening(strip: Chain, j: int, out: Vector3, room: float) -> float:
	var bone: int = strip.bones[j]
	var up: int = _b.parent(bone)
	var root: Vector3 = _b.at[up] + _b.turned[up] * (_b.rest[bone] - _b.rest[up])
	var under: Vector3 = _b.turned[_hips] * Vector3.DOWN
	var far: float = strip.lengths[j] * 1.12
	var most: float = -9.0
	for place: Vector3 in _inside:
		var off: Vector3 = place - root
		var ahead: float = off.dot(out)
		if ahead < -0.12:
			continue
		var deep: float = off.dot(under)
		if deep < -0.03 or off.length_squared() > far * far:
			continue
		var beside: float = (off - out * ahead - under * deep).length()
		if beside < LEG_WIDTH.y:
			most = maxf(most, atan2(ahead + room - 0.20 * smoothstep(LEG_WIDTH.x, LEG_WIDTH.y, beside), maxf(deep, 0.02)))
	return minf(most, 1.5)


## 1 legs, 2 body, 4 floor and seat.
func _kept_out(point: Vector3, out: Vector3, against: int) -> Vector3:
	if against & 1:
		for side: int in 2:
			point = _beside(point, _b.at[_thighs[side]], _b.at[_shins[side]], THIGH + 0.03 * crossed, out)
			point = _beside(point, _b.at[_shins[side]], _b.at[_ankles[side]], SHIN + 0.03 * crossed, out)
			if crossed > 0.3:
				# The boots curl up at their tips.
				var tip: Vector3 = _b.at[_toes[side]] + _b.turned[_toes[side]] * Vector3(0.0, 0.05, 0.10)
				point = _beside(point, _b.at[_ankles[side]], tip, 0.10 * crossed, out)
	if against & 2:
		point = _beside(point, _b.at[_hips], _b.at[_chest] + _b.turned[_chest] * Vector3(0.0, 0.10, 0.0), TRUNK, out)
	if against & 4:
		point.y = maxf(point.y, 0.012)
		if leans and sitting > 0.5:
			# Between the armrests.
			point.x = clampf(point.x, -0.25, 0.25)
		if seat > -INF and absf(point.x) < 0.42:
			var under: float = surface.call(point.z)
			# Whatever stands out higher is a table or a backrest.
			if under < seat + (0.10 if lying < 0.5 else 0.6) and point.y < under + 0.015 and point.y > under - 0.30:
				point.y = under + 0.015
	return point


## Moves a point out of a capsule, along the side the cloth is on.
static func _beside(point: Vector3, from: Vector3, to: Vector3, radius: float, out: Vector3) -> Vector3:
	var axis: Vector3 = to - from
	var t: float = clampf((point - from).dot(axis) / axis.length_squared(), 0.0, 1.0)
	var off: Vector3 = point - from - axis * t
	var gap: float = off.dot(out)
	var across: float = off.length_squared() - gap * gap
	if across >= radius * radius:
		return point
	var need: float = sqrt(radius * radius - across)
	return point + out * (need - gap) if gap < need else point


## Each strip of the robe goes along with the leg on its side.
func _hang_skirt() -> void:
	var hips: Quaternion = _b.turned[_hips]
	var upright: Quaternion = hips.slerp(Quaternion.IDENTITY, 0.6 * (1.0 - lying))
	var seated: float = maxf(sitting, crossed)
	var lifts: PackedFloat32Array = [0.0, 0.0]
	var folds: PackedFloat32Array = [0.0, 0.0]
	for side: int in 2:
		var thigh: Vector3 = upright.inverse() * (_b.at[_shins[side]] - _b.at[_thighs[side]])
		var shin: Vector3 = upright.inverse() * (_b.at[_ankles[side]] - _b.at[_shins[side]])
		lifts[side] = atan2(thigh.z, -thigh.y)
		# The robe lies along raised legs instead of standing up from them.
		lifts[side] = lerpf(lifts[side], minf(lifts[side], 1.55), along)
		folds[side] = atan2(shin.z, -shin.y)
	_inside.clear()
	if seated < 0.4 and lying < 0.4:
		for side: int in 2:
			var knee: Vector3 = _b.at[_shins[side]]
			var ankle: Vector3 = _b.at[_ankles[side]]
			_inside.append_array([_b.at[_thighs[side]].lerp(knee, 0.35), _b.at[_thighs[side]].lerp(knee, 0.7), knee, knee.lerp(ankle, 0.35), knee.lerp(ankle, 0.7), ankle, ankle + (ankle - knee) * 0.12])
	var lap: PackedVector3Array = []
	if crossed > 0.6:
		# Folded legs lie right under the cloth, boots on top.
		for side: int in 2:
			var ankle: Vector3 = _b.at[_ankles[side]]
			lap.append_array([_b.at[_shins[side]], _b.at[_shins[side]].lerp(ankle, 0.5), ankle, _b.at[_toes[side]], _b.at[_toes[side]] + _b.turned[_toes[side]] * Vector3(0.0, 0.05, 0.10)])
	for j: int in 3:
		for strip: Chain in _skirt:
			var ahead: float = strip.out.z
			var left: float = clampf(0.5 + 0.9 * strip.out.x, 0.0, 1.0)
			var lift: float = lerpf(lifts[1], lifts[0], left)
			var fold: float = lerpf(folds[1], folds[0], left)
			var front: float = smoothstep(-0.55, 0.45, ahead)
			var goes: float
			if lift > 0.0:
				goes = lift * lerpf(0.86 * seated + 0.10 * (1.0 - seated), 0.92, front)
			else:
				goes = lift * lerpf(0.70, 0.05, front)
			if lying > 0.0:
				goes = lerpf(goes, lift, lying)
			if j > 0 and seated < 1.0:
				# A leg that kicks up behind takes the cloth along.
				goes = lerpf(goes, minf(goes, fold * (0.45 if j == 1 else 0.80)), (1.0 - front) * (1.0 - seated))
			if j == 2:
				# Over the knees the cloth hangs down again; what one sits on stays where it is.
				goes = lerpf(goes, lerpf(goes, maxf(fold, 0.10 * lift) + 0.10, front), seated)
				if lift > 0.0 and seated < 1.0:
					goes = lerpf(goes, lerpf(goes, maxf(fold * 0.6, goes * 0.35), front), 1.0 - seated)
				if lying > 0.0:
					goes = lerpf(goes, fold, lying)
			var turn: Quaternion = upright * Quaternion(Vector3.RIGHT, -goes)
			if crossed > 0.0:
				# Spread over the knees like a blanket.
				turn = turn.slerp(upright * Quaternion(strip.out.cross(Vector3.UP).normalized(), [1.30, 1.22, 0.55][j] as float), crossed * smoothstep(-1.1, 0.5, ahead + absf(strip.out.x) * 0.5))
			if _inside.is_empty():
				if not lap.is_empty():
					_inside = lap
					_least = _opening(strip, j, hips * strip.out, LAP_ROOM + thick)
					_inside = []
				_swing(strip, j, turn, hips * strip.out if not lap.is_empty() else turn * strip.out, 7 if j > 0 else 5)
				_least = -9.0
			else:
				var away: Vector3 = hips * strip.out
				_least = _opening(strip, j, away, LEG_ROOM + thick)
				_swing(strip, j, turn, away, 4)
				_least = -9.0
		# Neighbors hold on to each other.
		if not fresh:
			_smooth(_skirt, j, true)


## A strip never leaves the two beside it, or the cloth would tear into ribbons.
func _smooth(strips: Array[Chain], j: int, closed: bool) -> void:
	var n: int = strips.size()
	var lean: Array[Vector3] = []
	for strip: Chain in strips:
		lean.append(strip.speeds[j])
	for i: int in n:
		if not closed and (i == 0 or i == n - 1):
			continue
		strips[i].speeds[j] = lean[i].lerp((lean[(i + n - 1) % n] + lean[(i + 1) % n]) * 0.5, 0.45)


func _hang_cape() -> void:
	var chest: Quaternion = _b.turned[_chest]
	var hips: Quaternion = _b.turned[_hips]
	var upright: Quaternion = chest.slerp(hips, 0.3).slerp(Quaternion.IDENTITY, 0.55 * (1.0 - lying))
	var seated: float = maxf(sitting, crossed)
	var over_robe: bool = not _inside.is_empty()
	if over_robe:
		# It hangs over the robe, and over the boots behind.
		for side: int in 2:
			_inside.append(_b.at[_ankles[side]] + _b.turned[_ankles[side]] * Vector3(0.0, -0.03, -0.06))
		for strip: Chain in _skirt:
			if strip.out.z < 0.3:
				var above: Vector3 = _b.at[strip.bones[0]]
				for j: int in 3:
					var tip: Vector3 = _into * strip.tips[j]
					_inside.append_array([above.lerp(tip, 0.5), tip])
					above = tip
	var arms: PackedVector3Array = []
	if lying < 0.5:
		for side: int in 2:
			var elbow: Vector3 = _b.at[_elbows[side]]
			arms.append_array([_b.at[_shoulders[side]].lerp(elbow, 0.6), elbow, elbow.lerp(_b.at[_wrists[side]], 0.5), _b.at[_wrists[side]]])
	for j: int in 3:
		for i: int in CAPES:
			var strip: Chain = _cape[i]
			var turn: Quaternion = upright
			if j == 0:
				turn = chest.slerp(upright, 0.6)
			if seated > 0.0 and j > 0:
				turn = turn.slerp(_seated_fold(i, j), seated)
			if lying > 0.0:
				turn = turn.slerp(hips, lying)
			var away: Vector3 = hips * strip.out
			var least: float = -9.0
			if over_robe:
				least = _opening(strip, j, away, ROBE_ROOM)
			if j < 2 and not arms.is_empty():
				least = maxf(least, _behind_arms(strip, j, away, arms))
			_least = least
			_swing(strip, j, turn, away if over_robe else turn * strip.out if j == 0 else upright * strip.out, 6 if j == 0 else 4 if over_robe or seated > 0.2 else 7)
			_least = -9.0
		if not fresh:
			_smooth(_cape, j, false)


## How a strip of the mantle falls when sitting. No two alike, or it would look like a board.
func _seated_fold(i: int, j: int) -> Quaternion:
	var side: float = float(i - 2) * -0.5
	var way: Vector3
	if crossed > 0.5:
		# It trails over the floor behind him.
		way = Vector3(side * 0.25, -0.62, -0.78 + 0.10 * absf(side)) if j == 1 else Vector3(side * 0.35, -0.06, -1.0)
	elif leans:
		# There is something behind the back: down to the seat, then spread out beside the legs.
		if j == 1:
			way = Vector3(side * 0.16, -0.75 + 0.15 * absf(side), 0.35 + 0.35 * absf(side))
		else:
			way = Vector3(side * -0.06, -0.10 - 0.45 * absf(side), 0.75 - 0.15 * absf(side))
	else:
		# It falls behind the seat, bulging a little where it comes over the edge.
		way = Vector3(side * 0.16, -1.0, [-0.30, -0.12, -0.22, -0.10, -0.26][i] as float) if j == 1 else Vector3(side * 0.05, -1.0, [0.16, 0.02, 0.14, 0.05, 0.10][i] as float)
	return Quaternion(Vector3.DOWN, way.normalized())


## How far a strip has to open so that an arm swinging back pushes it instead of going through.
func _behind_arms(strip: Chain, j: int, out: Vector3, arms: PackedVector3Array) -> float:
	var bone: int = strip.bones[j]
	var up: int = _b.parent(bone)
	var root: Vector3 = _b.at[up] + _b.turned[up] * (_b.rest[bone] - _b.rest[up])
	var under: Vector3 = _b.turned[_hips] * Vector3.DOWN
	var most: float = -9.0
	for place: Vector3 in arms:
		var off: Vector3 = place - root
		var ahead: float = off.dot(out)
		var deep: float = off.dot(under)
		if ahead < -0.16 or deep < 0.04 or deep > strip.lengths[j] * 1.15:
			continue
		var beside: float = (off - out * ahead - under * deep).length()
		if beside < SLEEVE_WIDTH.y:
			most = maxf(most, atan2(ahead + SLEEVE_ROOM * (1.0 - smoothstep(SLEEVE_WIDTH.x, SLEEVE_WIDTH.y, beside)) - 0.12 * smoothstep(SLEEVE_WIDTH.x, SLEEVE_WIDTH.y, beside), deep))
	return minf(most, 1.2)


## How far a place is outside the robe, seen from the middle; far below 0 if there is no cloth at that height.
func outside(place: Vector3) -> float:
	var turn: Quaternion = _b.turned[_hips]
	var off: Vector3 = turn.inverse() * (place - _b.at[_hips])
	var way: float = fposmod(atan2(off.x, off.z), TAU) / TAU * SKIRTS
	var i: int = int(way) % SKIRTS
	var share: float = way - floorf(way)
	var rows: PackedVector3Array = []
	for j: int in 3:
		rows.append(turn.inverse() * (_into * _skirt[i].tips[j].lerp(_skirt[(i + 1) % SKIRTS].tips[j], share) - _b.at[_hips]))
	for j: int in 2:
		if off.y <= rows[j].y and off.y >= rows[j + 1].y:
			var t: float = inverse_lerp(rows[j].y, rows[j + 1].y, off.y)
			var cloth: Vector3 = rows[j].lerp(rows[j + 1], t)
			return Vector2(off.x, off.z).length() - Vector2(cloth.x, cloth.z).length()
	return -1.0


func _hang_beard() -> void:
	var head: Quaternion = _b.turned[_head]
	var chest: Quaternion = _b.turned[_chest]
	var ahead: Vector3 = chest * Vector3.BACK
	for j: int in 4:
		var turn: Quaternion = head.slerp(chest, 0.35 + 0.18 * j)
		if pull.x > 0.0:
			turn = turn * Quaternion(Vector3.RIGHT, -0.10 * pull.x * float(j) * pull.y)
		_swing(_beard, j, turn, ahead, 2)


func _hang_hat() -> void:
	var hat: Quaternion = _b.turned[_b.parent(_hat.bones[0])]
	for j: int in 4:
		_swing(_hat, j, hat, Vector3.ZERO, 0)
	# It hangs straight down from wherever the tip is.
	var facing: Vector3 = hat * Vector3.BACK
	var level: Quaternion = Quaternion(Vector3.DOWN, _down) * Quaternion(Vector3.UP, atan2(facing.x, facing.z))
	_swing(_trinket, 0, level, Vector3.ZERO, 0)
