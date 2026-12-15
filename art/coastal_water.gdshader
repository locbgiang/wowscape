shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float wave = sin(world_position.x * 2.4 + world_position.z * 1.1 + TIME * 0.8);
	wave += sin(world_position.z * 2.7 - world_position.x * 0.8 - TIME * 0.6) * 0.5;
	float glint = smoothstep(1.0, 1.45, wave);
	ALBEDO = mix(vec3(0.055, 0.32, 0.40), vec3(0.32, 0.65, 0.64), glint * 0.55);
	ROUGHNESS = 0.22;
	METALLIC = 0.05;
	ALPHA = 0.68;
}
