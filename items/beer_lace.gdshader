shader_type spatial;
render_mode cull_disabled, depth_draw_never;
// Lace: what the foam leaves on the wood when the beer goes down. A net of foam whose holes grow,
// a thick collar where the head stood, and a thinner ring for every gulp.

uniform vec3 cream : source_color = vec3(0.95, 0.89, 0.76);
/// The highest the foam has been, and how much of it still sticks.
uniform float mark = 0.0;
uniform float sticks : hint_range(0.0, 1.0) = 0.0;
#include "res://items/beer_level.gdshaderinc"
#include "res://trips/reality.gdshaderinc"

/// About the middle of the wall, to turn angles into meters.
const float WALL = 0.047;

varying vec3 place;
varying float over;

void vertex() {
	place = VERTEX;
	over = VERTEX.y - beer_height(VERTEX.xz, beer_up(MODEL_MATRIX), TIME);
}

/// The two nearest of the points scattered over the wall, count of them once around, so that
/// there is no seam. The third number belongs to the nearest.
vec3 nearest(vec2 p, float count) {
	vec2 cell = floor(p);
	vec3 best = vec3(9.0, 9.0, 0.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 c = cell + vec2(float(x), float(y));
			vec3 name = vec3(mod(c.x, count), c.y, count);
			vec2 middle = c + 0.12 + 0.76 * vec2(trip_hash(name), trip_hash(name + 17.0));
			float away = distance(p, middle);
			if (away < best.x) {
				best = vec3(away, best.x, trip_hash(name + 31.0));
			} else if (away < best.y) {
				best.y = away;
			}
		}
	}
	return best;
}

void fragment() {
	float turn = atan(place.x, place.z) / TAU + 0.5;
	vec2 round_way = vec2(cos(turn * TAU), sin(turn * TAU));
	float drift = trip_noise(vec3(round_way * 2.6, place.y * 40.0));
	float fray = trip_noise(vec3(round_way * 9.0, place.y * 170.0));
	// From the collar down to the beer. Foam runs down in fingers before it dries.
	float finger = trip_noise(vec3(round_way * 7.0, 3.0)) * 0.7 + trip_noise(vec3(round_way * 17.0, 9.0)) * 0.3;
	float below = mark - place.y + (drift - 0.5) * 0.005;
	float collar = smoothstep(0.004 + 0.030 * finger * finger, 0.0, below);
	float gulps = pow(0.5 + 0.5 * cos((below + finger * 0.012) * TAU / 0.030), 3.0);
	float wet = smoothstep(0.008, 0.0, over);
	float patches = trip_noise(vec3(round_way * 4.3, place.y * 75.0 + 5.0));
	float thick = -0.16 + 0.95 * collar + 0.42 * gulps + 0.45 * wet + 0.95 * (patches - 0.35);
	thick -= (1.0 - sticks) * 0.9;
	// Holes are longer than wide.
	vec2 wall = vec2(turn, place.y / (TAU * WALL)) * vec2(1.0, 0.75);
	vec3 large = nearest(wall * 46.0 + (fray - 0.5) * 0.5, 46.0);
	vec3 small = nearest(wall * 120.0 + (fray - 0.5) * 0.3, 120.0);
	// Round holes: a bubble that burst leaves a circle, not a polygon.
	float hole = smoothstep(0.62, 0.10, large.x) * step(0.25, large.z);
	float pock = smoothstep(0.55, 0.15, small.x) * step(0.45, small.z);
	float strands = thick - 0.75 * hole;
	float threads = thick + 0.05 - 0.55 * pock - 0.25 * hole;
	float film = min(strands, threads);
	float soft = max(fwidth(film), 0.03);
	float there = smoothstep(0.0, soft + 0.10, film);
	// Foam is bubbles all the way down.
	vec3 bubble = nearest(vec2(turn, place.y / (TAU * WALL)) * 210.0, 210.0);
	float dome = 1.0 - smoothstep(0.05, 0.75, bubble.x);
	float pit = smoothstep(0.16, 0.0, bubble.y - bubble.x);
	// Single bubbles come loose at the edge.
	there *= mix(1.0, step(0.22, bubble.z + film * 4.0), smoothstep(0.18, 0.0, film));
	there *= smoothstep(-0.003, 0.001, over) * smoothstep(-0.0012, 0.0012, below - (fray - 0.5) * 0.003);
	float body = clamp(film * 1.6, 0.0, 1.0);
	float height = 0.0011 * smoothstep(0.0, 0.35, film) + 0.00025 * dome;
	// The slope of that, from one pixel to the next.
	vec3 dpx = dFdx(VERTEX);
	vec3 dpy = dFdy(VERTEX);
	vec3 across_x = cross(dpy, NORMAL);
	vec3 across_y = cross(NORMAL, dpx);
	float area = dot(dpx, across_x);
	vec3 slope = sign(area) * (dFdx(height) * across_x + dFdy(height) * across_y);
	NORMAL = normalize(abs(area) * NORMAL - slope * 0.55);
	vec3 froth = cream * (0.84 + 0.12 * body + 0.10 * dome - 0.20 * pit);
	ALBEDO = mix(froth * vec3(1.0, 0.86, 0.62), froth, 0.45 + 0.55 * body);
	EMISSION = froth * vec3(1.0, 0.82, 0.60) * 0.05 * body;
	ROUGHNESS = mix(0.45, 0.8, body);
	SPECULAR = 0.35;
	ALPHA = there * mix(0.55, 0.97, body) * smoothstep(0.0, 0.08, sticks);
}
