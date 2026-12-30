shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
// Lamplight that comes out of the magic lantern where it should not: slits, hood and side windows.

uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.62);
uniform float strength : hint_range(0.0, 1.0) = 0.0;

varying vec3 place;

void vertex() {
	place = VERTEX;
}

void fragment() {
	float waver = 0.88 + 0.12 * sin(TIME * 9.0 + place.x * 60.0 + sin(TIME * 4.1) * 2.0);
	vec3 warm = mix(vec3(1.0, 0.22, 0.02), tint, 0.18);
	ALBEDO = mix(vec3(0.030, 0.018, 0.014), warm * 5.0 * waver, strength);
}
