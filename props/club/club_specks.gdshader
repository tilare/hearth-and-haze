shader_type spatial;
render_mode blend_add, unshaded, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
// What the ball of mirrors throws around the hall. Drawn on a box around everything: for each
// pixel it looks up what is really there, and in which direction from the ball that lies.
#include "res://props/club/club_light.gdshaderinc"

uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
/// The ball, in the measures of the box, and how far it has turned.
uniform vec3 ball = vec3(0.0, 0.275, 0.0);
uniform float turned = 0.0;
uniform float energy = 0.40;
const float ROWS = 21.0;
/// Where the DJ's screen is, in the measures of the box.
const vec3 SCREEN = vec3(0.352, -0.26, -0.985);

varying mat4 to_box;

void vertex() {
	to_box = inverse(MODEL_MATRIX);
}

void fragment() {
	float depth = textureLod(depth_texture, SCREEN_UV, 0.0).r;
	vec4 seen = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	vec3 place = (to_box * INV_VIEW_MATRIX * vec4(seen.xyz / seen.w, 1.0)).xyz;
	vec3 way = place - ball;
	float far = length(way);
	way /= max(far, 0.001);
	float row = floor(acos(clamp(way.y, -1.0, 1.0)) / PI * ROWS);
	float middle = (row + 0.5) / ROWS * PI;
	float count = max(floor(sin(middle) * ROWS * 2.0), 3.0);
	float around = (atan(way.x, way.z) - turned) / TAU + row * 0.37;
	float column = floor(fract(around) * count);
	float spread = (club_hash(vec2(column, row)) - 0.5) * 0.4;
	vec2 off = vec2((fract(fract(around) * count) - 0.5 + spread) * TAU / count * sin(middle), acos(clamp(way.y, -1.0, 1.0)) - middle);
	// As large on a far wall as a small mirror makes them.
	float spot = 1.0 - smoothstep(0.0075, 0.0135, length(off));
	float which = club_hash(vec2(column + 7.0, row));
	vec3 color = which < 0.4 ? vec3(0.9, 0.85, 0.8) : club_color(which * 2.0);
	// The passage lies right behind the wall and stays dark, or the jump would show.
	spot *= step(abs(place.x), 1.612);
	// Nor on the DJ's small screen, which somebody may be reading.
	spot *= smoothstep(0.09, 0.12, length(place - SCREEN));
	ALBEDO = color * spot * energy * smoothstep(0.10, 0.22, far) * (0.35 + 0.65 * club_beat.z) * (0.6 + 0.4 * which);
}
