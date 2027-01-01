class_name Sun
extends RefCounted
## What the sun is up to today. Like the moon (climate/moon.gd) everything follows from Climate.nights and the
## clock, or from the weather, so nothing is remembered and everybody in the tower sees the same.

const ECLIPSED: StringName = &"sun:eclipse"
const GREEN: StringName = &"sun:green"
const DOGS: StringName = &"sun:dogs"
## Half its width in radians. Also in climate/sun.gdshaderinc.
const SIZE: float = 0.038
## On the day before every second dark moon the moon passes in front of it, at these times of the clock.
const ECLIPSE_EVERY: int = 24
const ECLIPSE_DAY: int = 12
const ECLIPSE_HOURS: Vector2 = Vector2(0.34, 0.46)
## Half the width of the moon in front of it, in half widths of the sun. Also in climate/sun.gdshaderinc.
const MOON_WIDE: float = 1.16
## How far the moon comes from, how much it lingers in the middle, and by how much it misses the very middle.
const COMES_FROM: float = 2.4
const LINGERS: float = 1.9
const MISSES: float = 0.03
## Every so many evenings the air is clear enough for a green flash, while so much of the sun still
## stands over the ridge, in degrees.
const FLASH_EVERY: int = 4
const FLASH_DAY: int = 3
## The ridge as drawn is a little higher than the skyline says; the last of the sun goes at FLASH_ENDS.
const FLASH_AT: Vector2 = Vector2(1.0, 0.65)
const FLASH_ENDS: float = 0.24
## Sundogs need snow on the ground, a clear sky, and a sun between these heights, in degrees.
const DOGS_SNOW: Vector2 = Vector2(0.30, 0.65)
const DOGS_HEIGHTS: Vector4 = Vector4(1.0, 6.0, 34.0, 44.0)
## It turns once in so many days.
const TURN_DAYS: float = 13.0

## Where the moon stands before it, in half widths of the sun. Far away on any other day.
var moon_at: Vector2 = Vector2(99.0, 0.0)
## How much of it is hidden, from 0 to 1.
var covered: float = 0.0
## 1 while all of it is.
var total: float = 0.0
var green: float = 0.0
var dogs: float = 0.0


## `height` and `compass` say where it stands, in degrees. `skyline` is that of the mountains.
func update(compass: float, height: float, skyline: Skyline) -> void:
	moon_at = moon_before(Climate.nights, Climate.clock)
	covered = hidden(moon_at) * Climate.eclipse_shown
	total = smoothstep(MOON_WIDE - 0.98, MOON_WIDE - 1.06, moon_at.length()) * Climate.eclipse_shown
	var air: WeatherData = Climate.seen_air
	var clear: float = air.sunlight * (1.0 - air.overcast)
	green = 0.0
	if posmod(Climate.nights, FLASH_EVERY) == FLASH_DAY and Climate.clock > 0.5 and Climate.clock < 0.65:
		var left: float = over_ridge(compass, height, skyline)
		green = smoothstep(FLASH_AT.x, FLASH_AT.y, left) * smoothstep(FLASH_ENDS - 0.12, FLASH_ENDS, left) * smoothstep(0.6, 0.9, clear)
	dogs = smoothstep(DOGS_SNOW.x, DOGS_SNOW.y, Climate.snow_cover) * smoothstep(0.55, 0.9, clear) * (1.0 - covered)
	dogs *= smoothstep(DOGS_HEIGHTS.x, DOGS_HEIGHTS.y, height) * smoothstep(DOGS_HEIGHTS.w, DOGS_HEIGHTS.z, height)


## Tells the Codex, and with it everybody who has something to say about it.
func announce(visible: bool) -> void:
	Codex.set_state(ECLIPSED, visible and covered > 0.6)
	Codex.set_state(GREEN, visible and green > 0.4)
	Codex.set_state(DOGS, visible and dogs > 0.4)


## The way to a place on its face (-1 to 1 across and up), for somebody who sees it in `direction`.
func way_to(place: Vector2, direction: Vector3) -> Vector3:
	var side: Vector3 = direction.cross(Vector3.UP).normalized()
	return (direction + (side * place.x + side.cross(direction) * place.y) * SIZE).normalized()


## How far it has turned since the first day, in radians.
static func turned() -> float:
	return fposmod((float(Climate.nights) + Climate.clock) / TURN_DAYS, 1.0) * TAU


static func has_eclipse(day: int) -> bool:
	return posmod(day, ECLIPSE_EVERY) == ECLIPSE_DAY


static func moon_before(day: int, clock: float) -> Vector2:
	if not has_eclipse(day) or clock < ECLIPSE_HOURS.x or clock > ECLIPSE_HOURS.y:
		return Vector2(99.0, 0.0)
	var along: float = remap(clock, ECLIPSE_HOURS.x, ECLIPSE_HOURS.y, 1.0, -1.0)
	return Vector2(signf(along) * pow(absf(along), LINGERS) * COMES_FROM, MISSES + 0.10 * along)


## The part of its face behind a moon that stands there.
static func hidden(moon: Vector2) -> float:
	var apart: float = moon.length()
	if apart >= 1.0 + MOON_WIDE:
		return 0.0
	if apart <= MOON_WIDE - 1.0:
		return 1.0
	var mine: float = acos(clampf((apart * apart + 1.0 - MOON_WIDE * MOON_WIDE) / (2.0 * apart), -1.0, 1.0))
	var its: float = acos(clampf((apart * apart + MOON_WIDE * MOON_WIDE - 1.0) / (2.0 * apart * MOON_WIDE), -1.0, 1.0))
	var lens: float = mine - sin(2.0 * mine) * 0.5 + MOON_WIDE * MOON_WIDE * (its - sin(2.0 * its) * 0.5)
	return clampf(lens / PI, 0.0, 1.0)


## How dark the day gets with so much of it hidden. Eyes make up for most of it, until nearly the end.
static func darkness(hidden_part: float) -> float:
	return smoothstep(0.80, 1.0, hidden_part)


## How much of it still stands over the mountains, in degrees: the highest point of its rim over the land right there.
static func over_ridge(compass: float, height: float, skyline: Skyline) -> float:
	var half: float = rad_to_deg(SIZE)
	var most: float = -INF
	for step: int in 13:
		var way: float = PI * float(step) / 12.0
		var at: Vector2 = Vector2(compass + cos(way) * half, height + sin(way) * half)
		most = maxf(most, at.y - rad_to_deg(skyline.at(deg_to_rad(at.x))))
	return most


## The next day from `day` on that has a place in the turn of `every`. For the debug menu.
static func next_day(every: int, which: int, day: int) -> int:
	while posmod(day, every) != which:
		day += 1
	return day
