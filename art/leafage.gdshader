shader_type spatial;
render_mode cull_disabled, specular_disabled;
#include "res://art/sightline.gdshaderinc"
varying vec3 place;
varying vec3 tint;
varying float height;
float hash(vec2 p){
	vec3 h=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float branch=sin(p.x*2.2+p.y*2.5)*cos(p.z*3.6-p.x*1.9)+.42*cos(p.y*6.2+p.z*3.2);
	float wind=sin(p.z*.28+p.x*.85-TIME*2.);
	float flutter=sin(p.z*3.1+p.x*4.4-TIME*3.5);
	height=VERTEX.y;
	VERTEX.xz*=1.+.097*branch;
	VERTEX.xz+=vec2(.053,.014)*(wind+.24*flutter)*(.6+height);
	VERTEX.y+=branch*.031+.007*flutter;
	place=p;
	tint=COLOR.rgb;
}
void fragment(){
	if(obstructs(VERTEX,(VIEW_MATRIX*vec4(traveler_focus,1.)).xyz,FRAGCOORD.xy)) discard;
	float fade=smoothstep(.65,1.42,length(VERTEX));
	if(fade<.999 && hash(FRAGCOORD.xy)>fade) discard;
	// Break the silhouette into overlapping daubs, stable in world space.
	vec2 uv=vec2(place.x+place.z*.81,place.y+(place.z-place.x)*.45);
	float clump=sin(place.x*3.3+place.y*2.7)*sin(2.7*place.z+place.y*4.2);
	vec2 p=uv*vec2(6.,10.);
	p.x+=floor(p.y)*.48;
	float v=hash(floor(p));
	vec2 q=fract(p)-.5;
	q.y+=q.x*(v-.5);
	float leaf=1.-smoothstep(.21,.49,length(q));
	float sun=smoothstep(.12,.85,height+.13*clump);
	float wash=smoothstep(.25,.49,clump*.6+sun*.49+leaf*v*.68);
	ALBEDO=tint*mix(vec3(.51,.72,.93),vec3(1.85,1.64,.77),.58*sun+.42*wash);
	EMISSION=tint*(.08+.16*wash);
}
void light(){
	vec3 n=normalize(mix(NORMAL,VIEW_MATRIX[1].xyz,.57));
	float lightness=smoothstep(-.19,.4,dot(n,LIGHT));
	DIFFUSE_LIGHT+=mix(vec3(.12,.21,.26),vec3(1.,.96,.78),lightness)*LIGHT_COLOR*ATTENUATION/PI;
}
