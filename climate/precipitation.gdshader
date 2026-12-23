shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Rain and snow. Nothing falls under the balcony roof or inside the tower: every point
// checks for itself, so no wind and no low frame rate can carry a drop through.
#include "res://climate/around_eyes.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
/// Fades out between these distances, so nothing flies through the eyes.
uniform float fade_near = 0.5;
uniform float fade_far = 1.8;

/// The balcony roof, a cone: middle of the eave circle, its radius, and both heights.
const vec2 BALCONY = vec2(0.0, -5.9);
const float EAVE_RADIUS = 3.5;
const float EAVE_HEIGHT = 2.75;
const float PEAK_HEIGHT = 4.05;

varying vec3 place;
varying float edge;

void vertex() {
	float faint;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, faint);
	edge = faint;
	MODELVIEW_MATRIX = VIEW_MATRIX * model;
	place = (model * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float out_from_middle = length(place.xz - BALCONY) / EAVE_RADIUS;
	bool under_roof = out_from_middle < 1.0 && place.y < mix(PEAK_HEIGHT, EAVE_HEIGHT, out_from_middle);
	if (under_roof || in_tower(place)) {
		discard;
	}
	ALBEDO = tint.rgb * COLOR.rgb;
	ALPHA = tint.a * COLOR.a * edge * smoothstep(fade_near, fade_far, length(VERTEX));
}
