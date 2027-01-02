class_name FishingRod
extends HeldItem
## Hold to swing back, release to cast, wait, and hold to reel in. The cast opens a portal to a
## world of water, where everything is that ever fell into some. The line stays out
## when the rod rests in its holder, and whatever took the hook waits: nothing escapes.

## For the other wizards: what the line does, and where a catch went. See FishingSpot.
signal line_changed
signal parted(data: CatchData, from: Vector3, kept: bool)

enum Stage { IDLE, SWINGING, CASTING, WAITING, BITE, REELING, SHOWING }

const GROUP: StringName = &"fishing_rod"
const FISHLESS_KEY: String = "fishless"
const LENGTH: float = 1.9
## Saint Elmo's fire at its tip in a thunderstorm.
const FLAME_SIZE: float = 0.14
const CAST_SECONDS: float = 4.2
const REEL_SECONDS: float = 6.5
## Seconds until something bites, and how much sooner for somebody who sits.
const BITE_GAP: Vector2 = Vector2(25.0, 80.0)
const CALM_HASTE: float = 1.6
## Behind these the wizard is not on the balcony, or indoors for good.
const BALCONY_Z: float = -5.9
const INDOORS_Z: float = -5.2
## The least of a swing that counts as a cast.
const LEAST_SWING: float = 0.45
## This much of the line hangs between the rod and the portal, the rest is behind it. The catch
## comes out here, and hangs this far below the tip.
const SURFACES_AT: float = 0.42
const HANG: float = 0.42
const THROW_SECONDS: float = 1.0
## How high the line flies in a cast.
const ARC: float = 1.2
## The rod as a spring.
const STIFFNESS: float = 170.0
const DAMPING: float = 8.0
const MOST_BEND: float = 0.55

const INDOOR_LINES: Array[String] = [
	"The rug is not biting. It never has.",
	"You have caught the floor before. It was not worth it.",
	"There is no water in here. The kettle does not count.",
]
const WALL_LINE: String = "That is your own tower. You would only catch yourself."
const LEFT_LINE: String = "You leave the line to it. The rod does not mind."
const EMPTY_LINE: String = "The hook comes up clean. Somebody in there has polished it."
const FULL_LINES: Array[String] = [
	"You have one like it already. It understands, and goes home.",
	"The globe is full of those. This one gets to go home.",
]
const CAST_HINT: String = "[{use_item}]  Hold to reel in        [{put_away}]  Leave the rod in its holder"
const BITE_HINT: String = "[{use_item}]  Hold to reel it in"
const KEEP_HINT: String = "[{use_item}]  Keep it"
const RETURN_HINT: String = "[{use_item}]  Send it back"

@export_group("Showing a catch")
@export var show_position: Vector3 = Vector3(0.2, -0.38, -0.42)
@export var show_degrees: Vector3 = Vector3(-42.0, 0.0, 0.0)

## Where the line goes. The holder on the railing brings it.
var portal: FishingPortal
var stage: Stage = Stage.IDLE:
	set(value):
		if is_puppet:
			stage = value
			return
		stage = value
		Codex.set_state(&"line_out", stage in [Stage.CASTING, Stage.WAITING, Stage.BITE, Stage.REELING])
		Codex.set_state(&"bite", stage == Stage.BITE)
		if not _follows:
			line_changed.emit()
var caught: CatchData
## How much of the line is out, from 0 to 1.
var out: float = 0.0

## Being told what somebody else did with it.
var _follows: bool = false
var _flame: Elmo
var _imitated: String = ""
## Frames since the wizard who holds this one put it in its place.
var _unplaced: int = 0
var _fishless: int = 0
var _fish_is_next: bool = false
var _bite_in: float = 0.0
var _calm: bool = false
var _spot: Vector3
var _showing: float = 0.0
var _bend: Vector3
var _bend_speed: Vector3
var _hook: Vector3
var _hook_speed: Vector3
var _model: Node3D
var _time: float = 0.0
var _slack: float = 0.0
var _ripple_in: float = 0.0

