shader_type spatial;
render_mode diffuse_toon;
uniform vec3 tile : source_color;
varying vec2 sheet;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;
	sheet = vec2(p.x+p.z, p.y);
}
void fragment(){
	float u = sheet.x*2.25 + floor(sheet.y*3.2)*0.5;
	float t = fract(sin(dot(vec2(floor(u),floor(sheet.y*3.2)),vec2(15.78,42.78)))*41213.15);
	float seam = smoothstep(0.42,0.50,abs(fract(u)-0.5));
	float fade = 1.0 - smoothstep(0.10,0.45,fwidth(u));
	ALBEDO = tile * (1.0 + fade*(0.53*(t-0.5)-0.27*seam-0.27*smoothstep(.38,.5,abs(fract(sheet.y*3.2)-.5))));
	ROUGHNESS = 0.95;
}
