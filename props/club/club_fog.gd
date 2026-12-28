class_name ClubFog
extends Node3D
## The fog machine of the Squeakeasy: a tin of pea soup on cotton reels, with candles below, a funnel for
## a mouth and one large red button. A press, and it breathes fog over the floor, which stays for a while and in which every
## beam of light can be seen. Shared by everybody.

const BLOWS: float = 7.0
## After this long one may press again, which makes it last.
const RESTS: float = 14.0
## How long the fog lies there before it sinks, how long it takes to come, and to go.
const LIES: float = 62.0
const COMES_IN: float = 8.0
const GOES_IN: float = 26.0
const CREEPS: float = 0.34
const FROM_THE_START: float = 0.45
const PRESS_SECONDS: float = 0.35
const PRESSED: float = 0.0065
const RATTLE: float = 9.0
const HOP: float = 0.0045
const SHAKE: float = 0.0007
const FLARE: float = 0.55
## What the gauge says, in degrees: nothing, ready, and rather too much.
const NEEDLE_EMPTY: float = 112.0
const NEEDLE_READY: float = -14.0
const NEEDLE_FULL: float = -108.0
## The sign glows less while it has to rest, and the arrow only shines while there is something to press.
const SIGN_ENERGY: float = 2.0
const SIGN_RESTING: float = 0.55
const ARROW_ENERGY: float = 1.7
const ARROW_RESTING: float = 0.1
const ARROW_PACE: float = 3.2
const BUTTON_ENERGY: float = 1.35
const WADERS: int = 4

## From 0 to 1, for all lamps.
var amount: float = 0.0

## Seconds since the last press, by the clock everybody shares.
var _pressed_at: float = -INF
var _seen_at: float = -INF
var _reach: float = 0.0
var _button_rest: Vector3
var _lid_rest: Vector3
var _tin_rest: Transform3D
var _needle_rest: Basis
var _ready_share: float = 1.0

@onready var _use: Interactable = $Use
@onready var _tin: Node3D = $Tin
@onready var _lid: Node3D = $Tin/Lid
@onready var _needle: Node3D = $Tin/Needle
@onready var _button: MeshInstance3D = $Panel/Button
@onready var _flames: Node3D = $Flames
@onready var _button_look: ShaderMaterial = _own_look(_button)
@onready var _sign_look: ShaderMaterial = _own_look($Sign as MeshInstance3D)
@onready var _arrow_look: ShaderMaterial = _own_look($Arrow as MeshInstance3D)
@onready var _fog: MeshInstance3D = %FloorFog
@onready var _look: ShaderMaterial = _fog.material_override as ShaderMaterial
@onready var _click: AudioStreamPlayer3D = $Click
@onready var _steam: AudioStreamPlayer3D = $Steam

signal pressed(mine: bool)


func _ready() -> void:
	Party.room.share(self, {&"press": []})
	_use.interacted.connect(func() -> void: Party.room.ask(self, &"press"))
	_button_rest = _button.position
	_lid_rest = _lid.position
	_tin_rest = _tin.transform
	_needle_rest = _needle.basis
	_fog.hide()


func _own_look(part: MeshInstance3D) -> ShaderMaterial:
	var look: ShaderMaterial = part.mesh.surface_get_material(0).duplicate() as ShaderMaterial
	part.material_override = look
	return look


func perform(_action: StringName, _args: Array, mine: bool) -> void:
	_pressed_at = Party.shared_seconds()
	if amount < 0.02:
		_reach = FROM_THE_START
	_click.play()
	_steam.play()
	pressed.emit(mine)


func shared_state() -> Dictionary:
	return {"since": Party.shared_seconds() - _pressed_at if is_finite(_pressed_at) else -1.0}


func take_state(state: Dictionary) -> void:
	var since: float = float(state.get("since", -1.0))
	if is_finite(since) and since >= 0.0 and since < LIES:
		_pressed_at = Party.shared_seconds() - since
		amount = clampf(since / COMES_IN, 0.0, 1.0)
		_reach = FROM_THE_START + CREEPS * since


