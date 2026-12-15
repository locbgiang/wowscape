shader_type spatial;
render_mode specular_disabled;
void fragment(){
	vec3 dye=COLOR.rgb;
	float edge=smoothstep(.68,.95,1.-max(dot(NORMAL,VIEW),0.));
	ALBEDO=dye;
	ROUGHNESS=1.;
	EMISSION=dye*vec3(.21,.164,.19)+edge*vec3(.146,.062,.023);
}
void light(){
	float n=dot(NORMAL,LIGHT);
	float key=smoothstep(-.045,.025,n);
	float high=smoothstep(.63,.68,n);
	vec3 band=mix(vec3(.115,.129,.23),vec3(.87,.87,.82),key)+.27*high;
	DIFFUSE_LIGHT += band*LIGHT_COLOR*ATTENUATION/PI;
}
