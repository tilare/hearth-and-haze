class_name Moon
extends RefCounted
## What the moon is like tonight. Everything follows from Climate.nights and the clock, so that nothing
## has to be remembered and everybody in the tower sees the same.

enum Kind { PLAIN, HARVEST, ECLIPSE, BLUE }

## States for codex.gd. A thin moon and a full one can be any of the plain ones.
const STATES: Dictionary[Kind, StringName] = {Kind.HARVEST: &"moon:harvest", Kind.BLUE: &"moon:blue"}
const IN_SHADOW: StringName = &"moon:eclipse"
const THIN: StringName = &"moon:thin"
## Half its width in the sky, in radians, and how much larger a harvest moon looks: high up, and low over the hills.
const SIZE: float = 0.062
const HARVEST_SIZE: Vector2 = Vector2(1.10, 1.32)
## Every full moon after the first is one of these, in turn.
const TURNS: Array[Kind] = [Kind.HARVEST, Kind.ECLIPSE, Kind.BLUE]
const FULL_NIGHT: int = Climate.MOON_NIGHTS / 2
## The hours of an eclipse, by the clock, and how wide the shadow is, in widths of the moon.
const ECLIPSE_HOURS: Vector2 = Vector2(0.69, 0.91)
const SHADOW_SIZE: float = 2.6
## How far from the middle of the shadow the moon passes, and which way it slants.
const SHADOW_MISS: float = 0.55
const SHADOW_SLANT: float = 0.35
## Its color, high up and low over the hills.
const WHITE: Array[Color] = [Color(1.0, 1.0, 1.0), Color(1.0, 0.80, 0.56)]
const GOLD: Array[Color] = [Color(1.06, 0.80, 0.44), Color(1.08, 0.62, 0.26)]
const BLUE: Array[Color] = [Color(0.70, 0.86, 1.06), Color(0.78, 0.82, 0.92)]
const COPPER: Color = Color(0.92, 0.36, 0.17)
## Degrees above the horizon at which it has lost all of the color it rose with.
const COLOR_GONE: float = 24.0
## What is left of its light in the middle of the shadow.
const DIMMEST: float = 0.30
## How often a ring of ice stands around it: on every so many nights, unless it is thin.
const RING_EVERY: int = 4
## A place on its face is lit once the sun stands this high above it, as the sine of the angle.
const DAWN: float = 0.06
## The face leans, as climate/moon.gdshaderinc and dev/props36/moon.py have it.
const LEAN: Vector2 = Vector2(0.94, 0.34)

var kind: Kind = Kind.PLAIN
## Multiplies the color of its face.
var tint: Color = Color.WHITE
## The same for the light it sheds, dimmer in the shadow of an eclipse.
var light: Color = Color.WHITE
var size: float = SIZE
## Where the middle of the shadow is on its face, in half widths of the moon. Far away on any other night.
var shadow: Vector2 = Vector2(99.0, 0.0)
## How much of it lies in the shadow, from 0 to 1.
var covered: float = 0.0
## How bright the ring around it may be.
var ring: float = 0.0


## `height` is how high it stands, in degrees.
func update(height: float) -> void:
	kind = kind_of(Climate.nights)
	var low: float = smoothstep(COLOR_GONE, 2.0, height)
	var colors: Array[Color] = GOLD if kind == Kind.HARVEST else BLUE if kind == Kind.BLUE else WHITE
	tint = colors[0].lerp(colors[1], low)
	size = SIZE * (lerpf(HARVEST_SIZE.x, HARVEST_SIZE.y, low) if kind == Kind.HARVEST else 1.0)
	shadow = Vector2(99.0, 0.0)
	if kind == Kind.ECLIPSE:
		var along: float = remap(Climate.clock, ECLIPSE_HOURS.x, ECLIPSE_HOURS.y, -1.0, 1.0) * (SHADOW_SIZE + 1.2)
		shadow = (Vector2(along, SHADOW_MISS)).rotated(SHADOW_SLANT)
	covered = smoothstep(SHADOW_SIZE + 1.0, SHADOW_SIZE - 0.9, shadow.length())
	light = tint.lerp(COPPER, covered) * lerpf(1.0, DIMMEST, covered)
	ring = (1.0 - covered) * smoothstep(0.4, 0.9, fullness()) if posmod(Climate.nights, RING_EVERY) == 1 else 0.0


## Tells the Codex, and with it everybody who has something to say about it.
func announce(visible: bool) -> void:
	for each: Kind in STATES:
		Codex.set_state(STATES[each], visible and kind == each)
	Codex.set_state(IN_SHADOW, visible and covered > 0.5)
	Codex.set_state(THIN, visible and fullness() < 0.45)


static func kind_of(night: int) -> Kind:
	var month: int = floori(float(night) / Climate.MOON_NIGHTS)
	if posmod(night, Climate.MOON_NIGHTS) != FULL_NIGHT or month < 1:
		return Kind.PLAIN
	return TURNS[(month - 1) % TURNS.size()]


## The next night from `night` on that brings this one. For the debug menu.
static func next_night(wanted: Kind, night: int) -> int:
	while kind_of(night) != wanted or posmod(night, Climate.MOON_NIGHTS) != FULL_NIGHT:
		night += 1
	return night


## 0 dark, 1 full.
static func fullness() -> float:
	return 1.0 - absf(Climate.moon_age() - 0.5) * 2.0


## The way to a place on its face (-1 to 1 across and up), for somebody who sees the moon in `direction`.
func way_to(place: Vector2, direction: Vector3) -> Vector3:
	var side: Vector3 = direction.cross(Vector3.UP).normalized()
	return (direction + (side * place.x + side.cross(direction) * place.y) * size).normalized()


## Whether the sun shines on this place tonight.
static func is_lit(place: Vector2) -> bool:
	var leaned: Vector2 = Vector2(LEAN.x * place.x - LEAN.y * place.y, LEAN.y * place.x + LEAN.x * place.y)
	var angle: float = Climate.moon_age() * TAU
	return sin(angle) * leaned.x - cos(angle) * sqrt(maxf(1.0 - leaned.length_squared(), 0.0)) > DAWN
