// The way of the koi around its jar. The fish and the ink behind it both go by it.

/// Where it is after swimming that far around, in the space of the jar.
vec3 koi_path(float angle) {
	float wide = 0.0300 + 0.0025 * sin(angle * 2.0 + 0.6);
	float high = 0.0640 + 0.0060 * sin(angle + 0.7) + 0.0020 * sin(angle * 3.0) + 0.0025 * sin(TIME * 0.21);
	return vec3(sin(angle) * wide, high, cos(angle) * wide * 0.82);
}
