shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// The fishing line: a ribbon that always faces the camera and never gets thinner than a hair on
// screen. The mesh runs from UV.x = 0 at the rod to 1 at the end. It bends through three points.

uniform vec3 from;
uniform vec3 middle;
uniform vec3 to;
uniform vec3 sway;
uniform vec3 color : source_color = vec3(0.86, 0.80, 0.68);
/// Trembles while something is on the other end.
uniform float tremble = 0.0;

vec3 along(float t, float seconds) {
	vec3 p = mix(mix(from, middle, t), mix(middle, to, t), t);
	float loose = t * (1.0 - t) * 4.0;
	p += sway * loose * (1.0 + 0.4 * sin(seconds * 0.9 + t * 4.0));
	p.x += sin(seconds * 62.0 + t * 90.0) * 0.012 * tremble * min(loose * 4.0, 1.0);
	return p;
}

void vertex() {
	// More points near the rod, where it can be seen.
	float t = UV.x * UV.x;
	vec3 here = along(t, TIME);
	vec3 ahead = along(min(t + 0.002, 1.0), TIME) - along(max(t - 0.002, 0.0), TIME);
	vec3 toward = CAMERA_POSITION_WORLD - here;
	vec3 side = cross(ahead, toward);
	side = length(side) > 0.00001 ? normalize(side) : vec3(1.0, 0.0, 0.0);
	float width = max(0.0009, length(toward) * 0.00055);
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(here + side * (UV.y - 0.5) * 2.0 * width, 1.0));
}

void fragment() {
	ALBEDO = color * mix(0.75, 0.3, UV.x);
}
