shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 pigment : source_color = vec3(1.);
uniform bool use_dye = true;
varying vec3 place;
float hash(vec2 v) {
	vec3 q=fract(v.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float brush(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void vertex() {
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec3 base=use_dye?COLOR.rgb:pigment;
	vec2 uv=vec2(place.x+place.z*.81,place.y+(place.z-place.x)*.28);
	float wash=brush(uv*2.3)*.23+brush(uv*9.)*.14+brush(uv*43.)*.12;
	float grain=brush(vec2(uv.x*5.,place.y*73.+2.3*sin(uv.x*3.)))*.14;
	base*=.67+wash+grain;
	float foot=1.-smoothstep(.06,.89,place.y+.19*wash);
	ALBEDO=mix(base,base*vec3(.56,.61,.44),foot);
	ROUGHNESS=.96;
}
