class_name WizardSeats
## Puts the slim wizard onto the seats of the tower as they really are: where the cushion ends, what is
## behind the back, how a hammock sags. The table is measured by dev/seats58.gd; run it after changing a seat.

const NO: float = -9.0
## How far the eyes are above a seat nobody has measured.
const PLAIN_SEAT: float = 0.68
const GAP: float = 0.05
const BEGINS: float = -0.70
## From hip to knee.
const THIGH: float = 0.345
## With a higher seat than this the feet dangle.
const HIGHEST: float = 0.60
## How far ahead of the eyes the hips are when lying.
const LIES_AHEAD: float = 0.60

## Heights compared to the eyes, from BEGINS on, a value every GAP. NO where there is nothing. Seats of the
## tiny (the club) in the measures of whoever is that small.
const OUTLINES: Dictionary[String, Array] = {
	"armchair/Seat": [NO, NO, NO, 0.17, 0.18, 0.18, 0.06, -0.13, -0.48, -0.39, -0.39, -0.41, -0.49, -0.74, -0.74, -0.74, -0.74, -0.74, -0.74, -0.74, -0.74, -0.74, -0.75, -0.76, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO],
	"chessboard/BlackSeat": [NO, NO, NO, NO, NO, NO, NO, -0.88, -0.84, -0.82, -0.82, -0.81, -0.81, -0.81, -0.81, -0.81, -0.81, -0.81, -0.81, -0.82, -0.84, -0.63, -0.61, -0.53, -0.54, -0.55, -0.55, -0.6, -0.57, -0.53, -0.6, -0.61, NO, -0.83, -0.81, -0.81, -0.81, -0.81, -0.81, -0.82, -0.81, -0.81, -0.81, -0.81, -0.81, -0.83],
	"chessboard/WhiteSeat": [NO, NO, NO, NO, NO, NO, NO, NO, -0.83, -0.81, -0.81, -0.81, -0.81, -0.81, -0.82, -0.81, -0.81, -0.81, -0.81, -0.81, -0.83, -0.63, -0.61, -0.6, -0.53, -0.57, -0.6, -0.55, -0.55, -0.54, -0.53, -0.61, -0.88, -0.84, -0.82, -0.81, -0.81, -0.81, -0.81, -0.81, -0.81, -0.81, -0.81, -0.82, -0.82, -0.85],
	"garden_chair/Seat": [NO, NO, NO, NO, NO, NO, -0.17, -0.17, -0.25, -0.36, -0.44, -0.66, -0.66, -0.66, -0.66, -0.66, -0.66, -0.66, -0.68, -0.73, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO],
	"hammock/Seat": [0.25, 0.25, 0.2, 0.13, 0.06, 0.01, -0.05, -0.11, -0.05, -0.04, -0.05, -0.07, -0.1, -0.14, -0.18, -0.38, -0.4, -0.42, -0.45, -0.46, -0.48, -0.49, -0.5, -0.51, -0.51, -0.52, -0.52, -0.52, -0.52, -0.51, -0.5, -0.49, -0.48, -0.46, -0.45, -0.43, -0.37, -0.36, -0.33, -0.3, -0.27, -0.25, -0.2, -0.18, -0.15, -0.11],
	"hearth_cushion/Seat": [NO, NO, NO, NO, NO, NO, NO, NO, -0.85, -0.84, -0.83, -0.83, -0.83, -0.84, -0.84, -0.84, -0.83, -0.83, -0.83, -0.84, -0.85, -0.88, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO],
	"hot_tub/BenchSeat": [NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.72, -0.63, -0.63, -0.63, -0.63, -0.63, -0.63, -0.63, -0.72, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.11, -0.09, -0.09, -0.09, -0.1, -0.89, -0.87, -0.87, -0.89, -0.87, -0.87, -0.89, -0.87, -0.87, -0.89],
	"hot_tub/EdgeSeat": [NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.64, -0.64, -0.64, -0.64, -0.64, -0.65, -1.38, NO, NO, -1.38, NO, NO, -1.38, NO, NO, -1.38, NO, NO, -1.38, NO, NO, -1.38, NO, -1.4, -1.38, NO, -1.38, NO, NO, -1.38, NO, NO, -1.38, NO, NO, -1.38],
	"mouse_club/Seat1/Seat": [-0.01, -0.11, -0.34, -0.63, -0.67, -0.67, -0.67, -0.67, -0.66, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.66, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.68, -0.83, -0.83, -1.14, -1.14, -1.14, -1.13, -1.13, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.13, -1.13, -1.13],
	"mouse_club/Seat10/Seat": [-0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.71, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.95, -1.01, -1.03, -1.4, -1.39, -1.26, -1.4, -1.56, -1.41, -1.45, -1.4],
	"mouse_club/Seat11/Seat": [-1.09, -1.09, -0.84, -0.8, -0.79, -0.79, -0.79, -0.8, -0.8, -0.8, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.8, -0.8, -0.79, -0.79, -0.79, -0.79, -0.8, -0.84, -1.09, -1.09, -1.09, -1.09, -1.06, -1.09, -1.09, -1.09, -1.09, -1.06, -1.09, -1.09, -1.09, -1.09, -1.09, -1.06, -1.09, -0.77, -0.75],
	"mouse_club/Seat12/Seat": [-1.09, -4.22, -0.84, -0.8, -0.79, -0.79, -0.79, -0.79, -0.8, -0.8, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.8, -0.79, -0.79, -0.79, -0.79, -0.8, -0.83, -1.06, -1.22, -1.09, -1.09, -1.06, -1.06, -1.06, -1.06, -1.09, -1.09, -1.06, -1.06, -1.06, -1.06, -1.06, -1.06, -1.09, -1.22, -0.81],
	"mouse_club/Seat13/Seat": [-1.09, -1.09, -0.84, -0.8, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.79, -0.8, -0.8, -0.8, -0.8, -0.79, -0.79, -0.8, -0.83, -1.06, -1.09, -1.09, -1.09, -1.06, -1.06, -1.06, -1.06, -1.09, -1.22, -1.06, -1.06, -1.06, -1.06, -1.06, -1.06, -1.09, -4.86, -0.81],
	"mouse_club/Seat2/Seat": [-0.01, -0.12, -0.36, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.69, -0.83, -0.83, -1.14, -1.14, -1.14, -1.14, -1.14, -1.13, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.13, -1.13, -1.13],
	"mouse_club/Seat3/Seat": [-0.01, -0.12, -0.34, -0.62, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.69, -0.83, -0.83, -1.14, -1.14, -1.14, -1.14, -1.14, -1.13, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.13, -1.13, -1.13],
	"mouse_club/Seat4/Seat": [-0.02, -0.11, -0.35, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.69, -0.83, -0.83, -1.14, -1.14, -1.14, -1.13, -1.13, -1.13, -1.13, -1.13, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.14, -1.13, -1.13, -1.13],
	"mouse_club/Seat5/Seat": [0.16, 0.15, 0.13, -0.28, -0.41, -0.49, -0.56, -0.6, -0.64, -0.67, -0.67, -0.67, -0.66, -0.66, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.74, -0.76, -0.77, -0.79, -1.29, -1.29, -1.29, -1.29, -1.29, -0.42, -0.42, -0.42, -1.29, -1.29, -1.29, -1.29, -1.29, NO, NO, NO, NO, NO, NO, NO],
	"mouse_club/Seat6/Seat": [0.16, 0.15, 0.13, -0.29, -0.41, -0.49, -0.55, -0.6, -0.65, -0.67, -0.67, -0.66, -0.66, -0.66, -0.66, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.67, -0.74, -0.76, -0.77, -0.79, NO, NO, NO, NO, NO, -0.42, -0.42, -0.43, -1.29, -1.29, -1.29, -1.29, -1.29, NO, NO, NO, NO, NO, NO, NO],
	"mouse_club/Seat7/Seat": [-0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.71, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.95, -1.01, -1.03, NO, -1.26, -1.39, -6.16, NO, NO, NO, -6.16],
	"mouse_club/Seat8/Seat": [-0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.71, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.95, -1.01, -1.02, -6.01, -1.26, NO, NO, -1.34, NO, NO, -6.16],
	"mouse_club/Seat9/Seat": [-0.68, -0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.68, -0.67, -0.67, -0.67, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.68, -0.71, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.93, -0.95, -1.01, -1.03, NO, -1.34, -1.26, NO, -1.34, NO, NO, NO],
	"mouse_club/Stool1/Seat": [NO, -1.43, -1.44, -1.45, -1.45, -1.45, -1.44, -1.44, -0.75, -0.7, -0.68, -0.68, -0.67, -0.67, -0.66, -0.67, -0.67, -0.68, -0.68, -0.7, -0.75, -1.44, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.33, -0.32, -0.32, -0.32, -0.21, -0.13, -0.1, -0.1, -0.1, -0.1, -0.13, -0.21, -0.3, -0.32],
	"mouse_club/Stool2/Seat": [NO, NO, NO, NO, NO, NO, NO, NO, -0.78, -0.7, -0.68, -0.68, -0.67, -0.67, -0.66, -0.67, -0.67, -0.68, -0.68, -0.7, -0.78, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.33, -0.32, -0.48, -0.32, -0.47, -0.31, -0.31, -0.31, -0.31, -0.32, -0.32, -0.13, -0.09, -0.08],
	"mouse_club/Stool3/Seat": [NO, -1.7, -1.44, NO, NO, NO, NO, NO, -0.78, -0.7, -0.68, -0.68, -0.67, -0.67, -0.66, -0.67, -0.67, -0.68, -0.68, -0.7, -0.78, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.33, -0.32, -0.48, -0.89, -0.32, NO, -1.29, -0.32, NO, -0.32, NO, NO, -0.32, NO],
	"mouse_club/Stool4/Seat": [NO, NO, NO, NO, NO, -1.44, NO, NO, -0.75, -0.7, -0.68, -0.68, -0.67, -0.67, -0.66, -0.67, -0.67, -0.68, -0.68, -0.7, -0.75, -1.61, NO, NO, NO, NO, -1.44, NO, NO, NO, NO, NO, -0.33, -0.32, -0.31, -0.47, -0.31, -1.29, -1.29, -0.31, NO, -0.31, NO, NO, -0.31, NO],
	"mouse_club/Stool5/Seat": [NO, NO, NO, NO, NO, NO, NO, -1.44, -0.78, -0.7, -0.68, -0.68, -0.67, -0.67, -0.66, -0.67, -0.67, -0.68, -0.68, -0.7, -0.78, -1.45, -1.44, -1.44, NO, NO, NO, NO, NO, NO, NO, NO, -0.33, -0.32, -0.47, -0.47, -0.32, -0.47, NO, -0.32, -0.32, -0.32, -0.26, -0.17, -0.14, -0.14],
	"rocking_chair/Seat": [NO, NO, NO, NO, NO, 0.01, 0.01, -0.06, -0.19, -0.31, -0.38, -0.38, -0.42, -0.57, -0.7, -0.69, -0.69, -0.68, -0.67, -0.67, -0.67, -0.71, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO],
	"stool/Seat": [NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, -0.7, -0.7, -0.7, -0.7, -0.7, -0.7, -0.7, -0.7, -0.7, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO, NO],
	"window_seat/Seat": [NO, NO, NO, NO, NO, 0.11, 0.2, 0.25, -0.5, -0.48, -0.5, -0.55, -0.64, -0.66, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.87, -0.69, -0.55, -0.52, -0.53, -0.9, 0.25, 0.15, 0.21, NO, NO, NO, NO, NO, NO],
}


