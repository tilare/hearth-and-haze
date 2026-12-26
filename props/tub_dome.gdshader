shader_type spatial;
// The soap bubble over the hot tub, cut off by its rim. Related to the film across the arch
// (arch_ward.gdshader), but round, so it always shows its colors along the outline.
// Positions are in meters, in the space of the tub.
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

#include "res://trips/reality.gdshaderinc"

const int RIPPLES = 12;
const vec3 MIDDLE = vec3(0.0, 1.55, 0.0);
const float RADIUS = 1.32;
const float RIM_AT = 0.95;
const float RIPPLE_SPEED = 0.85;
const float RIPPLE_SECONDS = 2.6;
/// The farthest place on the film as seen from any other.
const float ALL = 2.75;

/// How far the film has grown from `origin`, and how far it has burst from there.
uniform float spread = 0.0;
uniform float burst = 0.0;
uniform vec3 origin = vec3(0.84, 1.1, 0.84);
/// Place and seconds since the touch; and how strong it was.
uniform vec4 touches[RIPPLES];
uniform float strengths[RIPPLES];
uniform float rain = 0.0;
uniform vec3 sky : source_color = vec3(0.5, 0.6, 0.8);
uniform vec3 edge_color : source_color = vec3(0.25, 0.85, 0.78);

varying vec3 place;
varying vec3 world;
varying vec3 outward;

void vertex() {
	vec3 out_from_middle = normalize(VERTEX);
	// Young bubbles wobble, old ones only breathe.
	float young = 1.0 - smoothstep(0.55, 1.0, spread);
	float sway = sin(TIME * 0.9 + out_from_middle.y * 3.0 + out_from_middle.x * 2.0) * 0.008
			+ sin(TIME * 7.0 + out_from_middle.x * 4.0 + out_from_middle.y * 5.0) * 0.05 * young;
	VERTEX += out_from_middle * sway * smoothstep(-0.45, 0.2, out_from_middle.y);
	place = VERTEX + MIDDLE;
	outward = normalize(mat3(MODEL_MATRIX) * out_from_middle);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 film_color(float thickness) {
	return 0.68 + 0.32 * cos(TAU * (thickness * vec3(1.0, 1.22, 1.46) + vec3(0.0, 0.30, 0.55)));
}

/// Drops that run down the outside.
float running(vec3 p) {
	float turn = atan(p.x, p.z) * 14.0;
	float column = floor(turn);
	float own = trip_hash(vec3(column, 3.0, 7.0));
	float steep = acos(clamp((p.y - MIDDLE.y) / RADIUS, -1.0, 1.0));
	float down = -steep * 1.5 + TIME * (0.10 + 0.22 * own) + own * 17.0;
	if (trip_hash(vec3(column, floor(down), 1.0)) > rain * 0.6) {
		return 0.0;
	}
	float wide = max(length(p.xz), 0.02) / 14.0;
	float lane = (fract(turn) - 0.5) * wide + 0.010 * sin(steep * 12.0 + own * 40.0);
	float way = fract(down);
	float bead = smoothstep(0.011, 0.004, length(vec2(lane, (way - 0.88) * 0.8)));
	float tail = smoothstep(0.004, 0.0, abs(lane)) * smoothstep(0.88, 0.84, way) * smoothstep(0.3, 0.84, way);
	return (bead + tail * 0.35) * smoothstep(0.15, 0.4, steep);
}

float spray(vec3 p) {
	vec3 cell = floor(p * 22.0);
	float own = trip_hash(cell);
	float size = 0.34 * fract(own * 57.0) * step(0.45, own);
	return smoothstep(size, size * 0.5, distance(fract(p * 22.0), vec3(0.5))) * step(0.01, size);
}

void fragment() {
	if (place.y < RIM_AT - 0.015) {
		discard;
	}
	vec3 drift = place * 1.05 + vec3(0.0, TIME * 0.05, TIME * 0.07);
	float swirl = trip_noise(drift + 1.6 * trip_noise(drift * 0.7 + 9.0));

	vec3 slope = (vec3(swirl, trip_noise(drift + 31.0), trip_noise(drift + 57.0)) - 0.5) * 0.20;
	float light = 0.0;
	for (int i = 0; i < RIPPLES; i++) {
		if (strengths[i] <= 0.0 || touches[i].w > RIPPLE_SECONDS) {
			continue;
		}
		vec3 away = place - touches[i].xyz;
		float reach = length(away);
		float behind = touches[i].w * RIPPLE_SPEED - reach;
		float fading = 1.0 - touches[i].w / RIPPLE_SECONDS;
		float train = smoothstep(-0.03, 0.02, behind) * exp(-max(behind, 0.0) * 7.0) * fading * fading * strengths[i];
		float wave = cos(behind * 46.0);
		light += train * (0.12 + 0.88 * pow(0.5 + 0.5 * wave, 3.0));
		slope += away / max(reach, 0.01) * wave * train * 0.6;
	}

	float far = distance(place, origin);
	far += min(far, 0.6) * 0.35 * (trip_noise(vec3(place * 2.6 + TIME * 1.1)) - 0.5);
	float grown = 1.0 - smoothstep(-0.02, 0.02, far - spread * ALL);
	float brim = exp(-abs(far - spread * ALL) * 16.0) * step(0.001, spread) * step(spread, 0.999);
	float torn = burst * ALL;
	float left = burst > 0.0 ? smoothstep(-0.01, 0.03, far - torn) : 1.0;
	float droplets = burst > 0.0 ? spray(place) * smoothstep(0.6, 0.0, abs(far - torn + 0.22)) : 0.0;
	float whole = grown * left;

	vec3 toward = normalize(CAMERA_POSITION_WORLD - world);
	vec3 normal = normalize(outward + mat3(MODEL_MATRIX) * slope);
	float facing = abs(dot(normal, toward));
	float glancing = pow(1.0 - facing, 2.6);
	vec3 rainbow = film_color(1.1 + swirl * 1.5 + place.y * 0.35 + glancing * 1.3 + light * 0.4);

	// The sky in the film: once upright on the near side, once upside down on the far one.
	vec3 mirrored = reflect(-toward, normal * sign(dot(normal, toward)));
	float window = smoothstep(0.30, 0.42, mirrored.y) * smoothstep(0.92, 0.80, mirrored.y) * (0.5 + 0.5 * swirl);
	float seam = exp(-max(place.y - RIM_AT, 0.0) * 34.0);
	float sheen = 0.020 + 0.42 * glancing + 0.05 * seam;
	float drops = rain > 0.01 ? running(place) * 0.45 : 0.0;
	vec3 color = rainbow * sheen * (0.55 + 0.45 * sky) + sky * window * 0.10;
	float cover = sheen * 0.8 + window * 0.05;
	color += mix(edge_color, rainbow, 0.45) * light * 0.9 + vec3(0.75, 0.95, 1.0) * drops + edge_color * seam * 0.22;
	cover += light * 0.5 + drops * 0.7 + seam * 0.2;
	color *= whole;
	cover *= whole;
	float tear = (brim + (burst > 0.0 && burst < 1.0 ? exp(-abs(far - torn) * 20.0) : 0.0) + droplets) * step(burst, 0.999);
	color += mix(edge_color, vec3(1.0), 0.35) * tear * 1.2;
	cover += tear * 0.8;

	cover = clamp(cover, 0.0, 1.0);
	ALBEDO = color / max(cover, 0.001);
	ALPHA = cover;
}
