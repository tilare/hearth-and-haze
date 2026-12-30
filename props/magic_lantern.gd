class_name MagicLantern
extends Node3D
## A brass projector hanging behind the armchair and a bedsheet on a roller above the hammock.
## A flick of the wand at the cord or the lantern starts and ends the show; leaning in to the sheet, also
## from the armchair, is for choosing a video. The picture lights the room and the smoke.

const DROP_SECONDS: float = 1.15
const ROLL_SECONDS: float = 0.95
const LIGHT_SECONDS: float = 0.9
## The light runs from the cord to the lens and waits there until the sheet is down.
const LEAP_SECONDS: float = 0.95
const LEAP_ARC: float = 0.35
const EMBER_GLOW: float = 0.45
const ROOM_LIGHT: float = 2.6
const SMOKE_LIGHT: float = 9.0
const BLANK_COLOR: Color = Color(1.0, 0.86, 0.62)
const COLOR_RATE: float = 6.0
## Full loudness this close to the sheet; twice as far away is half as loud.
const LOUD_REACH: float = 4.0
const PAN: float = 0.55
## Out on the balcony the tower wall takes the high notes.
const WALL_Z: float = -5.8
const MUFFLED: float = 1400.0
const CLEAR: float = 20000.0
## Below the picture hangs this much of a wizard's head, in meters.
const HEAD_RADIUS: float = 0.13
const START_LINES: Array[String] = [
	"The moth inside the lantern wakes up and remembers everything it ever flew past.",
	"The sheet comes down. Somewhere, a bed is cold.",
	"The lantern clears its lens. It has opinions about your choices, and will show them.",
]
const STOP_LINES: Array[String] = [
	"The picture folds itself up. The moth goes back to sleep.",
	"The sheet rolls up and is, once more, nearly clean.",
]
## In company one lantern leads and the others keep up: that of whoever chose the video last.
const TELL_SECONDS: float = 3.0
## The host takes over if nothing was heard for this long.
const LEADERLESS_SECONDS: float = 12.0
const MOST_HEADS: int = 4
## Two clockwork moths sit on the rail, wings folded, and only work while the sheet is on its way:
## how often their wings then beat in a second, and how far they swing back.
const WING_BEATS: float = 5.5
const WING_SWING: Vector2 = Vector2(-0.15, 0.95)
## Folded wings, how much they stir with every breath, and how long a moth takes to stretch them.
const WING_FOLDED: float = 1.22
const WING_BREATH: float = 0.025
const STRETCH_SECONDS: float = 0.9
const STRETCH_GAP: Vector2 = Vector2(16.0, 45.0)
## How far they lift the rail when they work, and how much it trembles then, in meters.
const LIFT: float = 0.022
const BOB: float = 0.004
## The lid over the lens stands open while there is light behind it.
const LID_OPEN: float = -2.25
const LID_SECONDS: float = 0.45
const BROKEN_LINE: String = "The lantern shows only dust. It cannot find the outside world from here."

var running: bool = false

## How far the sheet is down, and how bright the lamp is, from 0 to 1.
var _drop: float = 0.0
var _lamp: float = 0.0
## How much of the page, rather than blank light, is on the sheet.
var _shown: float = 0.0
var _color: Color = BLANK_COLOR
var _outside: float = 0.0
## A spell is on its way.
var _waiting: bool = false
## The spark sitting in the lens, from 0 to 1.
var _ember: float = 0.0
var _lid: float = 0.0
var _hurry: float = 0.0
var _wing_time: float = 0.0
## Seconds until one of them stretches its wings, and which one.
var _stretch_in: float = 12.0
var _stretching: int = 0
var _motion: Tween
var _leads: bool = true
var _tell_in: float = 0.0
var _heard_ago: float = 0.0
var _player: Player
var _sheet_material: ShaderMaterial
var _beam_material: ShaderMaterial

