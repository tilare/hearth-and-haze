shader_type spatial;
// A big wet eye. UV holds the direction from the middle of the pupil; its length is the angle, 1 on the far side.

uniform vec3 white : source_color = vec3(0.96, 0.92, 0.82);
uniform vec3 iris : source_color = vec3(0.86, 0.47, 0.08);
uniform float iris_reach = 0.255;
uniform float pupil_reach = 0.140;
/// Bloodshot, from 0 to 1.
uniform float red = 0.0;
/// A toad's pupils lie down.
uniform float toad = 0.0;
/// The night gets into them as well.
uniform float glow = 0.0;
#include "res://player/wizard/wizard_arriving.gdshaderinc"

void vertex() {
	arriving = 0.0;
	if (arrived < 1.0) {
		arriving = arriving_glow(VERTEX.y);
		VERTEX = arrive_at(VERTEX, TIME);
	}
}

float hash(float n) {
	return fract(sin(n * 91.7) * 4375.5);
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	p.y = -p.y;
	float far = length(p);
	float turn = atan(p.y, p.x);
	float edge = max(fwidth(far), 0.002);
	vec3 color = mix(white, white * vec3(0.93, 0.72, 0.66), smoothstep(0.34, 0.62, far));
	// Veins come from the corners.
	float vein = 0.0;
	for (int i = 0; i < 13; i++) {
		float at = float(i) * 0.483 + hash(float(i)) * 0.35 - PI;
		float bend = sin(far * 26.0 + float(i) * 2.0) * 0.05;
		vein = max(vein, 1.0 - smoothstep(0.0, 0.016, abs(atan(sin(turn - at - bend), cos(turn - at - bend))) * far));
	}
	// So little of the white shows around the iris that it has to be red right up to it.
	color = mix(color, vec3(0.55, 0.008, 0.015), red * (0.88 + 0.06 * smoothstep(0.26, 0.40, far)));
	color = mix(color, vec3(0.42, 0.01, 0.02), red * vein * 0.9);
	// The iris: rays, darker at the rim.
	float ray = 0.5 + 0.5 * sin(turn * 34.0 + sin(turn * 9.0) * 2.0);
	vec3 inner = mix(iris * 1.35, iris * 0.62, smoothstep(pupil_reach, iris_reach, far));
	inner *= 0.88 + 0.22 * ray;
	inner = mix(inner, iris * 0.18, smoothstep(iris_reach - 0.035, iris_reach, far));
	inner *= mix(vec3(1.0), vec3(1.0, 0.62, 0.55), red);
	inner *= mix(vec3(1.0), vec3(0.95, 0.35, 0.25), red * smoothstep(0.6, 1.0, far / iris_reach));
	color = mix(inner, color, smoothstep(iris_reach - edge, iris_reach + edge, far));
	vec2 lying = p * vec2(mix(1.0, 0.72, toad), mix(1.0, 2.4, toad));
	float black = 1.0 - smoothstep(pupil_reach - edge, pupil_reach + edge, length(lying));
	color = mix(color, vec3(0.012, 0.008, 0.016), black);
	// Two windows and a candle, always in the same place.
	float spark = 1.0 - smoothstep(0.050, 0.058, length((p - vec2(-0.085, 0.115)) * vec2(1.0, 0.85)));
	spark = max(spark, 0.75 * (1.0 - smoothstep(0.020, 0.026, length(p - vec2(0.085, -0.090)))));
	ALBEDO = color;
	ROUGHNESS = 0.18;
	SPECULAR = 0.35;
	EMISSION = vec3(1.0, 0.97, 0.9) * spark * 0.65 + iris * glow * 0.6 * (1.0 - black) * (1.0 - smoothstep(iris_reach, iris_reach + 0.05, far));
	if (arriving > 0.0) {
		EMISSION += ARRIVING_LIGHT * arriving * arriving * 1.6;
	}
}
