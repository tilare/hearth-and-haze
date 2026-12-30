shader_type spatial;
render_mode ambient_light_disabled;
// Inside the wall and under the floor: only lit by whatever lamps there are, and never snowed on.
#include "res://trips/reality.gdshaderinc"

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Clay with pebbles and old layers in it.
	float layer = trip_noise(vec3(place.xz * 5.0, place.y * 46.0));
	float lump = trip_noise(place * 34.0);
	float grain = trip_noise(place * 150.0);
	float pebble = smoothstep(0.72, 0.80, trip_noise(place * 80.0 + 9.0));
	vec3 clay = max(COLOR.rgb, vec3(0.0)) * vec3(0.30, 0.225, 0.20) * (0.45 + 0.65 * layer + 0.35 * lump) * (0.8 + 0.4 * grain);
	ALBEDO = mix(clay, clay * vec3(1.35, 1.4, 1.5) + 0.01, pebble * 0.6);
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
	// The mouths up by the high shelf go away on Star Tincture, like the wall around them.
	if (trip_cosmos > 0.0 && place.y > mix(11.6, 2.25, TRIP_OPENED) + (trip_noise(vec3(place.x, TIME * 0.04, place.z) * 1.6) - 0.5) * 1.5) {
		discard;
	}
}