@onready var _use: Interactable = $Interactable
@onready var _cord_use: Interactable = $CordUse
@onready var _sheet_use: Interactable = $SheetUse
@onready var _lean: LeanIn = $LeanIn
@onready var _picture: LanternPicture = $Picture
@onready var _sheet: MeshInstance3D = %Sheet
@onready var _bar: Node3D = %Bar
@onready var _cord: Node3D = %Cord
@onready var _hanging: Node3D = $Hanging
@onready var _hanging_y: float = _hanging.position.y
@onready var _moths: Array[Node3D] = [$Hanging/Moth1, $Hanging/Moth2]
@onready var _cap: Node3D = $Visual/Cap/Model
@onready var _beam: MeshInstance3D = %Beam
@onready var _lens: Node3D = %Lens
@onready var _leap: Node3D = %Leap
@onready var _leap_tail: Trail3D = %LeapTail
@onready var _leap_sound: AudioStreamPlayer3D = %LeapSound
@onready var _glow: FlickerLight = %LampGlow
@onready var _room_light: AreaLight3D = %RoomLight
@onready var _smoke_light: SpotLight3D = %SmokeLight
@onready var _down_sound: AudioStreamPlayer3D = %DownSound
@onready var _up_sound: AudioStreamPlayer3D = %UpSound
@onready var _on_sound: AudioStreamPlayer3D = %OnSound
@onready var _off_sound: AudioStreamPlayer3D = %OffSound
@onready var _lens_material: ShaderMaterial = preload("res://props/lantern_lens.tres")
@onready var _leak_material: ShaderMaterial = preload("res://props/lantern_leak.tres")
## Length of the cloth, and the size and middle of the picture on it, in meters.
@onready var _length: float = _sheet.get_meta(&"length")
@onready var _picture_size: Vector2 = _sheet.get_meta(&"picture_size")
@onready var _picture_top: float = _sheet.get_meta(&"picture_top")


func _ready() -> void:
	_sheet_material = _sheet.material_override as ShaderMaterial
	_beam_material = _beam.material_override as ShaderMaterial
	_use.interacted.connect(_cast.bind(_lens))
	_cord_use.interacted.connect(_cast.bind(_cord_use))
	_leap.hide()
	Party.room.share(self, {&"set": [TYPE_BOOL, TYPE_BOOL], &"film": [TYPE_STRING, TYPE_FLOAT, TYPE_BOOL]})
	_picture.film_changed.connect(func() -> void: _tell_in = 0.0)
	_lean.entered.connect(_on_lean_entered)
	_lean.left.connect(_picture.show_film.bind(true))
	_picture.playing_changed.connect(_on_playing_changed)
	_picture.failed.connect(func() -> void: Events.remarked.emit(BROKEN_LINE))
	Events.record_started.connect(func(_record: RecordData) -> void: _picture.hold())
	($Bump as Bump).bumped.connect(func(_push: Vector3, strength: float) -> void: _lamp *= 1.0 - 0.5 * strength)
	_sheet_use.enabled = false
	_show()


func _process(delta: float) -> void:
	# Not on the first bounce of the bar, but once the sheet hangs still.
	var moving: bool = _motion != null and _motion.is_running()
	_fly(delta, moving)
	_move_lid(delta)
	var lit: bool = running and _drop > 0.98 and not moving
	# The bar shows whether the last bit of rolling up was drawn.
	if not lit and _ember <= 0.0 and _lamp <= 0.0 and _drop <= 0.0 and is_zero_approx(_bar.position.y):
		return
	_lamp = move_toward(_lamp, 1.0 if lit else 0.0, delta / LIGHT_SECONDS)
	if _lamp > EMBER_GLOW or not running:
		_ember = move_toward(_ember, 0.0, delta * 3.0)
	var texture: Texture2D = _picture.get_picture()
	var visible_page: bool = lit and texture != null and _picture.ready_to_show
	_shown = move_toward(_shown, 1.0 if visible_page else 0.0, delta * 1.5)
	var goal: Color = _picture.color if _picture.playing else BLANK_COLOR * lerpf(1.0, 0.35, _shown)
	_color = _color.lerp(goal, 1.0 - exp(-COLOR_RATE * delta))
	if texture:
		_sheet_material.set_shader_parameter("picture", texture)
	_update_sound(delta)
	_show()
	if running and Party.is_connected_up():
		_keep_together(delta)


## The moths doze on the rail. With work to do they wake up, spread their wings and pull.
func _fly(delta: float, moving: bool) -> void:
	_hurry = move_toward(_hurry, 1.0 if moving else 0.0, delta * (4.0 if moving else 1.4))
	_wing_time += delta
	_stretch_in -= delta
	if _stretch_in < -STRETCH_SECONDS:
		_stretch_in = randf_range(STRETCH_GAP.x, STRETCH_GAP.y)
		_stretching = 1 - _stretching
	var effort: float = smoothstep(0.0, 1.0, _hurry)
	for index: int in _moths.size():
		var beat: float = sin((_wing_time * WING_BEATS + index * 0.31) * TAU)
		var folded: float = WING_FOLDED + sin(_wing_time * 1.3 + index * 2.0) * WING_BREATH
		if index == _stretching and _stretch_in < 0.0:
			folded -= 0.75 * sin(-_stretch_in / STRETCH_SECONDS * PI)
		var angle: float = lerpf(folded, lerpf(WING_SWING.x, WING_SWING.y, 0.5 - 0.5 * beat), effort)
		(_moths[index].get_node("WingL") as Node3D).basis = Basis(Vector3.UP, angle)
		(_moths[index].get_node("WingR") as Node3D).basis = Basis(Vector3.UP, -angle) * Basis.from_scale(Vector3(-1.0, 1.0, 1.0))
	_hanging.position.y = _hanging_y + (LIFT + sin(_wing_time * WING_BEATS * TAU) * BOB) * effort
	_hanging.rotation.z = sin(_wing_time * 7.0) * BOB * effort


