shader_type spatial;
render_mode cull_disabled, specular_disabled;
// One sheet of the self-turning book. The mesh is flat, from the spine (x = 0) to the edge (1);
// `turn` takes it from the right half (0) to the left one (1), lifted by its lower corner, and
// it always comes to rest on the pages below.

#include "res://trips/reality.gdshaderinc"

/// Two pages side by side each: the front shows the right one, the back the left one.
uniform sampler2D front : source_color, filter_linear, repeat_disable, hint_default_transparent;
uniform sampler2D back : source_color, filter_linear, repeat_disable, hint_default_transparent;
/// Pages that nobody was meant to read yet.
uniform bool front_scrawled = false;
uniform bool back_scrawled = false;
uniform float turn : hint_range(0.0, 1.0) = 0.0;
/// Above the pages, in meters.
uniform float lift = 0.0004;
uniform vec2 page_size = vec2(0.2125, 0.304);
uniform vec3 paper : source_color = vec3(0.80, 0.70, 0.53);
uniform vec3 aged : source_color = vec3(0.58, 0.42, 0.25);
uniform vec3 ink : source_color = vec3(0.20, 0.12, 0.17);
/// Keeps the text readable at night.
uniform float glow = 0.10;

/// How far the hinge trails behind the corner that is pulled.
const float LAG = 0.55;
const int STEPS = 10;

varying vec2 place;
varying vec3 upward;

/// How high the pages stand, so far from the spine: h() in dev/props36/make_lectern.py.
float stack(float x) {
	return 0.027 + 0.044 * smoothstep(0.0, 0.045, x) * (1.0 - 0.42 * smoothstep(0.05, 0.215, x));
}

vec3 bend(vec2 at) {
	vec2 way = vec2(0.0);
	float part = at.x / float(STEPS);
	for (int i = 0; i < STEPS; i++) {
		float along = (float(i) + 0.5) * part;
		float ahead = along * (0.65 + 0.35 * at.y);
		float angle = PI * smoothstep(0.0, 1.0, turn * (1.0 + LAG) - LAG * (1.0 - ahead));
		way += vec2(cos(angle), sin(angle)) * part * page_size.x;
	}
	return vec3(way.x, stack(abs(way.x)) + lift + way.y, (at.y - 0.5) * page_size.y);
}

float scrawl(vec2 uv) {
	float row = uv.y * 21.0;
	float number = floor(row);
	float wide = 0.80 - 0.45 * step(0.8, trip_hash(vec3(number, 3.0, 1.0)));
	float height = 0.5 + 0.22 * sin(uv.x * 190.0 + number * 5.0) * sin(uv.x * 71.0 + number);
	float word = step(0.24, trip_noise(vec3(uv.x * 17.0, number * 3.7, 0.0)));
	return smoothstep(0.20, 0.06, abs(fract(row) - height)) * word * step(0.13, uv.x) * step(uv.x, wide + 0.07)
			* step(1.5, row) * step(row, 19.0);
}

/// From far away a line of text is smaller than a pixel, and would flicker.
vec4 smooth_ink(sampler2D page, vec2 uv) {
	vec2 wide = fwidth(uv);
	if (max(wide.x, wide.y) * 1536.0 < 1.5) {
		return textureLod(page, uv, 0.0);
	}
	vec4 sum = vec4(0.0);
	for (int x = 0; x < 4; x++) {
		for (int y = 0; y < 4; y++) {
			sum += textureLod(page, uv + (vec2(float(x), float(y)) - 1.5) * 0.25 * wide, 0.0);
		}
	}
	return sum / 16.0;
}

void vertex() {
	place = UV;
	vec3 along = bend(vec2(min(UV.x + 0.01, 1.0), UV.y)) - bend(vec2(max(UV.x - 0.01, 0.0), UV.y));
	vec3 down = bend(vec2(UV.x, min(UV.y + 0.01, 1.0))) - bend(vec2(UV.x, max(UV.y - 0.01, 0.0)));
	VERTEX = bend(UV);
	NORMAL = normalize(cross(down, along));
	upward = MODELVIEW_NORMAL_MATRIX * NORMAL;
	if (trip_breathing > 0.0) {
		vec3 shift = trip_breath((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(shift, 0.0)).xyz;
	}
}

void fragment() {
	vec3 normal = normalize(upward);
	bool is_front = dot(normal, VIEW) > 0.0;
	NORMAL = is_front ? normal : -normal;
	vec2 uv = vec2(is_front ? place.x : 1.0 - place.x, place.y);
	vec2 spread = vec2(uv.x * 0.5 + (is_front ? 0.5 : 0.0), uv.y);
	vec4 written = is_front ? smooth_ink(front, spread) : smooth_ink(back, spread);
	if (is_front ? front_scrawled : back_scrawled) {
		written = vec4(ink, 1.0) * scrawl(uv) * 0.75;
	}
	float stain = trip_noise(vec3(uv * vec2(5.0, 7.0), 1.0)) * 0.6 + trip_noise(vec3(uv * 23.0, 2.0)) * 0.4;
	vec2 border = min(uv, 1.0 - uv);
	float wear = smoothstep(0.08, 0.0, min(border.x, border.y) + stain * 0.05);
	vec3 color = mix(paper, aged, clamp(wear * 0.6 + (stain - 0.4) * 0.25, 0.0, 1.0));
	// The gutter is always in shadow.
	color *= mix(0.5, 1.0, smoothstep(0.0, 0.13, place.x));
	ALBEDO = max(color * (1.0 - written.a) + written.rgb, vec3(0.0));
	ROUGHNESS = 1.0;
	EMISSION = ALBEDO * glow;
}
