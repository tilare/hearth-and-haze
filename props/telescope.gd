class_name Telescope
extends Node3D
## Lean in and move the mouse to look around, day or night. On a clear night, click one
## star and then another to join them. What the stars make is up to StarChart.

const AIM_KEY: String = "telescope_aim"
const SIGHTS_DIR: String = "res://stars/sights"
## Furthest it turns, in degrees: sideways from north, down and up.
const TURN_LIMIT: float = 88.0
const PITCH_LIMITS: Vector2 = Vector2(-30.0, 87.0)
## Radians per pixel at the usual field of view of 75 degrees.
const TURN_SPEED: float = 0.0018
const FOV_LIMITS: Vector2 = Vector2(4.5, 42.0)
const ZOOM_STEP: float = 1.18
## The view starts past the railing: this far ahead of the mount, and this far above it.
const EYE_OFFSET: Vector2 = Vector2(1.35, 0.12)
## A star counts as aimed at within this part of the field of view.
const STAR_REACH: float = 0.085
const SIGHT_SECONDS: float = 0.9
## Visual layer of the balcony roof, which would be in the way of the stars.
const ROOF_LAYER: int = 3
## Rising notes while a line of stars grows.
const CHIME_STEPS: Array[int] = [0, 3, 5, 7, 10, 12, 15, 17, 19]

## The dark glass swings in once the sun is this near to the middle of the view, in degrees beyond half of it, and how fast.
const GLASS_REACH: float = 4.0
const GLASS_SECONDS: float = 0.55

const NIGHT_LINES: Array[String] = [
	"A great many stars, none of them in a hurry.",
	"The stars, up close. They look exactly as far away.",
	"Somebody has spilled light all over the place up here.",
]
const DAY_LINE: String = "The stars are off duty. The valley is not."
const CLOUDED_LINE: String = "The sky is closed for the night. The hourglass knows somebody."
const HINT_LINE: String = "The rest of it is already looking at you."
const OWN_LINE: String = "You have discovered %s. It was there all along, presumably."

var _dome: StarDome
var _sights: Array[SightData] = []
## Yaw west of north and pitch, in radians.
var _aim: Vector2 = Vector2(deg_to_rad(10.0), deg_to_rad(38.0))
var _using: bool = false
## The stars were touched since leaning in.
var _drew: bool = false
var _sight: SightData
var _sight_time: float = 0.0
var _iris: Tween
var _dark_glass: float = 0.0

@onready var _lean: LeanIn = $LeanIn
@onready var _barrel: Node3D = %Barrel
@onready var _eyepiece: CanvasLayer = %Eyepiece
@onready var _glass: ShaderMaterial = (%Glass as ColorRect).material
@onready var _chime: AudioStreamPlayer = %Chime
@onready var _found_sound: AudioStreamPlayer = %FoundSound
@onready var _slide_sound: AudioStreamPlayer = %SlideSound


func _ready() -> void:
	for file: String in ResourceLoader.list_directory(SIGHTS_DIR):
		_sights.append(load(SIGHTS_DIR.path_join(file)) as SightData)
	# Small sights first, or whatever lies around them would always win.
	_sights.sort_custom(func(a: SightData, b: SightData) -> bool:
		return a.needs.size() > b.needs.size() if is_equal_approx(a.reach, b.reach) else a.reach < b.reach)
	var saved: Vector2 = Progress.recall(AIM_KEY, _aim)
	_turn_to(saved)
	Progress.saving.connect(func() -> void: Progress.remember(AIM_KEY, _aim))
	_eyepiece.hide()
	Party.room.share(self, {&"aim": [TYPE_VECTOR2], &"links": [TYPE_PACKED_STRING_ARRAY], &"found": [TYPE_STRING]})
	_lean.entered.connect(_on_entered)
	_lean.left.connect(_on_left)
	_lean.looked.connect(_on_looked)
	_lean.wheel_turned.connect(_on_wheel_turned)
	_lean.confirmed.connect(_on_clicked)
	_lean.cleared.connect(_wipe)


func _process(delta: float) -> void:
	_swing_glass(delta)
	if not _using:
		return
	var ahead: Vector3 = _looking()
	_dome.aim = ahead
	_dome.hovered = _dome.star_near(ahead, deg_to_rad(_lean.fov * STAR_REACH)) if _can_stargaze() else -1
	_glass.set_shader_parameter("on_star", 1.0 if _dome.hovered >= 0 else 0.0)
	_glass.set_shader_parameter("stargazing", 1.0 if _can_stargaze() else 0.0)
	_notice_sights(delta)


