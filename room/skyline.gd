class_name Skyline
extends RefCounted
## How high the mountains stand along the horizon, seen from the balcony, as a texture for the rays of the sun
## (climate/sun.gdshaderinc). Measured once at the start from the map of their heights.

## Half the piece of the horizon it covers, in radians around north. Also in climate/sun.gdshaderinc.
const HALF: float = 1.2
const COLUMNS: int = 256
const EYE: Vector3 = Vector3(0.0, 1.7, -8.4)
## From where to where one looks for them, and in what steps, in meters.
const NEAR: float = 200.0
const FAR: float = 1300.0
const STRIDE: float = 7.0
## The floor of the valley, which heights are counted from.
const FLOOR: float = -70.0


static func texture(tops: Image) -> ImageTexture:
	var line: Image = Image.create_empty(COLUMNS, 1, false, Image.FORMAT_RF)
	for column: int in COLUMNS:
		var compass: float = lerpf(-HALF, HALF, (float(column) + 0.5) / float(COLUMNS))
		line.set_pixel(column, 0, Color(height(tops, compass), 0.0, 0.0))
	return ImageTexture.create_from_image(line)


## Height of the land above the horizon in this direction, in radians.
static func height(tops: Image, compass: float) -> float:
	var way: Vector2 = Vector2(sin(compass), -cos(compass))
	var steepest: float = -1.0
	var far: float = NEAR
	while far < FAR:
		var at: Vector2 = (Vector2(EYE.x, EYE.z) + way * far) / (2.0 * LandShadow.RANGE_HALF) + Vector2(0.5, 0.5)
		var pixel: Vector2i = Vector2i(at * float(tops.get_width()))
		if Rect2i(Vector2i.ZERO, tops.get_size()).has_point(pixel):
			steepest = maxf(steepest, (tops.get_pixelv(pixel).r + FLOOR - EYE.y) / far)
		far += STRIDE
	return atan(steepest)
