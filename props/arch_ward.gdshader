shader_type spatial;
// A film like that of a soap bubble, stretched across the balcony arch. Straight on it is
// nearly nothing; from the side it shows its colors, and wherever it is touched it lights up.
// Positions are in meters, from the middle of the sill.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://trips/reality.gdshaderinc"

const int RIPPLES = 12;
const float HALF_WIDTH = 1.2;
const float SPRING = 2.2;
/// The arch is cut with straight sides, a little inside the full circle.
const float CROWN = 1.185;
const float RIPPLE_SPEED = 0.85;
const float RIPPLE_SECONDS = 2.6;
const float ALL = 4.2;

/// How far the film has grown from `origin`, and how far it has burst from there.
uniform float spread = 0.0;
uniform float burst = 0.0;
uniform vec2 origin = vec2(0.0, 1.5);
/// The line of light the wand draws along the stone, and how bright it is.
uniform float traced = 0.0;
uniform float rim = 0.0;
/// Place, seconds since the touch, strength.
uniform vec4 touches[RIPPLES];
/// Whoever stands close: place and nearness.
uniform vec3 visitor = vec3(0.0);
uniform float rain = 0.0;
uniform vec3 edge_color : source_color = vec3(0.25, 0.85, 0.78);

varying vec2 place;
varying vec3 world;

