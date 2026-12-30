shader_type spatial;
// The rug: woven bands, a star of eight petals in the middle, which can turn into water.

#include "res://trips/reality.gdshaderinc"
#include "res://trips/living.gdshaderinc"

const float RUG_RADIUS = 2.0;
/// Outer radius of the bands within the rim. The last two have eight petals.
const vec4 BANDS = vec4(1.7, 1.58, 0.7, 0.58);
uniform vec3 rim_color : source_color;
uniform vec3 color_1 : source_color;
uniform vec3 color_2 : source_color;
uniform vec3 color_3 : source_color;
uniform vec3 color_4 : source_color;

varying vec3 rest;
varying vec3 still_place;

float swell(vec2 p, float seconds) {
	return sin(p.x * 3.1 + seconds * 1.1) * 0.4 + sin(p.y * 3.9 - seconds * 0.9 + p.x) * 0.35 + sin((p.x + p.y) * 6.1 + seconds * 1.7) * 0.25;
}

float ring_height(vec4 ring, vec2 p) {
	return smoothstep(0.3, 0.0, abs(distance(p, ring.xy) - ring.z)) * ring.w;
}

/// Distance from the middle, with the edge drawn in and out like petals.
float petals(vec2 p, float count, float deep) {
	return length(p) * (1.0 + deep * cos(atan(p.x, p.y) * count));
}

void vertex() {
	rest = VERTEX;
	still_place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (trip_alive > 0.0) {
		// As the floor below it does.
		VERTEX += (inverse(MODEL_MATRIX) * vec4(living_swell(still_place, TIME) * trip_alive, 0.0)).xyz;
	}
	if (trip_flow > 0.0) {
		vec2 place = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
		float inner = 1.0 - smoothstep(RUG_RADIUS * 0.72, RUG_RADIUS * 0.95, length(VERTEX.xz));
		float rings = ring_height(trip_ripple, place);
		VERTEX.y += trip_flow * inner * (0.075 + 0.05 * swell(place, TIME) + 0.06 * rings);
	}
}

void fragment() {
	if (trip_flow > 0.0) {
		// Waves move the points, so their slope has to be found again.
		vec3 face_normal = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
		NORMAL = dot(face_normal, VERTEX) > 0.0 ? -face_normal : face_normal;
	}
	vec2 p = rest.xz;
	if (trip_flow > 0.0) {
		// The pattern swims, and comes home when the water does.
		p += trip_flow * 0.13 * vec2(swell(p * 1.3, TIME * 0.8), swell(p.yx * 1.3 + 3.0, TIME * 0.7));
	}
	if (trip_alive > 0.0) {
		p += trip_alive * 0.05 * vec2(swell(p * 1.7, TIME * 0.5), swell(p.yx * 1.7 + 3.0, TIME * 0.45));
	}
	float reach = length(p);
	float middle = petals(p, 8.0, 0.075);
	vec3 color = rim_color;
	float soft = max(fwidth(reach), 0.002);
	color = mix(color_1, color, smoothstep(BANDS.x - soft, BANDS.x + soft, reach));
	color = mix(color_2, color, smoothstep(BANDS.y - soft, BANDS.y + soft, reach));
	// A garland of small lozenges in the wide band.
	float turn = atan(p.x, p.y) / TAU * 36.0;
	float lozenge = abs(fract(turn) - 0.5) * 0.24 + abs(reach - 1.40);
	color = mix(color_1, color, smoothstep(0.055 - soft, 0.055 + soft, lozenge));
	float thread = abs(reach - 1.40 - 0.055 * cos(turn * TAU));
	color = mix(color_4, color, smoothstep(0.010, 0.010 + soft, thread));
	color = mix(color_3, color, smoothstep(BANDS.z - soft, BANDS.z + soft, middle));
	color = mix(color_4, color, smoothstep(BANDS.w - soft, BANDS.w + soft, middle));
	float star = petals(p, 8.0, 0.28);
	color = mix(color_1, color, smoothstep(0.30 - soft, 0.30 + soft, star));
	color = mix(color_2, color, smoothstep(0.13 - soft, 0.13 + soft, star));
	// Wool: rows of knots, fading where they would only shimmer.
	float near = 1.0 - smoothstep(0.004, 0.012, fwidth(p.x) + fwidth(p.y));
	color *= 1.0 + near * 0.10 * sin(p.x * 420.0) * sin(p.y * 420.0) + 0.05 * sin(p.x * 9.0 + sin(p.y * 7.0)) * sin(p.y * 8.0);
	ALBEDO = color;
	ROUGHNESS = mix(0.95, 0.16, trip_flow);
	if (trip_flow > 0.0) {
		vec2 place = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xz;
		float crest = smoothstep(0.35, 0.95, swell(place, TIME));
		vec3 deep = trip_palette(reach * 0.5 - TIME * 0.05);
		ALBEDO = mix(color, deep * 0.55 + color * 0.3, trip_flow * 0.6);
		EMISSION = deep * trip_flow * (0.05 + 0.16 * crest) + trip_rings(vec3(place.x, 0.1, place.y)) * trip_ripples * 0.42;
	}
	if (trip_grove > 0.0) {
		float height = 0.0;
		vec3 moss = living_moss_color(still_place, height);
		// It comes in from the rim and leaves the star free.
		float mossy = living_moss(still_place, 1.0) * smoothstep(0.75, 1.5, length(rest.xz) + 0.3 * trip_noise(still_place * 3.0));
		ALBEDO = mix(ALBEDO, moss, mossy);
	}
	living_paint(still_place, CAMERA_POSITION_WORLD, 1.0, TIME, ALBEDO, EMISSION);
}
