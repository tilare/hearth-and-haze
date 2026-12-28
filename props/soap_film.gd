@abstract
class_name SoapFilm
extends Node3D
## What the ward across the arch and the dome over the hot tub have in common: smoke does not
## get through, and behind them the outdoors is hushed.

const GROUP: StringName = &"soap_film"

## How the outdoors sounds behind a film: about a quarter as loud, without its edges.
## Thunder keeps its weight and loses its crack.
const OUTSIDE_BUS: StringName = &"Outside"
const THUNDER_BUS: StringName = &"Thunder"
const HUSHED_DB: float = -10.0
const HUSHED_HZ: float = 2600.0
const RUMBLE_DB: float = -4.0
const RUMBLE_HZ: float = 380.0
const OPEN_HZ: float = 20000.0

## How much every film hushes at the moment. The one that hushes most counts.
static var _hushes: Dictionary[int, float] = {}


func _enter_tree() -> void:
	add_to_group(GROUP)


func _exit_tree() -> void:
	# Buses outlive the room.
	_hushes.erase(get_instance_id())
	_set_buses()


## Whether the film stops smoke that is about to move from one place to another.
## `depth` is how far the smoke reaches ahead of its middle.
@abstract func holds_back(from: Vector3, to: Vector3, depth: float) -> bool


## Where on the film something at this place touches it.
@abstract func touching_point(place: Vector3) -> Vector3


## Smoke spreads out on the film. Rings leave a ring of light of their own size.
@abstract func catch_smoke(point: Vector3, radius: float, is_own: bool = true) -> void


## Whether smoke that comes apart here stays in the air behind the film.
func keeps(_place: Vector3) -> bool:
	return false


## Smoke came apart in there. `amount` is its share of what fits in.
func take_in(_place: Vector3, _amount: float, _tint: Color) -> void:
	pass


## From 0, open air, to 1, everything outdoors is far away.
func _hear(hush: float) -> void:
	_hushes[get_instance_id()] = hush
	_set_buses()


## For whoever goes where the outdoors cannot be heard at all: hushed this many times over.
static func shut_out(who: int, times: float) -> void:
	if times == _hushes.get(who, 0.0):
		return
	if times > 0.0:
		_hushes[who] = times
	else:
		_hushes.erase(who)
	_set_buses()


static func _set_buses() -> void:
	var hush: float = 0.0
	for one: float in _hushes.values():
		hush = maxf(hush, one)
	_muffle(OUTSIDE_BUS, HUSHED_DB * hush, OPEN_HZ * pow(HUSHED_HZ / OPEN_HZ, minf(hush, 1.0)), hush > 0.001)
	_muffle(THUNDER_BUS, RUMBLE_DB * hush, OPEN_HZ * pow(RUMBLE_HZ / OPEN_HZ, minf(hush, 1.0)), hush > 0.001)


## The low-pass filter is the first effect of both buses, in default_bus_layout.tres.
static func _muffle(bus: StringName, db: float, cutoff: float, filtered: bool) -> void:
	var index: int = AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_db(index, db)
	(AudioServer.get_bus_effect(index, 0) as AudioEffectFilter).cutoff_hz = cutoff
	if AudioServer.is_bus_effect_enabled(index, 0) != filtered:
		AudioServer.set_bus_effect_enabled(index, 0, filtered)