## Once a frame while the club is there. `podium` is how bright its lamp is.
func live(delta: float, podium: float) -> void:
	var now: float = Party.shared_seconds()
	# Nobody was here to see it for a while.
	var step: float = clampf(now - _seen_at, delta, 200.0) if is_finite(_seen_at) else delta
	_seen_at = now
	var since: float = minf(now - _pressed_at, 9999.0)
	_use.enabled = since > RESTS
	amount = move_toward(amount, 1.0 if since < LIES else 0.0, step / (COMES_IN if since < LIES else GOES_IN))
	_reach += CREEPS * step
	_move_parts(since)
	_glow(since, delta)
	_fog.visible = amount > 0.003
	if not _fog.visible:
		return
	_look.set_shader_parameter(&"amount", amount)
	_look.set_shader_parameter(&"reach", _reach)
	_look.set_shader_parameter(&"blowing", _blows(since))
	_look.set_shader_parameter(&"podium", podium)
	_look.set_shader_parameter(&"waders", _find_waders())


func _blows(since: float) -> float:
	return smoothstep(0.5, 1.1, since) * (1.0 - smoothstep(BLOWS - 1.8, BLOWS, since))


func _move_parts(since: float) -> void:
	var down: float = sin(clampf(since / PRESS_SECONDS, 0.0, 1.0) * PI)
	_button.position = _button_rest + Vector3.DOWN * PRESSED * down
	var blows: float = _blows(since)
	var beat: float = maxf(sin(since * 31.0), 0.0) * maxf(sin(since * 12.7), 0.0) * blows
	_lid.position = _lid_rest + Vector3.UP * HOP * beat
	_lid.rotation_degrees = Vector3(RATTLE * beat * sin(since * 7.0), 0.0, RATTLE * beat * cos(since * 9.0))
	_tin.transform = _tin_rest.translated(Vector3(sin(since * 83.0), absf(sin(since * 61.0)), 0.0) * SHAKE * blows)
	_needle.basis = _needle_rest * Basis(Vector3.BACK, deg_to_rad(_pressure(since) + sin(since * 47.0) * 3.0 * blows))
	for flame: Node in _flames.get_children():
		var low: Node3D = flame as Node3D
		low.scale.y = low.scale.x * (1.0 + FLARE * blows)


## Up when the button is pressed, down while it blows, and back to where it may be pressed again.
func _pressure(since: float) -> float:
	if since < 0.5:
		return lerpf(NEEDLE_READY, NEEDLE_FULL, smoothstep(0.0, 0.5, since))
	if since < BLOWS:
		return lerpf(NEEDLE_FULL, NEEDLE_EMPTY, smoothstep(1.0, BLOWS, since))
	return lerpf(NEEDLE_EMPTY, NEEDLE_READY, smoothstep(BLOWS, RESTS, since))


func _glow(since: float, delta: float) -> void:
	_ready_share = move_toward(_ready_share, 1.0 if since > RESTS else 0.0, delta * 2.0)
	var swell: float = 1.0 - (0.5 + 0.5 * cos(Party.shared_seconds() * ARROW_PACE)) * 0.7 * Settings.flashing
	_arrow_look.set_shader_parameter(&"energy", ARROW_ENERGY * lerpf(ARROW_RESTING, swell, _ready_share))
	_button_look.set_shader_parameter(&"energy", BUTTON_ENERGY * lerpf(0.35, 1.0, _ready_share) * lerpf(1.0, swell, 0.4))
	_sign_look.set_shader_parameter(&"energy", SIGN_ENERGY * lerpf(SIGN_RESTING, 1.0, maxf(_ready_share, _blows(since))))


func _find_waders() -> PackedVector4Array:
	var hall: Node3D = _fog.get_parent() as Node3D
	var found: PackedVector4Array = []
	for head: Vector3 in Party.heads():
		var place: Vector3 = hall.to_local(head)
		if MouseClub.is_below(head) and place.y < 0.24 and found.size() < WADERS:
			found.append(Vector4(place.x, 0.0, place.z, 0.75))
	while found.size() < WADERS:
		found.append(Vector4.ZERO)
	return found
