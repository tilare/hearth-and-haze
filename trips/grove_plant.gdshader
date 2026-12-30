shader_type spatial;
// The plants of Wisecaps (trips/grove.gd): one paint for all of them. They sway, lean toward whoever comes
// near, and glow for them and for music. What is said to one of them (a chime) runs through `lit`.
render_mode cull_disabled;

#include "res://trips/reality.gdshaderinc"
#include "res://trips/living.gdshaderinc"

uniform vec3 albedo : source_color = vec3(0.95, 0.90, 0.80);
uniform float roughness : hint_range(0.0, 1.0) = 0.42;
/// How far it leans over and how much it moves by itself. 0 for what lies on beams.
uniform float bends : hint_range(0.0, 1.0) = 1.0;
/// The color it glows in, and how much of that shows when nobody is near.
uniform vec3 glow : source_color = vec3(0.35, 0.90, 0.72);
uniform float rest_glow : hint_range(0.0, 1.0) = 0.16;
/// 1 for mushrooms, whose gills glow, 0 for leaves, which glow along their edges.
uniform float gills : hint_range(0.0, 1.0) = 1.0;
/// How brightly this one was just called.
instance uniform float lit : hint_range(0.0, 2.0) = 0.0;

/// Middle and radius of each wave of light, and its strength (trips/grove.gd).
uniform vec4 waves[6];
uniform float wave_strengths[6];
/// By the great tree.
uniform float called : hint_range(0.0, 1.0) = 0.0;

varying vec3 stands;
varying vec3 own;
varying float closeness;
varying float reached;

void vertex() {
	own = VERTEX;
	vec3 place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 foot = MODEL_MATRIX[3].xyz;
	stands = place;
	float size = length(MODEL_MATRIX[1].xyz);
	vec3 to_walker = trip_walker.xyz - foot;
	closeness = 1.0 - smoothstep(0.35, 1.9, length(to_walker));
	reached = 0.0;
	for (int i = 0; i < 6; i++) {
		reached += wave_strengths[i] * smoothstep(0.7, 0.0, abs(distance(foot, waves[i].xyz) - waves[i].w));
	}
	float high = clamp(VERTEX.y, 0.0, 1.0);
	float phase = foot.x * 2.3 + foot.z * 3.1;
	vec2 sway = vec2(sin(TIME * 0.8 + phase), sin(TIME * 0.67 + phase * 1.7)) * (0.035 + 0.05 * trip_pulse);
	// It is curious, but it never comes closer than it stands.
	vec2 toward = to_walker.xz / max(length(to_walker.xz), 0.001) * closeness * 0.13 * smoothstep(0.1, 0.5, length(to_walker.xz) / max(size, 0.05));
	vec3 shift = vec3(sway.x + toward.x, 0.0, sway.y + toward.y) * high * high * size * bends;
	shift += living_swell(place, TIME) * trip_alive;
	VERTEX += (inverse(MODEL_MATRIX) * vec4(shift, 0.0)).xyz;
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 2.0;
	ALBEDO = albedo * paint;
	ROUGHNESS = roughness;
	vec3 up = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;
	float below = smoothstep(-0.05, -0.65, up.y) * smoothstep(0.08, 0.3, own.y);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	float veins = smoothstep(0.62, 0.78, trip_noise(own * vec3(26.0, 5.0, 26.0) + stands * 0.2)) * smoothstep(0.75, 0.1, own.y);
	float mask = mix(0.10 + 0.55 * edge, below + 0.55 * veins + 0.22 * edge, gills);
	float woken = rest_glow + 0.75 * smoothstep(0.0, 1.0, closeness) + 0.55 * trip_pulse + 1.3 * lit + 0.9 * reached + 0.7 * called;
	// Light comes through thin things.
	BACKLIGHT = albedo * paint * mix(0.45, 0.16, gills);
	EMISSION = (glow * mask * 0.62 + ALBEDO * 0.10 * lit) * woken * trip_grove;
	living_paint(stands, CAMERA_POSITION_WORLD, 0.45, TIME, ALBEDO, EMISSION);
}
