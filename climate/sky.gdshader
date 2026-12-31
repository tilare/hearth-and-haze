shader_type sky;
// Gradient sky with sun, moon, stars, banded clouds, aurora and lightning glow. On Star Tincture
// the one behind the ceiling comes down over all of it.
#include "res://trips/reality.gdshaderinc"

uniform vec3 top_color : source_color;
uniform vec3 horizon_color : source_color;
uniform vec3 ground_color : source_color;
uniform vec3 ground_horizon_color : source_color;
uniform vec3 cloud_color : source_color;
uniform vec3 sun_direction = vec3(0.0, 1.0, 0.0);
uniform vec3 sun_color : source_color;
uniform float sun_energy = 1.0;
uniform vec3 moon_direction = vec3(0.0, -1.0, 0.0);
uniform float moon : hint_range(0.0, 1.0) = 0.0;
uniform float stars : hint_range(0.0, 1.0) = 0.0;
uniform float overcast : hint_range(0.0, 1.0) = 0.0;
uniform float clouds : hint_range(0.0, 1.0) = 0.2;
uniform float aurora : hint_range(0.0, 1.0) = 0.0;
uniform float meteors : hint_range(0.0, 1.0) = 0.0;
/// One large meteor: its head, the end of its tail, and how bright it is.
uniform vec3 fireball_head = vec3(0.0, 1.0, 0.0);
uniform vec3 fireball_tail = vec3(0.0, 1.0, 0.0);
uniform float fireball : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 flash_direction = vec3(0.0, 0.2, -1.0);
/// Distance the clouds have traveled.
uniform float cloud_drift = 0.0;
uniform float seconds = 0.0;
/// Turns a direction into the frame of the stars, which go around the Unmoved Cat.
uniform mat3 star_frame = mat3(1.0);

const float MOON_SIZE = 0.05;

#include "res://climate/clouds.gdshaderinc"

