shader_type spatial;
render_mode diffuse_burley;

varying vec3 world_position;

float noise2(vec2 point) {
	vec2 cell = floor(point);
	vec2 fraction = fract(point);
	fraction = fraction * fraction * (3.0 - 2.0 * fraction);
	float a = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(cell + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(cell + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(cell + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, fraction.x), mix(c, d, fraction.x), fraction.y);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float variation = noise2(world_position.xz * 1.1) * 0.7 + noise2(world_position.xz * 4.0) * 0.3;
	ALBEDO = mix(vec3(0.19, 0.32, 0.13), vec3(0.31, 0.47, 0.21), variation);
	ROUGHNESS = 1.0;
}
