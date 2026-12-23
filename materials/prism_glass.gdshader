shader_type spatial;
// A cut prism: its faces stay flat and crisp, because that is what a prism is. Every face shows
// other colors, and they wander as one walks past.

void fragment() {
	vec3 face = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = face * sign(dot(face, VIEW));
	float side = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 world = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	vec3 place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float hue = dot(place, vec3(11.0, 23.0, 17.0)) + dot(world, vec3(0.7, 0.4, 0.55)) + side * 1.3 + dot(VIEW, vec3(0.9, 0.5, 0.0));
	vec3 rainbow = 0.5 + 0.5 * cos(6.283 * (hue + vec3(0.0, 0.33, 0.67)));
	ALBEDO = mix(vec3(0.78, 0.86, 0.94), rainbow, 0.40);
	EMISSION = rainbow * (0.10 + 0.20 * side * side);
	ROUGHNESS = 0.05;
	SPECULAR = 0.8;
	ALPHA = mix(0.30, 0.90, side);
}