float hash3(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

vec3 gradient(vec3 dir) {
	float height = 1.0 - acos(clamp(dir.y, -1.0, 1.0)) / (PI * 0.5);
	if (dir.y >= 0.0) {
		return mix(horizon_color, top_color, clamp(1.0 - pow(1.0 - height, 5.5), 0.0, 1.0));
	}
	// Haze lies over the edge of the land, so that no dark band shows between the mountains.
	return mix(horizon_color, mix(ground_horizon_color, ground_color, smoothstep(0.10, 0.45, -height)), smoothstep(0.03, 0.16, -height));
}

float star_field(vec3 dir) {
	vec3 p = dir * 95.0;
	vec3 cell = floor(p);
	float seed = hash3(cell);
	if (seed < 0.988) {
		return 0.0;
	}
	vec3 center = cell + 0.3 + 0.4 * vec3(hash3(cell + 7.0), hash3(cell + 13.0), hash3(cell + 29.0));
	float size = mix(0.07, 0.2, fract(seed * 917.0));
	float twinkle = 0.75 + 0.25 * sin(seconds * (1.0 + fract(seed * 331.0) * 2.0) + seed * 900.0);
	return smoothstep(size, size * 0.3, distance(p, center)) * twinkle * (0.4 + size * 6.0);
}

/// Whatever the Tankard spilled: a pale band that runs down and away from it.
/// `place` is in the frame of the stars, where the sky turns around -Z.
vec3 milk(vec3 place) {
	vec2 p = place.xy / max(1.0 - place.z, 0.2);
	// Straight across the sky, with a slow bend and a wider pool at the end.
	float along = dot(p, normalize(vec2(0.42, -0.9)));
	float across = dot(p, normalize(vec2(0.9, 0.42))) - 0.255 + 0.10 * sin(along * 3.1 + 0.6);
	float width = mix(0.045, 0.14, smoothstep(-0.05, 0.55, along));
	float band = exp(-across * across / (width * width)) * smoothstep(-0.03, 0.12, along);
	if (band < 0.01) {
		return vec3(0.0);
	}
	float curdled = fbm(p * 9.0 + 3.0);
	float dust = smoothstep(0.42, 0.7, fbm(p * 15.0 + 11.0));
	vec3 tint = mix(vec3(0.42, 0.45, 0.85), vec3(0.80, 0.76, 0.98), curdled);
	return tint * band * (0.35 + curdled) * (1.0 - 0.7 * dust) * 0.10;
}

/// One streak every so often, always over the valley.
float shooting_star(vec3 dir) {
	float slot = floor(seconds / 9.0);
	float t = fract(seconds / 9.0) * 9.0;
	if (t > 0.9 || hash(vec2(slot, 3.0)) < 0.35 || dir.z > -0.2) {
		return 0.0;
	}
	// Worked out on a flat plane to the north.
	vec2 point = dir.xy / -dir.z;
	vec2 from = vec2(mix(-0.8, 0.8, hash(vec2(slot, 1.0))), mix(0.45, 0.85, hash(vec2(slot, 2.0))));
	vec2 heading = normalize(vec2(hash(vec2(slot, 5.0)) - 0.5, -0.35));
	vec2 head = from + heading * t * 0.6;
	vec2 tail = from + heading * max(t - 0.3, 0.0) * 0.6;
	vec2 along = head - tail;
	float k = clamp(dot(point - tail, along) / max(dot(along, along), 0.0001), 0.0, 1.0);
	float off = distance(point, tail + along * k);
	return smoothstep(0.004 * k + 0.0005, 0.0, off) * k * smoothstep(0.9, 0.5, t) * 3.0;
}

/// Distance from a point to the line from `tail` to `head`, and how far along it that is.
vec2 streak(vec2 point, vec2 tail, vec2 head) {
	vec2 along = head - tail;
	float k = clamp(dot(point - tail, along) / max(dot(along, along), 0.000001), 0.0, 1.0);
	return vec2(distance(point, tail + along * k), k);
}

/// Many small streaks, all fleeing one place high above the valley.
vec3 meteor_shower(vec3 dir) {
	const vec2 RADIANT = vec2(0.15, 1.5);
	vec2 point = dir.xy / -dir.z;
	vec3 sum = vec3(0.0);
	for (int i = 0; i < 26; i++) {
		float id = float(i) + 1.0;
		float period = mix(1.3, 3.8, hash(vec2(id, 1.0)));
		float beat = seconds / period + hash(vec2(id, 2.0));
		float slot = floor(beat);
		float life = mix(0.45, 1.0, hash(vec2(id, slot + 4.0)));
		float t = fract(beat) * period / life;
		if (t > 1.0) {
			continue;
		}
		vec2 from = vec2(mix(-1.9, 1.9, hash(vec2(slot, id + 5.0))), mix(0.22, 0.95, hash(vec2(slot, id + 9.0))));
		vec2 heading = normalize(from - RADIANT) * mix(0.35, 0.8, hash(vec2(slot, id + 13.0)));
		vec2 head = from + heading * t;
		vec2 at = streak(point, from + heading * max(t - 0.45, 0.0), head);
		float light = smoothstep(0.0035 * at.y + 0.0006, 0.0, at.x) * at.y * at.y;
		light += 0.35 * exp(-distance(point, head) * 220.0);
		light *= smoothstep(0.0, 0.12, t) * smoothstep(1.0, 0.55, t) * mix(0.8, 3.2, hash(vec2(slot, id + 17.0)));
		vec3 tint = mix(vec3(0.62, 0.86, 1.0), vec3(1.0, 0.82, 0.58), step(0.68, hash(vec2(slot, id + 21.0))));
		sum += tint * light;
	}
	return sum;
}

/// The large one leaves a green-white head and a trail that glows on.
vec3 fireball_light(vec3 dir) {
	vec3 along = fireball_head - fireball_tail;
	float k = clamp(dot(dir - fireball_tail, along) / max(dot(along, along), 0.000001), 0.0, 1.0);
	// Back onto the sphere, or the middle of a long trail would dip below it.
	float off = distance(dir, normalize(fireball_tail + along * k));
	float near = distance(dir, fireball_head);
	vec3 trail = mix(vec3(1.0, 0.45, 0.2), vec3(0.75, 1.0, 0.9), k) * smoothstep(0.007 * k + 0.0008, 0.0, off) * k * 2.4;
	return trail + vec3(0.8, 1.0, 0.92) * (exp(-near * 160.0) * 5.0 + exp(-near * 22.0) * 0.12);
}

vec3 aurora_light(vec3 dir) {
	if (dir.y < 0.03) {
		return vec3(0.0);
	}
	vec3 sum = vec3(0.0);
	int layers = AT_CUBEMAP_PASS ? 10 : 36;
	for (int i = 0; i < layers; i++) {
		float level = float(i) / float(layers);
		vec2 p = dir.xz / (dir.y + 0.22) * (1.0 + level * 0.55);
		p.x += seconds * 0.012;
		float fold = noise(p * 1.1 + vec2(0.0, seconds * 0.03)) + 0.35 * noise(p * 3.7 - vec2(seconds * 0.05, 0.0));
		float curtain = pow(clamp(1.0 - abs(fold - 0.68) * 5.5, 0.0, 1.0), 2.0);
		float rays = 0.55 + 0.45 * noise(vec2(p.x * 11.0, p.y * 4.0) + seconds * 0.15);
		vec3 color = mix(vec3(0.12, 0.95, 0.55), vec3(0.55, 0.2, 0.95), smoothstep(0.1, 0.9, level));
		sum += color * curtain * rays * (1.0 - level * 0.75);
	}
	return sum * 2.1 / float(layers) * smoothstep(0.03, 0.25, dir.y);
}

void sky() {
	vec3 dir = EYEDIR;
	vec3 color = gradient(dir);
	float clear = 1.0 - overcast;
	float above = step(-0.01, dir.y);

	if (stars > 0.0 && dir.y > 0.0 && !AT_CUBEMAP_PASS) {
		float fade = stars * clear * smoothstep(0.0, 0.25, dir.y);
		color += vec3(0.85, 0.9, 1.0) * (star_field(star_frame * dir) + shooting_star(dir)) * fade;
		color += milk(star_frame * dir) * fade;
		if (meteors > 0.0 && dir.z < -0.2) {
			color += meteor_shower(dir) * meteors * stars * clear * smoothstep(0.02, 0.14, dir.y);
		}
		if (fireball > 0.0) {
			color += fireball_light(dir) * fireball * clear;
		}
	}
	if (aurora > 0.0) {
		color += aurora_light(dir) * aurora * stars;
	}

	// The moon: a pale disc with a few flat craters, lit from one side.
	float moon_angle = acos(clamp(dot(dir, moon_direction), -1.0, 1.0));
	if (moon > 0.0) {
		color += vec3(0.35, 0.42, 0.7) * moon * clear * 0.35 * exp(-moon_angle * 9.0) * above;
		if (moon_angle < MOON_SIZE && above > 0.5 && !AT_CUBEMAP_PASS) {
			vec3 side = normalize(cross(moon_direction, vec3(0.0, 1.0, 0.0)));
			vec2 face = vec2(dot(dir, side), dot(dir, cross(side, moon_direction))) / MOON_SIZE;
			float crater = step(0.62, noise(face * 2.6 + 4.0));
			float shade = smoothstep(1.02, 0.94, length(face - vec2(-0.42, 0.2)) * 0.85);
			vec3 surface = vec3(0.96, 0.95, 0.88) * mix(1.0, 0.8, crater) * mix(0.12, 1.5, shade);
			color = mix(color, surface, smoothstep(MOON_SIZE, MOON_SIZE * 0.94, moon_angle) * moon * mix(0.1, 1.0, clear));
		}
	}

	float sun_angle = acos(clamp(dot(dir, sun_direction), -1.0, 1.0));
	vec3 sunlight = sun_color * sun_energy;
	float halo = exp(-sun_angle * 7.0) * 0.32 + exp(-sun_angle * 26.0) * 0.6;
	color += sunlight * halo * clear * above * 0.42;
	if (!AT_CUBEMAP_PASS) {
		color = mix(color, sunlight * 1.4, smoothstep(0.034, 0.029, sun_angle) * clear * above * step(0.01, sun_energy));
	}

	if (dir.y > 0.0 && clouds + overcast > 0.0) {
		float shape = cloud_shape(dir, cloud_drift);
		float edge = cloud_edge(clouds, overcast);
		float amount = smoothstep(edge, edge + 0.07, shape);
		// Flat steps of tone, to sit with the faceted world below.
		float tone = floor(clamp((shape - edge) * 3.2, 0.0, 0.99) * 4.0) / 3.0;
		vec3 lit = cloud_color + sunlight * 0.10 * clear * exp(-sun_angle * 2.2);
		vec3 cloud = mix(lit, cloud_color * 0.62, tone);
		color = mix(color, cloud, amount * smoothstep(0.0, 0.14, dir.y) * mix(0.72, 0.96, overcast));
	}
	// Far haze joins the clouds to the horizon.
	color = mix(color, cloud_color * 0.86, overcast * 0.85 * exp(-max(dir.y, 0.0) * 7.0));

	float near_bolt = exp(-acos(clamp(dot(dir, normalize(flash_direction)), -1.0, 1.0)) * 2.4);
	color += vec3(0.72, 0.76, 1.0) * flash * (near_bolt * 1.1 + 0.12);
	if (trip_cosmos > 0.0) {
		// From straight above down to below the horizon, a little behind the roof.
		float edge = mix(1.3, -1.4, smoothstep(0.1, 1.0, TRIP_OPENED)) + (trip_noise(dir * 5.0 + TIME * 0.05) - 0.5) * 0.35;
		float gone = smoothstep(edge, edge + 0.05, dir.y);
		if (gone > 0.0) {
			color = mix(color, trip_cosmos_light(dir, TIME), gone);
		}
		color += vec3(0.45, 0.35, 1.0) * smoothstep(edge - 0.10, edge, dir.y) * (1.0 - gone) * 0.8;
	}
	COLOR = color;
}
