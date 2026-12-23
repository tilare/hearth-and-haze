shader_type spatial;
render_mode unshaded, fog_disabled;
// A glass ball full of slow mist, which parts to show a scene.

uniform sampler2D scene : source_color, filter_linear;
uniform float clarity : hint_range(0.0, 1.0) = 0.0;
uniform vec3 mist_dark : source_color = vec3(0.10, 0.09, 0.27);
uniform vec3 mist_light : source_color = vec3(0.45, 0.38, 0.95);

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	// Position on the disc of the ball, as seen by whoever is looking.
	vec3 normal = normalize(NORMAL);
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), VIEW));
	vec2 face = vec2(dot(normal, right), dot(normal, cross(VIEW, right)));
	float edge = length(face);

	float spin = TIME * 0.12 + (1.0 - edge) * 2.4;
	vec2 swirl = mat2(vec2(cos(spin), sin(spin)), vec2(-sin(spin), cos(spin))) * face;
	float mist = noise(swirl * 2.6 + TIME * 0.08) * 0.65 + noise(swirl * 6.0 - TIME * 0.11) * 0.35;
	vec3 fog = mix(mist_dark, mist_light, smoothstep(0.25, 0.85, mist)) * 0.95;

	// The middle bulges like a lens.
	vec2 uv = face * (0.80 + 0.20 * edge * edge) * 0.5;
	vec3 view = texture(scene, vec2(0.5 + uv.x, 0.5 - uv.y)).rgb;
	float open = smoothstep(0.0, 0.35, clarity * 1.45 - edge * 0.75 - mist * 0.35);
	vec3 color = mix(fog, view, open * (1.0 - smoothstep(0.86, 0.99, edge)));

	float rim = pow(edge, 5.0);
	color += mist_light * rim * 0.55;
	// Two soft window glints.
	color += vec3(1.0, 0.95, 0.9) * 0.55 * smoothstep(0.13, 0.05, length((face - vec2(-0.45, 0.5)) * vec2(1.0, 1.5)));
	color += vec3(0.9, 0.85, 1.0) * 0.18 * smoothstep(0.10, 0.03, length(face - vec2(0.5, -0.52)));
	ALBEDO = color;
}