## Nobody looks into the sun with a telescope, not here either. While all of it is hidden the glass is not needed.
func _swing_glass(delta: float) -> void:
	var wanted: bool = false
	if _using and _dome.sun_is_out():
		wanted = _looking().angle_to(_dome.sun_direction()) < deg_to_rad(_lean.fov * 0.5 + GLASS_REACH) and _dome.sun().total < 0.5
	if not wanted and _dark_glass <= 0.0:
		return
	var before: float = _dark_glass
	_dark_glass = move_toward(_dark_glass, 1.0 if wanted else 0.0, delta / GLASS_SECONDS)
	if before <= 0.0 and _using:
		_slide_sound.play()
	var swung: float = smoothstep(0.0, 1.0, _dark_glass)
	_glass.set_shader_parameter("dark_glass", swung)
	_dome.room_environment.dark_glass = smoothstep(0.55, 1.0, swung)


func _can_stargaze() -> bool:
	return Climate.is_clear_night()


func _looking() -> Vector3:
	return -get_viewport().get_camera_3d().global_basis.z


func _on_entered() -> void:
	_dome = get_tree().get_first_node_in_group(StarDome.GROUP) as StarDome
	_using = true
	_dome.in_use = true
	_drew = false
	_sight = null
	_turn_to(_aim)
	_slide_sound.play()
	_open_iris(true)
	if _can_stargaze():
		_describe(NIGHT_LINES.pick_random())
	elif Climate.phase.id == Climate.NIGHT:
		_describe(CLOUDED_LINE)
	else:
		_describe(DAY_LINE)


func _on_left() -> void:
	_using = false
	_dome.in_use = false
	Party.room.tell(self, &"aim", [_aim])
	_dome.hovered = -1
	_dome.chosen = -1
	_dome.hinted = -1
	_open_iris(false)
	if _drew:
		_name_own_figures()


func _on_looked(motion: Vector2) -> void:
	var slowness: float = _lean.fov / 75.0
	var turn: Vector2 = motion * TURN_SPEED * Settings.mouse_sensitivity * slowness
	# High up, the same step sideways takes more turning.
	turn.x /= maxf(cos(_aim.y), 0.25)
	_turn_to(_aim - turn)


func _on_wheel_turned(step: int) -> void:
	_lean.fov = clampf(_lean.fov / pow(ZOOM_STEP, step), FOV_LIMITS.x, FOV_LIMITS.y)


func _turn_to(aim: Vector2) -> void:
	_aim = Vector2(
			clampf(aim.x, -deg_to_rad(TURN_LIMIT), deg_to_rad(TURN_LIMIT)),
			clampf(aim.y, deg_to_rad(PITCH_LIMITS.x), deg_to_rad(PITCH_LIMITS.y)))
	var view: Basis = Basis.from_euler(Vector3(_aim.y, _aim.x, 0.0))
	var ahead: Vector3 = Basis(Vector3.UP, _aim.x) * Vector3.FORWARD
	_lean.global_transform = Transform3D(view,
			_barrel.global_position + ahead * EYE_OFFSET.x + Vector3.UP * EYE_OFFSET.y)
	# The tube looks along +Z.
	_barrel.basis = global_basis.orthonormalized().inverse() * view * Basis(Vector3.UP, PI)


# ---- Together

func _pass_on_links() -> void:
	Party.room.tell(self, &"links", [_dome.chart.save_links()])


## Somebody else is at the lens. The sky is the same for all.
func perform(action: StringName, args: Array, _mine: bool) -> void:
	var dome: StarDome = get_tree().get_first_node_in_group(StarDome.GROUP) as StarDome
	match action:
		&"aim":
			if not _using:
				_turn_to(args[0])
		&"links":
			dome.chart.load_links(args[0])
			dome.refresh()
		&"found":
			for index: int in dome.chart.figures.size():
				if dome.chart.figures[index].id == args[0]:
					Progress.discover(dome.chart.figures[index].progress_id())
					dome.celebrate(index)
					dome.refresh()


# ---- Joining stars

func _on_clicked() -> void:
	if not _can_stargaze():
		return
	var star: int = _dome.hovered
	var from: int = _dome.chosen
	if star < 0 or star == from:
		# Let go of the line.
		_dome.chosen = -1
		_dome.refresh()
		return
	_dome.chosen = star
	if from >= 0:
		_dome.chart.toggle(from, star)
		_drew = true
		_dome.refresh()
		_pass_on_links()
	_judge(star)


