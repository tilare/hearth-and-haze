shader_type spatial;
render_mode cull_front, depth_draw_never, shadows_disabled, specular_disabled;
// The small cloud over the aquarium: soft balls, frayed by noise, walked through per pixel inside its box.
uniform sampler3D noise : repeat_enable, filter_linear_mipmap;
uniform sampler2D depth_picture : hint_depth_texture, filter_nearest;
uniform float thickness = 46.0;
const vec3 MIDDLE = vec3(0.0, -0.105, 0.0);
const vec3 HALF = vec3(0.23, 0.135, 0.17);
const int STEPS = 26;
const vec4 PUFFS[9] = {vec4(0.0, -.095, 0.0, .078), vec4(.080, -.108, .012, .060), vec4(-.085, -.108, .0, .062), vec4(.034, -.062, -.026, .054), vec4(-.036, -.052, .022, .058), vec4(.140, -.124, -.004, .036), vec4(-.146, -.124, .006, .038), vec4(.022, -.120, .062, .048), vec4(-.022, -.122, -.060, .050)};
varying vec3 place;
varying vec3 eye;
void vertex() {
	place = VERTEX;
	eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}
float puffs(vec3 p) {
	float near = 0.0;
	for (int i = 0; i < 9; i++) {
		vec4 b = PUFFS[i];
		vec3 q = p - b.xyz;
		q.y *= q.y < 0.0 ? 1.55 : 1.0;
		near += exp(-14.0 * (length(q) / b.w - 1.0) * 0.5);
	}
	// 0 at the surface, growing inward
	return log(near) / 7.0 * 0.06;
}
float mist(vec3 p) {
	vec3 drift = vec3(TIME * 0.010, -TIME * 0.006, TIME * 0.004);
	float coarse = texture(noise, p * 3.1 + drift).r;
	float fine = texture(noise, p * 8.5 - drift * 2.0).r;
	return smoothstep(0.0, 0.026, puffs(p) - (coarse * 0.62 + fine * 0.38 - 0.40) * 0.062);
}
void fragment() {
	vec3 along = normalize(place - eye);
	vec3 a = (MIDDLE - HALF - eye) / along;
	vec3 b = (MIDDLE + HALF - eye) / along;
	vec3 low = min(a, b);
	float from = max(max(max(low.x, low.y), low.z), 0.0);
	float to = length(place - eye);
	// ends at whatever stands inside
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_picture, SCREEN_UV).r, 1.0);
	vec3 solid = (inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	to = min(to, length(solid - eye));
	float stride = (to - from) / float(STEPS);
	float left = 1.0;
	vec3 shape = vec3(0.0);
	float lift = 0.0;
	float at = from + stride * fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00584))));
	for (int i = 0; i < STEPS && stride > 0.0 && left > 0.02; i++) {
		vec3 p = eye + along * at;
		float d = mist(p);
		if (d > 0.002) {
			float taken = left * (1.0 - exp(-d * thickness * stride));
			const float APART = 0.012;
			float here = puffs(p);
			shape += taken * vec3(here - puffs(p + vec3(APART, 0.0, 0.0)), here - puffs(p + vec3(0.0, APART, 0.0)), here - puffs(p + vec3(0.0, 0.0, APART))) / APART;
			lift += taken * smoothstep(-0.17, -0.03, p.y + (texture(noise, p * 6.0).r - 0.5) * 0.05);
			left -= taken;
		}
		at += stride;
	}
	float full = 1.0 - left;
	if (full < 0.004) {
		discard;
	}
	lift /= full;
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(shape + vec3(0.0001)), 0.0)).xyz);
	ALBEDO = mix(vec3(0.36, 0.40, 0.54), vec3(0.96, 0.95, 0.97), lift);
	EMISSION = ALBEDO * mix(0.035, 0.075, lift);
	BACKLIGHT = vec3(0.35);
	ROUGHNESS = 1.0;
	ALPHA = full;
}
