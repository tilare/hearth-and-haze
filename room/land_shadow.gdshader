shader_type canvas_item;
render_mode blend_disabled, unshaded;
// For every place of the land, the height up to which it lies in shadow, for room/land.gdshaderinc. Walks from
// there toward the light and remembers whatever stands up into it. Green is the ground itself, for the mist.

/// Tops of ground, trees and houses, in meters above the valley floor.
uniform sampler2D tops : filter_linear, repeat_disable;
/// Toward the light, on the map, and how much it climbs per meter.
uniform vec2 toward = vec2(0.0, -1.0);
uniform float climb = 0.5;
uniform float half_width = 420.0;
/// Steps grow with the size of the map. Nothing on it stands higher above its neighbors than `tallest`.
uniform float stride = 1.0;
uniform float tallest = 45.0;
uniform bool with_tower = true;
const int STEPS = 84;
const float REACH = 300.0;
/// The tower stands in the middle: how wide, and how high from the floor of the valley.
const float TOWER = 7.0;
const float TOWER_TOP = 78.0;

void fragment() {
	vec2 here = (UV - 0.5) * 2.0 * half_width;
	float highest = -50.0;
	float far = 0.9 * stride;
	for (int i = 0; i < STEPS; i++) {
		vec2 at = here + toward * far;
		highest = max(highest, texture(tops, at / (2.0 * half_width) + 0.5).r - far * climb);
		far += 0.62 * stride + far * 0.045;
		if (far > REACH * stride || far * climb > tallest) {
			break;
		}
	}
	float along = dot(-here, toward);
	float beside = length(here + toward * along);
	if (with_tower && along > 0.0) {
		float roof = TOWER_TOP - max(along - 4.0, 0.0) * climb;
		highest = max(highest, mix(roof, -50.0, smoothstep(TOWER * 0.8, TOWER + along * 0.012, beside)));
	}
	COLOR = vec4(highest, texture(tops, UV).g, 0.0, 1.0);
}
