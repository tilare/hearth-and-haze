shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled;
// What was smoked in the jar: soft folds that hang under the glass. The box around it lies along X; every
// pixel walks through it and adds up what is there, as in props/tub_haze.gdshader.
const int STEPS = 18;
global uniform float volume_detail;
const float RADIUS = 0.285;
const float HALF = 0.32;
const float FLOOR = -0.135;
const float THICKNESS = 9.0;

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform float amount = 0.0;
uniform vec3 tint : source_color = vec3(1.0);

varying vec3 own_place;
varying flat vec3 eye;

void vertex() {
	own_place = VERTEX;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

float folds(vec3 p) {
	vec3 q = p * 17.0 + vec3(TIME * 0.05, -TIME * 0.03, TIME * 0.04);
	q += 0.7 * sin(q.yzx * 1.3 + TIME * 0.06);
	float a = sin(q.x) * sin(q.y + 1.0) + sin(q.y * 1.1) * sin(q.z + 2.0) + sin(q.z * 0.9) * sin(q.x + 4.0);
	q = q * 2.3 + 5.0;
	float b = sin(q.x) * sin(q.y) + sin(q.y) * sin(q.z) + sin(q.z) * sin(q.x);
	return clamp(0.5 + 0.26 * a + 0.12 * b, 0.0, 1.0);
}

void fragment() {
	vec3 along = own_place - eye;
	float whole = length(along);
	along /= whole;
	vec2 o = eye.yz;
	vec2 d = along.yz;
	float a = max(dot(d, d), 0.00001);
	float b = dot(o, d);
	float under = b * b - a * (dot(o, o) - RADIUS * RADIUS);
	if (under <= 0.0) {
		discard;
	}
	float start = max((-b - sqrt(under)) / a, 0.004);
	float end = min((-b + sqrt(under)) / a, whole);
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	// The world is not scaled down here, only its people.
	end = min(end, -behind.z / behind.w * whole / -VERTEX.z);
	if (end <= start) {
		discard;
	}
	int steps = int(float(STEPS) * volume_detail);
	float stride = (end - start) / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float clear = 1.0;
	vec3 light = vec3(0.0);
	for (int i = 0; i < steps; i++) {
		vec3 p = eye + along * (start + stride * (float(i) + jitter));
		float billow = folds(p);
		float thick = amount * smoothstep(0.75 - amount * 0.55, 1.0 - amount * 0.35, billow + (p.y / RADIUS) * 0.22 * (1.0 - amount));
		thick *= smoothstep(RADIUS, RADIUS - 0.05, length(p.yz)) * smoothstep(HALF, HALF - 0.05, abs(p.x)) * smoothstep(0.01, 0.07, distance(p, eye)) * smoothstep(FLOOR, FLOOR + 0.02, p.y);
		float taken = 1.0 - exp(-thick * THICKNESS * stride);
		// Lit from the lamp on the table.
		float near = 1.0 / (1.0 + 30.0 * dot(p - vec3(0.01, -0.09, 0.0), p - vec3(0.01, -0.09, 0.0)));
		light += clear * taken * (tint * mix(0.10, 0.55, billow) + vec3(0.9, 0.55, 0.28) * near * 0.30);
		clear *= 1.0 - taken;
	}
	float cover = 1.0 - clear;
	if (cover < 0.003) {
		discard;
	}
	ALBEDO = light / cover;
	ALPHA = cover;
}
