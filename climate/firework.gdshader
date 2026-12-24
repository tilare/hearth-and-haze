shader_type spatial;
render_mode blend_add, depth_draw_never, shadows_disabled, unshaded, cull_disabled, skip_vertex_transform, fog_disabled;
// One firework: every spark is a ribbon that follows its own way through the air, head first.
// UV.x runs across a ribbon (-1 to 1), UV.y along it, from its head to where it was a moment ago.
// CUSTOM0: where the spark is thrown, and what it is (0 a spark, 1 the rocket on its way up).

/// Seconds since the rocket left the ground.
uniform float seconds = -1.0;
/// How long it climbs, and from where, seen from the burst.
uniform float climb = 1.7;
uniform vec3 ground = vec3(0.0, -70.0, 0.0);
/// How far the sparks get, how long they live, how long their tails are in seconds.
uniform float spread = 18.0;
uniform float life = 3.0;
uniform float tail = 0.3;
uniform float drag = 2.0;
uniform float fall = 1.6;
uniform vec3 wind = vec3(0.0);
uniform vec4 first : source_color = vec4(1.0, 0.7, 0.3, 1.0);
uniform vec4 second : source_color = vec4(1.0, 0.3, 0.3, 1.0);
/// What the sparks turn into at the end.
uniform vec4 last : source_color = vec4(1.0, 0.45, 0.15, 1.0);
/// How much they glitter as they go out.
uniform float glitter = 0.4;
uniform float energy = 9.0;
/// How thick the sparks are, compared with the usual.
uniform float thick = 1.0;

varying float along;
varying float across;
varying vec3 glow;
varying float bright;

vec3 way(vec3 thrown, float t) {
	float slowed = (1.0 - exp(-drag * t)) / drag;
	// Terminal speed: a tired spark sinks, it does not drop like a stone.
	float sunk = fall * (t - slowed);
	return thrown * spread * slowed * drag - vec3(0.0, sunk, 0.0) + wind * (t - slowed);
}

vec3 ascent(float t) {
	float u = clamp(t / climb, 0.0, 1.0);
	float done = 1.0 - (1.0 - u) * (1.0 - u);
	vec3 place = mix(ground, vec3(0.0), done);
	place.x += sin(t * 9.0) * 0.25 * (1.0 - u);
	return place;
}

void vertex() {
	along = UV.y;
	across = UV.x;
	float chance = COLOR.r;
	bool rocket = CUSTOM0.w > 0.5;
	float t = rocket ? seconds : seconds - climb;
	float own_life = life * mix(0.78, 1.0, chance);
	float reach = rocket ? 0.45 : tail * mix(0.8, 1.2, COLOR.g);
	float here = max(t - along * reach, 0.0);
	float next = max(here - 0.03, 0.0);
	vec3 a = rocket ? ascent(here) : way(CUSTOM0.xyz, here);
	vec3 b = rocket ? ascent(next) : way(CUSTOM0.xyz, next);
	vec3 place = (VIEW_MATRIX * MODEL_MATRIX * vec4(a, 1.0)).xyz;
	vec3 past = (VIEW_MATRIX * MODEL_MATRIX * vec4(b, 1.0)).xyz;
	vec2 line = place.xy / -place.z - past.xy / -past.z;
	line = length(line) > 1e-7 ? normalize(line) : vec2(0.0, 1.0);
	float age = clamp(t / own_life, 0.0, 1.0);
	// Never thinner than what a screen can draw calmly.
	float width = thick * max(0.42, -place.z * 0.0021) * (1.0 - 0.75 * along) * (rocket ? 0.9 : mix(1.15, 0.7, age));
	place.xy += vec2(-line.y, line.x) * across * width;
	// The head is round: its first bit reaches ahead.
	place.xy += line * width * step(along, 0.001);
	VERTEX = place;
	vec3 body = mix(first.rgb, second.rgb, step(0.5, COLOR.b));
	glow = rocket ? vec3(1.0, 0.72, 0.38) : mix(mix(vec3(1.0, 0.9, 0.75), body, smoothstep(0.0, 0.08, age)), last.rgb, smoothstep(0.62, 0.95, age));
	float twinkle = mix(1.0, 0.5 + 0.5 * sin(seconds * (9.0 + 9.0 * chance) + chance * 60.0), glitter * smoothstep(0.35, 0.7, age));
	bright = rocket ? step(0.0, t) * (1.0 - smoothstep(climb - 0.25, climb, t)) * 0.55 : smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.60, 1.0, age)) * twinkle;
	POSITION = PROJECTION_MATRIX * vec4(place, 1.0);
	if (bright < 0.002) {
		POSITION = vec4(2.0, 2.0, 2.0, 1.0);
	}
}

void fragment() {
	float round_ = max(1.0 - across * across, 0.0);
	float fade = pow(max(1.0 - along, 0.0), 1.6);
	ALBEDO = glow * bright * round_ * fade * energy;
}
