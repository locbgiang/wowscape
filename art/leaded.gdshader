shader_type spatial;
render_mode specular_disabled;
varying vec2 pane;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	pane=vec2(p.x+p.z,p.y);
}
void fragment(){
	vec2 p=vec2(pane.x*3.7+pane.y*2.67,pane.x*3.7-pane.y*2.67);
	float patch=fract(sin(dot(floor(p),vec2(16.86,48.32)))*43.97);
	float lead=max(abs(fract(p.x)-.5),abs(fract(p.y)-.5));
	float blur=clamp(fwidth(lead),.009,.17);
	float glass=1.-smoothstep(.471-blur,.489+blur,lead);
	vec3 glow=mix(vec3(1.,.38,.07),vec3(1.,.73,.27),.28*patch+.65*smoothstep(.98,2.51,pane.y));
	glow*=.74+.36*patch;
	ALBEDO=mix(vec3(.19,.093,.048),glow,glass);
	EMISSION=glow*glass*.68;
}