@onready var _rod: MeshInstance3D = %Rod
@onready var _line: MeshInstance3D = %Line
@onready var _line_material: ShaderMaterial = _line.material_override
@onready var _lure: Node3D = %Lure
@onready var _crank: Node3D = %Crank
@onready var _cast_sound: AudioStreamPlayer3D = %CastSound
@onready var _reel_sound: AudioStreamPlayer3D = %ReelSound
@onready var _bite_sound: AudioStreamPlayer3D = %BiteSound
@onready var _land_sound: AudioStreamPlayer3D = %LandSound
@onready var _throw_sound: AudioStreamPlayer3D = %ThrowSound


func _ready() -> void:
	_line.top_level = true
	_line.global_transform = Transform3D.IDENTITY
	_lure.top_level = true
	_hook = _tip()
	_flame = Elmo.make(FLAME_SIZE)
	add_child(_flame)
	if is_puppet:
		portal = get_tree().get_first_node_in_group(FishingPortal.GROUP) as FishingPortal
		return
	add_to_group(GROUP)
	_fishless = int(Progress.recall(FISHLESS_KEY, 0))
	Events.seated_changed.connect(func(seat: Seat) -> void: _calm = seat != null)
	Events.slow_changes_skipped.connect(bite)


func _process(delta: float) -> void:
	super(delta)
	_time += delta
	# In somebody else's hands there is a second one, see GuestHands.
	if not visible and not is_puppet:
		return
	_showing = move_toward(_showing, 1.0 if stage == Stage.SHOWING and held else 0.0, delta / 0.5)
	if not is_puppet:
		_run_line(delta)
	_make_reel_sound(delta)
	_bend_rod(delta)
	_unplaced += 1
	if not is_puppet or _unplaced > 2:
		_place_line(delta)


## Whoever holds the rod runs it, and while it rests the host does.
func _runs() -> bool:
	return held or visible and not Party.is_visiting() and not is_puppet


func _run_line(delta: float) -> void:
	match stage:
		Stage.CASTING:
			var flying: bool = out < SURFACES_AT
			out = minf(out + delta / CAST_SECONDS, 1.0)
			if flying and out >= SURFACES_AT:
				portal.touch(_spot, 1.2, true)
			if out >= 1.0 and _runs():
				_wait()
		Stage.WAITING:
			out = minf(out + delta / CAST_SECONDS, 1.0)
			_bite_in -= delta * (CALM_HASTE if _calm else 1.0)
			if _bite_in <= 0.0 and _runs():
				bite()
		Stage.REELING:
			if held:
				_reel(delta)
	if not held and _runs():
		_come_to_rest()


func set_held(value: bool) -> void:
	super(value)
	if is_puppet:
		_line.visible = value
		_lure.visible = value
		return
	if not value:
		_come_to_rest()


## Out of the hand, whoever's it was.
func _come_to_rest() -> void:
	match stage:
		Stage.SWINGING:
			stage = Stage.IDLE
		Stage.REELING:
			_pause()
		Stage.SHOWING:
			_let_go()


func use() -> void:
	super()
	match stage:
		Stage.IDLE:
			if _can_cast():
				stage = Stage.SWINGING
				raised = true
		Stage.WAITING, Stage.BITE:
			stage = Stage.REELING
		Stage.SHOWING:
			_let_go()


func stop_using() -> void:
	super()
	raised = false
	if stage == Stage.SWINGING:
		if lift > LEAST_SWING:
			_cast()
		else:
			stage = Stage.IDLE
	elif stage == Stage.REELING:
		_pause()


func pose() -> Transform3D:
	var usual: Transform3D = super()
	var shown: Transform3D = Transform3D(Basis.from_euler(show_degrees * (PI / 180.0)), show_position)
	return usual.interpolate_with(shown, smoothstep(0.0, 1.0, _showing))


## Something takes the hook. Also used by the debug menu, which does not wait.
func bite() -> void:
	if stage != Stage.WAITING and stage != Stage.CASTING or not _runs():
		return
	out = 1.0
	if not caught:
		caught = CatchLibrary.next_fish() if _fish_is_next else CatchLibrary.next(_fishless)
		_fish_is_next = false
	stage = Stage.BITE
	portal.bite = true
	portal.touch(_spot, 1.0)
	_bite_sound.play()
	Events.line_bitten.emit()
	if held:
		Events.hinted.emit(BITE_HINT)


