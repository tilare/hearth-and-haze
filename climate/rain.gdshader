shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// Rain: thin streaks along the way they fall, clear in the middle, that take their light from the sky.
// Nothing falls under the balcony roof or inside the tower: every point checks for itself.
#include "res://climate/around_eyes.gdshaderinc"
#include "res://climate/shelter.gdshaderinc"

uniform vec4 tint : source_color = vec4(1.0);
/// Fades out between these distances, so that nothing flies through the eyes.
uniform float fade_near = 0.5;
uniform float fade_far = 1.8;
/// Width of a drop and length of its streak, in meters.
uniform vec2 drop = vec2(0.0045, 0.62);

/// 1 for what drips from the edge of the roof itself.
uniform float from_roof = 0.0;

varying vec3 place;
varying float edge;

void vertex() {
	float faint;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, faint);
	vec3 middle = model[3].xyz;
	vec3 fall = normalize(model[1].xyz);
	vec3 toward = CAMERA_POSITION_WORLD - middle;
	float far = length(toward);
	// Never thinner than a pixel, or it would flicker; fainter instead.
	float pixel = far * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);
	float wide = max(drop.x, pixel * 1.3);
	edge = faint * mix(0.35, 1.0, clamp(drop.x / wide, 0.0, 1.0));
	place = middle + normalize(cross(fall, toward)) * VERTEX.x * wide + fall * VERTEX.y * drop.y * length(model[1].xyz);
	VERTEX = place;
	MODELVIEW_MATRIX = VIEW_MATRIX;
}

void fragment() {
	if ((from_roof < 0.5 && under_balcony_roof(place)) || in_tower(place)) {
		discard;
	}
	float across = abs(UV.x * 2.0 - 1.0);
	// Bright along both sides, as light goes around a drop, and thinning out behind.
	float body = smoothstep(1.0, 0.55, across) * mix(0.62, 1.0, smoothstep(0.1, 0.75, across));
	float along = smoothstep(0.0, 0.7, UV.y) * smoothstep(1.0, 0.94, UV.y);
	ALBEDO = tint.rgb;
	ALPHA = tint.a * body * along * edge * COLOR.a * smoothstep(fade_near, fade_far, length(VERTEX));
}
