shader_type spatial;
render_mode cull_disabled, diffuse_toon;
#include "res://art/sightline.gdshaderinc"
varying vec3 paint;
void vertex(){
	vec3 p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	VERTEX.x += 0.042*sin(TIME*1.65 + p.x*1.7 + p.z);
	paint = COLOR.rgb;
}
void fragment(){
	if(obstructs(VERTEX,(VIEW_MATRIX*vec4(traveler_focus,1.)).xyz,FRAGCOORD.xy)) discard;
	ALBEDO = paint;
	ROUGHNESS = 1.;
}
