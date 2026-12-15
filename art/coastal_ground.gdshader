shader_type spatial;
render_mode diffuse_burley;

varying vec3 world_position;

float noise2(vec2 point) {
	vec2 cell = floor(point);
	vec2 fraction = fract(point);
	fraction = fraction * fraction * (3.0 - 2.0 * fraction);
	float a = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
	float b = fract(sin(dot(cell + vec2(1.0, 0.0), vec2(127.1, 311.7))) * 43758.5453);
	float c = fract(sin(dot(cell + vec2(0.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	float d = fract(sin(dot(cell + vec2(1.0, 1.0), vec2(127.1, 311.7))) * 43758.5453);
	return mix(mix(a, b, fraction.x), mix(c, d, fraction.x), fraction.y);
}

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

uniform sampler2D lanes : filter_linear_mipmap, repeat_disable;

void fragment() {
	vec2 uv=world_position.xz;
	float a=noise2(uv*.43);
	float b=noise2(uv*2.9);
	float c=noise2(uv*18.);
	float d=noise2(uv*81.);
	vec2 wear=texture(lanes,(uv+vec2(86.,50.)+vec2(b-.5,c-.5)*.29)/vec2(128.,64.)).rg;
	float flecks=b*.23+c*.24+d*.13-.29;
	vec3 grass=mix(vec3(.083,.199,.066),vec3(.364,.515,.109),a*.68+b*.32+flecks*.45);
	float ruts=1.-smoothstep(.0,.135,abs(wear.x-.75));
	vec3 soil=mix(vec3(.205,.114,.055),vec3(.56,.367,.188),.56*a+.17*b+.17*c+ruts*.18);
	vec2 p=uv*vec2(2.4,3.2)+vec2(c-.5,b-.5)*.203+.17*sin(uv.yx*3.1);
	p.x+=floor(p.y)*.5;
	float face=noise2(floor(p)*4.3);
	vec2 cell=abs(fract(p)-.5);
	float line=length(max(cell-vec2(.318,.293),vec2(0.)));
	float lit=1.-smoothstep(.122,.184,line);
	vec3 stone=mix(vec3(.231,.146,.098),vec3(.535,.398,.285),.29+face*.67);
	stone*=.68+lit*.34+max(0.,1.-36.*abs(line-.118))*.17;
	float pave=smoothstep(.04,.51,wear.g+flecks*.45-.38*a);
	vec3 path=mix(soil,stone,pave);
	float sand=smoothstep(10.85,12.15,uv.y+flecks+.96*(a-.5));
	grass=mix(grass,vec3(.49,.344,.175),sand);
	ALBEDO=mix(grass,path,smoothstep(.015,.32,wear.r+flecks*step(.002,wear.r)))*(.86+.25*c+flecks*.32);
	ROUGHNESS=1.;
}
