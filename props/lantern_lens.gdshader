shader_type spatial;
// The glass the magic lantern shines through: thick and round, dark while it is out, and full of
// the light of the film while it runs. The lamp sits deep behind it.

uniform vec3 tint : source_color = vec3(1.0, 0.86, 0.62);
uniform float strength : hint_range(0.0, 1.0) = 0.0;
const float RADIUS = 0.049;

varying vec3 inward;

void vertex() {
	inward = VERTEX;
}

void fragment() {
	// Where the way through the glass meets the lamp, a little behind it.
	float out_there = length((inward.xy - vec2(0.0, 2.05)) / RADIUS);
	vec3 bent = refract(-VIEW, NORMAL, 0.66);
	vec2 behind = bent.xy / max(-bent.z, 0.2);
	float face = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float core = exp(-dot(behind, behind) * 9.0);
	float rings = 0.5 + 0.5 * sin(out_there * 21.0);
	float flicker = 0.93 + 0.05 * sin(TIME * 13.0 + sin(TIME * 5.3) * 2.0) + 0.02 * sin(TIME * 41.0);
	vec3 amber = mix(vec3(1.0, 0.24, 0.03), tint, 0.30);
	vec3 light = amber * (2.2 + 2.4 * rings * smoothstep(0.35, 0.95, out_there)) + mix(tint, vec3(1.0, 0.72, 0.36), 0.35) * core * 9.0;
	light *= smoothstep(1.02, 0.80, out_there) * 0.85 + 0.15;
	ALBEDO = vec3(0.020, 0.030, 0.045);
	ROUGHNESS = 0.04;
	SPECULAR = 0.7;
	CLEARCOAT = 1.0;
	CLEARCOAT_ROUGHNESS = 0.03;
	EMISSION = light * strength * flicker + vec3(0.05, 0.10, 0.13) * pow(1.0 - face, 2.0) * 0.5;
}