## The outline of a seat, or nothing if it was never measured.
static func outline_of(seat: Seat) -> Array:
	var whole: Node = seat.owner if seat.owner else seat.get_parent()
	return OUTLINES.get("%s/%s" % [whole.scene_file_path.get_file().get_basename(), whole.get_path_to(seat)], [])


## Height at a place ahead of the eyes.
static func height(outline: Array, ahead: float) -> float:
	var at: float = (ahead - BEGINS) / GAP
	var i: int = floori(at)
	if i < 0 or i >= outline.size() - 1:
		return NO
	var a: float = outline[i]
	var b: float = outline[i + 1]
	if a <= NO or b <= NO:
		return maxf(a, b) if roundi(at) == (i if a > NO else i + 1) else NO
	return lerpf(a, b, at - i)


## The floor before a seat, where the feet go.
static func floor_before(seat: Seat, size: float) -> float:
	var ahead: Basis = Basis(Vector3.UP, seat.facing_yaw())
	var from: Vector3 = seat.eye.global_position + ahead * Vector3(0.0, -0.2, -0.75) * size
	var ray: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 2.0 * size, 1)
	var hit: Dictionary = seat.get_world_3d().direct_space_state.intersect_ray(ray)
	return (hit.position as Vector3).y if hit else seat.eye.global_position.y - (PLAIN_SEAT + 0.45) * size


