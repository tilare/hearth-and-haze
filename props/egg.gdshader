shader_type spatial;
// The shell of the egg: scales in rows, and now and then a light behind them with
// something curled up in it.

uniform vec3 shell_dark : source_color = vec3(0.055, 0.105, 0.150);
uniform vec3 shell_pale : source_color = vec3(0.200, 0.330, 0.360);
uniform vec3 speck : source_color = vec3(0.850, 0.610, 0.260);
uniform vec3 ember : source_color = vec3(1.0, 0.36, 0.08);
/// How strongly it glows, from 0 to 1.
uniform float glow : hint_range(0.0, 1.0) = 0.0;
/// Where whatever is inside has turned to.
uniform float stir = 0.0;
uniform float tall = 0.40;
#include "res://trips/reality.gdshaderinc"

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	float up = local.y / tall;
	float around = atan(local.z, local.x) / TAU;
	// Overlapping scales, smaller toward both ends.
	float rows = 13.0;
	float here = up * rows;
	float best = 0.0;
	float edge = 1.0;
	float seed = 0.0;
	for (int i = 1; i >= 0; i--) {
		float row = floor(here) + float(i);
		vec2 cell = vec2(around * 16.0 + 0.5 * mod(row, 2.0), here - row);
		float column = floor(cell.x);
		vec2 p = vec2(fract(cell.x) - 0.5, cell.y);
		// Each hangs down from its row and ends in a round tip.
		float shape = length(vec2(p.x * 1.05, max(-p.y, 0.0) * 0.62 + max(p.y, 0.0) * 1.4)) / 0.60;
		if (shape < 1.0) {
			best = 1.0;
			edge = shape;
			seed = trip_hash(vec3(mod(column, 16.0), row, 3.0));
			break;
		}
	}
	float rim = smoothstep(0.72, 0.98, edge) * best + (1.0 - best);
	vec3 shell = mix(shell_dark, shell_pale, 0.25 + 0.55 * seed * (1.0 - edge * 0.5));
	shell = mix(shell, shell_dark * 0.45, rim);
	shell = mix(shell, speck, step(0.90, seed) * (1.0 - rim) * 0.8);
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(0.0, 0.35 * (edge - 0.5), 0.0, 0.0)).xyz);
	ALBEDO = shell;
	METALLIC = 0.35;
	ROUGHNESS = mix(0.32, 0.8, rim);

	// Seen against the light, from wherever one stands.
	vec3 facing = normalize(NORMAL);
	float through = pow(max(dot(facing, VIEW), 0.0), 1.4);
	vec3 toward = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), toward));
	vec3 off = (MODEL_MATRIX * vec4(local - vec3(0.0, tall * 0.46, 0.0), 0.0)).xyz;
	vec2 p = vec2(dot(off, right), dot(off, cross(toward, right))) / (tall * 0.5);
	float c = cos(stir);
	float s = sin(stir);
	p = vec2(c * p.x - s * p.y, s * p.x + c * p.y);
	// A back, a tail around it, and a head tucked in.
	float a = atan(p.y, p.x);
	float r = length(p);
	float spiral = abs(r - (0.17 + 0.055 * (a + PI))) - 0.10 * (1.0 - 0.12 * (a + PI));
	float body = min(spiral, length(p - vec2(-0.10, 0.03)) - 0.13);
	float shadow = smoothstep(-0.03, 0.05, body);
	float pulse = glow * (0.9 + 0.1 * sin(TIME * 3.0));
	vec3 inner = ember * through * mix(0.10, 1.0, shadow) * (1.0 - 0.45 * rim);
	EMISSION = (inner * 1.0 + ember * rim * best * 0.8 * through) * pulse;
	RIM = 0.2;
}