func _move_lid(delta: float) -> void:
	var goal: float = 1.0 if maxf(_ember, _lamp) > 0.0 else 0.0
	if is_equal_approx(_lid, goal):
		return
	_lid = move_toward(_lid, goal, delta / LID_SECONDS)
	_cap.rotation.x = LID_OPEN * smoothstep(0.0, 1.0, _lid)


## While leaning in, everything belongs to the page, except the ways back.
func _input(event: InputEvent) -> void:
	if not _lean.active:
		return
	var key: InputEventKey = event as InputEventKey
	var button: InputEventMouseButton = event as InputEventMouseButton
	# If putting away was given a letter, that letter still has to reach the page.
	var is_typed: bool = key != null and not event.is_action("pause")
	if (event.is_action_pressed("put_away") and not is_typed) or event.is_action_pressed("pause"):
		_lean.leave()
	elif button and button.button_index == MOUSE_BUTTON_XBUTTON1:
		if button.pressed:
			_picture.go_back()
	elif key and key.keycode == KEY_LEFT and key.alt_pressed:
		if key.pressed:
			_picture.go_back()
	elif is_typed or not event.is_action("put_away"):
		_picture.take_input(event)
	get_viewport().set_input_as_handled()


## The wand touches either the cord or the lens.
func _cast(at: Node3D) -> void:
	if _waiting or _motion and _motion.is_running():
		return
	_waiting = true
	Events.spell_requested.emit(Wand.PINCH if running else Wand.EMBER, at, Party.room.ask.bind(self, &"set", [not running, at == _lens]))


func perform(action: StringName, args: Array, mine: bool) -> void:
	if action == &"film":
		_heard_ago = 0.0
		_leads = false
		_picture.follow(args[0], args[1], args[2])
		return
	if mine:
		_waiting = false
	if running != args[0]:
		_lead(mine)
		_switch(args[0], args[1], mine)


func shared_state() -> Dictionary:
	return {"running": running, "film": _picture.film, "at": _picture.film_at, "playing": _picture.playing}


func take_state(now: Dictionary) -> void:
	_lead(false)
	if now["running"]:
		_picture.follow(now["film"], now["at"], now["playing"])
		_switch(true, true, false)


func _lead(value: bool) -> void:
	_leads = value
	_heard_ago = 0.0
	if value:
		_picture.go_own_way()


## The film runs in a browser of its own on every computer, so they have to agree now and then.
func _keep_together(delta: float) -> void:
	if not _leads:
		_heard_ago += delta
		if _heard_ago > LEADERLESS_SECONDS and not Party.is_visiting():
			_lead(true)
		return
	_tell_in -= delta
	# During an advertisement nobody knows where the film is.
	if _tell_in > 0.0 or _picture.in_ad:
		return
	_tell_in = TELL_SECONDS
	Party.room.tell(self, &"film", [_picture.film, _picture.film_at, _picture.playing])


func _switch(on: bool, at_lens: bool, mine: bool) -> void:
	running = on
	_pull_cord()
	if running:
		_start()
		if at_lens:
			_ember = 1.0
		else:
			_send_light(_cord_use.global_position)
	else:
		_stop()
	if mine:
		Events.remarked.emit((START_LINES if running else STOP_LINES).pick_random())
	_use.prompt = "Put out the magic lantern" if running else "Light the magic lantern"
	_cord_use.prompt = "Roll up the sheet" if running else "Pull down the sheet"
	Codex.set_state(&"lantern", running)


func _start() -> void:
	_down_sound.play()
	_motion = create_tween()
	_motion.tween_property(self, "_drop", 1.0, DROP_SECONDS).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_motion.tween_callback(func() -> void:
		_on_sound.play()
		_sheet_use.enabled = true
		_picture.show_film(true)
		_picture.open())


## From the cord over everybody's head into the lens.
func _send_light(from: Vector3) -> void:
	var to: Vector3 = _lens.global_position
	_leap.global_position = from
	_leap_tail.clear()
	_leap.show()
	_leap_sound.play()
	var flight: Tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_method(func(along: float) -> void:
		_leap.global_position = from.lerp(to, along) + Vector3.UP * sin(along * PI) * LEAP_ARC, 0.0, 1.0, LEAP_SECONDS)
	flight.tween_callback(func() -> void:
		_leap.hide()
		_ember = 1.0)


