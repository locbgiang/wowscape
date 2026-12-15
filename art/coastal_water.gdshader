shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec3 swimmer;
varying vec3 world;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=world.xz;
	float t=TIME*.72;
	float s=sin(p.x*1.8+p.y*1.1+t)+sin(p.y*2.9-p.x*.51+t);
	float a=sin(p.y*14.+s*1.7+t)*sin(p.x*2.6+sin(p.y*6.-t));
	float b=sin(p.y*22.-t+s)*cos(p.x*3.7-p.y*.73+t);
	vec3 v=normalize(CAMERA_POSITION_WORLD-world);
	float far_water=smoothstep(.13,.82,1.-abs(v.y));
	vec3 sea=mix(vec3(.014,.47,.426),vec3(.015,.197,.381),smoothstep(12.,24.,p.y+s*.52));
	sea=mix(sea,vec3(.18,.47,.61),far_water*.5);
	vec2 horizon=-v.xz/max(.01,length(v.xz));
	float glint=pow(max(0.,dot(horizon,vec2(.74,-.672))),14.)*far_water;
	float ripples = smoothstep(.42,.55,a+b*.43);
	sea += vec3(.069,.115,.155)*ripples*(1.-glint);
	sea += glint*vec3(.77,.64,.37)*(.39+1.35*ripples);
	float foam=1.-smoothstep(.047,.117,abs(p.y-12.23-.08*s-.036*a));
	float spark=smoothstep(.91,.994,a)*smoothstep(-.21,.44,b);
	ALBEDO = sea*(.90+.07*s+.08*b)+vec3(2.5,2.75,2.9)*spark+vec3(.49,.59,.54)*foam;
	ALBEDO=mix(ALBEDO,vec3(.025,.283,.452),smoothstep(.89,.98,abs(v.y)));
	float dist=length(p-swimmer.xz)+s*.043;
	float crest=1.-smoothstep(.02,.075,abs(fract(dist*1.45-TIME*.92)-.5));
	ALBEDO+=vec3(.58,.82,.91)*crest*swimmer.y*(1.-smoothstep(.36,1.54,dist));
	ALPHA=.85+.14*far_water;
}
