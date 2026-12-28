class_name ClubFog
extends Node3D
## The fog machine of the Squeakeasy: a teapot with a large red button on its lid and a label that asks
## for the obvious. A press, and it breathes fog over the floor, which stays for a while and in which every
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
const RATTLE: float = 5.0
const WADERS: int = 4

## From 0 to 1, for all lamps.
var amount: float = 0.0

## Seconds since the last press, by the clock everybody shares.
var _pressed_at: float = -INF
var _seen_at: float = -INF
var _reach: float = 0.0
var _button_rest: Vector3
var _lid_rest: Vector3

@onready var _use: Interactable = $Use
@onready var _lid: Node3D = $Lid
@onready var _button: Node3D = $Lid/Button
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
	_fog.hide()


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
	_move_lid(since)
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


func _move_lid(since: float) -> void:
	var down: float = sin(clampf(since / PRESS_SECONDS, 0.0, 1.0) * PI)
	_button.position = _button_rest + Vector3.DOWN * PRESSED * down
	var blows: float = _blows(since)
	var beat: float = maxf(sin(since * 31.0), 0.0) * maxf(sin(since * 12.7), 0.0) * blows
	_lid.position = _lid_rest + Vector3.UP * 0.0035 * beat
	_lid.rotation_degrees = Vector3(RATTLE * beat * sin(since * 7.0), 0.0, RATTLE * beat * cos(since * 9.0))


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
