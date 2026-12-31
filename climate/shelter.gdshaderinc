// What the balcony roof keeps dry.
/// The roof, a cone: middle of the eave circle, its radius, and both heights.
const vec2 BALCONY = vec2(0.0, -5.9);
const float EAVE_RADIUS = 3.5;
const float EAVE_HEIGHT = 2.75;
const float PEAK_HEIGHT = 4.05;

bool under_balcony_roof(vec3 place) {
	float out_from_middle = length(place.xz - BALCONY) / EAVE_RADIUS;
	return out_from_middle < 1.0 && place.y < mix(PEAK_HEIGHT, EAVE_HEIGHT, out_from_middle);
}
