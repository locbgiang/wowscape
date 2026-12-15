shader_type spatial;
render_mode diffuse_toon;

uniform vec3 stone : source_color = vec3(0.78, 0.67, 0.5);
uniform vec3 joint : source_color = vec3(0.53, 0.44, 0.33);
uniform vec2 block_size = vec2(0.55, 0.38);
varying vec2 plane;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 n = abs(MODEL_NORMAL_MATRIX * NORMAL);
	plane = n.y > 0.65 ? p.xz : vec2(n.x > n.z ? p.z : p.x, p.y);
}

void fragment() {
	vec2 p = plane / block_size;
	p += 0.026 * sin(p.yx * 3.2 + sin(p.xy * 2.0));
	p.x += 0.5 * mod(floor(p.y), 2.0);
	float variation = fract(sin(dot(floor(p), vec2(12.9898, 48.13))) * 43758.5453);
	vec2 d = abs(fract(p) - 0.5);
	float dist = length(max(d - vec2(0.38,0.34), vec2(0.0)));
	float blur = min(0.15, fwidth(dist));
	float face = 1.0 - smoothstep(0.098 - blur, 0.126 + blur, dist);
	float rim = max(0.0, 1.0 - 32.0 * abs(dist - 0.077));
	vec3 block = stone * (0.85 + 0.24 * variation + rim * 0.16);
	ALBEDO = mix(joint, block, face);
	ROUGHNESS = 0.94;
}
