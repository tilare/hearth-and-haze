shader_type spatial;
render_mode cull_disabled;
// The wizard and everything worn, in one go: COLOR.a says which color of the outfit a place has, COLOR.rgb how
// light it is there (.5 leaves the color as it is). UV and UV2.x are the place at rest, in meters, so the grain
// stays on the cloth when it moves. Made by dev/wizard56/make.py, where IDS names the colors.

const int COLORS = 29;
uniform vec3 colors[COLORS] : source_color;
/// Roughness, metal, sheen of cloth, light of its own (below 0: this color is left out, as if nobody were there).
uniform vec4 nature[COLORS];
/// How strongly the grain shows.
uniform float marks : hint_range(0.0, 2.0) = 1.0;
/// The hat's lining reaches down onto the head. With nobody below it, that part is tucked up into the hat.
uniform bool tucked = false;
#include "res://trips/reality.gdshaderinc"

const float MARKS_END = 5.0;
const float BRIM = 1.74;
const float HEAD = 0.16;

varying flat vec3 dye;
varying flat vec4 made_of;
varying vec3 own_place;

void vertex() {
	int id = clamp(int(round(COLOR.a * 255.0 / 8.0)), 0, COLORS - 1);
	dye = colors[id];
	made_of = nature[id];
	own_place = vec3(UV, UV2.x);
	if (made_of.w < 0.0) {
		// All of it in one point below the robe, so nothing is drawn.
		VERTEX = vec3(0.0, 0.8, 0.0);
	}
	if (tucked && VERTEX.y > 1.5 && VERTEX.y < BRIM && length(VERTEX.xz) < HEAD) {
		VERTEX.y = 2.0 * BRIM - VERTEX.y;
	}
}

void fragment() {
	vec3 paint = max(COLOR.rgb, vec3(0.0)) * 2.0;
	float near = 1.0 - smoothstep(MARKS_END * 0.4, MARKS_END, length(VERTEX));
	float mark = 0.0;
	if (near > 0.0) {
		mark = (trip_noise(own_place * 11.0) - 0.5) * 0.24 + (trip_noise(own_place * 42.0 + 5.0) - 0.5) * 0.12;
		mark += (trip_noise(own_place * 240.0) - 0.5) * 0.10 * made_of.z;
		mark *= near * marks;
	}
	ALBEDO = dye * paint * (1.0 + mark * vec3(1.0, 0.94, 0.84));
	ROUGHNESS = clamp(made_of.x - mark * 0.4, 0.05, 1.0);
	METALLIC = made_of.y;
	SPECULAR = 0.35;
	// Light gets caught in the nap of cloth seen from the side.
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO += dye * edge * made_of.z * 0.55;
	EMISSION = dye * made_of.w;
}
