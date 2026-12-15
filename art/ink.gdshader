shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;
void vertex(){
	VERTEX+=NORMAL*.0031;
}
void fragment(){
	ALBEDO=vec3(.028,.014,.037);
}
