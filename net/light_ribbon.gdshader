shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled, skip_vertex_transform;
// Bands of light from one place to another, turned toward whoever looks. See LightRibbon.

uniform vec3 from;
uniform vec3 to;
/// The size of the wizards.
uniform float thick = 1.0;
uniform float strength = 0.0;

varying float side;

/// Where a band is, that far along. It is bound at both ends and drifts in between.
vec3 way(float along, float band) {
	vec3 line = to - from;
	vec3 across = normalize(cross(line + vec3(0.0001, 0.0, 0.0), vec3(0.0, 1.0, 0.0)));
	float loose = sin(along * PI);
	float turn = band * TAU + TIME * 0.55 + along * 4.2;
	float reach = (0.055 + 0.045 * sin(band * 31.0 + TIME * 0.37)) * thick;
	vec3 at = from + line * along;
	at += (across * sin(turn) + vec3(0.0, 1.0, 0.0) * cos(turn * 1.13 + band * 5.0)) * reach * loose;
	return at + vec3(0.0, 0.05 * thick * loose, 0.0);
}

void vertex() {
	float band = UV2.x;
	vec3 at = way(UV.x, band);
	vec3 ahead = normalize(way(UV.x + 0.02, band) - way(UV.x - 0.02, band));
	vec3 out_of = normalize(CAMERA_POSITION_WORLD - at);
	vec3 across = normalize(cross(ahead, out_of));
	side = UV.y * 2.0 - 1.0;
	float wide = thick * (0.019 + 0.013 * sin(band * 17.0 + UV.x * 5.0 - TIME * 0.8));
	at += across * side * wide;
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz;
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	float soft = exp(-side * side * 3.5) - 0.03;
	// Out of one chest and into the other, both ways.
	float ends = smoothstep(0.0, 0.22, UV.x) * (1.0 - smoothstep(0.78, 1.0, UV.x));
	float direction = mod(floor(UV2.x * 4.0 + 0.5), 2.0) * 2.0 - 1.0;
	float flows = 0.45 + 0.55 * pow(0.5 + 0.5 * sin(TAU * (UV.x * 1.4 - direction * TIME * 0.22 + UV2.x)), 2.0);
	// Not across the eyes of whoever stands in it.
	float near = smoothstep(0.25, 0.95, length(VERTEX) / thick);
	vec3 color = mix(vec3(1.0, 0.42, 0.10), vec3(1.0, 0.20, 0.34), 0.5 + 0.5 * sin(UV2.x * TAU + UV.x * 3.0));
	ALBEDO = color * max(soft, 0.0) * ends * flows * near * strength * 1.25;
}