## Sets posture and place of a wizard for a seat. `floor_y` is the floor before it, in the world.
static func place(seat: Seat, figure: Node3D, motion: WizardMotion, floor_y: float) -> void:
	figure.global_transform = where(seat, motion, floor_y)


## The same, but only tells the place. `size` is that of the wizard. Whoever is `lost` in a seat made for
## somebody much larger sits down on it with folded legs.
static func where(seat: Seat, motion: WizardMotion, floor_y: float, size: float = 1.0, lost: bool = false) -> Transform3D:
	var eye: Transform3D = seat.eye.global_transform.orthonormalized()
	var outline: Array = outline_of(seat)
	var hips: float = -0.04
	var level: float = -PLAIN_SEAT
	motion.posture = WizardMotion.Posture.CHAIR
	motion.outline.clear()
	if lost:
		motion.posture = WizardMotion.Posture.CROSSED
		motion.seat_height = 0.02
		if height(outline, 0.0) > NO:
			level = height(outline, 0.0)
		return Transform3D(eye.basis, eye * Vector3(0.0, level, 0.0) - eye.basis.y * 0.02 * size)
	# Seats of the tiny are measured in the wizard's own size, so the rest is the same for both.
	var scaled: float = size if seat.for_the_tiny else 1.0
	if seat.for_the_tiny and outline.is_empty():
		motion.seat_height = clampf((eye.origin.y - floor_y) / size - PLAIN_SEAT, 0.05, HIGHEST)
		return Transform3D(eye.basis, eye * (Vector3(0.0, -PLAIN_SEAT - motion.seat_height, -hips) * size))
	if seat.lying:
		motion.posture = WizardMotion.Posture.LYING
		hips = LIES_AHEAD
		level = -0.47
	elif seat.cross_legged:
		motion.posture = WizardMotion.Posture.CROSSED
		hips = -0.02
		level = -0.84
	elif seat.legs_up:
		motion.posture = WizardMotion.Posture.ALONG
		# Clear of the pillow behind the back.
		hips = 0.06
		level = -0.86
	if height(outline, 0.0) > NO:
		if motion.posture == WizardMotion.Posture.CHAIR:
			# The knees have to come over the edge, so one sits further ahead on a deep seat.
			var front: float = 0.0
			while height(outline, front + GAP) > height(outline, 0.0) - 0.07 and front < 0.6:
				front += GAP
			hips = maxf(hips, front - THIGH + 0.03)
		level = (height(outline, hips - 0.05) + height(outline, hips) + height(outline, hips + 0.05)) / 3.0
	var surface: Vector3 = eye * (Vector3(0.0, level, -hips) * scaled)
	var above: float = 0.45
	if motion.posture == WizardMotion.Posture.CHAIR:
		above = clampf((surface.y - floor_y) / size, 0.05, HIGHEST)
	elif motion.posture == WizardMotion.Posture.CROSSED:
		above = 0.02
	motion.seat_height = above
	if is_equal_approx(size, scaled):
		for y: float in outline:
			motion.outline.append(y - level + above if y > NO else -INF)
	motion.outline_begins = BEGINS - hips
	return Transform3D(eye.basis, surface - eye.basis.y * above * size)
