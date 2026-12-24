shader_type spatial;
// An eye without anybody around it. It looks along its own +Z.
#include "res://trips/reality.gdshaderinc"

const float RADIUS = 0.029;

varying vec3 local;

void vertex() {
	local = VERTEX;
}

void fragment() {
	vec3 p = local / RADIUS;
	float d = length(p.xy);
	float front = step(0.0, p.z);
	float around = atan(p.y, p.x);
	vec3 color = mix(vec3(0.88, 0.80, 0.68), vec3(0.80, 0.52, 0.42), smoothstep(0.35, -0.9, p.z) * 0.8);
	// Veins that branch on their way to the iris.
	float wander = trip_noise(p * 5.0) * 2.6 + trip_noise(p * 11.0) * 0.9;
	float vein = smoothstep(0.22, 0.0, abs(sin(around * 4.0 + wander))) * smoothstep(0.50, 0.95, mix(1.0, d, front));
	color = mix(color, vec3(0.62, 0.07, 0.05), vein * 0.80);
	float rays = trip_noise(vec3(around * 9.0, d * 5.0, 1.0)) * 0.6 + trip_noise(vec3(around * 26.0, d * 3.0, 4.0)) * 0.4;
	vec3 iris = mix(vec3(0.03, 0.22, 0.20), vec3(0.16, 0.58, 0.48), rays);
	iris = mix(iris, vec3(0.85, 0.52, 0.12), smoothstep(0.31, 0.20, d) * (0.5 + 0.5 * rays));
	iris *= mix(1.0, 0.15, smoothstep(0.385, 0.435, d));
	color = mix(color, iris, smoothstep(0.445, 0.425, d) * front);
	color = mix(color, vec3(0.004), smoothstep(0.195, 0.175, d) * front);
	if (local.z < -RADIUS * 0.97) {
		color = vec3(0.45, 0.08, 0.06);
	}
	ALBEDO = color;
	ROUGHNESS = 0.12;
	SPECULAR = 0.7;
	EMISSION = color * 0.05;
}
