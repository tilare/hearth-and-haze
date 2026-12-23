shader_type spatial;
render_mode unshaded, blend_mix, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled;
// Fire with real thickness, drawn like the smoke: the mesh is only a box, and every pixel
// walks through it and adds up flame. The fire is one body whose top is torn into tongues
// by noise that climbs through it. Its floor is y = 0 of the mesh.

// Steps at full detail; Graphics takes fewer on weaker cards.
const int STEPS = 30;
global uniform float volume_detail;

uniform sampler3D noise : filter_linear, repeat_enable;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec3 box_low = vec3(-0.66, 0.0, -0.32);
uniform vec3 box_size = vec3(1.32, 1.24, 0.62);
/// How much fire there is. Goes a little over 1 when it flares up.
uniform float intensity = 1.0;
/// Wind from the room pushing it down and against the back wall.
uniform float gust : hint_range(0.0, 1.0) = 0.0;
uniform float half_width = 0.47;
uniform float half_depth = 0.19;
uniform float flame_height = 0.92;
uniform float speed = 1.0;
/// How much light each meter of flame hides.
uniform float thickness = 26.0;
uniform float brightness = 1.25;
uniform vec3 edge : source_color = vec3(0.86, 0.08, 0.01);
uniform vec3 body : source_color = vec3(1.0, 0.33, 0.03);
uniform vec3 core : source_color = vec3(1.0, 0.76, 0.24);

varying vec3 local_vertex;
varying flat vec3 local_camera;

void vertex() {
	local_vertex = VERTEX;
	local_camera = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

/// Above 0 inside the fire, and larger toward its heart.
float heat(vec3 p) {
	float t = TIME * speed * (1.0 + gust * 1.6);
	float size = mix(0.35, 1.0, clamp(intensity, 0.0, 1.0));
	float tall = flame_height * pow(max(intensity, 0.01), 0.7) * (1.0 - 0.45 * gust);
	float h = p.y / tall;
	// The wind lays it back; it flaps.
	p.z += gust * p.y * (0.55 + 0.25 * sin(t * 21.0 + p.x * 9.0));
	p.x += gust * p.y * 0.35 * sin(t * 13.0 + p.y * 6.0);
	// Slow wide swaying, then quick small curls, both stronger higher up.
	vec3 wide = texture(noise, vec3(p.x * 0.55, p.y * 0.42 - t * 0.42, p.z * 0.55 + t * 0.05)).rgb - 0.5;
	p.xz += wide.xy * 0.34 * smoothstep(0.0, 0.9, h);
	vec3 small = texture(noise, vec3(p.x * 1.7, p.y * 1.0 - t * 1.05, p.z * 1.7)).gbr - 0.5;
	p.xz += small.xy * 0.12 * smoothstep(0.05, 0.8, h);
	float x = p.x / (half_width * size);
	float z = p.z / (half_depth * size);
	// Tongues stretch upward and climb faster than they change.
	float tongues = texture(noise, vec3(p.x * 1.35, p.y * 0.40 - t * 0.62, p.z * 1.1 + 0.37)).a - 0.5;
	float licks = texture(noise, vec3(p.x * 2.9, p.y * 0.95 - t * 1.25, p.z * 2.4 + 0.71)).a - 0.5;
	float torn = (tongues * 1.7 + licks * 0.75) * smoothstep(0.0, 0.55, h);
	// Low at the sides, high in the middle, narrow at the top.
	float round_off = x * x * (0.55 + h * 1.5) + z * z * (0.6 + h * 1.1);
	return 0.92 - h * 0.95 - round_off + torn;
}

void fragment() {
	vec3 along = local_vertex - local_camera;
	float whole = length(along);
	along /= whole;
	vec3 inverse_along = 1.0 / (along + vec3(equal(along, vec3(0.0))) * 1.0e-5);
	vec3 near_side = (box_low - local_camera) * inverse_along;
	vec3 far_side = (box_low + box_size - local_camera) * inverse_along;
	vec3 entries = min(near_side, far_side);
	vec3 exits = max(near_side, far_side);
	float start = max(max(entries.x, max(entries.y, entries.z)), 0.02);
	float end = min(exits.x, min(exits.y, exits.z));

	// Stops at the logs, and at whatever stands in front.
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	end = min(end, -behind.z / behind.w / (-VERTEX.z / whole));
	if (end <= start) {
		discard;
	}

	int steps = int(float(STEPS) * volume_detail);
	float stride = (end - start) / float(steps);
	float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float t = start + stride * jitter;
	float clear = 1.0;
	vec3 light = vec3(0.0);
	for (int i = 0; i < steps; i++) {
		vec3 p = local_camera + along * t;
		float warm = heat(p);
		float amount = smoothstep(0.0, 0.10, warm);
		if (amount > 0.01) {
			float taken = 1.0 - exp(-amount * thickness * stride);
			// Three colors with short passages between them, to suit the flat look.
			vec3 color = mix(edge, body, smoothstep(0.10, 0.24, warm));
			color = mix(color, core, smoothstep(0.42, 0.62, warm));
			light += clear * taken * color;
			clear *= 1.0 - taken;
			if (clear < 0.04) {
				break;
			}
		}
		t += stride;
	}
	float seen = 1.0 - clear;
	if (seen < 0.01) {
		discard;
	}
	ALBEDO = light / seen * brightness;
	ALPHA = clamp(seen * 1.04, 0.0, 1.0);
}
