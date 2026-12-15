shader_type spatial;
render_mode cull_disabled, diffuse_toon;
void vertex(){
	float span = abs(VERTEX.x);
	float beat = TIME * 5.2 + MODEL_MATRIX[3].x * 0.09;
	float glide = smoothstep(-0.6,0.2,sin(beat*0.17));
	VERTEX.y += span * (0.14 + 0.48 * sin(beat - span*0.9) * glide);
}
void fragment(){
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 1.0;
}
