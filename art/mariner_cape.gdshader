shader_type spatial;
render_mode cull_disabled, diffuse_toon;

void vertex() {
	float hem = UV.y * UV.y;
	VERTEX.x += hem * 0.047 * sin(TIME * 2.5 - UV.y * 3.0);
	VERTEX.z -= hem * (0.042 + 0.04 * sin(TIME * 3.1 + UV.x * 4.0 - UV.y * 4.0));
}

void fragment() {
	vec2 p = abs((UV - vec2(0.5, 0.45)) * vec2(1.0, 1.36));
	float edge = min(min(UV.x, 1.0 - UV.x), (1.0 - UV.y) * 1.3);
	float diamond = p.x + p.y;
	float star = min(p.x, p.y) * 3.2 + max(p.x, p.y);
	bool stitch = (edge > 0.036 && edge < 0.052) || (edge > 0.074 && edge < 0.081);
	bool crest = abs(diamond - 0.185) < 0.012 || (star < 0.27 && diamond > 0.042);
	vec3 cloth = mix(vec3(0.008,0.065,0.128), vec3(0.012,0.29,0.28), UV.y);
	ALBEDO = stitch || crest ? vec3(1.0,0.65,0.19) : cloth;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
	ROUGHNESS = 0.86;
}
