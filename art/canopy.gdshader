shader_type spatial;
render_mode diffuse_toon;
#include "res://art/sightline.gdshaderinc"

uniform vec3 leaf : source_color;
varying vec3 local;
varying float sun;

void vertex() {
	local = VERTEX;
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float clusters = sin(local.x * 5.0 + local.y * 3.0) * cos(local.z * 6.0 - local.y * 4.5);
	VERTEX *= 1.0 + 0.11 * clusters;
	VERTEX.x += 0.055 * sin(TIME * 1.9 + p.x * 0.8 + p.z) * (1.0 + local.y * 0.5);
	sun = smoothstep(-0.86, 1.22, local.y + clusters * 0.32);
}

void fragment() {
	if(obstructs(VERTEX,(VIEW_MATRIX*vec4(traveler_focus,1.)).xyz,FRAGCOORD.xy)) discard;
	float flecks = sin(local.x * 19.0 + local.y * 12.0) * sin(local.y * 22.0 - local.z * 18.0);
	float light = 0.54 * sun + 0.26 * smoothstep(0.61, 0.72, flecks + sun * 0.22);
	ALBEDO = mix(leaf * vec3(0.44, 0.61, 0.76), leaf * vec3(2.42, 1.65, 0.93), light);
	ROUGHNESS = 1.0;
}
