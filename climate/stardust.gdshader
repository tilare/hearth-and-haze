shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, blend_add, fog_disabled;
// What falls on Star Tincture instead of rain: sparks of stars that take their time. On all sides
// of the tower, like any weather, but not under the dome over the tub.
#include "res://climate/around_eyes.gdshaderinc"

uniform float fade_near = 0.35;
uniform float fade_far = 1.4;

varying float faint;
varying float number;

void vertex() {
	// Only what never changes: the age (y of the custom data) does, and sway, color and twinkle all follow this.
	number = fract(float(INSTANCE_ID) * 0.618034);
	float edge;
	mat4 model = beside_eyes(MODEL_MATRIX, CAMERA_POSITION_WORLD, edge);
	vec3 middle = model[3].xyz;
	// It sways like something that weighs nothing.
	middle.x += sin(TIME * 0.5 + number * 40.0) * 0.12;
	middle.z += cos(TIME * 0.43 + number * 57.0) * 0.12;
	vec4 seen = VIEW_MATRIX * vec4(middle, 1.0);
	// Never smaller than about a pixel, or it would flicker.
	float size = max(length(model[0].xyz), -seen.z * 0.0022);
	seen.xy += VERTEX.xy * size;
	MODELVIEW_MATRIX = mat4(1.0);
	VERTEX = seen.xyz;
	faint = in_tower(middle) ? 0.0 : edge * smoothstep(fade_near, fade_far, -seen.z);
	faint *= 0.55 + 0.45 * sin(TIME * (0.8 + number) + number * 90.0);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float far = length(p);
	// A soft point with four thin rays.
	float rays = exp(-abs(p.x) * 16.0) * exp(-abs(p.y) * 3.5) + exp(-abs(p.y) * 16.0) * exp(-abs(p.x) * 3.5);
	float light = exp(-far * far * 26.0) * 1.4 + rays * 0.55;
	light *= smoothstep(1.0, 0.6, far);
	vec3 color = mix(vec3(0.62, 0.72, 1.0), vec3(1.0, 0.74, 0.52), step(0.62, number));
	color = mix(color, vec3(0.95, 0.52, 0.90), step(0.86, number));
	ALBEDO = color * light * 2.4;
	ALPHA = faint * COLOR.a;
}
