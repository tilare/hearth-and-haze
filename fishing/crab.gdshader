shader_type spatial;
// The hermit crab: legs that walk, feelers that feel, and a hasty retreat into the teacup.
// It faces -Z and stands on y 0, in meters on the hook. Colors are painted; COLOR.a above .5 is wet, like an eye.

uniform vec3 albedo : source_color = vec3(0.8);
/// The legs begin this far from the middle.
uniform float hips = 0.015;
/// Into the cup, and how small it makes itself for that.
uniform vec3 way_in = vec3(0.0, 0.004, 0.044);
uniform vec3 narrow = vec3(0.58, 0.78, 0.62);

/// Steps, set by whoever moves it.
instance uniform float beat = 0.0;
/// 0 out and about, 1 not at home.
instance uniform float hidden : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	vec3 rest = VERTEX;
	float leg = max(abs(rest.x) - hips, 0.0) * smoothstep(-0.040, -0.030, rest.z);
	// Neighbors step in turn, left and right as well.
	float phase = beat + rest.z * 260.0 + (rest.x > 0.0 ? PI : 0.0);
	VERTEX.y += max(sin(phase), 0.0) * leg * 0.30;
	VERTEX.z += cos(phase) * leg * 0.28;
	// Eyes and feelers.
	float high = max(rest.y - 0.028, 0.0) * smoothstep(-0.026, -0.032, rest.z);
	VERTEX.x += sin(TIME * 1.7 + rest.x * 60.0) * high * 0.16;
	VERTEX.z += sin(TIME * 2.3 + sign(rest.x)) * high * 0.18;
	VERTEX = mix(VERTEX, vec3(VERTEX.x * narrow.x, 0.016 + (VERTEX.y - 0.016) * narrow.y, VERTEX.z * narrow.z) + way_in, hidden);
}

void fragment() {
	float wet = clamp((COLOR.a - 0.5) * 3.0, 0.0, 1.0);
	ALBEDO = albedo * max(COLOR.rgb, vec3(0.0)) * 2.0;
	ROUGHNESS = mix(0.42, 0.05, wet);
	RIM = 0.25;
	RIM_TINT = 0.6;
}
