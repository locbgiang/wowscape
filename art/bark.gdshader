shader_type spatial;
render_mode specular_disabled;
#include "res://art/sightline.gdshaderinc"
varying vec3 place;
void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	if(obstructs(VERTEX,(VIEW_MATRIX*vec4(traveler_focus,1.)).xyz,FRAGCOORD.xy)) discard;
	float ribs = sin(place.x*49.+place.z*51.+sin(place.y*3.+place.x));
	float grain = sin(place.x*102.-place.z*84.+ribs*2.+place.y);
	ALBEDO = mix(vec3(.083,.033,.023),vec3(.243,.112,.057),.39+.29*ribs+.09*grain);
	ROUGHNESS = 1.;
}
