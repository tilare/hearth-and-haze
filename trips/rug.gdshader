shader_type spatial;
// The rug, and the mat before the hearth. Their figures are modeled and painted (dev/props36/make_rug.py); this draws the wool on them,
// and what trips do: on Prism Tabs it turns into water, on Wisecaps moss comes in from the rim.

#include "res://trips/reality.gdshaderinc"
#include "res://trips/living.gdshaderinc"

const float RUG_RADIUS = 2.0;
/// Size of a tuft. They stand in rings around the middle. The tapestry is woven finer.
uniform float tuft = 0.0085;
/// Figures are lifted this much further out of the weave while it is water, so that no wave comes through them.
const float LIFTED = 2.0;
/// Brighter toward the edge of what one sees, as the ends of wool catch the light.
uniform float fuzz : hint_range(0.0, 1.0) = 0.35;
/// How much of it can turn into water. The mat before the hearth stays dry.
uniform float floods : hint_range(0.0, 1.0) = 1.0;
/// Tufts in straight rows instead of rings, for what is not round.
uniform bool straight = false;
/// Moss comes in from the second distance to the first.
uniform vec2 moss_reach = vec2(0.75, 1.5);

varying vec3 rest;
varying vec3 still_place;

float swell(vec2 p, float seconds) {
	return sin(p.x * 3.1 + seconds * 1.1) * 0.4 + sin(p.y * 3.9 - seconds * 0.9 + p.x) * 0.35 + sin((p.x + p.y) * 6.1 + seconds * 1.7) * 0.25;
}

float ring_height(vec4 ring, vec2 p) {
	return smoothstep(0.3, 0.0, abs(distance(p, ring.xy) - ring.z)) * ring.w;
}

/// How high the water stands. `p` is on the rug, `place` in the room.
float water(vec2 p, vec2 place, float seconds) {
	float inner = 1.0 - smoothstep(RUG_RADIUS * 0.72, RUG_RADIUS * 0.95, length(p));
	return inner * (0.075 + 0.05 * swell(place, seconds) + 0.06 * ring_height(trip_ripple, place));
}

void vertex() {
	float flows = trip_flow * floods;
	rest = VERTEX;
	still_place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (trip_alive > 0.0) {
		// As the floor below it does.
		VERTEX += (inverse(MODEL_MATRIX) * vec4(living_swell(still_place, TIME) * trip_alive, 0.0)).xyz;
	}
	float swims = flows * 0.13 + trip_alive * 0.05 * floods;
	if (swims > 0.0) {
		// The figures swim, and come home when the water does. The rim stays where it is.
		vec2 p = rest.xz;
		float loose = 1.0 - smoothstep(RUG_RADIUS * 0.6, RUG_RADIUS * 0.9, length(p));
		VERTEX.xz += loose * swims * vec2(swell(p * 1.3, TIME * 0.8), swell(p.yx * 1.3 + 3.0, TIME * 0.7));
	}
	if (flows > 0.0) {
		vec2 p = VERTEX.xz;
		vec2 place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
		const float STEP = 0.02;
		float here = water(p, place, TIME);
		vec2 slope = vec2(water(p + vec2(STEP, 0.0), place + vec2(STEP, 0.0), TIME) - here,
				water(p + vec2(0.0, STEP), place + vec2(0.0, STEP), TIME) - here) / STEP;
		VERTEX.y += flows * here + max(rest.y, 0.0) * LIFTED * flows;
		NORMAL = normalize(NORMAL - vec3(slope.x, 0.0, slope.y) * flows);
	}
}

void fragment() {
	float flows = trip_flow * floods;
	// The paint is the color itself, as a square root.
	vec3 color = COLOR.rgb * COLOR.rgb;
	vec2 p = rest.xz;
	float reach = length(p);
	// Wool: round tufts, each a little different, fading where they would only shimmer.
	float pixel = max(length(dFdx(p)), length(dFdy(p)));
	float near = (1.0 - smoothstep(tuft * 0.22, tuft * 0.55, pixel)) * (1.0 - flows);
	float wool = 1.0;
	if (near > 0.0) {
		float rows = straight ? p.y / tuft + 500.0 : reach / tuft;
		float row = floor(rows);
		float many = straight ? 4096.0 : max(floor(TAU * (row + 0.5)), 3.0);
		float along = straight ? p.x / tuft + 500.0 : (atan(p.x, p.y) / TAU + 0.5) * many;
		along += row * 0.37;
		float which = mod(floor(along), many);
		vec3 lot = fract(trip_hash(vec3(row, which, 1.0)) * vec3(1.0, 37.0, 71.0));
		vec2 off = vec2(fract(along), fract(rows)) - 0.5 + (lot.xy - 0.5) * 0.46;
		float dome = 1.0 - smoothstep(0.08, 0.80, length(off));
		// The strands of the yarn.
		float strands = sin((off.x * (lot.z - 0.5) * 2.0 + off.y) * 22.0 + lot.x * 6.0);
		wool = mix(1.0, (0.60 + 0.56 * dome) * (0.88 + 0.24 * lot.z) * (1.0 + 0.07 * strands), near);
		vec2 out_there = !straight && reach > 0.001 ? p / reach : vec2(0.0, 1.0);
		vec2 lean = (out_there * off.y + vec2(out_there.y, -out_there.x) * off.x) * near * 0.55;
		NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * vec3(lean.x, 0.0, lean.y));
	}
	color *= wool;
	color *= 1.0 + fuzz * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5) * (1.0 - flows);
	ALBEDO = color;
	ROUGHNESS = mix(0.96, 0.16, flows);
	SPECULAR = mix(0.2, 0.5, flows);
	if (flows > 0.0) {
		vec2 place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xz;
		float crest = smoothstep(0.35, 0.95, swell(place, TIME));
		vec3 deep = trip_palette(reach * 0.5 - TIME * 0.05);
		ALBEDO = mix(color, deep * 0.55 + color * 0.3, flows * 0.6);
		EMISSION = deep * flows * (0.05 + 0.16 * crest) + trip_rings(vec3(place.x, 0.1, place.y)) * trip_ripples * 0.42;
	}
	if (trip_grove > 0.0) {
		float height = 0.0;
		vec3 moss = living_moss_color(still_place, height);
		// It comes in from the rim and leaves the sun free.
		float mossy = living_moss(still_place, 1.0) * smoothstep(moss_reach.x, moss_reach.y, reach + 0.3 * trip_noise(still_place * 3.0));
		ALBEDO = mix(ALBEDO, moss, mossy);
	}
	living_paint(still_place, CAMERA_POSITION_WORLD, 1.0, TIME, ALBEDO, EMISSION);
}