func _judge(star: int) -> void:
	var chart: StarChart = _dome.chart
	var group: Array[int] = chart.group_of(star)
	_play_chime(group.size())
	var figure: int = chart.figure_of(group)
	if figure >= 0:
		_find(figure, group)
		return
	var begun: int = chart.figure_begun(group)
	if begun >= 0 and begun != _dome.hinted:
		_describe(HINT_LINE)
	_dome.hinted = begun


func _find(figure: int, group: Array[int]) -> void:
	var data: ConstellationData = _dome.chart.figures[figure]
	_dome.chart.settle(group)
	Party.room.tell(self, &"found", [String(data.id)])
	_pass_on_links()
	_dome.chosen = -1
	_dome.hinted = -1
	_dome.celebrate(figure)
	_found_sound.play()
	_describe("[b]%s[/b]\n%s" % [data.title, data.remark])
	Events.happened.emit(data.moment())


func _wipe() -> void:
	if _dome.chart.links.is_empty() and _dome.chosen < 0:
		return
	_dome.chart.links.clear()
	_pass_on_links()
	_dome.chosen = -1
	_dome.hinted = -1
	_dome.refresh()
	_slide_sound.play()
	_describe("You wipe the lens. The sky takes it well.")


## Large figures that match nothing are discoveries as well.
func _name_own_figures() -> void:
	var groups: Array[Array] = _dome.chart.own_figures()
	if groups.is_empty():
		return
	var newest: Array[int] = []
	newest.assign(groups.back())
	Events.remarked.emit(OWN_LINE % _dome.chart.name_for(newest))
	Events.happened.emit(&"constellation:own")


func _play_chime(count: int) -> void:
	_chime.pitch_scale = pow(2.0, CHIME_STEPS[mini(count, CHIME_STEPS.size()) - 1] / 12.0)
	_chime.play()


# ---- Looking at things

func _notice_sights(delta: float) -> void:
	var seen: SightData = _sight_ahead()
	if seen != _sight:
		_sight = seen
		_sight_time = 0.0
		return
	if not _sight or _sight_time > SIGHT_SECONDS:
		return
	_sight_time += delta
	if _sight_time > SIGHT_SECONDS:
		_describe(_sight.text)
		Events.happened.emit(StringName("sight:%s" % _sight.id))


func _sight_ahead() -> SightData:
	var ahead: Vector3 = _looking()
	var eye: Vector3 = _lean.global_position
	for sight: SightData in _sights:
		var toward: Vector3 = eye.direction_to(sight.place)
		if sight.is_moon:
			toward = _dome.moon().way_to(Vector2(sight.place.x, sight.place.y), _dome.moon_direction())
		if sight.is_sun:
			var on_sun: Vector2 = Vector2(sight.place.x, sight.place.y)
			if not _dome.sun_is_out() or not _can_be_made_out(on_sun):
				continue
			toward = _dome.sun().way_to(on_sun, _dome.sun_direction())
		if ahead.angle_to(toward) < deg_to_rad(sight.reach) and sight.needs.all(Codex.holds) and not _is_in_the_dark(sight):
			return sight
	return null


## What lies on the face of the sun needs the dark glass, and no moon in front of it.
func _can_be_made_out(on_sun: Vector2) -> bool:
	if on_sun == Vector2.ZERO or on_sun.length() > 1.0:
		return true
	return _dark_glass >= 1.0 and on_sun.distance_to(_dome.sun().moon_at) > Sun.MOON_WIDE


## Small things on the moon can only be found where the sun shines on it.
func _is_in_the_dark(sight: SightData) -> bool:
	return sight.is_moon and sight.place != Vector3.ZERO and not Moon.is_lit(Vector2(sight.place.x, sight.place.y))


func _describe(text: String) -> void:
	Events.lean_described.emit("[center]%s[/center]" % text)


## Darkness hides the way to the lens and back.
func _open_iris(entering: bool) -> void:
	if _iris:
		_iris.kill()
	_eyepiece.show()
	_iris = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if entering:
		_iris.tween_method(_set_iris, 1.3, 0.0, 0.28)
		_iris.tween_callback(_show_roof.bind(false))
		_iris.tween_interval(0.42)
		_iris.tween_method(_set_iris, 0.0, 0.47, 0.6)
	else:
		_iris.tween_method(_set_iris, 0.47, 0.0, 0.16)
		_iris.tween_callback(_show_roof.bind(true))
		_iris.tween_interval(0.42)
		_iris.tween_method(_set_iris, 0.0, 1.3, 0.35)
		_iris.tween_callback(_eyepiece.hide)


func _show_roof(shown: bool) -> void:
	get_viewport().get_camera_3d().set_cull_mask_value(ROOF_LAYER, shown)


func _set_iris(radius: float) -> void:
	_glass.set_shader_parameter("radius", radius)
