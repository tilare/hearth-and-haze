shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, shadows_disabled, fog_disabled;
// On Bliss Bombs whatever is in the hand is warm: light that comes from where the fingers are and
// runs along every edge. It lies over the thing itself, which stays as it is. See trips/warmth.gd.

uniform float strength : hint_range(0.0, 1.0) = 0.0;
/// From the cozy amber between waves to the rose in them.
uniform float wave : hint_range(0.0, 1.0) = 0.0;
/// Where it is touched, and how far the light reaches from there, in meters of the world.
uniform vec3 touch = vec3(0.0);
uniform float reach = 0.2;

varying vec3 place;

void vertex() {
	place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float near = exp(-pow(distance(place, touch) / reach, 2.0));
	float edge = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.8);
	float slow = 0.88 + 0.12 * sin(TIME * 0.9 + (place.y + place.x) / reach * 1.6);
	vec3 amber = vec3(1.0, 0.50, 0.16);
	vec3 rose = vec3(1.0, 0.24, 0.36);
	vec3 color = mix(amber, rose, clamp(0.25 * (1.0 - near) + 0.65 * wave * (0.4 + 0.6 * edge), 0.0, 1.0));
	ALBEDO = color * strength * slow * (near * near * 0.045 + edge * (0.05 + 1.15 * near));
}
