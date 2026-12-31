shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// The shadow of somebody down in the valley: dark at the feet, longer and softer where the sun stands low. They are
// too far away for real ones. village/folk_shade.gd lays them down.
#include "res://trips/reality.gdshaderinc"
#include "res://room/land.gdshaderinc"

varying vec3 stands;
varying float strong;

void vertex() {
	stands = MODEL_MATRIX[3].xyz;
	strong = INSTANCE_CUSTOM.r;
	// A little closer to the eye than the ground, or that would cut into it.
	vec3 seen = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(seen * (1.0 - 0.35 / max(length(seen), 1.0)), 1.0);
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float along = UV.y;
	float wide = mix(0.62, 0.95, along);
	float soft = 1.0 - smoothstep(mix(0.45, 0.05, along), 1.0, length(vec2(p.x / wide, p.y)));
	// Whoever stands in the shade throws none, but still stands on the ground.
	float lit = smoothstep(0.75, 1.0, dot(land_light(stands + vec3(0.0, 0.5, 0.0)), vec3(0.3333)));
	float feet = 1.0 - smoothstep(0.0, 0.34, length(vec2(p.x * 0.8, p.y + 0.72)));
	float dark = max(soft * strong * lit * (1.0 - 0.55 * along), feet * 0.45);
	ALBEDO = mix(vec3(1.0), land_shade.rgb * 0.9, clamp(dark, 0.0, 1.0));
}
