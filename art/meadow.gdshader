shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec3 traveler;
varying vec3 blade;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float gust=sin(p.x*.85+p.z*.28-TIME*2.);
	float wave=sin(p.x*.37-p.z*.59-TIME*1.76);
	float tip=clamp(VERTEX.y*3.47,0.,1.);
	float patchiness=sin(p.x*1.13)*cos(p.z*.78);
	vec3 displacement=p-traveler;
	float brush=1.-smoothstep(.11,.76,length(displacement));
	vec2 bend=vec2(.14,.04)*(.58*gust+.42*wave+.37)+.43*brush*displacement.xz;
	// Multimesh instances have random yaw. Transform the shared wind into blade space.
	VERTEX+=inverse(mat3(MODEL_MATRIX))*vec3(bend.x,-brush*.115,bend.y)*tip*tip;
	VERTEX.y*=1.+.24*patchiness;
	blade=COLOR.rgb*mix(vec3(.34,.54,.55),vec3(1.76,1.42,.97),tip);
	blade*=.89+.15*patchiness+.21*smoothstep(.55,.94,wave*gust);
}
void fragment(){
	ALBEDO=blade;
	EMISSION=blade*.14;
	ROUGHNESS=1.;
}