func _stop() -> void:
	if _lean.active:
		_lean.leave()
	_sheet_use.enabled = false
	_picture.close()
	_off_sound.play()
	_motion = create_tween()
	_motion.tween_interval(LIGHT_SECONDS * 0.6)
	_motion.tween_callback(_up_sound.play)
	_motion.tween_property(self, "_drop", 0.0, ROLL_SECONDS).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _pull_cord() -> void:
	var rest: float = _cord.position.y
	var pull: Tween = create_tween().set_trans(Tween.TRANS_SINE)
	pull.tween_property(_cord, "position:y", rest - 0.12, 0.12)
	pull.tween_property(_cord, "position:y", rest, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _on_lean_entered() -> void:
	_lead(true)
	_picture.show_film(false)
	_picture.focus()
	Events.lean_described.emit("")


func _on_playing_changed(playing: bool) -> void:
	Codex.set_state(&"picture", playing)
	if playing:
		Events.picture_started.emit()
		Events.happened.emit(&"picture")


## The browser is deaf to the volume sliders and to where the player stands.
func _update_sound(delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if not camera:
		return
	var way: Vector3 = _sheet_use.global_position - camera.global_position
	var volume: float = Settings.get_loudness(&"Master") * Settings.get_loudness(&"Music")
	volume *= minf(LOUD_REACH / maxf(way.length(), 0.1), 1.0)
	if Codex.holds(MouseClub.STATE):
		volume = 0.0
	_outside = move_toward(_outside, 1.0 if camera.global_position.z < WALL_Z else 0.0, delta * 2.0)
	var pan: float = way.normalized().dot(camera.global_basis.x) * PAN
	_picture.sound_like(volume * lerpf(1.0, 0.6, _outside), pan, lerpf(CLEAR, MUFFLED, sqrt(_outside)))


func _show() -> void:
	_sheet.visible = _drop > 0.01
	_bar.position.y = -_length * _drop
	_sheet_material.set_shader_parameter("drop", _drop)
	_sheet_material.set_shader_parameter("lamp", _lamp)
	_sheet_material.set_shader_parameter("page", _shown)
	_sheet_material.set_shader_parameter("cursor", _picture.cursor if _lean.active else -Vector2.ONE)
	_sheet_material.set_shader_parameter("wind", clampf(Climate.air.wind * 0.2, 0.05, 1.0))
	_cast_shadow()
	_beam.visible = _lamp > 0.01
	# Dark scenes still leave a visible beam.
	_beam_material.set_shader_parameter("tint", _color.lerp(BLANK_COLOR, 0.22))
	_beam_material.set_shader_parameter("strength", _lamp)
	_glow.intensity = maxf(_lamp, _ember * EMBER_GLOW)
	for glass: ShaderMaterial in [_lens_material, _leak_material]:
		glass.set_shader_parameter("tint", _color.lerp(BLANK_COLOR, 0.22))
		glass.set_shader_parameter("strength", _glow.intensity)
	_room_light.visible = _beam.visible
	_room_light.light_color = _color
	_room_light.light_energy = ROOM_LIGHT * _lamp
	_smoke_light.visible = _beam.visible
	_smoke_light.light_color = _color.lerp(Color.WHITE, 0.15)
	_smoke_light.light_energy = SMOKE_LIGHT * _lamp


## Whoever stands in the beam is on the picture, hat included.
func _cast_shadow() -> void:
	var heads: PackedVector3Array = PackedVector3Array()
	if not _player:
		_player = get_tree().get_first_node_in_group(Player.GROUP) as Player
	if _player and not _lean.active and _lamp > 0.0:
		heads.append(_shadow_of(_player.head_position(), _player.size))
	if _lamp > 0.0:
		for guest: Guest in Party.guests():
			if is_instance_valid(guest) and guest.visible and not guest.body.state.leaning and heads.size() < MOST_HEADS:
				heads.append(_shadow_of(guest.body.state.eyes, guest.body.state.size))
	heads.resize(MOST_HEADS)
	_sheet_material.set_shader_parameter("heads", heads)


## Where on the picture, and how large. No radius means none.
func _shadow_of(eyes: Vector3, size: float) -> Vector3:
	var lens: Vector3 = _sheet.to_local(_lens.global_position)
	var head: Vector3 = _sheet.to_local(eyes)
	if head.z <= 0.1 or head.z >= lens.z - 0.25:
		return Vector3.ZERO
	var grown: float = lens.z / (lens.z - head.z)
	var at: Vector3 = lens + (head - lens) * grown
	return Vector3(at.x + _picture_size.x * 0.5, -at.y - _picture_top, HEAD_RADIUS * grown * size)
