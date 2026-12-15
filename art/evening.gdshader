shader_type sky;
render_mode use_debanding;

float hash(vec2 p){
	vec3 h = fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
	h += dot(h, h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
float noise(vec2 p){
	vec2 cell=floor(p);
	vec2 u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash(cell),hash(cell+vec2(1,0)),u.x),mix(hash(cell+vec2(0,1)),hash(cell+1.),u.x),u.y);
}

void sky(){
	vec3 d = EYEDIR;
	float h = max(0.,d.y);
	vec3 sun = normalize(vec3(.675,.602,-.423));
	float radius = distance(d,sun);
	float warmth = exp(-radius*2.7);
	vec3 sky_color = mix(vec3(1.15,1.36,1.37),vec3(.095,.53,.94),smoothstep(.01,.4,h));
	sky_color = mix(sky_color,vec3(.023,.195,.60),smoothstep(.28,.89,h));
	sky_color += vec3(1.33,.84,.43)*warmth;
	// Drifting cumulus banks with shaded bases and warm rims.
	vec2 p = d.xz/(h+.138)*vec2(1.23,1.68) + TIME*vec2(.0036,.0012);
	float n = .54*noise(p)+.25*noise(2.17*p)+.14*noise(p*4.3)+.07*noise(p*12.6);
	float band = n-.512+.055*sin(d.x*6.);
	float edge = 1.-smoothstep(.0,.07,band);
	vec3 cloud = mix(vec3(.44,.66,.91),vec3(1.55,1.57,1.39),smoothstep(.01,.18,band+.06*sin(p.y*9.)));
	cloud += vec3(1.,.89,.69)*(warmth+.52*edge+.29*smoothstep(.12,.23,band));
	sky_color = mix(sky_color,cloud,smoothstep(-.009,.009,band)*smoothstep(.015,.16,h));
	sky_color += vec3(1.,.85,.61)*(9.*(1.-smoothstep(.034,.037,radius))+.68*exp(-radius*9.));
	COLOR = mix(vec3(.27,.47,.64),sky_color,smoothstep(-.22,.01,d.y));
}
