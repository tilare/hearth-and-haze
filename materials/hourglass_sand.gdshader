shader_type spatial;
render_mode cull_disabled;
// Sand in the hourglass. The mesh is a wall and a top; the shader fits both to the curve of
// the glass (as in bulb() in dev/props33/make.py) and to how much sand there is.

uniform vec3 albedo : source_color = vec3(0.85, 0.58, 0.25);
uniform vec3 emission : source_color = vec3(1.0, 0.78, 0.42);
uniform float emission_energy = 0.40;
/// Height of the sand at the glass, in meters.
instance uniform float level = 0.1;
/// 0 above the waist: it runs out through a hollow. 1 below: it piles up. 2 is the stream.
instance uniform float kind = 0.0;
/// How deep the hollow or how high the pile is.
instance uniform float peak = 0.04;

const float HALF = 0.262;
const float CLEARANCE = 0.0022;

varying vec3 place;

float bulb(float y) {
	float t = clamp(abs(y) / HALF, 0.0, 1.0);
	return 0.0125 + 0.1 * pow(max(sin(PI * pow(t, 1.15) * 0.8), 0.0), 1.3);
}

/// Radius of the glass at a height above the lowest sand.
float wall(float up) {
	return max((kind < 0.5 ? bulb(up) : bulb(HALF - up)) - CLEARANCE, 0.001);
}

vec3 grain(vec3 p) {
	p = fract(p * vec3(443.897, 441.423, 437.195));
	p += dot(p, p.yzx + 19.19);
	return fract((p.xxy + p.yzz) * p.zyx);
}

vec3 sand(float along, float is_top, vec2 around) {
	if (kind > 1.5) {
		return vec3(around.x, 0.0, around.y);
	}
	if (is_top < 0.5) {
		float up = along * level;
		return vec3(around * wall(up), up).xzy;
	}
	float slope = kind < 0.5 ? -peak * (1.0 - along) : peak * (1.0 - along);
	// Nothing is sharp in loose sand.
	slope *= 1.0 - 0.18 * exp(-along * 9.0);
	float up = max(level + slope, 0.0);
	return vec3(around * min(wall(level) * along, wall(up)), up).xzy;
}

void vertex() {
	if (kind < 1.5) {
		vec2 around = normalize(VERTEX.xz + vec2(1e-7));
		VERTEX = sand(UV.x, UV.y, around);
		if (UV.y > 0.5) {
			float lean = (kind < 0.5 ? -1.0 : 1.0) * peak / max(wall(level), 0.01);
			NORMAL = normalize(vec3(around.x * lean, 1.0, around.y * lean));
		} else {
			NORMAL = vec3(around.x, 0.0, around.y);
		}
	} else {
		// A thread of falling grains, never quite the same.
		VERTEX.xz *= 0.8 + 0.35 * sin(VERTEX.y * 23.0 + TIME * 31.0) * sin(VERTEX.y * 9.0 + TIME * 17.0);
	}
	place = VERTEX;
}

void fragment() {
	vec3 cell = floor((place + (kind > 1.5 ? vec3(0.0, TIME * 0.9, 0.0) : vec3(0.0))) * 900.0);
	vec3 seed = grain(cell * 0.0137);
	// Single grains are lost from further away.
	float near = 1.0 - smoothstep(0.7, 2.0, length(VERTEX));
	ALBEDO = albedo * (1.0 + (seed.x - 0.5) * 0.5 * near);
	ROUGHNESS = 0.8;
	EMISSION = emission * emission_energy * (1.0 + (seed.y - 0.5) * 0.4 * near);
	EMISSION += emission * step(0.985, seed.z) * near * (0.5 + 0.5 * sin(TIME * 2.0 + seed.y * 40.0)) * 1.2;
}