func make_next_a_fish() -> void:
	_fish_is_next = true


func _held_process(_delta: float) -> void:
	var line_is_out: bool = stage in [Stage.CASTING, Stage.WAITING, Stage.BITE, Stage.REELING]
	if line_is_out and _eyes().origin.z > INDOORS_Z:
		Events.remarked.emit(LEFT_LINE)
		Events.put_away_requested.emit()


func _can_cast() -> bool:
	var eyes: Transform3D = _eyes()
	if eyes.origin.z > BALCONY_Z:
		Events.remarked.emit(INDOOR_LINES.pick_random())
		return false
	if not FishingPortal.has_room(eyes.origin, -eyes.basis.z):
		Events.remarked.emit(WALL_LINE)
		return false
	return true


func _cast() -> void:
	var eyes: Transform3D = _eyes()
	var ahead: Vector3 = Vector3(-eyes.basis.z.x, 0.0, -eyes.basis.z.z).normalized()
	portal.open(eyes.origin, ahead)
	_spot = portal.global_position
	out = 0.0
	caught = null
	stage = Stage.CASTING
	# The whip of the cast.
	_bend_speed += Vector3(0.0, 0.0, 9.0)
	_cast_sound.play()
	Events.line_cast.emit()
	Events.hinted.emit(CAST_HINT)


func _wait() -> void:
	stage = Stage.WAITING
	_bite_in = randf_range(BITE_GAP.x, BITE_GAP.y)


## Letting go of the reel loses nothing.
func _pause() -> void:
	stage = Stage.BITE if caught else Stage.WAITING


func _reel(delta: float) -> void:
	out = maxf(out - delta / REEL_SECONDS, 0.0)
	_crank.rotate_x(-delta * 9.0)
	_show_on_hook()
	if out > 0.0:
		return
	if caught:
		_show_catch()
	else:
		stage = Stage.IDLE
		portal.close()
		Events.remarked.emit(EMPTY_LINE)


## Whatever took the hook comes out of the water.
func _show_on_hook() -> void:
	if not caught and _model:
		_model.queue_free()
		_model = null
	if not caught or _model or out >= SURFACES_AT:
		return
	_model = caught.scene.instantiate() as Node3D
	add_child(_model)
	_model.top_level = true
	_show_only_to_eyes(_model)
	portal.bite = false
	portal.touch(_spot, 1.6, true)


# ---- In somebody else's hands

## Another wizard did something with the line.
func follow(now: int, line: float, id: String) -> void:
	_follows = true
	out = clampf(line, 0.0, 1.0)
	caught = CatchLibrary.find(StringName(id)) if id else null
	stage = clampi(now, 0, Stage.size() - 1) as Stage
	_follows = false
	_spot = portal.global_position
	portal.bite = stage == Stage.BITE and out >= SURFACES_AT
	if stage == Stage.WAITING:
		_bite_in = randf_range(BITE_GAP.x, BITE_GAP.y)
	elif stage == Stage.BITE and visible:
		_bite_sound.play()
	_show_on_hook()


func amount() -> float:
	return out


func variety() -> String:
	return "%d %s" % [stage, caught.id if caught else &""]


func imitate(line: float, what: String) -> void:
	var before: float = out
	out = lerpf(out, line, 0.35) if absf(line - out) < 0.2 else line
	_spot = portal.global_position
	if what != _imitated:
		_imitated = what
		var parts: PackedStringArray = what.split(" ")
		var next: Stage = clampi(parts[0].to_int(), 0, Stage.size() - 1) as Stage
		caught = CatchLibrary.find(StringName(parts[1])) if parts.size() == 2 and parts[1] else null
		if next != stage:
			_hear(next)
		stage = next
	if stage == Stage.CASTING and before < SURFACES_AT and out >= SURFACES_AT:
		portal.touch(_spot, 1.2, true)
	_show_on_hook()


