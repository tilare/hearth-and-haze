shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled, depth_draw_never, fog_disabled;
// The rainbow after the rain: a bow before the mountains, with a fainter one around it whose colors are reversed.

uniform float amount : hint_range(0.0, 1.0) = 0.0;
/// Light of the hour.
uniform vec3 light : source_color = vec3(1.0);

varying vec2 off;

/// Red outside to violet inside, 0 to 1.
vec3 colors(float t) {
	vec3 c = vec3(smoothstep(0.62, 0.78, t) + 0.45 * smoothstep(0.16, 0.0, t), 1.0 - smoothstep(0.24, 0.36, abs(t - 0.54)), 1.0 - smoothstep(0.30, 0.50, t));
	return mix(vec3(dot(c, vec3(0.33))), c, 0.86);
}

float band(float t) {
	return smoothstep(0.0, 0.18, t) * smoothstep(1.0, 0.86, t);
}

void vertex() {
	off = VERTEX.xy;
}

void fragment() {
	// The mesh is 2 across, the bow stands at .80 of that and the second at .97.
	float r = length(off);
	float t = (r - 0.755) / 0.075;
	float u = (r - 0.925) / 0.060;
	vec3 color = colors(clamp(t, 0.0, 1.0)) * band(t) + colors(clamp(1.0 - u, 0.0, 1.0)) * band(u) * 0.22;
	// Inside the bow the air is brighter.
	color += vec3(0.10) * smoothstep(0.35, 0.76, r) * smoothstep(0.78, 0.755, r);
	float feet = smoothstep(-0.08, 0.22, off.y);
	ALBEDO = color * light * amount * feet * 0.34;
}
