shader_type spatial;
render_mode cull_disabled, specular_disabled;
varying vec3 dye;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	float gust = sin(p.x*.85+p.z*.28-TIME*2.);
	float wave = sin(p.x*1.54-p.z*.57-TIME*2.3);
	float h = max(0., VERTEX.y-.1);
	VERTEX.xz += vec2(.161,.04)*(.63*gust+.37*wave+.46)*h*h;
	dye = COLOR.rgb * (.8+.31*h+.11*gust);
}
void fragment(){
	ALBEDO=dye;
	EMISSION=dye*.093;
}
