// Somebody appears: the wizard is drawn upward out of a point of light. Everything above the front
// is a thin glowing flame until the front has passed it. Only shape and light, nothing is cut out,
// so it costs nothing once `arrived` is 1.

uniform float arrived = 1.0;
varying float arriving;

const float ARRIVING_TALL = 2.75;
const vec3 ARRIVING_LIGHT = vec3(0.14, 0.95, 0.82);

vec3 arrive_at(vec3 place, float time) {
	float front = arrived * ARRIVING_TALL + 0.04 * sin(atan(place.z, place.x) * 3.0 + time * 6.0);
	float over = max(place.y - front, 0.0);
	float narrow = exp(-over * 6.0) * smoothstep(0.0, 0.10, arrived);
	return vec3(place.x * narrow, min(place.y, front) + over * 0.45 * smoothstep(0.0, 0.2, arrived), place.z * narrow);
}

float arriving_glow(float height) {
	return smoothstep(-0.55, 0.02, height - arrived * ARRIVING_TALL);
}
