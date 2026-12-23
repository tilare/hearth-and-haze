class_name SectionEmblem
extends Control
## A small ink drawing for each section of the Grimoire.

const INK: Color = Color("5b2f56")
const WIDTH: float = 7.0

var section: CodexEntry.Section:
	set(value):
		section = value
		queue_redraw()


func _draw() -> void:
	draw_set_transform(size * 0.5)
	match section:
		CodexEntry.Section.SMOKE:
			_draw_rings()
		CodexEntry.Section.VISIONS:
			_draw_eye()
		CodexEntry.Section.ELIXIRS:
			_draw_flask()
		CodexEntry.Section.CONSTELLATIONS:
			_draw_stars()
		CodexEntry.Section.MELODIES:
			_draw_notes()
		CodexEntry.Section.SECRETS:
			_draw_keyhole()


func _draw_rings() -> void:
	# Center and radius of each.
	for ring: Vector3 in [Vector3(-84.0, 34.0, 34.0), Vector3(4.0, 0.0, 54.0), Vector3(96.0, -44.0, 26.0)]:
		_circle(Vector2(ring.x, ring.y), ring.z)
		_circle(Vector2(ring.x, ring.y), ring.z * 0.62)


func _draw_eye() -> void:
	var lid: PackedVector2Array = []
	for index: int in 49:
		var angle: float = TAU * index / 48.0
		lid.append(Vector2(cos(angle) * 120.0, sin(angle) * absf(sin(angle)) * 62.0))
	draw_polyline(lid, INK, WIDTH, true)
	_circle(Vector2.ZERO, 34.0)
	_dot(Vector2.ZERO, 13.0)
	for index: int in 5:
		var out: Vector2 = Vector2.from_angle(-PI * (0.2 + 0.15 * index))
		_line(out * 82.0, out * 108.0)


func _draw_flask() -> void:
	draw_polyline(PackedVector2Array([
		Vector2(-20.0, -92.0), Vector2(-20.0, -30.0), Vector2(-72.0, 70.0), Vector2(-58.0, 88.0),
		Vector2(58.0, 88.0), Vector2(72.0, 70.0), Vector2(20.0, -30.0), Vector2(20.0, -92.0),
	]), INK, WIDTH, true)
	_line(Vector2(-34.0, -92.0), Vector2(34.0, -92.0))
	_line(Vector2(-50.0, 28.0), Vector2(50.0, 28.0))
	_circle(Vector2(-12.0, 56.0), 9.0)
	_circle(Vector2(20.0, 50.0), 6.0)
	_circle(Vector2(4.0, -4.0), 7.0)


func _draw_stars() -> void:
	var stars: PackedVector2Array = [
		Vector2(-116.0, 30.0), Vector2(-56.0, -44.0), Vector2(6.0, -14.0),
		Vector2(52.0, -76.0), Vector2(112.0, -20.0), Vector2(60.0, 58.0),
	]
	for index: int in stars.size() - 1:
		var gap: Vector2 = (stars[index + 1] - stars[index]).normalized() * 24.0
		draw_dashed_line(stars[index] + gap, stars[index + 1] - gap, INK, 4.0, 12.0)
	for star: Vector2 in stars:
		for index: int in 4:
			var ray: Vector2 = Vector2.from_angle(PI * index / 4.0) * (17.0 if index % 2 == 0 else 9.0)
			_line(star - ray, star + ray)


func _draw_notes() -> void:
	for index: int in 5:
		var y: float = -48.0 + index * 24.0
		_line(Vector2(-130.0, y), Vector2(130.0, y), 3.0)
	for note: Vector2 in [Vector2(-80.0, 24.0), Vector2(-18.0, 0.0), Vector2(48.0, -24.0), Vector2(100.0, 12.0)]:
		_dot(note, 14.0)
		_line(note + Vector2(12.0, 0.0), note + Vector2(12.0, -72.0))


func _draw_keyhole() -> void:
	_circle(Vector2(0.0, -30.0), 42.0)
	_dot(Vector2(0.0, -34.0), 13.0)
	_line(Vector2(0.0, -30.0), Vector2(0.0, 2.0), 13.0)
	draw_polyline(PackedVector2Array([
		Vector2(-24.0, 8.0), Vector2(-40.0, 86.0), Vector2(40.0, 86.0), Vector2(24.0, 8.0),
	]), INK, WIDTH, true)


func _circle(center: Vector2, radius: float) -> void:
	draw_arc(center, radius, 0.0, TAU, 48, INK, WIDTH, true)


func _dot(center: Vector2, radius: float) -> void:
	draw_circle(center, radius, INK, true, -1.0, true)


func _line(from: Vector2, to: Vector2, width: float = WIDTH) -> void:
	draw_line(from, to, INK, width, true)
