shader_type sky;
// Gradient sky with sun and moon, painted clouds, stars, aurora and lightning glow. On Star Tincture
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
/// What a thunderstorm's clouds are made of.
uniform vec3 storm_color : source_color = vec3(0.2);
uniform float clouds : hint_range(0.0, 1.0) = 0.2;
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

/// How far the moon has waxed: 0 dark, 0.5 full, 1 dark again.
uniform float moon_age = 0.5;

#include "res://climate/clouds.gdshaderinc"
#include "res://climate/sun.gdshaderinc"
#include "res://climate/moon.gdshaderinc"
#include "res://climate/aurora.gdshaderinc"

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

void sky() {
	vec3 dir = EYEDIR;
	vec3 color = gradient(dir);
	float covered_here = storm_cover(dir, cloud_drift, overcast);
	float clear = 1.0 - covered_here;
	// How much of the clouds here belongs to a thunderstorm.
	float stormy = storm_sky.w * covered_here;
	float above = step(-0.01, dir.y);
	float sun_angle = acos(clamp(dot(dir, sun_direction), -1.0, 1.0));
	float burning = fire * clear;
	if (burning > 0.0) {
		color = mix(color, fire_sky(dir, color, sun_angle), clear);
	}

	float moon_angle = acos(clamp(dot(dir, moon_direction), -1.0, 1.0));
	if (stars > 0.0 && dir.y > 0.0 && !AT_CUBEMAP_PASS) {
		// No star stands before the dark part of the moon.
		float fade = stars * clear * smoothstep(0.0, 0.25, dir.y) * smoothstep(moon_size * 0.98, moon_size, moon_angle);
		color += vec3(0.85, 0.9, 1.0) * (star_field(star_frame * dir) + shooting_star(dir)) * fade;
		color += milk(star_frame * dir) * fade;
		if (meteors > 0.0 && dir.z < -0.2) {
			color += meteor_shower(dir) * meteors * stars * clear * smoothstep(0.02, 0.14, dir.y);
		}
		if (fireball > 0.0) {
			color += fireball_light(dir) * fireball * clear;
		}
	}
	if (aurora_state.x > 0.0) {
		vec3 curtains = aurora_curtains(dir, AT_CUBEMAP_PASS ? 6 : 10 + int(8.0 * aurora_state.y), AT_CUBEMAP_PASS ? 0.5 : aurora_lot(FRAGCOORD.xy));
		// The blue of the night gives way behind it, or its colors would turn pale.
		color = color / (1.0 + 2.2 * max(curtains.r, curtains.g)) + curtains;
	}

	if (moon > 0.0) {
		float full = 1.0 - abs(moon_age - 0.5) * 2.0;
		vec3 glow = vec3(0.34, 0.42, 0.72) * (0.30 * exp(-moon_angle * 8.0) + 0.26 * exp(-max(moon_angle - moon_size, 0.0) * 42.0));
		if (!AT_CUBEMAP_PASS) {
			glow += moon_ice(moon_angle) * moon_ring * 0.10 * smoothstep(0.02, 0.25, dir.y);
		}
		color += glow * moon_light * moon * clear * mix(0.35, 1.0, full) * above;
		if (!AT_CUBEMAP_PASS) {
			vec3 side = normalize(cross(moon_direction, vec3(0.0, 1.0, 0.0)));
			vec2 face = vec2(dot(dir, side), dot(dir, cross(side, moon_direction))) / moon_size;
			// Taken here, where all of the sky passes, or the edge would show.
			vec2 along_x = dFdx(face);
			vec2 along_y = dFdy(face);
			if (moon_angle < moon_size * 1.02 && above > 0.5) {
				vec4 painted = moon_face(face, moon_age, along_x, along_y);
				color = mix(color, painted.rgb, painted.a * moon * mix(0.1, 1.0, clear));
			}
		}
	}

	// The sun: glare by day, a wide golden glow while it is low. Its rays reach over the clouds behind it.
	vec3 sunlight = sun_color * sun_energy;
	float low = smoothstep(0.55, 0.10, sun_direction.y) * smoothstep(-0.10, 0.02, sun_direction.y);
	vec3 fire_here = burning > 0.0 ? fire_color(fire_reach(dir, sun_angle)) * mix(1.0, 0.16, dusk) : vec3(0.0);
	float unhidden = (1.0 - sun_hidden) * (1.0 - dark_glass);
	vec2 sun_at = vec2(0.0);
	if (sun_angle < SUN_SIZE * 14.0) {
		vec3 aside = normalize(cross(sun_direction, vec3(0.0, 1.0, 0.0)));
		sun_at = vec2(dot(dir, aside), dot(dir, cross(aside, sun_direction))) / SUN_SIZE;
	}
	if (sun_energy > 0.01) {
		color += sun_glare(sun_angle, low, sunlight * 0.42) * (1.0 - 0.75 * sun_shadow(sun_at)) * min(sun_energy, 1.0) * unhidden * clear * above;
	}
	vec3 rays = vec3(0.0);
	if (!AT_CUBEMAP_PASS && (sun_energy > 0.01 || burning > 0.0) && sun_angle < 1.3) {
		vec3 beside = normalize(cross(sun_direction, vec3(0.0, 1.0, 0.0)));
		vec2 around = normalize(vec2(dot(dir, beside), dot(dir, cross(beside, sun_direction))) + 0.00001);
		float shafts = sun_rays(dir, sun_direction, sun_angle, around, seconds, cloud_drift, cloud_edge(clouds, covered_here));
		rays = mix(sunlight * 0.032, mix(vec3(1.0, 0.36, 0.06), vec3(0.70, 0.10, 0.04), afterglow) * 0.42, max(fire, low * 0.35)) * (1.0 - dusk) * unhidden * shafts * clear * above;
		color += rays;
		if (sun_dogs > 0.0 && sun_angle > 0.3 && sun_angle < 0.7) {
			color += sun_ice(dir, sun_direction, sun_angle) * mix(vec3(1.0), sunlight, 0.5) * sun_dogs * 0.55 * clear * above;
		}
	}

	if (storm_sky.z * storm_sky.w > 0.0 && !AT_CUBEMAP_PASS) {
		vec3 toward = sun_energy > 0.05 ? sun_direction : moon_direction;
		float from_left = clamp((atan(toward.x, -toward.z) - STORM_COMPASS) * 1.3, -0.9, 0.9);
		vec4 tower = storm_tower(dir, seconds, normalize(vec2(from_left, 0.45 + max(toward.y, 0.0))));
		if (tower.a > 0.0) {
			float facing = smoothstep(-0.75, 0.80, tower.x);
			vec3 lit = cloud_color * 1.02 + sunlight * 0.07;
			vec3 shade = mix(storm_color * 0.95, horizon_color, 0.20);
			lit = mix(lit, fire_here * mix(1.55, 0.95, afterglow) + 0.02 * (1.0 - dusk), burning * 0.85);
			vec3 cloud = mix(shade, lit, facing * mix(0.45, 1.0, tower.y));
			// Lightning shows its heads from within.
			float near_flash = acos(clamp(dot(dir, normalize(flash_direction)), -1.0, 1.0));
			cloud += vec3(0.62, 0.66, 1.0) * flash * exp(-near_flash * near_flash * 22.0) * (0.55 + 0.8 * facing);
			vec3 feet = mix(horizon_color, color, 0.5);
			color = mix(color, mix(feet, cloud, smoothstep(0.02, 0.24, dir.y)), tower.a * storm_sky.w * smoothstep(0.0, 0.05, dir.y));
		}
	}

	if (dir.y > 0.0 && clouds + covered_here > 0.0) {
		vec2 p = cloud_place(dir, cloud_drift);
		float shape = cloud_at(p);
		float edge = cloud_edge(clouds, covered_here);
		float amount = smoothstep(edge, edge + 0.09, shape);
		if (amount > 0.0) {
			// Painted light: whichever side of a head turns to the sun, or by night to the moon.
			vec3 toward = sun_energy > 0.05 ? sun_direction : moon_direction;
			vec2 light_at = p + normalize(cloud_place(normalize(vec3(toward.x, max(toward.y, 0.05), toward.z)), cloud_drift) - p + 0.0001) * 0.10;
			float turned = AT_CUBEMAP_PASS ? 0.0 : (shape - cloud_at(light_at)) * 6.0;
			float thick = smoothstep(edge, edge + mix(0.32, 0.75, covered_here), shape);
			float near_sun = exp(-sun_angle * 2.2) * clear;
			vec3 lit = cloud_color * 0.94 + sunlight * (0.03 * clear + 0.10 * near_sun);
			vec3 shade = cloud_color * mix(vec3(0.52, 0.55, 0.68), vec3(0.66), covered_here);
			// In the evening they burn from below: gold near the sun, coral and rose further off, dusk in their folds.
			lit = mix(lit, fire_here * mix(1.35, 0.95, afterglow) + 0.02 * (1.0 - dusk), burning * 0.90);
			shade = mix(shade, mix(vec3(0.085, 0.032, 0.105), fire_here, 0.28) * mix(1.0, 0.7, afterglow) * mix(1.0, 0.35, dusk), burning * 0.85);
			if (stormy > 0.0) {
				// Heavy and dark, with a shimmer of green where light still gets through.
				lit = mix(lit, storm_color * 1.35, stormy * (1.0 - 0.45 * burning));
				shade = mix(shade, storm_color * vec3(0.60, 0.68, 0.70), stormy);
			}
			vec3 cloud = mix(lit, shade, clamp(thick * 0.62 - turned * 0.55 + 0.10, 0.0, 1.0));
			// The rim shines where the sun or moon is behind it.
			cloud += (sunlight * near_sun * 0.22 + vec3(0.95, 0.27, 0.02) * burning * (1.0 - dusk) * exp(-sun_angle * 4.5) + (vec3(0.105, 0.126, 0.193) * exp(-moon_angle * 5.0) + (AT_CUBEMAP_PASS ? vec3(0.0) : moon_corona(moon_angle) * 0.75)) * moon_light * moon * clear) * (1.0 - thick) * (1.0 - thick);
			color = mix(color, cloud, amount * smoothstep(0.0, 0.14, dir.y) * mix(0.86, 0.96, covered_here));
		}
	}
	if (dir.y > -0.02 && dir.y < 0.60 && clouds > 0.0 && covered_here < 0.65 && !AT_CUBEMAP_PASS) {
		vec4 heap = cloud_heaps(dir, cloud_drift, clouds * clear);
		if (heap.a > 0.0) {
			// Light falls from above and from the side of the sun.
			vec2 way = normalize(vec2(dot(sun_direction, normalize(vec3(-dir.z, 0.0, dir.x))) * 1.3, max(sun_direction.y, 0.0) + 0.45));
			float facing = smoothstep(-0.50, 0.75, dot(heap.xy, way));
			float near_sun = exp(-sun_angle * 2.6) * clear;
			vec3 lit = cloud_color * 0.95 + sunlight * (0.03 + 0.10 * near_sun);
			vec3 shade = mix(horizon_color, cloud_color, 0.35) * vec3(0.58, 0.62, 0.76);
			lit = mix(lit, fire_here * mix(1.45, 0.90, afterglow) + 0.02 * (1.0 - dusk), burning * 0.88);
			shade = mix(shade, mix(vec3(0.090, 0.038, 0.115), fire_here, 0.26) * mix(1.0, 0.7, afterglow) * mix(1.0, 0.35, dusk), burning * 0.86);
			vec3 cloud = mix(shade, lit, clamp(facing * 0.85 + heap.z * 0.20, 0.0, 1.0));
			// Their feet stand in the haze.
			vec3 feet = mix(horizon_color, color, burning);
			color = mix(color, mix(feet, cloud, smoothstep(0.02, 0.20, dir.y) * 0.80 + 0.18), heap.a * smoothstep(0.65, 0.15, covered_here) * smoothstep(0.0, 0.16, clouds));
		}
	}
	if (!AT_CUBEMAP_PASS && sun_energy > 0.01) {
		// Before thin clouds, behind thick ones.
		float covered = smoothstep(cloud_edge(clouds, covered_here), cloud_edge(clouds, covered_here) + 0.16, cloud_shape(dir, cloud_drift)) * step(0.001, clouds);
		if (sun_angle < SUN_SIZE * 14.0) {
			if (sun_hidden > 0.0) {
				float seen = clear * above * (1.0 - 0.75 * covered) * (1.0 - dark_glass);
				color += sun_corona(sun_at, seconds) * sun_moon.z * seen;
				// The moon itself is as dark as the sky lets it be.
				color = mix(color, vec3(0.008, 0.010, 0.022), sun_shadow(sun_at) * sun_moon.z * seen);
				color += vec3(7.0, 6.6, 6.0) * sun_bead(sun_at) * seen;
			}
		}
		if (sun_angle < SUN_SIZE * 1.3) {
			vec3 beside = normalize(cross(sun_direction, vec3(0.0, 1.0, 0.0)));
			vec4 face = sun_face(dir, beside, cross(beside, sun_direction), sun_direction, sunlight, seconds);
			face.a *= 1.0 - sun_shadow(sun_at);
			face.rgb = mix(face.rgb, vec3(0.10, 2.1, 0.42), sun_green);
			color = mix(color, face.rgb, face.a * clear * above * min(sun_energy * 2.0, 1.0) * (1.0 - 0.75 * covered) * (1.0 - dark_glass));
		}
		color = mix(color, vec3(0.03, 0.80, 0.24), sun_green * 0.85 * exp(-max(sun_angle - SUN_SIZE, 0.0) * 38.0) * clear * above);
		if (dark_glass > 0.0 && sun_angle < SUN_SIZE * 1.4) {
			vec4 near = sun_through_glass(sun_at, seconds);
			color = mix(color, near.rgb / max(glass_dims, 0.001), near.a * (1.0 - sun_shadow(sun_at)) * clear * above * (1.0 - 0.6 * covered) * dark_glass);
		}
	}
	if (burning > 0.0 && dir.y > 0.0 && dir.y < 0.42 && !AT_CUBEMAP_PASS) {
		vec2 bank = evening_banks(dir, cloud_drift);
		float beside_sun = exp(-sun_angle * 5.0);
		vec3 body = mix(vec3(0.075, 0.022, 0.075) * mix(1.0, 0.35, dusk), fire_here * 0.55, 0.35 + 0.25 * beside_sun);
		body += vec3(2.4, 0.72, 0.07) * (1.0 - dusk) * bank.y * beside_sun;
		color = mix(color, body, bank.x * burning * 0.72);
	}
	if (storm_sky.w > 0.0 && dir.y > 0.0 && !AT_CUBEMAP_PASS) {
		float along = storm_along(dir, cloud_drift);
		float behind = storm_sky.x - along;
		if (storm_sky.x > 0.02 && behind > -0.10 && behind < 0.90) {
			// Dark, lit along its edges by the sky it has not covered yet; under it hangs the rain.
			vec3 shelf = storm_shelf(behind, dir, cloud_drift);
			vec3 pale = mix(storm_color * 1.25 + horizon_color * 0.16, fire_color(fire_reach(dir, sun_angle)) * 0.55, fire * 0.6 * (1.0 - dusk));
			vec3 dark = mix(storm_color * vec3(0.28, 0.33, 0.39), storm_color * vec3(0.66, 0.78, 0.78), smoothstep(0.5, 1.9, shelf.x));
			color = mix(color, mix(dark, pale, shelf.y * 0.85), shelf.z * smoothstep(2.3, 1.3, shelf.x) * storm_sky.w * smoothstep(0.0, 0.05, dir.y));
		}
		float ahead = along - storm_sky.y;
		if (storm_sky.y > 0.02 && ahead > -0.10 && ahead < 1.5) {
			// Its back: pouches hang from it, and the light comes in from below.
			vec2 p = cloud_place(dir, cloud_drift * 0.3);
			float pouch = puffs(p * 2.3) * 0.75 + puffs(p * 5.1 + 7.0) * 0.25;
			float shown = smoothstep(0.02, 0.30, ahead) * smoothstep(1.5, 0.5, ahead);
			vec3 gold = mix(cloud_color * 0.85 + sunlight * 0.10, fire_color(fire_reach(dir, sun_angle)) * mix(1.3, 0.8, afterglow), fire * (1.0 - dusk));
			vec3 under = mix(storm_color * 0.75, gold, smoothstep(0.30, 0.85, pouch) * exp(-max(ahead, 0.0) * 1.5) * 0.80);
			color = mix(color, under, shown * storm_sky.w * 0.85 * smoothstep(0.04, 0.16, dir.y));
		}
	}
	// Far haze joins the clouds to the horizon.
	color = mix(color, cloud_color * 0.86, covered_here * 0.85 * exp(-max(dir.y, 0.0) * 7.0));

	if (flash > 0.0) {
		// From inside the clouds: thin places light up, thick ones stay dark before it.
		float from_bolt = acos(clamp(dot(dir, normalize(flash_direction)), -1.0, 1.0));
		float body = 1.0;
		if (dir.y > 0.0 && !AT_CUBEMAP_PASS) {
			body = mix(1.75, 0.30, smoothstep(0.34, 0.70, cloud_shape(dir, cloud_drift)));
		}
		color += vec3(0.72, 0.76, 1.0) * flash * (exp(-from_bolt * 2.4) * 0.75 * body + exp(-from_bolt * from_bolt * 26.0) * 0.9 * body + 0.10);
	}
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