func _hear(next: Stage) -> void:
	match next:
		Stage.CASTING:
			_bend_speed += Vector3(0.0, 0.0, 9.0)
			_cast_sound.play()
		Stage.BITE:
			_bite_sound.play()
		Stage.SHOWING:
			_land_sound.play()


## The wizard's body has just moved the rod, so the line has to begin at its tip again.
func placed() -> void:
	_unplaced = 0
	_place_line(get_process_delta_time())


## Somebody else sends theirs back.
func throw_back(data: CatchData, from: Vector3) -> void:
	var model: Node3D = data.scene.instantiate() as Node3D
	portal.add_child(model)
	model.top_level = true
	_show_only_to_eyes(model)
	_throw(model, from, false)


func count_catch(data: CatchData) -> void:
	_fishless = 0 if data.kind == CatchData.Kind.FISH else _fishless + 1
	Progress.remember(FISHLESS_KEY, _fishless)
	if data.kind != CatchData.Kind.KEEPSAKE:
		Progress.discover(data.progress_id())


func _show_catch() -> void:
	stage = Stage.SHOWING
	_land_sound.play()
	var is_fish: bool = caught.kind == CatchData.Kind.FISH
	count_catch(caught)
	Events.remarked.emit("%s.\n%s" % [caught.title, caught.text])
	Events.hinted.emit(KEEP_HINT if caught.is_wanted() else RETURN_HINT)
	Events.happened.emit(&"caught_fish" if is_fish else &"caught_odd")
	Events.happened.emit(caught.moment())


## Off the hook: to its place in the tower, or back where it came from.
func _let_go() -> void:
	_show_on_hook()
	var from: Vector3 = _model.global_position
	var data: CatchData = caught
	var kept: bool = data.is_wanted()
	parted.emit(data, from, kept)
	var model: Node3D = _model
	caught = null
	_model = null
	stage = Stage.IDLE
	if kept:
		model.queue_free()
		portal.close()
		Events.catch_landed.emit(data, from)
		return
	if data.kind == CatchData.Kind.FISH:
		Events.remarked.emit(FULL_LINES.pick_random())
	_throw(model, from)


## `closes` if the portal is up to this rod.
func _throw(model: Node3D, from: Vector3, closes: bool = true) -> void:
	_throw_sound.play()
	var to: Vector3 = _spot
	var fall: Tween = model.create_tween()
	fall.tween_method(func(part: float) -> void:
		model.global_position = from.lerp(to, part) + Vector3.UP * sin(part * PI) * 0.8
		model.rotation.x = part * 5.0, 0.0, 1.0, THROW_SECONDS)
	fall.tween_callback(func() -> void:
		model.queue_free()
		# Somebody quick may have cast again by now.
		if stage == Stage.IDLE or stage == Stage.SWINGING:
			portal.touch(to, 1.6, true)
			if closes:
				portal.close())


## On the layer of the balcony roof, so the telescope looks past it.
func _show_only_to_eyes(node: Node3D) -> void:
	for mesh: Node in node.find_children("*", "VisualInstance3D", true, false):
		(mesh as VisualInstance3D).layers = 1 << (Telescope.ROOF_LAYER - 1)


func _make_reel_sound(delta: float) -> void:
	var turning: bool = stage == Stage.REELING
	_reel_sound.volume_db = move_toward(_reel_sound.volume_db, -9.0 if turning else -60.0, delta * 260.0)
	if turning and not _reel_sound.playing:
		_reel_sound.play()
	elif not turning and _reel_sound.volume_db <= -60.0:
		_reel_sound.stop()


## The pull on the tip, in meters.
func _pull() -> float:
	match stage:
		Stage.SWINGING:
			return 0.12
		Stage.CASTING:
			return 0.05
		Stage.WAITING:
			return 0.07 + 0.012 * sin(_time * 1.3)
		Stage.BITE:
			# Two tugs, and a moment to think about it.
			var beat: float = fposmod(_time, 2.3)
			return 0.13 + 0.30 * (exp(-7.0 * beat) + exp(-7.0 * absf(beat - 0.42)) * float(beat > 0.42))
		Stage.REELING:
			return (0.40 + 0.06 * sin(_time * 7.0)) if caught else 0.12
		Stage.SHOWING:
			return 0.17
	return 0.0


