#[compute]
#version 450
// Keeps a fading, hue-turning memory of bright pixels and adds it back to the view.

layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;

layout(rgba16f, set = 0, binding = 0) uniform image2D color_image;
layout(rgba16f, set = 0, binding = 1) uniform image2D trail_image;

layout(push_constant, std430) uniform Settings {
	vec2 size;
	float strength;
	float seconds;
} settings;

const float FADE_PER_SECOND = 2.1;
const float HUE_PER_SECOND = 3.4;
const float THRESHOLD = 1.3;
const float BRIGHTEST = 1.1;

vec3 turn_hue(vec3 color, float angle) {
	const vec3 GRAY = vec3(0.57735);
	return color * cos(angle) + cross(GRAY, color) * sin(angle) + GRAY * dot(GRAY, color) * (1.0 - cos(angle));
}

void main() {
	ivec2 at = ivec2(gl_GlobalInvocationID.xy);
	if (at.x >= int(settings.size.x) || at.y >= int(settings.size.y)) {
		return;
	}
	vec4 color = imageLoad(color_image, at);
	vec3 memory = imageLoad(trail_image, at).rgb;
	memory = max(turn_hue(memory, HUE_PER_SECOND * settings.seconds), 0.0) * exp(-FADE_PER_SECOND * settings.seconds);
	float peak = max(color.r, max(color.g, color.b));
	vec3 light = color.rgb / max(peak, 0.001) * clamp(peak - THRESHOLD, 0.0, BRIGHTEST);
	memory = max(memory, light);
	imageStore(trail_image, at, vec4(memory, 1.0));
	// The light itself stays as it was; only what it left behind is added.
	color.rgb += max(memory - light, 0.0) * settings.strength;
	imageStore(color_image, at, color);
}
