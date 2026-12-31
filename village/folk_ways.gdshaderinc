// What villagers and animals of the valley share: turning, bending a limb of two parts, and what the land does
// to whoever stands on it (shadow, snow, the islands of Star Tincture).
global uniform float snow_cover;
#include "res://trips/reality.gdshaderinc"
#include "res://trips/islands.gdshaderinc"
#include "res://room/land.gdshaderinc"

mat3 turn_x(float a) {
	return mat3(vec3(1.0, 0.0, 0.0), vec3(0.0, cos(a), sin(a)), vec3(0.0, -sin(a), cos(a)));
}

mat3 turn_y(float a) {
	return mat3(vec3(cos(a), 0.0, -sin(a)), vec3(0.0, 1.0, 0.0), vec3(sin(a), 0.0, cos(a)));
}

mat3 turn_z(float a) {
	return mat3(vec3(cos(a), sin(a), 0.0), vec3(-sin(a), cos(a), 0.0), vec3(0.0, 0.0, 1.0));
}

/// The frame of a limb that hangs down at rest and now points along `way`.
mat3 along(vec3 way) {
	vec3 y = -way;
	vec3 x = normalize(vec3(1.0, 0.0, 0.0002) - y * y.x);
	return mat3(x, y, cross(x, y));
}

/// Where the elbow or knee is, for a limb from `from` to `goal` of two parts of the same length. Brings the
/// goal within reach.
vec3 bend(vec3 from, inout vec3 goal, float part, vec3 pole) {
	vec3 way = goal - from;
	float far = max(length(way), 0.001);
	way /= far;
	far = min(far, part * 1.985);
	goal = from + way * far;
	vec3 off = pole - way * dot(pole, way);
	return from + way * far * 0.5 + normalize(off) * sqrt(part * part - far * far * 0.25);
}

/// Moves a point of a limb whose joint was at `rest`, now at `from`, over the elbow at `middle` to `goal`.
vec3 on_limb(vec3 v, vec3 rest, vec3 from, vec3 middle, vec3 goal, float part, out mat3 turned) {
	vec3 q = v - rest;
	mat3 upper = along(normalize(middle - from));
	mat3 lower = along(normalize(goal - middle));
	float below = smoothstep(part - 0.03, part + 0.03, -q.y);
	turned = below > 0.5 ? lower : upper;
	return mix(from + upper * q, middle + lower * (q + vec3(0.0, part, 0.0)), below);
}

/// They ride along with the island they stand on, and breathe with everything else.
vec3 with_the_land(vec3 v, mat4 model) {
	if (trip_islands > 0.0) {
		vec2 at = model[3].xz;
		vec3 isle = isle_find(at);
		v += inverse(mat3(model)) * isle_shift(isle.x, at, TIME);
	}
	if (trip_breathing > 0.0) {
		v += (inverse(model) * vec4(trip_breath((model * vec4(v, 1.0)).xyz, TIME), 0.0)).xyz;
	}
	return v;
}