func _bend_rod(delta: float) -> void:
	var toward: Vector3 = Vector3.DOWN
	if stage in [Stage.WAITING, Stage.BITE, Stage.REELING] and out > 0.05:
		toward = (_end_of(minf(out, 0.4)) - _tip()).normalized()
	var local: Vector3 = global_basis.orthonormalized().inverse() * toward
	local.y = 0.0
	var goal: Vector3 = local.limit_length(1.0) * _pull()
	var step: float = minf(delta, 0.02)
	_bend_speed += ((goal - _bend) * STIFFNESS - _bend_speed * DAMPING) * step
	_bend = (_bend + _bend_speed * step).limit_length(MOST_BEND)
	for surface: int in _rod.mesh.get_surface_count():
		(_rod.get_surface_override_material(surface) as ShaderMaterial).set_shader_parameter("bend", _bend)
	_flame.position = Vector3(0.0, LENGTH, 0.0) + _bend


func _tip() -> Vector3:
	return to_global(Vector3(0.0, LENGTH, 0.0) + _bend)


## Where the end of the line is with this much of it out.
func _end_of(part: float) -> Vector3:
	if part >= SURFACES_AT:
		# It dances a little on the water before it goes under.
		return _spot + Vector3(0.0, 0.02 * sin(_time * 1.7), 0.0)
	var tip: Vector3 = _tip()
	var along: float = part / SURFACES_AT
	var arc: float = ARC if stage == Stage.CASTING else ARC * 0.35
	var end: Vector3 = tip.lerp(_spot, smoothstep(0.0, 1.0, along)) + Vector3.UP * sin(along * PI) * arc
	return end + Vector3.DOWN * HANG * (1.0 - smoothstep(0.0, 0.25, along))


func _place_line(delta: float) -> void:
	var tip: Vector3 = _tip()
	var end: Vector3 = _end_of(out)
	# What hangs on the line swings after it.
	var step: float = minf(delta, 0.03)
	var pulled: Vector3 = (end - _hook) * 30.0 - _hook_speed * 2.6
	_hook_speed += pulled * step
	_hook += _hook_speed * step
	_hook.y = end.y
	if out > 0.12 or _hook.distance_to(end) > 0.6:
		_hook = end
		_hook_speed = Vector3.ZERO
	var free: float = smoothstep(0.02, 0.3, out)
	# Loose while it waits, straight while something pulls.
	var tight: bool = stage == Stage.BITE or stage == Stage.REELING
	_slack = move_toward(_slack, 0.05 if tight else 0.75, delta * 1.6)
	var middle: Vector3 = tip.lerp(_hook, 0.5) + Vector3.DOWN * _slack * free
	_line_material.set_shader_parameter("from", tip)
	_line_material.set_shader_parameter("middle", middle)
	_line_material.set_shader_parameter("to", _hook)
	_line_material.set_shader_parameter("sway", Wind.at(tip) * free * 0.35 * _slack)
	_line_material.set_shader_parameter("tremble", 1.0 if stage == Stage.BITE or (stage == Stage.REELING and caught) else 0.0)
	_lure.global_position = _hook
	# It floats on the water in the portal until something takes it.
	_lure.visible = not _model and not (caught and out > SURFACES_AT)
	_lure.scale = Vector3.ONE * lerpf(1.0, 1.8, free)
	_ripple_in -= delta
	if out >= SURFACES_AT and _ripple_in <= 0.0:
		_ripple_in = randf_range(0.5, 0.8) if tight else randf_range(1.2, 2.4)
		portal.touch(_spot, 0.7 if tight else 0.3)
	if _model:
		_model.global_position = _hook
		_model.global_rotation = Vector3(_hook_speed.z * 0.12, _time * 0.7, -_hook_speed.x * 0.12)


func _eyes() -> Transform3D:
	return get_viewport().get_camera_3d().global_transform
