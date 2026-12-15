shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
void fragment() {
	float r = length(UV - 0.5);
	float phase = fract(3.0 * r - TIME * 0.53);
	float wave = smoothstep(0.84, 0.93, phase) * (1.0 - smoothstep(0.93, 1.0, phase));
	ALBEDO = vec3(0.73, 1.0, 0.95);
	ALPHA = wave * (1.0 - smoothstep(0.3, 0.5, r));
}