void vertex() {
	place = VERTEX.xy + vec2(0.0, 1.7);
	float slack = sin(place.x * 1.309 + 1.571) * sin(clamp(place.y / 3.4, 0.0, 1.0) * PI);
	VERTEX.z += slack * 0.018 * sin(TIME * 0.9 + place.y * 1.7 + place.x);
	if (trip_breathing > 0.0) {
		VERTEX += trip_breath((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, TIME);
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

/// Meters to the stone, negative inside it.
float to_stone(vec2 p) {
	return p.y < SPRING ? HALF_WIDTH - abs(p.x) : CROWN - length(p - vec2(0.0, SPRING));
}

/// Way along the stone, from the left foot over the crown to the right, from 0 to 1.
float along_stone(vec2 p) {
	float arc = PI * HALF_WIDTH;
	float way = p.x < 0.0 ? p.y : SPRING * 2.0 + arc - p.y;
	if (p.y > SPRING) {
		way = SPRING + (PI - atan(p.y - SPRING, p.x)) * HALF_WIDTH;
	}
	return way / (SPRING * 2.0 + arc);
}

vec3 film_color(float thickness) {
	return 0.68 + 0.32 * cos(TAU * (thickness * vec3(1.0, 1.22, 1.46) + vec3(0.0, 0.30, 0.55)));
}

/// Drops that run down the outside.
float running(vec2 p) {
	float column = floor(p.x / 0.09);
	float own = trip_hash(vec3(column, 3.0, 7.0));
	float down = p.y / 0.8 + TIME * (0.16 + 0.3 * own) + own * 17.0;
	float lane = (fract(p.x / 0.09) - 0.5) * 0.09 + 0.012 * sin(p.y * 9.0 + own * 40.0);
	if (trip_hash(vec3(column, floor(down), 1.0)) > rain * 0.55) {
		return 0.0;
	}
	float way = fract(down);
	float bead = smoothstep(0.011, 0.004, length(vec2(lane, (way - 0.12) * 0.8)));
	float tail = smoothstep(0.004, 0.0, abs(lane)) * smoothstep(0.12, 0.16, way) * smoothstep(0.7, 0.16, way);
	return bead + tail * 0.35;
}

/// Round droplets of all sizes, scattered.
float spray(vec2 p) {
	vec2 cell = floor(p * 26.0);
	float own = trip_hash(vec3(cell, 5.0));
	vec2 middle = 0.3 + 0.4 * vec2(trip_hash(vec3(cell, 11.0)), trip_hash(vec3(cell, 17.0)));
	float size = 0.28 * fract(own * 57.0) * step(0.45, own);
	return smoothstep(size, size * 0.5, distance(fract(p * 26.0), middle)) * step(0.01, size);
}

void fragment() {
	float stone = to_stone(place);
	if (stone < -0.03) {
		discard;
	}
	vec3 drift = vec3(place * 1.15, TIME * 0.09);
	float swirl = trip_noise(drift + 1.6 * trip_noise(drift * 0.7 + 9.0));

	// Rings of light run out from every touch and tilt the film as they pass.
	vec2 slope = vec2(swirl - 0.5, trip_noise(drift + 31.0) - 0.5) * 0.22;
	float light = 0.0;
	for (int i = 0; i < RIPPLES; i++) {
		if (touches[i].w <= 0.0 || touches[i].z > RIPPLE_SECONDS) {
			continue;
		}
		vec2 away = place - touches[i].xy;
		float reach = length(away);
		float behind = touches[i].z * RIPPLE_SPEED - reach;
		float fading = 1.0 - touches[i].z / RIPPLE_SECONDS;
		float train = smoothstep(-0.03, 0.02, behind) * exp(-max(behind, 0.0) * 7.0) * fading * fading * touches[i].w;
		float wave = cos(behind * 46.0);
		light += train * (0.12 + 0.88 * pow(0.5 + 0.5 * wave, 3.0));
		slope += away / max(reach, 0.01) * wave * train * 0.7;
	}

	float far = distance(place, origin);
	far += min(far, 0.6) * 0.4 * (trip_noise(vec3(place * 2.6, TIME * 1.4)) - 0.5);
	float grown = 1.0 - smoothstep(-0.02, 0.02, far - spread * ALL);
	float brim = exp(-abs(far - spread * ALL) * 16.0) * step(0.001, spread) * step(spread, 0.999);
	// It bursts from the touch, and the torn brim breaks into droplets.
	float torn = burst * ALL;
	float left = burst > 0.0 ? smoothstep(-0.01, 0.03, far - torn) : 1.0;
	float droplets = burst > 0.0 ? spray(place) * smoothstep(0.6, 0.0, abs(far - torn + 0.22)) : 0.0;
	float whole = grown * left;

	vec3 toward = normalize(CAMERA_POSITION_WORLD - world);
	float facing = abs(dot(normalize(vec3(-slope, 1.0)), toward));
	float glancing = pow(1.0 - facing, 2.5);
	vec3 rainbow = film_color(1.1 + swirl * 1.5 + place.y * 0.22 + glancing * 1.3 + light * 0.4);

	float body = visitor.z * exp(-pow(length((place - visitor.xy) * vec2(1.0, 0.5)) * 2.2, 2.0));
	float near_stone = exp(-max(stone, 0.0) * 13.0);
	float sheen = 0.018 + 0.34 * glancing + 0.06 * near_stone + 0.10 * body * (0.5 + swirl);
	float drops = rain > 0.01 ? running(place) * 0.45 : 0.0;
	vec3 color = rainbow * sheen;
	float cover = sheen;
	color += mix(edge_color, rainbow, 0.45) * light * 1.1 + vec3(0.75, 0.95, 1.0) * drops;
	cover += light * 0.55 + drops * 0.7;
	color *= whole;
	cover *= whole;
	float tear = (brim + (burst > 0.0 && burst < 1.0 ? exp(-abs(far - torn) * 20.0) : 0.0) + droplets) * step(burst, 0.999);
	color += mix(edge_color, vec3(1.0), 0.35) * tear * 1.3;
	cover += tear * 0.8;

	// The seam where the film holds on to the stone, drawn by the wand.
	float way = along_stone(place);
	float drawn = smoothstep(traced + 0.004, traced - 0.004, way) * step(0.001, traced);
	float tip = exp(-abs(way - traced) * 60.0) * step(0.001, traced) * step(traced, 0.999);
	float seam = exp(-max(stone, 0.0) * 42.0) * (0.75 + 0.25 * sin(way * 90.0 - TIME * 1.6));
	float edge = (seam * drawn * 0.65 + tip * near_stone * 2.6) * rim;
	color += edge_color * edge * 1.4;
	cover += edge;

	cover = clamp(cover, 0.0, 1.0);
	ALBEDO = color / max(cover, 0.001);
	ALPHA = cover;
}
