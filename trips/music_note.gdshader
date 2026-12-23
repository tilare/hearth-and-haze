shader_type spatial;
render_mode depth_prepass_alpha, shadows_disabled;
// A note that floats out of the record player's horn: colored glass with light in it. Its color
// runs slowly through the jewel tones of the trip; at the end it goes up in sparks.
instance uniform float hue = 0.0;
instance uniform float left = 1.0;
instance uniform float hop = 0.0;

varying vec3 rest;

vec3 jewel(float t) {
	return vec3(0.56, 0.42, 0.55) + vec3(0.44, 0.34, 0.42) * cos(TAU * (t + vec3(0.02, 0.42, 0.62)));
}

float grain(vec3 p) {
	p = fract(floor(p) * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	rest = VERTEX;
}

void fragment() {
	float facing = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - facing, 2.2);
	vec3 color = jewel(hue + TIME * 0.035 + rest.y * 1.4);
	color = mix(vec3(dot(color, vec3(0.33))), color, 1.35);
	float gone = grain(rest * 190.0 + hue * 40.0);
	float edge = smoothstep(left - 0.12, left, gone) * step(left, 0.999);
	ALBEDO = color * 0.75;
	ROUGHNESS = 0.22;
	SPECULAR = 0.6;
	EMISSION = color * (0.42 + 0.35 * hop) + mix(color, vec3(1.0, 0.95, 0.85), 0.5) * rim * 0.9 + vec3(1.0, 0.85, 0.6) * edge * 1.5;
	// Never large in one's face.
	float room = smoothstep(0.25, 0.7, -VERTEX.z);
	ALPHA = (1.0 - step(left, gone)) * room;
}
