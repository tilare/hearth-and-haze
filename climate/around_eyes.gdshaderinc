// For everything that falls or drifts outside: a box of air that goes along with whoever looks.
// A particle that leaves it on one side is drawn on the other, so there is weather on all sides
// of the tower, however few particles there are. Particles keep their place in the world while the
// eyes move. Nothing is drawn inside the tower or under its roof.

/// Size of the box in meters. 0 along an axis leaves that axis alone.
uniform vec3 around = vec3(0.0);

/// The tower and the cone on it.
const float TOWER_RADIUS = 6.1;
const float ROOF_RADIUS = 6.7;
const float ROOF_FROM = 4.1;
const float ROOF_HEIGHT = 7.2;

mat4 beside_eyes(mat4 model, vec3 eyes, out float edge) {
	vec3 size = max(around, vec3(0.001));
	vec3 off = model[3].xyz - eyes;
	vec3 wrapped = mod(off + size * 0.5, size) - size * 0.5;
	vec3 used = step(vec3(0.001), around);
	model[3].xyz = eyes + mix(off, wrapped, used);
	// Fades out toward the faces of the box, where things change sides.
	vec3 share = abs(wrapped) / size * 2.0 * used;
	edge = 1.0 - smoothstep(0.72, 1.0, max(share.x, max(share.y, share.z)));
	return model;
}

/// Middle and radius of the dome over the hot tub, 0 without one.
global uniform vec4 tub_dome;

/// Also true under the dome over the hot tub.
bool in_tower(vec3 place) {
	if (distance(place, tub_dome.xyz) < tub_dome.w) {
		return true;
	}
	float out_from_middle = length(place.xz);
	return (place.y < ROOF_FROM + 0.1 && out_from_middle < TOWER_RADIUS)
			|| (place.y >= ROOF_FROM && out_from_middle < ROOF_RADIUS * (1.0 - (place.y - ROOF_FROM) / ROOF_HEIGHT));
}
